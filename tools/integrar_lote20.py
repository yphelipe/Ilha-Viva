"""Integra no jogo as pecas do lote 20 aceitas em revisao visual (candidatos PixelLab em art_candidatos/lote20).
Processamento permitido (nao desenha nada): recorta o canvas ao tamanho original e aplica como MASCARA DE SILHUETA o alfa da peca antiga
(geometria da pegada/colisao preservada); os pixels de cor sao 100% os devolvidos pela PixelLab. Registra origem, custo e hash no MANIFEST.
  python tools/integrar_lote20.py <id> [<id>...]
"""
import hashlib, json, sys
from pathlib import Path
from PIL import Image
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
SPR = "godot/art/sprites/"
# id -> (arquivo antigo de origem da silhueta, arquivo final, chave do manifesto, se mantem o mesmo arquivo)
MAPA = {
    "fac_mercearia": ("mercearia_f5", "mercearia_f5", "Fachada da Mercearia (Lucia): redesenho no traco da casa_d"),
    "fac_casa_teo2": ("oficio_rua_varanda", "fachada_casa_teo_p20", "Fachada da Casa do Teo: redesenho no traco da casa_d (azul do telhado preservado)"),
    "fac_oficina": ("oficio_rua_encaixes", "fachada_oficina_p20", "Fachada da Oficina do Bento: redesenho no traco da casa_d"),
    "int_mercearia": ("interior_mercearia_f1", "interior_mercearia_f1", "Interior da Mercearia: redesenho no traco do interior da casa_d (mesma planta)"),
    "int_teo": ("interior_teo_f1", "interior_teo_f1", "Interior da Casa do Teo: redesenho no traco do interior da casa_d (mesma planta)"),
    "int_oficina": ("interior_oficina_f1", "interior_oficina_f1", "Interior da Oficina do Bento: redesenho no traco do interior da casa_d (mesma planta)"),
}


# pecas pequenas (moveis/objetos/vegetacao): mesmo arquivo, sem mascara de silhueta (copas e contornos organicos), recorte ao tamanho original
_P = [("mov_cama", "teo_int_cama", "Cama do Teo (mobiliario do interior)"), ("mov_mesa", "teo_int_mesa", "Mesa do Teo"), ("mov_fogao", "teo_int_fogao", "Fogao do Teo"),
      ("mov_cocho", "mov_rural_cocho", "Cocho rural / canteiro do viveiro"), ("obj_poco", "poco_f1", "Poco da praca"), ("obj_lenha", "lenha_f1", "Pilha de lenha"),
      ("obj_banco", "banco_f1", "Banco de madeira"), ("obj_composteira", "composteira_vazia", "Composteira vazia"), ("veg_arvore", "arvore_a", "Arvore folhosa (campo/pomar)"),
      ("veg_pinheiro", "pinheiro_a", "Conifera (serra)"), ("veg_arbusto", "arbusto_c", "Arbusto (quintais e cercas)"), ("veg_junco", "junco_b", "Junco (lagoa)"),
      ("veg_coqueiro", "coqueiro_f1", "Coqueiro (costa)"), ("veg_baoba", "baoba_f1", "Baoba (savana)")]
_F2 = {"fac_mercearia4": ("mercearia_f5", "mercearia_f5", "Fachada da Mercearia (Lucia): telhado de quatro aguas baixo, chaminé de tijolo, vitrine e toldo"),
       "fac_casa_teo3": ("oficio_rua_varanda", "fachada_casa_teo_p20", "Fachada da Casa do Teo: palafita com telhado saltbox assimetrico e escada de acesso"),
       "fac_oficina2": ("oficio_rua_encaixes", "fachada_oficina_p20", "Fachada da Oficina do Bento: telhado de uma agua, chaminé de tijolo, porta de correr e baia de lenha")}
MAPA.update(_F2)
_V2 = {"veg_junco2": ("junco_b", "junco_b", "Junco (lagoa), versao 2 com o verde preservado"), "veg_coqueiro2": ("coqueiro_f1", "coqueiro_f1", "Coqueiro (costa), versao 2 com o verde preservado"),
       "veg_arbusto2": ("arbusto_c", "arbusto_c", "Arbusto (quintais e cercas), versao 2 com o verde preservado")}
