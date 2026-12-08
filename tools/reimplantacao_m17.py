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


# ---------------------------------------------------------------------------------------------------------------------------------------------
# M18 (issue #3, 08/12/2026): anexos da propriedade pequenos demais para a função (galinheiro 2,4 x 2,0 m, depósito 2,4 x 2,6 m, vãos de porta de 21-22 px contra herói de 36)
# destoavam do celeiro e da casa. Escala UNIFORME de cada anexo (pegada, paredes, objetos, sprites do cômodo, cocho) em torno de um pivô na frente do prédio (25% de A->B):
# a pegada antiga fica contida na nova (galinhas, itens e saves existentes continuam dentro). A arte exterior (todos os estados) é regerada no PixelLab no tamanho novo
# (ART_NOVA) e o interior recebe as medidas em metros (interiores_m06.json). O gate permanente é scripts/sim/predios_regua.gd + design/regua_predios_m18.json.
# Issue #3: arte nova dos anexos (PixelLab pixen, recortada pela caixa uniao dos estados) define a escala da pegada: pegada ~ largura da arte / 1,05.
ANEXOS = {"galinheiro": {"s": 1.30, "art": (111, 125), "orig": (84, 76), "piso_orig": (84, 58)},
          "deposito": {"s": 1.64, "art": (161, 144), "orig": (96, 84), "piso_orig": (95, 62)}}
PIV_F = 0.25

def _sc(p, piv, k):
    return [round(piv[0] + k * (p[0] - piv[0]), 3), round(piv[1] + k * (p[1] - piv[1]), 3)]

def ampliar_anexos():
    d = json.loads(DATA.read_text())
    mk = d.setdefault("ampliacao_m18", {})
    for bid, cfg in ANEXOS.items():
        if bid in mk:
            print("ampliação M18 (%s) já aplicada (idempotente)" % bid)
            continue
        k = cfg["s"]
        b = next(x for x in d["buildings"] if x["id"] == bid)
        A, B = b["corners"][0], b["corners"][1]
        piv = [A[0] + PIV_F * (B[0] - A[0]), A[1] + PIV_F * (B[1] - A[1])]
        old = {"x": b["x"], "y": b["y"], "corners": [list(c) for c in b["corners"]]}
        old_sprites = {sp["file"]: (sp["left"], sp["top"]) for sp in d["sprites"] if sp.get("room") == bid}
        b["x"], b["y"] = _sc([b["x"], b["y"]], piv, k)
        b["corners"] = [_sc(p, piv, k) for p in b["corners"]]
        b["walls"] = [[_sc(a, piv, k), _sc(c, piv, k)] for a, c in b["walls"]]
        b["hw"] = round(b["hw"] * k); b["depth"] = round(b["depth"] * k); b["cover"] = round(b["cover"] * k)
        for o in b.get("objects", []):
            o["x"], o["y"] = _sc([o["x"], o["y"]], piv, k)
        xs = [c[0] for c in b["corners"]]
        cx = (min(xs) + max(xs)) / 2.0
        by = b["corners"][1][1]
        n = 0
        for sp in d["sprites"]:
            if sp.get("room") != bid:
                continue
            f = sp["file"]
            if f == bid + "_exterior.png":      # arte nova: centro na pegada, base na quina sul
                sp["left"] = round(cx - cfg["art"][0] / 2.0, 3); sp["top"] = round(by - cfg["art"][1], 3)
            elif f == bid + "_interior.png":    # piso recomposto (ver piso_anexo)
                sp["left"] = round(cx - cfg["piso_orig"][0] * k / 2.0, 3)
                sp["top"] = round(by - cfg["piso_orig"][1] * k, 3)
            else:                                # mobiliário do cômodo: só a posição escala (tamanho fixo)
                nx, ny = _sc([sp["x"], sp["y"]], piv, k)
                sp["left"] = round(sp["left"] + (nx - sp["x"]), 3); sp["top"] = round(sp["top"] + (ny - sp["y"]), 3)
            sp["x"], sp["y"] = _sc([sp["x"], sp["y"]], piv, k)
            n += 1
        for pr in d["props"]:
            if pr["kind"] == "comedouro" and bid == "galinheiro":
                pr["x"], pr["y"] = _sc([pr["x"], pr["y"]], piv, k)
        mk[bid] = {"escala": round(k, 5), "pivo": [round(piv[0], 3), round(piv[1], 3)], "origem": old, "sprites": n, "arte": list(cfg["art"])}
        piso_anexo(d, bid, cfg, old["corners"], old_sprites[bid + "_interior.png"])
        print("ampliação M18:", bid, old["corners"], "->", b["corners"], ",", n, "sprites")
    DATA.write_text(json.dumps(d, ensure_ascii=False, indent=2))
    return 0

def piso_anexo(d, bid, cfg, corners0, left_top0):
    """Piso do anexo ampliado. O PNG original (piso + paredes do Campo 20) e a unica fonte de textura: a nova pegada e preenchida em coordenadas isometricas
    (u ao longo de A->B, v ao longo de A->D) repetindo a janela central do piso original (descarta bordas/soleira) na MESMA densidade de texel.
    As paredes ficam por conta de interiores_paredes_m18 (textura PixelLab) sobre os cantos novos; aqui so ha piso opaco."""
    src = DATA.parent / (bid + "_interior.png")
    if not src.exists():
        return
    old = Image.open(src).convert("RGBA")
    if old.size != tuple(cfg["piso_orig"]):
        return     # ja ampliado
    k = cfg["s"]
    b = next(x for x in d["buildings"] if x["id"] == bid)
    sp = next(x for x in d["sprites"] if x.get("room") == bid and x.get("file") == bid + "_interior.png")
    W, H = int(round(old.width * k)), int(round(old.height * k))
    A1, B1, C1, D1 = [(c[0] - sp["left"], c[1] - sp["top"]) for c in b["corners"]]
    A0, B0, C0, D0 = [(c[0] - left_top0[0], c[1] - left_top0[1]) for c in corners0]
    ex1 = (B1[0] - A1[0], B1[1] - A1[1]); ey1 = (D1[0] - A1[0], D1[1] - A1[1])
    det = ex1[0] * ey1[1] - ex1[1] * ey1[0]
    ex0 = (B0[0] - A0[0], B0[1] - A0[1]); ey0 = (D0[0] - A0[0], D0[1] - A0[1])
    o = old.load()
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    po = out.load()
    for y in range(H):
        for x in range(W):
            dx, dy = x + 0.5 - A1[0], y + 0.5 - A1[1]
            u = (dx * ey1[1] - dy * ey1[0]) / det
            v = (ex1[0] * dy - ex1[1] * dx) / det
            if not (0.0 <= u <= 1.0 and 0.0 <= v <= 1.0):
                continue
            uu = 0.15 + 0.7 * ((u * k / 0.7) % 1.0)
            vv = 0.15 + 0.7 * ((v * k / 0.7) % 1.0)
            sx = int(A0[0] + uu * ex0[0] + vv * ey0[0]); sy = int(A0[1] + uu * ex0[1] + vv * ey0[1])
            if 0 <= sx < old.width and 0 <= sy < old.height and o[sx, sy][3] > 0:
                po[x, y] = o[sx, sy]
    out.save(src)
    print("piso ampliado:", bid, out.size)

if __name__ == "__main__":
    sys.exit(main() or mover_deposito() or ampliar_anexos())
