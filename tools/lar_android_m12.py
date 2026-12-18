"""M12. Testes só no AVD descartável da CI depois da regressão M10.

A entrada na oficina e a volta até a cama vêm de lar_m12.gd. São duas
provas independentes. O pedido salvo na oficina deve corresponder ao
que foi levado até a cama no Godot. Não simular a caminhada no Android.
"""
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

from animais_android_m10 import A, MODOS, PKG, adb, aguardar, condicao, continuar, foco, foto, ler, tocar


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


def provar(slots, pasta, atividade, avatar):
    pasta.mkdir(parents=True)
    casa = avatar == "feminino"
    area, custo, premio = ("casa", 700, 60) if casa else ("cozinha", 900, 0)
    item = "item_mel_" + area
    pedido = {"mel_" + area: 1}
    d = importar(pasta, atividade, slots / f"{avatar}_oficina.json", "oficina")
    dia, ouro = d["dia"], d["ouro"]
    condicao(d["carreira"]["modo"] == MODOS[avatar] and not d["entregas"], "Carreira ou fila")
    loja = abrir(pasta, "loja", A, item)
    ficha = abrir(pasta, "proposta", loja[item], "cancelar_reforma")
    loja = abrir(pasta, "cancelou", ficha["cancelar_reforma"], item)
    conferir(pasta, "sem_custo", ouro, dia, {}, 0, area)
    ficha = abrir(pasta, "nova_proposta", loja[item], "confirmar_reforma")
    abrir(pasta, "recibo", ficha["confirmar_reforma"], "voltar_reforma", True)
    continuar(pasta, atividade, "vespera", "oficina")
    pago = conferir(pasta, "reserva", ouro-custo, dia, pedido, 0, area)
    cama = importar(pasta, atividade, slots / f"{avatar}_casa.json", "casa")
    for k in ["dia", "ouro", "entregas", "inv"]:
        condicao(cama[k] == pago[k], f"Reservas divergentes em {k}")
    foco(pasta, "dormir")
    adb("shell", "input", "swipe", *A, *A, 120)
    novo = ouro - custo + premio
    conferir(pasta, "entrega", novo, dia+1, {}, 1, area)
    time.sleep(1.2)
    foto(pasta, "manha")
    continuar(pasta, atividade, "depois", "casa")
    conferir(pasta, "retomada", novo, dia+1, {}, 1, area)
    print(f"M12_ANDROID_OK {avatar} {area} cancelou, duplo, reserva, entrega e reabertura "
          f"{ouro}→{ouro-custo}→{novo} dia={dia+1}", flush=True)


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
