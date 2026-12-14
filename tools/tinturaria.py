"""Enseada dos Panos. Apenas mar na #28, sem deslocar a passagem do Cabo."""
FAIXAS = [
        (35,99,"gggggggg"), (36,99,"gggggggg"), (37,99,"gggggggg"),
        (38,98,"ggggggggg"), (39,98,"gggggggggg"), (40,98,"ggggggggggg"),
        (41,98,"gggppppppp"), (42,99,"ggpppppgg"),
        (43,100,"ggggggg"), (44,102,"ggg")
    ]
def montar(d):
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
    d["rows"]=caminho(d["rows"])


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


def caminho(rows, desfazer=False):
    """Lacunas de grama na ligação do Cabo ao caminho da fazenda. Nunca mar ou cultivo."""
    trechos={36:[24],37:[24],53:[24],63:[*range(36,47),79,80,81,82,91],
             64:[46,47],65:[47,48],66:[48,49],62:[75,91],61:[91],
             60:[91,92,93],56:range(111,119),46:[120],44:[116]}
    novas=rows.copy()
    for y,xs in trechos.items():
        linha=list(novas[y])
        for x in xs:
            assert linha[x]==("p" if desfazer else "g"),(x,y)
            linha[x]="g" if desfazer else "p"
        novas[y]="".join(linha)
    return novas
