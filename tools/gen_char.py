"""python tools/gen_char.py <id> <canvas> "<descricao>" [seed]   -> /create-character-v3 (2 geracoes). Baixa as rotacoes (zip do personagem) para godot/art/characters/<id>/ e registra."""
import io, json, sys, zipfile, urllib.request, hashlib
sys.path.insert(0, "tools")
import pl, os
LOT = os.environ.get("LOT", "A")
STYLE = "cozy farm-sim pixel art character, clean selective outline, soft muted warm palette, simple readable shapes, slightly large head, "
rid, canvas, desc = sys.argv[1], int(sys.argv[2]), sys.argv[3]
seed = int(sys.argv[4]) if len(sys.argv) > 4 else 7
body = {"description": STYLE + desc, "image_size": {"width": canvas, "height": canvas}, "view": "low top-down", "template_id": "mannequin",
        "outline": "single color black outline", "detail": "medium detail", "seed": seed}
ok, r, e = pl.paid(f"{LOT}_char_{rid}", LOT, "personagem", 2, "/create-character-v3", body, note=desc[:120])
cid = None
def find(o):
    global cid
    if isinstance(o, dict):
        for k, v in o.items():
            if k in ("character_id", "id") and isinstance(v, str) and len(v) == 36 and cid is None and k == "character_id":
                cid = v
            find(v)
    elif isinstance(o, list):
        for v in o: find(v)
find(r)
print("ok", ok, "character_id", cid)
if ok and cid:
    req = urllib.request.Request(pl.BASE + f"/characters/{cid}/zip", headers={"Authorization": "Bearer proxy"})
    z = zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(req, timeout=120).read()))
    d = pl.ROOT / "godot/art/characters" / rid
    d.mkdir(parents=True, exist_ok=True)
    for n in z.namelist():
        if n.endswith(".png"):
            (d / n.replace("/", "_")).write_bytes(z.read(n))
    (d / "character.json").write_text(json.dumps({"character_id": cid, "ledger": e["id"]}))
    print(sorted(p.name for p in d.glob("*.png")))
    for p in d.glob("*.png"):
        pl.register(f"characters/{rid}/{p.stem}", str(p.relative_to(pl.ROOT)), e, f"PixelLab /create-character-v3 character_id={cid}")
