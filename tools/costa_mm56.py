"""MM56 | Ponta da Costa. Expansao deterministica do layout anterior.

Somente agua preexistente e convertida em trilhas/grama; todos os objetos
anteriores permanecem no mesmo indice e nas mesmas coordenadas.
A nova camada faz parte do gerador oficial e e validada pelo CI.
"""
import json

# [linha, coluna inicial, caracteres finais]. Cada caractere substitui agua.
FAIXAS = json.loads(r'''[[52,104,"gggggggggg"],[53,102,"gggggggggggggg"],[54,100,"gggggggggggggggggg"],[55,99,"gggggggggggggggggggg"],[56,98,"gggggggggggppgggggggg"],[57,97,"ggggggggggggppggggggggg"],[58,97,"ggggggggggggppgggggggggg"],[59,95,"ggggggggggggggppgggggggggg"],[60,94,"ppppppppppppppppppppgggggggg"],[61,96,"gggggggggggggppggggggggggg"],[62,98,"gggggggggggppggggggggggg"],[63,97,"ggggggggggggppgggggggggg"],[64,98,"gggggggggggppggggggggg"],[65,100,"gggggggppppppggggg"],[66,102,"gggggggggggggg"],[67,105,"gggggggggg"]]''')
NOVOS_OBJETOS = json.loads(r'''[{"id":"pc_placa_ponta","tipo":"placa","x":103,"y":61,"bloqueia":[[0,0]],"gatilhos":[{"dx":0,"dy":0,"tipo":"ler","texto":"Ponta da Costa. Mirante ao norte; bosque ao sul. A coleta se renova com o passar dos dias."}]},{"id":"pc_placa_mirante","tipo":"placa","x":110,"y":55,"bloqueia":[[0,0]],"gatilhos":[{"dx":0,"dy":0,"tipo":"ler","texto":"Mirante da maré. Consulte os pesqueiros e alterne os locais de pesca."}]},{"id":"pc_placa_bosque","tipo":"placa","x":112,"y":66,"bloqueia":[[0,0]],"gatilhos":[{"dx":0,"dy":0,"tipo":"ler","texto":"Bosque da ponta. Galhos e plantas retornam em ritmos diferentes."}]},{"id":"pc_aloe_1","tipo":"aloe","x":105,"y":54,"bloqueia":[[0,0]],"gatilhos":[],"recurso":{"item":"aloe","qtd":1,"rebrota":7},"cond":"recurso:pc_aloe_1"},{"id":"pc_aloe_2","tipo":"aloe","x":117,"y":58,"bloqueia":[[0,0]],"gatilhos":[],"recurso":{"item":"aloe","qtd":1,"rebrota":7},"cond":"recurso:pc_aloe_2"},{"id":"pc_aloe_3","tipo":"aloe","x":115,"y":64,"bloqueia":[[0,0]],"gatilhos":[],"recurso":{"item":"aloe","qtd":1,"rebrota":7},"cond":"recurso:pc_aloe_3"},{"id":"pc_aloe_4","tipo":"aloe","x":104,"y":63,"bloqueia":[[0,0]],"gatilhos":[],"recurso":{"item":"aloe","qtd":1,"rebrota":7},"cond":"recurso:pc_aloe_4"},{"id":"pc_galhada_1","tipo":"galhada","x":115,"y":55,"bloqueia":[[0,0]],"gatilhos":[],"recurso":{"item":"madeira","qtd":2,"rebrota":5},"cond":"recurso:pc_galhada_1"},{"id":"pc_galhada_2","tipo":"galhada","x":117,"y":61,"bloqueia":[[0,0]],"gatilhos":[],"recurso":{"item":"madeira","qtd":2,"rebrota":5},"cond":"recurso:pc_galhada_2"},{"id":"pc_galhada_3","tipo":"galhada","x":104,"y":66,"bloqueia":[[0,0]],"gatilhos":[],"recurso":{"item":"madeira","qtd":2,"rebrota":5},"cond":"recurso:pc_galhada_3"},{"id":"pc_capim_alto_1","tipo":"capim_alto","x":108,"y":62,"bloqueia":[],"gatilhos":[],"recurso":{"item":"racao","qtd":1,"rebrota":6,"ferramenta":"foice"},"cond":"recurso:pc_capim_alto_1"},{"id":"pc_capim_alto_2","tipo":"capim_alto","x":114,"y":57,"bloqueia":[],"gatilhos":[],"recurso":{"item":"racao","qtd":1,"rebrota":6,"ferramenta":"foice"},"cond":"recurso:pc_capim_alto_2"},{"id":"pc_coqueiro_1","tipo":"coqueiro","x":107,"y":53,"bloqueia":[[0,0]],"gatilhos":[]},{"id":"pc_coqueiro_2","tipo":"coqueiro","x":118,"y":59,"bloqueia":[[0,0]],"gatilhos":[]},{"id":"pc_frangipani_1","tipo":"frangipani","x":109,"y":67,"bloqueia":[[0,0]],"gatilhos":[]},{"id":"pc_frangipani_2","tipo":"frangipani","x":114,"y":66,"bloqueia":[[0,0]],"gatilhos":[]},{"id":"pc_pervinca_1","tipo":"pervinca","x":103,"y":56,"bloqueia":[[0,0]],"gatilhos":[]},{"id":"pc_pervinca_2","tipo":"pervinca","x":119,"y":61,"bloqueia":[[0,0]],"gatilhos":[]}]''')


def ampliar(mapa):
    assert (mapa["w"], mapa["h"]) == (128, 72), "MM56 exige o mapa completo"
    assert len(mapa["objects"]) == 943, "MM56 nao pode deslocar os objetos anteriores"
    assert mapa["objects"][-1]["id"] == "triagem_pomar"
    alteradas = 0
    for y, x, faixa in FAIXAS:
        antiga = mapa["rows"][y]
        assert antiga[x:x + len(faixa)] == "w" * len(faixa), (y, x)
        mapa["rows"][y] = antiga[:x] + faixa + antiga[x + len(faixa):]
        alteradas += len(faixa)
    assert alteradas == 322 and len(NOVOS_OBJETOS) == 18
    ids = {o["id"] for o in mapa["objects"]}
    assert all(o["id"] not in ids for o in NOVOS_OBJETOS)
    mapa["objects"].extend(json.loads(json.dumps(NOVOS_OBJETOS)))
    # Gerar as mascaras, destinos e regioes com a mesma regra do jogo.
    from mundo_mm24 import compilar
    mapa["mundo"] = compilar(mapa)
    assert len(mapa["mundo"]["destinos"]) == 32
    return mapa
