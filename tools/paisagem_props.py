#!/usr/bin/env python3
"""Vegetação PixelLab (lote 2) → atlas do jogo. Gera as variantes por estação SEM novas gerações (matiz/saturação das folhas), recorta/ancora e escreve:
  godot/data/tree_art/tree_<tipo>_<estacao>.png + godot/data/tree_art.json   (árvores; o jogo troca a copa original quando existe)
  godot/data/world_art/<nome>.png + atualização de world_art.json            (arbusto_<estacao>, pedra_0..2, flower_<cor>_<v>) mantendo nomes/âncoras do Decor
Roda depois de tools/world_art.py. Estações: 0 primavera, 1 verão, 2 outono, 3 inverno."""
import json, colorsys, hashlib
from pathlib import Path
import numpy as np
from PIL import Image
import sys
sys.path.insert(0, str(Path(__file__).resolve().parent))
import escala_m15 as ESC   # M15: régua universal de ativos (alvo em px por ativo, adendo de escala)
ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot/art_pixellab/paisagem"
DATA = ROOT / "godot/data"

def load(name):
    p = ART / name / "img_00.png"
    return Image.open(p).convert("RGBA") if p.exists() else None

def trim(im):
    bb = im.getchannel("A").getbbox()
    return im.crop(bb) if bb else im

def leafmask(a):
    r, g, b = [a[..., i].astype(float) / 255 for i in range(3)]
    mx, mn = np.maximum.reduce([r, g, b]), np.minimum.reduce([r, g, b])
    s = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    h = np.zeros_like(mx)
    d = np.maximum(mx - mn, 1e-6)
    h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
    return (h > 60) & (h < 200) & (s > 0.12) & (mx > 0.12), h, s, mx

def season(im, s, hue_target=None):
    """Folhas (matiz verde-azulado) por estação; casca/tronco/pedra intactos."""
    a = np.array(im).astype(float)
    lm, h, sat, val = leafmask(a.astype("uint8"))
    out = a.copy()
    ys, xs = np.nonzero(lm)
    for y, x in zip(ys, xs):
        r, g, b = a[y, x, :3] / 255
        hh, ss, vv = colorsys.rgb_to_hsv(r, g, b)
        k = int(hashlib.md5(f"{x},{y}".encode()).hexdigest()[:2], 16) / 255.0    # variação estável por pixel (cachos de folhas)
        if s == 0:      # primavera: verde fresco, um pouco mais claro
            nh, ns, nv = 0.255 + (hh - 0.30) * 0.25, ss * 0.88, min(1, vv * 1.04)
        elif s == 1:    # verão: verde profundo e saturado
            nh, ns, nv = 0.245 + (hh - 0.30) * 0.2, min(1, ss * 1.0), vv * 0.93
        elif s == 2:    # outono: laranja/amarelo/ocre em cachos
            nh = 0.065 + 0.07 * k if k > 0.25 else 0.17
            ns, nv = min(1, ss * 0.95 + 0.1), min(1, vv * 1.02)
        else:           # inverno: copa carregada de neve
            nh, ns, nv = 0.55, ss * 0.18, min(1, vv * 0.85 + 0.35)
        rr, gg, bb = colorsys.hsv_to_rgb(nh % 1.0, max(0, min(1, ns)), max(0, min(1, nv)))
        out[y, x, :3] = (rr * 255, gg * 255, bb * 255)
    return Image.fromarray(out.astype("uint8"), "RGBA")

def anchor_bottom(im):
    return [im.width / 2.0, float(im.height - 3)]

