"""Teste automatico da REGUA DE ESCALA (godot/data/regua_escala.json): toda arte listada precisa estar na faixa da sua classe; todo sprite/ui do manifesto
precisa ter classe (ativo sem classe = defeito: ninguem integra arte sem medir). Sai 1 com qualquer violacao. python tools/check_escala.py"""
import json, sys
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
R = json.loads((ROOT / "godot/data/regua_escala.json").read_text())
man = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
erros = []
for k, cls in R["ativos"].items():
    if k not in man:
        erros.append(f"{k}: na regua mas ausente do manifesto"); continue
    im = Image.open(ROOT / man[k]["file"]).convert("RGBA"); bb = im.getbbox()
    w, h = (bb[2] - bb[0], bb[3] - bb[1]) if bb else (0, 0)
    c = R["classes"][cls]
    ok = c["h"][0] <= h <= c["h"][1] and c["w"][0] <= w <= c["w"][1]
    print(("OK   " if ok else "FORA ") + f"{k:28s} {w:3d}x{h:3d} classe {cls} h{c['h']} w{c['w']}")
    if not ok:
        erros.append(f"{k}: {w}x{h} fora da classe {cls} (h {c['h']}, w {c['w']})")
for grupo in R.get("regras", {}).get("crescimento_monotonico", []) and [R["regras"]["crescimento_monotonico"]]:
    areas = []
    for k in grupo:
        bb = Image.open(ROOT / man[k]["file"]).convert("RGBA").getbbox(); areas.append((bb[2] - bb[0]) * (bb[3] - bb[1]))
    if any(b <= a for a, b in zip(areas, areas[1:])):
        erros.append(f"estagios de crescimento nao crescem: areas {areas}")
    print("estagios (areas):", areas)
for k in man:
    if k.startswith(("sprites/", "ui/")) and k not in R["ativos"] and man[k].get("status") != "rejeitado":   # rejeitado nao entra no jogo
        erros.append(f"{k}: sem classe na regua de escala")
print("ESCALA_OK" if not erros else f"ESCALA_FALHA {len(erros)}")
for e in erros: print("DEFEITO", e)
sys.exit(1 if erros else 0)
