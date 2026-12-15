"""Casa das Poedeiras e pecas da ampliacao via PixelLab pro-flash a partir da casa_d (origem PixelLab comprovada, referencia de traco aprovada).
python tools/arte_proflash.py <variante> [--executar]   (sem --executar = so dry-run validado, nada e pago)
Rotas: edit (edita a casa_d em texto) e create (cria com style_image=casa_d). O resultado e sempre CANDIDATO (art_candidatos/proflash)."""
import argparse, base64, io, os
from pathlib import Path
from PIL import Image
import pl, pl_metodo as M
from pixellab_saldo import consultar

CASA_D = "godot/art/sprites/casa_d.png"
ROOT = pl.ROOT
ESTILO = ("Keep exactly the pixel art finish of the reference house: same black outline weight, same hand placed shingle rows with lighter top edges, "
          "same plank texture, same warm brown and ochre palette, same soft dark shading, orthographic front elevation. ")
V = {
 "e1": ("edit", 9101, ESTILO + "Turn this farmhouse into a small wooden hen house: remove the chimney and the dormer, make the building lower and wider, "
        "keep the same shingle roof and plank walls, one small human plank door at the left, a low chicken hatch with a short plank ramp at the right, "
        "a small hay hatch under the roof ridge, stone base. No people, no animals, transparent background."),
 "e2": ("edit", 9102, ESTILO + "Redraw this house as a long low chicken coop with the same roof shingles and wall boards, no chimney, no dormer, "
        "human door at the left, small hen pop-hole with ramp at the right, shuttered window, fieldstone base. Transparent background."),
 "c2": ("create", 9112, ESTILO + "A compact wooden hen house, 6 meters wide, long wall facing the viewer straight on, low shingle roof with a small hay hatch under the ridge, "
        "horizontal plank walls, a human plank door at the left, a low hen pop-hole with a short plank ramp at the right, stone base, no chimney, no dormer window."),
 "c3": ("create", 9113, ESTILO + "A compact wooden hen house, 6 meters wide, long wall facing the viewer straight on, low shingle roof with a small hay hatch under the ridge, "
        "horizontal plank walls, a human plank door at the left, a low hen pop-hole with a short plank ramp at the right, stone base, no chimney, no dormer window. "
        "Empty building only: no animals, no chickens, no people, no props, no plants in front."),
 "c4": ("create", 9114, ESTILO + "A compact wooden hen house filling the whole canvas, long wall facing the viewer straight on, low shingle roof with a small hay hatch under the ridge, "
        "horizontal plank walls, a human plank door at the left, a low hen pop-hole with a short plank ramp at the right, stone base, no chimney, no dormer window. "
        "Empty building only: no animals, no chickens, no people, no props, no plants in front."),
 "c5": ("create", 9115, ESTILO + "A compact wooden hen house filling the whole canvas from the roof ridge down to the stone base, a taller shingle roof with a small hay hatch under the ridge, long wall facing the viewer straight on, "
        "horizontal plank walls, a human plank door at the left, a low hen pop-hole with a short plank ramp at the right, no chimney, no dormer window. "
        "Empty building only: no animals, no chickens, no people, no props, no plants in front."),
 "c6": ("create", 9116, ESTILO + "A compact wooden hen house that fills the canvas from top to bottom, tall shingle roof with a small hay hatch under the ridge, horizontal plank walls, "
        "a human plank door at the left, a low hen pop-hole with a short plank ramp at the right, stone base. Empty building only: no animals, no people, no props."),
 "c1": ("create", 9111, ESTILO + "A small rustic wooden hen house, long wall facing the viewer straight on, roof ridge horizontal, shingle roof, plank walls, "
        "plank door at the left, hen pop-hole with a short ramp at the right, shuttered window, stone base, no chimney."),
}

TAM = {"c1": (96, 80), "c2": (96, 80), "c3": (96, 80), "c4": (96, 64), "c5": (96, 68), "c6": (96, 68)}

