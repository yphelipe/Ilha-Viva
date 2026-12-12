"""Aggregate-only audit of HomeRenovations.xnb.
Usage: python tools/lab_xnb_reformas.py split_content.apk
Accepts complete ZIP or intact local members of a truncated ZIP. Does not
export original keys, text, prices, rectangles or assets. Requires lz4.
"""
import collections
import json
import struct
import sys
import zipfile
import zlib

import lz4.block
from lab_xnb_catalogos import Reader

TARGET = "assets/Content/Data/HomeRenovations.xnb"


def member(path):
    if zipfile.is_zipfile(path):
        with zipfile.ZipFile(path) as z:
            return z.read(TARGET)
    with open(path, "rb") as f:
        while True:
            h = f.read(30)
            if len(h) != 30 or h[:4] != b"PK\x03\x04":
                raise ValueError("membro não encontrado")
            _, _, flags, method, _, _, crc, compressed, size, names, extra = struct.unpack("<4s5H3I2H", h)
            name = f.read(names).decode("utf-8")
            f.seek(extra, 1)
            if flags & 9:
                raise ValueError("membro cifrado ou descriptor não suportado")
            if name != TARGET:
                f.seek(compressed, 1)
                continue
            b = f.read(compressed)
            if len(b) != compressed or method not in (0, 8):
                raise ValueError("membro truncado ou formato não suportado")
            if method == 8:
                b = zlib.decompress(b, -15)
            if len(b) != size or zlib.crc32(b) & 0xffffffff != crc:
                raise ValueError("CRC/tamanho inválido")
            return b


def decode(b):
    if b[:3] != b"XNB" or struct.unpack_from("<I", b, 6)[0] != len(b):
        raise ValueError("XNB inválido")
    if b[5] & 64:
        n = struct.unpack_from("<I", b, 10)[0]
        b = lz4.block.decompress(b[14:], uncompressed_size=n)
        if len(b) != n:
            raise ValueError("payload truncado")
    elif b[5] & 128:
        raise ValueError("LZX não suportado")
    else:
        b = b[10:]
    r = Reader(b)
    readers = [(r.string(), r.integer()) for _ in range(r.varint())]
    tags = ["DictionaryReader", "StringReader", "HomeRenovation,", "BooleanReader",
            "Int32Reader", "RenovationValue,", "RenovationValue,", "RectGroup,",
            "RectGroup,", "HomeRenovations.Rect,", "HomeRenovations.Rect,", "DictionaryReader"]
    if len(readers) != len(tags) or any(tag not in rr[0] for tag, rr in zip(tags, readers)):
        raise ValueError("schema desconhecido")
    if (r.varint(), r.varint()) != (0, 1):
        raise ValueError("raiz inválida")
    count = r.integer()
    if not 0 < count <= 10000:
        raise ValueError("contagem inválida")

    def expect(n):
        if r.varint() != n:
            raise ValueError("reader inesperado")

    def string():
        n = r.varint()
        if n == 0:
            return None
        if n != 2:
            raise ValueError("string reader")
        return r.string()

    def length():
        n = r.integer()
        if not 0 <= n <= 10000:
            raise ValueError("contagem de coleção")
        return n

    def array(idx, elem, fn):
        n = r.varint()
        if n == 0:
            return []
        if n != idx:
            raise ValueError("list reader")
        out = []
        for _ in range(length()):
            expect(elem)
            out.append(fn())
        return out

    def triple():
        return [string(), string(), string()]

    def rectangle():
        vals = [struct.unpack("<i", struct.pack("<I", r.integer()))[0] for _ in range(4)]
        if vals[2] <= 0 or vals[3] <= 0:
            raise ValueError("retângulo inválido")
        return vals

    seen = set()
    out = collections.Counter()
    for _ in range(count):
        k = string()
        if not k or k in seen:
            raise ValueError("chave ausente ou duplicada")
        seen.add(k)
        expect(3)
        string()  # text token
        anim = string()
        if anim not in ("build", "destroy"):
            raise ValueError("animação desconhecida")
        out["anim_" + anim] += 1
        check = r.byte()
        if check not in (0, 1):
            raise ValueError("boolean inválido")
        out["obstrucao"] += check
        amount = struct.unpack("<i", struct.pack("<I", r.integer()))[0]
        out["inteiro_positivo" if amount > 0 else "inteiro_negativo" if amount < 0 else "inteiro_zero"] += 1
        out["string_auxiliar"] += int(string() is not None)
        req = array(6, 7, triple)
        actions = array(6, 7, triple)
        out["requisitos"] += len(req)
        out["acoes"] += len(actions)
        for group, prefix in ((req, "req_"), (actions, "acao_")):
            for kind, _, _ in group:
                if kind not in ("Mail", "Value"):
                    raise ValueError("tipo desconhecido")
                out[prefix + kind] += 1
        groups = array(8, 9, lambda: array(10, 11, rectangle))
        out["grupos"] += len(groups)
        out["retangulos"] += sum(map(len, groups))
        out["area_dinamica"] += int(string() is not None)
        custom = r.varint()
        if custom:
            if custom != 12:
                raise ValueError("dictionary reader")
            for _ in range(length()):
                string()
                string()
    if len(seen) != count or r.pos != len(b):
        raise ValueError("payload não consumido integralmente")
    return {"registros": count, "leitores": len(readers), "payload": len(b),
            "cursor": r.pos, "agregados": dict(out)}


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("uso: lab_xnb_reformas.py split_content.apk")
    print(json.dumps(decode(member(sys.argv[1])), indent=2, ensure_ascii=False, sort_keys=True))
