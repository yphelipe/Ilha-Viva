"""python tools/gen_sprite.py <id> <w> <h> <categoria> "<descricao>" [seed] [view=low top-down]   (pixen, 1 geracao; fundo transparente)
Saida: godot/art/sprites/<id>.png + manifesto. Estilo comum vai no prefixo STYLE (uma linguagem so: paleta controlada, contorno seletivo, luz de cima-esquerda)."""
import base64, json, sys
sys.path.insert(0, "tools")
import pl
STYLE = "cozy farm-sim pixel art, clean 1px dark-tinted selective outline, soft muted warm palette, top-left light, no noise, crisp pixels, "
rid, w, h, cat, desc = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4], sys.argv[5]
seed = int(sys.argv[6]) if len(sys.argv) > 6 and sys.argv[6].isdigit() else None
view = sys.argv[7] if len(sys.argv) > 7 else "low top-down"
body = {"description": STYLE + desc, "image_size": {"width": w, "height": h}, "no_background": not bool(__import__("os").environ.get("OPAQUE")), "view": view, "outline": "selective outline", "detail": "medium detail"}
if seed is not None:
    body["seed"] = seed
ok, r, e = pl.paid(f"A_{rid}", "A", cat, 1, "/create-image-pixen", body, note=desc[:120])
imgs = pl.images_in(r, [])
if ok and imgs:
    out = pl.ROOT / "godot/art/sprites" / f"{rid}.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(base64.b64decode(imgs[0]))
    pl.register(f"sprites/{rid}", str(out.relative_to(pl.ROOT)), e, "PixelLab /create-image-pixen", desc[:120])
    print("salvo", out, pl.png_size(out.read_bytes()))
else:
    print("sem imagem", ok, list(r.keys()) if isinstance(r, dict) else r)
