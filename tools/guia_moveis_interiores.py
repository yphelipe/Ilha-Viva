"""MM17-INT | Gabaritos GEOMETRICOS das FOLHAS DE MOVEIS (sprites independentes por comodo, fundo escuro, cada item num retangulo fixo).
Cada item e RECORTADO da folha pelo componente conexo de alfa mais proximo do centro do retangulo (tools/integrar_moveis_interior.py).
O gabarito so fixa tamanho/posicao/volume (topo claro, frente escura); a arte final vem do PixelLab (init_image), nunca deste desenho.
python tools/guia_moveis_interiores.py [folha] -> tools/guias/moveis_<folha>_gabarito_v1.png"""
import sys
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
D = "#2c2327"; OUT = "#2c2327"; AZ = "#4f738e"; VD = "#497e61"; VM = "#964a3c"


def caixa(d, x, y, w, h, topo_h, c_topo, c_frente, borda=OUT):
    """Volume 3/4: topo (topo_h px) + frente (resto)."""
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=c_frente, outline=borda)
    d.rectangle([x, y, x + w - 1, y + topo_h - 1], fill=c_topo, outline=borda)


def balcao(d, x, y, w=128, h=40):
    caixa(d, x, y, w, h, 14, M(4), M(2))
    for i in range(6, w - 6, 24): d.rectangle([x + i, y + 18, x + i + 17, y + h - 4], outline=M(1), fill=M(3))
    d.rectangle([x + 14, y + 2, x + 34, y + 11], fill=P(2), outline=OUT)      # caixa registradora
    d.rectangle([x + 70, y + 4, x + 80, y + 11], fill=PA(2), outline=OUT)     # balanca/pote
    d.rectangle([x + 100, y + 5, x + 112, y + 11], fill=VM, outline=OUT)


