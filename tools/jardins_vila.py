"""Substituições reversíveis de plantas ornamentais da vila, sem mover pegadas."""

# id: x, y, espécie original e espécie de exposição. Os IDs persistem.
JARDINS = {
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
    return saida
