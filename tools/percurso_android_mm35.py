"""Percurso por toques no emulador descartável da CI, com o próprio APK de debug."""
from io import BytesIO
import json
import os
import re
import xml.etree.ElementTree as ET
from pathlib import Path
import subprocess
import sys
import time

from PIL import Image

PACOTE = sys.argv[2] if __name__ == "__main__" else ""


def adb(*args):
    return subprocess.check_output(["adb", *map(str, args)], timeout=30)


def preparar(pasta):
    for i in range(4):
        janela = adb("shell", "dumpsys", "window", "windows").decode(errors="replace")
        foco = [l for l in janela.splitlines() if "mCurrentFocus" in l or "mFocusedApp" in l]
        print("JANELA", foco, flush=True)
        (pasta / f"janela-{i}.txt").write_text(janela)
        # Somente o aviso de imersão e o botão Aguardar do launcher do emulador.
        try:
            adb("shell", "uiautomator", "dump", "/sdcard/tela.xml")
            raiz = ET.fromstring(adb("exec-out", "cat", "/sdcard/tela.xml"))
        except (subprocess.SubprocessError, ET.ParseError):
            time.sleep(2)
            continue
        aviso = next((n for n in raiz.iter("node") if
                      (n.get("text") == "Got it" and n.get("package") in ("android","com.android.systemui"))
                      or (n.get("resource-id") == "android:id/aerr_wait" and "Application Not Responding: com.google.android.apps.nexuslauncher" in janela)), None)
        if aviso is None:
            break
        x,y,r,b = map(int, re.findall(r"\d+", aviso.get("bounds")))
        print("AVISO_DO_EMULADOR", aviso.get("text"), flush=True)
        adb("shell", "input", "tap", (x+r)//2, (y+b)//2)
        time.sleep(2)


def caminhar_ate_roca(k):
    # Os quadros lentos do emulador podem omitir o fim de um arrasto.
    # Usar só uma parada posterior à leitura anterior. Nunca aplicar
    # uma segunda ação de cultivo nem escrever no slot para corrigir.
    def paradas():
        log = adb("logcat", "-d", "-v", "brief").decode(errors="replace")
        return re.findall(r"ILHA_VIVA_PARADA t=(\d+) y=([0-9.]+) alvo=(\d+),(\d+)", log)

    for duracao in (1450, 900, 900):
        antes = paradas()[-1:]
        adb("shell", "input", "swipe", round(52*k), round(180*k), round(52*k), round(252*k), duracao)
        for _ in range(12):
            time.sleep(0.5)
            fim = paradas()[-1:]
            if fim and fim != antes:
                break
        else:
            raise AssertionError("Sem confirmação de parada pelo Godot")
        _, y, col, linha = fim[0]
        print("ANDROID_PARADA", duracao, y, col, linha, flush=True)
        assert int(col) == 7
        if 12 <= int(linha) <= 17:
            return
        assert int(linha) < 12, "Ultrapassou a roça"
    raise AssertionError("O analógico não alcançou a roça")


def ferramenta_visivel(foto):
    """Confere o alto e as duas laterais da seleção dourada em HUD._rect_slot."""
    w, h = foto.size
    k = h / 270
    pixels = foto.convert("RGB").load()

    def ouro(x, y):
        r, g, b = pixels[round(x), round(y)]
        return r >= 243 and abs(g - 209) <= 12 and abs(b - 64) <= 12

    ativos = []
    for i in range(7):
        x = w / 2 + (i - 3) * 34 * k
        # Slot de 32 px a 4 px da borda inferior, elevado 3 px se ativo.
        topo = sum(ouro(x + dx*k, 232*k) for dx in range(-10, 11))
        lados = [sum(ouro(x + dx*k, y*k) for y in range(238, 256)) for dx in (-15, 15)]
        if topo >= 18 and min(lados) >= 15:
            ativos.append(i)
    return ativos[0] if len(ativos) == 1 else None


def confirmar_ferramenta(pasta, tamanho, toque, indice, etapa):
    w, h = tamanho
    centro = w / (2 * (h / 270))
    enviados = 0
    anterior = None
    for leitura in range(12):
        imagem = adb("exec-out", "screencap", "-p")
        with Image.open(BytesIO(imagem)) as foto:
            assert foto.size == tamanho, foto.size
            ativo = ferramenta_visivel(foto)
        if ativo == indice:
            (pasta / f"barra_{etapa}.png").write_bytes(imagem)
            print("ANDROID_BARRA", etapa, indice, leitura, enviados, flush=True)
            return
        # Repetir apenas a seleção neutra da mão enquanto a animação bloqueia
        # a troca. Tocar duas vezes nas sementes mudaria a cultura escolhida.
        if ativo is not None and (enviados == 0 or (indice == 3 and anterior == ativo)):
            toque(centro + (indice - 3)*34, 248)
            enviados += 1
        anterior = ativo
        time.sleep(0.5)
    (pasta / f"falha_barra_{etapa}.png").write_bytes(imagem)
    raise AssertionError(f"Barra em {etapa}: esperava {indice}, recebeu {ativo}")


def cultivar(pasta, tamanho, toque, tela):
    w, h = tamanho
    for indice, nome in [(0, "lavrar"), (2, "plantar"), (1, "regar")]:
        confirmar_ferramenta(pasta, tamanho, toque, indice, nome)
        toque(w / (h / 270) - 40, 230)  # Um único A por ação.
        tela(nome, 1.8)
        if nome in ("lavrar", "regar"):
            # O jogo só aceita a mão quando a animação termina. Isso impede
            # tanto plantar durante o golpe quanto abrir o menu durante a rega.
            confirmar_ferramenta(pasta, tamanho, toque, 3, "fim_" + nome)


def ensaiar(pasta):
    if os.environ.get("GITHUB_ACTIONS") != "true" or adb("shell", "getprop", "ro.kernel.qemu").strip() != b"1":
        raise RuntimeError("Percurso reservado ao emulador de CI")
    if "--preparar" in sys.argv:
        preparar(pasta)
        return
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
    # A 1,05 s o emulador chegou a parar em y=174,58, uma casa antes da roça.
    # A 1,45 s a amostra com perda de quadros atingiu as linhas 12 a 17.
    # Conferir o nabo regado e os caminhos no save continua obrigatório.
    caminhar_ate_roca(k)
    tela("roca")
    cultivar(pasta, (w, h), toque, tela)
    if PACOTE in ("com.ynoviq.fazenda.quintal39b","com.ynoviq.fazenda.quintal40","com.ynoviq.fazenda.varanda40b","com.ynoviq.fazenda.passagem40c","com.ynoviq.fazenda.quintal41","com.ynoviq.fazenda.rotina42"):
        # No mesmo slot do nabo, testar modelo e toque individual antes da gravação.
        toque(2*centro - 20, 14)
        time.sleep(1.4)
        toque(centro - 52, 21)
        tela("planejar")
        toque(centro + 48, 84)
        tela("caminhos")
        toque(centro + 134, 118)
        time.sleep(1.0)
        toque(centro - 195, 72)
        tela("personalizado")
        toque(centro + 188, 21)
        tela("quintal_editado", 2)
    # O jogo grava ao perder a tela. Ler somente o slot de teste gerado nesse emulador.
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    time.sleep(2)
    arquivos = adb("exec-out", "run-as", PACOTE, "find", "files", "-name", "save_slot1.json").decode().splitlines()
    print("SLOT_EMULADOR", arquivos, flush=True)
    assert len(arquivos) == 1 and arquivos[0].startswith("files/") and arquivos[0].endswith("/save_slot1.json")
    dados = json.loads(adb("exec-out", "run-as", PACOTE, "cat", arquivos[0]))
    registro = {c: dados.get(c) for c in ["avatar", "carreira", "pos", "energia", "agua", "solo"]}
    if PACOTE in ("com.ynoviq.fazenda.quintal39b","com.ynoviq.fazenda.quintal40","com.ynoviq.fazenda.varanda40b","com.ynoviq.fazenda.passagem40c","com.ynoviq.fazenda.quintal41","com.ynoviq.fazenda.rotina42"):
        stats = dados["progresso"]["stats"]
        linhas = [stats.get(f"piso_roca_{i}") for i in range(6)]
        print("ANDROID_CAMINHOS", linhas, flush=True)
        assert linhas == [73, 72, 72, 72, 72, 72], linhas
        registro["caminhos"] = linhas
    (pasta / "percurso.json").write_text(json.dumps(registro, ensure_ascii=False, indent=2))
    print("ANDROID_PERCURSO", registro, flush=True)
    assert dados["avatar"] == "masculino" and dados["carreira"]["modo"] == "vida_livre"
    assert len(dados["solo"]) == 1 and dados["solo"][0][2:5] == [1, 1, "nabo"]
    for etapa in ("perfil", "fazenda", "mapa", "guia", "lavrar", "plantar", "regar"):
        assert (pasta / (etapa+".png")).read_bytes() != (pasta / "android-boot.png").read_bytes(), etapa
    print("ANDROID_CULTIVO_OK")


if __name__ == "__main__":
    ensaiar(Path(sys.argv[1]))
