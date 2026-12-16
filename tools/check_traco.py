"""Mede o TRACO de cada fachada/interior contra a casa_d (referencia de traco do jogo, Yan 15/12/2026). Ver Obsidian/GUIA_TRACO_CASA_D.md.
python tools/check_traco.py [--estrito]   (sem --estrito apenas relata; --estrito sai 1 se houver arte destoante)
Criterio por arte >= 60 px: pixels escuros (<35) >= 0,12 OU borda escura (<45) >= 0,5 com densidade (vizinho igual) <= 0,62 E cores >= 40."""
import json, re, sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]

def medir(n):
    p = ROOT / f"godot/art/{n}.png"
    if not p.is_file():
        return None
    a = np.array(Image.open(p).convert("RGBA")); op = a[..., 3] > 0
    if not op.sum():
        return None
    lum = 0.3 * a[..., 0] + 0.59 * a[..., 1] + 0.11 * a[..., 2]; rgb = a[..., :3].astype(int)
    both = op[:, 1:] & op[:, :-1]
    same = (np.abs(rgb[:, 1:] - rgb[:, :-1]).sum(2) < 12) & both
    pad = np.pad(op, 1); edge = op & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    return dict(h=a.shape[0], w=a.shape[1], cores=len({tuple(q) for q in rgb[op]}), escuro=float(((lum < 35) & op).sum() / op.sum()),
                borda=float(((lum < 45) & edge).sum() / max(edge.sum(), 1)), denso=float(same.sum() / max(both.sum(), 1)))

def segue_casa_d(m):
    return m["escuro"] >= 0.12 or (m["borda"] >= 0.5 and m["denso"] <= 0.62 and m["cores"] >= 40)

def artes():
    src = (ROOT / "godot/scripts/world/world_view.gd").read_text()
    sp = dict(re.findall(r'"(\w+)"\s*:\s*\{\s*"arte"\s*:\s*"(sprites/\w+)"', src))
    sal = json.loads((ROOT / "godot/data/farm_layout.json").read_text())["salas"]
    out = [("fachada", k, v) for k, v in sorted(sp.items()) if not any(t in k for t in ("arvore", "pedra", "cerca", "canteiro"))]
    out += [("interior", k, s["arte"]) for k, s in sorted(sal.items()) if s.get("arte")]
    return out

if __name__ == "__main__":
    ruins, visto = [], set()
    for tipo, k, a in artes():
        m = medir(a)
        if not m or min(m["w"], m["h"]) < 60 or (tipo, a) in visto:
            continue
        visto.add((tipo, a))
        ok = segue_casa_d(m)
        print(f"{'OK     ' if ok else 'DESTOA '} {tipo:8s} {k:12s} {a:42s} cores={m['cores']:3d} escuro={m['escuro']:.2f} borda={m['borda']:.2f} denso={m['denso']:.2f}")
        if not ok:
            ruins.append(a)
    print(f"TRACO: {len(ruins)} arte(s) destoante(s) da casa_d")
    sys.exit(1 if ruins and "--estrito" in sys.argv else 0)
