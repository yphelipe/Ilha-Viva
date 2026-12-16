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
  - tools/ativos_referencia.json: nega por padrao; so ativos APROVADOS servem de referencia/paleta, REPROVADOS (galinheiro, Teo, art_rejeitados...) sao barrados em
    validar() e em paleta_familia()/paleta_png(). Toda imagem do corpo precisa de origem declarada e conferida por hash.
  - calibracao(): faixas de altura/pe/canvas por acao tiradas dos quadros APROVADOS da protagonista (a altura util NUNCA e ignorada, nem na caminhada).
  - CUSTOS: estimativas com fonte (ledger observado / documentacao / nao verificado).
Uso: python tools/pl_metodo.py perfil | plano | custos | selftest"""
import base64, collections, hashlib, json, sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = json.loads((ROOT / "tools/pixellab_schema.json").read_text())

# ---------------------------------------------------------------- estilo unico (um so lugar; texto e parametros NUNCA divergem)
OUTLINE_CONSTRUCAO = "single color black outline"   # so familia construcao (paleta forcada remapeia o preto para o escuro da paleta); casa_d = contorno escuro unico
OUTLINE = "selective outline"          # enum EXATO da API (Outline); contorno escuro-tingido, sem preto puro fechado
SHADING = "basic shading"
DETAIL = "medium detail"
ESTILO = {
    "personagem": "cozy farm-sim pixel art character in the style of classic top-down 3/4 farming RPG, front 3/4 view, orthogonal projection, "
                  "selective dark-tinted outline (never pure black), soft muted warm palette, top-left light, simple readable shapes, large head, small body, ",
    "construcao": "cozy farm-sim pixel art building, front 3/4 orthogonal view (roof and front wall visible), strong dark outline, "
                  "soft muted warm palette, top-left light, crisp pixels, ",
    "retrato": "cozy farm-sim pixel art character portrait, bust chest-up, front view facing viewer, selective dark-tinted outline (never pure black), soft muted warm palette, "
               "top-left light, gentle expressive eyes, crisp pixels, ",
    "icone": "cozy farm-sim pixel art inventory item icon, one single object centered, tilted slightly toward the viewer, bold dark-tinted outline (never pure black), "
             "soft muted warm palette, top-left light, clean readable silhouette, crisp pixels, ",
    "objeto": "cozy farm-sim pixel art object, front 3/4 orthogonal view, selective dark-tinted outline, soft muted warm palette, top-left light, crisp pixels, ",
}
CANVAS_PERSONAGEM = 32       # a protagonista aprovada e 32x32 (corpo 28 px de altura util)
PRETO_PURO = 24              # canal max < 24 = "preto" (protagonista: borda minima (50,47,52))
APROVADOS_PALETA = ["godot/art/characters/fazendeira_b/Idle_rotations_south.png"]   # fonte da paleta compartilhada da familia de personagens
PASTAS_PROIBIDAS = ("referencias", "qa_local_stardew", "stardew")                    # nunca enviar pixels de Stardew ao gerador (sem copia)

# A função é declarada por mobiliario_vila. Manter também os IDs legados,
# sem inferir por palavras soltas no prompt (ex.: "gato no banco").
MOBILIARIO_VILA = ("poco", "mesa_feira", "barraca", "banco", "placa", "caixote",
                   "barril", "varal", "rack_peixe", "cerca_quebrada",
                   "bancada", "mesa_ripas", "banca", "balanca_praca", "bebedouro", "cocho",
                   "cavalete", "prensa", "ninho_parede", "dossel_feira", "lanternim_aves")
FRENTE_VILA = ("Straight-on south-facing orthogonal elevation, no horizontal rotation, "
               "horizontal front edges, vertical supports, shallow visible top above the front face, "
               "isolated silhouette ending at the contact points, transparent surroundings, ")
NEGATIVO_VILA = ("corner view, diagonal projection, diamond tile, ground patch, floor, "
                 "grass, attached platform, plinth, tray, cast shadow, drop shadow")


def frente_vila(familia, rid, mobiliario_vila=False):
    if familia == "construcao":
        return True
    nome = rid.lower().replace("-", "_").removeprefix("vila_")
    return familia == "objeto" and (mobiliario_vila or any(
        nome == tipo or nome.startswith(tipo + "_") for tipo in MOBILIARIO_VILA))


def validar_tela_pixflux(tam):
    # O schema limita os lados. O servidor também exige área (MM08)
    # e dimensões pares (422 de H2_expositor_laranja_mm49, sem débito).
    if (not isinstance(tam, dict)
            or any(type(tam.get(k)) is not int or not 16 <= tam[k] <= 400
                   or tam[k] % 2 for k in ("width", "height"))
            or tam["width"] * tam["height"] < 1024):
        return ["image_size PixFlux exige lados pares de 16 a 400 e área de pelo menos 1024 px"]
    return []


def validar_frente_vila(endpoint, corpo):
    """Também usada antes de montar a paleta. Nunca depender dos defaults do PixFlux."""
    erros = []
    pixflux = endpoint == "/create-image-pixflux"
    regras = {"view": "side", "direction": "south", "no_background": True}
    if pixflux:
        regras["isometric"] = False
        if "oblique_projection" in corpo:
            erros.append("oblique_projection so vale para Bitforge")
        erros += validar_tela_pixflux(corpo.get("image_size"))
    else:
        regras["oblique_projection"] = True
    for campo, valor in regras.items():
        if (pixflux or campo in corpo) and (type(corpo.get(campo)) is not type(valor) or corpo[campo] != valor):
            erros.append(f"projecao da vila exige {campo}={valor}")
    return erros


# ---------------------------------------------------------------- ativos de referencia (aprovados x reprovados)
def _ativos():
    return json.loads((ROOT / "tools/ativos_referencia.json").read_text())


def _rel(caminho):
    p = Path(caminho)
    p = (p if p.is_absolute() else ROOT / p).resolve()
    try:
        return p.relative_to(ROOT.resolve()).as_posix()
    except ValueError:
        return p.as_posix()


def referencia_status(caminho):
    """(ok, motivo). Nega por padrao: so passa o que esta em 'aprovados' e nao esta em 'reprovados'; nada de pasta Stardew."""
    rel, a = _rel(caminho), _ativos()
    bruto = str(caminho).lower().replace("\\", "/")
    for pref, motivo in a["reprovados"].items():
        if rel.startswith(pref):
            return False, f"ativo REPROVADO ({rel}): {motivo}"
    if any(x in rel.lower() or x in bruto for x in PASTAS_PROIBIDAS):
        return False, f"{caminho} vem de pasta de referencia Stardew: copia proibida"
    if any(rel.startswith(x) for x in a["aprovados"]):
        return True, ""
    return False, f"{rel} nao consta como aprovado em tools/ativos_referencia.json (negado por padrao)"


_CACHE_CORES = {}


def cores_aprovadas():
    """Conjunto (hex minusculo) de TODAS as cores dos PNGs sob os prefixos aprovados (protagonista parada + animacoes aprovadas, com ferramentas)."""
    chave = str(ROOT)
    if chave not in _CACHE_CORES:
        cores = set()
        for pref in _ativos()["aprovados"]:
            for arq in (ROOT / pref).rglob("*.png"):
                if referencia_status(arq)[0]:
                    a = np.array(Image.open(arq).convert("RGBA"))
                    cores |= {"#%02x%02x%02x" % tuple(int(v) for v in c) for c in a[a[..., 3] > 25][:, :3]}
        _CACHE_CORES[chave] = cores
    return _CACHE_CORES[chave]


def paleta_autoral_permitida(caminho):
    """Paleta autoral liberada SO como fonte de cores (color_image): status experimental_autorizada ou validada_yan. NAO torna aprovado nenhum resultado e nao serve de style/init."""
    rel = _rel(caminho)
    for nome, d in _ativos().get("paletas_autorais", {}).items():
        if d.get("arquivo") == rel and d.get("status") in ("experimental_autorizada", "validada_yan"):
            return True
    return False


def exigir_fonte_paleta(caminho, contexto=None):
    ok, motivo = origem_status("/color_image", caminho, contexto)
    if not ok:
        raise ValueError(motivo)
    return caminho


def paleta_fontes(familia):
    """Ativos aprovados que definem a paleta da familia ('personagem', 'construcao', 'objeto'). Lista vazia = familia SEM referencia aprovada: nao se paga geracao."""
    return list(_ativos().get("paletas", {}).get(familia, []))


def exigir_aprovado(caminho):
    ok, motivo = referencia_status(caminho)
    if not ok:
        raise ValueError(motivo)
    return caminho


def _defs():
    return SCHEMA["defs"]


def _schema(endpoint):
    return {"defs": _defs(), **SCHEMA["endpoints"][endpoint]}


def b64(path):
    p = Path(path)
    p = p if p.is_absolute() else ROOT / p
    return {"type": "base64", "base64": base64.b64encode(p.read_bytes()).decode(), "format": "png"}


# ---------------------------------------------------------------- paleta compartilhada
def paleta_familia(caminhos=None, max_cores=48, contexto=None):
    """Cores (hex) mais usadas dos ativos aprovados da familia. Deterministico (ordem por frequencia, depois valor)."""
    cont = collections.Counter()
    for c in caminhos or APROVADOS_PALETA:
        exigir_fonte_paleta(c, contexto)
        a = np.array(Image.open(ROOT / c).convert("RGBA"))
        for px in a[a[..., 3] > 25][:, :3]:
            cont[tuple(int(v) for v in px)] += 1
    top = sorted(cont.items(), key=lambda kv: (-kv[1], kv[0]))[:max_cores]
    return ["#%02x%02x%02x" % c for c, _ in top]


def target_palette(caminhos=None, max_cores=48):
    return {"colors": paleta_familia(caminhos, max_cores), "name": "ilha-viva-familia", "max_colors": max_cores}


def paleta_png(caminhos, destino, max_cores=64, contexto=None):
    """Imagem-amostra das cores da familia (uma cor por pixel, 1 linha) para color_image (paleta forcada). So ativos APROVADOS nossos."""
    cont = collections.Counter()
    for c in caminhos:
        exigir_fonte_paleta(c, contexto)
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


# MM17: restricoes observadas em 422 reais, nao expressas no JSON Schema.
# /color_image e paleta (faixa 1xN), nao deve ter tamanho do canvas.
# Nunca redimensionar uma referencia para contornar este teste.
CAMPOS_CANVAS_IGUAL = {
    "/create-image-bitforge": ("style_image",),
    "/create-image-pixflux": ("init_image",),
}


def validar_dimensoes_referencia(endpoint, corpo):
    erros = []
    sz = corpo.get("image_size")
    if not isinstance(sz, dict) or any(type(sz.get(k)) is not int or sz[k] <= 0 for k in ("width", "height")):
        return erros  # JSON Schema diagnostica image_size malformado
    esperado = (sz["width"], sz["height"])
    for campo in CAMPOS_CANVAS_IGUAL.get(endpoint, ()):
        ref = corpo.get(campo)
        if ref is None:
            continue
        if not isinstance(ref, dict) or ref.get("type") != "base64":
            continue  # contrato atual de imagem e proveniencia continua valendo
        try:
            real = _png_wh(ref)
        except Exception:
            erros.append(f"{campo}: imagem invalida, nao foi possivel medir o canvas")
            continue
        if real != esperado:
            erros.append(f"{campo}: canvas incompativel ({real[0]}x{real[1]}; esperado {esperado[0]}x{esperado[1]}), 422 conhecido. Nao redimensionar a referencia.")
    return erros


ALIAS = {"/characters/animations": "/animate-character"}      # mesmo corpo de requisicao


def validar(endpoint, corpo, familia="personagem", origens=None, contexto=None):
    """Lista de erros (vazia = pode pagar). 'origens' = {caminho_json_da_imagem: arquivo} para barrar pixels de Stardew."""
    import jsonschema
    endpoint = ALIAS.get(endpoint, endpoint)
    # Familia/endpoint do contexto nao podem divergir da chamada efetiva.
    contexto = dict(contexto or {}, familia=familia, endpoint=endpoint)
    erros = []
    if endpoint not in SCHEMA["endpoints"]:
        return [f"endpoint {endpoint} fora do schema sincronizado (rode tools/pl_schema_sync.py)"]
    v = jsonschema.Draft202012Validator(_schema(endpoint))
    for e in sorted(v.iter_errors(corpo), key=lambda e: list(map(str, e.path))):
        erros.append("schema: " + "/".join(map(str, e.path)) + ": " + e.message[:160])
    erros += validar_dimensoes_referencia(endpoint, corpo)
    desc = (corpo.get("description") or "") + " " + (corpo.get("edit_description") or "") + " " + (corpo.get("action_description") or "")
    out = corpo.get("outline")
    # 1) texto e parametro nao podem divergir (a causa raiz do Jarbas)
    if "selective" in desc.lower() and out is not None and out != OUTLINE:
        erros.append(f"outline '{out}' contradiz o texto 'selective outline' (parametro vence o texto)")
    permitido = {OUTLINE} | ({OUTLINE_CONSTRUCAO} if familia == "construcao" else set()) | ({"lineless"} if endpoint == "/create-tileset" else set())   # MM10: terreno continuo (tileset) nao leva contorno; os 5 tilesets aprovados do lote A sao lineless   # MM08-B: a casa_d (melhor referencia interna) tem contorno escuro unico denso
    if out is not None and out not in permitido and endpoint not in ("/create-character-state",):
        erros.append(f"outline deve ser '{OUTLINE}' (enum exato) em todo pedido (construcao tambem aceita '{OUTLINE_CONSTRUCAO}'); recebido '{out}'")
    if endpoint == "/create-character-v3" and corpo.get("reference_image") is None and out is None:
        erros.append("modo do zero sem outline explicito: o default da API e 'single color black outline' (proibido)")
    # 2) perspectiva
    if corpo.get("isometric") is True:
        erros.append("isometric=true proibido (familia 3/4 ortogonal)")
    if "isometric" in desc.lower() or "isometrico" in desc.lower():
        erros.append("descricao cita 'isometric' (negar no texto induz o modelo): use 'orthogonal front 3/4 view' e isometric=false")
    rid = contexto.get("id", "").removeprefix(str(contexto.get("lote", "")) + "_")
    # pl.paid reconstrói o contexto a partir do ledger. A assinatura exata do
    # fluxo mantém a verificação também ali, sem enviar flags privadas à API.
    frontal = contexto.get("mobiliario_vila", False) or FRENTE_VILA in desc
    if endpoint.startswith("/create-image-") and frente_vila(familia, rid, frontal):
        erros += validar_frente_vila(endpoint, corpo)
    elif endpoint == "/create-image-pixflux":
        erros += validar_tela_pixflux(corpo.get("image_size"))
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
        if endpoint == "/create-character-state" and (tp or {}).get("colors") and corpo.get("use_color_palette_from_reference"):
            erros.append("target_palette.colors + use_color_palette_from_reference: a API recusa (422); use so a paleta forcada")
    # 5) toda imagem do corpo tem origem declarada, CONFERIDA POR HASH, e so de ativo aprovado (nada de Stardew, nada de arte reprovada)
    origens = origens or {}
    no_corpo = set()
    for ptr, obj in _imagens_do_corpo(corpo, []):
        no_corpo.add(ptr)
        org = origens.get(ptr)
        if org is None:
            erros.append(f"imagem {ptr} sem origem declarada: nao e possivel provar que vem de ativo aprovado")
            continue
        erros += _checar_origem(ptr, obj, org, contexto)
    for ptr, org in origens.items():          # origem declarada de imagem que nao esta no corpo: tambem barrada se for Stardew/reprovada
        if familia == "animal" and ptr == "/target_palette":
            continue                          # MM14: a paleta do animal sai das rotacoes do PROPRIO animal; validada na regra 6 (nada de arte humana/terceiros)
        if ptr not in no_corpo:
            for arq in ([org] if isinstance(org, (str, Path)) else org):
                ok, motivo = origem_status(ptr, arq, contexto)
                if not ok:
                    erros.append(f"imagem {ptr}: {motivo}")
    # 6) cores da paleta forcada: so cores dos ativos aprovados
    tp = corpo.get("target_palette") or {}
    if tp.get("colors") and familia == "animal":
        # MM14 (fauna): a paleta forcada de um animal e a do PROPRIO animal (rotacoes da base ja gerada, declaradas em origens['/target_palette']); nunca de arte humana/terceiros
        fontes_an = (origens or {}).get("/target_palette")
        if not fontes_an:
            erros.append("animal: target_palette exige origem declarada (rotacoes da propria base em origens['/target_palette'])")
        else:
            import io as _io
            cores_an = set()
            for arq in ([fontes_an] if isinstance(fontes_an, (str, Path)) else list(fontes_an)):
                if not str(arq).replace("\\", "/").startswith(("art_candidatos/fauna", "godot/art/animals/", "godot/art/characters/")) or "stardew" in str(arq).lower():
                    erros.append(f"target_palette: '{arq}' nao e rotacao do proprio animal (art_candidatos/fauna*, godot/art/animals, godot/art/characters)")
                    continue
                aa = np.array(Image.open(ROOT / arq).convert("RGBA"))
                cores_an |= {"#%02x%02x%02x" % tuple(int(v) for v in c) for c in aa[aa[..., 3] > 25][:, :3]}
            estr = [c for c in tp["colors"] if c.lower() not in cores_an]
            if estr:
                erros.append(f"animal: target_palette tem {len(estr)} cor(es) que nao vem das rotacoes da propria base (ex.: {estr[0]})")
    elif tp.get("colors"):
        permitidas = cores_aprovadas()
        estranhas = [c for c in tp["colors"] if c.lower() not in permitidas]
        if estranhas:
            erros.append(f"target_palette tem {len(estranhas)} cor(es) fora da paleta dos ativos aprovados (ex.: {estranhas[0]})")
    if endpoint == "/animate-character" and corpo.get("template_action") and "keep_first_frame" in corpo:
        erros.append("keep_first_frame com template_action: a API recusa (422 real, MM08); omita o campo")
    # 7) animacao: template_animation_id so confirmado; template_action so nos modos documentados
    if endpoint == "/animate-character":
        tid = corpo.get("template_animation_id")
        if tid and tid not in _ativos().get("templates_confirmados", []):
            erros.append(f"template_animation_id '{tid}' NAO confirmado (lista truncada no OpenAPI): use template_action='walking' com mode='v3' (enum oficial)")
        if corpo.get("template_action") and corpo.get("mode") not in (None, "v3", "pixminimax"):
            erros.append("template_action so vale com mode 'v3' (walking/running/full sprinting) ou 'pixminimax'")
        if corpo.get("template_action") and corpo.get("mode") == "v3" and corpo["template_action"] not in ("walking", "running", "full sprinting"):
            erros.append(f"template_action '{corpo['template_action']}' nao existe em mode='v3' (so walking, running, full sprinting)")
        if corpo.get("template_action") and corpo.get("action_description"):
            erros.append("template_action exige action_description AUSENTE (a doc manda omitir)")
    return erros


def contexto_geracao(entry_id, lote, categoria, endpoint, familia, *, mobiliario_vila=False):
    """Contexto derivado da chamada real (pl.paid), nunca amplia o orçamento."""
    contexto = {"id": entry_id, "lote": lote, "categoria": categoria, "endpoint": endpoint, "familia": familia}
    if mobiliario_vila:
        contexto["mobiliario_vila"] = True
    return contexto


def origem_status(ptr, arq, contexto=None):
    """Referências gerais ou exceção explícita, por arquivo/hash e finalidade."""
    rel, a = _rel(arq), _ativos()
    bruto = str(arq).lower().replace("\\", "/")
    for pref, motivo in a["reprovados"].items():
        if rel.startswith(pref):
            return False, f"ativo REPROVADO ({rel}): {motivo}"
    if any(x in rel.lower() or x in bruto for x in PASTAS_PROIBIDAS):
        return False, f"{arq} vem de pasta de referencia Stardew: copia proibida"
    regra = a.get("referencias_restritas", {}).get(rel)
    if regra is not None:
        ctx = contexto or {}
        lote = ctx.get("lote", "")
        # ID base exige categoria/familia originais; so os prefixos extras (ex.: p20_) liberam as extras.
        ident = ctx.get("id", "")
        base = ident.startswith(lote + "_" + regra["prefixo_id"])
        extra = any(ident.startswith(lote + "_" + x) for x in regra.get("prefixos_id_extra", []))
        categorias = ([regra["categoria"]] if base else []) + (list(regra.get("categorias_extra", [])) if extra else [])
        familias = ([regra["familia"]] if base else []) + (list(regra.get("familias_extra", [])) if extra else [])
        if (not regra.get("autorizada_por") or lote not in regra["lotes"] or
                ctx.get("categoria") not in categorias or ctx.get("familia") not in familias or
                ctx.get("endpoint") not in regra["endpoints"] or ptr not in regra["campos"] or
                not (base or extra)):
            return False, f"{rel}: referencia restrita, finalidade/campo/ID/lote nao autorizado"
        arquivo = ROOT / rel
        if not arquivo.is_file() or hashlib.sha256(arquivo.read_bytes()).hexdigest() != regra["sha256"]:
            return False, f"{rel}: hash da referencia restrita difere (sha256)"
        return True, ""
    if ptr.endswith("color_image") and paleta_autoral_permitida(arq):
        return True, ""
    return referencia_status(arq)


def _checar_origem(ptr, obj, org, contexto=None):
    """Origem de uma imagem do corpo: arquivo unico (hash do arquivo == hash dos bytes enviados) ou lista (imagem derivada: paleta_png, cores contidas nas fontes)."""
    erros = []
    fontes = [org] if isinstance(org, (str, Path)) else list(org)
    restritas = _ativos().get("referencias_restritas", {})
    usa_restrita = any(_rel(arq) in restritas for arq in fontes)
    for arq in fontes:
        ok, motivo = origem_status(ptr, arq, contexto)
        if not ok:
            erros.append(f"imagem {ptr}: {motivo}")
    if usa_restrita:
        if ptr == "/color_image" and isinstance(org, (str, Path)):
            erros.append("referencia restrita: color_image exige paleta derivada, nao PNG inteiro")
        if ptr == "/style_image" and not isinstance(org, (str, Path)):
            erros.append("referencia restrita: style_image exige arquivo exato com hash conferido")
    if erros:
        return erros
    enviados = base64.b64decode(obj["base64"])
    if isinstance(org, (str, Path)):
        real = (ROOT / org).read_bytes() if not Path(org).is_absolute() else Path(org).read_bytes()
        if hashlib.sha256(real).digest() != hashlib.sha256(enviados).digest():
            erros.append(f"imagem {ptr}: os bytes enviados NAO sao os do arquivo declarado ({org}): origem nao confere (sha256)")
    else:
        import io
        cores_src = set()
        for arq in fontes:
            a = np.array(Image.open(ROOT / arq).convert("RGBA"))
            cores_src |= {tuple(int(v) for v in c) for c in a[a[..., 3] > 25][:, :3]}
        imagem = Image.open(io.BytesIO(enviados)).convert("RGBA")
        if usa_restrita and ptr == "/color_image" and (imagem.height != 1 or not 1 <= imagem.width <= 64):
            erros.append("referencia restrita: color_image precisa ser faixa de ate 64 cores")
        a = np.array(imagem)
        fora = {tuple(int(v) for v in c) for c in a[a[..., 3] > 25][:, :3]} - cores_src
        if fora:
            erros.append(f"imagem {ptr}: {len(fora)} cor(es) que nao existem nas fontes declaradas {fontes}: nao e derivada de ativos aprovados")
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
# 15/12/2026, decisao do Yan: a casa_d (borda preta 72%, 90 cores) e a REFERENCIA DE TRACO do jogo. Fachadas aceitam o perfil dela (contorno escuro fechado, ate 128 cores);
# personagens e demais familias seguem os limites acima. Ver Obsidian/GUIA_TRACO_CASA_D.md.
LIMITES_CONSTRUCAO = {"borda_preta_max": 1.0, "cores_max": 128}
# paleta: modos que FORCAM cores (target_palette em v3, color_image+force_colors em template) = exata a menos de quantizacao/borda semitransparente;
# color_image so como guia (bitforge) = tolerante. Valores NAO calibrados com saida real ate a 1a chamada autorizada (ver METODO_GERACAO_PIXELLAB.md).
PALETA_FORCADA = {"tol": 6, "frac_max": 0.02}
PALETA_GUIA = {"tol": 32, "frac_max": 0.15}


def fracao_fora_da_paleta(img, palette_hex, tol=0):
    """Fracao dos pixels opacos cuja cor esta a mais de 'tol' (distancia RGB euclidiana) da cor mais proxima da paleta."""
    pal = np.array([[int(h[i:i + 2], 16) for i in (1, 3, 5)] for h in palette_hex], dtype=int)
    a = np.array(img.convert("RGBA"))
    px = a[a[..., 3] > 25][:, :3].astype(int)
    if not len(px):
        return 0.0
    cores, cont = np.unique(px, axis=0, return_counts=True)
    d = np.sqrt(((cores[:, None, :] - pal[None, :, :]) ** 2).sum(axis=2)).min(axis=1)
    return float(cont[d > tol].sum() / cont.sum())


def verificar_saida(img, familia="personagem", palette_hex=None, ref_altura=None, altura_banda=None, pe_banda=None, paleta=None):
    """Reprova ANTES de integrar: contorno preto fechado, escala fora da banda (altura util de pixels opacos), pe fora da banda, cores demais, pixels fora da paleta.
    altura_banda/pe_banda (lo, hi) vem de calibracao() (quadros aprovados da protagonista); paleta = PALETA_FORCADA | PALETA_GUIA (padrao: exata). Retorna lista de falhas."""
    p = perfil(img)
    if p is None:
        return ["imagem vazia"]
    f = []
    lim = dict(LIMITES, **LIMITES_CONSTRUCAO) if familia == "construcao" else LIMITES
    if p["borda_preta"] > lim["borda_preta_max"]:
        f.append(f"contorno preto fechado: {p['borda_preta']:.0%} da borda e preto (limite {lim['borda_preta_max']:.0%}); a familia usa contorno escuro-tingido")
    if familia == "personagem":
        lo, hi = altura_banda or LIMITES["altura_protagonista"]
        if altura_banda is None and ref_altura is not None:
            lo, hi = ref_altura - 3, ref_altura + 3
        if not lo <= p["altura"] <= hi:
            f.append(f"altura util {p['altura']} px fora da banda {lo}-{hi} da protagonista (escala errada)")
        if pe_banda is not None and not pe_banda[0] <= p["pe_y"] <= pe_banda[1]:
            f.append(f"pe (linha {p['pe_y']}) fora da banda {pe_banda[0]}-{pe_banda[1]} da protagonista (pe deslocado/escorregando)")
    if p["cores"] > lim["cores_max"]:
        f.append(f"{p['cores']} cores unicas (> {lim['cores_max']}): ruido; use paleta forcada")
    if palette_hex:
        cfg = paleta or {"tol": 0, "frac_max": 0.0}
        fr = fracao_fora_da_paleta(img, palette_hex, cfg["tol"])
        if fr > cfg["frac_max"]:
            f.append(f"{fr:.1%} dos pixels fora da paleta da familia (tolerancia {cfg['tol']}, maximo {cfg['frac_max']:.0%})")
    return f


def calibracao(acao, margem=2):
    """Faixas por acao tiradas dos quadros APROVADOS da protagonista (godot/art/characters/fazendeira_b/anim_<acao>*): altura util, linha do pe e canvas.
    A altura NUNCA e ignorada (caminhada inclusive). Acao sem referencia aprovada usa o envelope de todas as acoes (mais permissivo, avisado em 'fonte')."""
    base = ROOT / "godot/art/characters/fazendeira_b"
    pastas = sorted(d for d in base.glob(f"anim_{acao}*") if d.is_dir())
    fonte = [d.name for d in pastas]
    if not pastas:
        pastas = sorted(d for d in base.glob("anim_*") if d.is_dir())
        fonte = ["envelope:" + d.name for d in pastas]
    hs, pes, canv, n, cont, imgs = [], [], set(), 0, collections.Counter(), []
    arquivos = [arq for d in pastas for arq in sorted(d.glob("*.png"))] + [base / "Idle_rotations_south.png"]
    for arq in arquivos:
        exigir_aprovado(arq)
        im = Image.open(arq).convert("RGBA")
        imgs.append(im)
        a = np.array(im)
        for px in a[a[..., 3] > 25][:, :3]:
            cont[tuple(int(v) for v in px)] += 1
        if arq.name == "Idle_rotations_south.png":
            continue
        pf = perfil(im)
        if pf:
            hs.append(pf["altura"]); pes.append(pf["pe_y"]); canv.add(im.size); n += 1
    if not hs:
        raise RuntimeError(f"sem quadros aprovados da protagonista para calibrar '{acao}'")
    # paleta DA ACAO: cores (ate 64, o maximo da API) dos quadros aprovados + parada, com as ferramentas/objetos que a acao segura
    hexes = ["#%02x%02x%02x" % c for c, _ in sorted(cont.items(), key=lambda kv: (-kv[1], kv[0]))[:64]]
    obs = max(fracao_fora_da_paleta(im, hexes, 0) for im in imgs)
    return {"altura": (min(hs) - margem, max(hs) + margem), "pe_y": (min(pes) - margem, max(pes) + margem), "canvas": sorted(canv)[0] if len(canv) == 1 else None,
            "canvas_set": sorted(canv), "n_quadros": n, "fonte": fonte, "paleta": hexes,
            "paleta_cfg": {"tol": PALETA_FORCADA["tol"], "frac_max": round(obs + 0.02, 3)}, "fora_observado": round(obs, 3)}


def target_palette_acao(acao):
    """target_palette da ACAO (cores dos quadros aprovados dessa acao, ferramentas incluidas); as cores sao validadas contra os ativos aprovados."""
    return {"colors": calibracao(acao)["paleta"], "name": f"ilha-viva-{acao}", "max_colors": 64}


def verificar_quadros(quadros, acao, palette_hex=None, paleta=None, min_quadros=6):
    """quadros = lista de (nome, PIL.Image) de UMA OU MAIS direcoes da mesma animacao. Devolve {nome: [falhas]} (lista vazia = ok); nome '_conjunto' guarda falhas do conjunto.
    palette_hex/paleta padrao = paleta e tolerancia CALIBRADAS nos quadros aprovados da acao (calibracao). Cada quadro: contorno, altura util, pe, cores, paleta. Conjunto: canvas igual ao da protagonista e igual entre quadros, quadros suficientes por direcao."""
    cal = calibracao(acao)
    palette_hex = palette_hex or cal["paleta"]
    paleta = paleta or cal["paleta_cfg"]
    res = {}
    por_dir = collections.defaultdict(int)
    for nome, im in quadros:
        res[nome] = verificar_saida(im, "personagem", palette_hex, None, cal["altura"], cal["pe_y"], paleta)
        if cal["canvas"] and im.size != cal["canvas"]:
            res[nome].append(f"canvas {im.size[0]}x{im.size[1]} difere do canvas {cal['canvas'][0]}x{cal['canvas'][1]} da protagonista (escala/quadro diferente)")
        por_dir[nome.split("_")[0]] += 1
    cj = []
    if len({im.size for _, im in quadros}) > 1:
        cj.append("quadros com canvas diferentes entre si")
    for d, n in por_dir.items():
        if n < min_quadros:
            cj.append(f"direcao {d}: {n} quadros (< {min_quadros})")
    if not quadros:
        cj.append("nenhum quadro recebido")
    if cj:
        res["_conjunto"] = cj
    return res


def verificar_pasta(pasta, familia="personagem", palette_hex=None, ref_altura=None):
    res = {}
    for p in sorted(Path(pasta).rglob("*.png")):
        res[str(p.relative_to(ROOT) if ROOT in p.parents else p)] = verificar_saida(Image.open(p), familia, palette_hex, ref_altura)
    return res


# ---------------------------------------------------------------- custos (estimativas com FONTE; o custo real e sempre o delta de saldo no ledger)
CUSTOS = {
    "personagem_ref32": {"valor": 1.0, "fonte": "doc", "base": "create-character-v3 modo referencia: ceil(32*32*8/65536) = 1"},
    "personagem_zero32": {"valor": 2.0, "fonte": "ledger", "endpoint": "/create-character-v3", "base": "1 pixen + ceil(32*32*8/65536) = 2; observado 2.0 em 4 chamadas"},
    "animar_v3": {"valor": 1.0, "fonte": "ledger", "endpoint": "/characters/animations", "base": "observado 1.0 por direcao sem enhance_prompt (6 caminhadas + 12 acoes v1, canvas 40x40); com enhance_prompt 1.05 (12 acoes v2)"},
    "animar_v3_enhance": {"valor": 1.05, "fonte": "ledger", "endpoint": "/characters/animations", "base": "observado 1.05 por direcao com enhance_prompt (12 chamadas)"},
    "animar_template": {"valor": 1.0, "fonte": "doc", "base": "mode=template: 1 geracao/direcao (canvas < ~100 px); id do template NAO confirmado"},
    "animar_skeleton_v3": {"valor": 4.0, "fonte": "doc", "base": "2-4 geracoes por direcao (teto)"},
    "animar_pixminimax": {"valor": 1.0, "fonte": "doc", "base": "64x64 com 8 quadros = 1 geracao por direcao"},
    "estado_personagem": {"valor": 10.0, "fonte": "ledger", "endpoint": "/create-character-state", "base": "OBSERVADO 10.0 (MM07, C_char_teo_d): o estado regenera a linhagem da base (giros + animacoes); NAO e 2.0 como a estimativa supunha"},
    "pixflux": {"valor": 1.0, "fonte": "ledger", "endpoint": "/create-image-pixflux", "base": "OBSERVADO 1.0 em 19 chamadas (<=128x128, com/sem color_image)"},
    "pixen": {"valor": 1.0, "fonte": "ledger", "endpoint": "/create-image-pixen", "base": "OBSERVADO 1.0 em 44 chamadas"},
    "proflash_create": {"valor": 6.0, "fonte": "doc", "endpoint": "/create-image-pro-flash", "base": "GET gratuito /pro-flash/cost?operation=create (15/12/2026): 96x96=5, 128x128=6, 128x104=6 (provisional); o custo real e o delta de saldo no ledger"},
    "proflash_edit_g": {"valor": 9.0, "fonte": "doc", "endpoint": "/edit-image-pro-flash", "base": "GET gratuito /pro-flash/cost?operation=edit (15/12/2026): 256x192=9, 240x160=9 (provisional); o custo real e o delta de saldo no ledger"},
    "proflash_edit": {"valor": 6.0, "fonte": "doc", "endpoint": "/edit-image-pro-flash", "base": "GET gratuito /pro-flash/cost?operation=edit (15/12/2026): 128x104=6 (provisional); o custo real e o delta de saldo no ledger"},
    "bitforge": {"valor": 1.0, "fonte": "ledger", "endpoint": "/create-image-bitforge", "base": "OBSERVADO 1.0 em 1 chamada (D_galinheiro_f5, MM08, 96x104); pixen/pixflux tambem 1.0"},
}


def custo(chave):
    return CUSTOS[chave]["valor"]


def custo_verificado(chave):
    return CUSTOS[chave]["fonte"] != "nao_verificado"


def custos_observados(ledger):
    """{endpoint: (min, max, n)} dos custos reais (delta de saldo) liquidados no ledger."""
    acc = collections.defaultdict(list)
    for e in ledger["entries"]:
        if e.get("status") == "settled" and e.get("actual") is not None:
            acc[e["endpoint"]].append(float(e["actual"]))
    return {k: (min(v), max(v), len(v)) for k, v in acc.items()}


PLANO = [   # (descricao, chave de custo, quantidade): o que o lote C precisaria; nada disto e executado sem autorizacao do Yan
    ("Teo: edicao de estado a partir da protagonista (mesmo corpo/escala)", "estado_personagem", 1),
    ("Teo: caminhada v3 template_action=walking, 3 direcoes (oeste = leste espelhado)", "animar_v3", 3),
    ("Galinheiro: bitforge (STYLE sem arte reprovada; so texto+paleta), ate 3 tentativas", "bitforge", 3),
]


def _cli_plano():
    tot = 0.0
    for d, k, n in PLANO:
        c = CUSTOS[k]
        print(f"{n} x {c['valor']:>4} = {n * c['valor']:>5.1f}  [{c['fonte']:14s}] {d}")
        tot += n * c["valor"]
    print(f"TOTAL estimado {tot:.1f} geracoes (lote B restante: 1.0; exige novo lote autorizado pelo Yan). Itens 'nao_verificado' exigem PL_CUSTO_NAO_VERIFICADO=1 numa chamada de calibracao.")


def _cli_custos():
    led = json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())
    obs = custos_observados(led)
    for k, v in obs.items():
        print(f"observado {k}: min {v[0]} max {v[1]} n={v[2]}")
    for k, c in CUSTOS.items():
        print(f"estimativa {k}: {c['valor']} [{c['fonte']}] {c['base']}")


# ---------------------------------------------------------------- CLI
def _cli_perfil():
    for rot, c in [("protagonista S", "godot/art/characters/fazendeira_b/Idle_rotations_south.png"), ("teo S (atual)", "art_rejeitados/teo_b_reamostrado_eliminatorio/Idle_rotations_south.png"),
                   ("galinheiro_c3", "art_rejeitados/galinheiro_c3.png"), ("galinha_b", "godot/art/animals/galinha_b/Idle_rotations_south.png")]:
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
    teo = ROOT / "art_rejeitados/teo_b_reamostrado_eliminatorio/Idle_rotations_south.png"
    if teo.exists():
        assert verificar_saida(Image.open(teo)) != [], "Teo atual tem contorno preto: o verificador tem de reprovar"
        ok += 1
    print(f"selftest ok ({ok} verificacoes)")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "selftest"
    {"perfil": _cli_perfil, "selftest": _selftest, "plano": _cli_plano, "custos": _cli_custos}.get(cmd, lambda: print(__doc__))()
