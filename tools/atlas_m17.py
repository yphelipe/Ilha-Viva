#!/usr/bin/env python3
"""M17 atlas territorial 2x2 (IV-01/02/03/04/08): relevo -> hidrologia -> solos -> uso -> habitats -> circulação -> lotes, nesta ordem (geografia antes de implantação).
Determinístico (semente fixa), só numpy/PIL. Mundo 3072x1568 px (2x2 regiões de 1536x784), régua 20,6 px/m, célula 8 px (~0,39 m).
Hipóteses documentadas (não são medições): relevo sintético em metros calibrado na régua do jogo (a região 1 tem ~75x38 m); amplitudes de 0 a ~14 m;
solos por regras de declividade/umidade/posição (pedologia simplificada, ver GEOGRAFIA_ARQUITETURA_E_PLANEJAMENTO_TERRITORIAL.md).
Preserva o que existe: rio e estrada da região 1 vêm de godot/data/field.json e ground_orig_s0.png (arte aprovada); o que muda são as regiões 2, 3 e 4 e a rede viária nova.
Saída: godot/design/atlas_m17.json + camadas em godot/design/atlas_m17/*.png + diagnósticos em qa/m17/atlas/*.png.
Uso: python tools/atlas_m17.py [--audit]"""
import json, heapq, math, sys, hashlib
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / "godot"
OUT = GODOT / "design" / "atlas_m17"
QA = ROOT / "qa" / "m17" / "atlas"
CELL = 8
WX, WY = 3072, 1568
NX, NY = WX // CELL, WY // CELL
REG_W, REG_H = 1536, 784
PXM = 20.6
SEED = 1701
REGIOES = {
    "propriedade": {"id": 1, "rect": [0, 0, 1536, 784], "nome": "Propriedade do Vale"},
    "povoado": {"id": 2, "rect": [1536, 0, 3072, 784], "nome": "Povoado e Lagoa"},
    "campos_baixos": {"id": 3, "rect": [0, 784, 1536, 1568], "nome": "Campos Baixos e Ribeirão"},
    "mata_alta": {"id": 4, "rect": [1536, 784, 3072, 1568], "nome": "Mata Alta e Mirante"},
}
# legendas (IDs estáveis; nunca renumerar: o jogo e os testes leem estes números)
SOLOS = {1: "aluvial_franco", 2: "varzea_hidromorfico", 3: "franco_argiloso_coluvio", 4: "argiloso_pesado_planalto", 5: "arenoso_cume", 6: "pedregoso_raso", 7: "humus_mata"}
SOLO_PROP = {  # drenagem 0..1 (1 = bem drenado), fertilidade 0..1, uso preferencial
    1: (0.55, 0.90, "lavoura"), 2: (0.10, 0.75, "pasto úmido/arroz/juncos"), 3: (0.60, 0.65, "pasto e pomar"), 4: (0.30, 0.45, "pasto de inverno"),
    5: (0.95, 0.30, "pomar seco/cultura de sequeiro"), 6: (0.85, 0.15, "pedreira/mata rala"), 7: (0.70, 0.60, "mata"),
}
USOS = {0: "campo", 1: "agua", 2: "mata_alta", 3: "mata", 4: "pasto", 5: "lavoura", 6: "varzea", 7: "pomar", 8: "povoado", 9: "estrada", 10: "pedregal", 11: "quintal", 12: "horta", 13: "campo_baixo"}
HABITATS = {0: "campo", 1: "lagoa", 2: "margem_umida", 3: "riacho", 4: "riacho_largo", 5: "mata_borda", 6: "mata_ampla", 7: "clareira", 8: "pasto", 9: "quintal", 10: "montanha", 11: "varzea", 12: "pedregal"}

def vnoise(rng, scale_cells, amp):
    """Ruído de valor bicúbico: grade aleatória pequena ampliada para NYxNX."""
    gw, gh = max(2, int(NX / scale_cells) + 3), max(2, int(NY / scale_cells) + 3)
    g = rng.random((gh, gw)).astype(np.float32)
    im = Image.fromarray(g, mode="F").resize((int(gw * scale_cells), int(gh * scale_cells)), Image.BICUBIC)
    a = np.asarray(im)[:NY, :NX]
    return (a - 0.5) * 2.0 * amp

def fbm(rng, base_cells, octaves, amp):
    out = np.zeros((NY, NX), np.float32)
    for o in range(octaves):
        out += vnoise(rng, base_cells / (2 ** o), amp / (3.2 ** o))
    return out

def gx_gy():
    ys, xs = np.mgrid[0:NY, 0:NX]
    return (xs + 0.5) * CELL, (ys + 0.5) * CELL

def gauss(cx, cy, sx, sy, amp, ang=0.0):
    X, Y = gx_gy()
    dx, dy = X - cx, Y - cy
    c, s = math.cos(ang), math.sin(ang)
    u, v = dx * c + dy * s, -dx * s + dy * c
    return (amp * np.exp(-0.5 * ((u / sx) ** 2 + (v / sy) ** 2))).astype(np.float32)

def poly_mask(points):
    im = Image.new("L", (NX, NY), 0)
    ImageDraw.Draw(im).polygon([(x / CELL, y / CELL) for x, y in points], fill=255)
    return np.asarray(im) > 0

def line_mask(points, width_px):
    im = Image.new("L", (NX, NY), 0)
    d = ImageDraw.Draw(im)
    w = max(1, int(round(width_px / CELL)))
    pts = [(x / CELL, y / CELL) for x, y in points]
    d.line(pts, fill=255, width=w)
    for p in pts:
        r = w / 2
        d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=255)
    return np.asarray(im) > 0

def catmull(points, n=12):
    pts = [points[0]] + list(points) + [points[-1]]
    out = []
    for i in range(1, len(pts) - 2):
        p0, p1, p2, p3 = [np.array(p, float) for p in pts[i - 1:i + 3]]
        for k in range(n):
            t = k / n
            out.append(tuple(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3)))
    out.append(tuple(points[-1]))
    return out

def meander(pts, amp, wl, seed):
    """Desloca lateralmente a polilinha por uma onda suave (meandro) para o canal não ficar reto; extremos preservados."""
    a = np.array(pts, float); r = np.random.default_rng(seed)
    ph1, ph2 = r.random() * 6.28, r.random() * 6.28
    out = [tuple(a[0])]
    acc = 0.0
    for k in range(1, len(a) - 1):
        acc += float(np.linalg.norm(a[k] - a[k - 1]))
        t = a[k + 1] - a[k - 1]; n = np.array([-t[1], t[0]]); n /= max(np.linalg.norm(n), 1e-6)
        off = amp * (math.sin(acc / wl * 6.28 + ph1) * 0.7 + math.sin(acc / (wl * 0.47) * 6.28 + ph2) * 0.3)
        edge = min(1.0, acc / 120.0)
        out.append(tuple(a[k] + n * off * edge))
    out.append(tuple(a[-1]))
    return out

def edt(mask):
    """Distância (em células) ao True mais próximo — transformada chanfro de duas passagens (sem scipy)."""
    INF = 1e9
    d = np.where(mask, 0.0, INF).astype(np.float64)
    a, b = 1.0, math.sqrt(2.0)
    for j in range(NY):
        for i in range(NX):
            v = d[j, i]
            if j > 0:
                v = min(v, d[j - 1, i] + a)
                if i > 0: v = min(v, d[j - 1, i - 1] + b)
                if i < NX - 1: v = min(v, d[j - 1, i + 1] + b)
            if i > 0: v = min(v, d[j, i - 1] + a)
            d[j, i] = v
    for j in range(NY - 1, -1, -1):
        for i in range(NX - 1, -1, -1):
            v = d[j, i]
            if j < NY - 1:
                v = min(v, d[j + 1, i] + a)
                if i > 0: v = min(v, d[j + 1, i - 1] + b)
                if i < NX - 1: v = min(v, d[j + 1, i + 1] + b)
            if i < NX - 1: v = min(v, d[j, i + 1] + a)
            d[j, i] = v
    return d.astype(np.float32)

