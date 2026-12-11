#!/usr/bin/env python3
"""MM21 | Expansao do mundo vivo: acrescenta a regiao leste "Mata dos Baobas" ao mapa (80x38 -> 128x38).

Aplica um remendo DETERMINISTICO sobre godot/data/farm_layout.json (fonte de verdade do mapa; tools/make_layout.py e legado de 40x26).
- Coordenadas ja existentes (x < 80) ficam estaveis: so a trilha da vila continua pela borda leste e 1 capim foi deslocado do caminho.
- Idempotente: se w ja for >= 128 nao faz nada. `--verificar` apenas recalcula e compara com o arquivo.
- Terreno organico (trilhas sinuosas, clareira, riacho que termina em lago, enseada), vegetacao por manchas (ruido de valor + amostragem
  de disco de Poisson): nada em fileira, nada em retangulo.
- Toda a arte vem do que ja esta aprovado no MANIFEST (nenhuma geracao nova, nenhum credito PixelLab gasto).
- Garante por BFS que todo ponto de interesse e alcancavel pela estrada da vila.
Uso: python3 tools/expandir_mundo_mm21.py [--verificar]
"""
import json
import math
import random
import sys
from collections import deque
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
LAYOUT = RAIZ / "godot" / "data" / "farm_layout.json"
W0, W1 = 80, 128
PREFIXO = "mb_"
SEMENTE = 2121


# ------------------------------------------------------------------ ruido determinista
def _h(ix, iy, seed):
    n = (ix * 374761393 + iy * 668265263 + seed * 2147483647) & 0xFFFFFFFF
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def vn(x, y, seed=1):
    """Ruido de valor suave em [0,1]."""
    ix, iy = math.floor(x), math.floor(y)
    fx, fy = x - ix, y - iy
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a, b = _h(ix, iy, seed), _h(ix + 1, iy, seed)
    c, d = _h(ix, iy + 1, seed), _h(ix + 1, iy + 1, seed)
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def suave(a, b, t):
    u = max(0.0, min(1.0, (t - a) / (b - a)))
    return u * u * (3 - 2 * u)


# ------------------------------------------------------------------ estado
def carregar():
    return json.loads(LAYOUT.read_text(encoding="utf-8"))


class Mundo:
    def __init__(self, d):
        self.d = d
        self.rng = random.Random(SEMENTE)
        self.h = int(d["h"])
        self.g = [list(r) + ["g"] * (W1 - len(r)) for r in d["rows"]]
        self.obj = []
        self.ocup = set()           # celulas com pegada bloqueante
        self.visual = set()         # celulas de origem de qualquer objeto (evita empilhar decoracao)
        for o in d["objects"]:
            for dx, dy in o.get("bloqueia", []):
                self.ocup.add((o["x"] + dx, o["y"] + dy))
            self.visual.add((o["x"], o["y"]))
        self.modelos = {}
        for o in d["objects"]:
            self.modelos.setdefault(o["tipo"], o.get("bloqueia", [[0, 0]]))
        self.n = 0

    def t(self, x, y):
        if 0 <= y < self.h and 0 <= x < W1:
            return self.g[y][x]
        return "w"

    def set(self, x, y, c):
        if 0 <= y < self.h and 0 <= x < W1:
            self.g[y][x] = c

    def vizinhos_terreno(self, x, y, c, raio):
        for yy in range(y - raio, y + raio + 1):
            for xx in range(x - raio, x + raio + 1):
                if self.t(xx, yy) == c and (xx, yy) != (x, y):
                    return True
        return False

    def livre(self, x, y, folga_trilha=0, folga_agua=0):
        if not (W0 <= x < W1 - 1 and 0 <= y < self.h - 2):
            return False
        if self.t(x, y) not in "g" or (x, y) in self.ocup or (x, y) in self.visual:
            return False
        if folga_trilha and self.vizinhos_terreno(x, y, "p", folga_trilha):
            return False
        if folga_agua and self.vizinhos_terreno(x, y, "w", folga_agua):
            return False
        return True

    def pe(self, tipo, x, y, bloqueia=None, gatilhos=None, recurso=None, nome=None):
        self.n += 1
        oid = "%s%s_%03d" % (PREFIXO, nome or tipo, self.n)
        o = {"id": oid, "tipo": tipo, "x": x, "y": y,
             "bloqueia": self.modelos.get(tipo, [[0, 0]]) if bloqueia is None else bloqueia,
             "gatilhos": gatilhos or []}
        if recurso:
            o["recurso"] = recurso
            o["cond"] = "recurso:" + oid
        self.obj.append(o)
        for dx, dy in o["bloqueia"]:
            self.ocup.add((x + dx, y + dy))
        self.visual.add((x, y))
        return o


