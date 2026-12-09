"""Gate estatico de implantacao. Complementa Godot e revisao visual."""
import copy
import json
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SERVICOS = {"caixa", "composteira", "reservatorio"}
DIRS = [(1,0),(-1,0),(0,1),(0,-1)]

def _exclusivos(a, b):
    """Dois objetos condicionais que nunca existem juntos (ex.: ruina `!obra:X` e cabana `obra:X`, ou obra pronta x canteiro `andamento:X`)."""
    ca, cb = a.get("cond") or "", b.get("cond") or ""
    if not ca or not cb:
        return False
    def par(c):
        neg = c.startswith("!")
        tipo, _, alvo = c.lstrip("!").partition(":")
        return neg, tipo, alvo.split("@")[-1], alvo.split("@")[0]
    na, ta, aa, pa = par(ca)
    nb, tb, ab, pb = par(cb)
    if aa != ab:
        return False
    if ta == tb == "obra" and not na and not nb and pa != pb:
        return True          # dois projetos de lote diferentes no mesmo lote: o lote comporta uma obra so
    if ta == tb == "obra" and na != nb:
        return True
    return not na and not nb and ta != tb and {ta, tb} <= {"obra", "andamento", "livre"}

def auditar(d, ativos=True):
    erros, ocupadas = [], {}
    por_id = {o["id"]: o for o in d["objects"]}
    objetos = [o for o in d["objects"] if not o.get("cond") or ativos]
    def terreno(x,y):
        return d["rows"][y][x] if 0 <= x < d["w"] and 0 <= y < d["h"] else "#"
    def bloqueada(x,y):
        return terreno(x,y) in ("#", "w") or (x,y) in ocupadas
    for o in objetos:
        for dx,dy in o["bloqueia"]:
            c = o["x"]+dx,o["y"]+dy
            if terreno(*c) in ("#", "w"):
                erros.append(f"solido fora de solo: {o['id']} {c}")
            if c in ocupadas and not _exclusivos(por_id[ocupadas[c]], o):
                erros.append(f"sobreposicao: {ocupadas[c]} / {o['id']} {c}")
            ocupadas[c] = o["id"]
    # Uma plantacao futura nao pode perder area para decoracao de hoje.
    for e in d.get("expansoes", []):
        x0,y0,x1,y1 = e["rect"]
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                if terreno(x,y) != "g" or (x,y) in ocupadas:
                    erros.append(f"expansao reservada bloqueada: {e['id']} {(x,y)} {ocupadas.get((x,y), 'terreno')}")
    spawn = tuple(d["spawn"])
    if bloqueada(*spawn):
        erros.append("spawn bloqueado")
    fila, vistos = deque([spawn]), {spawn}
    while fila:
        x,y = fila.popleft()
        for dx,dy in DIRS:
            c=x+dx,y+dy
            if not bloqueada(*c) and c not in vistos:
                vistos.add(c)
                fila.append(c)
    for o in objetos:
        if o["tipo"] not in SERVICOS:
            continue
        for dx,dy in o["bloqueia"]:
            if terreno(o["x"]+dx,o["y"]+dy) != "g":
                erros.append(f"servico em caminho/cultivo: {o['id']}")
        for g in o["gatilhos"]:
            x,y=o["x"]+g["dx"],o["y"]+g["dy"]
            if bloqueada(x,y) or bloqueada(x,y+1) or (x,y+1) not in vistos:
                erros.append(f"acesso frontal bloqueado: {o['id']}")
    for y in range(d["h"]):
        for x in range(d["w"]):
            if terreno(x,y)=="f" and (x,y) not in vistos:
                erros.append(f"canteiro inalcancavel: {(x,y)}")
    return erros

def main():
    d=json.loads((ROOT/"godot/data/farm_layout.json").read_text())
    for ativo in [False, True]:
        erros=auditar(d,ativo)
        if erros:
            raise SystemExit("\n".join(erros))
    a=copy.deepcopy(d)
    next(o for o in a["objects"] if o["id"]=="caixa")["x"]=12
    assert any("servico em caminho" in e for e in auditar(a))
    b=copy.deepcopy(d)
    next(o for o in b["objects"] if o["id"]=="arbusto3").update(x=29,y=18)
    assert any("sobreposicao" in e for e in auditar(b))
    # Controle negativo independente de uma especie ou coordenada futura.
    c=copy.deepcopy(d)
    x,y,*_=c["expansoes"][0]["rect"]
    c["objects"].append({"id":"fixture_expansao","tipo":"arvore","x":x,"y":y,"bloqueia":[[0,0]],"gatilhos":[]})
    assert any("expansao reservada bloqueada" in e for e in auditar(c))
    print(f"IMPLANTACAO_OK: {len(d['objects'])} objetos, rede ativa/inativa, 3 mutacoes detectadas")

if __name__=="__main__":
    main()
