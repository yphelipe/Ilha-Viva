"""M15 fauna regional: personagem v3 (3 gerações) + animações v3 por texto (1 geração/direção; oeste espelha leste).
  python3 tools/pixellab_fauna_m15.py char <especie> [seed]
  python3 tools/pixellab_fauna_m15.py anim <especie> <acao> [leste,sul,norte]
Fase: sobras de fauna do lot3 (11) primeiro, depois lot4. Saída: godot/art_pixellab/m15/fauna/<especie>/..."""
import sys, json
sys.path.insert(0, 'tools')
import pixellab_client as P
import pixellab_fauna_m09 as M
import escala_m15 as ESC
SZ = {k: ESC.canvas_for(k)[0] for k in ("deer", "raccoon", "turkey", "wood_duck", "frog", "turtle", "opossum", "hummingbird", "trout")}   # régua universal (adendo de escala)
ESP = {
 "deer": ("white-tailed deer doe in strict side profile facing right, whole body from nose to tail visible, tawny reddish-brown coat with a white belly and white underside of the tail, slim long legs, large ears, dark nose, dark eye, naturalistic detailed pixel art, soft dark brown outline", "walking forward calmly with slow alternating steps of its four legs, head slightly raised"),
 "raccoon": ("raccoon in strict side profile facing right, whole body visible, grey-brown fur, black bandit mask around the eyes, ringed bushy tail with black and grey bands, small rounded ears, dark nose, naturalistic detailed pixel art, soft dark outline", "walking forward on four legs with a rolling lumbering gait, tail swaying"),
 "turkey": ("wild turkey in strict side profile facing right, whole body visible, dark bronze-brown iridescent feathers with copper edges, bare blue-grey head with red wattle, long thin legs, fan tail folded, naturalistic detailed pixel art, soft dark outline", "walking forward with deliberate steps, head bobbing forward and back"),
 "wood_duck": ("wood duck drake in strict side profile facing right, whole body visible, iridescent green head with a swept-back crest and white stripes, chestnut chest with white spots, red eye, red-and-black bill, bronze flank, naturalistic detailed pixel art, soft dark outline", "waddling forward on land with short steps, head bobbing slightly"),
 "frog": ("green frog in strict side profile facing right, whole body visible, smooth green skin with darker spots, pale belly, big bulging eye with golden iris, folded strong hind legs, naturalistic detailed pixel art, soft dark outline", "hopping forward in small jumps, hind legs pushing off and the body arcing through the air then landing"),
 "turtle": ("painted turtle in strict side profile facing right, whole body visible, dark olive domed shell with red-and-yellow edge markings, yellow-striped head and legs, naturalistic detailed pixel art, soft dark outline", "walking forward very slowly with short stiff steps, head extended, shell steady"),
 "opossum": ("virginia opossum in strict side profile facing right, whole body visible, grey-white coarse fur, pointed white face with pink nose, round pink-grey ears, thin naked pink tail, naturalistic detailed pixel art, soft dark outline", "walking forward on four legs with a shuffling gait, nose low sniffing, tail trailing"),
 "hummingbird": ("ruby-throated hummingbird in strict side profile facing right, whole body visible, emerald green back, white belly, bright ruby red throat, long thin black bill, tiny wings raised, naturalistic detailed pixel art, soft dark outline", "hovering and flying forward with extremely fast wing beats, body nearly horizontal, tail fanned"),
 "trout": ("brook trout fish in strict side profile facing right, whole body visible, olive-green back with pale wormlike markings, red spots with blue halos on the flank, orange belly and fins with white leading edges, naturalistic detailed pixel art, soft dark outline", "swimming forward with a steady side-to-side body wave and tail beats"),
}
ACTS = {
 "deer:graze": "grazing: the head lowers to the ground and chews, ears flicking, front legs planted, tail twitching",
 "deer:rest": "resting: lying on the ground with legs folded under the body, head raised and alert with ears turning slowly, slow breathing",
 "raccoon:forage": "foraging: sitting back on its haunches then reaching down to the ground with its front paws, handling food, head bobbing",
 "raccoon:rest": "resting: curled up lying on the ground with the ringed tail wrapped around, slow breathing, eyes half closed",
 "turkey:peck": "pecking at the ground: head and neck dip down to the soil and back up repeatedly while the feet stay planted",
 "turkey:rest": "resting: crouched on the ground with feathers fluffed, head tucked toward the shoulders, slow breathing",
 "wood_duck:dabble": "dabbling: the head and neck stretch down and forward to the ground, tail tipped up, then back up",
 "wood_duck:rest": "resting: sitting on the ground with the head turned back and the bill tucked into the feathers, slow breathing",
 "opossum:forage": "foraging: the nose lowers to the ground, sniffing and digging with the front paws, tail still",
 "opossum:rest": "resting: curled up on the ground with the nose tucked in, slow breathing",
 "turtle:rest": "resting: head and legs pulled mostly inside the shell, completely still with tiny breathing movement",
 "frog:hop": ESP["frog"][1],
 "hummingbird:fly": ESP["hummingbird"][1],
}
LEFT_PHASE = {"cat": "fauna", "phase": "lot3", "cap": 40}
def phase():
    L = P.load_ledger(); u = 0.0
    for e in L["entries"]:
        if e["phase"] == "lot3" and e["category"] == "fauna":
            u += e["estimate"] if e["status"] in ("reserved", "submitted") else (e.get("actual") or 0)
    return "lot3" if u + 1 <= 40 + 1e-9 else "lot4"
