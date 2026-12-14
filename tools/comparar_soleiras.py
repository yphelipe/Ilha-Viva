"""Verifica os pares capturados por vistas_soleiras.gd, sem editar os quadros."""
from pathlib import Path
import sys
from statistics import mean
from PIL import Image

SALAS = "padaria moinho oficina teo remendos mercearia secagem trancado".split()
POSES = ("posto", "entrada", "fora")
HORAS = ("dia", "noite")


def indexar(raiz, avatar):
    linhas = (raiz / (avatar+".log")).read_text().splitlines()
    assert not any("ERROR:" in linha for linha in linhas)
    assert "PORTAS_OK " + avatar in linhas
    vistas = [linha.split(" ", 2)[1:] for linha in linhas if linha.startswith("LIMIAR ")]
    assert len(vistas) == len(dict(vistas)) == 96
    return dict(vistas)


def luminancia(im):
    rgb = im.convert("RGB")
    pixels = rgb.get_flattened_data() if hasattr(rgb, "get_flattened_data") else rgb.getdata()
    return [r*.2126 + g*.7152 + b*.0722 for r, g, b in pixels]


def medir(sala, im):
    if sala == "padaria":
        return mean(luminancia(im.crop((315,50,336,65))))
    # Variação entre fileiras de pixels no trecho livre de pedra.
    piso = luminancia(im.crop((218,172,321,194)))
    return mean(abs(a-b) for a,b in zip(piso, piso[103:]))


def comparar(antes, depois):
    for avatar in ("feminino", "masculino"):
        base = indexar(antes, avatar)
        assert base == indexar(depois, avatar), "posição, hora, local ou câmera divergiu"
        for sala in SALAS:
            for pose in POSES:
                for turno in HORAS:
                    for zoom in (1, 2):
                        nome = f"{sala}_{pose}_{turno}_{zoom}x.png"
                        assert ("720.0" if turno=="dia" else "1260.0") in base[nome].split()
                        valores = []
                        for pasta in (antes, depois):
                            arquivo = pasta / avatar / nome
                            with Image.open(arquivo) as im:
                                assert im.size == (576*zoom, 270*zoom)
                                if sala in ("padaria","oficina") and pose=="posto" and zoom==1:
                                    valores.append(medir(sala,im))
                        if valores:
                            print(avatar, sala, turno, *[round(x,2) for x in valores])
                            assert 0.25*valores[0] < valores[1] < .95*valores[0]
        print("PARES_OK",avatar,len(base))


if __name__ == "__main__":
    comparar(*map(Path, sys.argv[1:]))
