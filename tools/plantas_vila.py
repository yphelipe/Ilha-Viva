"""Arquitetura da vila. Coordenadas antigas de circulação e serviço preservadas."""
from salas_producao import mascara

def montar(s, kit, linhas, pecas, extras):
    w = max(map(len, linhas))
    grade = [r.ljust(w) for r in linhas]
    def par(a, b):
        return {"a":"sprites/kit_"+a, "b":"sprites/kit_"+b}
    s.update(w=w,h=len(grade),rows=mascara(grade),moveis=[],
             modular=dict(grade=grade,pisos=par(kit+"_pisoA",kit+"_pisoB"),
                          paredes=par(kit+"_rosto","casad_rosto"),
                          laterais=par("casad_lateral","casad_lateral"),
                          portas=par(kit+"_porta","casad_porta"),
                          soleira="sprites/kit_"+kit+"_soleira"))
    for nome,x,y,l,h in pecas:
        s["moveis"].append(dict(sprite="sprites/"+nome,x=x,y=y,w=l,h=h))
    for nome,x,y,l,h,texto in extras:
        cells=[[i,j] for j in range(y,y+h) for i in range(x,x+l)]
        s["objetos"].append(dict(id=nome,tipo=nome,x=0,y=0,bloqueia=cells))
        s.setdefault("leituras",[]).append(dict(cells=cells,texto=texto))

def aplicar(salas):
    t=salas["teo"]
    # Alcova recuada com vão lateral. A antiga cama libera a passagem.
    cama=next(o for o in t["objetos"] if o["id"]=="cama")
    cama["bloqueia"]=[[15,y] for y in range(4,7)]+[[16,y] for y in range(4,7)]
    t["leituras"][2]["cells"]=cama["bloqueia"]
    montar(t,"naval",[
        "###########",
        "##################",
        "##################",
        "#aaaaaaaaa########",
        "#aaaaaaaaa#bbbbbb#",
        "#aaaaaaaaaabbbbbb#",
        "#aaaaaaaaaabbbbbb#",
        "#aaaaaaaaa#bbbbbb#",
        "###EE#############"],
        [("mov_naval_rede",1,1,3,2),("teo_int_fogao",3,3,3,2),
         ("teo_int_cesto",6,3,1,1),("mov_naval_barril",7,3,2,1),
         ("mov_naval_mesa_peixe",3,5,4,2),("mov_naval_cama",15,4,2,3),
         ("mov_casad_janela",13,2,2,2),("mov_casa_tapete",11,6,2,1),("mov_casad_quadro",6,1,2,1),("mov_casad_mesa_lampada",11,4,2,1)],
        [("mesa_de_cabeceira",11,4,2,1,"A lamparina tem uma marca de sal na altura da última cheia.")])
    m=salas["mercearia"]
    # Estoque reservado ao norte, galeria de venda a leste.
    next(o for o in m["objetos"] if o["id"]=="barris")["bloqueia"]=[[x,y] for x in (21,22) for y in (9,10)]
    montar(m,"loja",[
        "################",
        "################",
        "########################",
        "########################",
        "#aaaaaaaaaaaaaa#bbbbbbb#",
        "#aaaaaaaaaaaaaa#bbbbbbb#",
        "#aaaaaaaaaaaaa##bbbbbbb#",
        "#aaaaaaaaaaaaa##bbbbbbb#",
        "#bbbbbbbbbbbbbbbbbbbbbb#",
        "#bbbbbbbbbbbbbbbbbbbbbb#",
        "#bbbbbbbbbbbbbb#bbbbbbb#",
        "#######EEE##############"],
        [("mov_loja_estantes",1,1,4,3),("mov_casad_prateleira_potes",9,1,4,3),("mov_casa_janela",5,1,2,2),
         ("mov_loja_sacos",7,4,1,1),("mov_loja_caixas",14,4,1,1),
         ("mov_loja_balcao",2,6,8,2),("mov_loja_vitrine",10,6,4,2),
         ("mov_loja_sacos",1,9,1,2),("mov_benef_barril",21,9,2,2),
         ("mov_loja_escritorio",19,4,3,1),("mov_casa_planta",21,6,2,1),("mov_loja_gondola",17,5,2,3),
         ("mov_loja_tapete",7,10,2,1)],
        [("vaso",21,6,2,1,"Lúcia cultiva manjericão para testar a germinação de cada lote."),
         ("pedidos",19,4,3,1,"Lúcia reserva as primeiras sacas da semana para as famílias da costa."),
         ("sementes",17,5,2,3,"Cada prateleira traz a data da colheita e o nome de quem guardou as sementes.")])
    b=salas["oficina"]
    montar(b,"oficina",[
        "################",
        "################",
        "################",
        "################",
        "#aaaaaaaaaaaaaa#",
        "#aaaaaaaaaaaaaa#",
        "#aaaaaaaaaaaaaa#",
        "#aaaaaaaaaaaaaa#",
        "#aaaaaaaaaaaaaa#",
        "####++#####EE###",
        "####++####",
        "#bbbbbbbb#",
        "#bbbbbbbb#",
        "#bbbbbbbb#",
        "##########"],
        [("mov_oficina_painel_serra",1,1,3,3),("mov_oficina_painel_ferramentas",6,1,3,3),
         ("mov_oficina_janela",10,1,2,3),("mov_oficina_bancada",1,4,3,1),
         ("mov_oficina_escrivaninha",12,4,3,1),("mov_oficina_balcao",5,5,3,2),
         ("mov_oficina_balcao",8,5,3,2),("mov_loja_caixas",1,6,1,3),
         ("mov_rural_balde",13,6,2,2),("mov_oficina_mesa_trabalho",1,12,4,2),
         ("mov_rural_cavalete",7,11,2,2),("mov_oficina_prateleira",1,9,3,2),("mov_oficina_painel_ferramentas",6,9,3,2)],
        [("montagem",1,12,4,2,"Um molde de madeira encaixa na curva do casco de Teo."),
         ("cavalete",7,11,2,2,"Bento marca a madeira de cada cliente com um entalhe diferente.")])
