"""Calibra o ciclo (px por ciclo de 8 quadros) de caminhada e corrida de cada corpo do herói pelo contato dos pés,
replicando o rastreador de gait_tests.gd nas velocidades reais (andar 82 px/s, correr 135 px/s, e 60% delas por condição).
Escreve godot/design/heroi_ciclos_m06.json (lido por bases_anim_sets.py)."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
data = json.loads((ROOT / "godot/data/hero_anim.json").read_text())
SPEEDS = {"walk": (82.0, 49.0), "run": (135.0, 81.0)}


def slip(feet, N, D, v):
    tracks = []; body = 0.0; dt = 1 / 60; phase = 0.0; worst = 0.0
    for frame in range(300):
        body += v * dt
        phase += v * dt / D * N
        i = int(phase) % N
        if frame < 40:
            continue
        seen = []
        for f in feet[i]:
            if not f[2]:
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
    return max([0.0] + [t["max"] - t["min"] for t in tracks])


out = {}
for sex, body in data["bodies"].items():
    out[sex] = {}
    for act, speeds in SPEEDS.items():
        feet = body["feet"][act]["feet"]; N = len(feet)
        best = None
        for D in [x * 0.5 for x in range(16, 130)]:
            if speeds[0] / D > 7.5:              # cadência máxima aceitável a velocidade cheia
                continue
            worst = max(slip(feet, N, D, v) / (D / N + 0.12) for v in speeds)
            cand = (round(worst, 3), D)
            if best is None or cand < best:
                best = cand
        out[sex][act] = {"D": best[1], "razao_deslizamento": best[0], "cadencia_hz_velocidade_cheia": round(speeds[0] / best[1], 2)}
        print(sex, act, out[sex][act])
(ROOT / "godot/design/heroi_ciclos_m06.json").write_text(json.dumps(out, indent=1))
