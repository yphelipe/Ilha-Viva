"""Ajustes reversíveis de vegetação e circulação no mapa de origem."""

# id: x, y, espécie original e espécie de exposição. Os IDs persistem.
JARDINS = {
    # MM36. Volumes baixos diante das aves e na margem, com o mesmo
    # apoio e a mesma pegada física. O pomar volta a aparecer por inteiro.
    "jacaranda_q0": (20, 9, "jacaranda", "hibisco"),
    "coco_a0": (27, 11, "coqueiro", "pervinca"),
    "bambu_a0": (26, 12, "bambu", "samambaia"),
    "pandano_a0": (29, 9, "pandano", "hibisco"),
    "arv47": (13, 4, "bananeira", "arbusto"),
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
    return _passagens(saida, desfazer)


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
