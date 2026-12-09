"""Gera godot/data/farm_layout.json (fazenda pequena 40x26 tiles de 16 px). Deterministico. python tools/make_layout.py
Terreno: g grama, p caminho, f canteiro lavravel, w agua. Objetos logicos (o sprite e escolhido pelo 'tipo' na cena)."""
import json, random
W, H = 40, 26
rows = [["g"] * W for _ in range(H)]
def rect(ch, x0, y0, x1, y1):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            rows[y][x] = ch
# canteiro 10x6 ao sul da casa
rect("f", 6, 12, 15, 17)
# caminhos ORGANICOS: pincel de raio variavel ao longo de polilinhas (ruido deterministico por celula); nunca encosta no canteiro (dual-grid sem fresta)
import math
def _h(x, y, k=0):
    return (((x * 73856093) ^ (y * 19349663) ^ (k * 83492791)) & 0xffff) / 65535.0
def brush(pts, r, ch="p"):
    for y in range(H):
        for x in range(W):
            if rows[y][x] in ("f", "w"):
                continue
            cx, cy = x + 0.5, y + 0.5
            for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
                dx, dy = x1 - x0, y1 - y0
                t = max(0.0, min(1.0, ((cx - x0) * dx + (cy - y0) * dy) / (dx * dx + dy * dy)))
                d = math.hypot(cx - (x0 + t * dx), cy - (y0 + t * dy))
                if d <= r * (0.82 + 0.38 * _h(x, y, 1)):
                    rows[y][x] = ch
                    break
# canteiro 10x6 ao sul da casa
rect("f", 6, 12, 15, 17)
# trilha da porta da casa: desce, curva suave para leste ate a porta do galinheiro
brush([(7.9, 7.9), (7.8, 9.6), (9.5, 10.4), (12.5, 10.0), (15.2, 9.4), (17.6, 8.8)], 1.25)
brush([(18.0, 9.0), (18.6, 11.5), (18.9, 14.5), (19.6, 17.0), (19.9, 19.0)], 0.95)     # trilha do galinheiro ate a porteira
# estrada principal leste-oeste com ondulacao suave (topo nunca acima da linha 19: a cerca fica na 18)
road = [(3.0, 19.9), (7.0, 20.5), (11.0, 20.0), (15.0, 21.1), (19.5, 20.4), (24.0, 21.4), (28.0, 20.5), (33.0, 21.2), (38.5, 20.6)]
brush(road, 1.3)
brush([(3.2, 18.2), (3.6, 20.0)], 1.2)
for x in range(W):                       # a estrada nao invade a linha da cerca
    if rows[18][x] == "p" and not (x in (19, 20) or 3 <= x <= 4 or 18 <= x <= 20):
        rows[18][x] = "g"
