"""M18 paredes de corte dos interiores (cenário-piloto: casa; depois celeiro, galinheiro e depósito). Texturas de parede em vista frontal, geradas no PixelLab
(create-image-pixen, 1 geração cada, categoria buildings, fase lot4) e depois fatiadas em colunas sobre as arestas do piso por tools/interiores_paredes_m18.py.
  python tools/pixellab_paredes_m18.py <id> "<descrição>" <largura> <altura> <seed>
Resposta crua gravada em godot/art_pixellab/m18/paredes/<id>.json antes de decodificar; rejeitadas permanecem arquivadas."""
import sys, base64, json
sys.path.insert(0, 'tools')
import pixellab_client as P
OUT = P.ART / "m18" / "paredes"
COMUM = {"view": "side", "outline": "lineless", "detail": "highly detailed", "no_background": False}
def main():
    pid, desc, w, h, seed = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
    body = dict(COMUM); body.update({"description": desc, "image_size": {"width": w, "height": h}, "seed": seed})
    ok, r, e = P.paid(f"m18_parede_{pid}", "buildings", "lot4", 1, "/create-image-pixen", body, note=f"M18 parede {pid}")
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f"{pid}.json").write_text(json.dumps(r)[:200000])
    if ok:
        img = (r.get("last_response") or r).get("image") or (r.get("last_response") or {}).get("images", [None])[0]
        raw = base64.b64decode(img["base64"] if isinstance(img, dict) else img)
        (OUT / f"{pid}.png").write_bytes(raw)
        print(pid, "ok", len(raw))
    else:
        print(pid, "FALHOU", json.dumps(r)[:300])
main()
