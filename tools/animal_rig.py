"""M05 procedural animal rig: native-resolution pixel art with exact foot contact.

Every locomotion frame is produced from a gait model (2-bone IK legs, stance feet
move backwards in the body frame by exactly the ground distance), so a frame
selected by `distance / D * N` cannot slide. The manifest records, per frame, the
foot positions and which feet are planted; Godot tests recompute foot slip from it.

Original art, no external assets. Palettes follow the approved Campo 20 sprites.
Directions: E drawn (W = flip), S (toward camera) and N (away). Output:
  godot/data/animal_rig/<kind>/<clip>_<dir>_<i>.png  +  godot/data/animal_rig.json
Run: python tools/animal_rig.py
"""
import json, math
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "godot/data/animal_rig"
SS = 8


def hexc(s, a=255):
    s = s.lstrip('#')
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


def shade(c, f):
    return (max(0, min(255, int(c[0] * f))), max(0, min(255, int(c[1] * f))), max(0, min(255, int(c[2] * f))), 255)


class Cv:
    """Painter with a local frame: x right from body centre, y up from the ground (negative = up)."""

    def __init__(self, w, h, k, outline):
        self.w, self.h, self.k, self.outline = w, h, k, outline
        self.ax, self.gy = w / 2.0, h - 3.0
        self.img = Image.new('RGBA', (w, h), (0, 0, 0, 0))

    def P(self, x, y):
        return (self.ax + x * self.k, self.gy + y * self.k)

    def mask(self, fn):
        m = Image.new('L', (self.w * SS, self.h * SS), 0)
        d = ImageDraw.Draw(m)
        fn(d, lambda x, y: tuple(c * SS for c in self.P(x, y)), self.k * SS)
        return m.resize((self.w, self.h), Image.BOX).point(lambda v: 255 if v >= 118 else 0)

    def ell(self, cx, cy, rx, ry, rot=0.0):
        def f(d, T, ks):
            pts = []
            for i in range(36):
                a = i / 36 * 2 * math.pi
                x, y = rx * math.cos(a), ry * math.sin(a)
                pts.append(T(cx + x * math.cos(rot) - y * math.sin(rot), cy + x * math.sin(rot) + y * math.cos(rot)))
            d.polygon(pts, fill=255)
        return f

    def poly(self, pts):
        return lambda d, T, ks: d.polygon([T(*p) for p in pts], fill=255)

    def cap(self, p, q, w):
        def f(d, T, ks):
            a, b = T(*p), T(*q)
            d.line([a, b], fill=255, width=max(1, int(w * ks)))
            r = w * ks / 2
            for c in (a, b):
                d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], fill=255)
        return f

    def paint(self, shapes, col, hi=None, lo=None, extra=()):
        base = Image.new('L', (self.w, self.h), 0)
        for s in shapes:
            m = self.mask(s)
            base.paste(255, mask=m)
        self.img.paste(Image.new('RGBA', (self.w, self.h), col), mask=base)
        for group, c in ([(hi, shade(col, 1.22))] if hi else []) + ([(lo, shade(col, 0.74))] if lo else []) + list(extra):
            if not group:
                continue
            gm = Image.new('L', (self.w, self.h), 0)
            for s in group:
                gm.paste(255, mask=self.mask(s))
            inter = ImageChops.darker(gm, base)
            self.img.paste(Image.new('RGBA', (self.w, self.h), c), mask=inter)

    def dot(self, x, y, col):
        X, Y = self.P(x, y)
        if 0 <= int(X) < self.w and 0 <= int(Y) < self.h:
            self.img.putpixel((int(X), int(Y)), col)

    def finish(self):
        a = self.img.getchannel('A')
        px, ap = self.img.load(), a.load()
        out = self.img.copy()
        op = out.load()
        for y in range(self.h):
            for x in range(self.w):
                if ap[x, y] == 0:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < self.w and 0 <= ny < self.h and ap[nx, ny] > 0:
                            op[x, y] = self.outline
                            break
        return out


VIOLATIONS = []


def ik(hip, foot, l1, l2, bend, planted=False, tag=""):
    dx, dy = foot[0] - hip[0], foot[1] - hip[1]
    d = max(1e-6, math.hypot(dx, dy))
    reach = l1 + l2 - 0.02
    if d > reach:
        if planted:
            VIOLATIONS.append((tag, round(d, 2), round(reach, 2)))
        foot = (hip[0] + dx / d * reach, hip[1] + dy / d * reach)
        dx, dy, d = foot[0] - hip[0], foot[1] - hip[1], reach
    a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
    h = math.sqrt(max(l1 * l1 - a * a, 0))
    ux, uy = dx / d, dy / d
    bx, by = hip[0] + ux * a, hip[1] + uy * a
    px, py = -uy, ux
    if px * bend < 0:
        px, py = -px, -py
    return (bx + px * h, by + py * h), foot


def smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def foot_path(phase, S, duty, lift):
    """Foot offset from hip along travel axis. Stance: backwards at ground speed."""
    phase %= 1.0
    if phase < duty:
        return S / 2 - S * (phase / duty), 0.0, True
    u = (phase - duty) / (1 - duty)
    return -S / 2 + S * smooth(u), lift * math.sin(math.pi * u), False


# ---------------------------------------------------------------- species specs
SPEC = {
    "fox": dict(cell=(48, 34), k=0.8, outline=hexc('#2a2224'), base=hexc('#716b6e'), rust=hexc('#a8512f'), white=hexc('#dcd6cb'),
                dark=hexc('#2c282b'), hip_y=-10.0, hip_f=5.4, hip_h=-5.8, l1=5.6, l2=6.4, wu=3.5, wl=2.7, low=hexc("#6a4a3c"),
                gaits={"walk": dict(duty=0.62, lift=2.4, order="lateral", D=17.7, N=8, f=3.4, vmin=0, vmax=62),
                       "trot": dict(duty=0.50, lift=3.0, order="trot", D=24.0, N=8, f=4.2, vmin=62, vmax=110),
                       "gallop": dict(duty=0.30, lift=4.0, order="trot", D=43.0, N=8, f=4.8, vmin=110, vmax=230)},
                accel=240.0, brake=420.0, turn=7.0, shadow=(15, 4.0), bob=0.9, mass=1.0),
    "cow": dict(cell=(64, 46), k=1.0, outline=hexc('#3a2418'), base=hexc('#bd763f'), rust=hexc('#92593a'), white=hexc('#e8c9b0'),
                dark=hexc('#4a2c1c'), hip_y=-15.4, hip_f=11.5, hip_h=-15.2, l1=8.2, l2=9.6, wu=4.4, wl=3.2, low=hexc("#8a5638"),
                gaits={"walk": dict(duty=0.68, lift=2.2, order="lateral", D=17.6, N=8, f=2.0, vmin=0, vmax=50),
                       "trot": dict(duty=0.52, lift=2.8, order="trot", D=28.8, N=8, f=3.0, vmin=50, vmax=110)},
                accel=60.0, brake=140.0, turn=2.2, shadow=(24, 5.5), bob=0.5, mass=6.0),
}
SPEC_KIND = {"fox": "quad", "cow": "quad"}


