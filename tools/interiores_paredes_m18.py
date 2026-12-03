"""M18: paredes de corte dos interiores. Fatia a textura de parede PixelLab (godot/art_pixellab/m18/paredes/<id>.png, vista frontal) em colunas sobre as arestas reais
do piso (cantos de field.json): duas paredes de fundo altas (oeste->norte e norte->leste) e duas paredes da frente baixas (corte), com o vão da porta.
Nada é pintado à mão: todo pixel de parede vem da arte PixelLab; só há sombreamento por multiplicação, um friso de topo derivado da própria paleta e uma
faixa de sombra translúcida no piso. Saída: godot/data/interior/<id>_paredes.png (+ origem). Usado por interiores_sets.py."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
TEX = ROOT / "godot/art_pixellab/m18/paredes"
H_FUNDO = {"casa": 52, "celeiro": 58, "galinheiro": 40, "deposito": 42}   # altura das paredes de fundo (px)
H_CORTE = 11                                                           # altura do corte das paredes da frente (px)
ESPESSURA = 3                                                          # espessura da seção cortada (px)


def _lerp(a, b, t):
    return a + (b - a) * t


def _shade(px, k):
    return (max(0, min(255, int(px[0] * k))), max(0, min(255, int(px[1] * k))), max(0, min(255, int(px[2] * k))), px[3])


def compor(rid, corners, door=None, hf=None):
    """corners = [A oeste, B sul, C leste, D norte]; door = {"a":[x,y],"b":[x,y]} sobre a aresta A->B. Devolve (fundo, frente, (left, top)) ou None."""
    src_p = TEX / f"{rid}.png"
    if not src_p.exists():
        return None
    tex = Image.open(src_p).convert("RGBA")
    tw, th = tex.size
    hf = hf or H_FUNDO.get(rid, 48)
    A, B, C, D = [tuple(p) for p in corners]
    x0 = int(min(A[0], B[0], C[0], D[0])) - 4
    x1 = int(max(A[0], B[0], C[0], D[0])) + 5
    y0 = int(D[1]) - hf - 6
    y1 = int(B[1]) + 8
    img_f = Image.new("RGBA", (x1 - x0, y1 - y0), (0, 0, 0, 0))      # paredes de fundo: ordenam pelo pé das colunas do fundo
    img_c = Image.new("RGBA", (x1 - x0, y1 - y0), (0, 0, 0, 0))      # paredes da frente (corte): camada própria, senão cada coluna ordenaria pela parede da frente
    img = img_f
    px = img.load()
    tp = tex.load()
    # paleta do friso: pixel mais escuro e mais claro da própria textura
    cols = sorted([tp[x, y] for x in range(tw) for y in range(th) if tp[x, y][3] > 200], key=lambda c: sum(c[:3]))
    escuro, claro = cols[len(cols) // 12], cols[-len(cols) // 8]

    def coluna(x_world, base_y, altura, k, u0, flip_alt=True, rows="bottom"):
        """Uma coluna de textura a partir de base_y para cima. u = distância ao longo da parede (espelhada a cada largura para esconder emendas)."""
        u = int(x_world - u0)
        seg, off = divmod(u, tw)
        if flip_alt and seg % 2:
            off = tw - 1 - off
        xi = int(round(x_world)) - x0
        for r in range(altura):
            ty = th - 1 - r if rows == "bottom" else r
            if ty < 0:
                break
            c = tp[off, ty]
            if c[3] < 40:
                continue
            yy = int(round(base_y)) - r - y0
            if 0 <= xi < img.width and 0 <= yy < img.height:
                px[xi, yy] = _shade(c, k)

    def friso(x_world, base_y, altura, k):
        xi = int(round(x_world)) - x0
        top = int(round(base_y)) - altura - y0
        for i in range(2):
            if 0 <= xi < img.width and 0 <= top - i < img.height:
                px[xi, top - i] = _shade(escuro if i == 0 else claro, k)

    def sombra(x_world, base_y, largura, alfa):
        xi = int(round(x_world)) - x0
        for i in range(largura):
            yy = int(round(base_y)) + 1 + i - y0
            a = int(alfa * 255 * (1.0 - i / float(largura)))
            if 0 <= xi < img.width and 0 <= yy < img.height and px[xi, yy][3] == 0:
                px[xi, yy] = (30, 20, 12, a)

    # parede de fundo esquerda: A -> D (sobe para a direita); mais sombreada (luz vem da direita/frente)
    for x in range(int(A[0]), int(D[0]) + 1):
        t = (x - A[0]) / max(1.0, D[0] - A[0])
        base = _lerp(A[1], D[1], t)
        coluna(x, base, hf, 0.88, A[0])
        friso(x, base, hf, 0.88)
        sombra(x, base, 5, 0.34)
    # parede de fundo direita: D -> C (desce para a direita); mais clara
    for x in range(int(D[0]) + 1, int(C[0]) + 1):
        t = (x - D[0]) / max(1.0, C[0] - D[0])
        base = _lerp(D[1], C[1], t)
        coluna(x, base, hf, 1.0, D[0])
        friso(x, base, hf, 1.0)
        sombra(x, base, 5, 0.26)
    # quina norte: coluna de contato escura (oclusão ambiente)
    for r in range(hf):
        xi = int(D[0]) - x0
        yy = int(D[1]) - r - y0
        for dx in (-1, 0, 1):
            if 0 <= xi + dx < img.width and 0 <= yy < img.height and px[xi + dx, yy][3] > 0:
                px[xi + dx, yy] = _shade(px[xi + dx, yy], 0.72)
    # paredes da frente: corte baixo com seção (tampo claro) e vão da porta em A -> B
    img = img_c
    px = img.load()
    gap = None
    if door:
        gap = (min(door["a"][0], door["b"][0]), max(door["a"][0], door["b"][0]))
    for x in range(int(A[0]), int(B[0]) + 1):
        if gap and gap[0] <= x <= gap[1]:
            continue
        t = (x - A[0]) / max(1.0, B[0] - A[0])
        base = _lerp(A[1], B[1], t)
        coluna(x, base, H_CORTE, 0.82, A[0])
        xi = x - x0
        for i in range(ESPESSURA):
            yy = int(round(base)) - H_CORTE - i - y0
            if 0 <= xi < img.width and 0 <= yy < img.height:
                px[xi, yy] = _shade(claro, 1.05 - 0.12 * i)
    for x in range(int(B[0]) + 1, int(C[0]) + 1):
        t = (x - B[0]) / max(1.0, C[0] - B[0])
        base = _lerp(B[1], C[1], t)
        coluna(x, base, H_CORTE, 0.95, B[0])
        xi = x - x0
        for i in range(ESPESSURA):
            yy = int(round(base)) - H_CORTE - i - y0
            if 0 <= xi < img.width and 0 <= yy < img.height:
                px[xi, yy] = _shade(claro, 1.08 - 0.12 * i)
    # batentes da porta (dois montantes escuros com a cor do friso)
    if gap:
        for gx in (int(gap[0]) - 1, int(gap[1]) + 1):
            t = (gx - A[0]) / max(1.0, B[0] - A[0])
            base = _lerp(A[1], B[1], t)
            for r in range(H_CORTE + ESPESSURA):
                xi = gx - x0
                yy = int(round(base)) - r - y0
                if 0 <= xi < img.width and 0 <= yy < img.height:
                    px[xi, yy] = _shade(escuro, 0.9)
    return img_f, img_c, (x0, y0)


if __name__ == "__main__":
    import json, sys
    rid = sys.argv[1] if len(sys.argv) > 1 else "casa"
    field = json.loads((ROOT / "godot/data/field.json").read_text())
    b = next(x for x in field["buildings"] if x["id"] == rid)
    lay = json.loads((ROOT / "godot/data/interior_layout.json").read_text())["rooms"][rid]
    r = compor(rid, b["corners"], lay["door"])
    r[0].save(f"/tmp/paredes_{rid}_fundo.png"); r[1].save(f"/tmp/paredes_{rid}_frente.png")
    print(r[0].size, r[2])
