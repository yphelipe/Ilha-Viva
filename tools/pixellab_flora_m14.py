"""M14 flora sazonal (categoria terrain_flora, fase lot2: sobras da paisagem (21 restantes no início do M14)). 1 geração por espécie (pixen, fundo transparente).
  python tools/pixellab_flora_m14.py <id> [tentativa]   ->  godot/art_pixellab/paisagem/flora_<id>_<tentativa>/img_00.png
O guard de orçamento (pixellab_client.paid) bloqueia acima do teto; ids que falham não são reutilizados (sufixo de tentativa)."""
import sys, json, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
OUT = P.ART / "paisagem"
BASE = "pixel art wildflower, game prop on transparent background, no ground, no soil block, soft natural colors, "
SPEC = {
 "girassol":  (32, 48, BASE + "three tall sunflowers with big yellow petals and brown centres on thick green stems with large leaves"),
 "tulipa":    (32, 32, BASE + "a small cluster of five tulips, red and yellow cups on slender green stems with long leaves"),
 "margarida": (32, 32, BASE + "a clump of white daisies with yellow centres and small green leaves"),
 "papoula":   (32, 32, BASE + "a clump of red poppies with dark centres and thin green stems"),
 "lavanda":   (32, 32, BASE + "a lavender plant with several purple flower spikes and grey-green leaves"),
 "aster":     (32, 32, BASE + "autumn asters, a clump of small purple and pink star flowers with dry golden-green stems"),
 "abobora":   (32, 32, BASE + "two round orange pumpkins on a small vine with curly tendrils and broad leaves"),
 "cogumelos": (32, 32, BASE + "a cluster of brown and orange forest mushrooms of different sizes with pale stems"),
 "campanula": (32, 32, BASE + "snowdrops, a few white drooping bell flowers on thin stems pushing out of a small patch of snow"),
 "folhas":    (32, 32, BASE + "a small loose pile of fallen autumn leaves in orange, red and yellow"),
}
fid = sys.argv[1]
tent = sys.argv[2] if len(sys.argv) > 2 else "v1"
w, h, desc = SPEC[fid]
body = {"description": desc, "image_size": {"width": w, "height": h}, "no_background": True, "view": "high top-down", "outline": "selective outline", "detail": "highly detailed"}
ok, r, e = P.paid(f"paisagem_flora_{fid}_{tent}", "terrain_flora", "lot2", 1, "/create-image-pixen", body, note=f"flora M14 {fid}")
d = OUT / f"flora_{fid}_{tent}"; d.mkdir(parents=True, exist_ok=True)
(d / "resposta.json").write_text(json.dumps(r)[:2_000_000])
def walk(o, acc):
    if isinstance(o, dict):
        for v in o.values(): walk(v, acc)
    elif isinstance(o, list):
        for v in o: walk(v, acc)
    elif isinstance(o, str) and len(o) > 200 and o[:8] == "iVBORw0K": acc.append(o)
imgs = []; walk(r, imgs)
for i, s in enumerate(imgs): (d / f"img_{i:02}.png").write_bytes(base64.b64decode(s))
print(fid, ok, len(imgs), "imagens ->", d)