def priority_flood(z, sinks):
    """Preenche depressões (Barnes 2014, com epsilon) exceto nas células `sinks` (lagoa projetada) e escoa para as bordas sul/oeste."""
    eps = 1e-4
    out = z.copy()
    closed = np.zeros(z.shape, bool)
    heap = []
    for j in range(NY):
        for i in range(NX):
            if j in (0, NY - 1) or i in (0, NX - 1):
                heapq.heappush(heap, (float(out[j, i]), j, i)); closed[j, i] = True
    while heap:
        h, j, i = heapq.heappop(heap)
        for dj in (-1, 0, 1):
            for di in (-1, 0, 1):
                if dj == 0 and di == 0: continue
                nj, ni = j + dj, i + di
                if 0 <= nj < NY and 0 <= ni < NX and not closed[nj, ni]:
                    closed[nj, ni] = True
                    if out[nj, ni] <= h and not sinks[nj, ni]:
                        out[nj, ni] = h + eps
                    heapq.heappush(heap, (float(out[nj, ni]), nj, ni))
    return out

D8 = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
D8D = [math.sqrt(2), 1, math.sqrt(2), 1, 1, math.sqrt(2), 1, math.sqrt(2)]

def flow(z):
    """Direção D8 (índice 0..7, -1 = sem saída) e área acumulada (células)."""
    fdir = -np.ones(z.shape, np.int8)
    for j in range(NY):
        for i in range(NX):
            best, bk = 0.0, -1
            for k, (dj, di) in enumerate(D8):
                nj, ni = j + dj, i + di
                if 0 <= nj < NY and 0 <= ni < NX:
                    s = (z[j, i] - z[nj, ni]) / D8D[k]
                    if s > best: best, bk = s, k
            fdir[j, i] = bk
    order = np.argsort(-z, axis=None)
    acc = np.ones(z.shape, np.float32)
    for idx in order:
        j, i = divmod(int(idx), NX)
        k = fdir[j, i]
        if k >= 0:
            acc[j + D8[k][0], i + D8[k][1]] += acc[j, i]
    return fdir, acc

