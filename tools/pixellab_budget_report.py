"""Read-only PixelLab budget accounting. Never authorizes a generation."""
from collections import Counter
from math import isfinite


def budget_report(ledger, m18=0):
    entries = ledger["entries"]
    phase, category = Counter(), Counter()
    failures, unknown, divergent, duplicate = [], [], [], []
    seen = set()
    latest = None
    paid_failures = 0
    settled = 0
    def number(x):
        return isinstance(x, (int, float)) and not isinstance(x, bool) and isfinite(x)
    for e in entries:
        ident = e["id"]
        if ident in seen:
            duplicate.append(ident)
        seen.add(ident)
        cost = e.get("actual")
        before, after = e.get("balance_before"), e.get("balance_after")
        if number(after):
            latest = after
        if not number(cost) or cost < 0:
            unknown.append(ident)
            continue
        phase[e["phase"]] += cost
        category[e["category"]] += cost
        if e.get("status") == "settled":
            settled += cost
        elif e.get("status") == "failed":
            failures.append((ident, cost))
            paid_failures += cost
        if number(before) and number(after) and abs(before - after - cost) > 1e-6:
            divergent.append(ident)
    charged = sum(phase.values())
    def show(value):
        return f"{value:g}" if number(value) else "não registrado"
    lines = ["# Orçamento PixelLab (M18) | auditoria do ledger", "",
             f"Saldo verificado histórico: **{show(ledger.get('balance_verified'))}** em {ledger.get('balance_verified_at', 'data desconhecida')}. Último saldo registrado em uma entrada: **{show(latest)}**. Não são uma consulta à API atual.",
             "Reserva de 300 intocável. Saldo não equivale a autorização; o guard e a consulta atual à API continuam obrigatórios.", "",
             f"Total de custos registrados (todos os estados): **{charged:g}**. Custos de jobs liquidados: {settled:g}. Falhas com custo zero conhecido: {sum(c == 0 for _, c in failures)}. Falhas cobradas: {sum(c > 0 for _, c in failures)} ({paid_failures:g} créditos). Gasto das peças M18 inventariadas: {m18:g}.",
             f"Entradas sem custo válido: {len(unknown)}. IDs duplicados: {len(duplicate)}. Divergências entre custo e diferença de saldos: {len(divergent)}. Não corrigir saldos históricos sem recibo; conciliar antes de novas chamadas pagas.", "",
             "| Fase | Custos registrados |", "|---|---:|"]
    lines += [f"| {k} | {v:g} |" for k, v in sorted(phase.items())]
    lines += ["", "| Categoria | Custos registrados |", "|---|---:|"]
    lines += [f"| {k} | {v:g} |" for k, v in sorted(category.items())]
    lines += ["", "## Pendências da conciliação"]
    for label, values in [("IDs duplicados", duplicate), ("Custo ausente/inválido", unknown), ("Diferença de saldo", divergent)]:
        lines.append(f"- {label}: {', '.join(values) or 'nenhum'}.")
    lines += [f"- Falha cobrada: {ident} ({cost:g} créditos)." for ident, cost in failures if cost > 0]
    lines += ["", "## Autorizações e gates registrados (não são novas permissões)"]
    for lot in ("lot2", "lot3", "lot4", "lot5"):
        lines.append(f"- {lot}: autorizado no ledger = {ledger.get(lot + '_authorized', 'não registrado')}; gate = {ledger.get(lot + '_gate', 'não registrado')}; custo contabilizado = {phase[lot]:g}.")
        if ledger.get(lot + "_note"):
            lines.append(f"  - Registro de autorização: {ledger[lot + '_note']}")
    lines += ["", "Auditoria somente de registros. Não prova aprovação de arte, saldo atual, nem liberação de nova geração."]
    return "\n".join(lines) + "\n"
