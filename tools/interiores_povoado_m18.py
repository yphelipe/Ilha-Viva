"""M18 P0b: interiores funcionais do povoado (venda da Helena, oficina do Tobias, consultório da Clara, mercado comunitário).
Planta FRONTAL (a mesma vista dos prédios do povoado): piso retangular atrás da fachada, porta na parede da frente, parede de fundo alta, paredes laterais em faixa
e corte baixo na frente. Tudo vem de arte PixelLab: a mobília é a já aprovada mais 4 peças novas (m18/povoado); paredes e piso são a textura de parede PixelLab
(fatiada, girada 90 graus no piso) com sombreamento por multiplicação. Nada é pintado à mão. Entrada de interiores_sets.build(): acrescenta as salas a interior_layout.json."""
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "godot/data"
TEX = ROOT / "godot/art_pixellab/m18/paredes"
REGION_W = 1536.0
H_CORTE = 11
LATERAL = 4


def _shade(px, k):
    return (max(0, min(255, int(px[0] * k))), max(0, min(255, int(px[1] * k))), max(0, min(255, int(px[2] * k))), px[3])


def _tex(nome):
    im = Image.open(TEX / f"{nome}.png").convert("RGBA")
    cols = sorted([im.getpixel((x, y)) for x in range(im.width) for y in range(im.height) if im.getpixel((x, y))[3] > 200], key=lambda c: sum(c[:3]))
    return im, cols[len(cols) // 12], cols[-len(cols) // 8]


def piso(nome, x0, y0, x1, y1):
    """Piso de tabuas longas (M18, regua SDV: piso plano e de baixo contraste, o objeto sempre se destaca). Cor-base = mediana da textura PixelLab do mesmo material (sem
    inventar paleta); o veio da textura entra COMPRIMIDO (30%) para dar vida sem blocos escuros; variacao fraca por tabua; emenda escura + realce de 1 px entre tabuas;
    junta de topo escalonada a cada ~44 px. Sombra junto as paredes como antes. Medido por tools/qa_piso_ruido.py (std, pixels escuros, contraste local)."""
    tex, _, _ = _tex(nome)
    tex = tex.rotate(90)
    tw, th = tex.size
    tp = tex.load()
    pts = [tp[x, y] for x in range(tw) for y in range(th) if tp[x, y][3] > 200]
    lum = lambda c: 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]
    pts.sort(key=lum)
    base = pts[len(pts) // 2]
    ml = max(1.0, lum(base))
    if ml * 0.86 < 85.0 and nome != "casa":
        # material escuro: multiplicar manteria o matiz arroxeado (visto em cena); ancora 70% na madeira aprovada da casa (mediana) e 30% na propria cor
        t2, _, _ = _tex("casa")
        t2 = t2.rotate(90)
        p2 = sorted([t2.getpixel((x, y)) for x in range(t2.width) for y in range(t2.height) if t2.getpixel((x, y))[3] > 200], key=lum)
        ref = p2[len(p2) // 2]
        base = tuple(int(0.7 * ref[i] + 0.3 * base[i]) for i in range(3)) + (255,)
        ml = max(1.0, lum(base))
    # piso de meio-tom (regua SDV: o objeto se destaca do piso): material escuro (celeiro) sobe ate luminancia media ~105; claro nao muda
    ganho = min(2.6, max(1.0, 105.0 / (ml * 0.86)))
    w, h = int(x1 - x0), int(y1 - y0)
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    for y in range(h):
        tabua = y // 8
        var = 0.96 + 0.08 * (((tabua * 2654435761) >> 7) % 100) / 100.0
        for x in range(w):
            seg, off = divmod(x + 13 * tabua, tw)
            if seg % 2:
                off = tw - 1 - off
            c = tp[off, y % th]
            f = 1.0 + (lum(c) / ml - 1.0) * 0.30
            f = max(0.88, min(1.10, f)) * var
            k = f * 0.86 * ganho
            if y % 8 == 0:
                k *= 0.80
            elif y % 8 == 1:
                k *= 1.05
            if (x + 44 * (tabua % 3) + 17 * tabua) % 88 == 0:
                k *= 0.84
            px[x, y] = _shade((base[0], base[1], base[2], 255), k)
    for y in range(h):
        for x in range(w):
            k = 1.0
            if y < 10:
                k *= 0.70 + 0.03 * y
            if x < 4 or x > w - 5:
                k *= 0.82
            if k < 1.0:
                px[x, y] = _shade(px[x, y], k)
    return img


def paredes(nome, x0, y0, x1, y1, door, hf):
    """Devolve (fundo, frente, (left, top)). fundo = parede de fundo + faixas laterais; frente = corte baixo com vão da porta."""
    tex, escuro, claro = _tex(nome)
    tw, th = tex.size
    tp = tex.load()
    ox, oy = int(x0) - LATERAL - 4, int(y0) - hf - 8
    W = int(x1 - x0) + 2 * (LATERAL + 4)
    H = int(y1 - y0) + hf + 8 + 12
    fundo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    frente = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    def col(img, xw, base_y, altura, k, u0):
        u = int(xw - u0)
        seg, off = divmod(u, tw)
        if seg % 2:
            off = tw - 1 - off
        xi = int(round(xw)) - ox
        px = img.load()
        for r in range(altura):
            ty = th - 1 - (r % th)
            c = tp[off, ty]
            if c[3] < 40:
                continue
            yy = int(round(base_y)) - r - oy
            if 0 <= xi < W and 0 <= yy < H:
                px[xi, yy] = _shade((c[0], c[1], c[2], 255), k)

    def topo(img, xw, base_y, altura, cor, k):
        px = img.load()
        xi = int(round(xw)) - ox
        for i in range(2):
            yy = int(round(base_y)) - altura - i - oy
            if 0 <= xi < W and 0 <= yy < H:
                px[xi, yy] = _shade(cor if i == 0 else claro, k)

    pxf = fundo.load()
    for x in range(int(x0), int(x1) + 1):
        col(fundo, x, y0, hf, 1.0, x0)
        topo(fundo, x, y0, hf, escuro, 1.0)
        for i in range(5):                      # sombra projetada no piso
            xi, yy = x - ox, int(y0) + 1 + i - oy
            if 0 <= xi < W and 0 <= yy < H and pxf[xi, yy][3] == 0:
                pxf[xi, yy] = (30, 20, 12, int(0.30 * 255 * (1 - i / 5.0)))
    for lado, k in ((-1, 0.80), (1, 0.92)):    # faixas laterais: topo das paredes oeste e leste
        for i in range(LATERAL):
            xw = int(x0) - 1 - i if lado < 0 else int(x1) + 1 + i
            base = y1 - H_CORTE
            col(fundo, xw, base, int(base - (y0 - hf)), k, y0)
            topo(fundo, xw, base, int(base - (y0 - hf)), escuro, k)
    gap = (min(door["a"][0], door["b"][0]), max(door["a"][0], door["b"][0]))
    px = frente.load()
    for x in range(int(x0) - LATERAL, int(x1) + LATERAL + 1):
        if gap[0] <= x <= gap[1]:
            continue
        col(frente, x, y1, H_CORTE, 0.84, x0)
        xi = x - ox
        for i in range(3):
            yy = int(y1) - H_CORTE - i - oy
            if 0 <= xi < W and 0 <= yy < H:
                px[xi, yy] = _shade(claro, 1.06 - 0.12 * i)
    for gx in (int(gap[0]) - 1, int(gap[1]) + 1):          # batentes da porta
        for r in range(H_CORTE + 3):
            xi, yy = gx - ox, int(y1) - r - oy
            if 0 <= xi < W and 0 <= yy < H:
                px[xi, yy] = _shade(escuro, 0.9)
    return fundo, frente, (ox, oy)


def _seg_hits(a, b, rect, margem=0.0):
    x0, y0, x1, y1 = rect
    x0 -= margem; y0 -= margem; x1 += margem; y1 += margem
    n = 40
    for i in range(n + 1):
        t = i / n
        x = a[0] + (b[0] - a[0]) * t
        y = a[1] + (b[1] - a[1]) * t
        if x0 <= x <= x1 and y0 <= y <= y1:
            return True
    return False


def build(out):
    import interiores_sets as SETS
    dz = json.loads((ROOT / "godot/design/interiores_povoado_m18.json").read_text())
    planta = json.loads((ROOT / "godot/design/povoado_planta_m17.json").read_text())
    pxm, pym = dz["px_por_metro_x"], dz["px_por_metro_y"]
    hf = dz["altura_parede_px"]
    resumo = {}
    for rid, r in dz["salas"].items():
        lote = planta["lotes"][rid]
        pe = (REGION_W + lote["pe"][0], lote["pe"][1])
        W = r["largura_m"] * pxm
        D = dz["profundidade_m"] * pym
        x0 = round(pe[0] - W / 2.0)
        x1 = x0 + round(W)
        y1 = pe[1] - 2.0
        y0 = round(y1 - D)
        A, B, C, Dd = (x0, y1), (x1, y1), (x1, y0), (x0, y0)

        def P(s, t):
            return [round(x0 + s * pxm, 2), round(y1 - t * pym, 2)]
        items = []
        rects = []
        for it in r["itens"]:
            im, fid = SETS.sprite_item(rid, it, 0.8)
            chao = bool(it.get("chao"))
            poly = [P(it["s"], it["t"]), P(it["s"] + it["w"], it["t"]), P(it["s"] + it["w"], it["t"] + it["d"]), P(it["s"], it["t"] + it["d"])]
            cx = sum(p[0] for p in poly) / 4.0
            cy = sum(p[1] for p in poly) / 4.0
            ysort = max(p[1] for p in poly)
            if chao:
                ysort = y0 - 8.0
            else:
                rects.append((it["id"], (min(p[0] for p in poly), min(p[1] for p in poly), max(p[0] for p in poly), max(p[1] for p in poly))))
            items.append({"id": it["id"], "tipo": it["tipo"], "file": fid, "w": im.width, "h": im.height, "x": round(cx, 2), "y": round(ysort, 2),
                          "left": round(cx - im.width / 2.0, 2), "top": round(cy - im.height * it["ancora_y"], 2), "polygon": [] if chao else poly, "interacao": it.get("interacao", "")})
        for i, (ia, ra) in enumerate(rects):
            assert ra[0] >= x0 and ra[2] <= x1 and ra[1] >= y0 and ra[3] <= y1, f"{rid}: {ia} fora do piso {ra}"
            for ib, rb in rects[i + 1:]:
                assert ra[2] <= rb[0] + 0.5 or rb[2] <= ra[0] + 0.5 or ra[3] <= rb[1] + 0.5 or rb[3] <= ra[1] + 0.5, f"{rid}: {ia} sobrepõe {ib}"
        door = {"a": P(r["porta"]["s0"], 0.0), "b": P(r["porta"]["s1"], 0.0)}
        dentro = P((r["porta"]["s0"] + r["porta"]["s1"]) / 2.0, 0.7)
        est = {k: P(v[0], v[1]) for k, v in r["estacoes"].items()}
        for k, e in est.items():
            for ia, ra in rects:
                assert not _seg_hits(dentro, e, ra, 4.0), f"{rid}: rota até a estação '{k}' cruza {ia}"
        pis = piso(r["parede"], x0, y0, x1, y1)
        pis_nome = f"interior/{rid}_piso.png"
        pis.save(DATA / pis_nome)
        wfun, wfre, (wl, wt) = paredes(r["parede"], x0, y0, x1, y1, door, hf)
        wfun.save(DATA / f"interior/{rid}_paredes_fundo.png")
        wfre.save(DATA / f"interior/{rid}_paredes_frente.png")
        out["rooms"][rid] = {"items": items, "wake": P(*r["acordar"]), "door": door, "floor": [list(A), list(B), list(C), list(Dd)], "folga_porta_px": 20,
                             "povoado": True, "label": r["label"], "residente": r["residente"], "estacoes": est, "lote": rid, "arte": lote["arte"],
                             "piso": {"file": pis_nome, "left": x0, "top": y0},
                             "paredes": {"fundo": f"interior/{rid}_paredes_fundo.png", "frente": f"interior/{rid}_paredes_frente.png", "left": wl, "top": wt, "w": wfun.width, "h": wfun.height}}
        resumo[rid] = (len(items), [x0, y0, x1, y1])
    print("interior_povoado:", resumo)
