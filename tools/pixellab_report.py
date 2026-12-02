"""Builds godot/art_pixellab/MANIFESTO.json and Ilha_Viva_Obsidian/docs/RELATORIO_PIXELLAB_M06.md from the ledger + files."""
import hashlib, json, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import pixellab_client as P
ROOT = P.ROOT
ART = P.ART
L = P.load_ledger()
gens, total, _ = P.balance()
STATUS = {  # grupo -> (pasta, ids do ledger, decisão, nota)
 "fox/char_v5": ("fox/char_v5", ["fox_char_v5"], "rejeitada", "primeira raposa: cinza escura com proporções de cão"),
 "fox/walk8": ("fox/walk8", ["fox_walk8_v3"], "rejeitada", "marcha da raposa cinza (substituída)"),
 "fox/run8": ("fox/run8", ["fox_run8_v1"], "rejeitada", "corrida da raposa cinza (substituída)"),
 "fox/idle": ("fox/idle", ["fox_idle_v1"], "rejeitada", "idle da raposa cinza (substituída)"),
 "fox/walk_south_pm": ("fox/walk_south_pm", ["fox_south_walk_pm_v1"], "rejeitada", "vista frontal da raposa cinza (substituída)"),
 "fox/fox_v3a": ("fox/fox_v3a", ["fox_v3a"], "candidata ativa", "raposa ruiva 48 px (create-character-v3, 8 direções): base aprovada na direção de arte"),
 "fox/fox_v3b": ("fox/fox_v3b", ["fox_v3b"], "alternativa", "variante cinza e ferrugem; guardada para eventual segunda espécie"),
 "fox/fox_cat4": ("fox/fox_cat4", ["fox_cat4"], "rejeitada", "esqueleto de gato sem referência: perdeu a identidade"),
 "fox/v3a_walk": ("fox/v3a_walk", ["foxv3_walk_ew_v1"], "rejeitada", "marcha por texto: cauda instável e corpo 3/4"),
 "fox/v3a_cat": ("fox/v3a_cat", ["foxv3_cat_ref_v1"], "candidata ativa", "esqueleto de gato com as vistas leste/sul da v3a como referência"),
 "fox/v3a_cat_walk8": ("fox/v3a_cat_walk8", ["foxv3_walk8_tpl_v1"], "candidata ativa", "marcha: leste usada; oeste espelhado (oeste gerado foi rejeitado)"),
 "fox/v3a_cat_run8": ("fox/v3a_cat_run8", ["foxv3_run8_tpl_v1"], "candidata ativa", "corrida/galope leste (oeste espelhado)"),
 "fox/v3a_cat_idle": ("fox/v3a_cat_idle", ["foxv3_idle_tpl_v1"], "candidata ativa", "parada leste (oeste espelhado)"),
 "fox/v3a_cat_walk_south": ("fox/v3a_cat_walk_south", ["foxv3_walk_south_pm_v1"], "candidata ativa", "marcha frontal por texto"),
 "fox/v3a_cat_walk8n": ("fox/v3a_cat_walk8n", ["foxv3_walk8_north_v1"], "rejeitada", "vista de costas fica ereta (suricato); norte usa o perfil"),
 "fox/s32_v3": ("fox/s32_v3", ["foxs_v3_char_v1", "foxs_cat_ref_v1"], "rejeitada", "tentativa em 32 px: pose ereta; escala é resolvida no pós-processo"),
 "fox/s32_walk8": ("fox/s32_walk8", ["foxs_walk8_v1"], "rejeitada", "derivada da tentativa 32 px"),
 "fox/s32_run8": ("fox/s32_run8", ["foxs_run8_v1"], "rejeitada", "derivada da tentativa 32 px"),
 "fox/s32_idle": ("fox/s32_idle", ["foxs_idle_v1"], "rejeitada", "derivada da tentativa 32 px"),
 "fox/s32_walk_south": ("fox/s32_walk_south", ["foxs_walk_south_v1"], "rejeitada", "derivada da tentativa 32 px"),
 "cow/char_v2": ("cow/char_v2", ["cow_char_v2", "cow_char_v1"], "rejeitada", "vaca da primeira rodada: cartunesca, pior que a arte antiga"),
 "cow/walk8": ("cow/walk8", ["cow_walk8_v1", "cow_walk8_south_v1"], "rejeitada", "marcha da vaca da primeira rodada"),
 "cow/rest_idle": ("cow/rest_idle", ["cow_restidle_v1"], "rejeitada", "idle da primeira vaca"),
 "cow/eating": ("cow/eating", ["cow_eating_v1"], "rejeitada", "pose incorreta"),
 "cow/sleep_cycle": ("cow/sleep_cycle", ["cow_sleep_v1"], "rejeitada", "não lê como vaca deitada"),
 "cow/v3_64": ("cow/v3_64", ["cow3_v3_char_v1"], "candidata ativa", "vaca Jersey 64 px (create-character-v3, 8 direções)"),
 "cow/v3_horse": ("cow/v3_horse", ["cow3_horse_ref_v1"], "candidata ativa", "esqueleto de cavalo com referências da v3"),
 "cow/v3_walk8": ("cow/v3_walk8", ["cow3_walk8_v1"], "candidata ativa", "marcha leste (oeste espelhado); passa no teste de deslizamento"),
 "hero/char_v1": ("hero/char_v1", ["hero_char_v1"], "rejeitada", "protagonista v1: estreito (11-14 px de largura), proporção incompatível com o cenário"),
 "hero/walk8": ("hero/walk8", ["hero_walk8_v1"], "rejeitada", "caminhada do protagonista v1"),
 "hero/run8": ("hero/run8", ["hero_run8_v1"], "rejeitada", "corrida do protagonista v1"),
 "hero/herov2_a": ("hero/herov2_a", ["herov2_a"], "REPROVADO (auditoria 6485d09)", "protagonista v2: proporções largas pela API (cabeça 1,25 / ombros 1,45 / quadril 1,3); base do corpo masculino médio"),
 "hero/herov2_b": ("hero/herov2_b", ["herov2_b"], "alternativa", "variante 'heroic' com barba; guardada para futuro modelo"),
 "hero/v2_walk8": ("hero/v2_walk8", ["herov2_walk8_v1"], "REPROVADO (v2)", "caminhada leste/sul/norte (oeste espelhado)"),
 "hero/v2_run8": ("hero/v2_run8", ["herov2_run8_v1"], "REPROVADO (v2)", "corrida leste/sul/norte (oeste espelhado)"),
 "fox/v3a_walk_north": ("fox/v3a_walk_north", ["fox_north_pm_v1"], "candidata ativa", "marcha de costas (texto), substitui o perfil usado no norte"),
 "cow/v3_walk_south": ("cow/v3_walk_south", ["cow_south_pm_v1"], "candidata ativa", "marcha de frente (texto)"),
 "cow/v3_walk_north": ("cow/v3_walk_north", ["cow_north_pm_v1"], "candidata ativa", "marcha de costas (texto)"),
 "hero/base_masc_a": ("hero/base_masc_a", ["base_masc_a"], "APROVADA pelo usuário (animação e integração)", "base masculina (v3 do zero + mannequin, 48 px, vista alta)"),
 "hero/base_fem_a": ("hero/base_fem_a", ["base_fem_a"], "APROVADA pelo usuário (animação e integração)", "base feminina (v3 do zero + mannequin, 48 px, vista alta)"),
 "hero/masc_walk8": ("hero/masc_walk8", ["anim_masc_walk8"], "em uso (candidata ativa)", "caminhada masculina leste (template walking-8-frames)"),
 "hero/masc_walk8b": ("hero/masc_walk8b", ["anim_masc_walk8b"], "em uso (candidata ativa)", "caminhada masculina sul e norte"),
 "hero/masc_run8": ("hero/masc_run8", ["anim_masc_run8"], "em uso (candidata ativa)", "corrida masculina leste/sul/norte"),
 "hero/masc_pickup": ("hero/masc_pickup", ["anim_masc_pickup"], "em uso (candidata ativa)", "pegar/agachar (plantar, colher, recolher): leste"),
 "hero/fem_walk8": ("hero/fem_walk8", ["anim_fem_walk8"], "em uso (candidata ativa)", "caminhada feminina leste/sul/norte"),
 "hero/fem_run8": ("hero/fem_run8", ["anim_fem_run8"], "em uso (candidata ativa)", "corrida feminina leste/sul/norte (algumas poses de perna escura no sul)"),
 "hero/fem_pickup": ("hero/fem_pickup", ["anim_fem_pickup"], "em uso (candidata ativa)", "pegar/agachar feminino: leste"),
 "hen/char_v1": ("hen/char_v1", ["hen_char_v1"], "candidata", "galinha 8 direções sem esqueleto (a refazer com o pipeline da raposa quando o lote 1 for liberado)"),
 "hen/walk_pm": ("hen/walk_pm", ["hen_walk_pm_v1"], "candidata", "marcha E/O; deslizamento 2,18 px > 2,00 (dispensa declarada no teste); não promovida"),
 "hen/walk_pm2": ("hen/walk_pm2", ["hen_walk_pm_v2"], "rejeitada", "2ª tentativa paga: deslizamento 3,2 px"),
 "coop/repaired_v1": ("coop", ["coop_repaired_v1"], "rejeitada", "cópia da arte antiga"),
 "coop/repaired_v2": ("coop", ["coop_repaired_v2"], "rejeitada", "ruído, sem ganho"),
 "coop/degraded_v1": ("coop", ["coop_degraded_v1"], "rejeitada", "não preserva a área ocupada"),
 "furniture/bed": ("furniture", ["bed_v1"], "candidata ativa (interior da casa)", "cama rústica; footprint 2,0 x 0,95 m, espelhada contra a parede oeste"),
 "furniture/nest": ("furniture", ["nest_v1"], "candidata", "ninho com ovos (galinheiro ainda com arte antiga)"),
 "furniture/table": ("furniture", ["table_v1"], "candidata ativa (interior da casa)", "mesa com duas cadeiras; footprint 1,5 x 1,1 m"),
 "furniture/chest": ("furniture", ["chest_v1"], "candidata ativa (interior da casa)", "baú reforçado; footprint 0,8 x 0,55 m"),
 "furniture/stove": ("furniture", ["stove_v1"], "candidata ativa (interior da casa)", "fogão a lenha; footprint 0,7 x 0,7 m"),
 "furniture/trough": ("furniture", ["trough_v1"], "candidata", "cocho (P2)"),
 "hats/straw": ("hats/straw", ["hat_straw_south", "hat_straw_east", "hat_straw_north"], "em uso (candidata ativa)", "chapéu de palha: edição da base masculina; camada extraída por diferença e ancorada à cabeça por quadro; feltro é variante recolorida (sem geração)"),
 "hats/cap": ("hats/cap", ["hat_cap_south", "hat_cap_east", "hat_cap_north"], "em uso (candidata ativa)", "boné: 3 vistas (a vista leste foi cobrada 0 e a norte 2; saldo conciliado)"),
 "tecidos/xadrez": ("tecidos", ["tecido_xadrez", "tecido_xadrez_v2"], "em uso (candidata ativa)", "textura xadrez aplicada por máscara de material; a 1ª resposta foi perdida por falha do leitor (1 geração gasta sem arte, registrada no ledger)"),
 "tecidos/jeans": ("tecidos", ["tecido_jeans"], "em uso (candidata ativa)", "textura jeans aplicada por máscara (contraste reduzido no jogo)"),
 "hair/fade": ("hair/fade", ["hat_fade_south", "hat_fade_east", "hat_fade_north", "hat_fade_north_r2"], "em uso (candidata ativa)", "degradê curto masculino: a 1ª vista norte saiu de frente (rejeitada, 1 geração), a 2ª tentativa ('visto por trás') foi aceita; teto de 122 atingido"),
 "hair/raspado": ("hair/raspado", ["hat_buzz_south", "hat_buzz_east", "hat_buzz_north"], "em uso (candidata ativa)", "penteado raspado masculino: edição da base; camada de cabeça que substitui a cabeça do corpo; ids do ledger usam o prefixo 'hat_buzz' (nome de trabalho)"),
}
led = {e["id"]: e for e in L["entries"]}
assets = []
for name, (d, ids, dec, note) in STATUS.items():
    files = sorted(p for p in (ART / d).rglob("*.png") if "_refs" not in p.parts and (name.split("/")[-1] in p.name or "/" in name and not p.parent.name == "coop" and not p.parent.name == "furniture" or True))
    if d in ("coop", "furniture"):
        stem = name.split("/")[-1]
        files = [p for p in (ART / d).glob("*.png") if p.stem.startswith(stem)]
    entries = [{"id": i, "job_id": led[i].get("job_id"), "cost": led[i].get("actual"), "status": led[i]["status"]} for i in ids if i in led]
    assets.append({"asset": name, "decision": dec, "note": note, "ledger": entries,
                   "files": [{"path": str(p.relative_to(ART)), "sha256": hashlib.sha256(p.read_bytes()).hexdigest()} for p in files]})
