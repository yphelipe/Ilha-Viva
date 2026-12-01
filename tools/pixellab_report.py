"""Builds godot/art_pixellab/MANIFESTO.json and Ilha_Viva_Obsidian/docs/RELATORIO_PIXELLAB_M06.md from the ledger + files."""
import hashlib, json, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import pixellab_client as P
ROOT = P.ROOT
ART = P.ART
L = P.load_ledger()
gens, total, _ = P.balance()
STATUS = {  # asset group -> (dir, ledger ids, decision, note)
 "fox/char_v5": ("fox/char_v5", ["fox_char_v5"], "candidata", "personagem base 4 direções (quadrúpede/gato)"),
 "fox/walk8": ("fox/walk8", ["fox_walk8_v3"], "candidata", "marcha 8 quadros E/W/N; sul rejeitado (animal sentado)"),
 "fox/run8": ("fox/run8", ["fox_run8_v1"], "candidata", "corrida 8 quadros E/W/N"),
 "fox/idle": ("fox/idle", ["fox_idle_v1"], "candidata", "idle 4 direções"),
 "fox/walk_south_pm": ("fox/walk_south_pm", ["fox_south_walk_pm_v1"], "candidata", "marcha frontal por texto (pixminimax); passos sutis"),
 "cow/char_v2": ("cow/char_v2", ["cow_char_v2"], "candidata", "personagem base"),
 "cow/walk8": ("cow/walk8", ["cow_walk8_v1"], "candidata", "marcha E/W/N; sul rejeitado (cabeça duplicada)"),
 "cow/rest_idle": ("cow/rest_idle", ["cow_restidle_v1"], "candidata", "idle em pé E/W/N"),
 "cow/eating": ("cow/eating", ["cow_eating_v1"], "rejeitada", "pose incorreta"),
 "cow/sleep_cycle": ("cow/sleep_cycle", ["cow_sleep_v1"], "rejeitada", "não lê como vaca deitada"),
 "hen/char_v1": ("hen/char_v1", ["hen_char_v1"], "candidata", "galinha 8 direções sem esqueleto (create-character-v3 custom)"),
 "hen/walk_pm": ("hen/walk_pm", ["hen_walk_pm_v1"], "candidata", "marcha E/W; deslizamento 2.18 px > 2.00 (waiver declarado no teste)"),
 "hen/walk_pm2": ("hen/walk_pm2", ["hen_walk_pm_v2"], "rejeitada", "2ª tentativa: ciclo mais regular visualmente, mas deslizamento 3.2 px"),
 "coop/repaired_v1": ("coop", ["coop_repaired_v1"], "rejeitada", "init_image forte: cópia da arte aprovada (sem ganho)"),
 "coop/repaired_v2": ("coop", ["coop_repaired_v2"], "rejeitada", "ruído de pixels; sem ganho sobre a arte aprovada"),
 "coop/degraded_v1": ("coop", ["coop_degraded_v1"], "rejeitada", "não preserva footprint; telhado desaparece"),
 "furniture/bed": ("furniture", ["bed_v1"], "candidata", "cama rústica; pivô/área de interação a definir na integração"),
 "furniture/nest": ("furniture", ["nest_v1"], "candidata", "ninho com ovos"),
 "furniture/trough": ("furniture", ["trough_v1"], "candidata", "cocho"),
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
spent = sum(float(e.get("actual") or 0) for e in L["entries"])
by_cat = {}
for e in L["entries"]:
    by_cat[e["category"]] = by_cat.get(e["category"], 0) + float(e.get("actual") or 0)
failed = [e["id"] for e in L["entries"] if e["status"] == "failed"]
man = {"schema": 1, "balance_generations": gens, "plan_total": total, "pilot_spent": spent, "by_category": by_cat,
       "failed_requests": failed, "pilot_approved": L.get("pilot_approved", False), "assets": assets}
(ART / "MANIFESTO.json").write_text(json.dumps(man, indent=1, ensure_ascii=False))
md = ["# Relatório de consumo PixelLab — M06 (piloto)", "",
      f"Saldo real consultado em `GET /v2/balance`: **{gens:.0f}** gerações restantes de {total:.0f} (ciclo Tier 1).",
      f"Gasto do piloto: **{spent:.0f}** de 100 gerações (teto por categoria: fauna 75 / construções 15 / móveis 10). Lote 1 **não iniciado**: exige aprovação visual explícita do usuário (`pilot_approved: false`).", "",
      "| Categoria | Gasto | Teto piloto |", "|---|---|---|"]
caps = {"fauna": 75, "buildings": 15, "furniture_objects": 10}
for k, v in by_cat.items():
    md.append(f"| {k} | {v:.0f} | {caps.get(k, '-')} |")
md += ["", f"Pedidos que falharam por validação (custo 0, sem cobrança): {', '.join(failed) if failed else 'nenhum'}.", "",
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
       "- Vista frontal/dorsal de quadrúpedes por template é frágil (raposa sentada, vaca com cabeça duplicada): usar `pixminimax` por texto e validar visualmente antes de gastar."]
(ROOT / "Ilha_Viva_Obsidian/docs/RELATORIO_PIXELLAB_M06.md").write_text("\n".join(md) + "\n")
print("spent", spent, "balance", gens)
