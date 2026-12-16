"""Lote 21 (16/12/2026): fachada da oficina com mansarda integrada e objetos de quintal de Bento, Lucia e Teo.
100% PixelLab pro-flash, casa_d como referencia interna de traco. Nada e desenhado por codigo: este script monta o corpo (canvas multiplo de 4,
recorte da casa_d como style/reference) e salva o CANDIDATO em art_candidatos/lote21. A integracao so ocorre depois de comparar na cena real.
  python tools/arte_lote21.py <id> [--executar]     (sem --executar: dry-run validado, nada e pago)
Modos: edit  = /edit-image-pro-flash method=reference (image = peca PixelLab existente, reference_image = recorte casa_d)
       create= /create-image-pro-flash com style_image = recorte da casa_d
"""
import argparse, base64, io, os
from pathlib import Path
from PIL import Image
import pl, pl_metodo as M
from pixellab_saldo import consultar

ROOT = pl.ROOT
CASA_D = "godot/art/sprites/casa_d.png"
SAIDA = ROOT / "art_candidatos/lote21"
TMP = ROOT / ".pl_tmp/lote21"

ACABAMENTO = ("Pixel art finish identical to the reference: one pixel dark brown outline around every shape, hand placed dense texture, visible wood grain with nail dots, "
              "soft darker shading on the lower and shaded sides, warm highlights on top, rich warm saturated palette, orthographic three quarter front view like a farm game. "
              "ONE object only, transparent background, no ground plane, no people, no animals, no text.")
FINISH_FACHADA = ("Redraw in the exact pixel art finish of the reference house. Keep this workshop's own identity: same red board walls, same big double doors and open bay, "
                  "same gambrel roof silhouette. Transparent background, no people, no animals.")
# crops da casa_d (nativos 128x104) usados como style/reference: (x0,y0,x1,y1)
C_TORAS = (20, 62, 52, 94); C_BANCO = (78, 76, 110, 104); C_VEG = (92, 72, 128, 104); C_TELHADO = (8, 8, 100, 56)

COR_FACHADA = ("Pixel art finish identical to the reference (one pixel dark outline, dense hand placed texture, soft shading on shaded sides), but with the rich saturated colors named here "
               "instead of the reference's browns. Orthographic three quarter front view like a farm game. ONE building only, filling the canvas, transparent background, no ground plane, no people, no animals, no text, no letters.")

