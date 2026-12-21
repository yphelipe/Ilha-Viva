"""M10. Emulador descartável da CI, API 35, modo avião, APK de debug ARM64.

python3 -B tools/animais_android_m10.py apk/Fazenda.apk slots saida/animais

Cada carreira vem de carreira_m10.gd até o primeiro atendimento na mercearia.
Uma única cópia do slot por avatar. Depois apenas lemos o save e o log do jogo.
Todas as ações são toques no APK, inclusive o caminho da loja à cama e ao pasto.
"""
import json
import os
import re
import subprocess
import sys
import time
from hashlib import sha256
from pathlib import Path

from aberturas_android_mm38 import condicao, diferenca, foto
from perf_android_m09 import FRAME, TITULO, aguardar, foco_do_jogo
from percurso_android_mm35 import PACOTE_ATIVO as PKG, adb, launcher_sem_resposta, preparar
from texturas_m10 import CELEIRO, ZEBU


PRECOS = {"galinha": 300, "zebu": 1100}
MODOS = {"feminino": "historia", "masculino": "vida_livre"}
A = (1090, 460)
# Coordenadas 1170 × 540. Após cada toque, aguardar a célula dos pés no jogo.
VOLTA = [
    ("sair_loja", (377, 394), "CENA fazenda (50, 18)"),
    ("vila", (137, 334), "ANIMAL_PARADA fazenda 36 20"),
    ("caminho", (137, 270), "ANIMAL_PARADA fazenda 22 20"),
    ("trilha_sul", (329, 398), "ANIMAL_PARADA fazenda 14 24"),
    ("lateral", (432, 430), "ANIMAL_PARADA fazenda 13 29"),
    ("fachada", (272, 430), "ANIMAL_PARADA fazenda 8 34"),
    ("entrar_celeiro", (264, 148), "CENA celeiro (7, 8)"),
    ("sair_celeiro", (585, 426), "CENA fazenda (8, 33)"),
    ("volta_lateral", (464, 78), "ANIMAL_PARADA fazenda 14 27"),
    ("volta_sul", (560, 78), "ANIMAL_PARADA fazenda 17 21"),
    ("passagem", (560, 142), "ANIMAL_PARADA fazenda 17 17"),
    ("trilha", (432, 78), "ANIMAL_PARADA fazenda 13 11"),
    ("casa", (240, 142), "CENA casa (8, 9)"),
    ("cama", (441, 266), "ANIMAL_PARADA casa 3 6"),
]
VISITA = [
    ("terreiro", (601, 458), "CENA fazenda (7, 9)"),
    ("bando", (528, 430), "ANIMAL_PARADA fazenda 16 14"),
    ("estrada", (784, 430), "ANIMAL_PARADA fazenda 24 19"),
    ("praca", (1033, 302), "ANIMAL_PARADA fazenda 38 20"),
    ("porteira", (1033, 270), "ANIMAL_PARADA fazenda 52 20"),
    ("pasto", (777, 270), "ANIMAL_PARADA fazenda 58 20"),
    # No centro, o enquadramento cobre a campina inteira mesmo se a zebu se moveu.
    ("campina", (905, 270), "ANIMAL_PARADA fazenda 68 20"),
]


def verificar_origem(s, avatar):
    condicao(s.get("avatar", "feminino") == avatar and s["carreira"]["modo"] == MODOS[avatar]
             and s["carreira"]["dificuldade"] == "classico", "Carreira trocada")
    condicao(s["loc"] == "mercearia" and s["pos"] == [120, 138.5] and s["ferramenta"] == 3
             and 480 <= s["minuto"] < 540 and s["ouro"] == 1652 and not s["remessa"],
             "Esperado o início do atendimento após a colheita e a venda da carreira M10")
    condicao(s["obras"]["celeiro"]["estado"] == "pronta" and s["vagas"] == 6
             and not s["pintos"] and not s["chocando"], "Abrigos fora do percurso")
    verificar(s, s, (), False, "mercearia")


