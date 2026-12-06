#!/usr/bin/env python3
"""M17 pisos das 4 regiões a partir do atlas (godot/design/atlas_m17.json + atlas_m17_camadas.json): estradas por nível (largura/material), lagoa e cursos d'água por
contorno do atlas (não elipse), compostos pelo mesmo compositor PixelLab de tiles (paisagem_ground.build) e depois graduados por SOLO (material por unidade pedológica).
Região 1: preserva a arte aprovada (ground_orig_s*.png) e só PINTA as trilhas novas de acesso (portas/portões e a estrada sul) -> ground1_s*.png.
Regiões 2, 3, 4 -> ground2/3/4_s*.png. Também grava godot/design/povoado_planta_m17.json (planta local da região 2 lida por Layout/mapa).
A gradação por solo é código sobre tiles PixelLab (interino): tilesets de solo próprios dependem de gerações PixelLab da categoria paisagem (ver MISSAO_M17).
Uso: python tools/regioes_m17.py"""
import json, base64, sys, math
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
sys.path.insert(0, str(Path(__file__).resolve().parent))
import paisagem_ground as G
ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "godot/data"
DESIGN = ROOT / "godot/design"
GRASS = (135, 149, 88, 255); PATH = (189, 168, 118, 255); WATER = (83, 127, 131, 255)
RW, RH = 1536, 784
REG = {1: (0, 0), 2: (RW, 0), 3: (0, RH), 4: (RW, RH)}

def load_atlas():
    a = json.loads((DESIGN / "atlas_m17.json").read_text())
    c = json.loads((DESIGN / "atlas_m17_camadas.json").read_text())
    nx, ny = c["grade"]
    L = {k: np.frombuffer(base64.b64decode(c[k]), np.uint8).reshape(ny, nx) for k in ("solo", "uso", "habitat", "agua", "estrada", "cheia")}
    return a, L

def draw_world(atlas, only_new_r1=True):
    """Tela do mundo inteiro com estradas e água do atlas (regiões 2–4 completas; região 1 só trilhas novas)."""
    W, H = atlas["mundo_px"]
    im = Image.new("RGBA", (W, H), GRASS)
    d = ImageDraw.Draw(im)
    def road(pts, w):
        pts = [tuple(p) for p in pts]
        for a, b in zip(pts, pts[1:]):
            d.line([a, b], fill=PATH, width=w)
        for p in pts:
            d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=PATH)
    for ag in atlas["agua"]:
        d.polygon([tuple(p) for p in ag["poligono"]], fill=WATER)
    pr = [n for n in atlas["nos"] if n["id"] == "v_praca"][0]
    d.ellipse([pr["x"] - 64, pr["y"] - 44, pr["x"] + 64, pr["y"] + 44], fill=PATH)
    for e in atlas["arestas"]:
        w = {"A": 40, "B": 28, "C": 18}[e["nivel"]]
        road(e["pontos"], w)
    # lagoa: cais de madeira é objeto (decoração); aqui só a margem de terra batida (2 px de largura de passagem) até a água
    return im

def r1_extra_trails(atlas):
    """Trilhas novas dentro da região 1 (acessos às portas e estrada sul): máscara em coordenadas locais da região 1."""
    im = Image.new("L", (RW, RH), 0)
    d = ImageDraw.Draw(im)
    for e in atlas["arestas"]:
        if e.get("existente"):
            continue
        pts = [tuple(p) for p in e["pontos"]]
        w = {"A": 40, "B": 28, "C": 18}[e["nivel"]]
        for a, b in zip(pts, pts[1:]):
            if min(a[0], b[0]) < RW + w and min(a[1], b[1]) < RH + w:      # M18: segmentos que cruzam a emenda vão até a borda (PIL recorta); antes paravam antes dela e a trilha da vizinha nascia do nada
                d.line([a, b], fill=255, width=w)
        for p in pts:
            if p[0] < RW and p[1] < RH:
                d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=255)
    return np.asarray(im) > 0

