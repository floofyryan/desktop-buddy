#!/usr/bin/env python3
"""Paints the garage as pixel art, into art/garage/.

The garage room (scripts/garage_room.gd) is 960 x 744 units; its art is
painted at a third of that, 320 x 248, and drawn three times the size, so
every art pixel is a crisp 3 x 3 block. What the room draws live (the map,
the souvenirs, the calendar's date, the photos, the vehicles) goes on top.

  wall_<id>.png    320 x 152  each wall look (scripts/decor.gd), down to the floor
  floor_<id>.png   320 x 96   each floor look, with the painted parking spot
  rug.png          the rug in front of the bench, where your buddy stands
  fixtures.png     320 x 248  shelves, the bench and what's on it, the map's
                              frame, the calendar, boards, mirror and hooks, plants
  front.png        320 x 248  ivy hanging from the beam, over everything on the wall
  props.png        320 x 96   what stands on the floor round the parking spot:
                              a tool chest, a drum, tyres, plants, a reading nook
  window.png, lamp_on.png, lamp_off.png  a window's frame, a shop lamp

Run from the project folder: python3 tools/make_garage.py
"""

import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from spritekit import OUTLINE, RAMPS, Sprite, edge, noise, rgba  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "garage")

W, H = 320, 248
FLOOR = 152  # art y of the floor (the room's FLOOR_Y, 456)
FH = H - FLOOR

WALLS = [
    {"id": "planks", "base": "74503a", "line": "4f3527"},
    {"id": "brick", "base": "86473a", "line": "5e3027"},
    {"id": "pegboard", "base": "a8845a", "line": "7d5f3d"},
    {"id": "teal", "base": "3d7a76", "line": "2c5c59"},
    {"id": "logs", "base": "7a5030", "line": "4f321d"},
    {"id": "stripes", "base": "5f4466", "line": "4a3450"},
]
FLOORS = [
    {"id": "concrete", "base": "6e6763", "front": "8a817a"},
    {"id": "checker", "base": "2e2c36", "front": "e8e4da"},
    {"id": "boards", "base": "6e4a2e", "front": "8a5e3a"},
    {"id": "redtile", "base": "8a3a32", "front": "a9493e"},
    {"id": "epoxy", "base": "29466e", "front": "3a5f94"},
]

TEAL = ["1f3a3a", "2c5752", "3f7a6e", "5a9a86", "86c0a4"]
STRIPE = ["5a3a14", "a87a22", "e0b23a", "f4d064", "fff0a0"]
TERRACOTTA = ["4a1e1c", "8c3a26", "c0603a", "dc8550", "f0ae78"]
CORK = ["5a3a22", "9a6a3c", "bf8c55", "d6a96f", "ecca92"]
BRASS = ["4a2e14", "8c6420", "c99a3a", "eccb5c", "fff0a8"]


# --- Helpers ---------------------------------------------------------------------

def mix(a, b, t):
    ca, cb = np.array(rgba(a), float), np.array(rgba(b), float)
    c = ca + (cb - ca) * t
    return "%02x%02x%02x" % tuple(int(round(v)) for v in c[:3])


def ramp_of(base):
    """Five shades of `base`, darkest first: shadows lean purple, lights warm."""
    return [mix(base, "1a1020", 0.6), mix(base, "2a1830", 0.3), base, mix(base, "ffd49a", 0.16),
            mix(base, "fff0d0", 0.34)]


def A(v):
    """Room units to art pixels."""
    return int(round(v / 3.0))


def R(sp, x0, y0, x1, y1, c, alpha=None):
    """Fills pixels x0..x1-1, y0..y1-1."""
    sp.put(sp.s.rect(x0, y0, x1, y1), c, alpha=alpha)


def P(sp, pts, c):
    sp.px(pts, c)


def streaks(w, h, sx, sy, seed):
    """Noise in -0.5..0.5 stretched sx wide and sy tall (wood grain, drips)."""
    rng = np.random.RandomState(seed)
    gw, gh = max(2, int(w / sx) + 2), max(2, int(h / sy) + 2)
    grid = Image.fromarray((rng.rand(gh, gw) * 255).astype(np.uint8))
    big = grid.resize((int(gw * sx) + 1, int(gh * sy) + 1), Image.BILINEAR)
    return np.array(big, float)[:h, :w] / 255.0 - 0.5


BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0


def bayer(w, h):
    return np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]


def outline_of(sp, mask, color):
    sp.put(edge(mask), color)


def thing(sp, mask, ramp, mode="dome", **kw):
    """A shaded object with an outline (spritekit's fill)."""
    return sp.fill(mask, ramp, mode=mode, **kw)


def shadow(sp, x0, y0, x1, y1, alpha=0.35):
    R(sp, x0, y0, x1, y1, "120a18", alpha)


# --- Walls -----------------------------------------------------------------------

def peeling_paint(sp, ramp, area, seed, amount=0.18):
    """Patches of old teal paint flaking off, like a weathered shed."""
    s = sp.s
    n = noise(W, FLOOR, 14, seed) + noise(W, FLOOR, 4, seed + 1) * 0.3
    patch = area & (n > 0.5 - amount)
    # Drop specks: a flake is a few pixels across at least.
    p = np.pad(patch, 1)
    patch &= (p[:-2, 1:-1] | p[2:, 1:-1]) & (p[1:-1, :-2] | p[1:-1, 2:])
    sp.put(patch, TEAL[2])
    lit = patch & (noise(W, FLOOR, 3, seed + 2) > 0.12)
    sp.put(lit, TEAL[3])
    sp.put(patch & (noise(W, FLOOR, 2, seed + 3) > 0.33), TEAL[4])
    # A dark chipped edge underneath, a pale one on top (it's raised paint).
    p = np.pad(patch, 1)
    below = p[2:, 1:-1] & ~patch
    sp.put(np.roll(below, 1, 0) & ~patch & (s.ys < FLOOR - 1), ramp[0])
    top = patch & ~p[:-2, 1:-1]
    sp.put(top, TEAL[4])
    sp.put(patch & ~p[2:, 1:-1], TEAL[1])


def grime(sp, ramp, seed, floor_weight=0.55, top_weight=0.35):
    """Darker dirt near the floor and under the beam, and drips down the wall."""
    s = sp.s
    n = noise(W, FLOOR, 6, seed) + noise(W, FLOOR, 2, seed + 7) * 0.4
    near = np.clip((s.ys - 96) / 50.0, 0, 1) * floor_weight + np.clip((34 - s.ys) / 14.0, 0, 1) * top_weight
    sp.put((n + near > 0.62) & (s.ys < FLOOR - 7), ramp[0], alpha=0.35)
    sp.put((n + near > 0.85) & (s.ys < FLOOR - 7), ramp[0], alpha=0.35)
    drips = streaks(W, FLOOR, 1.3, 30, seed + 3)
    sp.put((drips > 0.36) & (s.ys > 22) & (s.ys < 70 + 40 * (drips + 0.5)), ramp[0], alpha=0.22)


def skirting(sp):
    wood = RAMPS["brown"]
    R(sp, 0, 145, W, 146, OUTLINE)
    R(sp, 0, 146, W, FLOOR, wood[2])
    R(sp, 0, 146, W, 147, wood[4])
    R(sp, 0, 147, W, 148, wood[3])
    R(sp, 0, 150, W, 151, wood[1])
    R(sp, 0, 151, W, FLOOR, wood[0])
    rng = np.random.RandomState(4)
    for _ in range(22):
        x, y = rng.randint(0, W - 4), rng.randint(148, 150)
        R(sp, x, y, x + rng.randint(2, 6), y + 1, wood[1])
    for x in range(10, W, 40):
        P(sp, [(x, 149)], wood[0])
        P(sp, [(x - 1, 148)], wood[4])


def conduit(sp):
    """A grey conduit pipe up each side of the wall, with a junction box."""
    steel = RAMPS["steel"]
    for x in (1, W - 4):
        R(sp, x, 0, x + 3, 145, steel[2])
        R(sp, x, 0, x + 1, 145, steel[3])
        R(sp, x + 2, 0, x + 3, 145, steel[1])
        for y in range(12, 145, 30):
            R(sp, x - 1, y, x + 4, y + 2, steel[1])
            P(sp, [(x, y)], steel[4])
    for x in (0, W - 6):
        box = sp.s.rect(x, 100, x + 6, 110)
        thing(sp, box, "steel", mode="flat")
        P(sp, [(x + 2, 104), (x + 3, 104)], steel[0])


