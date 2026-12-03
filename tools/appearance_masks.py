"""Máscaras de material do protagonista PixelLab (para recolorização sem desenhar arte nova).
Classifica cada pixel opaco do quadro em: 1 pele, 2 cabelo, 3 jaqueta, 4 camisa, 5 calça, 6 botas (0 = contorno/sem troca),
por classe de cor + posição relativa na figura. A recolorização preserva o sombreamento (razão de luminância)."""
import colorsys
import numpy as np
from PIL import Image

MATERIAIS = {1: "pele", 2: "cabelo", 3: "jaqueta", 4: "camisa", 5: "calca", 6: "botas"}


# Configuracao por corpo (M18): corpos novos tem roupa/pele de outras cores; o padrao reproduz EXATAMENTE a regra antiga (corpos masc_medio/fem_media).
CFG_PADRAO = {"jaqueta": ((195, 235), 0.25), "pele": ((5, 24), 0.2, 0.55, 0.68), "cabelo_yr": 0.27, "botas_yr": 0.84, "barba_yr": 0.0, "escuro_v": 0.30}
CFG = {
    # camisa verde = jaqueta; pele bronzeada (v mais baixo e matiz um pouco mais amplo); barba entra como cabelo ate yr 0.36
    "masc_robusto": {"jaqueta": ((70, 165), 0.18), "pele": ((5, 32), 0.22, 0.85, 0.50), "cabelo_yr": 0.22, "botas_yr": 0.86, "barba_yr": 0.36, "escuro_v": 0.22},
}


def classify(rgb, yr, cfg=None):
    c = cfg or CFG_PADRAO
    r, g, b = [v / 255.0 for v in rgb]
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    h *= 360
    (jlo, jhi), jsmin = c["jaqueta"]
    if jlo <= h <= jhi and s > jsmin:
        return 3
    if s < 0.2 and v > 0.55:
        return 4
    (plo, phi), psmin, psmax, pvmin = c["pele"]
    if v > pvmin and plo <= h <= phi and psmin <= s <= psmax and yr >= c["cabelo_yr"] - (0.0 if pvmin > 0.6 else 0.08):
        return 1
    if yr < c["cabelo_yr"]:
        return 2
    if c["barba_yr"] and yr < c["barba_yr"] and v < 0.5 and (h <= 45 or h >= 340):
        return 2
    if yr > c["botas_yr"]:
        return 6 if v >= 0.2 else 0
    if v < c["escuro_v"]:
        return 0
    return 5


def mask_for(img, corpo=None):
    a = np.array(img.convert("RGBA"))
    ys, xs = np.nonzero(a[..., 3] > 127)
    top, bot = ys.min(), ys.max()
    m = np.zeros(a.shape[:2], dtype="uint8")
    for y, x in zip(ys, xs):
        m[y, x] = classify(a[y, x, :3], (y - top) / max(bot - top, 1), CFG.get(corpo))
    return _despeckle(m, a[..., 3] > 127)


def _despeckle(m, opaque, passes=3):
    """Pixels isolados (poucos vizinhos do mesmo material) passam ao material dominante da vizinhança:
    realces de pele/camisa dentro da jaqueta etc. não podem virar manchas ao recolorir."""
    h, w = m.shape
    for _ in range(passes):
        out = m.copy()
        for y in range(h):
            for x in range(w):
                if not opaque[y, x] or m[y, x] == 0:
                    continue
                nb = []
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        if (dy or dx) and 0 <= y + dy < h and 0 <= x + dx < w and opaque[y + dy, x + dx]:
                            nb.append(int(m[y + dy, x + dx]))
                same = nb.count(int(m[y, x]))
                if same <= 2 and nb:
                    cand = [(nb.count(k), k) for k in set(nb) if k != int(m[y, x]) and k != 0]
                    if cand:
                        n, k = max(cand)
                        if n >= 4:
                            out[y, x] = k
        m = out
    return m


def materials_summary(frames_masks):
    """Cor-base e luminância média de cada material (para a razão de sombreamento)."""
    acc = {k: [] for k in MATERIAIS}
    for img, m in frames_masks:
        a = np.array(img.convert("RGBA"))
        for k in MATERIAIS:
            px = a[(m == k)][:, :3]
            if len(px):
                acc[k].append(px)
    out = {}
    for k, lst in acc.items():
        if not lst:
            continue          # material ausente neste corpo (ex.: sem camisa visivel)
        px = np.concatenate(lst).astype(float)
        mean = px.mean(axis=0)
        lum = float((px @ np.array([0.299, 0.587, 0.114])).mean())
        out[MATERIAIS[k]] = {"id": k, "base": [round(float(c)) for c in mean], "lum": round(lum, 2)}
    return out


def save_mask(m, path):
    Image.fromarray((m * 40).astype("uint8"), "L").save(path)