# ---------------------------------------------------------------- quadruped, side view
def quad_side(kind, pose, phase=0.0, gait=None):
    sp = SPEC[kind]
    w, h = sp["cell"]
    cv = Cv(w, h, sp["k"], sp["outline"])
    B, R, W_, DK, RS = sp["base"], sp["rust"], sp["white"], sp["dark"], sp["rust"]
    feet = []
    g = sp["gaits"].get(gait) if gait else None
    # leg phases
    if g:
        if g["order"] == "lateral":
            off = {"HL": 0.0, "FL": 0.25, "HR": 0.5, "FR": 0.75}
        else:
            off = {"HL": 0.0, "FR": 0.0, "HR": 0.5, "FL": 0.5}
    body_dy = 0.0
    head_dy = 0.0
    crouch = 0.0
    if pose == "walk" and g:
        body_dy = -sp["bob"] * abs(math.sin(2 * math.pi * phase * 2)) * (0.6 if gait == "walk" else 1.0) * 0.5 + 0.3
        head_dy = 0.5 * math.sin(2 * math.pi * phase * 2)
        if gait == "gallop":
            body_dy = -2.4 * math.sin(2 * math.pi * phase) ** 2
    if pose == "stalk":
        crouch = 2.8
    if pose == "sleep":
        crouch = 6.2 if kind == "fox" else 0.0
    ydn = -body_dy + crouch  # screen shift down
    hipy = sp["hip_y"] + (-body_dy) * 0 + crouch * 0.0 - body_dy + (crouch if pose != "stalk" else crouch)
    hips = {"F": (sp["hip_f"], hipy), "H": (sp["hip_h"], hipy)}
    legs = []
    for name in ("HR", "FR", "HL", "FL"):
        side = name[1]
        hip = hips[name[0]]
        if pose in ("walk", "stalk") and g:
            dx, lift, stance = foot_path(phase + off[name], g["D"] * g["duty"] * (0.7 if pose == "stalk" else 1.0), g["duty"], g["lift"])
            foot = (hip[0] + dx, -lift)
            feet.append([name, round(cv.P(foot[0], 0)[0], 3), round(cv.P(0, foot[1])[1], 3), stance])
        else:
            foot = (hip[0] + (0.8 if name[0] == "F" else -0.8) + (0.0 if side == "L" else 0.9), 0.0)
            feet.append([name, round(cv.P(foot[0], 0)[0], 3), round(cv.P(0, 0)[1], 3), True])
        if pose == "pounce":
            ext = 1 if name[0] == "F" else -1
            foot = (hip[0] + ext * 6.5, -3.0 - (0.0 if side == "L" else 1.0))
        knee, foot = ik(hip, foot, sp["l1"], sp["l2"], -1 if name[0] == "H" else 0.35, pose in ("walk", "stalk") and bool(g) and feet[-1][3], f"{kind}-{gait}-{name}-{round(phase,2)}")
        legs.append((name, hip, knee, foot, side))

    def draw_leg(L, far):
        name, hip, knee, foot, side = L
        f = 0.74 if far else 1.0
        up = shade(R if kind == "fox" else B, f)
        low = shade(sp["low"], f)
        cv.paint([cv.cap(hip, knee, sp["wu"])], up, hi=[cv.cap((hip[0] - 0.4, hip[1]), (knee[0] - 0.4, knee[1]), sp["wu"] * 0.35)])
        cv.paint([cv.cap(knee, foot, sp["wl"])], low)
        cv.paint([cv.cap((foot[0] - 0.4, foot[1] - 0.4), (foot[0] + 1.3, foot[1] - 0.4), sp["wl"] * 0.8)], shade(DK, f))

    lying = pose == "sleep"
    for L in legs:
        if L[4] == "R" and not lying:
            draw_leg(L, True)
    if kind == "fox":
        _fox_body(cv, sp, pose, head_dy, body_dy, crouch, phase)
    else:
        _cow_body(cv, sp, pose, head_dy, body_dy, phase)
    for L in legs:
        if L[4] == "L" and not lying:
            draw_leg(L, False)
    return cv.finish(), feet, cv