# --------------------------------------------------------------------------------------------- ETAPAS
def load_region1():
    f = json.loads((GODOT / "data" / "field.json").read_text())
    rv = np.zeros((NY, NX), bool)
    centers = []
    for poly in f["river_polys"]:
        m = poly_mask([tuple(p) for p in poly])
        rv |= m
        for j in range(NY):
            xs = np.nonzero(m[j])[0]
            if xs.size:
                centers.append(((xs.mean() + 0.5) * CELL, (j + 0.5) * CELL))
    # estrada existente (cor do caminho na arte aprovada da região 1)
    g = np.asarray(Image.open(GODOT / "data" / "ground_orig_s0.png").convert("RGB")).astype(int)
    path = (g[..., 0] > 170) & (g[..., 1] > 140) & (g[..., 2] < 140) & (g[..., 0] - g[..., 2] > 45)
    road = np.zeros((NY, NX), bool)
    for j in range(REG_H // CELL):
        for i in range(REG_W // CELL):
            blk = path[j * CELL:(j + 1) * CELL, i * CELL:(i + 1) * CELL]
            road[j, i] = blk.mean() > 0.35
    return f, rv, centers, road

def build():
    rng = np.random.default_rng(SEED)
    f, river1, centers1, road1 = load_region1()
    X, Y = gx_gy()
    # ---- 1) RELEVO (m) -----------------------------------------------------------------------------------------------
    z = 1.3 * (1.0 - Y / WY)                                               # calha geral que cai para o sul
    z += 0.9 * np.clip((X - 760.0) / 780.0, 0.0, 1.0) ** 1.5 * (1.0 - 0.4 * (Y > REG_H))   # encosta do pasto a leste da região 1
    z += gauss(2480, 1240, 560, 440, 6.0, 0.35) + gauss(2200, -60, 620, 330, 4.2, -0.2) + gauss(1450, 110, 420, 300, 1.3)
    z += gauss(210, 1450, 330, 230, 2.4, 0.5) + gauss(70, 60, 360, 300, 0.8) + gauss(1300, 1250, 300, 220, 0.7, -0.5) + gauss(250, 1430, 170, 130, 2.3, 0.4) + gauss(2060, 130, 150, 110, 1.6, 0.3)
    z += fbm(rng, 34, 3, 0.26)
    # ---- 2) ÁGUA PROJETADA: rio existente (região 1) + prolongamento, ribeirão do Pasto, riacho do povoado e lagoa por BACIA ----------
    river_path = catmull([(575, 783), (580, 830), (606, 890), (548, 1000), (492, 1130), (540, 1264), (626, 1388), (560, 1500), (500, 1567)], 14)
    ribeirao = catmull([(2646, 706), (2590, 800), (2420, 890), (2230, 960), (2020, 1060), (1780, 1090), (1530, 1128), (1260, 1170), (1010, 1176), (790, 1256), (626, 1330)], 14)
    riacho_pov = catmull([(2290, 0), (2230, 130), (2330, 250), (2450, 350), (2540, 470), (2610, 560)], 14)   # desce da serra do norte até a lagoa
    nascente_oeste = catmull([(0, 1190), (150, 1210), (300, 1160), (430, 1180), (500, 1130)], 12)            # riacho curto do pedregal
    river_path = meander(river_path, 30, 360, 11); ribeirao = meander(ribeirao, 34, 300, 12); riacho_pov = meander(riacho_pov, 18, 220, 13); nascente_oeste = meander(nascente_oeste, 12, 160, 14)
    water_main = river1.copy()
    for pts, w in ((river_path, 46), (ribeirao, 30), (riacho_pov, 22), (nascente_oeste, 16)):
        water_main |= line_mask(pts, w)
    dist_ch = edt(water_main) * CELL
    # vale: tudo se curva para a água (perfil gaussiano de 1,3 m a 60 px) + leito 0,5 m abaixo
    z -= 0.55 * np.exp(-(dist_ch / 150.0) ** 2)
    z = np.where(water_main, z - 0.28, z)
    for _ in range(9):                                                   # margens com talude suave (a calha escalonada em células viraria paredão)
        zp = np.pad(z, 1, mode='edge'); z = sum(zp[1 + dj:NY + 1 + dj, 1 + di:NX + 1 + di] for dj in (-1, 0, 1) for di in (-1, 0, 1)) / 9.0
    # bacia da lagoa: depressão anisotrópica e irregular (modulada por ruído) — a lâmina d'água sai do nível de transbordo, não de uma elipse desenhada
    lag_c = (2640.0, 640.0)
    dx, dy = X - lag_c[0], Y - lag_c[1]
    ang = math.radians(-22)
    u, v = dx * math.cos(ang) + dy * math.sin(ang), -dx * math.sin(ang) + dy * math.cos(ang)
    wob = 1.0 + 0.30 * vnoise(rng, 5, 1.0)
    r2 = (u / (250 * wob)) ** 2 + (v / (125 * wob)) ** 2
    z -= 1.0 * np.exp(-r2)
    # leito monotônico ao longo dos canais (sempre descendo) — evita rios que sobem
    for pts in (river_path, ribeirao, riacho_pov, nascente_oeste):
        last = 1e9
        for (px, py) in pts:
            i, j = min(NX - 1, int(px / CELL)), min(NY - 1, int(py / CELL))
            last = min(last, float(z[j, i]))
            z[j, i] = last
            last -= 0.004
    # nível de transbordo da lagoa: bissecção para ~38 000 px² (organizada pela topografia)
    c_i, c_j = int(lag_c[0] / CELL), int(lag_c[1] / CELL)
    lo, hi = float(z[c_j, c_i]), float(z[c_j, c_i]) + 3.0
    target = 38000.0 / (CELL * CELL)
    def basin(level):
        m = np.zeros((NY, NX), bool)
        stack = [(c_j, c_i)]
        m[c_j, c_i] = True
        while stack:
            j, i = stack.pop()
            for dj, di in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nj, ni = j + dj, i + di
                if 0 <= nj < NY and 0 <= ni < NX and not m[nj, ni] and z[nj, ni] < level:
                    m[nj, ni] = True; stack.append((nj, ni))
        return m
    for _ in range(18):
        mid = (lo + hi) / 2
        if basin(mid).sum() > target: hi = mid
        else: lo = mid
    lagoa = basin(lo)
    level_lag = lo
    water = water_main | lagoa
    # riacho que sai da lagoa para o ribeirão (a lagoa escoa; sem poço fechado)
    z = z + rng.random(z.shape).astype(np.float32) * 0.004             # microrrugosidade: evita fluxos paralelos em planos perfeitos
    z_f = priority_flood(z, lagoa)
    # ---- 3) HIDROLOGIA: declividade, fluxo D8, acúmulo, HAND, risco de cheia ------------------------------------------------------
    gy_, gx_ = np.gradient(z_f, CELL / PXM)
    slope = np.hypot(gx_, gy_) * 100.0                                    # %
    fdir, acc = flow(z_f)
    order = np.argsort(z_f, axis=None)
    hand = np.zeros((NY, NX), np.float32)
    chz = np.zeros((NY, NX), np.float32)
    for idx in order:
        j, i = divmod(int(idx), NX)
        if water[j, i]:
            chz[j, i] = z_f[j, i]
        else:
            k = fdir[j, i]
            chz[j, i] = chz[j + D8[k][0], i + D8[k][1]] if k >= 0 else z_f[j, i]
        hand[j, i] = max(0.0, z_f[j, i] - chz[j, i])
    flood = (hand < 0.45) & (~water) & (dist_ch < 130.0)
    twi = np.log((acc * (CELL / PXM)) / np.maximum(np.tan(np.radians(np.minimum(np.arctan(slope / 100.0) * 180.0 / np.pi, 60))), 0.01))
    # ---- 4) SOLOS (regras de declividade, umidade e posição) ------------------------------------------------------------------------
    zl = (z_f - z_f.mean())
    # convexidade (curvatura) aproximada: z menos média local 7x7 — cumes ficam positivos
    ker = np.ones(7, np.float32) / 7.0
    zs = np.apply_along_axis(lambda r: np.convolve(r, ker, "same"), 1, z_f)
    zs = np.apply_along_axis(lambda r: np.convolve(r, ker, "same"), 0, zs)
    conv = z_f - zs
    soil = np.full((NY, NX), 3, np.uint8)
    soil[(slope < 4.0) & (z_f > np.percentile(z_f, 55))] = 4                       # planalto plano e compacto
    soil[(conv > 0.06) & (slope >= 3.0) & (z_f > np.percentile(z_f, 60))] = 5     # cume convexo, seco e arenoso
    soil[slope > 21.0] = 6                                                         # raso/pedregoso
    dist_lag = edt(lagoa) * CELL
    soil[(hand < 0.9) & (slope < 6.0) & (dist_ch < 110) & (soil != 2)] = 1         # planície aluvial
    soil[(((hand < 0.22) & (slope < 3.0) & (dist_ch < 70)) | (dist_lag < 70)) & (~water_main)] = 2   # várzea: baixa, plana e colada à água (HAND, não acúmulo)
    soil[water] = 2
    # ---- 5) USO DO SOLO e HABITATS ---------------------------------------------------------------------------------------------------
    uso = np.zeros((NY, NX), np.uint8)
    reg = np.zeros((NY, NX), np.uint8)
    for k, r in REGIOES.items():
        x0, y0, x1, y1 = r["rect"]
        reg[y0 // CELL:y1 // CELL, x0 // CELL:x1 // CELL] = r["id"]
    forest_p = fbm(rng, 14, 3, 0.5) + 0.5
    # mata alta/mata: encostas íngremes e altitude; clareiras por ruído
    high = z_f > np.percentile(z_f, 72)
    mata_alta = ((reg == 4) & ((z_f > np.percentile(z_f[reg == 4], 38)) | (slope > 12))) | ((reg == 2) & (Y < 150))
    uso[:] = 0
    uso[(slope > 12) | (high & (forest_p > 0.45))] = 3
    uso[mata_alta & (forest_p > 0.28)] = 2
    uso[(reg == 3) & (slope < 9)] = 13
    uso[((reg == 1) | (reg == 3)) & (soil == 1) & (slope < 4)] = 5
    uso[(soil == 2) & (~water)] = 6
    uso[(soil == 6) & (slope > 21)] = 10
    uso[(reg == 1) & (X > 1130) & (X < 1420) & (Y > 200) & (Y < 640)] = 4
    uso[(reg == 1) & (X > 1130) & (X < 1330) & (Y > 470) & (Y < 620)] = 7
    uso[(reg == 1) & (X > 660) & (X < 1180) & (Y > 180) & (Y < 440)] = 11
    uso[(reg == 1) & (X > 800) & (X < 1120) & (Y > 470) & (Y < 680)] = 12
    uso[water] = 1
    soil[((uso == 2) | (uso == 3)) & (soil != 6) & (soil != 2) & (~water)] = 7        # serrapilheira/húmus sob a mata
    # habitats
    dist_forest = edt((uso == 2) | (uso == 3)) * CELL
    hab = np.zeros((NY, NX), np.uint8)
    hab[(uso == 4)] = 8
    hab[(uso == 11) | (uso == 12)] = 9
    hab[(uso == 3)] = 5
    hab[(uso == 2)] = 6
    hab[(uso == 3) & (dist_forest > 90)] = 6
    hab[((uso == 4) | (uso == 0) | (uso == 13)) & (dist_forest < 55) & (hab == 8)] = 7
    hab[(uso == 6)] = 11
    hab[(uso == 10)] = 12
    hab[(slope > 22) & (z_f > np.percentile(z_f, 80))] = 10
    hab[(dist_ch < 40) & (~water)] = 2
    hab[lagoa] = 1
    hab[water_main & ~lagoa] = 3
    hab[(acc > 120) & water_main & ~lagoa] = 4
    # estradas só entram depois da rede viária, abaixo
    return dict(f=f, river1=river1, road1=road1, z=z, z_f=z_f, slope=slope, fdir=fdir, acc=acc, hand=hand, flood=flood, twi=twi, soil=soil, uso=uso, hab=hab,
                water=water, water_main=water_main, lagoa=lagoa, level_lag=level_lag, dist_ch=dist_ch, reg=reg, river_path=river_path, ribeirao=ribeirao,
                riacho_pov=riacho_pov, nascente_oeste=nascente_oeste, lag_c=lag_c, centers1=centers1, rng=rng)

# --------------------------------------------------------------------------------------------- CIRCULAÇÃO
def cost_grid(A, existing_discount=True):
    s = A["slope"]
    c = 1.0 + (np.maximum(s - 9.0, 0.0) / 10.0) ** 2 * 2.0                     # a partir de 4% sobe depressa; 10% já custa 4x
    c = c + np.where(A["soil"] == 2, 1.5, 0.0)                                # várzea encharcada: evitar
    c = c + np.where(A["flood"], 1.2, 0.0)
    c = c + np.where((A["uso"] == 2) | (A["uso"] == 3), 0.6, 0.0)             # mata fechada custa desmatar
    c = c + np.where(A["water"], 220.0, 0.0)                                   # atravessar água só em ponte/vau (poucas células)
    if existing_discount:
        c = np.where(A["road1"], 0.25, c)
    return c.astype(np.float32)

def dijkstra(cost, src, dst):
    sj, si = src; dj_, di_ = dst
    dist = np.full(cost.shape, np.inf, np.float32)
    prev = {}
    dist[sj, si] = 0
    h = [(0.0, sj, si)]
    while h:
        d, j, i = heapq.heappop(h)
        if (j, i) == (dj_, di_): break
        if d > dist[j, i]: continue
        for k, (dj, di) in enumerate(D8):
            nj, ni = j + dj, i + di
            if 0 <= nj < NY and 0 <= ni < NX:
                if not np.isfinite(cost[nj, ni]):
                    continue
                if dj and di and (not np.isfinite(cost[j, ni]) or not np.isfinite(cost[nj, i])):
                    continue
                nd = d + D8D[k] * 0.5 * (cost[j, i] + cost[nj, ni])
                if nd < dist[nj, ni]:
                    dist[nj, ni] = nd; prev[(nj, ni)] = (j, i)
                    heapq.heappush(h, (nd, nj, ni))
    path = [(dj_, di_)]
    while path[-1] != (sj, si):
        path.append(prev[path[-1]])
    path.reverse()
    return path

def rdp(pts, eps):
    if len(pts) < 3: return pts
    a, b = np.array(pts[0]), np.array(pts[-1])
    d = [abs((b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])) / max(float(np.linalg.norm(b - a)), 1e-6) for p in pts[1:-1]]
    k = int(np.argmax(d)) + 1
    if d[k - 1] > eps:
        return rdp(pts[:k + 1], eps)[:-1] + rdp(pts[k:], eps)
    return [pts[0], pts[-1]]

def to_world(path):
    return [((i + 0.5) * CELL, (j + 0.5) * CELL) for j, i in path]

def smooth_world(pts):
    """Suaviza a polilinha para que a estrada não "escada" na grade: média móvel de 5 pontos mantendo extremos."""
    a = np.array(pts, float)
    if len(a) < 6: return [tuple(p) for p in a]
    out = a.copy()
    for _ in range(2):
        for k in range(1, len(a) - 1):
            lo, hi = max(0, k - 2), min(len(a), k + 3)
            out[k] = a[lo:hi].mean(0)
        a = out.copy()
    return [tuple(p) for p in out]


def segment_hits_rect(a, b, rect):
    """Exact slab intersection, including endpoints; no sampling gap at walls."""
    lo, hi = 0.0, 1.0
    for axis in (0, 1):
        delta = b[axis] - a[axis]
        minimum, maximum = rect[axis], rect[axis + 2]
        if abs(delta) < 1e-12:
            if not minimum <= a[axis] <= maximum:
                return False
        else:
            t0, t1 = (minimum - a[axis]) / delta, (maximum - a[axis]) / delta
            lo, hi = max(lo, min(t0, t1)), min(hi, max(t0, t1))
            if lo > hi:
                return False
    return True


def building_route_rects(lotes):
    """Use the same canonical dimensions as interiores_povoado_m18.build.

    Roads stay outside the floor, including the 2.5 px resident footprint.
    The graph door is 8 px in front of the wall, so a 4 px clearance preserves
    that exact portal rather than relocating the architecture.
    """
    design = json.loads((GODOT / "design/interiores_povoado_m18.json").read_text())
    depth = float(design["profundidade_m"]) * float(design["px_por_metro_y"])
    out = []
    for key, lot in lotes.items():
        room = design["salas"][key]
        width = float(room["largura_m"]) * float(design["px_por_metro_x"])
        left = round(float(lot["pe"][0]) - width / 2.0)
        right = left + round(width)
        front = float(lot["pe"][1]) - 2.0
        back = round(front - depth)
        out.append((left - 4.0, back - 4.0, right + 4.0, front + 4.0))
    return out


def safe_road_smoothing(raw, rects, start=None, end=None):
    """Aesthetic smoothing must never cut through a solid building.

    PF41 reproduced the old moving average cutting across Clara's room and
    the market despite the original grid search going around their corners.
    Preserve the valid grid path whenever a simplification loses clearance.
    """
    simplified = rdp(raw, 2.0)
    for candidate in (smooth_world(simplified), simplified, raw):
        candidate = list(candidate)
        if start is not None:
            candidate[0] = tuple(start)
        if end is not None:
            candidate[-1] = tuple(end)
        if all(not segment_hits_rect(a, b, rect)
               for a, b in zip(candidate, candidate[1:]) for rect in rects):
            return candidate
    raise ValueError("A circulação alcançou a pegada de uma construção")

def cell_of(p):
    return (min(NY - 1, max(0, int(p[1] / CELL))), min(NX - 1, max(0, int(p[0] / CELL))))

NIVEIS = {"A": {"nome": "estrada de terra batida", "largura_px": 40, "material": "terra_batida"},
          "B": {"nome": "rua/travessa de terra", "largura_px": 26, "material": "terra"},
          "C": {"nome": "trilha pisada", "largura_px": 16, "material": "terra_pisada"}}

def road1_nodes(A):
    """Pontos de entrada/saída da estrada existente na região 1 (centróide do caminho nas colunas x=0 e x=1527)."""
    rd = A["road1"]
    ys0 = np.nonzero(rd[:, 0])[0]; ys1 = np.nonzero(rd[:, REG_W // CELL - 1])[0]
    return ((0.0, float(ys0.mean() * CELL + CELL / 2)) if ys0.size else (0.0, 470.0),
            (REG_W - CELL / 2, float(ys1.mean() * CELL + CELL / 2)) if ys1.size else (1535.0, 400.0))

def footprint_ok(A, p, half_w=88, up=150, down=34):
    """A construção ocupa de (x±88, y-150) até (x±88, y+34): não pode tocar água, risco de cheia, várzea nem declive forte."""
    j0, j1 = max(0, int((p[1] - up) / CELL)), min(NY, int((p[1] + down) / CELL) + 1)
    i0, i1 = max(0, int((p[0] - half_w) / CELL)), min(NX, int((p[0] + half_w) / CELL) + 1)
    if A["water"][j0:j1, i0:i1].any() or A["flood"][j0:j1, i0:i1].mean() > 0.12:
        return False
    jb = max(0, int((p[1] - 40) / CELL)); ja = min(NY, int((p[1] + 6) / CELL) + 1)
    return float(A["slope"][jb:ja, i0:i1].max()) < 14.0 and not (A["soil"][jb:ja, i0:i1] == 2).any()

def pick_site(A, score, center, radius, minsep, taken):
    """Melhor célula por pontuação dentro do raio, respeitando separação mínima das já tomadas."""
    cj, ci = cell_of(center); r = int(radius / CELL)
    best, bs = None, -1e9
    for j in range(max(1, cj - r), min(NY - 1, cj + r)):
        for i in range(max(1, ci - r), min(NX - 1, ci + r)):
            if math.hypot(j - cj, i - ci) * CELL > radius: continue
            p = ((i + 0.5) * CELL, (j + 0.5) * CELL)
            if any(math.hypot(p[0] - t[0], p[1] - t[1]) < minsep for t in taken): continue
            if not (1600 <= p[0] <= 2960 and 230 <= p[1] <= 735): continue      # lotes dentro da região 2, longe da borda sul
            if not footprint_ok(A, p): continue
            sc = score[j, i] - 0.012 * math.hypot(p[0] - center[0], p[1] - center[1])      # prefere o lugar desejado; o terreno só o desloca quando necessário
            if sc > bs: bs, best = sc, p
    return best, bs

def site_score(A):
    """Aptidão a construir: plano, seco (HAND alto), longe de cheia e água, solo firme; penaliza várzea/pedregal e mata."""
    s = 4.0 - np.minimum(A["slope"], 12.0) * 0.5
    s += np.minimum(A["hand"], 3.0) * 1.2
    s -= np.where(A["flood"], 6.0, 0.0) + np.where(A["water"], 50.0, 0.0)
    s -= np.where(A["soil"] == 2, 4.0, 0.0) + np.where(A["soil"] == 6, 3.0, 0.0)
    s -= np.where((A["uso"] == 2) | (A["uso"] == 3), 2.5, 0.0)
    s -= np.clip(40.0 - A["dist_ch"], 0.0, 40.0) * 0.08
    return s.astype(np.float32)

def plan_circulation(A):
    cost = cost_grid(A)
    sc = site_score(A)
    west, east = road1_nodes(A)
    nodes = {}
    def node(id_, p, tipo, regiao=None):
        nodes[id_] = {"id": id_, "x": round(p[0], 1), "y": round(p[1], 1), "tipo": tipo}
    node("r1_oeste", west, "portao_regiao"); node("r1_leste", east, "portao_regiao")
    node("r1_casa_porta", (788, 380), "porta"); node("r1_celeiro_porta", (1050, 380), "porta"); node("r1_horta_portao", (915, 455), "portao")
    node("r1_ponte", (560, 320), "ponte")
    # --- vila (região 2): centro e lotes pela aptidão, não por uma linha reta ---
    praca, _ = pick_site(A, sc, (2120, 400), 150, 0, [])
    node("v_praca", praca, "praca")
    taken = []
    lotes = {}
    LOTES_ALVO = [   # (id, arte, centro desejado relativo à praça, raio de busca, separação mínima, função)
        ("venda_helena", "comercio_helena", (0, -78), 40, 150, "comércio e moradia de Helena — de frente para a praça"),
        ("consultorio_clara", "casa_vizinha", (-300, 40), 70, 170, "atendimento veterinário e moradia de Clara — encosta suave a oeste, longe do barulho"),
        ("oficina_tobias", "oficina_tobias", (330, 70), 80, 170, "oficina e moradia de Tobias — beira do riacho a leste (água e ruído)"),
        ("mercado_comunitario", "mercado_comunitario", (80, 190), 70, 170, "mercado e abrigo comunitário — chão firme ao sul da praça, a caminho da lagoa"),
    ]
    for lid, arte, off, rad, sep, fun in LOTES_ALVO:
        ctr = (praca[0] + off[0], praca[1] + off[1])
        p, s = pick_site(A, sc, ctr, rad, sep, taken)
        grow = rad
        while p is None and grow < 420:                      # sem terreno firme no raio ideal: amplia a busca (documentado no relatório)
            grow *= 1.35
            p, s = pick_site(A, sc, ctr, grow, sep, taken)
        if p is None:
            raise SystemExit("sem sítio válido para o lote " + lid)
        taken.append(p)
        lotes[lid] = {"arte": arte, "pe": [round(p[0], 1), round(p[1], 1)], "aptidao": round(float(s), 2), "funcao": fun}
    # PF41: the generic M17 box also covered the square in front of the market.
    # Use the exact floor from the canonical room design as an impassable body.
    cost = cost.copy()
    route_rects = building_route_rects(lotes)
    # The public well uses the same offset as regioes_m17.planta and the
    # 16x6 px solid base from WorldDecor; its centre is not a walkable node.
    route_rects.append((praca[0] + 66, praca[1] + 24, praca[0] + 90, praca[1] + 38))
    route_x, route_y = gx_gy()
    for x0, y0, x1, y1 in route_rects:
        cost[(route_x >= x0) & (route_x <= x1) & (route_y >= y0) & (route_y <= y1)] = np.inf
    # --- redes: arestas por caminho de menor custo (declividade, várzea, mata, água) ---
    edges = []
    def route(id_, a, b, nivel, funcao, via=None, existente=False):
        pts = []
        segs = [a] + ([via] if via else []) + [b]
        for p0, p1 in zip(segs, segs[1:]):
            pts += dijkstra(cost, cell_of(p0), cell_of(p1))
        raw = to_world(pts)
        w = safe_road_smoothing(raw, route_rects, segs[0], segs[-1])
        edges.append({"id": id_, "nivel": nivel, "pontos": [[round(x, 1), round(y, 1)] for x, y in w], "funcao": funcao, "existente": existente})
    # ponte = onde a estrada existente cruza o rio da região 1; junções = ponto da estrada mais próximo de cada porta/portão
    rj, ri = np.nonzero(A["road1"] & (edt(A["river1"]) * CELL < 40.0))
    ponte = ((ri.mean() + 0.5) * CELL, (rj.mean() + 0.5) * CELL) if ri.size else (520.0, 380.0)
    nodes["r1_ponte"].update({"x": round(ponte[0], 1), "y": round(ponte[1], 1)})
    rjs, ris = np.nonzero(A["road1"])
    def junction(p):
        k = int(np.argmin((ris * CELL - p[0]) ** 2 + (rjs * CELL - p[1]) ** 2))
        return ((ris[k] + 0.5) * CELL, (rjs[k] + 0.5) * CELL)
    chain = [("r1_oeste", west), ("r1_ponte", ponte)]
    jun = []
    for nid, door in (("r1_casa_porta", (788, 380)), ("r1_horta_portao", (915, 455)), ("r1_celeiro_porta", (1050, 380))):
        jp = junction(door); jun.append((nid, door, jp))
    jun.sort(key=lambda t: t[2][0])
    for nid, door, jp in jun:
        node("r1_jun_" + nid.split("_", 1)[1], jp, "juncao")
        chain.append(("r1_jun_" + nid.split("_", 1)[1], jp))
    chain.append(("r1_leste", east))
    for (n0, p0), (n1, p1) in zip(chain, chain[1:]):
        route("estrada_" + n0.replace("r1_", "") + "__" + n1.replace("r1_", ""), p0, p1, "A", "estrada principal da propriedade (existente): " + n0 + " → " + n1, existente=True)
    for nid, door, jp in jun:
        route("acesso_" + nid.replace("r1_", ""), jp, door, "C" if nid == "r1_horta_portao" else "B", "acesso da estrada à porta/portão " + nid)
    route("estrada_povoado", east, praca, "A", "continuação da estrada para a praça do povoado, contornando a encosta")
    for lid, L in lotes.items():
        pe = L["pe"]
        door = (pe[0], pe[1] + 6)                               # porta voltada ao sul (arte isométrica)
        L["porta"] = [round(door[0], 1), round(door[1], 1)]
        node("porta_" + lid, door, "porta")
    route("rua_helena", praca, tuple(lotes["venda_helena"]["porta"]), "B", "praça → venda de Helena")
    route("rua_clara", praca, tuple(lotes["consultorio_clara"]["porta"]), "B", "praça → consultório de Clara (curva com a encosta)")
    route("rua_tobias", praca, tuple(lotes["oficina_tobias"]["porta"]), "B", "praça → oficina de Tobias")
    route("rua_mercado", praca, tuple(lotes["mercado_comunitario"]["porta"]), "B", "praça → mercado comunitário")
    lag_edge = (A["lag_c"][0] - 150, A["lag_c"][1] - 40)
    node("v_lagoa_margem", lag_edge, "cais")
    route("trilha_lagoa", tuple(lotes["mercado_comunitario"]["porta"]), lag_edge, "C", "mercado → margem da lagoa (cais e pesca)")
    node("v_serra_norte", (2210, 70), "mirante")
    route("trilha_serra_norte", praca, (2210, 70), "C", "povoado → trilha da serra do norte (mata alta de bordas)")
    # --- região 3 (campos baixos): acesso a partir do pátio, ponte/vau no rio, circuito de pasto, ribeirão ---
    node("r3_portao_norte", (700, 784), "portao_regiao")
    route("estrada_sul", (915, 455), (700, 784), "B", "pátio/horta → campos baixos, cruzando a várzea pelo ponto mais firme", via=(840, 640))
    node("r3_vau", (590, 960), "vau")
    node("r3_sede_pasto", (900, 1060), "curral")
    route("estrada_pasto", (700, 784), (900, 1060), "B", "campos baixos → sede do pasto")
    route("trilha_vau", (900, 1060), (590, 960), "C", "sede do pasto → vau do rio (margem oeste)")
    node("r3_pedregal", (230, 1400), "mirante")
    route("trilha_pedregal", (590, 960), (230, 1400), "C", "vau → pedregal do sudoeste (pedra, mineral, aves de campo)")
    # --- região 4 (mata alta e mirante): subida a partir do povoado e do ribeirão ---
    node("r4_portao_norte", (2380, 784), "portao_regiao")
    route("estrada_mata", lotes["mercado_comunitario"]["porta"], (2380, 784), "B", "povoado → mata alta, lado seco da lagoa")
    node("r4_cabana", (2330, 1000), "cabana")
    route("trilha_cabana", (2380, 784), (2330, 1000), "C", "mata alta → clareira da cabana")
    node("r4_mirante", (2500, 1230), "mirante")
    route("trilha_mirante", (2330, 1000), (2500, 1230), "C", "clareira → mirante (cume, vista de todo o vale)")
    node("r4_ribeirao_vau", (1700, 1085), "vau")
    route("trilha_ribeirao", (2330, 1000), (1700, 1085), "C", "clareira → vau do ribeirão (liga à região 3)")
    route("trilha_ligacao_3_4", (1700, 1085), (900, 1060), "C", "vau do ribeirão → sede do pasto (liga as regiões 3 e 4)")
    # estatísticas e travessias por aresta
    for e in edges:
        pts = e["pontos"]
        L = 0.0; sl = []; wat = 0; crossings = []
        for a, b in zip(pts, pts[1:]):
            n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1]) / 6))
            for k in range(n + 1):
                t = k / n; p = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
                j, i = cell_of(p)
                near_w = A["water"][max(0, j - 2):j + 3, max(0, i - 2):i + 3].any()
                if not near_w:
                    sl.append(float(A["slope"][j, i]))          # taludes de margem (vau/ponte) não contam como rampa da via
                if A["water"][j, i]:
                    wat += 1
                    if not crossings or math.hypot(crossings[-1][0] - p[0], crossings[-1][1] - p[1]) > 24: crossings.append([round(p[0]), round(p[1])])
            L += math.hypot(b[0] - a[0], b[1] - a[1])
        e["comprimento_px"] = round(L, 1); e["comprimento_m"] = round(L / PXM, 1)
        e["largura_px"] = NIVEIS[e["nivel"]]["largura_px"]; e["material"] = NIVEIS[e["nivel"]]["material"]
        e["declividade_media_pct"] = round(float(np.mean(sl)) if sl else 0.0, 2); e["declividade_max_pct"] = round(float(np.max(sl)) if sl else 0.0, 2)
        e["travessias_agua"] = crossings
        e["tempo_caminhada_min"] = round(L / PXM / 1.5 / 60.0, 2)      # 1,5 m/s (caminhada M16)
        e["de"] = ""; e["para"] = ""
    # liga arestas a nós por proximidade dos extremos
    for e in edges:
        for k, key in ((0, "de"), (-1, "para")):
            p = e["pontos"][k]
            nid = min(nodes, key=lambda n: math.hypot(nodes[n]["x"] - p[0], nodes[n]["y"] - p[1]))
            if math.hypot(nodes[nid]["x"] - p[0], nodes[nid]["y"] - p[1]) < 40:
                e[key] = nid
    return nodes, edges, lotes

