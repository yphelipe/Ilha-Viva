"""Camada reversível sobre o Caminho dos Pescadores. Coordenadas em células."""
from mundo_mm24 import compilar

REPLANTIO = {
    "varv24": ((54,25),(50,26)), "varv25": ((58,26),(63,24)),
    "varv26": ((60,23),(63,21)), "costa_g28": ((57,27),(55,28)),
    "costa_3": ((57,29),(61,29)),
}
VIA = {22:(60,),23:(60,61),24:(61,),25:(61,),26:(61,62),
       27:(57,58,59,60,61),28:(58,59,60)}
SEDES = {"padaria": (53,26,8,5,"Padaria da Praça")}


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


def montar(d):
    alterar(d)
    for id,(x,y,w,dx,nome) in SEDES.items():
        d["objects"].append(dict(id=id,tipo=id,x=x,y=y,
            bloqueia=[[i,j] for i in range(w) for j in range(-2,1)],
            gatilhos=[dict(dx=dx,dy=1,tipo="sala:"+id)]))
        objetos=[movel("forno","fogao",9,4,4,2),movel("preparo","bancada",1,4,4,1),
                 movel("retorno","balcao",1,5,2,2),movel("mostruario","balcao",3,6,4,1)]
        uso="Massa e fornadas"
        motivo="O balcão em L separa o preparo da fila e deixa o forno acessível pela direita."
        arte="interior_mercearia_f1"
        d["salas"][id]=dict(nome=nome,w=15,h=10,
            rows=["#"*15]*4+["#fffffffffffff#"]*5+["#######f#######"],
            arte="sprites/"+arte, objetos=objetos, saida=[[7,9]],spawn=[7,8],
            fora=[x+dx,y+2],abre=360,fecha=1320,
            estrutura=dict(comodos=[dict(id=id,uso=uso,seed=[7,8])],
                portas_internas=[],justificativa_integrada=motivo))
    d["mundo"]=compilar(d)


def desfazer(d):
    alterar(d,True)
    for id in reversed(SEDES):
        assert d["objects"].pop()["id"]==id
        del d["salas"][id]
    d["mundo"]=compilar(d)
