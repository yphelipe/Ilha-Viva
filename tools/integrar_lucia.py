"""H1 | Integra a Lucia (PixelLab create-character-state a partir da protagonista + animate v3 walking, lote H1) em godot/art/characters/lucia/.
Copia SOMENTE quadros reais, sem escalar/recolorir/redesenhar. Os quadros south_01 e south_05 (corpo 31 px de altura, limite 30 da regua de personagens)
sao descartados (sao os dois picos do balanco, defasados meio ciclo: o ciclo sul fica simetrico com 6 quadros) e o sul e renumerado de forma continua,
como o motor exige (anim_walk/<dir>_NN sem buracos). Nenhum quadro excluido e editado. python tools/integrar_lucia.py"""
import json, hashlib, shutil
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "art_candidatos/lucia_s"
DST = ROOT / "godot/art/characters/lucia"
EXCLUIDOS = {("south", 1), ("south", 5)}
led = {e["id"]: e for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
man_p = ROOT / "godot/art/MANIFEST.json"
man = json.loads(man_p.read_text())
for k in [k for k in man["assets"] if k.startswith("characters/lucia/")]:
    del man["assets"][k]
if DST.exists():
    shutil.rmtree(DST)
(DST / "anim_walk").mkdir(parents=True)

def reg(rel, src, lid, nota):
    p = DST / rel
    shutil.copyfile(src, p)
    from PIL import Image
    w, h = Image.open(p).size
    e = led[lid]
    man["assets"][f"characters/lucia/{rel[:-4]}"] = {"file": str(p.relative_to(ROOT)), "w": w, "h": h, "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
        "pixellab_job": e.get("job_id"), "ledger_id": lid, "cost": e.get("actual"),
        "source": "PixelLab create-character-state + /characters/animations v3 walking (tools/integrar_lucia.py)", "status": "candidato", "note": nota}

for f in sorted(SRC.glob("Idle_rotations_*.png")):
    reg(f.name, f, "H1_char_lucia_s", f"lucia parado {f.stem.split('_')[-1]}")
for d in ("south", "north", "east", "west"):
    n = 0
    for i in range(8):
        if (d, i) in EXCLUIDOS:
            continue
        reg(f"anim_walk/{d}_{n:02}.png", SRC / "anim_walk" / f"{d}_{i:02}.png", f"H1_anim_lucia_s_walk_v1_{d}", f"lucia caminhada {d} quadro gerado {i}")
        n += 1
(DST / "character.json").write_text(json.dumps({"character_id": json.loads((SRC / "character.json").read_text()).get("character_id"), "ledger": "H1_char_lucia_s",
                                                "metodo": "state", "origem": "art_candidatos/lucia_s"}, ensure_ascii=False) + "\n")
man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n")
print("ok", len(list(DST.rglob("*.png"))))