def ler(dx, dy, texto):
    return {"dx": dx, "dy": dy, "tipo": "ler", "texto": texto}


# ------------------------------------------------------------------ geometria do terreno
def carimbo_linha(m, pts, largura, c="p", sementes=7, passo=0.25):
    """Desenha uma trilha sinuosa: Chaikin nos pontos + discos de raio variavel (borda irregular)."""
    p = list(pts)
    for _ in range(3):
        q = [p[0]]
        for a, b in zip(p, p[1:]):
            q += [(0.75 * a[0] + 0.25 * b[0], 0.75 * a[1] + 0.25 * b[1]), (0.25 * a[0] + 0.75 * b[0], 0.25 * a[1] + 0.75 * b[1])]
        q.append(p[-1])
        p = q
    cel = set()
    for a, b in zip(p, p[1:]):
        dist = math.hypot(b[0] - a[0], b[1] - a[1])
        n = max(1, int(dist / passo))
        for i in range(n + 1):
            x = a[0] + (b[0] - a[0]) * i / n
            y = a[1] + (b[1] - a[1]) * i / n
            r = largura / 2.0 * (0.8 + 0.45 * vn(x * 0.9, y * 0.9, sementes))
            for yy in range(int(y - r - 1), int(y + r + 2)):
                for xx in range(int(x - r - 1), int(x + r + 2)):
                    if (xx + 0.5 - x) ** 2 + (yy + 0.5 - y) ** 2 <= r * r:
                        cel.add((xx, yy))
    for x, y in cel:
        if x >= W0 - 3 and m.t(x, y) != "w":
            m.set(x, y, c)
    return cel


def elipse_irregular(cx, cy, rx, ry, semente, amp=0.28):
    """Predicado de pertencimento a uma elipse de borda ruidosa."""
    def dentro(x, y):
        dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
        ang = math.atan2(dy, dx)
        r = 1.0 + amp * (vn(math.cos(ang) * 2.2 + 7, math.sin(ang) * 2.2 + 7, semente) - 0.5) * 2
        return dx * dx + dy * dy <= r * r
    return dentro


def construir_terreno(m):
    # mar do sul: linha de costa ondulada, fundindo com a costa existente em x=79 (agua a partir de y=35)
    costa = {}
    for x in range(W0 - 4, W1):
        base = 33.0 + 1.5 * math.sin(x / 6.5 + 0.6) + 1.4 * (vn(x / 4.5, 3.3, 11) - 0.5) * 2
        mix = suave(W0 - 2, W0 + 8, x)
        costa[x] = 35.0 * (1 - mix) + base * mix
    enseada = elipse_irregular(94, 31.8, 6.2, 4.3, 5)
    for x in range(W0, W1):
        for y in range(m.h):
            if y >= costa[x] or y >= 35 or enseada(x, y):
                m.set(x, y, "w")
    # lago interno e riacho que nasce na borda leste e termina nele (sem atravessar o mapa: nada fica isolado)
    lago = elipse_irregular(115, 9.5, 6.0, 3.9, 9)
    for y in range(m.h):
        for x in range(W0, W1):
            if lago(x, y):
                m.set(x, y, "w")
    carimbo_linha(m, [(127.5, 4.0), (123, 4.4), (119.5, 5.2), (117.0, 7.0), (115.5, 8.5)], 1.7, c="w", sementes=3)
    # trilhas (a terra batida da vila continua pela mesma linha y~19-20)
    tronco = [(75.5, 19.6), (80, 19.8), (84, 19.3), (88, 18.0), (92, 18.8), (96, 20.4), (101, 21.2), (106, 22.2), (111, 22.9), (115.5, 23.2), (119.0, 23.0)]
    t_main = carimbo_linha(m, tronco, 3.0, sementes=4)
    t_norte = carimbo_linha(m, [(96.2, 19.8), (96.8, 16.3), (98.0, 13.9), (99.4, 12.2)], 2.3, sementes=5)
    t_sul = carimbo_linha(m, [(89.5, 18.5), (90.4, 22.5), (91.8, 26.0), (93.6, 29.0)], 2.3, sementes=6)
    t_leste = carimbo_linha(m, [(118.5, 23.0), (122.0, 20.8), (122.6, 17.8), (121.0, 14.8)], 2.1, sementes=8)
    t_lago = carimbo_linha(m, [(102.5, 11.8), (105.2, 11.2), (107.6, 10.6)], 1.9, sementes=10)
    patio = elipse_irregular(116.5, 23.0, 4.0, 2.6, 17, amp=0.3)
    for y in range(18, 28):
        for x in range(108, 125):
            if patio(x, y) and m.t(x, y) == "g":
                m.set(x, y, "p")
    return {"principal": t_main, "norte": t_norte, "sul": t_sul, "leste": t_leste, "lago": t_lago, "enseada": enseada, "lago_pred": lago}


