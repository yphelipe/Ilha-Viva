"""Deterministic post-step for PixelLab frames (documented, no drawing): premultiplied box downscale to scene scale,
palette snap to the sprite's own most frequent colours, optional remap of off-model hues, optional horizontal mirror.
Output goes to godot/art_pixellab/<kind>/_post/<name>/ and is what animal_sets.py consumes."""
import hashlib, json, shutil
from pathlib import Path
import numpy as np
from PIL import Image

ART = Path(__file__).resolve().parents[1] / "godot/art_pixellab"


def _palette(files, n=24):
    cols = {}
    for f in files:
        a = np.array(Image.open(f).convert("RGBA")).reshape(-1, 4)
        for p in a[a[:, 3] > 127]:
            cols[tuple(int(x) for x in p[:3])] = cols.get(tuple(int(x) for x in p[:3]), 0) + 1
    return [c for c, _ in sorted(cols.items(), key=lambda x: -x[1])[:n]]


def _shrink(im, f, pal):
    im = im.convert("RGBA")
    w, h = im.size
    nw, nh = max(1, round(w * f)), max(1, round(h * f))
    arr = np.array(im).astype(float)
    a = arr[..., 3:4] / 255.0
    pm = np.concatenate([arr[..., :3] * a, arr[..., 3:]], axis=2)
    q = np.array(Image.fromarray(pm.astype("uint8"), "RGBA").resize((nw, nh), Image.BOX)).astype(float)
    al = q[..., 3:4]
    rgb = np.where(al > 0, q[..., :3] / np.maximum(al / 255.0, 1e-3), 0)
    p = np.array(pal, dtype=float)
    idx = ((rgb[:, :, None, :] - p[None, None, :, :]) ** 2).sum(-1).argmin(-1)
    out = np.zeros((nh, nw, 4), dtype="uint8")
    out[..., :3] = p[idx]
    out[..., 3] = np.where(al[..., 0] > 110, 255, 0)
    return Image.fromarray(out, "RGBA")


