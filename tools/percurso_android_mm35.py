"""Percurso por toques no emulador descartável da CI, com o próprio APK de debug."""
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

# Produtos anteriores são apenas referências de regressão. O pacote ativo é ilha51.
PACOTE_ATIVO = "com.ynoviq.fazenda.ilha51"
PACOTES_CAMINHOS = frozenset({
    "com.ynoviq.fazenda.quintal39b", "com.ynoviq.fazenda.quintal40",
    "com.ynoviq.fazenda.varanda40b", "com.ynoviq.fazenda.passagem40c",
    "com.ynoviq.fazenda.quintal41", "com.ynoviq.fazenda.rotina42",
    PACOTE_ATIVO,
})
PACOTES_PROLOGOS = PACOTES_CAMINHOS | {
    "com.ynoviq.fazenda.origens38", "com.ynoviq.fazenda.pistas39a",
}
# Este percurso desce em linha reta. A fileira alcançada varia com a marcha.
COLUNA_PERCURSO = 7
FILEIRAS_ROCA = range(12, 18)


def adb(*args):
    return subprocess.check_output(["adb", *map(str, args)], timeout=30)


def launcher_sem_resposta(janela):
    return any(re.fullmatch(
        r"mCurrentFocus=Window\{[^{}]* Application Not Responding: com\.google\.android\.apps\.nexuslauncher\}",
        linha.strip()) for linha in janela.splitlines())