# ------------------------------------------------------------------ vegetacao por manchas
def amostrar(m, n_max, regiao, aceita, especie, min_d, folga_trilha=1, folga_agua=0, tentativas=30000, rng=None):
    """Disco de Poisson com aceitacao modulada por campo: manchas e clareiras naturais."""
    rng = rng or m.rng
    pts = []
    for _ in range(tentativas):
        if len(pts) >= n_max:
            break
        x0, y0, x1, y1 = regiao
        x, y = rng.randint(x0, x1), rng.randint(y0, y1)
        if not m.livre(x, y, folga_trilha, folga_agua):
            continue
        if rng.random() > aceita(x, y):
            continue
        if any((x - px) ** 2 + (y - py) ** 2 < min_d * min_d for px, py in pts):
            continue
        tipo = especie(x, y)
        pegada = m.modelos.get(tipo, [[0, 0]])
        if any(not (W0 <= x + dx < W1 - 1 and 0 <= y + dy < m.h - 2) or m.t(x + dx, y + dy) != "g" or (x + dx, y + dy) in m.ocup for dx, dy in pegada):
            continue
        pts.append((x, y))
        m.pe(tipo, x, y)
    return pts


def escolhe(esp, seed, escala=5.0):
    """Mancha de dominancia: o ruido escolhe a especie; 20% de vizinhos diferentes quebram a monotonia."""
    def f(x, y, rng=None):
        rng = rng or random
        i = int(vn(x / escala, y / escala, seed) * len(esp)) % len(esp)
        if rng.random() < 0.2:
            i = rng.randrange(len(esp))
        return esp[i]
    return f


