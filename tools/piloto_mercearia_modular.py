"""MM17-INT | PILOTO modular da mercearia (planta autoral 23x22 de producao, tools/plantas_producao.py).
Gera godot/data/pilotos/mercearia_modular.json: sala MODULAR (grade de comodos + kit PixelLab `loja` + moveis independentes) usada SO como fixture/candidata.
NAO entra em farm_layout.json: a arte dos kits e candidata e foi comparada como INFERIOR a linguagem anterior (Obsidian/evidencias/mm17/interiores_modulares/COMPARATIVO.md);
a engenharia (plantas, paredes, divisorias, portas, colisao) fica preservada e testada ate haver arte aprovada pelo Yan.
  python3 tools/piloto_mercearia_modular.py"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import salas_producao as _sp

ROOT = Path(__file__).resolve().parents[1]
_bl = _sp.bloqueia


def sala():
    mov = lambda n: "sprites/mov_loja_" + n
    return _sp.montar("mercearia", "Mercearia",
        {"a": "sprites/kit_loja_pisoA", "b": "sprites/kit_loja_pisoB", "c": "sprites/kit_loja_pisoA"},
        {"a": "sprites/kit_loja_rosto", "b": "sprites/kit_loja_rosto", "c": "sprites/kit_loja_rosto"},
        {"a": "sprites/kit_loja_porta", "b": "sprites/kit_loja_porta", "c": "sprites/kit_loja_porta"}, "sprites/kit_loja_soleira", {},
        moveis=[{"id": "balcao", "rect": [3, 9, 10, 9], "sprite": mov("balcao"), "tipo": "balcao"},
                {"id": "estante_a", "rect": [2, 2, 5, 2], "sprite": mov("estantes"), "tipo": "estante", "dx": 1},
                {"id": "estante_b", "rect": [6, 2, 9, 2], "sprite": mov("estantes"), "tipo": "estante", "dx": 1},
                {"id": "caixas_a", "rect": [2, 4, 2, 4], "sprite": mov("caixas"), "tipo": "caixa_loja"},
                {"id": "caixas_b", "rect": [3, 4, 3, 4], "sprite": mov("caixas"), "tipo": "caixa_loja"},
                {"id": "sacos", "rect": [10, 4, 10, 4], "sprite": mov("sacos"), "tipo": "saco"},
                {"id": "gondola_a", "rect": [3, 12, 4, 13], "sprite": mov("gondola"), "tipo": "prateleira"},
                {"id": "gondola_b", "rect": [7, 12, 8, 13], "sprite": mov("gondola"), "tipo": "prateleira"},
                {"id": "gondola_c", "rect": [3, 16, 4, 17], "sprite": mov("gondola"), "tipo": "prateleira"},
                {"id": "gondola_d", "rect": [7, 16, 8, 17], "sprite": mov("gondola"), "tipo": "prateleira"},
                {"id": "vitrine", "rect": [11, 10, 13, 11], "sprite": mov("vitrine"), "tipo": "vitrine"},
                {"id": "estante_e", "rect": [15, 11, 18, 11], "sprite": mov("estantes"), "tipo": "estante", "dx": 1},
                {"id": "escritorio", "rect": [18, 13, 20, 14], "sprite": mov("escritorio"), "tipo": "escritorio"},
                {"id": "caixas_c", "rect": [21, 11, 21, 11], "sprite": mov("caixas"), "tipo": "caixa_loja"},
                {"id": "tapete_a", "rect": [6, 18, 7, 19], "sprite": mov("tapete"), "chao": True},
                {"id": "tapete_b", "rect": [5, 10, 6, 11], "sprite": mov("tapete"), "chao": True}],
        balcao=[[3, 9]] + _bl([7, 9, 10, 9]), conversar=_bl([4, 9, 6, 9]), atendente={"id": "lucia", "cell": [5, 7]},
        leituras=[{"cells": _bl([3, 12, 4, 13]) + _bl([7, 12, 8, 13]) + _bl([3, 16, 4, 17]) + _bl([7, 16, 8, 17]), "texto": "Gondolas da estacao: sementes, conservas e racao arrumadas por tipo."},
                  {"cells": _bl([11, 10, 13, 11]), "texto": "Vitrine: o que a Lucia guarda para clientes que pedem com calma."},
                  {"cells": _bl([2, 2, 9, 2]) + _bl([2, 4, 3, 4]) + _bl([10, 4, 10, 4]), "texto": "Estoque: o que a Lucia nao expoe fica aqui, etiquetado."},
                  {"cells": _bl([15, 11, 18, 11]) + _bl([18, 13, 20, 14]), "texto": "Escritorio da loja: livro-caixa e lista de encomendas."}],
        fora=[50, 18], abre=480, fecha=1200)


if __name__ == "__main__":
    s, prod = sala()
    usos = {"loja": "venda e atendimento publico", "estoque": "estoque e recebimento", "escritorio": "livro-caixa e encomendas"}
    doc = {"schema": 1, "estado": "piloto_candidato_nao_aprovado", "sala": s,
           "estrutura": _sp.contrato_estrutura(prod, {c["id"]: usos.get(c["id"], c["id"]) for c in prod["comodos"]})}
    out = ROOT / "godot/data/pilotos/mercearia_modular.json"
    out.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    print("piloto", out.relative_to(ROOT), s["w"], s["h"], len(s["moveis"]), "moveis")
