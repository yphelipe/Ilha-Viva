"""Reabre uma partida percorrida em desktop no mesmo APK das provas de boot."""
import json
import re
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


def atravessar(pasta):
    # Mesmo enquadramento de 1170×540 do ensaio da roça. A câmera
    # encosta no limite leste e acompanha o pé somente na vertical.
    foto(pasta, "cabo_inicio")
    for nome, toque, y in [("ida", 130, 814), ("volta", 386, 878)]:
        adb("logcat", "-c")
        adb("shell", "input", "tap", 962, toque)
        esperar("ILHA_VIVA_PARADA")
        esperar("ILHA_VIVA_MARCHA")
        log = adb("logcat", "-d", "-v", "brief").decode(errors="replace")
        paradas = re.findall(r"ILHA_VIVA_PARADA t=\d+ y=([0-9.]+) alvo=121,", log)
        condicao(paradas and abs(float(paradas[-1])-y)<0.06, f"Parada fora do istmo {paradas}")
        marcha = re.findall(r"ILHA_VIVA_MARCHA n=(\d+) p50_ms=([\d.]+) p95_ms=([\d.]+) draws=(\d+)",log)
        condicao(marcha, "Sem amostras de marcha")
        n,p50,p95,draws = marcha[-1]
        memoria = adb("shell", "dumpsys", "meminfo", PKG).decode(errors="replace")
        (pasta / f"cabo_{nome}.txt").write_text(log+"\n"+memoria)
        pss = re.search(r"TOTAL PSS:\s+(\d+)",memoria)
        foto(pasta, "cabo_"+nome)
        print(f"::notice title=Cabo {nome}::y={y} n={n} p50_ms={p50} p95_ms={p95} draws={draws} PSS_KiB={pss[1] if pss else 'indisponível'}")


