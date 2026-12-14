"""Nova terra ao oeste da Tinturaria. A água antiga fica dos dois lados da ponte."""
import json
from mundo_mm24 import MAPA, compilar

MARGENS=[(74,89),(72,89),(71,89),(70,91),(69,91),(69,98),
         (68,98),(68,91),(68,91),(68,90),(69,88),(70,88),(70,89),(71,89),
         (72,87),(74,84),(79,83)]
DESTINOS={"ponte_fibras":[95,42],"secagem":[85,42],"trancado":[73,48],"juncal":[80,50]}


def vias():
    for y,(x,fim) in enumerate(MARGENS,36):
        for i in range(x,fim+1):
            p=(y in (41,42) and i>=85 or i in (88,89) and 42<=y<=46 or
               y==47 and 73<=i<=88 or y==48 and 73<=i<=86 or i==80 and y in (49,50))
            yield i,y,"p" if p else "g"


def alterar(d,voltar=False):
    for x,y,t in list(vias())+[(99,41,"p"),(100,41,"p"),(99,42,"p"),(100,42,"p")]:
        r=d["rows"][y]
        a,b=("w" if x<99 and (x,y)!=(98,41) else "g"),t
        if voltar: a,b=b,a
        assert r[x]==a,(x,y,r[x],a)
        d["rows"][y]=r[:x]+b+r[x+1:]


def montar(d):
    alterar(d)
    grupos={"pandano":[(75,38),(72,39),(70,44),(87,50)],
            "pervinca":[(76,39),(81,44),(86,46),(71,48)],
            "salina":[(90,39),(78,49),(82,51),(89,48),(72,40),(74,50)],
            "samambaia":[(73,39),(81,38),(83,45),(75,50)],
            "ravenala":[(79,37),(69,46)],"duna":[(86,44),(91,43),(85,50),(76,37)]}
    for tipo,pontos in grupos.items():
        for x,y in pontos:
            assert d["rows"][y][x]=="g",(x,y)
            d["objects"].append(dict(id=f"fibras_{tipo}_{x}_{y}",tipo=tipo,x=x,y=y,
                bloqueia=[] if tipo in ("salina","duna") else [[0,0]],gatilhos=[]))
    for id,x,y,dx in [("trancado",71,46,2),("secagem",82,40,3)]:
        casa=id=="trancado"
        d["objects"].append(dict(id=id,tipo=id,x=x,y=y,
            bloqueia=[[i,j] for i in range(8) for j in range(-4 if casa else -3,1)],
            gatilhos=[dict(dx=dx,dy=1,tipo="sala:"+id)]))
        def movel(nome,tipo,col,linha,w,h):
            return dict(id=nome,tipo=tipo,x=col,y=linha,bloqueia=[[i,j] for i in range(w) for j in range(h)])
        arte="saleta" if casa else "ventilado"
        d["salas"][id]=dict(nome="Casa de trançado" if casa else "Galpão de secagem",w=15,h=10,
            rows=["#"*15]*4+["#fffffffffffff#"]*5+["#######f#######"],
            arte="sprites/"+arte+"_enseada_fibras",
            objetos=[movel("trama","bancada",1,4,5,3),movel("cestos","estante",10,4,3,1)] if casa else
                    [movel("tendal","estante",8,4,5,3),movel("reserva","estante",1,4,3,1)],
            saida=[[7,9]],spawn=[7,8],fora=[x+dx,y+2],abre=360,fecha=1320,
            estrutura=dict(comodos=[dict(id=id,uso="Ensino da trança" if casa else "Corrente de ar",seed=[7,8])],
                portas_internas=[],justificativa_integrada="Bako demonstra a trama à vista da bancada." if casa else "O ar cruza o galpão entre as venezianas e o vão de carga."))
    d["objects"].append(dict(id="junco_fibras",tipo="junco_fibras",x=80,y=49,bloqueia=[[0,0]],gatilhos=[]))
    d["mundo"]=compilar(d)


def desfazer(d):
    alterar(d,True)
    d["objects"]=d["objects"][:1001]
    for k in ("trancado","secagem"):
        d["salas"].pop(k,None)
    d["mundo"]=compilar(d)


if __name__=="__main__":
    d=json.loads(MAPA.read_text())
    if "ponte_fibras" in d["mundo"]["destinos"]: desfazer(d)
    montar(d)
    MAPA.write_text(json.dumps(d,ensure_ascii=False,separators=(',',':')))
