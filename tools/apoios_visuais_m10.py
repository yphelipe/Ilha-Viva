#!/usr/bin/env python3
"""Mede o deslizamento aparente de cada casco nos PNGs nativos do filme M10.

Depois de gravar os dois lados com filme_zebu_m10.gd, como em filme_zebu_m10.py,
use Pillow, NumPy e uma saída nova. Exemplo a partir da raiz do projeto

    python3 tools/apoios_visuais_m10.py /tmp/antes /tmp/depois /tmp/solas

--base pode indicar o diretório godot de 2dd63507 com a arte original.
O script diferencia apoios completos entre curvas dos reposicionamentos ao
virar ou parar. A telemetria indica onde procurar e o PNG comprova a cor da
sola e a transição na última linha opaca. Contornos unidos podem esconder pés.
"""

import argparse
import csv
import math
from functools import lru_cache
from itertools import groupby
from pathlib import Path
from statistics import median

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from filme_zebu_m10 import conferir, conferir_apoio, roteiro


PATAS = ("T1", "D1", "T2", "D2")
# Referências no mapa. Base do bambu, centro do toco e pé da placa do lote B.
MARCOS = {"parada": (1110, 377), "curvas": (358, 347), "baia": (264, 525)}
# Centro da sola visto no PNG 48×48 original. Cada chave é o índice da pose.
# O primeiro e último índice delimitam o apoio aparente. Nos lados, 1 indica
# o par próximo. Ao sul, 1 indica o lado esquerdo da imagem. T2 oeste em 0/1
# é uma estimativa no encontro dos contornos das duas patas traseiras.
ANTIGO = {
    "south": {
        "D1": {0: (16, 43), 1: (17, 43), 2: (18, 43), 3: (19, 43)},
        "D2": {4: (22, 43), 5: (22, 43), 6: (23, 43), 7: (24, 43)},
        "T1": {1: (27.5, 41), 2: (27.5, 41), 3: (28, 42), 4: (28.5, 41)},
        "T2": {6: (31, 41), 7: (32, 41), 0: (33.5, 41), 1: (34, 40)},
    },
    "west": {
        "D1": {5: (16.5, 43), 6: (18.5, 43), 7: (20.5, 43), 0: (22, 43)},
        "T1": {5: (27.5, 43), 6: (29.5, 43), 7: (31.5, 43), 0: (32, 43)},
        "D2": {1: (23.5, 42), 2: (24.5, 42), 3: (25, 42)},
        "T2": {0: (34.5, 42), 1: (34.5, 42), 2: (34.5, 42), 3: (33.5, 42)},
    },
}


def recorte(i):
    # Trechos comuns sem o cruzamento de outra zebu nem o início sob as copas.
    return 1320 <= i <= 1399 or 2530 <= i <= 2800 or 2950 <= i <= 3121


def pixel(v):
    return math.floor(float(v) + 0.5)


def pos(linha):
    return pixel(linha["u"]), pixel(linha["v"])


def referencia(linha):
    x, y = MARCOS[linha["plano"]]
    u, v = pos(linha)
    return x + u - pixel(linha["x"]), y + v - pixel(linha["y"])


def apoio(linha, k):
    if linha["apoio0"]:
        if linha[f"apoio{k}"] == "1":
            return int(float(linha[f"casco{k}_x"])), int(float(linha[f"casco{k}_y"]))
    else:
        xy = ANTIGO[linha["rumo"]][PATAS[k]].get(int(linha["indice"]))
        if xy is not None:
            return xy[0] + pixel(linha["sp_x"]), xy[1] + pixel(linha["sp_y"])
    return None


def janelas(linhas, k):
    def trecho(r):
        return r["plano"], r["rumo"], int(r["indice"]) >= 0

    for (_, rumo, movel), grupo in groupby(linhas, trecho):
        if not movel:
            continue
        plano = list(grupo)
        for toca, sub in groupby(plano, lambda r: apoio(r, k) is not None):
            if not toca:
                continue
            parte = list(sub)
            if len(parte) < 2 or parte[0] == plano[0] or parte[-1] == plano[-1]:
                continue
            seq = [int(q) for q, _ in groupby(parte, lambda r: r["indice"])]
            if not parte[0]["apoio0"] and seq != list(ANTIGO[rumo][PATAS[k]]):
                continue
            yield parte, " ".join(map(str, seq))


