"""Issue #3 (M18): arte de anexos/estados com a ESCALA DA REGUA (godot/design/regua_predios_m18.json), categoria buildings, fase lot5. 1 geracao por chamada (pixen).
  python tools/pixellab_predios_m18.py <id> <estado> create <W> <H> "<descricao>" <tentativa> [seed]
  python tools/pixellab_predios_m18.py <id> <estado> edit <W> <H> "<descricao>" <tentativa> <base.png> [seed]
create: /create-image-pixen (canvas WxH do alvo da regua, fundo transparente). edit: /edit-image-pixen sobre a base JA gerada na mesma escala (mantem forma/escala, muda estado).
Saida: godot/art_pixellab/construcoes/<id>/<estado>_<tentativa>.png. Nunca amplia arte menor. Passa pelo guard/ledger (estimativa 1; custo real = delta de saldo)."""
import sys, json, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
bid, estado, modo, W, H, desc, tent = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5]), sys.argv[6], sys.argv[7]
rest = sys.argv[8:]
d = P.ART / "construcoes" / bid
if modo == "create":
    seed = int(rest[0]) if rest else 5200
    body = {"description": desc, "image_size": {"width": W, "height": H}, "no_background": True, "view": "low top-down",
            "outline": "single color outline", "detail": "highly detailed", "seed": seed}
    path = "/create-image-pixen"
else:
    base = rest[0]; seed = int(rest[1]) if len(rest) > 1 else 5200
    body = {"image": P.b64(base), "description": desc, "no_background": True, "seed": seed, "width": W, "height": H}
    path = "/edit-image-pixen"
aid = f"m18_predio_{bid}_{estado}_{tent}"
ok, r, e = P.paid(aid, "buildings", "lot5", 1, path, body, note=f"issue3 {bid} {estado} {W}x{H} ({modo})")
if ok:
    lr = (r or {}).get("last_response") or (r or {})
    (d / f"{estado}_{tent}_resposta.json").write_text(json.dumps(r)[:60000])
    img = lr.get("image") or (lr.get("images") or [None])[0]
    if isinstance(img, dict): img = img.get("base64")
    (d / f"{estado}_{tent}.png").write_bytes(base64.b64decode(img))
    print("salvo", d / f"{estado}_{tent}.png")
else:
    (d / f"{estado}_{tent}_falha.json").write_text(json.dumps(r)[:20000]); print("FALHOU", json.dumps(r)[:300])
