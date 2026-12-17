"""M08. Exercitar a prévia do mapa no APK e confirmar o guia após a Vigia.

Somente toques no emulador da CI. O jogo continua na mesma partida da MM35.
"""
import json
import math
import os
import time

from PIL import Image

from aberturas_android_mm38 import condicao, diferenca, foto
from percurso_android_mm35 import PACOTE_ATIVO, adb, contato_perfil


# Pixels do emulador 1170 × 540. A mercearia fica na célula (50, 18).
GERAL = min(384 / 128, 168 / 72)
MAPA = (1136, 72)
LOJA = (492, 156)
GESTOS = (
    ("abrir", "abrir", *MAPA, GERAL),
    ("mercearia", "alvo", *LOJA, GERAL),
    ("bairro", "zoom", 974, 98, 6),
    ("quadra", "zoom", 974, 98, 12),
    ("bairro_volta", "zoom", 974, 162, 6),
    ("ilha_volta", "zoom", 974, 162, GERAL),
    ("fechar", "fechar", 958, 40, None),
)
IMUTAVEIS = ("local", "x", "y", "energia", "ouro", "agua", "inventario")


def ultimo_evento(pid):
    log = adb("logcat", "-d", "-v", "brief", f"--pid={pid}").decode(errors="replace")
    for linha in reversed(log.splitlines()):
        if "ILHA_VIVA_M08 " in linha:
            return json.loads(linha.partition("ILHA_VIVA_M08 ")[2])
    return None


def gesto(pid, x, y, esperado):
    anterior = ultimo_evento(pid)
    contato_perfil(x, y)  # Um toque imóvel de 120 ms. Nunca repetir a entrada.
    for _ in range(24):
        atual = ultimo_evento(pid)
        if atual and atual["evento"] == esperado and (not anterior or atual["t"] > anterior["t"]):
            return atual
        time.sleep(0.5)
    raise AssertionError(f"Sem confirmação M08 de {esperado} após toque em {(x, y)}. Último evento {atual}")


def processo_ci(pacote):
    condicao(os.getenv("GITHUB_ACTIONS") == "true" and pacote == PACOTE_ATIVO
             and adb("shell", "getprop", "ro.kernel.qemu").strip() == b"1"
             and adb("shell", "getprop", "ro.build.version.sdk").strip() == b"35",
             "M08 exige o emulador API 35 da CI")
    condicao(adb("shell", "settings", "get", "global", "airplane_mode_on").strip() == b"1",
             "Modo avião inativo")
    pid = adb("shell", "pidof", pacote).strip().decode()
    condicao(pid.isdigit(), "APK fora de execução")
    return pid


def ensaiar(pasta, pacote):
    pid = processo_ci(pacote)
    with Image.open(pasta / "fazenda.png") as im:
        condicao(im.size == (1170, 540), im.size)
        fazenda = im.convert("RGB")
    saida = pasta / "m08"
    saida.mkdir(exist_ok=True)
    area = (170, 70, 938, 406)
    anterior = fazenda.crop(area)
    provas = []
    for nome, evento, x, y, escala in GESTOS:
        estado = gesto(pid, x, y, evento)
        time.sleep(1)  # Separar os gestos mesmo com a GPU emulada.
        imagem = foto(saida, nome).crop(area)
        mudanca = diferenca(imagem, anterior)
        provas.append(dict(estado, foto=nome, toque=[x, y], diferenca_rgb=round(mudanca, 3)))
        (saida / "percurso.json").write_text(json.dumps(provas, ensure_ascii=False, indent=2))
        inicio = provas[0]
        if evento == "abrir":
            condicao((estado["local"], estado["x"], estado["y"], estado["guia"])
                     == ("fazenda", 120, 158, ""), estado)
        for campo in (*IMUTAVEIS, "guia"):
            condicao(estado[campo] == inicio[campo], (nome, campo, inicio, estado))
        if evento == "fechar":
            condicao(diferenca(imagem, fazenda.crop(area)) < mudanca, "Fazenda não reapareceu")
        else:
            condicao(estado["destino"] == ("" if evento == "abrir" else "mercearia"), estado)
            condicao(math.isclose(estado["escala"], escala, abs_tol=0.0001), estado)
        if evento != "alvo":
            condicao(mudanca > 5, f"Sem mudança visível em {nome}: {mudanca}")
        print("ANDROID_MAPA_M08", nome, estado, flush=True)
        anterior = imagem


def guiar_mercearia(pasta, pacote, tela):
    # Depois da rota da Vigia, só Guiar pode substituir a orientação no HUD.
    pid = processo_ci(pacote)
    anterior = gesto(pid, *MAPA, "abrir")
    tela("mapa")
    if os.getenv("MM60_VIGIA") == "1":
        condicao(anterior["guia"] == anterior["destino"] == "@marcacao", anterior)
    previa = gesto(pid, *LOJA, "alvo")
    tela("destino")
    condicao(previa["destino"] == "mercearia" and previa["guia"] == anterior["guia"]
             and previa["guia"] != "mercearia", previa)
    confirmado = gesto(pid, 781, 442, "fechar")
    tela("guia")
    provas = [anterior, previa, confirmado]
    (pasta / "m08" / "guia.json").write_text(json.dumps(provas, ensure_ascii=False, indent=2))
    condicao(confirmado["guia"] == "mercearia", confirmado)
    for campo in IMUTAVEIS:
        condicao(anterior[campo] == previa[campo] == confirmado[campo], (campo, provas))
    print("ANDROID_MAPA_M08_OK", flush=True)
