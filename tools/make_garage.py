#!/usr/bin/env python3
"""Paints the garage as pixel art, into art/garage/.

The garage room (scripts/garage_room.gd) is 960 x 744 units; its art is
painted at a third of that, 320 x 248, and drawn three times the size, so
every art pixel is a crisp 3 x 3 block. What the room draws live (the map,
the souvenirs, the calendar's date, the photos, the vehicles) goes on top.

  wall_<id>.png    320 x 152  each wall look (scripts/decor.gd), down to the floor
  floor_<id>.png   320 x 96   each floor look, with the painted parking spot
  rug_<id>.png     each rug in front of the bench, where your buddy stands
  fixtures_<id>.png 320 x 248 shelves, the bench and what's on it, the map's
                              frame, the calendar, boards, mirror and hooks, plants,
                              with the bench, shelves and board in each material
  front.png        320 x 248  ivy hanging from the beam, over everything on the wall
  petbed_<id>_back.png, petbed_<id>_front.png
                   36 x 16    your companion's bed (behind and in front of it, as it
                              curls up there) with its food bowl, right of the rug
  left_<id>.png    320 x 96   each look for the floor left of the parking spot
  right_<id>.png   320 x 96   and right of it (a junk pile, a workshop, a camp...)
  wear.png         320 x 248  cobwebs, rust and dust, which fade as you travel
  window.png, window_broken.png, lamp_on.png, lamp_off.png, bulb_<on|off|dead>.png
                              a window's frame (whole, or cracked), a shop lamp,
                              a bare bulb on a flex

A new garage starts shabby (rusty tin, cracked concrete, a frayed mat, junk)
and the nicer looks unlock as you finish trips and weekly challenges.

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
    {"id": "rusty", "base": "7a7a70", "line": "4a4a44"},
    {"id": "planks", "base": "74503a", "line": "4f3527"},
    {"id": "brick", "base": "86473a", "line": "5e3027"},
    {"id": "pegboard", "base": "a8845a", "line": "7d5f3d"},
    {"id": "teal", "base": "3d7a76", "line": "2c5c59"},
    {"id": "logs", "base": "7a5030", "line": "4f321d"},
    {"id": "stripes", "base": "5f4466", "line": "4a3450"},
    {"id": "tin", "base": "c84a3a", "line": "8a2e24"},
    {"id": "floral", "base": "f0d8b8", "line": "c8a888"},
    {"id": "stone", "base": "9a8a78", "line": "5a4a3e"},
]
FLOORS = [
    {"id": "cracked", "base": "5e5650", "front": "766c64"},
    {"id": "concrete", "base": "6e6763", "front": "8a817a"},
    {"id": "checker", "base": "2e2c36", "front": "e8e4da"},
    {"id": "boards", "base": "6e4a2e", "front": "8a5e3a"},
    {"id": "redtile", "base": "8a3a32", "front": "a9493e"},
    {"id": "epoxy", "base": "29466e", "front": "3a5f94"},
    {"id": "herringbone", "base": "7a4a28", "front": "a8703c"},
    {"id": "diamond", "base": "707688", "front": "9aa0b4"},
    {"id": "terrazzo", "base": "d8cfc0", "front": "ece4d6"},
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

SPOT = (96, 12, 224, 92)  # the parking spot, from the floor's top (the room's SPOT)


def spot_paint(sp, back, worn=0.36):
    """One big parking spot: chipped yellow lines, a tyre stop, hazard stripes."""
    x0, y0, x1, y1 = SPOT
    s = sp.s
    chips = noise(W, FH, 2, 81) + noise(W, FH, 6, 82) * 0.5
    ok = chips < worn
    lines = s.rect(x0, y0, x0 + 3, y1) | s.rect(x1 - 3, y0, x1, y1)
    sp.put(lines & ok, STRIPE[2])
    sp.put(lines & ok & (chips > worn - 0.21), STRIPE[1])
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


def rug_classic():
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
    wood = MAT["wood"]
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
    wood = MAT["wood"]
    x0, x1 = A(256), A(704)
    top = A(414)
    # Shadow on the wall behind, and on the floor under it.
    R(sp, x0 + 1, top + 4, x1 - 1, FLOOR, "120a18", alpha=0.18)
    R(sp, x0 - 1, FLOOR, x1 + 3, FLOOR + 2, "120a18", alpha=0.42)
    R(sp, x0 + 1, FLOOR + 2, x1 + 5, FLOOR + 4, "120a18", alpha=0.2)
    # Legs, a shelf low down, and what's stored there.
    for lx in (x0 + 2, x1 - 6):
        leg = sp.s.rect(lx, top + 3, lx + 4, FLOOR + 1)
        thing(sp, leg, MAT["wood"], mode="vcyl")
    shelf = sp.s.rect(x0 + 6, 148, x1 - 6, 150)
    thing(sp, shelf, MAT["wood"], mode="hcyl")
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
    wood = MAT["frame"]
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


def layer(sp, draw, offsets, alpha, below=None, contact=None):
    """Draws `draw` on a layer of its own, throws its shadow onto `sp` at each
    offset (only above `below`, if given), and lays it on top. `contact` is the
    y of a surface it stands on, darkened just under it and to its right."""
    top = Sprite(sp.w, sp.h)
    draw(top)
    solid = top.filled
    shade = sp.s.empty()
    for dx, dy in offsets:
        shade |= np.roll(np.roll(solid, dy, 0), dx, 1)
    if below is not None:
        shade &= sp.s.above(below)
    sp.put(shade & ~solid, "120a18", alpha=alpha)
    if contact is not None:
        cols = solid[contact - 1]
        foot = sp.s.empty()
        for dx in range(0, 4):
            foot[contact:contact + 2] |= np.roll(cols, dx)[None, :]
        sp.put(foot, "120a18", alpha=0.35)
    for dst, src in ((sp.lines, top.lines), (sp.paint, top.paint)):
        sel = src[..., 3] > 0
        opaque = src[..., 3] == 255
        sp.lines[opaque] = 0
        sp.paint[opaque] = 0
        dst[sel] = src[sel]


# What the bench, the shelves and the map's board are made of: one look per
# Decor BENCHES entry, from rotten old planks to steel.
BENCHES = {
    "rusty": {"wood": ["2a2624", "4e4844", "6e6660", "8c847a", "a69e92"],
              "frame": ["2a2624", "4a4440", "5e5650", "746c64", "8c847a"], "rust": True},
    "workshop": {"wood": RAMPS["wood"], "frame": ["3a1f22", "6e3a2c", "8a5a34", "a87046", "c99258"]},
    "varnished": {"wood": ["240a0c", "54181a", "84301e", "b0502a", "dc8048"],
                  "frame": ["1e0808", "441214", "6a2418", "8e3a22", "b45a32"]},
    "steel": {"wood": ["1e2433", "3a4660", "5a6a88", "8494b4", "b4c2dc"],
              "frame": ["1a1f2c", "2e3850", "46557a", "62749c", "8a9cc0"]},
    "cream": {"wood": ["6a5a48", "b0a084", "d8c8a8", "ece0c4", "fff6e0"],
              "frame": ["4a3c30", "8a7a62", "b0a084", "ccbfa2", "e4d8bc"]},
}
MAT = dict(BENCHES["workshop"])


def fixtures():
    sp = Sprite(W, H)
    shelves(sp)
    # What hangs on the wall stands off it a little, so it shades the wall
    # below and to the right.
    def hung(top):
        frame(top)
        calendar(top)
        corkboard(top, A(110), A(78), A(248), A(170), 97)
        corkboard(top, A(848), A(78), A(948), A(170), 98)
        mirror(top)
        hooks(top)
    layer(sp, hung, [(2, 2), (1, 2), (2, 1)], 0.3)
    beam(sp)
    bench(sp)
    # What stands on the bench throws a shadow on the wall behind it.
    def on_bench(top):
        toolbox(top)
        clipboard(top)
        picture(top)
        radio(top)
        paint_cans(top)
        bench_top(top)
    layer(sp, on_bench, [(2, -1), (3, -1), (2, 0), (3, 0)], 0.3, below=A(414), contact=A(414))
    return sp


def fixtures_in(look):
    """The fixtures with the bench, shelves and board made of `look`."""
    global MAT
    MAT = dict(BENCHES[look])
    sp = fixtures()
    s = sp.s
    solid = sp.filled
    wood = np.zeros_like(solid)
    for c in MAT["wood"] + MAT["frame"]:
        r, g, b, _ = rgba(c)
        wood |= (sp.lines[..., 0] == r) & (sp.lines[..., 1] == g) & (sp.lines[..., 2] == b)
    if MAT.get("rust"):
        # Rotten, rust-stained old planks and brackets.
        n = noise(W, H, 3, 401) + noise(W, H, 1.2, 402) * 0.5
        sp.put(wood & (n > 0.55), RUST[1])
        sp.put(wood & (n > 0.8), RUST[2])
        sp.put(wood & (noise(W, H, 1, 403) < -0.75), "1a1416")
    MAT = dict(BENCHES["workshop"])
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


def bare_bulb(state):
    """A bare bulb on a flex, for a garage that's not been done up: "on",
    "off", or "dead" (blown, the glass sooty)."""
    w, h = 9, 22
    sp = Sprite(w, h)
    s = sp.s
    R(sp, 4, 0, 5, 11, "2a2430")
    P(sp, [(4, 3), (4, 7)], "4a4250")
    socket = s.rect(2.5, 10, 6.5, 14)
    thing(sp, socket, ["2a2430", "4a4250", "6a6270", "8a8290", "aaa2b0"], mode="vcyl")
    R(sp, 3, 12, 6, 13, "2a2430")
    glass = s.ellipse(4.5, 17.5, 3.6, 4.2) & s.below(13.5)
    if state == "on":
        thing(sp, glass, ["c8a050", "f4d070", "fff2b0", "fffad8", "ffffff"], mode="dome", outline=False)
        sp.put(edge(glass), "e0b860")
        sp.put(s.line([(3, 15), (4, 18), (5, 15)]), "ff9a3a")
        P(sp, [(3, 15)], "ffffff")
    else:
        glass_ramp = ["4a4458", "7a7488", "a8a2b4", "cac4d4", "eae6f0"]
        thing(sp, glass, glass_ramp, mode="dome")
        sp.put(s.line([(3, 15), (4, 18), (5, 15)]), "5a5060")
        P(sp, [(3, 15)], "ffffff")
        if state == "dead":
            sp.put(glass & s.above(17), "3a3440", alpha=0.6)
            sp.put(s.line([(5, 16), (6, 18)]), "eae6f0")
    return sp


def tool_chest(sp, x, base):
    s = sp.s
    # Its right side, in shade, going back.
    side = s.poly([(x + 24, base - 30), (x + 28, base - 34), (x + 28, base - 6), (x + 24, base - 2)])
    sp.put(side, RAMPS["red"][1])
    sp.put(side & s.below(base - 14), RAMPS["red"][0])
    sp.put(edge(side), OUTLINE)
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


def flat_tyre(sp, cx, base, rx=10, worn=False):
    """A tyre lying flat, seen from a little above: its tread round the side,
    and the top with the hole in the middle."""
    s = sp.s
    rub = RAMPS["rubber"]
    ry = max(2.0, rx * 0.3)
    side = s.rect(cx - rx, base - 4 - ry, cx + rx, base - ry) | s.ellipse(cx, base - ry, rx, ry)
    thing(sp, side, rub, mode="hcyl")
    if not worn:
        for tx in range(int(cx - rx) + 2, int(cx + rx) - 1, 3):
            P(sp, [(tx, base - ry - 2), (tx + 1, base - ry - 1)], rub[0])
    top = s.ellipse(cx, base - 4 - ry, rx, ry)
    sp.put(top, rub[3])
    sp.put(top & ~s.ellipse(cx, base - 4 - ry + 0.6, rx - 1.4, ry - 0.6), rub[4])
    hole = s.ellipse(cx, base - 4 - ry + 0.3, rx * 0.45, ry * 0.45)
    sp.put(hole, rub[0])
    sp.put(hole & s.below(base - 4 - ry + 0.5), "0a0810")
    sp.put(edge(top | side), OUTLINE)


def tyre_stack(sp, x, base, n=4):
    for k in range(n):
        flat_tyre(sp, x + 10 + (k % 2) * 0.6, base - k * 5)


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


RUST = ["3a1612", "6e2c1a", "a8481e", "d06a2a", "e8955a"]


def wall_tin(look, rusty=True):
    """Corrugated tin: rusted through when you start, painted once you've earned it."""
    sp = Sprite(W, FLOOR)
    s = sp.s
    paint = ramp_of(look["base"])
    ridge = (s.xs.astype(int) % 5)
    shade = {0: paint[3], 1: paint[4], 2: paint[3], 3: paint[2], 4: paint[1]}
    for k, c in shade.items():
        sp.put((ridge == k), c)
    # Panels, overlapping, with rows of rivets.
    for x in range(0, W, 64):
        R(sp, x, 0, x + 1, FLOOR, paint[0])
        R(sp, x + 1, 0, x + 3, FLOOR, "120a18", alpha=0.3)
    for y in (8, 52, 96, 138):
        for x in range(3, W, 8):
            P(sp, [(x, y)], paint[0])
            P(sp, [(x, y - 1)], paint[4])
    # Rust creeps up from the damp floor and spreads out from the seams.
    amount = 0.62 if rusty else 0.2
    n = noise(W, FLOOR, 10, 201) + noise(W, FLOOR, 3, 202) * 0.5
    seam = np.zeros_like(n)
    for x in range(0, W + 64, 64):
        seam = np.maximum(seam, np.clip(1 - np.abs(s.xs - x) / 10, 0, 1))
    damp = (s.ys / FLOOR) ** 2
    rust = n + damp * 0.9 + seam * 0.5 > 1.05 - amount
    rr = np.where(ridge == 1, 3, np.where(ridge == 4, 1, 2))
    for k in (1, 2, 3):
        sp.put(rust & (rr == k), RUST[k])
    sp.put(rust & (noise(W, FLOOR, 2, 203) > 0.3), RUST[1])
    sp.put(rust & (noise(W, FLOOR, 2, 204) < -0.35), RUST[4])
    # Rust running down from every rivet row.
    drips = streaks(W, FLOOR, 1.2, 26, 205)
    for y in (8, 52, 96):
        sp.put((drips > (0.22 if rusty else 0.4)) & (s.ys > y) & (s.ys < y + 10 + 30 * (drips + 0.5)), RUST[2],
               alpha=0.55)
    if rusty:
        # Holes rusted right through, and a patch nailed over one.
        for hx, hy, r in ((40, 70, 3), (150, 120, 2.5), (276, 40, 3.5), (205, 88, 2)):
            hole = s.ellipse(hx, hy, r * 1.3, r) & (noise(W, FLOOR, 1.5, hx) > -0.3)
            sp.put(hole, "120a18")
            sp.put(edge(s.ellipse(hx, hy, r * 1.3 + 1, r + 1)) & ~hole, RUST[0])
        patch = s.rect(96, 30, 118, 50)
        sp.put(patch, "8a8a7a")
        sp.put(patch & (noise(W, FLOOR, 3, 206) > 0.2), RUST[2])
        sp.put(edge(patch), "3a3a34")
        for px, py in ((97, 31), (116, 31), (97, 48), (116, 48)):
            P(sp, [(px, py)], "d8d8c8")
    grime(sp, paint, 207, 0.7 if rusty else 0.4, 0.4)
    conduit(sp)
    skirting(sp)
    return sp


