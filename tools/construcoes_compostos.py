#!/usr/bin/env python3
"""Monta a imagem composta do exterior (fachada fechada) da casa e do celeiro a partir das fatias de 3 px do Campo 20 (godot/data/field.json + assets),
com origem no canto superior esquerdo do conjunto. Saída: godot/art_pixellab/construcoes/<id>/original.png (padded a múltiplo de 4) + origem.json.
É a fonte das edições por estado (tools/pixellab_construcoes.py). Não gasta créditos."""
import json
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "godot/data"
for room in ("casa", "celeiro"):
    d = json.loads((DATA / "field.json").read_text())
    cl = [s for s in d["sprites"] if s.get("room") == room and not s.get("open", False)]
    x0 = min(s["left"] for s in cl); y0 = min(s["top"] for s in cl)
    x1 = max(s["left"] + s["region"][2] for s in cl); y1 = max(s["top"] + s["region"][3] for s in cl)
    W, H = int(round(x1 - x0)), int(round(y1 - y0))
    canvas = Image.new("RGBA", ((W + 3) // 4 * 4, (H + 3) // 4 * 4), (0, 0, 0, 0))
    atlases = {}
    for s in sorted(cl, key=lambda s: (s["y"], s["left"])):
        f = s["file"]
        if f not in atlases: atlases[f] = Image.open(DATA / f).convert("RGBA")
        rx, ry, rw, rh = s["region"]
        canvas.alpha_composite(atlases[f].crop((rx, ry, rx + rw, ry + rh)), (int(round(s["left"] - x0)), int(round(s["top"] - y0))))
    out = ROOT / "godot/art_pixellab/construcoes" / room
    out.mkdir(parents=True, exist_ok=True)
    canvas.save(out / "original.png")
    (out / "origem.json").write_text(json.dumps({"x0": x0, "y0": y0, "w": canvas.width, "h": canvas.height}))
    print(room, canvas.size, (x0, y0))
