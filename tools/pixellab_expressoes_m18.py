"""M18: expressoes do retrato de dialogo (PixelLab /vocal-animation: posicoes de boca/'visemes' por emocao, a partir do retrato JA aprovado; identidade preservada).
  python tools/pixellab_expressoes_m18.py <id> <mood neutral|happy|angry|sad|surprised> <tentativa> [engine pixminimax|v3] [viseme_count 3|5|7|12]
Entrada: godot/art_pixellab/retratos/<id>/retrato_64_a.png. Saida: godot/art_pixellab/retratos/<id>/expr_<mood>_<tent>/ (um PNG por posicao) + resposta.json
Guard/ledger: categoria characters, fase lot5. Custo real = delta de saldo."""
import sys, json, base64
sys.path.insert(0, 'tools')
import pixellab_client as P
rid, mood, tent = sys.argv[1], sys.argv[2], sys.argv[3]
engine = sys.argv[4] if len(sys.argv) > 4 else "pixminimax"
nv = int(sys.argv[5]) if len(sys.argv) > 5 else 3
est = float(__import__("os").environ.get("EST", "15"))
src = P.ART / "retratos" / rid / "retrato_64_a.png"
body = {"portrait": P.b64(src), "mood": mood, "viseme_count": nv, "no_background": True, "engine": engine, "seed": 7200}
aid = f"m18_expr_{rid}_{mood}_{engine}{nv}_{tent}"
ok, r, e = P.paid(aid, "characters", "lot5", est, "/vocal-animation", body, note=f"M18 expressao {mood} do retrato {rid} ({engine}, {nv} posicoes)")
out = P.ART / "retratos" / rid / f"expr_{mood}_{tent}"
out.mkdir(parents=True, exist_ok=True)
(out / "resposta.json").write_text(json.dumps(r)[:400000])
print("ok" if ok else "FALHA", list((r or {}).keys())[:8], list(((r or {}).get("last_response") or {}).keys())[:10])
