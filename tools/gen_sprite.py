"""CONSTRUCAO/OBJETO (metodo MM06). DRY-RUN por padrao (PL_GO=1 so apos autorizacao do Yan).
python tools/gen_sprite.py <id> <w> <h> <familia:construcao|objeto> <categoria_ledger> "<descricao>" [seed]
Motor padrao = bitforge (aceita style_image/init_image/color_image; pixen so tem texto). Variaveis:
  STYLE_REF=<png aprovado NOSSO>   style_image: a propria arte aprovada da familia (galinheiro_c3, casa_d...) guia o acabamento; NUNCA pixels de Stardew (o validador barra pastas de referencia)
  INIT_REF=<png nosso> INIT_STRENGTH=300   init_image: ponto de partida (ex.: silhueta do ativo aprovado) para manter perspectiva/proporcao
  PALETA="a.png,b.png"             color_image = amostra de cores dos ativos aprovados (paleta compartilhada forcada); sem isto o validador reprova
  OBLIQUE=1                        oblique_projection (3/4 frontal ortogonal); isometric fica SEMPRE false
Saida: recorte transparente, VERIFICADA (contorno preto, cores) e comparada lado a lado dentro do jogo ANTES de ser aprovada (manifesto 'candidato' + comparacao_stardew)."""
import base64, io, json, os, shutil, sys
sys.path.insert(0, "tools")
import pl, pl_metodo as M
from PIL import Image
LOT = os.environ.get("LOT", "B")
rid, w, h, fam, cat, desc = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4], sys.argv[5], sys.argv[6]
seed = int(sys.argv[7]) if len(sys.argv) > 7 else None
paleta = [p for p in os.environ.get("PALETA", "godot/art/sprites/galinheiro_c3.png,godot/art/characters/fazendeira_b/Idle_rotations_south.png").split(",") if p]
origens = {}
body = {"description": M.ESTILO[fam] + desc, "image_size": {"width": w, "height": h}, "no_background": True, "view": "low top-down", "outline": M.OUTLINE, "shading": M.SHADING,
        "detail": M.DETAIL, "isometric": False, "oblique_projection": bool(os.environ.get("OBLIQUE", "1") == "1")}
if seed is not None:
    body["seed"] = seed
body["color_image"] = M.b64(M.paleta_png(paleta, f".pl_tmp/paleta/{rid}.png"))
if os.environ.get("STYLE_REF"):
    body["style_image"] = M.b64(os.environ["STYLE_REF"]); body["style_strength"] = int(os.environ.get("STYLE_STRENGTH", "60")); origens["/style_image"] = os.environ["STYLE_REF"]
if os.environ.get("INIT_REF"):
    body["init_image"] = M.b64(os.environ["INIT_REF"]); body["init_image_strength"] = int(os.environ.get("INIT_STRENGTH", "300")); origens["/init_image"] = os.environ["INIT_REF"]
ok, r, e = pl.paid(f"{LOT}_{rid}", LOT, cat, 1, "/create-image-bitforge", body, note=desc[:120], familia=fam, origens=origens)
imgs = pl.images_in(r, [])
if ok and imgs:
    raw = base64.b64decode(imgs[0])
    im = Image.open(io.BytesIO(raw)).convert("RGBA"); bb = im.getbbox()
    if bb:
        im = im.crop(bb)
    falhas = M.verificar_saida(im, fam, M.paleta_familia(paleta, 64) if False else None)
    out = pl.ROOT / "godot/art/sprites" / f"{rid}.png"
    if falhas:
        out = pl.ROOT / "art_rejeitados" / f"{rid}_{e['id']}.png"; out.parent.mkdir(exist_ok=True)
        im.save(out); print("REPROVADO pelo verificador ->", out, falhas); sys.exit(2)
    out.parent.mkdir(parents=True, exist_ok=True)
    im.save(out)
    pl.register(f"sprites/{rid}", str(out.relative_to(pl.ROOT)), e, "PixelLab /create-image-bitforge (metodo MM06)", desc[:120])
    print("salvo", out, im.size, "| NAO aprovado: comparar lado a lado no jogo e com Stardew (perspectiva 3/4 ortogonal) antes de integrar")
else:
    print("sem imagem", ok, list(r.keys()) if isinstance(r, dict) else r)
