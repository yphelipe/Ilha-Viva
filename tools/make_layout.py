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
# caminho da porta da casa ate o canteiro e a estrada principal
rect("p", 7, 8, 8, 10)
rect("p", 6, 9, 16, 10)          # linha 11 = faixa de grama (o solo lavrado nunca encosta no caminho: dual-grid sem fresta)
rect("p", 17, 8, 18, 10)        # ate a porta do galinheiro
rect("p", 3, 19, 37, 20)        # estrada principal leste-oeste
rect("p", 3, 18, 4, 19)
# lagoa (elipse) a leste
import math
for y in range(H):
    for x in range(W):
        if ((x - 31.5) / 4.2) ** 2 + ((y - 14.5) / 3.0) ** 2 <= 1.0:
            rows[y][x] = "w"
objects = []
def obj(i, tipo, x, y, bloqueia, gatilhos=None):
    objects.append({"id": i, "tipo": tipo, "x": x, "y": y, "bloqueia": bloqueia, "gatilhos": gatilhos or []})
# casa 128x104: sprite ocupa x 4..11, base na linha 7. Bloqueia x4..11,y2..7 (relativo ao canto x=4,y=7) exceto a soleira (7,7)(8,7) que e porta
bl = [[dx, dy] for dx in range(0, 8) for dy in range(-5, 1) if not (dy == 0 and dx in (3, 4))]
obj("casa", "casa", 4, 7, bl, [{"dx": 3, "dy": 0, "tipo": "entrar_casa"}, {"dx": 4, "dy": 0, "tipo": "entrar_casa"}])
# galinheiro (75x50 px -> x 17..21, base linha 7): bloqueia o corpo; a porta esta na coluna 1 da arte
bl = [[dx, dy] for dx in range(0, 5) for dy in range(-2, 1) if not (dy == 0 and dx == 1)]
obj("galinheiro", "galinheiro", 17, 7, bl, [{"dx": 1, "dy": 0, "tipo": "galinheiro"}])
# caixa de remessa (32x24)
obj("caixa", "caixa", 12, 9, [[0, 0], [1, 0]], [{"dx": 0, "dy": 1, "tipo": "remessa"}, {"dx": 1, "dy": 1, "tipo": "remessa"}])
# borda de arvores (tronco 1 celula; a copa e so arte) em fileiras alternadas; estrada leste livre ate a placa
rnd = random.Random(1207)
def livre(x, y):
    return rows[y][x] == "g" and not any((o["x"] + b[0], o["y"] + b[1]) == (x, y) for o in objects for b in o["bloqueia"])
tid = 0
for x in range(0, W, 2):
    for y in (0, 1):
        if livre(x, y) and (x + y) % 2 == 0:
            obj(f"arv{tid}", "arvore", x, y, [[0, 0]]); tid += 1
for x in range(0, W, 2):
    y = H - 1
    if livre(x, y):
        obj(f"arv{tid}", "arvore", x, y, [[0, 0]]); tid += 1
    if livre(x + 1, y - 1) and x % 4 == 0:
        obj(f"arv{tid}", "arvore", x + 1, y - 1, [[0, 0]]); tid += 1
for y in range(2, H - 1, 2):
    for x in (0, W - 1):
        if livre(x, y):
            obj(f"arv{tid}", "arvore", x, y, [[0, 0]]); tid += 1
    if livre(1, y + 1) and y % 4 == 0:
        obj(f"arv{tid}", "arvore", 1, y + 1, [[0, 0]]); tid += 1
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
def tufos(k, cx, cy):   # buquês pequenos: 2-3 flores vizinhas, 2 variantes de arte alternadas
    n = 0
    for j in range(rnd.randrange(2, 4)):
        for _ in range(12):
            x, y = cx + rnd.randrange(-1, 2), cy + rnd.randrange(-1, 2)
            if 1 <= x < W - 1 and 1 <= y < H - 1 and livre(x, y) and rows[y][x] == "g" and not any(o["x"] == x and o["y"] == y for o in objects):
                obj(f"flor{k}_{j}", "flor" if (j + k) % 2 == 0 else "flor2", x, y, []); n += 1; break
for k in range(10):
    s = spot(); tufos(k, s[0], s[1])
for k in range(4):   # perto da casa e do caminho
    for _ in range(40):
        x, y = rnd.randrange(3, 22), rnd.randrange(8, 12)
        if livre(x, y) and rows[y][x] == "g":
            tufos(100 + k, x, y); break
# cerca (trilho de toras) ao longo da divisa sul, linha 18, com 2 aberturas: o caminho (x 3-4) e uma porteira (x 19-20); colisao por celula
for x in range(5, 38):
    if x not in (19, 20) and not (3 <= x <= 4):
        obj(f"cerca_{x}", "cerca", x, 18, [[0, 0]])
# placa da estrada
obj("placa", "placa", 38, 18, [[0, 0]])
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
            "saida": [[7, 11], [8, 11], [9, 11]], "spawn": [8, 9]}
spawn = [7, 12]
out = {"schema": 1, "w": W, "h": H, "rows": ["".join(r) for r in rows], "objects": objects, "spawn": spawn, "interior": interior}
json.dump(out, open("godot/data/farm_layout.json", "w"), separators=(",", ":"))
print("layout", W, H, len(objects), "objetos")
