"""Métricas agregadas de silhueta. Única saída: estatísticas em JSON.
Uso: python3 pomar_mm39b.py arquivo.apks --jogo /diretorio/do/Ilha-Viva
Requer Python 3.11+, NumPy e Pillow para as artes locais, e liblz4.
O pacote fornecido fica somente em memória. Não produz imagens.
"""
import argparse
import ctypes as C
import ctypes.util
import hashlib
import io
import json
from pathlib import Path
import struct
import zipfile

import numpy as np
from PIL import Image

DIGEST = "36339b68b29f150bb1381ebddc2de3aecd0c60691265ef87af5521307673ef4a"


def check(test, reason):
    if not test:
        raise ValueError(reason)


def read7(f):
    result = 0
    for i in range(5):
        x = f.read(1)[0]
        result |= (x & 127) << (i * 7)
        if x < 128:
            return result
    raise ValueError("Inteiro inválido")


def sample(path):
    with path.open("rb") as src:
        check(hashlib.file_digest(src, "sha256").hexdigest() == DIGEST,
              "Este ensaio só foi validado para o pacote 1.6.15.3 fornecido")
    with zipfile.ZipFile(path) as pkg:
        data = pkg.read("split_content.apk")
        entry = next(e for e in json.loads(pkg.read("manifest.json"))["entries"]
                     if e["file_name"] == "split_content.apk")
        check(len(data) == entry["size_bytes"] and hashlib.sha256(data).hexdigest() == entry["sha256"],
              "Pacote de conteúdo diferente do declarado")
    with zipfile.ZipFile(io.BytesIO(data)) as files:
        b = files.read("assets/Content/TileSheets/fruitTrees.xnb")
    del data
    check(b[:3] == b"XNB" and b[5] == 64 and struct.unpack_from("<I", b, 6)[0] == len(b),
          "Formato de conteúdo imprevisto")
    n = struct.unpack_from("<I", b, 10)[0]
    block = C.create_string_buffer(n)
    decode = C.CDLL(ctypes.util.find_library("lz4") or "liblz4.so.1").LZ4_decompress_safe
    decode.argtypes = [C.c_char_p, C.c_void_p, C.c_int, C.c_int]
    decode.restype = C.c_int
    check(decode(b[14:], block, len(b) - 14, n) == n, "Comprimento LZ4 incorreto")
    f = io.BytesIO(block.raw)
    types = []
    for _ in range(read7(f)):
        types.append(f.read(read7(f)))
        f.read(4)
    shared, root = read7(f), read7(f)
    check(shared == 0 and 0 < root <= len(types) and b"Texture2DReader" in types[root - 1],
          "Leitor de textura incompatível")
    # Este XNB Android armazena dimensões físicas e úteis como campos de 16 bits.
    fmt, w, width, h, height, mips, length = struct.unpack("<IHHHHII", f.read(20))
    check(fmt == 0 and mips == 1 and length == w*h*4 == n-f.tell() and (width, height) == (432, 720),
          "Formato ou dimensões imprevistos")
    rgba = np.frombuffer(block, dtype=np.uint8, offset=f.tell()).reshape(h, w, 4)
    check(not rgba[height:].any() and not rgba[:, width:].any(), "Área de preenchimento ocupada")
    cells = rgba[:height, :width].reshape(9, 80, 9, 48, 4).swapaxes(1, 2)
    # Convenção de análise para esta versão, sem inferir agenda ou espécie.
    groups = [row[4:8] for row in cells if row[4:8, :, :, 3].any()]
    check(len(groups) == 8 and all((a[..., 3] == 255).any() for row in groups for a in row),
          "Agrupamento incompleto")
    return groups


def measure(mask):
    y, x = np.nonzero(mask)
    width, height = np.ptp(x) + 1, np.ptp(y) + 1
    filled = mask[y.min():y.max()+1].sum(axis=1)
    foot = np.median(filled[-max(1, round(height * .10)):])
    narrow = np.median(filled[round(height*.75):round(height*.90)])
    return {"largura": width, "altura": height, "altura_por_largura": height/width,
            "ocupacao_pct": 100*mask.sum()/(width*height),
            "faixa_75_90_pct": 100*narrow/width, "base_10_pct": 100*foot/width}


def pair(a, b, threshold):
    ma, mb = a[..., 3] >= threshold, b[..., 3] >= threshold
    both = ma & mb
    return {"sobreposicao_IoU_pct": 100*both.sum()/(ma | mb).sum(),
            "cor_diferente_na_intersecao_pct": 100*np.any(a[both,:3] != b[both,:3], axis=1).mean(),
            "variacao_area_pct": 100*(int(mb.sum())/int(ma.sum()) - 1)}


def summary(records):
    out = {"n": len(records)}
    for k in records[0]:
        x = [r[k] for r in records]
        out[k] = [round(float(v), 3) for v in (min(x), np.median(x), max(x))]
    return out


def stats(groups, local, threshold):
    return {
        "referencia_variantes_1_a_3": summary([measure(a[...,3] >= threshold)
                                              for g in groups for a in g[:3]]),
        "referencia_variante_4": summary([measure(g[3,...,3] >= threshold) for g in groups]),
        "referencia_pares_1_a_3": summary([pair(g[i], g[j], threshold) for g in groups
                                           for i, j in ((0,1), (0,2), (1,2))]),
        "referencia_par_1_e_4": summary([pair(g[0], g[3], threshold) for g in groups]),
        "ilha_viva": summary([measure(a[...,3] >= threshold) for a in local]),
        "ilha_viva_antes_depois_colheita": summary([pair(*local, threshold)])
    }


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("pacote", type=Path)
    cli.add_argument("--jogo", type=Path, default=Path.cwd())
    args = cli.parse_args()
    own = args.jogo / "godot/art/sprites"
    local = []
    for idx in (1, 2):
        with Image.open(own / f"arvore_fruta_f{idx}.png") as im:
            local.append(np.asarray(im.convert("RGBA")))
    ref = sample(args.pacote)
    result = {"sha256": DIGEST, "ordem": ["mínimo","mediana","máximo"],
              "cortes_alfa": {t: stats(ref, local, t) for t in (128, 1, 255)}}
    print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()
