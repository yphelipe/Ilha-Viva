"""MM17: contrato espacial para salas novas ou alteradas.
Não modifica o mapa, não chama API. Legado é dívida explícita, não aceite.
Complementa testes de movimento, portais, implantação, oclusão e revisão humana.
"""
import copy
import json
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DIRS = ((1,0),(-1,0),(0,1),(0,-1))
CHAVES = ("w","h","rows","objetos","spawn","saida","fora","arte","atendente","residente","cama","cama_pe","fogao","balcao","conversar","encomendas","despensa","leituras")

def assinatura(s):
    return {k:s[k] for k in CHAVES if k in s}

def celula(v):
    return isinstance(v,list) and len(v)==2 and all(type(n) is int for n in v)

def relatorio(s):
    w,h=s["w"],s["h"]
    if len(s["rows"])!=h or any(len(r)!=w for r in s["rows"]):
        raise ValueError("dimensões da planta incompatíveis")
    piso={(x,y) for y,r in enumerate(s["rows"]) for x,t in enumerate(r) if t=="f"}
    pegadas={o["id"]:{(o["x"]+dx,o["y"]+dy) for dx,dy in o["bloqueia"]} for o in s["objetos"]}
    ocupadas=set().union(*pegadas.values()) if pegadas else set()
    livres=piso-ocupadas
    origem=tuple(s["spawn"])
    fila=deque([origem]) if origem in livres else deque()
    vistos={origem} if fila else set()
    while fila:
        x,y=fila.popleft()
        for dx,dy in DIRS:
            c=(x+dx,y+dy)
            if c in livres and c not in vistos:
                vistos.add(c);fila.append(c)
    erros=[]
    if origem not in livres: erros.append("spawn bloqueado")
    if livres-vistos: erros.append("piso livre desconectado")
    if not s["saida"] or any(tuple(c) not in vistos for c in s["saida"]):
        erros.append("saída inacessível")
    for id,peg in pegadas.items():
        if peg and not any((x+dx,y+dy) in vistos for x,y in peg for dx,dy in DIRS):
            erros.append("objeto sem acesso frontal/lateral: "+id)
    if s.get("atendente") and tuple(s["atendente"]["cell"]) not in vistos:
        erros.append("posto fixo de atendente bloqueado ou sem caminho")
    residente=s.get("residente",{})
    for c in residente.get("lugares",[]):
        if tuple(c) not in vistos: erros.append("posto residente inacessível: "+str(c))
    for posto in residente.get("rotina",[]):
        if posto.get("cell") is not None and tuple(posto["cell"]) not in vistos:
            erros.append("rotina residente inacessível: "+str(posto["cell"]))
    return {"piso":len(piso),"livres":len(livres),"alcancaveis":len(vistos),"vistos":vistos,"erros":erros}

def componentes(celulas):
    livres=set(celulas)
    resultado=[]
    while livres:
        origem=min(livres)
        fila=deque([origem]);grupo={origem};livres.remove(origem)
        while fila:
            x,y=fila.popleft()
            for dx,dy in DIRS:
                n=(x+dx,y+dy)
                if n in livres:
                    livres.remove(n);grupo.add(n);fila.append(n)
        resultado.append(grupo)
    return resultado

