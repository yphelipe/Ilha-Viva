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

def mercearia(verde=False):
    W, H = 128, 104
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    ramp = (lambda i: ["#2f4f3e", "#376b53", "#497e61", "#78a568"][i]) if verde else (lambda i: m(i))   # MM12-ID: verde-musgo = identidade propria da mercearia (as demais casas sao marrons)
    escamas(d, 4, 12, 123, 46, ramp, lw=5, lh=3)                                   # telhado largo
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

def _clip_arcs(im, poly, fn):
    """desenha as telhas em camada propria e so mantem o que cai dentro do poligono do telhado"""
    lay = Image.new("RGBA", im.size, (0, 0, 0, 0)); fn(ImageDraw.Draw(lay))
    mask = Image.new("L", im.size, 0); ImageDraw.Draw(mask).polygon(poly, fill=255)
    im.paste(lay, (0, 0), Image.composite(lay.split()[3], Image.new("L", im.size, 0), mask))

def casa_teo_v2():
    """MM12-ID: casa do Teo (pescador) = EMPENA frontal (frontao triangular), telhado de ardosia azul-acinzentada, tabuas verticais desgastadas, varanda estreita
    e GALPAO de redes de aguas baixas a direita. Silhueta propria (pentagono + anexo), nada de cumeeira horizontal longa. 112x96."""
    W, H = 112, 96
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    S = lambda i: [AZUL2, AZUL, "#6895b2", AZUL3][i]
    d.polygon([(6, 46), (40, 4), (74, 46)], fill=S(1), outline=D)               # frontao/telhado em empena
    def _tl(dd):
        for k, y in enumerate(range(12, 46, 4)):
            for x in range(0, 80, 5):
                dd.arc([x + (k % 2) * 2, y - 3, x + 6 + (k % 2) * 2, y + 3], 0, 180, fill=S(0))
    _clip_arcs(im, [(8, 45), (40, 6), (72, 45)], _tl)
    d.line([(40, 6), (8, 45)], fill=S(2)); d.line([(41, 6), (73, 45)], fill=S(0))
    d.rectangle([34, 0, 46, 6], fill=m(1), outline=D)                           # remate da cumeeira
    d.rectangle([10, 46, 70, 90], fill=pe(2), outline=D)                        # parede de tabuas verticais desgastadas
    for x in range(14, 70, 6):
        d.line([(x, 47), (x, 89)], fill=pe(1))
    d.rectangle([10, 46, 70, 50], fill=m(1), outline=D)                         # frechal
    d.rectangle([34, 56, 46, 90], fill=m(1), outline=D); d.rectangle([37, 59, 43, 87], outline=m(3))   # porta central
    d.rectangle([30, 88, 50, 92], fill=m(2), outline=D)                         # degrau/varanda
    d.rectangle([34, 26, 46, 38], fill=AZUL3, outline=D); d.line([(40, 26), (40, 38)], fill=m(3))   # janela do sotao na empena
    d.rectangle([16, 60, 28, 74], fill=AZUL3, outline=D); d.rectangle([52, 60, 64, 74], fill=AZUL3, outline=D)   # janelas laterais
    d.line([(22, 60), (22, 74)], fill=m(3)); d.line([(58, 60), (58, 74)], fill=m(3))
    d.rectangle([72, 56, 108, 92], fill=m(2), outline=D)                        # galpao de redes (anexo baixo, aberto)
    d.polygon([(70, 56), (110, 56), (110, 50), (70, 40)], fill=m(1), outline=D)  # aguas do anexo
    d.rectangle([76, 62, 104, 88], fill=m(0), outline=D)                        # vao escuro do galpao
    for x in range(78, 104, 5):                                                  # rede pendurada
        d.line([(x, 62), (x, 80)], fill=pa(1))
    d.line([(76, 70), (104, 70)], fill=pa(1)); d.line([(76, 78), (104, 78)], fill=pa(1))
    d.rectangle([8, 90, 108, 94], fill=pe(1), outline=D)                        # alicerce de pedra
    return im

