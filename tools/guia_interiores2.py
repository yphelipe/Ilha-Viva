"""Gabaritos GEOMETRICOS autorais dos interiores do povoado (MM12-ID), cada um com PLANTA e circulacao proprias (celulas de 16 px, vista 3/4 frontal como interior_casa_d).
 - teo: casa de pescador 12x10 (192x160). Porta embaixo a ESQUERDA (x2..3,y9). Fogao+caldeirao no canto superior esquerdo, mesa de limpar peixe no centro-esquerda,
   beliche/cama a direita, redes e varas na parede, barril de sal e botas junto da porta. Circulacao em L: porta -> mesa -> fogao; cama fica isolada a direita.
 - oficina: marcenaria 15x10 (240x160). Porta embaixo a DIREITA (x11..12,y9). Bancada-ilha central (x4..9,y5..6), estante de tabuas na parede de fundo, torno/serra a esquerda,
   pilha de lenha e fogareiro a direita, mesa-escritorio com caderno de encomendas no canto superior direito. Circulacao em anel em volta da ilha.
python tools/guia_interiores2.py -> tools/guias/interior_teo_gabarito_v1.png, interior_oficina_gabarito_v1.png (imprime a implantacao em celulas)"""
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
te = lambda i: cor[("telhado", i)]
D = "#2c2327"; AZ = "#4f738e"; AZ3 = "#93c2d6"; VD = "#497e61"
T = 16

def base(w, h, parede_h, piso, parede):
    im = Image.new("RGBA", (w * T, h * T), D); d = ImageDraw.Draw(im)
    d.rectangle([8, parede_h * T, w * T - 9, h * T - 17], fill=piso)
    for y in range(parede_h * T, h * T - 16, 8):
        d.line([(8, y), (w * T - 9, y)], fill=m(2))
    d.rectangle([8, 8, w * T - 9, parede_h * T - 1], fill=parede)
    d.rectangle([8, parede_h * T - 8, w * T - 9, parede_h * T - 1], fill=m(1))
    return im, d

def barril(d, x, y, h=28):
    d.rectangle([x, y, x + 14, y + h], fill=m(2), outline=D); d.line([(x, y + 6), (x + 14, y + 6)], fill=pe(1)); d.line([(x, y + h - 6), (x + 14, y + h - 6)], fill=pe(1))

def teo():
    im, d = base(12, 10, 4, m(3), pe(2))
    for x in range(14, 180, 10): d.line([(x, 10), (x, 56)], fill=pe(1))          # parede de tabuas verticais
    d.rectangle([20, 14, 44, 36], fill=AZ3, outline=D); d.line([(32, 14), (32, 36)], fill=m(3))   # janela
    # fogao de pedra + caldeirao (x1..3,y2..3 -> px 16..63, 32..63)
    d.rectangle([16, 30, 63, 63], fill=pe(1), outline=D); d.rectangle([24, 40, 54, 60], fill=D); d.ellipse([28, 34, 50, 44], fill=pe(3), outline=D)
    # redes e varas penduradas na parede de fundo (x6..9)
    for x in range(104, 150, 8): d.line([(x, 14), (x, 50)], fill=pa(1))
    for y in range(18, 50, 8): d.line([(104, y), (146, y)], fill=pa(1))
    d.line([(160, 12), (176, 52)], fill=m(1)); d.line([(168, 12), (184, 52)], fill=m(1))
    # mesa de limpar peixe (x3..6,y5..6 -> px 48..111, 80..111) com peixes
    d.rectangle([48, 80, 111, 95], fill=m(4), outline=D); d.rectangle([48, 96, 111, 111], fill=m(1), outline=D)
    for x in (56, 76, 92): d.ellipse([x, 84, x + 12, 91], fill=AZ3, outline=D)
    # cama/beliche a direita (x9..11,y4..6 -> px 144..191, 64..111)
    d.rectangle([144, 64, 183, 111], fill=m(2), outline=D); d.rectangle([148, 68, 179, 90], fill=AZ, outline=D); d.rectangle([148, 92, 179, 107], fill=rb(1), outline=D)
    # barril de sal e botas junto da porta (x0..1,y7..8 ; porta x2..3,y9)
    barril(d, 16, 130, 24); d.rectangle([60, 140, 68, 154], fill=m(0), outline=D); d.rectangle([72, 140, 80, 154], fill=m(0), outline=D)
    d.rectangle([32, 144, 63, 159], fill=pa(1), outline=D)                      # tapete/saida x2..3,y9
    # cesto de iscas e caixa de aparelhos (x8..9,y8)
    d.rectangle([128, 124, 156, 143], fill=m(3), outline=D)
    return im

