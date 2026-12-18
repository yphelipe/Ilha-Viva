"""Testes do FLUXO de geracao com API SIMULADA (sem rede, sem creditos; raiz do projeto TEMPORARIA). Auditoria MM06 do Jarbas.
Cobre: aprovacao, rejeicao (altura, pe, contorno, canvas, paleta), preservacao dos arquivos aprovados, registro de TODOS os quadros, parada sem gastar nas demais direcoes,
conjunto incompleto, paleta real do sprite, arte reprovada/Stardew/hash como referencia, template 'walking', custos. python tools/test_fluxo_api.py -> sentinela FLUXO_API_OK"""
import base64, contextlib, hashlib, io, json, os, shutil, sys, tempfile, types, uuid, zipfile
from pathlib import Path
import numpy as np
from PIL import Image
REAL = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REAL / "tools"))
import pl, pl_metodo as M, pl_fluxo

PROTA = REAL / "godot/art/characters/fazendeira_b"
LEDGER_REAL = json.loads((REAL / "ledger/pixellab_ledger.json").read_text())
fails = 0


def check(nome, cond, info=""):
    global fails
    print(("OK   " if cond else "FAIL ") + nome, "" if cond else f"-> {info}")
    fails += 0 if cond else 1


def png(im):
    b = io.BytesIO(); im.save(b, "PNG"); return b.getvalue()


def quadro(acao_dir, dire, i):
    return Image.open(PROTA / acao_dir / f"{dire}_{i:02}.png").convert("RGBA")


def bom(dire, act="walk", n=8):
    pasta = {"walk": "anim_walk", "hoe": "anim_hoe_v2"}[act]
    return [png(quadro(pasta, dire, i)) for i in range(n)]


