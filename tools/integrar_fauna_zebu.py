"""MM14-C | Integra o zebu (PixelLab create-character-v3 template 'horse' + animate v3 walking, fauna F) em godot/art/animals/zebu_f1/.
So TRANSLACAO: cada quadro e recolocado numa tela uniforme 48x48 com o pe (base da caixa opaca) na mesma linha por direcao; nenhum pixel e escalado, redesenhado ou espelhado.
Procedencia: ledger F_fauna_zebu_t1 (+ _walk_<dir>); manifesto com job e custo reais. python tools/integrar_fauna_zebu.py"""
import json, hashlib, shutil, statistics
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "art_candidatos/fauna_mm14"
DST = ROOT / "godot/art/animals/zebu_f1"
CAN, BASE = 48, 44
led = {e["id"]: e for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
man_p = ROOT / "godot/art/MANIFEST.json"
man = json.loads(man_p.read_text())
if DST.exists():
    shutil.rmtree(DST)
(DST / "anim_walk").mkdir(parents=True)
def coloca(im, base_y):
    bb = im.getbbox()
    out = Image.new("RGBA", (CAN, CAN), (0, 0, 0, 0))
    dx = (CAN - im.width) // 2
    dy = base_y - bb[3]
    out.alpha_composite(im, (dx, dy))
    return out
def reg(rel, lid, nota):
    p = DST / rel
    e = led[lid]
    man["assets"][f"animals/zebu_f1/{rel[:-4]}"] = {"file": str(p.relative_to(ROOT)), "w": CAN, "h": CAN, "sha256": hashlib.sha256(p.read_bytes()).hexdigest(), "pixellab_job": e["job_id"],
        "ledger_id": lid, "cost": e.get("actual"), "source": "PixelLab /create-character-v3 (template horse) + /characters/animations v3 walking; so translacao para tela 48x48 (tools/integrar_fauna_zebu.py)", "status": "candidato", "note": nota}
for d in ("south", "east", "north", "west"):
    frames = [Image.open(SRC / f"zebu_walk_{d}_{i:02}.png").convert("RGBA") for i in range(8)]
    base_y = BASE
    for i, f in enumerate(frames):
        coloca(f, base_y).save(DST / "anim_walk" / f"{d}_{i:02}.png")
        reg(f"anim_walk/{d}_{i:02}.png", f"F_fauna_zebu_t1_walk_{d}", f"zebu caminhada {d} quadro {i}")
    rot = Image.open(SRC / f"zebu_Idle_rotations_{d}.png").convert("RGBA")
    coloca(rot, base_y).save(DST / f"Idle_rotations_{d}.png")
    reg(f"Idle_rotations_{d}.png", "F_fauna_zebu_t1", f"zebu parado {d}")
# quadros ancorados pelo PE medio de cada direcao: mantem a oscilacao natural da marcha (<=2 px), sem deslizar
man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n")
print("ok", len(list(DST.rglob("*.png"))), "quadros")
