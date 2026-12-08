"""M18: retrato de dialogo (busto) a partir do sprite de corpo inteiro JA APROVADO (PixelLab /portrait-character-pro, direction=character_to_portrait).
  python tools/pixellab_retratos_m18.py <id> <tamanho 64|128> <tentativa> [seed]
Entrada: godot/art_pixellab/moradores/<id>/char_*/south.png.  Saida: godot/art_pixellab/retratos/<id>/retrato_<tamanho>_<tentativa>.png
Passa pelo guard/ledger (categoria characters, fase lot5). O custo real = delta de saldo (registrado pelo cliente)."""
import sys, glob, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
rid, size, tent = sys.argv[1], int(sys.argv[2]), sys.argv[3]
seed = int(sys.argv[4]) if len(sys.argv) > 4 else 7100
src = glob.glob(str(P.ART / "moradores" / rid / "char_*" / "south.png"))[0]
est = {64: 15, 128: 30}[size]   # 64 px medido em 08/12/2026: 15 creditos reais (a estimativa 2 do piloto estava errada); 128 px sem medicao, estimar >= 30
body = {"direction": "character_to_portrait", "image": P.b64(src), "view": "low top-down", "result_size": size, "seed": seed}
aid = f"m18_retrato_{rid}_{size}_{tent}"
ok, r, e = P.paid(aid, "characters", "lot5", est, "/portrait-character-pro", body, note=f"M18 retrato de dialogo {rid} {size}px (character_to_portrait) tentativa {tent}")
out = P.ART / "retratos" / rid
out.mkdir(parents=True, exist_ok=True)
if ok:
    lr = (r or {}).get("last_response") or {}
    img = lr.get("image") or (lr.get("images") or [None])[0]
    if isinstance(img, dict):
        img = img.get("base64")
    (out / f"retrato_{size}_{tent}.png").write_bytes(base64.b64decode(img))
    print("salvo", out / f"retrato_{size}_{tent}.png")
else:
    import json
    (out / f"retrato_{size}_{tent}_falha.json").write_text(json.dumps(r)[:20000])
