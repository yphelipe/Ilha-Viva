"""python tools/gen_tileset.py <id> "<inferior>" "<superior>" [tile=16]  (1 geracao, lote A/terreno). Salva tiles em godot/art/terrain/<id>/ e registra no manifesto."""
import json, sys, base64, os
sys.path.insert(0, "tools")
import pl
rid, low, up = sys.argv[1], sys.argv[2], sys.argv[3]
ts = int(sys.argv[4]) if len(sys.argv) > 4 else 16
body = {"lower_description": low, "upper_description": up, "tile_size": {"width": ts, "height": ts}, "mode": "standard", "view": os.environ.get("VIEW", "high top-down"), "transition_size": 0.0,
        "outline": "lineless", "shading": "basic shading"}
import os
if os.environ.get("LOWER_REF"):   # PNG de referencia do terreno base (grama aprovada) -> mesma textura/paleta entre tilesets
    body["lower_reference_image"] = {"type": "base64", "base64": base64.b64encode(open(os.environ["LOWER_REF"], "rb").read()).decode()}
if os.environ.get("LOWER_ID"):   # reaproveita o terreno BASE (grama) de outro tileset -> mesma textura em todos os tilesets
    body["lower_base_tile_id"] = os.environ["LOWER_ID"]
LOT, CAT = os.environ.get("LOT", "A"), os.environ.get("CATEGORIA", "terreno")   # MM10: lote/categoria do ledger (lote D = vegetacao)
candidato = os.getenv("CANDIDATO") == "1"
if candidato:
    receitas = json.loads((pl.ROOT / "tools/terrenos_mm29.json").read_text())
    if rid in receitas:
        body.update(receitas[rid])
        low, up = body["lower_description"], body["upper_description"]
base = "art_candidatos/terrain" if candidato else "godot/art/terrain"
d = pl.ROOT / base / rid
if d.exists():
    sys.exit("Destino existente, preserve o original.")
ok, r, e = pl.paid(f"{LOT}_tileset_{rid}", LOT, CAT, 1, "/create-tileset", body, note=f"tileset {low} / {up} {ts}px")
tid = (r.get("last_response") or {}).get("tileset_id") if isinstance(r, dict) else None
print("ok", ok, "tileset_id", tid, list(r.keys())[:8] if isinstance(r, dict) else None)
if ok and tid:
    st, t = pl.call("GET", f"/tilesets/{tid}")
    prefixo = "candidatos/terrain" if candidato else "terrain"
    d.mkdir(parents=True, exist_ok=True)
    if not candidato: (d / "tileset.json").write_text(json.dumps(t)[:6_000_000])
    n = 0
    for tl in t["tileset"]["tiles"]:
        im = tl["image"]; b = im.get("base64") if isinstance(im, dict) else im
        c = tl["corners"]
        key = "".join(c[k][0] for k in ("NW", "NE", "SW", "SE"))   # rotulo bruto da API; normalizado por conteudo logo abaixo (l = base/grama, u = especial)
        (d / f"{key}.png").write_bytes(base64.b64decode(b)); n += 1
    import norm_tileset
    if not candidato: print("normalizacao", norm_tileset.normalizar(d))
    print("tiles", n, sorted(p.name for p in d.glob("*.png")))
    for p in d.glob("*.png"):
        pl.register(f"{prefixo}/{rid}/{p.stem}", str(p.relative_to(pl.ROOT)), e, f"PixelLab /create-tileset tileset_id={tid}")
