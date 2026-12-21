"""Nomes das texturas para reconstruções em memória das plantas antigas."""
ARTES = {"celeiro": "sprites/r21_sala_feno", "estufa": "sprites/r21_viveiro_vidro"}


def converter_telas(copia, *, para_legado):
    """Converte só as duas referências de imagem. Recusa origem inesperada."""
    mudancas = {}
    for sala, atual in ARTES.items():
        antiga = f"sprites/interior_{sala}_f1"
        origem, destino = (atual, antiga) if para_legado else (antiga, atual)
        valor = copia["salas"][sala]["arte"]
        if valor != origem:
            raise ValueError(f"Arte inesperada em {sala}: {valor}")
        mudancas[sala] = destino
    for sala, destino in mudancas.items():
        copia["salas"][sala]["arte"] = destino
