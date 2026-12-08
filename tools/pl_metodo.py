"""METODO DE GERACAO PIXELLAB (MM06, 09/12/2026) | fonte unica de estilo + validacao ANTES de pagar + verificacao DEPOIS de gerar.

Causa raiz da inconsistencia (Jarbas + estudo do OpenAPI oficial, tools/pixellab_schema.json):
  1. gen_char.py pedia "clean selective outline" no TEXTO, mas mandava outline="single color black outline" no PARAMETRO (alem de ser o default da API):
     o parametro vence o texto -> contorno preto fechado, estranho a familia Stardew (protagonista: contorno escuro-tingido, 0% de pixels de borda pretos).
  2. Personagem do zero em canvas 48: a figura PREENCHE o canvas (Teo 46 px vs protagonista 28 px). Modo referencia usa o tamanho do quadro enviado.
  3. 'outline'/'detail' sao IGNORADOS quando ha reference_image (modo referencia); so valem no modo do zero.
  4. Sem paleta forcada: cada geracao inventa cores; sem verificacao de saida: a escala/contorno errados so eram vistos a olho.

Regras deste modulo (todas automatizadas):
  - validar(endpoint, corpo): jsonschema do OpenAPI oficial + regras de familia (contorno seletivo, canvas 32 p/ personagem, paleta, sem isometria, sem imagem
    da pasta de referencias Stardew, referencia do tamanho do canvas). Retorna lista de erros; qualquer erro BLOQUEIA a chamada paga (pl.paid chama isto).
  - paleta_familia(): paleta compartilhada extraida dos ativos APROVADOS (nunca de Stardew).
  - verificar_saida(): mede a imagem gerada (altura util de pixels opacos, contorno preto, cores, perimetro) contra o perfil da protagonista; reprova ANTES de integrar.
Uso: python tools/pl_metodo.py perfil | validar-plano | selftest"""
import base64, collections, hashlib, json, sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = json.loads((ROOT / "tools/pixellab_schema.json").read_text())

# ---------------------------------------------------------------- estilo unico (um so lugar; texto e parametros NUNCA divergem)
OUTLINE = "selective outline"          # enum EXATO da API (Outline); contorno escuro-tingido, sem preto puro fechado
SHADING = "basic shading"
DETAIL = "medium detail"
ESTILO = {
    "personagem": "cozy farm-sim pixel art character in the style of classic top-down 3/4 farming RPG, front 3/4 view, orthogonal projection, "
                  "selective dark-tinted outline (never pure black), soft muted warm palette, top-left light, simple readable shapes, large head, small body, ",
    "construcao": "cozy farm-sim pixel art building, front 3/4 orthogonal view (roof and front wall visible), selective dark-tinted outline, "
                  "soft muted warm palette, top-left light, crisp pixels, ",
    "objeto": "cozy farm-sim pixel art object, front 3/4 orthogonal view, selective dark-tinted outline, soft muted warm palette, top-left light, crisp pixels, ",
}
CANVAS_PERSONAGEM = 32       # a protagonista aprovada e 32x32 (corpo 28 px de altura util)
PRETO_PURO = 24              # canal max < 24 = "preto" (protagonista: borda minima (50,47,52))
APROVADOS_PALETA = ["godot/art/characters/fazendeira_b/Idle_rotations_south.png"]   # fonte da paleta compartilhada da familia de personagens
PASTAS_PROIBIDAS = ("referencias", "qa_local_stardew", "stardew")                    # nunca enviar pixels de Stardew ao gerador (sem copia)


def _defs():
    return SCHEMA["defs"]


def _schema(endpoint):
    return {"defs": _defs(), **SCHEMA["endpoints"][endpoint]}


def b64(path):
    return {"type": "base64", "base64": base64.b64encode(Path(path).read_bytes()).decode(), "format": "png"}