def burn_roads(A, edges):
    road = np.zeros((NY, NX), bool)
    for e in edges:
        road |= line_mask([tuple(p) for p in e["pontos"]], e["largura_px"])
    road &= ~A["water"]
    A["road"] = road | A["road1"]
    A["uso"][A["road"] & (A["uso"] != 1)] = 9

# --------------------------------------------------------------------------------------------- SAÍDAS
def class_img(a, pal):
    out = np.zeros(a.shape + (3,), np.uint8)
    for k, c in pal.items():
        out[a == k] = c
    return out

def hillshade(z):
    gy, gx = np.gradient(z, CELL / PXM)
    az, alt = math.radians(315), math.radians(40)
    slope = np.arctan(np.hypot(gx, gy) * 3.0); aspect = np.arctan2(-gx, gy)
    hs = np.sin(alt) * np.cos(slope) + np.cos(alt) * np.sin(slope) * np.cos(az - aspect)
    return np.clip(hs, 0, 1)

def save_layers(A, nodes, edges, lotes):
    OUT.mkdir(parents=True, exist_ok=True); QA.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.clip((A["z_f"] + 5.0) * 100.0, 0, 65535).astype(np.uint16)).save(OUT / "dem_cm.png")     # cm acima de -5 m
    Image.fromarray(np.clip(A["slope"] * 4.0, 0, 255).astype(np.uint8)).save(OUT / "declividade_pct4.png")
    Image.fromarray(np.clip(np.log1p(A["acc"]) * 22.0, 0, 255).astype(np.uint8)).save(OUT / "acumulo_log.png")
    Image.fromarray(A["soil"]).save(OUT / "solo_id.png")
    Image.fromarray(A["uso"]).save(OUT / "uso_id.png")
    Image.fromarray(A["hab"]).save(OUT / "habitat_id.png")
    Image.fromarray(np.clip(A["hand"] * 50.0, 0, 255).astype(np.uint8)).save(OUT / "hand_cm2.png")
    Image.fromarray(((A["flood"]) * 255).astype(np.uint8)).save(OUT / "cheia.png")
    Image.fromarray((A["water"] * 255).astype(np.uint8)).save(OUT / "agua.png")
    Image.fromarray((A["road"] * 255).astype(np.uint8)).save(OUT / "estrada.png")
    # diagnósticos coloridos (4x)
    try: font = ImageFont.load_default()
    except Exception: font = None
    S = 3
    def finish(arr, name, legend=None, overlay=True):
        im = Image.fromarray(arr).resize((NX * S, NY * S), Image.NEAREST)
        d = ImageDraw.Draw(im)
        for x in (REG_W, ):
            d.line([(x / CELL * S, 0), (x / CELL * S, NY * S)], fill=(255, 255, 255), width=1)
        d.line([(0, REG_H / CELL * S), (NX * S, REG_H / CELL * S)], fill=(255, 255, 255), width=1)
        for k, r in REGIOES.items():
            d.text((r["rect"][0] / CELL * S + 6, r["rect"][1] / CELL * S + 4), r["nome"], fill=(255, 255, 255), font=font)
        if overlay:
            for e in edges:
                pts = [(p[0] / CELL * S, p[1] / CELL * S) for p in e["pontos"]]
                d.line(pts, fill=(255, 230, 120) if e["nivel"] != "C" else (255, 160, 90), width=2 if e["nivel"] != "C" else 1)
            for n in nodes.values():
                d.ellipse([n["x"] / CELL * S - 3, n["y"] / CELL * S - 3, n["x"] / CELL * S + 3, n["y"] / CELL * S + 3], outline=(255, 255, 255))
            for lid, L in lotes.items():
                x, y = L["pe"][0] / CELL * S, L["pe"][1] / CELL * S
                d.rectangle([x - 5, y - 5, x + 5, y + 5], outline=(255, 60, 60), width=2)
                d.text((x + 7, y - 5), lid, fill=(255, 255, 255), font=font)
        if legend:
            y = 30
            for k, (c, t) in legend.items():
                d.rectangle([8, y, 18, y + 9], fill=tuple(c)); d.text((22, y), t, fill=(255, 255, 255), font=font); y += 12
        im.save(QA / name)
    z = A["z_f"]; hs = hillshade(z)
    zn = (z - z.min()) / (z.max() - z.min())
    ramp = np.stack([60 + 195 * zn, 110 + 100 * zn, 70 + 50 * zn], -1)
    dem_rgb = (ramp * (0.55 + 0.45 * hs[..., None])).clip(0, 255).astype(np.uint8)
    dem_rgb[A["water"]] = (70, 120, 190)
    finish(dem_rgb, "01_relevo_sombreado.png", overlay=False)
    sl = np.zeros((NY, NX, 3), np.uint8)
    for lo, hi_, c in ((0, 3, (110, 190, 110)), (3, 8, (200, 220, 110)), (8, 15, (240, 190, 80)), (15, 30, (230, 120, 60)), (30, 999, (170, 50, 50))):
        sl[(A["slope"] >= lo) & (A["slope"] < hi_)] = c
    sl[A["water"]] = (70, 120, 190)
    finish(sl, "02_declividade.png", {1: ((110, 190, 110), "<3% plano"), 2: ((200, 220, 110), "3-8%"), 3: ((240, 190, 80), "8-15%"), 4: ((230, 120, 60), "15-30%"), 5: ((170, 50, 50), ">30%")}, overlay=False)
    lacc = np.clip(np.log1p(A["acc"]) / np.log1p(A["acc"].max()), 0, 1)
    fl = np.stack([20 + 20 * lacc, 30 + 120 * lacc ** 1.5, 50 + 205 * lacc ** 1.2], -1).astype(np.uint8)
    fl[A["water"]] = (90, 160, 230)
    finish(fl, "03_fluxo_acumulado.png", overlay=False)
    soil_pal = {1: (120, 90, 55), 2: (60, 70, 70), 3: (160, 125, 80), 4: (150, 110, 95), 5: (225, 205, 140), 6: (130, 130, 130), 7: (60, 90, 50)}
    sm = class_img(A["soil"], soil_pal); sm[A["water"]] = (70, 120, 190)
    finish(sm, "04_solos.png", {k: (soil_pal[k], SOLOS[k]) for k in soil_pal}, overlay=False)
    uso_pal = {0: (150, 175, 100), 1: (70, 120, 190), 2: (30, 80, 40), 3: (60, 120, 60), 4: (170, 195, 110), 5: (190, 160, 80), 6: (90, 130, 110), 7: (210, 120, 80), 8: (200, 90, 90), 9: (225, 205, 140), 10: (140, 140, 140), 11: (130, 200, 130), 12: (200, 140, 60), 13: (140, 190, 130)}
    um = class_img(A["uso"], uso_pal)
    finish(um, "05_uso_do_solo.png", {k: (uso_pal[k], USOS[k]) for k in uso_pal})
    hab_pal = {0: (150, 175, 100), 1: (60, 110, 200), 2: (110, 170, 190), 3: (90, 150, 210), 4: (50, 100, 190), 5: (90, 150, 80), 6: (30, 80, 40), 7: (200, 210, 120), 8: (180, 195, 100), 9: (130, 200, 130), 10: (180, 170, 170), 11: (90, 130, 110), 12: (140, 140, 140)}
    hm = class_img(A["hab"], hab_pal)
    finish(hm, "06_habitats.png", {k: (hab_pal[k], HABITATS[k]) for k in hab_pal}, overlay=False)
    risk = dem_rgb.copy(); risk[A["flood"]] = (220, 60, 160)
    finish(risk, "07_risco_de_cheia.png", overlay=False)
    circ = (dem_rgb * 0.5).astype(np.uint8); circ[A["water"]] = (70, 120, 190)
    finish(circ, "08_circulacao_e_lotes.png")