def _fox_body(cv, sp, pose, head_dy, body_dy, crouch, phase):
    B, R, W_, DK = sp["base"], sp["rust"], sp["white"], sp["dark"]
    dy = body_dy + crouch
    tail_lift = 1.5 if pose in ("walk", "gallop") else 0.0
    tail_wave = 0.8 * math.sin(2 * math.pi * phase * 2) if pose == "walk" else 0.0
    # tail
    t = [(-7, -13.4 + dy), (-12, -14.4 + dy - tail_lift + tail_wave), (-18, -13.0 + dy - tail_lift + tail_wave),
         (-21, -11.0 + dy - tail_lift * 0.6 + tail_wave), (-17.5, -9.8 + dy - tail_lift * 0.6 + tail_wave),
         (-12, -10.5 + dy), (-7, -11.0 + dy)]
    if pose == "sleep":
        t = [(-7, -4), (-13, -3), (-14, -1.5), (-8, -1.0)]
    cv.paint([cv.poly(t)], B, hi=[cv.poly([(-7, -14 + dy), (-18, -14 + dy), (-18, -12 + dy), (-7, -12.5 + dy)])],
             lo=[cv.poly([(-7, -10.5 + dy), (-18, -10.2 + dy), (-17, -9.6 + dy), (-7, -9.8 + dy)])])
    if pose != "sleep":
        cv.paint([cv.poly([(-17.5, -13 + dy - tail_lift + tail_wave), (-21.5, -11 + dy - tail_lift * 0.6 + tail_wave),
                           (-17.5, -9.8 + dy - tail_lift * 0.6 + tail_wave), (-15.5, -11.5 + dy)])], DK)
    # body
    cv.paint([cv.ell(-1, -12.6 + dy, 8.6, 3.9), cv.ell(5, -12.2 + dy, 4.6, 4.3), cv.ell(-6, -12.7 + dy, 3.9, 3.8)], B,
             hi=[cv.ell(-1, -14.4 + dy, 8.0, 1.8)], lo=[cv.ell(-1, -9.4 + dy, 9.0, 1.5)],
             extra=[([cv.ell(3, -9.9 + dy, 5.2, 1.5)], W_), ([cv.ell(-2, -11.0 + dy, 6.5, 1.4)], R)])
    # neck + head
    hx, hy = 12.2, -15.4 + dy + head_dy
    if pose == "alert":
        hy -= 2.6
    if pose == "sleep":
        hy += 4.2
        hx += 1.5
    if pose in ("eat",):
        hy += 5.5
        hx += 2.0
    if pose == "stalk":
        hy += 2.5
    if pose == "pounce":
        hy -= 1.0
    cv.paint([cv.poly([(7.5, -15.5 + dy), (hx - 1.5, hy - 2.5), (hx + 1, hy + 2.5), (7.5, -9.5 + dy)])], B,
             extra=[([cv.ell(hx - 1.5, hy + 2.6, 2.7, 2.0)], R)])
    cv.paint([cv.ell(hx, hy, 3.5, 2.9)], B, hi=[cv.ell(hx - 0.5, hy - 1.2, 3.0, 1.3)])
    cv.paint([cv.poly([(hx + 1.6, hy - 1.4), (hx + 7.0, hy + 0.6), (hx + 7.0, hy + 1.8), (hx + 2.0, hy + 2.6)])], shade(B, 1.12),
             extra=[([cv.poly([(hx + 3.0, hy + 1.2), (hx + 7.0, hy + 1.4), (hx + 7.0, hy + 2.0), (hx + 3.0, hy + 2.6)])], W_)])
    cv.dot(hx + 7.0, hy + 0.8, hexc('#141012'))
    cv.dot(hx + 1.9, hy - 0.6, hexc('#141012'))
    ex = 0.0 if pose != "alert" else 0.6
    cv.paint([cv.poly([(hx - 1.4, hy - 2.2), (hx - 0.4 - ex * 0.3, hy - 6.4 - ex), (hx + 1.6, hy - 2.4)])], B,
             extra=[([cv.poly([(hx - 0.7, hy - 2.4), (hx - 0.4, hy - 5.0), (hx + 0.9, hy - 2.6)])], R)])


def _cow_body(cv, sp, pose, head_dy, body_dy, phase):
    B, R, W_, DK = sp["base"], sp["rust"], sp["white"], sp["dark"]
    dy = body_dy - 3.2 + (9.0 if pose == "sleep" else 0.0)
    sway = 1.0 * math.sin(2 * math.pi * phase) if pose == "walk" else 0.0
    cv.paint([cv.cap((-17.5, -24 + dy), (-19.5 + sway * 0.3, -14 + dy), 1.6)], R)
    cv.paint([cv.ell(-19.7 + sway * 0.3, -12.8 + dy, 1.6, 2.2)], DK)
    cv.paint([cv.ell(0, -19.5 + dy, 17, 8.2), cv.ell(-12, -20 + dy, 6.5, 7.6), cv.ell(11, -19.6 + dy, 7, 8.2)], B,
             hi=[cv.ell(0, -23.6 + dy, 15, 3.4)], lo=[cv.ell(0, -12.4 + dy, 16, 2.4)],
             extra=[([cv.ell(-7, -12.0 + dy, 3.2, 2.4)], hexc('#e3a3a0')), ([cv.ell(-3, -17.5 + dy, 5, 3.0)], shade(R, 1.05)),
                    ([cv.ell(8, -22 + dy, 3.4, 2.0)], shade(R, 1.1))])
    hx, hy = 24.5, -17.5 + dy + head_dy
    if pose == "eat":
        hy += 9.0
        hx -= 1.0
    if pose == "sleep":
        hy += 2.5
    cv.paint([cv.poly([(14, -25 + dy), (hx - 3, hy - 3), (hx - 1, hy + 4), (15, -13 + dy)])], B)
    cv.paint([cv.ell(hx, hy, 4.4, 3.8)], B, hi=[cv.ell(hx - 0.8, hy - 1.6, 3.4, 1.4)])
    cv.paint([cv.ell(hx + 3.6, hy + 2.2, 2.6, 2.3)], hexc('#d7a590'))
    cv.dot(hx + 5.0, hy + 2.3, hexc('#2b1a14'))
    cv.dot(hx + 1.6, hy - 1.2, hexc('#1a110e'))
    cv.paint([cv.ell(hx - 3.6, hy - 3.0, 2.6, 1.1, -0.35)], shade(R, 0.9))
    cv.paint([cv.poly([(hx - 1.5, hy - 3.2), (hx - 0.5, hy - 6.4), (hx + 0.6, hy - 3.2)])], hexc('#e6dcc8'))



def hop_params(phase, A, D, crouch=1.6):
    """Hop keyframes. Hind feet planted t in [0,.30], fore feet [.92,1.15]; air between.
    Returns body dy (up negative), pitch, per-foot (x_off, y_lift, planted) in body frame."""
    t = phase % 1.0
    air0, air1 = 0.30, 0.92
    if air0 <= t < air1:
        u = (t - air0) / (air1 - air0)
        dy = -A * math.sin(math.pi * u)
        pitch = 0.55 * math.sin(math.pi * u * 2 - math.pi * 0.5) * 0.0 + (0.3 - 0.6 * u)
    elif t < air0:
        dy = crouch * (1 - t / air0)
        pitch = 0.3 * (t / air0)
    else:
        dy = crouch * (t - air1) / (1 - air1)
        pitch = -0.3 * (1 - (t - air1) / (1 - air1))
    # hind stance: x from +H0 back by D*t; fore stance windows
    H0, F0 = 1.5, 7.0
    if t < 0.30:
        hind = (H0 - D * t, 0.0, True)
    elif t < air1:
        u = (t - 0.30) / (air1 - 0.30)
        hind = (H0 - D * 0.30 + (D * 0.30 + 0.0) * smooth(u) * 0.0 + (H0 + 2.0 - (H0 - D * 0.30)) * smooth(u), A * 0.55 * math.sin(math.pi * u) * 0.0 - 1.0 * math.sin(math.pi * u) * (A * 0.6), False)
    else:
        u = (t - air1) / (1 - air1)
        hind = (H0 + 2.0 - (D * 0.08 * u), 0.0 + 0.0, False)
    if t >= 0.92 or t < 0.15:
        tt = (t - 0.92) % 1.0
        fore = (F0 - D * tt, 0.0, True)
    else:
        u = (t - 0.15) / (0.92 - 0.15)
        fore = (F0 - D * 0.23 + (F0 - (F0 - D * 0.23)) * smooth(u) * 1.0, (A * 0.5) * math.sin(math.pi * u), False)
    return dy, pitch, hind, fore