def wall_planks(look):
    sp = Sprite(W, FLOOR)
    r = ramp_of(look["base"])
    rng = np.random.RandomState(11)
    x = 0
    seams = []
    while x < W:
        w = min(int(rng.choice([11, 12, 13, 14])), W - x)
        tone = [mix(r[2], r[1], 0.4), r[2], mix(r[2], r[3], 0.45), r[2]][rng.randint(4)]
        R(sp, x, 0, x + w, FLOOR, tone)
        g = streaks(w, FLOOR, 1.4, 22, 100 + x)
        col = np.zeros((FLOOR, W), bool)
        col[:, x:x + w] = True
        grain = np.zeros((FLOOR, W))
        grain[:, x:x + w] = g
        sp.put(col & (grain < -0.27), mix(tone, r[1], 0.7))
        sp.put(col & (grain > 0.33), mix(tone, r[3], 0.6))
        seams.append((x, w, tone))
        x += w
    peeling_paint(sp, r, sp.s.ys > 0, 5, 0.12)
    grime(sp, r, 21)
    for x, w, tone in seams:
        R(sp, x, 0, x + 1, FLOOR, mix(tone, r[4], 0.35))
        R(sp, x + w - 2, 0, x + w - 1, FLOOR, r[1])
        R(sp, x + w - 1, 0, x + w, FLOOR, r[0])
        joint = rng.randint(30, 120)
        R(sp, x, joint, x + w - 1, joint + 1, r[0])
        R(sp, x + 1, joint + 1, x + w - 2, joint + 2, r[3])
        for nx in (x + 2, x + w - 4):
            for ny in (joint - 3, joint + 4, 6, 138):
                P(sp, [(nx, ny)], r[0])
                P(sp, [(nx, ny - 1)], r[4])
        if rng.rand() < 0.6:
            kx, ky = x + rng.randint(3, max(4, w - 4)), rng.randint(20, 130)
            knot = sp.s.ellipse(kx + 0.5, ky + 0.5, 1.6, 2.6)
            sp.put(knot, r[1])
            sp.put(edge(knot), r[0])
            P(sp, [(kx, ky)], mix(tone, r[0], 0.5))
            P(sp, [(kx - 1, ky - 3), (kx + 1, ky + 3)], r[3])
    conduit(sp)
    skirting(sp)
    return sp


