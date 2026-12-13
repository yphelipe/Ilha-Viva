"""Casa das Redes. Expandir só a margem externa do espigão da MM47."""
from mundo_mm24 import compilar

# Em cada linha os limites são inclusivos. A água passa entre os bancos
# de terra ao norte e recorta uma pequena enseada na frente do galpão.
FAIXAS = {
    56: [(92, 93)],
    57: [(85, 87), (90, 94)],
    58: [(84, 96)],
    59: [(84, 94)],
    60: [(84, 93)],
    61: [(83, 95)],
    62: [(84, 97)],
    63: [(83, 96)],
    64: [(83, 94)],
    65: [(84, 86), (88, 93)],
    66: [(89, 92)],
    67: [(90, 94)],
    68: [(92, 93)],
}
# Terra batida no giro junto à fachada e no acesso à água.
TRILHAS = {
    62: [(84, 84)],
    63: [(83, 90)],
    64: [(85, 85), (87, 88)],
}
PLANTAS = {
    "pandano": [(85, 58)],
    "samambaia": [(91, 58), (92, 64)],
    "palmeira_rafia": [(93, 58)],
    "pervinca": [(90, 57), (92, 61)],
    "coqueiro": [(95, 62)],
    "hibisco": [(93, 62)],
    "ravenala": [(91, 67)],
    "arbusto": [(94, 67)],
}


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
                assert linhas[y][x] == "g" and mapa["rows"][y][x] == "w"
                linhas[y][x] = "p"
    ocupados = {(o["x"] + dx, o["y"] + dy) for o in mapa["objects"]
                for dx, dy in o["bloqueia"]}

    def colocar(nome, tipo, x, y, pegada):
        for dx, dy in pegada:
            a, b = x + dx, y + dy
            assert linhas[b][a] == "g" and (a, b) not in ocupados, nome
            ocupados.add((a, b))
        mapa["objects"].append(dict(id=nome, tipo=tipo, x=x, y=y,
                                    bloqueia=pegada, gatilhos=[]))

    # A bancada está na fachada. Apenas os três planos de profundidade
    # junto à base são sólidos. O jogador pode contornar os dois lados.
    base = [[dx, dy] for dy in range(-2, 1) for dx in range(-3, 3)]
    colocar("casa_redes", "casa_redes", 88, 62, base)
    for tipo, pontos in PLANTAS.items():
        for x, y in pontos:
            colocar(f"redes_{tipo}_{x}_{y}", tipo, x, y, [[0, 0]])
    for y in range(59, 64):
        for x in range(84, 92):
            if x in (84, 91) or y in (59, 63):
                assert linhas[y][x] in "pg" and (x, y) not in ocupados
    mapa["rows"] = ["".join(r) for r in linhas]
    mapa["mundo"] = compilar(mapa)
    assert mapa["mundo"]["agua"][65][87] == "S"