# ---- defeitos sinteticos (cada um deve cair numa regra do verificador)
def d_altura(b):
    im = Image.open(io.BytesIO(b)).convert("RGBA")
    fig = im.crop(im.getbbox()); fig = fig.resize((int(fig.width * 1.35), int(fig.height * 1.35)), Image.NEAREST)   # figura 35% maior (altura util > banda)
    out = Image.new("RGBA", im.size); out.paste(fig, ((im.width - fig.width) // 2, 34 - fig.height)); return png(out)


def d_pe(b):
    im = Image.open(io.BytesIO(b)).convert("RGBA")
    out = Image.new("RGBA", im.size); out.paste(im, (0, 5)); return png(out)   # pe 5 px mais baixo (escorregando/deslocado)


def d_contorno(b):
    a = np.array(Image.open(io.BytesIO(b)).convert("RGBA")); op = a[..., 3] > 25
    pad = np.pad(op, 1); viz = np.zeros_like(op)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        viz |= ~pad[1 + dy:1 + dy + op.shape[0], 1 + dx:1 + dx + op.shape[1]]
    a[op & viz, :3] = 0
    return png(Image.fromarray(a))


def d_canvas(b):
    # MM14: canvas simplesmente deslocado (44x44) e RECUPERAVEL por translacao (normaliza_canvas); o defeito irrecuperavel e a figura que NAO cabe no canvas calibrado
    # (aqui ampliada 2x: 80x80, corpo ~56 px > 40) - a normalizacao devolve os bytes originais e o verificador reprova pelo canvas.
    im = Image.open(io.BytesIO(b)).convert("RGBA"); return png(im.resize((im.width * 2, im.height * 2), Image.NEAREST))


def d_paleta(b):
    a = np.array(Image.open(io.BytesIO(b)).convert("RGBA")); op = a[..., 3] > 25
    cores, cont = np.unique(a[op][:, :3], axis=0, return_counts=True)
    for c in cores[np.argsort(-cont)[:12]]:
        a[(a[..., :3] == c).all(axis=2) & op, :3] = (255, 0, 255)
    return png(Image.fromarray(a))


DEFEITOS = {"altura": d_altura, "pe": d_pe, "contorno": d_contorno, "canvas": d_canvas, "paleta": d_paleta}


# ---- API simulada + raiz temporaria
class Api:
    def __init__(s):
        s.saldo, s.chamadas, s.jobs, s.custo = 1000.0, [], {}, 1.0
        s.gerador = lambda body: bom(body["directions"][0])
        s.falhar_dir = set(); s.sprite = None; s.zip = None; s.char_id = str(uuid.uuid4())

    def call(s, metodo, path, body=None, timeout=0):
        s.chamadas.append((metodo, path))
        if metodo == "POST":
            if path == "/characters/animations":
                j = f"job{len(s.jobs)}"; s.jobs[j] = ("anim", body); s.saldo -= s.custo; return 200, {"background_job_id": j}
            if path in ("/create-image-bitforge", "/create-image-pixflux"):
                s.saldo -= s.custo; return 200, {"image": {"type": "base64", "base64": base64.b64encode(s.sprite).decode()}}
            if path in ("/create-character-v3", "/create-character-state"):
                j = f"job{len(s.jobs)}"; s.jobs[j] = ("char", body); s.saldo -= s.custo * 2; return 200, {"background_job_id": j}
        if metodo == "GET" and path.startswith("/background-jobs/"):
            tipo, body = s.jobs[path.rsplit("/", 1)[1]]
            if tipo == "anim":
                d = body["directions"][0]
                if d in s.falhar_dir:
                    return 200, {"status": "failed", "last_response": {"detail": "simulado"}}
                return 200, {"status": "completed", "last_response": {"images": [{"type": "base64", "base64": base64.b64encode(b).decode()} for b in s.gerador(body)]}}
            return 200, {"status": "completed", "last_response": {"character_id": s.char_id}}
        raise AssertionError(f"chamada inesperada {metodo} {path}")


@contextlib.contextmanager
def ambiente(paleta_construcao=False, go=True, nao_verificado=True):
    T = Path(tempfile.mkdtemp(prefix="plfluxo_"))
    (T / "tools").mkdir(); (T / "godot/art/characters").mkdir(parents=True); (T / "ledger").mkdir()
    reg = json.loads((REAL / "tools/ativos_referencia.json").read_text())
    reg["paletas"]["construcao"] = ["godot/art/characters/fazendeira_b/Idle_rotations_south.png"] if paleta_construcao else []
    (T / "tools/ativos_referencia.json").write_text(json.dumps(reg))
    shutil.copytree(PROTA, T / "godot/art/characters/fazendeira_b", ignore=shutil.ignore_patterns("*.import"))
    for rel in ("art_rejeitados/galinheiro_c3.png", "art_rejeitados/galinheiro_c1.png", "art_rejeitados/teo_b_reamostrado_eliminatorio/Idle_rotations_south.png"):   # ativos REPROVADOS reais (para tentar usa-los)
        if (REAL / rel).exists():
            (T / rel).parent.mkdir(parents=True, exist_ok=True); shutil.copy(REAL / rel, T / rel)
    led = json.loads(json.dumps(LEDGER_REAL)); led["entries"] = []
    # A API simulada começa em 1000, sem transações. Reconstituir o regime
    # do lote B, inclusive as cotas e calibrações que este ensaio deve barrar.
    # O saldo integral tem sua própria matriz de sucesso e falhas na mesma CI.
    led["politica_creditos"] = {"novos_debitos": True}  # somente na API simulada do lote B
    led.update(balance_verified=1000.0, reserve=300.0)
    led["lots"]["B"].update({"authorized": True, "aceite_yan": True, "cap": 25.0,
                             "categories": {"teo": 12.0, "personagem": 12.0, "galinheiro": 5.0},
                             "calibracoes": {"bitforge": {"autorizada": True, "categoria": "galinheiro", "reserva_maxima": 5.0}}})
    (T / "ledger/pixellab_ledger.json").write_text(json.dumps(led))
    (T / "godot/art").mkdir(exist_ok=True)
    (T / "godot/art/MANIFEST.json").write_text(json.dumps({"schema": 1, "assets": {}}))
    api = Api()
    guardado = (pl.ROOT, pl.LEDGER, pl.MANIFEST, M.ROOT, pl.call, pl.balance, pl.time, pl.get_bytes, dict(os.environ))
    pl.ROOT, pl.LEDGER, pl.MANIFEST, M.ROOT = T, T / "ledger/pixellab_ledger.json", T / "godot/art/MANIFEST.json", T
    pl.call, pl.balance, pl.time = api.call, (lambda: api.saldo), types.SimpleNamespace(sleep=lambda *_: None)
    pl.get_bytes = lambda p, timeout=0: api.zip
    if go:
        os.environ["PL_GO"] = "1"
    else:
        os.environ.pop("PL_GO", None)
    if nao_verificado:
        os.environ["PL_CUSTO_NAO_VERIFICADO"] = "1"
    else:
        os.environ.pop("PL_CUSTO_NAO_VERIFICADO", None)
    try:
        yield T, api
    finally:
        pl.ROOT, pl.LEDGER, pl.MANIFEST, M.ROOT, pl.call, pl.balance, pl.time, pl.get_bytes = guardado[:8]
        os.environ.clear(); os.environ.update(guardado[8])
        shutil.rmtree(T, ignore_errors=True)


def personagem_fake(T, nome):
    d = T / "godot/art/characters" / nome; d.mkdir(parents=True, exist_ok=True)
    (d / "character.json").write_text(json.dumps({"character_id": str(uuid.uuid4())}))
    return d


def snapshot(d):
    return {str(p.relative_to(d)): hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(Path(d).rglob("*")) if p.is_file()}


def manifesto(T):
    return json.loads((T / "godot/art/MANIFEST.json").read_text())["assets"]


def ledger(T):
    return json.loads((T / "ledger/pixellab_ledger.json").read_text())


@contextlib.contextmanager
def mudo():
    b = io.StringIO()
    with contextlib.redirect_stdout(b):
        yield b


DIRS = ["south", "north", "east", "west"]

# ============================================================================================ 1) aprovacao
with ambiente() as (T, api), mudo() as out:
    personagem_fake(T, "novo")
    r = pl_fluxo.animar("novo", "walk", DIRS)
    dest = T / "godot/art/characters/novo/anim_walk"
    arqs = sorted(p.name for p in dest.glob("*.png")) if dest.exists() else []
    m = manifesto(T); mq = {k: v for k, v in m.items() if k.startswith("characters/novo/anim_walk/")}
    led = ledger(T)
check("aprovacao: conjunto publicado, 4 direcoes x 8 quadros", r.get("ok") and len(arqs) == 32, (r, arqs[:3]))
check("aprovacao: TODOS os 32 quadros no manifesto como candidato", len(mq) == 32 and {v["status"] for v in mq.values()} == {"candidato"}, len(mq))
check("aprovacao: manifesto guarda job, custo e ledger_id POR direcao", len({v["ledger_id"] for v in mq.values()}) == 4 and all(v["cost"] == 1.0 and v["pixellab_job"] for v in mq.values()),
      {v["ledger_id"] for v in mq.values()})
check("aprovacao: 4 chamadas pagas, ledger liquidado com custo real (delta de saldo)", len(led["entries"]) == 4 and all(e["status"] == "settled" and e["actual"] == 1.0 for e in led["entries"]),
      led["entries"])
check("aprovacao: sem staging nem rejeitados sobrando", not [q for q in (T / "art_rejeitados").glob("*") if q.is_dir()] and not any((T / ".pl_tmp/staging").glob("*")))
check("aprovacao: corpo da caminhada = mode v3 + template_action walking + paleta", any(c[1] == "/characters/animations" for c in api.chamadas) and
      all(b[1].get("template_action") == "walking" and b[1]["mode"] == "v3" and "template_animation_id" not in b[1] and "action_description" not in b[1] for b in api.jobs.values()))

# ============================================================================================ 2) rejeicao por defeito (cada regra) - walk e hoe
for defeito, esperado in [("altura", "altura util"), ("pe", "pe (linha"), ("contorno", "contorno preto"), ("canvas", "canvas"), ("paleta", "fora da paleta")]:
    for act in ("walk", "hoe"):
        with ambiente() as (T, api), mudo():
            personagem_fake(T, "novo")
            api.gerador = lambda body, d=defeito, a=act: [DEFEITOS[d](b) if i == 3 else b for i, b in enumerate(bom(body["directions"][0], a))]
            r = pl_fluxo.animar("novo", act, DIRS)
            ativa = T / f"godot/art/characters/novo/anim_{act}"
            m = manifesto(T); rej = {k: v for k, v in m.items() if k.startswith("rejeitados/")}
            posts = [c for c in api.chamadas if c[0] == "POST"]
            rdir = [q for q in (T / "art_rejeitados").glob("*novo*") if q.is_dir()]
            nrej = len(list(rdir[0].glob("*.png"))) if rdir else 0
            notas = " ".join(v["note"] for v in rej.values())
        check(f"rejeicao [{act}/{defeito}]: reprovado e NADA na pasta ativa", not r.get("ok") and not ativa.exists(), r)
        check(f"rejeicao [{act}/{defeito}]: motivo '{esperado}' registrado e quadros preservados em art_rejeitados", esperado in notas and nrej == 8, (notas[:200], nrej))
        check(f"rejeicao [{act}/{defeito}]: para na 1a direcao (1 chamada paga, nao gasta nas outras 3)", len(posts) == 1, posts)
        check(f"rejeicao [{act}/{defeito}]: todos os 8 quadros no manifesto como rejeitado (ids em rejeitados/)", len(rej) == 8 and {v["status"] for v in rej.values()} == {"rejeitado"} and
              not any(k.startswith("characters/") for k in m), len(rej))

# ============================================================================================ 3) rejeicao numa direcao posterior: tudo-ou-nada
with ambiente() as (T, api), mudo():
    personagem_fake(T, "novo")
    api.gerador = lambda body: [d_altura(b) if i == 0 else b for i, b in enumerate(bom(body["directions"][0]))] if body["directions"][0] == "east" else bom(body["directions"][0])
    r = pl_fluxo.animar("novo", "walk", DIRS)
    posts = [c for c in api.chamadas if c[0] == "POST"]
    rdir = [q for q in (T / "art_rejeitados").glob("*novo*") if q.is_dir()]; n = len(list(rdir[0].glob("*.png"))) if rdir else 0
    ativa_existe = (T / "godot/art/characters/novo/anim_walk").exists()
check("tudo-ou-nada: south/north OK mas east reprovado -> NENHUM quadro publicado (nem os bons)", not r.get("ok") and not ativa_existe, r)
check("tudo-ou-nada: 3 chamadas pagas (parou em east) e 24 quadros guardados para revisao", len(posts) == 3 and n == 24, (len(posts), n))

# ============================================================================================ 4) conjunto incompleto (direcao falhou na API)
with ambiente() as (T, api), mudo():
    personagem_fake(T, "novo"); api.falhar_dir = {"north"}
    r = pl_fluxo.animar("novo", "walk", DIRS)
    posts = [c for c in api.chamadas if c[0] == "POST"]
    m = manifesto(T); notas = " ".join(v["note"] for v in m.values())
check("incompleto: direcao falhou -> nada publicado, para de pagar", not r.get("ok") and not (T / "godot/art/characters/novo/anim_walk").exists() and len(posts) == 2, (r, len(posts)))
check("incompleto: quadros ja pagos ficam registrados como rejeitado com o motivo", "nao geradas" in notas and len(m) == 8, (len(m), notas[:200]))

# ============================================================================================ 5) preservacao de arquivos aprovados
for caso in ("aprova", "reprova"):
    with ambiente() as (T, api), mudo():
        d = personagem_fake(T, "novo")
        ant = d / "anim_walk"; ant.mkdir()
        for dire in DIRS:
            for i, b in enumerate(bom(dire)):
                (ant / f"{dire}_{i:02}.png").write_bytes(b)
        (T / "godot/art/MANIFEST.json").write_text(json.dumps({"schema": 1, "assets": {f"characters/novo/anim_walk/{p.stem}": {"file": str(p.relative_to(T)), "status": "aprovado_em_cena", "sha": "x"}
                                                                                      for p in ant.glob("*.png")}}))
        antes, m0 = snapshot(ant), manifesto(T)
        if caso == "reprova":
            api.gerador = lambda body: [d_contorno(b) for b in bom(body["directions"][0])]
        r = pl_fluxo.animar("novo", "walk", DIRS)
        depois, m1 = snapshot(ant), manifesto(T)
        extras = [k for k in m1 if k not in m0]
        intocados = all(m1[k] == m0[k] for k in m0)
        novo = list((d).glob("anim_walk__*"))
        n_novo = len(list(novo[0].glob("*.png"))) if novo else 0
    check(f"preservacao [{caso}]: pasta ativa anterior byte a byte IGUAL", antes == depois, set(antes) ^ set(depois))
    check(f"preservacao [{caso}]: linhas aprovadas do manifesto INTACTAS e novas nao colidem", intocados and all(not k.startswith("characters/novo/anim_walk/") or "__" in k for k in extras), extras[:3])
    if caso == "aprova":
        check("preservacao [aprova]: novo conjunto vai para anim_walk__<ledger_id> (nunca sobrescreve)", r.get("ok") and len(novo) == 1 and n_novo == 32, (r.get("destino"), novo, n_novo))
    else:
        check("preservacao [reprova]: nada novo na pasta do personagem", not novo and not r.get("ok"), novo)

# ============================================================================================ 6) altura NAO e ignorada: banda calibrada por acao
with ambiente() as (T, _), mudo():
    cw, ch_ = M.calibracao("walk"), M.calibracao("hoe")
check("calibracao: altura da caminhada tirada dos quadros aprovados (27-29 +-2) e canvas 40x40", cw["altura"] == (25, 31) and cw["canvas"] == (40, 40) and cw["n_quadros"] >= 36, cw)
check("calibracao: enxada tem banda propria mais larga (braco levantado)", ch_["altura"][0] < cw["altura"][0], (ch_["altura"], cw["altura"]))
with ambiente() as (T, _), mudo():
    teo = Image.open(REAL / "art_rejeitados/teo_b_reamostrado_eliminatorio/Idle_rotations_south.png") if (REAL / "art_rejeitados/teo_b_reamostrado_eliminatorio/Idle_rotations_south.png").exists() else None
    f = M.verificar_quadros([("south_00.png", Image.open(io.BytesIO(d_altura(bom("south")[0]))).convert("RGBA"))] * 8, "walk")
check("verificar_quadros: caminhada com altura 1.5x reprova (nao ha excecao para 'walk')", any("altura util" in x for v in f.values() for x in v), f)

# ---- auto-consistencia: a arte APROVADA da protagonista passa no proprio verificador (sem falso positivo), conjunto a conjunto
with ambiente() as (T, _), mudo():
    for act, pasta in (("walk", "anim_walk"), ("hoe", "anim_hoe_v2"), ("water", "anim_water_v2"), ("harvest", "anim_harvest_v2")):
        pares = [(p.name, Image.open(p).convert("RGBA")) for p in sorted((PROTA / pasta).glob("*.png"))]
        res = M.verificar_quadros(pares, act)
        check(f"auto-consistencia [{act}]: {len(pares)} quadros aprovados da protagonista passam no verificador", not any(res.values()), {k: v for k, v in res.items() if v})

# ============================================================================================ 7) sprite: paleta REAL, bloqueios e preservacao
def sprite_bom():
    a = np.array(quadro("anim_walk", "south", 0)); return png(Image.fromarray(a))


def sprite_fora_da_paleta():
    a = np.zeros((40, 40, 4), np.uint8); a[...] = (255, 0, 255, 255); a[:10] = 0; return png(Image.fromarray(a))


with ambiente() as (T, api), mudo() as o:
    r = pl_fluxo.sprite("galinheiro_e", 96, 109, "construcao", "galinheiro", "coop")
    n = len(api.chamadas); ent = len(ledger(T)["entries"])
check("sprite: familia sem paleta aprovada -> BLOQUEADO antes de pagar (0 chamadas, 0 ledger)", r.get("bloqueado") == "sem_paleta_aprovada" and n == 0 and ent == 0, (r, n, ent))
with ambiente(paleta_construcao=True) as (T, api), mudo():
    api.sprite = sprite_bom()
    r = pl_fluxo.sprite("coop_ok", 40, 40, "construcao", "galinheiro", "coop")
    ok_file = (T / "godot/art/sprites/coop_ok.png").exists(); m = manifesto(T)
check("sprite: dentro da paleta -> publicado e registrado (candidato, nao aprovado)", r.get("ok") and ok_file and m["sprites/coop_ok"]["status"] == "candidato", (r, m))
with ambiente(paleta_construcao=True) as (T, api), mudo():
    api.sprite = sprite_fora_da_paleta()
    r = pl_fluxo.sprite("coop_ruim", 40, 40, "construcao", "galinheiro", "coop")
    m = manifesto(T)
check("sprite: pixels FORA da paleta reprovam (a verificacao de paleta nao esta desligada)", not r.get("ok") and not (T / "godot/art/sprites/coop_ruim.png").exists() and
      any("fora da paleta" in v["note"] for v in m.values()) and all(v["status"] == "rejeitado" for v in m.values()), (r, m))
with ambiente(paleta_construcao=True) as (T, api), mudo():
    (T / "godot/art/sprites").mkdir(parents=True, exist_ok=True); (T / "godot/art/sprites/coop_ok.png").write_bytes(b"APROVADO-ANTERIOR")
    api.sprite = sprite_bom()
    r = pl_fluxo.sprite("coop_ok", 40, 40, "construcao", "galinheiro", "coop")
    conteudo = (T / "godot/art/sprites/coop_ok.png").read_bytes(); novos = list((T / "godot/art/sprites").glob("coop_ok__*.png"))
check("sprite: arquivo existente NUNCA e sobrescrito (novo vai para <id>__<ledger_id>.png)", conteudo == b"APROVADO-ANTERIOR" and len(novos) == 1 and r.get("ok"), (conteudo[:12], novos))
with ambiente(paleta_construcao=True) as (T, api), mudo():
    api.sprite = sprite_bom()
    r1 = pl_fluxo.sprite("coop_s", 40, 40, "construcao", "galinheiro", "coop", style_ref="art_rejeitados/galinheiro_c3.png")
    r2 = pl_fluxo.sprite("coop_s", 40, 40, "construcao", "galinheiro", "coop", style_ref="art_rejeitados/galinheiro_c1.png")
    r3 = pl_fluxo.sprite("coop_s", 40, 40, "construcao", "galinheiro", "coop", init_ref="art_rejeitados/teo_b_reamostrado_eliminatorio/Idle_rotations_south.png")
    r4 = pl_fluxo.sprite("coop_s", 40, 40, "construcao", "galinheiro", "coop", paleta=["art_rejeitados/galinheiro_c3.png"]) if False else None
    n = len(api.chamadas)
check("referencia: galinheiro_c3 (reprovado), art_rejeitados e Teo (reprovado) como style/init NAO passam e nada e pago", all(not r.get("ok") for r in (r1, r2, r3)) and n == 0, (r1, r2, r3, n))
with ambiente(paleta_construcao=True) as (T, _), mudo():
    try:
        M.paleta_png(["art_rejeitados/galinheiro_c3.png"], ".pl_tmp/x.png"); levantou = False
    except ValueError:
        levantou = True
    try:
        M.paleta_familia(["art_rejeitados/teo_b_reamostrado_eliminatorio/Idle_rotations_south.png"]); levantou2 = False
    except ValueError:
        levantou2 = True
check("paleta: paleta_png/paleta_familia recusam ativos reprovados (galinheiro, Teo)", levantou and levantou2)
with ambiente(paleta_construcao=True) as (T, _), mudo():
    prot = "godot/art/characters/fazendeira_b/Idle_rotations_south.png"
    outro = "godot/art/characters/fazendeira_b/Idle_rotations_north.png"
    corpo = {"description": M.ESTILO["construcao"] + "x", "image_size": {"width": 40, "height": 40}, "outline": M.OUTLINE, "isometric": False,
             "color_image": M.b64(prot)}
    e_ok = M.validar("/create-image-bitforge", corpo, "construcao", {"/color_image": prot})
    e_hash = M.validar("/create-image-bitforge", corpo, "construcao", {"/color_image": outro})
    e_sem = M.validar("/create-image-bitforge", corpo, "construcao", {})
    e_sd = M.validar("/create-image-bitforge", corpo, "construcao", {"/color_image": "referencias/stardew_valley/coop.png"})
check("origem: declarada e conferida por sha256 passa", e_ok == [], e_ok)
check("origem: bytes enviados != arquivo declarado reprova (hash)", any("sha256" in x for x in e_hash), e_hash)
check("origem: imagem do corpo SEM origem declarada reprova", any("sem origem" in x for x in e_sem), e_sem)
check("origem: pasta Stardew barrada", any("Stardew" in x for x in e_sd), e_sd)

# ============================================================================================ 8) personagem (zip simulado): tudo-ou-nada e preservacao
def zip_de(imgs):
    b = io.BytesIO()
    with zipfile.ZipFile(b, "w") as z:
        for n, d in imgs.items():
            z.writestr(n, d)
    return b.getvalue()


ROT = {f"rotations/{d}.png": (PROTA / f"Idle_rotations_{d}.png").read_bytes() for d in ("south", "north", "east", "west")}
with ambiente() as (T, api), mudo():
    api.zip = zip_de(ROT)
    r = pl_fluxo.personagem("scratch", "novo_c", ["shy slim young man fisherman"])
    d = T / "art_candidatos/novo_c"
    m = {k: v for k, v in manifesto(T).items() if k.startswith("candidatos/novo_c")}
    n_png, tem_json = len(list(d.glob("*.png"))), (d / "character.json").exists()
check("personagem: zip aprovado publica a pasta e registra todas as imagens", r.get("ok") and n_png == 4 and len(m) == 4 and tem_json, (r, m.keys(), n_png))
check("personagem: TODO quadro registrado tem job e ledger_id (entrada unica do ledger nao e mapa por arquivo; CI barrou isso no MM07)",
      all(v.get("pixellab_job") and v.get("ledger_id") and v.get("cost") is not None for v in m.values()), {k: (v.get("pixellab_job"), v.get("ledger_id")) for k, v in m.items()})
with ambiente() as (T, api), mudo():
    teo = (REAL / "art_rejeitados/teo_b_reamostrado_eliminatorio/Idle_rotations_south.png").read_bytes()
    ruim = dict(ROT); ruim["rotations/east.png"] = teo
    api.zip = zip_de(ruim)
    ativa = T / "art_candidatos/novo_c"; ativa.mkdir(parents=True); (ativa / "aprovado.png").write_bytes(b"ANTERIOR")
    r = pl_fluxo.personagem("scratch", "novo_c", ["shy slim young man fisherman"])
    m = manifesto(T); snap = snapshot(ativa)
check("personagem: 1 imagem ruim (Teo atual: contorno preto/escala) reprova o conjunto e a pasta ativa fica intacta", not r.get("ok") and snap == {"aprovado.png": hashlib.sha256(b"ANTERIOR").hexdigest()} and
      len(m) == 4 and all(v["status"] == "rejeitado" for v in m.values()), (r, snap, len(m)))
check("personagem: quadros REJEITADOS tambem levam job e ledger_id (procedencia/custo nao se perdem)",
      all(v.get("pixellab_job") and v.get("ledger_id") for v in m.values()), {k: (v.get("pixellab_job"), v.get("ledger_id")) for k, v in m.items()})

# candidato incompleto fica fora do jogo; promover exige 8 giros + caminhada e reescreve o manifesto
with ambiente() as (T, api), mudo():
    api.zip = zip_de({f"rotations/{d}.png": (PROTA / f"Idle_rotations_{d}.png").read_bytes() for d in pl_fluxo.DIRS8})
    r = pl_fluxo.personagem("scratch", "novo_p", ["shy slim young man fisherman"])
    sem_caminhada = pl_fluxo.promover("novo_p")
    no_jogo = (T / "godot/art/characters/novo_p").exists()
    fica = (T / "art_candidatos/novo_p").exists()                   # medir DENTRO do contexto: a pasta temporaria some ao sair
    man0 = manifesto(T)
    novo_man, nmov = pl_fluxo.reescrever_manifesto({k: v for k, v in man0.items()}, "novo_p")
check("candidato com 8 giros mas SEM caminhada: promover recusa e nada vai para godot/art (nem para o APK)", r.get("ok") and not sem_caminhada["ok"] and "caminhada" in sem_caminhada["motivo"] and not no_jogo and fica, (r.get("ok"), sem_caminhada, no_jogo, fica))
check("reescrever_manifesto: ids candidatos/ -> characters/ e file -> godot/art/characters, so do personagem pedido",
      nmov == 8 and all(k.startswith("characters/novo_p/") and v["file"].startswith("godot/art/characters/novo_p/") for k, v in novo_man.items() if "novo_p" in k) and len(novo_man) == len(man0), (nmov, list(novo_man)[:2]))
# unir direcoes geradas em chamadas separadas (a publicacao nunca sobrescreve): merge sem colisao, manifesto coerente
with ambiente() as (T, api), mudo():
    personagem_fake(T, "novo")
    r1 = pl_fluxo.animar("novo", "walk", ["south"]); r2 = pl_fluxo.animar("novo", "walk", ["north", "east"])
    d0 = T / "godot/art/characters/novo"
    extras0 = [x.name for x in d0.glob("anim_walk__*")]
    u = pl_fluxo.unir_animacao("novo", "walk")
    nomes = sorted(x.name for x in (d0 / "anim_walk").glob("*.png")); extras1 = [x.name for x in d0.glob("anim_walk__*")]
    m = manifesto(T)
    ok_man = all((T / v["file"]).exists() for k, v in m.items() if k.startswith("characters/novo/anim_walk/")) and not any("__" in k for k in m)
    u2 = pl_fluxo.unir_animacao("novo", "walk")
check("unir_animacao: south + north/east viram anim_walk/ com 24 quadros; pasta com sufixo some; manifesto aponta para arquivos existentes; segunda uniao = nada a unir",
      r1.get("ok") and r2.get("ok") and len(extras0) == 1 and u["ok"] and u["movidos"] == 16 and len(nomes) == 24 and not extras1 and ok_man and not u2["ok"], (r1.get("ok"), r2.get("ok"), extras0, u, len(nomes), extras1, ok_man))
# aposentar personagem (preserva em art_rejeitados, manifesto 'rejeitado') + promover(como=) com outro id
with ambiente() as (T, api), mudo():
    api.zip = zip_de({f"rotations/{d}.png": (PROTA / f"Idle_rotations_{d}.png").read_bytes() for d in pl_fluxo.DIRS8})
    pl_fluxo.personagem("scratch", "velho", ["old guy"])
    pl_fluxo.animar("velho", "walk", ["south"])
    shutil.move(str(T / "art_candidatos/velho"), str(T / "godot/art/characters/velho"))       # simula personagem ja no jogo
    man = json.loads((T / "godot/art/MANIFEST.json").read_text())
    man["assets"] = {k.replace("candidatos/velho/", "characters/velho/"): dict(v, file=v["file"].replace("art_candidatos/velho/", "godot/art/characters/velho/")) for k, v in man["assets"].items()}
    (T / "godot/art/MANIFEST.json").write_text(json.dumps(man))
    a1 = pl_fluxo.aposentar_personagem("velho", "velho_aposentado", "teste")
    a2 = pl_fluxo.aposentar_personagem("velho", "velho_aposentado", "teste")
    mm = manifesto(T)
    fora = not (T / "godot/art/characters/velho").exists(); dentro = any((T / "art_rejeitados/velho_aposentado").rglob("*.png"))
    rej = [v for k, v in mm.items() if k.startswith("rejeitados/velho_aposentado/")]
    ok_rej = bool(rej) and all(v["status"] == "rejeitado" and (T / v["file"]).exists() and "APOSENTADO" in v["note"] for v in rej)
check("aposentar_personagem: sai do jogo/APK, fica preservado em art_rejeitados, manifesto 'rejeitado' aponta para arquivos existentes; repetir nao sobrescreve",
      a1["ok"] and not a2["ok"] and fora and dentro and ok_rej, (a1, a2, fora, dentro, len(rej)))
novo_man, nm = pl_fluxo.reescrever_manifesto({"candidatos/x/anim_walk/south_00": {"file": "art_candidatos/x/anim_walk/south_00.png"}}, "x", "teo")
check("reescrever_manifesto(como=): promocao com outro id de pasta (x -> teo)", list(novo_man) == ["characters/teo/anim_walk/south_00"] and novo_man["characters/teo/anim_walk/south_00"]["file"] == "godot/art/characters/teo/anim_walk/south_00.png", novo_man)
# mover_ativo: candidato -> jogo e ativo antigo -> art_rejeitados, com manifesto coerente e sem sobrescrever
with ambiente(paleta_construcao=True) as (T, api), mudo():
    api.sprite = sprite_bom()
    pl_fluxo.sprite("ret_x", 40, 40, "construcao", "galinheiro", "retrato x", destino="art_candidatos/retratos")
    (T / "godot/art/sprites").mkdir(parents=True, exist_ok=True); (T / "godot/art/sprites/ret_a.png").write_bytes(b"ANTIGO")
    m0 = manifesto(T)
    r1 = pl_fluxo.mover_ativo("art_candidatos/retratos/ret_x.png", "godot/art/sprites/ret_b.png")
    r2 = pl_fluxo.mover_ativo("godot/art/sprites/ret_a.png", "art_rejeitados/ret_a.png", status="rejeitado", nota="inferior")
    r3 = pl_fluxo.mover_ativo("art_candidatos/retratos/ret_x.png", "godot/art/sprites/ret_b.png")
    mm = manifesto(T); st_ok = mm["sprites/ret_b"]["status"]; f_ok = mm["sprites/ret_b"]["file"]; ex_rej = (T / "art_rejeitados/ret_a.png").exists(); sumiu = not (T / "godot/art/sprites/ret_a.png").exists()
check("mover_ativo: candidato vai ao jogo (manifesto: id sprites/ret_b, file novo, ainda 'candidato'); antigo vai a art_rejeitados; repetir nao sobrescreve",
      "candidatos/retratos/ret_x" in m0 and r1["ok"] and r1["id"] == "sprites/ret_b" and mm["sprites/ret_b"]["file"] == "godot/art/sprites/ret_b.png" and mm["sprites/ret_b"]["status"] == "candidato"
      and r2["ok"] and not r3["ok"] and "candidatos/retratos/ret_x" not in mm and ex_rej and sumiu, (st_ok, f_ok, ex_rej, r1, r2, r3, list(mm)))
# ============================================================================================ 9) template 'walking' e custos
with ambiente() as (T, _), mudo():
    base = {"character_id": str(uuid.uuid4()), "mode": "template", "animation_name": "walk", "directions": ["south"], "template_animation_id": "walking",
            "color_image": M.b64("godot/art/characters/fazendeira_b/Idle_rotations_south.png"), "force_colors": True, "outline": M.OUTLINE}
    org = {"/color_image": ["godot/art/characters/fazendeira_b/Idle_rotations_south.png"]}
    e_t = M.validar("/characters/animations", base, "personagem", org)
    v3 = {"character_id": base["character_id"], "mode": "v3", "animation_name": "walk", "directions": ["south"], "template_action": "walking", "target_palette": M.target_palette()}
    e_v3 = M.validar("/characters/animations", v3, "personagem")
    e_mix = M.validar("/characters/animations", dict(v3, action_description="walk"), "personagem")
    e_run = M.validar("/characters/animations", dict(v3, template_action="punch"), "personagem")
    e_pal = M.validar("/characters/animations", dict(v3, target_palette={"colors": ["#ff00ff", "#00ff00"], "max_colors": 2}), "personagem")
check("template: id 'walking' NAO confirmado e barrado (lista truncada no OpenAPI)", any("NAO confirmado" in x for x in e_t), e_t)
check("template: template_action='walking' + mode v3 + paleta passa no validador", e_v3 == [], e_v3)
check("template: template_action com action_description / acao fora do enum v3 / paleta alheia = barrados", any("AUSENTE" in x for x in e_mix) and any("nao existe em mode='v3'" in x for x in e_run) and
      any("fora da paleta" in x for x in e_pal), (e_mix, e_run, e_pal))
obs = M.custos_observados(LEDGER_REAL)
reais = [float(e["actual"]) for e in LEDGER_REAL["entries"] if e["endpoint"] == "/characters/animations" and e.get("status") == "settled"]
check("custos: animar_v3 (sem enhance) cobre o maximo OBSERVADO sem enhance; animar_v3_enhance cobre o com enhance",
      M.custo("animar_v3") >= max(x for x in reais if x <= 1.0) and M.custo("animar_v3_enhance") >= max(reais) and M.custo("personagem_zero32") >= obs["/create-character-v3"][1], (reais[:3], obs))
check("custos: caminhada real = 1.0/direcao (nao 2.0); 34 chamadas observadas", max(reais) <= 1.05 and len(reais) >= 34, obs["/characters/animations"])
_fonte_bf = M.CUSTOS["bitforge"]["fonte"]
M.CUSTOS["bitforge"]["fonte"] = "nao_verificado"  # simula endpoint ainda nao calibrado (o real passou a OBSERVADO em MM08)
try:
    with ambiente(paleta_construcao=True, nao_verificado=False) as (T, api), mudo():
        r = pl_fluxo.sprite("coop_ok", 40, 40, "construcao", "galinheiro", "coop", motor="bitforge")
        n = len(api.chamadas)
finally:
    M.CUSTOS["bitforge"]["fonte"] = _fonte_bf
check("custos: endpoint com custo NAO verificado exige confirmacao explicita; sem ela nada e pago", not r.get("ok") and n == 0, (r, n))
check("custos: bitforge OBSERVADO 1.0 (MM08, D_galinheiro_f5) = fonte ledger", M.CUSTOS["bitforge"]["fonte"] == "ledger" and M.custo("bitforge") == 1.0, M.CUSTOS["bitforge"])
check("custos: create-character-state passou a custo OBSERVADO 10.0 (MM07), nao a estimativa 2.0", M.custo("estado_personagem") >= 10.0 and M.CUSTOS["estado_personagem"]["fonte"] == "ledger", M.CUSTOS["estado_personagem"])

# so_estado: o zip do state traz a linhagem da base; so o estado novo e do personagem (MM07, Teo D)
DIR8 = pl_fluxo.DIRS8
zip_state = {f"teo_x_rotations_{d}.png": (PROTA / f"Idle_rotations_{d}.png").read_bytes() for d in DIR8}
zip_state.update({f"Idle_rotations_{d}.png": b"BASE" for d in DIR8})
zip_state["Idle_animations_walk_south_frame_000.png"] = b"BASE"
so = pl_fluxo.so_estado(zip_state, "teo_x")
check("state: so os 8 giros do estado novo sao do personagem (sobras da base descartadas)", sorted(so) == sorted(f"Idle_rotations_{d}.png" for d in DIR8) and b"BASE" not in so.values(), sorted(so))
try:
    pl_fluxo.so_estado({k: v for k, v in zip_state.items() if "north-west" not in k or not k.startswith("teo_x")}, "teo_x"); falhou = False
except SystemExit:
    falhou = True
check("state: estado sem os 8 giros nao publica nada", falhou)

# ============================================================================================ 10) orçamento real, calibração única e interrupção
def ajustar_ledger(T, mudar):
    l = ledger(T)
    mudar(l)
    pl.save_ledger(l)

# Os testes de orcamento simulam um endpoint ainda NAO calibrado; o bitforge real ja e OBSERVADO (MM08), entao simulamos so aqui.
_fonte_bf2 = M.CUSTOS["bitforge"]["fonte"]; M.CUSTOS["bitforge"]["fonte"] = "nao_verificado"

def pedido_teste(id, categoria="galinheiro"):
    b = {"description": M.ESTILO["construcao"] + "coop", "image_size": {"width": 40, "height": 40},
         "outline": M.OUTLINE, "isometric": False, "color_image": M.b64("godot/art/characters/fazendeira_b/Idle_rotations_south.png")}
    return pl.paid(id, "B", categoria, 1.0, "/create-image-bitforge", b, familia="construcao",
                   origens={"/color_image": "godot/art/characters/fazendeira_b/Idle_rotations_south.png"}, custo_chave="bitforge")

with ambiente(paleta_construcao=True) as (T, api), mudo():
    ajustar_ledger(T, lambda l: l["lots"]["B"].pop("calibracoes"))
    r = pedido_teste("B_sem_reserva")
    n = len(api.chamadas)
check("orcamento: flag PL_CUSTO_NAO_VERIFICADO sozinha nao libera chamada", not r[0] and n == 0)

with ambiente(paleta_construcao=True) as (T, api), mudo():
    ajustar_ledger(T, lambda l: l["lots"]["B"]["categories"].update({"galinheiro": 3.0}))
    r = pedido_teste("B_reserva_cara")
    n = len(api.chamadas)
check("orcamento: reserva de calibracao 5 bloqueada por categoria 3 mesmo com estimativa 1", not r[0] and n == 0)

with ambiente(paleta_construcao=True) as (T, api), mudo():
    api.sprite = sprite_bom()
    r = pedido_teste("B_calibracao")
    r2 = pedido_teste("B_calibracao2")
    l = ledger(T)
    n = len([c for c in api.chamadas if c[0] == "POST"])
check("orcamento: calibra uma unica chamada, reserva 5 e liquida custo real 1", r[0] and not r2[0] and n == 1 and l["entries"][0]["estimate"] == 5.0 and l["entries"][0]["actual"] == 1.0)

with ambiente(paleta_construcao=True) as (T, api), mudo():
    api.sprite = sprite_bom()
    api.custo = 10.0
    r = pedido_teste("B_surpresa")
    r2 = pedido_teste("B_depois_incidente")
    l = ledger(T)
    n = len([c for c in api.chamadas if c[0] == "POST"])
check("orcamento: cobra 10 inesperadamente, preserva resultado/ledger e trava todas as chamadas seguintes", r[0] and not r2[0] and n == 1 and l["entries"][0]["actual"] == 10.0 and l["lots"]["B"]["encerrado"] and l["bloqueio_financeiro"]["entry_id"] == "B_surpresa")

with ambiente(paleta_construcao=True) as (T, api), mudo():
    ajustar_ledger(T, lambda l: l["lots"]["B"].update({"encerrado": True}))
    r = pedido_teste("B_encerrado")
    n = len(api.chamadas)
check("orcamento: lote encerrado nao reabre pelo saldo restante", not r[0] and n == 0)

with ambiente(paleta_construcao=True) as (T, api), mudo():
    r = pedido_teste("B_sem_categoria", "nao_autorizada")
    n = len(api.chamadas)
check("orcamento: categoria nao listada nao contorna o teto", not r[0] and n == 0)

with ambiente(paleta_construcao=True) as (T, api), mudo():
    ajustar_ledger(T, lambda l: l["entries"].append({"id": "pendente", "status": "submitted", "lot": "A", "estimate": 1, "category": "personagem"}))
    r = pedido_teste("B_com_pendencia")
    n = len(api.chamadas)
check("orcamento: job pendente de qualquer lote bloqueia nova cobranca", not r[0] and n == 0)

with ambiente(paleta_construcao=True) as (T, api), mudo():
    lock = pl.LEDGER.with_name(pl.LEDGER.name + ".paid.lock")
    lock.write_text("outro processo")
    r = pedido_teste("B_paralela")
    n = len(api.chamadas)
    fica = lock.exists()
check("orcamento: lock interprocesso impede POST concorrente e nao apaga lock alheio", not r[0] and n == 0 and fica)


# ---- MM08: pixflux + paleta autoral EXPERIMENTAL (nao aprova nada)
with ambiente() as (T, api), mudo():
    (T / "tools/paletas").mkdir(parents=True); shutil.copy(REAL / "tools/paletas/arquitetura_autoral_v1.png", T / "tools/paletas/arquitetura_autoral_v1.png")
    reg = json.loads((T / "tools/ativos_referencia.json").read_text())
    reg["paletas"]["construcao"] = ["tools/paletas/arquitetura_autoral_v1.png"]
    reg["paletas_autorais"]["arquitetura"]["status"] = "experimental_autorizada"
    (T / "tools/ativos_referencia.json").write_text(json.dumps(reg))
    pal = np.array(Image.open(T / "tools/paletas/arquitetura_autoral_v1.png").convert("RGBA"))[0]
    a = np.zeros((40, 40, 4), np.uint8)
    for yy in range(8, 40):
        for xx in range(4, 36):
            a[yy, xx] = pal[(xx // 4 + yy // 4) % len(pal)]
    api.sprite = png(Image.fromarray(a))
    r_sem = pl_fluxo.sprite("arq_x", 40, 40, "construcao", "galinheiro", "coop")
    ref_ok, _ = M.referencia_status("tools/paletas/arquitetura_autoral_v1.png")
    r_style = pl_fluxo.sprite("arq_y", 40, 40, "construcao", "galinheiro", "coop", init_ref="tools/paletas/arquitetura_autoral_v1.png")
    reg["paletas_autorais"]["arquitetura"]["status"] = "proposta"
    (T / "tools/ativos_referencia.json").write_text(json.dumps(reg))
    r_prop = pl_fluxo.sprite("arq_z", 40, 40, "construcao", "galinheiro", "coop")
    chamadas = [c for c in api.chamadas if c[0] == "POST"]
    m = manifesto(T)
check("MM08 experimental: pixflux pago UMA vez com paleta autoral em color_image; resultado e CANDIDATO (nao aprovado); paleta nao e referencia aprovada nem serve de init; status 'proposta' bloqueia",
      r_sem.get("ok") and chamadas == [("POST", "/create-image-pixflux")] and m["sprites/arq_x"]["status"] == "candidato" and not ref_ok
      and r_style.get("bloqueado") == "referencia_nao_aprovada" and not r_prop.get("ok"), (r_sem, chamadas, r_style, r_prop))

M.CUSTOS["bitforge"]["fonte"] = _fonte_bf2

# ============================================================================================ MM14) normaliza_canvas: so translacao, recupera canvas deslocado, nunca esconde defeito
def _fig(canvas, base_y, cx):
    im = Image.new("RGBA", canvas, (0, 0, 0, 0)); im.paste(Image.new("RGBA", (12, 28), (200, 80, 60, 255)), (cx - 6, base_y - 28)); return png(im)
orig = [_fig((48, 48), 44 + (i % 2), 24) for i in range(8)]
nov = pl_fluxo.normaliza_canvas(orig, (40, 40), (33, 35))
tam = {Image.open(io.BytesIO(b)).size for b in nov}
check("normaliza_canvas: canvas 48 vira 40x40 por translacao", tam == {(40, 40)}, tam)
px_a = sum(int((np.array(Image.open(io.BytesIO(b)).convert("RGBA"))[..., 3] > 0).sum()) for b in orig)
px_b = sum(int((np.array(Image.open(io.BytesIO(b)).convert("RGBA"))[..., 3] > 0).sum()) for b in nov)
check("normaliza_canvas: nenhum pixel criado/removido/escalado", px_a == px_b, (px_a, px_b))
gigante = [png(Image.new("RGBA", (80, 80), (200, 80, 60, 255))) for _ in range(8)]
check("normaliza_canvas: figura que nao cabe devolve os originais (defeito nao e escondido)", pl_fluxo.normaliza_canvas(gigante, (40, 40), (33, 35)) == gigante)

print("FLUXO_API_OK" if not fails else f"FLUXO_API_FALHAS {fails}")
sys.exit(1 if fails else 0)
