"""Regressao do metodo de geracao (sem rede, sem creditos): o corpo ANTIGO do gen_char (causa raiz) e barrado, os planos novos passam, o dry-run nunca chama a API,
o verificador reprova o Teo atual (contorno preto) e aprova a protagonista, e nenhuma imagem de Stardew passa. python tools/test_metodo.py"""
import os, subprocess, sys, json
sys.path.insert(0, "tools")
import pl_metodo as M
M._selftest()
env = {k: v for k, v in os.environ.items() if k != "PL_GO"}
def dry(args):
    r = subprocess.run([sys.executable] + args, capture_output=True, text=True, env=env)
    return r.returncode, r.stdout + r.stderr
fails = 0
def check(nome, cond, info=""):
    global fails
    print(("OK   " if cond else "FAIL ") + nome, "" if cond else info)
    fails += 0 if cond else 1
rc, o = dry(["tools/gen_char.py", "state", "teo_c", "fazendeira_b", "shy slim young man fisherman with a folded beanie"])
check("plano Teo via estado: dry-run validado", "DRY-RUN" in o and "validado" in o and rc == 0, o)
rc, o = dry(["tools/gen_char.py", "scratch", "teo_d", "shy slim young man fisherman"])
check("plano Teo do zero 32x32 com contorno seletivo", "DRY-RUN" in o and "selective outline" in o, o)
rc, o = dry(["tools/gen_sprite.py", "galinheiro_e", "96", "109", "construcao", "galinheiro", "small chicken coop"])
check("PixFlux recusa o lado 109 ímpar sem débito", rc != 0 and "lados pares" in o, o)
rc, o = dry(["tools/gen_sprite.py", "galinheiro_e", "96", "110", "construcao", "galinheiro", "small chicken coop"])
check("galinheiro: com a paleta autoral EXPERIMENTAL o dry-run valida (pixflux, color_image forcado, nada e pago); sem lote autorizado nao ha pagamento",
      "DRY-RUN" in o and "/create-image-pixflux" in o and rc == 0, o)
# MM17: nenhuma restricao explicita pode desaparecer antes da geracao.
for opt in ({"NEGATIVO": "isometric, diamond"}, {"SHADING": "detailed shading"}):
    ev = dict(env, MOTOR="pixen", **opt)
    r = subprocess.run([sys.executable, "tools/gen_sprite.py", "teste_pixen_controle", "128", "128", "construcao", "arquitetura", "front facing farmhouse"], capture_output=True, text=True, env=ev)
    msg = r.stdout + r.stderr
    check("pixen recusa controle nao suportado: " + str(opt), r.returncode == 2 and "pixen nao aceita" in msg and "DRY-RUN" not in msg, msg)
for motor in ("pixflux", "bitforge"):
    ev = dict(env, MOTOR=motor, VIEW="side", NEGATIVO="isometric, diamond")
    r = subprocess.run([sys.executable, "tools/gen_sprite.py", "teste_fachada_controle", "96", "104", "construcao", "arquitetura", "long front facing farmhouse"], capture_output=True, text=True, env=ev)
    msg = r.stdout + r.stderr
    check(motor + " preserva o controle negativo no pedido", r.returncode == 0 and "DRY-RUN" in msg and '"negative_description": "isometric, diamond"' in msg, msg)
check("bitforge ja possui custo observado, nao requer nova calibracao da mesma faixa", M.custo_verificado("bitforge") and M.custo("bitforge") == 1.0)
import relatorio_producao as RP
check("relatorio de orcamento: falhas sem custo, reservas e gastos reais", RP.selftest())
rc, o = dry(["tools/gen_anim.py", "teo", "walk", "south"])
check("plano caminhada: v3 + template_action=walking (enum oficial) + paleta forcada da acao, sem template_animation_id nao confirmado",
      "DRY-RUN" in o and '"template_action": "walking"' in o and "target_palette" in o and "template_animation_id" not in o, o)