MAPA.update(_V2)
SEM_MASCARA = {a for a, _, _ in _P} | set(_F2) | set(_V2)
for _a, _b, _u in _P:
    MAPA[_a] = (_b, _b, _u + ": redesenho no traco e acabamento da casa_d")


def integrar(pid, extra=None):
    antigo, final, uso = (extra or MAPA)[pid]
    cand = ROOT / "art_candidatos/lote20" / f"{pid}_corte.png"
    novo = np.array(Image.open(cand).convert("RGBA"))
    old = np.array(Image.open(ROOT / SPR / f"{antigo}.png").convert("RGBA"))
    if novo.shape != old.shape:
        raise SystemExit(f"{pid}: tamanho {novo.shape} != {old.shape}")
    ant = ROOT / "art_candidatos/lote20/antes"; ant.mkdir(parents=True, exist_ok=True)
    if not (ant / f"{antigo}.png").exists():
        (ant / f"{antigo}.png").write_bytes((ROOT / SPR / f"{antigo}.png").read_bytes())
    if pid not in SEM_MASCARA:
        mascara = old[..., 3] > 25
        novo[~mascara, 3] = 0
    else:
        novo[novo[..., 3] < 25, 3] = 0
    saida = ROOT / SPR / f"{final}.png"
    Image.fromarray(novo, "RGBA").save(saida)
    resposta = json.loads((ROOT / "godot/art/_respostas" / f"H3_p20_{pid}.json").read_text())
    custo = float(resposta["usage"]["generations"])
    man_p = ROOT / "godot/art/MANIFEST.json"
    man = json.loads(man_p.read_text(encoding="utf-8"))
    chave = "sprites/" + final
    anterior = man["assets"].get("sprites/" + antigo, {})
    entrada = {"file": SPR + final + ".png", "w": int(novo.shape[1]), "h": int(novo.shape[0]),
               "sha256": hashlib.sha256(saida.read_bytes()).hexdigest(), "pixellab_job": resposta["id"], "ledger_id": f"H3_p20_{pid}", "cost": custo,
               "source": "PixelLab /edit-image-pro-flash method=reference (lote 20, casa_d como referencia de traco)",
               "status": "candidato",
               "note": f"Edicao pro-flash da peca anterior ({antigo}, ledger {anterior.get('ledger_id')}) com reference_image = casa_d (fachada) ou interior_casa_d (interior); recorte ao tamanho original e mascara de silhueta pelo alfa da peca anterior quando aplicavel (processamento, sem pixels desenhados).",
               "uso": uso + ". Aceite artistico pendente de Yan."}
    if anterior.get("cadeia_anterior") or anterior.get("origens"):
        entrada["cadeia_anterior"] = anterior.get("cadeia_anterior") or {"ledger_id": anterior.get("ledger_id"), "sha256_composicao": anterior.get("sha256"), "origens": anterior.get("origens"), "reproducao": anterior.get("reproducao")}
    man["assets"][chave] = entrada
    man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("integrado", pid, "->", final, "custo", custo)


def rejeitar(pid, motivo):
    """Registra no MANIFEST uma tentativa descartada (a resposta e o gasto ja estao no ledger)."""
    resposta = json.loads((ROOT / "godot/art/_respostas" / f"H3_p20_{pid}.json").read_text())
    cand = ROOT / "art_candidatos/lote20" / f"{pid}_corte.png"
    man_p = ROOT / "godot/art/MANIFEST.json"
    man = json.loads(man_p.read_text(encoding="utf-8"))
    im = Image.open(cand)
    man["assets"]["candidatos/lote20/" + pid] = {"file": cand.relative_to(ROOT).as_posix(), "w": im.width, "h": im.height, "sha256": hashlib.sha256(cand.read_bytes()).hexdigest(),
        "pixellab_job": resposta["id"], "ledger_id": f"H3_p20_{pid}", "cost": float(resposta["usage"]["generations"]), "source": "PixelLab /edit-image-pro-flash method=reference (lote 20)",
        "status": "rejeitado", "note": motivo}
    man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print("rejeitado", pid)


if __name__ == "__main__":
    if sys.argv[1] == "--rejeitar":
        rejeitar(sys.argv[2], sys.argv[3])
    else:
        for p in sys.argv[1:]:
            integrar(p)
