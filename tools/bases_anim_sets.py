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
TOOLS = ["enxada", "machado", "foice", "regador", "pescar", "nadar", "ordenhar", "carregar", "beber", "comer"]   # clipes do lote 2 (animação v3 por texto; 1 geração por direção, oeste espelhado)
for _sex in SRC:
    for _tool in TOOLS:
        for _d in ("east", "south", "north"):
            _folder = f"{_sex}_acao_{_tool}_v2" if _tool == "nadar" else (f"{_sex}_acao_{_tool}_v1" if _tool in ("pescar", "ordenhar", "carregar", "beber", "comer") else f"{_sex}_tool_{_tool}_v1")     # ações M09 (pescar) vivem em *_acao_*
            if (ART / _folder / f"{_d}_00.png").exists():
                SRC[_sex][(_tool, _d)] = _folder
# Corpos (M18): chave = id do corpo; "sex" governa as regras de posicao (cabelo x saia), "base" = pasta da base estatica, "hair_yr_max" = limite de cabelo/barba.
BODIES = {"masc": {"sex": "masc", "base": "base_masc_a", "hair_yr_max": 0.32}, "fem": {"sex": "fem", "base": "base_fem_a", "hair_yr_max": 0.52}}
NOVOS = {"masc_robusto": {"sex": "masc", "base": "masc_robusto_a", "hair_yr_max": 0.40},
         "masc_esguio": {"sex": "masc", "base": "masc_esguio_a", "hair_yr_max": 0.36},
         "fem_robusta": {"sex": "fem", "base": "fem_robusta_a", "hair_yr_max": 0.36},
         "fem_esguia": {"sex": "fem", "base": "fem_esguia_a", "hair_yr_max": 0.52}}   # M18 lote 5: arte propria (PixelLab v3), pasta godot/art_pixellab/hero/<corpo>_<act>
_NAMES = {"walk": "andar", "run": "correr", "pickup": "colher"}
for _k, _sp in NOVOS.items():
    _src = {}
    for _act in ["walk", "run", "pickup"] + TOOLS:
        _folder = f"{_k}_{_NAMES.get(_act, _act)}"
        for _d in (("east",) if _act == "pickup" else ("east", "south", "north")):
            if (ART / _folder / f"{_d}_00.png").exists():
                _src[(_act, _d)] = _folder
    if ("walk", "east") in _src and ("run", "east") in _src:
        BODIES[_k] = _sp
        SRC[_k] = _src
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


def clean_anim(im, shadow=True):
    a = np.array(im.convert("RGBA"))
    a[a[..., 3] < 200, 3] = 0              # sombras/halos semitransparentes
    # sombra de chão assada no template: cinza dessaturado nas últimas linhas da figura (clipes de ferramenta: o aço fica)
    ys, xs = np.nonzero(a[..., 3] > 127)
    if len(ys) and shadow:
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


def _catalogo_corpo_novo(cat, key, mats):
    """Corpo novo: cores originais da arte viram entradas de paleta proprias (sem recolor por padrao) e o preset do corpo aponta para elas;
    o corpo passa a ter arte (aparece como opcao final)."""
    ids = {"pele": f"pele_{key}", "cabelo": f"cabelo_{key}", "jaqueta": f"jaq_{key}", "camisa": f"cam_{key}", "calca": f"cal_{key}", "botas": f"bot_{key}"}
    for mat, pid in ids.items():
        if mat not in mats:
            continue
        ent = next((e for e in cat["paletas"][mat] if e["id"] == pid), None)
        if ent is None:
            ent = {"id": pid, "nome": f"Original ({key})", "rgb": mats[mat]["base"]}
            cat["paletas"][mat].append(ent)
        ent["rgb"] = mats[mat]["base"]
    pr = next(x for x in cat["presets"] if x["corpo"] == key)
    for mat, pid in ids.items():
        if mat in mats:
            pr[mat] = pid
    corpo = next(c for c in cat["corpos"] if c["id"] == key)
    corpo["arte"] = key
    corpo["status"] = "arte_propria_m18_aguardando_aprovacao"
    corpo.pop("substituto", None)


