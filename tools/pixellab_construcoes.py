"""Estados visuais de construções por edição (lote 2, categoria buildings). Fonte: godot/art_pixellab/construcoes/<id>/original.png (cópia do exterior original, padded a múltiplo de 4).
  python tools/pixellab_construcoes.py <id> <estado> "<descrição>" <tentativa> [pixen|pro]   # pixen = 1 geração; pro = Pro Flash (5 gerações até 96 px)
Saída: godot/art_pixellab/construcoes/<id>/<estado>_<tentativa>.png"""
import json, sys, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
bid, estado, desc, tent = sys.argv[1:5]
mode = sys.argv[5] if len(sys.argv) > 5 else "pixen"
d = P.ART / "construcoes" / bid
src = d / "original.png"
body = {"image": P.b64(src), "description": desc, "no_background": True, "seed": 4100}
from PIL import Image
w, h = Image.open(src).size
if mode == "pixen":
    path, est = "/edit-image-pixen", 1
    body.update({"width": w, "height": h})
else:
    path, est = "/edit-image-pro-flash", 5
aid = f"constr_{bid}_{estado}_{tent}"
ok, r, e = P.paid(aid, "buildings", "lot2", est, path, body, note=f"{bid} {estado} ({mode})")
if ok:
    lr = r.get("last_response") or {}
    img = lr.get("image") or (lr.get("images") or [None])[0]
    if isinstance(img, dict): img = img.get("base64")
    (d / f"{estado}_{tent}.png").write_bytes(base64.b64decode(img))
    (d / f"{estado}_{tent}_resposta.json").write_text(json.dumps(r)[:200000])
    print("salvo", d / f"{estado}_{tent}.png")
else:
    (d / f"{estado}_{tent}_falha.json").write_text(json.dumps(r)[:50000])
