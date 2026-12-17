"""Ladrilhos e margens da ponte de entrada. Sem mover serviços nem lotes.

A implantação é reversível para validar o mapa histórico. Posições inteiras
depois e antes das travessias permanecem no mesmo estoque de água doce.
"""
from mundo_mm24 import compilar

# O fio sai da ponta leste da lagoa, passa sob a porteira do pomar,
# desce ao longo do quintal e forma um remanso a sul da estrada.
CORREGO = {
    13: (36, 37, 38, 41), 14: (41,), 15: (41,), 16: (41,),
    17: (41, 42), 18: (42,), 19: (42, 43), 22: (42, 43),
    23: (42, 43), 24: (42,),
}
# Faixa dupla na ponte e no portal. Aterros do moinho e do pomar
# desembocam nas trilhas atuais, sem atravessar os canteiros ampliáveis.
TRILHA = {
    5: (35,), 6: (35, 36, 37), 7: (37, 38), 8: (38, 39),
    9: (39, 40, 66, 67, 68, 69, 70, 71, 72), 10: (40,), 11: (40,),
    12: (39, 40), 13: (39, 40), 14: (39, 40), 15: (39, 40),
    16: (39,), 17: (39,), 18: (39, 40), 21: (40, 41),
}
REPLANTIO = {
    # O marco da exposição ocupa a chegada da ponte, a sul da estrada.
    "placa_povoado": ((41, 19), (46, 23)),
    # A margem leste da pescaria usa (37,15) → (36,15). O tronco fica ao norte.
    "arv19": ((39, 14), (33, 11)), "varv17": ((40, 15), (43, 27)),
    "taboa2": ((36, 13), (37, 12)), "vflor3_0": ((41, 13), (43, 17)),
    "v21_dec2": ((42, 17), (42, 16)), "hibisco_v0": ((43, 19), (41, 18)),
    "vtaboa5": ((66, 9), (64, 6)), "v21_dec7": ((68, 9), (67, 1)),
    "vtaboa6": ((69, 9), (71, 4)),
    "acacia_s1": ((44, 24), (45, 26)),
}


def _aplicar(d, voltar):
    por_id = {o["id"]: o for o in d["objects"]}
    for id_, par in REPLANTIO.items():
        de, para = reversed(par) if voltar else par
        o = por_id[id_]
        assert (o["x"], o["y"]) == de, (id_, de)
        o["x"], o["y"] = para
    ocupados = {(o["x"] + dx, o["y"] + dy)
                for o in d["objects"] for dx, dy in o["bloqueia"]}
    for trechos, novo in ((CORREGO, "w"), (TRILHA, "p")):
        for y, xs in trechos.items():
            linha = list(d["rows"][y])
            for x in xs:
                antigo = "p" if (x, y) in [(42, 19), (42, 22), (43, 22)] else "g"
                de, para = (novo, antigo) if voltar else (antigo, novo)
                assert linha[x] == de, (x, y, linha[x], de)
                assert voltar or (x, y) not in ocupados, (x, y)
                linha[x] = para
            d["rows"][y] = "".join(linha)
    d["mundo"] = compilar(d)
    if not voltar:
        for y, xs in CORREGO.items():
            assert all(d["mundo"]["agua"][y][x] == "L" for x in xs)
        for x,y in ((45,23),(47,23),(46,22),(46,24)):
            assert (x,y) not in ocupados and d["rows"][y][x] in "gp"
        # Os dois passos em linha reta de cada margem orientam a vara.
        for x in (25, 26, 36, 37):
            assert (x, 15) not in ocupados and d["rows"][15][x] in "gp", x
        for y in [20, 21]:
            assert d["rows"][y][40:45] == "ppppp"
        for id_ in REPLANTIO:
            o = por_id[id_]
            assert d["rows"][o["y"]][o["x"]] == "g", id_


def montar(d):
    _aplicar(d, False)


def desfazer(d):
    _aplicar(d, True)