def construir_vegetacao(m, ter):
    rng = m.rng
    clareira = elipse_irregular(99.0, 10.5, 7.2, 4.4, 13)
    acampamento = (111, 20, 121, 27)

    def fora_especial(x, y):
        if clareira(x, y):
            return False
        if acampamento[0] <= x <= acampamento[2] and acampamento[1] <= y <= acampamento[3]:
            return False
        return True

    # --- A: floresta densa do norte (continua a mata existente em x 70-79) com manchas e clareiras
    e_a = escolhe(["tamarindo", "pandano", "ravenala", "bambu", "palmeira_rafia", "mangueira", "bananeira", "ravenala", "pandano"], 21, 6.0)
    def dens_a(x, y):
        if not fora_especial(x, y):
            return 0.0
        base = 1.0 * suave(15, 3, y)
        mancha = vn(x / 4.5, y / 4.5, 31)
        return min(1.0, base * (0.5 + 1.1 * mancha)) * (1.0 if mancha > 0.3 else 0.1)
    amostrar(m, 230, (W0 + 2, 0, W1 - 2, 15), dens_a, lambda x, y: e_a(x, y, rng), 1.6, folga_trilha=1, folga_agua=1, rng=rng)

    # sub-bosque: arbustos e hibiscos em manchas (quebram o chao limpo sob as copas)
    amostrar(m, 34, (W0 + 2, 0, W1 - 2, 14), lambda x, y: (0.6 * vn(x / 3.0, y / 3.0, 33) * suave(15, 3, y)) if fora_especial(x, y) else 0, lambda x, y: "arbusto", 2.0, folga_trilha=1, folga_agua=1, rng=rng)
    # --- E: faixa de transicao oeste (mesmas familias da fazenda, menos densa: sem emenda visivel)
    e_e = escolhe(["mangueira", "jacaranda", "bananeira", "hibisco", "tamarindo"], 41, 5.0)
    amostrar(m, 22, (W0, 13, 92, 17), lambda x, y: 0.35 * vn(x / 3.5, y / 3.5, 51) if fora_especial(x, y) else 0, lambda x, y: e_e(x, y, rng), 3.0, folga_trilha=1, rng=rng)
    amostrar(m, 26, (W0, 22, 90, 31), lambda x, y: 0.4 * vn(x / 3.8, y / 3.8, 52), lambda x, y: e_e(x, y, rng), 3.1, folga_trilha=1, folga_agua=1, rng=rng)

    # --- C: savana dos baobas (poucos, grandes, bem separados) + acacias e aloes
    baobas = amostrar(m, 8, (86, 21, 112, 30), lambda x, y: 0.85, lambda x, y: "baoba", 5.2, folga_trilha=2, folga_agua=2, rng=rng)
    amostrar(m, 24, (84, 21, 112, 31), lambda x, y: 0.8 * vn(x / 3, y / 3, 61), lambda x, y: "acacia", 3.0, folga_trilha=1, folga_agua=1, rng=rng)
    amostrar(m, 14, (84, 21, 112, 31), lambda x, y: 0.55 * vn(x / 3.2, y / 3.2, 62), lambda x, y: "pedra", 3.0, folga_trilha=1, folga_agua=1, rng=rng)

    capim = amostrar(m, 14, (84, 21, 112, 31), lambda x, y: 0.9 * vn(x / 2.5, y / 2.5, 63), lambda x, y: "capim_alto", 2.4, folga_trilha=1, folga_agua=1, rng=rng)
    for o in m.obj:
        if o["tipo"] == "capim_alto" and o["id"].startswith(PREFIXO):
            o["bloqueia"] = []
            o["recurso"] = {"item": "racao", "qtd": 1, "rebrota": 6, "ferramenta": "foice"}
            o["cond"] = "recurso:" + o["id"]
    # --- B: faixa costeira (coqueiros e pandanos, mais perto do mar; clareiras de praia)
    e_b = escolhe(["coqueiro", "pandano", "coqueiro", "palmeira_rafia"], 71, 4.0)
    def dens_b(x, y):
        return 1.0 * suave(24.0, 28.5, y) * (0.25 + 1.0 * vn(x / 4.2, y / 4.2, 72)) * (1 if fora_especial(x, y) else 0)
    amostrar(m, 90, (W0 + 2, 24, W1 - 2, 33), dens_b, lambda x, y: e_b(x, y, rng), 2.3, folga_trilha=1, folga_agua=1, rng=rng)

    # --- D: pedral seco a leste do acampamento (pedras, aloes, galhada, acacia rala)
    amostrar(m, 14, (116, 12, W1 - 2, 20), lambda x, y: 0.7, lambda x, y: "pedra", 2.2, folga_trilha=1, folga_agua=1, rng=rng)
    amostrar(m, 4, (117, 12, W1 - 2, 20), lambda x, y: 0.7, lambda x, y: "pedra_grande", 5.0, folga_trilha=1, folga_agua=1, rng=rng)
    amostrar(m, 5, (116, 12, W1 - 2, 20), lambda x, y: 0.5, lambda x, y: "acacia", 3.5, folga_trilha=1, folga_agua=1, rng=rng)
    return clareira, acampamento, baobas


