"""Rede da ilha, aplicada depois da vila21. Reversível inclusive para as provas de saves."""
import centro_ilha
import serra_ilha
import sul_ilha
from mundo_mm24 import compilar

# Primeiros deslocamentos da frente de implantação de Jarbas (8a4778f).
JARDINS = {
    "v21_dec6": (63,14,73,13), "v21_dec10": (72,15,73,15), "v21_dec11": (72,17,74,17),
    "mb_flor2_300": (102,7,97,11), "mb_flor_301": (91,9,95,12), "mb_flor_308": (94,10,91,16),
    "mb_flor2_309": (93,9,87,15), "mb_flor_312": (91,10,86,13), "pc_capim_alto_1": (108,62,106,61),
}
NORTE = {
    "varv8": (51,1,54,1), "varv11": (43,2,43,1), "varv12": (64,2,64,0), "varv13": (40,3,40,1),
    "vtaboa1": (66,2,66,1), "vleste0": (76,3,76,1), "coco_v1": (63,3,60,1),
    "ravenala_v0": (61,3,61,2), "ravenala_v1": (73,3,73,2), "rafia_v0": (77,2,77,1),
    "mb_bananeira_005": (84,3,84,2), "mb_mangueira_025": (86,3,86,2),
    "mb_arbusto_083": (82,3,82,1), "mb_arbusto_102": (85,3,85,2),
    "mb_arbusto_110": (93,8,91,9), "mb_samambaia_236": (83,3,83,2),
    "mb_flor_285": (94,8,93,9), "mb_flor_289": (93,7,92,7),
    "mb_flor2_296": (100,10,91,10), "mb_flor_306": (94,9,92,6),
}
# Passagem pela parte alta da lagoa, a montante do moinho. Não exige cruzar lojas.
VIA = [(39,8),(39,4),(40,4),(40,2),(47,2),(47,1),(53,1),(53,2),(59,2),
       (59,3),(63,3),(63,2),(71,2),(71,3),(76,3),(76,2),(80,2),(80,3),
       (86,3),(86,4),(89,4),(89,5),(93,5),(93,8),(94,8),(94,10),(95,10)]

ESTRUTURA = dict(comodos=[dict(id="lanterna", uso="Leitura de sinais e cartas da costa", seed=[5,6])],
                 portas_internas=[], justificativa_integrada="O faroleiro precisa ver a mesa de marés e a lente no mesmo posto de vigia.")


def farol():
    rows = ["###########"]*3 + ["##fffffff##"] + ["#fffffffff#"]*4 + ["##fffffff##","#####f#####"]
    return dict(nome="Farol da Ponta", w=11,h=10,rows=rows,fora=[124,62],spawn=[5,8],
                abre=0,fecha=1560,saida=[[5,9]],arte="sprites/torre_parede_1712",
                objetos=[
                    dict(id="lente",tipo="bancada",x=5,y=3,bloqueia=[[0,0]]),
                    dict(id="cartas",tipo="mesa",x=1,y=5,bloqueia=[[0,0],[1,0]]),
                ],
                leituras=[
                    dict(cells=[[5,3]], texto="No vidro, marcas de sal. A lente alcança os barcos além do píer."),
                    dict(cells=[[1,5],[2,5]], texto="Na baixa, leve cinco madeiras à ponta do píer e examine os pilares com a mão."),
                ], estrutura=ESTRUTURA)


def _deslocar(d, posicoes, volta=False):
    por_id = {o["id"]:o for o in d["objects"]}
    for id_,(x,y,u,v) in posicoes.items():
        o=por_id[id_]
        if volta:
            x,y,u,v=u,v,x,y
        assert (o["x"],o["y"])==(x,y),id_
        assert not o["gatilhos"] and (posicoes is NORTE or not o["bloqueia"])
        o["x"],o["y"]=u,v


def _mata(d,volta=False):
    _deslocar(d,NORTE,volta)
    cels=set()
    for (x,y),(u,v) in zip(VIA,VIA[1:]):
        assert x==u or y==v
        cels.update((i,j) for i in range(min(x,u),max(x,u)+1) for j in range(min(y,v),max(y,v)+1))
    for x,y in cels-{(39,8),(94,10),(95,10)}:
        a,b=("w" if 67<=x<=69 else "g"),"p"
        if volta:
            a,b=b,a
        r=d["rows"][y]
        assert r[x]==a,(x,y,r[x],a)
        d["rows"][y]=r[:x]+b+r[x+1:]
    arvore=dict(id="baoba_duplo_1712",tipo="baoba_duplo_1712",x=104,y=10,bloqueia=[[-1,0],[0,0],[1,0]],gatilhos=[])
    if volta:
        assert d["objects"].pop()==arvore
        assert d["salas"].pop("farol")==farol()
    else:
        ocupados={(o["x"]+dx,o["y"]+dy) for o in d["objects"] for dx,dy in o["bloqueia"]}
        assert not (ocupados & (cels|{(103,10),(104,10),(105,10)}))
        d["objects"].append(arvore)
        d["salas"]["farol"]=farol()
    d["mundo"]=compilar(d)


def montar(d):
    _deslocar(d,JARDINS)
    centro_ilha.montar(d)
    serra_ilha.montar(d)
    sul_ilha.montar(d)
    _mata(d)


def desfazer(d):
    _mata(d,True)
    sul_ilha.desfazer(d)
    serra_ilha.desfazer(d)
    centro_ilha.desfazer(d)
    _deslocar(d,JARDINS,True)
