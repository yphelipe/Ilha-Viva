#!/usr/bin/env python3
"""M15 régua universal de ativos (adendo de escala). Fonte: godot/design/escala_ativos_m15.json + godot/design/escala_referencia_m06.json (20,6 px/m; protagonista 36 px).
  python3 tools/escala_m15.py plan            # canvas de geração obrigatório por ativo (nunca gerar sem consultar)
  python3 tools/escala_m15.py audit           # mede a área opaca de cada arte gerada: fator k = alvo/opaco (k>1,10 = ampliação: regenerar maior; k<0,3 = aviso)
  python3 tools/escala_m15.py plate           # prancha comparativa (todos os ativos no tamanho de mundo ao lado do protagonista e das referências)
Resolução de geração (canvas), área opaca e tamanho efetivo no mundo são grandezas diferentes: o efetivo é o alvo; corrige-se por redimensionamento (caixa) e pivô."""
import json, math, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]
SPEC = json.loads((ROOT / "godot/design/escala_ativos_m15.json").read_text())
A = SPEC["ativos"]
ART = ROOT / "godot/art_pixellab/m15"
GROUPS = {"equipamento": "equip", "interior": "interior", "construcao": "build", "ui": "ui", "flora": "flora", "vegetacao": "flora", "cultivo": "flora"}

def canvas_for(i):
    """Canvas de geração: o eixo controlador gera em ~alvo/0.85 (a arte ocupa ~85-95% do canvas), mínimo 32; largas (construções) 4:3."""
    s = A[i]; t = s["alvo_px"]
    if s.get("canvas"): return tuple(s["canvas"])       # tamanho de geração explícito (interface), registrado na régua
    side = max(32, int(math.ceil(t / 0.85 / 4.0) * 4))
    if s["cat"] == "ui": return (32, 32)
    if s["cat"] == "fauna": return (32, 32) if i != "deer" else (40, 40)
    if s["eixo"] == "w":
        return (side, side if s["cat"] != "construcao" else int(math.ceil(side * 0.8 / 4) * 4))
    return (side if side >= 32 else 32, side)

def opaque(im):
    bb = im.getchannel("A").getbbox()
    return bb, (bb[2] - bb[0], bb[3] - bb[1]) if bb else (None, (0, 0))

def fit(i, im):
    """Recorta a área opaca e redimensiona (caixa, alfa binarizado) para o alvo no eixo controlador. Retorna (imagem, k)."""
    s = A[i]; bb, (w, h) = opaque(im); im = im.crop(bb)
    cur = max(w, h) if s["eixo"] == "max" else (w if s["eixo"] == "w" else h)
    k = s["alvo_px"] / cur
    r = im.resize((max(3, round(w * k)), max(3, round(h * k))), Image.BOX)
    a = np.array(r); a[..., 3] = np.where(a[..., 3] >= 120, 255, 0)
    return Image.fromarray(a, "RGBA"), k

def src_path(i):
    g = GROUPS.get(A[i]["cat"])
    return ART / g / f"{i}_v1.png" if g else None

def audit():
    rows = []; bad = 0
    for i, s in A.items():
        p = src_path(i)
        if p is None or not p.exists(): continue
        bb, (w, h) = opaque(Image.open(p).convert("RGBA"))
        cur = max(w, h) if s["eixo"] == "max" else (w if s["eixo"] == "w" else h)
        k = s["alvo_px"] / cur
        st = "ok"
        if k > SPEC["k_max"]: st = "REGENERAR (ampliaria %.2fx)" % k; bad += 1
        elif k < SPEC["k_min_aviso"]: st = "aviso (reduz %.2fx; canvas maior que o necessário)" % k
        rows.append((i, s["cat"], (w, h), s["alvo_px"], round(k, 2), st))
    for r in rows: print("%-18s %-11s opaco %-9s alvo %3d k=%.2f %s" % (r[0], r[1], r[2], r[3], r[4], r[5]))
    print("a regenerar:", bad); return rows

def plate():
    """Prancha: referência (protagonista 36 px, régua de 1 m, porta 41 px, cerca 25 px, vaca, galinha, árvore e casa aprovadas) + novos ativos no alvo, escala 3x."""
    refs = []
    hero = ROOT / "godot/data/hero_anim_masc"
    hp = next(iter(sorted(hero.glob("*idle*south*.png"))), None) or next(iter(sorted(hero.glob("*.png"))), None)
    if hp: refs.append(("protagonista 36 px", Image.open(hp).convert("RGBA")))
    for k_, nm in (("cow", "vaca"), ("hen", "galinha")):
        p = ROOT / f"godot/data/animal_pixellab/{k_}/walk_e_00.png"
        if p.exists(): refs.append((nm, Image.open(p).convert("RGBA")))
    t = ROOT / "godot/data/tree_art/tree_0_1.png"
    if t.exists(): refs.append(("árvore aprovada", Image.open(t).convert("RGBA")))
    for nm, f in (("casa", "casa/habitavel.png"), ("galinheiro", "galinheiro/reparado.png")):
        p = ROOT / "godot/art_pixellab/construcoes" / f
        if p.exists(): refs.append((nm, Image.open(p).convert("RGBA")))
    items = list(refs)
    for i, s in A.items():
        p = src_path(i)
        if p and p.exists():
            # protagonista referência de 36 px por baixo do ativo: o ativo no tamanho de mundo
            im, k = fit(i, Image.open(p).convert("RGBA")); items.append(("%s %dpx" % (i, s["alvo_px"]), im))
    Z = 3; pad = 6; colw = 130; x = pad; y = pad; rowh = 0; sheetw = 1700
    cells = []
    for name, im in items:
        bb = im.getchannel("A").getbbox(); im = im.crop(bb) if bb else im
        w, h = im.width * Z, im.height * Z
        if w > colw * 2: continue
        if x + max(w, 90) + pad > sheetw: x = pad; y += rowh + 26; rowh = 0
        cells.append((x, y, w, h, name, im)); x += max(w, 90) + pad; rowh = max(rowh, h)
    H = y + rowh + 30
    sheet = Image.new("RGBA", (sheetw, H), (84, 112, 72, 255)); dr = ImageDraw.Draw(sheet)
    for x, y, w, h, name, im in cells:
        sheet.alpha_composite(im.resize((w, h), Image.NEAREST), (x, y + 0))
        dr.text((x, y + h + 3), name, fill=(255, 241, 206, 255))
    # régua de 1 m e do protagonista
    dr.line([(sheetw - 120, 12), (sheetw - 120, 12 + round(20.6 * Z))], fill=(255, 255, 255, 255), width=2); dr.text((sheetw - 112, 20), "1 m = 20,6 px", fill=(255, 255, 255, 255))
    out = ROOT / "qa/m15/escala"; out.mkdir(parents=True, exist_ok=True)
    sheet.save(out / "prancha_escala_m15.png"); print("prancha", out / "prancha_escala_m15.png", sheet.size)

if __name__ == "__main__":
    m = sys.argv[1] if len(sys.argv) > 1 else "audit"
    if m == "plan":
        for i, s in A.items():
            if s["cat"] != "ui": print("%-18s %-11s alvo %3d px eixo %s -> canvas %s" % (i, s["cat"], s["alvo_px"], s["eixo"], canvas_for(i)))
    elif m == "audit":
        rows = audit()
        if "--strict" in sys.argv and any(r[5].startswith("REGENERAR") for r in rows): sys.exit(1)
    elif m == "plate": plate()