def validar_estrutura(id,s,e):
    # Usa só a máscara do piso: móvel nunca conta como parede.
    if not isinstance(e,dict):
        return ["estrutura de cômodos e portas físicas ausente"]
    comodos=e.get("comodos")
    portas=e.get("portas_internas")
    if not isinstance(comodos,list) or not comodos or not isinstance(portas,list):
        return ["estrutura inválida"]
    erros=[]
    piso={(x,y) for y,r in enumerate(s["rows"]) for x,t in enumerate(r) if t=="f"}
    ocupadas={(o["x"]+dx,o["y"]+dy) for o in s["objetos"] for dx,dy in o["bloqueia"]}
    separadores=set();links=[]
    for p in portas:
        if not isinstance(p,dict) or not isinstance(p.get("liga"),list) or len(p["liga"])!=2 or not all(isinstance(v,str) for v in p["liga"]) or p["liga"][0]==p["liga"][1]:
            return ["porta sem dois cômodos distintos"]
        cells=p.get("cells")
        if not isinstance(cells,list) or not cells or not all(celula(c) for c in cells):
            return ["células de porta inválidas"]
        pontos={tuple(c) for c in cells}
        if len(pontos)!=len(cells) or pontos & separadores or not pontos <= piso-ocupadas or len(componentes(pontos))!=1:
            return ["porta duplicada, bloqueada, fora do piso ou descontínua"]
        if pontos & {tuple(c) for c in s.get("saida",[])}:
            return ["porta interna confundida com saída exterior"]
        separadores.update(pontos);links.append((pontos,p["liga"]))
    comps=componentes(piso-separadores)
    if len(comps)!=len(comodos):
        erros.append("cômodos declarados não correspondem às divisões físicas de parede")
    donos={};nomes=set()
    for c in comodos:
        if not isinstance(c,dict) or not isinstance(c.get("id"),str) or not c["id"].strip() or c["id"] in nomes or not isinstance(c.get("uso"),str) or not c["uso"].strip() or not celula(c.get("seed")):
            return erros+["cômodo sem identidade, função ou célula semente"]
        nomes.add(c["id"])
        idx=next((i for i,g in enumerate(comps) if tuple(c["seed"]) in g),None)
        if idx is None or idx in donos:
            erros.append("dois cômodos na mesma sala aberta ou semente fora do piso")
        else:
            donos[idx]=c["id"]
    for pontos,liga in links:
        adj=set()
        for x,y in pontos:
            for dx,dy in DIRS:
                n=(x+dx,y+dy)
                for i,g in enumerate(comps):
                    if n in g: adj.add(donos.get(i))
        if adj!=set(liga):
            erros.append("abertura não conecta exatamente os cômodos declarados")
    if len(comodos)==1:
        # Casas compactas e instalações abertas podem ter planta integrada
        # por função. Não transformar comércio/oficina em salão genérico.
        if id in ("mercearia","oficina","teo","beneficiamento"):
            erros.append("edifício exige compartimentação física")
        if not isinstance(e.get("justificativa_integrada"),str) or len(e["justificativa_integrada"].strip())<20:
            erros.append("espaço integrado sem justificativa funcional")
    return erros

def validar_contrato(id,s,c,r):
    erros=[]
    if not isinstance(c,dict):
        return ["planta nova/alterada sem contrato técnico: "+id]
    for campo in ("funcao","implantacao","relacao_fachada","expansao","evidencia_projeto"):
        if not isinstance(c.get(campo),str) or not c[campo].strip():
            erros.append("contrato sem "+campo)
    erros.extend(validar_estrutura(id,s,c.get("estrutura")))
    zonas=c.get("zonas",[])
    if not isinstance(zonas,list) or len(zonas)<2:
        return erros+["definir pelo menos duas zonas funcionais (não necessariamente cômodos separados)"]
    nomes=set()
    pontos=set()
    for z in zonas:
        if not isinstance(z,dict) or not isinstance(z.get("id"),str) or not z["id"].strip() or z["id"] in nomes or not isinstance(z.get("uso"),str) or not z["uso"].strip():
            erros.append("zona sem identidade/uso ou duplicada");continue
        nomes.add(z["id"])
        a=z.get("acessos",[])
        if not isinstance(a,list) or not a or not all(celula(p) for p in a):
            erros.append("zona sem pontos válidos: "+z["id"]);continue
        for p in a:
            t=tuple(p)
            if t not in r["vistos"]: erros.append("zona sem circulação: "+z["id"]+" "+str(p))
            if t in pontos: erros.append("ponto repetido entre zonas: "+str(p))
            pontos.add(t)
    # Decoração pode ser inacessível, mas uma exceção não libera objetos
    # interativos, móveis de uso ou postos de trabalho.
    decor=c.get("decoracao_sem_acesso",{})
    if not isinstance(decor,dict) or any(not isinstance(v,str) or not v.strip() for v in decor.values()):
        erros.append("exceção decorativa sem justificativa");decor={}
    for e in r["erros"]:
        prefixo="objeto sem acesso frontal/lateral: "
        obj=e[len(prefixo):] if e.startswith(prefixo) else ""
        funcional={o["id"] for o in s["objetos"] if o.get("tipo") in ("cama","fogao","balcao","mesa","bancada","escritorio","caixa","caixa_pedra","torno")}
        if obj and obj in decor and obj not in funcional: continue
        erros.append(e)
    return erros

