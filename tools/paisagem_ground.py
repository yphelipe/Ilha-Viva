#!/usr/bin/env python3
"""Compositor de terreno PixelLab (lote 2). Lê as máscaras de caminho/rio do chão ORIGINAL (godot/data/ground_orig_s<N>.png, copiado na 1ª execução),
escolhe tiles Wang pelos 4 cantos (tilesets de godot/art_pixellab/paisagem/<id>/tileset.json) e grava godot/data/ground_s<N>.png. Preserva ponte e placas
do original. Nada é gerado aqui (0 créditos). Gradação por estação: matiz/saturação/brilho aplicados à composição final.
Uso: python tools/paisagem_ground.py [tamanho_tile=32]"""
import json, base64, io, sys, shutil, colorsys
from pathlib import Path
import numpy as np
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot/art_pixellab/paisagem"
DATA = ROOT / "godot/data"
TS = 32
USE_PASTO = False

def load_tileset(tid):
    p = ART / tid / "tileset.json"
    if not p.exists(): return None
    d = json.loads(p.read_text()); tiles = {}
    for tl in d["tileset"]["tiles"]:
        c = tl["corners"]; key = "".join(c[k][0] for k in ("NW", "NE", "SW", "SE"))   # u = upper, l = lower
        im = tl["image"]; b = im.get("base64") if isinstance(im, dict) else im
        tiles[key] = Image.open(io.BytesIO(base64.b64decode(b))).convert("RGBA")
    # a API chama os terrenos de "lower"/"upper", mas qual é qual na imagem varia: o terreno-base (grama) é o MAIS VERDE entre llll e uuuu
    def greenness(im):
        m = np.array(im.convert("RGB")).reshape(-1, 3).mean(0); return m[1] - 0.5 * (m[0] + m[2])
    gl = "u" if greenness(tiles["uuuu"]) >= greenness(tiles["llll"]) else "l"
    return {"tiles": tiles, "base": gl, "feat": "l" if gl == "u" else "u", "size": tiles["uuuu"].width}

def classify(img):
    a = np.array(img.convert("RGB")).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    path = (r > 170) & (g > 140) & (b < 140) & (r - b > 45)            # areia/terra clara do caminho
    water = (b > r + 20) & (b > 90)                                      # azul do rio
    return path, water

def pick(ts, v, cx, cy):
    """Tile cujos 4 cantos casam com os vértices (v=True: terreno 'feature' do tileset, ex.: caminho/água; False: terreno-base)."""
    key = "".join(ts["feat"] if v[cy + dy, cx + dx] else ts["base"] for dy, dx in ((0, 0), (0, 1), (1, 0), (1, 1)))
    return ts["tiles"].get(key)