def oficina():
    """MM12-ID: oficina da marceneira = telhado de UMA AGUA (shed) em telha vermelha, grande vao aberto com bancada e pilhas de tabuas, escritorio pequeno
    fechado a direita, beiral sobre postes. Silhueta propria (cunha), cor de telhado propria. 128x96."""
    W, H = 128, 96
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.polygon([(4, 30), (124, 6), (124, 40), (4, 44)], fill=te(2), outline=D)  # uma agua, mais alta a direita
    def _tl2(dd):
        for k, y in enumerate(range(14, 40, 4)):
            for x in range(8 + (k % 2) * 4, 120, 8):
                yy = y + (6 - x * 6 // 120)
                dd.arc([x, yy - 3, x + 8, yy + 3], 0, 180, fill=te(1)); dd.line([(x + 1, yy - 1), (x + 4, yy - 1)], fill=te(3))
    _clip_arcs(im, [(5, 31), (123, 8), (123, 39), (5, 43)], _tl2)
    d.rectangle([3, 42, 125, 47], fill=te(0), outline=D)                        # beiral
    d.rectangle([8, 48, 124, 90], fill=m(2), outline=D)                         # parede de tabuas
    d.rectangle([14, 52, 76, 90], fill=m(0), outline=D)                         # vao aberto da oficina
    d.rectangle([20, 74, 52, 80], fill=m(3), outline=D); d.rectangle([22, 80, 26, 90], fill=m(1)); d.rectangle([46, 80, 50, 90], fill=m(1))   # bancada
    for i, y in enumerate((84, 78, 72)):                                         # pilha de tabuas encostada
        d.rectangle([58, y, 74, y + 5], fill=m(4 - i % 2), outline=D)
    for x in (8, 76, 118):                                                       # postes do beiral
        d.rectangle([x, 48, x + 5, 90], fill=m(1), outline=D)
    d.rectangle([88, 56, 106, 90], fill=m(1), outline=D); d.rectangle([91, 59, 103, 87], outline=m(3))   # porta do escritorio
    d.rectangle([108, 58, 120, 72], fill=AZUL3, outline=D); d.line([(114, 58), (114, 72)], fill=m(3))
    d.rectangle([86, 88, 108, 93], fill=pe(2), outline=D)
    d.rectangle([4, 90, 124, 94], fill=pe(1), outline=D)
    return im

def ruina():
    """MM12-ID: cabana ABANDONADA = telhado de palha desabado ao meio, parede inclinada com tabuas faltando, vegetacao tomando a fachada. Gancho de restauracao. 96x80."""
    W, H = 96, 80
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.polygon([(4, 36), (20, 12), (76, 10), (92, 36)], fill=pa(1), outline=D)   # palha
    for y in range(16, 36, 4):
        d.line([(10 + (36 - y) // 3, y), (86 - (36 - y) // 3, y)], fill=pa(0))
    d.polygon([(34, 14), (58, 12), (60, 30), (40, 26), (32, 32)], fill=m(0), outline=D)   # buraco do telhado (vigas a mostra)
    d.line([(36, 14), (50, 30)], fill=m(2)); d.line([(56, 12), (46, 28)], fill=m(2))
    d.rectangle([10, 36, 86, 72], fill=m(2), outline=D)
    for x in range(16, 86, 7):
        d.line([(x, 37), (x, 71)], fill=m(1))
    d.rectangle([60, 48, 76, 72], fill=m(0), outline=D)                          # porta sem folha
    d.rectangle([20, 48, 36, 62], fill=m(0), outline=D); d.line([(20, 48), (36, 62)], fill=m(3))   # janela quebrada
    for (x, y) in [(12, 38), (14, 50), (16, 60), (80, 40), (84, 56), (30, 36), (52, 36)]:       # trepadeira e musgo
        d.rectangle([x, y, x + 6, y + 12], fill=VERDE, outline=None)
    d.rectangle([8, 72, 88, 76], fill=pe(1), outline=D)
    return im

def mercearia_v4():
    """MM12-ID: mercearia com FRONTAO ESCALONADO (platibanda central com tabuleta) e chamine de pedra: silhueta propria (o corpo largo e baixo era identico ao do galinheiro). Telhado verde-musgo.
    128x116: o corpo da v3 desce 12 px; portas/vitrine mantem x. Portas e vitrine decididas aqui."""
    base = mercearia(True)
    im = Image.new("RGBA", (128, 116), (0, 0, 0, 0)); im.paste(base, (0, 12))
    d = ImageDraw.Draw(im)
    G = lambda i: ["#2f4f3e", "#376b53", "#497e61", "#78a568"][i]
    d.polygon([(34, 22), (44, 6), (84, 6), (94, 22)], fill=G(1), outline=D)    # platibanda central
    for y in range(9, 22, 4):
        for x in range(38, 92, 6):
            d.arc([x, y - 3, x + 6, y + 3], 0, 180, fill=G(0))
    d.rectangle([50, 10, 78, 19], fill=pa(2), outline=D); d.ellipse([58, 11, 70, 18], fill=m(2), outline=m(0))   # tabuleta com cesto
    d.rectangle([104, 2, 116, 26], fill=pe(2), outline=D); d.rectangle([102, 0, 118, 5], fill=pe(1), outline=D)  # chamine de pedra
    return im

def ruina_v2():
    """MM12-ID: cabana abandonada v2 = telhado de palha ROMPIDO ao meio (cume afundado em V), chamine de pedra torta que sobrevive ao desabamento, parede lateral caida. 96x80."""
    W, H = 96, 80
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rectangle([66, 2, 80, 40], fill=pe(2), outline=D); d.rectangle([64, 0, 82, 5], fill=pe(1), outline=D)   # chamine de pedra
    d.polygon([(4, 40), (18, 16), (38, 14), (48, 30), (58, 14), (72, 16), (92, 40)], fill=pa(1), outline=D)   # cume afundado em V
    for y in range(20, 40, 4):
        d.line([(10 + (40 - y) // 3, y), (86 - (40 - y) // 3, y)], fill=pa(0))
    d.polygon([(38, 14), (48, 30), (58, 14), (54, 12), (48, 22), (42, 12)], fill=m(0), outline=D)             # vigas a mostra
    d.rectangle([10, 40, 86, 72], fill=m(2), outline=D)
    for x in range(16, 86, 7):
        d.line([(x, 41), (x, 71)], fill=m(1))
    d.polygon([(60, 40), (86, 40), (86, 72), (60, 72), (62, 56)], fill=m(0), outline=D)                        # parede caida/porta aberta
    d.rectangle([20, 50, 36, 64], fill=m(0), outline=D); d.line([(20, 50), (36, 64)], fill=m(3))
    for (x, y) in [(12, 40), (14, 52), (16, 62), (80, 42), (84, 58), (30, 40), (52, 40)]:
        d.rectangle([x, y, x + 6, y + 12], fill=VERDE)
    d.rectangle([8, 72, 88, 76], fill=pe(1), outline=D)
    return im

if __name__ == "__main__":
    out = ROOT / "tools/guias"
    mercearia().save(out / "mercearia_gabarito_v2.png"); casa_teo().save(out / "casa_teo_gabarito_v1.png")
    mercearia(True).save(out / "mercearia_gabarito_v3.png"); mercearia_v4().save(out / "mercearia_gabarito_v4.png"); ruina_v2().save(out / "ruina_gabarito_v2.png"); casa_teo_v2().save(out / "casa_teo_v2_gabarito.png"); oficina().save(out / "oficina_gabarito.png"); ruina().save(out / "ruina_gabarito.png")
    print("mercearia 128x104: vitrine x16..56, porta x84..104 y66..97, letreiro x84..104 y52..61")
    print("casa_teo 96x80: porta x16..32 y46..73, janela x44..74")
