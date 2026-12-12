"""Regressão cromática ampla em gameplay a 1170x540. Não avalia mérito artístico."""
from pathlib import Path
import sys
import numpy as np
from PIL import Image


def cobertura(pasta, local, epoca):
    with Image.open(pasta / f'{local}_{epoca}.png') as foto:
        assert foto.size == (1170, 540), foto.size
        r, g, b = np.asarray(foto.convert('RGB'), dtype=np.int16).transpose(2, 0, 1)
    agua = (b > r+70) & (g > r+40) & (r < 75)
    quente = (r > g+20) & (g > b+42)
    return int(agua.sum()), int(quente.sum())


if __name__ == '__main__':
    pasta = Path(sys.argv[1])
    for local in ('lago', 'lagoa', 'fonte', 'campo'):
        outono, inverno, primavera = [cobertura(pasta, local, e)
                                      for e in ('outono', 'inverno', 'degelo')]
        print(local, outono, inverno, primavera)
        assert primavera[0] > 15000
        if local == 'fonte':
            assert inverno[0] > primavera[0]*0.75
        else:
            assert inverno[0] < primavera[0]*0.25
        assert outono[1] > 2*primavera[1]
