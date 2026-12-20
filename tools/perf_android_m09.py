"""APK de referência × atual no mesmo emulador descartável. Três pares AB, BA, AB.

ILHA_PERFIL_BASE seleciona apenas builds validadas. Sem o parâmetro fica a M09.

Os APKs continuam intactos. Ambos registram o primeiro quadro, 120 quadros e
o p50/p95 de cada marcha. Não juntar percentis de trechos como se fossem frames.
"""
import json
import math
import os
import re
import shlex
import subprocess
import sys
import time
from hashlib import sha256
from pathlib import Path
from statistics import median

from aberturas_android_mm38 import condicao, foto
from medir_apk_mm45 import medir as medir_apk
from percurso_android_mm35 import PACOTE_ATIVO as PKG, adb, preparar

PASTA = Path("perfil")
SLOT = Path("entrada/roca.json")
# ID de execução, SHA-256 do APK descompactado e bytes físicos do arquivo.
REFERENCIAS = {
    "cb813b7e": (50491970296, "8ad66c3f67c060a66a658c7ae4e0c38b37f6e0e7d2e592cc1b330e479abb48fb", 41_948_898),
    "e3c3b842": (50357162973, "e22003bf1b97b15c50f06271045a68b67d8fedfe3973fc3cf7a9f9b6bfad0654", 41_944_802),
    "4c884d5e": (50287951294, "d94a5e8a7f4eeec4e470efcf401d5ded6288aeb12864878df988e69e11b3d40b", 41_932_343),
    "e15759b7": (50095290446, "b8ce8a2a129e6c41bdaf510bf637aabe1f1a67fd75c181f50b972b8767fffbd5", 41_794_049),
    "f97adef9": (50170598778, "a599c15d5704e1a2c00ceb180d47a1444ae3c00d893bb6c6389abe2fb082af3c", 41_882_676),
    "fb2e80cb": (50190394371, "74f18b830ec9bff94ea67e462691d14415de92e2f55d96ffd38c5a6dc06f98ca", 41_911_676),
}
# Quando conhecido, recuperar o arquivo pelo ID do artefato da execução.
ARTEFATOS = {50491970296: 17311337875, 50357162973: 17255955075, 50287951294: 17222432782, 50190394371: 17179757963}
BASE = os.environ.get("ILHA_PERFIL_BASE", "e15759b7")
RUN_BASE, SHA_BASE, BYTES_BASE = REFERENCIAS[BASE]
VERSOES = (BASE, "atual")
ORDEM = VERSOES + VERSOES[::-1] + VERSOES
FAZENDA = "ILHA_VIVA_CENA fazenda (10, 11)"
TITULO = "ILHA_VIVA_BOOT_READY|titulo"
FRAME = "ILHA_VIVA_BOOT_FRAME"
TEMPOS = r"p50_ms=([\d.]+) p95_ms=([\d.]+) draws=(\d+)"


def registrar(texto):
    print(texto, flush=True)
    with (PASTA / "avisos.txt").open("a") as saida:
        print(texto, file=saida)


def verificar_slot(d):
    condicao(d["loc"] == "fazenda" and d["pos"] == [168, 190] and d["dia"] == 1
             and d["ferramenta"] == 3 and d["avatar"] == "masculino"
             and d["carreira"]["modo"] == "vida_livre" and d["agua"] == 13
             and d["energia"] == 79 and d["inv"]["semente_nabo"] == 9
             and d["solo"] == [[x, 12, 1, 1, "nabo", 0, 0] for x in range(8, 11)],
             "Save fora do percurso de três nabos da M09")


def aguardar(pasta, etapa, *marcos, prazo=75):
    fim = time.monotonic() + prazo
    falhas = 0
    while True:
        try:
            dados = adb("logcat", "-d", "-v", "epoch")
        except subprocess.CalledProcessError as erro:
            # ADB pode interromper um dump no emulador. Reler o mesmo buffer,
            # sem aceitar saída parcial nem repetir instalação, toque ou gesto.
            if erro.returncode != 255 or falhas >= 2 or time.monotonic() + 0.6 >= fim:
                raise
            falhas += 1
            with (pasta / "releituras.txt").open("a") as log_falhas:
                print(etapa, "logcat 255, releitura", falhas, file=log_falhas)
            time.sleep(0.6)
            continue
        linhas = dados.decode(errors="replace").splitlines()
        erros = [l for l in linhas if "godot" in l.lower()
                 and any(s in l for s in ("SCRIPT ERROR:", "Parse Error:", "Compile Error:"))]
        log = "\n".join(l for l in linhas if "ILHA_VIVA_" in l or "IVPERF" in l)
        pronto = all(s in log for s in marcos)
        if erros or pronto or time.monotonic() >= fim:
            (pasta / (etapa + ".log")).write_text(log + "\n" + "\n".join(erros))
            condicao(not erros, erros[:3])
            condicao(pronto, f"{pasta}/{etapa}: sem {marcos}; últimos eventos {log[-300:]}")
            return log
        time.sleep(0.6)


