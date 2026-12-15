"""Viveiro anexo à Foz e depósito na curva da subida. Transformação inversível."""
from padaria_moinho import planta, movel
from rotas_natureza import trocar
from mundo_mm24 import compilar

PORTAS={"estufim":[30,59],"entreposto":[82,16]}
ILHOTA={55:[(26,33)],56:[(26,33)],57:[(26,33)],58:[(28,32)],59:[(29,30)]}
RAMAL={58:[(30,30)],59:[(29,30)],60:[(25,29),(30,34)],61:[(28,29)],
       62:[(27,28)],63:[(27,27)],15:[(82,82)],16:[(81,83)],17:[(81,83)]}
# Um corredor inteiro entre as lojas e a encosta. Preservar os IDs das copas.
TRANSPLANTES={"mb_mangueira_080":((83,13),(86,16)),
              "mb_jacaranda_115":((81,13),(80,8)),
              "mb_mangueira_117":((84,15),(85,16)),
              "mb_mangueira_118":((80,16),(80,17))}
def mover(d,voltar=False):
    for o in d['objects']:
        if o['id'] in TRANSPLANTES:
            a,b=TRANSPLANTES[o['id']][::(-1 if voltar else 1)]
            assert (o['x'],o['y'])==a
            o['x'],o['y']=b

def montar(d):
    trocar(d,ILHOTA,'w','g')
    trocar(d,RAMAL,'g','p')
    mover(d)
    for nome,(x,y) in PORTAS.items():
        d['objects'].append(dict(id=nome,tipo=nome,x=x-3,y=y-2,
             bloqueia=[[i,j] for i in range(7) for j in range(-1,1)],
             gatilhos=[dict(dx=3,dy=1,tipo='sala:'+nome)]))
    s=dict(nome="Casa das Mudas",fora=PORTAS["estufim"],abre=360,fecha=1320,
           spawn=[8,10],saida=[[8,11]],arte="sprites/oficio_rota_parede",
           objetos=[movel("estaquia","bancada",3,5,3,2),movel("cisterna","barril",13,4,2,2)])
    planta(s,dict(estufa=(1,5,10,10,"Mesa de estaquia"),umido=(12,3,16,8,"Rega e enraizamento")),
           [("estufa","umido",[[11,7],[11,8]])])
    d["salas"]["estufim"]=s
    s=dict(nome="Entreposto da Mata",fora=PORTAS["entreposto"],abre=360,fecha=1320,
           spawn=[5,9],saida=[[5,10]],arte="sprites/oficio_rota_lambril",
           objetos=[movel("pesagem","bancada",4,3,3,2),movel("despacho","balcao",14,6,3,2)])
    planta(s,dict(peso=(1,3,8,9,"Pesagem"),armazem=(10,6,18,10,"Expedição")),
           [("peso","armazem",[[9,8]])])
    d["salas"]["entreposto"]=s
    d["mundo"]=compilar(d)

def desfazer(d):
    for nome in reversed(PORTAS):
        assert d["objects"].pop()["id"]==nome
        del d["salas"][nome]
    mover(d,True)
    trocar(d,RAMAL,'p','g')
    trocar(d,ILHOTA,'g','w')
    d["mundo"]=compilar(d)