@lru_cache(maxsize=24)
def textura(caminho):
    with Image.open(caminho) as img:
        return np.array(img.convert("RGBA"))


def comparar_cor(imagem, linha, base, x, y):
    u, v = pos(linha)
    if linha["apoio0"]:
        # As solas e o contorno das três vistas novas são pretos no PNG.
        # O valor em cena muda com a luz. Medir o preto do corpo neste quadro.
        parte = imagem[v - 30:v - 1, u - 16:u + 16]
        minimo = parte.min(axis=(0, 1))
        cores = parte[np.all(parte <= minimo + 3, axis=2)]
        cor = np.median(cores, axis=0) if len(cores) else minimo
    else:
        # Calibrar a paleta da pose antiga no próprio quadro, sob a mesma luz.
        tex = textura(base / linha["textura"].removeprefix("res://"))
        sx, sy = u + pixel(linha["sp_x"]), v + pixel(linha["sp_y"])
        alvo = tex[y - sy, x - sx]
        if alvo[3] != 255:
            raise ValueError(f"Ponto antigo sem sola opaca no quadro {linha['i']}.")
        cores = imagem[sy:sy + 48, sx:sx + 48][np.all(tex == alvo, axis=2)]
        cor = np.median(cores, axis=0)
    amostra = imagem[y, x]
    erro = int(abs(cor - amostra).max())
    borda = int(abs(imagem[y + 1, x] - amostra).max())
    # Estimador secundário pelo contorno no próprio PNG. Ao se cruzarem, as
    # pernas às vezes se confundem com o contorno da vizinha. Preservar esse erro.
    a = b = x
    while a > 0 and abs(imagem[y, a - 1] - amostra).max() <= 3:
        a -= 1
    while b + 1 < imagem.shape[1] and abs(imagem[y, b + 1] - amostra).max() <= 3:
        b += 1
    return " ".join(str(int(c)) for c in amostra), erro, borda, (a + b) / 2


def marco_fixo(padrao, bloco):
    # Correlação de luminância em 15×15. Buscar o melhor registro em ±2 px.
    a = padrao[2:17, 2:17]
    a = a - a.mean()

    def correlacao(dx, dy):
        b = bloco[2 + dy:17 + dy, 2 + dx:17 + dx]
        b = b - b.mean()
        return float(np.sum(a * b) / np.sqrt((a * a).sum() * (b * b).sum()))

    return max((correlacao(dx, dy), dx, dy) for dx in range(-2, 3) for dy in range(-2, 3))


def medir(versao, pasta, dados, base):
    linhas = [r for r in dados if recorte(int(r["i"]))]
    contatos = {}
    for k in range(4):
        for parte, poses in janelas(linhas, k):
            for r in parte:
                contatos[int(r["i"]), k] = int(parte[0]["i"]), poses
    padroes, correlacoes, solas = {}, [], []
    for r in linhas:
        if int(r["indice"]) < 0:
            continue
        i = int(r["i"])
        with Image.open(pasta / f"{i:04}.png") as img:
            imagem = np.array(img.convert("RGB"), dtype=float)
        fx, fy = referencia(r)
        bloco = imagem[fy - 9:fy + 10, fx - 9:fx + 10].sum(axis=2)
        modelo = padroes.setdefault(r["plano"], bloco)
        corr, dx, dy = marco_fixo(modelo, bloco)
        if dx or dy or not corr > 0:
            raise ValueError(f"Falha no registro do terreno em {versao}, quadro {i}.")
        correlacoes.append(corr)
        for k, pata in enumerate(PATAS):
            if (i, k) not in contatos:
                continue
            ini, poses = contatos[i, k]
            u, v = pos(r)
            cx, cy = apoio(r, k)
            x, y = u + cx, v + cy
            rgb, erro, borda, centro = comparar_cor(imagem, r, base, int(x), int(y))
            solas.append(dict(
                versao=versao, plano=r["plano"], rumo=r["rumo"], pata=pata,
                i=i, apoio_i=ini, poses=poses, d=float(r["d"]), ref_x=fx, ref_y=fy,
                x_px=x - fx, y_px=y - fy, pixel_X=int(x), pixel_Y=int(y),
                RGB=rgb, erro_rgb=erro, vizinho_y_rgb=borda,
                centro_rgb_x=centro - fx, visivel=int(erro <= 3 and borda > 3),
            ))
    print(versao, len(correlacoes), "quadros, menor correlação", round(min(correlacoes), 3))
    return solas