def verificar(inicio, salvo, pedidos, entregue, local):
    gasto = sum(PRECOS[p] for p in pedidos)
    condicao(salvo["loc"] == local and salvo["carreira"] == inicio["carreira"]
             and salvo.get("avatar") == inicio.get("avatar"), "Local ou carreira divergente")
    condicao(salvo["dia"] == inicio["dia"] + int(entregue), "Dia diferente do esperado")
    condicao(salvo["ouro"] == inicio["ouro"] - gasto, f"Saldo inesperado {salvo['ouro']}")
    condicao(salvo["inv"] == inicio["inv"], "Compra ou entrega alterou a mochila")
    fila = {} if entregue else dict.fromkeys(pedidos, 1)
    condicao(salvo["entregas"] == fila, f"Fila divergente {salvo['entregas']}")
    antes = inicio["progresso"]["stats"]
    stats = salvo["progresso"]["stats"]
    for chave, valor in (("gasto_animal", gasto), ("comprou", len(pedidos)),
                         ("comprou_galinha", int("galinha" in pedidos)),
                         ("comprou_zebu", int("zebu" in pedidos)), ("entrega", int(entregue))):
        condicao(stats.get(chave, 0) == antes.get(chave, 0) + valor,
                 f"{chave} divergente {stats.get(chave, 0)}")
    aves, gado = salvo["aves"], salvo.get("gado", [])
    condicao(salvo["galinhas"] == len(aves) == len(gado) == int(entregue),
             "Animal ausente, antecipado ou duplicado")
    if entregue:
        condicao(aves[0]["dias"] == 0 and gado[0]["alim"] == salvo["dia"]
                 and salvo["obras"]["celeiro"] == inicio["obras"]["celeiro"],
                 "Entrega fora dos abrigos ou da manhã esperada")


def botoes(log, compra=None):
    pontos = {}
    for nome, x, y in re.findall(r"ILHA_VIVA_ANIMAL (\w+) (\d+) (\d+)", log):
        condicao(nome not in pontos and 0 < int(x) < 1170 and 0 < int(y) < 540,
                 f"Alvo de toque ambíguo ou fora da janela {nome}")
        pontos[nome] = (int(x), int(y))
    pagos = re.findall(r"ILHA_VIVA_ANIMAL_PAGO (\w+)", log)
    condicao(pagos == ([compra] if compra else []), f"Pagamentos inesperados {pagos}")
    return pontos


def tocar(xy, duplo=False):
    adb("logcat", "-c")
    comando = "input tap %d %d" % xy
    adb("shell", comando + " && " + comando if duplo else comando)


def foco(pasta, etapa):
    tratou_launcher = False
    for _ in range(15):
        janela = adb("shell", "dumpsys", "window").decode(errors="replace")
        if foco_do_jogo(janela):
            break
        if not tratou_launcher and launcher_sem_resposta(janela):
            tratou_launcher = True
            diagnostico = pasta / ("launcher_" + etapa)
            diagnostico.mkdir(exist_ok=True)
            preparar(diagnostico, apenas_launcher=True)
        time.sleep(.5)
    (pasta / f"foco_{etapa}.txt").write_text("\n".join(
        l for l in janela.splitlines() if "mCurrentFocus" in l or "mFocusedApp" in l))
    # No AVD descartável, identificar a janela sobreposta na
    # última leitura. Registrar o diagnóstico sem repetir a ação de compra.
    if not foco_do_jogo(janela):
        atual = next((l.strip() for l in janela.splitlines() if "mCurrentFocus=" in l),
                     "mCurrentFocus ausente")
        condicao(False, f"Janela do jogo sem foco em {etapa} • {atual[:180]}")


def painel(pasta, etapa, xy, marco, compra=None):
    if xy == A and not compra:
        # O jogo pode perder o foco após carregar a loja. Uma só pressão de
        # 120 ms no A. A confirmação de compra mantém os dois taps imediatos.
        foco(pasta, etapa)
        adb("logcat", "-c")
        adb("shell", "input", "swipe", *A, *A, 120)
    else:
        tocar(xy, duplo=bool(compra))
    marcos = ["ILHA_VIVA_ANIMAL " + marco + " "]
    if compra:
        marcos.append("ILHA_VIVA_ANIMAL_PAGO " + compra)
    if etapa in ("ver_zebu", "previa_zebu", "recibo_zebu"):
        marcos.append("ILHA_VIVA_CELEIRO " + CELEIRO)
    aguardar(pasta, etapa, *marcos)
    # O marcador de um botão pode anteceder outros no mesmo quadro. Capturar o
    # painel já composto e verificar também os efeitos do segundo toque.
    time.sleep(1.5)
    tela = foto(pasta, etapa)
    return botoes(aguardar(pasta, etapa, *marcos), compra), tela


def ficha(pasta, lista, etapa, animal, pode_pagar=True):
    item = "item_" + animal
    for i in range(6):
        if item in lista:
            break
        # As sementes mudam conforme a estação. Não supor uma página fixa.
        seta = "seguinte" if "seguinte" in lista else "anterior"
        lista, _ = painel(pasta, f"{etapa}_pagina{i}", lista[seta], "fechar")
    condicao(item in lista, f"Oferta não localizada {animal}")
    pontos, tela = painel(pasta, etapa, lista[item], "cancelar_animal")
    condicao(("confirmar_animal" in pontos) == pode_pagar, f"Confirmação indevida {etapa}")
    return pontos, tela


