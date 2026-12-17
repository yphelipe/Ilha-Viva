"""M08, M09 inicial e revisão no MESMO emulador descartável, ordem ABC-CBA.

O APK continua intacto. Os três já registram o primeiro quadro, 120 quadros e
o p50/p95 de cada marcha. Não juntar percentis de trechos como se fossem frames.
"""
import json
import math
import os
import re
import shlex
import subprocess
import time
from hashlib import sha256
from pathlib import Path
from statistics import median

from aberturas_android_mm38 import condicao, foto
from percurso_android_mm35 import PACOTE_ATIVO as PKG, adb

PASTA = Path("perfil")
SLOT = Path("entrada/roca.json")
ORDEM = ("m08", "m09", "atual")
HASHES = {
    "m08": "8ec385932bad051320c00954a7aa6233024351d16418b2343630626c90d810c1",
    "m09": "b7d30fb7e0e816889b84df57954cffdfb81bdcef3f612e4209dbe62ad9f76dfd",
}
FAZENDA = "ILHA_VIVA_CENA fazenda (10, 11)"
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
    while True:
        linhas = adb("logcat", "-d", "-v", "epoch").decode(errors="replace").splitlines()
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


def abertura(log):
    # Os dois carimbos vêm do mesmo relógio do Android, sem o atraso de polling.
    def instante(marco):
        linha = next(l for l in log.splitlines() if marco in l)
        return float(linha.split()[0])

    condicao("ILHA_VIVA_BOOT_READY|titulo" in log, "APK abriu outro cenário")
    ms = round(1000 * (instante(FRAME) - instante("IVPERF")), 2)
    condicao(0 < ms < 90000, f"Relógio inválido {ms} ms")
    return ms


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


def resumo(amostras):
    """Mediana e p95 (nearest-rank) apenas de leituras individuais."""
    valores = sorted(amostras)
    return dict(n=len(valores), p50_ms=round(median(valores), 2),
                p95_ms=round(valores[math.ceil(.95 * len(valores)) - 1], 2))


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
        log = aguardar(pasta, f"abrir{i}", "IVPERF", FRAME, "ILHA_VIVA_BOOT_READY|titulo")
        inicios.append(abertura(log))
    log = aguardar(pasta, "titulo", "ILHA_VIVA_ANDROID_120", prazo=210)
    titulo = tempos(120, *re.search("ILHA_VIVA_ANDROID_120 " + TEMPOS, log).groups())
    adb("shell", "input", "tap", 585, 232)  # Continuar
    aguardar(pasta, "partida", FAZENDA)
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
    foto(pasta, "volta")
    pss = adb("shell", "dumpsys", "meminfo", PKG).decode()
    (pasta / "memoria.txt").write_text(pss)
    return dict(versao=versao, abertura_ms=inicios, titulo=titulo, marcha=trechos,
                superficie_parado_ms=superficie(pasta))


def janelas(partes):
    return dict(n=sum(t["n"] for t in partes), trechos=len(partes),
                **{k: round(median(t[k] for t in partes), 2) for k in ("p50_ms", "p95_ms", "draws")})


def relatar(versao, rodadas):
    linhas = [r for r in rodadas if r["versao"] == versao]
    abertura_ms = resumo(x for r in linhas for x in r["abertura_ms"])
    titulo = janelas([r["titulo"] for r in linhas])
    jogo = janelas([t for r in linhas for t in r["marcha"]])
    def par(d):
        return f"{d['p50_ms']}/{d['p95_ms']} ms n={d['n']}"

    sf = "indisponível"
    if all(r["superficie_parado_ms"] for r in linhas):
        sf = par(resumo(x for r in linhas for x in r["superficie_parado_ms"]))
    registrar(f"{versao} | mediana/p95 processo→1º quadro {par(abertura_ms)} | medianas "
              f"p50/p95 título {par(titulo)} | marcha aquecida {par(jogo)} em {jogo['trechos']} "
              f"trechos draws={jogo['draws']} | SurfaceFlinger parado {sf}")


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
    apks = {v: Path("apk") / v / "Fazenda.apk" for v in ORDEM}
    hashes = {v: sha256(p.read_bytes()).hexdigest() for v, p in apks.items()}
    condicao(hashes == {**HASHES, "atual": Path("entrada/sha256.txt").read_text().strip()},
             f"APK fora da comparação {hashes}")
    (PASTA / "insumos.json").write_text(json.dumps(dict(apks=hashes,
        save=sha256(SLOT.read_bytes()).hexdigest(), sha=os.getenv("GITHUB_SHA")), indent=2))
    adb("shell", "settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
    adb("shell", "wm", "size", "540x1170")
    adb("shell", "wm", "density", 220)
    time.sleep(10)
    rodadas = []
    for i, v in enumerate(ORDEM + ORDEM[::-1]):
        print(f"Instalação {i}: {v}", flush=True)
        r = medir(apks[v], i, v)
        rodadas.append(r)
        (PASTA / "rodadas.json").write_text(json.dumps(rodadas, indent=2))
        registrar(f"{i} {v} abertura_ms={r['abertura_ms']} título={r['titulo']} "
                  f"marcha (medianas por trecho)={janelas(r['marcha'])}")
    for v in ORDEM:
        relatar(v, rodadas)


if __name__ == "__main__":
    PASTA.mkdir(exist_ok=True)
    try:
        executar()
    except Exception as erro:
        registrar(f"Falha {type(erro).__name__} {str(erro)[:450]!r}")
        raise
