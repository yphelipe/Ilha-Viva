"""Folha de contato de uma animacao (para inspecao visual): python tools/folha_anim.py <char> <acao> <saida.png> [escala=3]"""
import sys
from pathlib import Path
from PIL import Image
c, a, out = sys.argv[1:4]; esc = int(sys.argv[4]) if len(sys.argv) > 4 else 3
d = Path("godot/art/characters") / c / f"anim_{a}"
dirs = ["south", "north", "east", "west"]
rows = []
for dr in dirs:
    fr = sorted(d.glob(f"{dr}_*.png"))
    if fr: rows.append([Image.open(f).convert("RGBA") for f in fr])
W = max(len(r) for r in rows) * 32 * esc; H = len(rows) * 32 * esc
S = Image.new("RGBA", (W, H), (96, 140, 70, 255))
for y, r in enumerate(rows):
    for x, im in enumerate(r):
        S.paste(im.resize((32 * esc, 32 * esc), Image.NEAREST), (x * 32 * esc, y * 32 * esc), im.resize((32 * esc, 32 * esc), Image.NEAREST))
S.save(out)
