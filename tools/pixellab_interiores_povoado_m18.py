"""M18: peças exclusivas dos interiores do povoado (4 gerações create-image-pixen, 1 crédito cada, fase lot4/gate 2). O resto da mobília reaproveita arte PixelLab já aprovada.
Mesmo estilo dos móveis aprovados (view low top-down, contorno de cor única)."""
import sys, base64, json
sys.path.insert(0, 'tools')
import pixellab_client as P
common = {"view": "low top-down", "outline": "single color outline", "detail": "highly detailed", "no_background": True}
JOBS = [
 ("balcao_venda", "wooden shop counter with a brass balance scale, a small cash box, jars of preserves and a basket of eggs on top, rural general store furniture, naturalistic detailed pixel art", (64, 40), 801),
 ("forja_bigorna", "small blacksmith corner with a stone forge glowing orange coals, an iron anvil and a quench bucket, rural workshop, naturalistic detailed pixel art", (64, 48), 802),
 ("maca_consulta", "simple wooden examination table with a folded blanket and a wooden medicine cabinet beside it holding bottles and bandages, rural veterinary clinic furniture, naturalistic detailed pixel art", (64, 48), 803),
 ("caixas_mercado", "stacked wooden produce crates full of apples, carrots and cabbages with a price board, rural market stall furniture, naturalistic detailed pixel art", (56, 44), 804),
]
out = P.ART / "m18" / "povoado"
out.mkdir(parents=True, exist_ok=True)
for name, desc, (w, h), seed in JOBS:
    dest = out / f"{name}_v1.png"
    if dest.exists():
        continue
    body = dict(common); body.update({"description": desc, "image_size": {"width": w, "height": h}, "seed": seed})
    ok, r, e = P.paid(f"m18_interior_{name}_a", "furniture_objects", "lot4", 1, "/create-image-pixen", body, note=f"M18 interior povoado {name}")
    if ok:
        img = (r.get("last_response") or r).get("image") or (r.get("last_response") or {}).get("images", [None])[0]
        raw = base64.b64decode(img["base64"] if isinstance(img, dict) else img)
        dest.write_bytes(raw)
        print(name, "ok", flush=True)
    else:
        print(name, "FALHOU", json.dumps(r)[:200], flush=True)
