"""M12. No AVD da CI, uma única importação por carreira, antes da compra.
Da oficina até o amanhecer só há entradas de tela e leitura do estado.
"""
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

from animais_android_m10 import A, MODOS, PKG, adb, aguardar, condicao, continuar, foco, foto, ler, percurso, tocar


def importar(pasta, atividade, slot, local):
    dados = slot.read_bytes()
    adb("shell", "am", "force-stop", PKG)
    subprocess.run(["adb", "shell", "-T", f"run-as {PKG} sh -c 'cat > files/save_slot1.json'"],
                   input=dados, check=True, timeout=30)
    condicao(ler() == dados, "Falha ao copiar partida isolada")
    continuar(pasta, atividade, local, local)
    return json.loads(dados)


def abrir(pasta, nome, xy, destino, duplo=False):
    foco(pasta, nome)
    if xy == A:
        adb("logcat", "-c")
        adb("shell", "input", "swipe", *A, *A, 120)
    else:
        tocar(xy, duplo=duplo)
    marco = "ILHA_VIVA_OBRA " + destino + " "
    aguardar(pasta, nome, marco)
    time.sleep(1.4)
    foto(pasta, nome)
    log = aguardar(pasta, nome, marco)
    return {k: (int(x), int(y)) for k, x, y in re.findall(r"ILHA_VIVA_OBRA (\w+) (\d+) (\d+)", log)}


def conferir(pasta, nome, ouro, dia, pedidos, nivel, area):
    fim = time.monotonic() + 35
    while True:
        try:
            d = json.loads(ler())
            if d["dia"] == dia:
                break
        except json.JSONDecodeError:
            pass
        condicao(time.monotonic() < fim, "Não salvou a manhã")
        time.sleep(.6)
    (pasta / (nome + ".json")).write_text(json.dumps(d))
    condicao(d["ouro"] == ouro and d["entregas"] == pedidos
             and d["progresso"]["melhorias"].get(area, 0) == nivel,
             f'{nome} dia={dia} moedas={d["ouro"]} fila={d["entregas"]}')
    return d


# Rota medida com rua_lar_m12 no save do dia 617. Não avançar por tempo
# estimado. Cada trecho exige o sinal de chegada emitido pelos pés no APK.
ROTA = [
    ("01_soleira", (473, 298), "ANIMAL_PARADA oficina 11 8"),
    ("02_rua", (473, 330), "CENA fazenda (69, 19)"),
    ("03_bento", (489, 302), "ANIMAL_PARADA fazenda 66 20"),
    *[(f"{i:02}_rua", (457, 270), f"ANIMAL_PARADA fazenda {x} 20")
      for i, x in enumerate(range(62, 25, -4), 4)],
    ("14_curva", (489, 238), "ANIMAL_PARADA fazenda 23 19"),
    ("15_lavoura", (489, 238), "ANIMAL_PARADA fazenda 20 18"),
    ("16_subida", (585, 142), "ANIMAL_PARADA fazenda 20 14"),
    ("17_horta", (521, 206), "ANIMAL_PARADA fazenda 18 12"),
    ("18_terreiro", (553, 174), "ANIMAL_PARADA fazenda 17 9"),
    ("19_varanda", (432, 270), "ANIMAL_PARADA fazenda 13 9"),
    ("20_varanda", (304, 270), "ANIMAL_PARADA fazenda 9 9"),
    ("21_porta", (240, 270), "ANIMAL_PARADA fazenda 7 9"),
    ("22_sala", (240, 206), "CENA casa (8, 9)"),
    ("23_cama", (441, 266), "ANIMAL_PARADA casa 3 6"),
]


def gravar(pasta):
    # Reiniciar só o gravador ao atingir o limite de 180 s do AVD.
    # As capturas PNG por parada independem do encoder de vídeo do emulador.
    nome = f"/sdcard/m12_{pasta.name}"
    return subprocess.Popen(["adb", "shell", (
        f'for i in 1 2 3; do screenrecord --bit-rate 3000000 {nome}_$i.mp4 & '
        f'pid=$!; echo $pid > {nome}.pid; wait $pid || exit; '
        f'[ -f {nome}.fim ] && exit; done'
    )], stdout=(pasta / "gravar.log").open("w"), stderr=subprocess.STDOUT)


def terminar(pasta, proc):
    nome = f"/sdcard/m12_{pasta.name}"
    if proc.poll() is None:
        adb("shell", f'touch {nome}.fim; pid=$(cat {nome}.pid); '
            f'if [ "$(cat /proc/$pid/comm)" = screenrecord ]; then kill -2 "$pid"; fi')
    proc.wait(timeout=35)
    for i in range(1, 4):
        filme = f"{nome}_{i}.mp4"
        if adb("shell", f"if test -s {filme}; then echo sim; fi").strip() == b"sim":
            adb("pull", filme, pasta / f"percurso_{i}.mp4")


