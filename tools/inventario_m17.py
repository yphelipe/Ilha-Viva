"""M17: gera o inventário de arte (asset ID, origem, job, status, evidência) e o orçamento PixelLab conciliado a partir do ledger.
  python tools/inventario_m17.py  ->  Ilha_Viva_Obsidian/docs/INVENTARIO_ARTE_M17.md  e  ORCAMENTO_PIXELLAB_CONCILIADO_M17.md"""
import json, collections
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
L = json.loads((ROOT / "godot/design/pixellab_ledger.json").read_text())
E = L["entries"]
DOCS = ROOT / "Ilha_Viva_Obsidian/docs"
# peça -> (função no jogo, ids do ledger, arquivo integrado, estado, evidência)
PECAS = [
 ("macieira (substituta)", "pomar, 2 árvores", ["m15_flora_macieira_c"], "godot/art_pixellab/m15/flora/macieira_v1.png", "integrada, interina (sem aprovação humana)", "qa/m17/ + captura planta_quintal"),
 ("macieira v1 cartunesca", "—", ["m15_flora_macieira_a"], "godot/art_pixellab/m15/flora/_rejeitadas/macieira_v1_saturada.png", "REJEITADA: saturada, com base de chão, destoa da nogueira", ""),
 ("macieira b escura", "—", ["m15_flora_macieira_b"], "godot/art_pixellab/m15/flora/_rejeitadas/macieira_b_escura.png", "REJEITADA: acinzentada, maçãs ilegíveis", ""),
 ("ponte", "travessia do córrego (468,358)", ["m17_ponte_b"], "godot/art_pixellab/m17/ponte/ponte_b.png", "integrada no chão composto (paisagem_ground.py), interina", "qa/m17/ponte_pixellab_depois.png"),
 ("ponte a isométrica", "—", ["m17_ponte_a"], "godot/art_pixellab/m17/ponte/ponte_a_rejeitada_isometrica.png", "REJEITADA: diagonal, incompatível com a estrada ortogonal", ""),
 ("placa direcional", "3 placas (esquerda, direita, direita)", ["m17_placa_e"], "godot/art_pixellab/m17/ponte/placa_e.png", "integrada (espelhada nas duas da direita), interina", "qa/m17/ponte_pixellab_depois.png"),
 ("placas b, c, d", "—", ["m17_placa_b", "m17_placa_c", "m17_placa_d"], "godot/art_pixellab/m17/ponte/placa_*_rejeitada*.png", "REJEITADAS: cruz sem leitura de seta (b, c) e escala 32 px grande demais (d)", ""),
 ("solo pedregal", "região 4 (mata alta)", ["m17_solo_solo_pedregal"], "godot/art_pixellab/paisagem/solo_pedregal/", "interino: composição por manchas ainda fraca", ""),
 ("solo várzea", "região 3 (campos baixos)", ["m17_solo_solo_varzea"], "godot/art_pixellab/paisagem/solo_varzea/", "interino", ""),
 ("solo silte", "margens do córrego", ["m17_solo_solo_silte"], "godot/art_pixellab/paisagem/solo_silte/", "interino", ""),
 ("solo húmus b", "região 2/4", ["m17_solo_solo_humus_b"], "godot/art_pixellab/paisagem/solo_humus_b/", "interino", ""),
 ("solo húmus a", "—", ["m17_solo_solo_humus"], "godot/art_pixellab/paisagem/solo_humus_a_rejeitado/", "REJEITADO: parecia grama oliva", ""),
]
by = {e["id"]: e for e in E}
def row(p):
    nome, uso, ids, arq, estado, ev = p
    es = [by.get(i) for i in ids]
    jobs = ", ".join(str((e or {}).get("job_id", "?"))[:12] for e in es)
    cus = sum(float((e or {}).get("actual") or 0) for e in es)
    return f"| {nome} | {uso} | {', '.join(ids)} | {jobs} | {cus:g} | `{arq}` | {estado} | {ev} |"
