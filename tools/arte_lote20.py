"""Lote de 20 pecas (15/12/2026): fachadas, interiores, moveis/objetos e vegetacao redesenhados no traco da casa_d por PixelLab pro-flash.
Rota unica: /edit-image-pro-flash method=reference. `image` = peca antiga (PixelLab, preserva silhueta/posicoes), `reference_image` = casa_d (fachada)
ou recorte do interior_casa_d (interior/objeto). Nada e desenhado por codigo: este script so monta o corpo, cala o canvas (multiplo de 4) e recorta o
resultado de volta ao tamanho original. O resultado e CANDIDATO (art_candidatos/lote20); a integracao e feita depois de revisao visual.
  python tools/arte_lote20.py <id> [--executar]      (sem --executar: dry-run validado, nada e pago)
"""
import argparse, base64, io, json, os
from pathlib import Path
from PIL import Image
import pl, pl_metodo as M
from pixellab_saldo import consultar

ROOT = pl.ROOT
CASA_D = "godot/art/sprites/casa_d.png"
INT_CASA_D = "godot/art/sprites/interior_casa_d.png"
SAIDA = ROOT / "art_candidatos/lote20"
TMP = ROOT / ".pl_tmp/lote20"

FINISH_FACHADA = ("Redraw this building in the exact pixel art finish of the reference house: the same dark brown outline weight around every shape, "
                  "hand placed shingle rows with a lighter top edge on each shingle, visible plank grain with nail dots on every wall board, soft dark shading under the eaves, "
                  "dense texture and a rich warm palette. Keep the building's own identity: same silhouette, same roof shape, same door, windows and sign positions, same walls and roof colors. "
                  "Orthographic front elevation. Transparent background, no people, no animals.")
FINISH_INTERIOR = ("Redraw this room interior in the exact pixel art finish of the reference interior: the same dark outline weight, dense plank grain on the floor with lighter highlights, "
                   "wall boards with nail dots, soft cast shadows under every furniture piece, rich warm palette. Keep exactly the same layout: every piece of furniture, door, window and shelf stays at the same position and size. ")


def _fachada(canvas, ref_crop=None):
    return {"canvas": canvas, "ref": (CASA_D, ref_crop), "finish": FINISH_FACHADA}


PECAS = {
    "fac_mercearia": dict(_fachada((128, 116)), src="godot/art/sprites/mercearia_f5.png", seed=9401, dest="godot/art/sprites/mercearia_f5.png", tipo="fachada",
        desc="A village grocery shop: green shingle roof with a small sign on top, a large striped awning over a shop window with jars on display, a white plastered wall with brown timber frame, a wooden door with a glass pane on the right, stone base. " ),
    "fac_casa_teo": dict(_fachada((104, 100), (104, 100)), src="godot/art/sprites/oficio_rua_varanda.png", seed=9402, dest="godot/art/sprites/oficio_rua_varanda.png", tipo="fachada",
        desc="A fisherman's cottage on short stilts: blue shingle roof with a round attic window and a small chimney, cream plank walls, a blue door with a small porch and steps, a thatched lean-to on the right with hanging red cloth. "),
    "fac_casa_teo2": dict(_fachada((104, 100), (104, 100)), src="godot/art/sprites/oficio_rua_varanda.png", seed=9422, dest="godot/art/sprites/fachada_casa_teo_p20.png", tipo="fachada",
        desc="A fisherman's cottage on short stilts: a saturated cobalt blue shingle roof (keep the same strong blue as the original, not grey, not brown) with a round attic window and a small chimney, cream plank walls, a blue door with a small porch and steps, a thatched lean-to on the right with hanging red cloth. "),
    "fac_oficina": dict(_fachada((124, 88), (124, 88)), src="godot/art/sprites/oficio_rua_encaixes.png", seed=9403, dest="godot/art/sprites/oficio_rua_encaixes.png", tipo="fachada",
        desc="A carpenter's workshop built like a barn: red board walls, a gambrel roof with brown shingles, big double doors with dark iron hinges, an open dark bay on the left under a low shed roof, a small window in the loft. "),
    "int_mercearia": dict(canvas=(256, 192), src="godot/art/sprites/interior_mercearia_f1.png", seed=9411, dest="godot/art/sprites/interior_mercearia_f1.png", tipo="interior",
        ref=(INT_CASA_D, None), finish=FINISH_INTERIOR, desc="A village grocery shop: shelves of jars on the back wall, two counters with scales in front, wooden barrels, flour sacks, plank floor. "),
    "int_teo": dict(canvas=(176, 144), src="godot/art/sprites/interior_teo_f1.png", seed=9412, dest="godot/art/sprites/interior_teo_f1.png", tipo="interior",
        ref=(INT_CASA_D, (176, 144)), finish=FINISH_INTERIOR, desc="A fisherman's cottage room: an iron stove with a pipe, a wash tub, a single bed with blue blanket, a small table with fish, pans hanging on the wall, a dark door at the left. "),
    "int_oficina": dict(canvas=(240, 160), src="godot/art/sprites/interior_oficina_f1.png", seed=9413, dest="godot/art/sprites/interior_oficina_f1.png", tipo="interior",
        ref=(INT_CASA_D, (240, 160)), finish=FINISH_INTERIOR, desc="A carpenter's workshop room: tools and wooden pieces on shelves on the back wall, a long work table in the middle, a lathe, a desk with a ledger, a small iron stove. "),
}


