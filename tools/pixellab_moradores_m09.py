"""Corpos próprios dos moradores (M09.2, fase lot3/characters). uso: char <id> [seed] | walk <id> <dir[,dir]>
Mesmo método das bases do protagonista: create-character-v3 mannequin 48 px high top-down; andar = template walking-8-frames (1 geração/direção)."""
import sys, json
sys.path.insert(0, 'tools')
import pixellab_client as P
from pixellab_fauna_m09 import zipsave
COMMON = ("full torso with visible shoulders, arms and hands, visible legs and boots, rounded readable shapes, clean flat colors with soft shading, strong dark outline, "
          "seen from a high three-quarter top-down angle")
RES = {
 "helena": ("middle-aged shopkeeper woman, dark curly hair pinned in a low bun, warm brown skin, mustard yellow blouse with rolled sleeves under a cream apron, long dark teal skirt, sturdy brown boots, kind confident posture, " + COMMON, 3101),
 "tobias": ("stocky older carpenter man, short graying brown beard, brown felt hat, checked red and cream shirt with rolled sleeves, leather work apron with a tool belt, dark suspender trousers, heavy work boots, " + COMMON, 3102),
 "clara": ("young rural veterinarian woman, ginger hair in a high ponytail, straw hat, olive green vest over a white shirt, a small brown leather medical satchel on one shoulder, rolled-up blue jeans, sturdy boots, " + COMMON, 3103),
}
ACT = {
 "tobias:trabalhar": "carpenter working: raises a hammer and strikes down on a nail on a wooden board in front of him, then lifts the hammer again, shoulders and arms moving, feet planted",
 "helena:atender": "shopkeeper serving at a counter: leans slightly forward, picks up a small item and holds it out toward the customer with a friendly nod, then straightens up",
 "clara:examinar": "veterinarian examining something low in front of her: she stays in place standing bent slightly forward at the waist, one hand reaches down gently as if feeling and checking, head tilted attentively, then straightens; only the character appears, no animals and no other objects",
 "tobias:conversar": "talking with calm small hand gestures, one hand rises and falls slowly, head nods slightly",
 "helena:conversar": "talking animatedly with open hand gestures and head nods, warm expression",
 "clara:conversar": "talking attentively with one hand gesturing and the head tilting curiously",
}

if __name__ == "__main__":
    mode, rid = sys.argv[1], sys.argv[2]
    if mode == "char":
        desc, seed = RES[rid]
        seed = int(sys.argv[3]) if len(sys.argv) > 3 else seed
        body = {"description": desc, "image_size": {"width": 48, "height": 48}, "view": "high top-down", "template_id": "mannequin", "outline": "single color outline", "detail": "high detail", "seed": seed, "no_background": True}
        ok, r, e = P.paid(f"morador_{rid}_char_s{seed}", "characters", "lot3", 2, "/create-character-v3", body, note=f"{rid} corpo proprio v3 mannequin 48px")
        print(ok)
        if ok:
            cid = r["last_response"]["character_id"]; zipsave(cid, P.ART / "moradores" / rid / f"char_s{seed}"); (P.ART / "moradores" / rid / "char_id.txt").write_text(cid); print(cid)
    elif mode == "acao":
        act = sys.argv[3]; dirs = sys.argv[4].split(",")
        cid = (P.ART / "moradores" / rid / "char_id.txt").read_text().strip()
        body = {"character_id": cid, "mode": "v3", "animation_name": act, "action_description": ACT[f"{rid}:{act}"], "frame_count": 8, "directions": dirs, "keep_first_frame": False}
        ok, r, e = P.paid(f"morador_{rid}_{act}_{'_'.join(dirs)}_{cid[:6]}_b", "characters", "lot3", len(dirs), "/characters/animations", body, note=f"{rid} {act} {dirs} v3 texto")
        print(ok)
        if ok: P.save_frames(r["jobs"], dirs, P.ART / "moradores" / rid / f"m11_{act}")
    else:
        dirs = sys.argv[3].split(",")
        cid = (P.ART / "moradores" / rid / "char_id.txt").read_text().strip()
        body = {"character_id": cid, "mode": "template", "template_animation_id": "walking-8-frames", "animation_name": "walk8", "directions": dirs}
        ok, r, e = P.paid(f"morador_{rid}_walk_{'_'.join(dirs)}_{cid[:6]}", "characters", "lot3", len(dirs), "/characters/animations", body, note=f"{rid} andar {dirs}")
        print(ok)
        if ok: P.save_frames(r["jobs"], dirs, P.ART / "moradores" / rid / "walk8")
