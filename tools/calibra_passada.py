"""Calibra o D (px por ciclo) de cada marcha PixelLab minimizando o deslizamento dos pés apoiados, replicando o
rastreador de gait_tests.gd (perfil leste). Escreve D_override em godot/art_pixellab/pixellab_sets.json.
Uso: python tools/calibra_passada.py [especie ...]"""
import copy, json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import animal_sets
ROOT = Path(__file__).resolve().parents[1]
sets = json.loads((ROOT / "godot/data/animal_pixellab.json").read_text())["species"]
cfgp = ROOT / "godot/art_pixellab/pixellab_sets.json"
cfg = json.loads(cfgp.read_text())


def slip(g, D, cad_ok=6.0):
    N = g["N"]; frames = g["e"]
    anchor_x = None
    worst = 0.0
    lo = max(g["vmin"] + 12.0, 8.0); hi = g["vmax"] - 3.0
    if hi < lo:
        hi = lo + 1.0
    for v in (lo, (lo + hi) / 2.0, hi):
        tracks = []; body = 0.0; dt = 1 / 60
        phase = 0.0
        for frame in range(240):
            body += v * dt
            phase += v * dt / D * N
            i = int(phase) % N
            if frame < 40:
                continue
            seen = []
            for f in frames[i]["feet"]:
                if len(f) >= 3 and not f[2]:
                    continue
                coord = body + f[0]
                best, bd = -1, 2.6
                for ti, t in enumerate(tracks):
                    if t["open"] and abs(t["last"] - coord) < bd:
                        bd = abs(t["last"] - coord); best = ti
                if best < 0:
                    tracks.append({"last": coord, "min": coord, "max": coord, "open": True}); seen.append(len(tracks) - 1)
                else:
                    tracks[best].update(last=coord, min=min(tracks[best]["min"], coord), max=max(tracks[best]["max"], coord)); seen.append(best)
            for ti, t in enumerate(tracks):
                if ti not in seen:
                    t["open"] = False
        worst = max([worst] + [t["max"] - t["min"] for t in tracks])
    return worst


for kind in ([a for a in sys.argv[1:] if not a.startswith("--")] or list(sets)):
    for gname, g in sets[kind]["gaits"].items():
        best = None
        for D in [x * 0.5 for x in range(8, 140)]:
            trial = copy.deepcopy(sets[kind]["gaits"])
            trial[gname]["D"] = D
            animal_sets.bands(kind, trial)          # as faixas de velocidade dependem do D
            gt = trial[gname]
            if D < (gt["vmax"] - 3) / 8.5:      # cadência máxima do teste (9 Hz) com folga
                continue
            s = slip(gt, D)
            tol = D / g["N"] + 0.12
            r = s / tol
            cand = (r, abs(D - g["D"]), D, s, tol)
            if best is None or cand < best:
                best = cand
        print(kind, gname, "D atual", g["D"], "-> melhor D", best[2], "deslizamento", round(best[3], 2), "tol", round(best[4], 2), "razão", round(best[0], 2))
        if kind in cfg and "--escreve" in sys.argv:
            cfg[kind].setdefault("D_override", {})[gname] = best[2]
if "--escreve" in sys.argv:
    cfgp.write_text(json.dumps(cfg, indent=1))
