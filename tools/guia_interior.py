"""Gabarito GEOMETRICO autoral do interior da mercearia (MM12-1): sala 16x12 celulas (256x192 px), vista 3/4 frontal como interior_casa_d.
Implantacao decidida ANTES da geracao (celulas de 16 px): parede/estantes y0..3, balcao y=6 (x1..11) com a pilha de caixas/barris em x12..14 fechando o lado,
lojista atras do balcao em (7,5), cliente a frente (y>=7), saida com tapete em x7..9 y=11. So cores da paleta autoral de arquitetura.
python tools/guia_interior.py -> tools/guias/interior_mercearia_gabarito_v1.png"""
from PIL import Image, ImageDraw
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
doc = json.loads((ROOT / "Obsidian/paleta_arquitetura_proposta.json").read_text())
cor = {}
for c in doc["cores"]:
    cor.setdefault((c["rampa"], c["passo"]), c["hex"])
m = lambda i: cor[("madeira", i)]
pe = lambda i: cor[("pedra", i)]
pa = lambda i: cor[("palha", i)]
rb = lambda i: cor[("reboco", i)]
D = "#2c2327"
T = 16
im = Image.new("RGBA", (256, 192), D); d = ImageDraw.Draw(im)
# piso de tabuas (y 64..176)
d.rectangle([8, 64, 247, 175], fill=m(3))
for y in range(64, 176, 8):
    d.line([(8, y), (247, y)], fill=m(2))
for i, y in enumerate(range(64, 176, 8)):
    for x in range(8 + (i % 3) * 24, 248, 72):
        d.line([(x, y), (x, y + 7)], fill=m(2))
# parede de fundo (y 8..63): reboco + rodape de madeira + vigas
d.rectangle([8, 8, 247, 63], fill=rb(1))
d.rectangle([8, 56, 247, 63], fill=m(1))
for x in (8, 120, 240):
    d.rectangle([x, 8, x + 7, 63], fill=m(2), outline=D)
# estantes ao longo da parede (x 24..232, 2 prateleiras) com potes, sacos e latas
for y0 in (22, 40):
    d.rectangle([24, y0 + 10, 232, y0 + 13], fill=m(1), outline=D)
    for x in range(30, 230, 14):
        k = (x // 14 + y0) % 3
        if k == 0:
            d.rectangle([x, y0, x + 8, y0 + 9], fill=pa(2), outline=m(0))
        elif k == 1:
            d.ellipse([x, y0 + 1, x + 9, y0 + 9], fill=cor[("acento", 0)], outline=m(0))
        else:
            d.rectangle([x, y0 + 2, x + 7, y0 + 9], fill=m(3), outline=m(0))
d.rectangle([108, 10, 132, 20], fill="#93c2d6", outline=D)  # janelinha alta entre as estantes? (decor)
# balcao: y=6 -> px 96..111, x 1..11 -> px 16..191 ; tampo claro + frente de madeira escura
d.rectangle([16, 96, 191, 103], fill=m(4), outline=D)
d.rectangle([16, 104, 191, 119], fill=m(1), outline=D)
for x in range(24, 190, 24):
    d.line([(x, 106), (x, 118)], fill=m(0))
d.rectangle([150, 86, 162, 96], fill=pa(2), outline=D)      # balanca/registradora sobre o balcao
d.ellipse([60, 88, 70, 96], fill=m(3), outline=D)           # cesto no balcao
# pilha de caixas e barris que fecham o balcao (x 12..14 -> px 192..239, y 5..6)
d.rectangle([192, 80, 239, 111], fill=m(2), outline=D)
d.line([(192, 96), (239, 96)], fill=m(0)); d.line([(216, 80), (216, 111)], fill=m(0))
d.ellipse([196, 70, 214, 84], fill=m(3), outline=D)
# sacos de graos no canto esquerdo da loja (x 1..2, y 9..10) e barris a direita (x 13..14, y 9..10)
for (x0, y0) in ((16, 144), (36, 150), (16, 160)):
    d.ellipse([x0, y0, x0 + 16, y0 + 16], fill=pa(2), outline=D)
for x0 in (208, 224):
    d.rectangle([x0, 144, x0 + 14, 174], fill=m(2), outline=D); d.line([(x0, 152), (x0 + 14, 152)], fill=pe(1)); d.line([(x0, 166), (x0 + 14, 166)], fill=pe(1))
# tapete da porta (x 7..9, y 11 -> px 112..159, y 176..191)
d.rectangle([112, 176, 159, 191], fill=pa(1), outline=D)
for y in range(178, 190, 4):
    d.line([(114, y), (157, y)], fill=pa(2))
im.save(ROOT / "tools/guias/interior_mercearia_gabarito_v1.png")
print("interior mercearia 256x192: balcao y=6 x1..11; pilha x12..14 y5..6; sacos x1..2 y9..10; barris x13..14 y9..10; tapete/saida x7..9 y11")
