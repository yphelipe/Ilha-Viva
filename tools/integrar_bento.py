"""MM14-D | Integra Bento (PixelLab create-character-state + animate v3 walking, lote F) em godot/art/characters/bento/.
Copia SOMENTE quadros reais, sem escalar/redesenhar. Frames 'east' foram gerados virados para a ESQUERDA (a rotacao east do personagem
tem o mesmo lado da west) -> descartados; a direita usa o oeste real espelhado em runtime (flip_h), como o Teo faz com leste.
Parado sul = quadro real 03 da caminhada sul (a rotacao south nao veio no estado). python tools/integrar_bento.py"""
import json, hashlib, shutil
EXCLUIDOS = {("south", 0), ("south", 7)}   # corpo 23 px de largura (bracos abertos) > limite 22 da regua; ciclo sul = 6 quadros
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "art_candidatos/bento"
DST = ROOT / "godot/art/characters/bento"
led = {e["id"]: e for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
man_p = ROOT / "godot/art/MANIFEST.json"
man = json.loads(man_p.read_text())
for k in [k for k in man["assets"] if k.startswith("characters/bento/")]:
    del man["assets"][k]
if DST.exists():
    shutil.rmtree(DST)
(DST / "anim_walk").mkdir(parents=True)
def reg(rel, src, lid, nota, w, h):
    p = DST / rel
    shutil.copyfile(src, p)
    e = led[lid]
    man["assets"][f"characters/bento/{rel[:-4]}"] = {"file": str(p.relative_to(ROOT)), "w": w, "h": h, "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
        "pixellab_job": e["job_id"], "ledger_id": lid, "cost": e.get("actual"), "source": "PixelLab create-character-state + /characters/animations v3 walking (tools/integrar_bento.py)", "status": "candidato", "note": nota}
from PIL import Image
for d, base, lid in (("south", "anim_walk", "F_anim_bento_walk_south"), ("north", "anim_walk_ewn", "F_anim_bento_walk_ewn_north"), ("west", "anim_walk_ewn", "F_anim_bento_walk_ewn_west")):
    for i in range(8):
        if (d, i) in EXCLUIDOS:
            continue
        reg(f"anim_walk/{d}_{i:02}.png", SRC / base / f"{d}_{i:02}.png", lid, f"bento caminhada {d} quadro {i}", 40, 40)
import statistics
pes = statistics.median(Image.open(DST / "anim_walk" / f"south_{i:02}.png").getbbox()[3] for i in range(1, 7))
for d in ("north", "west"):   # parado: so TRANSLACAO para a tela 40x40 com o pe na mesma linha da caminhada
    im = Image.open(SRC / f"Idle_rotations_{d}.png").convert("RGBA")
    tela = Image.new("RGBA", (40, 40), (0, 0, 0, 0))
    tela.alpha_composite(im, ((40 - im.width) // 2, int(pes) - im.getbbox()[3]))
    tmp = DST / f"_t_{d}.png"; tela.save(tmp)
    reg(f"Idle_rotations_{d}.png", tmp, "F_char_bento", f"bento parado {d} (translado para tela 40x40)", 40, 40); tmp.unlink()
reg("Idle_rotations_south.png", SRC / "anim_walk/south_03.png", "F_anim_bento_walk_south", "bento parado sul = quadro real 03 da caminhada sul", 40, 40)
man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n")
print("ok", len(list(DST.rglob("*.png"))))
