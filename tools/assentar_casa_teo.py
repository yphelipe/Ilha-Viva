#!/usr/bin/env python3
"""M04 (adendo 2): assenta a casa do Teo no chão, sem criar pixel novo.

Parte do desenho aprovado `fachada_casa_teo_p21.png` (108x95) e produz o derivado
`fachada_casa_teo_p21_chao.png`: remove as palafitas, o vão sob a casa e os degraus
da escada elevada cortando a base no friso da soleira, e apaga o corrimão
diagonal que cruzava a parede esquerda repetindo, em cada linha, o pixel
vizinho da própria parede (as juntas das tábuas são horizontais, então a
textura se mantém). Telhado, fachada, porta, janelas e anexo de redes ficam
exatamente como foram aprovados. Origem 100% PixelLab (derivado por recorte;
custo já registrado na origem). Uso: python3 tools/assentar_casa_teo.py
"""
import hashlib, os, sys
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORIGEM = os.path.join(RAIZ, "godot/art/sprites/fachada_casa_teo_p21.png")
DESTINO = os.path.join(RAIZ, "godot/art/sprites/fachada_casa_teo_p21_chao.png")
ALTURA = int(os.environ.get("TEO_ALTURA", "76"))   # linhas mantidas (0..ALTURA-1)
LIMITE_PAREDE_X = 4                                # x < 4 é contorno da parede esquerda
LIMITE_PORTA_X = 28                                # x >= 28 é o batente da porta: intocado
CENTRO_X = 23                                      # x >= 23: parede central; x < 23: ala esquerda
FAIXA_TABUA = (44, 12)                             # linhas limpas da parede central e seu período

def mascara_corrimao(w, h):
    """Corrimão e newel: banda de ~3 px em torno da diagonal (28,58)->(9,77)."""
    m = set()
    for y in range(58, h):
        xc = 28 - (y - 58)
        for x in range(xc - 3, xc + 4):
            if LIMITE_PAREDE_X <= x < LIMITE_PORTA_X:
                m.add((x, y))
    # newel vertical junto ao batente da porta
    for y in range(60, 72):
        for x in range(CENTRO_X, LIMITE_PORTA_X):
            m.add((x, y))
    return m


def main():
    im = Image.open(ORIGEM).convert("RGBA")
    w, _ = im.size
    base = im.crop((0, 0, w, ALTURA))
    px = base.load()
    mask = mascara_corrimao(w, ALTURA)
    for (x, y) in sorted(mask, key=lambda p: (p[1], p[0])):
        if x >= CENTRO_X:
            # parede central: repete a faixa limpa de tábuas logo acima do corrimão
            px[x, y] = px[x, FAIXA_TABUA[0] + (y - FAIXA_TABUA[0]) % FAIXA_TABUA[1]]
            continue
        xs = x
        while xs >= LIMITE_PAREDE_X and (xs, y) in mask:
            xs -= 1
        if xs >= LIMITE_PAREDE_X:
            px[x, y] = px[xs, y]
    base.save(DESTINO)
    h = hashlib.sha256(open(DESTINO, "rb").read()).hexdigest()
    print("OK", DESTINO, base.size, h)


if __name__ == "__main__":
    sys.exit(main())
