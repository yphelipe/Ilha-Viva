"""Ações dos protagonistas da fase M09 (lot3, categoria actions): dormir, pescar, nadar. Animação v3 por texto (1 geração/direção a 48 px, oeste espelha leste).
Uso: python tools/pixellab_acoes.py <masc|fem> <dormir|pescar|nadar> <dir[,dir]> [tentativa]"""
import json, sys
sys.path.insert(0, 'tools')
import pixellab_client as P
sex, act, dirs = sys.argv[1], sys.argv[2], sys.argv[3].split(',')
tent = sys.argv[4] if len(sys.argv) > 4 else "v1"
CH = {"masc": "88ad33fa-14dd-4eff-a7f9-573864b03c5f", "fem": "b89b0acd-7a94-4968-8a25-52f426e2c593"}[sex]
ACOES = {
 "dormir": "lying down on a bed to sleep: the character lowers into a horizontal lying pose on their back with eyes closed and arms resting, then breathes slowly while asleep",
 "pescar": "fishing with a long wooden fishing rod held in both hands: raise the rod back, cast it forward so the line flies out over the water, then hold the rod steady and pull back to reel in a small catch",
 "nadar": "swimming in water seen from the side: the body stays upright in place with the head steady, both arms sweep forward and then pull back to the sides in a breaststroke motion, shoulders rolling slightly, as if treading water",
}
body = {"character_id": CH, "mode": "v3", "animation_name": f"{act}_{tent}", "action_description": ACOES[act], "frame_count": 8, "directions": dirs, "keep_first_frame": False}
aid = f"acao_{sex}_{act}_{tent}_{'-'.join(dirs)}"
ok, r, e = P.paid(aid, "actions", "lot3", len(dirs), "/characters/animations", body, note=f"{sex} {act} {dirs} (v3 texto, 8 quadros)")
if ok:
    dest = P.ART / "hero" / f"{sex}_acao_{act}_{tent}"
    old = json.loads((dest / "manifest.json").read_text()) if (dest / "manifest.json").exists() else {}
    new = P.save_frames(r["jobs"], dirs, dest)
    old.update(new)
    (dest / "manifest.json").write_text(json.dumps(old, indent=1))
print(aid, ok)