def ler():
    return adb("exec-out", "run-as", PKG, "cat", "files/save_slot1.json")


def conferir_save(pasta, etapa, pronto, inicio, pedidos, entregue, local):
    fim = time.monotonic() + 35
    while True:
        dados = ler()
        try:
            salvo = json.loads(dados)
        except json.JSONDecodeError:
            salvo = None
        if (salvo and pronto(salvo)) or time.monotonic() >= fim:
            (pasta / f"{etapa}.json").write_bytes(dados)
            condicao(salvo and pronto(salvo), f"Save não atualizado {etapa}")
            verificar(inicio, salvo, pedidos, entregue, local)
            print(pasta.name, etapa, salvo["dia"], salvo["ouro"], salvo["entregas"],
                  salvo["galinhas"], len(salvo.get("gado", [])), flush=True)
            return salvo
        time.sleep(0.5)  # Apenas releitura. Nenhum gesto é reenviado.


def continuar(pasta, atividade, etapa, local):
    adb("shell", "am", "force-stop", PKG)
    adb("logcat", "-c")
    adb("shell", "am", "start", "-n", atividade)
    aguardar(pasta, etapa + "_abrir", TITULO, FRAME)
    preparar(pasta)
    foto(pasta, etapa + "_titulo")
    foco(pasta, etapa + "_continuar")
    tocar((585, 232))
    aguardar(pasta, etapa, "ILHA_VIVA_CENA " + local)
    time.sleep(2)
    foto(pasta, etapa)


def percurso(pasta, roteiro):
    for nome, xy, alvo in roteiro:
        # Tocar as duas folhas visíveis acima da soleira, uma por carreira.
        if nome == "entrar_celeiro" and pasta.name == "masculino":
            xy = (310, 148)
        print(pasta.name, nome, xy, alvo, flush=True)
        tocar(xy)
        marcos = ["ILHA_VIVA_" + alvo]
        if nome in ("sair_loja", "sair_celeiro", "terreiro"):
            marcos.append("ILHA_VIVA_FAZENDA_CELEIRO " + CELEIRO)
        aguardar(pasta, nome, *marcos)
        time.sleep(1.25)
        foto(pasta, nome)
        # Registrar também o que entrou na câmera depois da parada, antes de
        # o próximo gesto limpar o log. Nunca reenviar o toque.
        if roteiro is VISITA:
            aguardar(pasta, nome, *marcos)


def carreira(pasta, atividade, slot):
    pasta.mkdir()
    inicio = json.loads(slot)
    adb("shell", "am", "force-stop", PKG)
    subprocess.run(["adb", "shell", "-T", f"run-as {PKG} sh -c 'cat > files/save_slot1.json'"],
                   input=slot, check=True, timeout=30)
    condicao(ler() == slot, "Save de entrada divergente")
    (pasta / "inicio.json").write_bytes(slot)
    continuar(pasta, atividade, "balcao", "mercearia (7, 8)")
    lista, _ = painel(pasta, "catalogo", A, "fechar")
    for animal in PRECOS:
        previa, _ = ficha(pasta, lista, f"ver_{animal}", animal)
        lista, _ = painel(pasta, f"cancelar_{animal}", previa["cancelar_animal"], "fechar")
    tocar(lista["fechar"])
    time.sleep(2)
    foto(pasta, "fechou")
    # A pausa do Android grava a carreira. Exigir hora nova para não aceitar
    # por engano o slot que foi copiado antes das duas prévias canceladas.
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    conferir_save(pasta, "cancelou", lambda d: d["minuto"] > inicio["minuto"],
                   inicio, (), False, "mercearia")
    continuar(pasta, atividade, "retomou", "mercearia (7, 8)")
    lista, _ = painel(pasta, "compras", A, "fechar")
    pedidos = []
    for animal in PRECOS:
        previa, imagem = ficha(pasta, lista, f"previa_{animal}", animal)
        pago, recibo = painel(pasta, f"recibo_{animal}", previa["confirmar_animal"],
                              "voltar_animal", animal)
        condicao(diferenca(imagem, recibo) > 0.2, "Recibo indistinto da prévia")
        pedidos.append(animal)
        conferir_save(pasta, "pago_" + animal, lambda d: animal in d["entregas"],
                       inicio, pedidos, False, "mercearia")
        lista, _ = painel(pasta, f"voltar_{animal}", pago["voltar_animal"], "fechar")
    # 252 moedas restantes. A ficha ainda abre, porém Pagar deve estar inativo.
    previa, _ = ficha(pasta, lista, "sem_saldo", "galinha", pode_pagar=False)
    lista, _ = painel(pasta, "voltar_sem_saldo", previa["cancelar_animal"], "fechar")
    tocar(lista["fechar"])
    time.sleep(2)
    continuar(pasta, atividade, "vespera", "mercearia (7, 8)")
    percurso(pasta, VOLTA)
    tocar(A)
    entrega = conferir_save(pasta, "entrega", lambda d: d["dia"] > inicio["dia"],
                            inicio, pedidos, True, "casa")
    time.sleep(2)
    foto(pasta, "amanhecer")
    aguardar(pasta, "amanhecer")
    continuar(pasta, atividade, "reabriu", "casa (3, 6)")
    percurso(pasta, VISITA)
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    atual = conferir_save(pasta, "pasto", lambda d: d["loc"] == "fazenda",
                          inicio, pedidos, True, "fazenda")
    condicao(atual["aves"] == entrega["aves"] and atual["gado"] == entrega["gado"],
             "Os animais mudaram após reabrir o mesmo dia")
    aguardar(pasta, "fim")
    return texturas_visiveis(pasta)