def build():
    out = {"schema": 1, "alvo_altura_px": bs.TARGET_H, "bodies": {}}
    for key, srcs in SRC.items():
        sex = BODIES[key]["sex"]
        if not all((ART / s).exists() for s in set(srcs.values())):
            continue
        dest = DATA / f"hero_anim_{key}"
        if dest.exists():
            shutil.rmtree(dest)
        dest.mkdir(parents=True)
        raw = {}
        for (act, d), sub in srcs.items():
            fs = sorted((ART / sub).glob(f"{d}_*.png"))
            raw[(act, d)] = [clean_anim(Image.open(f), shadow=(act not in TOOLS and key in ("masc", "fem"))) for f in fs]   # corpos novos (v3 sem fundo) nao tem sombra de chao: o filtro de cinza apagaria blusas claras
        # espelho do leste para oeste
        tool_acts = [a for a in TOOLS if (a, "east") in raw]
        for act in ["walk", "run", "pickup"] + tool_acts:
            raw[(act, "west")] = [im.transpose(Image.FLIP_LEFT_RIGHT) for im in raw[(act, "east")]]
        hs = sorted(bs.fig_height(im) for im in raw[("walk", "east")])
        scale = round(bs.TARGET_H / hs[len(hs) // 2], 4)
        pal_files = []
        for (act, d), sub in srcs.items():
            pal_files += sorted((ART / sub).glob(f"{d}_*.png"))[:4]
        pal = post._palette(pal_files[:24] + [ART / BODIES[key]["base"] / f"{d}.png" for d in ("south", "east", "north", "west")], 48 if key in ("masc", "fem") else 112)   # peles escuras/roupas variadas pedem mais cores que os corpos antigos
        # cores novas das ferramentas (aço, cabo, água) entram na paleta sem tocar nas cores do corpo: ficam fora do mapa de materiais (não recoloridas)
        tool_files = [f for (act, d), sub in srcs.items() if act in TOOLS for f in sorted((ART / sub).glob(f"{d}_*.png"))]
        pal_t = list(pal)
        if tool_files:
            for c in post._palette(tool_files, 80):
                if min(sum((a - b) ** 2 for a, b in zip(c, q)) for q in pal) > 13 ** 2:
                    pal_t.append(c)
        # corpos novos: escala isotropica POR DIRECAO (altura util = alvo em S/L/N). O template gera cada direcao com altura/proporcao ligeiramente diferente;
        # uma escala so (do leste) deixava a vista norte 2 px mais alta que o sul. masc/fem (aprovados) mantem a escala unica.
        scales = {"east": scale, "west": scale, "south": scale, "north": scale}
        if key not in ("masc", "fem"):
            for dd in ("south", "north"):
                hd_ = sorted(bs.fig_height(im) for im in raw[("walk", dd)])
                scales[dd] = round(bs.TARGET_H / hd_[len(hd_) // 2], 4)
        small = {k: [post._shrink(im, scales[k[1]], pal_t if k[0] in TOOLS else pal) for im in v] for k, v in raw.items()}
        scale_dir = {d: scales[d] for d in ("south", "east", "north")}
        allims = [im for k, v in small.items() if k[0] not in TOOLS for im in v]
        cmap = bs.color_materials(allims, key)
        atlas, images, masks, feet_data, pairs = {"walk": {}, "run": {}, "idle": {}, "pickup": {}, **{a: {} for a in TOOLS if (a, "east") in raw}}, {}, {}, {}, []
        floors = {}
        torso = {}
        CYC_B = CYCLES.get(key, CYCLES.get(sex, {}))    # ciclo calibrado por corpo (tools/calibra_heroi.py); sem entrada: usa o do mesmo sexo
        for (act, d), ims in small.items():
            if act not in TOOLS:
                floors[d] = max([floors.get(d, 0)] + [im.getchannel("A").getbbox()[3] for im in ims])
        # contatos dos pés (perfil leste): [x, y, apoiado] por quadro, pelo mesmo critério dos animais
        import animal_sets as ans
        feet = {}
        for act in ("walk", "run"):
            ims_e = small[(act, "east")]
            tmp = DATA / f"_tmp_{key}_{act}"
            tmp.mkdir(exist_ok=True)
            files = []
            for i, im in enumerate(ims_e):
                p = tmp / f"e_{i:02}.png"; im.save(p); files.append(p)
            m = measure(files)
            delta = m["delta_px_per_frame"] if m else 1.5
            fl = min(floors["east"], ims_e[0].height - 1)   # pe na ultima linha da imagem (corpo novo): a faixa de contato nao pode sair da tela
            feet[act] = {"feet": ans.gait_feet(files, fl, delta), "delta_medido": delta, "D_medido": (m or {}).get("D_px", 0)}
            shutil.rmtree(tmp)
        # pivo = centro dos PES (15% inferiores da figura; media dos quadros, ou so o 1o quadro nas ferramentas), nao o centro do canvas:
        # cabelo/rabo de cavalo/ferramenta nao podem deslocar o corpo em relacao ao ponto de apoio (corpos novos; masc/fem inalterados)
        def _feet_cx(ims_, first_only):
            cs = []
            for im_ in (ims_[:1] if first_only else ims_):
                al = np.array(im_)[..., 3] > 127
                ys0, xs0 = np.nonzero(al)
                h0 = ys0.max() - ys0.min() + 1
                sel = ys0 >= ys0.max() - max(2, int(round(h0 * 0.15)))
                cs.append(float(xs0[sel].mean()) + 0.5)
            return float(np.mean(cs))
        for (act, d), ims in small.items():
            dk = {"south": "down", "west": "left", "east": "right", "north": "up"}[d]
            pivot_x = _feet_cx(ims, act in TOOLS) if key not in ("masc", "fem") else ims[0].width / 2.0
            floor = floors[d] if (act not in TOOLS and not (act == "pickup" and key not in ("masc", "fem"))) else ims[0].getchannel("A").getbbox()[3]   # ferramentas: pé = base do 1º quadro (figura em pé)
            seq = []
            for i, im in enumerate(ims):
                fid = f"ha_{key}_{act}_{d}_{i:02}"
                im.save(dest / f"{fid}.png")
                a = np.array(im)
                mk = np.zeros(a.shape[:2], dtype="uint8")
                for y in range(a.shape[0]):
                    for x in range(a.shape[1]):
                        if a[y, x, 3] > 127:
                            mk[y, x] = cmap.get(tuple(int(v) for v in a[y, x, :3]), 0)
                ys_, xs_ = np.nonzero(a[..., 3] > 127)
                if act in TOOLS:
                    ys_, xs_ = np.nonzero(mk > 0)        # extensão só do corpo (a ferramenta não conta nas regras por posição)
                    if len(ys_) == 0:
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
                            elif mk[y, x] == 2 and yr > BODIES[key]["hair_yr_max"]:
                                mk[y, x] = 5          # marrom da calça/saia votado como cabelo: cabelo só existe na região da cabeça (e trança)
                            elif yr < 0.22 and mk[y, x] == 5:
                                mk[y, x] = 2
                if act in TOOLS:
                    # calça/botas só existem na faixa horizontal das pernas (linhas baixas da figura): cabo/lâmina esticados para o lado não são calça
                    low = [x for y in range(a.shape[0]) for x in range(a.shape[1]) if mk[y, x] in (5, 6) and (y - top_) / max(bot_ - top_, 1) > 0.80]
                    if low:
                        lo_x, hi_x = min(low) - 3, max(low) + 3
                        for y in range(a.shape[0]):
                            for x in range(a.shape[1]):
                                if mk[y, x] in (5, 6) and not (lo_x <= x <= hi_x):
                                    mk[y, x] = 0
                if act in TOOLS:
                    # regador: a lata tem o azul da jaqueta; jaqueta fora da faixa do tronco (quadro 0 da mesma direção) é a lata, não roupa
                    if i == 0:
                        xs3 = [x for y in range(a.shape[0]) for x in range(a.shape[1]) if mk[y, x] == 3]
                        torso[(act, d)] = (min(xs3), max(xs3)) if xs3 else None
                    elif act == "regador" and torso.get((act, d)):
                        tx0, tx1 = torso[(act, d)]
                        for y in range(a.shape[0]):
                            for x in range(a.shape[1]):
                                if mk[y, x] == 3 and not (tx0 - 5 <= x <= tx1 + 5):
                                    mk[y, x] = 0
                    gr = (a[..., 1].astype(int) > a[..., 0].astype(int) + 15) & (a[..., 1].astype(int) > a[..., 2].astype(int) + 10)
                    mk[gr] = 0                           # capim/folhas cortados não são roupa
                    # cabo fino da ferramenta com a cor da calça: abertura morfológica 3x3 mantém só massas (pernas), o cabo vira "sem material"
                    for mid in (2, 5, 6):
                        m_ = (mk == mid)
                        er = m_.copy()
                        for dy in (-1, 0, 1):
                            for dx in (-1, 0, 1):
                                er &= np.roll(np.roll(m_, dy, 0), dx, 1)
                        op = er.copy()
                        for dy in (-1, 0, 1):
                            for dx in (-1, 0, 1):
                                op |= np.roll(np.roll(er, dy, 0), dx, 1) & m_
                        mk[m_ & ~op] = 0
                mk = am._despeckle(mk, a[..., 3] > 127, passes=2)
                Image.fromarray((mk * 40).astype("uint8"), "L").save(dest / f"mask_{fid}.png")
                images[fid] = f"hero_anim_{key}/{fid}.png"
                masks[fid] = f"hero_anim_{key}/mask_{fid}.png"
                pairs.append((im, mk))
                bb = im.getchannel("A").getbbox()
                seq.append({"id": fid, "w": im.width, "h": im.height, "ax": (bb[0] + bb[2]) / 2.0 if act == "pickup" else round(pivot_x, 2), "ay": float(floor), "mirror": False, "s": 1.0, "cyc": float(CYC_B.get(act, {}).get("D", 24.0 if act == "walk" else 44.0)) if act in ("walk", "run") else 0.0, **({"cum": CYC_B[act]["cum"]} if act in ("walk", "run") and CYC_B.get(act, {}).get("cum") else {})})
            atlas[act][dk] = seq
        # idle = primeiro quadro da caminhada em cada direção
        for dk in ("down", "left", "right", "up"):
            atlas["idle"][dk] = [atlas["walk"][dk][0]]
        # pickup só tem leste/oeste: sul/norte usam o leste (ação curta, estática)
        for dk in ("down", "up"):
            atlas["pickup"][dk] = atlas["pickup"]["right"]
        mats = am.materials_summary(pairs)
        cp = ROOT / "godot/design/appearance_catalog.json"
        cat = json.loads(cp.read_text())
        if key not in ("masc", "fem"):
            _catalogo_corpo_novo(cat, key, mats)
        elif sex == "masc":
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
        reg = json.loads((ROOT / "godot/design/acoes_protagonista_m06.json").read_text())["acoes"]
        pend = sorted({str(a["clip_novo"]) for a in reg.values() if a.get("status_arte") == "disponivel" and a.get("clip_novo") and a["clip_novo"] not in atlas}) if key not in ("masc", "fem") else []   # clipes de acao ainda nao gerados neste corpo (o jogo tolera: a acao funciona sem animacao e o Diario conta)
        out["bodies"][key] = {"sex": sex, "scale": scale, "scale_dir": scale_dir, "atlas": atlas, "images": images, "masks": masks, "materials": mats, "feet": feet, "floor": floors, "pendentes": pend}
        print(f"hero_anim {key}: escala {scale}", {a: {d: len(s) for d, s in v.items()} for a, v in atlas.items()})
    (DATA / "hero_anim.json").write_text(json.dumps(out))


if __name__ == "__main__":
    build()