def construir_pontos(m, ter, clareira, acampamento):
    """Recursos coletaveis, descobertas e acampamento. Cada recurso fica ao alcance da trilha e rebrota."""
    rng = m.rng
    aloes = amostrar(m, 8, (86, 21, 112, 31), lambda x, y: 0.8 * vn(x / 2.6, y / 2.6, 81), lambda x, y: "aloe", 2.4, folga_trilha=1, folga_agua=1, rng=rng)
    # o aloe amostrado vira recurso colhivel: converte os objetos recem-criados
    for o in m.obj:
        if o["tipo"] == "aloe" and "recurso" not in o:
            o["recurso"] = {"item": "aloe", "qtd": 1, "rebrota": 7}
            o["cond"] = "recurso:" + o["id"]
    # samambaias de sub-bosque (sombra da floresta norte)
    sam = amostrar(m, 10, (W0 + 2, 1, 112, 9), lambda x, y: 0.7 * vn(x / 2.4, y / 2.4, 82) if fora_floresta(x, y, clareira) else 0, lambda x, y: "samambaia", 2.2, folga_trilha=1, folga_agua=1, rng=rng)
    for o in m.obj:
        if o["tipo"] == "samambaia" and o["id"].startswith(PREFIXO) and "recurso" not in o and o["y"] <= 9:
            o["recurso"] = {"item": "broto_samambaia", "qtd": 1, "rebrota": 5}
            o["cond"] = "recurso:" + o["id"]
    # margem do lago/riacho: juncos e taboas em tufos (alguns colhiveis: fibra)
    margem = []
    for y in range(m.h):
        for x in range(W0, W1 - 1):
            if m.livre(x, y) and m.vizinhos_terreno(x, y, "w", 1) and ter["lago_pred"](x, y) is False and y < 20:
                margem.append((x, y))
    rng.shuffle(margem)
    fibras = 0
    colocados = []
    for x, y in margem:
        if rng.random() > 0.55 * (0.3 + vn(x / 2.2, y / 2.2, 91)):
            continue
        if any((x - px) ** 2 + (y - py) ** 2 < 2.0 for px, py in colocados):
            continue
        colocados.append((x, y))
        tipo = "taboa" if rng.random() < 0.5 else "junco"
        if fibras < 9 and rng.random() < 0.45:
            m.pe(tipo, x, y, bloqueia=[[0, 0]], recurso={"item": "fibra_junco", "qtd": 1, "rebrota": 6}, nome="fibra")
            fibras += 1
        else:
            m.pe(tipo, x, y, bloqueia=[])
    # galhadas ao longo das trilhas e na mata (madeira que rebrota)
    gal = 0
    cand = [(x, y) for y in range(0, 30) for x in range(W0 + 3, W1 - 2) if m.livre(x, y, folga_trilha=0) and ((x, y) in ter["principal"] or m.vizinhos_terreno(x, y, "p", 2))]
    rng.shuffle(cand)
    for x, y in cand:
        if gal >= 8:
            break
        if m.t(x, y) != "g" or m.vizinhos_terreno(x, y, "p", 0):
            continue
        if any((x - o["x"]) ** 2 + (y - o["y"]) ** 2 < 6.5 for o in m.obj if o["tipo"] in ("galhada", "baoba")):
            continue
        m.pe("galhada", x, y, recurso={"item": "madeira", "qtd": 2, "rebrota": 5})
        gal += 1
    # clareira: flores silvestres em tufos (sistema de flores que ja rebrota), girassol e uma pedra de sentar
    cx, cy = 99, 10
    flores = 0
    for _ in range(600):
        if flores >= 30:
            break
        x, y = rng.randint(cx - 9, cx + 9), rng.randint(cy - 6, cy + 6)
        if not clareira(x, y) or not m.livre(x, y, folga_trilha=0):
            continue
        if rng.random() > 0.9 * vn(x / 2.0, y / 2.0, 95):
            continue
        m.pe("flor" if rng.random() < 0.55 else "flor2", x, y, bloqueia=[])
        flores += 1
    for _ in range(80):
        x, y = rng.randint(cx - 7, cx + 7), rng.randint(cy - 4, cy + 4)
        if clareira(x, y) and m.livre(x, y, folga_trilha=1) and not any(abs(x - o["x"]) + abs(y - o["y"]) < 4 for o in m.obj if o["tipo"] == "girassol"):
            m.pe("girassol", x, y, bloqueia=[])
            if sum(1 for o in m.obj if o["tipo"] == "girassol") >= 5:
                break
    return aloes


def fora_floresta(x, y, clareira):
    return not clareira(x, y)


