"""M18 vegetação de margem de rio 100% PixelLab (substitui a repetição de juncos altos com base laranja). 1 geração por peça (pixen, fundo transparente, terrain_flora/lot4).
  python tools/pixellab_margem_m18.py <id> [tentativa]  ->  godot/art_pixellab/m18/margem/<id>_<tentativa>.png"""
import sys, json, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
COMUM = ", viewed from a slightly raised front angle like a classic farming game, painterly natural colors, selective outline, no ground tile, no water, no shadow"
SPEC = {
 "junco_baixo": (32, 32, "small low clump of green marsh sedge with a few thin curved blades, dark wet mud and tiny pebbles at the base, no flowers, no seed heads"),
 "taboa_dupla": (32, 40, "two or three cattail plants of different heights, brown velvet seed heads, long green leaves, base with dark mud and green sprouts, no orange"),
 "capim_arqueado": (32, 32, "arching marsh grass clump with slender drooping blades, olive and yellow green, small muddy soil base"),
 "iris_amarelo": (32, 32, "yellow flag iris plant, sword shaped green leaves and two yellow flowers, roots end in a small rounded tuft of dark wet soil, no square soil patch, no ground slab"),
 "pedras_musgo": (32, 32, "three small wet river stones partly covered in green moss with a little wet mud between them"),
 "galho_caido": (48, 32, "weathered driftwood branch with a few moss patches and small twigs lying on the ground"),
}
fid = sys.argv[1]; tent = sys.argv[2] if len(sys.argv) > 2 else "a"
w, h, desc = SPEC[fid]
seed = 1800 + sum(map(ord, fid)) % 900
body = {"description": desc + COMUM, "image_size": {"width": w, "height": h}, "no_background": True, "view": "low top-down", "outline": "selective outline", "detail": "highly detailed", "seed": seed}
ok, r, e = P.paid(f"m18_margem_{fid}_{tent}", "terrain_flora", "lot4", 1, "/create-image-pixen", body, note=f"M18 margem {fid} PixelLab")
d = P.ART / "m18" / "margem"; d.mkdir(parents=True, exist_ok=True)
(d / f"{fid}_{tent}_resposta.json").write_text(json.dumps(r)[:2_000_000])
img = (r.get("last_response") or r).get("image") or (r.get("last_response") or {}).get("images", [None])[0]
if isinstance(img, dict): img = img.get("base64")
if ok and img:
    (d / f"{fid}_{tent}.png").write_bytes(base64.b64decode(img)); print("ok", fid, d / f"{fid}_{tent}.png")
else:
    print("falhou", json.dumps(r)[:300])
