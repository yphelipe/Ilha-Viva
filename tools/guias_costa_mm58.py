"""Volumes planos de entrada PixFlux. Não são pixels de jogo."""
from pathlib import Path
from PIL import Image, ImageDraw
from guias_cafe_mm49 import CORES


def guia(nome):
    m, p = CORES["madeira"], CORES["pedra_metal"]
    if nome == "banco_mirante_mm58":
        im = Image.new("RGBA", (80, 48))
        d = ImageDraw.Draw(im)
        for x in (25, 51):
            d.rectangle((x, 12, x+3, 35), fill=m[4])
        d.rectangle((23, 13, 56, 19), fill=m[6])
        d.rectangle((22, 22, 57, 26), fill=m[7])
        d.rectangle((22, 27, 57, 29), fill=m[5])
    elif nome == "rocha_mare_mm58":
        im = Image.new("RGBA", (64, 48))
        d = ImageDraw.Draw(im)
        d.polygon([(19,31),(20,15),(27,8),(36,9),(42,17),(44,33)],fill=p[2])
        d.ellipse((12,21,31,38), fill=p[1])
        d.ellipse((33,25,52,39), fill=p[0])
    elif nome == "rede_boias_ponta_mm58":
        im = Image.new("RGBA", (96, 64))
        d = ImageDraw.Draw(im)
        for x in (27,65):
            d.rectangle((x, 17, x+3, 46), fill=m[5])
        d.polygon([(31,21),(47,25),(64,21),(64,36),(47,42),(31,36)],fill=CORES["vegetacao"][1])
        for x,y in [(34,21),(47,24),(60,21)]:
            d.ellipse((x-2,y-2,x+2,y+2),fill=m[7])
    elif nome == "taboa_ponta_mm58":
        im = Image.new("RGBA", (32, 48))
        d = ImageDraw.Draw(im)
        for x,y in [(4,20),(11,11),(19,14),(27,19)]:
            d.polygon([(13,36),(x,y),(18,36)], fill=CORES["vegetacao"][4])
        for x,y in [(11,11),(19,14)]:
            d.rectangle((x-1,y-2,x+1,y+4), fill=m[4])
        d.ellipse((7,33,24,36),fill=CORES["vegetacao"][2])
    else:
        raise ValueError(nome)
    return im


if __name__ == "__main__":
    from mm58_pixellab_produzir import ENSAIOS
    for rid in ENSAIOS[2:]:
        guia(rid).save(Path(__file__).parent / "guias" / (rid + ".png"))