def wall_floral(look):
    sp = Sprite(W, FLOOR)
    r = ramp_of(look["base"])
    R(sp, 0, 0, W, 100, r[2])
    rng = np.random.RandomState(211)
    for row, y in enumerate(range(6, 96, 12)):
        for x in range((row % 2) * 8, W, 16):
            # A rose: a pink bloom with two leaves.
            P(sp, [(x - 2, y + 1), (x + 2, y + 1)], LEAF[2])
            P(sp, [(x - 1, y + 1), (x + 1, y + 1)], LEAF[3])
            bloom = sp.s.ellipse(x + 0.5, y + 0.5, 1.6, 1.4)
            sp.put(bloom, "e8738c")
            P(sp, [(x, y)], "ffd0e0")
            P(sp, [(x + 1, y + 1)], "b0476f")
        for x in range(((row + 1) % 2) * 8 + 4, W, 16):
            P(sp, [(x, y + 6)], mix(r[2], "fff0d0", 0.4))
    # Beadboard below a dado rail.
    cream = ["8a7c66", "c8bba0", "e0d4b8", "f0e6d0", "fffaf0"]
    R(sp, 0, 100, W, FLOOR, cream[2])
    for x in range(0, W, 4):
        R(sp, x, 100, x + 1, FLOOR, cream[1])
        R(sp, x + 1, 100, x + 2, FLOOR, cream[4])
    wood = RAMPS["wood"]
    R(sp, 0, 97, W, 101, wood[2])
    R(sp, 0, 97, W, 98, wood[4])
    R(sp, 0, 100, W, 101, wood[0])
    grime(sp, r, 212, 0.3, 0.2)
    conduit(sp)
    skirting(sp)
    return sp


