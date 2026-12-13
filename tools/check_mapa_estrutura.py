"""Auditoria de geometria MM13-M. Usa apenas dados, sem API/artes novas.
As rotas de terra sao uma camada de legibilidade; Godot valida colisao real.
"""
import json
from collections import deque
from pathlib import Path
D = json.loads((Path(__file__).resolve().parents[1] / "godot/data/farm_layout.json").read_text())
DIRS = [(1,0),(-1,0),(0,1),(0,-1)]
O = {o["id"]:o for o in D["objects"]}
assert len(O) == len(D["objects"])
assert D["w"] == 128 and len(D["rows"][:56]) == 56   # MM24, inclusive Vale do Sul
assert D["h"] == len(D["rows"]) == 72 and len(D["rows"][56:]) == 16
assert all(len(r)==D["w"] for r in D["rows"])
def terreno(c):
    x,y=c
    return D["rows"][y][x] if 0<=x<D["w"] and 0<=y<D["h"] else "#"
def pegada(o):
    return {(o["x"]+dx,o["y"]+dy) for dx,dy in o["bloqueia"]}
def alcanca(origem, somente_via, ativo):
    solidos=set().union(*(pegada(o) for o in O.values() if ativo or not o.get("cond")))
    fila, vistos=deque([origem]),{origem}
    while fila:
        x,y=fila.popleft()
        for dx,dy in DIRS:
            c=(x+dx,y+dy)
            t=terreno(c)
            if c in vistos or c in solidos or t in ("#","w") or (somente_via and t!="p"):
                continue
            vistos.add(c)
            fila.append(c)
    return vistos
assert D["w"]-1-max(x for x,y in pegada(O["oficina"]))>=8
for i in ("vlenha1","vcaixote2","vbarril3","vlenha2"):
    assert O[i]["x"]>=72
assert O["vcaixote2"]["tipo"]=="lenha"
assert "placa_mercearia" not in O
bancada = pegada(O["triagem_pomar"])
assert bancada == {(25,4),(26,4)} and all(terreno(c) == "g" for c in bancada)
assert not O["triagem_pomar"]["gatilhos"]
assert not any(bancada & pegada(o) for k,o in O.items() if k != "triagem_pomar")
casa_redes = O["casa_redes"]
assert (casa_redes["x"],casa_redes["y"]) == (88,62)
assert pegada(casa_redes) == {(x,y) for x in range(85,91) for y in range(60,63)}
contorno = {(x,y) for x in range(84,92) for y in range(59,64)} - pegada(casa_redes)
for ativo in (False,True):
    fazenda=alcanca((3,18),True,ativo)
    assert {(4,10),(7,9)}<=fazenda, "via da porteira oeste nao conecta a casa"
    praca=alcanca((57,21),True,ativo)
    assert {(49,17),(69,18),(75,16),(56,17)}<=praca, "via publica/patio desconectado"
    geral=alcanca(tuple(D["spawn"]),False,ativo)
    assert not bancada & geral
    assert {(24,4),(25,5),(26,5),(27,4),(25,3),(26,3)} <= geral
    assert contorno | {(82,63),(83,63),(83,62)} <= geral, "contorno da Casa das Redes"
    assert {(59,62),(66,65),(74,61)} <= geral, "feira das marés"
    assert {(24,53),(37,51),(27,65),(33,65),(37,58)} <= geral, "acessos ao viveiro"
    assert {(49,17),(60,11),(69,18),(57,21),(58,21),(65,9),(75,16),(75,20)}<=geral
# Uma nova zona nao pode reduzir os 60 canteiros originais.
assert {(x,y) for y,r in enumerate(D["rows"]) for x,t in enumerate(r) if t=="f"} == {(x,y) for y in range(12,18) for x in range(6,16)}
print("MAPA_ESTRUTURA_OK")
