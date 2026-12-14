"""Reabre uma partida percorrida em desktop no mesmo APK das provas de boot."""
import json
import os
from pathlib import Path
import sys
import tempfile
import time

from aberturas_android_mm38 import condicao, diferenca, foto
from percurso_android_mm35 import PACOTE_ATIVO as PKG, adb


def esperar(marco):
    for _ in range(90):
        log = adb("logcat", "-d", "-v", "brief").decode(errors="replace")
        if marco in log:
            erros = [l for l in log.splitlines() if "godot" in l.lower()
                     and ("SCRIPT ERROR:" in l or "Parse Error:" in l or "Compile Error:" in l)]
            condicao(not erros, erros[:3])
            return
        time.sleep(1)
    raise RuntimeError("Sem confirmação do Godot para " + marco)


def ensaiar(slot, pasta):
    condicao(os.getenv("GITHUB_ACTIONS") == "true" and
             adb("shell", "getprop", "ro.kernel.qemu").strip() == b"1", "Somente emulador descartável")
    condicao(adb("shell", "settings", "get", "global", "airplane_mode_on").strip() == b"1", "Sem modo avião")
    condicao("ANDROID_ABERTURAS_OK" in (pasta / "aberturas.log").read_text(), "Prólogos incompletos")
    dados = json.loads(slot)
    condicao(dados["facing"] == "cima" and dados["entregas"].get("ampliacao", 0) == 0
             and dados["inv"]["semente_nabo"] == 17 and dados["ouro"] == 160, "Partida incorreta")
    act = adb("shell", "cmd", "package", "resolve-activity", "--brief", "-a", "android.intent.action.MAIN",
              "-c", "android.intent.category.LAUNCHER", PKG).decode().strip().splitlines()[-1]
    condicao(act.startswith(PKG + "/"), act)
    adb("shell", "am", "force-stop", PKG)
    alvo, anterior = "files/save_slot1.json", "files/qa_masculino_g2b.json"
    condicao(Path(anterior).name not in adb("exec-out", "run-as", PKG, "ls", "files").decode().splitlines(),
             "Já há um ensaio nesta instância")
    adb("shell", "run-as", PKG, "mv", alvo, anterior)
    try:
        # exec-in pode voltar antes de tee terminar. O push confirma o
        # envio e shell aguarda a cópia no perfil privado do emulador.
        with tempfile.TemporaryDirectory() as diretorio:
            origem = Path(diretorio) / "praca.json"
            origem.write_bytes(slot)
            tmp = "/data/local/tmp/ilha_viva_praca.json"
            adb("push", origem, tmp)
            adb("shell", "chmod", "644", tmp)
            adb("shell", "run-as", PKG, "cp", tmp, alvo)
            adb("shell", "rm", tmp)
        recebido = adb("exec-out", "run-as", PKG, "cat", alvo)
        condicao(recebido == slot, f"Cópia diferente ({len(recebido)}/{len(slot)} bytes)")
        adb("logcat", "-c")
        adb("shell", "am", "start", "-W", "-n", act)
        esperar("ILHA_VIVA_BOOT_READY|titulo")
        esperar("ILHA_VIVA_BOOT_FRAME")
        time.sleep(5)
        titulo = foto(pasta, "g2b_titulo")
        adb("shell", "input", "tap", 585, 232)
        time.sleep(9)
        praca = foto(pasta, "g2b_praca")
        condicao(diferenca(titulo, praca) > 10, "Continuar não abriu a praça")
        adb("shell", "input", "tap", 1090, 460)
        esperar("ILHA_VIVA_QUADRO (60, 19) feminino")
        time.sleep(3)
        condicao(diferenca(praca, foto(pasta, "g2b_agenda")) > 5, "Quadro não apareceu")
        adb("shell", "input", "tap", 721, 474)
        time.sleep(2)
        foto(pasta, "tramas")
        adb("shell", "input", "tap", 486, 470)
        esperar("ILHA_VIVA_RESTINGA Samambaia")
        time.sleep(2)
        foto(pasta, "guia_restinga")
        print("::notice title=Restinga::Quadro → Tramas → guia alcançável para a samambaia")
        print("::notice title=Quadra G2-B::Modo avião, 1170×540, partida reaberta em 60/19 e agenda por toque")
    finally:
        adb("shell", "am", "force-stop", PKG)
        adb("shell", "run-as", PKG, "mv", anterior, alvo)


if __name__ == "__main__":
    ensaiar(Path(sys.argv[1]).read_bytes(), Path(sys.argv[2]))
