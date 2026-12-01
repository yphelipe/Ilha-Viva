"""Animações das ferramentas dos protagonistas (lote 2, categoria tool_animations; 1 geração por direção a 48 px, oeste espelha leste).
Uso: python tools/pixellab_ferramentas.py <masc|fem> <enxada|machado|foice|regador> <dir[,dir]> [tentativa]
Modo v3 (texto): action_description + frame_count; guarda de orçamento obrigatório."""
import json, sys
sys.path.insert(0, 'tools')
import pixellab_client as P
sex, tool, dirs = sys.argv[1], sys.argv[2], sys.argv[3].split(',')
tent = sys.argv[4] if len(sys.argv) > 4 else "v1"
CH = {"masc": "88ad33fa-14dd-4eff-a7f9-573864b03c5f", "fem": "b89b0acd-7a94-4968-8a25-52f426e2c593"}[sex]
ACOES = {
 "enxada": "tilling soil with a garden hoe held in both hands: raise the hoe up over the shoulder, swing it down hard so the blade strikes the ground in front, hold for a beat at impact, then lift it back up",
 "machado": "chopping wood with an axe held in both hands: raise the axe back over the shoulder, swing it down diagonally so the blade bites into a log in front, then pull the axe back up",
 "foice": "cutting tall grass with a sickle held in the right hand: wind up to the left, sweep the sickle in a low wide arc to the right through the grass, then bring it back",
 "regador": "watering plants with a metal watering can held in the right hand: lift the can, tilt it forward so water pours from the spout, hold the pour, then tilt it back upright",
}
body = {"character_id": CH, "mode": "v3", "animation_name": f"{tool}_{tent}", "action_description": ACOES[tool], "frame_count": 8, "directions": dirs, "keep_first_frame": False}
aid = f"tool_{sex}_{tool}_{tent}_{'-'.join(dirs)}"
ok, r, e = P.paid(aid, "tool_animations", "lot2", len(dirs), "/characters/animations", body, note=f"{sex} {tool} {dirs} (v3 texto, 8 quadros)")
if ok:
    dest = P.ART / "hero" / f"{sex}_tool_{tool}_{tent}"
    old = json.loads((dest / "manifest.json").read_text()) if (dest / "manifest.json").exists() else {}
    new = P.save_frames(r["jobs"], dirs, dest)
    old.update(new)
    (dest / "manifest.json").write_text(json.dumps(old, indent=1))
print(aid, ok)
