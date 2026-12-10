"""MM17-INT | Converte as plantas autorais do Jarbas (Obsidian/plantas/MM17_PLANTAS_AUTORAIS_V1.json) em PLANTAS DE PRODUCAO.
Ajuste unico, documentado (a arte e produzida por componentes, nao por uma ilustracao da sala inteira):
  - toda parede com piso imediatamente ao sul (parede de fundo e divisorias horizontais) ganha 2 celulas de espessura: o rosto da parede tem 32 px
    (altura projetada) e a PEGADA fisica continua sendo as celulas '#'. Paredes verticais e muros sul ficam com 1 celula (topo/corte).
  - portas internas em parede horizontal passam a ter 2 celulas de profundidade (a abertura atravessa a parede espessada).
O piloto casa_d pode pedir 4 celulas (64 px), sem mudar as outras plantas. Linhas mistas ganham piso adicional no comodo vizinho;
moveis, saidas e spawn sao deslocados pelo mesmo mapa de linhas. Sem I/O de arte, sem API.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FONTE = ROOT / "Obsidian/plantas/MM17_PLANTAS_AUTORAIS_V1.json"
CHAO = set("abcdefghijklmnopqrstuvwxyz") | {"X", "+", "E"}


def _carregar():
    return {p["id"]: p for p in json.loads(FONTE.read_text())["plantas"]}


def _norm(rows, w):
    return [r.ljust(w) for r in rows]


def espessar(p, altura_parede=2):
    """Retorna dict de producao: rows (str por linha), mapa_y (linha original -> lista de linhas novas), w, h."""
    if type(altura_parede) is not int or altura_parede not in (2, 4):
        raise ValueError("altura de parede suportada: 2 ou 4 celulas")
    w = p["w"]
    rows = _norm(p["rows"], w)
    saida, mapa = [], {}
    for y, r in enumerate(rows):
        abaixo = rows[y + 1] if y + 1 < len(rows) else " " * w
        # parede horizontal = '#' com piso ao sul E parede ao lado (o '#' acima de uma porta de parede vertical tem piso dos dois lados)
        face = any(r[x] == "#" and abaixo[x] in CHAO and ((x > 0 and r[x - 1] == "#") or (x + 1 < w and r[x + 1] == "#")) for x in range(w))
        mapa[y] = [len(saida)]
        saida.append(r)
        if face:
            for _ in range(altura_parede - 1):
                saida.append(r)
                mapa[y].append(len(saida) - 1)
    return {"w": w, "h": len(saida), "rows": saida, "mapa": mapa}


def produzir(id_planta, altura_parede=2):
    p = _carregar()[id_planta]
    e = espessar(p, altura_parede)
    mapa = e["mapa"]
    def y0(y): return mapa[y][0]
    def y1(y): return mapa[y][-1]
    moveis = []
    for m in p["moveis"]:
        x0, ya, x1, yb = m["rect"]
        moveis.append({"id": m["id"], "comodo": m["comodo"], "rect": [x0, y0(ya), x1, y1(yb)],
                       "acessos": [[a[0], y0(a[1])] for a in m.get("acessos", [])]})
    portas = []
    for d in p["portas"]:
        cells = []
        for x, y in d["cells"]:
            for yy in mapa[y]:
                cells.append([x, yy])
        portas.append({**d, "cells": cells})
    comodos = [{**c, "seed": [c["rect"][0], y0(c["rect"][1])]} for c in p["comodos"]]
    postos = [{**q, "cell": [q["cell"][0], y0(q["cell"][1])]} for q in p.get("postos", [])]
    return {"id": id_planta, "edificio": p["edificio"], "nome": p["nome"], "w": e["w"], "h": e["h"], "rows": e["rows"],
            "comodos": comodos, "portas": portas, "moveis": moveis, "postos": postos,
            "saida": [[x, y0(y)] for x, y in p["saida"]], "spawn": [p["spawn"][0], y0(p["spawn"][1])]}


if __name__ == "__main__":
    import sys
    for pid in (sys.argv[1:] or list(_carregar())):
        q = produzir(pid)
        print(pid, q["w"], "x", q["h"], "saida", q["saida"], "spawn", q["spawn"])
        print("  comodos", [(c["id"], c["seed"]) for c in q["comodos"]], "portas", [(d["id"], d["cells"]) for d in q["portas"]])
        print("  moveis", [(m["id"], m["rect"]) for m in q["moveis"]], "postos", [(m["id"], m["cell"]) for m in q["postos"]])
        for r in q["rows"]:
            print("  |" + r + "|")
