"""MM17-INT | Gabaritos GEOMETRICOS dos KITS de interior (folha de componentes independentes), 192x72 px, fundo escuro:
  piso A (8,8,32x32) | piso B (48,8) | rosto de parede 32x32 (88,8): 16 px superiores = reboco/painel alto, 16 px inferiores = lambril+rodape |
  moldura de porta 32x32 (128,8): batentes laterais + verga, miolo vazio (aparece a soleira) | topo de parede 16x16 (8,48) e (32,48) | soleira/capacho de entrada 32x16 (56,48)
Cada componente e RECORTADO pelas coordenadas acima (tools/integrar_kit_interior.py). Os gabaritos so fixam o LAYOUT e a periodicidade (tabuas a cada 8 px);
a arte final vem do PixelLab (init_image), nunca deste desenho.   python tools/guia_kit_interiores.py -> tools/guias/kit_<nome>_gabarito_v1.png
"""
from pathlib import Path
from PIL import Image, ImageDraw
import json
ROOT = Path(__file__).resolve().parents[1]
doc = json.loads((ROOT / "Obsidian/paleta_arquitetura_proposta.json").read_text())
cor = {}
for c in doc["cores"]:
    cor.setdefault((c["rampa"], c["passo"]), c["hex"])
M = lambda i: cor[("madeira", i)]
P = lambda i: cor[("pedra", i)]
PA = lambda i: cor[("palha", i)]
R = lambda i: cor[("reboco", i)]
T = lambda i: cor[("telhado", i)]
D = "#2c2327"
AZ = "#4f738e"; AZ3 = "#93c2d6"; VD = "#497e61"; ACENTO_AZ = "#364764"

SHEET = (192, 72)
POS = {"pisoA": (8, 8, 32, 32), "pisoB": (48, 8, 32, 32), "rosto": (88, 8, 32, 32), "porta": (128, 8, 32, 32),
       "topoA": (8, 48, 16, 16), "topoB": (32, 48, 16, 16), "soleira": (56, 48, 32, 16)}


