"""M18: compara candidatos de uma direcao (quadros brutos do template) pela mesma regua do QA de corpos: ombros costas/frente e altura relativa a frente.
Uso: qa_candidato_direcao.py <corpo> <acao_pasta> [<pasta_candidata> ...]   (direcao norte vs sul da pasta vigente)"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
ART = Path(__file__).resolve().parents[1] / "godot/art_pixellab/hero"


def banda(path, y0=0.30, y1=0.42):
    a = np.array(Image.open(path).convert("RGBA"))[..., 3] > 200
    ys, xs = np.nonzero(a); top, h = ys.min(), ys.max() - ys.min() + 1
    rows = [a[y].nonzero()[0] for y in range(int(top + h * y0), max(int(top + h * y0) + 1, int(top + h * y1))) if a[y].any()]
    return float(np.mean([r.max() - r.min() + 1 for r in rows])), int(h)


def serie(folder, d):
    r = [banda(f) for f in sorted((ART / folder).glob(f"{d}_*.png"))]
    return float(np.mean([x[0] for x in r])), float(np.mean([x[1] for x in r]))


if __name__ == "__main__":
    corpo, pasta = sys.argv[1], sys.argv[2]
    s_o, s_h = serie(f"{corpo}_{pasta}", "south")
    print(f"sul   vigente: ombros {s_o:.1f} altura {s_h:.1f}")
    for f in [f"{corpo}_{pasta}"] + [f"{corpo}_{p}" for p in sys.argv[3:]]:
        n_o, n_h = serie(f, "north")
        print(f"norte {f:28s}: ombros {n_o:.1f} altura {n_h:.1f}  razao costas/frente {n_o / s_o:.2f}  altura rel {n_h / s_h:.2f}")
