"""Faixas do viveiro, depois das expansões do continente. Uso por make_layout.py."""
from mundo_mm24 import compilar

# A enseada setentrional drena sob a passagem alta. A reentrância do sul
# separa a ponta dos coqueiros da faixa de cultivo, com circulação na praia.
FAIXAS = {
    56: [(24, 24), (36, 38)],
    57: [(22, 25), (34, 40)],
    58: [(18, 27), (33, 43)],
    59: [(17, 28), (31, 43), (46, 48)],
    60: [(15, 49)],
    61: [(13, 51)],
    62: [(12, 16), (19, 52)],
    63: [(12, 14), (20, 53)],
    64: [(18, 43), (46, 52)],
    65: [(16, 41), (47, 50)],
    66: [(16, 40), (48, 49)],
    67: [(17, 21), (23, 41)],
    68: [(24, 29), (32, 43)],
    69: [(25, 27), (35, 39), (42, 43)],
    70: [(36, 37)],
}
# Faixas pisadas. O ponto de entrega e o canteiro deixam o caminho à frente.
TRILHAS = {
    56: [(24, 24), (37, 37)],
    57: [(24, 24), (37, 37)],
    58: [(23, 24), (36, 37)],
    59: [(23, 23), (35, 36)],
    60: [(23, 23), (35, 36)],
    61: [(23, 24), (34, 35)],
    62: [(24, 24), (34, 34)],
    63: [(24, 24), (34, 35)],
    64: [(24, 25), (30, 31), (35, 35)],
    65: [(25, 35)],
    66: [(28, 29), (32, 33)],
}
# As duas pontas preservam o vão de retorno na beira d'água.
PLANTAS = {
    "coqueiro": [(15, 61), (43, 60), (50, 63)],
    "pandano": [(13, 62), (40, 65)],
    "samambaia": [(20, 60), (26, 59), (40, 64), (34, 68)],
    "palmeira_rafia": [(21, 59), (46, 61)],
    "ravenala": [(17, 66), (39, 59)],
    "hibisco": [(21, 64), (32, 62)],
    "mangueira": [(25, 62)],
    "cafeeiro": [(22, 62), (31, 61)],
    "pervinca": [(19, 66), (29, 62), (41, 60), (48, 62)],
    "tamarindo": [(38, 67)],
    "bananeira": [(40, 67), (47, 63)],
    "frangipani": [(24, 67)],
    "acacia": [(37, 62)],
    "arbusto": [(17, 60), (27, 68), (36, 69), (45, 62)],
}
POSTOS = {"viveiro_canteiro": (27, 64), "viveiro_entregas": (33, 64)}


def ampliar(mapa):
    assert (mapa["w"], mapa["h"]) == (128, 56)
    linhas = [list(r) for r in mapa["rows"]]
    for x, inicio in [(24, 54), (37, 52)]:
        for y in range(inicio, 56):
            assert linhas[y][x] == "w"
            linhas[y][x] = "p"
    for y in range(56, 72):
        linha = ["w"] * mapa["w"]
        for x0, x1 in FAIXAS.get(y, []):
            for x in range(x0, x1 + 1):
                linha[x] = "g"
        for x0, x1 in TRILHAS.get(y, []):
            for x in range(x0, x1 + 1):
                assert linha[x] == "g"
                linha[x] = "p"
        linhas.append(linha)
    mapa["rows"] = ["".join(r) for r in linhas]
    mapa["h"] = len(linhas)
    locais = set()

    def colocar(nome, tipo, x, y):
        assert linhas[y][x] == "g" and (x, y) not in locais, nome
        locais.add((x, y))
        mapa["objects"].append(dict(id=nome, tipo=tipo, x=x, y=y, bloqueia=[[0, 0]], gatilhos=[]))

    for tipo, pontos in PLANTAS.items():
        for x, y in pontos:
            colocar(f"viveiro_{tipo}_{x}_{y}", tipo, x, y)
    for nome, (x, y) in POSTOS.items():
        colocar(nome, nome, x, y)
    mapa["mundo"] = compilar(mapa)