def build():
    man_p = DATA / "world_art.json"
    if not man_p.exists():
        print("world_art.json ausente (rode tools/world_art.py antes)"); return
    man = json.loads(man_p.read_text())
    (DATA / "world_art").mkdir(exist_ok=True)
    def put(name, im, anchor=None):
        im.save(DATA / "world_art" / f"{name}.png")
        man["sprites"][name] = {"file": f"world_art/{name}.png", "size": [im.width, im.height], "anchor": anchor or anchor_bottom(im)}
    n = 0
    # --- árvores: tipo 0 carvalho, 1 bétula, 2 pinheiro (as 3 copas do mapa)
    trees = {}
    (DATA / "tree_art").mkdir(exist_ok=True)
    for t, name in enumerate(["carvalho", "betula", "pinheiro"]):
        im = load(name)
        if im is None: continue
        im = trim(im)
        for s in range(4):
            v = season(im, s) if name != "pinheiro" or s != 2 else season(im, 1)     # pinheiro é perene: outono = verão
            if name == "pinheiro" and s == 0: v = season(im, 1)
            f = f"tree_art/tree_{t}_{s}.png"
            v.save(DATA / f)
            trees[f"{t}_{s}"] = {"file": f, "w": v.width, "h": v.height}
            n += 1
    (DATA / "tree_art.json").write_text(json.dumps(trees))
    # --- arbustos por estação
    b = load("arbusto2")
    if b is not None:
        b = trim(b)
        for s in range(4):
            put(f"bush_{s}", season(b, s)); n += 1
    # --- M18 lote 3: família de arbustos PixelLab (floral, largo, espinhoso); bush_<estação>_<1..3>, escala pela régua; o arbusto antigo segue como variante 0
    for k, fid in enumerate(("arbusto_floral", "arbusto_largo", "arbusto_espinhoso"), 1):
        pf = ART.parent / "m15" / "flora" / f"{fid}_v1.png"
        if not pf.exists(): continue
        im = ESC.fit(fid, trim(Image.open(pf).convert("RGBA")))[0]
        for s in range(4):
            put(f"bush_{s}_{k}", season(im, s)); n += 1
    # --- pedras: 3 variantes (escala e espelho)
    r = load("pedra2")
    if r is not None:
        r = trim(r)
        for i, (sc, flip) in enumerate([(0.62, False), (0.74, True), (0.88, False)]):
            im = r.resize((max(8, round(r.width * sc)), max(8, round(r.height * sc))), Image.NEAREST)
            put(f"rock_{i}", im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im); n += 1
    # --- flores: só as flores e hastes (corta a base de terra do bloco gerado), 4 cores × 2 variantes
    f = load("flores2")
    if f is not None:
        f = trim(f)
        top = f.crop((0, 0, f.width, int(f.height * 0.62)))
        a = np.array(top)
        for y in range(a.shape[0]):                        # haste termina em lâminas verdes (sem bloco)
            pass
        top = Image.fromarray(a, "RGBA")
        # M14: espécies por estação (grátis: mesma arte base, matiz absoluto por espécie + saturação/valor por estação). Os tokens definem os acentos.
        SPECIES = {  # estação -> [(matiz, sat*, val*)]: primavera = mais diversa e florida; verão = quentes; outono = ásteres/ocre; inverno = campânula-branca
            0: [(0.93, 1.00, 1.08), (0.60, 0.95, 1.05), (0.76, 0.95, 1.05), (0.14, 1.00, 1.10), (0.00, 0.90, 1.05), (0.50, 0.55, 1.15)],
            1: [(0.12, 1.00, 1.05), (0.04, 1.00, 1.00), (0.90, 0.90, 0.95), (0.58, 0.80, 0.95)],
            2: [(0.78, 0.65, 0.85), (0.10, 0.75, 0.80), (0.96, 0.55, 0.80), (0.64, 0.50, 0.85)],
            3: [(0.55, 0.12, 1.10), (0.58, 0.20, 1.05)],
        }
        def tint(im, spec):
            tgt, sm, vm = spec
            arr = np.array(im).astype(float)
            for y in range(arr.shape[0]):
                for x in range(arr.shape[1]):
                    if arr[y, x, 3] < 128: continue
                    rr, gg, bb = arr[y, x, :3] / 255
                    hh, ss, vv = colorsys.rgb_to_hsv(rr, gg, bb)
                    if ss > 0.35 and not (0.2 < hh < 0.45):     # pétalas (não-verdes): matiz da espécie
                        rr, gg, bb = colorsys.hsv_to_rgb((tgt + (hh - 0.0) * 0.0) % 1.0, min(0.95, ss * sm), min(1.0, vv * vm))
                        arr[y, x, :3] = (rr * 255, gg * 255, bb * 255)
                    elif s_ == 2 and 0.2 < hh < 0.45:           # outono: haste seca
                        rr, gg, bb = colorsys.hsv_to_rgb(0.11, ss * 0.6, vv * 0.85)
                        arr[y, x, :3] = (rr * 255, gg * 255, bb * 255)
            return Image.fromarray(arr.astype("uint8"), "RGBA")
        for s_, specs in SPECIES.items():
            for c, spec in enumerate(specs):
                base = tint(top, spec)
                put(f"flower_{s_}_{c}_0", base); put(f"flower_{s_}_{c}_1", base.transpose(Image.FLIP_LEFT_RIGHT)); n += 2
    # --- M14: espécies PixelLab por estação (arte da fase lot2/paisagem: godot/art_pixellab/paisagem/flora_*_v1). Corta a base de terra/laje que o gerador desenha,
    #     reduz à escala do mundo (régua) e entra na mesma tabela de espécies sazonais (índices depois das variantes de matiz).
    FLORA = {  # id: (fração mantida do alto, escala, estações)
        "girassol": (0.90, 0.6, [1]), "tulipa": (0.66, 0.5, [0]), "margarida": (0.62, 0.5, [0, 1]), "papoula": (0.70, 0.5, [0, 1]),
        "lavanda": (0.62, 0.5, [0, 1]), "aster": (0.72, 0.5, [2]), "abobora": (0.86, 0.5, [2]), "cogumelos": (0.80, 0.4, [2]),
        "campanula": (0.78, 0.5, [3]), "folhas": (1.0, 0.45, [2]),
    }
    nxt = {st_: len(SPECIES[st_]) for st_ in SPECIES}
    for fid, (keep, sc_, seasons) in FLORA.items():
        im = load(f"flora_{fid}_v1")
        if im is None: continue
        im = trim(im)
        im = im.crop((0, 0, im.width, max(8, int(im.height * keep))))
        im, _k = ESC.fit(fid, im)                 # alvo físico em px da régua (escala_ativos_m15.json), nunca "0,5 porque sim"
        for st_ in seasons:
            c = nxt[st_]; nxt[st_] += 1
            put(f"flower_{st_}_{c}_0", im); put(f"flower_{st_}_{c}_1", im.transpose(Image.FLIP_LEFT_RIGHT)); n += 2
    json.dump({str(k): v for k, v in nxt.items()}, open(DATA / "flora_species.json", "w"))
    # --- M15: equipamentos PixelLab (grupo equip) substituem os props procedurais: mesmo nome, mesma âncora na base, escala para caber na pegada original
    EQUIP = {"balde": ["bucket_0", "bucket_1"], "regador": ["watering_can"], "caixote": ["crate"], "barril_cisterna": ["barrel_0", "barrel_1", "barrel_2", "barrel_3"],
             "espantalho": ["scarecrow"], "carrinho_mao": ["wheelbarrow"], "rack_ferramentas": ["tool_rack"], "lampiao": ["lantern"], "tronco_caido": ["log"], "banco_rural": ["bench"]}
    EXTRA = {"lenha_pilha": ("woodpile", 30), "fardo_feno": ("haybale", 26)}
    def load_eq(n):
        p_ = ART.parent / "m15" / "equip" / f"{n}_v1.png"
        return trim(Image.open(p_).convert("RGBA")) if p_.exists() else None
    for src, names in EQUIP.items():
        im = load_eq(src)
        if im is None: continue
        for nm in names:
            old = man["sprites"].get(nm)
            r, _k = ESC.fit(src, im)               # M15: alvo da régua universal (metros x 20,6 x exagero registrado), não o tamanho do placeholder antigo
            a_ = np.array(r)
            if nm.startswith("barrel_"):             # nível da água no barril: azul -> madeira escura conforme o nível
                lv = int(nm.split("_")[1]); a2 = a_.astype(float)
                for y in range(a2.shape[0]):
                    for x in range(a2.shape[1]):
                        if a2[y, x, 3] and a2[y, x, 2] > a2[y, x, 0] + 25:
                            f = [0.0, 0.35, 0.7, 1.0][lv]
                            dark = np.array([58, 38, 24.0])
                            a2[y, x, :3] = dark * (1 - f) + a2[y, x, :3] * f
                a_ = a2.astype("uint8")
            r = Image.fromarray(a_, "RGBA")
            meta = old.get("meta") if old else None
            put(nm, r, old["anchor"] if False else None)
            if meta: man["sprites"][nm]["meta"] = meta
            n += 1
    for src, (nm, _w) in EXTRA.items():
        im = load_eq(src)
        if im is None: continue
        r, _k = ESC.fit(src, im)
        put(nm, r); n += 1
    # --- M15: cultivos por espécie e estágio + canteiros (PixelLab, grupo flora), alvo da régua; nomes cult_<espécie>_<1..3> e bed_0/1/2
    def load_fl(n):
        p_ = ART.parent / "m15" / "flora" / f"{n}_v1.png"
        return Image.open(p_).convert("RGBA") if p_.exists() else None
    for cid in ("alface", "feijao", "cenoura", "tomate"):
        for k in (1, 2, 3):
            im = load_fl(f"{cid}_{k}")
            if im is None: continue
            r, _k = ESC.fit(f"{cid}_{k}", im); put(f"cult_{cid}_{k}", r); n += 1
    for nm, bn in (("terra_arada", ["bed_0", "bed_1", "bed_2"]),):
        im = load_fl(nm)
        if im is None: continue
        r, _k = ESC.fit(nm, im)
        for b in bn:
            rb = r
            if b == "bed_1":                       # canteiro molhado: o mesmo canteiro PixelLab, escurecido e com brilho de umidade (efeito por código sobre a arte)
                a1 = np.array(r).astype(float)
                m1 = a1[..., 3] > 0
                a1[m1, :3] = a1[m1, :3] * 0.68
                hl = m1 & (np.random.default_rng(16).random(a1.shape[:2]) < 0.07)
                a1[hl, :3] = np.minimum(255, a1[hl, :3] + 55)
                rb = Image.fromarray(a1.astype("uint8"), "RGBA")
            if b == "bed_2":                       # geada/neve sobre o canteiro: salpicos brancos determinísticos
                a2 = np.array(r).copy(); rng = np.random.default_rng(15)
                m = (a2[..., 3] > 0) & (rng.random(a2.shape[:2]) < 0.45)
                a2[m, :3] = (232, 238, 240); rb = Image.fromarray(a2, "RGBA")
            put(b, rb); n += 1          # âncora padrão na base (CropBeds desenha pelo canto superior)
    # --- M15: árvores, arbustos, gramíneas e plantas de margem novos (PixelLab, grupo flora), por estação com a mesma remapagem de folhas; base de terra cortada; escala pela régua
    X = {  # id: (fração do alto mantida, estações com variante sazonal?)
        "nogueira": (0.95, True), "macieira": (0.84, True), "salgueiro": (0.72, True), "arvore_morta": (0.97, False),
        "amoreira": (1.0, True), "arbusto_baga": (1.0, True), "capim_alto": (1.0, True), "capim_ralo": (1.0, True),
        "raizes": (1.0, False), "taboa": (0.92, True), "vitoria_regia": (1.0, False), "pedra_grande": (0.9, False),
        "abrigo_pasto": (1.0, False), "poco_pedra": (1.0, False),
        "oficina_tobias": (1.0, False), "comercio_helena": (1.0, False), "casa_vizinha": (1.0, False), "estabulo": (1.0, False), "mercado_comunitario": (1.0, False),
    }
    for fid, (keep, seas) in X.items():
        im = load_fl(fid)
        if im is None:
            pb = ART.parent / "m15" / "build" / f"{fid}_v1.png"
            im = Image.open(pb).convert("RGBA") if pb.exists() else None
        if im is None: continue
        im = trim(im)
        im = trim(im.crop((0, 0, im.width, max(8, int(im.height * keep)))))
        im, _k = ESC.fit(fid, im)
        if seas:
            for st_ in range(4):
                put(f"x_{fid}_{st_}", season(im, st_)); n += 1
        else:
            put(f"x_{fid}", im); n += 1
    # --- M18: vegetação de margem 100% PixelLab (famílias variadas, base sem laranja); sazonal pelas folhas, pedras e galho fixos
    MG = {"junco_baixo": ("b", True), "taboa_dupla": ("a", True), "capim_arqueado": ("a", True), "iris_amarelo": ("b", True),
          "pedras_musgo": ("b", False), "galho_caido": ("b", False)}
    for fid, (tent, seas) in MG.items():
        pm = ART.parent / "m18" / "margem" / f"{fid}_{tent}.png"
        if not pm.exists(): continue
        im = trim(Image.open(pm).convert("RGBA"))
        if seas:
            for st_ in range(4):
                put(f"mg_{fid}_{st_}", season(im, st_)); n += 1
        else:
            put(f"mg_{fid}", im); n += 1
    # --- tufos, juncos, samambaia, toco (por estação)
    for src, base, variants in (("tufo", "tuft", 4), ("junco", "reed", 2), ("samambaia", "fern", 1)):
        im = load(src)
        if im is None: continue
        im = trim(im)
        if src == "tufo": im = im.resize((max(8, round(im.width * 0.7)), max(8, round(im.height * 0.7))), Image.NEAREST)
        for s in range(4):
            v = season(im, s)
            if src == "junco": v = season(im, s if s != 2 else 1)       # juncos: verde até o outono; inverno com neve
            if base == "tuft":
                for k in range(variants):
                    put(f"tuft_{s}_{k}", v if k % 2 == 0 else v.transpose(Image.FLIP_LEFT_RIGHT)); n += 1
            elif base == "reed":
                for k in range(variants):
                    put(f"reed_{s}_{k}", v if k == 0 else v.transpose(Image.FLIP_LEFT_RIGHT)); n += 1
            else:
                put(f"fern_{s}", v); n += 1
    gate = load("porteira")
    if gate is not None:
        g = trim(gate)
        # escala pela régua única: a porteira tem a altura da cerca (design/escala_referencia_m06.json: cerca_altura_px) + 2 px de travessa
        alvo_h = int(json.loads((ROOT / "godot/design/escala_referencia_m06.json").read_text())["referencias_medidas"]["cerca_altura_px"]) + 2
        import pixellab_post as _post
        pal = _post._palette([ART / "porteira" / "img_00.png"], 32)
        g = _post._shrink(g, alvo_h / g.height, pal)
        put("porteira", g); n += 1
    toco = load("toco")
    if toco is not None:
        put("stump", trim(toco)); n += 1
    # --- ninho e cocho PixelLab (lote anterior, mobília do galinheiro): cocho em 3 níveis de ração, ninho com ovos para o interior
    furn = ROOT / "godot/art_pixellab/furniture"
    def shrink(im, f):
        im = trim(im); r = im.resize((max(8, round(im.width * f)), max(8, round(im.height * f))), Image.BOX)
        a = np.array(r); a[..., 3] = np.where(a[..., 3] > 110, 255, 0); return Image.fromarray(a, "RGBA")
    if (furn / "trough_v1.png").exists():
        tr = shrink(Image.open(furn / "trough_v1.png").convert("RGBA"), 0.58)
        arr = np.array(tr)
        grain = (arr[..., 3] > 0) & (arr[..., 0] > 200) & (arr[..., 1] > 165)
        for lvl, keep in ((2, 1.0), (1, 0.45), (0, 0.0)):
            a2 = arr.copy()
            ys, xs = np.nonzero(grain)
            for y, x in zip(ys, xs):
                if int(hashlib.md5(f"g{x},{y}".encode()).hexdigest()[:2], 16) / 255.0 >= keep:
                    a2[y, x, :3] = (118, 82, 56)        # fundo do cocho (madeira escura) onde não há ração
            im = Image.fromarray(a2, "RGBA"); im.save(DATA / "props" / f"comedouro_{lvl}.png"); n += 1
    if (furn / "nest_v1.png").exists():
        nest = shrink(Image.open(furn / "nest_v1.png").convert("RGBA"), 0.6)
        nest.save(DATA / "world_art" / "ninho_pl.png"); n += 1
    man["note"] = man.get("note", "") + " | vegetação de PixelLab (lote 2) sobre os nomes do Decor: arbusto, pedra, flores; árvores em tree_art.json"
    man_p.write_text(json.dumps(man, indent=1))
    print("props PixelLab escritos:", n)

if __name__ == "__main__":
    build()
