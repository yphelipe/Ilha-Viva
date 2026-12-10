"""MM17-INT | Monta salas MODULARES (dados para layout.salas) a partir das plantas de producao (tools/plantas_producao.py).
Casca = grade de comodos + kits de componentes PixelLab (SalaModular, em tempo de execucao); moveis = sprites independentes ordenados por Y.
A colisao vem so da grade ('#'/vazio) e das pegadas dos moveis (`bloqueia`), nunca da arte."""
import sys
from collections import deque
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import plantas_producao as pp  # noqa: E402

DIRS = ((1, 0), (-1, 0), (0, 1), (0, -1))


def grade(prod):
    """Grade com letras de comodo em TODA celula de piso ('X' resolvido pelo vizinho de piso mais proximo)."""
    rows = [list(r) for r in prod["rows"]]
    h, w = len(rows), prod["w"]
    fila = deque()
    for y in range(h):
        for x in range(w):
            if rows[y][x].isalpha() and rows[y][x] not in ("X", "E"):
                fila.append((x, y))
    visto = {(x, y) for x, y in fila}
    while fila:
        x, y = fila.popleft()
        for dx, dy in DIRS:
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in visto and rows[ny][nx] == "X":
                rows[ny][nx] = rows[y][x]
                visto.add((nx, ny))
                fila.append((nx, ny))
    return ["".join(r) for r in rows]


def mascara(g):
    return ["".join("#" if c in "# " else "f" for c in r) for r in g]


def bloqueia(rect):
    x0, y0, x1, y1 = rect
    return [[x, y] for y in range(y0, y1 + 1) for x in range(x0, x1 + 1)]


def montar(id_planta, nome, pisos, paredes, portas, soleira, moveis_visuais, moveis=None, laterais=None, altura_parede=2, **extras):
    """moveis_visuais: {id_movel: {"sprite": "sprites/...", "tipo": "balcao"}} (id da planta); o resto do movel (retangulo) vem da planta."""
    prod = pp.produzir(id_planta, altura_parede)
    g = grade(prod)
    objetos, vis = [], []
    # `moveis` (opcional) substitui os retangulos da planta do Jarbas: a pegada passa a ser medida sobre os sprites reais (planta ajustada a arte).
    lista = moveis if moveis is not None else [{"id": m["id"], "rect": m["rect"]} for m in prod["moveis"]]
    prod["moveis"] = [{**m, "id": m["id"], "rect": m["rect"]} for m in lista]
    for m in lista:
        v = {**moveis_visuais.get(m["id"], {}), **m}
        if not v.get("chao"):
            objetos.append({"id": m["id"], "tipo": v.get("tipo", "movel"), "x": 0, "y": 0, "bloqueia": bloqueia(m["rect"])})
        if v.get("sprite"):
            x0, y0, x1, y1 = m["rect"]
            vis.append({"id": m["id"], "sprite": v["sprite"], "x": x0, "y": y0, "w": x1 - x0 + 1, "h": y1 - y0 + 1, **{k: v[k] for k in ("dx", "dy", "chao") if k in v}})
    sala = {"nome": nome, "w": prod["w"], "h": prod["h"], "rows": mascara(g), "arte": "",
            "modular": {"grade": g, "pisos": pisos, "paredes": paredes, "portas": portas, "soleira": soleira, **({"laterais": laterais} if laterais else {})},
            "moveis": vis, "objetos": objetos, "saida": prod["saida"], "spawn": prod["spawn"]}
    if altura_parede != 2:
        sala["modular"]["altura_parede"] = altura_parede
    sala.update(extras)
    return sala, prod


def contrato_estrutura(prod, usos):
    """`estrutura` do contrato (comodos + portas internas) a partir da planta de producao."""
    return {"comodos": [{"id": c["id"], "uso": usos[c["id"]], "seed": c["seed"]} for c in prod["comodos"]],
            "portas_internas": [{"id": d["id"], "liga": d["liga"], "cells": d["cells"]} for d in prod["portas"]]}
