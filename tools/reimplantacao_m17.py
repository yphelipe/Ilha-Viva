"""M17-B reimplantação da propriedade (região 1): afasta o galinheiro do vão estreito entre casa e celeiro (sobreposição/encosto, IV-03)
e o leva ao pasto leste, junto ao celeiro, com acesso próprio. Transformação IDEMPOTENTE sobre godot/data/field.json (gerado pelo importador do Campo 20):
translada construção, sprites, mobília, cocho e trilha do galinheiro por DELTA e marca 'reimplantacao_m17'. Rodar logo após import_campo20_godot.py.
A migração de save equivalente está em godot/scripts/sim/reimplantacao.gd (mesmo DELTA, backup e posição segura)."""
import json, pathlib, sys, math
from PIL import Image, ImageDraw
DATA = pathlib.Path(__file__).resolve().parents[1] / "godot" / "data" / "field.json"
DELTA = (330.0, 10.0)
ID = "galinheiro"

def mv(p, d=DELTA):
    return [round(p[0] + d[0], 3), round(p[1] + d[1], 3)]

NEW_TRAIL = [[1038, 396], [1090, 381], [1150, 356], [1205, 336], [1226.0 - 6 + 0, 325.0 + 8 + 0]]

def patch_ground():
    """Chão original da região 1 (máscaras de caminho vêm dele): apaga o ramo da porta antiga (copiando grama vizinha 30 px à esquerda) e pinta o novo ramo com
    pixels amostrados do próprio caminho do celeiro, em cada estação. Marcador por arquivo: idempotente. O compositor PixelLab reclassifica depois."""
    out = DATA.parent
    for s in range(4):
        src = out / f"ground_orig_s{s}.png"
        if not src.exists():
            src = out / f"ground_s{s}.png"
        mark = out / f".reimpl_m17_{src.name}"
        if not src.exists() or mark.exists():
            continue
        im = Image.open(src).convert("RGBA")
        px = im.load(); ref = im.copy().load()
        for y in range(300, 335):
            bx = 915 if y <= 322 else 915 - (y - 322) * 0.65
            for x in range(884, int(bx)):
                px[x, y] = ref[x - 30, y]
        mask = Image.new("L", im.size, 0)
        dr = ImageDraw.Draw(mask)
        pts = [tuple(p) for p in NEW_TRAIL]
        for a, b in zip(pts, pts[1:]):
            dr.line([a, b], fill=255, width=18)
        for p in pts:
            dr.ellipse([p[0] - 9, p[1] - 9, p[0] + 9, p[1] + 9], fill=255)
        mp = mask.load()
        # amostras: pixels de terra do tronco vertical da trilha (janela x 905-935, y 400-450), reclassificados por cor; se nenhuma (inverno), usa a janela inteira
        win = [(x, y) for y in range(400, 450) for x in range(905, 935)]
        dirt = [(x, y) for x, y in win if ref[x, y][0] > 170 and ref[x, y][1] > 140 and ref[x, y][2] < 140 and ref[x, y][0] - ref[x, y][2] > 45]
        pool = dirt if len(dirt) > 60 else win
        for y in range(300, 410):
            for x in range(1020, 1260):
                if mp[x, y]:
                    sx, sy = pool[(x * 7 + y * 13 + (x * y) % 11) % len(pool)]
                    px[x, y] = ref[sx, sy]
        im.save(src)
        mark.write_text("ok")
        print("chão corrigido:", src.name)

def main():
    patch_ground()
    d = json.loads(DATA.read_text())
    if d.get("reimplantacao_m17"):
        print("reimplantação M17 já aplicada (idempotente)")
        return 0
    b = next(x for x in d["buildings"] if x["id"] == ID)
    old = {"x": b["x"], "y": b["y"]}
    b["x"] = b["x"] + DELTA[0]; b["y"] = b["y"] + DELTA[1]
    b["corners"] = [mv(p) for p in b["corners"]]
    b["walls"] = [[mv(a), mv(c)] for a, c in b["walls"]]
    for o in b.get("objects", []):
        o["x"] += DELTA[0]; o["y"] += DELTA[1]
    n = 0
    for s in d["sprites"]:
        if s.get("room") == ID:
            for k in ("x", "left"):
                s[k] += DELTA[0]
            for k in ("y", "top"):
                s[k] += DELTA[1]
            n += 1
    for pr in d["props"]:
        if pr["kind"] == "comedouro":
            pr["x"] += DELTA[0]; pr["y"] += DELTA[1]
    # trilhas: o ramo que ia à porta antiga volta ao cruzamento; novo ramo do rastro do celeiro à porta nova (pelo pasto)
    paths = d["paths"]
    for i, p in enumerate(paths):
        if p[-1] == [902, 309]:
            paths[i] = p[:2]
    door = mv([902, 309])
    paths.append([[1038, 396], [1090, 381], [1150, 356], [1205, 336], [door[0] - 6, door[1] + 8]])
    d["reimplantacao_m17"] = {"id": ID, "delta": list(DELTA), "origem": old, "sprites": n}
    DATA.write_text(json.dumps(d, ensure_ascii=False, indent=2))
    print("reimplantação M17: galinheiro", old, "->", {"x": b["x"], "y": b["y"]}, ",", n, "sprites")
    return 0

