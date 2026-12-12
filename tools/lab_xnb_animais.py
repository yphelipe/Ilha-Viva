"""Auditoria de texturas XNB de animais no split_content.apk local.
Saída somente agregada: sem PNG, dados de pixels, nomes de arquivos ou chaves.
Requer lz4, como lab_xnb_catalogos.py. Não presume o significado formal
dos 16 bits altos; verifica empiricamente a área opaca.
Uso: python tools/lab_xnb_animais.py split_content.apk
"""
import collections
import hashlib
import json
import struct
import sys
import zipfile

import lz4.block
from lab_xnb_catalogos import Reader


def analisar(path):
    result = {"schema": 1, "sha256": "", "membros_zip": 0,
              "texturas": 0, "dimensoes_alocadas": collections.Counter(),
              "dimensoes_auxiliares": collections.Counter(),
              "limites_auxiliares_conferidos": 0, "sem_auxiliar": 0,
              "nao_vazias": 0, "erros": []}
    with open(path, "rb") as f:
        result["sha256"] = hashlib.file_digest(f, "sha256").hexdigest()
    with zipfile.ZipFile(path) as z:
        result["membros_zip"] = len(z.infolist())
        for info in z.infolist():
            if not info.filename.startswith("assets/Content/Animals/") or not info.filename.endswith(".xnb"):
                continue
            result["texturas"] += 1
            try:
                b = z.read(info)
                if b[:3] != b"XNB" or struct.unpack_from("<I", b, 6)[0] != len(b):
                    raise ValueError("XNB")
                if b[5] & 64:
                    n = struct.unpack_from("<I", b, 10)[0]
                    b = lz4.block.decompress(b[14:], uncompressed_size=n)
                    if len(b) != n:
                        raise ValueError("LZ4")
                elif b[5] & 128:
                    raise ValueError("LZX não suportado")
                else:
                    b = b[10:]
                r = Reader(b)
                readers = [(r.string(), r.integer()) for _ in range(r.varint())]
                shared, root = r.varint(), r.varint()
                if shared or not 1 <= root <= len(readers) or "Texture2DReader" not in readers[root-1][0]:
                    raise ValueError("reader")
                fmt, wx, hx, mips, n = [r.integer() for _ in range(5)]
                w, h, aw, ah = wx & 65535, hx & 65535, wx >> 16, hx >> 16
                if fmt or mips != 1 or not w or not h or n != w*h*4 or r.pos+n != len(b):
                    raise ValueError("geometria")
                alpha = b[r.pos+3:r.pos+n:4]
                result["dimensoes_alocadas"][f"{w}x{h}"] += 1
                result["dimensoes_auxiliares"][f"{aw}x{ah}"] += 1
                if any(alpha):
                    result["nao_vazias"] += 1
                if aw == ah == 0:
                    result["sem_auxiliar"] += 1
                else:
                    if not 0 < aw <= w or not 0 < ah <= h:
                        raise ValueError("auxiliar fora de faixa")
                    if any(alpha[ah*w:]) or any(any(alpha[y*w+aw:(y+1)*w]) for y in range(ah)):
                        raise ValueError("opacidade fora do auxiliar")
                    result["limites_auxiliares_conferidos"] += 1
            except (ValueError, IndexError, struct.error, UnicodeError, lz4.block.LZ4BlockError, zipfile.BadZipFile) as exc:
                result["erros"].append(type(exc).__name__)
    return result


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("uso: lab_xnb_animais.py split_content.apk")
    data = analisar(sys.argv[1])
    print(json.dumps(data, ensure_ascii=False, indent=2, sort_keys=True))
    raise SystemExit(int(bool(data["erros"])))
