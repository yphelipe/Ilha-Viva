"""MM17-E: prova estática de acessos em estados reais de obras.
Não mede oclusão, escala da imagem ou colisão contínua do pé.
Sem rede, sem PixelLab. Usa condições de layout e projetos existentes.
"""
import copy
import itertools
import json
from collections import deque
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
DIRS=((1,0),(-1,0),(0,1),(0,-1))
TIPOS={"casa","galinheiro","mercearia","casa_teo","oficina","ruina","cabana","estufa","celeiro"}
SERVICOS={"obra","obra_lote","beneficio","galinheiro","entrar_casa","silo","estufa"}

def ativo(o,obras,irrigacao,recursos):
    c=o.get("cond","")
    if not c: return True
    if c=="irrigacao": return irrigacao
    if c.startswith("margem:"):
        assert not o["bloqueia"] and not o["gatilhos"]
        return False
    if c.startswith("recurso:"): return recursos
    # Adendo 2 (M04): reserva de toras do Bento, existe ate a ampliacao do galinheiro ser entregue; so bloqueia 1 celula (62,17) de um
    # corredor com alternativa, entao a analise usa o estado mais restritivo (presente) junto dos recursos.
    if c=="ampliacao_pendente": return recursos
    neg=c.startswith("!")
    tipo,_,alvo=c.lstrip("!").partition(":")
    id,_,lote=alvo.partition("@")
    if tipo=="livre":
        v=not any(o["lote"]==id for o in obras.values())
    elif tipo=="andamento" and id=="*":
        v=any(o["lote"]==lote and o["estado"]=="andamento" for o in obras.values())
    elif tipo in ("obra","andamento"):
        p=obras.get(id)
        v=bool(p and p["estado"]==("pronta" if tipo=="obra" else "andamento") and (not lote or p["lote"]==lote))
    else: raise ValueError("condição de implantação não modelada: "+c)
    return not v if neg else v

def configuracoes(projetos):
    ids=list(projetos)
    opcoes=[]
    for id in ids:
        p=projetos[id]
        lotes=[""] if p["local"]=="fixo" else p["lotes"]
        opcoes.append([None]+[{"lote":l,"estado":e} for l in lotes for e in ("andamento","pronta")])
    for valores in itertools.product(*opcoes):
        usados=[v["lote"] for v in valores if v and v["lote"]]
        if len(usados)!=len(set(usados)): continue
        yield {id:v for id,v in zip(ids,valores) if v}

def auditar(mapa,obras,irrigacao=False,recursos=True):
    erros=[]
    ativos=[o for o in mapa["objects"] if ativo(o,obras,irrigacao,recursos)]
    w,h=mapa["w"],mapa["h"]
    ocupadas={}
    def t(c):
        x,y=c
        return mapa["rows"][y][x] if 0<=x<w and 0<=y<h else "#"
    for o in ativos:
        for dx,dy in o["bloqueia"]:
            c=(o["x"]+dx,o["y"]+dy)
            if t(c) in "#w":
                erros.append(f"solido fora de terra: {o['id']} {c}")
            if c in ocupadas:
                erros.append(f"dois solidos ativos: {ocupadas[c]} / {o['id']} {c}")
            ocupadas[c]=o["id"]
    origem=tuple(mapa["spawn"])
    def alcanca(via):
        if origem in ocupadas or t(origem) in "#w":
            return set()
        vistos={origem};fila=deque([origem])
        while fila:
            x,y=fila.popleft()
            for dx,dy in DIRS:
                c=(x+dx,y+dy);solo=t(c)
                if c not in vistos and c not in ocupadas and solo not in "#w" and (not via or solo=="p"):
                    vistos.add(c);fila.append(c)
        return vistos
    geral,via=alcanca(False),alcanca(True)
    portas=0
    for o in ativos:
        for g in o.get("gatilhos",[]):
            tipo=g["tipo"]
            entrada=tipo=="entrar_casa" or tipo.startswith("sala:")
            if not (entrada or tipo in SERVICOS or o["tipo"] in TIPOS and tipo!="ler"):
                continue
            portas+=1
            c=(o["x"]+g["dx"],o["y"]+g["dy"]);frente=(c[0],c[1]+1)
            if frente not in geral:
                erros.append(f"frente bloqueada: {o['id']} {frente}")
            if entrada and c not in geral:
                erros.append(f"soleira bloqueada: {o['id']} {c}")
            if frente not in via:
                erros.append(f"sem acesso por via: {o['id']} {frente}")
    for e in mapa.get("expansoes",[]):
        x0,y0,x1,y1=e["rect"]
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                if (x,y) in ocupadas or t((x,y))!="g":
                    erros.append(f"expansao invadida: {e['id']} {(x,y)}")
    return erros,portas

def main():
    mapa=json.loads((ROOT/"godot/data/farm_layout.json").read_text())
    projetos=json.loads((ROOT/"godot/data/projetos_propriedade.json").read_text())["projetos"]
    n=portas=0
    for obras in configuracoes(projetos):
        for irrigacao,recursos in itertools.product((False,True),repeat=2):
            erros,p=auditar(mapa,obras,irrigacao,recursos)
            if erros: raise SystemExit(f"{obras}, irrigacao={irrigacao}, recursos={recursos}: "+ "\n".join(erros))
            n+=1;portas+=p
    # Acessível a pé pela grama também era o caso na #29 com a via interrompida.
    for x,y in [(101,42),(46,64)]:
        m=copy.deepcopy(mapa)
        r=m["rows"][y]
        assert r[x]=="p"
        m["rows"][y]=r[:x]+"g"+r[x+1:]
        assert "sem acesso por via: tinturaria (101, 42)" in auditar(m,{})[0]
    # Mutações na configuração específica da correção. Se o lote for
    # redesenhado posteriormente, conservar a propriedade da regressão.
    if "reforma_cabana" in projetos and any(o["id"]=="canteiro_cabana_a" for o in mapa["objects"]):
        m=copy.deepcopy(mapa)
        ru=next(o for o in m["objects"] if o["id"]=="ruina")
        g=next(g for g in ru["gatilhos"] if g["tipo"]=="obra")
        a=next(o for o in m["objects"] if o["id"]=="canteiro_cabana_a")
        a["x"]=ru["x"]+g["dx"];a["y"]=ru["y"]+g["dy"]+1
        assert any("frente bloqueada" in e for e in auditar(m,{"reforma_cabana":{"lote":"","estado":"andamento"}})[0])
        m=copy.deepcopy(mapa)
        x,y=a["x"],a["y"]
        r=m["rows"][y];m["rows"][y]=r[:x]+"g"+r[x+1:]
        assert any("sem acesso por via" in e for e in auditar(m,{})[0])
    print(f"ACESSOS_EDIFICIOS_OK: {n} cenários, {portas} verificações de acesso; mutações rejeitadas")

if __name__=="__main__":
    main()