def _shrink_mode(im, f, pal):
    """[TESTADO E REJEITADO no M09.2: piorou coelho/cardeal, contorno escuro domina; manter média BOX] Downscale por cor dominante: cada pixel de destino recebe a cor mais frequente (ponderada por saturação/escuridão do contorno)
    da sua área na origem, sem misturar cores; contorno escuro com cobertura >= 35% da área vence. Mantém silhueta e contraste em sprites pequenos."""
    im = im.convert("RGBA")
    w, h = im.size
    nw, nh = max(1, round(w * f)), max(1, round(h * f))
    src = np.array(im)
    out = np.zeros((nh, nw, 4), dtype="uint8")
    p = np.array(pal, dtype=float)
    for y in range(nh):
        y0, y1 = int(y / f), max(int(y / f) + 1, int(np.ceil((y + 1) / f)))
        for x in range(nw):
            x0, x1 = int(x / f), max(int(x / f) + 1, int(np.ceil((x + 1) / f)))
            blk = src[y0:y1, x0:x1].reshape(-1, 4)
            opaque = blk[blk[:, 3] > 127]
            if len(opaque) < 0.45 * len(blk):
                continue
            lum = opaque[:, :3].astype(float) @ np.array([0.3, 0.59, 0.11])
            dark = opaque[lum < 70]
            edge = len(opaque) < 0.9 * len(blk)
            if len(dark) >= (0.3 if edge else 0.6) * len(blk):
                col = dark[:, :3].mean(0)
            else:
                keys, cnt = np.unique((opaque[:, :3] // 24), axis=0, return_counts=True)
                k = keys[cnt.argmax()]
                sel = opaque[(opaque[:, :3] // 24 == k).all(1)]
                col = sel[:, :3].mean(0)
            out[y, x, :3] = p[((p - col) ** 2).sum(1).argmin()]
            out[y, x, 3] = 255
    return Image.fromarray(out, "RGBA")


def _soften_outline(im, to=(74, 50, 40), amount=0.55):
    """Contorno externo muito escuro (luminância < 70) é aproximado de um marrom escuro; só pixels de borda."""
    a = np.array(im).astype(float)
    op = a[..., 3] > 127
    h, w = op.shape
    for y in range(h):
        for x in range(w):
            if op[y, x]:
                edge = any((not (0 <= y + dy < h and 0 <= x + dx < w)) or (not op[y + dy, x + dx]) for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                if edge and (a[y, x, :3] @ np.array([0.299, 0.587, 0.114])) < 70:
                    a[y, x, :3] = a[y, x, :3] * (1 - amount) + np.array(to) * amount
    return Image.fromarray(a.astype("uint8"), "RGBA")


def _remap_blue(im, to):
    a = np.array(im)
    m = (a[..., 3] > 0) & (a[..., 2].astype(int) > a[..., 1].astype(int) + 8)   # navy / violet cast (blue above green); warm animal coats never trigger it
    a[m, :3] = to
    return Image.fromarray(a, "RGBA")


def native_len(kind, src_sub, d="east"):
    ws = []
    for f in sorted((ART / kind / src_sub).glob(f"{d}_*.png")):
        b = Image.open(f).convert("RGBA").getchannel("A").point(lambda a: 255 if a > 127 else 0).getbbox()
        ws.append(b[2] - b[0])
    ws.sort()
    return ws[len(ws) // 2]


def process(kind, src_sub, name, scale=1.0, dirs=("east",), mirror_west=False, drop_first=False, blue_to=None, palette_from=None, target_len=None, target_h=None, soften=False, mirror_east=False, modo="media"):
    src = ART / kind / src_sub
    if target_len:
        scale = round(target_len / native_len(kind, src_sub, dirs[0]), 4)
    if target_h:
        hs = []
        for d0 in dirs:
            for f in sorted(src.glob(f"{d0}_*.png")):
                b = Image.open(f).convert("RGBA").getchannel("A").point(lambda a: 255 if a > 127 else 0).getbbox()
                hs.append(b[3] - b[1])
        hs.sort()
        scale = round(target_h / hs[len(hs) // 2], 4)
    dst = ART / kind / "_post" / name
    if dst.exists():
        shutil.rmtree(dst)
    dst.mkdir(parents=True, exist_ok=True)
    pal_files = sorted((ART / kind / (palette_from or src_sub)).glob("east_*.png")) or sorted(src.glob("*_*.png"))
    pal = _palette(pal_files)
    if blue_to:
        pal = [c for c in pal if not (c[2] > c[1] + 8)]
        pal.append(tuple(blue_to))
    man = {"source": f"{kind}/{src_sub}", "scale": scale, "mirror_west": mirror_west, "files": {}}
    for d in dirs:
        fs = sorted(src.glob(f"{d}_*.png"))
        if drop_first and len(fs) > 8:
            fs = fs[1:]
        for i, f in enumerate(fs):
            im = Image.open(f).convert("RGBA")
            if blue_to:
                im = _remap_blue(im, blue_to)
            im = (_shrink_mode(im, scale, pal) if modo == "dominante" else _shrink(im, scale, pal)) if scale != 1.0 else im
            if soften:
                im = _soften_outline(im)
            p = dst / f"{d}_{i:02}.png"
            im.save(p)
            man["files"][p.name] = hashlib.sha256(p.read_bytes()).hexdigest()
            if d == "west" and mirror_east:
                pe = dst / f"east_{i:02}.png"
                im.transpose(Image.FLIP_LEFT_RIGHT).save(pe)
                man["files"][pe.name] = hashlib.sha256(pe.read_bytes()).hexdigest()
            if d == "east" and mirror_west:
                pw = dst / f"west_{i:02}.png"
                im.transpose(Image.FLIP_LEFT_RIGHT).save(pw)
                man["files"][pw.name] = hashlib.sha256(pw.read_bytes()).hexdigest()
    (dst / "manifest.json").write_text(json.dumps(man, indent=1))
    return f"_post/{name}"
