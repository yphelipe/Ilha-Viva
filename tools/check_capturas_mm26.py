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
    # As duas placas opacas do HUD são de madeira em qualquer estação.
    # Tirar só sua área fixa da leitura térmica. A água continua em tela cheia.
    placas = np.zeros_like(quente)
    placas[8:124, 946:1094] = True  # relógio, 148 × 116
    placas[468:532, 350:820] = True  # ferramentas, 470 × 64
    cenario = quente & ~placas
    verde = (g > r + 15) & (g > b + 20) & ~placas
    return int(agua.sum()), int(cenario.sum()), int(quente.sum()), cenario, verde


if __name__ == '__main__':
    pasta = Path(sys.argv[1])
    for local in ('lago', 'lagoa', 'fonte', 'campo'):
        outono, inverno, primavera = [cobertura(pasta, local, e)
                                      for e in ('outono', 'inverno', 'degelo')]
        print(local, "água / quente no cenário / quente total", outono[:3], inverno[:3], primavera[:3])
        assert primavera[0] > 15000
        if local == 'fonte':
            assert inverno[0] > primavera[0]*0.75
        else:
            assert inverno[0] < primavera[0]*0.25
        assert outono[1] > 2*primavera[1], local
        # Exigir mudança nos mesmos pixels. Um aumento de tons quentes em
        # placas ou barras, sozinho, não prova o ciclo sazonal do terreno.
        transicao = int((primavera[4] & outono[3]).sum())
        assert transicao > 0.15 * outono[3].size, (local, transicao)
        print(local, "verde para quente", transicao)