def preparar(pasta, *, apenas_launcher=False):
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
                      (not apenas_launcher and n.get("text") == "Got it" and n.get("package") in ("android","com.android.systemui"))
                      or (n.get("resource-id") == "android:id/aerr_wait" and launcher_sem_resposta(janela))), None)
        if aviso is None:
            break
        if aviso.get("resource-id") == "android:id/aerr_wait":
            # O despejo do XML pode levar segundos. Não tocar a janela que o substituir.
            atual = adb("shell", "dumpsys", "window", "windows").decode(errors="replace")
            if not launcher_sem_resposta(atual):
                break
        x,y,r,b = map(int, re.findall(r"\d+", aviso.get("bounds")))
        print("AVISO_DO_EMULADOR", aviso.get("text"), flush=True)
        adb("shell", "input", "tap", (x+r)//2, (y+b)//2)
        time.sleep(2)
        if apenas_launcher:
            return


def caminhar_ate_roca(k, com_pe=False, *, pid=None):
    # Uma única entrada por trecho. Até 24 leituras como no mapa M08, mas
    # limitadas também pelo relógio. Nunca reenviar gesto por falta de log.
    filtro = (f"--pid={pid}",) if pid is not None else ()

    def paradas():
        log = adb("logcat", "-d", "-v", "brief", *filtro).decode(errors="replace")
        return re.findall(r"ILHA_VIVA_PARADA t=(\d+) y=([0-9.]+) alvo=(\d+),(\d+)", log)

    # Centro y214, raio 26. Iniciar dentro da área exclusiva do analógico,
    # sem habilitar a mira do solo. A terceira correção tolera frames perdidos.
    ultimo = -1
    for duracao in (1450, 900, 1250):
        ultimo = max(ultimo, max((int(p[0]) for p in paradas()), default=-1))
        adb("shell", "input", "swipe", round(52*k), round(192*k), round(52*k), round(252*k), duracao)
        inicio = time.monotonic()
        for leitura in range(1, 25):
            if leitura > 1:
                time.sleep(0.5)
            novas = [p for p in paradas() if int(p[0]) > ultimo]
            atraso = time.monotonic() - inicio
            if atraso >= 12 or novas:
                break
        # Latência de coleta após o swipe, não uma medição do tempo de quadro.
        print("ANDROID_LEITURA_PARADA", duracao, leitura, round(atraso*1000), len(novas), flush=True)
        if not novas or atraso >= 12:
            raise AssertionError(f"Sem confirmação de parada pelo Godot em {atraso:.2f}s "
                                 f"após {duracao}ms, última t={ultimo}, novas={len(novas)}")
        if len(novas) != 1:
            raise AssertionError(f"Paradas ambíguas após {duracao}ms {novas}")
        t, y, col, linha = novas[0]
        ultimo = int(t)
        print("ANDROID_PARADA", duracao, y, col, linha, flush=True)
        assert int(col) == COLUNA_PERCURSO
        if int(linha) in FILEIRAS_ROCA:
            alvo = [int(col), int(linha)]
            return (alvo, float(y)) if com_pe else alvo
        assert int(linha) < FILEIRAS_ROCA.start, "Ultrapassou a roça"
    raise AssertionError("O analógico não alcançou a roça")


def toque_confirmado(tocar, evento, valor):
    """Uma única entrada, aguardando o próprio Godot liberar a próxima."""
    def ultima():
        log = adb("logcat", "-d", "-v", "brief").decode(errors="replace")
        return re.findall(r"ILHA_VIVA_" + evento + r" t=(\d+) valor=(\w+)", log)[-1:]

    antes = ultima()
    tocar()
    for _ in range(24):
        fim = ultima()
        if fim and fim != antes:
            assert fim[0][1] == str(valor), (evento, valor, fim)
            print("ANDROID_CONFIRMA", evento, valor, flush=True)
            return
        time.sleep(0.5)
    raise AssertionError(f"Sem confirmação de {evento} {valor} após toque único")


def contato_perfil(x, y):
    # DOWN e UP com o mesmo timestamp de input tap podem cair no mesmo
    # quadro no ARM traduzido. Um dedo imóvel por 120 ms, sem retentativa.
    adb("shell", "input", "swipe", x, y, x, y, 120)
    time.sleep(0.65)


def escolher_perfil(centro, toque):
    # Provar cada escolha renderizada antes de tocar no botão seguinte.
    toque_confirmado(lambda: toque(centro - 52, 195), "PERFIL", "masculino_historia_assistir")
    # Emulação ARM traduzida. Separar os gestos mesmo se o desenho confirmar cedo.
    time.sleep(1)
    toque_confirmado(lambda: toque(centro + 160, 62), "PERFIL", "masculino_vida_livre_assistir")
    time.sleep(1)
    toque_confirmado(lambda: toque(centro + 118, 199), "PERFIL", "masculino_vida_livre_pular")


def abrir_vigia(centro, toque, tela):
    # Uma confirmação nova por painel. Captura isolada não prova a aba ativa.
    for x, y, painel in [(2*centro-20, 14, "mochila"), (centro-138, 21, "diario"),
                         (centro+164, 43, "colecoes"), (centro+70, 44, "memorias_lugar")]:
        toque_confirmado(lambda: toque(x, y), "PAINEL", painel)
    tela("memorias")
    toque_confirmado(lambda: toque(centro + 78, 44), "VIGIA", "diario")
    tela("vigia")
    toque_confirmado(lambda: toque(centro - 152, 216), "VIGIA", "rota")
    tela("vigia_rota")


def conferir_caminhos(dados, alvo):
    """Comprovar o modelo de dois corredores, a pedra extra e o cultivo preservado."""
    stats = dados["progresso"]["stats"]
    linhas = [stats.get(f"piso_roca_{i}") for i in range(6)]
    if linhas != [73, 72, 72, 72, 72, 72]:
        raise AssertionError(f"Caminhos da roça incorretos: {linhas}")
    solo = dados["solo"]
    if len(solo) != 1 or not isinstance(solo[0], list) or solo[0][2:5] != [1, 1, "nabo"]:
        raise AssertionError("O nabo regado não foi preservado")
    x, y = solo[0][:2]
    if (type(x) is not int or type(y) is not int or x != COLUNA_PERCURSO
            or y not in FILEIRAS_ROCA or [x, y] != alvo):
        raise AssertionError(f"Nabo fora do canteiro esperado {alvo}: {[x, y]}")
    return linhas


def conferir_antes_da_pausa(alvo):
    # Atrasos do emulador não autorizam novos toques, nova gravação ou a pausa.
    # Aguardar somente a escrita do próprio jogo após fechar o painel.
    for tentativa in range(12):
        try:
            dados = json.loads(adb("exec-out", "run-as", PACOTE, "cat", "files/save_slot1.json"))
            return conferir_caminhos(dados, alvo)
        except (AssertionError, KeyError, json.JSONDecodeError, subprocess.CalledProcessError):
            if tentativa == 11:
                raise
            time.sleep(0.5)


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
    vigia = os.getenv("MM60_VIGIA") == "1"
    if vigia:
        try:
            escolher_perfil(centro, lambda x, y: contato_perfil(round(k*x), round(k*y)))
        except AssertionError:
            tela("perfil_sem_confirmacao")
            raise
    else:
        toque(centro - 52, 195)
        toque(centro + 160, 62)
        toque(centro + 118, 199)
    tela("perfil")
    if vigia:
        toque_confirmado(lambda: toque(centro + 157, 224), "PAINEL", "fazenda")
    else:
        toque(centro + 157, 224)
    tela("fazenda", 3)
    mapa_m08 = os.getenv("M08_MAPA") == "1"
    if mapa_m08:
        import mapa_android_m08
        mapa_android_m08.ensaiar(pasta, PACOTE)
    if vigia:
        abrir_vigia(centro, toque, tela)
    if mapa_m08:
        mapa_android_m08.guiar_mercearia(pasta, PACOTE, tela)
    else:
        toque(2*centro - 17, 36)
        tela("mapa")
        toque(centro - 46.5, 78)   # mercearia
        tela("destino")
        toque(centro + 98, 221)    # guiar
        tela("guia")
    # Descer da casa para a roça pelo analógico e usar o botão A.
    # A 1,05 s o emulador chegou a parar em y=174,58, uma casa antes da roça.
    # A 1,45 s a amostra com perda de quadros atingiu as linhas 12 a 17.
    # Conferir o nabo regado e os caminhos no save continua obrigatório.
    solo_m09 = os.getenv("M09_SOLO") == "1"
    if solo_m09:
        import solo_android_m09
        inicio_cultivo = solo_android_m09.ler(PACOTE)
    pid = adb("shell", "pidof", PACOTE).strip().decode()
    if not pid.isdigit():
        raise AssertionError("Processo do jogo não identificado antes de caminhar")
    alvo = caminhar_ate_roca(k, pid=pid)
    tela("roca")
    for i, nome in [(0, "lavrar"), (2, "plantar"), (1, "regar")]:
        toque_confirmado(lambda: toque(centro - 102 + i*34, 248), "SLOT", i)
        toque_confirmado(lambda: toque(2*centro - 40, 230), "CULTIVO", nome)
        tela(nome, 1.8)
    if PACOTE in PACOTES_CAMINHOS:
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
    if PACOTE == PACOTE_ATIVO:
        antes = conferir_antes_da_pausa(alvo)
        print("ANDROID_CAMINHOS_ANTES_DA_PAUSA", antes, flush=True)
    # O jogo também grava ao perder a tela. Ler somente o slot de teste gerado nesse emulador.
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    time.sleep(2)
    arquivos = adb("exec-out", "run-as", PACOTE, "find", "files", "-name", "save_slot1.json").decode().splitlines()
    print("SLOT_EMULADOR", arquivos, flush=True)
    assert len(arquivos) == 1 and arquivos[0].startswith("files/") and arquivos[0].endswith("/save_slot1.json")
    dados = json.loads(adb("exec-out", "run-as", PACOTE, "cat", arquivos[0]))
    registro = {c: dados.get(c) for c in ["avatar", "carreira", "pos", "energia", "agua", "solo"]}
    if PACOTE in PACOTES_CAMINHOS:
        linhas = conferir_caminhos(dados, alvo)
        print("ANDROID_CAMINHOS", linhas, flush=True)
        if PACOTE == PACOTE_ATIVO:
            registro["caminhos_antes_da_pausa"] = antes
        registro["caminhos"] = linhas
    (pasta / "percurso.json").write_text(json.dumps(registro, ensure_ascii=False, indent=2))
    print("ANDROID_PERCURSO", registro, flush=True)
    assert dados["avatar"] == "masculino" and dados["carreira"]["modo"] == "vida_livre"
    assert len(dados["solo"]) == 1 and dados["solo"][0][2:5] == [1, 1, "nabo"]
    for etapa in ("perfil", "fazenda", "mapa", "guia", "lavrar", "plantar", "regar"):
        assert (pasta / (etapa+".png")).read_bytes() != (pasta / "android-boot.png").read_bytes(), etapa
    if solo_m09:
        solo_android_m09.registrar(pasta, inicio_cultivo, dados, alvo, "masculino")
    print("ANDROID_CULTIVO_OK")


if __name__ == "__main__":
    ensaiar(Path(sys.argv[1]))