def stats_by_region(A):
    out = {}
    for k, r in REGIOES.items():
        m = A["reg"] == r["id"]
        n = int(m.sum())
        def frac(arr, legend):
            return {legend[v]: round(float(((arr == v) & m).sum()) / n, 4) for v in legend if ((arr == v) & m).any()}
        out[k] = {"nome": r["nome"], "rect": r["rect"], "elevacao_m": [round(float(A["z_f"][m].min()), 2), round(float(A["z_f"][m].max()), 2)],
                  "declividade_media_pct": round(float(A["slope"][m].mean()), 2), "agua_fracao": round(float((A["water"] & m).sum()) / n, 4),
                  "cheia_fracao": round(float((A["flood"] & m).sum()) / n, 4), "solos": frac(A["soil"], SOLOS), "uso": frac(A["uso"], USOS), "habitats": frac(A["hab"], HABITATS)}
    return out

IDENTIDADE = {
    "propriedade": {"assinatura": "vale cultivado com rio de meandros suaves e ponte; pátio, horta, pomar e pasto", "marcos": ["ponte de madeira", "horta cercada", "celeiro", "pomar"], "som": "rio, galinhas, vento no pasto"},
    "povoado": {"assinatura": "praça em chão firme, ruas que seguem a encosta, riacho que desce da serra até a lagoa orgânica", "marcos": ["praça com poço", "lagoa com cais", "riacho da serra"], "som": "sinos de feira, água, ferramentas"},
    "campos_baixos": {"assinatura": "planície aluvial e várzea abertas, ribeirão largo com vau, pedregal ao sudoeste", "marcos": ["vau do rio", "sede do pasto", "pedregal"], "som": "grilos, água corrente larga, aves de campo"},
    "mata_alta": {"assinatura": "encostas íngremes de mata fechada, clareira de cabana e mirante sobre o vale", "marcos": ["clareira da cabana", "mirante", "vau do ribeirão"], "som": "mata densa, pica-paus, corujas"},
}

