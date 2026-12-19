#!/usr/bin/env python3
"""Compara filmagens da mesma carreira sem interpolar, deslocar ou retocar o chão.

Para cada revisão importada (2dd63507 e a atual), usar o MESMO script da revisão
atual, três diretórios vazios distintos para os PNGs de cada lado e o resultado,
e um XDG_DATA_HOME isolado. Exemplo para um dos lados a partir da raiz do projeto

    ROTA_AVATAR=feminino VISTAS=/tmp/antes XDG_DATA_HOME=/tmp/dados_antes \\
        godot --path godot --resolution 585x270 --audio-driver Dummy \\
        --disable-vsync -s "$PWD/tools/filme_zebu_m10.gd"

Opcionalmente M10_RETORNO pode apontar para a cópia criada por carreira_m10.gd
no balcão antes das compras. Conferir M10_FILME_OK e M10_CARREIRA_OK nos dois
logs. Por fim, com Pillow, fontes DejaVu Sans e FFmpeg

    python3 tools/filme_zebu_m10.py /tmp/antes /tmp/depois /tmp/comparacao

Os vídeos de apresentação incluem o jogo a 1× em cima e uma lupa fixa 3×
embaixo. O terceiro MP4 usa RGB sem perda, sem texto, no pixel nativo. Cada
metade contém os mesmos 192×120 pixels de chão durante todo o respectivo plano.
A coluna quadro em recortes.csv indexa os três vídeos a partir de zero.
"""

import argparse
import csv
import hashlib
import subprocess
from contextlib import ExitStack, contextmanager
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


PLANOS = {
    "partida": (282, 76, "Pasto   /   Partida entre duas zebus"),
    "parada": (285, 76, "Pasto   /   Passos, parada e repouso"),
    "curvas": (196, 48, "Trilha   /   Duas curvas no retorno"),
    "baia": (46, 0, "Celeiro   /   Chegada à baia"),
}
LUPA = (192, 120)
TAMANHO = (1200, 752)
FAIXA = (LUPA[0] * 2, LUPA[1])


def roteiro(pasta):
    with (pasta / "roda.csv").open(encoding="utf-8") as arq:
        return list(csv.DictReader(arq))


def conferir_apoio(linhas):
    """Compara a posição na tela dos cascos em contato, inclusive entre planos."""
    n = 0
    for p, q in zip(linhas, linhas[1:]):
        if p["secao"] != q["secao"] or p["rumo"] != q["rumo"]:
            continue
        for j in range(4):
            if p[f"apoio{j}"] != "1" or q[f"apoio{j}"] != "1":
                continue
            for tela, eixo in (("u", "x"), ("v", "y")):
                coluna = f"casco{j}_{eixo}"
                if float(p[tela]) + float(p[coluna]) != float(q[tela]) + float(q[coluna]):
                    raise ValueError(f"Apoio {j} moveu no quadro {q['i']}.")
            n += 1
    print("M10_APOIOS_OK", len(linhas), "amostras,", n, "pares de pontos de apoio.")


def conferir(antes, depois):
    if len(antes) != len(depois) or len(antes) != 732:
        raise ValueError("Faltam quadros de uma das gravações.")
    if any(a["casco0_x"] for a in antes) or not all(b["casco0_x"] for b in depois):
        raise ValueError("Confira a ordem e a versão dos dois registros da marcha.")
    for a, b in zip(antes, depois):
        for chave in ("i", "minute", "plano", "av_x", "av_y", "x", "y", "d", "u", "v"):
            if a[chave] != b[chave]:
                raise ValueError(f"Trajetos diferentes em {chave} no quadro {a['i']}.")
        x, y, _ = PLANOS[a["plano"]]
        if not (20 <= float(a["u"]) - x <= 172 and 29 <= float(a["v"]) - y <= 114):
            raise ValueError(f"Recorte não contém o animal no quadro {a['i']}.")


@contextmanager
def video(arquivo, tamanho, fps, nativo=False):
    opcoes = ["-c:v", "libx264rgb", "-crf", "0"] if nativo else [
        "-c:v", "libx264", "-crf", "14", "-pix_fmt", "yuv420p",
    ]
    comando = [
        "ffmpeg", "-nostdin", "-v", "error", "-n", "-f", "rawvideo", "-pix_fmt",
        "rgb24", "-video_size", "%dx%d" % tamanho, "-framerate", str(fps),
        "-i", "pipe:0", "-an", "-threads", "2", "-preset", "veryfast",
        *opcoes, "-movflags", "+faststart", str(arquivo),
    ]
    with subprocess.Popen(comando, stdin=subprocess.PIPE) as proc:
        yield proc.stdin
        proc.stdin.close()
        if proc.wait():
            raise subprocess.CalledProcessError(proc.returncode, comando)