spent_all = sum(float(e.get("actual") or 0) for e in L["entries"])
spent = sum(float(e.get("actual") or 0) for e in L["entries"] if e.get("phase") == "pilot")
by_cat = {}
for e in [x for x in L["entries"] if x.get("phase") == "pilot"]:
    by_cat[e["category"]] = by_cat.get(e["category"], 0) + float(e.get("actual") or 0)
failed = [e["id"] for e in L["entries"] if e["status"] == "failed"]
man = {"schema": 1, "balance_generations": gens, "plan_total": total, "pilot_spent": spent, "total_spent_all_phases": spent_all, "by_phase": {ph: sum(float(e.get("actual") or 0) for e in L["entries"] if e.get("phase") == ph) for ph in ("pilot", "lot2", "lot3")}, "by_category": by_cat,
       "failed_requests": failed, "pilot_approved": L.get("pilot_approved", False), "assets": assets}
(ART / "MANIFESTO.json").write_text(json.dumps(man, indent=1, ensure_ascii=False))
md = ["# Relatório de consumo PixelLab — M06 (piloto)", "", "> Atualizado automaticamente por `tools/pixellab_report.py` (saldo real + ledger).", "",
      f"Saldo real consultado em `GET /v2/balance`: **{gens:.0f}** gerações restantes de {total:.0f} (ciclo Tier 1).",
      f"Gasto do piloto: **{spent:.0f}** de 122 gerações. Tetos do piloto (total 122): fauna 62 (congelada) / protagonistas 51 / construções 3 / móveis e objetos 6 (protagonistas: +14 e depois +16 gerações autorizadas pelo usuário, exclusivamente para os dois corpos e sua personalização visual; lote de 400 fechado; reserva de 300 intocada). Lote 1 **não iniciado**: aguarda aprovação visual explícita do usuário (`pilot_approved: false`).", "",
      "| Categoria | Gasto | Teto piloto |", "|---|---|---|"]