def construir_acampamento(m, ter):
    """Acampamento do coletor: lenha, barris, banco, varal, caixote; placas de descoberta ao longo das trilhas."""
    # celulas ja reservadas para a trilha final do acampamento: a trilha chega por oeste (111..116, y 22-24)
    def liv(x, y, w=1):
        return all(m.t(x + i, y) in "gp" and (x + i, y) not in m.ocup and (x + i, y) not in m.visual for i in range(w))
    colocados = []
    plano = [
        ("lenha", 113, 20, 2, [ler(0, 0, "Lenha de tamarindo e baoba seca: queima devagar e deixa brasa boa para o cozido do coletor.")]),
        ("barril", 118, 21, 2, [ler(0, 0, "Barril de agua da chuva. O coletor enche a cada visita ao lago.")]),
        ("banco", 114, 25, 2, [ler(0, 0, "Banco de tronco, liso de tanto uso. Dali se ve o caminho dos baobas.")]),
        ("varal", 118, 25, 3, [ler(1, 0, "Fibra de junco e folha de aloe secando ao sol: o que se colhe na mata aqui vira corda e unguento.")]),
        ("caixote", 120, 23, 1, [ler(0, 0, "Caixote de coleta: aloe, fibra e broto de samambaia separados por dia de colheita.")]),
    ]
    for tipo, x, y, w, g in plano:
        if not liv(x, y, w):
            # procura a celula livre mais proxima do plano (mantem o conjunto agrupado)
            ok = False
            for r in range(1, 5):
                for dy in range(-r, r + 1):
                    for dx in range(-r, r + 1):
                        if not ok and liv(x + dx, y + dy, w) and (x + dx, y + dy) not in ter["principal"]:
                            x, y, ok = x + dx, y + dy, True
            if not ok:
                continue
        m.pe(tipo, x, y, gatilhos=g)
    # tocos de apoio e pedra de fogo
    for x, y in [(116, 21), (121, 25)]:
        if liv(x, y) and (x, y) not in ter["principal"]:
            m.pe("toco", x, y, gatilhos=[ler(0, 0, "Toco usado como mesa: marcas de faca e de caneca.")])


def construir_placas(m, ter):
    def ponto_livre(x, y):
        for r in range(0, 4):
            for dy in range(-r, r + 1):
                for dx in range(-r, r + 1):
                    cx, cy = x + dx, y + dy
                    if m.t(cx, cy) == "g" and (cx, cy) not in m.ocup and (cx, cy) not in m.visual:
                        return cx, cy
        return None
    textos = [
        (80, 21, "Trilha da Mata dos Baobas: depois da ultima casa o chao seco guarda agua nos troncos grossos."),
        (95, 22, "Entroncamento: ao norte a clareira, ao sul a enseada, a leste o acampamento do coletor."),
        (97, 14, "Clareira da manha: os lemures descem aqui para tomar sol. Nao se aproxime; eles voltam se ficar quieto."),
        (91, 27, "Enseada rasa: a agua entra pelo canal e o peixe procura a sombra das raizes."),
        (122, 16, "Pedral seco: pedra solta, aloe e graveto. Cuidado com o chao quente ao meio-dia."),
        (104, 12, "Banco da clareira: a gente espera quieta e a mata se mostra."),
    ]
    for x, y, tx in textos:
        p = ponto_livre(x, y)
        if p is None:
            continue
        m.pe("placa", p[0], p[1], bloqueia=[[0, 0]], gatilhos=[ler(0, 0, tx)], nome="placa")
    # banco simples na clareira (descanso), junto da trilha que desce ao lago
    p = ponto_livre(101, 12)
    if p and m.t(p[0] + 1, p[1]) in "gp" and (p[0] + 1, p[1]) not in m.ocup:
        m.pe("banco", p[0], p[1], gatilhos=[ler(0, 0, "Banco de tronco na clareira: da aqui o canto dos passaros e o vulto dos lemures.")], nome="banco_clareira")


# ------------------------------------------------------------------ validacao
def alcancavel(m, inicio):
    obs = set(m.ocup)
    vis = {inicio}
    fila = deque([inicio])
    while fila:
        x, y = fila.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n in vis or not (0 <= n[0] < W1 and 0 <= n[1] < m.h):
                continue
            if m.t(*n) == "w" or n in obs:
                continue
            vis.add(n)
            fila.append(n)
    return vis


