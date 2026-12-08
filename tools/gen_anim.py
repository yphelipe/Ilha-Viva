"""python tools/gen_anim.py <char_id> <acao> <dir> [dir...]   -> /characters/animations (v3 por texto, 8 quadros), UMA chamada por direcao (custo e id por direcao no ledger).
Salva godot/art/characters/<char_id>/anim_<acao>/<dir>_<NN>.png e registra no manifesto."""
import base64, json, sys
sys.path.insert(0, "tools")
import pl, os
LOT = os.environ.get("LOT", "A")
ACOES = {
 "walk": "walking at a calm steady pace with a natural arm swing and alternating foot steps, body bobbing slightly, no sliding",
 "hoe": "tilling soil: raises a small garden hoe over the shoulder with both hands, swings it down in front of the feet to dig into the ground, then lifts it back to ready",
 "water": "watering plants: holds a small metal watering can with one hand out in front, tilts it down so water pours for a moment, then returns it upright",
 "harvest": "harvesting a plant: crouches slightly, reaches down in front with one hand to pull a vegetable, then stands and holds it up briefly",
}
import os
cid, act, dirs = sys.argv[1], sys.argv[2], sys.argv[3:]
SUF = os.environ.get("SUF", "")           # sufixo de versao (ex. v2): ids/pastas novos, a versao anterior e preservada
if os.environ.get("ACT_TXT"):
    ACOES[act] = os.environ["ACT_TXT"]
ch = json.loads((pl.ROOT / "godot/art/characters" / cid / "character.json").read_text())["character_id"]
for d in dirs:
    body = {"character_id": ch, "mode": "v3", "animation_name": f"{act}", "action_description": ACOES[act], "frame_count": 8, "directions": [d], "keep_first_frame": False}
    if os.environ.get("ENHANCE"):
        body["enhance_prompt"] = True
    if os.environ.get("DESC"):
        body["description"] = os.environ["DESC"]
    ok, r, e = pl.paid(f"{LOT}_anim_{cid}_{act}{SUF}_{d}", LOT, "personagem", 2, "/characters/animations", body, note=f"{cid} {act} {d}")
    if not ok:
        print("falhou", d); continue
    res = r.get("jobs", [r])[0] if isinstance(r, dict) and "jobs" in r else r
    frames = (res.get("last_response") or {}).get("images") or pl.images_in(res, [])
    out = pl.ROOT / "godot/art/characters" / cid / f"anim_{act}{SUF}"
    out.mkdir(parents=True, exist_ok=True)
    for i, f in enumerate(frames):
        b = f["base64"] if isinstance(f, dict) else f
        p = out / f"{d}_{i:02}.png"; p.write_bytes(base64.b64decode(b))
        pl.register(f"characters/{cid}/anim_{act}{SUF}/{d}_{i:02}", str(p.relative_to(pl.ROOT)), e, f"PixelLab /characters/animations {act} {d}")
    print(d, len(frames), "quadros")
