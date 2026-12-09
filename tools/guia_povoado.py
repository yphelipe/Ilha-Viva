"""Gabaritos GEOMETRICOS autorais do povoado (MM12-1): mercearia (128x104) e casa do Teo (96x80). Mesma linguagem da casa_d: fachada LONGITUDINAL frontal
(cumeeira/beiral horizontais, telhado = faixa de telhas), contorno escuro unico, luz no canto superior esquerdo. So cores da paleta autoral de arquitetura
(Obsidian/paleta_arquitetura_proposta.json); autoral, sem Stardew. Portas, janelas, balcao e letreiro sao decididos AQUI, antes da geracao (init_image forca ~90).
python tools/guia_povoado.py  ->  tools/guias/mercearia_gabarito_v2.png, tools/guias/casa_teo_gabarito_v1.png (e imprime as posicoes em px)"""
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
te = lambda i: cor[("telhado", i)]
rb = lambda i: cor[("reboco", i)]
pa = lambda i: cor[("palha", i)]
AZUL, AZUL2, AZUL3, VERDE = "#4f738e", "#364764", "#93c2d6", "#497e61"
D = "#2c2327"

def escamas(d, x0, y0, x1, y1, rampa, lw=7, lh=4):   # lw/lh menores = telhas finas (v2: 5x3)
    d.rectangle([x0, y0, x1, y1], fill=rampa(1), outline=D)
    for i, y in enumerate(range(y0 + 4, y1 + 1, lh)):
        for x in range(x0 + (i % 2) * (lw // 2), x1 - 1, lw):
            d.arc([x, y - lh, x + lw, y + lh - 1], 0, 180, fill=rampa(0))
            d.line([(x + 1, y - 1), (x + lw // 2, y - 1)], fill=rampa(2))

def toras(d, x0, y0, x1, y1, passo=6):
    d.rectangle([x0, y0, x1, y1], fill=m(2), outline=D)
    for y in range(y0 + 5, y1, passo):
        d.line([(x0 + 1, y), (x1 - 1, y)], fill=m(1)); d.line([(x0 + 1, y + 1), (x1 - 1, y + 1)], fill=m(3))

def mercearia():
    W, H = 128, 104
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    escamas(d, 4, 12, 123, 46, lambda i: m(i), lw=5, lh=3)                                   # telhado largo de madeira escura
    d.rectangle([4, 8, 123, 12], fill=m(2), outline=D)                          # cumeeira
    d.rectangle([3, 44, 124, 49], fill=m(0), outline=D)                         # beiral
    d.rectangle([8, 50, 119, 97], fill=rb(1), outline=D)                        # parede de reboco claro
    for x in (8, 60, 112):                                                      # esteios de madeira (enxaimel)
        d.rectangle([x, 50, x + 6, 97], fill=m(2), outline=D); d.line([(x + 1, 51), (x + 1, 96)], fill=m(3))
    d.line([(15, 52), (111, 52)], fill=m(1)); d.line([(15, 53), (111, 53)], fill=rb(2))
    # vitrine (esquerda) x 16..56, y 62..90 com toldo listrado
    d.rectangle([16, 64, 56, 92], fill=cor.get(("acento", 0), AZUL3), outline=D)
    d.rectangle([18, 66, 54, 90], fill=AZUL3, outline=m(0))
    d.line([(36, 66), (36, 90)], fill=m(1)); d.line([(18, 78), (54, 78)], fill=m(1))
    for x in range(20, 52, 8):                                                  # mercadorias na vitrine (potes e sacos)
        d.rectangle([x, 70, x + 4, 77], fill=pa(2), outline=m(0)); d.rectangle([x, 82, x + 5, 89], fill=m(3), outline=m(0))
    d.rectangle([14, 90, 58, 95], fill=m(1), outline=D)                         # parapeito/balcao externo
    for i, x in enumerate(range(12, 62, 7)):                                    # toldo (azul e creme)
        d.polygon([(x, 56), (x + 7, 56), (x + 8, 66), (x - 1, 66)], fill=AZUL if i % 2 == 0 else rb(2), outline=D)
    d.rectangle([11, 54, 61, 57], fill=m(1), outline=D)
    # porta (direita) x 84..104, y 66..97 + degrau
    d.rectangle([84, 66, 104, 97], fill=m(1), outline=D); d.rectangle([87, 70, 101, 94], outline=m(3))
    d.rectangle([89, 72, 99, 82], fill=AZUL3, outline=m(0))                     # vidro da porta
    d.rectangle([82, 96, 106, 100], fill=pe(2), outline=D)
    # letreiro pendurado (acima da porta, preso ao beiral): tabua de palha com saco/cesto
    d.rectangle([84, 52, 104, 61], fill=pa(2), outline=D); d.ellipse([90, 54, 98, 60], fill=m(2), outline=m(0))
    d.line([(88, 50), (88, 52)], fill=D); d.line([(100, 50), (100, 52)], fill=D)
    # alicerce de pedra
    d.rectangle([6, 97, 121, 101], fill=pe(2), outline=D)
    return im

def casa_teo():
    W, H = 96, 80
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rectangle([66, 2, 78, 22], fill=pe(2), outline=D); d.rectangle([64, 0, 80, 4], fill=pe(1), outline=D)   # chamine de pedra
    escamas(d, 4, 12, 91, 38, lambda i: te(i), lw=6, lh=4)                      # telhado de telha avermelhada
    d.rectangle([4, 9, 91, 13], fill=te(2), outline=D)                          # cumeeira
    d.rectangle([3, 36, 92, 41], fill=te(0), outline=D)                         # beiral
    d.rectangle([8, 42, 87, 73], fill=rb(1), outline=D)                         # parede de reboco com esteios
    for x in (8, 82):
        d.rectangle([x, 42, x + 5, 73], fill=m(2), outline=D); d.line([(x + 1, 43), (x + 1, 72)], fill=m(3))
    d.line([(14, 44), (82, 44)], fill=m(1))
    # porta (esquerda) x 16..32 y 46..73 com degrau
    d.rectangle([16, 46, 32, 73], fill=m(1), outline=D); d.rectangle([19, 49, 29, 70], outline=m(3)); d.ellipse([27, 60, 29, 62], fill=pa(2))
    d.rectangle([14, 72, 34, 75], fill=pe(2), outline=D)
    # janela com venezianas verdes (x 50..68)
    d.rectangle([50, 52, 68, 66], fill=AZUL3, outline=D); d.line([(59, 52), (59, 66)], fill=m(3)); d.line([(50, 59), (68, 59)], fill=m(3))
    d.rectangle([44, 52, 49, 66], fill=VERDE, outline=D); d.rectangle([69, 52, 74, 66], fill=VERDE, outline=D)
    d.rectangle([48, 66, 70, 70], fill=m(1), outline=D)                         # jardineira
    for x in range(50, 69, 4): d.rectangle([x, 65, x + 2, 67], fill="#d8667a")
    d.rectangle([6, 73, 89, 77], fill=pe(2), outline=D)                         # alicerce
    return im

if __name__ == "__main__":
    out = ROOT / "tools/guias"
    mercearia().save(out / "mercearia_gabarito_v2.png"); casa_teo().save(out / "casa_teo_gabarito_v1.png")
    print("mercearia 128x104: vitrine x16..56, porta x84..104 y66..97, letreiro x84..104 y52..61")
    print("casa_teo 96x80: porta x16..32 y46..73, janela x44..74")
