"""Conjunto das bases estáticas do protagonista (M06 rodada 3): masculina e feminina, 4 direções, tamanho de jogo.
Pós-processo documentado: remoção de pixels isolados, redução por caixa pré-multiplicada com ajuste à paleta própria.
Máscaras de material por COR (cada cor da paleta pertence a um único material, decidido por votação de posição em todas as
vistas) => recolorizar não gera manchas. Saída: godot/data/hero_bases/ + hero_bases.json."""
import colorsys, json, shutil, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).parent))
import pixellab_post as post
import appearance_masks as am

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot/art_pixellab/hero"
DATA = ROOT / "godot/data"
BASES = {"masc": "base_masc_a", "fem": "base_fem_a"}
DIRS = ["south", "east", "north", "west"]
TARGET_H = 38           # altura-alvo da figura em px de mundo (referência de escala; o antigo tem 36)
MATERIAIS = {1: "pele", 2: "cabelo", 3: "jaqueta", 4: "camisa", 5: "calca", 6: "botas"}


def clean(im):
    a = np.array(im.convert("RGBA")); op = a[..., 3] > 127; h, w = op.shape
    for y in range(h):
        for x in range(w):
            if op[y, x]:
                n = sum(op[yy, xx] for yy in range(max(0, y - 1), min(h, y + 2)) for xx in range(max(0, x - 1), min(w, x + 2)) if (yy, xx) != (y, x))
                if n <= 1:
                    a[y, x, 3] = 0
    return Image.fromarray(a, "RGBA")


def fig_height(im):
    b = im.getchannel("A").point(lambda v: 255 if v > 127 else 0).getbbox()
    return b[3] - b[1]


def region_vote(im, corpo=None):
    """Rótulo provisório por posição/cor (só para votar); o rótulo final de cada cor é a maioria dos votos."""
    a = np.array(im.convert("RGBA")); ys, xs = np.nonzero(a[..., 3] > 127)
    top, bot = ys.min(), ys.max(); votes = {}
    for y, x in zip(ys, xs):
        rgb = tuple(int(v) for v in a[y, x, :3]); yr = (y - top) / max(bot - top, 1)
        r, g, b = [v / 255 for v in rgb]; h, s, v = colorsys.rgb_to_hsv(r, g, b); h *= 360
        if corpo in am.CFG:
            m = am.classify(rgb, yr, am.CFG[corpo])           # corpos novos (M18): regras por corpo em appearance_masks.CFG
        elif v < 0.27:
            m = 0                                   # contorno (preto, azul/roxo muito escuros)
        elif s < 0.32 and v > 0.8:
            m = 4                                   # camisa/blusa clara
        elif (85 <= h <= 175 or 190 <= h <= 250) and s > 0.25:
            m = 3                                   # jaqueta (verde ou azul)
        elif 5 <= h <= 34 and v > 0.72 and 0.26 <= s <= 0.72:
            m = 1                                   # pele (luz e sombra)
        elif yr < 0.33:
            m = 2                                   # cabelo
        elif yr > 0.82:
            m = 6                                   # botas
        else:
            m = 5                                   # calça / saia
        votes.setdefault(rgb, {}).setdefault(m, 0)
        votes[rgb][m] += 1
    return votes


def color_materials(views, corpo=None):
    tot = {}
    for im in views:
        for rgb, d in region_vote(im, corpo).items():
            for m, n in d.items():
                tot.setdefault(rgb, {}).setdefault(m, 0)
                tot[rgb][m] += n
    return {rgb: max(d.items(), key=lambda kv: kv[1])[0] for rgb, d in tot.items()}


def build():
    dest = DATA / "hero_bases"
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    out = {"schema": 1, "alvo_altura_px": TARGET_H, "bases": {}}
    for key, sub in BASES.items():
        if not (ART / sub / "south.png").exists():
            continue
        raws = {d: clean(Image.open(ART / sub / f"{d}.png")) for d in DIRS}
        f = round(TARGET_H / fig_height(raws["south"]), 4)
        pal = post._palette([ART / sub / f"{d}.png" for d in DIRS], 40)
        small = {d: post._shrink(raws[d], f, pal) for d in DIRS}
        cmap = color_materials(list(small.values()))
        entry = {"escala": f, "frames": {}, "mascaras": {}, "materiais": {}}
        sums = {}
        for d in DIRS:
            im = small[d]; a = np.array(im)
            mk = np.zeros(a.shape[:2], dtype="uint8")
            for y in range(a.shape[0]):
                for x in range(a.shape[1]):
                    if a[y, x, 3] > 127:
                        mk[y, x] = cmap.get(tuple(int(v) for v in a[y, x, :3]), 0)
            ys_, xs_ = np.nonzero(a[..., 3] > 127)
            top_, bot_ = ys_.min(), ys_.max()
            for y_ in range(a.shape[0]):
                yr_ = (y_ - top_) / max(bot_ - top_, 1)
                for x_ in range(a.shape[1]):
                    if a[y_, x_, 3] > 127:
                        if yr_ > 0.86 and mk[y_, x_] in (2, 5):
                            mk[y_, x_] = 6          # pés: botas, mesmo que a cor seja compartilhada com cabelo/calça
                        elif yr_ < 0.22 and mk[y_, x_] == 5:
                            mk[y_, x_] = 2          # topo da cabeça: cabelo
            mk = am._despeckle(mk, a[..., 3] > 127, passes=3)    # pixels isolados vão ao material dominante ao redor
            b = im.getchannel("A").getbbox()
            fid = f"{key}_{d}"
            im.save(dest / f"{fid}.png"); Image.fromarray((mk * 40).astype("uint8"), "L").save(dest / f"mask_{fid}.png")
            entry["frames"][d] = {"file": f"hero_bases/{fid}.png", "w": im.width, "h": im.height, "ax": (b[0] + b[2]) / 2.0, "ay": float(b[3])}
            entry["mascaras"][d] = f"hero_bases/mask_{fid}.png"
            for k in MATERIAIS:
                px = a[mk == k][:, :3]
                if len(px):
                    sums.setdefault(k, []).append(px)
        for k, lst in sums.items():
            px = np.concatenate(lst).astype(float)
            entry["materiais"][MATERIAIS[k]] = {"id": k, "base": [round(float(c)) for c in px.mean(axis=0)], "lum": round(float((px @ np.array([0.299, 0.587, 0.114])).mean()), 2)}
        out["bases"][key] = entry
    (DATA / "hero_bases.json").write_text(json.dumps(out))
    print("hero_bases:", {k: (v["escala"], list(v["materiais"])) for k, v in out["bases"].items()})


if __name__ == "__main__":
    build()
