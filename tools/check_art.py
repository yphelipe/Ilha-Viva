"""Auditoria de procedencia da arte (CI): todo PNG em godot/art/ precisa ter linha no MANIFEST com sha256 igual, job PixelLab e custo; nenhuma linha orfa; nenhum arquivo fora do manifesto.
Tambem confere que o ledger fecha com o manifesto (ids de ledger existentes) e que a reserva de 300 nao foi violada. Sai com codigo 1 em qualquer defeito. python tools/check_art.py"""
import hashlib, json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
man = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
led = json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())
erros = []
ids = {e["id"] for e in led["entries"]}
arquivos = {str(p.relative_to(ROOT)) for p in (ROOT / "godot/art").rglob("*.png")}
for k, a in man.items():
    p = ROOT / a["file"]
    if not p.exists():
        erros.append(f"{k}: arquivo ausente {a['file']}")
        continue
    if hashlib.sha256(p.read_bytes()).hexdigest() != a["sha256"]:
        erros.append(f"{k}: hash difere (arte alterada fora do pipeline)")
    if not a.get("pixellab_job") or not a.get("ledger_id"):
        erros.append(f"{k}: sem job/ledger")
    elif a["ledger_id"] not in ids:
        erros.append(f"{k}: ledger_id inexistente {a['ledger_id']}")
    if a.get("status") == "placeholder":
        erros.append(f"{k}: placeholder em producao")
orf = arquivos - {a["file"] for a in man.values()}
for o in sorted(orf):
    erros.append(f"arquivo fora do manifesto (sem procedencia): {o}")
bal = led.get("balance_verified")
if bal is not None and bal < led["reserve"]:
    erros.append(f"reserva violada: saldo {bal} < {led['reserve']}")
for lot, d in led["lots"].items():
    gasto = sum(float(e.get("actual") if e.get("actual") is not None else e.get("estimate", 0)) for e in led["entries"] if e["lot"] == lot)
    if gasto > d["cap"] + 1e-6:
        erros.append(f"lote {lot} acima do teto: {gasto} > {d['cap']}")
print(f"MANIFESTO {len(man)} ativos, {len(arquivos)} png, ledger {len(led['entries'])} entradas, saldo {bal}")
for e in erros:
    print("DEFEITO", e)
print("ARTE_PROCEDENCIA_OK" if not erros else f"ARTE_PROCEDENCIA_FALHA {len(erros)}")
sys.exit(1 if erros else 0)
