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
# 15/12/2026 Casa das Poedeiras PixelLab pro-flash (92x67, empena frontal, ox=2): pegada medida por pixels (base 128, topo 61):
# dy=-4 tem 20 e 12 px (<8 %: livre); dy=-3 so dx 1..4 (39 %, 94 %, 89 %, 32 %); dx 0 e 5 tem 0 px (livres); dy=-2..0 dx 0..5 (>=56 %). Soleira da porta (1,0).
bl = [[dx, dy] for dx in range(0, 6) for dy in range(-3, 1) if not (dy == 0 and dx == 1) and not (dy == -3 and dx in (0, 5))]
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
# --- POVOADO v2 (MM12-ID): reorganizacao ESTRUTURAL. Principio: a vida do povoado gira em torno da PRACA (centro), a estrada da fazenda entra por ela, e cada lote fica
# ligado a ela por uma trilha propria e com FUNCAO: mercearia a noroeste (fachada para a praca), casa do Teo (pescador) no NORTE junto a LAGOA DO POVOADO (ele pesca da porta do galpao),
# oficina do Bento a LESTE (patio de lenha, estrada de carga), cabana abandonada a noroeste (fora do circuito, natureza retomando). Terreno: g/p/w; construcao nunca sobre 'p'/'w'.
brush([(38.5, 20.6), (42.0, 21.3), (46.0, 21.9), (50.0, 21.2), (53.5, 20.3)], 1.3)        # estrada da fazenda: onda suave ate a praca
for yy in range(H):                                                                        # praca ORGANICA (elipse deformada), nao um retangulo
    for xx in range(40, W):
        ang_ = math.atan2((yy + 0.5 - 20.2) / 3.0, (xx + 0.5 - 57.5) / 4.7)
        k_ = 1.0 + 0.10 * math.sin(3 * ang_ + 0.4) + 0.07 * math.sin(5 * ang_ + 1.3)
        if ((xx + 0.5 - 57.5) / 4.7) ** 2 + ((yy + 0.5 - 20.2) / 3.0) ** 2 <= k_ * k_:
            rows[yy][xx] = "p"
for yy in range(H):                                                                        # lagoa do povoado (nordeste): fonte de pesca do Teo e habitat de juncos
    for xx in range(40, W):
        ang_ = math.atan2((yy + 0.5 - 5.6) / 3.6, (xx + 0.5 - 68.3) / 3.2)
        k_ = 1.0 + 0.13 * math.sin(3 * ang_ + 0.5) + 0.09 * math.sin(5 * ang_ + 2.0)
        if ((xx + 0.5 - 68.3) / 3.2) ** 2 + ((yy + 0.5 - 5.6) / 3.6) ** 2 <= k_ * k_:
            rows[yy][xx] = "w"
brush([(57.4, 17.6), (57.0, 15.4), (58.4, 13.4), (60.2, 12.2)], 0.95)                       # praca -> porta do Teo
brush([(58.6, 12.4), (63.4, 12.0), (65.0, 11.0), (65.4, 10.0)], 0.8)                        # quintal do Teo -> margem da lagoa (galpao de redes)
brush([(49.8, 17.4), (49.8, 19.2), (50.6, 20.8)], 0.95)                                    # porta da mercearia -> estrada
brush([(61.3, 20.2), (64.5, 19.7), (68.0, 19.2), (69.6, 18.7)], 1.0)                        # praca -> porta da oficina (estrada de carga)
rv = random.Random(7712)
def _casa_povo(i, tipo, x0, y0, cols, linhas, gat=None):
    """Construcoes do povoado com arte PROPRIA. Pegada = todas as celulas da caixa da arte; as portas desenhadas ficam DENTRO da pegada e o gatilho `sala:` fica na celula logo abaixo."""
    bl_ = [[dx, dy] for dx in range(0, cols) for dy in range(-(linhas - 1), 1)]
    for dx in range(0, cols):
        for dy in range(-(linhas - 1), 1):
            if 0 <= y0 + dy < H and x0 + dx < W:
                rows[y0 + dy][x0 + dx] = "g"
    obj(i, tipo, x0, y0, bl_, gat or [])
def _ler(i, tipo, x, y, bl, texto, dx=0):
    """Objeto de cenario com micro-historia: o jogador observa de frente (gatilho 'ler' na celula bloqueada)."""
    obj(i, tipo, x, y, bl, [{"dx": dx, "dy": 0, "tipo": "ler", "texto": texto}])
_casa_povo("mercearia", "mercearia", 44, 16, 8, 6, [{"dx": 5, "dy": 1, "tipo": "sala:mercearia"}, {"dx": 6, "dy": 1, "tipo": "sala:mercearia"}])    # Lucia: comercio, fachada para a praca (toldo, vitrine)
_casa_povo("casa_teo", "casa_teo", 58, 10, 7, 6, [{"dx": 2, "dy": 1, "tipo": "sala:teo"}])                                                    # Teo: empena de ardosia + galpao de redes voltado para a lagoa; porta em dx=2
_casa_povo("oficina", "oficina", 64, 17, 8, 6, [{"dx": 5, "dy": 1, "tipo": "sala:oficina"}, {"dx": 6, "dy": 1, "tipo": "sala:oficina"}])      # Bento: uma agua, vao aberto da bancada; porta do escritorio em dx 5..6
_casa_povo("ruina", "ruina", 43, 8, 6, 5, [])                                                                                              # cabana abandonada (gancho de restauracao); sem entrada
objects[-1]["gatilhos"] = [{"dx": 3, "dy": 0, "tipo": "ler", "texto": "Cabana abandonada: o telhado cedeu, a lareira ainda e de pedra."}, {"dx": 4, "dy": 0, "tipo": "ler", "texto": "Cabana abandonada: o telhado cedeu, a lareira ainda e de pedra."}]
obj("placa_povoado", "placa", 41, 19, [[0, 0]])
obj("placa_mercearia", "placa", 51, 19, [[0, 0]])                                          # ao lado da trilha da porta da mercearia
# PRACA: barraca (noroeste), poco (centro), quadro (nordeste), banco (sul). Sem retangulo de mobiliario: cada peca tem funcao e texto.
_ler("vmesa", "mesa_feira", 53, 18, [[0, 0], [1, 0], [2, 0]], "Barraca da praca: dia de feira, cada morador monta a sua.", 1)
_ler("vpoco", "poco", 56, 19, [[0, -1], [1, -1], [0, 0], [1, 0]], "Poco da praca: agua fria e doce. A corda e nova, o balde nao.")
# MM13-S: o poco fornece agua ao regador; observacao continua com outras ferramentas.
objects[-1]["gatilhos"][0]["servico"] = "agua"
objects[-1]["gatilhos"].append(dict(objects[-1]["gatilhos"][0], dx=1))
_ler("vquadro", "placa", 60, 18, [[0, 0]], "Quadro: encomendas na oficina, feira de estacao na praca.")
objects[-1]["gatilhos"][0]["servico"] = "agenda"
_ler("vbanco1", "banco", 53, 22, [[0, 0], [1, 0]], "Banco gasto no meio: Teo almoca aqui em silencio.")
# MERCEARIA (comercio): caixotes de produto e banco de prosa diante da vitrine
_ler("vcaixote1", "caixote", 44, 17, [[0, 0], [1, 0]], "Caixotes da Lucia: 'so um por freguês', diz o bilhete.")
_ler("vbanco2", "banco", 51, 17, [[0, 0], [1, 0]], "Banco da porta: freguês cansado, prosa garantida.")
# QUINTAL DO TEO (pescador, tímido): peixe secando, barco encalhado, juncos na margem. Tudo ligado ao oficio e a lagoa.
_ler("vrack", "rack_peixe", 54, 8, [[0, 0], [1, 0], [2, 0]], "Peixe secando: Teo salga so o que sobrou da feira.", 1)
_ler("vbarco", "barco", 66, 10, [[0, 0], [1, 0], [2, 0]], "Barco remendado: mais tabua nova que casco velho.", 1)
# OFICINA (Bento, marceneiro): patio de lenha de pinho e barris de resina
_ler("vlenha1", "lenha", 62, 16, [[0, 0], [1, 0]], "Lenha de pinho para o fogareiro. Cheiro de resina.")
_ler("vcaixote2", "caixote", 62, 17, [[0, 0], [1, 0]], "Tabuas serradas aguardando a encomenda do telhado.")
_ler("vbarril3", "barril", 69, 21, [[0, 0], [1, 0]], "Barril de resina de pinheiro: a cola da oficina.")
_ler("vlenha2", "lenha", 66, 21, [[0, 0], [1, 0]], "Lenha cortada por tamanho; Bento nao mistura.")
# Varal da Lucia (mora sobre a mercearia): toalhas de balcao e aventais, na lateral leste da loja
_ler("vvaral", "varal", 52, 13, [[0, 0], [1, 0], [2, 0]], "Aventais e toalhas de balcao da Lucia, sempre limpos.", 1)
# CABANA ABANDONADA: cerca caida, arbustos e pedras retomando o terreno
_ler("vcerca", "cerca_quebrada", 43, 9, [[0, 0], [1, 0], [2, 0]], "Cerca caida: ninguem repoe tabua aqui ha anos.", 2)
obj("vruarb1", "arbusto", 42, 9, [[0, 0]]); obj("vruarb2", "arbusto", 49, 9, [[0, 0]]); obj("vruped", "pedra", 42, 10, [[0, 0]])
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
    perto_obj = any(o["tipo"] in ("caixote", "barril", "placa", "mercearia", "casa_teo", "oficina", "ruina", "poco", "mesa_feira", "banco", "lenha", "rack_peixe", "barco", "cerca_quebrada") and abs(o["x"] - x) <= 3 and abs(o["y"] - y) <= 2 for o in objects)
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
# QUINTAL DA FAZENDA (protagonista: quem cultiva, cria galinhas e despacha a colheita): lenha cortada do lado da casa e caixa de remessa com bandeira; entram DEPOIS da aleatoriedade.
def _limpa_flores(cells):
    objects[:] = [o for o in objects if not ((o["x"], o["y"]) in cells and o["tipo"] in ("flor", "flor2"))]
    assert all(rows[y][x] in "gp" for (x, y) in cells) and not any((o["x"] + b[0], o["y"] + b[1]) in cells for o in objects for b in o["bloqueia"]), cells
