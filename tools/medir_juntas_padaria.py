"""Compara capturas integrais do salão na mesma câmera, sem modificar imagens."""
from pathlib import Path
from statistics import mean
from PIL import Image
import sys


def contraste(path):
    img = Image.open(path).convert("RGB")
    assert img.size == (576, 270)
    def valor(x, y):
        r, g, b = img.getpixel((x, y))
        return .2126*r + .7152*g + .0722*b
    # Três fiadas livres entre o expositor e a parede direita.
    return mean(abs(valor(x, y) - (valor(x, y-2)+valor(x, y+2))/2)
                for y in (164, 180, 196) for x in range(362, 426))


if __name__ == "__main__":
    base, novo = map(Path, sys.argv[1:])
    for avatar in ("feminino", "masculino"):
        for hora in ("dia", "noite"):
            foto = Path(avatar) / f"padaria_{hora}_1x.png"
            a, b = contraste(base/foto), contraste(novo/foto)
            print(avatar, hora, round(a, 2), round(b, 2))
            assert 0.35*a < b < 0.75*a
