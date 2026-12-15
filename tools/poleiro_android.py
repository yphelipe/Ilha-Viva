"""Dois saves ganhos na rota_pesqueiro. Retomada no próprio Android."""
import json
import os
from pathlib import Path
import sys
import time

from cura_android import ALVO, abrir, instalar, ler
from quadra_android_g2b import PKG, adb, condicao, esperar, foto

RESERVA = "files/reserva_poleiro.json"


def aviso(msg):
    print("::notice title=Poleiro Android::" + msg, flush=True)


def log():
    return adb("logcat", "-d", "-v", "brief").decode(errors="replace")


def visita(act, slots, pasta, avatar):
    origem = slots / (avatar + ".json")
    inicial = json.loads(origem.read_bytes())
    condicao(inicial["loc"] == "aviario" and inicial["dia"] == 8 and inicial["ovos"] == 1, "Ninho inicial")
    condicao(inicial["inv"]["ovo"] == 0 and inicial.get("avatar", "feminino") == avatar, "Slot divergente")
    instalar(origem)
    for i in range(2):
        nome = avatar + ("_coleta" if not i else "_retomada")
        abrir(act, pasta, nome)
        esperar("ILHA_VIVA_CENA aviario ")
        adb("shell", "input tap 1090 460 && input tap 1090 460")
        time.sleep(3)
        foto(pasta, nome + "_apos")
        condicao("SCRIPT ERROR:" not in log(), "Erro Godot " + nome)
        adb("shell", "input", "keyevent", "KEYCODE_HOME")
        for _ in range(30):
            time.sleep(1)
            try:
                dado = json.loads(ler())
            except ValueError:
                continue
            if dado["minuto"] > inicial["minuto"]:
                break
        else:
            raise RuntimeError(nome + " sem save novo")
        adb("shell", "am", "force-stop", PKG)
        (pasta / (nome + ".json")).write_text(json.dumps(dado))
        condicao(dado.get("avatar", "feminino") == avatar, nome + " avatar")
        condicao(all(inicial[k] == dado[k] for k in ("loc", "ouro", "dia", "galinhas")), nome)
        condicao(dado["ovos"] == 0 and dado["inv"]["ovo"] == 1, nome + " ovo perdido ou duplicado")
        aviso(nome + " · dois toques · ninho 0 · mochila 1 · dia 8")
        inicial = dado


def main(slots,pasta):
    condicao(os.environ.get("GITHUB_ACTIONS")=="true" and adb("shell","getprop","ro.kernel.qemu").strip()==b"1",
             "Exclusivo do emulador descartável da CI")
    condicao(adb("shell","settings","get","global","airplane_mode_on").strip()==b"1","Sem modo avião")
    act=adb("shell","cmd","package","resolve-activity","--brief","-a","android.intent.action.MAIN",
            "-c","android.intent.category.LAUNCHER",PKG).decode().strip().splitlines()[-1]
    condicao(act.startswith(PKG+"/"),act)
    pasta.mkdir(exist_ok=True)
    adb("shell","am","force-stop",PKG)
    condicao(Path(RESERVA).name not in adb("exec-out","run-as",PKG,"ls","files").decode().splitlines(),"Reserva existe")
    adb("shell","run-as",PKG,"mv",ALVO,RESERVA)
    try:
        for avatar in ["feminino","masculino"]:
            visita(act,slots,pasta,avatar)
    except Exception as exc:
        linhas = log()
        (pasta/"erro.log").write_text(linhas)
        for linha in [l for l in linhas.splitlines() if "ILHA_VIVA_CENA" in l or "SCRIPT ERROR" in l][-8:]:
            aviso(linha[:220])
        foto(pasta,"erro")
        print("::error title=Poleiro Android::"+str(exc)[:480])
        raise
    finally:
        adb("shell","am","force-stop",PKG)
        adb("shell","run-as",PKG,"mv",RESERVA,ALVO)


if __name__=="__main__":
    main(Path(sys.argv[1]),Path(sys.argv[2]))
