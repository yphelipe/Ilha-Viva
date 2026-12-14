"""Relatorio de producao PixelLab (somente leitura, offline; nunca autoriza chamadas).
Usa a mesma regra de exposicao de pl._paid_serial: actual quando presente, senao estimate.
python tools/relatorio_producao.py [--json|--test]
"""
import argparse
import pl
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def resumo(l):
    entries = l["entries"]
    def exposicao(lot, cat=None):
        return round(sum(float(e["actual"] if e.get("actual") is not None else e.get("estimate", 0))
                         for e in entries if e["lot"] == lot and (cat is None or e["category"] == cat)), 4)
    lots = {}
    for lot, rule in l["lots"].items():
        if not rule.get("authorized") or not rule.get("aceite_yan") or rule.get("encerrado"):
            continue
        used = exposicao(lot)
        cats = {}
        for cat, limit in rule["categories"].items():
            cost = exposicao(lot, cat)
            cats[cat] = {"teto": limit, "exposicao": cost, "restante": round(limit - cost, 4)}
        lots[lot] = {"teto": rule["cap"], "exposicao": used, "restante": round(rule["cap"] - used, 4), "categorias": cats}
    if pl.saldo_integral(l):
        for lote in lots.values():
            for registro in [lote, *lote["categorias"].values()]:
                registro.update(teto=None, restante=None)
    pendentes = [e["id"] for e in entries if e.get("status") in ("reserved", "submitted")]
    saldo = l.get("balance_verified")
    return {"saldo_registrado": saldo, "saldo_data": l.get("balance_verified_at"), "reserva": l["reserve"],
            "margem_saldo_registrado": round(saldo - l["reserve"], 4) if saldo is not None else None,
            "pendentes": pendentes, "bloqueio_financeiro": bool(l.get("bloqueio_financeiro")),
            "lotes": lots}


def selftest():
    l = {"reserve": 300, "balance_verified": 400, "lots": {
        "H1": {"authorized": True, "aceite_yan": True, "cap": 10, "categories": {"a": 6, "b": 4}},
        "X": {"authorized": False, "aceite_yan": False, "cap": 9, "categories": {"a": 9}}},
        "entries": [{"id": "ok", "lot": "H1", "category": "a", "actual": 2, "estimate": 1, "status": "settled"},
                    {"id": "erro", "lot": "H1", "category": "a", "actual": 0, "estimate": 1, "status": "failed"},
                    {"id": "job", "lot": "H1", "category": "b", "estimate": 3, "status": "submitted"}]}
    r = resumo(l)
    h = r["lotes"]["H1"]
    return (h["exposicao"] == 5 and h["restante"] == 5 and h["categorias"]["a"]["restante"] == 4
            and h["categorias"]["b"]["restante"] == 1 and r["pendentes"] == ["job"]
            and "X" not in r["lotes"] and r["margem_saldo_registrado"] == 100)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--json", action="store_true")
    p.add_argument("--test", action="store_true")
    args = p.parse_args()
    if args.test:
        print("RELATORIO_PRODUCAO_OK" if selftest() else "RELATORIO_PRODUCAO_FALHA")
        return 0 if selftest() else 1
    r = resumo(json.loads((ROOT / "ledger/pixellab_ledger.json").read_text()))
    if args.json:
        print(json.dumps(r, ensure_ascii=False, indent=2))
        return 0
    print("Snapshot offline (nao substitui GET/lock/pl.paid):", r["saldo_registrado"], r["saldo_data"])
    print("Reserva:", r["reserva"], "| margem registrada:", r["margem_saldo_registrado"])
    print("Pendentes:", r["pendentes"], "| bloqueio financeiro:", r["bloqueio_financeiro"])
    for lot, x in r["lotes"].items():
        if x["teto"] is None:
            print(f"{lot}: {x['exposicao']:g} usados, sem cota interna")
            continue
        print(f"{lot}: {x['exposicao']:g}/{x['teto']:g}, restante {x['restante']:g}")
        for c, v in x["categorias"].items():
            print(f"  {c}: {v['restante']:g} restantes (teto {v['teto']:g})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
