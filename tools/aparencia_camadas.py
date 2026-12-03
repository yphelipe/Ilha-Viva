"""Camadas de aparência dos protagonistas (missão integrada): chapéus extraídos por diferença entre a base aprovada e sua
edição PixelLab (tools/pixellab_hats.py), ancorados à cabeça por quadro (máscara de cabelo), mais os tecidos (xadrez e jeans).
Nada é gerado aqui. Saída: godot/data/hero_layers.json + godot/data/hero_layers/*.png + godot/data/tecidos/*.png"""
import json, shutil, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).parent))
import pixellab_post as post
import bases_sets as bs

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot/art_pixellab"
DATA = ROOT / "godot/data"
VIEWS = {"down": "south", "right": "east", "up": "north", "left": "west"}


def hair_anchor(mask_img, alpha_img):
    m = np.array(mask_img) // 40
    a = np.array(alpha_img.convert("RGBA"))[..., 3] > 127
    ys, xs = np.nonzero((m == 2) & a)
    if len(ys) < 3:
        ys, xs = np.nonzero(a)
        top = ys.min()
        sel = ys < top + 5
        return float(xs[sel].mean()), float(top)
    top = ys.min()
    sel = ys < top + 6
    return float(xs[sel].mean()), float(top)


def head_width(alpha_img, mask_img):
    """Largura do cranio (linhas 3..9 abaixo do topo do cabelo), em px do quadro; base do ajuste do chapeu a cada corpo."""
    a = np.array(alpha_img.convert("RGBA"))[..., 3] > 127
    m = np.array(mask_img) // 40
    ys, xs = np.nonzero((m == 2) & a)
    top = (ys.min() if len(ys) >= 3 else np.nonzero(a)[0].min())
    ws = [np.nonzero(a[y])[0] for y in range(top + 3, top + 10) if 0 <= y < a.shape[0] and a[y].any()]
    return float(np.mean([w.max() - w.min() + 1 for w in ws]))


def body_head_scale(ha, key):
    """Fator isotropico hat(corpo)/hat(masc) pela largura do cranio medida nas vistas frente e costas (o perfil inclui barba/rabo de cavalo)."""
    def hw(k):
        b = ha["bodies"][k]
        v = [head_width(Image.open(DATA / b["images"][b["atlas"]["idle"][d][0]["id"]]), Image.open(DATA / b["masks"][b["atlas"]["idle"][d][0]["id"]])) for d in ("down", "up")]
        return sum(v) / len(v)
    return max(0.75, min(1.25, hw(key) / hw("masc")))


def face_cover(body_img, body_mask, hat_img, tl, head_rows=22):
    """Fracao dos pixels de PELE da cabeca (rosto) cobertos pelo chapeu desenhado com canto superior esquerdo em tl (px do quadro).
    Criterio de ajuste vertical: o chapeu de cada corpo deve esconder do rosto o mesmo que no corpo masculino aprovado."""
    a = np.array(body_img.convert("RGBA"))[..., 3] > 127
    m = np.array(body_mask) // 40
    ys, xs = np.nonzero((m == 2) & a)
    top = ys.min() if len(ys) >= 3 else np.nonzero(a)[0].min()
    skin = (m == 1) & a
    skin[: top] = False
    skin[top + head_rows:] = False
    h = np.array(hat_img.convert("RGBA"))[..., 3] > 127
    cov = np.zeros_like(skin)
    x0, y0 = int(round(tl[0])), int(round(tl[1]))
    for y in range(h.shape[0]):
        for x in range(h.shape[1]):
            if h[y, x] and 0 <= y0 + y < cov.shape[0] and 0 <= x0 + x < cov.shape[1]:
                cov[y0 + y, x0 + x] = True
    n = int(skin.sum())
    return float((skin & cov).sum()) / n if n else 0.0


