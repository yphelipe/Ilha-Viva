"""Concilia entradas abertas do ledger (reserved/submitted) depois de queda de conexão ou reinício: jobs com id real são consultados e baixados pelo chamador;
chamadas síncronas sem job (':sync') ou reservas sem envio são fechadas pelo saldo (custo = saldo antes - saldo agora, nunca negativo)."""
import sys, time
sys.path.insert(0, 'tools')
import pixellab_client as P
L = P.load_ledger()
changed = False
for e in L["entries"]:
    if e["status"] in ("reserved", "submitted"):
        after, _, _ = P.balance()
        cost = round(max(float(e.get("balance_before", after)) - after, 0), 3)
        sync = str(e.get("job_id", "")).endswith(":sync") or e["status"] == "reserved"
        if sync:
            e.update({"status": "failed", "actual": cost, "balance_after": after, "error": "conciliado pelo saldo após queda de conexão/reinício; imagem não recebida"})
            changed = True
            print("conciliado", e["id"], "custo", cost)
if changed: P.save_ledger(L)