_c1 = {(2, 6), (3, 6)}; _limpa_flores(_c1)
_ler("flenha", "lenha", 2, 6, [[0, 0], [1, 0]], "Lenha cortada com o machado, empilhada por tamanho.")
# Juncos e taboas na margem da lagoa do povoado (habitat da pesca do Teo); gerador proprio, so em grama que toca a agua.
_rj = random.Random(8803)
_mj = [(x, y) for y in range(H) for x in range(40, W) if rows[y][x] == "g" and any(0 <= y + dy < H and 0 <= x + dx < W and rows[y + dy][x + dx] == "w" for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
_oc = {(o["x"] + b[0], o["y"] + b[1]) for o in objects for b in o["bloqueia"]}
_tj = []
for (x, y) in _mj:
    if (x, y) in _oc or (x, y) == (65, 10) or any(abs(x - a) + abs(y - b) < 3 for a, b in _tj):
        continue
    if _rj.random() < 0.8:
        _tj.append((x, y))
for i_, (x, y) in enumerate(_tj):
    objects[:] = [o for o in objects if not ((o["x"], o["y"]) == (x, y) and o["tipo"] in ("flor", "flor2"))]
    obj(f"vtaboa{i_}", "taboa" if _h(x, y, 71) < 0.5 else "junco", x, y, [])
# Flores silvestres retomando a cabana abandonada (sem colisao).
for i_, (x, y) in enumerate([(42, 8), (48, 10), (44, 11), (47, 12), (43, 12), (49, 11), (45, 9), (48, 9)]):
    if _livre_v(x, y) and not any((o["x"], o["y"]) == (x, y) for o in objects):
        obj(f"vruflor{i_}", "flor" if i_ % 2 == 0 else "flor2", x, y, [])
# MM13-M: hierarquia espacial, acessos e patio de trabalho (sem arte nova).
# Post-step apos o RNG original: preserva IDs, cultivos e coordenadas de predios.
assert W == 72 and H == 26
W = 80
for _r in rows:
    _r.extend("g" * 8)
# A estrada de entrada e os corredores tem largura contida; a praca e o
# alargamento central. O piso segue PixelLab grass_dirt ate nova familia propria.
for _y in range(17, 23):
    for _x in range(44, 72):
        if rows[_y][_x] == "p":
            rows[_y][_x] = "g"
for _y, _a, _b in [[10,3,7],[11,3,4],[12,3,4],[13,2,3],[14,2,3],[15,2,3],[16,3,4],[17,3,4],[18,3,4],[17,49,50],[17,56,58],[18,49,50],[18,53,61],[18,69,70],[19,49,50],[19,52,68],[19,69,76],[20,44,76],[21,44,61],[22,55,59],[13,75,76],[14,75,76],[15,75,76],[16,75,76],[17,75,76],[18,75,76]]:
    for _x in range(_a, _b + 1):
        assert rows[_y][_x] in "gp", (_x, _y)
        rows[_y][_x] = "p"
# O patio da oficina passa para a lateral leste, fora da rota dos clientes.
# Nenhum novo solido dentro de x<72: saves antigos nao ganham novas paredes.
for _id, _x, _y in [["vlenha1",73,14],["vcaixote2",73,16],["vbarril3",73,18],["vlenha2",73,12],["flor101_4",2,10]]:
    _ob = next(o for o in objects if o["id"] == _id)
    _ob["x"], _ob["y"] = _x, _y
_ob = next(o for o in objects if o["id"] == "vcaixote2")
_ob["tipo"] = "lenha"
_ob["gatilhos"][0]["texto"] = "Madeira seca para a proxima encomenda de Bento."
next(o for o in objects if o["id"] == "vbarril3")["gatilhos"][0]["texto"] = "Barril de agua para a oficina e limpeza das ferramentas."
next(o for o in objects if o["id"] == "vlenha2")["gatilhos"][0]["texto"] = "Madeira estocada, separada do caminho dos clientes."
# Placa redundante sem interacao: a entrada e o quadro de avisos permanecem.
objects[:] = [o for o in objects if o["id"] != "placa_mercearia"]
for _id, _tipo, _x, _y in [["vleste0","arvore",76,3],["vleste1","pinheiro",79,1],["vleste2","arvore",78,5],["vleste3","arvore",77,9],["vleste4","pinheiro",79,11],["vleste5","arvore",78,22],["vleste6","arvore",75,24],["vleste7","pinheiro",79,25]]:
    obj(_id, _tipo, _x, _y, [[0, 0]])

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
            "saida": [[7, 11], [8, 11], [9, 11]], "spawn": [8, 9], "fogao": [[12, 5], [13, 5]], "fora": [7, 9]}
# MM12-1: sala da mercearia = arte sprites/interior_mercearia_f1 (256x192, 1:1), implantacao medida sobre a arte (grade de 16 px):
# balcao (linha 6, colunas 1-14: o vao nas pontas e vedado por colisao, o lojista fica atras), pilha/saco (14,4), sacos (1,9-10), barris (13-14, 8-10); saida pelo tapete (7-9, 11).
_rows2 = ["#" * 16] * 4 + ["#" + "f" * 14 + "#"] * 7 + ["#" * 7 + "fff" + "#" * 6]
# MM17-H1 (replanejamento): a implantacao anterior bloqueava as linhas 4-6 inteiras (a Lucia ficava num posto sem acesso e sem corredor de trabalho).
# Medicao sobre a arte (grade 16 px): prateleiras = parede (linhas 0-3); BALCAO = linhas 6-7, colunas 2-13 (o barril da coluna 8 fica no meio do balcao);
# CORREDOR DE TRABALHO = linhas 4-5 (atras do balcao), com acesso lateral livre pelas colunas 1 e 14; saco (7,4), pilha (14,4), sacos (1,9-10), barris (13-14, 8-10).
# O cliente fica na linha 8, de frente para o balcao (alvo = linha 7).
# MM17-INT (gate de compartimentacao, arte anterior preservada): o balcao passa a ser DIVISORIA FISICA (linhas 6-7, colunas 2-14 = '#'; a coluna 14 e a ponta do balcao);
# unica passagem = portinhola do balcao nas celulas (1,6)-(1,7). Comodos: LOJA (linhas 8-10, clientes) e SERVICO (linhas 4-5: lojista, sacos, pilha de estoque).
_rows2 = ["#" * 16] * 4 + ["#" + "f" * 14 + "#"] * 2 + ["#f" + "#" * 14] * 2 + ["#" + "f" * 14 + "#"] * 3 + ["#" * 7 + "fff" + "#" * 6]
salas = {"mercearia": {"nome": "Mercearia", "w": 16, "h": 12, "rows": _rows2, "arte": "sprites/interior_mercearia_f1",
         "objetos": [{"id": "balcao", "tipo": "balcao", "x": 0, "y": 0, "bloqueia": _bl(2, 6, 13, 7)},
                     {"id": "saco_baixo", "tipo": "saco", "x": 0, "y": 0, "bloqueia": _bl(7, 4, 7, 4)},
                     {"id": "saco_alto", "tipo": "saco", "x": 0, "y": 0, "bloqueia": _bl(14, 4, 14, 4)},
                     {"id": "sacos", "tipo": "saco", "x": 0, "y": 0, "bloqueia": _bl(1, 9, 1, 10)},
                     {"id": "barris", "tipo": "barril", "x": 0, "y": 0, "bloqueia": _bl(13, 8, 14, 10)}],
         "balcao": _bl(2, 7, 2, 7) + _bl(6, 7, 7, 7) + _bl(9, 7, 13, 7), "conversar": _bl(3, 7, 5, 7), "atendente": {"id": "lucia", "cell": [4, 5]},
         "saida": [[7, 11], [8, 11], [9, 11]], "spawn": [8, 10], "fora": [50, 18], "abre": 480, "fecha": 1200}}
# MM12-ID: salas com PLANTA PROPRIA (tamanho, porta e circulacao diferentes). Implantacao medida sobre a arte (celulas de 16 px).
# MM16-A: Teo volta a SALA SEPARADA (decisao Yan, MM15_DECISAO_INTERIORES_SEPARADOS). Revisao 2 = retorno tecnico a planta 11x9 legada
# (arte sprites/interior_teo_f1, ainda NAO aprovada; uma planta maior pode substituir apos medicao). A engenharia continua (rev 1, 7x7) segue
# como fixture em godot/data/pilotos/teo_continuo.json e como recurso futuro (Layout.portal_continuo / InteriorContinuo).
# Migracoes por revisao de origem: "0" (v9 e anteriores) e "1" (piloto continuo 7x7 v10). "identica": geometria igual, posicao valida e mantida.
_rt = ["#" * 11] * 3 + ["#" + "f" * 9 + "#"] * 5 + ["###ff######"]
salas["teo"] = {"nome": "Casa do Teo", "w": 11, "h": 9, "rows": _rt, "arte": "sprites/interior_teo_f1",
    "objetos": [{"id": "fogao", "tipo": "fogao", "x": 0, "y": 0, "bloqueia": _bl(3, 3, 5, 4)},
                {"id": "cesto", "tipo": "cesto", "x": 0, "y": 0, "bloqueia": _bl(6, 3, 8, 3)},
                {"id": "cama", "tipo": "cama", "x": 0, "y": 0, "bloqueia": _bl(9, 3, 9, 6)},
                {"id": "mesa", "tipo": "mesa", "x": 0, "y": 0, "bloqueia": _bl(3, 5, 6, 6)}],
    "leituras": [{"cells": _bl(3, 4, 5, 4), "texto": "O caldeirao ferve sempre: Teo so come o que pesca."},
                 {"cells": _bl(6, 3, 8, 3), "texto": "Isca, sal e anzol. Cada coisa na sua caixa."},
                 {"cells": _bl(9, 4, 9, 6), "texto": "Cama arrumada. Uma vara de pesca espera ao lado."},
                 {"cells": _bl(3, 6, 6, 6), "texto": "Mesa de limpar peixe. As espinhas vao para o adubo."}],
    "saida": [[3, 8], [4, 8]], "spawn": [4, 7], "fora": [60, 12], "revisao_planta": 2,
    "migracoes_planta": {
        "0": {"identica": True, "fallback": [4, 7], "zonas": []},
        "1": {"fallback": [4, 7], "zonas": [{"rect": [4, 1, 5, 4], "destino": [8, 5]}, {"rect": [1, 1, 3, 2], "destino": [2, 4]}, {"rect": [1, 3, 3, 5], "destino": [2, 6]}]}}}
# OFICINA 15x10 (240x160): porta embaixo a DIREITA (11..12), bancada-ilha central (anel de circulacao), torno a esquerda, fogareiro e escritorio a direita. Bento fica atras da bancada.
_ro = ["#" * 15] * 4 + ["#" + "f" * 13 + "#"] * 5 + ["#" * 11 + "ff" + "##"]
salas["oficina"] = {"nome": "Oficina do Bento", "w": 15, "h": 10, "rows": _ro, "arte": "sprites/interior_oficina_f1",
    "objetos": [{"id": "torno", "tipo": "torno", "x": 0, "y": 0, "bloqueia": _bl(1, 4, 3, 4)},
                {"id": "escritorio", "tipo": "escritorio", "x": 0, "y": 0, "bloqueia": _bl(12, 4, 14, 4)},
                {"id": "bancada", "tipo": "bancada", "x": 0, "y": 0, "bloqueia": _bl(5, 5, 10, 6)},
                {"id": "balde", "tipo": "balde", "x": 0, "y": 0, "bloqueia": _bl(13, 6, 14, 7)},
                {"id": "caixa", "tipo": "caixa", "x": 0, "y": 0, "bloqueia": _bl(1, 6, 1, 8)}],
    "conversar": _bl(7, 6, 9, 6), "atendente": {"id": "bento", "cell": [8, 4], "arte": "sprites/bento_oficina"},
    "leituras": [{"cells": _bl(5, 6, 6, 6) + _bl(10, 6, 10, 6), "texto": "Bancada de Bento: cada tabua marcada a lapis."},
                 {"cells": _bl(12, 4, 13, 4), "texto": "Caderno de encomendas: o telhado da cabana velha, tres portas."},
                 {"cells": _bl(1, 4, 3, 4), "texto": "Torno e serra: o barulho que a vila reconhece ao amanhecer."},
                 {"cells": _bl(1, 6, 1, 8), "texto": "Caixa de pregos separados por tamanho."},
                 {"cells": _bl(13, 6, 14, 7), "texto": "Fogareiro de cola: o cheiro de resina nao sai da roupa."}],
    "saida": [[11, 9], [12, 9]], "spawn": [11, 8], "fora": [69, 19], "abre": 420, "fecha": 1080}
# MM17-H1: INTERIORES CAMINHAVEIS das obras de lote (salas separadas, portal derivado do edificio erguido: fora_dinamico).
# ESTUFA 14x10 (arte interior_estufa_f1 224x160, candidata): parede envidracada (linhas 0-3), bancada de vasos (1-4,4), barril de agua (5-6,4-5),
# canteiros elevados de terra a esquerda (1-4,5-7) e a direita (9-12,5-7), corredor de tijolo (6-7) ate a porta (6-7,9). Seis pontos de plantio (linha 6).
_re = ["#" * 14] * 4 + ["#" + "f" * 12 + "#"] * 5 + ["#" * 6 + "ff" + "#" * 6]
_ca_e = _bl(1, 5, 4, 7) + _bl(9, 5, 12, 7)
salas["estufa"] = {"nome": "Estufa de mudas", "w": 14, "h": 10, "rows": _re, "arte": "sprites/interior_estufa_f1", "condicional": True, "fora_dinamico": True,
    "objetos": [{"id": "bancada_vasos", "tipo": "estante", "x": 0, "y": 0, "bloqueia": _bl(1, 4, 4, 4)},
                {"id": "barril_agua", "tipo": "barril", "x": 0, "y": 0, "bloqueia": _bl(5, 4, 6, 5)},
                {"id": "canteiro_esq", "tipo": "canteiro", "x": 0, "y": 0, "bloqueia": _bl(1, 5, 4, 7)},
                {"id": "canteiro_dir", "tipo": "canteiro", "x": 0, "y": 0, "bloqueia": _bl(9, 5, 12, 7)}],
    "gatilhos": [{"cells": _ca_e, "tipo": "estufa"}],
    "vasos": [[2, 6], [3, 6], [4, 6], [9, 6], [10, 6], [11, 6]],
    "saida": [[6, 9], [7, 9]], "spawn": [6, 8]}
# CELEIRO 15x10 (arte interior_celeiro_f1 240x160, candidata): corredor central livre (5-8); caixa de racao a esquerda (1-2,4-5), pilar de sacos (3,4-5), balde (4,4-5);
# cocho de racao (1-3,6) = ponto do SILO; barril (9,4-5), fardos (10-13,4-5), barril de canto (13,7-8); portao duplo (7-8,9).
_rc = ["#" * 15] * 4 + ["#" + "f" * 13 + "#"] * 5 + ["#" * 7 + "ff" + "#" * 6]
salas["celeiro"] = {"nome": "Celeiro", "w": 15, "h": 10, "rows": _rc, "arte": "sprites/interior_celeiro_f1", "condicional": True, "fora_dinamico": True,
    "objetos": [{"id": "caixa_racao", "tipo": "caixa_racao", "x": 0, "y": 0, "bloqueia": _bl(1, 4, 2, 5)},
                {"id": "pilar_sacos", "tipo": "saco", "x": 0, "y": 0, "bloqueia": _bl(3, 4, 3, 5)},
                {"id": "balde", "tipo": "balde", "x": 0, "y": 0, "bloqueia": _bl(4, 4, 4, 5)},
                {"id": "cocho", "tipo": "cocho", "x": 0, "y": 0, "bloqueia": _bl(1, 6, 3, 6)},
                {"id": "barril", "tipo": "barril", "x": 0, "y": 0, "bloqueia": _bl(9, 4, 9, 5)},
                {"id": "fardos", "tipo": "fardo", "x": 0, "y": 0, "bloqueia": _bl(10, 4, 13, 5)},
                {"id": "barril_canto", "tipo": "barril", "x": 0, "y": 0, "bloqueia": _bl(13, 7, 13, 8)}],
    "gatilhos": [{"cells": _bl(1, 6, 3, 6), "tipo": "silo"}],
    "leituras": [{"cells": _bl(9, 4, 13, 5), "texto": "Fardos de palha e barris: o celeiro guarda o que a roca e o galinheiro pedem no inverno."},
                 {"cells": _bl(1, 4, 4, 5), "texto": "A caixa de racao fica ao lado do cocho: o bando come dali toda manha."}],
    "saida": [[7, 9], [8, 9]], "spawn": [7, 8]}
# MM13-R/MM16-A: Teo ocupa de verdade a sua casa (planta 11x9); lugares medidos no piso livre e a saida nunca fica bloqueada.
salas["teo"]["residente"] = {"id": "teo", "entrada": [3, 8], "lugares": [[8, 4], [7, 5], [8, 6], [2, 4], [5, 7]],
    "rotina": [{"de": 360, "cell": [8, 4]}, {"de": 600, "cell": [7, 5]}, {"de": 840, "cell": [8, 6]}, {"de": 1080, "cell": [8, 4]}]}
# MM13-S: mesa do escritorio de Bento, separada da conversa na bancada.
salas["oficina"]["encomendas"] = [[12,4]]
# MM14-D: Bento deixa de ser figura estatica; anda atras da bancada (torno -> bancada -> escritorio) com a caminhada PixelLab propria.
# Todos os lugares ficam na faixa livre y=4 (x 6..11), a 2-3 celulas dos pontos de conversa (x 7..9, y 6): o atendimento continua valido.
salas["oficina"]["residente"] = {"id": "bento", "entrada": [11,9], "lugares": [[8,4],[6,4],[7,4],[10,4],[11,4]],
    "rotina": [{"de":360,"cell":[8,4]},{"de":450,"cell":[6,4]},{"de":570,"cell":[8,4]},{"de":690,"cell":[11,4]},{"de":780,"cell":[10,4]},
               {"de":900,"cell":[7,4]},{"de":1020,"cell":[8,4]}]}
# MM13-T: materiais por finalidade, sobre a mesma camada de terreno 'p'.
# Nenhuma mudanca de colisao, cultivos, rotas ou save. A arte so entra apos
# tileset PixelLab completo, manifesto e gate de procedencia.
superficies = {}
for _nome, (_x0, _y0, _x1, _y1) in {"servico": (72,13,76,20)}.items():
    superficies[_nome] = [[x,y] for y in range(_y0,_y1+1) for x in range(_x0,_x1+1) if rows[y][x]=="p"]
# Um único acabamento para o largo do poço. As quatro entradas continuam
# em terra batida. A faixa de pedra não acrescenta caminho nem colisão.
_largo = [(17,57,57), (18,54,58), (18,60,60), (19,53,61),
          (20,54,60), (21,55,58), (22,57,57)]
superficies["praca"] = [[x,y] for y,inicio,fim in _largo for x in range(inicio,fim+1)]
# ===================== MM14: pomar, quintal e capim (sobre a base MM13-M do Jarbas; ids e posicoes anteriores preservados) =====================
# (1) POMAR da fazenda (nordeste, x22..38): 6 laranjeiras colhiveis (safra verao/outono, rebrota 4 dias) em fileiras irregulares, com trilha de colheita,
#     toco de poda, capim alto nas bordas e uma pedra grande de divisa. Limpa so o que ja estava nessa caixa.
_P = (22, 1, 38, 10)
objects[:] = [o for o in objects if not (_P[0] <= o["x"] <= _P[2] and _P[1] <= o["y"] <= _P[3] and o["tipo"] in ("arvore", "pinheiro", "arbusto", "pedra", "flor", "flor2"))]
brush([(26.9, 9.4), (28.0, 8.2), (29.6, 7.2), (31.4, 6.4), (33.0, 6.0)], 0.8)           # trilha de colheita (nao corta o terreiro das galinhas, x18..25)
for i_, (x, y) in enumerate([(23, 4), (26, 3), (29, 4), (32, 3), (27, 10), (31, 9)]):
    assert rows[y][x] == "g" and not any((o["x"] + b[0], o["y"] + b[1]) == (x, y) for o in objects for b in o["bloqueia"]), (x, y)
    obj(f"pomar{i_}", "pomar", x, y, [[0, 0]])
obj("pedra_grande_pomar", "pedra_grande", 36, 2, [[-1, 0], [0, 0], [1, 0], [0, -1]], [{"dx": 0, "dy": 0, "tipo": "ler", "texto": "Afloramento de pedra: a divisa do pomar, mais velha que a cerca."}])
_ler("toco_pomar", "toco", 34, 6, [[0, 0]], "Toco de uma arvore velha: a lenha de poda do pomar vem daqui.")
obj("capim_p1", "capim_alto", 24, 7, []); obj("capim_p2", "capim_alto", 33, 8, []); obj("capim_p3", "capim_alto", 21, 5, []); obj("capim_p4", "capim_alto", 36, 5, [])
# (2) QUINTAL DA FAZENDA com identidade: girassois no oitao da casa (colhiveis como flor), toco de cortar lenha, capim alto.
_limpa_flores({(12, 3), (13, 5), (12, 7), (3, 4)})
obj("girassol_q1", "girassol", 12, 3, []); obj("girassol_q2", "girassol", 13, 5, []); obj("girassol_q3", "girassol", 12, 7, [])
_ler("toco_quintal", "toco", 1, 5, [[0, 0]], "Toco de cortar lenha: a marca do machado ainda esta fresca.")
obj("capim_q1", "capim_alto", 3, 4, []); obj("capim_q2", "capim_alto", 9, 11, [])
# (3) CAMPINA no fim da estrada de servico (leste, x74..79): girassois, afloramento, toco e capim alto.
for i_, (x, y) in enumerate([(75, 22), (77, 21), (78, 17), (77, 15)]):
    if rows[y][x] == "g" and not any((o["x"] + b[0], o["y"] + b[1]) == (x, y) for o in objects for b in o["bloqueia"]):
        objects[:] = [o for o in objects if not ((o["x"], o["y"]) == (x, y) and o["tipo"] in ("flor", "flor2"))]
        obj(f"girassol_c{i_}", "girassol", x, y, [])
for i_, (x, y) in enumerate([(74, 23), (78, 20), (76, 14)]):
    if rows[y][x] == "g":
        obj(f"capim_c{i_}", "capim_alto", x, y, [])
# (4) FLORA TROPICAL por habitat (MM14; ilha de inspiracao malgaxe, ficcional): converte arvores/pinheiros ja existentes (mesma celula, mesma colisao) e acrescenta touceiras novas.
#     baoba = marco isolado de savana/campina; ravenala = borda de mata e quintais; bananeira = quintal umido; bambu = margem de agua; hibisco = sebe florida dos quintais.
_conv = {"baoba": ["arv46", "varv27", "vleste3", "varv16"],
         "ravenala": ["varv12", "arv19", "varv21", "varv24", "varv9", "varv5", "arv36", "arv3", "arv7", "varv11", "vleste5", "vleste0", "varv4", "arv13"],
         "bananeira": ["varv18", "varv22", "arv47", "varv7", "arv26", "varv20"],
         "bambu": ["arv28", "arv32", "varv19", "arv9", "arv21"],
         "flamboyant": ["arv16", "varv8", "vleste2"],
         "coqueiro": ["varv14"],
         "tamarindo": ["arv10", "arv20", "vleste6"],         # MM17: sobra das 6 arvores genericas vira especie de personalidade (borda oeste e leste)
         "jacaranda": ["arv14", "varv1"],
         "palmeira_rafia": ["arv17"],
         "mangueira": ["varv17", "varv15", "varv0", "varv2", "varv3", "varv6", "varv10", "varv23", "varv25", "varv26", "arv39", "arv8", "arv25", "arv23"]}
for _t, _ids in _conv.items():
    for _o in objects:
        if _o["id"] in _ids:
            _o["tipo"] = _t
assert sum(1 for o in objects if o["tipo"] in _conv) == sum(len(v) for v in _conv.values()), "id de conversao inexistente"
def _livre(x, y):
    if not (0 <= x < W and 0 <= y < H) or rows[y][x] != "g":
        return False
    if any((o["x"] + b[0], o["y"] + b[1]) == (x, y) for o in objects for b in o["bloqueia"]):
        return False
    if any(o["x"] == x and o["y"] == y and o["tipo"] not in ("flor", "flor2") for o in objects):
        return False
    if any(abs(o["x"] + g["dx"] - x) <= 1 and abs(o["y"] + g["dy"] - y) <= 1 for o in objects for g in o["gatilhos"]):
        return False
    return not any(0 <= y + dy < H and 0 <= x + dx < W and rows[y + dy][x + dx] == "f" for dx in (-1, 0, 1) for dy in (-1, 0, 1))
def _mata(prefixo, tipo, candidatos, n):
    achou = 0
    for (x, y) in candidatos:
        if achou >= n:
            break
        if _livre(x, y):
            _limpa_flores({(x, y)}) if any((o["x"], o["y"]) == (x, y) for o in objects) else None
            obj(f"{prefixo}{achou}", tipo, x, y, [[0, 0]])
            achou += 1
    assert achou == n, (prefixo, achou)
_mata("flamb_v", "flamboyant", [(42, 13), (46, 19), (65, 21), (50, 22)], 2)                                     # sombra da praca e da estrada de servico
_mata("coco_a", "coqueiro", [(27, 11), (37, 11), (38, 14), (36, 17)], 2)                                       # costa sul da lagoa da fazenda
_mata("coco_v", "coqueiro", [(62, 5), (73, 6), (65, 9), (69, 9), (63, 3)], 2)                                  # margem da lagoa do povoado
_mata("bambu_a", "bambu", [(26, 12), (27, 17), (37, 16), (38, 12), (28, 10), (39, 15)], 4)                     # lagoa da fazenda (margens oeste/leste)
_mata("bambu_v", "bambu", [(63, 4), (63, 7), (72, 5), (72, 8), (64, 9), (70, 9)], 3)                          # lagoa do povoado
_mata("ravenala_f", "ravenala", [(27, 9), (35, 10), (38, 16), (24, 12), (9, 14)], 3)                          # fundo do pomar / lagoa
_mata("ravenala_v", "ravenala", [(61, 3), (73, 3), (60, 8), (74, 8), (48, 8), (51, 11), (57, 4), (75, 6), (60, 6)], 4)                   # borda do povoado
_mata("banana_q", "bananeira", [(15, 4), (2, 9), (10, 10), (14, 10), (20, 11)], 2)                            # quintal da casa
_mata("banana_v", "bananeira", [(55, 12), (60, 14), (63, 16), (57, 12), (55, 14)], 3)               # quintais do povoado
_mata("hibisco_q", "hibisco", [(10, 8), (12, 8), (2, 8), (16, 10), (5, 8)], 4)                      # sebe florida da casa
_mata("hibisco_v", "hibisco", [(43, 19), (47, 19), (55, 16), (59, 14), (62, 13), (66, 14), (45, 14), (49, 15), (61, 15), (69, 15), (42, 14), (48, 13)], 6)   # frentes e quintais do povoado
_mata("tamarindo_v", "tamarindo", [(53, 11), (53, 15), (42, 15), (42, 11), (60, 15), (73, 15)], 3)                     # sombra de rua do povoado (MM17)
_mata("jacaranda_v", "jacaranda", [(51, 9), (55, 9), (53, 12), (67, 11), (75, 11), (69, 11), (73, 11), (76, 11), (52, 10), (56, 9)], 3)            # floracao azul na rua principal e na entrada leste (MM17)
_mata("jacaranda_q", "jacaranda", [(20, 9), (21, 11), (4, 8), (1, 7)], 1)                          # um marco florido perto da casa (MM17)
_mata("rafia_a", "palmeira_rafia", [(35, 11), (39, 11), (22, 10), (41, 10), (37, 9)], 2)           # margem da lagoa da fazenda (MM17)
_mata("rafia_v", "palmeira_rafia", [(74, 5), (76, 8), (73, 9), (74, 10), (71, 9)], 2)              # margem da lagoa do povoado (MM17)
_mata("cafe_v", "cafeeiro", [(60, 15), (61, 15), (62, 15), (60, 16), (61, 16), (73, 13), (73, 15), (73, 17), (62, 14)], 4)   # quintais do povoado (MM17)
_mata("cafe_q", "cafeeiro", [(2, 7), (1, 9), (1, 10), (0, 9)], 2)                                  # quintal da casa (MM17)
_mata("acacia_s", "acacia", [(36, 23), (44, 24), (52, 24), (62, 24), (37, 22), (45, 23)], 4)                          # savana do limite sul (MM17)
_mata("frangi_v", "frangipani", [(56, 14), (58, 16), (62, 18), (77, 13)], 3)                                  # quintais do povoado (MM17)
_mata("pandano_a", "pandano", [(29, 9), (37, 9), (22, 9)], 2)                                                # margem da lagoa da fazenda (MM17)
_mata("pandano_v", "pandano", [(76, 5), (76, 6), (78, 7), (73, 10)], 1)                                                   # margem da lagoa do povoado (MM17)
_mata("bugan_v", "buganvilia", [(77, 11), (77, 12), (78, 13), (58, 2), (59, 3)], 3)                                       # fachadas do povoado (MM17)
_mata("aloe_s", "aloe", [(6, 23), (15, 25), (34, 24), (73, 25), (63, 25)], 3)                                             # solo seco do limite sul (MM17)
_mata("perv_s", "pervinca", [(7, 22), (8, 23), (33, 22), (45, 22), (60, 23), (50, 23)], 4)                                # canteiros do limite sul (MM17)
_mata("samam_n", "samambaia", [(74, 1), (73, 1), (51, 3), (48, 2), (49, 2), (52, 3)], 4)                                  # sombra da mata do norte (MM17)

# ===================== MM17-H1: TERRAS DO SUL, LOTES DE OBRA, CABANA REFORMADA, MATERIAIS =====================
# O mapa cresce SO para baixo (H 26 -> 38): nenhuma coordenada existente muda (saves e solos preservados). A propriedade ganha um terreno
# de lotes ao sul (celeiro e obras futuras) ligado pela estrada principal; a metade leste vira costa (baia) para pesca e regioes futuras.
_H0 = H
H = 38
for _ in range(H - _H0):
    rows.append(["g"] * W)
_TIPOS_LIMPAVEIS = ("flor", "flor2", "capim_alto", "pinheiro", "arbusto", "ravenala", "bananeira", "bambu", "hibisco", "mangueira", "coqueiro", "tamarindo", "jacaranda", "palmeira_rafia", "cafeeiro", "acacia", "frangipani", "pandano", "buganvilia", "aloe", "pervinca", "samambaia", "pedra", "baoba", "flamboyant", "girassol")
def _limpa_rect(x0, y0, x1, y1):
    """Remove cenario limpavel da caixa (nunca estrutura, poco, cerca...). Falha se algo importante estiver dentro."""
    keep = []
    for o in objects:
        cel = [(o["x"] + b[0], o["y"] + b[1]) for b in o["bloqueia"]] + [(o["x"], o["y"])]
        dentro = any(x0 <= cx <= x1 and y0 <= cy <= y1 for cx, cy in cel)
        if dentro:
            assert o["tipo"] in _TIPOS_LIMPAVEIS, ("objeto importante na caixa", o["id"], o["tipo"], x0, y0, x1, y1)
            continue
        keep.append(o)
    objects[:] = keep
# --- estrada de acesso (da estrada principal ate a calcada dos lotes) e estrada dos lotes
_limpa_rect(23, 22, 28, 33)
_ant = [r[:] for r in rows]
brush([(25.3, 21.0), (25.7, 24.0), (25.0, 27.5), (25.4, 31.0), (25.6, 34.0)], 1.0)
brush([(2.5, 34.4), (9.0, 34.8), (17.0, 34.2), (25.5, 34.6), (33.5, 34.2), (40.5, 34.6)], 1.0)
# a estrada nao invade o interior dos lotes (so as 2 linhas de calcada, y>=32)
for _y in range(26, 32):
    for _x in range(0, 42):
        if rows[_y][_x] == "p" and not (23 <= _x <= 28):
            rows[_y][_x] = "g"
# --- baia sul-leste (agua): contorno irregular, so x>=42
for _y in range(26, H):
    for _x in range(42, W):
        _a = math.atan2((_y + 0.5 - 38.5) / 8.0, (_x + 0.5 - 62.0) / 21.0)
        _k = 1.0 + 0.10 * math.sin(3 * _a + 0.7) + 0.06 * math.sin(5 * _a + 1.9)
        if ((_x + 0.5 - 62.0) / 21.0) ** 2 + ((_y + 0.5 - 38.5) / 8.0) ** 2 <= _k * _k:
            rows[_y][_x] = "w"
# --- lotes de obra (9 colunas x 6 linhas de pegada + 2 linhas de calcada). base y=31
LOTES = {"sul_a": {"nome": "Lote da Nascente", "x0": 3}, "sul_b": {"nome": "Lote do Meio", "x0": 13}, "sul_c": {"nome": "Lote do Poente", "x0": 29}}
lotes_out = {}
for _id, _d in LOTES.items():
    _x0 = _d["x0"]
    _limpa_rect(_x0, 26, _x0 + 8, 33)
    lotes_out[_id] = {"nome": _d["nome"], "rect": [_x0, 26, _x0 + 8, 33]}
    for _y in range(26, 32):
        for _x in range(_x0, _x0 + 9):
            assert rows[_y][_x] == "g", (_id, _x, _y)
    _bl = [[dx, dy] for dx in range(0, 9) for dy in range(-5, 1)]
    _sx = _x0 + 3
    # placa do lote (livre) e placa de obra (em andamento): mesma celula, gatilho de obra
    obj(f"placa_lote_{_id[-1]}", "placa", _sx, 32, [[0, 0]], [{"dx": 0, "dy": 0, "tipo": "obra_lote", "lote": _id}])
    objects[-1]["cond"] = f"livre:{_id}"
    obj(f"placa_obra_{_id[-1]}", "placa", _sx, 32, [[0, 0]], [{"dx": 0, "dy": 0, "tipo": "obra_lote", "lote": _id}])
    objects[-1]["cond"] = f"andamento:*@{_id}"
    # canteiro (em andamento): pegada inteira bloqueada + pilhas de lenha visiveis
    obj(f"canteiro_{_id}", "obra_bloqueio", _x0, 31, _bl)
    objects[-1]["cond"] = f"andamento:*@{_id}"
    obj(f"canteiro_lenha_{_id}a", "lenha", _x0 + 1, 31, [], [])
    objects[-1]["cond"] = f"andamento:*@{_id}"
    obj(f"canteiro_lenha_{_id}b", "lenha", _x0 + 6, 30, [], [])
    objects[-1]["cond"] = f"andamento:*@{_id}"
    # celeiro pronto: pegada de 9x6, silo na porta grande (dx 5..6, linha da calcada)
    obj(f"celeiro_{_id}", "celeiro", _x0, 31, _bl, [{"dx": 5, "dy": 1, "tipo": "sala:celeiro"}, {"dx": 6, "dy": 1, "tipo": "sala:celeiro"}])
    objects[-1]["cond"] = f"obra:celeiro@{_id}"
    # estufa pronta (MM17-H1): 6x4 de pegada centrada no lote, vasos acessados pela porta (dx 2..3, linha da calcada)
    obj(f"estufa_{_id}", "estufa", _x0 + 1, 31, [[dx, dy] for dx in range(0, 6) for dy in range(-3, 1)], [{"dx": 2, "dy": 1, "tipo": "sala:estufa"}, {"dx": 3, "dy": 1, "tipo": "sala:estufa"}])
    objects[-1]["cond"] = f"obra:estufa@{_id}"
# --- cabana reformada (povoado): 8x6 sobre a ruina (6x5); a ruina e a cerca quebrada somem quando a reforma termina
_ru = [o for o in objects if o["id"] == "ruina"][0]
_ru["cond"] = "!obra:reforma_cabana"
_ru["gatilhos"] = [{"dx": 3, "dy": 0, "tipo": "obra", "projeto": "reforma_cabana"}, {"dx": 4, "dy": 0, "tipo": "obra", "projeto": "reforma_cabana"}]
_vc = [o for o in objects if o["id"] == "vcerca"][0]
_vc["cond"] = "!obra:reforma_cabana"
_clean = [[dx, dy] for dx in range(0, 8) for dy in range(-5, 1)]
for _o in objects:
    if _o["id"] in ("ruina", "vcerca"):
        continue
    for _b in _o["bloqueia"]:
        _c = (_o["x"] + _b[0], _o["y"] + _b[1])
        assert not (43 <= _c[0] <= 50 and 3 <= _c[1] <= 8), ("objeto na pegada da cabana", _o["id"], _c)
for _y in range(3, 9):
    for _x in range(43, 51):
        assert rows[_y][_x] in "g", (_x, _y, rows[_y][_x])
obj("cabana", "cabana", 43, 8, _clean, [{"dx": 2, "dy": 1, "tipo": "beneficio"}, {"dx": 3, "dy": 1, "tipo": "beneficio"}])
objects[-1]["cond"] = "obra:reforma_cabana"
# Materiais ficam na lateral da obra, sem fechar a soleira da ruina.
obj("canteiro_cabana_a", "lenha", 49, 8, [[0, 0], [1, 0]], [])
objects[-1]["cond"] = "andamento:reforma_cabana"
obj("canteiro_cabana_b", "lenha", 49, 7, [[0, 0], [1, 0]], [])
objects[-1]["cond"] = "andamento:reforma_cabana"
# --- materiais de coleta: pedras soltas (removidas para sempre) e galhadas (rebrotam); as 4 pedras antigas passam a ser coletaveis
for _o in objects:
    if _o["tipo"] == "pedra":
        _o["recurso"] = {"item": "pedra", "qtd": 1, "rebrota": 0}
        _o["cond"] = f"recurso:{_o['id']}"
_rr = random.Random(41201)
def _recursos(prefixo, tipo, cands, n, rec):
    ach = 0
    for (x, y) in cands:
        if ach >= n:
            break
        if _livre(x, y):
            obj(f"{prefixo}{ach}", tipo, x, y, [[0, 0]])
            objects[-1]["recurso"] = dict(rec)
            objects[-1]["cond"] = f"recurso:{prefixo}{ach}"
            ach += 1
    assert ach == n, (prefixo, ach)
_P_PEDRA = {"item": "pedra", "qtd": 1, "rebrota": 0}
_P_GALHO = {"item": "madeira", "qtd": 2, "rebrota": 5}
_recursos("pedra_s", "pedra", [(7, 22), (13, 25), (17, 23), (20, 26), (30, 22), (35, 25), (37, 23), (41, 26), (11, 27), (14, 31), (21, 28), (24, 30), (29, 28), (27, 31), (37, 28), (41, 29), (2, 28), (1, 31), (8, 23), (12, 24), (18, 22), (21, 24), (31, 23), (34, 24), (40, 24), (12, 30), (22, 31), (28, 30), (39, 31)], 14, _P_PEDRA)      # H2: antes uma grade regular (pares no mesmo x, 3 de y); agora espalhadas em manchas (as coordenadas antigas ficam so de reserva se a nova estiver ocupada)
_recursos("galho_s", "galhada", [(6, 22), (10, 23), (16, 24), (20, 23), (30, 22), (33, 23), (38, 24), (41, 23), (2, 27), (38, 30), (40, 28), (12, 29)], 10, _P_GALHO)
_recursos("galho_f", "galhada", [(1, 12), (24, 11), (24, 2), (38, 6), (10, 1), (2, 15)], 3, _P_GALHO)
# --- vegetacao e cenario das Terras do Sul (gerador proprio: nao altera nada do que ja existia)
_rs = random.Random(9917)
def _borda(prefixo, tipo, cands, n):
    ach = 0
    for (x, y) in cands:
        if ach >= n:
            break
        if _livre(x, y) and not any(x0 - 1 <= x <= x0 + 9 and 25 <= y <= 34 for x0 in (d["x0"] for d in LOTES.values())) and not (23 <= x <= 28):
            obj(f"{prefixo}{ach}", tipo, x, y, [[0, 0]])
            ach += 1
    return ach
_c_pin = [(x, y) for y in (36, 37) for x in range(0, 42, 2)] + [(0, y) for y in range(26, 36, 2)] + [(41, y) for y in range(26, 36, 3)]
_borda("sul_pin", "pinheiro", _c_pin[1::4], 6)             # poucas coniferas: a ilha e tropical (mm14 exige que nao dominem)
_borda("sul_man", "mangueira", _c_pin[0::4], 8)
_borda("sul_bnn", "bananeira", [(x, 36) for x in range(4, 40, 6)] + [(1, 28), (40, 31)], 6)
_borda("sul_aca", "acacia", [(x, 36) for x in range(1, 41, 5)] + [(40, 27), (40, 30)], 8)
_borda("sul_ale", "aloe", [(x, 35 if x % 2 else 36) for x in range(3, 40, 4)], 8)
_borda("sul_arb", "arbusto", [(2, 27), (2, 30), (39, 28), (39, 32), (12, 26), (22, 26), (28, 26)], 6)
_borda("sul_cap", "capim_alto", [(_rs.randrange(1, 40), _rs.randrange(22, 26)) for _ in range(60)], 14)
_borda("sul_cap2", "capim_alto", [(_rs.randrange(1, 40), _rs.randrange(26, 36)) for _ in range(80)], 16)
for _i in range(26):
    _x, _y = _rs.randrange(1, 40), _rs.choice([22, 23, 24, 25, 26, 27, 28, 29, 30, 35, 36])
    if _livre(_x, _y) and not any(x0 - 1 <= _x <= x0 + 9 and 25 <= _y <= 34 for x0 in (d["x0"] for d in LOTES.values())) and not (23 <= _x <= 28):
        obj(f"sul_flor{_i}", "flor" if _i % 2 else "flor2", _x, _y, [])
# --- costa leste (baia): coqueiros, pandanos e aloe na orla (grama que toca a agua)
_orla = [(x, y) for y in range(26, H) for x in range(42, W) if rows[y][x] == "g" and any(0 <= y + dy < H and 0 <= x + dx < W and rows[y + dy][x + dx] == "w" for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
_rs2 = random.Random(5521)
_rs2.shuffle(_orla)
_cn = 0
for (_x, _y) in _orla:
    if _cn >= 12:
        break
    if _livre(_x, _y) and all(abs(_x - o["x"]) + abs(_y - o["y"]) > 4 for o in objects if o["id"].startswith("costa_")):
        obj(f"costa_{_cn}", ("coqueiro", "pandano", "aloe")[_cn % 3], _x, _y, [[0, 0]])
        _cn += 1
for _i in range(30):
    _x, _y = _rs2.randrange(42, 79), _rs2.randrange(26, 32)
    if _livre(_x, _y):
        obj(f"costa_g{_i}", "capim_alto" if _i % 3 else ("flor" if _i % 2 else "flor2"), _x, _y, [])
# --- H1: recursos que exigem FERRAMENTA (machado: toco/lenha caida; picareta: afloramento; foice: capim alto). Gerador proprio (RNG separado):
# nao altera ids, posicoes nem RNG de nada que ja existia. Nenhum ser vivo e derrubado: so tocos de arvores ja caidas, rocha solta e capim que rebrota.
_rt = random.Random(70311)
def _aberto(x, y, bloqueia):
    """Todas as celulas da pegada livres (grama, sem objeto), fora dos lotes e do corredor central."""
    for b in bloqueia:
        cx, cy = x + b[0], y + b[1]
        if not _livre(cx, cy):
            return False
        if any(x0 - 1 <= cx <= x0 + 9 and 25 <= cy <= 34 for x0 in (d["x0"] for d in LOTES.values())) or 23 <= cx <= 28:
            return False
    return True
def _ferr(prefixo, tipo, bloqueia, n, rec, ymin, ymax, xmin=3, xmax=38, dist=5):
    ach = 0
    for _t in range(4000):
        if ach >= n:
            break
        x, y = _rt.randrange(xmin, xmax), _rt.randrange(ymin, ymax)
        if not _aberto(x, y, bloqueia):
            continue
        if any(o["id"].startswith(("toco_s", "pedra_gr")) and abs(o["x"] - x) + abs(o["y"] - y) < dist for o in objects):
            continue
        obj(f"{prefixo}{ach}", tipo, x, y, bloqueia)
        objects[-1]["recurso"] = dict(rec)
        objects[-1]["cond"] = f"recurso:{prefixo}{ach}"
        ach += 1
    assert ach == n, (prefixo, ach)
_ferr("pedra_gr", "pedra_grande", [[-1, 0], [0, 0], [1, 0], [0, -1]], 3, {"item": "pedra", "qtd": 4, "rebrota": 0, "ferramenta": "picareta"}, 22, 36, dist=6)
_ferr("toco_s", "toco", [[0, 0]], 5, {"item": "madeira", "qtd": 3, "rebrota": 0, "ferramenta": "machado"}, 21, 36, dist=4)
for _o in objects:
    if _o["tipo"] == "capim_alto":
        _o["recurso"] = {"item": "racao", "qtd": 1, "rebrota": 6, "ferramenta": "foice"}
        _o["cond"] = f"recurso:{_o['id']}"
# MM17-E: ligação da cabana à via pública e continuidade da calçada do Sul.
# Correção localizada de legibilidade; não é o redesenho artístico do povoado.
# Aplicar depois da decoração para preservar IDs, RNG e posições dos recursos.
_ACESSOS_MM17_E = [[46,9],[47,9],[48,9],[48,10],[49,10],[50,10],[51,10],[52,10],[53,10],[54,10],[55,10],[56,10],[57,10],[57,11],[58,11],[45,10],[46,10],[6,33],[8,33],[9,33],[7,33]]
for _x, _y in _ACESSOS_MM17_E:
    assert rows[_y][_x] == "g", ("acesso sobre outro terreno", _x, _y)
    assert not any([_x-o["x"],_y-o["y"]] in o["bloqueia"] for o in objects), ("acesso sobre solido",_x,_y)
    rows[_y][_x] = "p"
spawn = [7, 9]          # enquadra a casa inteira, a trilha e o canteiro na primeira tela
out = {"schema": 1, "w": W, "h": H, "rows": ["".join(r) for r in rows], "objects": objects, "spawn": spawn, "interior": interior, "salas": salas, "expansoes": EXPANSOES, "superficies": superficies, "lotes": lotes_out}
# H2 naturalizacao: as 6 mangueiras/ravenalas/bananeiras do limite sul estavam TODAS em y=25 (fileira reta ao sul da praca). Alterna a profundidade, sem mudar ids/contagem.
for _id, (_nx, _ny) in {"varv21": (42, 26), "varv22": (47, 24), "varv23": (50, 27), "varv24": (54, 25), "varv25": (58, 26), "varv26": (60, 23)}.items():
    _o = next(o for o in objects if o["id"] == _id)
    _ox, _oy = _o["x"], _o["y"]
    _o["x"], _o["y"] = -99, -99                      # sai do caminho para o teste de celula livre
    if _livre(_nx, _ny) and rows[_ny][_nx] == "g":
        _o["x"], _o["y"] = _nx, _ny
    else:
        _o["x"], _o["y"] = _ox, _oy
        print("AVISO naturalizacao: celula ocupada para", _id, (_nx, _ny))
json.dump(out, open("godot/data/farm_layout.json", "w"), separators=(",", ":"))
print("layout", W, H, len(objects), "objetos")
# MM21: remendos deterministicos sobre o layout base 80x38 recem-gravado (regiao leste "Mata dos Baobas" 128x38 e quebra das fileiras de borda).
# Rodam sempre nesta ordem; cada um e idempotente e trabalha sobre o arquivo acima. O CI exige `make_layout.py` + `git diff --exit-code`.
import os, subprocess, sys
for _t in ("expandir_mundo_mm21.py", "quebrar_fileiras_mm21.py", "vale_mm24.py", "mundo_mm24.py"):
    subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), _t)], check=True)