# ---------------------------------------------------------------- paleta compartilhada
def paleta_familia(caminhos=None, max_cores=48):
    """Cores (hex) mais usadas dos ativos aprovados da familia. Deterministico (ordem por frequencia, depois valor)."""
    cont = collections.Counter()
    for c in caminhos or APROVADOS_PALETA:
        a = np.array(Image.open(ROOT / c).convert("RGBA"))
        for px in a[a[..., 3] > 25][:, :3]:
            cont[tuple(int(v) for v in px)] += 1
    top = sorted(cont.items(), key=lambda kv: (-kv[1], kv[0]))[:max_cores]
    return ["#%02x%02x%02x" % c for c, _ in top]


def target_palette(caminhos=None, max_cores=48):
    return {"colors": paleta_familia(caminhos, max_cores), "name": "ilha-viva-familia", "max_colors": max_cores}


def paleta_png(caminhos, destino, max_cores=64):
    """Imagem-amostra das cores da familia (uma cor por pixel, 1 linha) para color_image (paleta forcada). So ativos APROVADOS nossos."""
    cont = collections.Counter()
    for c in caminhos:
        a = np.array(Image.open(ROOT / c).convert("RGBA"))
        for px in a[a[..., 3] > 25][:, :3]:
            cont[tuple(int(v) for v in px)] += 1
    cores = [c for c, _ in sorted(cont.items(), key=lambda kv: (-kv[1], kv[0]))[:max_cores]]
    im = Image.new("RGBA", (len(cores), 1))
    im.putdata([c + (255,) for c in cores])
    (ROOT / destino).parent.mkdir(parents=True, exist_ok=True)
    im.save(ROOT / destino)
    return destino


# ---------------------------------------------------------------- validacao pre-pagamento
def _imagens_do_corpo(o, acc, pre=""):
    if isinstance(o, dict):
        if o.get("type") == "base64" and "base64" in o:
            acc.append((pre, o))
        for k, v in o.items():
            _imagens_do_corpo(v, acc, pre + "/" + k)
    elif isinstance(o, list):
        for i, v in enumerate(o):
            _imagens_do_corpo(v, acc, f"{pre}[{i}]")
    return acc


def _png_wh(d):
    import io
    return Image.open(io.BytesIO(base64.b64decode(d["base64"]))).size


ALIAS = {"/characters/animations": "/animate-character"}      # mesmo corpo de requisicao


