"""Percurso por toques no emulador descartável da CI, com o próprio APK de debug."""
import json
import os
from pathlib import Path
import subprocess
import sys
import time

from PIL import Image

PACOTE = "com.ynoviq.fazenda.fatia"


def adb(*args):
    return subprocess.check_output(["adb", *map(str, args)], timeout=30)


def ensaiar(pasta):
    if os.environ.get("GITHUB_ACTIONS") != "true" or adb("shell", "getprop", "ro.kernel.qemu").strip() != b"1":
        raise RuntimeError("Percurso reservado ao emulador de CI")
    with Image.open(pasta / "android-boot.png") as im:
        w, h = im.size
    k = h / 270
    centro = w / (2 * k)

    def tela(nome, espera=1.5):
        time.sleep(espera)
        arq = pasta / (nome + ".png")
        arq.write_bytes(adb("exec-out", "screencap", "-p"))
        with Image.open(arq) as foto:
            assert foto.size == (w, h)
            foto.verify()
        print("ANDROID_CENA", nome, w, h, flush=True)

    def toque(x, y):
        adb("shell", "input", "tap", round(k*x), round(k*y))
        time.sleep(0.65)

    # Painéis centralizados, área útil expandida horizontalmente.
    toque(centro - 52, 195)    # avatar masculino
    toque(centro + 160, 62)    # vida livre
    toque(centro + 118, 199)   # pular introdução
    tela("perfil")
    toque(centro + 157, 224)
    tela("fazenda", 3)
    toque(2*centro - 17, 36)
    tela("mapa")
    toque(centro - 56, 90)     # mercearia
    tela("destino")
    toque(centro + 98, 221)    # guiar
    tela("guia")
    # Descer da casa para a roça pelo analógico e usar o botão A.
    adb("shell", "input", "swipe", round(52*k), round(180*k), round(52*k), round(252*k), 1050)
    tela("roca")
    for i, nome in [(0, "lavrar"), (2, "plantar"), (1, "regar")]:
        toque(centro - 102 + i*34, 248)
        toque(2*centro - 40, 230)
        tela(nome, 1.8)
    # O jogo grava ao perder a tela. Ler somente o slot de teste gerado nesse emulador.
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    time.sleep(2)
    dados = json.loads(adb("exec-out", "run-as", PACOTE, "cat", "files/save_slot1.json"))
    registro = {c: dados.get(c) for c in ["avatar", "carreira", "pos", "energia", "agua", "solo"]}
    (pasta / "percurso.json").write_text(json.dumps(registro, ensure_ascii=False, indent=2))
    print("ANDROID_PERCURSO", registro, flush=True)
    assert dados["avatar"] == "masculino" and dados["carreira"]["modo"] == "vida_livre"
    assert len(dados["solo"]) == 1 and dados["solo"][0][2:5] == [1, 1, "nabo"]
    print("ANDROID_CULTIVO_OK")


if __name__ == "__main__":
    ensaiar(Path(sys.argv[1]))
