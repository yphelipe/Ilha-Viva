"""Ajustes reversíveis de vegetação e circulação no mapa de origem."""

# id: x, y, espécie original e espécie de exposição. Os IDs persistem.
JARDINS = {
    # MM36. Volumes baixos diante das aves e na margem, com o mesmo
    # apoio e a mesma pegada física. O pomar volta a aparecer por inteiro.
    "jacaranda_q0": (20, 9, "jacaranda", "samambaia"),
    "coco_a0": (27, 11, "coqueiro", "pervinca"),
    "bambu_a0": (26, 12, "bambu", "samambaia"),
    "pandano_a0": (29, 9, "pandano", "samambaia"),
    "arv47": (13, 4, "bananeira", "arbusto"),
    # MM39B. Só um hibisco na fachada. Manter as bases sólidas para que
    # a troca de porte não mude uma passagem, uma ave ou um pé salvo.
    "hibisco_q1": (12, 8, "hibisco", "pervinca"),
    "hibisco_q2": (2, 8, "hibisco", "samambaia"),
    "hibisco_q3": (16, 10, "hibisco", "arbusto"),
    "cafe_q0": (1, 9, "cafeeiro", "arbusto"),
    "ravenala_f0": (35, 10, "ravenala", "samambaia"),
    "ravenala_f2": (24, 12, "ravenala", "arbusto"),
    # Liberar a leitura do varal e da caixa da mercearia. O flamboyant fica
    # ao sul do caminho, fora da área que define os descansos dos zebus.
    "tamarindo_v1": (53, 15, "tamarindo", "arbusto"),
    "flamb_v1": (46, 19, "flamboyant", "pervinca"),
    "varv22": (47, 24, "bananeira", "flamboyant"),
    # Um frangipani na curva, dois cafeeiros recuados e bordadura baixa
    # ao redor do quadro. A vegetação não invade a quina da oficina.
    "frangi_v1": (58, 16, "frangipani", "pervinca"),
    "frangi_v2": (62, 18, "frangipani", "arbusto"),
    "hibisco_v3": (59, 14, "hibisco", "arbusto"),
    "hibisco_v5": (61, 15, "hibisco", "samambaia"),
    "cafe_v2": (60, 16, "cafeeiro", "arbusto"),
    "cafe_v3": (61, 16, "cafeeiro", "arbusto"),
    "banana_v2": (63, 16, "bananeira", "pervinca"),
}


def jardins(objetos, desfazer=False):
    """Valida o lote inteiro antes de devolver a lista na ordem de origem."""
    indices = {}
    for i, o in enumerate(objetos):
        chave = o["id"]
        if chave not in JARDINS:
            continue
        x, y, origem, destino = JARDINS[chave]
        if desfazer:
            origem, destino = destino, origem
        # A igualdade exata exclui cond, recurso, coleta, gatilho ou outro uso.
        assert chave not in indices and o == {
            "id": chave, "x": x, "y": y, "tipo": origem,
            "bloqueia": [[0, 0]], "gatilhos": [],
        }, ("Planta inesperada ou funcional", chave, o)
        assert not (58 <= x <= 80 and 19 <= y <= 25), ("Descanso do rebanho", chave)
        indices[chave] = (i, destino)
    assert indices.keys() == JARDINS.keys(), ("Plantas ausentes", JARDINS.keys() - indices.keys())
    saida = objetos.copy()
    for i, destino in indices.values():
        saida[i] = dict(objetos[i], tipo=destino)
    return quintal(_passagens(saida, desfazer), desfazer)