caps = {"fauna": 62, "characters": 51, "buildings": 3, "furniture_objects": 6}
for k, v in by_cat.items():
    md.append(f"| {k} | {v:.0f} | {caps.get(k, '-')} |")
md += ["", "## Distribuição das 2.000 gerações mensais (guarda `tools/pixellab_budget_m06.mjs`)", "",
       "| Frente | Teto no mês |", "|---|---|", "| Fauna (7 espécies atuais + novas) | 650 |", "| Vegetação e terreno | 350 |", "| Construções e interiores | 250 |", "| Protagonista, moradores e futuros personagens | 250 |", "| Móveis, objetos e ferramentas | 150 |", "| Interface | 50 |", "| **Reserva para correções e imprevistos** | **300** (mínimo exigido: 250; intocável sem autorização) |", "",
       "Regra de reaproveitamento: um personagem ou animal custa de 6 a 10 gerações (base + esqueleto com referências + marcha + corrida/parada + vista frontal); o oeste é espelhado do leste (grátis), vistas ruins viram perfil, e a escala de cena é resolvida no pós-processo, não regenerando.", "",
       f"Pedidos que falharam por validação (custo 0, sem cobrança): {', '.join(failed) if failed else 'nenhum'}.", "",
       "## Ativos, decisão e custo", "", "| Ativo | Decisão | Custo (gerações) | Observação |", "|---|---|---|---|"]