# suaviza: remove celulas de caminho isoladas e qualquer caminho encostado no canteiro
for _ in range(2):
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if rows[y][x] == "p":
                viz = sum(rows[y + dy][x + dx] == "p" for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                if viz <= 1:
                    rows[y][x] = "g"
for y in range(H):
    for x in range(W):
        if rows[y][x] == "p" and any(0 <= y + dy < H and 0 <= x + dx < W and rows[y + dy][x + dx] == "f" for dx in (-1, 0, 1) for dy in (-1, 0, 1)):
            rows[y][x] = "g"
# lagoa a leste: contorno irregular (elipse deformada por harmonicos), sempre uma poca so
for y in range(H):
    for x in range(W):
        ang = math.atan2((y + 0.5 - 14.5) / 3.0, (x + 0.5 - 31.5) / 4.4)
        k = 1.0 + 0.16 * math.sin(3 * ang + 0.8) + 0.11 * math.sin(5 * ang + 2.1)
        if ((x + 0.5 - 31.5) / 4.4) ** 2 + ((y + 0.5 - 14.5) / 3.0) ** 2 <= k * k:
            rows[y][x] = "w"
objects = []
def obj(i, tipo, x, y, bloqueia, gatilhos=None):
    objects.append({"id": i, "tipo": tipo, "x": x, "y": y, "bloqueia": bloqueia, "gatilhos": gatilhos or []})
# casa 128x104: sprite ocupa x 4..11, base na linha 7. Bloqueia x4..11,y2..7 (relativo ao canto x=4,y=7) exceto a soleira (7,7)(8,7) que e porta
bl = [[dx, dy] for dx in range(0, 8) for dy in range(-5, 1) if not (dy == 0 and dx in (3, 4))]
obj("casa", "casa", 4, 7, bl, [{"dx": 3, "dy": 0, "tipo": "entrar_casa"}, {"dx": 4, "dy": 0, "tipo": "entrar_casa"}])
# galinheiro G8 (90x69 px = 5,6 celulas de largura, base na linha 7): a PORTA desenhada ocupa px 14..32 da arte = celula dx=1 (MM08-B, medido); a portinhola das aves px 58..76 = dx=4.
# Pegada como a da casa: corpo inteiro (telhado+parede) bloqueado dx 0..5, dy -3..0 (a linha dy=-4 tem so 5 px de beiral), exceto a soleira da porta (1,0), que e o gatilho.
bl = [[dx, dy] for dx in range(0, 6) for dy in range(-3, 1) if not (dy == 0 and dx == 1)]
obj("galinheiro", "galinheiro", 17, 7, bl, [{"dx": 1, "dy": 0, "tipo": "galinheiro"}])
# floresta de borda com PROFUNDIDADE VARIAVEL (ruido) + clareiras, arvores soltas e bosquetes. Tronco = 1 celula; estrada leste e area da casa livres
rnd = random.Random(1207)
# ROCA DO LESTE (MM06): reserva de 5x4 canteiros a leste da trilha da porteira (fora do terreiro das galinhas), liberada por melhoria (2 degraus de 10 canteiros). Fica gramada ate la; nada nasce dentro nem na copa vizinha.
EXPANSOES = [{"id": "roca_leste_1", "nivel": 1, "rect": [22, 15, 26, 16]}, {"id": "roca_leste_2", "nivel": 2, "rect": [22, 13, 26, 14]}]
RESERVA = (22, 13, 26, 16)
def na_reserva(x, y, m=0):
    return RESERVA[0] - m <= x <= RESERVA[2] + m and RESERVA[1] - m <= y <= RESERVA[3] + m
def livre(x, y):
    if na_reserva(x, y):
        return False
    return 0 <= x < W and 0 <= y < H and rows[y][x] == "g" and not any((o["x"] + b[0], o["y"] + b[1]) == (x, y) for o in objects for b in o["bloqueia"])
tid = 0
def arvore(x, y):
    global tid
    if any(0 <= y + dy < H and 0 <= x + dx < W and rows[y + dy][x + dx] == "f" for dx in range(-3, 3) for dy in range(-3, 3)) or na_reserva(x, y, 3):
        return                      # copa nao cobre o canteiro (nem a reserva da roca do leste)
    if livre(x, y) and not any(o["tipo"] in ("arvore", "pinheiro") and abs(o["x"] - x) + abs(o["y"] - y) < 3 for o in objects):
        tipo = "pinheiro" if _h(x, y, 11) < 0.34 else "arvore"          # mata mista: um terco de coniferas (silhueta diferente)
        obj(f"arv{tid}", tipo, x, y, [[0, 0]]); tid += 1
for y in range(H):
    for x in range(W):
        d = min(y, x, W - 1 - x, H - 1 - y)                    # distancia a borda
        prof = 1.0 + 1.7 * _h(x // 3, y // 3, 7) + 0.6 * math.sin(x * 0.45 + y * 0.3)   # profundidade local da mata
        if d <= prof and _h(x, y, 3) < 0.58 - 0.12 * d:
            if 17 <= y <= 23 and x >= W - 4:                    # estrada de saida a leste
                continue
            arvore(x, y)
for (cx, cy, n) in [(27, 4, 3), (35, 7, 3), (3, 15, 2), (36, 23, 2)]:   # bosquetes
    for _ in range(n):
        arvore(cx + rnd.randrange(-2, 3), cy + rnd.randrange(-2, 3))
for (x, y) in [(25, 7), (30, 8), (37, 11), (24, 17), (13, 4), (1, 9)]:     # soltas
    arvore(x, y)
# arbustos, pedras, flores (decor): pedras e arbustos bloqueiam; flores nao
def spot():
    for _ in range(200):
        x, y = rnd.randrange(3, W - 3), rnd.randrange(3, H - 3)
        if livre(x, y) and not (3 <= x <= 22 and 1 <= y <= 18):
            return x, y
for k in range(7):
    s = spot(); obj(f"arbusto{k}", "arbusto", s[0], s[1], [[0, 0]])
for k in range(5):
    s = spot(); obj(f"pedra{k}", "pedra", s[0], s[1], [[0, 0]])
def tufos(k, cx, cy, n=None):   # buques de 3-6 flores com raio ~1.6, 2 variantes de arte misturadas
    n = n or rnd.randrange(3, 7)
    for j in range(n):
        for _ in range(14):
            x, y = cx + int(round(rnd.gauss(0, 1.1))), cy + int(round(rnd.gauss(0, 0.9)))
            if 1 <= x < W - 1 and 1 <= y < H - 1 and livre(x, y) and not any(o["x"] == x and o["y"] == y for o in objects):
                obj(f"flor{k}_{j}", "flor" if rnd.random() < 0.55 else "flor2", x, y, []); break
for k in range(9):
    s_ = spot(); tufos(k, s_[0], s_[1])
for k in range(5):   # margens: perto da casa, da trilha e da cerca
    for _ in range(60):
        x, y = rnd.randrange(3, 24), rnd.randrange(7, 12)
        if livre(x, y):
            tufos(100 + k, x, y); break
for k in range(3):   # ao longo da cerca/estrada (lado norte)
    x = rnd.randrange(8, 36)
    if livre(x, 17):
        tufos(200 + k, x, 17)
# cerca (trilho de toras) ao longo da divisa sul, linha 18, com 2 aberturas: o caminho (x 3-4) e uma porteira (x 19-20); colisao por celula
for x in range(5, 38):
    if x not in (19, 20) and not (3 <= x <= 4):
        obj(f"cerca_{x}", "cerca", x, 18, [[0, 0]])
# placa da estrada
obj("placa", "placa", 38, 18, [[0, 0]], [{"dx": 0, "dy": 0, "tipo": "catalogo"}])   # catalogo da estrada: compra aqui, entrega na manha seguinte
# COMPOSTEIRA fisica (MM11-A): ao lado do galinheiro, 2 celulas de largura (sprites/composteira_*, ~26x28 px), colide em 2x2 (tampo + corpo); o jogador usa pela fileira de baixo.
# Estados visuais vazia/ativa/pronta derivam de farm_sim.composto (save v9). Entra DEPOIS de toda a geracao aleatoria: nao desloca nenhuma arvore/flor existente.
COMP = (14, 7)
_fp = {(COMP[0] + dx, COMP[1] + dy) for dx in (0, 1) for dy in (-1, 0, 1)}
objects[:] = [o for o in objects if not ((o["x"], o["y"]) in _fp and o["tipo"] in ("flor", "flor2"))]
assert all(rows[y][x] in "gp" for (x, y) in _fp) and not any((o["x"] + b[0], o["y"] + b[1]) in _fp for o in objects for b in o["bloqueia"])
obj("composteira", "composteira", COMP[0], COMP[1], [[0, -1], [1, -1], [0, 0], [1, 0]],
    [{"dx": 0, "dy": 1, "tipo": "composteira"}, {"dx": 1, "dy": 1, "tipo": "composteira"}])
# RESERVATORIO de irrigacao (MM11-B): barril de 2 celulas ao lado do canteiro (torneira para o campo), CONDICIONAL: so existe (colisao, gatilho, desenho) apos comprar a rede de gotejo.
# Layout nao e save: o jogo decide em tempo de execucao (layout.cond_fn) -> nenhum campo novo no save v9.
RES = (16, 13)
_fp2 = {(RES[0] + dx, RES[1] + dy) for dx in (0, 1) for dy in (0, 1)}
objects[:] = [o for o in objects if not ((o["x"], o["y"]) in _fp2 and o["tipo"] in ("flor", "flor2"))]
assert all(rows[y][x] == "g" for (x, y) in _fp2) and not any((o["x"] + b[0], o["y"] + b[1]) in _fp2 for o in objects for b in o["bloqueia"])
obj("reservatorio", "reservatorio", RES[0], RES[1], [[0, 0], [1, 0]], [{"dx": 0, "dy": 1, "tipo": "reservatorio"}, {"dx": 1, "dy": 1, "tipo": "reservatorio"}])
objects[-1]["cond"] = "irrigacao"
# TABOAS da lagoa (MM11-C): juncos de margem, objeto decorativo sem colisao (como flor). Entra DEPOIS de toda a aleatoriedade e usa gerador proprio: nao desloca arvore/flor.
# Regra de composicao: so em grama que toca a agua (4-vizinhanca), em tufos de 1-3 que seguem a margem (ruido por 'trecho'), com folga entre tufos; nunca em caminho/cerca/objeto bloqueante.
_rt = random.Random(5511)
_marg = [(x, y) for y in range(H) for x in range(W) if rows[y][x] == "g" and any(0 <= y + dy < H and 0 <= x + dx < W and rows[y + dy][x + dx] == "w" for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
_ocup = {(o["x"] + b[0], o["y"] + b[1]) for o in objects for b in o["bloqueia"]}
_tab = []
for (x, y) in _marg:
    if (x, y) in _ocup or any(abs(x - a) + abs(y - b) < 3 for a, b in _tab):
        continue
    if _h(x // 2, y // 2, 61) < 0.72 and _rt.random() < 0.8:
        _tab.append((x, y))
for i, (x, y) in enumerate(_tab):
    objects[:] = [o for o in objects if not ((o["x"], o["y"]) == (x, y) and o["tipo"] in ("flor", "flor2"))]
    obj(f"taboa{i}", "taboa" if _h(x, y, 71) < 0.5 else "junco", x, y, [])
# Area de servico: caixa fora da trilha, sem mudar a geracao da decoracao.
rem_foot = {(4, 9), (5, 9)}
rem_access = {(x, y) for x in (4, 5) for y in (10, 11)}
assert all(rows[y][x] == "g" for x, y in rem_foot)
assert not any((o["x"] + b[0], o["y"] + b[1]) in rem_foot | rem_access for o in objects for b in o["bloqueia"])
assert not any((o["x"], o["y"]) in rem_foot | rem_access for o in objects)
objects.insert(2, {"id": "caixa", "tipo": "caixa", "x": 4, "y": 9, "bloqueia": [[0, 0], [1, 0]],
                   "gatilhos": [{"dx": 0, "dy": 1, "tipo": "remessa"}, {"dx": 1, "dy": 1, "tipo": "remessa"}]})
# Separar arbusto e cerca, preservando o ID.
_b = next(o for o in objects if o["id"] == "arbusto1")
assert (_b["x"], _b["y"]) == (29, 18)
assert rows[22][28] == "g"
assert not any((o["x"], o["y"]) == (28, 22) or any((o["x"] + b[0], o["y"] + b[1]) == (28, 22) for b in o["bloqueia"]) for o in objects if o is not _b)
_b["x"], _b["y"] = 28, 22
# POVOADO (MM11-6): o mapa continua a LESTE da fazenda (x 40..71), ligado pela estrada que ja saia em (39,20): ligacao 100% a pe, sem portal nem teleporte, camera e colisao continuos.
# Entra DEPOIS de toda a geracao aleatoria da fazenda (gerador proprio): nenhuma arvore/flor/objeto das celulas x<40 muda. Nada vai ao save (posicao e em px; layout nao e save).
W0 = W
W = 72
for _r in rows:
    _r.extend("g" * (W - W0))
def _via(x0, x1, y0, y1):
    for yy in range(y0, y1 + 1):
        for xx in range(x0, x1 + 1):
            rows[yy][xx] = "p"
_via(40, 51, 20, 21)            # estrada (continua a que saia da fazenda)
_via(53, 61, 18, 22)            # praca (9x5, com mobiliario: caixotes, barris e quadro de avisos)
_via(49, 50, 17, 19)            # trilha ate a porta da mercearia (porta desenhada em dx 5..6)
_via(56, 59, 13, 13)            # quintal da casa do Teo
_via(57, 58, 14, 17)            # trilha da porta do Teo ate a praca
rv = random.Random(7712)
def _casa_povo(i, tipo, x0, y0, cols, linhas, gat=None):
    """MM12-1: construcoes do povoado com arte PROPRIA (mercearia 122x94 = 8x6 celulas, casa do Teo 88x76 = 6x5). Pegada = todas as celulas da caixa da arte."""
    bl_ = [[dx, dy] for dx in range(0, cols) for dy in range(-(linhas - 1), 1)]
    obj(i, tipo, x0, y0, bl_, gat or [])
_casa_povo("mercearia", "mercearia", 44, 16, 8, 6, [{"dx": 5, "dy": 1, "tipo": "sala:mercearia"}, {"dx": 6, "dy": 1, "tipo": "sala:mercearia"}])    # porta da mercearia (arte propria, porta desenhada em dx 5..6): entra na sala; o balcao com o catalogo fica DENTRO
_casa_povo("casa_teo", "casa_teo", 56, 12, 6, 5)                                                                                       # casa do Teo: porta em dx=1 (entrada = celula 57,13)
obj("placa_povoado", "placa", 41, 19, [[0, 0]])
obj("placa_mercearia", "placa", 52, 17, [[0, 0]])                # indica a mercearia ao lado da trilha da porta (nao tapa a vitrine)
# mobiliario da praca (arte original ja existente: caixa_a e o barril do reservatorio; sem arte nova)
obj("vcaixote1", "caixote", 54, 18, [[0, 0], [1, 0]])
obj("vbarril1", "barril", 57, 18, [[0, 0], [1, 0]])
obj("vquadro", "placa", 60, 18, [[0, 0]])
obj("vcaixote2", "caixote", 55, 22, [[0, 0], [1, 0]])
obj("vbarril2", "barril", 59, 22, [[0, 0], [1, 0]])                                                                                                      # placa de boas-vindas, sem gatilho
def _livre_v(x, y):
    if not (40 <= x < W and 0 <= y < H) or rows[y][x] != "g":
        return False
    if any(rows[y + dy][x + dx] == "p" for dx in (-1, 0, 1) for dy in (-1, 0, 1) if 0 <= y + dy < H and 0 <= x + dx < W):
        return False
    return not any((o["x"] + b[0], o["y"] + b[1]) == (x, y) for o in objects for b in o["bloqueia"])
vt = 0
def _arv_v(x, y):
    global vt
    perto_via = any(rows[y + dy][x + dx] == "p" for dx in range(-2, 3) for dy in range(-2, 3) if 0 <= y + dy < H and 0 <= x + dx < W)
    perto_obj = any(o["tipo"] in ("caixote", "barril", "placa", "mercearia", "casa_teo") and abs(o["x"] - x) <= 3 and abs(o["y"] - y) <= 2 for o in objects)
    if _livre_v(x, y) and not perto_via and not perto_obj and not any(o["tipo"] in ("arvore", "pinheiro") and abs(o["x"] - x) + abs(o["y"] - y) < 3 for o in objects):
        obj(f"varv{vt}", "pinheiro" if rv.random() < 0.34 else "arvore", x, y, [[0, 0]]); vt += 1
for yy in range(H):
    for xx in range(40, W):
        d_ = min(yy, xx - 40 if xx < 44 else 99, W - 1 - xx, H - 1 - yy)
        prof_ = 1.0 + 1.6 * rv.random() + 0.5 * math.sin(xx * 0.5 + yy * 0.3)
        if d_ <= prof_ and rv.random() < 0.58 - 0.12 * d_:
            if 17 <= yy <= 23 and xx <= 43:
                continue
            _arv_v(xx, yy)
for (cx, cy, n) in [(68, 6, 3), (66, 20, 3), (50, 4, 3), (49, 24, 2), (70, 14, 2)]:
    for _ in range(n):
        _arv_v(cx + rv.randrange(-2, 3), cy + rv.randrange(-2, 3))
for k in range(5):
    for _ in range(40):
        x, y = rv.randrange(41, W - 2), rv.randrange(3, H - 3)
        if _livre_v(x, y) and not any(abs(o["x"] - x) + abs(o["y"] - y) < 3 and o["tipo"] in ("arbusto",) for o in objects):
            obj(f"varb{k}", "arbusto", x, y, [[0, 0]]); break
for k in range(8):
    cx, cy = rv.randrange(42, W - 3), rv.randrange(3, H - 3)
    for j in range(rv.randrange(3, 6)):
        x, y = cx + int(round(rv.gauss(0, 1.1))), cy + int(round(rv.gauss(0, 0.9)))
        if _livre_v(x, y) and not any(o["x"] == x and o["y"] == y for o in objects):
            obj(f"vflor{k}_{j}", "flor" if rv.random() < 0.55 else "flor2", x, y, [])
# interior da casa: sala 16x12 celulas = arte sprites/interior_casa_d (256x192 px, 1:1). Bloqueios MEDIDOS sobre a arte (px/16):
# parede de fundo = linhas 0-3; piso = linhas 4-10, colunas 1-14; linha 11 = soleira, so colunas 7-9 (sob o capacho): saida pela porta.
# cama (1-5, 4-5) | balde (10-11, 4) | fogao (12-13, 4-5) | mesa lateral (1-2, 6-9) | banquinhos (3-4, 7-9) | caixa de pedra (13-14, 8-10)
def _bl(x0, y0, x1, y1):
    return [[x, y] for y in range(y0, y1 + 1) for x in range(x0, x1 + 1)]
_rows = ["#" * 16] * 4 + ["#" + "f" * 14 + "#"] * 7 + ["#" * 7 + "fff" + "#" * 6]
interior = {"w": 16, "h": 12, "rows": _rows,
            "objetos": [{"id": "cama", "tipo": "cama", "x": 0, "y": 0, "bloqueia": _bl(1, 4, 5, 5)},
                        {"id": "balde", "tipo": "balde", "x": 0, "y": 0, "bloqueia": _bl(10, 4, 11, 4)},
                        {"id": "fogao", "tipo": "fogao", "x": 0, "y": 0, "bloqueia": _bl(12, 4, 13, 5)},
                        {"id": "mesa", "tipo": "mesa", "x": 0, "y": 0, "bloqueia": _bl(1, 6, 2, 9)},
                        {"id": "bancos", "tipo": "bancos", "x": 0, "y": 0, "bloqueia": _bl(3, 7, 4, 9)},
                        {"id": "caixa_pedra", "tipo": "caixa_pedra", "x": 0, "y": 0, "bloqueia": _bl(13, 8, 14, 10)}],
            "cama": _bl(1, 4, 5, 5), "cama_pe": [3, 6],
            "saida": [[7, 11], [8, 11], [9, 11]], "spawn": [8, 9], "fogao": [[12, 5], [13, 5]]}
# MM12-1: sala da mercearia = arte sprites/interior_mercearia_f1 (256x192, 1:1), implantacao medida sobre a arte (grade de 16 px):
# balcao (linha 6, colunas 1-14: o vao nas pontas e vedado por colisao, o lojista fica atras), pilha/saco (14,4), sacos (1,9-10), barris (13-14, 8-10); saida pelo tapete (7-9, 11).
_rows2 = ["#" * 16] * 4 + ["#" + "f" * 14 + "#"] * 7 + ["#" * 7 + "fff" + "#" * 6]
salas = {"mercearia": {"nome": "Mercearia", "w": 16, "h": 12, "rows": _rows2, "arte": "sprites/interior_mercearia_f1",
         "objetos": [{"id": "balcao", "tipo": "balcao", "x": 0, "y": 0, "bloqueia": _bl(1, 6, 14, 6) + _bl(1, 4, 14, 5)},
                     {"id": "saco_alto", "tipo": "saco", "x": 0, "y": 0, "bloqueia": _bl(14, 4, 14, 4)},
                     {"id": "sacos", "tipo": "saco", "x": 0, "y": 0, "bloqueia": _bl(1, 9, 1, 10)},
                     {"id": "barris", "tipo": "barril", "x": 0, "y": 0, "bloqueia": _bl(13, 8, 14, 10)}],
         "balcao": _bl(2, 6, 2, 6) + _bl(6, 6, 13, 6), "conversar": _bl(3, 6, 5, 6), "atendente": {"id": "lucia", "cell": [4, 5]}, "saida": [[7, 11], [8, 11], [9, 11]], "spawn": [8, 10], "fora": [50, 18], "abre": 480, "fecha": 1200}}
spawn = [7, 9]          # enquadra a casa inteira, a trilha e o canteiro na primeira tela
out = {"schema": 1, "w": W, "h": H, "rows": ["".join(r) for r in rows], "objects": objects, "spawn": spawn, "interior": interior, "salas": salas, "expansoes": EXPANSOES}
json.dump(out, open("godot/data/farm_layout.json", "w"), separators=(",", ":"))
print("layout", W, H, len(objects), "objetos")
