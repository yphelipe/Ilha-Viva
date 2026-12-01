"""Conjunto animado das bases aprovadas (M06 rodada 4): caminhada, corrida, parada (1º quadro) e colher/pegar (picking-up),
masculina e feminina, 4 direções (oeste = espelho do leste). Pós-processo: remove sombras semitransparentes e pixels isolados,
redução por caixa + paleta própria até a altura-alvo, máscaras de material por cor, contatos dos pés (perfil).
Saída: godot/data/hero_anim_<sexo>/ + hero_anim.json (mesmo formato do atlas do herói + masks/materials/feet)."""
import json, shutil, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).parent))
import pixellab_post as post
import bases_sets as bs
import appearance_masks as am
from pixellab_gait_measure import measure, feet_clusters

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot/art_pixellab/hero"
DATA = ROOT / "godot/data"
SRC = {   # (ação, direção) -> subpasta
    "masc": {("walk", "east"): "masc_walk8", ("walk", "south"): "masc_walk8b", ("walk", "north"): "masc_walk8b",
             ("run", "east"): "masc_run8", ("run", "south"): "masc_run8", ("run", "north"): "masc_run8", ("pickup", "east"): "masc_pickup"},
    "fem": {("walk", "east"): "fem_walk8", ("walk", "south"): "fem_walk8", ("walk", "north"): "fem_walk8",
            ("run", "east"): "fem_run8", ("run", "south"): "fem_run8", ("run", "north"): "fem_run8", ("pickup", "east"): "fem_pickup"}}
DIRMAP = {"down": "south", "left": "west", "right": "east", "up": "north"}
CYC_FILE = ROOT / "godot/design/heroi_ciclos_m06.json"
CYCLES = json.loads(CYC_FILE.read_text())["corpos"] if CYC_FILE.exists() else {}