def auditar(mapa,dados):
    salas={"casa":mapa["interior"],**mapa.get("salas",{})}
    legado=dados["legado"]
    contratos=dados["contratos"]
    erros=[]
    linhas=[]
    for id,s in salas.items():
        r=relatorio(s)
        antiga=legado.get(id)==assinatura(s)
        texto=f"{id}: {r['livres']}/{r['piso']} piso livre, {r['alcancaveis']} alcançáveis"
        if antiga and id not in contratos:
            linhas.append(texto+" | LEGADO PENDENTE | "+("; ".join(r["erros"]) or "sem erro estático; revisão espacial necessária"))
        else:
            falhas=validar_contrato(id,s,contratos.get(id),r)
            erros.extend(id+": "+e for e in falhas)
            linhas.append(texto+" | "+("REPROVADO" if falhas else "CONTRATO TÉCNICO, sem aceite artístico"))
    return linhas,erros

def testar_gabaritos():
    dados=json.loads((ROOT/"Obsidian/plantas/MM17_PLANTAS_AUTORAIS_V1.json").read_text())
    ids=set()
    assinaturas=set()
    total=0
    for p in dados["plantas"]:
        assert p["id"] not in ids
        ids.add(p["id"])
        piso={(x,y) for y,r in enumerate(p["rows"]) for x,t in enumerate(r) if t not in "# "}
        # Os gabaritos mantêm letras/X/+ na prancha, mas a máscara
        # de piso usada no teste é a mesma do layout real.
        s={"w":p["w"],"h":p["h"],"rows":["".join("f" if t not in "# " else "#" for t in r) for r in p["rows"]],"spawn":p["spawn"],"saida":p["saida"],"objetos":[]}
        for m in p["moveis"]:
            x0,y0,x1,y1=m["rect"]
            s["objetos"].append({"id":m["id"],"tipo":"movel","x":0,"y":0,"bloqueia":[[x,y] for y in range(y0,y1+1) for x in range(x0,x1+1)]})
        e={"comodos":[{"id":c["id"],"uso":c["id"],"seed":c["rect"][:2]} for c in p["comodos"]],"portas_internas":p["portas"]}
        r=relatorio(s)
        assert not r["erros"],(p["id"],r["erros"])
        assert not validar_estrutura(p["edificio"],s,e),(p["id"],validar_estrutura(p["edificio"],s,e))
        for m in p["moveis"]:
            for pos in m["acessos"]:
                assert tuple(pos) in r["vistos"],(p["id"],m["id"],pos)
        for a in p["postos"]:
            assert tuple(a["cell"]) in r["vistos"],(p["id"],a["id"])
        assert r["alcancaveis"]==p["medicao"]["alcancaveis"]==p["medicao"]["celulas_livres"]
        # Restrição de visitante nos gabaritos é proposta: fechar portas
        # de serviço/moradia não pode deixar acesso alternativo.
        bloqueios={tuple(pos) for d in p["portas"] if d["acesso"]!="livre" for pos in d["cells"]}
        grupos=componentes(r["vistos"]-bloqueios)
        publico=next(g for g in grupos if tuple(p["spawn"]) in g)
        assert len(publico)==p["medicao"]["publicas"]
        for c in p["comodos"]:
            x0,y0,x1,y1=c["rect"]
            livre={t for t in r["vistos"] if x0<=t[0]<=x1 and y0<=t[1]<=y1}
            assert (livre<=publico if c["acesso"]=="livre" else not livre&publico),(p["id"],c["id"])
        sig=tuple(s["rows"])
        assert sig not in assinaturas,"gabarito duplicado"
        assinaturas.add(sig);total+=r["alcancaveis"]
    assert len(ids)==9
    print(f"GABARITOS_COMPARTIMENTADOS_OK: {len(ids)} plantas, {total} células alcançáveis")

