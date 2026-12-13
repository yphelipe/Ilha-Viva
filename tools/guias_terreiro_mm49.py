"""Gabaritos geométricos de init_image da MM49, fora do catálogo do jogo."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parents[1]
PALETA = RAIZ / "Obsidian/paleta_objetos_vegetacao_proposta.json"
CORES = {r["nome"]: r["cores"] for r in json.loads(PALETA.read_text())["rampas"]}
MADEIRA = CORES["madeira"][-5:]
PALHA = CORES["palha_luz"]
VERDE = CORES["vegetacao"]


def bomba():
    im = Image.new("RGBA", (28, 40))
    d = ImageDraw.Draw(im)
    # Eixo de ferro, alavanca à direita e boca voltada para baixo à esquerda.
    d.rectangle((11, 5, 16, 36), fill=VERDE[2])
    d.polygon([(13, 1), (19, 2), (23, 5), (26, 14), (24, 15),
               (21, 7), (17, 5), (13, 5)], fill=VERDE[0])
    d.rectangle((9, 5, 18, 18), fill=VERDE[1])
    d.rectangle((1, 12, 10, 15), fill=VERDE[1])
    d.rectangle((1, 15, 4, 19), fill=VERDE[1])
    d.rectangle((9, 18, 18, 19), fill=PALHA[1])
    d.polygon([(11, 32), (16, 32), (20, 36), (7, 36)], fill=VERDE[1])
    d.rectangle((6, 36, 21, 38), fill=PALHA[1])
    return im


def garfo():
    im = Image.new("RGBA", (24, 44))
    d = ImageDraw.Draw(im)
    d.rectangle((10, 14, 13, 42), fill=MADEIRA[2])
    for x in (3, 11, 19):
        d.rectangle((x, 1, x+1, 12), fill=PALHA[1])
    d.polygon([(3, 12), (20, 12), (14, 17), (9, 17)], fill=PALHA[1])
    d.polygon([(4, 10), (9, 11), (15, 8), (18, 12), (11, 14), (6, 13)],
              fill=PALHA[3])
    d.rectangle((9, 37, 14, 42), fill=MADEIRA[1])
    return im


def sino():
    im = Image.new("RGBA", (32, 32))
    d = ImageDraw.Draw(im)
    d.ellipse((13, 7, 18, 12), outline=PALHA[2], width=2)
    d.polygon([(12, 11), (19, 11), (21, 14), (22, 19), (24, 21),
               (7, 21), (9, 19), (10, 14)], fill=PALHA[1])
    d.rectangle((10, 16, 21, 16), fill=VERDE[2])
    d.rectangle((7, 21, 24, 22), fill=MADEIRA[1])
    d.rectangle((14, 22, 17, 24), fill=PALHA[2])
    return im


if __name__ == "__main__":
    for nome, imagem, caixa in (
        ("bomba_gotejo_mm49", bomba(), (1, 1, 27, 39)),
        ("garfo_cama_mm49", garfo(), (3, 1, 21, 43)),
        ("sino_venda_mm49", sino(), (7, 7, 25, 25)),
    ):
        alfa = imagem.getchannel("A")
        assert alfa.getbbox() == caixa and len(alfa.getcolors()) == 2
        arquivo = RAIZ / "tools/guias" / (nome + ".png")
        imagem.save(arquivo)
        print(nome, imagem.size, caixa, hashlib.sha256(arquivo.read_bytes()).hexdigest())