def audit(A, nodes, edges, lotes):
    """Verificações objetivas (também lidas por testes): fluxo coerente, estradas fora d'água, lotes secos e planos, conectividade entre regiões e a todas as portas."""
    res = {}
    # canais projetados coincidem com o fluxo: cada nascente/rio tem alto acúmulo
    chan_acc = A["acc"][A["water_main"]]
    res["canais_com_acumulo_alto_frac"] = round(float((chan_acc > 25).mean()), 3)
    res["acumulo_max_celulas"] = int(A["acc"].max())
    res["depressoes_nao_projetadas"] = int(((A["fdir"] < 0) & (~A["lagoa"])).sum())
    # lotes
    bad = []
    for lid, L in lotes.items():
        j, i = cell_of(L["pe"])
        ok = (A["slope"][j, i] < 9.0) and (not A["flood"][j, i]) and (not A["water"][j, i]) and A["soil"][j, i] not in (2,)
        L["declividade_pct"] = round(float(A["slope"][j, i]), 2); L["hand_m"] = round(float(A["hand"][j, i]), 2); L["solo"] = SOLOS[int(A["soil"][j, i])]
        if not ok: bad.append(lid)
    res["lotes_inadequados"] = bad
    ps = np.array([l["pe"] for l in lotes.values()], float)
    res["lotes_alinhamento_y_desvio_px"] = round(float(ps[:, 1].std()), 1)           # linha reta teria desvio ~0
    res["lotes_pares_proximidade_min_px"] = round(min(math.hypot(*(a - b)) for k, a in enumerate(ps) for b in ps[k + 1:]), 1)
    # conectividade do grafo
    adj = {}
    for e in edges:
        if e["de"] and e["para"]:
            adj.setdefault(e["de"], set()).add(e["para"]); adj.setdefault(e["para"], set()).add(e["de"])
    seen = {"r1_oeste"}; st = ["r1_oeste"]
    while st:
        n = st.pop()
        for m in adj.get(n, ()):
            if m not in seen: seen.add(m); st.append(m)
    res["nos"] = len(nodes); res["arestas"] = len(edges)
    res["nos_inalcancaveis_a_partir_da_entrada"] = sorted(n for n in nodes if n not in seen)
    res["arestas_com_declividade_media_acima_de_12"] = [e["id"] for e in edges if e["declividade_media_pct"] > 12.0]
    res["arestas_que_cruzam_agua_alem_de_ponte_ou_vau"] = [e["id"] for e in edges if len(e["travessias_agua"]) > 3]
    res["comprimento_total_m"] = round(sum(e["comprimento_m"] for e in edges), 1)
    # tempo de travessia da entrada (oeste) ao mirante e ao fundo do povoado
    def path_len(a, b):
        import heapq as hq
        w = {}
        for e in edges:
            if e["de"] and e["para"]:
                w.setdefault(e["de"], []).append((e["para"], e["comprimento_m"])); w.setdefault(e["para"], []).append((e["de"], e["comprimento_m"]))
        d = {a: 0.0}; h = [(0.0, a)]
        while h:
            dd, n = hq.heappop(h)
            if n == b: return dd
            if dd > d.get(n, 1e18): continue
            for m, l in w.get(n, ()):
                if dd + l < d.get(m, 1e18): d[m] = dd + l; hq.heappush(h, (dd + l, m))
        return None
    res["percursos_m"] = {k: path_len("r1_oeste", k) for k in ("v_praca", "r4_mirante", "r3_pedregal", "v_lagoa_margem", "r4_cabana")}
    res["percursos_min_a_1_5ms"] = {k: (round(v / 1.5 / 60.0, 2) if v else None) for k, v in res["percursos_m"].items()}
    return res