def testar(mapa,dados):
    _,erros=auditar(mapa,dados)
    assert not erros,erros
    a=copy.deepcopy(mapa);a["interior"]["spawn"]=[-1,-1]
    sem_ficha=copy.deepcopy(dados);sem_ficha["contratos"].pop("casa",None)
    assert any("sem contrato" in e for e in auditar(a,sem_ficha)[1])
    # Controle positivo sintético apenas para teste do contrato.
    s={"w":7,"h":7,"rows":["#######","#fffff#","#fffff#","###f###","#fffff#","#fffff#","###f###"],"objetos":[],"spawn":[3,5],"saida":[[3,6]]}
    c={"funcao":"casa teste","implantacao":"fixture","relacao_fachada":"fixture","expansao":"fixture","evidencia_projeto":"fixture","zonas":[{"id":"entrada","uso":"circulacao","acessos":[[3,5]]},{"id":"repouso","uso":"habitar","acessos":[[1,1]]}],"estrutura":{"comodos":[{"id":"entrada","uso":"circulacao","seed":[3,5]},{"id":"repouso","uso":"habitar","seed":[1,1]}],"portas_internas":[{"liga":["entrada","repouso"],"cells":[[3,3]]}]}}
    assert not validar_contrato("fixture",s,c,relatorio(s))
    q=copy.deepcopy(c);q["zonas"][1]["acessos"]=[[3,5]]
    assert any("repetido" in e for e in validar_contrato("fixture",s,q,relatorio(s)))
    q=copy.deepcopy(s);q["atendente"]={"cell":[0,0]}
    assert any("atendente" in e for e in validar_contrato("fixture",q,c,relatorio(q)))
    q=copy.deepcopy(s);q["objetos"]=[{"id":"parede","tipo":"parede","x":0,"y":0,"bloqueia":[[3,3]]}]
    assert any("desconectado" in e for e in validar_contrato("fixture",q,c,relatorio(q)))
    # Parede removida: o contrato continua a declarar dois cômodos,
    # mas a geometria agora é um salão único. Deve reprovar.
    q=copy.deepcopy(s);q["rows"][3]="#fffff#"
    assert any("divisões físicas" in e for e in validar_contrato("fixture",q,c,relatorio(q)))
    q=copy.deepcopy(c);q["estrutura"]["portas_internas"][0]["cells"]=[[2,3]]
    assert any("porta" in e for e in validar_contrato("fixture",s,q,relatorio(s)))
    testar_gabaritos()
    print("PLANTAS_FUNCIONAIS_MUTACOES_OK")

def main():
    mapa=json.loads((ROOT/"godot/data/farm_layout.json").read_text())
    dados=json.loads((ROOT/"godot/data/contratos_arquitetura.json").read_text())
    linhas,erros=auditar(mapa,dados)
    print("\n".join(linhas))
    if erros: raise SystemExit("\n".join(erros))
    testar(mapa,dados)
    print("PLANTAS_FUNCIONAIS_OK (legado explicitamente pendente; sem aceite visual)")

if __name__=="__main__":
    main()