check("walk com template_action nao envia keep_first_frame (422 real MM08)", "keep_first_frame" not in o.split("corpo validado:")[-1] if "corpo validado:" in o else False, o[-400:])
rc, o = dry(["tools/gen_sprite.py", "x_ref", "96", "109", "construcao", "galinheiro", "coop"])
env_ref = dict(env, STYLE_REF="art_rejeitados/galinheiro_c3.png", PALETA="godot/art/characters/fazendeira_b/Idle_rotations_south.png")
r = subprocess.run([sys.executable, "tools/gen_sprite.py", "x_ref", "96", "109", "construcao", "galinheiro", "coop"], capture_output=True, text=True, env=env_ref)
check("galinheiro_c3 (reprovado) nao serve de style_image", r.returncode == 2 and "REPROVADO" in r.stdout + r.stderr or "BLOQUEADO" in r.stdout + r.stderr, r.stdout + r.stderr)
check("dry-run nao grava resposta crua nem ledger", not os.path.exists("godot/art/_respostas/B_char_teo_c.json"))
led = json.load(open("ledger/pixellab_ledger.json"))
check("nenhuma entrada de teo_c/teo_d/galinheiro_e no ledger", not any(e["id"] in ("B_char_teo_c", "B_char_teo_d", "B_galinheiro_e") for e in led["entries"]))
bad = {"description": "x", "image_size": {"width": 200, "height": 200}, "outline": "single color black outline", "isometric": True, "color_image": M.b64("art_rejeitados/galinheiro_c3.png")}
e = M.validar("/create-image-bitforge", bad, "construcao", {"/color_image": "referencias/stardew_valley/coop.png"})
check("bitforge com isometrico/Stardew barrado (e preto barrado fora de construcao)", len(e) >= 2 and not any("outline" in x for x in e), e)
e_p = M.validar("/create-image-pixflux", dict(bad, isometric=False), "personagem", {})
check("MM08-B: contorno preto unico so e aceito para construcao (casa_d); personagem continua exigindo selective", any("outline" in x for x in e_p) and not any("outline" in x for x in M.validar("/create-image-pixflux", dict(bad, isometric=False), "construcao", {})), e_p)
st = {"character_id": "x", "edit_description": "y", "state_name": "z", "no_background": True, "use_color_palette_from_reference": True, "target_palette": M.target_palette()}
check("state com target_palette.colors + use_color_palette_from_reference barrado (422 real da API, MM07)", any("422" in x for x in M.validar("/create-character-state", st, "personagem")), M.validar("/create-character-state", st, "personagem"))
st.pop("use_color_palette_from_reference")
check("state so com paleta forcada passa na validacao de corpo", not any("422" in x for x in M.validar("/create-character-state", st, "personagem")))

# ---- paleta autoral de arquitetura (MM07): proposta, gate de validacao do Yan, nao-copia
import hashlib, shutil, tempfile
from pathlib import Path
import paleta_arquitetura as PA
doc = json.load(open("Obsidian/paleta_arquitetura_proposta.json"))
atv = json.load(open("tools/ativos_referencia.json"))
check("paleta de arquitetura: proposta com status 'proposta', sem validador, PNG com o sha registrado",
      doc["status"] in ("proposta", "experimental_autorizada") and doc["validada_por"] is None and hashlib.sha256(open(PA.SAIDA_PNG, "rb").read()).hexdigest() == doc["sha256"], doc["status"])
check("paleta de arquitetura: <=64 cores, contorno nunca preto, verificacao automatica sem falhas",
      len(doc["cores"]) <= 64 and PA.verificar(doc["cores"])[0] == [], PA.verificar(doc["cores"])[0])
check("paleta de arquitetura em uso EXPERIMENTAL (MM08): libera so como fonte de cores; NAO entra em aprovados; resultados seguem candidatos",
      atv["paletas"]["construcao"] == [PA.SAIDA_PNG] and atv["paletas_autorais"]["arquitetura"]["status"] in ("experimental_autorizada", "validada_yan")
      and PA.SAIDA_PNG not in (atv["aprovados"] if isinstance(atv["aprovados"], list) else list(atv["aprovados"])) and not M.referencia_status(PA.SAIDA_PNG)[0]
      and M.paleta_autoral_permitida(PA.SAIDA_PNG), atv["paletas"])
