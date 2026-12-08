"""PERSONAGEM (metodo MM06). DRY-RUN por padrao: valida o corpo e mostra o custo; so chama a API com PL_GO=1 (somente apos autorizacao do Yan).
  python tools/gen_char.py ref     <id> <sul_32x32.png> "<descricao>" [seed]   modo REFERENCIA (custo ceil(32*32*8/65536)=1): v3 rotaciona a referencia SUL; escala = a do quadro enviado.
  python tools/gen_char.py state   <id> <id_base_local> "<edicao>" [nome]      /create-character-state: edita o personagem aprovado (mesmo corpo/escala), paleta da familia forcada.
  python tools/gen_char.py scratch <id> "<descricao>" [seed]                   do zero, SO 32x32, contorno 'selective outline' explicito (1 pixen + 1 rotacao = 2).
Pos-geracao: baixa o zip, VERIFICA cada rotacao (pl_metodo.verificar_saida: contorno preto, altura util vs protagonista, cores, paleta); reprovado vai para art_rejeitados/ e NAO entra no manifesto como candidato."""
import io, json, os, shutil, sys, urllib.request, zipfile
sys.path.insert(0, "tools")
import pl, pl_metodo as M
from PIL import Image
LOT = os.environ.get("LOT", "B")
modo, rid = sys.argv[1], sys.argv[2]
base_cid = None
if modo == "ref":
    ref, desc = sys.argv[3], sys.argv[4]
    seed = int(sys.argv[5]) if len(sys.argv) > 5 else 7
    body = {"description": M.ESTILO["personagem"] + desc, "reference_image": M.b64(ref), "view": "low top-down", "template_id": "mannequin", "n_directions": 8, "seed": seed,
            "no_background": True}
    ok, r, e = pl.paid(f"{LOT}_char_{rid}", LOT, "teo" if rid.startswith("teo") else "personagem", 1, "/create-character-v3", body, note=desc[:120], origens={"/reference_image": ref})
elif modo == "state":
    base = sys.argv[3]
    base_cid = json.loads((pl.ROOT / "godot/art/characters" / base / "character.json").read_text())["character_id"]
    edit = sys.argv[4]
    body = {"character_id": base_cid, "edit_description": edit, "state_name": (sys.argv[5] if len(sys.argv) > 5 else rid)[:100], "no_background": True,
            "use_color_palette_from_reference": True, "target_palette": M.target_palette()}
    ok, r, e = pl.paid(f"{LOT}_char_{rid}", LOT, "teo" if rid.startswith("teo") else "personagem", 2, "/create-character-state", body, note=edit[:120])
elif modo == "scratch":
    desc = sys.argv[3]
    seed = int(sys.argv[4]) if len(sys.argv) > 4 else 7
    body = {"description": M.ESTILO["personagem"] + desc, "image_size": {"width": M.CANVAS_PERSONAGEM, "height": M.CANVAS_PERSONAGEM}, "view": "low top-down",
            "template_id": "mannequin", "outline": M.OUTLINE, "detail": M.DETAIL, "n_directions": 8, "seed": seed, "no_background": True}
    ok, r, e = pl.paid(f"{LOT}_char_{rid}", LOT, "teo" if rid.startswith("teo") else "personagem", 2, "/create-character-v3", body, note=desc[:120])
else:
    sys.exit(__doc__)
cid = None
def find(o):
    global cid
    if isinstance(o, dict):
        for k, v in o.items():
            if k == "character_id" and isinstance(v, str) and len(v) == 36 and v != base_cid:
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
    (d / "character.json").write_text(json.dumps({"character_id": cid, "ledger": e["id"], "metodo": modo}))
    ref_h = M.perfil(Image.open(pl.ROOT / "godot/art/characters/fazendeira_b/Idle_rotations_south.png"))["altura"]
    falhas = M.verificar_pasta(d, "personagem", [h for h in M.paleta_familia()] if modo == "state" else None, ref_h)
    ruins = {k: v for k, v in falhas.items() if v}
    (pl.ROOT / "ledger/verificacao").mkdir(exist_ok=True)
    (pl.ROOT / "ledger/verificacao" / f"{rid}.json").write_text(json.dumps(falhas, indent=1, ensure_ascii=False))
    if ruins:
        rej = pl.ROOT / "art_rejeitados" / f"{rid}_{e['id']}"
        shutil.move(str(d), str(rej))
        print(f"REPROVADO pelo verificador ({len(ruins)}/{len(falhas)} quadros) -> {rej}:"); [print(" ", k, v) for k, v in list(ruins.items())[:6]]
        sys.exit(2)
    for p in d.glob("*.png"):
        pl.register(f"characters/{rid}/{p.stem}", str(p.relative_to(pl.ROOT)), e, f"PixelLab {modo} character_id={cid}")
    print("verificador OK;", sorted(p.name for p in d.glob("*.png")))
