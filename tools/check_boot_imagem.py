"""Gate de evidencia visual de boot: dimensoes paisagem e diversidade minima de pixels.
Detecta tela preta/uniforme, nao aprova qualidade artistica.
"""
from pathlib import Path
import sys
from PIL import Image

p = Path(sys.argv[1])
with Image.open(p) as img:
    im = img.convert("RGB")
    w, h = im.size
    # Excluir bordas e barras do sistema; amostra central preserva a tela de criacao.
    c = im.crop((w // 10, h // 10, 9*w // 10, 9*h // 10)).resize((160, 90))
    px = list(c.getdata())
    nao_escuros = sum(max(v) >= 40 for v in px) / len(px)
    cores = len({tuple(x // 16 for x in v) for v in px})
    print(f"BOOT_IMAGEM {w}x{h} cores_quantizadas={cores} nao_escuros={nao_escuros:.3f}")
    if w <= h or cores < 70 or nao_escuros < 0.10:
        raise SystemExit("BOOT_IMAGEM_FALHA: tela escura, com pouca diversidade de cores ou fora de paisagem")
print("BOOT_IMAGEM_OK")