def oficina():
    im, d = base(15, 10, 4, m(3), rb(1))
    for x in (8, 112, 232): d.rectangle([x, 8, x + 7, 63], fill=m(2), outline=D)
    # estante de tabuas na parede de fundo (x1..6,y1..3)
    for y0 in (14, 34):
        d.rectangle([16, y0 + 12, 110, y0 + 15], fill=m(1), outline=D)
        for x in range(20, 106, 14): d.rectangle([x, y0, x + 12, y0 + 11], fill=m(4 - (x // 14) % 2), outline=m(0))
    # janela e quadro de ferramentas (x7..10)
    d.rectangle([128, 14, 152, 34], fill=AZ3, outline=D); d.line([(140, 14), (140, 34)], fill=m(3))
    for x in range(160, 206, 9): d.line([(x, 16), (x, 40)], fill=pe(2))        # ferramentas penduradas
    # mesa-escritorio com caderno (x12..14,y2..3 -> px 192..239, 32..63)
    d.rectangle([196, 36, 236, 52], fill=m(4), outline=D); d.rectangle([196, 52, 236, 63], fill=m(1), outline=D); d.rectangle([206, 38, 220, 46], fill=rb(2), outline=D)
    # torno/serra a esquerda (x0..2,y6..7 -> px 16..63, 96..127)
    d.rectangle([16, 100, 60, 126], fill=pe(1), outline=D); d.line([(20, 108), (56, 108)], fill=pe(3)); d.ellipse([24, 96, 44, 116], fill=pe(3), outline=D)
    # bancada-ilha central (x4..9,y5..6 -> px 64..159, 80..111)
    d.rectangle([64, 82, 159, 96], fill=m(4), outline=D); d.rectangle([64, 97, 159, 111], fill=m(1), outline=D)
    for x in range(72, 158, 20): d.line([(x, 98), (x, 110)], fill=m(0))
    d.rectangle([80, 74, 100, 82], fill=m(3), outline=D); d.rectangle([120, 76, 142, 82], fill=pe(2), outline=D)   # tabua e plaina
    # fogareiro + pilha de lenha a direita (x12..14,y6..8 -> px 192..239, 96..143)
    d.rectangle([200, 100, 228, 124], fill=pe(1), outline=D); d.rectangle([206, 108, 222, 124], fill=D)
    for i, y in enumerate((132, 140, 148)): d.rectangle([196, y, 236, y + 6], fill=m(2 + i % 2), outline=D)
    # serragem e tabuas no chao (x1..3,y8)
    d.rectangle([20, 136, 70, 142], fill=m(4), outline=D); d.rectangle([24, 146, 60, 152], fill=m(3), outline=D)
    d.rectangle([176, 144, 207, 159], fill=pa(1), outline=D)                    # tapete/saida x11..12,y9 (px 176..207)
    return im

if __name__ == "__main__":
    out = ROOT / "tools/guias"
    teo().save(out / "interior_teo_gabarito_v1.png"); oficina().save(out / "interior_oficina_gabarito_v1.png")
    print("teo 12x10: fogao x1..3 y2..3 | mesa x3..6 y5..6 | cama x9..11 y4..6 | barril x1 y8..9 | cesto x8..9 y7..8 | saida x2..3 y9")
    print("oficina 15x10: estante x1..6 y1..3 | escritorio x12..14 y2..3 | torno x1..3 y6..7 | bancada x4..9 y5..6 | fogareiro/lenha x12..14 y6..9 | saida x11..12 y9")
