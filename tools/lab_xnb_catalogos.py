"""Aggregate-only XNB inventory for an APKS supplied locally by its owner.
Usage: python tools/lab_xnb_catalogos.py arquivo.apks > inventario.json
Requires lz4 (pip install lz4). Does not extract or export commercial assets,
strings, record keys or maps. LZX and reflective bodies are intentionally unsupported.
"""
import collections
import hashlib
import io
import json
import re
import struct
import sys
import zipfile

import lz4.block


class Reader:
    def __init__(self, data):
        self.data = data
        self.pos = 0

    def byte(self):
        x = self.data[self.pos]
        self.pos += 1
        return x

    def varint(self):
        value = 0
        for shift in range(0, 35, 7):
            b = self.byte()
            value |= (b & 127) << shift
            if b < 128:
                return value
        raise ValueError("varint inválido")

    def string(self):
        n = self.varint()
        if self.pos + n > len(self.data):
            raise ValueError("string truncada")
        x = self.data[self.pos:self.pos + n].decode("utf-8")
        self.pos += n
        return x

    def integer(self, signed=False):
        x = struct.unpack_from("<i" if signed else "<I", self.data, self.pos)[0]
        self.pos += 4
        return x


def inspect(path):
    prefix = "assets/Content/"
    out = {
        "schema": 1, "archive_sha256": hashlib.file_digest(open(path, "rb"), "sha256").hexdigest(),
        "splits": {}, "xnb_total": 0, "headers_decoded": 0,
        "compression": collections.Counter(), "categories": collections.Counter(),
        "root_readers": collections.Counter(), "primitive_files": collections.Counter(),
        "primitive_records": collections.Counter(), "primitive_neutral_records": collections.Counter(),
        "catalogs": {}, "unsupported_lzx": 0, "errors": [],
    }
    with zipfile.ZipFile(path) as outer:
        manifest = json.loads(outer.read("manifest.json"))
        out["version"] = manifest["version_name"]
        for entry in manifest["entries"]:
            name = entry["file_name"]
            data = outer.read(name)
            digest = hashlib.sha256(data).hexdigest()
            if len(data) != entry["size_bytes"] or digest != entry["sha256"]:
                raise ValueError("split incompatível com manifesto")
            out["splits"][name] = {"bytes": len(data), "sha256": digest}
        with zipfile.ZipFile(io.BytesIO(outer.read("split_content.apk"))) as z:
            for name in z.namelist():
                if not name.startswith(prefix) or not name.endswith(".xnb"):
                    continue
                rel = name.removeprefix(prefix)
                cat = rel.split("/")[0]
                neutral = not re.search(r"\.[a-z]{2}-[A-Z]{2}\.xnb$", name)
                primary = neutral and cat == "Data" and rel.count("/") == 1
                out["xnb_total"] += 1
                out["categories"][cat] += 1
                try:
                    b = z.read(name)
                    if b[:3] != b"XNB" or len(b) != struct.unpack_from("<I", b, 6)[0]:
                        raise ValueError("cabeçalho/tamanho")
                    if b[5] & 64:
                        out["compression"]["LZ4"] += 1
                        b = lz4.block.decompress(b[14:], uncompressed_size=struct.unpack_from("<I", b, 10)[0])
                    elif b[5] & 128:
                        out["compression"]["LZX"] += 1
                        out["unsupported_lzx"] += 1
                        continue
                    else:
                        out["compression"]["plain"] += 1
                        b = b[10:]
                    r = Reader(b)
                    readers = [(r.string(), r.integer()) for _ in range(r.varint())]
                    shared, index = r.varint(), r.varint()
                    if not 1 <= index <= len(readers):
                        raise ValueError("root reader")
                    root = readers[index-1][0]
                    kind = root.split(chr(96))[0].split(",")[0].split(".")[-1]
                    out["headers_decoded"] += 1
                    out["root_readers"][kind] += 1
                    count = r.integer() if kind in ("DictionaryReader", "ListReader", "ArrayReader") else None
                    rec = {"records": count, "readers": len(readers), "fully_decoded": False}
                    if primary:
                        out["catalogs"][rel.split("/")[-1][:-4]] = rec
                    if kind != "DictionaryReader" or len(readers) not in (2,3):
                        continue
                    string_key = root.startswith("Microsoft.Xna.Framework.Content.DictionaryReader"+chr(96)+"2[[System.String,") and root.count("System.String,") == 2
                    int_key = root.startswith("Microsoft.Xna.Framework.Content.DictionaryReader"+chr(96)+"2[[System.Int32,") and root.count("System.String,") == 1
                    if not (string_key or int_key):
                        continue
                    def read_string():
                        i = r.varint()
                        if not 1 <= i <= len(readers) or not readers[i-1][0].startswith("Microsoft.Xna.Framework.Content.StringReader"):
                            raise ValueError("string reader")
                        return r.string()
                    keys = set()
                    for _ in range(count):
                        key = r.integer(signed=True) if int_key else read_string()
                        if key in keys:
                            raise ValueError("chave duplicada")
                        keys.add(key)
                        read_string()  # intentionally discarded
                    if shared != 0 or r.pos != len(b):
                        raise ValueError("corpo não consumido integralmente")
                    out["primitive_files"][cat] += 1
                    out["primitive_records"][cat] += count
                    if neutral:
                        out["primitive_neutral_records"][cat] += count
                    if primary:
                        rec["fully_decoded"] = True
                except (ValueError, IndexError, struct.error, UnicodeError, lz4.block.LZ4BlockError) as e:
                    out["errors"].append({"category": cat, "error": type(e).__name__})
    return out


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("uso: lab_xnb_catalogos.py arquivo.apks")
    result = inspect(sys.argv[1])
    print(json.dumps(result, indent=2, ensure_ascii=False))
    raise SystemExit(1 if result["errors"] else 0)