def ensaiar(slot, pasta, cabo=False, oficio=False, tinta=False, fibras=False, bako=False, rede=False, broa=False, regiao="", vila=""):
    condicao(os.getenv("GITHUB_ACTIONS") == "true" and
             adb("shell", "getprop", "ro.kernel.qemu").strip() == b"1", "Somente emulador descartável")
    condicao(adb("shell", "settings", "get", "global", "airplane_mode_on").strip() == b"1", "Sem modo avião")
    condicao("ANDROID_ABERTURAS_OK" in (pasta / "aberturas.log").read_text(), "Prólogos incompletos")
    dados = json.loads(slot)
    if regiao=="baunilha":
        stats=dados["progresso"]["stats"]
        condicao(dados["loc"]=="cura" and dados["facing"]=="cima"
                 and stats["vagem_escaldada"]==dados["dia"] and "vagem_abafada" not in stats,
                 "A arca não está livre ou falta a vagem")
    elif regiao=="mel":
        condicao(dados["loc"]=="apiario" and dados["facing"]=="cima" and
                 0 < dados["progresso"]["stats"]["mel_filtrado"] <= dados["dia"]*1440+dados["minuto"]
                 and not dados["inv"].get("mel_serra"), "Envase ainda indisponível")
    elif regiao=="mangue":
        condicao(dados["loc"]=="fazenda" and dados["facing"]=="cima" and dados["minuto"]<720
                 and not dados["inv"].get("salicornia"), "Fora da vazante ou recurso já colhido")
    elif vila:
        condicao(dados["loc"]==vila and dados["ouro"]==(250 if vila=="mercearia" else 160), "Slot da vila divergente")
    elif broa:
        condicao(dados["loc"]=="padaria" and dados["facing"]=="cima"
                 and dados["progresso"]["stats"]["fornada_praca"]>0 and not dados["inv"].get("broa"),
                 "Posição ou estoque incorretos para retirar a broa")
    elif rede:
        condicao(dados["loc"]=="remendos" and dados["facing"]=="cima"
                 and dados["progresso"]["stats"]["rede_do_teo"]==4, "Bancada sem corda")
    elif bako:
        st = dados["progresso"]["stats"]
        condicao(dados["loc"]=="trancado" and dados["dia"]==2 and st["fibra_seca"]==2
                 and "fibra_aula" not in st, "Visita a Bako fora da etapa de ensino")
    elif fibras:
        st = dados["progresso"]["stats"]
        condicao(dados["loc"]=="secagem" and dados["dia"]==2 and dados["facing"]=="cima"
                 and st["fibra_tendal"]==1 and "fibra_seca" not in st, "Tendal fora da etapa de retirada")
    elif tinta:
        condicao(dados["loc"]=="tinturaria" and dados["dia"]==2 and dados["facing"]=="cima"
                 and dados["progresso"]["stats"]["tinta_passo"]==5, "Faixa ausente")
    elif oficio:
        condicao(dados["pos"]==[168,158] and dados["dia"]==5 and dados["facing"]=="cima"
                 and dados["progresso"]["stats"]["oficio_lote"]==4, "Peneira incorreta")
    elif cabo:
        condicao(dados["pos"] == [1944,878] and dados["dia"]==1 and dados["ferramenta"]==3
                 and dados["ouro"]==250 and dados["inv"]["semente_nabo"]==12, "Partida fora do istmo")
    else:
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
        titulo = foto(pasta, "cabo_titulo" if cabo else "g2b_titulo")
        adb("shell", "input", "tap", 585, 232)
        if regiao:
            esperar("ILHA_VIVA_CENA " + dados["loc"] + " ")
        time.sleep(9)
        if regiao:
            from PIL import Image
            apiario = regiao=="mel"
            quadro = {"baunilha":"arca","mel":"envase","mangue":"raizes"}[regiao]
            ref = Image.open(f"boot_out/{regiao}/{quadro}_2x.png").convert("RGB")
            antes = foto(pasta, quadro)
            area = (382,120,767,330)
            dx = 9 if regiao in ("baunilha","mel") else 0
            erro = min(diferenca(ref.crop(area), antes.crop((382+x,120+y,767+x,330+y)))
                       for x in range(dx-3,dx+4) for y in range(-3,4))
            condicao(erro < 22, f"{quadro} divergente no emulador, {erro:.2f}")
            adb("shell", "input", "tap", 1090, 460)
            if regiao=="baunilha":
                esperar("ILHA_VIVA_BAUNILHA abafar")
            else:
                esperar("ILHA_VIVA_NATUREZA "+("envasar 0 1" if apiario else "cortar 1 0"))
            time.sleep(1)
            foto(pasta, quadro+"_retirada")
            print(f"::notice title=Natureza Android::{quadro} em modo avião, RGB {erro:.2f}, interação por A")
            return
        elif vila:
            from PIL import Image
            atual = foto(pasta, vila)
            ref = Image.open(f"boot_out/vila/{vila}_2x.png").convert("RGB")
            caixa = (326,35,830,387) if vila=="teo" else (135,35,875,390)
            a,b,c,d = caixa
            erro = min(diferenca(ref.crop(caixa), atual.crop((a+x,b+y,c+x,d+y)))
                       for x in range(6,13) for y in range(-2,3))
            condicao(erro<18, f"{vila} divergente no Android {erro:.2f}")
            print(f"::notice title=Interior Android::{vila} offline RGB {erro:.2f}")
            return
        if broa:
            from PIL import Image
            forno = foto(pasta,"forno")
            ref = Image.open("boot_out/broa/pronto_2x.png").convert("RGB")
            area = (330,96,800,346)
            erro = min(diferenca(ref.crop(area), forno.crop((330+x,96+y,800+x,346+y)))
                       for x in range(6,13) for y in range(-2,3))
            condicao(erro < 22, f"Padaria divergente no emulador, {erro:.2f}")
            adb("shell", "input", "tap", 1090, 460)
            esperar("ILHA_VIVA_BROA tirar 1")
            foto(pasta,"broa_retirada")
            print(f"::notice title=Broa Android::Modo avião, padaria RGB {erro:.2f}, interação por A")
            return
        if rede:
            from PIL import Image
            antes = foto(pasta,"rede_teo")
            ref = Image.open("boot_out/pescadores/feminino/galpao_2x.png").convert("RGB")
            regiao = (374,136,776,330)
            erro = min(diferenca(ref.crop(regiao), antes.crop((374+x,136+y,776+x,330+y)))
                       for x in range(6,13) for y in range(-2,3))
            condicao(erro < 22, f"Galpão do Teo divergente no emulador, {erro:.2f}")
            adb("shell", "input", "tap", 1090, 460)
            esperar("ILHA_VIVA_PESCADORES rede remendada")
            foto(pasta,"rede_consertada")
            print(f"::notice title=Pescadores Android::Modo avião, galpão RGB {erro:.2f}, rede remendada por A")
            return
        if bako:
            from PIL import Image
            sala = foto(pasta,"trancado")
            ref = Image.open("boot_out/fibras/feminino/bako_2x.png").convert("RGB")
            regiao = (374,136,776,260)
            erro = min(diferenca(ref.crop(regiao), sala.crop((374+x,136+y,776+x,260+y)))
                       for x in range(6,13) for y in range(-2,3))
            condicao(erro < 22, f"Casa de trançado divergente, {erro:.2f}")
            # Só a faixa da caminhada, sem jogador, janela, HUD ou relógio.
            area = (615,268,798,334)
            for i in range(12):
                time.sleep(0.8)
                atual = foto(pasta,"bako_marcha")
                delta = diferenca(sala.crop(area),atual.crop(area))
                if delta > 6:
                    break
            condicao(delta > 6, f"Sem movimento de Bako na faixa de trabalho, {delta:.2f}")
            print(f"::notice title=Bako Android::Dia 2, modo avião, sala RGB {erro:.2f}, movimento {delta:.2f}")
            return
        if fibras:
            from PIL import Image
            antes = foto(pasta,"tendal_pronto")
            ref = Image.open("boot_out/fibras/feminino/pronto_2x.png").convert("RGB")
            regiao = (374,136,776,330)
            erro = min(diferenca(ref.crop(regiao), antes.crop((374+x,136+y,776+x,330+y)))
                       for x in range(6,13) for y in range(-2,3))
            condicao(erro < 22, f"Galpão divergente no emulador, {erro:.2f}")
            adb("shell", "input", "tap", 1090, 460)
            esperar("ILHA_VIVA_FIBRAS secagem retirada")
            time.sleep(2)
            depois = foto(pasta,"tendal_vazio")
            area = (620,260,742,296)
            difer = diferenca(antes.crop(area),depois.crop(area))
            condicao(difer > 4, f"Tendal sem mudança após A, {difer:.2f}")
            print(f"::notice title=Tendal Android::Dia 2, modo avião, galpão RGB {erro:.2f}, retirada por A, mudança {difer:.2f}")
            return
        if tinta:
            quadro = foto(pasta, "faixa")
            # Mesmo centro no aparelho e na captura 2× do percurso. O HUD
            # e os atores em movimento ficam fora da comparação de cenário.
            from PIL import Image
            ref = Image.open(os.environ["TINTURA_REFERENCIA"]).convert("RGB")
            recorte = (308, 134, 650, 326)
            valor = min(diferenca(ref.crop(recorte), quadro.crop((308+dx,134+dy,650+dx,326+dy)))
                        for dx in range(6,13) for dy in range(-2,3))
            condicao(valor < 22, f"Sala Android divergente, erro médio {valor:.2f}")
            print(f"::notice title=Interior Android::Erro médio RGB {valor:.2f} da janela ao tear")
            esperar("ILHA_VIVA_KANTO_VISIVEL")
            adb("shell", "input", "tap", 1090, 460)
            esperar("ILHA_VIVA_TINTURA +2 sementes")
            foto(pasta, "sementes")
            print("::notice title=Tinturaria::Modo avião, dia 2, vitrine e troca por A")
            return
        if oficio:
            foto(pasta, "peneira")
            adb("shell", "input", "tap", 1090, 460)
            esperar("ILHA_VIVA_OFICIO +1 adubo")
            foto(pasta, "adubo")
            print("::notice title=Ofício::Modo avião, dia 5, retomada e retirada por A")
            return
        if cabo:
            atravessar(pasta)
            return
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
    if "--vila" in sys.argv:
        for nome in ("mercearia","teo","oficina"):
            ensaiar((Path(sys.argv[1]) / (nome+".json")).read_bytes(), Path(sys.argv[2]), vila=nome)
        sys.exit(0)
    ensaiar(Path(sys.argv[1]).read_bytes(), Path(sys.argv[2]), "--cabo" in sys.argv, "--oficio" in sys.argv, "--tinturaria" in sys.argv, "--fibras" in sys.argv, "--bako" in sys.argv, "--rede" in sys.argv, "--broa" in sys.argv,
            "baunilha" if "--baunilha" in sys.argv else "mel" if "--mel" in sys.argv else "mangue" if "--mangue" in sys.argv else "")
