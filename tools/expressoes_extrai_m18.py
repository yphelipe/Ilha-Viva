"""Extrai os PNGs de uma resposta de /vocal-animation para <pasta>/<nome>.png (nome = chave do viseme). Uso: expressoes_extrai_m18.py <pasta expr_...>"""
import sys, json, base64
from pathlib import Path
d = Path(sys.argv[1])
lr = json.loads((d / "resposta.json").read_text())["last_response"]
n = 0
for k, v in lr["visemes"].items():
    (d / f"{k}.png").write_bytes(base64.b64decode(v["base64"])); n += 1
(d / "base.png").write_bytes(base64.b64decode(lr["image"]["base64"]))
print(d.name, "posicoes:", list(lr["visemes"].keys()), "base:", lr.get("viseme"))
