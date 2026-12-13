"""Máscara frontal de calibre das laranjas para init_image, fora do jogo."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parents[1]
PALETA = RAIZ / "Obsidian/paleta_objetos_vegetacao_proposta.json"
CORES = {r["nome"]: r["cores"] for r in json.loads(PALETA.read_text())["rampas"]}
MADEIRA = CORES["madeira"][-5:]
FUROS = ((8, 4), (17, 6), (28, 8))


def calibrador():
    im = Image.new("RGBA", (38, 28))
    d = ImageDraw.Draw(im)
    # Dois montantes presos ao fundo do tampo. O painel fica em pé.
    for x in (4, 31):
        d.rectangle((x, 15, x+2, 22), fill=MADEIRA[1])
    d.rectangle((2, 5, 35, 16), fill=MADEIRA[4])
    d.rectangle((2, 16, 35, 16), fill=MADEIRA[1])
    # Bordas de corte em torno de três vãos reais, no mesmo eixo.
    for centro, diametro in FUROS:
        x = centro - diametro // 2
        y = 11 - diametro // 2
        d.ellipse((x-1, y-1, x+diametro, y+diametro), fill=MADEIRA[0])
        d.ellipse((x, y, x+diametro-1, y+diametro-1), fill=(0, 0, 0, 0))
    return im


if __name__ == "__main__":
    imagem = calibrador()
    alfa = imagem.getchannel("A")
    assert alfa.getbbox() == (2, 5, 36, 23) and {a for _, a in alfa.getcolors()} == {0, 255}
    # Recorte a (399,44), pé (416,62). Cesto cheio começa em y=54.
    for centro, diametro in FUROS:
        x = centro - diametro // 2
        assert 44 + 11 - 5 + diametro // 2 <= 54
        assert [alfa.getpixel((u, 11)) for u in range(x-1, x+diametro+1)] == [255]+[0]*diametro+[255]
    arquivo = RAIZ / "tools/guias/calibrador_mm49.png"
    imagem.save(arquivo)
    print(arquivo.stem, imagem.size, alfa.getbbox(), hashlib.sha256(arquivo.read_bytes()).hexdigest())
