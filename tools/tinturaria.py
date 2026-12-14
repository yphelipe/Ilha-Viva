"""Enseada dos Panos. Apenas mar na #28, sem deslocar a passagem do Cabo."""
FAIXAS = [
        (35,99,"gggggggg"), (36,99,"gggggggg"), (37,99,"gggggggg"),
        (38,98,"ggggggggg"), (39,98,"gggggggggg"), (40,98,"ggggggggggg"),
        (41,98,"gggppppppp"), (42,99,"ggpppppgg"),
        (43,100,"ggggggg"), (44,102,"ggg")
    ]

# Elos de grama entre as vias já existentes, inclusive a saída da fazenda.
# Tripla (y, x inicial, x final inclusivo). Não deslocar objetos ou água.
ELOS = [
    (36,24,24), (37,24,24), (53,24,24),
    (63,36,46), (64,46,47), (65,47,48), (66,48,49),
    (62,75,75), (63,79,82), (63,91,91), (62,91,91), (61,91,91),
    (60,91,93), (56,111,118), (46,120,120), (44,116,116),
    (42,110,111), (41,108,110),
]


def ligar(rows, desfazer=False):
    antes, depois = ("p","g") if desfazer else ("g","p")
    for y,x,fim in ELOS:
        r = rows[y]
        n = fim-x+1
        assert r[x:fim+1] == antes*n, (x,y)
        rows[y] = r[:x]+depois*n+r[fim+1:]


def montar(d):
    ligar(d["rows"])
    for y,x,trecho in FAIXAS:
        r=d["rows"][y]
        assert r[x:x+len(trecho)]=="w"*len(trecho)
        d["rows"][y]=r[:x]+trecho+r[x+len(trecho):]
    d["objects"].append(dict(id="tinturaria",tipo="tinturaria",x=99,y=40,
        bloqueia=[[x,y] for x in range(8) for y in range(-5,1)],
        gatilhos=[dict(dx=2,dy=1,tipo="sala:tinturaria")]))
    for tipo,x,y in [("pervinca",107,40),("samambaia",105,43),("pervinca",106,42),
                     ("duna",104,43),("salina",102,44)]:
        d["objects"].append(dict(id=f"panos_{x}",tipo=tipo,x=x,y=y,
            bloqueia=[] if tipo in ("salina","duna") else [[0,0]],gatilhos=[]))
    d["salas"]["tinturaria"]=sala()


def sala():
    # Todas as células utilizáveis da planta de 14 colunas ficam nas mesmas coordenadas.
    def movel(nome,tipo,x,y,w,h):
        return dict(id=nome,tipo=tipo,x=x,y=y,
                    bloqueia=[[i,j] for j in range(h) for i in range(w)])

    return dict(nome="Tinturaria",w=19,h=10,
        rows=["#"*19]*4+["#ffffffffffff#ffff#"]*4+["#fffffffffffffffff#","######ff###########"],
        arte="sprites/interior_tinturaria_cabo",
        objetos=[movel("prateleira","estante",1,4,4,1),movel("banho","barril",5,4,2,2),
                 movel("sementeira","canteiro",1,5,4,3),movel("tear","tear",9,5,3,3),
                 movel("retirada","estante",12,5,1,3),movel("fios","estante",14,4,4,1)],
        saida=[[6,9],[7,9]],spawn=[6,8],fora=[101,42],abre=360,fecha=1320,
        estrutura=dict(comodos=[dict(id="atelier",uso="Cultivo, banho e tear",seed=[6,8]),
                                dict(id="secagem",uso="Fios e atendimento de Kanto",seed=[15,8])],
                       portas_internas=[dict(liga=["atelier","secagem"],cells=[[13,8]],acesso="livre")]))
