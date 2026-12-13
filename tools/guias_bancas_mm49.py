"""Três máscaras geométricas de volume para init_image. Nunca exportar no jogo."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parents[1]
PALETA = RAIZ / "Obsidian/paleta_objetos_vegetacao_proposta.json"
CORES = {r["nome"]: r["cores"] for r in json.loads(PALETA.read_text())["rampas"]}
MADEIRA = CORES["madeira"][-5:]
PANO = CORES["palha_luz"]
AZUL = CORES["agua_metal_frio"]


def mural():
    im = Image.new("RGBA", (32, 32))
    d = ImageDraw.Draw(im)
    for x in (7, 21):
        d.rectangle((x, 14, x+3, 30), fill=MADEIRA[2])
    d.rectangle((5, 3, 26, 21), fill=MADEIRA[1])
    d.rectangle((4, 1, 27, 4), fill=MADEIRA[3])
    d.rectangle((7, 6, 14, 17), fill=PANO[5])
    d.rectangle((16, 6, 23, 11), fill=PANO[3])
    d.rectangle((17, 13, 23, 18), fill=AZUL[3])
    return im


def varal():
    im = Image.new("RGBA", (40, 28))
    d = ImageDraw.Draw(im)
    for x in (1, 36):
        d.rectangle((x, 0, x+2, 26), fill=MADEIRA[2])
    d.rectangle((3, 3, 36, 4), fill=MADEIRA[1])
    d.rectangle((6, 4, 12, 14), fill=AZUL[1])
    # Avental preso pela alça e alargado abaixo da cintura.
    d.rectangle((19, 4, 21, 8), fill=PANO[2])
    d.rectangle((17, 7, 23, 12), fill=PANO[4])
    d.rectangle((15, 12, 25, 21), fill=PANO[4])
    d.rectangle((28, 4, 33, 12), fill=AZUL[2])
    return im


def expositor():
    im = Image.new("RGBA", (34, 31))
    d = ImageDraw.Draw(im)
    d.rectangle((3, 11, 29, 25), fill=MADEIRA[1])
    for x in (7, 18):
        d.rectangle((x+4, 5, x+8, 7), fill=CORES["vegetacao"][4])
        d.rectangle((x, 7, x+8, 15), fill=CORES["acentos"][2])
    d.rectangle((2, 15, 30, 18), fill=MADEIRA[4])
    d.rectangle((4, 20, 28, 24), fill=MADEIRA[3])
    return im


if __name__ == "__main__":
    for nome, imagem, caixa in (
        ("mural_pedidos_mm49", mural(), (4, 1, 28, 31)),
        ("varal_lucia_mm49", varal(), (1, 0, 39, 27)),
        ("expositor_laranja_mm49", expositor(), (2, 5, 31, 26)),
    ):
        assert imagem.getbbox() == caixa
        arquivo = RAIZ / "tools/guias" / (nome + ".png")
        imagem.save(arquivo)
        print(nome, imagem.size, caixa, hashlib.sha256(arquivo.read_bytes()).hexdigest())
