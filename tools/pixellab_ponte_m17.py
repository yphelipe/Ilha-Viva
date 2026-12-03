"""M17 ponte e placa 100% PixelLab (substitui os recortes assados do chão original). 1 geração por peça (pixen, fundo transparente, terrain_flora/lot4).
  python tools/pixellab_ponte_m17.py ponte|placa [tentativa]  ->  godot/art_pixellab/m15/construcoes/<id>_<tentativa>.png"""
import sys, json, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
SPEC = {
 "ponte": (112, 48, "straight horizontal wooden plank bridge deck viewed straight down from directly above, perfectly rectangular and axis-aligned, not isometric, not diagonal, weathered brown planks running side to side, a wooden rail with posts along the top edge and along the bottom edge, small stone blocks at the left and right ends, rustic, painterly natural colors, no water, no grass"),
 "placa": (24, 24, "classic wooden signpost: one thin vertical post standing upright with a single rectangular plank sign nailed near the top, the plank has a pointed arrow end on the left side, weathered brown wood, rustic farm, natural colors, no ground"),
}
fid = sys.argv[1]; tent = sys.argv[2] if len(sys.argv) > 2 else "a"
w, h, desc = SPEC[fid]
body = {"description": desc, "image_size": {"width": w, "height": h}, "no_background": True, "view": ("high top-down" if fid == "ponte" else "side"), "outline": "selective outline", "detail": "highly detailed", "seed": 5717 if fid == "ponte" else 7718}
ok, r, e = P.paid(f"m17_{fid}_{tent}", "terrain_flora", "lot4", 1, "/create-image-pixen", body, note=f"M17 {fid} PixelLab (substitui recorte legado)")
d = P.ART / "m17" / "ponte"; d.mkdir(parents=True, exist_ok=True)
(d / f"{fid}_{tent}_resposta.json").write_text(json.dumps(r)[:2_000_000])
img = (r.get("last_response") or r).get("image") or (r.get("last_response") or {}).get("images", [None])[0]
if isinstance(img, dict): img = img.get("base64")
if ok and img:
    (d / f"{fid}_{tent}.png").write_bytes(base64.b64decode(img)); print("ok", fid, d / f"{fid}_{tent}.png")
else:
    print("falhou", json.dumps(r)[:300])