def instante_ms(log, marco):
    # Todos os carimbos vêm do mesmo relógio do Android, sem o atraso de polling.
    linhas = [l for l in log.splitlines() if marco in l]
    condicao(len(linhas) == 1, f"Esperado um marco {marco}, obtidos {len(linhas)}")
    return round(1000 * float(linhas[0].split()[0]))


def etapas_abertura(log):
    inicio = instante_ms(log, "IVPERF")
    cena = instante_ms(log, TITULO)
    quadro = instante_ms(log, FRAME)
    condicao(inicio < cena <= quadro < inicio + 90000, "Ordem ou duração de abertura inválida")
    # READY ocorre no fim de _ready. A primeira fase inclui o lançamento do
    # processo e a montagem da cena. A segunda inclui a espera até frame_post_draw.
    return dict(total=quadro-inicio, ate_ready=cena-inicio, ate_frame=quadro-cena)


def carregar_partida(log):
    ms = instante_ms(log, FAZENDA) - instante_ms(log, "IVPERF")
    condicao(0 < ms < 75000, "Tempo inválido entre Continuar e a entrada na fazenda")
    return ms


def foco_do_jogo(janelas):
    # mFocusedApp pode continuar apontando ao jogo sob um alerta do sistema.
    return any("mCurrentFocus=Window{" in l and PKG + "/" in l for l in janelas.splitlines())


def continuar(pasta):
    # Fazer a preparação fora das medições de abertura, título e retomada.
    # O aviso de imersão ou do launcher pode interceptar o primeiro toque.
    preparar(pasta)
    foto(pasta, "titulo")
    for _ in range(10):
        janelas = adb("shell", "dumpsys", "window").decode(errors="replace")
        if foco_do_jogo(janelas):
            break
        time.sleep(0.5)
    (pasta / "foco.txt").write_text("\n".join(l for l in janelas.splitlines()
                                             if "mCurrentFocus" in l or "mFocusedApp" in l))
    condicao(foco_do_jogo(janelas), "Janela do jogo sem foco antes de Continuar")
    adb("logcat", "-c")
    adb("shell", "log -t IVPERF CONTINUAR; input tap 585 232")
    # Um único acionamento. Nunca repetir um toque sem confirmação.
    return carregar_partida(aguardar(pasta, "partida", "IVPERF", FAZENDA))


def tempos(n, a, b, draws):
    condicao(0 < float(a) <= float(b) and int(n) > 0, "Tempos inválidos")
    return dict(n=int(n), p50_ms=float(a), p95_ms=float(b), draws=int(draws))


def marcha(log, alvo):
    paradas = re.findall(r"ILHA_VIVA_PARADA t=\d+ y=([\d.]+) alvo=(\d+),(\d+)", log)
    condicao(len(paradas) == 1 and abs(float(paradas[0][0]) - 190) < .06
             and list(map(int, paradas[0][1:])) == [alvo, 11], f"Desvio de rota {paradas}")
    leituras = re.findall(r"ILHA_VIVA_MARCHA n=(\d+) " + TEMPOS, log)
    condicao(len(leituras) == 1, f"Trecho incompleto ou fracionado: {leituras}")
    return tempos(*leituras[0])


def resumo(amostras, casas=2):
    """Mediana e p95 (nearest-rank) apenas de leituras individuais."""
    valores = sorted(amostras)
    return dict(n=len(valores), p50_ms=round(median(valores), casas),
                p95_ms=round(valores[math.ceil(.95 * len(valores)) - 1], casas))


