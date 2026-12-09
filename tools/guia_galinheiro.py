"""Gabarito GEOMETRICO de autoria propria do galinheiro (composicao frontal: empena voltada ao jogador, duas aguas visiveis de cima, parede de tabuas).
So usa cores da paleta autoral de arquitetura. NAO e arte final nem copia de nada: serve de init_image para impedir a visao de canto/isometrica do gerador.
python tools/guia_galinheiro.py  ->  tools/guias/galinheiro_gabarito_v1.png"""
from PIL import Image, ImageDraw
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
doc = json.loads((ROOT / "Obsidian/paleta_arquitetura_proposta.json").read_text())
cor = {(c["rampa"], c["passo"]): c["hex"] for c in doc["cores"]}
W, H = 96, 104
im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
t = lambda i: cor[("telhado", i)]
m = lambda i: cor[("madeira", i)]
contorno = "#322f34"
# aguas do telhado: cumeeira vertical no centro, duas aguas em trapezio, a da esquerda na sombra, a da direita na luz
d.polygon([(48, 2), (48, 8), (6, 58), (2, 52)], fill=t(1))                      # agua esquerda (sombra)
d.polygon([(48, 2), (94, 52), (90, 58), (48, 8)], fill=t(3))                      # agua direita (luz)
d.polygon([(48, 8), (90, 58), (6, 58)], fill=t(2))                                # frente do telhado (beiral)
d.line([(48, 2), (48, 8)], fill=t(4), width=2)
d.line([(48, 8), (6, 58)], fill=contorno); d.line([(48, 8), (90, 58)], fill=contorno)
d.polygon([(48, 2), (94, 52), (90, 58), (48, 8)], outline=contorno)
d.polygon([(48, 2), (48, 8), (6, 58), (2, 52)], outline=contorno)
# parede frontal de tabuas verticais
d.rectangle([10, 58, 86, 100], fill=m(2), outline=contorno)
for x in range(14, 86, 6):
    d.line([(x, 59), (x, 99)], fill=m(1))
# janela de 4 vidros sob a cumeeira
d.rectangle([38, 62, 58, 78], fill=m(4), outline=contorno)
d.rectangle([41, 65, 55, 75], fill=cor[("acento", 2)] if ("acento", 2) in cor else "#6895b2")
d.line([(48, 65), (48, 75)], fill=m(4)); d.line([(41, 70), (55, 70)], fill=m(4))
# porta no canto inferior esquerdo + portinhola
d.rectangle([16, 76, 34, 100], fill=m(1), outline=contorno)
d.rectangle([22, 90, 30, 100], fill=m(3), outline=contorno)
# alicerce de pedra
d.rectangle([8, 99, 88, 103], fill=cor[("pedra", 2)], outline=contorno)
out = ROOT / "tools/guias/galinheiro_gabarito_v1.png"
out.parent.mkdir(exist_ok=True)
im.save(out)
print("gabarito:", out, im.size)
