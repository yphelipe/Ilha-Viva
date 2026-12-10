"""MM17-INT | PILOTO da CASA INICIAL (planta autoral `casa_inicial`, 2 comodos: sala/cozinha + quarto, 1 porta interna) montada com o KIT e os MOVEIS
extraidos de `interior_casa_d` (padrao visual definitivo do Yan; tools/extrair_casa_d.py, custo 0). Gera godot/data/pilotos/casa_casad_modular.json (fixture/candidata).
Nao entra em farm_layout.json: o aceite e do Yan. python3 tools/piloto_casa_casad.py"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import salas_producao as _sp

ROOT = Path(__file__).resolve().parents[1]


def sala():
    m = lambda n: "sprites/mov_casad_" + n
    kit = lambda n: "sprites/kit_casad_" + n
    return _sp.montar("casa_inicial", "Casa inicial (piloto casa_d)",
        {"a": kit("pisoA"), "b": kit("pisoB")}, {"a": kit("rosto"), "b": kit("rosto")}, {"a": kit("porta"), "b": kit("porta")}, kit("soleira"), {},
        moveis=[{"id": "fogao", "rect": [1, 2, 2, 2], "sprite": m("lareira"), "tipo": "fogao"},
                {"id": "prateleira", "rect": [4, 1, 6, 1], "sprite": m("prateleira_potes"), "chao": True, "dy": 2},
                {"id": "barril", "rect": [3, 2, 3, 2], "sprite": m("barril_agua"), "tipo": "barril"},
                {"id": "bancada", "rect": [7, 3, 8, 4], "sprite": m("bancada_pedra"), "tipo": "caixa"},
                {"id": "mesa", "rect": [2, 6, 3, 7], "sprite": m("mesa_lampada"), "tipo": "mesa"},
                {"id": "banqueta_a", "rect": [4, 6, 4, 6], "sprite": m("banqueta_a"), "tipo": "banco"},
                {"id": "banqueta_b", "rect": [4, 7, 4, 7], "sprite": m("banqueta_b"), "tipo": "banco"},
                {"id": "cama", "rect": [10, 5, 14, 7], "sprite": m("cama"), "tipo": "cama"},
                {"id": "quadro", "rect": [10, 3, 11, 3], "sprite": m("quadro"), "chao": True, "dy": 4},
                {"id": "janela", "rect": [12, 3, 13, 3], "sprite": m("janela"), "chao": True, "dx": 9, "dy": 16}],
        laterais={"a": kit("lateral"), "b": kit("lateral")}, fora=[50, 18])


if __name__ == "__main__":
    s, prod = sala()
    usos = {"sala_cozinha": "cozinha, refeicao e estar", "quarto": "descanso privado"}
    doc = {"schema": 1, "estado": "piloto_candidato_nao_aprovado", "sala": s,
           "estrutura": _sp.contrato_estrutura(prod, {c["id"]: usos.get(c["id"], c["id"]) for c in prod["comodos"]})}
    out = ROOT / "godot/data/pilotos/casa_casad_modular.json"
    out.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    print("piloto", out.relative_to(ROOT), s["w"], s["h"], len(s["moveis"]), "moveis")
