#!/usr/bin/env python3
"""M15 orçamento conciliado a partir do ledger (sem rede): saldo, gasto por fase/categoria, restante por autorização. Gera Ilha_Viva_Obsidian/docs/ORCAMENTO_PIXELLAB_CONCILIADO_M15.md."""
import json
from pathlib import Path
from collections import defaultdict
ROOT = Path(__file__).resolve().parents[1]
L = json.loads((ROOT / "godot/design/pixellab_ledger.json").read_text())
E = L["entries"]
def spent(phase=None, cat=None, prefix=None, status=("settled", "failed")):
    t = 0.0
    for e in E:
        if e["status"] not in status: continue
        if phase and e["phase"] != phase: continue
        if cat and e["category"] != cat: continue
        if prefix and not e["id"].startswith(prefix): continue
        t += float(e.get("actual") or 0)
    return t
m15 = spent(prefix="m15_") + spent(prefix="acao_") * 0
lot4 = {c: spent("lot4", c) for c in ("fauna", "terrain_flora", "buildings", "furniture_objects", "characters", "actions", "ui", "contingencia")}
lo2 = spent("lot2", "terrain_flora"); lo3f = spent("lot3", "fauna"); lo3c = spent("lot3", "characters"); lo3a = spent("lot3", "actions")
bal = L["balance_verified"]
rows = [
 ("Fauna e animações (lot4 75)", 75, lot4["fauna"]), ("Paisagem e vegetação (lot4 55)", 55, lot4["terrain_flora"]),
 ("Construções + interiores + equipamentos (lot4 grupo 40)", 40, lot4["buildings"] + lot4["furniture_objects"]), ("Moradores (lot4 30)", 30, lot4["characters"]),
 ("Ações do protagonista (lot4 25)", 25, lot4["actions"]), ("Interface e ícones (lot4 15)", 15, lot4["ui"]), ("Correções e contingência (lot4 20)", 20, lot4["contingencia"]),
 ("Sobra: paisagem (lot2, de 21; 10 já gastos no M14)", 21, min(21.0, max(0.0, lo2 - 19.0))), ("Sobra: fauna (lot3, de 11)", 11, max(0.0, lo3f - 29.0)),
 ("Sobra: moradores (lot3, de 5)", 5, max(0.0, lo3c - 19.0)), ("Sobra: ações (lot3, de 1)", 1, max(0.0, lo3a - 13.0)),
]
out = ["# Orçamento PixelLab conciliado | CP-65 (M15)", f"Saldo real verificado no ledger: **{bal:g}** (1.748 no início do M15). Reserva de 300 intacta; lote antigo de 400 fechado; o lote de 260 do M15 substitui a proposta antiga (sem duplicar) e soma só as 28 sobras anteriores. Sublotes 80/100/80 liberados por gate (`lot4_gate` no ledger).", "",
       "| Autorização | Teto | Gasto (inclui falhas cobradas) | Restante |", "|---|---:|---:|---:|"]
for n, cap, u in rows:
    out.append(f"| {n} | {cap} | {u:g} | {max(cap-u,0):g} |")
tot = sum(u for _, _, u in rows)
out += ["", f"Total gasto no M15 (lot4 + sobras): **{tot:g}** de 288 autorizados. Falhas cobradas registradas: " + ", ".join(e["id"] for e in E if e["id"].startswith("m15_") and e["status"] == "failed") + ".",
        "Observação: o teto por fase vem do guard `tools/pixellab_budget_m06.mjs` (auditável offline); a conciliação por categoria acima usa o ledger. Arte rejeitada ou não integrada não conta como conteúdo concluído (ver INVENTARIO_ATIVOS_M15)."]
(ROOT / "Ilha_Viva_Obsidian/docs/ORCAMENTO_PIXELLAB_CONCILIADO_M15.md").write_text("\n".join(out) + "\n")
print("\n".join(out))