def outlines(mask):
    """Contornos externos (em px de mundo) dos componentes 4-conexos de `mask`: arestas de borda entre células, encadeadas, simplificadas (RDP) e suavizadas (Chaikin)."""
    lab = np.zeros(mask.shape, np.int32); n = 0
    for j in range(NY):
        for i in range(NX):
            if mask[j, i] and not lab[j, i]:
                n += 1; st = [(j, i)]; lab[j, i] = n
                while st:
                    a, b = st.pop()
                    for dj, di in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nj, ni = a + dj, b + di
                        if 0 <= nj < NY and 0 <= ni < NX and mask[nj, ni] and not lab[nj, ni]:
                            lab[nj, ni] = n; st.append((nj, ni))
    out = []
    for c in range(1, n + 1):
        m = lab == c
        if m.sum() < 12: continue
        nxt = {}
        def inside(j, i): return 0 <= j < NY and 0 <= i < NX and m[j, i]
        for j, i in zip(*np.nonzero(m)):
            j = int(j); i = int(i)
            if not inside(j - 1, i): nxt[(i, j)] = (i + 1, j)              # borda norte (esq→dir)
            if not inside(j, i + 1): nxt[(i + 1, j)] = (i + 1, j + 1)      # leste (cima→baixo)
            if not inside(j + 1, i): nxt[(i + 1, j + 1)] = (i, j + 1)      # sul (dir→esq)
            if not inside(j, i - 1): nxt[(i, j + 1)] = (i, j)              # oeste (baixo→cima)
        best = []
        seen = set()
        for start in list(nxt):
            if start in seen: continue
            loop = [start]; seen.add(start); cur = nxt[start]
            while cur != start and cur in nxt and cur not in seen:
                loop.append(cur); seen.add(cur); cur = nxt[cur]
            if len(loop) > len(best): best = loop
        pts = [(x * CELL, y * CELL) for x, y in best]
        h = len(pts) // 2
        pts = rdp(pts[:h + 1], 3.0)[:-1] + rdp(pts[h:] + [pts[0]], 3.0)[:-1]
        for _ in range(2):
            q = []
            for k in range(len(pts)):
                a, b = pts[k], pts[(k + 1) % len(pts)]
                q.append((0.75 * a[0] + 0.25 * b[0], 0.75 * a[1] + 0.25 * b[1])); q.append((0.25 * a[0] + 0.75 * b[0], 0.25 * a[1] + 0.75 * b[1]))
            pts = q
        out.append([[round(x, 1), round(y, 1)] for x, y in pts])
    return out