def head_layer(base_native, edit_native, rows=26):
    """Pixels que o chapéu acrescentou/alterou na região da cabeça (linhas < rows)."""
    b = np.array(base_native.convert("RGBA")).astype(int)
    e = np.array(edit_native.convert("RGBA")).astype(int)
    d = (np.abs(b - e).sum(-1) > 24) & (e[..., 3] > 127)
    d[rows:, :] = False
    out = np.zeros_like(e, dtype="uint8")
    out[d] = e[d]
    return Image.fromarray(out, "RGBA")


def recolor_felt(im):
    """Variante de feltro/couro do mesmo chapéu: amarelos de palha viram marrons (mantém luminosidade)."""
    a = np.array(im.convert("RGBA")).astype(float)
    sel = a[..., 3] > 127
    lum = (a[..., :3] @ np.array([0.299, 0.587, 0.114])) / 255.0
    base = np.array([112.0, 78.0, 52.0])
    for y, x in zip(*np.nonzero(sel)):
        r, g, b = a[y, x, :3]
        if r > 150 and g > 110 and b < 140:          # palha clara
            k = lum[y, x] / 0.62
            a[y, x, :3] = np.clip(base * k, 0, 255)
        elif r < 150 and g < 110:                     # faixa/sombra
            a[y, x, :3] = np.clip(a[y, x, :3] * 0.8, 0, 255)
    return Image.fromarray(a.astype("uint8"), "RGBA")