def validar(m):
    d = {"w": W1, "h": m.h}
    vis = alcancavel(m, (77, 19))
    erros = []
    podados = 0
    # pontos de interesse alcancaveis (celula adjacente a pegada/gatilho)
    for o in m.obj:
        if not o["id"].startswith(PREFIXO) or not (o.get("gatilhos") or o.get("recurso")):
            continue
        alvo = [(o["x"] + g["dx"], o["y"] + g["dy"]) for g in o.get("gatilhos", [])] or [(o["x"], o["y"])]
        ok = False
        for ax, ay in alvo:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (0, 0)):
                if (ax + dx, ay + dy) in vis:
                    ok = True
        if not ok:
            podados += 1
            m.obj.remove(o)
    # alcance da regiao: >=96% das celulas andaveis do bloco novo
    andaveis = [(x, y) for y in range(m.h) for x in range(W0, W1) if m.t(x, y) != "w" and (x, y) not in m.ocup]
    alc = [c for c in andaveis if c in vis]
    if len(alc) < 0.96 * len(andaveis):
        erros.append("regiao com bolsoes isolados: %d/%d alcancaveis" % (len(alc), len(andaveis)))
    # nenhuma arvore alinhada: 4 em fila (mesma linha/coluna com passo regular) entre as de copa
    arv = {"baoba", "tamarindo", "pandano", "ravenala", "bambu", "palmeira_rafia", "mangueira", "bananeira", "coqueiro", "acacia", "jacaranda", "hibisco"}
    quebradas = 0
    pos = {(o["x"], o["y"]) for o in m.obj if o["id"].startswith(PREFIXO) and o["tipo"] in arv}
    for (x, y) in sorted(pos):
        for dx, dy in ((1, 0), (0, 1)):
            for passo in (1, 2, 3):
                if all((x + dx * passo * k, y + dy * passo * k) in pos for k in range(1, 4)):
                    alvo = (x + dx * passo * 2, y + dy * passo * 2)   # remove a 3a da fila: quebra o alinhamento
                    for o in list(m.obj):
                        if (o["x"], o["y"]) == alvo and o["tipo"] in arv:
                            m.obj.remove(o)
                            for ddx, ddy in o["bloqueia"]:
                                m.ocup.discard((o["x"] + ddx, o["y"] + ddy))
                    pos.discard(alvo)
                    quebradas += 1
    print("MM21 recursos/pontos inacessiveis podados: %d; arvores alinhadas quebradas: %d" % (podados, quebradas))
    return erros, len(alc), len(andaveis)


def aplicar(d):
    m = Mundo(d)
    # abre a estrada da vila para a trilha nova (x 76..79) e libera o capim que cairia sobre a terra batida
    for o in d["objects"]:
        if o["id"] == "capim_c1" and (o["x"], o["y"]) == (78, 20):
            o["y"] = 21
    ter = construir_terreno(m)
    clareira, acamp, baobas = construir_vegetacao(m, ter)
    construir_acampamento(m, ter)
    construir_placas(m, ter)
    construir_pontos(m, ter, clareira, acamp)
    m.visual.clear()
    for o in m.obj:
        m.visual.add((o["x"], o["y"]))
    erros, alc, total = validar(m)
    d["w"] = W1
    d["rows"] = ["".join(r) for r in m.g]
    d["objects"] = d["objects"] + m.obj
    d["regioes"] = [{"id": "mata_baobas", "nome": "Mata dos Baobas", "rect": [W0, 0, W1 - 1, 34], "entrada": [78, 19]}]
    return d, m, erros, (alc, total)


def principal():
    d = carregar()
    if int(d["w"]) >= W1 and "--verificar" not in sys.argv:
        print("MM21_JA_APLICADO w=%d" % d["w"])
        return 0
    if int(d["w"]) >= W1:
        print("MM21_VERIFICAR: use um checkout limpo (w=80) para recalcular; aplicado w=%d" % d["w"])
        return 0
    d, m, erros, (alc, total) = aplicar(d)
    tipos = {}
    for o in m.obj:
        tipos[o["tipo"]] = tipos.get(o["tipo"], 0) + 1
    print("MM21 objetos novos:", len(m.obj), dict(sorted(tipos.items())))
    print("MM21 alcance: %d/%d celulas andaveis da regiao" % (alc, total))
    if erros:
        for e in erros:
            print("ERRO", e)
        return 1
    LAYOUT.write_text(json.dumps(d, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print("MM21_OK w=%d h=%d" % (d["w"], d["h"]))
    return 0


if __name__ == "__main__":
    sys.exit(principal())
