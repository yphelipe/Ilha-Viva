#!/usr/bin/env python3
"""MM21 | Quebra as fileiras artificiais de arvores do mapa original (cinturoes de borda a cada 3-4 celulas, filas de 4 com passo regular).

Desloca de forma DETERMINISTICA arvores que formam 4+ em linha com passo regular (so as da borda/cercanias, nunca as de lotes, caminhos,
cercas ou salas): jitter perpendicular 0..+2 para dentro do terreno, jitter ao longo da linha +-1 e remocao de 1 em cada 5 da fila (clareira).
Idempotente (marca "mm21_fileiras" no JSON). Nao cria nem remove ativos; so troca coordenadas de objetos do tipo arvore (sem gatilho/recurso).
Uso: python3 tools/quebrar_fileiras_mm21.py
"""
import json
import random
import sys
from pathlib import Path

P = Path(__file__).resolve().parent.parent / "godot" / "data" / "farm_layout.json"
ARV = {"baoba", "tamarindo", "pandano", "ravenala", "bambu", "palmeira_rafia", "mangueira", "bananeira", "coqueiro", "acacia", "jacaranda",
       "hibisco", "pinheiro", "flamboyant", "frangipani"}


def main():
    d = json.loads(P.read_text(encoding="utf-8"))
    if d.get("mm21_fileiras"):
        print("MM21_FILEIRAS_JA_APLICADO")
        return 0
    rng = random.Random(2122)
    obj = {o["id"]: o for o in d["objects"]}
    rows = d["rows"]
    W, H = d["w"], d["h"]
    ocup = set()
    for o in d["objects"]:
        for dx, dy in o.get("bloqueia", []):
            ocup.add((o["x"] + dx, o["y"] + dy))
    reservado = set()
    for r in d.get("expansoes", []):
        x0, y0, x1, y1 = r["rect"]
        reservado |= {(x, y) for x in range(x0 - 1, x1 + 2) for y in range(y0 - 1, y1 + 2)}
    for r in d.get("lotes", {}).values():
        x0, y0, x1, y1 = r["rect"]
        reservado |= {(x, y) for x in range(x0 - 1, x1 + 2) for y in range(y0 - 1, y1 + 2)}
    sx, sy = d["spawn"]
    reservado |= {(x, y) for x in range(sx - 3, sx + 4) for y in range(sy - 3, sy + 4)}
    arv = {(o["x"], o["y"]): o for o in d["objects"] if o["tipo"] in ARV and not o.get("recurso") and not o.get("gatilhos") and not o["id"].startswith("mb_")}
    mover = removidos = 0
    for passada in range(5):
        cadeia = set()
        for (x, y) in arv:
            for dx, dy in ((1, 0), (0, 1)):
                for p in (1, 2, 3, 4):
                    ch = [(x + dx * p * k, y + dy * p * k) for k in range(4)]
                    if all(c in arv for c in ch):
                        cadeia |= set(ch)

        def livre(c):
            x, y = c
            return 0 <= x < W and 0 <= y < H - 1 and rows[y][x] == "g" and c not in ocup and c not in reservado and c not in arv

        for c in sorted(cadeia):
            o = arv.get(c)
            if o is None:
                continue
            r = rng.random()
            borda_x = c[0] <= 1 or c[0] == W - 1
            borda_y = c[1] <= 1
            if r < 0.2:
                # clareira: some um em cada cinco (a mata de borda ganha vazios)
                d["objects"].remove(o)
                del arv[c]
                ocup.discard(c)
                removidos += 1
                continue
            cands = []
            for pe in (0, 1, 2):
                for al in (-1, 0, 1):
                    n = (c[0] + (pe if borda_x else al), c[1] + (pe if borda_y and not borda_x else (al if borda_x else 0)))
                    if not borda_x and not borda_y:
                        n = (c[0] + al, c[1] + pe - 1)
                    if n != c and livre(n):
                        cands.append(n)
            if cands:
                n = rng.choice(cands)
                del arv[c]
                ocup.discard(c)
                o["x"], o["y"] = n
                arv[n] = o
                ocup.add(n)
                mover += 1
        if not cadeia:
            break
    d["mm21_fileiras"] = True
    P.write_text(json.dumps(d, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print("MM21_FILEIRAS_OK deslocadas=%d removidas=%d" % (mover, removidos))
    return 0


if __name__ == "__main__":
    sys.exit(main())