PECAS = {
    "lucia_fachada": dict(modo="create", canvas=(128, 112), ref=C_TELHADO, seed=9601, chave="proflash_create", cat="arquitetura", cores=True,
        desc="Front elevation of a village grocery store with a crow-stepped gable: the front wall rises in two clear steps on each side up to a peaked roof of bright leaf green shingles "
             "(base #298127, highlights #63b426, shadows #0e4e1a). Cream plaster walls, a wide covered porch on the left with a coral orange and cream striped canvas awning (#c45930) held by two wooden posts, "
             "produce crates in front of the porch holding oranges, tomatoes and green cabbages, a wooden door with a glass pane on the right, a small blank hanging wooden sign, a red brick chimney, stone foundation. " + COR_FACHADA),
    "teo_fachada": dict(modo="create", canvas=(112, 104), ref=C_TELHADO, seed=9611, chave="proflash_create", cat="arquitetura", cores=True,
        desc="Front elevation of a fisherman's house with a tall narrow steep gable on stilts: a slate blue shingle roof (base #3865ad, shadows #234260, highlights #7cbbde), weathered grey brown plank walls, "
             "turquoise painted window frames and door (#0cb2cc), a short wooden staircase, and on the right a recessed open net shed under a low lean-to roof where blue green fishing nets hang to dry from a beam, "
             "red and white cork floats and a coil of rope on the stilts. " + COR_FACHADA),
    "of_fachada2": dict(modo="create", canvas=(128, 96), ref=C_TELHADO, seed=9621, chave="proflash_create", cat="arquitetura", cores=True,
        desc="Front elevation of a carpenter's workshop: a main volume with a gable roof of terracotta clay tiles (base #8f2919, highlights #c45930, shadows #631a11) and big double sliding barn doors with blue steel strap hinges "
             "(blued steel #1863ac), plus a lower side volume on the left with exposed timber beams and rafters opening to a covered work area with a workbench, stacked planks and hanging saws, "
             "a small gabled dormer window built into the roof, a stone foundation. " + COR_FACHADA),
    "of_fachada": dict(modo="create", canvas=(128, 96), ref=C_TELHADO, seed=9501, chave="proflash_create", cat="arquitetura",
        desc="Front elevation of a carpenter's workshop built like a barn, filling the whole canvas: red painted board walls, a gambrel roof of brown shingles with a small gabled dormer window "
             "built into the left side of the roof (same shingles, same outline, one single drawn building), big double sliding barn doors with dark iron hinges and a diagonal brace at the right, "
             "an open dark bay on the left under a low shed roof stacked with timber, a stone foundation. " + FINISH_FACHADA),
    "bento_cavalete": dict(modo="create", canvas=(48, 40), ref=C_BANCO, seed=9511, chave="proflash_create", cat="objetos_ui",
        desc="A carpenter's sawhorse trestle in the open air with a long pine plank laid across it and a hand saw resting on the plank, sawdust at its feet. " + ACABAMENTO),
    "bento_rebolo": dict(modo="create", canvas=(48, 48), ref=C_BANCO, seed=9512, chave="proflash_create", cat="objetos_ui",
        desc="A grindstone for sharpening tools: a round grey stone wheel on a wooden frame with a foot crank, a small wooden water trough underneath. " + ACABAMENTO),
    "bento_tabuas": dict(modo="create", canvas=(48, 64), ref=C_TORAS, seed=9513, chave="proflash_create", cat="objetos_ui",
        desc="A drying rack of freshly sawn planks: tall stack of pale wooden boards leaning against a simple timber frame with spacer sticks between layers. " + ACABAMENTO),
    "bento_bancada": dict(modo="create", canvas=(64, 48), ref=C_BANCO, seed=9514, chave="proflash_create", cat="objetos_ui",
        desc="A sturdy outdoor carpenter's workbench with a wooden vise on the left end, a mallet and a chisel on top, a wood shaving curl, thick legs with a low shelf. " + ACABAMENTO),
    "lucia_jardineira": dict(modo="create", canvas=(64, 40), ref=C_VEG, seed=9521, chave="proflash_create", cat="objetos_ui",
        desc="A long wooden herb planter box full of green herbs and a few small yellow and white flowers, plank sides with nail dots. " + ACABAMENTO),
    "lucia_cesta": dict(modo="create", canvas=(48, 48), ref=C_BANCO, seed=9522, chave="proflash_create", cat="objetos_ui",
        desc="A small wooden bench with a big wicker basket of fresh vegetables (carrots, turnips, green leaves) and a smaller basket of eggs beside it. " + ACABAMENTO),
    "lucia_carrinho": dict(modo="create", canvas=(56, 48), ref=C_TORAS, seed=9523, chave="proflash_create", cat="objetos_ui",
        desc="A shopkeeper's wooden hand cart with two spoked wheels and two long handles resting on the ground, loaded with flour sacks and a wooden crate. " + ACABAMENTO),
    "lucia_vasos": dict(modo="create", canvas=(48, 48), ref=C_VEG, seed=9524, chave="proflash_create", cat="objetos_ui",
        desc="Three terracotta flower pots of different sizes grouped together with red geraniums, green leaves and white daisies. " + ACABAMENTO),
    "teo_covos": dict(modo="create", canvas=(48, 48), ref=C_TORAS, seed=9531, chave="proflash_create", cat="objetos_ui",
        desc="Two woven wicker fish traps (cone shaped baskets) stacked, with a coil of rope and a wooden float lying beside them. " + ACABAMENTO),
    "teo_remos": dict(modo="create", canvas=(32, 64), ref=C_TORAS, seed=9532, chave="proflash_create", cat="objetos_ui",
        desc="Two wooden oars leaning against a short weathered post with a hanging rope loop, blue painted blades. " + ACABAMENTO),
    "teo_barris": dict(modo="create", canvas=(48, 48), ref=C_TORAS, seed=9533, chave="proflash_create", cat="objetos_ui",
        desc="Two wooden salting barrels with iron hoops and heavy wooden lids, one with a few silver fish tails showing, a small wooden scoop on top. " + ACABAMENTO),
    "teo_caixa_boias": dict(modo="create", canvas=(48, 40), ref=C_BANCO, seed=9534, chave="proflash_create", cat="objetos_ui",
        desc="An open wooden crate holding red and white cork floats and a coiled blue fishing line, a net needle on the lip. " + ACABAMENTO),
}