def _passagens(objetos, desfazer):
    """A foice usa o ID na origem. A pedra solta do Pedral pode ser recolhida."""
    # Executar após distribuir os recursos evita mudar o sorteio de pedras e tocos.
    sul = {f"sul_cap{i}" for i in [*range(14), *range(20, 25)]}
    pendentes = sul | {"capim_p3", "mb_pedra_199"}
    origem, destino = (25, 21) if desfazer else (21, 25)
    for i, planta in enumerate(objetos):
        chave = planta["id"]
        if chave not in pendentes:
            continue
        pendentes.remove(chave)
        if chave == "mb_pedra_199":
            # Única entrada do chão entre a acácia e o afloramento.
            pedra = dict(id=chave, tipo="pedra", x=126, y=15, bloqueia=[[0, 0]], gatilhos=[])
            coletavel = dict(pedra, cond="recurso:" + chave, recurso=dict(item="pedra", qtd=1, rebrota=0))
            assert planta == (coletavel if desfazer else pedra)
            objetos[i] = pedra if desfazer else coletavel
            continue
        assert planta["tipo"] == "capim_alto" and not planta["gatilhos"]
        assert planta["cond"] == "recurso:" + chave and planta["recurso"]["ferramenta"] == "foice"
        if chave in sul:
            assert planta["bloqueia"] == ([] if desfazer else [[0, 0]])
            objetos[i] = dict(planta, bloqueia=[[0, 0]] if desfazer else [])
        else:
            # A posição antiga ficava dentro da base sólida do galinheiro.
            assert (planta["x"], planta["y"]) == (origem, 5) and not planta["bloqueia"]
            if not desfazer:
                assert not any((o["x"], o["y"]) == (destino, 5)
                               or [destino - o["x"], 5 - o["y"]] in o["bloqueia"] for o in objetos)
            objetos[i] = dict(planta, x=destino)
    assert not pendentes, ("Objetos ausentes", pendentes)
    return objetos

# A chave da coleta e a ordem do save continuam as mesmas. As seis árvores
# têm uma rua de colheita ao centro e um recuo maior na divisa norte.
QUINTAL = {
    "pomar1": ((26,3),(27,3)), "pomar2": ((29,4),(30,4)),
    "pomar3": ((32,3),(34,4)), "pomar5": ((31,9),(32,9)),
    "capim_q2": ((9,11),(2,16)), "capim_p1": ((24,7),(23,6)),
    # MM39B. A soleira e a faixa entre a estrada e a roça ficam abertas.
    # Nas duas pontas da fachada, flores baixas acompanham as janelas.
    "flor101_2": ((6,11),(2,11)), "flor103_5": ((9,11),(6,8)),
    "flor100_1": ((16,7),(9,8)),
    # Canteiro do oitão. A flor201_4 dividia (12,5) com a flor104_0.
    "girassol_q1": ((12,3),(12,4)), "flor104_2": ((12,6),(13,5)),
    "flor201_4": ((23,17),(12,6)),
    # Recuo atrás do galinheiro e borda norte do pomar.
    "flor100_0": ((14,5),(18,2)), "flor100_2": ((13,7),(19,2)),
    "flor101_0": ((7,11),(19,1)), "flor103_2": ((9,8),(20,2)),
    "girassol_q2": ((13,5),(30,1)), "girassol_q3": ((12,7),(32,2)),
    "flor102_1": ((17,11),(32,3)), "flor102_2": ((16,11),(32,4)),
    "flor101_1": ((5,12),(31,4)),
    # Duas margens baixas sob o pomar, sem esconder o toco e a pedra.
    "flor101_3": ((8,11),(34,7)), "flor201_1": ((24,17),(36,7)),
    "flor201_3": ((25,17),(36,8)), "flor5_2": ((28,11),(35,7)),
    "flor5_1": ((25,11),(31,10)), "flor2_1": ((21,16),(32,10)),
    "flor201_5": ((22,17),(33,10)),
}


def quintal(objetos, desfazer):
    saida = []
    vistos = set()
    for o in objetos:
        chave = o["id"]
        if chave in QUINTAL:
            a, b = QUINTAL[chave]
            origem, destino = (b,a) if desfazer else (a,b)
            assert (o["x"],o["y"]) == origem and not o["gatilhos"], chave
            assert chave not in vistos
            vistos.add(chave)
            o = dict(o, x=destino[0], y=destino[1])
        saida.append(o)
    assert vistos == QUINTAL.keys()
    if not desfazer:
        # layout.gd indexa uma única flor por célula. Não permitir perda
        # silenciosa por sobreposição numa redistribuição posterior.
        ocupadas = {(o["x"] + dx, o["y"] + dy) for o in saida for dx, dy in o["bloqueia"]}
        for o in saida:
            if o["x"] < 38 and o["y"] < 18 and o["tipo"] in ("flor", "flor2", "girassol"):
                pos = (o["x"], o["y"])
                assert pos not in ocupadas, ("Flor encoberta no quintal", o["id"], pos)
                ocupadas.add(pos)
    return saida