# tintas por unidade pedológica (multiplicadores RGB aplicados só onde há grama) — gradação interina sobre os tiles PixelLab
SOLO_TINT = {1: (0.93, 0.95, 0.88), 2: (0.80, 0.93, 0.93), 3: (1.0, 1.0, 1.0), 4: (1.07, 0.97, 0.86), 5: (1.20, 1.15, 0.90), 6: (0.78, 0.78, 0.76), 7: (0.74, 0.86, 0.72)}

def soil_weights(layer_solo, x0, y0, w, h, cell=8):
    """Peso suave (0..1) de cada unidade de solo na região: máscara por célula ampliada com bicúbica e desfocada, normalizada."""
    cx0, cy0 = x0 // cell, y0 // cell
    sub = layer_solo[cy0:cy0 + h // cell, cx0:cx0 + w // cell]
    ws = {}
    for k in SOLO_TINT:
        m = (sub == k).astype(np.float32) * 255
        im = Image.fromarray(m.astype(np.uint8)).resize((w, h), Image.BICUBIC).filter(ImageFilter.GaussianBlur(7))
        ws[k] = np.asarray(im).astype(np.float32) / 255.0
    tot = np.maximum(sum(ws.values()), 1e-3)
    return {k: v / tot for k, v in ws.items()}

def soil_grade(img, region, atlas, L, season):
    x0, y0 = REG[region]
    a = np.asarray(img.convert("RGBA")).astype(np.float32) / 255.0
    rgb = a[..., :3]
    water = rgb[..., 2] > rgb[..., 0] + 0.05
    green = (rgb[..., 1] > np.maximum(rgb[..., 0], rgb[..., 2]) + 0.012) & ~water
    w = soil_weights(L["solo"], x0, y0, RW, RH)
    mult = np.zeros_like(rgb)
    for k, t in SOLO_TINT.items():
        mult += w[k][..., None] * np.array(t, np.float32)
    # bordas dos solos em blocos de 2 px (pixel art, não borrão): quantiza o multiplicador em 6 níveis por canal
    mult = np.round(mult * 12.0) / 12.0
    # pedregal: seixos claros/escuros esparsos onde o peso do solo raso é alto
    yy, xx = np.mgrid[0:RH, 0:RW]
    hsh = (((xx // 2) * 73856093) ^ ((yy // 2) * 19349663)) & 0xFFFF
    peb = (hsh % 997) < (w[6] * 70).astype(np.int32)
    out = np.where(green[..., None], rgb * mult, rgb)
    out = np.where((green & peb)[..., None], np.where(((hsh % 2) == 0)[..., None], out * 0.72, np.minimum(out * 1.28, 1.0)), out)
    a[..., :3] = np.clip(out, 0, 1)
    return Image.fromarray((a * 255).astype(np.uint8), "RGBA")

ALFA_SOLO = {7: 0.60}      # opacidade do overlay por unidade de solo
SOIL_TS = {6: "solo_pedregal", 2: "solo_varzea_b", 7: "solo_humus_c", 1: "solo_silte"}     # unidade de solo do atlas -> tileset PixelLab (grama -> solo)

def soil_overlay_factory(region, atlas, L):
    """Sobrepõe, em tiles Wang PixelLab de 16 px, os solos que o atlas distingue (pedregoso, várzea, húmus de mata, silte aluvial) onde dominam e longe de caminho/água.
    Regiões 2-4 (a região 1 mantém a arte aprovada). Pedaço interino: cada solo tem 1 tileset; variações por estação vêm da gradação sazonal."""
    x0, y0 = REG[region]
    sets = {k: G.load_tileset(t) for k, t in SOIL_TS.items()}
    sets = {k: v for k, v in sets.items() if v}
    w = soil_weights(L["solo"], x0, y0, RW, RH)
    stack = np.stack([w[k] for k in sets], 0) if sets else None
    keys = list(sets)
    rng = np.random.default_rng(1700 + region)
    def noise_field(sigma):
        f = rng.random((RH // 4, RW // 4)).astype(np.float32)
        im = Image.fromarray((f * 255).astype(np.uint8)).resize((RW, RH), Image.BICUBIC).filter(ImageFilter.GaussianBlur(sigma))
        a = np.asarray(im).astype(np.float32)
        return (a - a.min()) / max(float(a.max() - a.min()), 1e-3)
    # cada solo só ocupa parte da sua área (ruído de baixa frequência): manchas orgânicas e barras de silte intermitentes, sem faixas paralelas contínuas nem placas chapadas
    NOISE_THR = {6: 0.40, 2: 0.60, 7: 0.42, 1: 0.58}   # M18: várzea em manchas menores (limiar mais alto, sigma menor), não faixas contínuas
    noise = {k: noise_field({1: 18.0, 2: 11.0, 7: 15.0}.get(k, 26.0)) for k in sets}
    lowf_global = noise_field(7.0)
    lowf_mid_global = noise_field(3.5)
    _cache = {}
    def sem_base(tile, ts):
        """Torna transparentes os pixels do tile que têm a cor da grama-base do tileset: o tile deixa de trazer um retângulo de grama própria (mais escura que o chão aprovado) e só pinta o solo."""
        k = (id(tile), id(ts))
        if k in _cache:
            return _cache[k]
        base = ts["tiles"][ts["base"] * 4]
        pal = np.unique(np.array(base.convert("RGB")).reshape(-1, 3), axis=0).astype(np.int32)
        a = np.array(tile)
        rgb = a[..., :3].astype(np.int32)[:, :, None, :]
        d = np.abs(rgb - pal[None, None, :, :]).sum(-1).min(-1)
        a[..., 3] = np.where(d <= 36, 0, a[..., 3])
        r = Image.fromarray(a, "RGBA")
        _cache[k] = r
        return r
    def overlay(out, path_m, water_m, season):
        if not sets:
            return out
        TS = sets[keys[0]]["size"]
        G.TS = TS
        near = ImageFilter.MaxFilter(13)
        block = np.asarray(Image.fromarray(((path_m | water_m) * 255).astype(np.uint8)).filter(near)) > 0
        arg = stack.argmax(0)
        res = out.copy()
        h, wd = path_m.shape
        stones = np.zeros((h, wd), bool)
        for i, k in enumerate(keys):
            m = (arg == i) & (stack[i] > 0.6) & ~block & (noise[k] > NOISE_THR[k])
            if not m.any():
                continue
            v = G.vertices(m, 0.5)
            ts = sets[k]
            for cy in range(-(-h // TS)):
                for cx in range(-(-wd // TS)):
                    if not any(v[cy + dy, cx + dx] for dy, dx in ((0, 0), (0, 1), (1, 0), (1, 1))):
                        continue
                    tile = G.pick(ts, v, cx, cy)
                    if tile is not None:
                        t2 = sem_base(tile, ts)
                        if k in ALFA_SOLO:        # M18: húmus escuro em área grande vira "terra sobre grama" (a grama aparece por baixo), não placa marrom
                            a2 = np.array(t2)
                            a2[..., 3] = (a2[..., 3].astype(np.float32) * ALFA_SOLO[k]).astype(np.uint8)
                            t2 = Image.fromarray(a2, "RGBA")
                        res.alpha_composite(t2, (cx * TS, cy * TS))
            if k == 6:
                stones |= m
        res = res.crop((0, 0, wd, h))
        # M18: o solo pintado nunca fica como placa chapada — variação de brilho em baixa frequência + salpicos de 2 px (determinísticos) onde o overlay mudou o chão
        base_px = np.array(out.crop((0, 0, wd, h)))
        cur_px = np.array(res)
        chg = np.any(cur_px != base_px, axis=-1)
        lowf = lowf_global
        lowf_mid = lowf_mid_global
        yy0, xx0 = np.mgrid[0:h, 0:wd]
        hs0 = (((xx0 // 2) * 2654435761) ^ ((yy0 // 2) * 40503) ^ (region * 977)) & 0xFFFF
        gain = 0.88 + 0.40 * lowf
        gain = np.where(chg & ((hs0 % 11) == 0), gain * 0.78, gain)
        gain = np.where(chg & ((hs0 % 13) == 1), gain * 1.28, gain)
        cur_px[..., :3] = np.where(chg[..., None], np.clip(cur_px[..., :3].astype(np.float32) * gain[..., None], 0, 255).astype(np.uint8), cur_px[..., :3])
        # manchas de musgo (verde-oliva) e serapilheira (marrom claro) em blocos de 2 px dentro do solo pintado: nenhuma placa de cor única
        escuro = (cur_px[..., 0] < 135) & (cur_px[..., 0].astype(np.int32) >= cur_px[..., 1].astype(np.int32) - 4)      # só onde o pixel é solo escuro (nunca em trilha de areia ou grama)
        moss = chg & escuro & (lowf_mid > 0.64)
        litter = chg & escuro & ((hs0 % 17) < 2)
        px3 = cur_px[..., :3].astype(np.float32)
        px3 = np.where(moss[..., None], px3 * 0.55 + np.array([74, 96, 46], np.float32) * 0.45, px3)
        px3 = np.where(litter[..., None], px3 * 0.6 + np.array([146, 108, 66], np.float32) * 0.4, px3)
        cur_px[..., :3] = px3.clip(0, 255).astype(np.uint8)
        res = Image.fromarray(cur_px, "RGBA")
        # pedregal: seixos e lascas em blocos de 2 px (determinísticos) dentro da área do solo, para quebrar a placa de tile liso
        px = np.array(res)
        yy, xx = np.mgrid[0:h, 0:wd]
        hs = (((xx // 2) * 73856093) ^ ((yy // 2) * 19349663)) & 0xFFFF
        dark = stones & ((hs % 997) < 22)
        light = stones & ((hs % 991) < 14)
        px[..., :3] = np.where(dark[..., None], (px[..., :3] * 0.62).astype(np.uint8), px[..., :3])
        px[..., :3] = np.where(light[..., None], np.minimum(px[..., :3].astype(np.int32) * 1.25 + 8, 255).astype(np.uint8), px[..., :3])
        return Image.fromarray(px, "RGBA")
    return overlay

BAYER8 = np.array([[0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26], [12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22],
                   [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25], [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]], np.float32) / 64.0

def _classes(a):
    r, g, b = [a[..., i].astype(np.int32) for i in range(3)]
    water = (b > r + 25) & (b >= g - 10)
    path = (r > g + 5) & (r > 130) & (b < r - 30)
    grass = (g >= r - 6) & (g > b + 25) & ~water & ~path
    return water, path, grass

def costura(img, vizinho, lado, banda=96):
    """M18: costura de região. A faixa de `banda` px junto à emenda mistura (dither de Bayer, pixel a pixel: sem borrar) a grama desta região com o espelho da borda da vizinha,
    para o tom e a textura da grama não saltarem na linha; água e trilha nunca são apagadas por isso (rio e estrada seguem contínuos), só a grama é costurada.
    lado: 'topo' (vizinha ao norte) ou 'esq' (vizinha a oeste). A região 1 (arte aprovada) nunca é alterada."""
    a = np.array(img.convert("RGBA")); v = np.array(vizinho.convert("RGBA"))
    h, w = a.shape[:2]
    if lado == "topo":
        ext = v[::-1][:banda]                   # linha j = j-ésima linha da vizinha contada a partir da emenda
        reg = a[:banda]
        d = np.arange(banda, dtype=np.float32)[:, None] * np.ones((1, w), np.float32)
        yy, xx = np.mgrid[0:banda, 0:w]
    else:
        ext = v[:, ::-1][:, :banda]
        reg = a[:, :banda]
        d = np.ones((h, 1), np.float32) * np.arange(banda, dtype=np.float32)[None, :]
        yy, xx = np.mgrid[0:h, 0:banda]
    wgt = np.clip(1.0 - d / banda, 0.0, 1.0) ** 1.25
    _, _, g_reg = _classes(reg)
    wa_e, pa_e, g_ext = _classes(ext)
    use = (BAYER8[yy % 8, xx % 8] < wgt) & g_reg & g_ext
    reg2 = np.where(use[..., None], ext, reg)
    if lado == "topo":
        a[:banda] = reg2
    else:
        a[:, :banda] = reg2
    return Image.fromarray(a, "RGBA")

def generate_fords(atlas):
    """PF-30: travessias rasas apenas sobre as trilhas existentes dos Campos Baixos.
    O rio do atlas continua intacto; só a máscara de bloqueio de nado muda.
    Geometria gerada offline, nunca recortada a cada frame.
    """
    from shapely.geometry import Polygon, LineString, Point
    from shapely.ops import unary_union
    def polygons(g):
        if g.is_empty:
            return []
        if g.geom_type == "Polygon":
            return [g]
        if hasattr(g, "geoms"):
            return [p for x in g.geoms for p in polygons(x)]
        return []
    def encode(g):
        out = []
        for p in polygons(g):
            if p.area < 0.01:
                continue
            if p.interiors:
                raise ValueError("PF30: recorte com buracos; nao publicar colisao incorreta")
            out.append([[round(x, 4), round(y, 4)] for x, y in list(p.exterior.coords)[:-1]])
        return out
    corridors = []
    for e in atlas["arestas"]:
        if e["id"] not in ("trilha_vau", "trilha_pedregal"):
            continue
        line = LineString(e["pontos"])
        for q in e.get("travessias_agua", []):
            if q[1] < RH:
                continue
            # 42 px de aproximação em cada margem; largura 18 igual à trilha desenhada.
            near = line.intersection(Point(q).buffer(42))
            if not near.is_empty:
                corridors.append(near.buffer(9, cap_style=1, join_style=1))
    if not corridors:
        raise ValueError("PF30: atlas sem travessias previstas")
    corridor = unary_union(corridors)
    deep = []
    shallow = []
    area = 0.0
    for ag in atlas["agua"]:
        p = Polygon(ag["poligono"])
        if not p.is_valid:
            p = p.buffer(0)
        if ag.get("lagoa") or not p.intersects(corridor):
            deep.append(None)  # manter o polígono original sem mudanças
            continue
        cut = p.intersection(corridor)
        diff = p.difference(corridor)
        if abs(p.area - diff.area - cut.area) > 0.01:
            raise ValueError("PF30: perda de area no recorte")
        deep.append(encode(diff))
        shallow.extend(encode(cut))
        area += cut.area
    if area <= 0 or not shallow:
        raise ValueError("PF30: nenhuma faixa rasa real")
    (DESIGN / "vau_m18.json").write_text(json.dumps({"atlas": atlas["hash_camadas"], "deep": deep, "shallow": shallow, "area_px2": round(area, 2)}, ensure_ascii=False))
    print("PF30_VAUS", len(shallow), "faixas;", round(area, 2), "px2 de passagem rasa")

def build():
    atlas, L = load_atlas()
    generate_fords(atlas)
    world = draw_world(atlas)
    extra = r1_extra_trails(atlas)
    for s in range(4):
        # região 1: arte aprovada + trilhas novas
        orig_src = DATA / f"ground_orig_s{s}.png"
        if not orig_src.exists():
            print("sem ground_orig_s%d.png (rode paisagem_ground.py antes)" % s)
            continue
        r1 = Image.open(orig_src).convert("RGBA")
        arr = np.array(r1)
        arr[extra] = PATH
        Image.fromarray(arr, "RGBA").save(DATA / f"ground_orig1_s{s}.png")
        for rid in (2, 3, 4):
            x0, y0 = REG[rid]
            world.crop((x0, y0, x0 + RW, y0 + RH)).save(DATA / f"ground_orig{rid}_s{s}.png")
    for rid, pref in ((1, "ground1"), (2, "ground2"), (3, "ground3"), (4, "ground4")):
        G.build(seasons=(0, 1, 2, 3), prefix=pref, keep_regions=(rid == 1), overlay=(soil_overlay_factory(rid, atlas, L) if rid > 1 else None))
    for rid in (2, 3, 4):
        for s in range(4):
            p = DATA / f"ground{rid}_s{s}.png"
            if p.exists():
                soil_grade(Image.open(p), rid, atlas, L, s).save(p)
    # M18: costuras entre regiões (grama sem salto de tom na emenda; rio/estrada contínuos). Ordem: 2 (oeste=1), 3 (norte=1), 4 (norte=2, oeste=3).
    for s in range(4):
        P = {r: DATA / f"ground{r}_s{s}.png" for r in (1, 2, 3, 4)}
        if not all(p.exists() for p in P.values()):
            continue
        g1, g2, g3, g4 = [Image.open(P[r]).convert("RGBA") for r in (1, 2, 3, 4)]
        g2 = costura(g2, g1, "esq"); g3 = costura(g3, g1, "topo")
        g4 = costura(costura(g4, g2, "topo"), g3, "esq")
        for r, im in ((2, g2), (3, g3), (4, g4)):
            im.save(P[r])
    planta(atlas)
    grafo(atlas)
    atualiza_layout(atlas)

def grafo(atlas):
    """Grafo de caminhada v3 dos moradores/visitantes: nós antigos da região 1 preservados; a rede nova vem das polilinhas do atlas densificadas (a cada <=64 px),
    portas dos lotes e destinos nomeados. Nós do povoado e das regiões 3/4 em coordenadas de MUNDO."""
    old = json.loads((DESIGN / "moradores_m07.json").read_text())["grafo"]
    nodes = {k: v for k, v in old["nos"].items() if not (k.startswith("v_") or k == "venda")}
    edges = [e for e in old["arestas"] if e[0] in nodes and e[1] in nodes]
    def add_edge(a, b):
        if a != b and [a, b] not in edges and [b, a] not in edges:
            edges.append([a, b])
    # PF41: the original diagonal crosses the fixed bench at (850,405), whose
    # 26x6 px footprint is instantiated by WorldDecor._objects. Keep the
    # street endpoints and pass south/west of the bench with body clearance.
    edges = [e for e in edges if set(e) != {"cruz", "r3"}]
    nodes["r3_banco_sul"] = [832, 414]
    add_edge("cruz", "r3_banco_sul"); add_edge("r3_banco_sul", "r3")
    # M17-B: galinheiro reimplantado no pasto leste (tools/reimplantacao_m17.py); depósito passa a ligar-se ao cruzamento (trilha original)
    nodes["galinheiro"] = [1226, 334]
    edges = [e for e in edges if "galinheiro" not in e]
    add_edge("r1", "galinheiro"); add_edge("r2b", "galinheiro")
    nodes["deposito"] = [1352, 410]                                # M18: depósito reimplantado ao norte da estrada leste (tools/reimplantacao_m17.py, DELTA_DEP)
    edges = [e for e in edges if "deposito" not in e or "galinheiro" in e]
    add_edge("r1", "deposito")
    def dens(pts, step=64.0):
        out = [pts[0]]
        for a, b in zip(pts, pts[1:]):
            n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1]) / step + 0.999))
            for k in range(1, n + 1):
                out.append([a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n])
        return out
    def nearest(p, within):
        best, bd = None, within
        for k, v in nodes.items():
            d = math.hypot(v[0] - p[0], v[1] - p[1])
            if d < bd: best, bd = k, d
        return best
    for e in atlas["arestas"]:
        if e.get("existente") or e["id"].startswith("acesso_"):
            continue
        pts = dens(e["pontos"])
        prev = None
        for k, p in enumerate(pts):
            near = nearest(p, 14.0) if k in (0, len(pts) - 1) else None
            nid = near or f"{e['id']}:{k}"
            if nid not in nodes: nodes[nid] = [round(p[0]), round(p[1])]
            if prev: add_edge(prev, nid)
            prev = nid
    for n in atlas["nos"]:
        if n["tipo"] in ("portao_regiao", "vau", "mirante", "curral", "cabana", "cais", "praca") and not n["id"].startswith("r1_"):
            nodes[n["id"]] = [round(n["x"]), round(n["y"])]
            q = nearest([n["x"], n["y"]], 80.0) if False else None
            best, bd = None, 1e9
            for k, v in nodes.items():
                if k == n["id"]: continue
                d = math.hypot(v[0] - n["x"], v[1] - n["y"])
                if d < bd: best, bd = k, d
            if best: add_edge(n["id"], best)
    for lid, alias in (("venda_helena", "venda"), ("consultorio_clara", "v_clara"), ("oficina_tobias", "v_tobias"), ("mercado_comunitario", "v_mercado")):
        door = [round(atlas["lotes"][lid]["porta"][0]), round(atlas["lotes"][lid]["porta"][1])]     # M17: porta canônica do atlas (pé do prédio = pe, porta = pe + 6); sem recuo duplicado
        nodes[alias] = door
        best, bd = None, 1e9
        for k, v in nodes.items():
            if k == alias or k in ("venda", "v_clara", "v_tobias", "v_mercado"): continue
            d = math.hypot(v[0] - door[0], v[1] - door[1])
            if d < bd: best, bd = k, d
        add_edge(alias, best)
    pr = [n for n in atlas["nos"] if n["id"] == "v_praca"][0]
    poco = [round(pr["x"] + 78), round(pr["y"] + 46)]  # stand in front of the solid well, not inside it
    # The direct square/well link cut the market corner. Connect the approach
    # to its nearest clear street point using the same footprint as the atlas.
    from atlas_m17 import building_route_rects, segment_hits_rect
    blockers = building_route_rects(atlas["lotes"])
    blockers.append((pr["x"] + 66, pr["y"] + 24, pr["x"] + 90, pr["y"] + 38))
    approaches = [key for key, point in nodes.items() if key.startswith("rua_tobias:")
                  and all(not segment_hits_rect(poco, point, rect) for rect in blockers)]
    if not approaches:
        raise ValueError("Poço sem acesso livre à rua do Tobias")
    approach = min(approaches, key=lambda key: math.hypot(nodes[key][0] - poco[0], nodes[key][1] - poco[1]))
    nodes["v_poco"] = poco; add_edge("v_poco", approach)
    nodes["v_lagoa"] = nodes["v_lagoa_margem"]
    add_edge("v_lagoa", "v_lagoa_margem")
    # liga a estrada existente da região 1 ao novo ramo (nó 'leste' ao primeiro nó da estrada do povoado)
    first = [k for k in nodes if k.startswith("estrada_povoado:")]
    if first:
        add_edge("leste", min(first, key=lambda k: math.hypot(nodes[k][0] - nodes['leste'][0], nodes[k][1] - nodes['leste'][1])))
    # estrada sul: da cruz (pátio/horta) ao ramo da região 3
    cs = [k for k in nodes if k.startswith("estrada_sul:")]
    if cs:
        add_edge("cruz", min(cs, key=lambda k: math.hypot(nodes[k][0] - nodes['cruz'][0], nodes[k][1] - nodes['cruz'][1])))
    out = {"schema": 3, "nota": "M17: grafo derivado do atlas (nós antigos da região 1 preservados)", "atlas": atlas["hash_camadas"], "nos": nodes, "arestas": edges}
    (DESIGN / "grafo_m17.json").write_text(json.dumps(out, ensure_ascii=False))
    print("grafo M17:", len(nodes), "nós,", len(edges), "arestas")

def atualiza_layout(atlas):
    """Zonas e destinos do layout (design/layout_propriedade_m15.json) das regiões 2-4 passam a vir do atlas (idempotente); região 1 intocada."""
    p = DESIGN / "layout_propriedade_m15.json"
    lay = json.loads(p.read_text())
    L = atlas["lotes"]
    xs = [l["pe"][0] for l in L.values()]; ys = [l["pe"][1] for l in L.values()]
    lag = atlas["lagoa"]
    lag_rect = [lag["centro"][0] - 250, lag["centro"][1] - 120, lag["centro"][0] + 250, lag["centro"][1] + 120]
    vil = [min(xs) - 140, min(ys) - 190, min(max(xs) + 140, lag_rect[0] - 6), max(ys) + 50]
    lay["zonas"]["povoado"]["rect"] = [round(v) for v in vil]
    lay["zonas"]["lagoa_regiao"]["rect"] = [round(v) for v in lag_rect]
    D = lay["destinos"]
    pr = [n for n in atlas["nos"] if n["id"] == "v_praca"][0]
    door = lambda k: [L[k]["pe"][0], L[k]["pe"][1] - 11]
    D["povoado_praca"] = {"x": pr["x"], "y": pr["y"]}
    D["venda_helena"] = dict(zip("xy", door("venda_helena")))
    D["oficina_tobias"] = dict(zip("xy", door("oficina_tobias")))
    D["consultorio_clara"] = dict(zip("xy", door("consultorio_clara")))
    D["mercado"] = dict(zip("xy", door("mercado_comunitario")))
    D["lagoa"] = {"x": [n for n in atlas["nos"] if n["id"] == "v_lagoa_margem"][0]["x"], "y": [n for n in atlas["nos"] if n["id"] == "v_lagoa_margem"][0]["y"]}
    for nid in ("r3_sede_pasto", "r3_pedregal", "r3_vau", "r4_cabana", "r4_mirante", "r4_ribeirao_vau", "v_serra_norte"):
        n = [q for q in atlas["nos"] if q["id"] == nid][0]
        D[nid] = {"x": n["x"], "y": n["y"]}
    D["deposito"] = {"x": 1346, "y": 412}                           # M18: porta do depósito reimplantado
    lay["objetos_por_funcao"]["tool_rack"]["perto"] = [1398, 404]
    lay["objetos_por_funcao"]["tool_rack"]["zona"] = "galinheiro_quintal"
    lay["zonas"]["galinheiro_quintal"]["rect"] = [1182, 262, 1436, 440]     # M18: quintal de serviço leste (galinheiro + depósito)
    lay["zonas"]["pasto"]["rect"] = [1440, 200, 1536, 440]
    lay["atlas"] = atlas["hash_camadas"]
    p.write_text(json.dumps(lay, indent=1, ensure_ascii=False))

def planta(atlas):
    """Planta local da região 2 (coordenadas locais; origem do mundo [1536,0]) — mesmo contrato do M16 + polígono real da lagoa e rede viária do atlas."""
    praca = [n for n in atlas["nos"] if n["id"] == "v_praca"][0]
    local = lambda p: [round(p[0] - RW, 1), round(p[1], 1)]
    ruas = []
    for e in atlas["arestas"]:
        if e["id"].startswith(("rua_", "trilha_lagoa", "trilha_serra")):
            ruas.append({"id": e["id"], "nivel": e["nivel"], "pontos": [local(p) for p in e["pontos"]]})
    lotes = {}
    for k, l in atlas["lotes"].items():
        lotes[k] = {"arte": l["arte"], "pe": local(l["pe"]), "porta": local(l["porta"]), "funcao": l["funcao"], "solo": l.get("solo", ""), "declividade_pct": l.get("declividade_pct", 0), "interior": "sala_jogavel_m18", "interior_nota": "M18 P0b: sala jogável (design/interiores_povoado_m18.json, tools/interiores_povoado_m18.py): paredes físicas com vão só na porta, mobília, estação do morador; o atendimento continua no nó do grafo (porta) e o morador é desenhado na estação"}
    lag = atlas["lagoa"]
    lag_poly = None
    xs0 = lag["centro"][0]
    # contorno da lagoa = o polígono d'água da região 2 cujo centroide está mais perto do centro da lagoa
    best = None
    for ag in atlas["agua"]:
        if ag["regiao"] == 2:
            best = ag
    if best:
        pts = best["poligono"]
        lag_poly = [local(p) for p in pts]
    rx = ry = 0.0
    if lag_poly:
        xs = [p[0] for p in lag_poly]; ys = [p[1] for p in lag_poly]
    est = [e for e in atlas["arestas"] if e["id"] == "estrada_povoado"][0]
    plan = {"schema": 2, "regiao": "povoado", "origem_mundo": [RW, 0], "tamanho": [RW, RH],
            "estrada": [local(p) for p in est["pontos"]],
            "praca": {"centro": local([praca["x"], praca["y"]]), "raio": 62},
            "ruas": ruas,
            "lagoa": {"centro": local(lag["centro"]), "rx": 150.0, "ry": 64.0, "area_px2": lag["area_px2"], "nivel_transbordo_m": lag["nivel_transbordo_m"], "poligono": lag_poly},
            "lotes": lotes,
            "pocos": [local([praca["x"] + 78, praca["y"] + 34])],
            "bancos": [local([praca["x"] - 74, praca["y"] + 40]), local([praca["x"] + 10, praca["y"] - 56])],
            "tamanho_mundo": atlas["mundo_px"], "atlas": atlas["hash_camadas"]}
    (DESIGN / "povoado_planta_m17.json").write_text(json.dumps(plan, indent=1, ensure_ascii=False))
    print("planta M17:", len(lotes), "lotes,", len(ruas), "ruas")

if __name__ == "__main__":
    build()
