"""Gabaritos GEOMETRICOS autorais (MM17-H1) dos interiores da ESTUFA (14x10, 224x160) e do CELEIRO (15x10, 240x160). Celulas de 16 px, vista 3/4 frontal como interior_casa_d.
 - estufa: parede de fundo envidracada (moldura branca, vidros claros), prateleira de mudas; canteiros de terra elevados a esquerda (x1..4,y5..7) e a direita (x9..12,y5..7);
   corredor de tijolo ao centro (x6..7) ate a porta (y9, x6..7); bancada de vasos atras a esquerda e barril de agua atras a direita.
 - celeiro: parede de tabuas com janela alta; caixa de racao (silo) a esquerda (x1..3,y4..6); fardos de palha e caixotes a direita (x10..13,y4..6); ferramentas na parede;
   corredor central livre (x5..9) ate o portao duplo (y9, x7..8).
python tools/guia_interiores_h1.py -> tools/guias/interior_estufa_gabarito_v1.png, interior_celeiro_gabarito_v1.png"""
from pathlib import Path
from PIL import Image, ImageDraw
import json
ROOT = Path(__file__).resolve().parents[1]
doc = json.loads((ROOT / "Obsidian/paleta_arquitetura_proposta.json").read_text())
cor = {}
for c in doc["cores"]:
    cor.setdefault((c["rampa"], c["passo"]), c["hex"])
m = lambda i: cor[("madeira", i)]
pe = lambda i: cor[("pedra", i)]
pa = lambda i: cor[("palha", i)]
rb = lambda i: cor[("reboco", i)]
D = "#2c2327"; AZ = "#4f738e"; AZ3 = "#93c2d6"; VD = "#497e61"; TERRA = "#6b4a37"; TERRA2 = "#4f3629"
T = 16

def base(w, h, parede_h, piso, parede):
    im = Image.new("RGBA", (w * T, h * T), D); d = ImageDraw.Draw(im)
    d.rectangle([8, parede_h * T, w * T - 9, h * T - 17], fill=piso)
    for y in range(parede_h * T, h * T - 16, 8):
        d.line([(8, y), (w * T - 9, y)], fill=m(2))
    d.rectangle([8, 8, w * T - 9, parede_h * T - 1], fill=parede)
    d.rectangle([8, parede_h * T - 8, w * T - 9, parede_h * T - 1], fill=m(1))
    return im, d

def estufa():
    im, d = base(14, 10, 4, pe(2), AZ3)
    for x in range(8, 215, 26):                                     # montantes brancos da parede envidracada
        d.rectangle([x, 8, x + 3, 55], fill=rb(1), outline=D)
    d.line([(8, 30), (215, 30)], fill=rb(1), width=3)
    d.rectangle([24, 36, 96, 46], fill=m(3), outline=D)             # prateleira de mudas atras
    for x in range(28, 94, 12): d.rectangle([x, 28, x + 7, 36], fill=VD, outline=D)
    # corredor de tijolo ao centro (x6..7) com juntas
    d.rectangle([96, 64, 127, 143], fill=pe(3))
    for y in range(64, 144, 8): d.line([(96, y), (127, y)], fill=pe(1))
    # canteiros elevados de terra: esquerda (x1..4,y5..7) e direita (x9..12,y5..7)
    for x0 in (16, 144):
        d.rectangle([x0, 80, x0 + 63, 127], fill=m(2), outline=D)
        d.rectangle([x0 + 4, 84, x0 + 59, 123], fill=TERRA, outline=TERRA2)
        for x in range(x0 + 10, x0 + 58, 14): d.ellipse([x, 98, x + 8, 106], fill=TERRA2)
    # bancada de vasos atras a esquerda (x1..3,y4) e barril de agua atras a direita (x12,y4)
    d.rectangle([16, 64, 63, 75], fill=m(4), outline=D)
    for x in (22, 38, 52): d.rectangle([x, 56, x + 8, 64], fill=m(1), outline=D)
    d.rectangle([192, 58, 208, 78], fill=m(2), outline=D); d.line([(192, 66), (208, 66)], fill=pe(1)); d.ellipse([192, 56, 208, 62], fill=AZ, outline=D)
    d.rectangle([96, 144, 127, 159], fill=pa(1), outline=D)         # tapete/porta x6..7,y9
    return im

def celeiro():
    im, d = base(15, 10, 4, m(3), m(2))
    for x in range(14, 232, 12): d.line([(x, 10), (x, 62)], fill=m(1))     # parede de tabuas verticais
    d.rectangle([104, 12, 136, 40], fill=AZ3, outline=D); d.line([(120, 12), (120, 40)], fill=m(3))   # janela alta
    for x in range(28, 90, 12): d.line([(x, 14), (x, 50)], fill=pe(2))     # ferramentas penduradas
    d.rectangle([176, 20, 224, 40], fill=pa(2), outline=D)                  # palha empilhada no fundo
    # caixa de racao (silo) a esquerda (x1..3,y4..6 -> px 16..63, 64..111)
    d.rectangle([16, 66, 63, 111], fill=m(4), outline=D); d.rectangle([20, 70, 59, 86], fill=pa(1), outline=D); d.line([(16, 92), (63, 92)], fill=m(1))
    # fardos de palha e caixotes a direita (x10..13,y4..6)
    for x0, y0 in ((160, 66), (192, 66), (176, 90)): d.rectangle([x0, y0, x0 + 27, y0 + 21], fill=pa(2), outline=D); d.line([(x0 + 9, y0), (x0 + 9, y0 + 21)], fill=pa(0))
    d.rectangle([160, 114, 207, 127], fill=m(1), outline=D)
    # barris junto a parede esquerda (x1,y8)
    d.rectangle([16, 128, 40, 150], fill=m(2), outline=D); d.line([(16, 134), (40, 134)], fill=pe(1)); d.line([(16, 144), (40, 144)], fill=pe(1))
    d.rectangle([112, 144, 143, 159], fill=pa(1), outline=D)                # portao x7..8,y9
    return im

if __name__ == "__main__":
    out = ROOT / "tools/guias"
    estufa().save(out / "interior_estufa_gabarito_v1.png"); celeiro().save(out / "interior_celeiro_gabarito_v1.png")
    print("estufa 14x10: canteiros x1..4 e x9..12 y5..7 | corredor x6..7 | bancada x1..3 y4 | barril x12 y4 | porta x6..7 y9")
    print("celeiro 15x10: caixa de racao x1..3 y4..6 | fardos/caixotes x10..13 y4..8 | barris x1 y8 | portao x7..8 y9")