for a in assets:
    cost = sum(float(x["cost"] or 0) for x in a["ledger"])
    md.append(f"| {a['asset']} | {a['decision']} | {cost:.0f} | {a['note']} |")
md += ["", "Hashes SHA-256 dos arquivos, IDs de job e custo por pedido: `godot/art_pixellab/MANIFESTO.json` e `godot/design/pixellab_ledger.json`. Nenhuma URL efêmera, token ou credencial é gravada.", "",
       "## Lições comprovadas", "",
       "- O custo observado por chamada é pago por direção: animação por template = 1 geração/direção/quadros 8; `pixminimax` = 1 por direção; personagem 4 direções = 1; `create-character-v3` sem esqueleto 32 px = 2.",
       "- Esqueletos de quadrúpede existem só para urso, gato, cão, cavalo e leão; aves usam `create-character-v3` + animação por texto.",
       "- `GET /characters/{id}/zip` entrega as rotações; o host de armazenamento (backblaze) é bloqueado pelo proxy do ambiente.",
       "- `/map-objects` com `init_image` forte apenas copia a arte aprovada; com força baixa produz ruído; degradação de construção por texto não preserva o footprint — melhor usar `/objects/{id}/states` ou manter a arte aprovada com tintura/estado em motor.",
       "- **Receita que funcionou (raposa, vaca):** `create-character-v3` sem esqueleto produz a arte-base profissional (8 direções); depois `create-character-with-4-directions` com o esqueleto mais próximo (gato/cavalo) e as vistas leste/sul da base como `directions` dá marcha/corrida/parada coerentes. Gerar direto pelo esqueleto com paleta forçada produziu 'cão acinzentado'.",
       "- Tamanhos pequenos (32 px) pioram a pose: gerar em 48–64 px e reduzir no pós-processo (`tools/pixellab_post.py`: redução por caixa + ajuste à paleta própria + troca de azuis fora do modelo).",
       "- Vista frontal/dorsal de quadrúpedes por template é frágil (raposa sentada, vaca com cabeça duplicada): usar `pixminimax` por texto e validar visualmente antes de gastar."]
