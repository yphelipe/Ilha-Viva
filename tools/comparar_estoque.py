"""Confere o par 1b41ae87 x b0497613 sem transformar os PNGs.

Use quatro diretórios com feminino.log, masculino.log e subpastas por avatar,
respectivamente de vistas_soleiras (antes, depois) e vistas_varal (antes, depois).
"""
from pathlib import Path
import sys

from PIL import Image, ImageChops
from comparar_soleiras import indexar, HORAS, POSES, SALAS


def estados(raiz, avatar):
    linhas = (raiz / (avatar + ".log")).read_text().splitlines()
    assert not any("ERROR:" in linha for linha in linhas)
    assert f"FIBRAS_OK {avatar} 4 3" in linhas
    quadros = [linha.split(" ", 2)[1:] for linha in linhas if linha.startswith("VARAL ")]
    assert len(quadros) == len(dict(quadros)) == 6
    return dict(quadros)


def diferenca(antes, depois, avatar, nome, zoom):
    with Image.open(antes / avatar / nome) as a, Image.open(depois / avatar / nome) as b:
        assert a.size == b.size == (576*zoom, 270*zoom), nome
        return ImageChops.difference(a.convert("RGB"), b.convert("RGB")).getbbox()


def conferir(antes, depois, inicial, final):
    for avatar in ("feminino", "masculino"):
        fixas = indexar(antes, avatar)
        assert fixas == indexar(depois, avatar), "Divergência de sala, hora, avatar ou câmera"
        dinamicas = estados(inicial, avatar)
        assert dinamicas == estados(final, avatar), "O dia, a hora, o pé ou a câmera divergiu"
        for hora, minuto in zip(HORAS, ("720.0", "1260.0")):
            for sala in SALAS:
                for pose in POSES:
                    for zoom in (1, 2):
                        nome = f"{sala}_{pose}_{hora}_{zoom}x.png"
                        assert minuto in fixas[nome].split()
                        caixa = diferenca(antes, depois, avatar, nome, zoom)
                        # Na rua há animações independentes. Nos postos a 1×,
                        # as outras quatro salas devem ser idênticas à base.
                        if pose == "posto" and zoom == 1:
                            mudou = sala in ("teo", "remendos", "mercearia", "secagem")
                            assert bool(caixa) == mudou, nome
                            if mudou:
                                assert caixa[1] > 32 and caixa[3] <= 224, (nome, caixa)
            for fase, dia in (("vazio", 1), ("umido", 1), ("pronto", 2)):
                nome = f"varal_{fase}_{hora}.png"
                assert dinamicas[nome].split()[:2] == [str(dia), minuto]
                assert diferenca(inicial, final, avatar, nome, 1)
        print("PARES_OK", avatar, len(fixas), "fixos", len(dinamicas), "de simulação")


if __name__ == "__main__":
    conferir(*map(Path, sys.argv[1:]))