def water_features(A):
    """Corpos d'água fora da região 1 (a região 1 mantém os polígonos aprovados de field.json) + canais com tangente de fluxo para a física e a animação da água."""
    extra = A["water"] & ~A["river1"]
    polys = []
    for k, pl in enumerate(outlines(extra)):
        cx = sum(p[0] for p in pl) / len(pl); cy = sum(p[1] for p in pl) / len(pl)
        polys.append({"id": f"agua_{k}", "regiao": 2 if cx >= REG_W and cy < REG_H else (3 if cx < REG_W and cy >= REG_H else (4 if cx >= REG_W else 1)), "poligono": pl,
                      "lagoa": bool(A["lagoa"][min(NY - 1, int(cy / CELL)), min(NX - 1, int(cx / CELL))]) or any(A["lagoa"][min(NY - 1, int(p[1] / CELL)), min(NX - 1, int(p[0] / CELL))] for p in pl[::6])})
    canais = []
    def ch(id_, pts, w, tipo):
        pts = smooth_world(pts)
        canais.append({"id": id_, "tipo": tipo, "largura_px": w, "pontos": [[round(x, 1), round(y, 1)] for x, y in pts]})
    c1 = sorted(A["centers1"], key=lambda p: p[1])
    ch("rio_propriedade_norte", [p for p in c1 if p[1] < 392][::6], 50, "rio")
    ch("rio_propriedade_sul", [p for p in c1 if p[1] >= 392][::6], 50, "rio")
    ch("rio_campos_baixos", A["river_path"][::3], 46, "rio")
    ch("ribeirao_do_pasto", A["ribeirao"][::3], 30, "ribeirao")
    ch("riacho_da_serra", A["riacho_pov"][::3], 22, "riacho")
    ch("riacho_do_pedregal", A["nascente_oeste"][::3], 16, "riacho")
    return polys, canais

def main():
    A = build()
    nodes, edges, lotes = plan_circulation(A)
    burn_roads(A, edges)
    aud = audit(A, nodes, edges, lotes)
    save_layers(A, nodes, edges, lotes)
    h = hashlib.sha256()
    for k in ("z_f", "soil", "uso", "hab"):
        h.update(np.ascontiguousarray(A[k]).tobytes())
    meta = {"schema": 1, "versao": "m17.1", "semente": SEED, "celula_px": CELL, "px_por_m": PXM, "mundo_px": [WX, WY], "grade": [NX, NY], "regioes": REGIOES,
            "hipoteses": ["relevo sintético em metros na régua do jogo (21 px/m): amplitude ~0-14 m; calha geral caindo para o sul; serra ao norte do povoado; colina da mata alta ao sudeste",
                          "solos por regras de declividade/umidade/posição (pedologia simplificada) — não são medições de campo",
                          "rio da região 1 e estrada existente lidos de field.json/ground_orig_s0.png (arte aprovada preservada); prolongamento do rio e ribeirão são projetados",
                          "lagoa nasce da bacia (nível de transbordo), não de uma elipse; escoa para o ribeirão",
                          "estradas por menor custo (declividade, várzea, mata, água); travessias de água só como ponte/vau"],
            "legendas": {"solo": {str(k): v for k, v in SOLOS.items()}, "solo_propriedades": {SOLOS[k]: {"drenagem": v[0], "fertilidade": v[1], "uso_preferencial": v[2]} for k, v in SOLO_PROP.items()},
                         "uso": {str(k): v for k, v in USOS.items()}, "habitat": {str(k): v for k, v in HABITATS.items()}},
            "camadas": {"dem_cm.png": "uint16, (z+5 m)*100", "declividade_pct4.png": "uint8, %*4", "acumulo_log.png": "uint8, ln(1+células)*22", "solo_id.png": "ids de solo", "uso_id.png": "ids de uso",
                        "habitat_id.png": "ids de habitat", "hand_cm2.png": "uint8, HAND m*50", "cheia.png": "0/255 risco de cheia", "agua.png": "0/255", "estrada.png": "0/255"},
            "niveis_circulacao": NIVEIS, "nos": list(nodes.values()), "arestas": edges, "lotes": lotes, "identidade": IDENTIDADE, "regioes_estatisticas": stats_by_region(A),
            "lagoa": {"centro": list(A["lag_c"]), "nivel_transbordo_m": round(float(A["level_lag"]), 3), "area_px2": int(A["lagoa"].sum() * CELL * CELL)},
            "agua": water_features(A)[0], "canais": water_features(A)[1],
            "auditoria": aud, "hash_camadas": h.hexdigest()[:16]}
    (GODOT / "design" / "atlas_m17.json").write_text(json.dumps(meta, indent=1, ensure_ascii=False))
    import base64
    b64 = lambda a: base64.b64encode(np.ascontiguousarray(a).tobytes()).decode()
    cam = {"schema": 1, "grade": [NX, NY], "celula_px": CELL, "hash": meta["hash_camadas"],
           "solo": b64(A["soil"].astype(np.uint8)), "uso": b64(A["uso"].astype(np.uint8)), "habitat": b64(A["hab"].astype(np.uint8)),
           "agua": b64(A["water"].astype(np.uint8)), "estrada": b64(A["road"].astype(np.uint8)), "cheia": b64(A["flood"].astype(np.uint8)),
           "declividade_pct4": b64(np.clip(A["slope"] * 4.0, 0, 255).astype(np.uint8)), "hand_cm2": b64(np.clip(A["hand"] * 50.0, 0, 255).astype(np.uint8)),
           "dem_cm": b64(np.clip((A["z_f"] + 5.0) * 100.0, 0, 65535).astype("<u2"))}
    (GODOT / "design" / "atlas_m17_camadas.json").write_text(json.dumps(cam))
    print(json.dumps(aud, ensure_ascii=False, indent=1))
    print("hash", meta["hash_camadas"])
    if "--audit" in sys.argv:
        bad = aud["lotes_inadequados"] or aud["nos_inalcancaveis_a_partir_da_entrada"] or aud["arestas_que_cruzam_agua_alem_de_ponte_ou_vau"]
        sys.exit(1 if bad else 0)

if __name__ == "__main__":
    main()
