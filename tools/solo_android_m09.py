"""M09. Duas carreiras próprias do emulador, sem escrever no conteúdo dos saves."""
import json
import re
import subprocess
import time
from pathlib import Path

from PIL import Image

from aberturas_android_mm38 import condicao, diferenca, foto
from mapa_android_m08 import processo_ci
from percurso_android_mm35 import (
    COLUNA_PERCURSO, FILEIRAS_ROCA, adb, caminhar_ate_roca, contato_perfil, toque_confirmado,
)

ETAPAS = ((0, "lavrar"), (2, "plantar"), (1, "regar"))


def ler(pacote):
    return json.loads(adb("exec-out", "run-as", pacote, "cat", "files/save_slot1.json"))


def alvo_do_toque(frente):
    # Preferir a lateral. Se os pés pararam antes do lote, só a frente é terra.
    col, linha = frente
    condicao(col == COLUNA_PERCURSO and linha in FILEIRAS_ROCA, frente)
    return [col + 1, linha - 1] if linha - 1 in FILEIRAS_ROCA else frente


def centro(alvo, pe_y):
    # Câmera na borda oeste, y segue os pés arredondados. Janela 1170 × 540 a 2×.
    x, y = alvo
    return (2 * (16*x + 8), 270 + 2 * (16*y + 8 - round(pe_y)))


def conferir_canteiro(antes, depois, alvo, avatar):
    modo = "historia" if avatar == "feminino" else "vida_livre"
    for d in [antes, depois]:
        condicao(d.get("avatar", "feminino") == avatar and d["carreira"]["modo"] == modo,
                 "Carreira divergente")
        condicao(d["carreira"]["dificuldade"] == "classico" and d["dia"] == 1 and d["loc"] == "fazenda",
                 "Abertura fora do primeiro dia na fazenda")
    condicao(not antes["solo"], "O canteiro inicial deve estar vazio")
    condicao(depois["solo"] == [[*alvo, 1, 1, "nabo", 0, 0]], f"Solo fora do alvo {alvo}: {depois['solo']}")
    for _, nome in ETAPAS:
        condicao(depois["progresso"]["stats"].get(nome) == 1, f"Contagem de {nome} divergente")
    esperado = antes["inv"].copy()
    esperado["semente_nabo"] -= 1
    condicao(depois["inv"] == esperado, f"Mochila divergente: {depois['inv']}")
    custo = {k: antes[k]-depois[k] for k in ("energia", "agua", "ouro")}
    condicao(custo == dict(energia=7, agua=1, ouro=0), f"Custos divergentes: {custo}")
    return dict(custo, semente_nabo=1)


def quadro(pasta, ponto):
    # Verificar a mudança no centro da célula, sem incluir borda da mira e HUD.
    x, y = ponto
    anterior = None
    variacoes = {}
    for nome in ("roca", "lavrar", "plantar", "regar"):
        with Image.open(pasta / (nome + ".png")) as tela:
            condicao(tela.size == (1170, 540), tela.size)
            atual = tela.convert("RGB").crop((x-12, y-12, x+12, y+12))
        if anterior is not None:
            delta = diferenca(anterior, atual)
            condicao(delta > 1, f"Faltou mudança visível em {nome} no ponto {ponto}: {delta}")
            variacoes[nome] = round(delta, 3)
        anterior = atual
    return variacoes


def registrar(pasta, antes, depois, alvo, avatar):
    custos = conferir_canteiro(antes, depois, alvo, avatar)
    x, y = depois["pos"]
    condicao(x == 120 and abs(y - alvo[1]*16) <= 17, "Deslocamento inesperado durante o cultivo")
    ponto = centro(alvo, y)
    delta = quadro(pasta, ponto)
    prova = dict(avatar=avatar, entrada="solo" if avatar=="feminino" else "A", alvo=alvo,
                 centro=ponto, pe=depois["pos"], custo=custos, diferenca_rgb=delta, solo=depois["solo"])
    (pasta / "m09.json").write_text(json.dumps(prova, indent=2))
    print("ANDROID_SOLO_M09_OK", avatar, json.dumps(prova), flush=True)


def ensaiar_toque(pasta: Path, pacote):
    pid = processo_ci(pacote)
    # O perfil padrão é a protagonista na História. A prova dos prólogos mantém
    # outros dois slots, com a introdução assistida. Aqui só se pula a cena.
    toque_confirmado(lambda: contato_perfil(821, 398), "PERFIL", "feminino_historia_pular")
    time.sleep(1)
    toque_confirmado(lambda: contato_perfil(899, 448), "PAINEL", "fazenda")
    time.sleep(3)
    antes = ler(pacote)
    frente, y = caminhar_ate_roca(2, com_pe=True, pid=pid)
    alvo = alvo_do_toque(frente)
    ponto = centro(alvo, y)
    print("ANDROID_SOLO_M09", "frente", frente, "alvo", alvo, "toque", ponto, flush=True)
    time.sleep(1.5)
    foto(pasta, "roca")
    # Um toque por ferramenta, sem recorrer ao botão A se a mira falhar.
    for slot, nome in ETAPAS:
        toque_confirmado(lambda: contato_perfil(381 + slot*68, 496), "SLOT", slot)
        toque_confirmado(lambda: contato_perfil(*ponto), "CULTIVO", nome)
        time.sleep(1.8)
        foto(pasta, nome)
    # A pausa gera o save. Enquanto a gravação termina só repetimos leituras.
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    for tentativa in range(12):
        time.sleep(.5)
        try:
            depois = ler(pacote)
        except (json.JSONDecodeError, subprocess.CalledProcessError):
            if tentativa == 11:
                raise
            continue
        if depois["solo"]:
            break
    else:
        raise RuntimeError("O slot não registrou a rega depois da pausa")
    log = adb("logcat", "-d", "-v", "brief", f"--pid={pid}").decode(errors="replace")
    erros = [linha[:180] for linha in log.splitlines()
             if re.search(r"SCRIPT ERROR:|Parse Error:|Compile Error:", linha)]
    condicao(not erros, erros[:3])
    condicao(abs(depois["pos"][1]-y) < .001, "O toque moveu os pés")
    registrar(pasta, antes, depois, alvo, "feminino")