def piso(d, box, tipo, c1, c2, c3):
    x, y, w, h = box
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=c1)
    if tipo == "tabuas_h":                       # tabuas horizontais de 8 px; juntas deslocadas
        for k in range(0, h, 8):
            d.line([(x, y + k), (x + w - 1, y + k)], fill=c2)
            j = x + (10 if (k // 8) % 2 == 0 else 22)
            d.line([(j, y + k), (j, y + k + 7)], fill=c3)
    elif tipo == "xadrez":                       # ladrilho 16 px alternado
        for i in range(0, w, 16):
            for j in range(0, h, 16):
                if ((i + j) // 16) % 2 == 0:
                    d.rectangle([x + i, y + j, x + i + 15, y + j + 15], fill=c2)
        for i in range(0, w, 16): d.line([(x + i, y), (x + i, y + h - 1)], fill=c3)
        for j in range(0, h, 16): d.line([(x, y + j), (x + w - 1, y + j)], fill=c3)
    elif tipo == "pedra":                        # blocos de pedra 16x8 em fiadas alternadas
        for k in range(0, h, 8):
            d.line([(x, y + k), (x + w - 1, y + k)], fill=c3)
            off = 0 if (k // 8) % 2 == 0 else 8
            for i in range(off, w, 16): d.line([(x + i, y + k), (x + i, y + k + 7)], fill=c3)
        for i in range(2): d.rectangle([x + 4 + i * 14, y + 5 + i * 9, x + 9 + i * 14, y + 8 + i * 9], fill=c2)
    elif tipo == "terra":                        # terra batida com palha
        for i in range(0, w, 6):
            for j in range(0, h, 5):
                d.point((x + (i * 7 + j * 3) % w, y + (j * 5 + i) % h), fill=c2)
        for k in range(5): d.line([(x + 3 + k * 6, y + 4 + (k * 7) % 24), (x + 8 + k * 6, y + 6 + (k * 7) % 24)], fill=c3)
    elif tipo == "tijolo":                       # tijolos 8x4
        for k in range(0, h, 4):
            d.line([(x, y + k), (x + w - 1, y + k)], fill=c3)
            off = 0 if (k // 4) % 2 == 0 else 4
            for i in range(off, w, 8): d.line([(x + i, y + k), (x + i, y + k + 3)], fill=c3)


def rosto(d, box, alto, baixo, lambril, friso, painel):
    x, y, w, h = box
    d.rectangle([x, y, x + w - 1, y + 15], fill=alto)                         # 16 px superiores
    d.line([(x, y), (x + w - 1, y)], fill=friso)
    if painel == "tabuas_v":
        for i in range(0, w, 8): d.line([(x + i, y + 1), (x + i, y + 15)], fill=friso)
    d.rectangle([x, y + 16, x + w - 1, y + 31], fill=lambril)                 # 16 px inferiores: lambril + rodape
    d.line([(x, y + 16), (x + w - 1, y + 16)], fill=friso)
    for i in range(0, w, 8): d.line([(x + i, y + 17), (x + i, y + 28)], fill=baixo)
    d.rectangle([x, y + 29, x + w - 1, y + 31], fill=baixo)                    # rodape


def porta(d, box, madeira, escuro):
    x, y, w, h = box
    d.rectangle([x, y, x + w - 1, y + 9], fill=madeira, outline=escuro)       # verga
    d.rectangle([x, y + 10, x + 3, y + 31], fill=madeira, outline=escuro)     # batente esq
    d.rectangle([x + w - 4, y + 10, x + w - 1, y + 31], fill=madeira, outline=escuro)
    d.rectangle([x + 4, y + 10, x + w - 5, y + 31], fill=escuro)              # miolo (soleira escura)


def kit(nome, a, b, r, p_, portas, topo, soleira):
    im = Image.new("RGBA", SHEET, D); d = ImageDraw.Draw(im)
    piso(d, POS["pisoA"], *a); piso(d, POS["pisoB"], *b)
    rosto(d, POS["rosto"], *r)
    porta(d, POS["porta"], *portas)
    for k in ("topoA", "topoB"):
        x, y, w, h = POS[k]
        d.rectangle([x, y, x + 15, y + 15], fill=topo[0], outline=topo[1])
        d.line([(x + 2, y + 5), (x + 13, y + 5)], fill=topo[2])
    x, y, w, h = POS["soleira"]
    d.rectangle([x, y, x + 31, y + 15], fill=soleira[0], outline=soleira[1])
    for i in range(3, 30, 4): d.line([(x + i, y + 2), (x + i, y + 13)], fill=soleira[2])
    return im


KITS = {
    # loja: reboco creme com lambril de madeira; piso A = tabuas quentes; piso B (estoque) = pedra cinza
    "loja": dict(a=("tabuas_h", M(3), M(2), M(1)), b=("pedra", P(3), P(2), P(1)),
                 r=(R(1), M(2), M(3), M(1), "liso"), portas=(M(3), M(0)), topo=(M(2), M(0), M(3)), soleira=(PA(2), M(1), PA(0))),
    # casa do jogador: cal envelhecida + madeira simples; piso A = tabuas escuras (sala/quarto); piso B = ladrilho claro lavavel (cozinha)
    "casa": dict(a=("tabuas_h", M(2), M(1), M(0)), b=("xadrez", R(1), R(0), P(3)),
                 r=(R(2), M(1), R(0), M(0), "liso"), portas=(M(2), M(0)), topo=(R(0), M(0), R(1)), soleira=(PA(1), M(1), PA(0))),
    # casa do Teo: madeira naval desbotada azul-acinzentada; piso A = tabuas cinza de maresia; piso B = pedra molhada
    "naval": dict(a=("tabuas_h", P(3), P(2), P(1)), b=("pedra", P(2), P(1), P(0)),
                  r=(AZ, ACENTO_AZ, P(3), P(0), "tabuas_v"), portas=(P(3), P(0)), topo=(P(2), P(0), P(3)), soleira=(PA(1), M(1), PA(0))),
    # oficina do Bento: madeira escura de trabalho, base de pedra; piso A = pedra escura; piso B = tabuas claras de recepcao
    "oficina": dict(a=("pedra", P(1), P(0), P(2)), b=("tabuas_h", M(3), M(2), M(1)),
                    r=(M(1), P(1), M(2), M(0), "tabuas_v"), portas=(M(2), M(0)), topo=(M(1), M(0), M(2)), soleira=(PA(1), M(1), PA(0))),
    # estufa: caixilho branco e vidro claro; piso A = ladrilho de pedra clara; piso B = tabuas (manutencao)
    "vidro": dict(a=("xadrez", P(4), P(3), P(2)), b=("tabuas_h", M(3), M(2), M(1)),
                  r=(AZ3, R(2), R(1), R(0), "tabuas_v"), portas=(R(2), P(1)), topo=(R(1), P(1), R(2)), soleira=(PA(1), M(1), PA(0))),
    # celeiro: tabuas rusticas vermelho-barro; piso A = terra batida com palha; piso B = tabuas (silo)
    "celeiro": dict(a=("terra", PA(1), PA(0), M(2)), b=("tabuas_h", M(2), M(1), M(0)),
                    r=(T(1), M(1), T(2), M(0), "tabuas_v"), portas=(M(2), M(0)), topo=(T(1), M(0), T(2)), soleira=(PA(2), M(1), PA(0))),
    # casa de beneficiamento: reboco branco e azulejo verde-agua lavavel; piso A = ladrilho claro; piso B = pedra escura (estoque)
    "benef": dict(a=("xadrez", P(4), P(3), P(2)), b=("pedra", P(1), P(0), P(2)),
                  r=(R(2), VD, R(1), P(1), "liso"), portas=(M(3), M(0)), topo=(R(1), P(1), R(2)), soleira=(PA(2), M(1), PA(0))),
}

if __name__ == "__main__":
    out = ROOT / "tools/guias"
    for nome, k in KITS.items():
        kit(nome, k["a"], k["b"], k["r"], None, k["portas"], k["topo"], k["soleira"]).save(out / f"kit_{nome}_gabarito_v1.png")
        print("ok", nome)
