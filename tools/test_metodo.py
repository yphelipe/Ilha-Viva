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
rc, o = dry(["tools/gen_char.py", "state", "teo_c", "fazendeira_b", "older male farmer with grey hair and a straw hat"])
check("plano Teo via estado: dry-run validado", "DRY-RUN" in o and "validado" in o and rc == 0, o)
rc, o = dry(["tools/gen_char.py", "scratch", "teo_d", "older male farmer"])
check("plano Teo do zero 32x32 com contorno seletivo", "DRY-RUN" in o and "selective outline" in o, o)
rc, o = dry(["tools/gen_sprite.py", "galinheiro_e", "96", "109", "construcao", "galinheiro", "small chicken coop"])
check("galinheiro: BLOQUEADO enquanto nao houver paleta/referencia de construcao APROVADA (nada e pago nem simulado)", "BLOQUEADO" in o and rc == 2 and "paleta" in o, o)
rc, o = dry(["tools/gen_anim.py", "teo", "walk", "south"])
check("plano caminhada: v3 + template_action=walking (enum oficial) + paleta forcada da acao, sem template_animation_id nao confirmado",
      "DRY-RUN" in o and '"template_action": "walking"' in o and "target_palette" in o and "template_animation_id" not in o, o)
rc, o = dry(["tools/gen_sprite.py", "x_ref", "96", "109", "construcao", "galinheiro", "coop"])
env_ref = dict(env, STYLE_REF="godot/art/sprites/galinheiro_c3.png", PALETA="godot/art/characters/fazendeira_b/Idle_rotations_south.png")
r = subprocess.run([sys.executable, "tools/gen_sprite.py", "x_ref", "96", "109", "construcao", "galinheiro", "coop"], capture_output=True, text=True, env=env_ref)
check("galinheiro_c3 (reprovado) nao serve de style_image", r.returncode == 2 and "REPROVADO" in r.stdout + r.stderr or "BLOQUEADO" in r.stdout + r.stderr, r.stdout + r.stderr)
check("dry-run nao grava resposta crua nem ledger", not os.path.exists("godot/art/_respostas/B_char_teo_c.json"))
led = json.load(open("ledger/pixellab_ledger.json"))
check("nenhuma entrada de teo_c/teo_d/galinheiro_e no ledger", not any(e["id"] in ("B_char_teo_c", "B_char_teo_d", "B_galinheiro_e") for e in led["entries"]))
bad = {"description": "x", "image_size": {"width": 200, "height": 200}, "outline": "single color black outline", "isometric": True, "color_image": M.b64("godot/art/sprites/galinheiro_c3.png")}
e = M.validar("/create-image-bitforge", bad, "construcao", {"/color_image": "referencias/stardew_valley/coop.png"})
check("bitforge com preto/isometrico/Stardew barrado", len(e) >= 3, e)
st = {"character_id": "x", "edit_description": "y", "state_name": "z", "no_background": True, "use_color_palette_from_reference": True, "target_palette": M.target_palette()}
check("state com target_palette.colors + use_color_palette_from_reference barrado (422 real da API, MM07)", any("422" in x for x in M.validar("/create-character-state", st, "personagem")), M.validar("/create-character-state", st, "personagem"))
st.pop("use_color_palette_from_reference")
check("state so com paleta forcada passa na validacao de corpo", not any("422" in x for x in M.validar("/create-character-state", st, "personagem")))
sys.exit(1 if fails else 0)