def vertices(mask, th):
    h, w = mask.shape; nx, ny = -(-w // TS) + 1, -(-h // TS) + 1
    v = np.zeros((ny, nx), dtype=bool)
    for j in range(ny):
        for i in range(nx):
            x0, x1 = max(0, i * TS - TS // 2), min(w, i * TS + TS // 2); y0, y1 = max(0, j * TS - TS // 2), min(h, j * TS + TS // 2)
            v[j, i] = mask[y0:y1, x0:x1].mean() > th if x1 > x0 and y1 > y0 else False
    return v

def _refine_dirt(rgb, dirt):
    """M09.2 (pós-processamento, sem crédito): a terra/areia dos caminhos ganha grão determinístico em blocos de 2 px (+-4% de luz),
    seixos esparsos escuros e uma borda externa 10% mais escura onde encosta na grama, para romper o aspecto chapado."""
    h, w = dirt.shape
    yy, xx = np.mgrid[0:h, 0:w]
    hsh = ((xx // 2) * 73856093 ^ (yy // 2) * 19349663) & 0xFFFF
    grain = ((hsh % 1000) / 1000.0 - 0.5) * 0.14
    pebble = ((hsh % 997) < 9)
    out = rgb.copy()
    m = dirt[..., None]
    out = np.where(m, out * (1.0 + grain[..., None]), out)
    out = np.where((dirt & pebble)[..., None], out * 0.78, out)
    nb = np.zeros_like(dirt)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        nb |= ~np.roll(np.roll(dirt, dy, 0), dx, 1)
    edge = dirt & nb
    out = np.where(edge[..., None], out * 0.80, out)
    return out


def grade(im, hue=0.0, sat=1.0, val=1.0, tint=(0, 0, 0), dirt_sat=None):
    """Gradação: grama/água e terra recebem saturação própria (a terra mantém o calor; a grama assenta no verde-oliva do cenário)."""
    a = np.array(im.convert("RGBA")).astype(float) / 255.0
    rgb = a[..., :3]
    gray = (rgb * np.array([0.299, 0.587, 0.114])).sum(-1, keepdims=True)
    dirt = ((rgb[..., 0] >= rgb[..., 1] - 0.01) & (rgb[..., 2] < rgb[..., 0]))[..., None]
    s = np.where(dirt, dirt_sat if dirt_sat is not None else sat, sat)
    rgb = gray + (rgb - gray) * s
    rgb = rgb * val + np.array(tint) / 255.0
    rgb = _refine_dirt(rgb, dirt[..., 0])
    a[..., :3] = np.clip(rgb, 0, 1)
    return Image.fromarray((a * 255).astype("uint8"), "RGBA")

_TOK = None
def _tokens():
    global _TOK
    if _TOK is None:
        _TOK = json.loads((ROOT / "godot/design/linguagem_artistica_m13.json").read_text())["cenario"]["estacoes"]
    return _TOK

def _hex(c):
    c = c.lstrip("#")
    return np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)], dtype=float) / 255.0

def _ramp(t, cols):
    """Mapa de gradiente de 3 paradas: t em 0..1 -> cor."""
    c0, c1, c2 = [_hex(x) for x in cols]
    t = t[..., None]
    lo = c0 + (c1 - c0) * np.clip(t * 2.0, 0, 1)
    return np.where(t < 0.5, lo, c1 + (c2 - c1) * np.clip((t - 0.5) * 2.0, 0, 1))

def _patches(shape, seed, cell, amp, levels=0):
    """Ruído de baixa frequência em -amp..amp (determinístico por estação), com borda DITHERADA em blocos 2x2 e, se `levels`, posterizado:
    manchas de pixel art de bordas duras, não borrões."""
    rng = np.random.default_rng(1000 + seed)
    h, w = shape
    g = rng.random((h // cell + 3, w // cell + 3))
    big = np.array(Image.fromarray((g * 255).astype("uint8")).resize((w + 3 * cell, h + 3 * cell), Image.BICUBIC)).astype(float) / 255.0
    v = big[:h, :w]
    hh, ww = (h + 1) // 2, (w + 1) // 2
    jit = np.kron(rng.random((hh, ww)), np.ones((2, 2)))[:h, :w] - 0.5
    v = np.clip(v + jit * 0.10, 0, 1)
    if levels:
        v = np.floor(v * levels) / (levels - 1) if levels > 1 else v
        v = np.clip(v, 0, 1)
    return (v - 0.5) * 2.0 * amp

def grade_season(im, s):
    """M14: paleta POR MATERIAL e estação (não é filtro global). Grama, terra/caminho e água têm rampas próprias (tokens do cenário),
    aplicadas por luminância e misturadas com o original para preservar a textura; terra recebe depois o refino de grão/borda."""
    tk = _tokens()[str(s)]
    a = np.array(im.convert("RGBA")).astype(float) / 255.0
    rgb = a[..., :3]
    lum = (rgb * np.array([0.299, 0.587, 0.114])).sum(-1)
    water = (rgb[..., 2] > rgb[..., 0] + 0.05)
    green = (rgb[..., 1] > np.maximum(rgb[..., 0], rgb[..., 2]) + 0.012) & ~water
    dirt = ~green & ~water
    out = rgb.copy()
    for name, m in (("grama", green), ("terra", dirt), ("agua", water)):
        if not m.any():
            continue
        lo, hi = np.percentile(lum[m], 4), np.percentile(lum[m], 96)
        t = np.clip((lum - lo) / max(hi - lo, 1e-4), 0, 1)
        if name == "grama":
            t = np.clip(t + _patches(t.shape, s, 11, 0.15, 4), 0, 1)   # manchas amplas: o campo deixa de ser uma cor chapada
        tgt = _ramp(t, tk[name])
        if name == "grama":
            # manchas de matiz secundário (flores/folhas secas/neve rala) vindas dos acentos da estação
            acc = [_hex(x) for x in tk["acentos"]]
            for j, c in enumerate(acc):
                m2 = _patches(t.shape, s * 7 + j, 17, 1.0) > (0.74 if s != 3 else 0.82)
                tgt = np.where(m2[..., None], tgt * 0.78 + c * 0.22, tgt)
        k = float(tk["mix"][name])
        out = np.where(m[..., None], rgb * (1 - k) + tgt * k, out)
    out = _refine_dirt(out, dirt)
    a[..., :3] = np.clip(out, 0, 1)
    return Image.fromarray((a * 255).astype("uint8"), "RGBA")

SEASONS = {   # primavera, verão, outono, inverno: (saturação, brilho, tinta RGB somada)
    0: dict(sat=0.62, val=0.90, tint=(-4, -2, -6), dirt_sat=0.95), 1: dict(sat=0.70, val=0.94, tint=(6, 2, -12), dirt_sat=1.0),
    2: dict(sat=0.58, val=0.90, tint=(24, 4, -24), dirt_sat=0.9), 3: dict(sat=0.30, val=1.10, tint=(12, 18, 36))}

def grade_winter(im):
    """Inverno: neve sobre a composição de primavera (textura da grama preservada), terra com poeira de neve, água com gelo fino."""
    a = np.array(im.convert("RGBA")).astype(float)
    rgb = a[..., :3]
    green = (rgb[..., 1] > rgb[..., 0] + 4) & (rgb[..., 1] >= rgb[..., 2])
    water = (rgb[..., 2] > rgb[..., 0] + 14)
    dirt = ~green & ~water
    lum = (rgb * np.array([0.299, 0.587, 0.114])).sum(-1, keepdims=True)
    snow = np.array([246.0, 250.0, 255.0]) * (0.9 + 0.1 * (lum / 255.0 - lum.mean() / 255.0) * 4.0).clip(0.82, 1.04)
    for m, k in ((green, 0.88), (dirt, 0.58), (water, 0.40)):
        tgt = snow if m is not water else np.array([205.0, 228.0, 240.0]) * np.ones_like(rgb)
        rgb = np.where(m[..., None], rgb * (1 - k) + tgt * k, rgb)
    a[..., :3] = rgb.clip(0, 255)
    return Image.fromarray(a.astype("uint8"), "RGBA")

def smooth(mask, r=5):
    """Suaviza a máscara (média em janela) para o rio não herdar degraus; limiar 0.5 recupera a borda."""
    from PIL import ImageFilter
    im = Image.fromarray((mask * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(r))
    return np.array(im) > 127

def pasture_vertices(shape, vp, vw, h, w):
    """Manchas de pasto (ruído de valor de baixa frequência, semente fixa), longe de caminho, rio e do pátio das construções."""
    ny, nx = shape
    rng = np.random.default_rng(23)
    gy, gx = ny // 6 + 2, nx // 6 + 2
    g = rng.random((gy, gx))
    v = np.zeros(shape, dtype=bool)
    for j in range(ny):
        for i in range(nx):
            fy, fx = j / 6.0, i / 6.0
            y0, x0 = int(fy), int(fx); ty, tx = fy - y0, fx - x0
            ty, tx = ty * ty * (3 - 2 * ty), tx * tx * (3 - 2 * tx)
            n = (g[y0, x0] * (1 - tx) + g[y0, x0 + 1] * tx) * (1 - ty) + (g[y0 + 1, x0] * (1 - tx) + g[y0 + 1, x0 + 1] * tx) * ty
            px, py = i * TS, j * TS
            yard = 600 <= px <= 1260 and 170 <= py <= 500
            v[j, i] = n > 0.56 and not yard
    from PIL import ImageFilter
    near = np.array(Image.fromarray(((vp | vw) * 255).astype("uint8")).filter(ImageFilter.MaxFilter(5))) > 0
    return v & ~near

def build(seasons=(0, 1, 2, 3), prefix="ground", keep_regions=True, overlay=None):
    global TS
    t_path = load_tileset("grama_caminho16") or load_tileset("grama_caminho")
    t_water = load_tileset("grama_rio16") or load_tileset("grama_rio")
    t_snow = load_tileset("neve_caminho16") or load_tileset("neve_caminho")
    t_pasto = load_tileset("grama_pasto16") if USE_PASTO else None   # técnica reprovada no M08 (2 tentativas): desligada
    if t_path:
        TS = t_path["size"]
    if not t_path:
        print("sem tileset de caminho: nada a fazer"); return
    for s in seasons:
        src = DATA / f"{prefix}_s{s}.png"; orig = DATA / f"ground_orig{prefix[6:]}_s{s}.png"
        if not orig.exists():
            if not src.exists(): continue
            shutil.copy2(src, orig)
        base = Image.open(orig).convert("RGBA"); w, h = base.size
        path_m, water_m = classify(base)
        vp, vw = vertices(path_m, 0.40), vertices(smooth(water_m), 0.45)
        tp = t_path           # inverno: gradação sobre a composição normal (o tileset de neve gerado ficou liso demais; mantido só como registro)
        vpa = pasture_vertices(vp.shape, vp, vw, h, w) if t_pasto else None
        out = Image.new("RGBA", (w, h))
        for cy in range(-(-h // TS)):
            for cx in range(-(-w // TS)):
                tile = None
                if t_water and any(vw[cy + dy, cx + dx] for dy, dx in ((0, 0), (0, 1), (1, 0), (1, 1))):
                    tile = pick(t_water, vw, cx, cy)
                if tile is None and vpa is not None and any(vpa[cy + dy, cx + dx] for dy, dx in ((0, 0), (0, 1), (1, 0), (1, 1))) and not any(vp[cy + dy, cx + dx] for dy, dx in ((0, 0), (0, 1), (1, 0), (1, 1))):
                    tile = pick(t_pasto, vpa, cx, cy)
                if tile is None:
                    tile = pick(tp, vp, cx, cy)
                if tile is not None:
                    out.alpha_composite(tile, (cx * TS, cy * TS))
        out = out.crop((0, 0, w, h))
        if overlay is not None:                       # M17: solos por região (tilesets PixelLab) antes da gradação sazonal
            out = overlay(out, path_m, water_m, s)
        out = grade_season(out, 0) if s == 3 else grade_season(out, s)
        if s == 3:
            out = grade_winter(out)
        # M17: ponte e placas 100% PixelLab (godot/art_pixellab/m17/ponte), no lugar dos recortes assados do original (IV: ponte legada substituída).
        # Posições = as das peças originais; a ponte é plana (o herói passa por cima), as placas apontam como antes (esquerda, direita, direita).
        if keep_regions:
            pdir = ROOT / "godot/art_pixellab/m17/ponte"
            bridge = Image.open(pdir / "ponte_b.png").convert("RGBA")
            out.alpha_composite(bridge, (468, 358))
            sign = Image.open(pdir / "placa_e.png").convert("RGBA")
            for (x0, y0, x1, y1), flip in (((672, 386, 690, 408), False), ((754, 442, 772, 466), True), ((938, 418, 958, 440), True)):
                sp = sign.transpose(Image.FLIP_LEFT_RIGHT) if flip else sign
                out.alpha_composite(sp, ((x0 + x1) // 2 - sp.width // 2, y1 - sp.height + 2))
        out.save(src)
        print(f"ground_s{s}.png composto de tiles PixelLab ({w}x{h})")

if __name__ == "__main__":
    if len(sys.argv) > 1: TS = int(sys.argv[1])
    build()