def recorte_estilo(w, h):
    """Recorte (sem reamostrar) da casa_d: a API exige style_image <= canvas; o recorte mantem a grade de pixels. Declarado como imagem derivada da casa_d."""
    im = Image.open(ROOT / CASA_D).convert("RGBA")
    x0, y0, x1, y1 = im.getbbox()
    c = im.crop((x0 + max(0, (x1 - x0 - w) // 2), y0 + max(0, (y1 - y0 - h)), x0 + max(0, (x1 - x0 - w) // 2) + w, y0 + max(0, (y1 - y0 - h)) + h))
    f = ROOT / f".pl_tmp/estilo_casa_d_{w}x{h}.png"; f.parent.mkdir(parents=True, exist_ok=True); c.save(f)
    return f.relative_to(ROOT).as_posix()

C4 = "art_candidatos/proflash/galinheiro_pf_c4.png"
MANTER = " Keep every other pixel of the building exactly as it is: same roof, walls, door, hatch, ramp and stone base. Transparent background, no animals, no people."
V.update({
 "amp_abrigo": ("amp", 9201, "Add a small lean-to shelter over the human plank door at the left: two wooden posts and a short shingle roof sloping outward, with a neat stack of hay bales beside the door." + MANTER),
 "amp_alpendre": ("amp", 9202, "Add a covered porch over the hen hatch and its ramp at the right: two wooden posts and a short shingle roof sloping outward, shingles like the main roof." + MANTER),
 "amp_obra1": ("amp", 9203, "Show the left half of the hen house under construction: a wooden scaffold with vertical posts and cross planks in front of the left part of the roof and wall, stacked loose boards on top." + MANTER),
 "amp_obra2": ("amp", 9204, "Show the right half of the hen house under construction: a wooden scaffold with vertical posts and cross planks around the hatch and the right part of the roof, stacked loose boards on top." + MANTER),
})

ABR = "art_candidatos/proflash/galinheiro_pf_amp_abrigo.png"
C5 = "art_candidatos/proflash/galinheiro_pf_c5.png"
ABG = "art_candidatos/proflash/galinheiro_pf_amp_g_abrigo.png"
LADO_E = "Add a small lean-to shelter over the human plank door at the left: two wooden posts and a short shingle roof sloping outward, with a neat stack of hay bales beside the door."
V.update({
 "amp_g_abrigo": ("ampg", 9301, LADO_E + MANTER),
 "amp_g_obra1": ("ampg", 9302, "Show the left half of the hen house under construction: a wooden scaffold with vertical posts and cross planks in front of the left part of the roof and wall, stacked loose boards on top." + MANTER),
 "amp_g_completo": ("ampg2", 9303, "Add a covered porch over the hen hatch and its ramp at the right: two wooden posts and a short shingle roof sloping outward, shingles like the main roof. Keep the lean-to shelter and the hay bales at the left exactly as they are." + MANTER),
 "amp_g_obra2": ("ampg2", 9304, "Show the right half under construction: a wooden scaffold with vertical posts and cross planks around the hatch and the right part of the roof, stacked loose boards on top. Keep the lean-to shelter and the hay bales at the left exactly as they are." + MANTER),
})
V.update({
 "amp_completo": ("amp2", 9205, "Add a covered porch over the hen hatch and its ramp at the right: two wooden posts and a short shingle roof sloping outward, shingles like the main roof. Keep the lean-to shelter and the hay bales at the left exactly as they are." + MANTER),
 "amp_obra2b": ("amp2", 9206, "Show the right half under construction: a wooden scaffold with vertical posts and cross planks around the hatch and the right part of the roof, stacked loose boards on top. Keep the lean-to shelter and the hay bales at the left exactly as they are." + MANTER),
})

def corpo(v):
    modo, seed, desc = V[v]
    if modo in ("amp", "amp2", "ampg", "ampg2"):
        ref = {"amp": C4, "amp2": ABR, "ampg": C5, "ampg2": ABG}[modo]
        return "/edit-image-pro-flash", "proflash_edit", {"image": M.b64(ref), "method": "text", "description": desc, "no_background": True, "seed": seed}, {"/image": ref}
    img = M.b64(CASA_D)
    if modo == "edit":
        return "/edit-image-pro-flash", "proflash_edit", {"image": img, "method": "text", "description": desc, "no_background": True, "seed": seed}, {"/image": CASA_D}
    tw, th = TAM[v]; rec = recorte_estilo(tw, th)
    return "/create-image-pro-flash", "proflash_create", {"description": desc, "image_size": {"width": tw, "height": th}, "no_background": True, "seed": seed,
        "style_image": {"image": M.b64(rec), "size": {"width": tw, "height": th}, "usage_description": "style reference: outline, shingles, planks, shading and palette"},
        "style_options": {"color_palette": True, "outline": True, "detail": True, "shading": True}}, {"/style_image/image": [CASA_D]}

def gerar(v):
    ep, chave, body, orig = corpo(v)
    ok, r, e = pl.paid((f"H3_galinheiro_pf_{v}"), "H3", "arquitetura", M.custo(chave), ep, body, note=V[v][2][:120], familia="construcao", origens=orig, custo_chave=chave)
    if not ok:
        return {"ok": False, "dry_run": bool((r or {}).get("dry_run")), "resposta": r}
    imgs = pl.images_in(r, [])
    if not imgs:
        return {"ok": False, "motivo": "sem_imagem"}
    im = Image.open(io.BytesIO(base64.b64decode(imgs[0]))).convert("RGBA")
    out = ROOT / "art_candidatos/proflash"; out.mkdir(parents=True, exist_ok=True)
    f = out / f"galinheiro_pf_{v}.png"; im.save(f)
    return {"ok": True, "arquivo": str(f), "tam": im.size, "bbox": im.getbbox(), "entrada": e}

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
    print({k: r.get(k) for k in ("ok", "arquivo", "tam", "bbox")})
