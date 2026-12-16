"""Lote 21 (16/12/2026): objetos acrescentados ao mapa DEPOIS da cadeia historica (rota_mudas) e desfeitos antes dela.
Mantem toda a cadeia de hashes historicos intacta: os verificadores chamam desfazer(d) primeiro e comparam com os mesmos sha256 de antes.
  - folhosas (`arvore`, arte `arvore_a` do lote 20) no campo e no pomar: a peca estava ligada no renderer mas sem nenhuma instancia no mapa.
"""
from mundo_mm24 import compilar

ARVORES = [("v21_arv0", 40, 5), ("v21_arv2", 35, 9), ("v21_arv3", 21, 14), ("v21_arv4", 25, 19), ("v21_arv6", 12, 3)]


# Missao 03B: vegetacao decorativa SEM colisao por ambiente (a arte de cada tipo ja existe no jogo, PixelLab).
# Lucia: canteiro de flores no flanco da mercearia. Teo: juncos e capim de beira d'agua. Bento: capim de patio de carga.
DECOR = [("v21_dec0", "flor2", 43, 14), ("v21_dec1", "flor", 43, 16), ("v21_dec2", "flor2", 42, 17), ("v21_dec3", "flor", 43, 13),
         ("v21_dec4", "junco", 70, 8), ("v21_dec5", "capim_alto", 61, 14), ("v21_dec6", "capim_alto", 63, 14), ("v21_dec7", "taboa", 68, 9), ("v21_dec8", "flor", 56, 12),
         ("v21_dec9", "capim_alto", 72, 13), ("v21_dec10", "capim_alto", 72, 15), ("v21_dec11", "capim_alto", 72, 17)]


# Missao 04 (circulacao): paredes invisiveis. A pegada das casas e a caixa inteira da arte; nos cantos do telhado e acima da
# fachada a caixa passa de 16 px (uma celula) do ultimo pixel visivel (medido por tools/auditar_bloqueios_m04.gd). A tinturaria tem 16 celulas assim, mas nenhuma e alcancavel (terra
# isolada atras da fachada): sem efeito no jogo, mantida para nao criar ilhotas; o auditor mostra alcance.
# Estas celulas (dx,dy a partir de x,y do objeto) deixam de bloquear; a base e as laterais visiveis continuam solidas.
APARAR = {
    # Adendo 2: a casa do Teo foi assentada no chao (arte 76 px, antes 95 sobre palafitas): a fileira -5 (acima do telhado) some, exceto a celula
    # (1,-5) sobre a chamine (4 px do ultimo pixel): ela mantem o envelope 7x7 que a planta piloto continua (data/pilotos/teo_continuo.json) exige.
    "casa_teo": ((7, 6), [(dx, -5) for dx in range(7) if dx != 1] + [(4, -4), (5, -4), (6, -4), (5, -3), (6, -3)]),
    "mercearia": ((8, 6), [(0, -5)]),
    "oficina": ((8, 6), [(0, -5)]),
}


def _caixa(cols, linhas):
    return [[dx, dy] for dx in range(cols) for dy in range(-(linhas - 1), 1)]


def _aparar(d):
    for o in d["objects"]:
        if o["id"] in APARAR:
            (cols, linhas), tirar = APARAR[o["id"]]
            assert o["bloqueia"] == _caixa(cols, linhas), o["id"]
            o["bloqueia"] = [b for b in o["bloqueia"] if tuple(b) not in set(tirar)]


def _restaurar(d):
    for o in d["objects"]:
        if o["id"] in APARAR:
            (cols, linhas), tirar = APARAR[o["id"]]
            o["bloqueia"] = _caixa(cols, linhas)


# Adendo 2 (Bento): a pilha de toras "reserva" cobria a frente esquerda da oficina junto a bancada (camada solta do renderer,
# sem colisao propria). Passa a ser objeto do layout na lateral oeste livre do lote, coluna 62 da linha 17, colada ao flanco da
# oficina: a arte (28 px, `ox` -6 no tipo reserva_lenha) fica centrada na coluna 62 e as colunas 61 e 63, corredores N-S
# da vila (circulacao_vila_tests), seguem livres; nao empilha sobre outras toras, nao cobre a fachada nem pisa no caminho. Existe so enquanto a ampliacao nao foi entregue
# (mesma regra do visual antigo, `ampliacao_pendente` em farm_sim._cond_layout): visual e colisao somem juntos, sem parede fantasma.
RESERVA = dict(id="v21_reserva_lenha", tipo="reserva_lenha", x=62, y=17, bloqueia=[[0, 0]], gatilhos=[], cond="ampliacao_pendente")


def _novos():
    return [dict(id=i, tipo="arvore", x=x, y=y, bloqueia=[[0, 0]], gatilhos=[]) for i, x, y in ARVORES] + \
           [dict(id=i, tipo=t, x=x, y=y, bloqueia=[], gatilhos=[]) for i, t, x, y in DECOR] + [dict(RESERVA)]


def montar(d):
    ocupadas = {(o["x"] + b[0], o["y"] + b[1]) for o in d["objects"] for b in o["bloqueia"]} | {(o["x"], o["y"]) for o in d["objects"]}
    for i, o in enumerate(_novos()):
        assert d["rows"][o["y"]][o["x"]] == "g" and (o["x"], o["y"]) not in ocupadas, o["id"]
        assert all((o["x"] + b[0], o["y"] + b[1]) not in ocupadas and d["rows"][o["y"] + b[1]][o["x"] + b[0]] == "g" for b in o["bloqueia"]), o["id"]
        d["objects"].insert(i, o)  # no INICIO da lista: as provas historicas desmontam o fim (pop_back) e esperam a cadeia intacta
    _aparar(d)
    d["mundo"] = compilar(d)


def desfazer(d):
    for o in _novos():
        assert d["objects"].pop(0) == o, o["id"]
    _restaurar(d)
    d["mundo"] = compilar(d)
