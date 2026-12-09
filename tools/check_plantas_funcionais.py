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

def validar_contrato(id,s,c,r):
    erros=[]
    if not isinstance(c,dict):
        return ["planta nova/alterada sem contrato técnico: "+id]
    for campo in ("funcao","implantacao","relacao_fachada","expansao","evidencia_projeto"):
        if not isinstance(c.get(campo),str) or not c[campo].strip():
            erros.append("contrato sem "+campo)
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

def testar(mapa,dados):
    _,erros=auditar(mapa,dados)
    assert not erros,erros
    a=copy.deepcopy(mapa);a["interior"]["spawn"]=[-1,-1]
    sem_ficha=copy.deepcopy(dados);sem_ficha["contratos"].pop("casa",None)
    assert any("sem contrato" in e for e in auditar(a,sem_ficha)[1])
    # Controle positivo sintético apenas para teste do contrato.
    s={"w":5,"h":5,"rows":["#####","#fff#","#fff#","#fff#","##f##"],"objetos":[],"spawn":[2,3],"saida":[[2,4]]}
    c={"funcao":"casa teste","implantacao":"fixture","relacao_fachada":"fixture","expansao":"fixture","evidencia_projeto":"fixture","zonas":[{"id":"entrada","uso":"circulacao","acessos":[[2,3]]},{"id":"repouso","uso":"habitar","acessos":[[1,1]]}]}
    assert not validar_contrato("fixture",s,c,relatorio(s))
    q=copy.deepcopy(c);q["zonas"][1]["acessos"]=[[2,3]]
    assert any("repetido" in e for e in validar_contrato("fixture",s,q,relatorio(s)))
    q=copy.deepcopy(s);q["atendente"]={"cell":[0,0]}
    assert any("atendente" in e for e in validar_contrato("fixture",q,c,relatorio(q)))
    q=copy.deepcopy(s);q["objetos"]=[{"id":"parede","tipo":"parede","x":0,"y":0,"bloqueia":[[1,2],[2,2],[3,2]]}]
    assert any("desconectado" in e for e in validar_contrato("fixture",q,c,relatorio(q)))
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
