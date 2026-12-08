"""Mapeamento de grama PixelLab sem ruído acrescentado pelo compositor.

Usa luminância absoluta para não variar a cor conforme a região ou o recorte.
Preserva a textura espacial: cada pixel depende da própria cor, não de vizinhos.
"""
import numpy as np

# O tile puro de primavera grama_caminho16 tem mediana de luminância ~0.678.
# Uma faixa mais larga que a variação do tile evita esticar microdetalhes
# até os extremos de sombra e luz. Manter a mesma curva em todas as regiões.
GRASS_MID_LUMA = 0.68
GRASS_LUMA_SPAN = 0.46


def grass_tone(luminance):
    """Coordenada 0..1 da rampa sazonal; monotônica, local e determinística."""
    return np.clip(0.5 + (luminance - GRASS_MID_LUMA) / GRASS_LUMA_SPAN, 0.0, 1.0)