tmp = Path(tempfile.mkdtemp())
for rel in (PA.SAIDA_PNG, PA.SAIDA_JSON, "tools/ativos_referencia.json"):
    (tmp / rel).parent.mkdir(parents=True, exist_ok=True); shutil.copy(rel, tmp / rel)
raiz0 = PA.ROOT
try:
    PA.ROOT = tmp
    (tmp / PA.SAIDA_PNG).write_bytes((tmp / PA.SAIDA_PNG).read_bytes() + b"x")      # adulterado depois da proposta
    try:
        PA.validar_yan("Yan"); adulterada = False
    except SystemExit:
        adulterada = True
    shutil.copy(PA.SAIDA_PNG if False else raiz0 / PA.SAIDA_PNG, tmp / PA.SAIDA_PNG)
    PA.validar_yan("Yan")
    a2 = json.load(open(tmp / "tools/ativos_referencia.json")); d2 = json.load(open(tmp / PA.SAIDA_JSON))
finally:
    PA.ROOT = raiz0
check("validacao do Yan: PNG adulterado apos a proposta e recusado; PNG intacto libera paletas.construcao e registra o validador",
      adulterada and a2["paletas"]["construcao"] == [PA.SAIDA_PNG] and d2["status"] == "validada_yan" and d2["validada_por"] == "Yan", (adulterada, a2["paletas"]))
check("o teste nao alterou o repositorio real: paleta segue EXPERIMENTAL (nunca validada_yan por teste)", json.load(open("tools/ativos_referencia.json"))["paletas_autorais"]["arquitetura"]["status"] == "experimental_autorizada")
# MM10: /create-tileset entra no schema sincronizado; terreno continuo e lineless, mas o contorno preto segue proibido
corpo_ts = {"lower_description": "meadow grass", "upper_description": "tall grass", "tile_size": {"width": 16, "height": 16}, "mode": "standard",
            "view": "high top-down", "transition_size": 0.0, "outline": "lineless", "shading": "basic shading"}
check("tileset de terreno lineless valida no schema sincronizado", M.validar("/create-tileset", corpo_ts, familia="terreno") == [], M.validar("/create-tileset", corpo_ts, familia="terreno"))
check("tileset com contorno preto e barrado", any("outline" in e for e in M.validar("/create-tileset", dict(corpo_ts, outline="single color black outline"), familia="terreno")))
check("lineless continua proibido fora do tileset (personagem)", any("outline" in e for e in M.validar("/create-image-pixflux", {"description": "x", "image_size": {"width": 32, "height": 32}, "outline": "lineless"}, familia="objeto")))
# MM17 | autorização expressa de Yan, sem promover candidatos.
casa = "godot/art/sprites/interior_casa_d.png"
lucia = "godot/art/characters/lucia/Idle_rotations_south.png"
ctx_c = M.contexto_geracao("H1_fachada_casad_p1", "H1", "arquitetura", "/create-image-bitforge", "construcao")
ctx_l = M.contexto_geracao("H1_retrato_lucia_b", "H1", "personagens", "/create-image-pixflux", "retrato")
check("casa_d: referencia restrita para fachada, sem aprovacao global",
      not M.referencia_status(casa)[0] and M.origem_status("/style_image", casa, ctx_c)[0]
      and M.origem_status("/color_image", casa, ctx_c)[0] and not M.origem_status("/init_image", casa, ctx_c)[0])
check("Lucia: referencia restrita para o proprio retrato", not M.referencia_status(lucia)[0] and M.origem_status("/color_image", lucia, ctx_l)[0])
for arq, ctx in ((casa, ctx_c), (lucia, ctx_l)):
    for mudanca in ({"id": "H1_outro"}, {"lote": "B"}, {"familia": "objeto"}, {"categoria": "fauna"}, {"endpoint": "/create-image-pixen"}):
        check("referencia restrita recusa contexto " + str(mudanca), not M.origem_status("/color_image", arq, dict(ctx, **mudanca))[0])
    check("referencia restrita sem contexto ou como init negada", not M.origem_status("/color_image", arq)[0] and not M.origem_status("/init_image", arq, ctx)[0])
    try:
        M.paleta_familia([arq])
        sem_ctx = False
    except ValueError:
        sem_ctx = True
    check("paleta restrita nao vira paleta global", sem_ctx)
