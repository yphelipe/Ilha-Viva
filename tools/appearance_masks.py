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
    # corpos com paleta propria: classificacao por ANCORAS de cor (distancia de cromaticidade, que e quase invariante ao sombreamento) + posicao
    "masc_esguio": {"ancoras": {1: [(248, 168, 120), (216, 120, 88), (200, 140, 100)], 2: [(200, 152, 56), (152, 104, 40), (232, 190, 90)], 3: [(152, 56, 40), (120, 24, 24), (104, 24, 24), (136, 40, 24), (88, 16, 24)], 4: [(240, 224, 196), (200, 184, 160)], 5: [(56, 72, 104), (40, 40, 72), (72, 96, 136)]}, "cabelo_yr": 0.22, "botas_yr": 0.86, "escuro_v": 0.2},
    "fem_robusta": {"ancoras": {1: [(168, 88, 56), (136, 56, 40), (120, 56, 40), (190, 110, 72)], 2: [(120, 8, 40), (200, 30, 50), (56, 40, 56)], 3: [(216, 152, 72), (136, 88, 40), (180, 120, 56)], 4: [(230, 220, 190)], 5: [(56, 104, 104), (24, 56, 88), (40, 80, 90), (80, 140, 136)], 6: [(88, 40, 24), (72, 32, 24), (56, 24, 24), (104, 56, 32)]}, "cabelo_yr": 0.24, "botas_yr": 0.86, "escuro_v": 0.16},
    "fem_esguia": {"ancoras": {1: [(248, 184, 136), (216, 140, 100)], 2: [(72, 40, 40), (104, 56, 56), (40, 24, 40), (72, 40, 56)], 3: [(184, 200, 200), (136, 168, 168), (104, 120, 152), (72, 88, 120), (152, 184, 184), (104, 136, 152)], 4: [(240, 240, 240)], 5: [(88, 56, 40), (72, 40, 32), (104, 64, 48)]}, "cabelo_yr": 0.50, "rosto_yr": 0.22, "botas_yr": 0.87, "escuro_v": 0.2, "corte_cabelo_calca": 0.50},
    "masc_robusto": {"jaqueta": ((70, 165), 0.18), "pele": ((5, 32), 0.22, 0.85, 0.50), "cabelo_yr": 0.22, "botas_yr": 0.86, "barba_yr": 0.36, "escuro_v": 0.22},
}


def _unit(c):
    n = max(float(np.linalg.norm(c)), 1.0)
    return np.array(c, dtype=float) / n


def classify_ancoras(rgb, yr, c):
    """Material pelo ancora de cor mais proxima (cromaticidade + 30% da luminancia); regioes: cabelo so acima de cabelo_yr,
    botas abaixo de botas_yr, e cabelo/calca de mesma familia de cor decididos pela posicao (corte_cabelo_calca)."""
    r, g, b = [v / 255.0 for v in rgb]
    h, sat, v = colorsys.rgb_to_hsv(r, g, b)
    if v < c["escuro_v"]:
        return 0
    u = _unit(rgb)
    lum = 0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2]
    dist = {}
    for mid, lst in c["ancoras"].items():
        dist[mid] = min(float(np.linalg.norm(u - _unit(a))) * 255.0 + 0.3 * abs(lum - (0.299 * a[0] + 0.587 * a[1] + 0.114 * a[2])) for a in lst)
    best = min(dist, key=dist.get)
    corte = c.get("corte_cabelo_calca")
    if corte is not None and best in (2, 5) and abs(dist.get(2, 999) - dist.get(5, 999)) < 25:
        best = 2 if yr < corte else 5
    if best == 2 and yr > c["cabelo_yr"]:
        best = 5 if 5 in dist else 0
    if best == 5 and yr < 0.4:
        best = 2 if yr < c["cabelo_yr"] else 3
    if best == 6 and yr <= c["botas_yr"]:
        best = 1                                  # ancora de bota perto de sombra de pele: so vale na faixa dos pes
    ry = c.get("rosto_yr", c["cabelo_yr"])          # altura da cabeca (cabelo_yr pode ser maior: trancas/rabo de cavalo descem)
    if best == 3 and ry - 0.04 <= yr < ry + 0.06 and 1 in dist:
        best = 1                                  # rosto: tom avermelhado e bochecha, nao roupa
    if best in (3, 4) and yr < ry - 0.04:
        best = 2                                  # acima do pescoco nao ha roupa: tom vermelho/azul no cabelo e sombra do cabelo
    if yr > c["botas_yr"] and (best in (2, 5, 3) or (best == 1 and dist.get(6, 999) < dist[1])):
        return 6
    return best


def classify(rgb, yr, cfg=None):
    c = cfg or CFG_PADRAO
    if "ancoras" in c:
        return classify_ancoras(rgb, yr, c)
    r, g, b = [v / 255.0 for v in rgb]
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    h *= 360
    if c.get("calca") and yr > c["calca"][2]:                        # corpos novos: calca azul/verde-agua na metade de baixo nao e jaqueta
        (clo, chi), csmin = c["calca"][0], c["calca"][1]
        if clo <= h <= chi and s > csmin:
            return 5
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
