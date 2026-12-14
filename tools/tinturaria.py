"""Enseada dos Panos. Apenas mar na #28, sem deslocar a passagem do Cabo."""
FAIXAS = [
        (35,99,"gggggggg"), (36,99,"gggggggg"), (37,99,"gggggggg"),
        (38,98,"ggggggggg"), (39,98,"gggggggggg"), (40,98,"ggggggggggg"),
        (41,98,"gggppppppp"), (42,99,"gggggppgg"),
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
    # Estufa de tintos. A cuba de água serve o canteiro e o tear no mesmo salão.
    base=d["salas"]["estufa"]
    d["salas"]["tinturaria"]=dict(nome="Tinturaria",w=base["w"],h=base["h"],
        rows=base["rows"],arte=base["arte"],objetos=base["objetos"],
        saida=base["saida"],spawn=[6,8],fora=[101,42],abre=360,fecha=1320,
        estrutura=dict(comodos=[dict(id="atelier",uso="cultivo e tingimento",seed=[6,8])],
                       justificativa_integrada="A luz e a água da estufa servem tanto ao cultivo como ao banho. O corredor liga as duas bancadas sem degraus.", portas_internas=[]))
