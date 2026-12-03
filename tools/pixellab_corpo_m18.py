"""M18 lote 5 (categoria characters/actions): corpos novos do protagonista com arte propria (base v3 + mannequin; andar/correr por template; acoes por texto v3, 1 geracao/direcao, oeste = espelho do leste).
Uso:  base <corpo_id> <tentativa>                 -> cria candidato (2 geracoes) em godot/art_pixellab/hero/<corpo_id>_<tentativa>/ (manifest.json com character_id)
      anim <corpo_id> <tentativa> <andar|correr|enxada|machado|foice|regador|pescar|nadar|ordenhar|carregar|beber|comer> <dir[,dir]>
Tudo passa pelo guarda de orcamento (fase lot5; gate em ledger.lot5_gate)."""
import json, sys, io, zipfile, urllib.request, hashlib
from pathlib import Path
sys.path.insert(0, 'tools')
import pixellab_client as P
FACE = ("friendly clear face with distinct eyes (white of the eye, dark iris, one tiny bright highlight) and visible eyebrows, nose shaded not outlined, hair drawn as separate strands in three tones")
COMMON = ("charming 2D farm-game character, about three and a half heads tall, large readable head, full torso with visible shoulders, arms and hands, visible legs and boots, "
          "rounded readable shapes, clean flat colors with soft shading, strong dark outline in a darker shade of each color, seen from a high three-quarter top-down angle")
CORPOS = {
 "masc_robusto": ("stocky broad-shouldered farmer man in his thirties, heavyset sturdy build with wide chest and strong forearms, short dark auburn hair, short neat beard, tanned skin, "
                  + FACE + ", olive green work shirt with rolled sleeves and brown suspenders over a cream undershirt, dark brown trousers, brown leather boots, " + COMMON, 3101),
 "masc_esguio": ("lean slender young farmer man, narrow shoulders and long limbs, messy blond hair, light freckled skin, no beard, " + FACE + ", rust red flannel shirt with rolled sleeves over a cream undershirt, slim dark blue trousers, brown leather boots, " + COMMON, 3102),
 "fem_robusta": ("sturdy strong farmer woman, broad shoulders and wide hips, short black curly hair tied with a red bandana, deep brown skin, " + FACE + ", mustard yellow work shirt with rolled sleeves, long teal skirt with an apron, brown leather boots, " + COMMON, 3103),
 "fem_esguia": ("slender young farmer woman, narrow shoulders, long dark hair in a high ponytail, olive skin, " + FACE + ", pale blue blouse with rolled sleeves, slim brown trousers, brown leather boots, " + COMMON, 3104),
}
ACOES = {
 "enxada": "tilling soil with a garden hoe held in both hands: raise the hoe up over the shoulder, swing it down hard so the blade strikes the ground in front, hold for a beat at impact, then lift it back up",
 "machado": "chopping wood with an axe held in both hands: raise the axe back over the shoulder, swing it down diagonally so the blade bites into a log in front, then pull the axe back up",
 "foice": "cutting tall grass with a sickle held in the right hand: wind up to the left, sweep the sickle in a low wide arc to the right through the grass, then bring it back",
 "regador": "watering plants with a metal watering can held in the right hand: lift the can, tilt it forward so water pours from the spout, hold the pour, then tilt it back upright",
 "pescar": "fishing with a long wooden fishing rod held in both hands: raise the rod back, cast it forward so the line flies out over the water, then hold the rod steady and pull back to reel in a small catch",
 "nadar": "swimming in water seen from the side: the body stays upright in place with the head steady, both arms sweep forward and then pull back to the sides in a breaststroke motion, shoulders rolling slightly, as if treading water",
 "ordenhar": "milking a cow: the character crouches low on one knee beside the animal and squeezes with both hands in alternating pulling motions toward a small metal pail on the ground, shoulders moving rhythmically",
 "carregar": "carrying a wooden crate: the character bends to lift a wooden crate with both hands, stands up holding it against the chest with arms around it and takes a few steps with the heavy load, back slightly leaning",
 "beber": "drinking water: the character holds a small metal cup with one hand, tips it to the mouth, tilts the head back slightly to drink, then lowers the cup and exhales",
 "comer": "eating a piece of bread: the character holds a loaf of bread in both hands near the face, bites and chews with small head movements, then lowers the hands slightly",
}
TPL = {"andar": "walking-8-frames", "correr": "running-8-frames", "colher": "picking-up"}
def zipsave(cid, out):
    req = urllib.request.Request(P.BASE + f"/characters/{cid}/zip", headers={"Authorization": "Bearer proxy"})
    z = zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(req, timeout=120).read()))
    out.mkdir(parents=True, exist_ok=True); man = {"character_id": cid, "sha256": {}}
    for n in z.namelist():
        if n.endswith(".png") and "rotations" in n:
            b = z.read(n); (out / Path(n).name).write_bytes(b); man["sha256"][Path(n).name] = hashlib.sha256(b).hexdigest()
    (out / "manifest.json").write_text(json.dumps(man, indent=1))
def cid_of(corpo, tent):
    return json.loads((P.ART / "hero" / f"{corpo}_{tent}" / "manifest.json").read_text())["character_id"]
if __name__ == "__main__":
    mode, corpo, tent = sys.argv[1], sys.argv[2], sys.argv[3]
    if mode == "base":
        desc, seed = CORPOS[corpo]
        body = {"description": desc, "image_size": {"width": 48, "height": 48}, "view": "high top-down", "template_id": "mannequin", "outline": "single color outline", "detail": "high detail", "seed": seed + (0 if tent == "a" else 17), "no_background": True}
        aid = f"m18_corpo_{corpo}_{tent}"
        ok, r, e = P.paid(aid, "characters", "lot5", 2, "/create-character-v3", body, note=f"M18 corpo {corpo} candidato {tent} (v3 + mannequin)")
        if ok:
            cid = r["last_response"]["character_id"]; zipsave(cid, P.ART / "hero" / f"{corpo}_{tent}"); print(aid, cid)
        else: print(aid, json.dumps(r)[:300])
    else:
        act, dirs = sys.argv[4], sys.argv[5].split(',')
        CH = cid_of(corpo, tent)
        if act in TPL:
            body = {"character_id": CH, "mode": "template", "template_animation_id": TPL[act], "animation_name": act, "directions": dirs}; cat = "characters"
        else:
            body = {"character_id": CH, "mode": "v3", "animation_name": f"{act}_v1", "action_description": ACOES[act], "frame_count": 8, "directions": dirs, "keep_first_frame": False}; cat = "actions"
        rep = sys.argv[6] if len(sys.argv) > 6 else ""          # tentativa extra (ex.: r1): id proprio no ledger e pasta candidata, NAO sobrescreve a arte vigente
        aid = f"m18_{corpo}_{tent}_{act}_{'-'.join(dirs)}" + (f"_{rep}" if rep else "")
        ok, r, e = P.paid(aid, cat, "lot5", len(dirs), "/characters/animations", body, note=f"M18 {corpo} {act} {dirs}" + (f" tentativa {rep} (consistencia entre direcoes)" if rep else ""))
        if ok:
            dest = P.ART / "hero" / (f"{corpo}_{act}" + (f"_{rep}" if rep else ""))
            old = json.loads((dest / "manifest.json").read_text()) if (dest / "manifest.json").exists() else {}
            old.update(P.save_frames(r["jobs"], dirs, dest)); dest.mkdir(parents=True, exist_ok=True); (dest / "manifest.json").write_text(json.dumps(old, indent=1))
        print(aid, ok)
