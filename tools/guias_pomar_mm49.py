"""Volumes de entrada para PixFlux. As máscaras ficam fora do jogo."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parents[1]
PALETA = RAIZ / "Obsidian/paleta_objetos_vegetacao_proposta.json"
CORES = {r["nome"]: r["cores"] for r in json.loads(PALETA.read_text())["rampas"]}
MADEIRA = CORES["madeira"][-5:]
PALHA = CORES["palha_luz"]
FRUTO = CORES["acentos"][2]


def peneira():
    # Tampo de triagem, à esquerda do lote de duas laranjas.
    im = Image.new("RGBA", (36, 30))
    d = ImageDraw.Draw(im)
    d.ellipse((9, 12, 25, 18), fill=MADEIRA[1])
    d.ellipse((9, 10, 25, 16), fill=PALHA[2])
    d.ellipse((11, 11, 23, 15), fill=MADEIRA[2])
    d.ellipse((12, 12, 22, 15), fill=PALHA[1])
    return im


def cesto():
    # Três frutos na copa cheia. A cesta da bancada tem outra contagem.
    im = Image.new("RGBA", (36, 30))
    d = ImageDraw.Draw(im)
    for x in (6, 22):
        d.ellipse((x, 10, x+6, 15), outline=PALHA[1], width=2)
    d.ellipse((9, 11, 25, 17), fill=MADEIRA[0])
    for x, y in ((10, 10), (15, 7), (20, 10)):
        d.ellipse((x, y, x+4, y+4), fill=FRUTO)
    d.polygon([(9, 15), (25, 15), (23, 22), (11, 22)], fill=PALHA[0])
    d.rectangle((9, 15, 25, 16), fill=PALHA[2])
    return im


def escada():
    im = Image.new("RGBA", (28, 44))
    d = ImageDraw.Draw(im)
    # Cavalete dobrável. As pernas traseiras terminam acima das dianteiras.
    for x in (9, 16):
        d.rectangle((x, 3, x+2, 34), fill=MADEIRA[0])
    d.polygon([(9, 2), (11, 2), (5, 41), (3, 41)], fill=MADEIRA[2])
    d.polygon([(16, 2), (18, 2), (24, 41), (22, 41)], fill=MADEIRA[2])
    for y, x in ((8, 9), (15, 8), (22, 7), (29, 6), (36, 5)):
        d.rectangle((x, y, 27-x, y+2), fill=MADEIRA[3])
    d.rectangle((7, 1, 20, 4), fill=MADEIRA[1])
    for x in (5, 16):
        d.rectangle((x, 25, x+6, 26), fill=PALHA[2])
    return im


if __name__ == "__main__":
    for nome, imagem, caixa in (
        ("peneira_frutos_mm49", peneira(), (9, 10, 26, 19)),
        ("cesto_alcas_mm49", cesto(), (6, 7, 29, 23)),
        ("escada_poda_mm49", escada(), (3, 1, 25, 42)),
    ):
        alfa = imagem.getchannel("A")
        assert alfa.getbbox() == caixa and {a for _, a in alfa.getcolors()} == {0, 255}
        arquivo = RAIZ / "tools/guias" / (nome + ".png")
        imagem.save(arquivo)
        print(nome, imagem.size, caixa, hashlib.sha256(arquivo.read_bytes()).hexdigest())
