"""Camada reversível sobre o Caminho dos Pescadores. Coordenadas em células."""
from mundo_mm24 import compilar

REPLANTIO = {
    "jacaranda_v1": ((75,11),(78,10)), "rafia_v1": ((76,9),(79,9)),
    "coco_v0": ((73,6),(78,4)), "bambu_v1": ((73,5),(78,7)),
    "bambu_v2": ((73,7),(71,8)), "rafia_v0": ((75,6),(77,2)),
    "pandano_v0": ((77,5),(79,8)),
    "varv24": ((54,25),(50,26)), "varv25": ((58,26),(63,24)),
    "varv26": ((60,23),(63,21)), "costa_g28": ((57,27),(55,28)),
    "costa_3": ((57,29),(61,29)),
}
VIA = {7:(75,),8:(74,75),9:(73,74,75),10:(74,75,76),11:(76,),12:(76,),22:(60,),23:(60,61),24:(61,),25:(61,),26:(61,62),
       27:(57,58,59,60,61),28:(58,59,60)}
SEDES = {"padaria": (53,26,8,5,"Padaria da Praça"), "moinho": (72,6,6,3,"Moinho do Ribeirão")}


def alterar(d, volta=False):
    for o in d["objects"]:
        if o["id"] in REPLANTIO:
            a,b = REPLANTIO[o["id"]][::-1] if volta else REPLANTIO[o["id"]]
            assert (o["x"],o["y"]) == a
            o["x"],o["y"] = b
    for y,xs in VIA.items():
        r = list(d["rows"][y])
        for x in xs:
            assert r[x] == ("p" if volta else "g"),(x,y)
            r[x] = "g" if volta else "p"
        d["rows"][y] = "".join(r)


def movel(nome,tipo,x,y,w,h):
    return dict(id=nome,tipo=tipo,x=x,y=y,bloqueia=[[i,j] for i in range(w) for j in range(h)])


def planta(s,alas,portas):
    # Um retângulo por zona, limites inclusivos. A mesma lista orienta o recorte visual.
    w=max(a[2] for a in alas.values())+2
    h=max(max(a[3] for a in alas.values())+2,s["saida"][0][1]+1)
    r=[["#"]*w for _ in range(h)]
    setores=[]
    for nome,(x,y,u,v,uso) in alas.items():
        setores.append(dict(id=nome,uso=uso,seed=[x,y]))
        for j in range(y,v+1):
            for i in range(x,u+1):
                assert r[j][i]=="#"
                r[j][i]="f"
    vaos=[]
    for a,b,cells in portas:
        vaos.append(dict(acesso="livre",liga=[a,b],cells=cells))
        for i,j in cells: r[j][i]="f"
    for i,j in s["saida"]: r[j][i]="f"
    s.update(w=w,h=h,rows=["".join(l) for l in r],alas={k:list(a[:4]) for k,a in alas.items()},
             estrutura=dict(comodos=setores,portas_internas=vaos))


def vizinhos(salas):
    s=salas["teo"]
    s["revisao_planta"]=3
    s["migracoes_planta"]["2"]=dict(identica=True,fallback=[4,7],zonas=[])
    planta(s,dict(cartas=(1,3,9,7,"Cartas e fogão"),alcova=(11,4,15,7,"Repouso do pescador")),
           [("cartas","alcova",[[10,6]])])
    s["objetos"][2]=movel("cama","cama",14,4,2,3)
    s["leituras"][2]["cells"]=[[14,4],[14,5],[14,6],[15,6]]
    s=salas["remendos"]
    planta(s,dict(reparo=(1,4,10,8,"Remendo e boias"),baia=(12,6,17,10,"Redes penduradas")),
           [("reparo","baia",[[11,7]])])
    s["objetos"].append(movel("malha","estante",13,6,4,1))
    s=salas["trancado"]
    planta(s,dict(aula=(1,4,13,8,"Aula de Bako"),nicho=(16,3,19,6,"Arremate de cestos")),
           [("aula","nicho",[[14,5],[15,5]])])
    s["objetos"].append(movel("acabamento","bancada",16,3,3,1))
    s=salas["secagem"]
    planta(s,dict(vento=(1,6,16,8,"Travessia ventilada"),reserva=(1,3,5,4,"Varal de reserva"),
                  tendal=(8,3,13,4,"Fibra ao vento")),
           [("vento","reserva",[[4,5]]),("vento","tendal",[[13,5]])])
    # O varal operacional fica acessível também pelo corredor sul.
    s["objetos"][0]=movel("tendal","estante",8,6,5,1)
    s["objetos"][1]=movel("reserva","estante",1,4,3,1)
    for id in ("secagem","remendos"):
        salas[id].update(revisao_planta=1,migracoes_planta={"0":dict(identica=True,fallback=[7,8],zonas=[])})


def montar(d):
    alterar(d)
    vizinhos(d["salas"])
    for id,(x,y,w,dx,nome) in SEDES.items():
        d["objects"].append(dict(id=id,tipo=id,x=x,y=y,
            bloqueia=[[i,j] for i in range(w) for j in range(-2,1)],
            gatilhos=[dict(dx=dx,dy=1,tipo="sala:"+id)]))
        s=dict(nome=nome,fora=[x+dx,y+2],abre=360,fecha=1320)
        d["salas"][id]=s
        if id=="padaria":
            s.update(arte="sprites/interior_mercearia_f1",spawn=[16,13],saida=[[16,14]],
                objetos=[movel("forno","fogao",7,4,4,2),movel("preparo","bancada",11,4,3,1),
                         movel("retorno","balcao",9,10,2,2),movel("mostruario","balcao",11,11,3,1),
                         movel("reserva","estante",1,4,2,1)])
            planta(s,dict(despensa=(1,4,4,6,"Sacos sob a chaminé"),cozinha=(6,4,13,8,"Forno e bancada"),
                          salao=(9,10,18,13,"Balcão e vitrine")),
                   [("despensa","cozinha",[[5,6]]),("cozinha","salao",[[12,9]])])
        else:
            s.update(arte="sprites/interior_celeiro_f1",spawn=[3,9],saida=[[3,10]],
                objetos=[movel("moega","bancada",9,5,4,2),movel("sacos","estante",18,5,3,1),
                         movel("carga","estante",1,6,2,1),movel("eixo","estante",14,3,2,1)])
            planta(s,dict(carga=(1,6,5,9,"Descarga de milho"),roda=(7,3,15,8,"Eixo e moega"),
                          ensaque=(17,5,21,7,"Retirada do fubá")),
                   [("carga","roda",[[6,7]]),("roda","ensaque",[[16,6]])])
    d["mundo"]=compilar(d)


def desfazer(d):
    # Os outros anexos são retirados pela reconstrução histórica da Enseada.
    import json
    from pathlib import Path
    s=d["salas"]["teo"]
    antigo=json.loads((Path(__file__).parents[1]/"godot/data/contratos_arquitetura.json").read_text())["legado"]["teo"]
    del s["estrutura"],s["alas"]
    s.update(antigo)
    s["revisao_planta"]=2
    del s["migracoes_planta"]["2"]
    alterar(d,True)
    for id in reversed(SEDES):
        assert d["objects"].pop()["id"]==id
        del d["salas"][id]
    d["mundo"]=compilar(d)