def triplas(log, cena):
    """Uma janela inteira de µs por quadro. M09 publicava uma única linha."""
    fim = "ILHA_VIVA_ANDROID_120" if cena == "titulo" else "ILHA_VIVA_MARCHA"
    prefixo = "ILHA_VIVA_ETAPAS " + cena + " "
    antes, marcador, _ = log.partition(fim)
    if not marcador:
        return []
    linhas = [l.split(prefixo, 1)[1] for l in antes.splitlines() if prefixo in l]
    quadros = []
    total = None
    try:
        if len(linhas) == 1 and linhas[0].startswith("["):
            quadros = json.loads(linhas[0])
        else:
            for linha in linhas:
                partes = re.fullmatch(r"(\d+)/(\d+) (.+)", linha)
                if not partes:
                    return []
                inicio, tamanho, conteudo = partes.groups()
                if total is None:
                    total = int(tamanho)
                if int(inicio) != len(quadros) or int(tamanho) != total or not 1 <= total <= 120:
                    return []
                bloco = json.loads(conteudo)
                if not isinstance(bloco, list) or not bloco:
                    return []
                quadros.extend(bloco)
            if len(quadros) != total:
                return []
    except (ValueError, RecursionError):  # Linha truncada ou identificador ilegível.
        return []
    if not isinstance(quadros, list) or not all(
            isinstance(q, list) and len(q) == 3 and all(type(t) is int and t >= 0 for t in q)
            for q in quadros):
        return []
    return quadros


def etapas_internas(rodadas, versao="atual"):
    """Agrupar os quadros, nunca as medianas das janelas ou de versões diferentes."""
    resultado = {}
    for cena, esperadas in (("titulo", 3), ("marcha", 18)):
        janelas_us = [j for r in rodadas if r["versao"] == versao
                      for j in r["etapas_us"][cena] if j]
        quadros = [q for janela in janelas_us for q in janela]
        fases = {nome: resumo((us / 1000 for us in tempos_us), 4)
                 for nome, tempos_us in zip(("controlador", "preparo", "desenho"), zip(*quadros))}
        resultado[cena] = dict(janelas=len(janelas_us), esperadas=esperadas, quadros=len(quadros),
                               lacuna=len(janelas_us) != esperadas, fases=fases)
    return resultado


def avisos_etapas(dados, versao="atual"):
    for cena, d in dados.items():
        estado = "LACUNA (marcador ausente ou inválido)" if d["lacuna"] else "OK"
        fases = " ".join(f"{nome}={f['p50_ms']}/{f['p95_ms']}" for nome, f in d["fases"].items())
        yield (f"{versao} {cena} {estado} janelas={d['janelas']}/{d['esperadas']} "
               f"quadros={d['quadros']} p50/p95 ms {fases}")


def apresentar(log):
    # SurfaceFlinger: desiredPresentTime, actualPresentTime, frameReadyTime (ns).
    filas = re.findall(r"^\s*\d+[ \t]+(\d+)[ \t]+\d+\s*$", log, re.M)
    return sorted({int(t) for t in filas if 0 < int(t) < 2**62})


def superficie(pasta):
    # Complemento opcional. gfxinfo da Activity não mede a SurfaceView do Godot.
    # Em alguns dispositivos API 35 o compositor omite estes tempos.
    try:
        camadas = adb("shell", "dumpsys", "SurfaceFlinger", "--list").decode().splitlines()
        candidatas = [c for c in camadas if PKG in c and "SurfaceView" in c and "BLAST" in c]
        (pasta / "camadas.txt").write_text("\n".join(c for c in camadas if PKG in c))
        for camada in candidatas:
            comando = "dumpsys SurfaceFlinger --latency " + shlex.quote(camada)
            antes = apresentar(adb("shell", comando).decode())
            if not antes:
                continue
            time.sleep(15)
            log = adb("shell", comando).decode()
            (pasta / "latencia.txt").write_text(log)
            pontos = [t for t in apresentar(log) if t > antes[-1]]
            if len(pontos) > 6:
                return [(b-a)/1e6 for a, b in zip(pontos, pontos[1:])]
            break
    except (subprocess.SubprocessError, UnicodeError) as erro:
        print("SurfaceFlinger indisponível", erro)
    return []