FINISH_PECA = ("Redraw ONLY this single {coisa} in the exact pixel art finish of the reference image: one pixel dark brown outline around every shape, hand placed "
               "dense texture, visible grain, soft darker shading on the lower and shaded sides and warm highlights on the top, rich warm saturated palette. "
               "Keep the same silhouette, proportions, size, position and the same main colors as the input; keep it at the same pixel scale. "
               "Do not copy or add anything else from the reference (no house, no flowers, no furniture). One object only, transparent background, no ground plane, no people, no animals.")
# caixas de referencia (px nativos): interior_casa_d 256x192 e casa_d 128x104
R_CAMA = ("godot/art/sprites/interior_casa_d.png", (22, 38, 92, 94))
R_MESA = ("godot/art/sprites/interior_casa_d.png", (20, 96, 92, 160))
R_FORNO = ("godot/art/sprites/interior_casa_d.png", (186, 48, 230, 92))
R_BARRIL = ("godot/art/sprites/interior_casa_d.png", (164, 54, 188, 82))
R_PEDRA = ("godot/art/sprites/interior_casa_d.png", (205, 128, 237, 166))
R_TORAS = ("godot/art/sprites/casa_d.png", (20, 62, 52, 94))
R_BANCO = ("godot/art/sprites/casa_d.png", (78, 76, 110, 104))
R_VEG = ("godot/art/sprites/casa_d.png", (92, 72, 128, 104))


def _peca(coisa, src, canvas, seed, ref, tipo, desc, dest=None):
    return dict(canvas=canvas, src=src if src.startswith("art_candidatos") else "godot/art/sprites/%s.png" % src, seed=seed, dest="godot/art/sprites/%s.png" % (dest or src), tipo=tipo, ref=ref,
                finish=FINISH_PECA.format(coisa=coisa), desc=desc)


PECAS.update({
    "mov_cama": _peca("bed", "teo_int_cama", (72, 56), 9431, R_CAMA, "objeto", "A narrow wooden single bed seen from the front with a patchwork blue blanket and a white pillow, dark wood frame posts. "),
    "mov_mesa": _peca("small wooden table", "teo_int_mesa", (72, 64), 9432, R_MESA, "objeto", "A small square wooden kitchen table with a cloth and a fish on a plate on top. "),
    "mov_fogao": _peca("iron wood stove", "teo_int_fogao", (44, 48), 9433, R_FORNO, "objeto", "A white plastered stove with a dark open fire mouth and a dark iron chimney pipe on top. "),
    "mov_cocho": _peca("wooden feeding trough", "mov_rural_cocho", (48, 32), 9434, R_BARRIL, "objeto", "A long wooden animal feeding trough made of vertical planks with a lighter rim. "),
    "obj_poco": _peca("stone water well", "poco_f1", (36, 44), 9435, R_PEDRA, "objeto", "A round stone water well with a small shingled roof on two wooden posts. "),
    "obj_lenha": _peca("log pile", "lenha_f1", (32, 32), 9436, R_TORAS, "objeto", "A neat stack of cut firewood logs with visible round cut ends and bark. "),
    "obj_banco": _peca("wooden garden bench", "banco_f1", (40, 32), 9437, R_BANCO, "objeto", "A wooden bench with two backrest planks and four legs. "),
    "obj_composteira": _peca("wooden compost bin", "composteira_vazia", (36, 32), 9438, R_BANCO, "objeto", "An open wooden compost box made of planks, empty, dark soil inside. "),
    "veg_arvore": _peca("tree", "arvore_a", (52, 64), 9441, R_VEG, "veg", "A broad leafy round oak tree with a thick brown trunk and roots, layered green leaf clumps. "),
    "veg_pinheiro": _peca("pine tree", "pinheiro_a", (36, 68), 9442, R_VEG, "veg", "A tall dark green conifer pine tree with layered drooping branches and a brown trunk base. "),
    "veg_arbusto": _peca("bush", "arbusto_c", (36, 32), 9443, R_VEG, "veg", "A small round green shrub with leaf clumps and a few lighter leaf highlights. "),
    "veg_junco": _peca("reed clump", "junco_b", (36, 32), 9444, R_VEG, "veg", "A clump of tall thin green reeds and a little brown cattail stalks growing from small stones. "),
    "veg_coqueiro": _peca("coconut palm tree", "coqueiro_f1", (36, 56), 9445, R_VEG, "veg", "A slender coconut palm with a curved trunk, long drooping fronds and a few coconuts, sandy base. "),
    "veg_baoba": _peca("baobab tree", "baoba_f1", (44, 56), 9446, R_VEG, "veg", "A baobab tree with a very thick bottle-shaped trunk and a flat wide crown of green leaves, sandy base. "),
})


