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
rect("p", 7, 8, 8, 11)
rect("p", 6, 10, 16, 11)
rect("p", 17, 9, 18, 11)        # ate a caixa de remessa/galinheiro
rect("p", 3, 19, 37, 20)        # estrada principal leste-oeste
rect("p", 7, 18, 8, 19)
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
# galinheiro (96x80 -> x 17..22, base linha 8): bloqueia o corpo; gatilho de coleta na porta
bl = [[dx, dy] for dx in range(0, 6) for dy in range(-2, 1) if not (dy == 0 and dx == 3)]
obj("galinheiro", "galinheiro", 17, 7, bl, [{"dx": 3, "dy": 0, "tipo": "galinheiro"}])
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
for k in range(16):
    s = spot(); obj(f"flor{k}", "flor", s[0], s[1], [])
for k in range(6):   # flores perto da casa
    for _ in range(40):
        x, y = rnd.randrange(3, 22), rnd.randrange(8, 12)
        if livre(x, y) and rows[y][x] == "g":
            obj(f"florc{k}", "flor", x, y, []); break
# placa da estrada
obj("placa", "placa", 38, 18, [[0, 0]])
# interior da casa: 14x10 (3 linhas de parede), cama, mesa, fogao, tapete; porta embaixo
interior = {"w": 14, "h": 10,
            "rows": ["#" * 14] * 3 + ["#" + "f" * 12 + "#"] * 7,
            "objetos": [{"id": "cama", "tipo": "cama", "x": 1, "y": 3, "bloqueia": [[0, 0], [1, 0]]},
                        {"id": "mesa", "tipo": "mesa", "x": 8, "y": 5, "bloqueia": [[0, 0], [1, 0]]},
                        {"id": "fogao", "tipo": "fogao", "x": 10, "y": 3, "bloqueia": [[0, 0]]}],
            "cama": [1, 3], "porta": [6, 9], "spawn": [6, 8]}
spawn = [7, 12]
out = {"schema": 1, "w": W, "h": H, "rows": ["".join(r) for r in rows], "objects": objects, "spawn": spawn, "interior": interior}
json.dump(out, open("godot/data/farm_layout.json", "w"), separators=(",", ":"))
print("layout", W, H, len(objects), "objetos")
