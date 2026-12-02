"""Renovação da fauna pequena (M09.2, fase lot3/fauna): personagem v3 (1 geração/direção na prancha) + animação v3 por texto.
uso: python3 tools/pixellab_fauna_m09.py char <especie> | anim <especie> <ação> [leste,oeste]"""
import sys, json, io, zipfile, urllib.request, hashlib
sys.path.insert(0, 'tools')
import pixellab_client as P
from pathlib import Path
VIEW = "side"
import os
SZ = int(os.environ.get("FAUNA_SZ", "32"))
ESP = {
 "rabbit": ("tiny wild brown cottontail rabbit in side profile drawn SMALL, occupying only the central 14 pixels of the canvas with empty margin around, soft gray-brown fur with lighter belly and white tail puff, long upright ears with pink inner ear, dark eye, small paws, naturalistic detailed pixel art, soft dark brown outline", "hopping forward in a smooth hop: hind legs push off the ground, body stretches and arcs, lands on front paws then hind legs, ears bounce"),
 "squirrel": ("red squirrel in side profile, rusty orange-brown fur with cream belly, big bushy curled tail, small ear tufts, dark eye, naturalistic detailed pixel art, soft dark brown outline", "bounding forward in quick small leaps with the bushy tail swaying behind, front and hind paws alternating"),
 "cardinal": ("northern cardinal bird in side profile perched standing, bright red plumage with black face mask, short orange-red crest and thick orange beak, dark tail, thin pinkish legs, naturalistic detailed pixel art, soft dark outline", "hopping forward on the ground with small bird hops, head bobbing, wings tucked, tail flicking"),
 "rooster": ("proud farm rooster seen in strict side profile facing right, whole body visible from beak to tail, head turned to the side, glossy dark green and copper-orange feathers, tall red comb and wattle, long curved tail feathers, yellow beak, strong yellow legs with spurs, naturalistic detailed pixel art, soft dark brown outline", "walking forward with alternating steps of its two yellow legs, head bobbing, chest out, body level"),
}
def zipsave(cid, out):
    req = urllib.request.Request(P.BASE + f"/characters/{cid}/zip", headers={"Authorization": "Bearer proxy"})
    z = zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(req, timeout=120).read()))
    out.mkdir(parents=True, exist_ok=True); man = {"character_id": cid, "sha256": {}}
    for n in z.namelist():
        if n.endswith(".png") and "rotations" in n:
            b = z.read(n); (out / Path(n).name).write_bytes(b); man["sha256"][Path(n).name] = hashlib.sha256(b).hexdigest()
    (out / "manifest.json").write_text(json.dumps(man, indent=1))
    return man
if __name__ == "__main__":
    mode, sp = sys.argv[1], sys.argv[2]
    if mode == "char":
        seed = int(sys.argv[3]) if len(sys.argv) > 3 else 901
        body = {"description": ESP[sp][0], "image_size": {"width": SZ, "height": SZ}, "view": VIEW, "template_id": "custom", "outline": "single color outline", "detail": "high detail", "seed": seed, "no_background": True}
        ok, r, e = P.paid(f"fauna_{sp}_char{SZ}_s{seed}", "fauna", "lot3", 3, "/create-character-v3", body, note=f"{sp} personagem v3 32px")
        print(ok, e)
        if ok:
            cid = r["last_response"]["character_id"]; zipsave(cid, P.ART / sp / f"m09_char{SZ}_s{seed}"); open(P.ART / sp / "m09_char_id.txt", "w").write(cid); print(cid)
    else:
        act = sys.argv[3]; dirs = (sys.argv[4] if len(sys.argv) > 4 else "east").split(",")
        cid = open(P.ART / sp / "m09_char_id.txt").read().strip()
        body = {"character_id": cid, "mode": "v3", "animation_name": act, "action_description": ESP[sp][1], "frame_count": 8, "directions": dirs, "keep_first_frame": False}
        ok, r, e = P.paid(f"fauna_{sp}_{act}_{'_'.join(dirs)}_{cid[:6]}", "fauna", "lot3", len(dirs), "/characters/animations", body, note=f"{sp} {act} {dirs} v3 texto")
        print(ok, e)
        if ok: print(P.save_frames(r["jobs"], dirs, P.ART / sp / f"m09_{act}").keys())
