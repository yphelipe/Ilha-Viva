"""Cabo das Flores. Substitui somente mar a nordeste da Ponta."""
# y, início da margem, g de vegetação e p de trilha
FAIXAS = [
    (38, 113, "ggggg"),
    (39, 111, "gggggggg"),
    (40, 109, "ggggggggggggg"),
    (41, 108, "gggggggggggggggg"),
    (42, 108, "ggggpppgggggggggg"),
    (43, 109, "gggggpppggggggggg"),
    (44, 110, "gggggggpppggggggg"),
    (45, 111, "ggggggggppgggggg"),
    (46, 113, "ggggggggppggg"),
    (47, 114, "gggggggppggg"),
    (48, 114, "ggggggppggg"),
    (49, 116, "ggggppgg"),
    (50, 118, "gggppg"),
    (51, 120, "gppg"),
    (52, 120, "gppgg"),
    (53, 119, "ggppgg"),
    (54, 119, "gppgg"),
    (55, 119, "gppg"),
    (56, 119, "ppgg"),
    (57, 120, "gg"),
]
# Orla de dunas, enseada abrigada e capão de floradas.
GRUPOS = {
    "hibisco": [(120,47),(112,41)],
    "duna": [(122,56),(124,53),(119,50),(124,48),(114,46)],
    "salina": [(120,52),(123,50),(116,48),(125,45),(111,44)],
    "pandano": [(123,53),(118,49),(124,46)],
    "frangipani": [(116,40),(109,42),(118,46)],
    "pervinca": [(111,41),(113,43),(117,41),(119,47),(123,43),(113,39)],
    "flamboyant": [(111,40),(121,41)],
    "acacia": [(115,44),(119,40)],
    "ravenala": [(123,42),(115,39)],
    "samambaia": [(110,40),(122,42),(116,45),(109,43)],
}


def ampliar(d):
    for y,x,faixa in FAIXAS:
        linha = d["rows"][y]
        assert linha[x:x+len(faixa)] == 'w'*len(faixa)
        d["rows"][y] = linha[:x]+faixa+linha[x+len(faixa):]
    for tipo, pontos in GRUPOS.items():
        for x,y in pontos:
            assert d["rows"][y][x] == 'g', (x,y)
            d["objects"].append(dict(id=f"cabo_{tipo}_{x}_{y}", tipo=tipo, x=x, y=y,
                                     bloqueia=[] if tipo in ("salina","duna") else [[0,0]], gatilhos=[]))
    from tinturaria import montar
    montar(d)
    from mundo_mm24 import compilar
    d["mundo"] = compilar(d)
