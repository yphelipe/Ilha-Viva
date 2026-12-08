"""python tools/gen_sprite.py <id> <w> <h> <categoria> "<descricao>" [seed] [view=low top-down]   (pixen, 1 geracao; fundo transparente)
Saida: godot/art/sprites/<id>.png + manifesto. Estilo comum vai no prefixo STYLE (uma linguagem so: paleta controlada, contorno seletivo, luz de cima-esquerda)."""
import base64, json, sys
sys.path.insert(0, "tools")
import pl, os
LOT = os.environ.get("LOT", "A")
STYLE = "cozy farm-sim pixel art, clean 1px dark-tinted selective outline, soft muted warm palette, top-left light, no noise, crisp pixels, "
rid, w, h, cat, desc = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4], sys.argv[5]
seed = int(sys.argv[6]) if len(sys.argv) > 6 and sys.argv[6].isdigit() else None
view = sys.argv[7] if len(sys.argv) > 7 else "low top-down"
body = {"description": STYLE + desc, "image_size": {"width": w, "height": h}, "no_background": not bool(__import__("os").environ.get("OPAQUE")), "view": view, "outline": "selective outline", "detail": "medium detail"}
if seed is not None:
    body["seed"] = seed
import os
ENGINE = os.environ.get("ENGINE", "pixen")   # pixen | pixflux (pixflux: isometric=false e color_image = paleta forcada da familia)
if ENGINE == "pixflux":
    body["isometric"] = False
    body.pop("outline", None) if False else None
    if os.environ.get("COLOR_REF"):
        body["color_image"] = {"type": "base64", "base64": base64.b64encode(open(os.environ["COLOR_REF"], "rb").read()).decode()}
ok, r, e = pl.paid(f"{LOT}_{rid}", LOT, cat, 1, "/create-image-" + ENGINE, body, note=desc[:120])
imgs = pl.images_in(r, [])
if ok and imgs:
    out = pl.ROOT / "godot/art/sprites" / f"{rid}.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    raw = base64.b64decode(imgs[0])
    if not __import__("os").environ.get("NOTRIM"):   # so recorte da caixa transparente (ancora no pe do objeto); nenhum pixel e alterado
        import io
        from PIL import Image
        im = Image.open(io.BytesIO(raw)).convert("RGBA"); bb = im.getbbox()
        if bb:
            buf = io.BytesIO(); im.crop(bb).save(buf, "PNG"); raw = buf.getvalue()
    out.write_bytes(raw)
    pl.register(f"sprites/{rid}", str(out.relative_to(pl.ROOT)), e, "PixelLab /create-image-pixen", desc[:120])
    print("salvo", out, pl.png_size(out.read_bytes()))
else:
    print("sem imagem", ok, list(r.keys()) if isinstance(r, dict) else r)
