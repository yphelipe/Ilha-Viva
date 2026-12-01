"""Paisagem do lote 2 (categoria terrain_flora). Resposta crua é gravada ANTES de decodificar (lição M07).
  python tools/pixellab_paisagem.py tileset <id> "<terreno inferior>" "<terreno superior>" ["<transição>"] [tile=32]   # 1 geração (pixen)
  python tools/pixellab_paisagem.py sprite <id> <w> <h> "<descrição>" [seed]                                           # 1 geração (pixen, fundo transparente)
Saídas em godot/art_pixellab/paisagem/<id>/ ."""
import json, sys, base64, re
sys.path.insert(0, 'tools')
import pixellab_client as P
OUT = P.ART / "paisagem"
def b64s(o, acc):
    if isinstance(o, dict):
        for k, v in o.items(): b64s(v, acc)
    elif isinstance(o, list):
        for v in o: b64s(v, acc)
    elif isinstance(o, str) and len(o) > 200 and o[:8] in ("iVBORw0K",): acc.append(o)
    elif isinstance(o, dict): pass
def dump(rid, ok, r):
    d = OUT / rid; d.mkdir(parents=True, exist_ok=True)
    (d / "resposta.json").write_text(json.dumps(r)[:4_000_000])
    imgs = []; b64s(r, imgs)
    for i, s in enumerate(imgs):
        (d / f"img_{i:02}.png").write_bytes(base64.b64decode(s))
    print("salvo", d, len(imgs), "imagens")
mode = sys.argv[1]
if mode == "tileset":
    rid, low, up = sys.argv[2], sys.argv[3], sys.argv[4]
    trans = sys.argv[5] if len(sys.argv) > 5 and not sys.argv[5].isdigit() else None
    ts = int(sys.argv[-1]) if sys.argv[-1].isdigit() else 32
    body = {"lower_description": low, "upper_description": up, "tile_size": {"width": ts, "height": ts}, "mode": "standard", "view": "high top-down", "transition_size": 0.0}
    if trans: body["transition_description"] = trans; body["transition_size"] = 0.25
    import os
    if os.environ.get("PL_OUTLINE"): body["outline"] = os.environ["PL_OUTLINE"]
    if os.environ.get("PL_SHADING"): body["shading"] = os.environ["PL_SHADING"]
    if os.environ.get("PL_RAGGED"): body["raggedness"] = float(os.environ["PL_RAGGED"])
    ok, r, e = P.paid(f"paisagem_{rid}", "terrain_flora", "lot2", 1, "/create-tileset", body, note=f"tileset {low} / {up}")
    dump(rid, ok, r)
    tid = (r.get("last_response") or {}).get("tileset_id") if isinstance(r, dict) else None
    if ok and tid:
        st, ts = P.call("GET", f"/tilesets/{tid}")                  # leitura gratuita do tileset concluído
        d = OUT / rid; (d / "tileset.json").write_text(json.dumps(ts)[:6_000_000])
        for tl in ts["tileset"]["tiles"]:
            im = tl["image"]; b = im.get("base64") if isinstance(im, dict) else im
            (d / f"tile_r{tl['original_position']['row']}c{tl['original_position']['col']}_{tl['corners']['NW'][0]}{tl['corners']['NE'][0]}{tl['corners']['SW'][0]}{tl['corners']['SE'][0]}.png").write_bytes(base64.b64decode(b))
        print("tiles salvos:", len(ts["tileset"]["tiles"]))
elif mode == "sprite":
    rid, w, h, desc = sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
    body = {"description": desc, "image_size": {"width": w, "height": h}, "no_background": True, "view": "high top-down", "outline": "selective outline", "detail": "highly detailed"}
    if len(sys.argv) > 6 and sys.argv[6].isdigit(): body["seed"] = int(sys.argv[6])
    if len(sys.argv) > 7: body["view"] = sys.argv[7]                 # side | low top-down | high top-down
    if len(sys.argv) > 8: body["outline"] = sys.argv[8]
    ok, r, e = P.paid(f"paisagem_{rid}", "terrain_flora", "lot2", 1, "/create-image-pixen", body, note=f"sprite {desc[:60]}")
    dump(rid, ok, r)
