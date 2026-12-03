"""Prancha: corpos com chapeu/cabelo compostos como no jogo (quadro de repouso, frente/lado/costas), alinhados por pivo e base.
Uso: prancha_chapeu_m18.py <saida.png> [hat_id] [zoom]"""
import json, sys
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
D = ROOT / "godot/data"
out = Path(sys.argv[1]); hid = sys.argv[2] if len(sys.argv) > 2 else "palha"; Z = int(sys.argv[3]) if len(sys.argv) > 3 else 5
ha = json.loads((D / "hero_anim.json").read_text()); lay = json.loads((D / "hero_layers.json").read_text())
order = [k for k in ("masc", "fem", "masc_robusto", "masc_esguio", "fem_robusta", "fem_esguia") if k in ha["bodies"]]
CW, CH, BASE = 56, 56, 52
sheet = Image.new("RGBA", (CW * 3 * 3, CH * 2), (60, 74, 46, 255))
for i, key in enumerate(order):
    r, c = divmod(i, 3)
    b = ha["bodies"][key]
    for j, dk in enumerate(("down", "right", "up")):
        f = b["atlas"]["walk"][dk][0]
        im = Image.open(D / b["images"][f["id"]]).convert("RGBA")
        cell = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
        ox, oy = CW // 2 - int(round(f["ax"])), BASE - int(round(f["ay"]))
        cell.alpha_composite(im, (ox, oy))
        h = lay["hats"].get(hid)
        if h:
            v = {"down": "south", "right": "east", "up": "north"}[dk]
            sp = h.get("sprites_corpo", {}).get(key, h["sprites"])[v]; p = h["pos"].get(key, h["pos"]["masc"]).get(f["id"])
            if p:
                hi = Image.open(D / sp["file"]).convert("RGBA")
                cell.alpha_composite(hi, (int(round(ox + f["ax"] + p[0])), int(round(oy + f["ay"] + p[1]))))
        sheet.alpha_composite(cell, (c * CW * 3 + j * CW, r * CH))
sheet = sheet.resize((sheet.width * Z, sheet.height * Z), Image.NEAREST); sheet.save(out); print(out, sheet.size)
