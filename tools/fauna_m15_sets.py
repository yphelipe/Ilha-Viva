#!/usr/bin/env python3
"""M15 conjuntos de fauna regional: converte os quadros PixelLab (godot/art_pixellab/m15/fauna/<sp>/<ação>/<dir>_NN.png) em
godot/data/fauna_m15/<sp>/*.png + atlas.json para scripts/visitante.gd. Escala pela régua universal: o comprimento do corpo (largura da caixa opaca comum aos quadros
de caminhada leste) vira o alvo de escala_ativos_m15.json; a mesma razão k vale para todas as ações e direções (sem pulos de tamanho); pivô = base central da caixa comum.
Oeste é o espelho do leste. Saída inclui k e o tamanho final para o teste de escala."""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).resolve().parent))
import escala_m15 as ESC
ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "godot/art_pixellab/m15/fauna"
OUT = ROOT / "godot/data/fauna_m15"
MOVE = {"deer": "walk", "raccoon": "walk", "turkey": "walk", "wood_duck": "walk", "frog": "hop", "turtle": "walk", "opossum": "walk", "hummingbird": "fly", "trout": "swim"}
LABEL = {"east": "south-east", "south": "south-west", "north": "north-east"}   # rótulos do v3 vêm girados 45 graus (ver pixellab_fauna_m15.py)
def keep_main(a, min_px=10):
    """Remove componentes soltos pequenos (artefatos do gerador) mantendo o maior e os que passam de min_px."""
    h, w = a.shape[:2]; lab = np.zeros((h, w), int); comps = []
    for y in range(h):
        for x in range(w):
            if a[y, x, 3] and not lab[y, x]:
                stack = [(y, x)]; lab[y, x] = len(comps) + 1; cells = []
                while stack:
                    cy, cx = stack.pop(); cells.append((cy, cx))
                    for dy in (-1, 0, 1):
                        for dx in (-1, 0, 1):
                            ny, nx = cy + dy, cx + dx
                            if 0 <= ny < h and 0 <= nx < w and a[ny, nx, 3] and not lab[ny, nx]:
                                lab[ny, nx] = len(comps) + 1; stack.append((ny, nx))
                comps.append(cells)
    if not comps: return a
    big = max(len(c) for c in comps)
    for c in comps:
        if len(c) < big and len(c) < min_px:
            for cy, cx in c: a[cy, cx, 3] = 0
    return a

def frames(sp, act, d):
    p = SRC / sp / act
    if not p.exists(): return []
    fs = sorted(p.glob(f"{LABEL[d]}_*.png"))
    return fs or sorted(p.glob(f"{d}_*.png"))
def union_box(files):
    x0 = y0 = 10**9; x1 = y1 = -1
    for f in files:
        bb = Image.open(f).convert("RGBA").getchannel("A").getbbox()
        if bb: x0 = min(x0, bb[0]); y0 = min(y0, bb[1]); x1 = max(x1, bb[2]); y1 = max(y1, bb[3])
    return (x0, y0, x1, y1)
def build(sp):
    mv = MOVE[sp]
    east = frames(sp, mv, "east")
    if not east: return None
    ub = union_box(east)
    body_w = max(1, ub[2] - ub[0])
    k = ESC.A[sp]["alvo_px"] / body_w
    # caixa comum de TODAS as ações (para o pivô) em coordenadas do canvas original
    allf = [f for act in (SRC / sp).iterdir() if act.is_dir() and act.name != "char" for d in ("east", "south", "north") for f in frames(sp, act.name, d)]
    cb = union_box(allf)
    ax, ay = (cb[0] + cb[2]) / 2.0, cb[3]
    od = OUT / sp; od.mkdir(parents=True, exist_ok=True)
    atlas = {"species": sp, "k": round(k, 4), "alvo_px": ESC.A[sp]["alvo_px"], "anchor": [round((ax - cb[0]) * k, 1), round((ay - cb[1]) * k, 1)], "acts": {}}
    for act in sorted(d.name for d in (SRC / sp).iterdir() if d.is_dir() and d.name != "char" and not d.name.startswith("char_s")):
        atlas["acts"][act] = {}
        for d in ("east", "south", "north"):
            fs = frames(sp, act, d)
            if not fs: continue
            names = []
            for i, f in enumerate(fs):
                im = Image.open(f).convert("RGBA").crop(cb)
                r = im.resize((max(2, round(im.width * k)), max(2, round(im.height * k))), Image.BOX)
                a = np.array(r); a[..., 3] = np.where(a[..., 3] >= 120, 255, 0); a = keep_main(a)
                nm = f"{act}_{d}_{i:02}.png"
                Image.fromarray(a, "RGBA").save(od / nm); names.append(nm)
            atlas["acts"][act][d] = names
    atlas["size_px"] = [round((cb[2] - cb[0]) * k), round((cb[3] - cb[1]) * k)]
    (od / "atlas.json").write_text(json.dumps(atlas, indent=1))
    return atlas
REJEITADAS = {"opossum": "silhueta ilegível a 21 px (parece roedor genérico); regenerar com canvas e descrição melhores antes de integrar",
              "hummingbird": "7 px ilegíveis (corpo minúsculo gerado em canvas de 32 px, k=0,21); precisa de geração dedicada com canvas ~ alvo e fundo de contraste"}
if __name__ == "__main__":
    only = [x for x in (sys.argv[1:] or list(MOVE)) if x not in REJEITADAS]
    for x, why in REJEITADAS.items():
        print("rejeitada:", x, "-", why)
    for sp in only:
        a = build(sp)
        print(sp, "sem quadros" if a is None else f"k={a['k']} tamanho={a['size_px']} ações={list(a['acts'])}")