def medir(apk, ordem, versao):
    pasta = PASTA / f"{ordem}-{versao}"
    pasta.mkdir()
    if ordem:  # As assinaturas debug variam. Só remover o APK instalado neste ensaio.
        adb("uninstall", PKG)
    adb("install", "--no-incremental", apk)
    act = adb("shell", "cmd", "package", "resolve-activity", "--brief",
              "-a", "android.intent.action.MAIN", "-c", "android.intent.category.LAUNCHER",
              PKG).decode().strip().splitlines()[-1]
    condicao(act.startswith(PKG + "/"), act)
    adb("shell", "run-as", PKG, "mkdir", "-p", "files")
    inicios = []
    for i in range(2):
        adb("shell", "am", "force-stop", PKG)
        # A entrada do ADB vai diretamente ao app de debug. Não depende
        # de permissão para ler /data/local/tmp no domínio do aplicativo.
        subprocess.run(["adb", "shell", "-T", f"run-as {PKG} sh -c 'cat > files/save_slot1.json'"],
                       input=SLOT.read_bytes(), check=True, timeout=30)
        condicao(adb("exec-out", "run-as", PKG, "cat", "files/save_slot1.json")
                 == SLOT.read_bytes(), "Cópia divergente")
        adb("logcat", "-c")
        adb("shell", "log -t IVPERF INICIO; am start -n " + shlex.quote(act))
        log = aguardar(pasta, f"abrir{i}", "IVPERF", FRAME, TITULO)
        inicios.append(etapas_abertura(log))
    log = aguardar(pasta, "titulo", "ILHA_VIVA_ANDROID_120", prazo=210)
    titulo = tempos(120, *re.search("ILHA_VIVA_ANDROID_120 " + TEMPOS, log).groups())
    quadro_titulo = triplas(log, "titulo")
    etapas_us = {"titulo": [quadro_titulo if len(quadro_titulo) == 120 else []], "marcha": []}
    partida = continuar(pasta)
    time.sleep(10)
    foto(pasta, "tres_nabos")
    trechos = []
    for i in range(8):
        # Aquece com ida e volta. Depois mede seis trechos iguais de sete células.
        x, alvo = (464, 15) if i % 2 == 0 else (240, 6)
        adb("logcat", "-c")
        adb("shell", "input", "tap", x, 270)
        log = aguardar(pasta, f"trecho{i}", "ILHA_VIVA_PARADA", "ILHA_VIVA_MARCHA")
        amostra = marcha(log, alvo)
        if i >= 2:
            trechos.append(amostra)
            etapas_us["marcha"].append(triplas(log, "marcha"))
    foto(pasta, "volta")
    pss = adb("shell", "dumpsys", "meminfo", PKG).decode()
    (pasta / "memoria.txt").write_text(pss)
    return dict(versao=versao, abertura_ms=inicios, continuar_ms=partida, titulo=titulo, marcha=trechos,
                etapas_us=etapas_us, superficie_parado_ms=superficie(pasta))


def janelas(partes):
    return dict(n=sum(t["n"] for t in partes), trechos=len(partes),
                **{k: round(median(t[k] for t in partes), 2) for k in ("p50_ms", "p95_ms", "draws")})


def relatar(versao, rodadas):
    linhas = [r for r in rodadas if r["versao"] == versao]
    condicao(len(linhas) == 3 and all(len(r["abertura_ms"]) == 2 and len(r["marcha"]) == 6
                                      for r in linhas), "Série incompleta")
    inicio = {k: resumo(x[k] for r in linhas for x in r["abertura_ms"])
              for k in ("total", "ate_ready", "ate_frame")}
    partida = resumo(r["continuar_ms"] for r in linhas)
    titulo = janelas([r["titulo"] for r in linhas])
    jogo = janelas([t for r in linhas for t in r["marcha"]])
    def par(d):
        return f"{d['p50_ms']}/{d['p95_ms']} ms n={d['n']}"

    sf = "indisponível"
    if all(r["superficie_parado_ms"] for r in linhas):
        sf = par(resumo(x for r in linhas for x in r["superficie_parado_ms"]))
    registrar(f"{versao} | mediana/p95 processo→1º quadro {par(inicio['total'])} | medianas "
              f"p50/p95 título {par(titulo)} | marcha aquecida {par(jogo)} em {jogo['trechos']} "
              f"trechos draws={jogo['draws']} | SurfaceFlinger parado {sf}")
    registrar(f"{versao} | mediana/p95 processo→READY {par(inicio['ate_ready'])} | "
              f"READY→1º quadro {par(inicio['ate_frame'])} | Continuar→fazenda {par(partida)}")
    return dict(abertura_ms=inicio, continuar_ms=partida, titulo=titulo, marcha=jogo)


