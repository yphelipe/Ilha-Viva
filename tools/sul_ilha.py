"""Trilhas da ilha. Terra nova só na ponta, tabuleiro útil e entrada do farol.

O traçado do Vale aproveita os caminhos herdados e deixa livre a passagem
entre os lotes e a Fonte. O canal da Foz e cada ilha existente ficam intactos.
"""
from mundo_mm24 import compilar

# (linha, primeira coluna, andar). O tabuleiro não cria terreno cultivável.
PONTA = (
    (58, 123, "gggg"),
    (59, 122, "ggggg"),
    (60, 122, "ggggg"),
    (61, 122, "gppgg"),
    (62, 122, "pppg"),
    (63, 121, "gpppg"),
    (64, 122, "ppp"),
    (65, 122, "ppp"),
    (66, 122, "ppp"),
)
VALE = ((23, 37), (24, 40), (16, 43), (17, 43), (23, 51))
# Passagem da ponta antiga à torre, sem deslocar o bosque.
ALAMEDA = ((114,60),(115,60),(115,61),(116,61),(116,62),
           (117,62),(118,62),(119,62),(120,62),(121,62))


def _corpos():
    # O vão em (20,37) conserva a saída das duas células entre os troncos e o pasto.
    return [
        dict(id="farol_1712", tipo="farol_1712", x=124, y=60,
             bloqueia=[[i, j] for i in (-1, 0, 1) for j in (-1, 0)],
             gatilhos=[dict(dx=0, dy=1, tipo="sala:farol")]),
        *[dict(id="cerca_vale_"+lado, tipo="cerca_vale_1712", x=x, y=37,
               bloqueia=[[-1, 0], [0, 0], [1, 0]], gatilhos=[])
          for lado, x in (("poente", 18), ("leste", 28))],
    ]


def _piso(mapa, volta=False):
    def gravar(x, y, antes, novo):
        if volta:
            antes, novo = novo, antes
        r = mapa["rows"][y]
        assert r[x:x+len(antes)] == antes, (x, y, r, antes)
        mapa["rows"][y] = r[:x] + novo + r[x+len(antes):]
    for y, x, faixa in PONTA:
        gravar(x, y, "w"*len(faixa), faixa)
    for x, y in VALE + ALAMEDA:
        gravar(x, y, "g", "p")


def montar(mapa):
    ocupados = {(o["x"]+i, o["y"]+j) for o in mapa["objects"]
                for i, j in o["bloqueia"]}
    for o in _corpos():
        for i, j in o["bloqueia"]:
            assert (o["x"]+i, o["y"]+j) not in ocupados, o["id"]
    _piso(mapa)
    mapa["objects"].extend(_corpos())
    mapa["mundo"] = compilar(mapa)
    assert mapa["mundo"]["agua"][67][123] == "S"


def desfazer(mapa):
    for o in reversed(_corpos()):
        assert mapa["objects"][-1] == o, o["id"]
        mapa["objects"].pop()
    _piso(mapa, volta=True)
    mapa["mundo"] = compilar(mapa)
