#!/usr/bin/env python3
"""M15 inventário de ativos e origens: cruza a régua (escala_ativos_m15.json), o ledger PixelLab (m15_*) e os arquivos para produzir
Ilha_Viva_Obsidian/docs/INVENTARIO_ATIVOS_M15.md (estados: integrado / candidato (arte na escala, sem uso) / rejeitado / pendente). Arte rejeitada ou não integrada NÃO conta como conteúdo concluído."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
A = json.loads((ROOT / "godot/design/escala_ativos_m15.json").read_text())["ativos"]
L = json.loads((ROOT / "godot/design/pixellab_ledger.json").read_text())["entries"]
led = {}
for e in L:
    if e["id"].startswith("m15_") and e["status"] == "settled":
        led[e["id"]] = e
ART = ROOT / "godot/art_pixellab/m15"
GROUP = {"equipamento": "equip", "interior": "interior", "construcao": "build", "ui": "ui", "flora": "flora", "vegetacao": "flora", "cultivo": "flora"}
INTEG = {
 "equip": "mundo (world_art: balde, regador, caixote, barril, espantalho, carrinho, rack, lampião, tronco; lenha e feno no quintal/celeiro/depósito)",
 "ui": "ícones de inventário/comércio/diário (data/ui_icons)",
}
INTEGRADO_OUTROS = {
 "bancada_cozinha": "interior da casa", "armario_louca": "interior da casa", "cadeira": "interior da casa (2)", "estante_livros": "interior da casa", "guarda_roupa": "interior da casa",
 "lareira_pedra": "interior da casa", "mesa_cabeceira": "interior da casa", "pia_bomba": "interior da casa", "tapete": "interior da casa (chão, sem colisão)",
 "abrigo_pasto": "pasto leste (colisão por pegada)", "poco_pedra": "pátio (colisão por pegada)",
 "nogueira": "clareira leste", "macieira": "pomar (2)", "salgueiro": "margem do córrego", "arvore_morta": "borda da mata", "amoreira": "cerca viva (2)", "arbusto_baga": "cerca viva (2)",
 "capim_alto": "pasto (verão/outono)", "capim_ralo": "quintal/pátio", "raizes": "base da nogueira", "vitoria_regia": "remansos do córrego (água viva)",
 "terra_arada": "canteiros (seco, molhado por escurecimento e geada)",
}
CAND = {
 "banco_sala": "removido do layout da casa (bloqueava a circulação: 150 células alcançáveis mínimas)", "oficina_tobias": "arte na escala; destino: povoado (região ainda não construída)",
 "comercio_helena": "arte na escala; destino: povoado", "estabulo": "arte na escala; sem função na região inicial", "casa_vizinha": "arte na escala; destino: povoado",
 "terra_umida": "substituída por escurecimento do canteiro arado", "barranco": "candidato; não colocado (aparência de bloco)", "pedra_grande": "REJEITADA: fundo translúcido azul no sprite (defeito do gerador); retirada da cena", "taboa": "candidato; ainda não colocado",
 "gelo_liso": "textura de gelo", "gelo_borda": "borda de gelo", "geada_capim": "geada sobre capim", "folhas_acumuladas": "folhas no chão (outono)", "pedra_rio": "pedra com espuma",
}
rows = []
for i, s in A.items():
    g = GROUP.get(s["cat"])
    f = ART / g / f"{i}_v1.png" if g else None
    # cultivos: integrados
    exists = bool(f and f.exists())
    if i.split("_")[0] in ("alface", "feijao", "cenoura", "tomate") and s["cat"] == "cultivo":
        st, onde = ("integrado", "canteiros por espécie e estágio") if exists else ("pendente", "")
    elif i in INTEGRADO_OUTROS and exists:
        st, onde = "integrado", INTEGRADO_OUTROS[i]
    elif i in CAND and exists:
        st, onde = ("candidato", CAND[i])
    elif s["cat"] in ("equipamento",) and exists:
        st, onde = "integrado", INTEG["equip"]
    elif s["cat"] == "ui" and exists:
        st, onde = "integrado", INTEG["ui"] + (" (ovo: arte provisória a refazer)" if i == "ovo" else "")
    elif s["cat"] == "flora" and exists:
        st, onde = "integrado", "flora sazonal (M14, 10 espécies)"
    elif s["cat"] == "fauna" and i in ("opossum", "hummingbird"):
        st, onde = "rejeitado", {"opossum": "silhueta ilegível a 21 px; refazer", "hummingbird": "7 px ilegíveis; refazer com canvas dedicado"}[i]
    elif s["cat"] == "fauna":
        d = ROOT / f"godot/art_pixellab/m15/fauna/{i}"
        at = ROOT / f"godot/data/fauna_m15/{i}/atlas.json"
        st, onde = ("integrado", "visitante da fauna regional (andar, forragear, descansar; população e presença no modelo)") if at.exists() else (("em produção", "arte gerada, conjunto pendente") if d.exists() else ("pendente", "sem habitat na região inicial" if i in ("wood_duck","turtle") else ""))
    else:
        st, onde = ("pendente", "") if not exists else ("candidato", "")
    origem = next((k for k in led if f"_{i}_" in k or k.endswith(f"_{i}_a") or f"_{i}_" in k + "_"), "")
    rows.append((i, s["cat"], s["alvo_px"], st, onde, origem or ("ledger lot2 (M14)" if s["cat"] == "flora" and i in ("girassol","tulipa","margarida","papoula","lavanda","aster","abobora","cogumelos","campanula","folhas") else "")))
out = ["# Inventário de ativos e origens | M15", "Origem de TODA arte definitiva: PixelLab (ids do ledger `godot/design/pixellab_ledger.json`). Derivados por código (redução, recorte, escurecimento, sazonalidade) partem de arte PixelLab. Arte rejeitada ou não integrada não conta como concluída.", "",
       "| Ativo | Categoria | Alvo px | Estado | Onde / observação | Origem (ledger) |", "|---|---|---:|---|---|---|"]
for r in sorted(rows, key=lambda x: (x[3], x[1], x[0])):
    out.append("| %s | %s | %s | %s | %s | %s |" % r)
n = {}
for r in rows: n[r[3]] = n.get(r[3], 0) + 1
out += ["", "Resumo: " + ", ".join(f"{k} {v}" for k, v in sorted(n.items()))]
(ROOT / "Ilha_Viva_Obsidian/docs/INVENTARIO_ATIVOS_M15.md").write_text("\n".join(out) + "\n")
print(n)
