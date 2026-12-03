"""M17 solos distintos por região (IV-04): tilesets Wang grama -> solo (1 geração cada, categoria terrain_flora, fase lot4 da autorização M15).
  python tools/pixellab_solos_m17.py <id> "<descrição do solo superior>" [tile=16]
Mesma grama-base dos tilesets aprovados do lote 2 (para costurar sem salto). Resposta crua gravada antes de decodificar. Saída: godot/art_pixellab/paisagem/<id>/."""
import json, sys, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
OUT = P.ART / "paisagem"
LOW = "lush green meadow grass with tiny clover and a few small wildflowers, muted natural olive greens, top-down"
def main():
    rid, up = sys.argv[1], sys.argv[2]
    ts = int(sys.argv[3]) if len(sys.argv) > 3 else 16
    body = {"lower_description": LOW, "upper_description": up, "tile_size": {"width": ts, "height": ts}, "mode": "standard", "view": "high top-down", "transition_size": 0.0}
    ok, r, e = P.paid(f"m17_solo_{rid}", "terrain_flora", "lot4", 1, "/create-tileset", body, note=f"M17 solo {rid}: {up[:70]}")
    d = OUT / rid; d.mkdir(parents=True, exist_ok=True)
    (d / "resposta.json").write_text(json.dumps(r)[:4_000_000])
    tid = (r.get("last_response") or {}).get("tileset_id") if isinstance(r, dict) else None
    if ok and tid:
        st, tj = P.call("GET", f"/tilesets/{tid}")
        (d / "tileset.json").write_text(json.dumps(tj)[:6_000_000])
        for tl in tj["tileset"]["tiles"]:
            im = tl["image"]; b = im.get("base64") if isinstance(im, dict) else im
            c = tl["corners"]
            (d / f"tile_{c['NW'][0]}{c['NE'][0]}{c['SW'][0]}{c['SE'][0]}_r{tl['original_position']['row']}c{tl['original_position']['col']}.png").write_bytes(base64.b64decode(b))
        print("tiles salvos:", len(tj["tileset"]["tiles"]), d)
    else:
        print("sem tileset (ok=%s)" % ok)
main()