def validar(endpoint, corpo, familia="personagem", origens=None):
    """Lista de erros (vazia = pode pagar). 'origens' = {caminho_json_da_imagem: arquivo} para barrar pixels de Stardew."""
    import jsonschema
    endpoint = ALIAS.get(endpoint, endpoint)
    erros = []
    if endpoint not in SCHEMA["endpoints"]:
        return [f"endpoint {endpoint} fora do schema sincronizado (rode tools/pl_schema_sync.py)"]
    v = jsonschema.Draft202012Validator(_schema(endpoint))
    for e in sorted(v.iter_errors(corpo), key=lambda e: list(map(str, e.path))):
        erros.append("schema: " + "/".join(map(str, e.path)) + ": " + e.message[:160])
    desc = (corpo.get("description") or "") + " " + (corpo.get("edit_description") or "") + " " + (corpo.get("action_description") or "")
    out = corpo.get("outline")
    # 1) texto e parametro nao podem divergir (a causa raiz do Jarbas)
    if "selective" in desc.lower() and out is not None and out != OUTLINE:
        erros.append(f"outline '{out}' contradiz o texto 'selective outline' (parametro vence o texto)")
    if out is not None and out != OUTLINE and endpoint not in ("/create-character-state",):
        erros.append(f"outline deve ser '{OUTLINE}' (enum exato) em todo pedido; recebido '{out}'")
    if endpoint == "/create-character-v3" and corpo.get("reference_image") is None and out is None:
        erros.append("modo do zero sem outline explicito: o default da API e 'single color black outline' (proibido)")
    # 2) perspectiva
    if corpo.get("isometric") is True:
        erros.append("isometric=true proibido (familia 3/4 ortogonal)")
    if "isometric" in desc.lower() or "isometrico" in desc.lower():
        erros.append("descricao cita 'isometric' (negar no texto induz o modelo): use 'orthogonal front 3/4 view' e isometric=false")
    # 3) escala de personagem
    if familia == "personagem":
        if endpoint == "/create-character-v3":
            sz = corpo.get("image_size") or {}
            ref = corpo.get("reference_image")
            if ref is not None:
                w, h = _png_wh(ref)
                if (w, h) != (CANVAS_PERSONAGEM, CANVAS_PERSONAGEM):
                    erros.append(f"referencia {w}x{h}: personagem tem de ser {CANVAS_PERSONAGEM}x{CANVAS_PERSONAGEM} (mesma escala da protagonista)")
            elif sz.get("width") != CANVAS_PERSONAGEM or sz.get("height") != CANVAS_PERSONAGEM:
                erros.append(f"do zero com image_size {sz}: a figura preenche o canvas (Teo 46 px vs 28); so {CANVAS_PERSONAGEM}x{CANVAS_PERSONAGEM}")
        if endpoint == "/create-character-state" and corpo.get("override_frame_size"):
            erros.append("override_frame_size muda a escala do quadro: proibido para personagem")
        if endpoint in ("/animate-character", "/animate-with-text-v3") and corpo.get("mode") not in (None, "template", "skeleton-v3"):
            if not corpo.get("target_palette"):
                erros.append("animacao por texto sem target_palette: cores variam entre quadros e direcoes")
    # 4) paleta compartilhada
    if endpoint in ("/create-character-state", "/animate-character", "/create-image-bitforge", "/create-image-pixflux"):
        tp = corpo.get("target_palette")
        if not tp and not corpo.get("color_image") and not corpo.get("use_color_palette_from_reference"):
            erros.append("sem paleta forcada (target_palette/color_image/use_color_palette_from_reference)")
        if tp and not tp.get("colors"):
            erros.append("target_palette sem 'colors': max_colors sozinho escolhe cores diferentes por direcao")
    # 5) sem pixels de Stardew no gerador
    for caminho, arq in (origens or {}).items():
        if any(p in str(arq).lower() for p in PASTAS_PROIBIDAS):
            erros.append(f"imagem {caminho} vem de pasta de referencia Stardew ({arq}): copia proibida")
    return erros


# ---------------------------------------------------------------- verificacao pos-geracao
def perfil(img):
    """Medidas de um quadro (PIL RGBA): altura util, largura, pixels de borda 'pretos', luminancia mediana da borda, cores unicas, base (pe)."""
    a = np.array(img.convert("RGBA"))
    op = a[..., 3] > 25
    if not op.any():
        return None
    ys, xs = np.where(op)
    H, W = op.shape
    pad = np.pad(op, 1)
    viz = np.zeros_like(op)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        viz |= ~pad[1 + dy:1 + dy + H, 1 + dx:1 + dx + W]
    borda = op & viz
    rgb = a[..., :3].astype(int)
    bc = rgb[borda]
    lum = (0.299 * bc[:, 0] + 0.587 * bc[:, 1] + 0.114 * bc[:, 2]) if len(bc) else np.array([0.0])
    preto = float(((bc.max(axis=1) < PRETO_PURO).mean())) if len(bc) else 0.0
    return {"altura": int(ys.max() - ys.min() + 1), "largura": int(xs.max() - xs.min() + 1), "pe_y": int(ys.max()), "borda_preta": round(preto, 3),
            "borda_lum": round(float(np.median(lum)), 1), "cores": len({tuple(c) for c in rgb[op]})}


LIMITES = {"borda_preta_max": 0.35, "altura_protagonista": (26, 30), "cores_max": 64}