# 2a rodada de fachadas (diretriz do Yan 15/12: projeto proprio por construcao; rejeitar mesma estrutura em outra cor). Fonte = ORIGINAIS preservados em antes/.
FINISH_FACHADA2 = ("Redraw this building in the exact pixel art finish of the reference house (same dark brown outline weight, hand placed shingles with lighter top edges, plank grain with nail dots, soft eave shadows, dense texture, rich warm palette), "
                   "but GIVE IT ITS OWN ARCHITECTURAL DESIGN with a clearly different outer silhouette, as described. Keep the same overall bounding box, the same single storey, and keep the entrance door at the same position. "
                   "Orthographic front elevation. Transparent background, no people, no animals.")
PECAS.update({
    "fac_mercearia2": dict(_fachada((128, 116)), src="art_candidatos/lote20/antes/mercearia_f5.png", seed=9451, dest="godot/art/sprites/mercearia_f5.png", tipo="fachada", finish=FINISH_FACHADA2,
        desc="A village grocery shop with a LOW hipped roof (four sloped sides, shallow pitch) in green shingles, a deep covered veranda across the whole front on wooden posts with a striped awning, a lower flat-roofed storeroom annex attached on the left side with its own small door, a brick chimney, white plastered walls with timber frame and a shop window with jars, glass door on the right. "),
    "fac_casa_teo3": dict(_fachada((104, 100), (104, 100)), src="art_candidatos/lote20/antes/oficio_rua_varanda.png", seed=9452, dest="godot/art/sprites/fachada_casa_teo_p20.png", tipo="fachada", finish=FINISH_FACHADA2,
        desc="A fisherman's cottage on tall wooden stilts with a steep asymmetric SALTBOX roof (a long slope on the left coming down low, a short slope on the right) in saturated cobalt blue shingles, cream plank walls, a blue door reached by a short wooden ladder-stair, a narrow porch, a small round window, red cloth hanging on a line. "),
    "fac_oficina2": dict(_fachada((124, 88), (124, 88)), src="art_candidatos/lote20/antes/oficio_rua_encaixes.png", seed=9453, dest="godot/art/sprites/fachada_oficina_p20.png", tipo="fachada", finish=FINISH_FACHADA2,
        desc="A carpenter's workshop with a SINGLE-SLOPED shed roof (monopitch, high on the left and sloping down to the right) in brown shingles, red board walls, a big sliding barn door with an iron rail, a tall brick chimney stack on the left, an open timber log-storage bay under a lean-to on the right, a small high window. "),
})

PECAS["fac_mercearia3"] = dict(PECAS["fac_mercearia2"], seed=9461,
    desc="A village grocery shop seen entirely inside the image with empty margin on all sides: a LOW hipped roof (four sloped sides, shallow pitch) in green shingles with a brick chimney, "
         "a striped awning over a big shop window with jars on display on the left, a white plastered wall with timber frame and a glass door on the right, and a small lower flat-roofed storeroom annex attached at the far right side with its own door. ")

PECAS["fac_mercearia4"] = dict(PECAS["fac_mercearia2"], seed=9471,
    desc="The same village grocery shop, same size and same layout, but its roof is a LOW hipped roof with green shingles and a brick chimney instead of the tall gable: keep the striped awning, the big shop window with jars on the left, the glass door on the right, white plastered wall with timber frame. The whole building must stay inside the same bounding box. ")


# Correcao de deriva de paleta (verde -> amarelo-oliva) detectada pelo check_capturas_mm26 (contraste sazonal do lago). Fonte = original em antes/.
KEEP_GREEN = (" IMPORTANT: keep exactly the same fresh saturated GREEN leaf and frond colors as the input image; do not shift greens to yellow or olive. ")
_antes = lambda n: "art_candidatos/lote20/antes/%s.png" % n
PECAS.update({
    "veg_junco2": _peca("reed clump", _antes("junco_b"), (36, 32), 9481, R_VEG, "veg", "A clump of tall thin fresh green reeds with a few brown cattail heads growing from small stones. " + KEEP_GREEN, dest="junco_b"),
    "veg_coqueiro2": _peca("coconut palm tree", _antes("coqueiro_f1"), (36, 56), 9482, R_VEG, "veg", "A slender coconut palm with a curved trunk, long drooping fresh green fronds and a few coconuts, sandy base. " + KEEP_GREEN, dest="coqueiro_f1"),
    "veg_arbusto2": _peca("bush", _antes("arbusto_c"), (36, 32), 9483, R_VEG, "veg", "A small round fresh green shrub with leaf clumps and lighter green leaf highlights. " + KEEP_GREEN, dest="arbusto_c"),
})