def montar(antes, depois, destino):
    linhas = roteiro(depois)
    conferir_apoio(linhas)
    a = [r for r in roteiro(antes) if r["plano"]]
    b = [r for r in linhas if r["plano"]]
    conferir(a, b)
    destino.mkdir(exist_ok=True, parents=True)
    fonte = ImageFont.truetype("DejaVuSans-Bold.ttf", 18)
    legenda = ImageFont.truetype("DejaVuSans.ttf", 17)
    soma = hashlib.sha256()
    original = destino / "chao_1x.mp4"
    with ExitStack() as pilha:
        real = pilha.enter_context(video(destino / "marcha.mp4", TAMANHO, 20))
        lento = pilha.enter_context(video(destino / "marcha_lenta.mp4", TAMANHO, 5))
        nativo = pilha.enter_context(video(original, FAIXA, 20, nativo=True))
        ficha = pilha.enter_context((destino / "recortes.csv").open("x", encoding="utf-8", newline=""))
        csv_out = csv.writer(ficha)
        csv_out.writerow(["quadro", "i", "plano", "esquerda", "topo", "largura", "altura"])
        for numero, linha in enumerate(a):
            i = int(linha["i"])
            x, y, titulo = PLANOS[linha["plano"]]
            csv_out.writerow([numero, i, linha["plano"], x, y, *LUPA])
            tela = Image.new("RGB", TAMANHO, "#172431")
            legenda_tela = ImageDraw.Draw(tela)
            fita = Image.new("RGB", FAIXA)
            for lado, pasta in enumerate([antes, depois]):
                with Image.open(pasta / f"{i:04}.png") as imagem:
                    jogo = imagem.convert("RGB")
                area = jogo.crop((x, y, x + LUPA[0], y + LUPA[1]))
                fita.paste(area, (lado * LUPA[0], 0))
                tela.paste(jogo, (8 + 600 * lado, 43))
                zoom = area.resize((576, 360), Image.Resampling.NEAREST)
                tela.paste(zoom, (12 + 600 * lado, 346))
                label = ("ANTES    2dd63507", "REVISÃO    M10")[lado]
                legenda_tela.text((12 + 600 * lado, 11), label, "#fff4d9", fonte)
                legenda_tela.text((516 + 600 * lado, 11), "HUD 1×", "#c6dfdb", legenda)
            legenda_tela.text((12, 318), titulo, "#fff4d9", legenda)
            legenda_tela.text((612, 318), "Mesmo chão   /   Recorte fixo 3×", "#c6dfdb", legenda)
            legenda_tela.text((12, 717), "Ilha Viva   /   Zebu   •   Dia 72", "#c6dfdb", legenda)
            legenda_tela.text((1004, 717), f"Quadro  {numero:03} / 731", "#c6dfdb", legenda)
            for fluxo, velocidade in ((real, "Tempo real    1×"), (lento, "Câmera lenta    ¼×")):
                legenda_tela.rectangle((608, 714, 999, 750), fill="#172431")
                legenda_tela.text((612, 717), velocidade, "#ffd97c", fonte)
                fluxo.write(tela.tobytes())
            pixels = fita.tobytes()
            soma.update(pixels)
            nativo.write(pixels)

    decoded = subprocess.check_output([
        "ffmpeg", "-nostdin", "-v", "error", "-i", str(original),
        "-pix_fmt", "rgb24", "-f", "hash", "-hash", "sha256", "pipe:1",
    ], text=True).strip()
    if decoded != "SHA256=" + soma.hexdigest():
        raise ValueError("Os pixels RGB do vídeo nativo divergiram dos PNGs.")
    print("M10_COMPARACAO_OK", len(a), "quadros a 20 Hz e 5 Hz.", decoded)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    for chave in ("antes", "depois", "destino"):
        parser.add_argument(chave, type=Path)
    args = parser.parse_args()
    montar(args.antes, args.depois, args.destino)