MAMMALS = {
    "rabbit": dict(cell=(32, 28), k=0.9, outline=hexc('#33241f'), base=hexc('#9a7c63'), belly=hexc('#d8c4a6'), dark=hexc('#6d5444'),
                   ear_in=hexc('#c99a8c'), tail=hexc('#f0eadf'), hip_y=-5.0, hip_f=4.8, hip_h=-3.6, l1=3.3, l2=3.7, wu=2.8, wl=1.8,
                   gaits={"hop": dict(D=14.0, A=2.6, N=8, f=3.3, vmin=0, vmax=70), "sprint": dict(D=34.0, A=5.2, N=8, f=5.4, vmin=70, vmax=210)},
                   accel=520.0, brake=900.0, turn=14.0, shadow=(8, 2.4)),
    "squirrel": dict(cell=(36, 34), k=0.9, outline=hexc('#33261f'), base=hexc('#8c7a6a'), belly=hexc('#d4c3a6'), dark=hexc('#5a463e'),
                     ear_in=hexc('#b89a88'), tail=hexc('#a8957f'), hip_y=-4.6, hip_f=4.4, hip_h=-3.6, l1=2.8, l2=3.2, wu=2.6, wl=1.7,
                     gaits={"hop": dict(D=13.0, A=2.4, N=8, f=3.8, vmin=0, vmax=70), "sprint": dict(D=26.0, A=4.4, N=8, f=6.5, vmin=70, vmax=190)},
                     accel=480.0, brake=800.0, turn=12.0, shadow=(8, 2.2)),
}


def mammal_side(kind, pose, phase=0.0, gait=None):
    sp = MAMMALS[kind]
    w, h = sp["cell"]
    cv = Cv(w, h, sp["k"], sp["outline"])
    B, BL, DK = sp["base"], sp["belly"], sp["dark"]
    dy, pitch, hind, fore = 0.0, 0.0, (1.0, 0.0, True), (6.0, 0.0, True)
    feet = []
    if pose == "walk" and gait:
        g = sp["gaits"][gait]
        dy, pitch, hind, fore = hop_params(phase, g["A"], g["D"])
    hipy = sp["hip_y"] + dy
    hips = {"H": (sp["hip_h"], hipy), "F": (sp["hip_f"], hipy + 0.8)}
    posf = {"H": hind, "F": fore}
    if pose != "walk":
        posf = {"H": (sp["hip_h"] + 2.5, 0.0, True), "F": (sp["hip_f"] + 1.0, 0.0, True)}
    legs = {}
    for n in ("H", "F"):
        x, lift, plant = posf[n]
        foot = ((hips[n][0] + x) if pose == "walk" else x, -lift)
        if pose == "walk" and n == "H":
            foot = (x - 1.0, -lift)
        if pose == "walk" and n == "F":
            foot = (x, -lift)
        knee, foot = ik(hips[n], foot, sp["l1"], sp["l2"], -1 if n == "H" else 0.3, pose == "walk" and bool(plant), f"{kind}-{gait}-{n}-{round(phase,2)}")
        legs[n] = (hips[n], knee, foot)
        feet.append([n, round(cv.P(foot[0], 0)[0], 3), round(cv.P(0, foot[1])[1], 3), bool(plant)])
    # far fore leg (darker) slightly behind
    def draw_leg(n, far):
        hip, knee, foot = legs[n]
        f = 0.78 if far else 1.0
        off = 0.0 if not far else 1.0
        cv.paint([cv.cap((hip[0] + off, hip[1]), (knee[0] + off, knee[1]), sp["wu"])], shade(B, f))
        cv.paint([cv.cap((knee[0] + off, knee[1]), (foot[0] + off, foot[1]), sp["wl"])], shade(DK, f))
        cv.paint([cv.cap((foot[0] + off - 0.5, foot[1] - 0.3), (foot[0] + off + (2.0 if n == "H" else 1.0), foot[1] - 0.3), sp["wl"])], shade(DK, f))
    draw_leg("F", True)
    draw_leg("H", True)
    sit = pose in ("idle", "alert", "eat") and kind == "squirrel"
    ebob = 0.0
    if kind == "rabbit":
        _rabbit_body(cv, sp, pose, dy, pitch, phase)
    else:
        _squirrel_body(cv, sp, pose, dy, pitch, phase)
    draw_leg("F", False)
    draw_leg("H", False)
    return cv.finish(), feet, cv


def _rabbit_body(cv, sp, pose, dy, pitch, phase):
    B, BL, DK = sp["base"], sp["belly"], sp["dark"]
    if pose == "sleep":
        dy = 2.6
    cv.paint([cv.ell(-7.2, -7.4 + dy, 2.1, 2.1)], sp["tail"], lo=[cv.ell(-7.2, -6.2 + dy, 2.0, 0.9)])
    cv.paint([cv.ell(-0.5, -6.4 + dy, 6.8, 4.5, -pitch * 0.4), cv.ell(-3.4, -5.6 + dy, 4.3, 4.2)], B,
             hi=[cv.ell(-0.5, -8.6 + dy, 6.0, 1.9, -pitch * 0.4)], lo=[cv.ell(-0.5, -3.0 + dy, 6.5, 1.4)],
             extra=[([cv.ell(2.4, -3.6 + dy, 3.6, 1.5)], BL)])
    hx, hy = 6.6, -9.4 + dy - pitch * 3.0
    if pose == "alert":
        hy -= 1.2
        hx -= 0.6
    if pose == "eat":
        hy += 2.8 + 0.7 * math.sin(phase * 2 * math.pi * 3)
        hx += 1.2
    cv.paint([cv.ell(hx, hy, 3.5, 3.1, -pitch * 0.5)], B, hi=[cv.ell(hx - 0.4, hy - 1.2, 2.9, 1.2)])
    cv.paint([cv.ell(hx + 2.7, hy + 0.9, 1.7, 1.4)], BL)
    cv.dot(hx + 4.3, hy + 0.6, hexc('#2a1a16'))
    cv.dot(hx + 1.6, hy - 0.7, hexc('#140c0a'))
    rot = -0.95 if pose != "alert" else -1.25
    lean = -pitch * 1.5
    cv.paint([cv.ell(hx - 1.6, hy - 4.6 + lean, 1.3, 3.6, rot + 1.4)], B, extra=[([cv.ell(hx - 1.6, hy - 4.6 + lean, 0.6, 2.8, rot + 1.4)], sp["ear_in"])])
    cv.paint([cv.ell(hx - 0.2, hy - 4.2 + lean, 1.2, 3.4, rot + 1.6)], shade(B, 0.8))