def texturas_visiveis(pasta):
    etapas = [t[0] for t in VISITA] + ["fim"]
    registros = "\n".join((pasta / f"{k}.log").read_text() for k in etapas)
    poses = sorted(set(re.findall(r"ILHA_VIVA_ZEBU (andar|repouso) (\S+)", registros)))
    condicao(poses and all(r in ZEBU for _, r in poses), f"Textura da zebu no pasto inválida {poses}")
    return poses


def executar(apk, slots, pasta):
    condicao(os.environ.get("GITHUB_ACTIONS") == "true"
             and adb("shell", "getprop", "ro.kernel.qemu").strip() == b"1"
             and adb("shell", "getprop", "ro.build.version.sdk").strip() == b"35",
             "Apenas emulador descartável API 35 da CI")
    condicao(PKG.encode() not in adb("shell", "pm", "list", "packages", PKG),
             "Emulador já contém uma instalação")
    condicao(adb("shell", "settings", "get", "global", "airplane_mode_on").strip() == b"1",
             "Sem modo avião")
    saves = {a: (slots / f"{a}.json").read_bytes() for a in MODOS}
    for nome, slot in saves.items():
        verificar_origem(json.loads(slot), nome)
    pasta.mkdir(parents=True, exist_ok=True)
    adb("shell", "settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
    adb("shell", "wm", "size", "540x1170")
    adb("shell", "wm", "density", 220)
    time.sleep(10)
    adb("install", "--no-incremental", apk)
    act = adb("shell", "cmd", "package", "resolve-activity", "--brief",
              "-a", "android.intent.action.MAIN", "-c", "android.intent.category.LAUNCHER",
              PKG).decode().strip().splitlines()[-1]
    condicao(act.startswith(PKG + "/"), act)
    adb("shell", "run-as", PKG, "mkdir", "-p", "files")
    with (pasta / "avisos.txt").open("w") as avisos:
        print(f"M10 Android API 35 avião | {apk.stat().st_size} bytes | SHA256 "
              f"{sha256(apk.read_bytes()).hexdigest()}", file=avisos, flush=True)
        for nome, slot in saves.items():
            try:
                poses = carreira(pasta / nome, act, slot)
            except Exception as erro:
                motivo = str(erro).partition("\n")[0][:320]
                print(f"M10_FALHA {nome} {type(erro).__name__} {motivo}",
                      file=avisos, flush=True)
                (pasta / "erro.png").write_bytes(adb("exec-out", "screencap", "-p"))
                raise
            print(f"M10_ARTE {nome} prévia, recibo e fachada na fazenda {CELEIRO} | pasto {poses}",
                  file=avisos, flush=True)
            aviso = (f"M10_ANDROID_OK {nome} {MODOS[nome]} save={sha256(slot).hexdigest()} "
                     "cancelou ambas, toque duplo, 1652→1352→252, sem saldo, "
                     "reabriu na véspera e após entrega, terreiro 1 galinha e pasto 1 zebu")
            print(aviso, file=avisos, flush=True)
            print(aviso, flush=True)


if __name__ == "__main__":
    executar(*map(Path, sys.argv[1:]))