# MM27. Curvas desenhadas na grade final, sem alterar o sorteio dos recursos.
# A faixa de grama em torno do canteiro continua livre.
from pathlib import Path
arquivo = Path("godot/data/farm_layout.json")
mapa = json.loads(arquivo.read_text())
from vias_mm27 import pavimentar
from jardins_vila import jardins
mapa["rows"] = pavimentar(mapa["rows"])
mapa["objects"] = jardins(mapa["objects"])
oficina = mapa["salas"]["oficina"]
torno = next(o for o in oficina["objetos"] if o["id"] == "torno")
oficina.setdefault("gatilhos", []).append({"tipo":"torno", "cells":torno["bloqueia"]})
# MM33-J3: capim de manejo em áreas de circulação já existentes.
_pastagem_mm33 = {"aves": [[19,11],[25,8],[23,12],[24,10],[23,9],[22,11],[21,10],[21,12]], "zebu": [[63,22],[77,23],[70,21],[67,23],[74,21],[72,23],[65,21],[61,22],[67,21],[72,21],[76,21],[75,23]]}
for _grupo, _coords in _pastagem_mm33.items():
    for _i, (_x, _y) in enumerate(_coords):
        _id = f"pastagem_{_grupo}_{_i}"
        assert mapa["rows"][_y][_x] == "g", _id
        assert not any(o["id"] == _id or (o["x"], o["y"]) == (_x, _y)
                       or any((o["x"] + dx, o["y"] + dy) == (_x, _y) for dx,dy in o["bloqueia"])
                       or any((o["x"] + g["dx"], o["y"] + g["dy"]) == (_x, _y) for g in o["gatilhos"])
                       for o in mapa["objects"]), _id
        mapa["objects"].append({"id":_id,"tipo":"capim_alto","x":_x,"y":_y,"bloqueia":[],"gatilhos":[],
                                "recurso":{"item":"racao","qtd":1,"rebrota":6,"ferramenta":"foice"},"cond":"recurso:"+_id})