def provar(slots, pasta, atividade, avatar):
    pasta.mkdir(parents=True)
    area, custo, premio = "casa", 9000, 400
    item = "item_mel_casa"
    pedido = {"mel_casa": 1}
    d = importar(pasta, atividade, slots / f"{avatar}_oficina.json", "oficina")
    dia, ouro = d["dia"], d["ouro"]
    condicao(d["carreira"]["modo"] == MODOS[avatar] and not d["entregas"]
             and d["progresso"]["melhorias"]["casa"] == 2 and d["loc"] == "oficina", "Carreira ou fila")
    loja = abrir(pasta, "loja", A, item)
    ficha = abrir(pasta, "proposta", loja[item], "cancelar_reforma")
    loja = abrir(pasta, "cancelou", ficha["cancelar_reforma"], item)
    tocar(loja["fechar"])
    time.sleep(1.8)
    # Provar o cancelamento com gravação nova, não com a cópia inicial.
    adb("shell", "input", "keyevent", "KEYCODE_HOME")
    time.sleep(2)
    sem = conferir(pasta, "sem_custo", ouro, dia, {}, 2, area)
    condicao(sem["minuto"] > d["minuto"], "Cancelamento não persistiu")
    continuar(pasta, atividade, "apos_cancelar", "oficina (12, 5)")
    proc = gravar(pasta)
    try:
        loja = abrir(pasta, "retornou", A, item)
        ficha = abrir(pasta, "nova_proposta", loja[item], "confirmar_reforma")
        recibo = abrir(pasta, "recibo", ficha["confirmar_reforma"], "voltar_reforma", True)
        pago = conferir(pasta, "reserva", ouro-custo, dia, pedido, 2, area)
        lista = abrir(pasta, "voltar", recibo["voltar_reforma"], "fechar")
        condicao(item not in lista, "Oferta repetida")
        tocar(lista["fechar"])
        time.sleep(2)
        foto(pasta, "00_oficina")
        percurso(pasta, ROTA)
        foco(pasta, "dormir")
        adb("shell", "input", "swipe", *A, *A, 120)
        novo = ouro - custo + premio
        manha = conferir(pasta, "entrega", novo, dia+1, {}, 3, area)
        condicao(manha["loc"] == "casa" and manha["inv"] == pago["inv"] == d["inv"], "Sala ou mochila")
        time.sleep(2)
        foto(pasta, "24_manha")
        continuar(pasta, atividade, "25_depois", "casa (3, 6)")
        fim = conferir(pasta, "retomada", novo, dia+1, {}, 3, area)
        condicao(fim["inv"] == manha["inv"] and fim["carreira"] == d["carreira"], "Retomada")
    finally:
        terminar(pasta, proc)
    print(f"M12_ANDROID_OK {avatar} cancelou, duplo, {len(ROTA)} trechos, entrega e reabertura "
          f"{ouro}→{ouro-custo}→{novo} dia={dia+1}", flush=True)


def galinheiro(slots, pasta, atividade, avatar):
    """Ramo independente do mesmo save de carreira antes da última reforma da casa."""
    pasta.mkdir(parents=True)
    item = "item_ampliacao"
    d = importar(pasta, atividade, slots / f"{avatar}_oficina.json", "oficina")
    dia, ouro = d["dia"], d["ouro"]
    condicao(d["vagas"] == 6 and not d["entregas"], "Vagas iniciais")
    loja = abrir(pasta, "loja", A, item)
    ficha = abrir(pasta, "proposta", loja[item], "cancelar_reforma")
    loja = abrir(pasta, "cancelou", ficha["cancelar_reforma"], item)
    ficha = abrir(pasta, "segunda", loja[item], "confirmar_reforma")
    recibo = abrir(pasta, "recibo", ficha["confirmar_reforma"], "voltar_reforma", True)
    pago = conferir(pasta, "reserva", ouro-600, dia, {"ampliacao": 1}, 2, "casa")
    condicao(pago["vagas"] == 6 and pago["inv"] == d["inv"], "Capacidade antecipada ou materiais")
    lista = abrir(pasta, "voltar", recibo["voltar_reforma"], "fechar")
    condicao(item not in lista, "Segunda ampliação indevida")
    tocar(lista["fechar"])
    time.sleep(2)
    percurso(pasta, ROTA)
    foco(pasta, "dormir")
    adb("shell", "input", "swipe", *A, *A, 120)
    manha = conferir(pasta, "entrega", ouro-600, dia+1, {}, 2, "casa")
    condicao(manha["vagas"] == 8 and manha["loc"] == "casa", "Entrega")
    time.sleep(2)
    continuar(pasta, atividade, "depois", "casa (3, 6)")
    fim = conferir(pasta, "retomada", ouro-600, dia+1, {}, 2, "casa")
    condicao(fim["vagas"] == 8 and fim["carreira"] == d["carreira"], "Recarga")
    print(f"M13_ANDROID_OK {avatar} vagas=6→8 caixa={ouro}→{ouro-600} dia={dia+1}", flush=True)


if __name__ == "__main__":
    condicao(os.environ.get("GITHUB_ACTIONS") == "true"
             and adb("shell", "getprop", "ro.kernel.qemu").strip() == b"1"
             and adb("shell", "getprop", "ro.build.version.sdk").strip() == b"35"
             and adb("shell", "settings", "get", "global", "airplane_mode_on").strip() == b"1",
             "Somente emulador API 35 descartável em modo avião")
    act = adb("shell", "cmd", "package", "resolve-activity", "--brief",
              "-a", "android.intent.action.MAIN", "-c", "android.intent.category.LAUNCHER",
              PKG).decode().strip().splitlines()[-1]
    condicao(act.startswith(PKG + "/"), act)
    for nome in MODOS:
        provar(Path(sys.argv[1]), Path(sys.argv[2]) / nome, act, nome)
    for nome in MODOS:
        galinheiro(Path(sys.argv[1]), Path(sys.argv[2]) / ("galinheiro_" + nome), act, nome)
