"""Validate our own portrait registry against PixelLab manifest. No external assets."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
d = json.loads((ROOT / "godot/data/retratos.json").read_text(encoding="utf-8"))
man = json.loads((ROOT / "godot/art/MANIFEST.json").read_text(encoding="utf-8"))["assets"]
assert d["schema"] == 1 and d["quadro"] == 64
expressions = {"neutro", "feliz", "triste", "surpreso", "preocupado", "irritado", "timido", "rindo"}
used = set()
for ator, variantes in d["atores"].items():
    assert ator != "jogador" and "neutro" in variantes
    for exp, asset in variantes.items():
        assert exp in expressions and asset.startswith("sprites/retrato_" + ator + "_"), (ator, exp, asset)
        a = man[asset]
        assert a["status"] not in ("rejeitado", "placeholder"), asset
        assert a.get("ledger_id") and a.get("sha256"), asset
        assert 0 < a["w"] <= 64 and 0 < a["h"] <= 64, asset
        assert asset not in used, asset
        used.add(asset)
print(f"RETRATOS_OK atores={len(d['atores'])} variantes={len(used)}")