arquivo.write_text(json.dumps(mapa,separators=(",",":")))

# MM45. Compilar as máscaras sobre o exterior definitivo.
from costa_mm45 import ampliar
ampliar(mapa)
arquivo.write_text(json.dumps(mapa,separators=(",",":")))

# MM47. Novas faixas sobre o mar a leste do viveiro.
from costa_mm47 import ampliar as ampliar_mares
ampliar_mares(mapa)
arquivo.write_text(json.dumps(mapa,separators=(",",":")))

# MM48. Promontório da Casa das Redes. Não deslocar a feira nem o viveiro.
from costa_mm48 import ampliar as ampliar_redes
ampliar_redes(mapa)
arquivo.write_text(json.dumps(mapa,separators=(",",":")))

# MM49. A triagem só ocupa duas células de grama junto às laranjeiras.
# Não consumir o sorteio da vegetação ou alterar terreno, serviços e destinos.
triagem = {"id":"triagem_pomar", "tipo":"triagem_pomar", "x":25, "y":4,
           "bloqueia":[[0,0],[1,0]], "gatilhos":[]}
for x in (25,26):
    assert mapa["rows"][4][x] == "g"
    assert not any([x-o["x"], 4-o["y"]] in o["bloqueia"]
                   or any((o["x"]+g["dx"],o["y"]+g["dy"]) == (x,4) for g in o["gatilhos"])
                   for o in mapa["objects"])