def wall_stone(look):
    sp = Sprite(W, FLOOR)
    s = sp.s
    rng = np.random.RandomState(221)
    pts = np.stack([rng.rand(170) * W, rng.rand(170) * FLOOR * 1.0], 1)
    pts[:, 1] = pts[:, 1] * 1.0
    xs, ys = s.xs.ravel(), s.ys.ravel()
    d = (xs[:, None] - pts[None, :, 0]) ** 2 + ((ys[:, None] - pts[None, :, 1]) * 1.6) ** 2
    cell = d.argmin(1).reshape(FLOOR, W)
    base = look["base"]
    tones = [mix(base, c, t) for c, t in (("2a1830", 0.25), ("ffd49a", 0.12), ("8a6a4a", 0.3), ("6a7a8a", 0.25), (base, 0))]
    for k in range(len(pts)):
        sp.put(cell == k, tones[rng.randint(len(tones))])
    p = np.pad(cell, 1, mode="edge")
    border = (p[1:-1, 1:-1] != p[:-2, 1:-1]) | (p[1:-1, 1:-1] != p[1:-1, :-2])
    below = (p[1:-1, 1:-1] != p[2:, 1:-1])
    right = (p[1:-1, 1:-1] != p[1:-1, 2:])
    top = np.roll(border, 1, 0) & ~border
    sp.put(top, mix(base, "fff0d0", 0.35))
    sp.put(below | right, mix(base, "1a1020", 0.45))
    sp.put(border, "4a4038")
    sp.put(noise(W, FLOOR, 1.3, 222) > 0.38, mix(base, "1a1020", 0.3), alpha=0.5)
    moss = (noise(W, FLOOR, 5, 223) > 0.3) & border
    sp.put(moss, LEAF[2])
    grime(sp, ramp_of(base), 224, 0.4, 0.3)
    conduit(sp)
    skirting(sp)
    return sp


def floor_cracked(look):
    """Where you start: old concrete, cracked and stained, weeds in the cracks, a puddle."""
    sp = Sprite(W, FH)
    back, front = look["base"], look["front"]
    floor_base(sp, back, front, 231)
    s = sp.s
    n = noise(W, FH, 9, 232)
    sp.put(n > 0.25, "3a3028", alpha=0.25)
    crack = mix(back, "1a1020", 0.6)
    cracks(sp, [(4, 20, 40), (60, 60, 50), (150, 30, 30), (200, 80, 45), (250, 14, 50), (110, 86, 30), (30, 90, 20)], crack)
    rng = np.random.RandomState(233)
    for _ in range(22):
        x, y = rng.randint(0, W), rng.randint(8, FH - 2)
        P(sp, [(x, y), (x - 1, y - 1), (x + 1, y - 1)], LEAF[2])
        P(sp, [(x, y - 2)], LEAF[3])
    # A puddle from the leaky roof.
    puddle = s.ellipse(170, 46, 16, 4) | s.ellipse(182, 49, 9, 3)
    sp.put(puddle, "4a5a6a", alpha=0.75)
    sp.put(s.ellipse(166, 45, 8, 1.6) & puddle, "9ab4c8", alpha=0.6)
    sp.put(edge(puddle), "2a3440", alpha=0.6)
    P(sp, [(174, 46), (175, 46)], "e0f0f8")
    oil_stains(sp, [(90, 40, 10), (250, 70, 8), (40, 60, 6), (200, 20, 5), (300, 88, 6)])
    spot_paint(sp, back, worn=0.12)
    return sp


