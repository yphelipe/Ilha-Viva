"""Trilha em laço entre a clareira da Mata e a cabeceira do lago.

A crista ocupa o limite norte. O mirante da urze e a atividade de apicultura
ficam no local antigo. As margens não dividem o estoque de pesca.
"""

from mundo_mm24 import compilar

# A vegetação sorteada no bloco antigo interceptava a falésia ou a trilha.
# Identificadores e posições permitem desfazer o recorte no teste histórico.
# A galhada coletável na ilha central continua com o mesmo ciclo de rebrota.
RECORTE = {
    2: ("tamarindo", 105, 7), 6: ("mangueira", 112, 3),
    8: ("mangueira", 100, 3), 13: ("bananeira", 100, 1),
    17: ("ravenala", 107, 6), 26: ("ravenala", 103, 1),
    28: ("ravenala", 106, 2), 32: ("bambu", 105, 4),
    33: ("pandano", 114, 3), 34: ("palmeira_rafia", 103, 3),
    38: ("bambu", 114, 1), 40: ("pandano", 109, 3),
    41: ("tamarindo", 110, 1), 45: ("pandano", 107, 4),
    46: ("palmeira_rafia", 103, 6), 48: ("bambu", 107, 8),
    52: ("tamarindo", 100, 5), 59: ("tamarindo", 108, 1),
    70: ("pandano", 109, 5), 85: ("arbusto", 103, 5),
    88: ("arbusto", 101, 1), 97: ("arbusto", 105, 1),
    99: ("arbusto", 99, 2), 103: ("arbusto", 106, 4),
    106: ("arbusto", 112, 2), 111: ("arbusto", 107, 2),
    114: ("arbusto", 110, 2), 241: ("samambaia", 104, 1),
    244: ("junco", 110, 5), 250: ("junco", 116, 5),
    255: ("taboa", 102, 0), 256: ("junco", 108, 0),
    262: ("junco", 113, 4), 264: ("junco", 106, 0),
    265: ("junco", 111, 4), 270: ("taboa", 111, 0),
    295: ("flor", 102, 9), 299: ("flor", 102, 8),
}

# linha, primeira e última coluna. Dois caminhos, sem ocupar a margem d'água.
TRILHA = ((4,106,108), (5,103,107), (6,102,103), (7,102,102),
          (8,102,102), (9,102,102), (10,102,102), (6,107,107),
          (7,107,107), (8,107,107), (9,107,107))


def _floresta():
    for n, (tipo, x, y) in RECORTE.items():
        solido = tipo not in ("flor", "taboa", "junco")
        yield dict(id=f"mb_{tipo}_{n:03d}", tipo=tipo, x=x, y=y,
                   bloqueia=[[0, 0]] if solido else [], gatilhos=[])


def _corpos():
    # A boca da gruta fica na frente do terraço. Não há saída escondida
    # por trás da rocha nem uma porta de interior que ainda não exista.
    for nome, x, largura, y in (("escarpa", 99, 7, 3),
                                ("gruta", 106, 4, 3),
                                ("cachoeira", 110, 5, 4)):
        yield dict(id="serra_"+nome+"_1712", tipo="serra_"+nome,
                   x=x, y=y, bloqueia=[[i, j] for i in range(largura)
                                       for j in range(-y, 1)], gatilhos=[])
    # Juncos da MM60 no solo úmido, recuados das cinco posições de pesca. A cabeceira permanece
    # entre as duas taboas, com a sombra do tamarindo na margem distante.
    for n, x, y in ((2, 116, 2), (244, 108, 6), (250, 118, 4),
                    (262, 114, 13), (265, 119, 3)):
        o = next(o for o in _floresta() if o["id"].endswith(f"_{n:03d}"))
        o.update(x=x, y=y)
        yield o
    # Blocos e samambaias junto à bifurcação, sem copa sobre o caminho.
    for n, (tipo, x, y) in enumerate((("pedra", 100, 5), ("samambaia", 104, 4),
                                     ("pedra", 105, 7), ("pedra", 109, 4))):
        yield dict(id=f"serra_orla_{n}", tipo=tipo, x=x, y=y,
                   bloqueia=[[0, 0]], gatilhos=[])


def _trilha(mapa, atual, nova):
    for y, x, fim in TRILHA:
        r = mapa["rows"][y]
        n = fim - x + 1
        assert r[x:fim+1] == atual*n, (x, y, r[x:fim+1])
        mapa["rows"][y] = r[:x] + nova*n + r[fim+1:]


def _pinguela(mapa, atual, nova):
    # A água desce da falésia e reaparece a sul das tábuas. Tanto a
    # cabeceira quanto o lago ainda pertencem ao único riacho da mata.
    r = mapa["rows"][5]
    assert r[111:114] == atual * 3
    mapa["rows"][5] = r[:111] + nova * 3 + r[114:]


def montar(mapa):
    objetos = mapa["objects"]
    for o in _floresta():
        objetos.remove(o)
    ocupados = {(o["x"]+i, o["y"]+j) for o in objetos
                for i, j in o["bloqueia"]}
    for o in _corpos():
        for i, j in o["bloqueia"]:
            x, y = o["x"]+i, o["y"]+j
            assert (x, y) not in ocupados and mapa["rows"][y][x] == "g", o["id"]
            ocupados.add((x, y))
        objetos.append(o)
    _trilha(mapa, "g", "p")
    _pinguela(mapa, "w", "p")
    assert not any((x, y) in ocupados for y, ini, fim in TRILHA
                   for x in range(ini, fim+1))
    mapa["mundo"] = compilar(mapa)


def desfazer(mapa):
    objetos = mapa["objects"]
    for o in reversed(list(_corpos())):
        assert objetos[-1] == o, o["id"]
        objetos.pop()
    _trilha(mapa, "p", "g")
    _pinguela(mapa, "p", "w")
    for o in _floresta():
        indice = next(i for i, p in enumerate(objetos)
                      if p["id"].startswith("mb_") and p["id"][-3:] > o["id"][-3:])
        objetos.insert(indice, o)
    mapa["mundo"] = compilar(mapa)
