"""Calibra ciclo (px/ciclo) E tempos por quadro (fase guiada por contato) de caminhada e corrida de cada corpo, replicando o
rastreador de gait_tests.gd nas velocidades reais (andar 82, correr 135 px/s e 60% delas). Escreve godot/design/heroi_ciclos_m06.json
(lido por bases_anim_sets.py). Os quadros NÃO são regerados: só muda quando cada quadro aparece."""
import json, random
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
data = json.loads((ROOT / "godot/data/hero_anim.json").read_text())
SPEEDS = {"walk": (30.9, 20.6), "run": (70.0, 56.0)}     # M16: velocidades físicas (1,5 e 1,0 m/s; 3,4 e 2,7 m/s a 20,6 px/m)
CAD = {"walk": 1.6, "run": 2.6}      # M16: cadência natural (ciclos/s): caminhada <= 1,6 (3,2 passos/s), corrida <= 2,6
random.seed(7)


def slip(feet, cum, D, v):
    N = len(feet); tracks = []; body = 0.0; dt = 1 / 60; dist = 0.0
    for frame in range(300):
        body += v * dt
        dist += v * dt
        frac = (dist % D) / D
        i = next((k for k, c in enumerate(cum) if frac < c), N - 1)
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


def cum_of(d):
    s = sum(d); c = 0.0; out = []
    for x in d:
        c += x / s; out.append(round(c, 5))
    out[-1] = 1.0
    return out


def cost(feet, d, D, speeds):
    cum = cum_of(d); N = len(feet)
    return max(slip(feet, cum, D, v) for v in speeds) / (D / N + 0.12)


out = {"nota": "Ciclo e tempos por quadro (fração do ciclo) escolhidos pelo contato dos pés; velocidades do jogo não alteradas; cadência limitada (andar <= 4,8 Hz, correr <= 4,5 Hz).", "corpos": {}}
for sex, body in data["bodies"].items():
    out["corpos"][sex] = {}
    for act, speeds in SPEEDS.items():
        feet = body["feet"][act]["feet"]; N = len(feet)
        best = None
        Dmin = speeds[0] / CAD[act]
        for D in [round(Dmin + k * 2.0, 1) for k in range(0, 12)]:
            d = [1.0] * N
            cur = cost(feet, d, D, speeds)
            for it in range(160):
                i, j = random.sample(range(N), 2)
                nd = d[:]
                step = 0.25
                nd[i] += step; nd[j] -= step
                if nd[j] < 0.35:
                    continue
                c = cost(feet, nd, D, speeds)
                if c < cur - 1e-9:
                    d, cur = nd, c
            cand = (round(cur, 3), D, d)
            if best is None or cand[:2] < best[:2]:
                best = cand
        cum = cum_of(best[2])
        worst = max(slip(feet, cum, best[1], v) for v in speeds)
        out["corpos"][sex][act] = {"D": best[1], "cum": cum, "razao": best[0], "deslizamento_px": round(worst, 2), "tolerancia_px": round(best[1] / N + 0.12, 2), "cadencia_hz": round(speeds[0] / best[1], 2)}
        print(sex, act, {k: v for k, v in out["corpos"][sex][act].items() if k != "cum"})
(ROOT / "godot/design/heroi_ciclos_m06.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))