def pacotes():
    apks = {v: Path("apk") / v / "Fazenda.apk" for v in VERSOES}
    hashes = {v: sha256(p.read_bytes()).hexdigest() for v, p in apks.items()}
    condicao(hashes == {BASE: SHA_BASE, "atual": Path("entrada/sha256.txt").read_text().strip()},
             f"APK fora da comparação {hashes}")
    return apks, hashes


def comparar_pacotes():
    apks, hashes = pacotes()
    base, atual = (medir_apk(apks[v]) for v in VERSOES)
    condicao(base["bytes"] == BYTES_BASE, f"Tamanho diferente da base validada {BASE}")
    for apk in (base, atual):
        condicao(apk["abis"] == ["arm64-v8a"] and apk["permissao_internet"] is False
                 and apk["destinos_layout"] == 50 and not apk["indevidos"],
                 "Perfil diferente do APK offline ARM64 com 50 destinos")
    condicao(base["midia_sha256"]["audio"] == atual["midia_sha256"]["audio"], "Áudio alterado")
    delta = atual["bytes"] - base["bytes"]
    print(f"::notice title=M10 APK vs {BASE}::{base['bytes']} → {atual['bytes']} bytes "
          f"({delta/1e6:+.6f} MB, {100*delta/base['bytes']:+.4f}%) áudio idêntico, "
          f"arte idêntica={base['midia_sha256']['arte']==atual['midia_sha256']['arte']}")
    print(f"::notice title=M10 SHA-256::{BASE}={hashes[BASE]} atual={hashes['atual']} "
          f"save={sha256(SLOT.read_bytes()).hexdigest()}")


def executar():
    condicao(os.environ.get("GITHUB_ACTIONS") == "true"
             and adb("shell", "getprop", "ro.kernel.qemu").strip() == b"1"
             and adb("shell", "getprop", "ro.build.version.sdk").strip() == b"35",
             "Apenas emulador descartável API 35 da CI")
    condicao(PKG.encode() not in adb("shell", "pm", "list", "packages", PKG),
             "Emulador já contém uma instalação")
    condicao(adb("shell", "settings", "get", "global", "airplane_mode_on").strip() == b"1",
             "Sem modo avião")
    verificar_slot(json.loads(SLOT.read_bytes()))
    apks, hashes = pacotes()
    (PASTA / "insumos.json").write_text(json.dumps(dict(apks=hashes, ordem=ORDEM, run_base=RUN_BASE,
        artefato_base=ARTEFATOS.get(RUN_BASE), save=sha256(SLOT.read_bytes()).hexdigest(), sha=os.getenv("GITHUB_SHA")), indent=2))
    adb("shell", "settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
    adb("shell", "wm", "size", "540x1170")
    adb("shell", "wm", "density", 220)
    time.sleep(10)
    rodadas = []
    for i, v in enumerate(ORDEM):
        print(f"Instalação {i}: {v}", flush=True)
        r = medir(apks[v], i, v)
        rodadas.append(r)
        (PASTA / "rodadas.json").write_text(json.dumps(rodadas, indent=2))
        registrar(f"{i+1} {v} abertura_ms={r['abertura_ms']} continuar_ms={r['continuar_ms']} "
                  f"título={r['titulo']} "
                  f"marcha (medianas por trecho)={janelas(r['marcha'])}")
    resultados = {v: relatar(v, rodadas) for v in VERSOES}
    avisos = []
    for versao in VERSOES:
        etapas = etapas_internas(rodadas, versao)
        resultados[versao]["etapas_ms"] = etapas
        avisos.extend(avisos_etapas(etapas, versao))
    (PASTA / "etapas.txt").write_text("\n".join(avisos) + "\n")
    (PASTA / "resumo.json").write_text(json.dumps(resultados, indent=2))


if __name__ == "__main__":
    if sys.argv[1:] == ["--run-base"]:
        print(RUN_BASE)
        sys.exit(0)
    if sys.argv[1:] == ["--artefato-base"]:
        print(ARTEFATOS.get(RUN_BASE, ""))
        sys.exit(0)
    if sys.argv[1:] == ["--pacotes"]:
        comparar_pacotes()
        sys.exit(0)
    PASTA.mkdir(exist_ok=True)
    try:
        executar()
    except Exception as erro:
        registrar(f"Falha {type(erro).__name__} {str(erro)[:450]!r}")
        raise
