"""Alterações de pavimento reversíveis para validar o legado da MM24."""
# Preservar toda a campina x 60–78, y 21–23. O abrigo dos zebus depende da máscara de grama.
vias = {
    # MM39B. Um extremo da trilha chega à fruteira do lado do galinheiro,
    # o outro termina sob a árvore a leste. A pastagem começa em y=8.
    5:[23,24,34], 6:[24], 7:[24,25,26], 8:[26],
    12:[17], 15:[20,55], 16:[54], 17:[21,53,54],
    19:[14,15,21,22,23,31,32,39,40,42], 21:[8,9,10],
    22:[35,36,44,46,47], 23:[27], 24:[26,27], 25:[27], 26:[27],
}
recuos = {
    # A curva sobe pela fileira 9, deixando a clareira diante da roça.
    10:[11,12,13,14], 12:[19], 13:[19], 16:[18], 19:[6,7,8,9],
    20:[35,36,45,46], 21:[13,14,15,20,21,22,29,30,31,40,41],
}


def pavimentar(rows, desfazer=False):
    saida = rows.copy()
    for origem, destino, trechos in (("g","p",vias), ("p","g",recuos)):
        if desfazer:
            origem, destino = destino, origem
        for y, xs in trechos.items():
            linha = list(saida[y])
            for x in xs:
                assert not (60 <= x <= 78 and 21 <= y <= 23), ("campina do rebanho", x, y)
                assert linha[x] == origem, (x,y,origem)
                linha[x] = destino
            saida[y] = "".join(linha)
    return saida