mapa["objects"].append(triagem)
arquivo.write_text(json.dumps(mapa,separators=(",",":")))

# MM56: a Ponta da Costa deve ser reprodutivel desde a base MM55-A.
from costa_mm56 import ampliar as ampliar_ponta
ampliar_ponta(mapa)
from cabo_flores import ampliar as ampliar_cabo
ampliar_cabo(mapa)
from enseada_fibras import montar as montar_fibras
montar_fibras(mapa)
from caminho_pescadores import montar as montar_pescadores
montar_pescadores(mapa)
from padaria_moinho import montar as montar_broa
montar_broa(mapa)
from rotas_natureza import montar as montar_natureza
montar_natureza(mapa)
from arquitetura_vila import montar as montar_vila
montar_vila(mapa["salas"])
from rota_mudas import montar as montar_mudas
montar_mudas(mapa)
from vila21 import montar as montar_vila21
montar_vila21(mapa)
# Trilhas da ilha. Desfazer a fileira do moinho e abrir a borda das colmeias.
_trilhas = {"v21_dec10":[73,15],"v21_dec11":[74,17],"v21_dec6":[73,13],"mb_flor_312":[86,13],"mb_flor2_309":[87,15],"mb_flor_308":[91,16],"mb_flor_301":[95,12],"mb_flor2_300":[97,11],"pc_capim_alto_1":[106,61]}
for _obj in mapa["objects"]:
    if _obj["id"] in _trilhas:
        assert not _obj["bloqueia"] and not _obj["gatilhos"]
        _obj["x"], _obj["y"] = _trilhas[_obj["id"]]
# Igualdade byte a byte com o layout versionado: manter os acentos em UTF-8.
arquivo.write_text(json.dumps(mapa,ensure_ascii=False,separators=(",",":")))


