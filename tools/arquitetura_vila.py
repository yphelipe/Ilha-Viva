"""Plantas em células nativas, preservando as soleiras e os postos anteriores."""
from padaria_moinho import movel, planta


def montar(salas):
    def inicio(s, zonas, portas):
        planta(s, zonas, portas)
        rev = s.get("revisao_planta", 0)
        s["revisao_planta"] = rev + 1
        s.setdefault("migracoes_planta", {})[str(rev)] = dict(identica=True, fallback=s["spawn"], zonas=[])
        s["moveis"] = []

    def peca(sprite, x, y, w, h, texto=None, recorte=None):
        s["moveis"].append(dict(sprite="sprites/"+sprite, x=x, y=y, w=w, h=h))
        if recorte:
            s["moveis"][-1]["recorte"] = recorte
        if texto:
            o = movel(sprite, "movel", x, y, w, h)
            s["objetos"].append(o)
            s.setdefault("leituras", []).append(dict(texto=texto, cells=[[x+i,y+j] for i,j in o["bloqueia"]]))

    s = salas["teo"]
    inicio(s, dict(cartas=(1,3,9,7,"Entrada de serviço e cartas"),
                   alcova=(11,3,15,7,"Alcova recuada"),
                   redes=(7,10,16,12,"Montagem e secagem das redes")),
           [("cartas","alcova",[[10,5],[10,6]]),
            ("cartas","redes",[[8,8],[9,8],[8,9],[9,9]])])
    peca("teo_int_fogao",3,3,3,2)
    peca("teo_int_cesto",6,3,1,1)
    peca("cofo_redes_mm48",7,3,2,1)
    # Apoio em y=49 (na mesma célula), deixando a cabeça do Teo livre.
    s["moveis"][-1]["dy"] = -15
    peca("oficio_teo_leito",14,4,2,3)
    peca("teo_int_mesa",11,3,2,1,"Teo mantém uma luz para quem volta da pesca à noite.")
    peca("cofo_redes_mm48",7,11,2,2,"Os cofos vão para o barco pela porta de serviço.")
    peca("rack_peixe_f1",11,10,3,1,"Teo deixa o peixe no varal enquanto prepara as redes.")
    peca("mov_casad_barril_agua",16,11,1,2,"Boias de cortiça com as iniciais da família.")
    s["residente"]["lugares"].append([12,6])
    s["residente"]["rotina"].append(dict(de=1260,cell=[12,6]))

    s = salas["oficina"]
    inicio(s, dict(vao=(1,4,14,8,"Vão da serra e bancada de pedra"),
                   casa=(17,3,24,7,"Cozinha de madeira sobre o pátio"),
                   quarto=(19,10,24,12,"Quarto de Bento")),
           [("vao","casa",[[15,5],[16,5]]),
            ("casa","quarto",[[19,8],[20,8],[19,9],[20,9]])])
    fonte="interior_oficina_f1"
    peca(fonte,1,4,3,1,recorte=[16,30,34,40])
    peca(fonte,12,4,3,1,recorte=[188,37,43,35])
    peca("oficio_oficina_encaixes",5,5,6,2)
    peca(fonte,1,6,1,3,recorte=[8,103,22,40])
    peca(fonte,13,6,2,2,recorte=[202,96,29,28])
    peca("interior_casa_d",17,3,2,2,"Bento aproveita o calor das brasas para fazer café.",[187,32,39,58])
    peca("mov_casad_mesa_lampada",21,4,3,2,"Uma miniatura do moinho prende o desenho à mesa.")
    peca("mov_casad_cama",21,10,4,3,"As botas de obra ficam do outro lado dos degraus.")
    peca("mov_casad_barril_agua",19,12,1,1,"Bento traz água do ribeirão antes de abrir a oficina.")
    peca("pervinca_f1",23,6,2,2,"Uma muda da praça junto à janela do pátio.")
    s["residente"]["lugares"].append([20,5])
    s["residente"]["rotina"].append(dict(de=1080,cell=[20,5]))

    s = salas["mercearia"]
    inicio(s, dict(loja=(1,8,14,10,"Salão e balcão de vendas"),
                   estoque=(1,4,14,5,"Estoque de serviço"),
                   familia=(17,2,24,5,"Copa e quarto da família"),
                   galeria=(16,8,22,12,"Galeria de sementes")),
           [("loja","estoque",[[1,7],[1,6]]),("estoque","familia",[[15,5],[16,5]]),
            ("loja","galeria",[[15,8],[15,9],[15,10]])])
    s["estrutura"]["portas_internas"][0].update(acesso="servico",frente=[1,8])
    s["objetos"][-1] = movel("barris","barril",21,11,2,2)
    fonte="interior_mercearia_f1"
    peca(fonte,7,4,1,1,recorte=[109,58,14,17])
    peca("oficio_mercearia_especiarias",14,4,1,1)
    peca("oficio_mercearia_feijao",1,9,1,2)
    peca("mov_casad_barril_agua",21,11,2,2)
    peca(fonte,17,8,2,2,"Lúcia marca cada saquinho com a lua da colheita.",[206,132,41,44])
    peca("sementeira_tinturaria_cabo",20,8,3,1,"Lista de compras da praça. A broa vem da padaria.")
    peca("teo_int_cama",23,2,2,3,"Um livro aberto na página das histórias do porto.")
    peca("teo_int_mesa",18,2,3,2,"Lúcia guarda este lugar para o jantar de domingo.")
    peca("pervinca_f1",16,11,2,2,"Lúcia separa as mudas que já podem sair da estufa.")
    peca("mov_casad_banqueta_b",21,2,1,1,"Aqui a família separa as sementes para a feira.")


def desfazer(salas):
    """Retorno para o teste de reconstrução do mapa histórico MM24."""
    import json
    from pathlib import Path
    legado=json.loads((Path(__file__).parents[1]/"godot/data/contratos_arquitetura.json").read_text())["legado"]
    for nome in ("teo","oficina","mercearia"):
        s=salas[nome]
        del s["moveis"]
        if nome=="teo":
            del s["migracoes_planta"]["3"]
            continue  # padaria_moinho.desfazer restaura a casa original
        s.update(legado[nome])
        del s["alas"],s["migracoes_planta"],s["revisao_planta"]
        if nome=="oficina":
            del s["estrutura"]
        else:
            del s["leituras"]
            # MM17 já deslocava o balcão e abria a portinhola do serviço.
            s["rows"][6:8]=["#f"+"#"*14]*2
            s["objetos"].insert(1,dict(id="saco_baixo",tipo="saco",x=0,y=0,bloqueia=[[7,4]]))
            s["objetos"][0]["bloqueia"]=[[x,y] for y in (6,7) for x in range(2,14)]
            s["balcao"]=[[x,7] for x in (2,6,7,9,10,11,12,13)]
            s["conversar"]=[[x,7] for x in (3,4,5)]
            s['estrutura']={
                'comodos':[dict(id='loja',uso='venda e entregas',seed=[8,10]),
                           dict(id='estoque',uso='separação de pedidos',seed=[4,5])],
                'portas_internas':[dict(liga=['loja','estoque'],cells=[[1,7],[1,6]],
                                        acesso='servico',frente=[1,8])]}
