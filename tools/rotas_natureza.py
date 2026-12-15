"""Costa e alto da mata. Aplicar só depois dos lotes da rua dos ofícios."""
from mundo_mm24 import compilar

# Em maré cheia as tábuas ficam acima do canal. As duas curvas têm
# patamares secos. A rota nunca recolhe vizinhos já pisáveis no save.
ILHAS = {56:[(7,10),(13,15)],57:[(6,10),(12,15)],58:[(7,9),(13,14)],
         61:[(4,8)],62:[(3,9)],63:[(4,8)],64:[(6,7)]}
PONTES = {55:[(17,18)],56:[(16,18)],57:[(11,11),(16,18)],
          59:[(7,8)],60:[(7,8)]}
MANGUE = {"mangue":[14,57],"salina":[6,61]}


def trocar(d, trechos, antes, depois):
    for y, faixas in trechos.items():
        r=list(d['rows'][y])
        for a,b in faixas:
            for x in range(a,b+1):
                assert r[x]==antes,(x,y,r[x])
                r[x]=depois
        d["rows"][y]=''.join(r)


def montar(d):
    trocar(d, ILHAS, 'w','g')
    trocar(d, PONTES, 'w','p')
    alto(d)
    encosta(d)
    d['mundo']=compilar(d)


def desfazer(d):
    sem_encosta(d)
    sem_alto(d)
    trocar(d, PONTES, 'p','w')
    trocar(d, ILHAS, 'g','w')
    d['mundo']=compilar(d)

SERRA={"cume":[88,15],"colmeias":[89,12],"apiario":[98,10]}
SUBIDA={9:[(98,98)],10:[(94,98)],11:[(94,94)],12:[(89,92),(94,94)],
        13:[(89,90)],14:[(90,90)],15:[(88,90)],16:[(89,90)]}
# Mudas já salvas mantêm o ID. Só as flores sob as novas pegadas vão
# para o bordo da trilha, todas no mesmo lado da Mata.
CANTEIRO={
    "mb_flor_285":((97,8),(94,8)), "mb_flor_286":((100,8),(101,8)),
    "mb_flor_289":((98,7),(93,7)), "mb_flor_291":((99,8),(103,9)),
    "mb_flor_293":((92,11),(92,10)), "mb_flor_297":((96,8),(92,9)),
    "mb_flor2_300":((100,7),(102,7)), "mb_flor_301":((93,11),(91,9)),
    "mb_flor2_302":((96,7),(89,8)), "mb_flor_304":((98,8),(89,9)),
    "mb_flor_311":((98,6),(91,7)), "mb_girassol_315":((99,7),(94,7)),
}
SOLIDOS=[("apiario","apiario",95,8,6,3),("caixa_poente","caixa_mel",88,11,2,1),
         ("caixa_nascente","caixa_mel",92,11,2,1),("cume","cume",87,14,3,1)]


def flores(d,volta):
    for o in d["objects"]:
        if o["id"] in CANTEIRO:
            a,b=CANTEIRO[o["id"]][::-1] if volta else CANTEIRO[o["id"]]
            assert (o["x"],o["y"])==a and not o["bloqueia"] and not o["gatilhos"]
            o["x"],o["y"]=b


def alto(d):
    from padaria_moinho import movel, planta
    trocar(d,SUBIDA,'g','p')
    flores(d,False)
    for nome,tipo,x,y,w,h in SOLIDOS:
        d['objects'].append(dict(id=nome,tipo=tipo,x=x,y=y,
            bloqueia=[[i,j] for i in range(w) for j in range(1-h,1)],
            gatilhos=[dict(dx=3,dy=1,tipo='sala:apiario')] if nome=='apiario' else []))
    s=dict(nome="Casa de Apicultura",fora=SERRA["apiario"],abre=360,fecha=1320,
           spawn=[4,9],saida=[[4,10]],arte="sprites/oficio_serra_parede",
           objetos=[movel("centrifuga","bancada",3,4,3,2),movel("potaria","estante",11,5,3,1)])
    planta(s,dict(extracao=(1,3,7,9,"Extração"),envase=(9,5,14,8,"Filtragem e envase")),
           [("extracao","envase",[[8,7]])])
    d["salas"]["apiario"]=s


def sem_alto(d):
    for nome,*_ in reversed(SOLIDOS):
        assert d['objects'][-1]['id']==nome
        d['objects'].pop()
    del d['salas']['apiario']
    flores(d,True)
    trocar(d,SUBIDA,'p','g')
    d['mundo']=compilar(d)

# Faixa livre entre o lago da Mata e a estrada. Nenhum replantio.
ENCOSTA = {"orquideas":[101,17],"cura":[109,19],"terreiro_cura":[113,18]}
TRILHA = {15:[(99,100)],16:[(100,100)],17:[(100,105)],
          18:[(105,106),(109,109),(112,113)],19:[(101,101),(106,112)]}
OFICIOS = [("cura","cura",106,17,6,3),("tutor_poente","tutor",101,16,2,1),
           ("tutor_leste","tutor",104,16,2,1),("terreiro_cura","terreiro_cura",113,17,2,1)]


def encosta(d):
    from padaria_moinho import movel, planta
    trocar(d,TRILHA,'g','p')
    for nome,tipo,x,y,w,h in OFICIOS:
        d["objects"].append(dict(id=nome,tipo=tipo,x=x,y=y,
            bloqueia=[[i,j] for i in range(w) for j in range(1-h,1)],
            gatilhos=[dict(dx=3,dy=1,tipo="sala:cura")] if nome=="cura" else []))
    s=dict(nome="Casa de Cura",fora=ENCOSTA["cura"],abre=360,fecha=1320,
           spawn=[6,9],saida=[[6,10]],arte="sprites/oficio_encosta_parede",
           objetos=[movel("tina","bancada",5,4,3,2),movel("arca","estante",12,4,3,2)])
    planta(s,dict(banho=(1,4,9,9,"Banho de água quente"),abafamento=(11,3,15,7,"Abafamento no linho")),
           [("banho","abafamento",[[10,6]])])
    d["salas"]["cura"]=s


def sem_encosta(d):
    for nome,*_ in reversed(OFICIOS):
        assert d['objects'][-1]['id']==nome
        d['objects'].pop()
    del d['salas']['cura']
    trocar(d,TRILHA,'p','g')
