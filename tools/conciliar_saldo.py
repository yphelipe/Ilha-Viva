"""Conciliacao documentada do saldo PixelLab (nao gera, nao paga). Uso: python tools/conciliar_saldo.py "<evidencia>"
Le o saldo REAL pela API (pl.balance), calcula a diferenca contra balance_verified e, se houver debito sem registro, grava UMA entrada
de conciliacao (status settled, endpoint conciliacao_externa) com a evidencia fornecida. Nunca escreve saldo digitado a mao."""
import datetime, math, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import pl
evid = sys.argv[1] if len(sys.argv) > 1 else ""
if not evid:
    raise SystemExit("informe a evidencia da divergencia")
real = pl.balance()
l = pl.load_ledger()
if any(e["status"] in ("reserved", "submitted") for e in l["entries"]):
    raise SystemExit("ha pendencias locais: reconciliar jobs antes")
ant = l["balance_verified"]
delta = round(ant - real, 4)
if math.isclose(delta, 0, abs_tol=1e-4):
    raise SystemExit("saldo confere; nada a conciliar")
if delta < 0:
    raise SystemExit(f"saldo real MAIOR que o ledger (+{-delta}); investigar (recarga proibida)")
n = sum(1 for e in l["entries"] if e["id"].startswith("CONC_"))
l["entries"].append({"id": f"CONC_{n+1:03d}", "lot": "CONC", "category": "conciliacao", "estimate": 0, "status": "settled",
    "endpoint": "conciliacao_externa", "note": evid, "balance_before": ant, "balance_after": real, "actual": delta,
    "created": datetime.datetime.now(datetime.timezone.utc).isoformat(), "job_id": f"CONC_{n+1:03d}:api_balance"})
l["balance_verified"] = real
l["balance_verified_at"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
pl.save_ledger(l)
print("conciliado", ant, "->", real, "delta", delta)