def verificar_saida(img, familia="personagem", palette_hex=None, ref_altura=None):
    """Reprova ANTES de integrar: contorno preto fechado, escala fora da banda, cores demais, pixels fora da paleta forcada. Retorna lista de falhas."""
    p = perfil(img)
    if p is None:
        return ["imagem vazia"]
    f = []
    if p["borda_preta"] > LIMITES["borda_preta_max"]:
        f.append(f"contorno preto fechado: {p['borda_preta']:.0%} da borda e preto (limite {LIMITES['borda_preta_max']:.0%}); a familia usa contorno escuro-tingido")
    if familia == "personagem":
        lo, hi = LIMITES["altura_protagonista"]
        if ref_altura is not None:
            lo, hi = ref_altura - 3, ref_altura + 3
        if not lo <= p["altura"] <= hi:
            f.append(f"altura util {p['altura']} px fora da banda {lo}-{hi} da protagonista (escala errada)")
    if p["cores"] > LIMITES["cores_max"]:
        f.append(f"{p['cores']} cores unicas (> {LIMITES['cores_max']}): ruido; use paleta forcada")
    if palette_hex:
        pal = {tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) for h in palette_hex}
        a = np.array(img.convert("RGBA"))
        fora = {tuple(int(v) for v in c) for c in a[a[..., 3] > 25][:, :3]} - pal
        if fora:
            f.append(f"{len(fora)} cores fora da paleta forcada da familia")
    return f


def verificar_pasta(pasta, familia="personagem", palette_hex=None, ref_altura=None):
    res = {}
    for p in sorted(Path(pasta).rglob("*.png")):
        res[str(p.relative_to(ROOT) if ROOT in p.parents else p)] = verificar_saida(Image.open(p), familia, palette_hex, ref_altura)
    return res


# ---------------------------------------------------------------- CLI
def _cli_perfil():
    for rot, c in [("protagonista S", "godot/art/characters/fazendeira_b/Idle_rotations_south.png"), ("teo S (atual)", "godot/art/characters/teo/Idle_rotations_south.png"),
                   ("galinheiro_c3", "godot/art/sprites/galinheiro_c3.png"), ("galinha_b", "godot/art/animals/galinha_b/Idle_rotations_south.png")]:
        p = ROOT / c
        if p.exists():
            print(f"{rot:16s}", perfil(Image.open(p)), verificar_saida(Image.open(p), "personagem" if "galin" not in rot else "objeto"))


def _selftest():
    ok = 0
    sc = ROOT / "godot/art/characters/fazendeira_b/Idle_rotations_south.png"
    assert verificar_saida(Image.open(sc)) == [], verificar_saida(Image.open(sc))
    ok += 1
    # corpo antigo do gen_char DEVE ser barrado (a causa raiz)
    antigo = {"description": "cozy farm-sim pixel art character, clean selective outline, old farmer", "image_size": {"width": 48, "height": 48}, "view": "low top-down",
              "template_id": "mannequin", "outline": "single color black outline", "detail": "medium detail", "seed": 7}
    e = validar("/create-character-v3", antigo)
    assert any("contradiz" in x for x in e) and any("48" in x or "preenche" in x for x in e), e
    ok += 1
    bom = {"description": ESTILO["personagem"] + "old farmer", "image_size": {"width": 32, "height": 32}, "view": "low top-down", "template_id": "mannequin",
           "outline": OUTLINE, "detail": DETAIL, "seed": 7}
    assert validar("/create-character-v3", bom) == [], validar("/create-character-v3", bom)
    ok += 1
    iso = dict(bom, description=ESTILO["personagem"] + "isometric farmer")
    assert any("isometr" in x for x in validar("/create-character-v3", iso))
    ok += 1
    assert any("Stardew" in x for x in validar("/create-character-v3", bom, origens={"/reference_image": "referencias/stardew_valley/x.png"}))
    ok += 1
    teo = ROOT / "godot/art/characters/teo/Idle_rotations_south.png"
    if teo.exists():
        assert verificar_saida(Image.open(teo)) != [], "Teo atual tem contorno preto: o verificador tem de reprovar"
        ok += 1
    print(f"selftest ok ({ok} verificacoes)")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "selftest"
    {"perfil": _cli_perfil, "selftest": _selftest}.get(cmd, lambda: print(__doc__))()