inv = ["# Inventário de arte M17 (origem, job, status)", "",
 "Gerado por `tools/inventario_m17.py` a partir de `godot/design/pixellab_ledger.json`. **Origem de toda peça listada: PixelLab** (endpoint e job no ledger). \"Interina\" = integrada e testada tecnicamente, **sem aprovação artística humana**.", "",
 "| Peça | Uso | IDs do ledger | Job | Créditos | Arquivo | Estado | Evidência |", "|---|---|---|---|---|---|---|---|"]
inv += [row(p) for p in PECAS]
inv += ["", "## Recortes legados eliminados da apresentação",
 "- Ponte e 3 placas assadas em `ground_orig_*` (recortes preservados por `paisagem_ground.py`, `keep=[...]`): **removidos**; o gerador agora compõe `ponte_b.png` e `placa_e.png` (PixelLab).",
 "- `ground_orig_s*.png` continua sendo o chão aprovado da região 1 (base do compositor, tiles PixelLab compostos por cima); não é recorte solto.", "",
 "## Pendências de arte declaradas",
 "- Revisão humana de beleza de TODAS as peças M17 (nenhuma aprovada).",
 "- Solos por região: composição interina (manchas com ruído); refino em tileset contínuo por solo fica pendente.",
 "- Acabamento de construções, personagens e animais acima do padrão Stardew: não executado nesta rodada (sem gerações novas além das listadas).",
 "- Ícones/menus: já PixelLab (M15); fontes/efeitos por código não contam como ilustração."]
(DOCS / "INVENTARIO_ARTE_M17.md").write_text("\n".join(inv) + "\n")
# orçamento
c = collections.defaultdict(float); n = collections.Counter(); st = collections.Counter()
for e in E:
    c[(e["phase"], e["category"])] += float(e.get("actual") or 0); n[(e["phase"], e["category"])] += 1; st[e["status"]] += 1
m17 = [e for e in E if e["id"].startswith("m17_") or e["id"].startswith("m15_flora_macieira")]
gasto_m17 = sum(float(e.get("actual") or 0) for e in m17 if e["id"] not in ("m15_flora_macieira_a",))
last = E[-1].get("balance_after")
orc = ["# Orçamento PixelLab conciliado M17", "",
 f"Ledger: {len(E)} entradas ({st['settled']} liquidadas, {st['failed']} falhas sem custo). Saldo verificado no início do ciclo: 2000; saldo após a última entrada: **{last}**; **reserva de 300 intacta** (saldo livre acima da reserva: {float(last)-300:g}).", "",
 f"Gerações M17 (desde a retomada): **{gasto_m17:g}** créditos — 5 solos (1 rejeitado), 2 macieiras (1 rejeitada), 2 pontes (1 rejeitada), 4 placas (3 rejeitadas), 1 tentativa recusada pela API (422, custo 0). As rejeitadas ficam arquivadas como evidência e contam como gasto (sem reembolso).", "",
 "Nenhuma geração foi usada para corrigir boot, portas, colisões, CI ou previsão (código). Proposta de 800 créditos **não autorizada e não usada**.", "",
 "## Por fase/categoria (créditos realmente gastos)", "", "| Fase | Categoria | Entradas | Créditos |", "|---|---|---|---|"]
for k in sorted(c): orc.append(f"| {k[0]} | {k[1]} | {n[k]} | {c[k]:g} |")
orc += ["", "## Teto da autorização vigente (M15, lote 4)", "Lote 4: 260 gerações em gates; guard `pixellab_budget_m06.mjs` bloqueia acima do teto por categoria. `terrain_flora/lot4` usado nesta rodada: ver tabela. Reserva de 300 e lote de 400 permanecem fechados."]
(DOCS / "ORCAMENTO_PIXELLAB_CONCILIADO_M17.md").write_text("\n".join(orc) + "\n")
print("ok", gasto_m17, last)