def b64png(im):
    buf = io.BytesIO(); im.save(buf, "PNG"); return {"base64": base64.b64encode(buf.getvalue()).decode()}


def _ref_crop(pid):
    d = PECAS[pid]; TMP.mkdir(parents=True, exist_ok=True)
    x0, y0, x1, y1 = d["ref"]
    f = TMP / f"{pid}_ref.png"; Image.open(ROOT / CASA_D).convert("RGBA").crop((x0, y0, x1, y1)).save(f)
    return f.relative_to(ROOT).as_posix(), (x1 - x0, y1 - y0)


def preparar_src(pid):
    d = PECAS[pid]; W, H = d["canvas"]
    src = Image.open(ROOT / d["src"]).convert("RGBA")
    ox, oy = (W - src.width) // 2, H - src.height
    cv = Image.new("RGBA", (W, H), (0, 0, 0, 0)); cv.paste(src, (ox, oy))
    f = TMP / f"{pid}_src.png"; cv.save(f)
    return f.relative_to(ROOT).as_posix(), (ox, oy), src.size


def corpo(pid):
    d = PECAS[pid]; W, H = d["canvas"]
    ref, (rw, rh) = _ref_crop(pid)
    if d["modo"] == "edit":
        f_src, _, _ = preparar_src(pid)
        body = {"image": M.b64(f_src), "method": "reference", "reference_image": M.b64(ref), "description": d["desc"], "no_background": True, "seed": d["seed"]}
        return "/edit-image-pro-flash", body, {"/image": [d["src"]], "/reference_image": [CASA_D]}
    body = {"description": d["desc"], "image_size": {"width": W, "height": H}, "no_background": True, "seed": d["seed"],
            "style_image": {"image": M.b64(ref), "size": {"width": rw, "height": rh}, "usage_description": "style reference: outline weight, wood texture, shading and warm palette"},
            "style_options": {"color_palette": not d.get("cores"), "outline": True, "detail": True, "shading": True}}
    return "/create-image-pro-flash", body, {"/style_image/image": [CASA_D]}


def gerar(pid):
    d = PECAS[pid]
    ep, body, orig = corpo(pid)
    ok, r, e = pl.paid(f"H4_p21_{pid}", "H4", d["cat"], M.custo(d["chave"]), ep, body, note=d["desc"][:120], familia="construcao" if d["cat"] == "arquitetura" else "objeto",
                       origens=orig, custo_chave=d["chave"])
    if not ok:
        return {"ok": False, "dry_run": bool((r or {}).get("dry_run")), "resposta": r}
    imgs = pl.images_in(r, [])
    if not imgs:
        return {"ok": False, "motivo": "sem_imagem"}
    im = Image.open(io.BytesIO(base64.b64decode(imgs[0]))).convert("RGBA")
    SAIDA.mkdir(parents=True, exist_ok=True)
    f = SAIDA / f"{pid}.png"; im.save(f)
    return {"ok": True, "arquivo": str(f), "tam": im.size, "bbox": im.getbbox(), "entrada": e}


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("v", nargs="+"); ap.add_argument("--executar", action="store_true"); a = ap.parse_args()
    pl.TOKEN_ENV = "PIXELLAB_HTTP_TOKEN"
    for v in a.v:
        os.environ["PL_GO"] = "0"
        r = gerar(v); print(v, "dry:", {k: r.get(k) for k in ("ok", "dry_run")}, r.get("resposta") if not r.get("dry_run") else "")
        if not a.executar or not r.get("dry_run"):
            continue
        cod, msg = consultar(); print(msg, flush=True)
        if cod:
            raise SystemExit("Conciliar antes de pagar")
        os.environ["PL_GO"] = "1"
        r = gerar(v)
        print(v, {k: r.get(k) for k in ("ok", "arquivo", "tam", "bbox")}, flush=True)
