"""Peças de interior de celeiro, galinheiro e depósito (M11, fase lot2/construções: 7 gerações create-image-pixen, 1 cada).
Mesmo estilo dos móveis aprovados (view low top-down, contorno de cor única, sombreamento médio)."""
import sys, base64, json
sys.path.insert(0, 'tools')
import pixellab_client as P
common = {"view": "low top-down", "outline": "single color outline", "detail": "highly detailed", "no_background": True}
JOBS = [
 ("baia", "wooden livestock stall with two plank rails and a pile of golden straw inside, rustic barn furniture, naturalistic detailed pixel art", (64, 48), 501),
 ("bancada", "sturdy wooden workbench with a vise, a hand saw, a hammer and a few boards, rustic carpenter workshop furniture, naturalistic detailed pixel art", (56, 40), 502),
 ("poleiro", "wooden hen roost with two horizontal perch bars on posts and straw below, farm coop furniture, naturalistic detailed pixel art", (48, 40), 503),
 ("prateleira", "tall rustic wooden storage shelf holding preserve jars, small crates and a folded grain sack, farm pantry furniture, naturalistic detailed pixel art", (48, 56), 504),
 ("barris_sacas", "two oak barrels with iron hoops and a stack of burlap grain sacks, farm storage, naturalistic detailed pixel art", (48, 40), 505),
 ("carroca_feno", "small two-wheeled wooden hay cart loaded with hay and a pitchfork leaning on it, farm equipment, naturalistic detailed pixel art", (64, 44), 506),
 ("banco_balde", "three-legged wooden milking stool next to a galvanized metal milk pail, farm dairy equipment, naturalistic detailed pixel art", (32, 32), 507)]
out = P.ART / "furniture"
for name, desc, (w, h), seed in JOBS:
    dest = out / f"{name}_v1.png"
    if dest.exists():
        continue
    body = dict(common); body.update({"description": desc, "image_size": {"width": w, "height": h}, "seed": seed})
    ok, r, e = P.paid(f"interior_{name}_c", "buildings", "lot2", 1, "/create-image-pixen", body, note=f"interior {name}")
    if ok:
        img = (r.get("last_response") or r).get("image") or (r.get("last_response") or {}).get("images", [None])[0]
        raw = base64.b64decode(img["base64"] if isinstance(img, dict) else img)
        dest.write_bytes(raw)
        print(name, "ok", flush=True)
    else:
        print(name, "FALHOU", json.dumps(r)[:200], flush=True)
