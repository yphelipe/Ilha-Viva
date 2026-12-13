"""Volumes geométricos de uma sinalização de incubação, só para init_image."""
from hashlib import sha256
from pathlib import Path
from PIL import Image, ImageDraw
from guias_cafe_mm49 import CORES, RAIZ


def guia():
    im = Image.new("RGBA", (32, 32))
    d = ImageDraw.Draw(im)
    palha, madeira = CORES["palha_luz"], CORES["madeira"]
    d.line([(8, 14), (15, 7), (23, 14)], fill=palha[3], width=2)
    d.ellipse((8, 10, 23, 25), fill=madeira[-4])
    d.ellipse((10, 12, 21, 23), fill=CORES["agua_metal_frio"][1])
    d.ellipse((13, 13, 18, 21), fill=palha[-1])
    return im


if __name__ == "__main__":
    arq = RAIZ / "tools/guias/incubacao_mm49.png"
    im = guia()
    im.save(arq)
    print(im.getbbox(), sha256(arq.read_bytes()).hexdigest())