def floor_herringbone(look):
    sp = Sprite(W, FH)
    back, front = look["base"], look["front"]
    rng = np.random.RandomState(241)
    for cy in range(0, FH, 8):
        for cx in range(0, W, 8):
            c = mix(back, front, cy / FH)
            for k in range(2):
                tone = mix(c, ["2a1830", "ffd49a", c][rng.randint(3)], 0.14)
                if (cx // 8 + cy // 8) % 2:
                    R(sp, cx, cy + k * 4, cx + 8, cy + k * 4 + 4, tone)
                    R(sp, cx, cy + k * 4, cx + 8, cy + k * 4 + 1, mix(tone, "ffe8c0", 0.2))
                    R(sp, cx + 7, cy + k * 4, cx + 8, cy + k * 4 + 4, mix(tone, "1a1020", 0.4))
                else:
                    R(sp, cx + k * 4, cy, cx + k * 4 + 4, cy + 8, tone)
                    R(sp, cx + k * 4, cy, cx + k * 4 + 1, cy + 8, mix(tone, "ffe8c0", 0.2))
                    R(sp, cx + k * 4, cy + 7, cx + k * 4 + 4, cy + 8, mix(tone, "1a1020", 0.4))
    g = streaks(W, FH, 6, 1.5, 242)
    sp.put(g > 0.35, mix(back, "1a1020", 0.3), alpha=0.35)
    R(sp, 0, 0, W, 2, "120a18", alpha=0.4)
    spot_paint(sp, back)
    return sp


def floor_diamond(look):
    sp = Sprite(W, FH)
    back, front = look["base"], look["front"]
    floor_base(sp, back, front, 251)
    s = sp.s
    xi, yi = s.xs.astype(int), s.ys.astype(int)
    a = ((xi // 4 + yi // 4) % 2 == 0)
    bump1 = a & ((xi % 4) == (yi % 4)) & ((xi % 4) < 3)
    bump2 = ~a & ((xi % 4) == 3 - (yi % 4)) & ((yi % 4) < 3)
    sp.put(bump1 | bump2, mix(front, "ffffff", 0.55))
    sp.put(np.roll(bump1 | bump2, 1, 0) & ~(bump1 | bump2), mix(back, "1a1020", 0.55))
    for x in range(0, W, 80):
        R(sp, x, 2, x + 1, FH, mix(back, "1a1020", 0.5))
    oil_stains(sp, [(70, 70, 5)])
    spot_paint(sp, back)
    return sp


def floor_terrazzo(look):
    sp = Sprite(W, FH)
    back, front = look["base"], look["front"]
    floor_base(sp, back, front, 261)
    rng = np.random.RandomState(262)
    chips = ["c0603a", "3f7a6e", "e0a040", "6a5a8a", "f4efe0", "2e2a3a", "d8343b"]
    for _ in range(650):
        x, y = rng.randint(0, W), rng.randint(0, FH)
        c = mix(chips[rng.randint(len(chips))], back, 0.25)
        P(sp, [(x, y)], c)
        if rng.rand() < 0.3:
            P(sp, [(x + 1, y)], c)
    s = sp.s
    for x in range(-40, W, 60):
        sp.put(s.halfplane(x, FH, x + 30, 0) & ~s.halfplane(x + 6, FH, x + 36, 0), "ffffff", alpha=0.08)
    for x in range(0, W, 64):
        R(sp, x, 2, x + 1, FH, "c9a06a")
    spot_paint(sp, back)
    return sp


# Rugs: one strip in front of the bench, in a few styles.

def rug_base(kind):
    x0, y0, x1, y1 = RUG
    w, h = x1 - x0 + 6, y1 - y0 + 2
    sp = Sprite(w, h)
    s = sp.s
    body = s.rect(3, 0, w - 3, h - 2)
    return sp, s, body, w, h


def rug_finish(sp, s, body, w, h, fringe="ecd8b0", worn=0.12):
    sp.put(body & (noise(w, h, 3, 271) > 0.3), "f0c090", alpha=worn)
    if fringe:
        for y in range(1, h - 3, 2):
            P(sp, [(1, y), (2, y), (w - 3, y), (w - 2, y)], fringe)
            P(sp, [(0, y), (w - 1, y)], mix(fringe, "1a1020", 0.2))
    R(sp, 3, h - 2, w - 3, h - 1, "120a18", alpha=0.45)
    R(sp, 4, h - 1, w - 4, h, "120a18", alpha=0.25)
    sp.put(edge(body) & s.below(h - 3), OUTLINE)


def rug_mat():
    """An old, frayed bit of mat: holes, a stain and loose threads."""
    sp, s, body, w, h = rug_base("mat")
    body &= ~(s.xs > w - 40)  # shorter
    body &= ~(s.xs < 30)
    sp.put(body, "7a5a40")
    sp.put(body & (noise(w, h, 2, 272) > 0.15), "6a4a34")
    sp.put(body & (noise(w, h, 2, 273) < -0.3), "8f6e50")
    for x in range(30, w - 40, 3):
        P(sp, [(x, 1), (x + 1, h - 4)], "5a3e2a")
    stain = s.ellipse(60, 5, 7, 2.5)
    sp.put(stain & body, "4a3424")
    for hx in (48, 82, 96):
        sp.erase(s.ellipse(hx, 4 + hx % 3, 1.8, 1.2))
    sp.put(edge(body), "3a2818")
    for x in range(32, w - 40, 5):
        P(sp, [(x, h - 2), (x + 1, h - 1)], "8f6e50")
    R(sp, 30, h - 2, w - 40, h - 1, "120a18", alpha=0.35)
    return sp


def rug_kilim():
    sp, s, body, w, h = rug_base("kilim")
    sp.put(body, "c0603a")
    cy = (h - 2) / 2
    zig = np.abs(((s.xs.astype(int) % 8) - 4)) * 0.6
    sp.put(body & (np.abs(s.ys - cy - 0.5 - zig + 1.2) < 1.0), "3f7a6e")
    sp.put(body & (np.abs(s.ys - cy - 0.5 + zig - 1.2) < 0.8), "ecd8b0")
    sp.put(body & ~s.rect(5, 2, w - 5, h - 4), "6e2030")
    rug_finish(sp, s, body, w, h)
    return sp


def rug_road():
    """A rug like a road: asphalt, white edge lines and a yellow dashed middle."""
    sp, s, body, w, h = rug_base("road")
    sp.put(body, "4a4650")
    sp.put(body & (noise(w, h, 1.2, 274) > 0.3), "3a3640")
    sp.put(body & (noise(w, h, 1.2, 275) < -0.35), "5e5a66")
    R(sp, 5, 1, w - 5, 2, "eef0fa")
    R(sp, 5, h - 4, w - 5, h - 3, "eef0fa")
    cy = (h - 2) // 2
    for x in range(8, w - 10, 10):
        R(sp, x, cy, x + 6, cy + 1, "f7cf4a")
    rug_finish(sp, s, body, w, h, fringe=None, worn=0.05)
    return sp


def rug_rainbow():
    sp, s, body, w, h = rug_base("rainbow")
    bands = ["d8343b", "ec8233", "f7cf4a", "4ba65a", "4466cc", "7d48a8"]
    for k, c in enumerate(bands):
        y0 = 1 + k * (h - 4) / len(bands)
        sp.put(body & (s.ys >= y0) & (s.ys < y0 + (h - 4) / len(bands) + 0.5), c)
    sp.put(body & ~s.rect(4, 1, w - 4, h - 3), "fff6e3")
    rug_finish(sp, s, body, w, h, fringe="fff6e3")
    return sp


def rug_checker():
    sp, s, body, w, h = rug_base("checker")
    xi, yi = s.xs.astype(int), s.ys.astype(int)
    sp.put(body & ((xi // 3 + yi // 3) % 2 == 0), "f4efe0")
    sp.put(body & ((xi // 3 + yi // 3) % 2 == 1), "2e2a3a")
    sp.put(body & ~s.rect(5, 2, w - 5, h - 4), "d8343b")
    rug_finish(sp, s, body, w, h, fringe="2e2a3a", worn=0.06)
    return sp


# Corners: what stands either side of the parking spot.

def cardboard(sp, x0, y0, x1, y1, seed=0, open_top=False):
    s = sp.s
    card = ["4a2e1c", "9a6a3a", "c08a50", "d8a868", "ecc890"]
    fx0, fy0, fx1, fy1 = box3d(sp, x0, y0, x1, y1, card, depth=3)
    mid = (x0 + x1) // 2
    # Tape over the top and down the front.
    sp.put(s.poly([(mid - 2, y0 + 3), (mid + 1, y0), (mid + 4, y0), (mid + 1, y0 + 3)]), "e8dcb8")
    R(sp, mid - 2, fy0, mid + 1, fy0 + 3, "d8c8a0")
    if open_top:
        sp.put(s.poly([(x0, y0 + 3), (x0 - 3, y0 - 2), (x0 + 6, y0 - 2), (x0 + 6, y0 + 3)]), card[3])
        sp.put(edge(s.poly([(x0, y0 + 3), (x0 - 3, y0 - 2), (x0 + 6, y0 - 2), (x0 + 6, y0 + 3)])), OUTLINE)
        sp.put(s.poly([(x1 - 3, y0), (x1 + 2, y0 - 4), (x1 - 4, y0 - 4), (x1 - 8, y0)]), card[1])
        sp.put(s.poly([(x0 + 3, y0 + 1), (x1 - 4, y0 + 1), (x1 - 6, y0 + 3), (x0 + 1, y0 + 3)]), card[0])
    # A dent and a smudged arrow.
    P(sp, [(fx0 + 2 + seed % 5, fy1 - 3), (fx0 + 3 + seed % 5, fy1 - 4)], card[1])
    ax = fx1 - 5
    P(sp, [(ax, fy0 + 3), (ax - 1, fy0 + 4), (ax + 1, fy0 + 4), (ax, fy0 + 5), (ax, fy0 + 6)], card[0])


def dead_plant(sp, x, base):
    s = sp.s
    for dx, dy in ((-4, -6), (3, -8), (-1, -10), (5, -4)):
        sp.put(s.line([(x, base - 4), (x + dx, base - 4 + dy)]), "6a4a2a")
        P(sp, [(x + dx, base - 4 + dy), (x + dx + 1, base - 3 + dy)], "8a6a3a")
    sp.put(s.line([(x - 2, base - 8), (x - 6, base - 5)]), "6a4a2a")
    pot(sp, x - 4, base - 4, x + 4, base + 1)
    P(sp, [(x - 2, base - 2), (x + 1, base - 1)], TERRACOTTA[0])  # chipped


def old_barrel(sp, x, base):
    drum(sp, x, base, RUST, ["3a1612", "3a1612", "3a1612"])
    sp.put(sp.s.rect(x + 2, base - 18, x + 12, base - 2) & (noise(W, FH, 2, x) > 0.2), RUST[1])


# --- Depth: boxes with a top and a side, and shadows on the floor -----------------

def box3d(sp, x0, y0, x1, y1, ramp, depth=3, outline=OUTLINE):
    """A box seen a little from above and the left: its front, a lit top and a
    shaded right side, `depth` pixels deep. Returns the front's rect."""
    s = sp.s
    d = depth
    front = s.rect(x0, y0 + d, x1 - d, y1)
    top = s.poly([(x0, y0 + d), (x0 + d, y0), (x1, y0), (x1 - d, y0 + d)])
    side = s.poly([(x1 - d, y0 + d), (x1, y0), (x1, y1 - d), (x1 - d, y1)])
    sp.put(front, ramp[2])
    sp.put(front & s.below(y1 - 2.5), ramp[1])
    sp.put(top, ramp[4])
    sp.put(side, ramp[1])
    sp.put(side & s.below(y1 - d - 2), ramp[0])
    whole = front | top | side
    sp.put(edge(whole), outline)
    # The near edges catch the light.
    sp.put(s.line([(x0 + 1, y0 + d), (x1 - d - 1, y0 + d)]), mix(ramp[3], ramp[4], 0.5))
    return (x0, y0 + d, x1 - d, y1)


def crate(sp, x0, y0, x1, y1):
    wood = ["3a1f22", "8a5a34", "b07a44", "c99258", "e0b278"]
    fx0, fy0, fx1, fy1 = box3d(sp, x0, y0, x1, y1, wood)
    for y in range(fy0 + 4, fy1 - 1, 5):
        R(sp, fx0 + 1, y, fx1, y + 1, wood[1])
    R(sp, fx0 + 1, fy0 + 1, fx0 + 2, fy1 - 1, wood[1])
    R(sp, fx1 - 2, fy0 + 1, fx1 - 1, fy1 - 1, wood[1])
    return fx0, fy0, fx1, fy1


def _components(solid):
    """The separate blobs in a mask (8-connected), as lists of (y, x)."""
    h, w = solid.shape
    seen = np.zeros_like(solid)
    blobs = []
    for y0, x0 in zip(*np.nonzero(solid)):
        if seen[y0, x0]:
            continue
        stack, blob = [(y0, x0)], []
        seen[y0, x0] = True
        while stack:
            y, x = stack.pop()
            blob.append((y, x))
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < h and 0 <= nx < w and solid[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True
                        stack.append((ny, nx))
        blobs.append(blob)
    return blobs


def ground_shadows(sp, flat=None, lean=0.75, squash=0.22):
    """Gives everything standing on the floor a shadow: dark where it touches
    the floor, and a softer one cast back and to the right (away from the
    window light), as if the object were laid down behind itself. `flat` marks
    what lies flat on the floor (rugs) and casts nothing."""
    s = sp.s
    solid = (sp.lines[..., 3] >= 200) | (sp.paint[..., 3] >= 200)
    if flat is not None:
        solid &= ~flat
    cast = s.empty()
    contact = s.empty()
    for blob in _components(solid):
        if len(blob) < 10:
            continue
        ys = np.array([b[0] for b in blob])
        xs = np.array([b[1] for b in blob])
        bottom = ys.max()
        tall = bottom - ys
        tx = np.clip(np.round(xs + tall * lean).astype(int), 0, sp.w - 1)
        for k in (0.0, 0.5):  # two rows per pixel, so the shadow has no gaps
            ty = np.clip(np.round(bottom - tall * squash - k).astype(int), 0, sp.h - 1)
            cast[ty, tx] = True
        feet = xs[ys >= bottom - 2]
        x0, x1 = feet.min(), feet.max()
        rx = (x1 - x0) / 2 + 2
        contact |= s.ellipse((x0 + x1) / 2 + 1.5, bottom + 1, rx, max(2, min(4, rx * 0.25)))
    # Fill the pinholes the projection leaves, then keep the shadow off the objects.
    p = np.pad(cast, 1)
    cast |= p[:-2, 1:-1] & p[2:, 1:-1]
    cast |= p[1:-1, :-2] & p[1:-1, 2:]
    sp.put(cast & ~contact & ~solid, "1a1020", alpha=0.4)
    sp.put(contact & ~solid, "120a18", alpha=0.62)


# --- The pet bed ---------------------------------------------------------------
# Drawn in two layers, so your companion can curl up in it: the back (the bed's
# far rim and its lining) and the front (the near rim, and the food bowl).
BED_W, BED_H = 36, 16


def pet_bed(kind):
    back, front = Sprite(BED_W, BED_H), Sprite(BED_W, BED_H)
    s = back.s
    cx, w = 12, 11  # the bed's middle and half-width
    if kind == "box":
        # A cardboard box cut down, an old grey towel in it, and a dented pan.
        back.fill(s.rect(cx - w, 3, cx + w, 14), "cream", mode="flat", bias=-0.25)
        back.put(s.rect(cx - w + 1, 5, cx + w - 1, 9) & ~edge(s.rect(cx - w, 3, cx + w, 14)), "8a7a6a")
        back.put(s.rect(cx - w + 2, 5, cx - w + 6, 8), "a89888")
        front.fill(s.rect(cx - w, 11.5, cx + w, 15), "brown", mode="flat", bias=0.15)
        front.put(s.line([(cx - 4, 12.5), (cx + 1, 14.5)], 0.6) | s.line([(cx + 5, 12.4), (cx + 7, 14)], 0.6), "6b4a2c")
        front.put(s.rect(cx - 2, 11.5, cx + 3, 12.4), "c8a878")
        bowl, metal = s.ellipse(29, 12.4, 4.4, 2.2), "steel"
        front.fill(bowl, metal, mode="hcyl", bias=-0.25)
        front.px([(27, 12), (31, 13)], RAMPS["steel"][1])
    elif kind == "cushion":
        # A plaid cushion, and a plain steel bowl.
        back.fill(s.ellipse(cx, 9, w, 5.6), "red", mode="flat", bias=-0.1)
        plaid = ((s.xs.astype(int) % 5) == 0) | ((s.ys.astype(int) % 4) == 1)
        back.put(s.ellipse(cx, 9, w - 1, 4.6) & ~edge(s.ellipse(cx, 9, w, 5.6)) & plaid, RAMPS["red"][1])
        front.fill(s.ellipse(cx, 12.8, w, 2.6) & s.below(12.2), "red", mode="hcyl", bias=0.1)
        front.put(s.ellipse(cx, 12.8, w - 1, 1.6) & s.below(12.2) & plaid, RAMPS["red"][1])
        bowl, metal = s.ellipse(29, 12.4, 4.2, 2.2), "steel"
        front.fill(bowl, metal, mode="hcyl", bias=0.2)
    elif kind == "basket":
        # A round wicker basket with a cream blanket, and a blue ceramic bowl.
        back.fill(s.ellipse(cx, 8, w, 5), "wood", mode="flat", bias=0.1)
        back.put(s.ellipse(cx, 8.6, w - 2, 3.4), RAMPS["cream"][3])
        rim = s.ellipse(cx, 12.4, w, 3.2) & s.below(11.6)
        front.fill(rim, "wood", mode="hcyl", bias=0.15)
        weave = (((s.xs.astype(int) + s.ys.astype(int)) % 3) == 0)
        front.put(rim & ~edge(rim) & weave, RAMPS["wood"][1])
        bowl, metal = s.ellipse(29, 12.4, 4.2, 2.4), "blue"
        front.fill(bowl, metal, mode="hcyl", bias=0.2)
    elif kind == "donut":
        # A fluffy round donut bed, and a pink bowl with a bone on it.
        back.fill(s.ellipse(cx, 8, w, 5.4), "pink", mode="flat", bias=0.1, texture=0.3, seed=601)
        back.put(s.ellipse(cx, 8.6, w - 4, 2.6), RAMPS["pink"][1])
        rim = s.ellipse(cx, 12.4, w + 0.6, 3.4) & s.below(11.4)
        front.fill(rim, "pink", mode="hcyl", bias=0.25, texture=0.3, seed=602)
        bowl, metal = s.ellipse(29, 12.4, 4.2, 2.4), "pink"
        front.fill(bowl, metal, mode="hcyl", bias=-0.1)
        front.px([(28, 13), (29, 13), (30, 13)], "ffffff")
    else:
        # The royal bed: plum velvet, gold piping and tassels, a gold bowl.
        back.fill(s.rect(cx - w, 1, cx + w, 10, r=2), "purple", mode="vcyl", bias=0.05)
        back.put(s.rect(cx - w + 2, 3, cx + w - 2, 4), RAMPS["gold"][3])
        back.fill(s.ellipse(cx, 9.6, w - 1, 3.4), "purple", mode="flat", bias=0.3)
        front.fill(s.rect(cx - w, 11.6, cx + w, 15, r=1), "purple", mode="hcyl", bias=-0.05)
        front.put(s.rect(cx - w + 1, 11.6, cx + w - 1, 12.4), RAMPS["gold"][3])
        for tx in (cx - w + 1, cx + w - 2):
            front.px([(tx, 12), (tx, 13)], RAMPS["gold"][4])
        bowl, metal = s.ellipse(29, 12.4, 4.2, 2.4), "gold"
        front.fill(bowl, metal, mode="hcyl", bias=0.2)
    # The inside of the bowl (the food in it is drawn in the game, as full
    # as it is), and the shadow under it all.
    front.put(s.ellipse(29, 11.6, 2.8, 0.8) & bowl & ~edge(bowl), RAMPS[metal][1])
    back.put(s.ellipse(cx + 1, 15, w + 2, 1.4) & ~back.filled, "120a18", alpha=0.3)
    front.put(s.ellipse(30, 15, 5, 1) & ~front.filled, "120a18", alpha=0.3)
    return back, front


PET_BEDS = ("box", "cushion", "basket", "donut", "velvet")


def shadowed(sp):
    ground_shadows(sp, flat=getattr(sp, "flat", None))
    return sp


def junk_corner():
    sp = Sprite(W, FH)
    s = sp.s
    old_barrel(sp, 6, 56)
    old_barrel(sp, 22, 58)
    # Bald tyres, one leaning.
    flat_tyre(sp, 49, 59, rx=9, worn=True)
    flat_tyre(sp, 50, 54, rx=9, worn=True)
    wheel = s.circle(70, 48, 8) & ~s.circle(70, 48, 4)
    thing(sp, wheel, "rubber")
    sp.put(s.circle(70, 48, 4) & ~s.circle(70, 48, 2), RUST[2])
    cardboard(sp, 30, 72, 52, 90, 1, open_top=True)
    cardboard(sp, 8, 78, 26, 92, 2)
    cardboard(sp, 12, 66, 24, 78, 3)
    # Scrap: a sheet of tin, a bent pipe, a broken chair.
    sheet = s.poly([(58, 92), (64, 66), (80, 68), (76, 92)])
    sp.put(sheet, "8a8a7a")
    sp.put(sheet & (noise(W, FH, 3, 281) > 0.05), RUST[2])
    sp.put(edge(sheet), "3a3a34")
    sp.put(s.line([(56, 76), (66, 72), (70, 62)]), "626380")
    dead_plant(sp, 86, 90)
    return sp


def couch_corner():
    """An old couch with a torn cushion, boxes, and a bucket catching a drip."""
    sp = Sprite(W, FH)
    s = sp.s
    fabric = ["2e2a1e", "5a5236", "7a7048", "968a5a", "b0a470"]
    back = s.rect(246, 30, 300, 50, r=4)
    thing(sp, back, fabric, texture=0.25)
    seat = s.rect(246, 46, 300, 58, r=2)
    thing(sp, seat, fabric, mode="hcyl", texture=0.25)
    # Three sagging cushions, and the back's buttons.
    for cx in (264, 282):
        R(sp, cx, 47, cx + 1, 57, fabric[0])
        R(sp, cx + 1, 47, cx + 2, 57, fabric[3])
    for cx in (255, 273, 291):
        sp.put(s.ellipse(cx, 49, 7, 1.2), fabric[1])
        P(sp, [(cx, 38), (cx, 39)], fabric[1])
    for ax in (240, 296):
        arm = s.rect(ax, 38, ax + 10, 60, r=3)
        thing(sp, arm, fabric, texture=0.25)
    # A tear with stuffing poking out, and a patch.
    tear = s.ellipse(262, 50, 4, 1.6)
    sp.put(tear, "f4efe0")
    P(sp, [(260, 49), (264, 51), (262, 48)], "ffffff")
    patch = s.rect(282, 36, 290, 42)
    sp.put(patch, "7a5a8a")
    sp.put(edge(patch), "3a2840")
    R(sp, 244, 58, 246, 62, "3a1f22")
    R(sp, 296, 58, 298, 62, "3a1f22")
    sp.put(s.rect(300, 60, 302, 62), "3a1f22")
    # The bucket, and the drip.
    bucket = s.poly([(232, 80), (243, 80), (242, 90), (233, 90)])
    thing(sp, bucket, "steel", mode="vcyl")
    sp.put(s.ellipse(237.5, 80, 5, 1.2), "4a5a6a")
    P(sp, [(237, 72), (237, 75)], "9ab4c8")
    cardboard(sp, 290, 70, 312, 90, 4, open_top=True)
    cardboard(sp, 296, 62, 310, 72, 5)
    cardboard(sp, 252, 76, 270, 92, 6)
    dead_plant(sp, 280, 90)
    return sp


def tent(sp, x0, base, w, ramp):
    s = sp.s
    cx = x0 + w / 2
    body = s.poly([(x0, base), (cx, base - w * 0.75), (x0 + w, base)])
    thing(sp, body, ramp, mode="vcyl")
    door = s.poly([(cx - w * 0.18, base), (cx, base - w * 0.45), (cx + w * 0.18, base)])
    sp.put(door, ramp[0])
    sp.put(s.line([(cx, base - w * 0.75), (cx, base)]) & ~door, ramp[1])
    sp.put(s.line([(cx, base - w * 0.75), (x0 - 4, base + 1)]), "c9b48f")
    sp.put(s.line([(cx, base - w * 0.75), (x0 + w + 4, base + 1)]), "c9b48f")
    flag = s.poly([(cx, base - w * 0.75 - 6), (cx + 5, base - w * 0.75 - 4.5), (cx, base - w * 0.75 - 3)])
    sp.put(s.line([(cx, base - w * 0.75), (cx, base - w * 0.75 - 6)]), "626380")
    sp.put(flag, "f7cf4a")


def campsite_corner():
    sp = Sprite(W, FH)
    s = sp.s
    tent(sp, 6, 62, 46, RAMPS["orange"])
    # A folding chair, a cooler with a lantern, a backpack, a pile of logs.
    for a, b in (((56, 50), (66, 62)), ((66, 50), (56, 62))):
        sp.put(s.line([a, b]), "626380")
    seat = s.rect(55, 48, 68, 52)
    thing(sp, seat, "blue", mode="flat")
    sp.put(s.rect(56, 40, 67, 48), RAMPS["blue"][3])
    sp.put(edge(s.rect(56, 40, 67, 48)), RAMPS["blue"][0])
    cooler = s.rect(60, 78, 82, 90)
    thing(sp, cooler, "red", mode="flat")
    lid = s.rect(59, 75, 83, 79)
    thing(sp, lid, "white", mode="flat")
    R(sp, 68, 76, 74, 77, "9496b0")
    lantern = s.rect(68, 67, 74, 75, r=1)
    sp.put(lantern, "fff2a8")
    sp.put(edge(lantern), "3a3a3a")
    R(sp, 68, 66, 74, 67, "2a2940")
    sp.put(s.ellipse(71, 71, 9, 6), "ffe8a0", alpha=0.18)
    pack = s.rect(10, 74, 24, 91, r=3)
    thing(sp, pack, "green")
    pocket = s.rect(12, 82, 22, 89, r=1.5)
    thing(sp, pocket, "green", mode="flat")
    R(sp, 15, 74, 19, 76, "5a2f26")
    for k, (lx, ly) in enumerate(((30, 88), (38, 88), (34, 83), (46, 88))):
        log = s.circle(lx, ly, 3.2)
        thing(sp, log, "wood")
        sp.put(s.circle(lx, ly, 1.8), "d99d62")
        P(sp, [(lx, ly)], "9a5636")
    return sp


def garden_corner():
    sp = Sprite(W, FH)
    s = sp.s
    # A potting bench, seedlings on top and a sack of soil under it.
    top = s.rect(4, 46, 52, 50)
    thing(sp, top, "wood", mode="hcyl")
    for lx in (6, 48):
        R(sp, lx, 50, lx + 2, 64, "6e3a2c")
    R(sp, 6, 58, 50, 59, "6e3a2c")
    for k, px in enumerate((10, 22, 34, 44)):
        pot(sp, px - 3, 42, px + 3, 46)
        for dx, dy in ((-1, -2), (1, -3), (0, -4)):
            P(sp, [(px + dx, 42 + dy)], LEAF[3] if k % 2 else LEAF[2])
        P(sp, [(px, 37)], ["e8739a", "f7cf4a", "ffffff", "e8739a"][k])
    sack = s.rect(14, 52, 34, 64, r=3)
    thing(sp, sack, ["3a2a1a", "6a5034", "8a6a44", "a88a5a", "c8aa78"])
    R(sp, 18, 56, 30, 59, "4ba65a")
    # A tall fiddle-leaf fig.
    sp.put(s.line([(66, 62), (67, 30)]), "6e3a2c")
    for k, (dx, dy, ang) in enumerate(((-5, -30, -0.4), (5, -26, 0.4), (-4, -20, -0.6), (5, -14, 0.5), (0, -36, 1.4),
                                       (-5, -10, -0.3))):
        leaf(sp, 66 + dx, 62 + dy, 4.2, 3, ang, ramp=LEAF if k % 2 else LEAF_DARK)
    pot(sp, 60, 56, 72, 64)
    # A hose reel, a stack of pots, a watering can and a pot of red flowers.
    sp.put(s.line([(11, 92), (20, 80), (29, 92)], width=1.5), "2a2940")
    reel = s.circle(20, 82, 8)
    thing(sp, reel, "green")
    for r_ in (6, 4.5, 3):
        sp.put(edge(s.circle(20, 82, r_)), RAMPS["green"][1])
    sp.put(s.circle(20, 82, 1.5), "eef0fa")
    sp.put(s.line([(20, 82), (27, 77)]), "c1c4d8")
    sp.put(s.circle(27.5, 76.5, 1.2), "d8343b")
    sp.put(s.line([(12, 84), (8, 90), (14, 92), (30, 92)]), RAMPS["green"][2])
    for k in range(3):
        pot(sp, 40 + k, 84 - k * 3, 52 - k, 88 - k * 3)
    pot(sp, 38, 88, 54, 92)
    can = s.rect(62, 82, 72, 91, r=1)
    thing(sp, can, "gold", mode="vcyl")
    sp.put(s.line([(62, 84), (56, 78)]), RAMPS["gold"][1])
    for dx, dy in ((-2, -3), (2, -4), (0, -6), (-3, -6), (3, -7)):
        leaf(sp, 84 + dx, 85 + dy, 1.6, 1.0, dx * 0.3, vein=False)
    for dx, dy in ((-2, -7), (2, -8), (0, -10)):
        sp.put(s.circle(84 + dx, 85 + dy, 1.4), "d8343b")
        P(sp, [(84 + dx, 85 + dy)], "f7cf4a")
    pot(sp, 80, 85, 88, 91)
    return sp


def gym_corner():
    sp = Sprite(W, FH)
    s = sp.s
    # A punching bag on its stand.
    for px in (6, 32):
        R(sp, px, 14, px + 2, 62, "2a2940")
    R(sp, 6, 12, 34, 15, "2a2940")
    R(sp, 4, 61, 10, 63, "2a2940")
    R(sp, 30, 61, 36, 63, "2a2940")
    sp.put(s.line([(19, 15), (19, 20)]), "9496b0")
    bag = s.rect(13, 20, 26, 50, r=4)
    thing(sp, bag, "red", mode="vcyl")
    R(sp, 13, 25, 26, 26, RAMPS["red"][0])
    R(sp, 13, 44, 26, 45, RAMPS["red"][0])
    # A bench with a barbell on its rack.
    bench_ = s.rect(42, 50, 78, 54, r=1.5)
    thing(sp, bench_, "black", mode="hcyl")
    for lx in (46, 72):
        R(sp, lx, 54, lx + 2, 62, "626380")
    for ux in (44, 76):
        R(sp, ux, 30, ux + 2, 52, "9496b0")
    R(sp, 38, 32, 84, 33, "c1c4d8")
    for px in (38, 82):
        plate = s.rect(px - 1.5, 26, px + 1.5, 39, r=1)
        thing(sp, plate, "black", mode="vcyl")
    for px in (35, 85):
        plate = s.rect(px - 1, 28, px + 1, 37, r=0.8)
        thing(sp, plate, "red", mode="vcyl")
    # Dumbbells, a kettlebell, a rolled yoga mat, a water bottle.
    for k, dx in enumerate((8, 22)):
        R(sp, dx, 87, dx + 10, 88, "c1c4d8")
        for ex in (dx - 1, dx + 9):
            b = s.rect(ex, 84, ex + 3, 91, r=0.8)
            thing(sp, b, "black", mode="vcyl")
    kb = s.circle(42, 86, 4.5)
    thing(sp, kb, "black")
    sp.put(edge(s.circle(42, 80, 2.6)) & s.above(80.5), "433e5e")
    mat = s.rect(52, 84, 74, 91, r=3.5)
    thing(sp, mat, "purple", mode="hcyl")
    sp.put(s.circle(53.5, 87.5, 2.2), RAMPS["purple"][1])
    sp.put(edge(s.circle(53.5, 87.5, 1.2)), RAMPS["purple"][4])
    bottle = s.rect(80, 80, 84, 91, r=1)
    thing(sp, bottle, "cyan", mode="vcyl")
    R(sp, 81, 78, 83, 80, "eef0fa")
    return sp


def reading_corner():
    sp = Sprite(W, FH)
    s = sp.s
    rug_m = s.ellipse(272, 70, 34, 9)
    sp.put(rug_m, "6a8a5a")
    sp.put(s.ellipse(272, 70, 30, 7.5) & ~s.ellipse(272, 70, 27, 6.5), "e0c890")
    sp.put(s.ellipse(272, 70, 20, 4.5) & ~s.ellipse(272, 70, 17, 3.5), "c0603a")
    sp.put(s.ellipse(272, 70, 10, 2.2), "e0c890")
    sp.put(edge(rug_m), "3a4a30")
    sp.flat = rug_m
    floor_lamp(sp, 244, 66)
    armchair(sp, 255, 68)
    side_table(sp, 292, 70)
    snake_plant(sp, 310, 90)
    fern(sp, 233, 90)
    pothos(sp, 300, 52, 5)
    return sp


def workshop_corner():
    sp = Sprite(W, FH)
    s = sp.s
    tool_chest(sp, 8, 52)
    drum(sp, 38, 50, RAMPS["blue"], ["d8343b", "d8343b", "2a1d36"])
    tyre_stack(sp, 58, 52)
    monstera(sp, 22, 88, size=1.3)
    crate(sp, 45, 72, 66, 90)
    succulents(sp, 50, 75)
    can = s.rect(72, 82, 80, 90, r=1)
    thing(sp, can, TEAL, mode="vcyl")
    sp.put(s.line([(72, 84), (67, 79)]), TEAL[1])
    sp.put(s.line([(74, 82), (76, 79), (78, 82)]), TEAL[0])
    R(sp, 66, 90, 82, 91, "120a18", alpha=0.3)
    return sp


def arcade_cabinet(sp, x, base, ramp, screen):
    s = sp.s
    side = s.poly([(x + 22, base - 22), (x + 26, base - 26), (x + 26, base - 4), (x + 22, base)])
    side |= s.poly([(x + 18, base - 48), (x + 22, base - 52), (x + 22, base - 30), (x + 18, base - 26)])
    sp.put(side, ramp[1])
    sp.put(side & s.below(base - 14), ramp[0])
    sp.put(edge(side), OUTLINE)
    body = s.poly([(x, base), (x, base - 44), (x + 4, base - 48), (x + 18, base - 48), (x + 18, base - 26),
                   (x + 22, base - 22), (x + 22, base)])
    thing(sp, body, ramp, mode="flat")
    R(sp, x + 1, base - 47, x + 17, base - 46, ramp[4])
    marquee = s.rect(x + 2, base - 46, x + 17, base - 41)
    sp.put(marquee, "fff2a8")
    for k in range(3):
        R(sp, x + 4 + k * 4, base - 44, x + 6 + k * 4, base - 43, ["d8343b", "4466cc", "4ba65a"][k])
    scr = s.rect(x + 3, base - 39, x + 16, base - 28)
    sp.put(scr, "101828")
    sp.put(edge(scr), "2a2940")
    # A little game on the screen.
    for gx, gy in ((5, -37), (8, -37), (11, -37), (6, -35), (10, -35)):
        P(sp, [(x + gx, base + gy)], screen)
    R(sp, x + 8, base - 31, x + 11, base - 30, "f7cf4a")
    sp.put(s.ellipse(x + 9.5, base - 33, 9, 7), screen, alpha=0.12)
    panel = s.poly([(x + 1, base - 24), (x + 18, base - 26), (x + 21, base - 21), (x + 1, base - 19)])
    sp.put(panel, ramp[3])
    sp.put(s.line([(x + 6, base - 22), (x + 6, base - 26)]), "2a2940")
    sp.put(s.circle(x + 6, base - 26.5, 1.3), "d8343b")
    for bx in (x + 11, x + 14, x + 17):
        P(sp, [(bx, base - 22)], "f7cf4a")
    door = s.rect(x + 7, base - 12, x + 14, base - 4)
    sp.put(door, ramp[1])
    P(sp, [(x + 10, base - 9)], "f7cf4a")
    sp.put(s.ellipse(x + 11, base + 1, 14, 2.2), screen, alpha=0.18)


def arcade_corner():
    sp = Sprite(W, FH)
    s = sp.s
    arcade_cabinet(sp, 236, 66, RAMPS["purple"], "6cc0e6")
    arcade_cabinet(sp, 262, 66, RAMPS["navy"], "f06a5d")
    beanbag = s.ellipse(300, 64, 12, 8) | s.ellipse(298, 58, 8, 7)
    thing(sp, beanbag, RAMPS["orange"], texture=0.15)
    stool = s.rect(244, 80, 254, 83, r=1)
    thing(sp, stool, "red", mode="hcyl")
    R(sp, 248, 83, 250, 91, "c1c4d8")
    R(sp, 245, 90, 253, 91, "9496b0")
    for k, cx in enumerate((276, 281)):
        c = s.rect(cx, 84, cx + 4, 91, r=0.6)
        thing(sp, c, ["red", "cyan"][k], mode="vcyl")
        R(sp, cx + 1, 84, cx + 3, 85, "eef0fa")
    for k in range(5):
        R(sp, 288 + k * 3, 73, 290 + k * 3, 80, ["d8343b", "4466cc", "f7cf4a", "4ba65a", "7d48a8"][k])
    crate(sp, 285, 76, 306, 92)
    monstera(sp, 312, 92, size=0.8)
    return sp


def kitchen_corner():
    sp = Sprite(W, FH)
    s = sp.s
    mint = ["1f3a35", "4a8a78", "7ac0a8", "a0dcc4", "d0f4e4"]
    side = s.poly([(274, 46), (279, 41), (279, 61), (274, 66)])
    sp.put(side, mint[1])
    sp.put(edge(side), OUTLINE)
    back = s.poly([(228, 42), (233, 37), (281, 37), (276, 42)])
    thing(sp, back, "cream", mode="flat")
    counter = s.rect(230, 46, 274, 66)
    thing(sp, counter, mint, mode="flat")
    for dx in (232, 252):
        door = s.rect(dx + 1, 50, dx + 19, 64)
        sp.put(edge(door), mint[1])
        R(sp, dx + 8, 56, dx + 12, 57, "c1c4d8")
    top = s.rect(228, 42, 276, 46)
    thing(sp, top, "cream", mode="hcyl")
    toaster = s.rect(234, 34, 246, 42, r=2)
    thing(sp, toaster, "steel", mode="vcyl")
    R(sp, 237, 34, 240, 35, "2a2940")
    R(sp, 241, 34, 244, 35, "2a2940")
    kettle = s.ellipse(256, 38, 5, 4) & s.below(34)
    thing(sp, kettle, "red")
    sp.put(s.line([(260, 35), (263, 33)]), RAMPS["red"][1])
    R(sp, 254, 32, 258, 34, "2a2940")
    bowl = s.ellipse(268, 41, 5, 2.4) & s.below(39.5)
    thing(sp, bowl, "white")
    for fx, c in ((265, "ec8233"), (268, "d8343b"), (271, "f7cf4a")):
        sp.put(s.circle(fx, 38.5, 1.8), c)
    fridge = s.rect(280, 28, 302, 66, r=3)
    thing(sp, fridge, mint, mode="vcyl")
    R(sp, 281, 44, 301, 45, mint[1])
    R(sp, 297, 32, 299, 42, "c1c4d8")
    R(sp, 297, 48, 299, 58, "c1c4d8")
    P(sp, [(285, 36), (286, 36), (287, 37)], "d8343b")
    for sx in (244, 266):
        seat = s.ellipse(sx, 79, 6, 2.2)
        thing(sp, seat, "red")
        R(sp, sx - 1, 81, sx + 1, 90, "c1c4d8")
        R(sp, sx - 4, 90, sx + 4, 91, "9496b0")
    fern(sp, 308, 92)
    return sp


def music_corner():
    sp = Sprite(W, FH)
    s = sp.s
    # The drum kit: a bass drum on the floor, toms on top, a snare and two cymbals on stands.
    for cx, cy in ((240, 38), (286, 34)):
        sp.put(s.line([(cx, cy), (cx, 66)]), "9496b0")
        sp.put(s.line([(cx - 4, 66), (cx, 61), (cx + 4, 66)]), "9496b0")
        cym = s.ellipse(cx, cy, 8, 1.6)
        thing(sp, cym, "gold")
    bass = s.circle(264, 55, 11)
    thing(sp, bass, "white", mode="dome")
    sp.put(edge(bass), "d8343b")
    sp.put(edge(s.circle(264, 55, 10)), "b0263a")
    sp.put(s.circle(264, 55, 4.5), "d8343b")
    P(sp, [(262, 54), (266, 56), (264, 53)], "fff6e3")
    for tx, ty in ((256, 38), (273, 38)):
        sp.put(s.line([(tx, ty + 6), (264, 44)]), "9496b0")
        tom = s.rect(tx - 5, ty, tx + 5, ty + 7, r=1.5)
        thing(sp, tom, "red", mode="vcyl")
        sp.put(s.ellipse(tx, ty, 5, 1.2), "f3f1fa")
    snare = s.rect(242, 50, 252, 57, r=1)
    thing(sp, snare, "steel", mode="vcyl")
    sp.put(s.ellipse(247, 50, 5, 1.2), "f3f1fa")
    sp.put(s.line([(244, 66), (247, 57), (250, 66)]), "9496b0")
    R(sp, 252, 66, 278, 67, "120a18", alpha=0.35)
    # An amp and a guitar on its stand.
    amp = s.rect(290, 46, 312, 66, r=1)
    thing(sp, amp, "black", mode="flat")
    grille = s.rect(292, 52, 310, 64)
    sp.put(grille, "3a3456")
    sp.put(grille & ((s.xs.astype(int) + s.ys.astype(int)) % 2 == 0), "2a2640")
    for kx in range(293, 310, 3):
        P(sp, [(kx, 49)], "c1c4d8")
    R(sp, 292, 47, 300, 48, "e5a530")
    # An acoustic guitar on its stand: a waisted body, a sound hole, a long neck.
    sp.put(s.line([(233, 93), (240, 86), (247, 93)]), "2a2940")
    sp.put(s.line([(240, 86), (240, 62)]), "2a2940")
    sunburst = ["4a1e10", "8a3a14", "c86a20", "e8a040", "f8d080"]
    gbody = s.ellipse(240, 81, 7, 6) | s.ellipse(240, 71, 5.2, 4.6) | s.rect(236, 71, 244, 81)
    gbody &= ~(s.ellipse(232.4, 76, 2.2, 2.2) | s.ellipse(247.6, 76, 2.2, 2.2))
    thing(sp, gbody, sunburst, mode="dome")
    sp.put(s.circle(240, 74.5, 1.9), "1a0c08")
    sp.put(edge(s.circle(240, 74.5, 2.5)) & ~s.circle(240, 74.5, 1.9), "f8e0b0")
    R(sp, 237, 81, 244, 82, "2e1a1e")
    neck = s.rect(239, 50, 241.5, 67)
    thing(sp, neck, "brown", mode="vcyl", outline=False)
    for fy in range(52, 67, 3):
        R(sp, 239, fy, 241, fy + 1, "c9b48f")
    head = s.rect(238, 45, 242.5, 50.5, r=1)
    thing(sp, head, "brown", mode="flat")
    P(sp, [(237, 46), (243, 46), (237, 48), (243, 48)], "c1c4d8")
    for k in range(3):
        sp.put(s.line([(239.2 + k * 0.8, 51), (239.2 + k * 0.8, 81)]), "eef0fa", alpha=0.5)
    # A crate of records.
    for k in range(6):
        R(sp, 272 + k * 3, 74, 274 + k * 3, 81, ["d8343b", "2e2a3a", "f7cf4a", "4466cc", "e8739a", "4ba65a"][k])
    crate(sp, 269, 77, 292, 92)
    snake_plant(sp, 310, 92)
    return sp


def wear():
    """Grime for a garage that's just been opened up: cobwebs, rust streaks,
    dust. It fades as you drive (see garage_room.gd)."""
    sp = Sprite(W, H)
    s = sp.s

    def web(cx, cy, r, flip_x, flip_y):
        for k in range(5):
            ang = np.pi / 2 * k / 4
            dx, dy = np.cos(ang) * r * flip_x, np.sin(ang) * r * flip_y
            sp.put(s.line([(cx, cy), (cx + dx, cy + dy)]), "e8e4f0", alpha=0.55)
        for rr in (r * 0.35, r * 0.65, r * 0.95):
            pts = [(cx + np.cos(np.pi / 2 * k / 8) * rr * flip_x, cy + np.sin(np.pi / 2 * k / 8) * rr * flip_y)
                   for k in range(9)]
            sp.put(s.line(pts), "e8e4f0", alpha=0.45)

    for cx, cy, r, fx, fy in ((4, 24, 18, 1, 1), (316, 24, 18, -1, 1), (86, 24, 9, 1, 1), (234, 24, 9, -1, 1),
                              (4, 146, 10, 1, -1), (316, 146, 10, -1, -1), (86, 125, 7, 1, -1), (234, 125, 7, -1, -1)):
        web(cx, cy, r, fx, fy)
    # Short rust stains under the beam's bolts.
    drips = streaks(W, H, 1.2, 30, 291)
    sp.put((drips > 0.38) & (s.ys > 24) & (s.ys < 30 + 14 * (drips + 0.5)), RUST[2], alpha=0.3)
    stain = s.ellipse(160, 26, 20, 5)
    sp.put(stain, "3a2a20", alpha=0.25)
    # Dust and grit on the floor (only on the floor: in the air it looked like snow).
    rng = np.random.RandomState(292)
    for _ in range(260):
        x, y = rng.randint(0, W), rng.randint(FLOOR + 4, H)
        P(sp, [(x, y)], "6a5e50")
    sp.put((noise(W, H, 8, 293) > 0.3) & s.below(FLOOR), "6a5a48", alpha=0.14)
    # Papers and a crumpled can on the floor.
    for px, py in ((120, 160), (200, 236), (60, 240)):
        sheet = s.poly([(px, py), (px + 6, py - 1), (px + 7, py + 3), (px + 1, py + 4)])
        sp.put(sheet, "e0d8c0")
        sp.put(edge(sheet), "a8a090")
    can = s.rect(214, 166, 219, 169, r=1)
    thing(sp, can, "red", mode="hcyl")
    return sp


def broken_window():
    """The window with a cracked pane and a bit of cardboard taped over one."""
    sp = window()
    s = sp.s
    for pts in (((12, 3), (16, 8), (14, 12), (19, 16)), ((16, 8), (22, 6)), ((50, 3), (46, 9), (52, 14))):
        sp.put(s.line(list(pts)), "f4f8ff", alpha=0.8)
    board = s.rect(38, 10, 50, 17)
    sp.put(board, "c08a50")
    sp.put(edge(board), "6a4a2a")
    R(sp, 38, 10, 41, 11, "d8c8a0")
    R(sp, 47, 16, 50, 17, "d8c8a0")
    return sp


def save(sp, name):
    sp.save_flat(os.path.join(OUT, name + ".png"))


def main():
    os.makedirs(OUT, exist_ok=True)
    walls = {"rusty": lambda look: wall_tin(look, rusty=True), "planks": wall_planks, "brick": wall_brick,
             "pegboard": wall_pegboard, "tin": lambda look: wall_tin(look, rusty=False), "teal": wall_teal,
             "logs": wall_logs, "stripes": wall_stripes, "floral": wall_floral, "stone": wall_stone}
    for look in WALLS:
        save(walls[look["id"]](look), "wall_" + look["id"])
    floors = {"cracked": floor_cracked, "concrete": floor_concrete, "checker": floor_checker, "boards": floor_boards,
              "redtile": floor_redtile, "epoxy": lambda look: floor_concrete(look, epoxy=True),
              "herringbone": floor_herringbone, "diamond": floor_diamond, "terrazzo": floor_terrazzo}
    for look in FLOORS:
        save(floors[look["id"]](look), "floor_" + look["id"])
    for name, maker in (("mat", rug_mat), ("classic", rug_classic), ("kilim", rug_kilim), ("road", rug_road),
                        ("rainbow", rug_rainbow), ("checker", rug_checker)):
        save(maker(), "rug_" + name)
    for name, maker in (("junk", junk_corner), ("workshop", workshop_corner), ("camping", campsite_corner),
                        ("garden", garden_corner), ("gym", gym_corner)):
        save(shadowed(maker()), "left_" + name)
    for name, maker in (("boxes", couch_corner), ("reading", reading_corner), ("kitchen", kitchen_corner),
                        ("arcade", arcade_corner), ("music", music_corner)):
        save(shadowed(maker()), "right_" + name)
    for name in PET_BEDS:
        back, front_layer = pet_bed(name)
        save(back, "petbed_%s_back" % name)
        save(front_layer, "petbed_%s_front" % name)
    for look in BENCHES:
        save(fixtures_in(look), "fixtures_" + look)
    save(front(), "front")
    save(wear(), "wear")
    save(window(), "window")
    save(broken_window(), "window_broken")
    for state in ("on", "off", "dead"):
        save(bare_bulb(state), "bulb_" + state)
    save(lamp(True), "lamp_on")
    save(lamp(False), "lamp_off")


if __name__ == "__main__":
    main()
