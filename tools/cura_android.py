"""Segue o mesmo lote no APK. Só os dois retornos para dormir rodam em Godot desktop."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

from quadra_android_g2b import PKG, adb, condicao, esperar, foto

ALVO = "files/save_slot1.json"
RESERVA = "files/reserva_cura.json"
TINA, ARCA, SOL = "vagem_escaldada", "vagem_abafada", "vagem_estendida"


def registrar(msg):
    print(f"::notice title=Cura Android::{msg}", flush=True)


def ler():
    return adb("exec-out", "run-as", PKG, "cat", ALVO)


def instalar(origem):
    tmp = "/data/local/tmp/ilha_viva_cura.json"
    adb("push", origem, tmp)
    try:
        adb("shell", "chmod", "644", tmp)
        adb("shell", "run-as", PKG, "cp", tmp, ALVO)
    finally:
        adb("shell", "rm", tmp)
    condicao(ler() == origem.read_bytes(), "Save divergente na transferência")


def tocar(x=1090, y=460):
    adb("shell", "input", "tap", x, y)
    time.sleep(1.2)


def abrir(act, pasta, nome):
    adb("logcat", "-c")
    adb("shell", "am", "start", "-W", "-n", act)
    esperar("ILHA_VIVA_BOOT_READY|titulo")
    esperar("ILHA_VIVA_BOOT_FRAME")
    time.sleep(5)
    tocar(585, 232)
    time.sleep(8)
    foto(pasta, nome)


def atos(pasta, nome, esperados):
    log = adb("logcat", "-d", "-v", "brief").decode(errors="replace")
    (pasta / (nome + ".log")).write_text(log)
    prefixo = "ILHA_VIVA_BAUNILHA "
    reais = [l.split(prefixo)[1].strip() for l in log.splitlines() if prefixo in l]
    condicao(reais == esperados, f"{nome} ações {reais}, esperado {esperados}")
    foto(pasta, nome)


def pausar(destino, anterior, fase):
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    for _ in range(30):
        time.sleep(1)
        bruto = ler()
        try:
            d = json.loads(bruto)
        except ValueError:
            continue
        if d["minuto"] > anterior["minuto"] and d["dia"] == anterior["dia"]:
            break
    else:
        raise RuntimeError("Sem novo save ao pausar em " + destino.stem)
    adb("shell", "am", "force-stop", PKG)
    destino.write_bytes(bruto)
    st = d["progresso"]["stats"]
    esperado = {fase: d["dia"]} if fase else {}
    achado = {k: st[k] for k in (TINA, ARCA, SOL) if k in st}
    condicao(achado == esperado, f"{destino.stem} lote divergente {achado}")
    inv = anterior["inv"].copy()
    inv["vagem_verde"] = 0
    if not fase:
        inv["baunilha"] = 1
    condicao(d["inv"] == inv and st.get("beneficiou_baunilha", 0) == int(not fase),
             f"{destino.stem} estoque ou contagem divergente {d['inv']}")
    condicao(d["loc"] == anterior["loc"] and d["ouro"] == anterior["ouro"], "Local ou moedas divergentes")
    if fase == ARCA:
        condicao([v // 16 for v in d["pos"]] == [13, 6], "Distante da arca após toque")
    registrar(f"{destino.stem} dia {d['dia']} posição {d['pos']} {achado} baunilha={inv.get('baunilha',0)}")
    return d


def dormir(entrada, saida):
    # O host recebe bytes do slot real, sem reconstruir dados nem avançar o relógio.
    with tempfile.TemporaryDirectory() as casa:
        env = dict(os.environ, CURA_ENTRADA=str(entrada), CURA_SAIDA=str(saida),
                   ROTA_AVATAR="feminino", COSTA_OUT=casa, XDG_DATA_HOME=casa)
        cmd = ["timeout", "175", "xvfb-run", "-a", env["GODOT"], "--path", "godot",
               "--resolution", "1170x540", "--rendering-driver", "opengl3",
               "--audio-driver", "Dummy", "--disable-vsync", "-s", str(Path("tools/noite_cura.gd").resolve())]
        p = subprocess.run(cmd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    saida.with_suffix(".log").write_text(p.stdout)
    condicao(not p.returncode and "NOITE_CURA_OK" in p.stdout and "ERROR:" not in p.stdout,
             f"Noite em desktop {p.returncode} {p.stdout[-430:]}")
    registrar("Godot desktop " + p.stdout.split("NOITE_CURA_OK")[-1].splitlines()[0])


def ensaiar(slot, pasta):
    condicao(os.getenv("GITHUB_ACTIONS") == "true" and
             adb("shell", "getprop", "ro.kernel.qemu").strip() == b"1", "Somente emulador descartável")
    condicao(adb("shell", "settings", "get", "global", "airplane_mode_on").strip() == b"1", "Sem modo avião")
    condicao("ANDROID_ABERTURAS_OK" in (pasta / "aberturas.log").read_text(), "Prólogos incompletos")
    d = json.loads(slot.read_bytes())
    condicao(d["dia"] == 2 and d["loc"] == "cura" and d["facing"] == "cima"
             and d["inv"]["vagem_verde"] == 1 and not d["inv"].get("baunilha")
             and not set(d["progresso"]["stats"]).intersection((TINA, ARCA, SOL)), "Origem fora da tina")
    act = adb("shell", "cmd", "package", "resolve-activity", "--brief", "-a", "android.intent.action.MAIN",
              "-c", "android.intent.category.LAUNCHER", PKG).decode().strip().splitlines()[-1]
    condicao(act.startswith(PKG + "/"), act)
    adb("shell", "am", "force-stop", PKG)
    condicao(Path(RESERVA).name not in adb("exec-out", "run-as", PKG, "ls", "files").decode().splitlines(),
             "Reserva prévia encontrada")
    adb("shell", "run-as", PKG, "mv", ALVO, RESERVA)
    try:
        instalar(slot)
        abrir(act, pasta, "cura_tina")
        tocar()
        esperar("ILHA_VIVA_BAUNILHA escaldar")
        foto(pasta, "cura_fogo")
        tocar(745, 254)
        esperar("ILHA_VIVA_CURA_PARADA (13, 6)")
        atos(pasta, "cura_chegada", ["escaldar"])
        tocar(745, 254)
        esperar("ILHA_VIVA_BAUNILHA abafar")
        tocar()
        atos(pasta, "cura_arca", ["escaldar", "abafar"])
        d = pausar(pasta / "arca.json", d, ARCA)
        # A reabertura não instala outro arquivo, nem mesmo uma cópia.
        abrir(act, pasta, "cura_retomada")
        tocar()
        atos(pasta, "cura_repetir", [])
        anterior = pasta / "retomada.json"
        pausar(anterior, d, ARCA)
        for dia, op, fase in [(3, "estender", SOL), (4, "recolher", None)]:
            origem = pasta / f"amanhecer{dia}.json"
            dormir(anterior, origem)
            d = json.loads(origem.read_bytes())
            condicao(d["dia"] == dia, "Data divergente")
            instalar(origem)
            abrir(act, pasta, f"cura_dia{dia}")
            tocar()
            esperar("ILHA_VIVA_BAUNILHA " + op)
            tocar()
            atos(pasta, "cura_" + op, [op])
            anterior = pasta / (op + ".json")
            d = pausar(anterior, d, fase)
        abrir(act, pasta, "cura_final")
        tocar()
        atos(pasta, "cura_sem_duplicar", [])
        pausar(pasta / "final.json", d, None)
        registrar("CURA_ANDROID_OK uma vagem, duas retomadas e uma baunilha")
    finally:
        adb("shell", "am", "force-stop", PKG)
        adb("shell", "run-as", PKG, "mv", RESERVA, ALVO)


if __name__ == "__main__":
    try:
        ensaiar(Path(sys.argv[1]), Path(sys.argv[2]).resolve())
    except Exception as erro:
        print("::error title=Cura Android::" + " ".join(str(erro).splitlines())[:600])
        raise
