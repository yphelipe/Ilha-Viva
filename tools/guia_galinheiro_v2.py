"""Gabarito GEOMETRICO v2 do galinheiro (MM08-B, adendo do Jarbas): fachada LONGITUDINAL como a casa_d (telhado = faixa de telhas escamadas voltada ao jogador, cumeeira e
beiral horizontais, parede de toras com pontas nos cantos, porta humana e portinhola das aves em posicoes decididas ANTES da geracao). So cores da paleta autoral de arquitetura;
autoral, sem Stardew. Serve de init_image (forca ~90). Escala: 1.0 = 128x104 (largura da casa_d); 0.75 = 96x78 (coop ~0.9 da largura da casa, como o Stardew).
python tools/guia_galinheiro_v2.py [escala]  ->  tools/guias/galinheiro_gabarito_v2.png (1.0) ou galinheiro_gabarito_v2_<largura>.png"""
from PIL import Image, ImageDraw
import json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
doc = json.loads((ROOT / "Obsidian/paleta_arquitetura_proposta.json").read_text())
cor = {(c["rampa"], c["passo"]): c["hex"] for c in doc["cores"]}
m = lambda i: cor[("madeira", i)]
pe = lambda i: cor[("pedra", i)]
D = "#2c2327"
S = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0
W, H = round(128 * S), round(104 * S)
r = lambda v: int(round(v * S))
im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
def rect(x0, y0, x1, y1, **kw): d.rectangle([r(x0), r(y0), r(x1), r(y1)], **kw)
# telhado: faixa frontal em MADEIRA ESCURA, escamas pequenas deslocadas (luz no canto superior esquerdo)
rect(6, 10, 122, 52, fill=m(1), outline=D)
lw, lh = max(r(7), 4), max(r(4), 3)
for i, y in enumerate(range(r(14), r(53), lh)):
    for x in range(r(6) + (i % 2) * (lw // 2), r(117), lw):
        d.arc([x, y - lh, x + lw, y + lh - 1], 0, 180, fill=m(0))
        d.line([(x + 1, y - 1), (x + lw // 2, y - 1)], fill=m(2))
rect(6, 7, 122, 11, fill=m(2), outline=D)                             # cumeeira
rect(5, 50, 123, 55, fill=m(0), outline=D)                            # beiral + sombra
# parede frontal de TORAS horizontais, pontas de tora nos cantos
rect(12, 56, 116, 97, fill=m(2), outline=D)
for y in range(r(61), r(97), max(r(6), 3)):
    d.line([(r(13), y), (r(115), y)], fill=m(1)); d.line([(r(13), y + 1), (r(115), y + 1)], fill=m(3))
for x in (12, 111):
    for y in range(r(57), r(97), max(r(6), 3)): d.ellipse([r(x), y, r(x) + max(r(5), 3), y + max(r(5), 3)], fill=m(3), outline=m(0))
# porta humana (esquerda) x 22..40 -> centro 31*S
rect(22, 64, 40, 97, fill=m(1), outline=D); rect(25, 68, 37, 94, outline=m(3))
# janela x 56..72
rect(56, 66, 72, 80, fill=cor.get(("acento", 2), "#6895b2"), outline=D); rect(55, 65, 73, 81, outline=m(4))
d.line([(r(64), r(66)), (r(64), r(80))], fill=m(4)); d.line([(r(56), r(73)), (r(72), r(73))], fill=m(4))
# portinhola das aves (direita): PEQUENA (pop-hole ~ 1/3 da altura da porta humana) rente ao chao + rampa com travessas
rect(90, 85, 102, 97, fill=m(0), outline=D); rect(88, 83, 104, 99, outline=m(3))
d.polygon([(r(84), r(102)), (r(108), r(102)), (r(103), r(97)), (r(89), r(97))], fill=m(2), outline=D)
for x in range(r(88), r(106), max(r(5), 3)): d.line([(x, r(98)), (x - 1, r(101))], fill=m(0))
# alicerce de pedra
rect(10, 97, 118, 101, fill=pe(2), outline=D)
nome = "galinheiro_gabarito_v2.png" if S == 1.0 else f"galinheiro_gabarito_v2_{W}.png"
out = ROOT / "tools/guias" / nome
im.save(out); print("gabarito:", out, im.size, f"| porta humana x={r(22)}..{r(40)} (centro {r(31)}) | portinhola x={r(90)}..{r(102)} | base y={r(101)}")