def _fill_dark_interior(a, passes=4):
    """Blocos pretos sólidos DENTRO da figura (artefato do template na corrida feminina) são preenchidos com a média dos vizinhos
    não escuros; pixels de borda (contorno) ficam intactos."""
    h, w = a.shape[:2]
    for _ in range(passes):
        out = a.copy()
        changed = 0
        for y in range(1, h - 1):
            for x in range(1, w - 1):
                if a[y, x, 3] < 128:
                    continue
                lum = 0.299 * a[y, x, 0] + 0.587 * a[y, x, 1] + 0.114 * a[y, x, 2]
                if lum > 32:
                    continue
                if any(a[y + dy, x + dx, 3] < 128 for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    continue                                    # contorno externo
                nb = []
                for dy in range(-2, 3):
                    for dx in range(-2, 3):
                        yy, xx = y + dy, x + dx
                        if 0 <= yy < h and 0 <= xx < w and a[yy, xx, 3] >= 128:
                            l2 = 0.299 * a[yy, xx, 0] + 0.587 * a[yy, xx, 1] + 0.114 * a[yy, xx, 2]
                            if l2 > 48:
                                nb.append(a[yy, xx, :3])
                if len(nb) >= 6:
                    out[y, x, :3] = np.mean(nb, axis=0).astype("uint8")
                    changed += 1
        a = out
        if not changed:
            break
    return a


def clean_anim(im):
    a = np.array(im.convert("RGBA"))
    a[a[..., 3] < 200, 3] = 0              # sombras/halos semitransparentes
    # sombra de chão assada no template: cinza dessaturado nas últimas linhas da figura
    ys, xs = np.nonzero(a[..., 3] > 127)
    if len(ys):
        bot = ys.max()
        for y in range(max(0, bot - 5), bot + 1):
            for x in range(a.shape[1]):
                if a[y, x, 3] > 127:
                    r, g, b = int(a[y, x, 0]), int(a[y, x, 1]), int(a[y, x, 2])
                    if abs(r - g) < 14 and abs(g - b) < 16 and 70 < (r + g + b) / 3 < 215:
                        a[y, x, 3] = 0
                    elif y >= bot - 3 and b > r + 8 and 70 < (r + g + b) / 3 < 215:
                        a[y, x, 3] = 0           # sombra azulada de chão (não há peça azul nos pés)
    a = _fill_dark_interior(a)
    return bs.clean(Image.fromarray(a, "RGBA"))


def build():
    out = {"schema": 1, "alvo_altura_px": bs.TARGET_H, "bodies": {}}
    for sex, srcs in SRC.items():
        if not all((ART / s).exists() for s in set(srcs.values())):
            continue
        dest = DATA / f"hero_anim_{sex}"
        if dest.exists():
            shutil.rmtree(dest)
        dest.mkdir(parents=True)
        raw = {}
        for (act, d), sub in srcs.items():
            fs = sorted((ART / sub).glob(f"{d}_*.png"))
            raw[(act, d)] = [clean_anim(Image.open(f)) for f in fs]
        # espelho do leste para oeste
        for act in ("walk", "run", "pickup"):
            raw[(act, "west")] = [im.transpose(Image.FLIP_LEFT_RIGHT) for im in raw[(act, "east")]]
        hs = sorted(bs.fig_height(im) for im in raw[("walk", "east")])
        scale = round(bs.TARGET_H / hs[len(hs) // 2], 4)
        pal_files = []
        for (act, d), sub in srcs.items():
            pal_files += sorted((ART / sub).glob(f"{d}_*.png"))[:4]
        pal = post._palette(pal_files[:24] + [ART / f"base_{sex}_a" / f"{d}.png" for d in ("south", "east", "north", "west")], 48)
        small = {k: [post._shrink(im, scale, pal) for im in v] for k, v in raw.items()}
        allims = [im for v in small.values() for im in v]
        cmap = bs.color_materials(allims)
        atlas, images, masks, feet_data, pairs = {"walk": {}, "run": {}, "idle": {}, "pickup": {}}, {}, {}, {}, []
        floors = {}
        for (act, d), ims in small.items():
            floors[d] = max([floors.get(d, 0)] + [im.getchannel("A").getbbox()[3] for im in ims])
        for (act, d), ims in small.items():
            key = {"south": "down", "west": "left", "east": "right", "north": "up"}[d]
            floor = floors[d]
            seq = []
            for i, im in enumerate(ims):
                fid = f"ha_{sex}_{act}_{d}_{i:02}"
                im.save(dest / f"{fid}.png")
                a = np.array(im)
                mk = np.zeros(a.shape[:2], dtype="uint8")
                for y in range(a.shape[0]):
                    for x in range(a.shape[1]):
                        if a[y, x, 3] > 127:
                            mk[y, x] = cmap.get(tuple(int(v) for v in a[y, x, :3]), 0)
                ys_, xs_ = np.nonzero(a[..., 3] > 127)
                top_, bot_ = ys_.min(), ys_.max()
                for y in range(a.shape[0]):
                    yr = (y - top_) / max(bot_ - top_, 1)
                    for x in range(a.shape[1]):
                        if a[y, x, 3] > 127:
                            if yr > 0.86 and mk[y, x] in (2, 5):
                                mk[y, x] = 6
                            elif yr < 0.80 and mk[y, x] == 6:
                                mk[y, x] = 5          # cor de bota igual à da calça: acima do tornozelo é calça
                            elif mk[y, x] == 2 and yr > (0.32 if sex == "masc" else 0.52):
                                mk[y, x] = 5          # marrom da calça/saia votado como cabelo: cabelo só existe na região da cabeça (e trança)
                            elif yr < 0.22 and mk[y, x] == 5:
                                mk[y, x] = 2
                mk = am._despeckle(mk, a[..., 3] > 127, passes=2)
                Image.fromarray((mk * 40).astype("uint8"), "L").save(dest / f"mask_{fid}.png")
                images[fid] = f"hero_anim_{sex}/{fid}.png"
                masks[fid] = f"hero_anim_{sex}/mask_{fid}.png"
                pairs.append((im, mk))
                bb = im.getchannel("A").getbbox()
                seq.append({"id": fid, "w": im.width, "h": im.height, "ax": (bb[0] + bb[2]) / 2.0 if act == "pickup" else im.width / 2.0, "ay": float(floor), "mirror": False, "s": 1.0, "cyc": float(CYCLES.get(sex, {}).get(act, {}).get("D", 24.0 if act == "walk" else 44.0)) if act in ("walk", "run") else 0.0, **({"cum": CYCLES[sex][act]["cum"]} if act in ("walk", "run") and CYCLES.get(sex, {}).get(act, {}).get("cum") else {})})
            atlas[act][key] = seq
        # idle = primeiro quadro da caminhada em cada direção
        for key in ("down", "left", "right", "up"):
            atlas["idle"][key] = [atlas["walk"][key][0]]
        # pickup só tem leste/oeste: sul/norte usam o leste (ação curta, estática)
        for key in ("down", "up"):
            atlas["pickup"][key] = atlas["pickup"]["right"] if key == "down" else atlas["pickup"]["right"]
        # contatos dos pés (perfil leste): [x, y, apoiado] por quadro, pelo mesmo critério dos animais
        import animal_sets as ans
        feet = {}
        for act in ("walk", "run"):
            ims_e = small[(act, "east")]
            tmp = DATA / f"_tmp_{sex}_{act}"
            tmp.mkdir(exist_ok=True)
            files = []
            for i, im in enumerate(ims_e):
                p = tmp / f"e_{i:02}.png"; im.save(p); files.append(p)
            m = measure(files)
            delta = m["delta_px_per_frame"] if m else 1.5
            fl = floors["east"]
            feet[act] = {"feet": ans.gait_feet(files, fl, delta), "delta_medido": delta, "D_medido": (m or {}).get("D_px", 0)}
            shutil.rmtree(tmp)
        mats = am.materials_summary(pairs)
        cp = ROOT / "godot/design/appearance_catalog.json"
        cat = json.loads(cp.read_text())
        if sex == "masc":
            m2 = next(x for x in cat["presets"] if x["id"] == "M2")
            for mat in ("pele", "cabelo", "jaqueta", "camisa", "calca", "botas"):
                for e in cat["paletas"][mat]:
                    if e["id"] == m2[{"pele": "pele", "cabelo": "cabelo", "jaqueta": "jaqueta", "camisa": "camisa", "calca": "calca", "botas": "botas"}[mat]]:
                        e["rgb"] = mats[mat]["base"]
        else:
            f2 = next(x for x in cat["presets"] if x["id"] == "F2")
            ids = {"pele": "pele_f", "cabelo": "cabelo_f", "jaqueta": "jaq_f", "camisa": "cam_f", "calca": "cal_f", "botas": "bot_f"}
            for mat, pid in ids.items():
                ent = next((e for e in cat["paletas"][mat] if e["id"] == pid), None)
                if ent is None:
                    ent = {"id": pid, "nome": "Original da base feminina", "rgb": mats[mat]["base"]}
                    cat["paletas"][mat].append(ent)
                ent["rgb"] = mats[mat]["base"]
                f2[{"pele": "pele", "cabelo": "cabelo", "jaqueta": "jaqueta", "camisa": "camisa", "calca": "calca", "botas": "botas"}[mat]] = pid
        cp.write_text(json.dumps(cat, indent=1, ensure_ascii=False))
        out["bodies"][sex] = {"scale": scale, "atlas": atlas, "images": images, "masks": masks, "materials": mats, "feet": feet, "floor": floors}
        print(f"hero_anim {sex}: escala {scale}", {a: {d: len(s) for d, s in v.items()} for a, v in atlas.items()})
    (DATA / "hero_anim.json").write_text(json.dumps(out))


if __name__ == "__main__":
    build()
