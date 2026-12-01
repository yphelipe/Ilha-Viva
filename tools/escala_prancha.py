"""Prancha de escala M06: sprites existentes (arte antiga + candidatas PixelLab) na escala real de jogo
(1 px de mundo = 1 unidade; câmera 1,35x), alinhados numa linha de chão com régua de 1 m (20,6 px).
Uso: python tools/escala_prancha.py [saida.png]"""
import json, sys
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
D = ROOT / "godot/data"
P = ROOT / "godot/art_pixellab"
PXM = 20.6          # px por metro (protagonista 36 px = 1,75 m)
Z = 3               # zoom de impressão da prancha
field = json.loads((D / "field.json").read_text())


def bbox(im):
    return im.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox()


def trim(im):
    b = bbox(im)
    return im.crop(b) if b else im


def hero_old(action="idle", d="down", i=0):
    f = field["hero_atlas"][action][d][i]
    im = Image.open(D / field["hero_images"][f["id"]]).convert("RGBA")
    if f["mirror"]:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    return trim(im.resize((round(im.width * .45), round(im.height * .45)), Image.LANCZOS))


def facade(room):
    src = Image.open(D / "assets/img_128.png").convert("RGBA")
    sl = [s for s in field["sprites"] if s.get("room") == room and not s.get("open") and s["file"].endswith("img_128.png")]
    x0 = min(s["left"] for s in sl); y0 = min(s["top"] for s in sl)
    x1 = max(s["left"] + s["region"][2] for s in sl); y1 = max(s["top"] + s["region"][3] for s in sl)
    cv = Image.new("RGBA", (int(x1 - x0) + 2, int(y1 - y0) + 2), (0, 0, 0, 0))
    for s in sl:
        r = s["region"]; cv.alpha_composite(src.crop((r[0], r[1], r[0] + r[2], r[1] + r[3])), (int(s["left"] - x0), int(s["top"] - y0)))
    return trim(cv)


def first(path):
    return trim(Image.open(path).convert("RGBA"))


groups = []
groups.append(("Pessoa", [("protagonista antigo", hero_old()), ("protagonista antigo (andando)", hero_old("walk", "right", 1)),
                          ("protagonista PixelLab v2 (cand.)", first(P / "hero/_post/post_v2_walk8/east_00.png"))]))
groups.append(("Animais (arte antiga)", [(k, first(D / f"animal_frames/{k}/walk_00.png")) for k in ["cow", "fox", "hen", "rooster", "rabbit", "squirrel", "cardinal"]]))
groups.append(("Animais PixelLab (cand.) apos correcao de escala", [("vaca E", first(P / "cow/_post/walk_e/east_00.png")), ("vaca S", first(P / "cow/_post/walk_s/south_00.png")), ("vaca N", first(P / "cow/_post/walk_n/north_00.png")), ("raposa E", first(P / "fox/_post/walk_e/east_00.png")), ("raposa S", first(P / "fox/_post/walk_s/south_00.png")), ("raposa N", first(P / "fox/_post/walk_n/north_00.png")), ("galinha (nao promovida)", first(P / "hen/walk_pm/east_01.png"))]))
groups.append(("Moveis e objetos (antigos)", [("cama", first(D / "casa_furniture_0.png")), ("mesa", first(D / "casa_furniture_1.png")), ("bau", first(D / "casa_furniture_2.png")),
                                              ("feno", first(D / "celeiro_furniture_0.png")), ("ninho", first(D / "galinheiro_furniture_0.png"))]))
groups.append(("Moveis PixelLab (cand., tamanho nativo)", [("cama (nativa)", first(P / "furniture/bed_v1.png")), ("ninho", first(P / "furniture/nest_v1.png")), ("cocho", first(P / "furniture/trough_v1.png"))]))
groups.append(("Construcoes", [("galinheiro", first(D / "galinheiro_exterior.png")), ("deposito", first(D / "deposito_exterior.png")), ("casa (fachada)", facade("casa"))]))
A = Image.open(D / "assets/img_128.png").convert("RGBA")
def atlas(r):
    return trim(A.crop((r[0], r[1], r[0] + r[2], r[1] + r[3])))
tr = [s_ for s_ in field["sprites"] if "tree" in s_]
fe = [s_ for s_ in field["sprites"] if "fence" in s_]
groups.append(("Vegetacao e cerca (antigas)", [("arvore (copa 0)", atlas(field["canopies"]["copa0_0"])), ("arvore (copa 2)", atlas(field["canopies"]["copa0_2"] if "copa0_2" in field["canopies"] else field["canopies"]["copa0_1"])), ("cerca", atlas(fe[0]["region"]))]))
groups.append(("Acao de ferramenta (antiga)", [("enxada", hero_old("hoe", "right", 2)), ("machado", hero_old("axe", "right", 3)), ("foice", hero_old("sickle", "right", 2))]))
def render(items, Z, ruler_m, title):
    pad = 12
    W = sum(im.width + pad for _, _, im in items) + pad
    H = max(im.height for _, _, im in items)
    board = Image.new("RGBA", (W * Z + 70, (H + 26) * Z + 40), (111, 138, 74, 255))
    d = ImageDraw.Draw(board)
    gy = (H + 6) * Z
    d.text((6, 4), title, fill=(255, 241, 206, 255))
    for m in range(0, int(H / PXM) + 2):
        y = gy - round(m * PXM * Z)
        d.line([(0, y), (board.width, y)], fill=(95, 120, 62, 255), width=1)
        d.text((4, y - 12), f"{m} m", fill=(255, 255, 255, 255))
    d.line([(0, gy), (board.width, gy)], fill=(40, 52, 30, 255), width=2)
    x = 60
    prev = None
    for g, n, im in items:
        if g != prev:
            d.text((x, 18), g, fill=(255, 241, 206, 255)); prev = g
        board.alpha_composite(im.resize((im.width * Z, im.height * Z), Image.NEAREST), (x, gy - im.height * Z))
        d.text((x, gy + 4), n[:18], fill=(255, 255, 255, 255))
        d.text((x, gy + 18), f"{im.width}x{im.height}px {im.height/PXM:.2f}m", fill=(255, 241, 206, 255))
        x += (im.width + pad) * Z
    return board.crop((0, 0, x + 10, board.height))

small = [(g, n, im) for g, lst in groups for n, im in lst if im is not None and g not in ("Construcoes", "Vegetacao e cerca (antigas)")]
big = [(g, n, im) for g, lst in groups for n, im in lst if im is not None and g in ("Construcoes", "Vegetacao e cerca (antigas)")]
b1 = render(small, 5, 3, "Escala real de jogo (1 m = 20,6 px): pessoas, animais, moveis, ferramentas  |  zoom 5x")
b2 = render(big, 2, 12, "Construcoes, arvores e cerca na mesma regua  |  zoom 2x")
out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "qa/m06/evidencias/prancha_escala_atual.png"
out.parent.mkdir(parents=True, exist_ok=True)
W = max(b1.width, b2.width)
sheet = Image.new("RGBA", (W, b1.height + b2.height), (111, 138, 74, 255))
sheet.alpha_composite(b1, (0, 0)); sheet.alpha_composite(b2, (0, b1.height))
sheet.save(out)
print(out, sheet.size)