def resumir(solas):
    def chave(r):
        return r["versao"], r["apoio_i"], r["pata"]

    saida = []
    for (versao, i, pata), grupo in groupby(sorted(solas, key=chave), chave):
        trecho = list(grupo)
        a, b = trecho[0], trecho[-1]
        x, y = a["x_px"], a["y_px"]
        dist = max(math.hypot(r["x_px"] - x, r["y_px"] - y) for r in trecho)
        contorno = ""
        if all(r["visivel"] for r in trecho):
            estimador = max(
                math.hypot(r["centro_rgb_x"] - a["centro_rgb_x"], r["y_px"] - y)
                for r in trecho
            )
            contorno = round(estimador, 3)
        saida.append(dict(
            versao=versao, plano=a["plano"], rumo=a["rumo"], pata=pata, i=i,
            fim=b["i"], n=len(trecho), poses=a["poses"], x0=x, y0=y,
            x1=b["x_px"], y1=b["y_px"], max_px=round(dist, 3),
            percurso=round(b["d"] - a["d"], 3),
            solas_distintas=sum(r["visivel"] for r in trecho), max_contorno_px=contorno,
        ))
    return saida


def transicoes(dados):
    """Além de passadas completas, conferir todos os pares adjacentes de quadros."""
    saida = []
    for a, b in zip(dados, dados[1:]):
        if int(b["i"]) != int(a["i"]) + 1:
            continue
        gira = a["rumo"] != b["rumo"]
        mudou = (int(a["indice"]) < 0) != (int(b["indice"]) < 0)
        for k, pata in enumerate(PATAS):
            p, q = apoio(a, k), apoio(b, k)
            salto = ""
            if p is not None and q is not None:
                x = pixel(a["x"]) + p[0] - pixel(b["x"]) - q[0]
                y = pixel(a["y"]) + p[1] - pixel(b["y"]) - q[1]
                salto = round(math.hypot(x, y), 3)
            if gira or mudou or salto or int(b["i"]) in [1405, 1406, 1407, 3078, 3079, 3080]:
                saida.append(dict(
                    de=a["i"], ate=b["i"], plano=b["plano"], pata=pata,
                    origem=a["rumo"], destino=b["rumo"], em_marcha=int(int(b["indice"]) >= 0),
                    antes=int(p is not None), depois=int(q is not None), delta_px=salto,
                ))
    return saida


def tabela(destino, nome, itens):
    with (destino / nome).open("x", encoding="utf-8", newline="") as fp:
        w = csv.DictWriter(fp, fieldnames=list(itens[0]))
        w.writeheader()
        w.writerows(itens)


def parear(solas, completos):
    """Repetir a leitura no mesmo pé e quadro durante o apoio comum aos dois lados."""
    fotos = {(t["versao"], t["pata"], t["i"]): t for t in solas}
    pares = []
    for a in (z for z in completos if z["versao"] == "antes"):
        for b in (z for z in completos if z["versao"] == "depois" and z["pata"] == a["pata"]):
            lo, hi = max(a["i"], b["i"]), min(a["fim"], b["fim"])
            if hi - lo < 3:
                continue
            par = dict(plano=a["plano"], rumo=a["rumo"], pata=a["pata"],
                       inicio=lo, fim=hi, quadros=hi - lo + 1)
            for lado in ("antes", "depois"):
                z = [fotos[lado, a["pata"], i] for i in range(lo, hi + 1)]
                x, y = z[0]["centro_rgb_x"], z[0]["y_px"]
                delta = max(math.hypot(r["centro_rgb_x"] - x, r["y_px"] - y) for r in z)
                par[lado] = round(delta, 3)
            pares.append(par)
    return pares


