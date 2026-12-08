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
check("plano galinheiro (bitforge, isometric=false, paleta forcada)", "DRY-RUN" in o and '"isometric": false' in o and "color_image" in o, o)
rc, o = dry(["tools/gen_anim.py", "teo", "walk", "south"])
check("plano caminhada por template com paleta forcada", "DRY-RUN" in o and "force_colors" in o, o)
check("dry-run nao grava resposta crua nem ledger", not os.path.exists("godot/art/_respostas/B_char_teo_c.json"))
led = json.load(open("ledger/pixellab_ledger.json"))
check("nenhuma entrada de teo_c/teo_d/galinheiro_e no ledger", not any(e["id"] in ("B_char_teo_c", "B_char_teo_d", "B_galinheiro_e") for e in led["entries"]))
bad = {"description": "x", "image_size": {"width": 200, "height": 200}, "outline": "single color black outline", "isometric": True, "color_image": M.b64("godot/art/sprites/galinheiro_c3.png")}
e = M.validar("/create-image-bitforge", bad, "construcao", {"/color_image": "referencias/stardew_valley/coop.png"})
check("bitforge com preto/isometrico/Stardew barrado", len(e) >= 3, e)
sys.exit(1 if fails else 0)