def _squirrel_body(cv, sp, pose, dy, pitch, phase):
    B, BL, DK = sp["base"], sp["belly"], sp["dark"]
    sway = 0.8 * math.sin(phase * 2 * math.pi)
    tl = sp["tail"]
    cv.paint([cv.poly([(-4.5, -6 + dy), (-8.5, -9.5 + dy), (-10.2, -15 + dy + sway), (-8.0, -19.5 + dy + sway),
                       (-4.4, -18.8 + dy + sway), (-5.2, -14.0 + dy), (-2.5, -8.0 + dy)])], tl,
             hi=[cv.poly([(-8.0, -19.0 + dy + sway), (-5, -18.5 + dy + sway), (-6, -15 + dy), (-9, -14 + dy)])],
             lo=[cv.poly([(-6, -9 + dy), (-3.4, -8 + dy), (-4.5, -12 + dy), (-7, -12 + dy)])])
    up = pose in ("idle", "alert", "eat", "rest")
    cv.paint([cv.ell(-0.5, -5.4 + dy, 5.4, 3.5, -pitch * 0.4 - (0.35 if up else 0)), cv.ell(-3.2, -4.8 + dy, 3.6, 3.4)], B,
             hi=[cv.ell(-0.5, -7.2 + dy, 5.0, 1.6)], lo=[cv.ell(-0.5, -2.5 + dy, 5.0, 1.2)], extra=[([cv.ell(2.0, -3.6 + dy, 3.0, 1.5)], BL)])
    hx, hy = 5.4, -8.0 + dy - pitch * 2.0 - (1.5 if up else 0)
    if pose == "eat":
        hy += 1.5 + 0.6 * math.sin(phase * 2 * math.pi * 3)
    cv.paint([cv.ell(hx, hy, 2.9, 2.5)], B, hi=[cv.ell(hx - 0.3, hy - 1, 2.4, 1.0)])
    cv.paint([cv.ell(hx + 2.1, hy + 0.7, 1.4, 1.1)], BL)
    cv.dot(hx + 3.2, hy + 0.5, hexc('#1a110e'))
    cv.dot(hx + 1.3, hy - 0.5, hexc('#140c0a'))
    cv.paint([cv.poly([(hx - 1.6, hy - 1.8), (hx - 1.2, hy - 4.2), (hx - 0.2, hy - 2.0)])], B)


BIRDS = {
    "hen": dict(cell=(32, 28), k=1.0, outline=hexc('#3a1f14'), base=hexc('#b05a2a'), wing=hexc('#8f4524'), light=hexc('#cf7a3a'), comb=hexc('#c02a30'),
                beak=hexc('#d8a030'), leg=hexc('#c9a040'), hip=(0.6, -5.4), l1=3.5, l2=3.7, body=(5.8, 4.5), tail="hen",
                gaits={"walk": dict(duty=0.6, lift=1.8, D=10.0, N=8, f=2.6, vmin=0, vmax=48),
                       "run": dict(duty=0.4, lift=2.4, D=16.0, N=8, f=6.0, vmin=48, vmax=130)},
                accel=300.0, brake=600.0, turn=10.0, shadow=(7, 2.2)),
    "rooster": dict(cell=(34, 32), k=1.08, outline=hexc('#241812'), base=hexc('#9a3a1e'), wing=hexc('#2f4a3c'), light=hexc('#d9772c'), comb=hexc('#d9333a'),
                    beak=hexc('#d8a030'), leg=hexc('#c0983c'), hip=(0.8, -5.8), l1=3.7, l2=3.9, body=(6.0, 4.7), tail="rooster",
                    gaits={"walk": dict(duty=0.6, lift=2.0, D=11.0, N=8, f=2.6, vmin=0, vmax=52),
                           "run": dict(duty=0.4, lift=2.6, D=17.0, N=8, f=6.0, vmin=52, vmax=140)},
                    accel=300.0, brake=600.0, turn=10.0, shadow=(7.5, 2.3)),
}