# ---------------------------------------------------------------------------------------------------------------------------------------------
# M18: depósito sai de trás do celeiro (a arte do celeiro cobria a do depósito e a porta dava numa parede) e vai ao pasto leste, ao norte da estrada,
# com a porta a poucos passos da estrada. Mesma técnica: translada construção/sprites/mobília por DELTA_DEP, troca a trilha e marca 'reimplantacao_m18'.
DELTA_DEP = (395.0, 155.0)
ID_DEP = "deposito"
OLD_STUB = [[915, 371], [927, 294], [948, 260], [967, 235]]
NEW_STUB = [[1362, 393], [1342, 409], [1322, 424], [1302, 430]]

def patch_ground_dep():
    out = DATA.parent
    for s in range(4):
        src = out / f"ground_orig_s{s}.png"
        if not src.exists():
            src = out / f"ground_s{s}.png"
        mark = out / f".reimpl_m18_{src.name}"
        if not src.exists() or mark.exists():
            continue
        im = Image.open(src).convert("RGBA")
        px = im.load(); ref = im.copy().load()
        mask = Image.new("L", im.size, 0); dr = ImageDraw.Draw(mask)
        pts = [tuple(p) for p in OLD_STUB[1:]]
        for a, b in zip([(915, 358)] + pts, pts):
            dr.line([a, b], fill=255, width=24)
        for p in pts:
            dr.ellipse([p[0] - 12, p[1] - 12, p[0] + 12, p[1] + 12], fill=255)
        mp = mask.load()
        for y in range(190, 372):
            for x in range(890, 1000):
                if mp[x, y]:
                    px[x, y] = ref[x - 34, y]
        # nova trilha: pixels de terra da estrada leste (janela x 1300-1380, y 428-452)
        win = [(x, y) for y in range(428, 452) for x in range(1300, 1380)]
        dirt = [(x, y) for x, y in win if ref[x, y][0] > 170 and ref[x, y][1] > 140 and ref[x, y][2] < 140 and ref[x, y][0] - ref[x, y][2] > 45]
        pool = dirt if len(dirt) > 60 else win
        m2 = Image.new("L", im.size, 0); d2 = ImageDraw.Draw(m2)
        np_ = [tuple(p) for p in NEW_STUB]
        for a, b in zip(np_, np_[1:]):
            d2.line([a, b], fill=255, width=16)
        for p in np_:
            d2.ellipse([p[0] - 8, p[1] - 8, p[0] + 8, p[1] + 8], fill=255)
        mp2 = m2.load()
        for y in range(380, 440):
            for x in range(1290, 1380):
                if mp2[x, y]:
                    sx, sy = pool[(x * 7 + y * 13 + (x * y) % 11) % len(pool)]
                    px[x, y] = ref[sx, sy]
        im.save(src); mark.write_text("ok"); print("chão corrigido (depósito):", src.name)

def mover_deposito():
    patch_ground_dep()
    d = json.loads(DATA.read_text())
    if d.get("reimplantacao_m18"):
        print("reimplantação M18 (depósito) já aplicada (idempotente)")
        return 0
    b = next(x for x in d["buildings"] if x["id"] == ID_DEP)
    old = {"x": b["x"], "y": b["y"]}
    dd = DELTA_DEP
    b["x"] = b["x"] + dd[0]; b["y"] = b["y"] + dd[1]
    b["corners"] = [mv(p, dd) for p in b["corners"]]
    b["walls"] = [[mv(a, dd), mv(c, dd)] for a, c in b["walls"]]
    for o in b.get("objects", []):
        o["x"] += dd[0]; o["y"] += dd[1]
    n = 0
    for s in d["sprites"]:
        if s.get("room") == ID_DEP:
            for k in ("x", "left"):
                s[k] += dd[0]
            for k in ("y", "top"):
                s[k] += dd[1]
            n += 1
    paths = d["paths"]
    paths[:] = [p for p in paths if p != OLD_STUB]
    paths.append(NEW_STUB)
    d["reimplantacao_m18"] = {"id": ID_DEP, "delta": list(dd), "origem": old, "sprites": n}
    DATA.write_text(json.dumps(d, ensure_ascii=False, indent=2))
    print("reimplantação M18: depósito", old, "->", {"x": b["x"], "y": b["y"]}, ",", n, "sprites")
    return 0

if __name__ == "__main__":
    sys.exit(main() or mover_deposito())