def b64png(im):
    buf = io.BytesIO(); im.save(buf, "PNG"); return {"base64": base64.b64encode(buf.getvalue()).decode()}


def preparar(pid):
    d = PECAS[pid]; TMP.mkdir(parents=True, exist_ok=True)
    W, H = d["canvas"]
    src = Image.open(ROOT / d["src"]).convert("RGBA")
    cv = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ox, oy = (W - src.width) // 2, H - src.height
    cv.paste(src, (ox, oy))
    f_src = TMP / f"{pid}_src.png"; cv.save(f_src)
    ref_path, crop = d["ref"]
    ref = Image.open(ROOT / ref_path).convert("RGBA")
    if crop:
        if len(crop) == 4:
            ref = ref.crop(tuple(crop))
        else:
            cw, ch = crop; x0 = (ref.width - cw) // 2; y0 = ref.height - ch
            ref = ref.crop((x0, y0, x0 + cw, y0 + ch))
        f_ref = TMP / f"{pid}_ref.png"; ref.save(f_ref)
        orig_ref = [ref_path]
    else:
        f_ref = ROOT / ref_path; orig_ref = ref_path
    return f_src.relative_to(ROOT).as_posix(), f_ref, orig_ref, (ox, oy), src.size


def corpo(pid):
    d = PECAS[pid]
    f_src, f_ref, orig_ref, _, _ = preparar(pid)
    img = Image.open(ROOT / f_src); ref = Image.open(f_ref)
    desc = d["desc"] + d["finish"]
    body = {"image": M.b64(f_src), "method": "reference", "reference_image": M.b64(f_ref if isinstance(orig_ref, str) else Path(f_ref).relative_to(ROOT).as_posix()),
            "description": desc, "no_background": d["tipo"] in ("fachada", "objeto", "veg"), "seed": d["seed"]}
    origens = {"/image": [d["src"]], "/reference_image": orig_ref}
    return body, origens, ("proflash_edit_g" if d["canvas"][0] * d["canvas"][1] >= 240 * 160 else "proflash_edit")


def gerar(pid):
    d = PECAS[pid]
    body, orig, chave = corpo(pid)
    cat = "arquitetura" if d["tipo"] in ("fachada", "interior") else ("vegetacao_terreno" if d["tipo"] == "veg" else "objetos_ui")
    ok, r, e = pl.paid(f"H3_p20_{pid}", "H3", cat, M.custo(chave), "/edit-image-pro-flash", body, note=d["desc"][:120], familia="construcao" if cat == "arquitetura" else "objeto",
                       origens=orig, custo_chave=chave)
    if not ok:
        return {"ok": False, "dry_run": bool((r or {}).get("dry_run")), "resposta": r}
    imgs = pl.images_in(r, [])
    if not imgs:
        return {"ok": False, "motivo": "sem_imagem"}
    im = Image.open(io.BytesIO(base64.b64decode(imgs[0]))).convert("RGBA")
    SAIDA.mkdir(parents=True, exist_ok=True)
    f = SAIDA / f"{pid}.png"; im.save(f)
    _, _, _, (ox, oy), (w, h) = preparar(pid)
    corte = im.crop((ox, oy, ox + w, oy + h)); fc = SAIDA / f"{pid}_corte.png"; corte.save(fc)
    return {"ok": True, "arquivo": str(f), "corte": str(fc), "tam": im.size, "entrada": e}


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); ap.add_argument("v"); ap.add_argument("--executar", action="store_true"); a = ap.parse_args()
    pl.TOKEN_ENV = "PIXELLAB_HTTP_TOKEN"
    os.environ["PL_GO"] = "0"
    r = gerar(a.v); print("dry:", {k: r.get(k) for k in ("ok", "dry_run")}, r.get("resposta") if not r.get("dry_run") else "")
    if not a.executar or not r.get("dry_run"):
        raise SystemExit(0)
    cod, msg = consultar(); print(msg, flush=True)
    if cod:
        raise SystemExit("Conciliar antes de pagar")
    os.environ["PL_GO"] = "1"
    r = gerar(a.v)
    print({k: r.get(k) for k in ("ok", "arquivo", "corte", "tam")})
