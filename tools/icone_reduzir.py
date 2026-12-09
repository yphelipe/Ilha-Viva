"""Reducao INTEIRA 2:1 de icone gerado em 32x32 (o pixflux exige area >= 32x32) para 16x16, por cor dominante de cada bloco 2x2 (determinístico, 0 credito).
Bloco com >=3 pixels transparentes vira transparente; senao a cor mais frequente entre os opacos (empate: a mais escura). Centraliza o recorte em 32x32 antes de reduzir.
python tools/icone_reduzir.py entrada.png saida16.png"""
import sys
from collections import Counter
from PIL import Image


def reduzir(im32):
    im32 = im32.convert("RGBA")
    bb = im32.getbbox()
    base = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    rec = im32.crop(bb)
    if rec.width > 32 or rec.height > 32:
        raise SystemExit("icone maior que 32x32")
    # centraliza com origem PAR (evita meio pixel no 2:1)
    ox, oy = (32 - rec.width) // 2 // 2 * 2, (32 - rec.height) // 2 // 2 * 2
    base.paste(rec, (ox, oy), rec)
    out = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    px = base.load()
    for y in range(16):
        for x in range(16):
            blk = [px[2 * x + i, 2 * y + j] for i in (0, 1) for j in (0, 1)]
            op = [p for p in blk if p[3] > 25]
            if len(op) < 2:
                continue
            c = Counter(p[:3] for p in op).most_common()
            top = [k for k, n in c if n == c[0][1]]
            out.putpixel((x, y), min(top, key=lambda k: sum(k)) + (255,))
    return out


if __name__ == "__main__":
    reduzir(Image.open(sys.argv[1])).save(sys.argv[2])
    print("ok", sys.argv[2])