# ---- lote 2 (M08): gerado direto do ledger (fase lot2)
l2 = [e for e in L["entries"] if e.get("phase") == "lot2"]
l2caps = {"buildings": 16, "tool_animations": 24, "terrain_flora": 40}
l2by = {}
for e in l2:
    l2by[e["category"]] = l2by.get(e["category"], 0) + float(e.get("actual") or 0)
md += ["", "## Lote 2 (M08, autorizado até 80 gerações; tetos, não obrigação)", "",
       f"Gasto do lote 2: **{sum(l2by.values()):.0f} de 80**. Lote de 400 fechado; reserva de 300 intocada; saldo real **{gens:.0f}**.", "",
       "| Categoria | Gasto | Teto |", "|---|---|---|"] + [f"| {k} | {l2by.get(k, 0):.0f} | {v} |" for k, v in l2caps.items()] + [
       "", "| Pedido | Custo | Status | Observação |", "|---|---|---|---|"]
for e in l2:
    md.append(f"| {e['id']} | {float(e.get('actual') or 0):.0f} | {e['status']} | {str(e.get('note',''))[:110]} |")
md += ["", "Técnicas validadas no lote 2: animação v3 por texto (ferramentas, 1 geração/direção a 48 px, 9 quadros); `create-tileset` standard 16 px (1 geração; terreno Wang composto offline); `create-image-pixen` sem fundo para vegetação (1 geração; árvores muito boas, arbustos/pedras exigem prompt e vista 'low top-down' com contorno preto, flores vêm com base de terra e são recortadas); `edit-image-pixen` do exterior original preserva forma e pegada com prompt detalhado (1 geração por estado, 8 estados).",
       "Falhas: 2 pedidos recusados por validação (lado menor que 32 exige quadrado; custo 0); tileset de neve gerado ficou liso e foi substituído por gradação de inverno sobre a composição (1 geração sem uso final); 1ª tentativa de flores/arbusto/pedra rejeitada por estilo (3 gerações)."]
l3 = [e for e in L["entries"] if e.get("phase") == "lot3"]
l3by = {}
for e in l3:
    l3by[e["category"]] = l3by.get(e["category"], 0) + float(e.get("actual") or 0)
md += ["", "## Fase M09 (lot3, autorizada em 2026-12-02: até 78 novas; teto combinado com as sobras do lote 2 = 107)", "",
       f"Gasto da fase M09: **{sum(l3by.values()):.0f} de 78**. Resumo por fase: piloto {spent:.0f}/122, lote 2 {sum(l2by.values()):.0f}/80, M09 {sum(l3by.values()):.0f}/78; total geral {spent_all:.0f}; saldo real {gens:.0f}; reserva de 300 intocada; lote de 400 fechado.", "",
       "| Categoria | Gasto | Teto |", "|---|---|---|"] + [f"| {k} | {l3by.get(k, 0):.0f} | {v} |" for k, v in {"fauna": 40, "characters": 24, "actions": 14}.items()] + ["", "| Pedido | Custo | Status | Observação |", "|---|---|---|---|"]
for e in l3:
    md.append(f"| {e['id']} | {float(e.get('actual') or 0):.0f} | {e['status']} | {str(e.get('note',''))[:110]} |")
(ROOT / "Ilha_Viva_Obsidian/docs/RELATORIO_PIXELLAB_M06.md").write_text("\n".join(md) + "\n")
print("pilot", spent, "todas as fases", spent_all, "saldo", gens)
