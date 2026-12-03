#!/usr/bin/env python3
"""M18 auditoria de costuras entre regiões do piso: o rio da região 1 deve continuar na região 3 (centro e largura coerentes na emenda) e as trilhas que chegam à emenda
devem ter correspondente do outro lado (sem trilha que nasce do nada). Falha (exit 1) se a emenda regredir. Uso: python tools/costuras_audit.py"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
D = Path(__file__).resolve().parents[1] / "godot/data"
def img(n): return np.array(Image.open(D / n).convert("RGB")).astype(int)
def water(v): return (v[:, 2] > v[:, 0] + 25) & (v[:, 2] >= v[:, 1] - 10)
def path(v): return (v[:, 0] > v[:, 1] + 5) & (v[:, 0] > 130) & (v[:, 2] < v[:, 0] - 30)
def runs(m, mn=6):
    out, s = [], None
    for i, v in enumerate(m):
        if v and s is None: s = i
        if not v and s is not None:
            if i - s >= mn: out.append((s, i - 1))
            s = None
    if s is not None and len(m) - s >= mn: out.append((s, len(m) - 1))
    fund = []
    for r in out:                                          # funde trechos separados por até 8 px (lasca de borda)
        if fund and r[0] - fund[-1][1] <= 8: fund[-1] = (fund[-1][0], r[1])
        else: fund.append(r)
    return fund
def overlap(a, b, tol=8): return any(min(x1, y1) - max(x0, y0) >= -tol for (x0, x1) in a for (y0, y1) in b)
falhas = []
for s in (0, 1):                  # estações 0/1: o matiz de outono/inverno confunde o classificador por cor
    g1, g2, g3, g4 = (img(f"ground{r}_s{s}.png") for r in (1, 2, 3, 4))
    a, b = runs(water(g1[783])), runs(water(g3[0]))
    if a and b:
        ca, cb = (a[0][0] + a[0][1]) / 2, (b[0][0] + b[0][1]) / 2
        if abs(ca - cb) > 14: falhas.append(f"s{s}: rio desalinhado na emenda 1/3 ({ca:.0f} x {cb:.0f})")
    elif a or b: falhas.append(f"s{s}: rio só de um lado da emenda 1/3")
    ru, rv = runs(path(g1[783])), runs(path(g3[0]))
    for t in ru:
        if not overlap([t], rv): falhas.append(f"s{s}: trilha {t} da região 1 sem continuação na 3")
    for t in rv:
        if not overlap([t], ru): falhas.append(f"s{s}: trilha {t} da região 3 nasce do nada na emenda 1/3")
    l1, l2 = runs(path(g1[:, 1535])), runs(path(g2[:, 0]))
    for t in l1:
        if not overlap([t], l2): falhas.append(f"s{s}: trilha {t} da região 1 sem continuação na 2")
    for t in l2:
        if not overlap([t], l1): falhas.append(f"s{s}: trilha {t} da região 2 nasce do nada na emenda 1/2")
print("COSTURAS", "OK" if not falhas else "FALHAS"); [print(" -", f) for f in falhas]
sys.exit(1 if falhas else 0)