def estante(d, x, y, w=64, h=44):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=M(1), outline=OUT)
    for k, yy in enumerate((y + 14, y + 28, y + h - 3)):
        d.line([(x + 1, yy), (x + w - 2, yy)], fill=M(3), width=2)
        for i in range(4, w - 8, 10):
            d.rectangle([x + i, yy - 9 + (k % 2), x + i + 6, yy - 2], fill=[VM, PA(2), AZ, VD][(i // 10 + k) % 4], outline=OUT)


def mesa(d, x, y, w=48, h=44):
    caixa(d, x, y + 6, w, h - 6, 16, M(4), M(2))
    d.rectangle([x + 4, y + 10, x + 16, y + 16], fill=R(2), outline=OUT)      # papeis
    d.rectangle([x + 30, y, x + 36, y + 10], fill=PA(3), outline=OUT)         # lampada
    for xx in (x + 3, x + w - 7): d.rectangle([xx, y + h - 10, xx + 4, y + h - 1], fill=M(1))


def gondola(d, x, y, w=32, h=100):
    caixa(d, x, y, w, h, 80, M(4), M(2))
    for k in range(5):
        for i in range(2):
            d.rectangle([x + 3 + i * 14, y + 4 + k * 16, x + 12 + i * 14, y + 12 + k * 16], fill=[VM, PA(2), AZ, VD, R(1)][(k + i) % 5], outline=OUT)
    d.rectangle([x + 2, y + 84, x + w - 3, y + h - 3], fill=M(3), outline=M(1))


def caixas(d, x, y, w=16, h=40):
    for yy in (y + 20, y):
        caixa(d, x, yy, w, 20, 7, M(4), M(2))
        d.line([(x + 3, yy + 10), (x + w - 4, yy + 10)], fill=M(1))


def sacos(d, x, y, w=16, h=36):
    for yy in (y + 18, y):
        d.rounded_rectangle([x, yy + 2, x + w - 1, yy + 17], radius=4, fill=PA(2), outline=OUT)
        d.line([(x + 3, yy + 6), (x + w - 4, yy + 6)], fill=PA(0))


def tapete(d, x, y, w=48, h=32):
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=VM, outline=OUT)
    d.rectangle([x + 4, y + 4, x + w - 5, y + h - 5], outline=PA(2))
    d.rectangle([x + 10, y + 10, x + w - 11, y + h - 11], fill=AZ)


def peca(d, x, y, w, h, nome, cores):
    """Volume generico 3/4 com detalhe por tipo; so fixa tamanho e leitura (topo claro, frente escura)."""
    topo, frente = cores
    k = nome.split("_")[0]
    if k in ("janela",):
        d.rectangle([x, y, x + w - 1, y + h - 1], fill=M(2), outline=OUT); d.rectangle([x + 3, y + 3, x + w - 4, y + h - 4], fill=cor[("acento", 0)] if False else "#93c2d6", outline=OUT)
        d.line([(x + w // 2, y + 3), (x + w // 2, y + h - 4)], fill=M(2)); d.line([(x + 3, y + h // 2), (x + w - 4, y + h // 2)], fill=M(2))
        return
    if k in ("tapete",):
        d.rectangle([x, y, x + w - 1, y + h - 1], fill=VM, outline=OUT); d.rectangle([x + 4, y + 4, x + w - 5, y + h - 5], outline=PA(2)); return
    if k in ("planta", "vaso"):
        d.rectangle([x + 3, y + h // 2, x + w - 4, y + h - 1], fill=T(2), outline=OUT); d.ellipse([x, y, x + w - 1, y + h // 2 + 2], fill=VD, outline=OUT); return
    if k in ("barril", "balde"):
        d.rounded_rectangle([x, y + 4, x + w - 1, y + h - 1], radius=4, fill=M(2), outline=OUT)
        for yy in (y + 9, y + h - 8): d.line([(x, yy), (x + w - 1, yy)], fill=P(1))
        d.ellipse([x, y, x + w - 1, y + 8], fill=M(3), outline=OUT); return
    if k in ("cama", "beliche"):
        caixa(d, x, y, w, h, h * 2 // 3, "#e3d6c3" if k == "cama" else P(3), M(2)); d.rectangle([x + 2, y + 2, x + w - 3, y + 12], fill=R(2), outline=OUT); return
    if k in ("fardos", "madeira", "caixas"):
        for i in range(0, w - 11, 16): caixa(d, x + i, y + 8, 16, h - 8, 8, PA(3) if k == "fardos" else M(4), PA(2) if k == "fardos" else M(2))
        return
    caixa(d, x, y, w, h, max(8, h // 3), topo, frente)
    for i in range(6, w - 6, 14): d.rectangle([x + i, y + h // 3 + 4, x + i + 8, y + h - 4], outline=M(1))


def folha_de(nome, itens, larg=272):
    """Layout automatico em linhas (faixas); retorna (imagem, [(nome, x, y, w, h)])."""
    pos, x, y, linha_h = [], 8, 8, 0
    for it in itens:
        n, w, h = it[0], it[1], it[2]
        if x + w + 8 > larg:
            x, y, linha_h = 8, y + linha_h + 12, 0
        pos.append((n, x, y, w, h, it[3] if len(it) > 3 else (M(4), M(2))))
        x += w + 12; linha_h = max(linha_h, h)
    H = ((y + linha_h + 8 + 3) // 4) * 4
    return pos, (larg, H)


SHEETS = {
    "casa": [("fogao", 32, 40, (P(3), P(1))), ("mesa", 40, 40), ("bau", 20, 22), ("cama", 36, 56), ("armario", 32, 48, (M(3), M(1))), ("janela", 32, 36), ("tapete", 48, 32), ("planta", 16, 24)],
    "naval": [("rede", 48, 40, (P(3), P(1))), ("mesa_peixe", 40, 30, (P(4), P(2))), ("fogao", 32, 36, (P(2), P(0))), ("mesa", 40, 36), ("beliche", 36, 60), ("barril", 20, 26), ("janela", 24, 24)],
    "oficina": [("balcao", 48, 36), ("bancada", 64, 40, (M(3), M(1))), ("torno", 48, 40, (P(3), P(1))), ("painel", 48, 44, (P(2), M(1))), ("madeira", 64, 32), ("escrivaninha", 48, 40), ("janela", 32, 32)],
    "benef": [("mesa", 48, 30), ("maquina_a", 48, 44, (P(3), P(1))), ("maquina_b", 48, 44, (P(3), P(1))), ("retirada", 48, 32), ("caixas", 64, 28), ("janela", 32, 32), ("barril", 20, 26)],
    "rural": [("vaso", 16, 24), ("bancada_vasos", 48, 30), ("barril_agua", 24, 32), ("comedouro", 48, 24), ("silo", 48, 52, (P(3), M(2))), ("fardos", 48, 30), ("balde", 16, 16)],
}


def folha(nome):
    if nome in SHEETS:
        pos, tam = folha_de(nome, SHEETS[nome])
        im = Image.new("RGBA", tam, D); d = ImageDraw.Draw(im)
        for n, x, y, w, h, cores in pos:
            peca(d, x, y, w, h, n, cores)
        return im
    f = FOLHAS[nome]
    im = Image.new("RGBA", f["size"], D)
    d = ImageDraw.Draw(im)
    for _id, fn, x, y, w, h in f["itens"]:
        fn(d, x, y, w, h)
    return im


if __name__ == "__main__":
    out = ROOT / "tools/guias"
    for n in (sys.argv[1:] or (list(FOLHAS) + list(SHEETS))):
        im = folha(n)
        im.save(out / f"moveis_{n}_gabarito_v1.png")
        print("ok", n, im.size, [(p[0], p[1:5]) for p in folha_de(n, SHEETS[n])[0]] if n in SHEETS else "")