def wall_brick(look):
    sp = Sprite(W, FLOOR)
    r = ramp_of(look["base"])
    mortar = mix(look["line"], "2a1830", 0.3)
    R(sp, 0, 0, W, FLOOR, mortar)
    rng = np.random.RandomState(3)
    bh, bw = 5, 12
    for row in range(FLOOR // bh + 1):
        y = row * bh
        x = -6 if row % 2 else 0
        while x < W:
            tone = [mix(r[2], r[1], 0.45), r[2], mix(r[2], "c06a48", 0.3), mix(r[2], r[3], 0.3)][rng.randint(4)]
            R(sp, x + 1, y + 1, x + bw, y + bh, tone)
            R(sp, x + 1, y + 1, x + bw, y + 2, mix(tone, r[4], 0.35))
            R(sp, x + 1, y + bh - 1, x + bw, y + bh, mix(tone, r[0], 0.4))
            if rng.rand() < 0.3:
                P(sp, [(x + rng.randint(2, bw - 1), y + rng.randint(2, bh - 1))], mix(tone, r[0], 0.5))
            if rng.rand() < 0.2:
                P(sp, [(x + 1, y + 1), (x + bw - 1, y + bh - 1)], mortar)
            x += bw
    # Old plaster, stained teal, still clinging on in places.
    s = sp.s
    n = noise(W, FLOOR, 9, 8) + noise(W, FLOOR, 3, 9) * 0.4
    plaster = (n > 0.3) & (s.ys < 144)
    sp.put(plaster, "c9b896")
    sp.put(plaster & (noise(W, FLOOR, 4, 10) > 0.05), TEAL[3])
    sp.put(plaster & (noise(W, FLOOR, 3, 11) > 0.25), TEAL[2])
    sp.put(plaster & (noise(W, FLOOR, 2, 12) < -0.3), "e0d4b4")
    p = np.pad(plaster, 1)
    sp.put(plaster & ~p[2:, 1:-1], r[0])
    sp.put(plaster & ~p[1:-1, 2:], TEAL[1])
    sp.put(plaster & ~p[:-2, 1:-1], "efe4c8")
    grime(sp, r, 31)
    conduit(sp)
    skirting(sp)
    return sp


def wall_pegboard(look):
    sp = Sprite(W, FLOOR)
    r = ramp_of(look["base"])
    R(sp, 0, 0, W, FLOOR, r[2])
    n = noise(W, FLOOR, 8, 41)
    sp.put(n > 0.2, mix(r[2], r[1], 0.4))
    sp.put(n < -0.25, mix(r[2], r[3], 0.4))
    for y in range(2, FLOOR - 6, 4):
        for x in range(2, W, 4):
            P(sp, [(x, y)], r[0])
            P(sp, [(x + 1, y + 1)], r[3])
    # Board edges every 80 pixels, held up with battens.
    for x in range(0, W, 80):
        R(sp, x, 0, x + 1, FLOOR, r[0])
        R(sp, x + 1, 0, x + 2, FLOOR, r[4])
    wood = RAMPS["wood"]
    for y in (40, 100):
        R(sp, 0, y, W, y + 3, wood[2])
        R(sp, 0, y, W, y + 1, wood[3])
        R(sp, 0, y + 3, W, y + 4, wood[0])
    grime(sp, r, 42, 0.4, 0.2)
    conduit(sp)
    skirting(sp)
    return sp


def wall_teal(look):
    sp = Sprite(W, FLOOR)
    r = ramp_of(look["base"])
    R(sp, 0, 0, W, 100, r[2])
    g = streaks(W, 100, 2, 14, 51)
    full = np.zeros((FLOOR, W))
    full[:100] = g
    sp.put((full > 0.3) & (sp.s.ys < 100), r[3])
    sp.put((full < -0.32) & (sp.s.ys < 100), r[1])
    # Cream tiles below a red stripe with a chrome trim.
    cream = ["8a7c66", "c8bba0", "ece2cc", "f7f0e0", "ffffff"]
    R(sp, 0, 100, W, FLOOR, cream[1])
    for y in range(102, 146, 6):
        for x in range(0, W, 6):
            R(sp, x + 1, y + 1, x + 6, y + 6, cream[2])
            P(sp, [(x + 1, y + 1), (x + 2, y + 1), (x + 1, y + 2)], cream[4])
            P(sp, [(x + 5, y + 5)], cream[1])
    R(sp, 0, 96, W, 101, "c8463c")
    R(sp, 0, 96, W, 97, "e8705a")
    R(sp, 0, 100, W, 101, "8c2f2a")
    R(sp, 0, 101, W, 103, "c1c4d8")
    R(sp, 0, 101, W, 102, "eef0fa")
    grime(sp, r, 52, 0.45, 0.3)
    conduit(sp)
    skirting(sp)
    return sp


def wall_logs(look):
    sp = Sprite(W, FLOOR)
    r = ramp_of(look["base"])
    chink = "c9b48f"
    rows = [r[0], r[3], r[4], r[3], r[2], r[2], r[2], r[1], r[1]]
    lh = len(rows)
    for top in range(0, FLOOR, lh):
        for k, c in enumerate(rows):
            if top + k < FLOOR:
                R(sp, 0, top + k, W, top + k + 1, c)
        R(sp, 0, top, W, top + 1, chink)
        R(sp, 0, top + 1, W, top + 2, r[0])
    bark = noise(W, FLOOR, 2, 61)
    sp.put(bark > 0.3, r[1], alpha=0.6)
    sp.put(bark < -0.36, r[4], alpha=0.5)
    rng = np.random.RandomState(62)
    for _ in range(30):
        kx, ky = rng.randint(4, W - 4), rng.randint(0, FLOOR // lh) * lh + 4
        knot = sp.s.ellipse(kx + 0.5, ky + 0.5, 2.2, 1.6)
        sp.put(knot, r[1])
        sp.put(edge(knot), r[0])
        P(sp, [(kx, ky)], r[3])
    grime(sp, r, 63, 0.4, 0.3)
    conduit(sp)
    skirting(sp)
    return sp


def wall_stripes(look):
    sp = Sprite(W, FLOOR)
    r = ramp_of(look["base"])
    for x in range(0, W, 8):
        R(sp, x, 0, x + 4, FLOOR, r[2])
        R(sp, x + 4, 0, x + 8, FLOOR, mix(r[2], r[3], 0.6))
        R(sp, x + 7, 0, x + 8, FLOOR, "a8865a")
        for y in range(4, FLOOR, 10):
            P(sp, [(x + 5, y), (x + 6, y + 1), (x + 5, y + 2), (x + 4, y + 1)], mix(r[3], "d9b26b", 0.4))
    # A dado rail, and the paper peeling at its seams.
    wood = RAMPS["wood"]
    R(sp, 0, 100, W, 104, wood[2])
    R(sp, 0, 100, W, 101, wood[4])
    R(sp, 0, 103, W, 104, wood[0])
    s = sp.s
    n = noise(W, FLOOR, 6, 71)
    peel = (n > 0.38) & (s.ys > 104) & (s.ys < 144)
    sp.put(peel, "cdbd9c")
    sp.put(edge(peel), r[0])
    grime(sp, r, 72, 0.5, 0.3)
    conduit(sp)
    skirting(sp)
    return sp


# --- Floors ----------------------------------------------------------------------

SPOT = (104, 12, 216, 92)  # the parking spot, from the floor's top (the room's SPOT)


def spot_paint(sp, back):
    """One big parking spot: chipped yellow lines, a tyre stop, hazard stripes."""
    x0, y0, x1, y1 = SPOT
    s = sp.s
    worn = noise(W, FH, 2, 81) + noise(W, FH, 6, 82) * 0.5
    ok = worn < 0.36
    lines = s.rect(x0, y0, x0 + 3, y1) | s.rect(x1 - 3, y0, x1, y1)
    sp.put(lines & ok, STRIPE[2])
    sp.put(lines & ok & (worn > 0.15), STRIPE[1])
    sp.put((s.rect(x0, y0, x0 + 1, y1) | s.rect(x1 - 3, y0, x1 - 2, y1)) & ok, STRIPE[3])
    # Hazard stripes across the back, a faded arrow at the front.
    band = s.rect(x0 + 3, y0, x1 - 3, y0 + 4)
    diag = ((s.xs + s.ys).astype(int) // 3) % 2 == 0
    sp.put(band & diag & ok, STRIPE[2])
    sp.put(band & ~diag & ok, "2e2a3a")
    cx = (x0 + x1) / 2
    arrow = s.poly([(cx - 10, y1 - 14), (cx, y1 - 22), (cx + 10, y1 - 14), (cx + 5, y1 - 14), (cx + 5, y1 - 6),
                    (cx - 5, y1 - 6), (cx - 5, y1 - 14)])
    sp.put(arrow & ok, "e8e2d0", alpha=0.28)
    # The tyre stop.
    sx, sy = int(cx) - 16, y0 + 6
    R(sp, sx - 1, sy - 1, sx + 33, sy + 4, OUTLINE)
    for k in range(32):
        R(sp, sx + k, sy, sx + k + 1, sy + 3, STRIPE[2] if (k // 4) % 2 == 0 else "2e2a3a")
    R(sp, sx, sy, sx + 32, sy + 1, mix(STRIPE[3], "ffffff", 0.25))
    P(sp, [(sx + 2, sy + 1), (sx + 29, sy + 1)], "c1c4d8")
    R(sp, sx, sy + 4, sx + 33, sy + 5, "120a18", alpha=0.35)


def floor_base(sp, back, front, seed):
    s = sp.s
    t = s.ys / FH
    level = np.clip(t * 4 + (bayer(W, FH) - 0.5) * 0.9, 0, 3.99).astype(int)
    shades = [mix(back, front, k / 3.0) for k in range(4)]
    for k, c in enumerate(shades):
        sp.put(level == k, c)
    n = noise(W, FH, 7, seed) + noise(W, FH, 2.5, seed + 1) * 0.5
    sp.put(n > 0.35, mix(back, "1a1020", 0.2), alpha=0.6)
    sp.put(n < -0.4, mix(front, "fff0d0", 0.12), alpha=0.6)
    rng = np.random.RandomState(seed + 2)
    for _ in range(900):
        x, y = rng.randint(0, W), rng.randint(0, FH)
        P(sp, [(x, y)], mix(back, "1a1020", 0.35) if rng.rand() < 0.6 else mix(front, "ffffff", 0.18))
    # Shade along the wall.
    R(sp, 0, 0, W, 1, "120a18", 0.5)
    R(sp, 0, 1, W, 3, "120a18", 0.25)


def oil_stains(sp, spots):
    s = sp.s
    for i, (x, y, rx) in enumerate(spots):
        blob = s.ellipse(x, y, rx, rx * 0.45) | s.ellipse(x + rx * 0.5, y + 1, rx * 0.55, rx * 0.3)
        sp.put(blob, "1a1424", alpha=0.32)
        sp.put(s.ellipse(x - 1, y, rx * 0.55, rx * 0.25), "1a1424", alpha=0.3)
        P(sp, [(int(x - rx * 0.4), int(y - 1)), (int(x - rx * 0.4) + 1, int(y - 1))], "7a6aa8")
        P(sp, [(int(x + rx * 0.2), int(y))], "5a9a96")


def cracks(sp, starts, color):
    rng = np.random.RandomState(91)
    for x, y, n in starts:
        for _ in range(n):
            P(sp, [(x, y)], color)
            x += 1
            y += rng.choice([-1, 0, 0, 1])
            if rng.rand() < 0.25:
                P(sp, [(x, y + rng.choice([-1, 1]))], color)


def floor_concrete(look, epoxy=False):
    sp = Sprite(W, FH)
    back, front = look["base"], look["front"]
    if not epoxy:
        # Warmer than the swatch, like a well-lit workshop.
        back, front = mix(back, "7a5a48", 0.3), mix(front, "a08068", 0.3)
    floor_base(sp, back, front, 85)
    s = sp.s
    if epoxy:
        flecks = np.random.RandomState(86)
        for _ in range(500):
            x, y = flecks.randint(0, W), flecks.randint(0, FH)
            P(sp, [(x, y)], ["e8eef8", "8ab4e8", "1a2a48"][flecks.randint(3)])
        for x in range(10, W, 48):
            sp.put(s.halfplane(x, 0, x - 20, FH) & ~s.halfplane(x + 8, 0, x - 12, FH), "ffffff", alpha=0.06)
    else:
        cracks(sp, [(20, 70, 22), (232, 40, 18), (140, 86, 26), (290, 16, 14)], mix(back, "1a1020", 0.5))
    # Faded tyre tracks, and oil.
    for k in range(2):
        tr = s.halfplane(-10, 86 + k * 5, 100, 50 + k * 5) & ~s.halfplane(-10, 89 + k * 5, 100, 53 + k * 5)
        sp.put(tr & (s.xs < 100), "120a18", alpha=0.08)
    oil_stains(sp, [(150, 60, 9), (168, 70, 5), (92, 30, 4), (236, 24, 4)])
    spot_paint(sp, back)
    return sp


def floor_checker(look):
    sp = Sprite(W, FH)
    dark, light = look["base"], look["front"]
    size = 16
    for row in range(FH // size + 1):
        for col in range(W // size):
            c = light if (row + col) % 2 == 0 else dark
            c = mix(c, "120a18", 0.22 * (1 - row * size / FH))
            x, y = col * size, row * size
            R(sp, x, y, x + size, y + size, c)
            R(sp, x, y, x + size, y + 1, mix(c, "ffffff", 0.15))
            R(sp, x, y, x + 1, y + size, mix(c, "ffffff", 0.1))
            R(sp, x + size - 1, y, x + size, y + size, mix(c, "000000", 0.15))
    n = noise(W, FH, 5, 87)
    sp.put(n > 0.33, "3a2a20", alpha=0.18)
    rng = np.random.RandomState(88)
    for _ in range(300):
        P(sp, [(rng.randint(0, W), rng.randint(0, FH))], "6a6070")
    R(sp, 0, 0, W, 2, "120a18", 0.4)
    oil_stains(sp, [(150, 60, 7)])
    spot_paint(sp, dark)
    return sp


def floor_boards(look):
    sp = Sprite(W, FH)
    back, front = look["base"], look["front"]
    rng = np.random.RandomState(89)
    for row in range(FH // 6 + 1):
        y = row * 6
        c = mix(back, front, min(1.0, y / FH))
        x = -rng.randint(0, 60)
        while x < W:
            w = rng.randint(50, 110)
            tone = mix(c, ["2a1830", "ffd49a", c][rng.randint(3)], 0.12)
            R(sp, x, y, x + w, y + 6, tone)
            R(sp, x, y + 1, x + w, y + 2, mix(tone, "ffe8c0", 0.15))
            R(sp, x + w - 1, y, x + w, y + 6, mix(tone, "1a1020", 0.5))
            P(sp, [(x + 2, y + 3), (x + w - 3, y + 3)], mix(tone, "1a1020", 0.6))
            x += w
        R(sp, 0, y, W, y + 1, mix(c, "1a1020", 0.55))
    g = streaks(W, FH, 20, 1.5, 90)
    sp.put(g > 0.33, mix(back, "1a1020", 0.3), alpha=0.5)
    R(sp, 0, 0, W, 2, "120a18", 0.4)
    oil_stains(sp, [(150, 60, 6)])
    spot_paint(sp, back)
    return sp


def floor_redtile(look):
    sp = Sprite(W, FH)
    back, front = look["base"], look["front"]
    grout = "c9b8a0"
    R(sp, 0, 0, W, FH, grout)
    rng = np.random.RandomState(92)
    for y in range(0, FH, 10):
        for x in range(0, W, 10):
            c = mix(mix(back, front, y / FH), ["2a1830", "ffd49a", "c06a48"][rng.randint(3)], 0.15)
            R(sp, x + 1, y + 1, x + 10, y + 10, c)
            R(sp, x + 1, y + 1, x + 10, y + 2, mix(c, "ffe0c0", 0.3))
            P(sp, [(x + 2, y + 2), (x + 3, y + 2)], mix(c, "ffffff", 0.4))
            R(sp, x + 1, y + 9, x + 10, y + 10, mix(c, "1a1020", 0.3))
    R(sp, 0, 0, W, 2, "120a18", 0.4)
    cracks(sp, [(30, 50, 10), (250, 20, 12)], mix(back, "1a1020", 0.5))
    spot_paint(sp, back)
    return sp


# --- The rug, where your buddy stands ---------------------------------------------

RUG = (88, 152, 232, 163)  # art pixels: x0, y0, x1, y1 (the fringe sticks out)


def rug():
    x0, y0, x1, y1 = RUG
    w, h = x1 - x0 + 6, y1 - y0 + 2
    sp = Sprite(w, h)
    s = sp.s
    red, deep, gold, teal, cream = "b0402e", "6e2030", "e0a040", "3f7a6e", "ecd8b0"
    body = s.rect(3, 0, w - 3, h - 2)
    sp.put(body, red)
    # Border bands.
    sp.put(body & ~s.rect(4, 1, w - 4, h - 3), deep)
    sp.put(s.rect(4, 1, w - 4, h - 3) & ~s.rect(5, 2, w - 5, h - 4), gold)
    sp.put(s.rect(5, 2, w - 5, h - 4) & ~s.rect(6, 3, w - 6, h - 5), deep)
    # Diamonds down the middle, alternating teal and cream.
    cy = (h - 2) // 2
    for k, cx in enumerate(range(12, w - 9, 10)):
        d = (np.abs(s.xs - cx - 0.5) + np.abs(s.ys - cy - 0.5) * 1.6) <= 3.2
        sp.put(d, teal if k % 2 == 0 else gold)
        sp.put((np.abs(s.xs - cx - 0.5) + np.abs(s.ys - cy - 0.5) * 1.6) <= 1.2, cream)
        P(sp, [(cx - 5, cy), (cx + 5, cy)], cream)
    for x in range(8, w - 8, 2):
        P(sp, [(x, 3)], mix(red, deep, 0.5))
        P(sp, [(x + 1, h - 5)], mix(red, deep, 0.5))
    # Worn, and lit along the back edge.
    sp.put(body & (noise(w, h, 3, 93) > 0.3), "f0c090", alpha=0.12)
    R(sp, 4, 0, w - 4, 1, mix(deep, "ffd49a", 0.3))
    # Fringes on the ends, and a shadow at the front.
    for y in range(1, h - 3, 2):
        P(sp, [(1, y), (2, y), (w - 3, y), (w - 2, y)], cream)
        P(sp, [(0, y), (w - 1, y)], "c9b48f")
    R(sp, 3, h - 2, w - 3, h - 1, "120a18", 0.45)
    R(sp, 4, h - 1, w - 4, h, "120a18", 0.25)
    sp.put(edge(body) & s.below(h - 3), OUTLINE)
    return sp


# --- Fixtures: shelves, bench, frame, wall things, plants ----------------------------

def beam(sp):
    """The beam along the top of the wall, with a copper pipe above it."""
    wood = RAMPS["brown"]
    R(sp, 0, 18, W, 19, OUTLINE)
    R(sp, 0, 19, W, 23, wood[2])
    R(sp, 0, 19, W, 20, wood[4])
    R(sp, 0, 20, W, 21, wood[3])
    R(sp, 0, 22, W, 23, wood[1])
    R(sp, 0, 23, W, 24, OUTLINE)
    R(sp, 0, 24, W, 26, "120a18", 0.3)
    g = streaks(W, 4, 18, 1.2, 94)
    full = np.zeros((H, W))
    full[19:23] = g
    sp.put(full > 0.3, wood[1])
    for x in range(20, W, 60):
        P(sp, [(x, 21), (x + 3, 21)], "2a2940")
        P(sp, [(x, 20), (x + 3, 20)], "c1c4d8")
    copper = ["4a1e1c", "8c4a2a", "c47a42", "e8a868", "ffd8a8"]
    R(sp, 0, 14, W, 17, copper[2])
    R(sp, 0, 14, W, 15, copper[3])
    R(sp, 0, 16, W, 17, copper[1])
    for x in range(30, W, 70):
        R(sp, x, 13, x + 3, 18, copper[1])
        R(sp, x, 13, x + 3, 14, copper[4])
    R(sp, 0, 17, W, 18, "120a18", 0.4)


def shelves(sp):
    wood = RAMPS["wood"]
    steel = RAMPS["steel"]
    for x0, x1 in ((A(14) - 1, A(250) + 1), (A(710) - 1, A(946) + 1)):
        # Slotted metal standards behind the shelves.
        for sx in (x0 + 4, x1 - 6):
            R(sp, sx, 70, sx + 2, 146, steel[1])
            R(sp, sx, 70, sx + 1, 146, steel[2])
            for y in range(72, 146, 3):
                P(sp, [(sx, y)], steel[0])
        for y in (A(218), A(262), A(306), A(350), A(394), A(438)):
            R(sp, x0, y, x1, y + 1, wood[4])
            R(sp, x0, y + 1, x1, y + 2, wood[3])
            R(sp, x0, y + 2, x1, y + 3, wood[1])
            R(sp, x0, y + 3, x1, y + 4, OUTLINE)
            g = streaks(x1 - x0, 2, 12, 1, y)
            for k in range(x1 - x0):
                if g[1, k] > 0.3:
                    P(sp, [(x0 + k, y + 1)], wood[2])
            R(sp, x0, y, x0 + 1, y + 4, OUTLINE)
            R(sp, x1 - 1, y, x1, y + 4, OUTLINE)
            if y + 8 < 150:
                R(sp, x0 + 1, y + 4, x1 - 1, y + 6, "120a18", 0.28)
                # Brackets.
                for bx in (x0 + 3, x1 - 7):
                    tri = sp.s.poly([(bx, y + 4), (bx + 5, y + 4), (bx + 5, y + 8)])
                    sp.put(tri, steel[2])
                    sp.put(edge(tri), steel[0])
                    P(sp, [(bx + 4, y + 5)], steel[4])


def bench(sp):
    wood = RAMPS["wood"]
    x0, x1 = A(256), A(704)
    top = A(414)
    # Shadow on the wall behind.
    R(sp, x0 + 1, top + 4, x1 - 1, FLOOR, "120a18", alpha=0.18)
    # Legs, a shelf low down, and what's stored there.
    for lx in (x0 + 2, x1 - 6):
        leg = sp.s.rect(lx, top + 3, lx + 4, FLOOR + 1)
        thing(sp, leg, "wood", mode="vcyl")
    shelf = sp.s.rect(x0 + 6, 148, x1 - 6, 150)
    thing(sp, shelf, "wood", mode="hcyl")
    # Drawers under the left end.
    cab = sp.s.rect(x0 + 6, top + 4, x0 + 28, 148)
    thing(sp, cab, "rust", mode="flat")
    R(sp, x0 + 7, top + 8, x0 + 27, top + 9, RAMPS["rust"][0])
    for dy in (top + 6, top + 11):
        R(sp, x0 + 15, dy, x0 + 19, dy + 1, "c1c4d8")
    # A stack of tyres.
    for k in range(3):
        y = 147 - k * 3
        t = sp.s.rect(x0 + 34, y - 3, x0 + 50, y, r=1.4)
        thing(sp, t, "rubber", mode="hcyl")
        R(sp, x0 + 39, y - 3, x0 + 45, y - 2, "6a6688")
    # A crate with a cloth over it.
    crate = sp.s.rect(x0 + 54, top + 8, x0 + 68, 148)
    thing(sp, crate, ["3a1f22", "8a5a34", "b07a44", "c99258", "e0b278"], mode="flat")
    for yy in (top + 11, top + 15):
        R(sp, x0 + 55, yy, x0 + 67, yy + 1, "8a5a34")
    sp.put(sp.s.line([(x0 + 55, top + 9), (x0 + 67, 147)]), "8a5a34")
    # Paint tins.
    for k, ramp in enumerate(("blue", "gold", "green")):
        tx = x0 + 72 + k * 6
        h = 6 if k != 1 else 8
        tin = sp.s.rect(tx, 148 - h, tx + 5, 148)
        thing(sp, tin, ramp, mode="vcyl")
        R(sp, tx + 1, 148 - h, tx + 4, 149 - h, "eef0fa")
    # A bucket and a red fuel can.
    bucket = sp.s.poly([(x0 + 92, 140), (x0 + 101, 140), (x0 + 100, 148), (x0 + 93, 148)])
    thing(sp, bucket, "steel", mode="vcyl")
    sp.put(sp.s.line([(x0 + 92, 140), (x0 + 96, 137), (x0 + 101, 140)]), "4b4767")
    can = sp.s.rect(x0 + 118, top + 7, x0 + 128, 148, r=1.2)
    thing(sp, can, "red", mode="vcyl")
    R(sp, x0 + 120, top + 5, x0 + 122, top + 7, "eef0fa")
    R(sp, x0 + 124, top + 5, x0 + 127, top + 6, OUTLINE)
    # A pegged-in drawer of bits on the right.
    box = sp.s.rect(x1 - 26, top + 9, x1 - 10, 148)
    thing(sp, box, "teal" if False else TEAL, mode="flat")
    R(sp, x1 - 22, top + 12, x1 - 14, top + 13, TEAL[4])
    # The top: a thick slab, lit along its front edge.
    slab = sp.s.rect(x0 - 1, top - 1, x1 + 1, top + 4)
    sp.put(slab, wood[2])
    R(sp, x0 - 1, top - 1, x1 + 1, top, OUTLINE)
    R(sp, x0, top, x1, top + 1, wood[4])
    R(sp, x0, top + 1, x1, top + 2, wood[3])
    R(sp, x0, top + 3, x1, top + 4, wood[1])
    R(sp, x0 - 1, top + 4, x1 + 1, top + 5, OUTLINE)
    R(sp, x0 - 1, top - 1, x0, top + 5, OUTLINE)
    R(sp, x1, top - 1, x1 + 1, top + 5, OUTLINE)
    g = streaks(x1 - x0, 1, 9, 1, 95)
    for k in range(x1 - x0):
        if g[0, k] > 0.28:
            P(sp, [(x0 + k, top + 2)], wood[1])
    # Scorch and stains on the top, a vice on the right end.
    P(sp, [(x0 + 60, top), (x0 + 61, top), (x0 + 100, top + 1)], wood[1])
    vice = sp.s.rect(x1 - 6, top - 5, x1 + 1, top)
    thing(sp, vice, "steel", mode="flat")
    R(sp, x1 - 8, top - 3, x1 + 3, top - 2, "2a2940")


def frame(sp):
    """The map's board: wood with a plank at the top for its title."""
    wood = ["3a1f22", "6e3a2c", "8a5a34", "a87046", "c99258"]
    x0, y0, x1, y1 = A(253), A(69), A(707), A(375)
    board = sp.s.rect(x0, y0, x1, y1)
    sp.put(board, wood[2])
    g = streaks(x1 - x0, y1 - y0, 14, 1.4, 96)
    full = np.zeros((H, W))
    full[y0:y1, x0:x1] = g
    sp.put(board & (full > 0.28), wood[1])
    sp.put(board & (full < -0.3), wood[3])
    # Planks of the board.
    for y in (y0 + 6, y0 + 12, y1 - 10, y1 - 5):
        R(sp, x0, y, x1, y + 1, wood[0])
        R(sp, x0, y + 1, x1, y + 2, wood[3])
    R(sp, x0, y0, x1, y0 + 1, wood[4])
    R(sp, x0, y0, x0 + 1, y1, wood[4])
    sp.put(edge(board), OUTLINE)
    R(sp, x0 + 1, y1, x1 + 1, y1 + 2, "120a18", 0.35)
    # A dark recess round the map itself.
    mx0, my0, mx1, my1 = A(268) - 1, A(108) - 1, A(692) + 1, A(344) + 1
    R(sp, mx0, my0, mx1, my1, OUTLINE)
    R(sp, mx0 - 1, my0 - 1, mx1 + 1, my0, wood[1])
    R(sp, mx0 - 1, my1, mx1 + 1, my1 + 1, wood[4])
    # Brass corners and screws.
    for cx, cy in ((x0, y0), (x1 - 4, y0), (x0, y1 - 4), (x1 - 4, y1 - 4)):
        c = sp.s.rect(cx, cy, cx + 4, cy + 4)
        sp.put(c, BRASS[2])
        P(sp, [(cx + 1, cy + 1)], BRASS[4])
        P(sp, [(cx + 2, cy + 2)], BRASS[0])
    # A wire up to a nail.
    sp.put(sp.s.line([(x0 + 20, y0), ((x0 + x1) / 2, y0 - 4), (x1 - 20, y0)]), "4b4767")
    P(sp, [((x0 + x1) // 2, y0 - 5)], "c1c4d8")


def calendar(sp):
    x0, y0, x1, y1 = A(18), A(78), A(102), A(170)
    R(sp, x0 + 1, y0 + 1, x1 + 1, y1 + 2, "120a18", 0.4)
    paper = sp.s.rect(x0, y0, x1, y1)
    sp.put(paper, "fbf6ea")
    R(sp, x0, y1 - 2, x1, y1, "e7dcc8")
    R(sp, x0 + 1, y1 - 2, x1 - 1, y1 - 1, "fbf6ea")
    R(sp, x0, y0, x1, y0 + 8, "d8343b")
    R(sp, x0, y0, x1, y0 + 1, "f06a5d")
    R(sp, x0, y0 + 7, x1, y0 + 8, "9c2640")
    sp.put(edge(paper), OUTLINE)
    for rx in (x0 + 6, x1 - 8):
        R(sp, rx, y0 - 2, rx + 2, y0 + 2, "c1c4d8")
        P(sp, [(rx, y0 - 2)], "eef0fa")
        P(sp, [(rx + 1, y0 + 1)], "626380")
    P(sp, [((x0 + x1) // 2, y0 - 3)], "626380")


def corkboard(sp, x0, y0, x1, y1, seed):
    wood = RAMPS["wood"]
    R(sp, x0 + 1, y0 + 1, x1 + 2, y1 + 2, "120a18", 0.4)
    outer = sp.s.rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1)
    sp.put(outer, wood[2])
    R(sp, x0 - 1, y0 - 1, x1 + 1, y0, wood[4])
    R(sp, x0 - 1, y0 - 1, x0, y1 + 1, wood[3])
    R(sp, x0 - 1, y1, x1 + 1, y1 + 1, wood[1])
    inner = sp.s.rect(x0 + 1, y0 + 1, x1 - 1, y1 - 1)
    sp.put(inner, CORK[2])
    n = noise(W, H, 1.2, seed)
    sp.put(inner & (n > 0.25), CORK[1])
    sp.put(inner & (n < -0.3), CORK[3])
    sp.put(inner & (n < -0.44), CORK[4])
    R(sp, x0 + 1, y0 + 1, x1 - 1, y0 + 2, CORK[0])
    sp.put(edge(outer), OUTLINE)


def mirror(sp):
    x0, y0, x1, y1 = A(714), A(76), A(780), A(174)
    R(sp, x0 + 1, y0 + 1, x1 + 2, y1 + 2, "120a18", 0.4)
    fr = sp.s.rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, r=2)
    thing(sp, fr, BRASS, mode="dome", radius=2)
    glass = sp.s.rect(x0 + 2, y0 + 2, x1 - 2, y1 - 2)
    sp.put(glass, "a9c6d8")
    sp.put(glass & sp.s.halfplane(x0 + 2, y0 + 12, x0 + 14, y0 + 2) & ~sp.s.halfplane(x0 + 2, y0 + 8, x0 + 10, y0 + 2),
           "d8eaf4")
    sp.put(glass & sp.s.halfplane(x0 + 2, y0 + 20, x0 + 22, y0 + 2) & ~sp.s.halfplane(x0 + 2, y0 + 18, x0 + 20, y0 + 2),
           "d8eaf4")
    R(sp, x0 + 2, y0 + 2, x1 - 2, y0 + 3, "6a8aa0")
    # A little flourish on top.
    top = sp.s.ellipse((x0 + x1) / 2, y0 - 1, 4, 2.5)
    thing(sp, top, BRASS)


def hooks(sp):
    x0, y0, x1, y1 = A(788), A(78), A(840), A(170)
    wood = RAMPS["wood"]
    rail = sp.s.rect(x0 - 1, y0 + 1, x1 + 1, y0 + 5)
    thing(sp, rail, "wood", mode="hcyl")
    R(sp, x0, y0 + 5, x1, y0 + 6, "120a18", 0.35)
    for hx in (x0 + 3, x0 + 8, x0 + 14):
        R(sp, hx, y0 + 4, hx + 1, y0 + 8, BRASS[2])
        P(sp, [(hx + 1, y0 + 8)], BRASS[2])
        P(sp, [(hx, y0 + 3)], BRASS[4])
    # A denim jacket.
    s = sp.s
    jx = x0 + 3.5
    jacket = s.poly([(jx - 3, y0 + 7), (jx + 3, y0 + 7), (jx + 5, y0 + 12), (jx + 5.5, y0 + 30), (jx - 5.5, y0 + 30),
                     (jx - 5, y0 + 12)])
    thing(sp, jacket, "blue", mode="vcyl", texture=0.25, clump=1.5)
    sp.put(s.line([(jx, y0 + 9), (jx, y0 + 29)]), RAMPS["blue"][0])
    P(sp, [(int(jx) - 3, y0 + 14), (int(jx) + 2, y0 + 14)], "f7cf4a")
    collar = s.poly([(jx - 3, y0 + 7), (jx, y0 + 12), (jx + 3, y0 + 7)])
    sp.put(collar, RAMPS["blue"][3])
    # A yellow raincoat.
    rx = x0 + 14.5
    coat = s.poly([(rx - 2.5, y0 + 7), (rx + 2.5, y0 + 7), (rx + 5, y0 + 13), (rx + 6, y0 + 29), (rx - 6, y0 + 29),
                   (rx - 5, y0 + 13)])
    thing(sp, coat, "gold", mode="vcyl")
    sp.put(s.line([(rx, y0 + 9), (rx, y0 + 28)]), RAMPS["gold"][1])
    for by in (y0 + 13, y0 + 18, y0 + 23):
        P(sp, [(int(rx) + 1, by)], RAMPS["gold"][0])
    # A red cap over the middle hook.
    cap = s.ellipse(x0 + 8.5, y0 + 9, 3.6, 3)
    cap &= s.below(y0 + 6.5) & s.above(y0 + 10)
    thing(sp, cap, "red")
    R(sp, x0 + 5, y0 + 10, x0 + 12, y0 + 11, RAMPS["red"][1])
    P(sp, [(x0 + 8, y0 + 6)], RAMPS["red"][4])


def toolbox(sp):
    x0, y0, x1, y1 = A(266), A(382), A(330), A(414)
    red = RAMPS["red"]
    handle = sp.s.rect(x0 + 6, y0 - 3, x1 - 6, y0 + 1, r=1) & ~sp.s.rect(x0 + 8, y0 - 1, x1 - 8, y0 + 1)
    sp.put(handle, "626380")
    sp.put(sp.s.rect(x0 + 6, y0 - 3, x1 - 6, y0 - 2), "c1c4d8")
    body = sp.s.rect(x0, y0, x1, y1)
    thing(sp, body, "red", mode="flat")
    R(sp, x0 + 1, y0 + 1, x1 - 1, y0 + 2, red[4])
    R(sp, x0 + 1, y0 + 2, x1 - 1, y0 + 3, red[3])
    R(sp, x0 + 1, y0 + 4, x1 - 1, y0 + 5, red[0])
    R(sp, x0 + 1, y0 + 5, x1 - 1, y0 + 6, red[1])
    R(sp, x0 + 1, y1 - 2, x1 - 1, y1 - 1, red[1])
    latch = sp.s.rect((x0 + x1) // 2 - 2, y0 + 3, (x0 + x1) // 2 + 2, y0 + 7)
    thing(sp, latch, "steel", mode="flat")
    # A sticker and a few scratches.
    R(sp, x0 + 3, y0 + 7, x0 + 7, y0 + 9, "f7cf4a")
    P(sp, [(x1 - 5, y0 + 7), (x1 - 4, y0 + 8), (x1 - 7, y1 - 3)], red[3])


def clipboard(sp):
    x0, y0, x1, y1 = A(338), A(376), A(372), A(414)
    board = sp.s.rect(x0, y0, x1, y1)
    thing(sp, board, ["3a1f22", "8a5a34", "b07a44", "c99258", "e0b278"], mode="flat")
    paper = sp.s.rect(x0 + 1, y0 + 2, x1 - 1, y1 - 1)
    sp.put(paper, "fbf6ea")
    for k in range(4):
        y = y0 + 5 + k * 2
        R(sp, x0 + 2, y, x1 - 2 - (k % 2) * 2, y + 1, "a8a8bc")
    sp.put(sp.s.line([(x0 + 2, y1 - 3), (x0 + 4, y1 - 2), (x1 - 2, y0 + 6)]), "d8343b")
    clip = sp.s.rect(x0 + 3, y0 - 1, x1 - 3, y0 + 2)
    thing(sp, clip, "steel", mode="flat")


def picture(sp):
    x0, y0, x1, y1 = A(380), A(362), A(438), A(414)
    R(sp, x0 + 1, y1, x1, y1 + 1, "120a18", 0.4)
    fr = sp.s.rect(x0, y0, x1, y1)
    thing(sp, fr, BRASS, mode="flat")
    R(sp, x0 + 1, y0 + 1, x1 - 1, y0 + 2, BRASS[4])
    R(sp, x0 + 1, y1 - 2, x1 - 1, y1 - 1, BRASS[1])
    R(sp, x0 + 2, y0 + 2, x1 - 2, y1 - 2, BRASS[1])
    # A little stand behind it.
    sp.put(sp.s.line([(x1 - 3, y0 + 4), (x1 + 1, y1 - 1)]), RAMPS["wood"][1])


def radio(sp):
    x0, y0, x1, y1 = A(594), A(380), A(632), A(414)
    s = sp.s
    sp.put(s.line([(x1 - 3, y0), (x1 + 1, y0 - 6)]), "9496b0")
    P(sp, [(x1 + 1, y0 - 7)], "eef0fa")
    body = s.rect(x0, y0, x1, y1, r=2.5)
    thing(sp, body, "rust", mode="flat")
    R(sp, x0 + 2, y0 + 1, x1 - 2, y0 + 2, RAMPS["rust"][4])
    R(sp, x0 + 1, y1 - 2, x1 - 1, y1 - 1, RAMPS["rust"][1])
    grille = s.rect(x0 + 1, y0 + 2, x0 + 7, y1 - 2, r=1)
    sp.put(grille, "e8dcc0")
    for y in range(y0 + 3, y1 - 2, 2):
        R(sp, x0 + 2, y, x0 + 6, y + 1, "8f7a5a")
    sp.put(edge(grille), RAMPS["rust"][0])
    R(sp, x0 + 7, y0 + 2, x1 - 1, y0 + 5, "d8cfb4")
    sp.put(edge(s.rect(x0 + 7, y0 + 2, x1 - 1, y0 + 5)), RAMPS["rust"][0])
    for kx in (x0 + 8, x1 - 3):
        k = s.circle(kx + 0.5, y1 - 4, 1.5)
        thing(sp, k, "black")
        P(sp, [(kx, y1 - 5)], "c9c2b0")


def paint_cans(sp):
    for i in range(3):
        cx = 636 + i * 20
        top = 386 + (4 if i == 1 else 0)
        x0, x1 = A(cx), A(cx + 18)
        y0, y1 = A(top), A(414)
        can = sp.s.rect(x0, y0, x1, y1)
        thing(sp, can, "steel", mode="vcyl")
        R(sp, x0, y0, x1, y0 + 1, "4b4767")
        R(sp, x0 + 1, y0, x1 - 1, y0 + 1, "eef0fa")
        # A drip of paint over the rim.
        P(sp, [(x0 + 1, y0 + 1)], ["e8c040", "3d7fbf", "e8c040"][i])
    sp.put(sp.s.line([(A(636) + 1, A(386)), (A(636) + 3, A(386) - 3), (A(654) - 1, A(386))]), "626380")


# --- Plants ----------------------------------------------------------------------------

LEAF = RAMPS["leaf"]
LEAF_DARK = ["16302c", "1f4a3a", "2e6a45", "4a8a4c", "6aaa5e"]


def leaf(sp, cx, cy, rx, ry, angle, ramp=LEAF, vein=True, holes=False):
    s = sp.s
    c, si = np.cos(angle), np.sin(angle)
    dx, dy = s.xs - cx, s.ys - cy
    u, v = dx * c + dy * si, -dx * si + dy * c
    m = (u / rx) ** 2 + (v / ry) ** 2 <= 1.0
    if holes:
        m &= ~((np.abs(v) < ry * 0.9) & (np.abs(v) > ry * 0.35) & (np.abs(np.sin(u * 1.4)) < 0.25))
    thing(sp, m, ramp, mode="dome", texture=0.15)
    if vein and rx > 2:
        line = (np.abs(v) < 0.5) & (np.abs(u) < rx * 0.8)
        sp.put(line & m, ramp[1])
    return m


def pot(sp, x0, y0, x1, y1, ramp=TERRACOTTA):
    s = sp.s
    body = s.poly([(x0, y0 + 2), (x1, y0 + 2), (x1 - 1.5, y1), (x0 + 1.5, y1)])
    thing(sp, body, ramp, mode="vcyl")
    rim = s.rect(x0 - 1, y0, x1 + 1, y0 + 3)
    thing(sp, rim, ramp, mode="hcyl")
    R(sp, x0, y0, x1, y0 + 1, mix(ramp[1], "1a1020", 0.3))
    return body | rim


def fern(sp, x, base):
    """A leafy fern in a pot, fronds arching out both ways."""
    s = sp.s
    for k, (dx, dy, ang) in enumerate([(-6, -6, -0.5), (6, -6, 0.5), (-4, -10, -0.9), (4, -10, 0.9),
                                        (0, -12, 1.57), (-8, -3, -0.2), (8, -3, 0.2)]):
        stem = s.line([(x, base - 2), (x + dx * 0.6, base - 2 + dy * 0.6), (x + dx, base - 2 + dy)])
        sp.put(stem, LEAF[1])
        for j in range(3):
            t = 0.45 + j * 0.25
            leaf(sp, x + dx * t, base - 2 + dy * t, 2.4, 1.1, ang + (0.6 if j % 2 else -0.6), ramp=LEAF, vein=False)
    pot(sp, x - 4, base - 4, x + 4, base + 2)


def monstera(sp, x, base, size=1.0, pot_ramp=TERRACOTTA):
    s = sp.s
    leaves = [(-7, -12, -0.6, 6, 4), (6, -14, 0.5, 6, 4), (-2, -20, -0.2, 6, 4.2), (9, -6, 0.2, 5, 3.3),
              (-9, -5, -0.3, 5, 3.3), (2, -9, 0.1, 5, 3.6)]
    for dx, dy, ang, rx, ry in leaves:
        sp.put(s.line([(x, base - 3), (x + dx * size * 0.7, base + dy * size * 0.8)]), LEAF_DARK[1])
    for k, (dx, dy, ang, rx, ry) in enumerate(leaves):
        leaf(sp, x + dx * size, base + dy * size, rx * size, ry * size, ang,
             ramp=LEAF if k % 2 else LEAF_DARK, holes=True)
    pot(sp, x - 6 * size, base - 5 * size, x + 6 * size, base + 2, pot_ramp)


def succulents(sp, x, base):
    s = sp.s
    for k, (dx, r, ramp) in enumerate([(0, 2.6, ["1e3a35", "3f7a6e", "6aaa8e", "9fd0b0", "d0f0d8"]),
                                       (7, 2.2, ["3a1830", "8a4a6a", "c07a8a", "e0a8b0", "f8d8d8"])]):
        cx = x + dx
        pot(sp, cx - 3, base - 3, cx + 3, base + 1, ["2a2940", "626380", "9496b0", "c1c4d8", "eef0fa"])
        rosette = s.ellipse(cx, base - 4.5, r + 0.5, r * 0.8)
        thing(sp, rosette, ramp)
        P(sp, [(int(cx), int(base - 5)), (int(cx) - 1, int(base - 4)), (int(cx) + 1, int(base - 4))], ramp[1])
    # A little cactus behind, with a pink flower.
    cx = x + 3.5
    body = s.rect(cx - 1.5, base - 12, cx + 1.5, base - 5, r=1.4)
    thing(sp, body, LEAF_DARK, mode="vcyl")
    arm = s.rect(cx + 1, base - 10, cx + 3.5, base - 8.5, r=0.6) | s.rect(cx + 2.5, base - 12, cx + 3.5, base - 9)
    thing(sp, arm, LEAF_DARK, mode="vcyl")
    P(sp, [(int(cx), int(base - 13)), (int(cx) - 1, int(base - 12))], "e8739a")
    P(sp, [(int(cx), int(base - 12))], "ffd0e0")


def pothos(sp, x, base, drop):
    """A trailing plant whose vines spill down over the edge."""
    s = sp.s
    rng = np.random.RandomState(int(x))
    for vx, length in ((x - 3, drop), (x + 2, drop - 4), (x + 5, drop - 9)):
        pts = [(vx + np.sin(k * 0.7) * 0.9, base + k) for k in range(length)]
        sp.put(s.line(pts), LEAF[1])
        for k in range(1, length, 3):
            lx, ly = pts[k]
            side = 1 if (k // 3) % 2 else -1
            leaf(sp, lx + side * 1.6, ly, 1.8, 1.2, side * 0.6, ramp=["1e3a35", "2e7349", "4ba65a", "79cf6c", "c8f0a0"],
                 vein=False)
    for dx, dy in ((-3, -2), (3, -2), (0, -4), (-5, 0), (5, 0)):
        leaf(sp, x + dx, base - 4 + dy, 2.2, 1.6, dx * 0.15, ramp=["1e3a35", "2e7349", "4ba65a", "79cf6c", "c8f0a0"],
             vein=False)
    pot(sp, x - 4, base - 4, x + 4, base + 1, ["3a1f40", "6a4a8a", "9a7ac0", "c0a8e0", "e8dcf8"])


def mug(sp, x, base):
    s = sp.s
    body = s.rect(x, base - 5, x + 4, base)
    thing(sp, body, "cream", mode="vcyl")
    h = s.rect(x + 4, base - 4, x + 6, base - 1) & ~s.rect(x + 4, base - 3, x + 5, base - 2)
    sp.put(h, "c9a27e")
    R(sp, x + 1, base - 5, x + 3, base - 4, "5a2f26")
    for k, dx in enumerate((1, 2)):
        P(sp, [(x + dx, base - 7 - k), (x + dx + 1, base - 9 - k)], "f3f1fa")


def books(sp, x, base):
    colours = [RAMPS["navy"], RAMPS["red"], TEAL, RAMPS["gold"]]
    for k, ramp in enumerate(colours):
        b = sp.s.rect(x, base - 2 - k * 2, x + 12 - (k % 2) * 2, base - k * 2)
        thing(sp, b, ramp, mode="flat")
        R(sp, x + 1, base - 2 - k * 2, x + 11 - (k % 2) * 2, base - 1 - k * 2, "fbf6ea")


def bench_top(sp):
    """The free stretch of bench between the picture and the radio."""
    top = A(414)
    fern(sp, 152, top - 1)
    mug(sp, 160, top)
    books(sp, 166, top)
    succulents(sp, 182, top - 1)
    pothos(sp, 194, top - 1, 12)


def fixtures():
    sp = Sprite(W, H)
    frame(sp)
    shelves(sp)
    beam(sp)
    calendar(sp)
    corkboard(sp, A(110), A(78), A(248), A(170), 97)
    corkboard(sp, A(848), A(78), A(948), A(170), 98)
    mirror(sp)
    hooks(sp)
    bench(sp)
    toolbox(sp)
    clipboard(sp)
    picture(sp)
    radio(sp)
    paint_cans(sp)
    bench_top(sp)
    return sp


def ivy(sp, x, drop, seed, spread=1):
    """Ivy along the beam, trailing down in tendrils."""
    s = sp.s
    rng = np.random.RandomState(seed)
    ramp_a, ramp_b = LEAF, LEAF_DARK
    for k in range(spread):
        vx = x + k * 5 + rng.randint(-1, 2)
        length = drop - rng.randint(0, max(1, drop // 2))
        pts = [(vx + np.sin(j * 0.5 + seed) * 1.2, 20 + j) for j in range(length)]
        sp.put(s.line(pts), LEAF_DARK[1])
        for j in range(0, length, 3):
            lx, ly = pts[j]
            side = 1 if (j // 3 + k) % 2 else -1
            leaf(sp, lx + side * 1.7, ly, 1.9, 1.3, side * 0.7, ramp=ramp_a if (j + k) % 2 else ramp_b, vein=False)
    # Bunched leaves along the beam.
    for j in range(-6, spread * 5 + 7, 3):
        leaf(sp, x + j, 20 + rng.randint(-1, 2), 2.2, 1.5, rng.rand() - 0.5, ramp=ramp_a if j % 2 else ramp_b,
             vein=False)


def front():
    sp = Sprite(W, H)
    ivy(sp, 4, 34, 1, spread=1)
    ivy(sp, 86, 12, 2, spread=2)
    ivy(sp, 140, 6, 3, spread=3)
    ivy(sp, 228, 14, 4, spread=2)
    ivy(sp, 300, 30, 5, spread=3)
    return sp


def corner():
    """For an empty bay: a big potted plant, a palm, crates and a watering can."""
    w, h = 40, 31
    sp = Sprite(w, h)
    s = sp.s
    base = h - 3
    R(sp, 2, base, w - 2, base + 2, "120a18", 0.3)
    crate = s.rect(22, base - 10, 37, base + 1)
    thing(sp, crate, ["3a1f22", "8a5a34", "b07a44", "c99258", "e0b278"], mode="flat")
    for y in (base - 7, base - 3):
        R(sp, 23, y, 36, y + 1, "8a5a34")
    crate2 = s.rect(25, base - 17, 35, base - 10)
    thing(sp, crate2, ["3a1f22", "8a5a34", "b07a44", "c99258", "e0b278"], mode="flat")
    R(sp, 26, base - 14, 34, base - 13, "8a5a34")
    succulents(sp, 26, base - 17)
    # A watering can.
    can = s.rect(14, base - 6, 21, base + 1, r=1)
    thing(sp, can, TEAL, mode="vcyl")
    sp.put(s.line([(14, base - 4), (10, base - 8)]), TEAL[1])
    sp.put(s.line([(16, base - 6), (18, base - 9), (20, base - 6)]), TEAL[0])
    monstera(sp, 9, base, size=1.15)
    return sp


# --- Main ----------------------------------------------------------------------------

def window():
    """A window's frame and glass; the sky behind it is the room's, by the hour."""
    w, h = 70, 21
    sp = Sprite(w, h)
    s = sp.s
    wood = ["2e1a1e", "5a2f26", "7d4630", "a3623f", "c4845a"]
    outer = s.rect(0, 0, w, h - 2)
    opening = s.rect(2, 2, w - 2, h - 4)
    sp.put(outer & ~opening, wood[2])
    R(sp, 0, 0, w, 1, wood[4])
    R(sp, 1, 1, w - 1, 2, wood[1])
    R(sp, 0, 0, 1, h - 2, wood[3])
    # Glare across the glass.
    for x0 in (8, 13, 40, 44):
        band = s.halfplane(x0, h, x0 + 10, 0) & ~s.halfplane(x0 + (3 if x0 in (8, 40) else 1.5), h, x0 + 10 + (3 if x0 in (8, 40) else 1.5), 0)
        sp.put(band & opening, "ffffff", alpha=0.16)
    # Mullions.
    cx = w // 2
    R(sp, cx - 1, 2, cx + 1, h - 4, wood[2])
    R(sp, cx - 1, 2, cx, h - 4, wood[3])
    R(sp, 2, (h - 2) // 2, w - 2, (h - 2) // 2 + 1, wood[2])
    R(sp, 2, (h - 2) // 2 + 1, w - 2, (h - 2) // 2 + 2, wood[1])
    # The sill, with a little pot of herbs on it.
    R(sp, 0, h - 4, w, h - 2, wood[3])
    R(sp, 0, h - 4, w, h - 3, wood[4])
    R(sp, 0, h - 2, w, h - 1, wood[0])
    R(sp, 1, h - 1, w - 1, h, "120a18", alpha=0.35)
    sp.put(edge(outer), OUTLINE)
    sp.put(edge(opening) & ~edge(outer), wood[0])
    return sp


def lamp(on):
    """A green enamel shop lamp."""
    w, h = 14, 8
    sp = Sprite(w, h)
    s = sp.s
    green = ["16302c", "1f4a3a", "2f6a52", "4a9070", "8ac8a0"]
    shade = s.poly([(4, 0), (10, 0), (13.5, 5), (0.5, 5)])
    thing(sp, shade, green, mode="vcyl")
    R(sp, 0, 5, w, 6, green[0])
    R(sp, 4, 0, 10, 1, green[1])
    bulb = s.ellipse(7, 6.2, 2.2, 1.6)
    sp.put(bulb, "fff2c0" if on else "cfc6ae")
    P(sp, [(6, 6)], "ffffff" if on else "eae4d0")
    sp.put(edge(bulb) & s.below(6.5), "c8a860" if on else "8a8470")
    return sp


def tool_chest(sp, x, base):
    s = sp.s
    body = s.rect(x, base - 30, x + 24, base - 2)
    thing(sp, body, "red", mode="flat")
    red = RAMPS["red"]
    R(sp, x + 1, base - 29, x + 23, base - 28, red[4])
    for k in range(5):
        y = base - 25 + k * 5
        R(sp, x + 1, y, x + 23, y + 1, red[0])
        R(sp, x + 1, y + 1, x + 23, y + 2, red[3])
        R(sp, x + 8, y + 2, x + 16, y + 3, "c1c4d8")
    top = s.rect(x - 1, base - 33, x + 25, base - 30)
    thing(sp, top, "steel", mode="hcyl")
    for wx in (x + 2, x + 20):
        wheel = s.circle(wx + 1, base - 1, 1.8)
        thing(sp, wheel, "rubber")
    # A spanner and a rag left on top.
    sp.put(s.line([(x + 3, base - 34), (x + 11, base - 35)]), "c1c4d8")
    P(sp, [(x + 2, base - 34), (x + 12, base - 35)], "eef0fa")
    rag = s.poly([(x + 14, base - 33), (x + 17, base - 36), (x + 23, base - 35), (x + 22, base - 33)])
    sp.put(rag, "e0a040")
    sp.put(s.rect(x + 18, base - 33, x + 22, base - 31), "e0a040")


def drum(sp, x, base, ramp, label):
    s = sp.s
    body = s.rect(x, base - 20, x + 14, base, r=1)
    thing(sp, body, ramp, mode="vcyl")
    for y in (base - 15, base - 6):
        R(sp, x, y, x + 14, y + 1, ramp[0])
        R(sp, x + 1, y + 1, x + 13, y + 2, ramp[3])
    R(sp, x + 3, base - 13, x + 11, base - 8, "ecd8b0")
    for k, c in enumerate(label):
        P(sp, [(x + 4 + k * 2, base - 11), (x + 4 + k * 2, base - 10)], c)
    top = s.ellipse(x + 7, base - 20, 7, 1.6)
    sp.put(top, ramp[3])
    sp.put(edge(top), ramp[0])
    P(sp, [(x + 10, base - 20)], ramp[0])


def tyre_stack(sp, x, base, n=4):
    s = sp.s
    for k in range(n):
        y = base - k * 5
        t = s.rect(x, y - 5, x + 20, y, r=2)
        thing(sp, t, "rubber", mode="hcyl")
        R(sp, x + 6, y - 5, x + 14, y - 4, "6a6688")
        for tx in range(x + 2, x + 19, 3):
            P(sp, [(tx, y - 2)], "0f0d1a")


def armchair(sp, x, base):
    s = sp.s
    fabric = ["3a1830", "6a2c48", "9a4060", "c0607a", "e090a0"]
    back = s.rect(x + 3, base - 30, x + 31, base - 12, r=5)
    thing(sp, back, fabric)
    seat = s.rect(x + 4, base - 14, x + 30, base - 6, r=2)
    thing(sp, seat, fabric, mode="hcyl")
    for ax in (x, x + 26):
        arm = s.rect(ax, base - 20, ax + 8, base - 4, r=3)
        thing(sp, arm, fabric)
    for lx in (x + 2, x + 30):
        R(sp, lx, base - 4, lx + 2, base, "3a1f22")
    # Buttons, a cushion and a knitted throw.
    for bx, by in ((x + 11, base - 24), (x + 17, base - 25), (x + 23, base - 24)):
        P(sp, [(bx, by)], fabric[0])
        P(sp, [(bx - 1, by - 1)], fabric[4])
    cushion = s.rect(x + 7, base - 19, x + 16, base - 12, r=2)
    thing(sp, cushion, RAMPS["gold"])
    throw = s.poly([(x + 20, base - 22), (x + 28, base - 21), (x + 27, base - 6), (x + 20, base - 8)])
    thing(sp, throw, TEAL, mode="vcyl")
    for ty in range(base - 20, base - 7, 3):
        R(sp, x + 21, ty, x + 27, ty + 1, TEAL[1])
    for fx in range(x + 21, x + 27, 2):
        P(sp, [(fx, base - 6)], TEAL[3])


def floor_lamp(sp, x, base):
    s = sp.s
    sp.put(s.rect(x, base - 36, x + 1, base - 1), "2a2940")
    sp.put(s.rect(x - 3, base - 2, x + 4, base), "2a2940")
    shade = s.poly([(x - 3, base - 44), (x + 4, base - 44), (x + 7, base - 36), (x - 6, base - 36)])
    thing(sp, shade, ["5a3a14", "c08a3a", "eec070", "ffe0a0", "fff4d0"], mode="vcyl")
    sp.put(s.ellipse(x + 0.5, base - 35, 3, 1), "fff4d0")


def side_table(sp, x, base):
    s = sp.s
    top = s.rect(x, base - 14, x + 14, base - 11)
    thing(sp, top, "wood", mode="hcyl")
    for lx in (x + 1, x + 12):
        R(sp, lx, base - 11, lx + 1, base, "6e3a2c")
    R(sp, x + 1, base - 5, x + 13, base - 4, "6e3a2c")
    # A record player... well, a radio's at the bench: a stack of comics and a cup.
    for k, ramp in enumerate((RAMPS["blue"], RAMPS["red"], RAMPS["gold"])):
        b = s.rect(x + 2 - k % 2, base - 15 - k, x + 9 - k % 2, base - 14 - k)
        sp.put(b, ramp[2])
    mug(sp, x + 9, base - 14)


def snake_plant(sp, x, base):
    s = sp.s
    for k, (dx, hgt, lean) in enumerate(((-3, 16, -2), (-1, 22, -1), (1, 19, 1), (3, 14, 2), (0, 12, 0))):
        pts = [(x + dx, base - 5), (x + dx + lean, base - 5 - hgt)]
        blade = s.poly([(x + dx - 1, base - 5), (x + dx + 1.5, base - 5), (x + dx + lean + 0.6, base - 5 - hgt),
                        (x + dx + lean - 0.4, base - 5 - hgt + 1)])
        thing(sp, blade, LEAF if k % 2 else LEAF_DARK, mode="vcyl")
        sp.put(blade & (s.xs.astype(int) == int(x + dx)) & ((s.ys.astype(int) % 3) == 0), "c8e090")
    pot(sp, x - 5, base - 6, x + 6, base, ["2a2940", "e8e2d0", "f4efe0", "ffffff", "ffffff"])


def props():
    """What stands round the parking spot."""
    sp = Sprite(W, FH)
    s = sp.s
    # Left: a working corner.
    tool_chest(sp, 8, 52)
    drum(sp, 38, 50, RAMPS["blue"], ["d8343b", "d8343b", "2a1d36"])
    tyre_stack(sp, 58, 52)
    monstera(sp, 22, 88, size=1.3)
    crate = s.rect(46, 74, 64, 90)
    thing(sp, crate, ["3a1f22", "8a5a34", "b07a44", "c99258", "e0b278"], mode="flat")
    for y in (79, 84):
        R(sp, 47, y, 63, y + 1, "8a5a34")
    succulents(sp, 50, 73)
    can = s.rect(72, 82, 80, 90, r=1)
    thing(sp, can, TEAL, mode="vcyl")
    sp.put(s.line([(72, 84), (67, 79)]), TEAL[1])
    sp.put(s.line([(74, 82), (76, 79), (78, 82)]), TEAL[0])
    R(sp, 66, 90, 82, 91, "120a18", alpha=0.3)
    # Right: a reading nook on a round rug.
    rug_m = s.ellipse(272, 70, 34, 9)
    sp.put(rug_m, "6a8a5a")
    sp.put(s.ellipse(272, 70, 30, 7.5) & ~s.ellipse(272, 70, 27, 6.5), "e0c890")
    sp.put(s.ellipse(272, 70, 20, 4.5) & ~s.ellipse(272, 70, 17, 3.5), "c0603a")
    sp.put(s.ellipse(272, 70, 10, 2.2), "e0c890")
    sp.put(edge(rug_m), "3a4a30")
    floor_lamp(sp, 244, 66)
    armchair(sp, 255, 68)
    side_table(sp, 292, 70)
    snake_plant(sp, 310, 90)
    fern(sp, 233, 90)
    pothos(sp, 300, 52, 5)
    # Shadows under it all.
    return sp


def save(sp, name):
    sp.save_flat(os.path.join(OUT, name + ".png"))


def main():
    os.makedirs(OUT, exist_ok=True)
    makers = {"planks": wall_planks, "brick": wall_brick, "pegboard": wall_pegboard, "teal": wall_teal,
              "logs": wall_logs, "stripes": wall_stripes}
    for look in WALLS:
        save(makers[look["id"]](look), "wall_" + look["id"])
    floors = {"concrete": floor_concrete, "checker": floor_checker, "boards": floor_boards,
              "redtile": floor_redtile, "epoxy": lambda look: floor_concrete(look, epoxy=True)}
    for look in FLOORS:
        save(floors[look["id"]](look), "floor_" + look["id"])
    save(rug(), "rug")
    save(fixtures(), "fixtures")
    save(front(), "front")
    save(window(), "window")
    save(lamp(True), "lamp_on")
    save(lamp(False), "lamp_off")
    save(props(), "props")


if __name__ == "__main__":
    main()