for arq, ctx, motor, rid, w, h in ((casa, ctx_c, "bitforge", "fachada_casad_p1", 96, 104), (lucia, ctx_l, "pixflux", "retrato_lucia_b", 64, 64)):
    # Apenas dry-run. Não altera manifesto, saldo nem autoriza custo novo.
    ev = dict(env, LOT=ctx["lote"], MOTOR=motor, PALETA=arq, STYLE_REF=casa if arq == casa else "", INIT_REF="", VIEW="side" if arq == casa else "")
    rr = subprocess.run([sys.executable, "tools/gen_sprite.py", rid, str(w), str(h), ctx["familia"], ctx["categoria"], "front facing wooden farmhouse" if arq == casa else "shopkeeper portrait with glasses and low bun"], capture_output=True, text=True, env=ev)
    if arq == casa:
        check("Bitforge: casa_d 256x192 nao cabe em 96x104; recusa local antes de pagar", rr.returncode == 2 and "style_image: canvas incompativel" in rr.stdout and "DRY-RUN" not in rr.stdout, rr.stdout + rr.stderr)
        ev = dict(ev, MOTOR="pixflux", STYLE_REF="")
        rr = subprocess.run([sys.executable, "tools/gen_sprite.py", rid, str(w), str(h), ctx["familia"], ctx["categoria"], "front facing wooden farmhouse"], capture_output=True, text=True, env=ev)
    check("dry-run paleta restrita autorizada: " + rid, rr.returncode == 0 and "DRY-RUN" in rr.stdout, rr.stdout + rr.stderr)
    corpo = {"description": M.ESTILO[ctx["familia"]] + "test", "image_size": {"width": w, "height": h}, "outline": M.OUTLINE, "isometric": False, "color_image": M.b64(arq)}
    check("PNG inteiro nao pode fingir ser paleta restrita", any("paleta derivada" in e for e in M.validar(ctx["endpoint"], corpo, ctx["familia"], {"/color_image": arq}, contexto=ctx)))
check("trava de interiores preservada", json.load(open("tools/bloqueio_interiores.json"))["ativo"])
# MM17 | 422 real: style 256x192 vs 112x96; init 112x96 vs 104x96.
# Prova positiva com a propria referencia de 32px aprovada, sem pagar.
prot = "godot/art/characters/fazendeira_b/Idle_rotations_south.png"
for endpoint, campo in (("/create-image-bitforge", "style_image"), ("/create-image-pixflux", "init_image")):
    corpo = {"description": M.ESTILO["objeto"] + "test", "image_size": {"width": 32, "height": 32},
             "outline": M.OUTLINE, "isometric": False, "color_image": M.b64(prot), campo: M.b64(prot)}
    origens = {"/color_image": prot, "/" + campo: prot}
    check("canvas correto permitido: " + campo, M.validar(endpoint, corpo, "objeto", origens) == [], M.validar(endpoint, corpo, "objeto", origens))
    maior = dict(corpo, image_size={"width": 64, "height": 32})
    check("canvas divergente recusado: " + campo, any(campo + ": canvas incompativel" in e for e in M.validar(endpoint, maior, "objeto", origens)))
    # Paleta derivada pode ser 1xN: não deve entrar na restrição de canvas.
    p = M.paleta_png([prot], ".pl_tmp/paleta/test_canvas.png")
    cp = dict(corpo, color_image=M.b64(p))
    check("faixa de paleta continua independente do canvas", not M.validar_dimensoes_referencia(endpoint, cp))
    check("bytes invalidos nao estouram o preflight", any("imagem invalida" in e for e in M.validar_dimensoes_referencia(endpoint, dict(corpo, **{campo: {"type": "base64", "base64": "!"}}))))
import check_culturas_ativas as CCA
check("gate de culturas ativas, controles positivo e negativo", CCA.selftest())
sys.exit(1 if fails else 0)
