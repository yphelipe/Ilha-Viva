"""Measure stance-foot ground speed per frame from PixelLab walk/run frames (side views).
For each consecutive frame pair, foot clusters in the bottom band are matched and the median of
the backwards shifts (stance feet move back in the body frame) gives delta = D/N, so the stride
per cycle is D = delta*N. Returns also per-frame foot x positions for the slip test."""
import json,sys
from pathlib import Path
from PIL import Image

def feet_clusters(im, band=4, floor=None):
    a = im.getchannel('A'); w, h = im.size; px = a.load()
    bottom = floor if floor is not None else max((y for y in range(h) for x in range(w) if px[x, y] > 127), default=0)
    cols = [x for x in range(w) if any(px[x, y] > 127 for y in range(bottom - band + 1, bottom + 1))]
    out = []
    for x in cols:
        if out and x - out[-1][-1] <= 1:
            out[-1].append(x)
        else:
            out.append([x])
    return [sum(c) / len(c) for c in out], bottom

def measure(frames):
    ims = [Image.open(f).convert('RGBA') for f in frames]
    floor = max(feet_clusters(im)[1] for im in ims)
    cl = [feet_clusters(im, 4, floor)[0] for im in ims]
    shifts = []
    n = len(ims)
    for i in range(n):
        a, b = cl[i], cl[(i + 1) % n]
        for x in a:
            if not b:
                continue
            nb = min(b, key=lambda y: abs(y - x))
            d = nb - x
            if -12 < d < 0.01:
                shifts.append(d)
    shifts.sort()
    if not shifts:
        return None
    # stance feet: the dominant group of negative shifts; take the median of the lower half magnitude
    neg = [s for s in shifts if s < -0.2]
    med = sorted(neg)[len(neg) // 2] if neg else 0.0
    return {"delta_px_per_frame": -med, "D_px": -med * n, "n": n, "floor": floor, "clusters": cl, "samples": len(neg)}

if __name__ == "__main__":
    base = Path(sys.argv[1])
    for d in ("east", "west"):
        fs = sorted(base.glob(f"{d}_*.png"))
        r = measure(fs)
        print(d, {k: (round(v, 2) if isinstance(v, float) else v) for k, v in (r or {}).items() if k != 'clusters'})