def prancha(destino, pastas, solas, pares):
    fotos = {(t["versao"], t["pata"], t["i"]): t for t in solas}
    fonte = ImageFont.truetype("DejaVuSansMono.ttf", 10)
    w, h = 156, 156
    quadro = Image.new("RGB", (w * 4, h * 8), "#201c22")
    pin = ImageDraw.Draw(quadro)
    casos = [
        ("parada", "west", "T1"), ("curvas", "west", "T2"),
        ("curvas", "south", "D2"), ("baia", "south", "D1"),
    ]
    for n, (plano, rumo, pata) in enumerate(casos):
        # A maior interseção de apoios do mesmo casco nos dois lados do vídeo.
        iguais = [(z["quadros"], z["inicio"], z["fim"]) for z in pares
                  if (z["plano"], z["rumo"], z["pata"]) == (plano, rumo, pata)]
        if not iguais:
            raise ValueError(f"Sem apoio visível em comum para {plano}, {rumo}, {pata}.")
        _, f, g = max(iguais)
        colunas = [f, round((2 * f + g) / 3), round((f + 2 * g) / 3), g]
        serie = [fotos[v, pata, i] for v in pastas for i in colunas]
        xs = [r["pixel_X"] for r in serie] + [serie[0]["ref_x"]]
        ys = [r["pixel_Y"] for r in serie] + [serie[0]["ref_y"]]
        x0, y0 = round((min(xs) + max(xs)) / 2) - 75, round((min(ys) + max(ys)) / 2) - 72
        for linha, (v, pasta) in enumerate(pastas.items()):
            for j, i in enumerate(colunas):
                r = fotos[v, pata, i]
                x, y = j * w + 3, (2 * n + linha) * h
                with Image.open(pasta / f"{i:04}.png") as img:
                    quadro.paste(img.crop((x0, y0, x0 + 150, y0 + 120)), (x, y + 16))
                for cx, cy, cor in [
                    (r["pixel_X"], r["pixel_Y"], "#fff979"), (r["ref_x"], r["ref_y"], "#5efff5")
                ]:
                    u, t = x + cx - x0, y + 16 + cy - y0
                    for dx, dy in ((0, 1), (0, -1), (-1, 0), (1, 0)):
                        for k in (2, 3):
                            pin.point((u + dx * k, t + dy * k), fill=cor)
                pin.text((x, y + 1), f"{v} · {pata} · i{i}", font=fonte, fill="#e9f8f5")
                rotulo = f'({r["x_px"]:g}  {r["y_px"]:g}) px'.replace(".", ",")
                pin.text((x, y + 139), rotulo, font=fonte, fill="#fff979")
    quadro.save(destino / "apoios_pares_1x.png")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("antes", type=Path)
    p.add_argument("depois", type=Path)
    p.add_argument("destino", type=Path)
    p.add_argument("--base", type=Path, default=Path(__file__).resolve().parents[1] / "godot")
    args = p.parse_args()
    depois = roteiro(args.depois)
    conferir_apoio(depois)
    a = [r for r in roteiro(args.antes) if r["plano"]]
    b = [r for r in depois if r["plano"]]
    conferir(a, b)
    pastas = {"antes": args.antes, "depois": args.depois}
    solas = medir("antes", args.antes, a, args.base) + medir("depois", args.depois, b, args.base)
    apoios = resumir(solas)
    completos = [r for r in apoios if r["solas_distintas"] == r["n"]]
    for versao in pastas:
        for itens, medida in [
            (apoios, "max_px"), (completos, "max_px"), (completos, "max_contorno_px")
        ]:
            erros = sorted(r[medida] for r in itens if r["versao"] == versao)
            p95 = erros[math.ceil(len(erros) * 0.95) - 1]
            print(versao, medida, "todas" if itens is apoios else "visíveis", len(erros),
                  "janelas, mediana, p95 e máximo", median(erros), p95, max(erros))
    args.destino.mkdir(parents=True, exist_ok=True)
    tabela(args.destino, "apoios_pares.csv", apoios)
    tabela(args.destino, "solas_1x.csv", solas)
    tabela(args.destino, "transicoes.csv", transicoes(b))
    pares = parear(solas, completos)
    tabela(args.destino, "pareados.csv", pares)
    prancha(args.destino, pastas, solas, pares)


if __name__ == "__main__":
    main()
