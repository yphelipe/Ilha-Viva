"""Geometria de entrada do PixFlux. Nunca usar a máscara como arte de jogo."""
from pathlib import Path
from PIL import Image, ImageDraw
from guias_cafe_mm49 import CORES


def guia():
    # Janela de produção 48×64. O pé e o tampo ocupam só a régua da placa.
    im = Image.new("RGBA", (48, 64))
    d = ImageDraw.Draw(im)
    madeira = CORES["madeira"]
    d.rectangle((22, 19, 25, 45), fill=madeira[2])
    d.rectangle((13, 20, 34, 33), fill=madeira[-3])
    d.rectangle((13, 20, 34, 21), fill=madeira[-2])
    d.polygon([(17,26),(26,26),(26,24),(30,27),(26,30),(26,28),(17,28)], fill=madeira[0])
    return im


if __name__ == "__main__":
    guia().save(Path(__file__).parent / "guias/placa_ponta_mm58.png")