def bird_side(kind, pose, phase=0.0, gait=None):
    sp = BIRDS[kind]
    w, h = sp["cell"]
    cv = Cv(w, h, sp["k"], sp["outline"])
    B, WG, LG = sp["base"], sp["wing"], sp["light"]
    g = sp["gaits"].get(gait) if gait else None
    feet = []
    bob = 0.0
    head_dx = 0.0
    head_dy = 0.0
    if pose == "walk" and g:
        bob = 0.5 * abs(math.sin(2 * math.pi * phase)) * (1.0 if gait == "walk" else 2.0)
        head_dx = 1.5 * math.sin(2 * math.pi * phase + 1.0) if gait == "walk" else 0.8
    hip = (sp["hip"][0], sp["hip"][1] - bob)
    if pose == "sleep":
        hip = (sp["hip"][0], sp["hip"][1] + 2.2)
    legs = []
    for n, off in (("R", 0.5), ("L", 0.0)):
        if pose == "walk" and g:
            dx, lift, st = foot_path(phase + off, g["D"] * g["duty"], g["duty"], g["lift"])
            foot = (hip[0] + dx, -lift)
        else:
            foot = (hip[0] + (0.7 if n == "L" else -0.9), 0.0)
            st = True
        knee, foot = ik(hip, foot, sp["l1"], sp["l2"], 1, pose == "walk" and bool(g) and bool(st), f"{kind}-{gait}-{n}-{round(phase,2)}")
        feet.append([n, round(cv.P(foot[0], 0)[0], 3), round(cv.P(0, foot[1])[1], 3), bool(st)])
        legs.append((n, knee, foot))

    def leg(L, far):
        n, knee, foot = L
        f = 0.75 if far else 1.0
        c = shade(sp["leg"], f)
        cv.paint([cv.cap(hip, knee, 1.5), cv.cap(knee, foot, 1.3)], c)
        cv.paint([cv.cap((foot[0] - 0.5, foot[1] - 0.2), (foot[0] + 2.4, foot[1] - 0.2), 1.2)], c)

    if pose != "sleep":
        leg(legs[0], True)
    # tail
    bx, by = 0.0, -8.6 - bob + (1.8 if pose == "sleep" else 0.0)
    if sp["tail"] == "hen":
        cv.paint([cv.poly([(-4.5, by + 1.0), (-9.2, by - 5.0), (-7.8, by - 1.0), (-8.6, by + 1.5), (-4.5, by + 3.5)])], WG, hi=[cv.poly([(-5, by), (-8.8, by - 4.5), (-7, by - 0.5)])])
    else:
        cv.paint([cv.poly([(-4.5, by + 1.0), (-8.0, by - 6.5), (-11.5, by - 8.0), (-12.0, by - 3.0), (-9.5, by + 1.0), (-4.5, by + 3.5)])], WG,
                 hi=[cv.poly([(-6, by - 1), (-10.5, by - 7), (-11.2, by - 4.5), (-8, by)])], lo=[cv.poly([(-5, by + 3), (-9, by + 0.5), (-9.5, by + 1.5), (-5, by + 3.6)])])
    rx, ry = sp["body"]
    cv.paint([cv.ell(0, by, rx, ry, -0.12), cv.ell(3.3, by + 0.1, rx * 0.6, ry * 0.92)], B,
             hi=[cv.ell(0, by - 2.2, rx * 0.9, 1.8)], lo=[cv.ell(0, by + 3.4, rx * 0.95, 1.4)])
    cv.paint([cv.ell(-0.8, by - 0.2, rx * 0.62, ry * 0.58, -0.1)], WG, hi=[cv.ell(-0.8, by - 1.4, rx * 0.5, 0.9)])
    hx, hy = 5.6 + head_dx, by - 5.6 + head_dy
    if pose == "peck":
        hx += 2.6
        hy += 5.4 + 1.6 * math.sin(phase * 2 * math.pi * 2)
    if pose == "alert":
        hy -= 1.2
    if pose == "sleep":
        hx -= 3.5
        hy += 3.8
    cv.paint([cv.poly([(2.5, by - 3), (hx - 1.2, hy), (hx + 1.6, hy + 1.8), (3.5, by + 2.8)])], B)
    cv.paint([cv.ell(hx, hy, 2.5, 2.4)], B, hi=[cv.ell(hx - 0.3, hy - 1.0, 2.0, 0.9)])
    if pose != "sleep":
        cv.paint([cv.poly([(hx + 1.6, hy - 0.6), (hx + 4.6, hy + 0.5), (hx + 1.8, hy + 1.6)])], sp["beak"])
    cv.dot(hx + 0.9, hy - 0.5, hexc('#120a08') if pose != "sleep" else sp["outline"])
    if kind == "hen":
        cv.paint([cv.ell(hx - 0.3, hy - 2.3, 1.3, 1.2), cv.ell(hx + 0.9, hy - 2.1, 0.9, 0.9)], sp["comb"])
        cv.paint([cv.ell(hx + 1.4, hy + 2.0, 0.8, 1.2)], sp["comb"])
    else:
        cv.paint([cv.ell(hx - 0.8, hy - 2.7, 1.1, 1.4), cv.ell(hx + 0.4, hy - 3.1, 1.1, 1.6), cv.ell(hx + 1.4, hy - 2.4, 0.9, 1.2)], sp["comb"])
        cv.paint([cv.ell(hx + 1.7, hy + 2.2, 0.9, 1.5)], sp["comb"])
        cv.paint([cv.poly([(hx - 1.5, hy + 1.2), (hx + 1.6, hy + 2.4), (3.8, by - 0.8), (1.5, by - 3.2)])], LG)
    if pose != "sleep":
        leg(legs[1], False)
    return cv.finish(), feet, cv


def save(img, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)



# ------------------------------------------------------------- front/back views
FRONT = {
    # body (rx,ry,cy), head (rx,ry,cy), leg x offset, hip y, leg length, widths
    "fox": dict(body=(4.6, 4.2, -12.5), head=(3.6, 3.0, -15.8), lx=2.6, hip=-9.5, ln=11.0, w=3.3, c="base", legc="rust", low="low"),
    "cow": dict(body=(9.5, 8.6, -21.0), head=(4.6, 5.0, -21.5), lx=5.6, hip=-14.0, ln=15.5, w=4.4, c="base", legc="base", low="low"),
    "rabbit": dict(body=(4.6, 5.0, -6.5), head=(3.2, 3.0, -10.4), lx=2.4, hip=-4.0, ln=6.0, w=2.8, c="base", legc="base", low="dark"),
    "squirrel": dict(body=(3.6, 4.0, -5.8), head=(2.8, 2.6, -9.2), lx=2.0, hip=-3.8, ln=5.8, w=2.4, c="base", legc="base", low="dark"),
    "hen": dict(body=(4.4, 4.8, -8.6), head=(2.2, 2.4, -14.6), lx=1.7, hip=-5.2, ln=5.8, w=1.5, c="base", legc="leg", low="leg"),
    "rooster": dict(body=(4.6, 5.0, -9.2), head=(2.3, 2.5, -15.6), lx=1.8, hip=-5.6, ln=6.4, w=1.6, c="base", legc="leg", low="leg"),
}
ALL = {**{k: SPEC[k] for k in SPEC}, **MAMMALS, **BIRDS}


def front_view(kind, back, pose, phase=0.0, gait=None):
    sp = ALL[kind]
    fr = FRONT[kind]
    w, h = sp["cell"]
    cv = Cv(w, h, sp["k"], sp["outline"])
    base = sp["base"]
    dark = sp.get("dark", sp.get("wing", shade(base, 0.6)))
    legcol = sp.get("rust", sp.get("leg", base)) if fr["legc"] == "rust" else (sp.get("leg", base) if fr["legc"] == "leg" else base)
    lowcol = sp.get("low", sp.get("dark", sp.get("leg", dark))) if fr["low"] in ("low",) else (sp.get("leg", dark) if fr["low"] == "leg" else sp.get("dark", dark))
    feet = []
    g = sp["gaits"].get(gait) if gait else None
    bob = 0.0
    if pose == "walk" and g:
        bob = 0.45 * abs(math.sin(2 * math.pi * phase * 2)) * (1.0 + (0.5 if kind in ("rabbit", "squirrel") else 0.0))
        if kind in ("rabbit", "squirrel"):
            bob = 2.0 * abs(math.sin(math.pi * phase * 2))
    sgn = -1 if back else 1  # forward direction on screen (down = toward camera)
    offs = {"L": 0.0, "R": 0.5}
    duty = g.get("duty", 0.55) if g else 0.55
    S = g["D"] * duty if g else 0.0
    lift = g.get("lift", 2.0) if g else 2.0
    legs = []
    for n in ("L", "R"):
        x = fr["lx"] if n == "R" else -fr["lx"]
        if pose == "walk" and g:
            if kind in ("rabbit", "squirrel"):
                _, _, hind, fore = hop_params(phase, g["A"], g["D"])
                src = fore if n == "R" else hind
                fy = sgn * (src[0] - (sp["hip_f"] if n == "R" else 1.0)) - src[1] * 0.5
                st = src[2]
            else:
                dx, lf, st = foot_path(phase + offs[n], S, duty, lift * 0.6)
                fy = sgn * dx - lf
        else:
            fy, st = 0.0, True
        legs.append((n, x, fy, st))
        feet.append([n, round(cv.P(x, 0)[0], 3), round(cv.P(0, fy)[1], 3), bool(st)])
    hipy = fr["hip"] - bob

    def leg(L, ghost):
        n, x, fy, st = L
        f = 0.75 if ghost else 1.0
        foot = (x, fy)
        hip = (x * 0.9, hipy)
        knee = ((hip[0] + foot[0]) / 2, (hip[1] + foot[1]) / 2)
        cv.paint([cv.cap(hip, knee, fr["w"])], shade(legcol, f))
        cv.paint([cv.cap(knee, foot, fr["w"] * 0.8)], shade(lowcol, f))
        cv.paint([cv.ell(foot[0], foot[1] - 0.2, fr["w"] * 0.62, 0.9)], shade(sp.get("dark", lowcol), f))

    bx, by, bcy = fr["body"]
    hx, hy, hcy = fr["head"]
    bcy -= bob
    hcy -= bob
    if back:
        for L in legs:
            pass
    # order: far legs, body, head/tail, near legs. S view: head in front of body.
    if not back:
        cv.paint([cv.ell(0, bcy, bx, by)], base, hi=[cv.ell(-0.6, bcy - by * 0.45, bx * 0.8, by * 0.45)], lo=[cv.ell(0, bcy + by * 0.55, bx * 0.9, by * 0.4)])
        for L in legs:
            leg(L, False)
        _front_head(cv, sp, kind, fr, hcy, pose, phase)
    else:
        for L in legs:
            leg(L, True)
        _back_tail(cv, sp, kind, fr, bcy, pose, phase)
        cv.paint([cv.ell(0, bcy, bx, by)], base, hi=[cv.ell(-0.6, bcy - by * 0.45, bx * 0.8, by * 0.45)], lo=[cv.ell(0, bcy + by * 0.55, bx * 0.9, by * 0.4)])
        _back_head(cv, sp, kind, fr, hcy, bcy)
        for L in legs:
            leg(L, False)
    return cv.finish(), feet, cv