def build():
    ha = json.loads((DATA / "hero_anim.json").read_text())
    lay_dir = DATA / "hero_layers"
    if lay_dir.exists():
        shutil.rmtree(lay_dir)
    lay_dir.mkdir(parents=True)
    tec = DATA / "tecidos"
    if tec.exists():
        shutil.rmtree(tec)
    tec.mkdir(parents=True)
    for f in (ART / "tecidos").glob("*.png"):
        shutil.copy2(f, tec / f.name)
    out = {"schema": 1, "hats": {}, "fabrics": [f.stem for f in (ART / "tecidos").glob("*.png")]}
    scale = ha["bodies"]["masc"]["scale"]
    NOVOS = [k for k in ha["bodies"] if k not in ("masc", "fem")]
    for hid in [d.name for d in (ART / "hats").iterdir() if d.is_dir()]:
        hd = ART / "hats" / hid
        if not (hd / "south.png").exists():
            continue
        views = {}
        for v in ("south", "east", "north"):
            if (hd / f"{v}.png").exists():
                base = Image.open(ART / "hero/base_masc_a" / f"{v}.png")
                views[v] = head_layer(base, Image.open(hd / f"{v}.png"))
        if "east" in views:
            views["west"] = views["east"].transpose(Image.FLIP_LEFT_RIGHT)
        variants = {hid: views}
        if hid == "straw":
            variants["feltro"] = {k: recolor_felt(v) for k, v in views.items()}
        for vid, vv in variants.items():
            entry = {"sprites": {}, "pos": {}}
            for v, im in vv.items():
                pal = post._palette([hd / f"{v if v != 'west' else 'east'}.png"], 40)
                small = post._shrink(im, scale, pal if vid == hid else post._palette([hd / f"{v if v != 'west' else 'east'}.png"], 40))
                bb = small.getchannel("A").getbbox()
                crop = small.crop(bb)
                crop.save(lay_dir / f"{vid}_{v}.png")
                entry["sprites"][v] = {"file": f"hero_layers/{vid}_{v}.png", "w": crop.width, "h": crop.height, "x0": bb[0], "y0": bb[1]}
            # posição por quadro, por corpo: ancora = cabelo (topo e centro) do quadro, relativa ao quadro de repouso da vista
            for sex, body in ha["bodies"].items():
                pos = {}
                if sex in NOVOS:
                    continue                      # corpos novos: chapeu ajustado a propria cabeca (abaixo)
                for act, dirs in body["atlas"].items():
                    for d, seq in dirs.items():
                        v = VIEWS[d]
                        if v not in entry["sprites"]:
                            continue
                        idle = body["atlas"]["idle"][d][0]
                        ai = hair_anchor(Image.open(DATA / body["masks"][idle["id"]]), Image.open(DATA / body["images"][idle["id"]]))
                        for f in seq:
                            af = hair_anchor(Image.open(DATA / body["masks"][f["id"]]), Image.open(DATA / body["images"][f["id"]]))
                            sp = entry["sprites"][v]
                            # no quadro de repouso do corpo masculino o chapéu cai nas coordenadas da edição; demais: deslocamento da âncora
                            pos[f["id"]] = [round(sp["x0"] + (af[0] - ai[0]) - f["ax"], 2), round(sp["y0"] + (af[1] - ai[1]) - f["ay"], 2)]
                entry["pos"][sex] = pos
            # corpos novos (M18): sprite do chapeu reescalado pela cabeca do corpo e ancorado ao topo do cabelo do PROPRIO quadro;
            # a posicao relativa chapeu/cabelo e a mesma do corpo masculino (onde o chapeu foi desenhado), escalada por k
            entry["sprites_corpo"] = {}
            masc_b = ha["bodies"]["masc"]
            for key in NOVOS:
                kf = body_head_scale(ha, key)
                body = ha["bodies"][key]
                spk = {}
                for v, im in vv.items():
                    src = hd / f"{v if v != 'west' else 'east'}.png"
                    palk = post._palette([src], 40)
                    small = post._shrink(im, scale * kf, palk)
                    bb = small.getchannel("A").getbbox()
                    crop = small.crop(bb)
                    crop.save(lay_dir / f"{vid}_{v}_{key}.png")
                    spk[v] = {"file": f"hero_layers/{vid}_{v}_{key}.png", "w": crop.width, "h": crop.height, "x0": bb[0], "y0": bb[1]}
                # ajuste vertical: iguala a fracao do rosto coberta (vista frontal, repouso) a do corpo masculino aprovado
                dy_best = 0
                if "south" in spk:
                    im_m = masc_b["atlas"]["idle"]["down"][0]
                    aim = hair_anchor(Image.open(DATA / masc_b["masks"][im_m["id"]]), Image.open(DATA / masc_b["images"][im_m["id"]]))
                    sp_m = entry["sprites"]["south"]
                    tgt = face_cover(Image.open(DATA / masc_b["images"][im_m["id"]]), Image.open(DATA / masc_b["masks"][im_m["id"]]),
                                     Image.open(lay_dir / f"{vid}_south.png"), (sp_m["x0"], sp_m["y0"]))
                    fb = body["atlas"]["idle"]["down"][0]
                    aib = hair_anchor(Image.open(DATA / body["masks"][fb["id"]]), Image.open(DATA / body["images"][fb["id"]]))
                    relb = (spk["south"]["x0"] - kf * aim[0], spk["south"]["y0"] - kf * aim[1])
                    hat_k = Image.open(lay_dir / f"{vid}_south_{key}.png")
                    best = None
                    for dy in range(-4, 5):
                        c = face_cover(Image.open(DATA / body["images"][fb["id"]]), Image.open(DATA / body["masks"][fb["id"]]), hat_k,
                                       (aib[0] + relb[0], aib[1] + relb[1] + dy))
                        sc = (abs(c - tgt), abs(dy))
                        if best is None or sc < best[0]:
                            best = (sc, dy, c)
                    dy_best = best[1]
                    entry.setdefault("ajuste_vertical", {})[key] = {"dy": dy_best, "rosto_coberto_masc": round(tgt, 3), "rosto_coberto": round(best[2], 3)}
                entry["sprites_corpo"][key] = spk
                pos = {}
                for act, dirs in body["atlas"].items():
                    for d, seq in dirs.items():
                        v = VIEWS[d]
                        if v not in spk:
                            continue
                        im_m = masc_b["atlas"]["idle"][d][0]
                        aim = hair_anchor(Image.open(DATA / masc_b["masks"][im_m["id"]]), Image.open(DATA / masc_b["images"][im_m["id"]]))
                        rel = (spk[v]["x0"] - kf * aim[0], spk[v]["y0"] - kf * aim[1] + dy_best)
                        for f in seq:
                            af = hair_anchor(Image.open(DATA / body["masks"][f["id"]]), Image.open(DATA / body["images"][f["id"]]))
                            pos[f["id"]] = [round(af[0] + rel[0] - f["ax"], 2), round(af[1] + rel[1] - f["ay"], 2)]
                entry["pos"][key] = pos
                entry.setdefault("fator_cabeca", {})[key] = round(kf, 3)
            out["hats"][vid] = entry
    # ---- penteados: a camada é a CABEÇA inteira da edição (linhas < HEAD_ROWS), que substitui a cabeça do corpo (só masculino:
    # o rosto vem da edição da base masculina). Máscara da camada: pele (recolorível); contorno/olhos/sombras intactos.
    out["hair"] = {}
    HEAD_ROWS = 21
    for hd in sorted((ART / "hair").iterdir()) if (ART / "hair").exists() else []:
        if not (hd / "south.png").exists():
            continue
        views = {}
        for v in ("south", "east", "north"):
            if (hd / f"{v}.png").exists():
                e = np.array(Image.open(hd / f"{v}.png").convert("RGBA"))
                e[HEAD_ROWS:, :, 3] = 0
                views[v] = Image.fromarray(e, "RGBA")
        views["west"] = views["east"].transpose(Image.FLIP_LEFT_RIGHT)
        entry = {"sexo": "masc", "sprites": {}, "pos": {}}
        for v, im in views.items():
            pal = post._palette([hd / f"{v if v != 'west' else 'east'}.png"], 40)
            small = post._shrink(im, scale, pal)
            bb = small.getchannel("A").getbbox()
            crop = small.crop(bb)
            crop.save(lay_dir / f"hair_{hd.name}_{v}.png")
            a = np.array(crop)
            mk = np.zeros(a.shape[:2], dtype="uint8")
            for y in range(a.shape[0]):
                for x in range(a.shape[1]):
                    if a[y, x, 3] > 127:
                        r, g, b = [c / 255.0 for c in a[y, x, :3]]
                        import colorsys
                        h, sat, val = colorsys.rgb_to_hsv(r, g, b)
                        if 5 <= h * 360 <= 34 and val > 0.72 and 0.2 <= sat <= 0.72:
                            mk[y, x] = 1          # pele (recolorível)
                        elif 8 <= h * 360 <= 45 and sat >= 0.3 and 0.2 <= val <= 0.72:
                            mk[y, x] = 2          # cabelo (paleta de cabelo vale também nos penteados novos)
            Image.fromarray((mk * 40).astype("uint8"), "L").save(lay_dir / f"hair_{hd.name}_{v}_m.png")
            entry["sprites"][v] = {"file": f"hero_layers/hair_{hd.name}_{v}.png", "mask": f"hero_layers/hair_{hd.name}_{v}_m.png", "w": crop.width, "h": crop.height, "x0": bb[0], "y0": bb[1]}
        body = ha["bodies"]["masc"]
        pos = {}
        for act, dirs in body["atlas"].items():
            for d, seq in dirs.items():
                v = VIEWS[d]
                idle = body["atlas"]["idle"][d][0]
                ai = hair_anchor(Image.open(DATA / body["masks"][idle["id"]]), Image.open(DATA / body["images"][idle["id"]]))
                for f in seq:
                    af = hair_anchor(Image.open(DATA / body["masks"][f["id"]]), Image.open(DATA / body["images"][f["id"]]))
                    sp = entry["sprites"][v]
                    pos[f["id"]] = [round(sp["x0"] + (af[0] - ai[0]) - f["ax"], 2), round(sp["y0"] + (af[1] - ai[1]) - f["ay"], 2)]
        entry["pos"]["masc"] = pos
        out["hair"][hd.name] = entry
    (DATA / "hero_layers.json").write_text(json.dumps(out))
    print("hero_layers:", {k: {s: len(v["pos"][s]) for s in v["pos"]} for k, v in out["hats"].items()}, out["fabrics"])


if __name__ == "__main__":
    build()
