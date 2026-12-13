"""Volumes de entrega de madeira para init_image. Não exportar no jogo."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parents[1]
PALETA = RAIZ / "Obsidian/paleta_objetos_vegetacao_proposta.json"
CORES = {r["nome"]: r["cores"] for r in json.loads(PALETA.read_text())["rampas"]}


def pranchas():
    madeira = CORES["madeira"][-5:]
    im = Image.new("RGBA", (38, 28))
    d = ImageDraw.Draw(im)
    # Duas travessas curtas sobre a plataforma existente, sem criar pés novos.
    for x in (5, 27):
        d.rectangle((x, 21, x+5, 24), fill=madeira[1])
    d.rectangle((1, 17, 36, 20), fill=madeira[2])
    d.rectangle((3, 13, 35, 16), fill=madeira[3])
    d.rectangle((2, 9, 33, 12), fill=madeira[4])
    d.rectangle((8, 9, 11, 20), fill=CORES["vegetacao"][1])
    # Martelo de carpintaria deitado no topo do feixe.
    d.polygon([(13, 10), (25, 4), (27, 6), (15, 12)], fill=madeira[1])
    d.polygon([(22, 4), (27, 3), (31, 9), (26, 11)], fill=CORES["agua_metal_frio"][1])
    return im


if __name__ == "__main__":
    imagem = pranchas()
    alfa = imagem.getchannel("A")
    assert alfa.getbbox() == (1, 3, 37, 25) and len(alfa.getcolors()) == 2
    arquivo = RAIZ / "tools/guias/cavalete_obra_mm49.png"
    imagem.save(arquivo)
    print(arquivo.stem, imagem.size, alfa.getbbox(), hashlib.sha256(arquivo.read_bytes()).hexdigest())