def _front_head(cv, sp, kind, fr, hcy, pose, phase):
    hx, hy, _ = fr["head"]
    base = sp["base"]
    eye = hexc('#140c0a')
    dy = 0.0
    if pose == "eat" or pose == "peck":
        dy = 2.0
    hcy += dy
    if kind == "fox":
        for sx in (-1, 1):
            cv.paint([cv.poly([(sx * 1.2, hcy - 2.2), (sx * 3.4, hcy - 7.4), (sx * 3.6, hcy - 1.2)])], base,
                     extra=[([cv.poly([(sx * 1.9, hcy - 2.4), (sx * 3.1, hcy - 5.6), (sx * 3.2, hcy - 1.8)])], sp["rust"])])
        cv.paint([cv.ell(0, hcy, hx, hy)], base, hi=[cv.ell(0, hcy - 1.4, hx * 0.8, 0.9)])
        cv.paint([cv.ell(0, hcy + 1.6, 1.9, 1.7)], sp["white"])
        cv.paint([cv.ell(0, hcy + 3.0, 1.1, 0.9)], hexc('#141012'))
        cv.dot(-1.7, hcy - 0.6, eye)
        cv.dot(1.7, hcy - 0.6, eye)
    elif kind == "cow":
        cv.paint([cv.ell(-5.8, hcy - 2.6, 2.6, 1.2, 0.3), cv.ell(5.8, hcy - 2.6, 2.6, 1.2, -0.3)], shade(sp["rust"], 0.9))
        cv.paint([cv.poly([(-3.4, hcy - 4.2), (-4.4, hcy - 7.0), (-2.2, hcy - 4.6)]), cv.poly([(3.4, hcy - 4.2), (4.4, hcy - 7.0), (2.2, hcy - 4.6)])], hexc('#e6dcc8'))
        cv.paint([cv.ell(0, hcy, hx, hy)], base, hi=[cv.ell(0, hcy - 2.0, hx * 0.8, 1.2)])
        cv.paint([cv.ell(0, hcy + 3.4, 3.0, 2.2)], hexc('#d7a590'))
        cv.dot(-1.0, hcy + 3.6, hexc('#2b1a14'))
        cv.dot(1.0, hcy + 3.6, hexc('#2b1a14'))
        cv.dot(-2.6, hcy - 0.8, eye)
        cv.dot(2.6, hcy - 0.8, eye)
    elif kind in ("rabbit", "squirrel"):
        el = 3.6 if kind == "rabbit" else 1.6
        for sx in (-1, 1):
            cv.paint([cv.ell(sx * 1.8, hcy - 2.8 - el * 0.8, 1.2 if kind == "rabbit" else 1.1, el)], base,
                     extra=([([cv.ell(sx * 1.8, hcy - 2.8 - el * 0.8, 0.5, el * 0.78)], sp["ear_in"])] if kind == "rabbit" else []))
        cv.paint([cv.ell(0, hcy, hx, hy)], base, hi=[cv.ell(0, hcy - 1.2, hx * 0.8, 0.9)])
        cv.paint([cv.ell(0, hcy + 1.3, 1.5, 1.2)], sp["belly"])
        cv.dot(0, hcy + 1.0, hexc('#2a1a16'))
        cv.dot(-1.7, hcy - 0.5, eye)
        cv.dot(1.7, hcy - 0.5, eye)
    else:
        cv.paint([cv.ell(0, hcy, hx, hy)], base, hi=[cv.ell(0, hcy - 1.0, hx * 0.8, 0.8)])
        cv.paint([cv.poly([(-0.8, hcy + 0.4), (0.8, hcy + 0.4), (0, hcy + 3.0)])], sp["beak"])
        if kind == "hen":
            cv.paint([cv.ell(0, hcy - 2.4, 0.9, 1.3)], sp["comb"])
        else:
            cv.paint([cv.ell(-0.8, hcy - 2.6, 0.9, 1.5), cv.ell(0.8, hcy - 2.8, 0.9, 1.7)], sp["comb"])
        cv.paint([cv.ell(0, hcy + 2.8, 0.8, 1.4)], sp["comb"])
        cv.dot(-1.3, hcy - 0.3, eye)
        cv.dot(1.3, hcy - 0.3, eye)