def phase_n(n):
    L = P.load_ledger(); u = 0.0
    for e in L["entries"]:
        if e["phase"] == "lot3" and e["category"] == "fauna":
            u += e["estimate"] if e["status"] in ("reserved", "submitted") else (e.get("actual") or 0)
    return "lot3" if u + n <= 40 + 1e-9 else "lot4"
if __name__ == "__main__":
    mode, sp = sys.argv[1], sys.argv[2]
    out = P.ART / "m15" / "fauna" / sp; out.mkdir(parents=True, exist_ok=True)
    if mode == "char":
        seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1501
        sz = SZ[sp]
        body = {"description": ESP[sp][0], "image_size": {"width": sz, "height": sz}, "view": "side", "template_id": "custom", "outline": "single color outline", "detail": "high detail", "seed": seed, "no_background": True}
        ph = phase_n(3)
        ok, r, e = P.paid(f"m15_fauna_{sp}_char{sz}_s{seed}", "fauna", ph, 3, "/create-character-v3", body, note=f"M15 {sp} personagem v3")
        print(ok)
        if ok:
            cid = r["last_response"]["character_id"]; M.zipsave(cid, out / f"char_s{seed}"); (out / "char_id.txt").write_text(cid); print(cid)
    else:
        act = sys.argv[3]; dirs = (sys.argv[4] if len(sys.argv) > 4 else "south-east").split(",")
        # M15 lição: os rótulos de direção do personagem v3 vêm girados 45 graus no modo "side": o perfil direito (leste de verdade) é o rótulo south-east, o frente é south-west, as costas north-east
        # e o perfil esquerdo north-west. O conjunto (tools/fauna_m15_sets.py) converte; peça sempre os rótulos south-east, south-west, north-east.
        if (out / act / f"{dirs[0]}_00.png").exists():
            print("já existe", act, dirs); sys.exit(0)
        cid = (out / "char_id.txt").read_text().strip()
        body = {"character_id": cid, "mode": "v3", "animation_name": act, "action_description": ACTS.get(f"{sp}:{act}", ESP[sp][1]), "frame_count": 8, "directions": dirs, "keep_first_frame": False}
        ph = phase_n(len(dirs))
        ok, r, e = P.paid(f"m15_fauna_{sp}_{act}_{'_'.join(dirs)}_{cid[:6]}", "fauna", ph, len(dirs), "/characters/animations", body, note=f"M15 {sp} {act} {dirs}")
        print(ok)
        if ok: print(list(P.save_frames(r["jobs"], dirs, out / act).keys()))
