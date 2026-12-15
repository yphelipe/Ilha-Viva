"""Encomenda no APK instalado. O host produz os quatro saves pela rota36."""
import json
import os
from pathlib import Path
import re
import sys
import time

from cura_android import ALVO, abrir, instalar, ler, tocar
from quadra_android_g2b import PKG, adb, condicao, esperar, foto

RESERVA = "files/reserva_mudas.json"


def aviso(msg):
    print("::notice title=Entreposto Android::" + msg, flush=True)


def log():
    return adb("logcat", "-d", "-v", "brief").decode(errors="replace")


def entrar(act,pasta,nome):
    abrir(act,pasta,nome)
    esperar("ILHA_VIVA_CENA entreposto ")


def registrar(pasta, nome, atos):
    linhas = log()
    (pasta / (nome + ".log")).write_text(linhas)
    reais = re.findall(r"ILHA_VIVA_MUDAS_ATO (\w+)", linhas)
    condicao(reais == atos, f"{nome} atos={reais}")
    condicao("SCRIPT ERROR:" not in linhas, nome + " erro Godot")
    foto(pasta, nome)


def salvar(pasta, nome, inicial, pago):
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
    chaves = ("dia", "loc")
    condicao(inicial.get("avatar","feminino") == dado.get("avatar","feminino"), nome + " mudou de avatar")
    condicao(all(inicial[k] == dado[k] for k in chaves), nome + " mudou de dia, avatar ou sala")
    inv = inicial["inv"].copy()
    inv["nabo"] = 1 - int(pago)
    condicao(dado["inv"] == inv and dado["ouro"] == 270 + 165*int(pago), nome + " estoque ou caixa")
    st = dado["progresso"]["stats"]
    condicao(st.get("muda_envio") == (5 if pago else None) and
             st.get("muda_peso") == (None if pago else 2), nome + " ordem divergente")
    return dado


def duplo(x, y):
    adb("shell", f"input tap {x} {y}; input tap {x} {y}")
    time.sleep(2)


def visita(act, slots, pasta, avatar):
    origem = slots / (avatar + "_longe.json")
    inicial = json.loads(origem.read_bytes())
    condicao(inicial["loc"]=="entreposto" and inicial.get("avatar","feminino")==avatar and inicial["inv"]["nabo"]==1,
             "Sem nabo da horta")
    x,y,porta_x,porta_y = [int(i)*2 for i in origem.with_suffix(".xy").read_text().split()]
    instalar(origem)
    entrar(act, pasta, avatar+"_chegada")
    # 10 casas até o móvel. Interromper antes da chegada e observar parado.
    adb("shell", f"input tap {x} {y}; input swipe 104 427 104 280 420")
    esperar("ILHA_VIVA_MUDAS_CANCELAR")
    time.sleep(4)
    condicao("ILHA_VIVA_MUDAS_PARADA (15, 8)" not in log(), "Trajeto retomado")
    registrar(pasta, avatar+"_cancelar", [])
    # De volta ao eixo da saída por toque no piso livre.
    adb("logcat","-c")
    tocar(porta_x, porta_y)
    esperar("ILHA_VIVA_MUDAS_PARADA (5, 9)")
    adb("shell","input","swipe",104,390,104,532,530)
    esperar("ILHA_VIVA_MUDAS_PORTA fazenda")
    time.sleep(2)
    foto(pasta, avatar+"_rua")
    adb("shell","input","swipe",104,427,104,230,1150)
    esperar("ILHA_VIVA_MUDAS_PORTA entreposto")
    time.sleep(2)
    adb("logcat","-c")
    tocar(x,y)
    esperar("ILHA_VIVA_MUDAS_PARADA (15, 8)")
    time.sleep(2)
    registrar(pasta, avatar+"_aproximar", [])
    previo = salvar(pasta, avatar+"_antes", inicial, False)
    condicao([int(i//16) for i in previo["pos"]]==[15,8], "Fora do centro")
    entrar(act,pasta,avatar+"_retomar")
    duplo(x,y)
    esperar("ILHA_VIVA_MUDAS_ATO expedir")
    registrar(pasta,avatar+"_primeira",["expedir"])
    final = salvar(pasta,avatar+"_depois",previo,True)
    entrar(act,pasta,avatar+"_reabrir")
    tocar()
    tocar(x,y)
    registrar(pasta,avatar+"_repetir",[])
    salvar(pasta,avatar+"_sem_duplicar",final,True)
    aviso(avatar+" cancelamento, portas, aproximação, retomada antes e depois, centro por toque OK")
    # Cada combinação usa um ramo independente da mesma safra.
    for coluna in [14,15,16]:
        arq=slots / f"{avatar}_{coluna}.json"
        base=json.loads(arq.read_bytes())
        condicao([int(i//16) for i in base["pos"]]==[coluna,8] and base["facing"]=="cima",str(coluna))
        for via in ["A","toque"]:
            if coluna==15 and via=="toque":
                continue
            nome=f"{avatar}_{coluna}_{via}"
            instalar(arq)
            entrar(act,pasta,nome+"_antes")
            duplo(1090,460) if via=="A" else duplo(x,y)
            esperar(f"ILHA_VIVA_MUDAS_ATO expedir {avatar} ({coluna}, 8)")
            registrar(pasta,nome,["expedir"])
            salvo=salvar(pasta,nome,base,True)
            condicao(salvo["pos"]==base["pos"],"Andou já ao alcance")
            aviso(nome+" nabo 1→0 ouro 270→435")
    aviso("MUDAS_ANDROID_OK "+avatar+" 6/6")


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
        for linha in [l for l in linhas.splitlines() if "ILHA_VIVA_MUDAS_" in l or "SCRIPT ERROR" in l][-8:]:
            aviso(linha[:220])
        foto(pasta,"erro")
        print("::error title=Entreposto Android::"+str(exc)[:480])
        raise
    finally:
        adb("shell","am","force-stop",PKG)
        adb("shell","run-as",PKG,"mv",RESERVA,ALVO)


if __name__=="__main__":
    main(Path(sys.argv[1]),Path(sys.argv[2]))