def _back_head(cv, sp, kind, fr, hcy, bcy):
    hx, hy, _ = fr["head"]
    base = sp["base"]
    hcy = hcy + 1.0
    if kind == "fox":
        for sx in (-1, 1):
            cv.paint([cv.poly([(sx * 1.2, hcy - 2.2), (sx * 3.4, hcy - 7.4), (sx * 3.6, hcy - 1.2)])], base)
        cv.paint([cv.ell(0, hcy, hx * 0.95, hy * 0.9)], shade(base, 0.92))
    elif kind in ("rabbit", "squirrel"):
        el = 3.6 if kind == "rabbit" else 1.6
        for sx in (-1, 1):
            cv.paint([cv.ell(sx * 1.8, hcy - 2.8 - el * 0.8, 1.2, el)], shade(base, 0.9))
        cv.paint([cv.ell(0, hcy, hx * 0.9, hy * 0.85)], shade(base, 0.92))
    elif kind == "cow":
        cv.paint([cv.ell(-5.8, hcy - 2.6, 2.6, 1.2, 0.3), cv.ell(5.8, hcy - 2.6, 2.6, 1.2, -0.3)], shade(sp["rust"], 0.9))
        cv.paint([cv.ell(0, hcy, hx * 0.9, hy * 0.8)], shade(base, 0.95))
    else:
        cv.paint([cv.ell(0, hcy, hx * 0.9, hy * 0.9)], shade(base, 0.95))
        if kind == "rooster":
            cv.paint([cv.ell(0, hcy - 2.8, 0.9, 1.6)], sp["comb"])


def _back_tail(cv, sp, kind, fr, bcy, pose, phase):
    wag = 0.9 * math.sin(phase * 2 * math.pi * 2) if pose == "walk" else 0.0
    if kind == "fox":
        cv.paint([cv.ell(wag, bcy + 4.5, 2.6, 5.5)], sp["base"], extra=[([cv.ell(wag, bcy + 8.6, 2.2, 2.0)], sp["dark"])])
    elif kind == "cow":
        cv.paint([cv.cap((wag * 0.4, bcy - 4), (wag * 0.4, bcy + 7), 1.6)], sp["rust"])
        cv.paint([cv.ell(wag * 0.4, bcy + 8, 1.6, 2.2)], sp["dark"])
    elif kind == "rabbit":
        cv.paint([cv.ell(0, bcy + 1.0, 2.2, 2.2)], sp["tail"])
    elif kind == "squirrel":
        cv.paint([cv.ell(wag * 0.4, bcy - 2.0, 3.4, 7.0)], sp["tail"], lo=[cv.ell(wag * 0.4, bcy + 3, 3.0, 2.0)])
    else:
        c = sp["wing"]
        cv.paint([cv.poly([(-3.5, bcy), (-2.5, bcy - 8.0), (0, bcy - 9.5), (2.5, bcy - 8.0), (3.5, bcy)])], c,
                 hi=[cv.poly([(-1.5, bcy - 1), (0, bcy - 8.5), (1.5, bcy - 1)])])


def build_front(manifest):
    for kind, entry in manifest["species"].items():
        sp = ALL[kind]
        for d, back in (("s", False), ("n", True)):
            for gname, g in sp["gaits"].items():
                frames = []
                for i in range(g["N"]):
                    img, feet, _ = front_view(kind, back, "walk", i / g["N"], gname)
                    save(img, OUT / kind / f"{gname}_{d}_{i:02}.png")
                    frames.append({"file": f"animal_rig/{kind}/{gname}_{d}_{i:02}.png", "feet": feet})
                entry["gaits"][gname][d] = frames
            for pose in ("idle",) + (("eat",) if kind in ("fox", "cow", "rabbit", "squirrel") else ()) + (("peck",) if kind in ("hen", "rooster") else ()):
                clip = []
                n = 1 if pose == "idle" else 4
                for i in range(n):
                    if d == "n" and pose != "idle":
                        continue
                    img, feet, _ = front_view(kind, back, pose, i / n)
                    save(img, OUT / kind / f"{pose}_{d}_{i:02}.png")
                    clip.append({"file": f"animal_rig/{kind}/{pose}_{d}_{i:02}.png", "feet": feet})
                if clip:
                    entry["clips"].setdefault(pose + "_" + d, clip)


def build():
    manifest = {"schema": 1, "note": "Procedural candidate art; human art approval pending.", "species": {}}

    def add(kind, sp, fn):
        w, h = sp["cell"]
        entry = {"cell": [w, h], "anchor": [w / 2.0, h - 3.0], "k": sp["k"], "accel": sp["accel"], "brake": sp["brake"],
                 "turn": sp["turn"], "shadow": list(sp["shadow"]), "gaits": {}, "clips": {}}
        for gname, g in sp["gaits"].items():
            frames = []
            for i in range(g["N"]):
                img, feet, _ = fn(kind, "walk", i / g["N"], gname)
                save(img, OUT / kind / f"{gname}_e_{i:02}.png")
                frames.append({"file": f"animal_rig/{kind}/{gname}_e_{i:02}.png", "feet": feet})
            entry["gaits"][gname] = {k: g[k] for k in ("D", "N", "f", "vmin", "vmax")}
            entry["gaits"][gname]["D"] = round(g["D"] * sp["k"], 4)  # pixels per cycle (drawing is scaled by k)
            entry["gaits"][gname]["D_local"] = g["D"]
            entry["gaits"][gname]["e"] = frames
        poses = {"fox": ("idle", "alert", "eat", "stalk", "pounce", "sleep"), "cow": ("idle", "alert", "eat", "sleep"),
                 "rabbit": ("idle", "alert", "eat", "sleep"), "squirrel": ("idle", "alert", "eat", "rest"),
                 "hen": ("idle", "peck", "alert", "sleep"), "rooster": ("idle", "peck", "alert", "sleep")}[kind]
        for pose in poses:
            n = 4 if pose in ("eat", "peck") else 1
            clip = []
            for i in range(n):
                gname = None
                if pose == "stalk":
                    gname = "walk"
                img, feet, _ = fn(kind, pose, i / n, gname)
                save(img, OUT / kind / f"{pose}_e_{i:02}.png")
                clip.append({"file": f"animal_rig/{kind}/{pose}_e_{i:02}.png", "feet": feet})
            entry["clips"][pose] = clip
        manifest["species"][kind] = entry

    for kind in ("fox", "cow"):
        add(kind, SPEC[kind], quad_side)
    for kind in ("rabbit", "squirrel"):
        add(kind, MAMMALS[kind], mammal_side)
    for kind in ("hen", "rooster"):
        add(kind, BIRDS[kind], bird_side)
    build_front(manifest)
    manifest["violations"] = VIOLATIONS
    print("IK violations on planted feet:", len(VIOLATIONS), VIOLATIONS[:6])
    (ROOT / "godot/data/animal_rig.json").write_text(json.dumps(manifest, indent=1))
    print("rig frames written:", sum(len(list((OUT / k).glob('*.png'))) for k in manifest["species"]))


if __name__ == "__main__":
    build()
