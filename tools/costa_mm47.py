"""Anexa a enseada das marés ao viveiro da MM45 sem redesenhar o continente."""
from mundo_mm24 import compilar

# A ponta oeste se divide em duas passagens. Entre elas a água continua
# sob o caminho norte. Reservar mar ao sul e ao redor do espigão de pesca.
FAIXAS = {
    57: [(66, 68), (75, 76)],
    58: [(64, 69), (73, 76)],
    59: [(63, 70), (72, 76), (79, 79)],
    60: [(62, 77), (79, 81)],
    61: [(61, 76), (79, 82)],
    62: [(53, 76), (78, 83)],
    63: [(57, 82)],
    64: [(56, 79)],
    65: [(56, 69), (72, 77)],
    66: [(50, 68), (73, 77)],
    67: [(58, 68), (74, 78)],
    68: [(59, 62), (64, 69), (76, 78)],
    69: [(60, 61), (65, 70)],
    70: [(68, 69)],
}
# Norte: a pedra seca contorna o baixio e sobe para a mesa. Sul:
# ramal do viveiro até a frente da banca. A curva da feira une os dois.
TRILHAS = {
    61: [(72, 75)],
    62: [(53, 62), (66, 72)],
    63: [(61, 66), (68, 69), (75, 78)],
    64: [(61, 61), (64, 64), (68, 68)],
    65: [(58, 61), (64, 68)],
    66: [(50, 58), (60, 64)],
}
# Dois agrupamentos de dossel enquadram o baixio e a mesa. Conservar
# negativos nas curvas, na faixa de trabalho e na margem de pesca.
PLANTAS = {
    "coqueiro": [(63, 60), (79, 59), (77, 68)],
    "palmeira_rafia": [(60, 69), (82, 61)],
    "ravenala": [(67, 59), (67, 68)],
    "pandano": [(72, 60), (75, 66)],
    "bananeira": [(62, 67), (79, 61)],
    "acacia": [(70, 60)],
    "tamarindo": [(73, 65)],
    "frangipani": [(65, 60), (68, 69)],
    "hibisco": [(62, 64), (64, 67)],
    "pervinca": [(60, 64), (66, 67), (76, 59), (75, 64)],
    "arbusto": [(59, 67), (69, 58), (81, 60)],
    "samambaia": [(57, 64), (66, 58), (74, 58), (74, 67)],
}
POSTOS = {"banca_mares": (66, 64), "mesa_mares": (74, 60)}
ACESSOS = [(52, 62), (57, 62), (49, 66), (56, 66)]


def ampliar(mapa):
    assert (mapa["w"], mapa["h"]) == (128, 72)
    linhas = [list(r) for r in mapa["rows"]]
    for y, faixas in FAIXAS.items():
        for x0, x1 in faixas:
            for x in range(x0, x1 + 1):
                assert linhas[y][x] == "w" and mapa["mundo"]["agua"][y][x] == "S"
                linhas[y][x] = "g"
    for y, faixas in TRILHAS.items():
        for x0, x1 in faixas:
            for x in range(x0, x1 + 1):
                assert linhas[y][x] == "g"
                linhas[y][x] = "p"
    mapa["rows"] = ["".join(r) for r in linhas]
    ocupados = {(o["x"] + dx, o["y"] + dy) for o in mapa["objects"]
                for dx, dy in o["bloqueia"]}

    def colocar(nome, tipo, x, y):
        assert linhas[y][x] == "g" and (x, y) not in ocupados, nome
        ocupados.add((x, y))
        mapa["objects"].append(dict(id=nome, tipo=tipo, x=x, y=y, bloqueia=[[0, 0]], gatilhos=[]))

    for tipo, pontos in PLANTAS.items():
        for x, y in pontos:
            colocar(f"mares_{tipo}_{x}_{y}", tipo, x, y)
    for nome, (x, y) in POSTOS.items():
        colocar(nome, nome, x, y)
    mapa["mundo"] = compilar(mapa)
    livres = list(ACESSOS)
    livres += [(x, 62) for x in range(58, 61)]
    livres += [(x, y+1) for x, y in POSTOS.values()]
    for x, y in [(64, 63), (70, 62)]:
        livres.extend((a, b) for a in range(x-1, x+2) for b in range(y-1, y+2))
    for x, y in livres:
        assert linhas[y][x] in "pg" and (x, y) not in ocupados, (x, y)
    assert mapa["mundo"]["agua"][61][58:61] == "SSS"
