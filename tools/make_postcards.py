#!/usr/bin/env python3
"""Draws the postcards you collect at the trips' big stops: art/postcards/<stop id>.png.

Run it after changing anything here:  python3 tools/make_postcards.py
(needs numpy and Pillow, like make_sprites.py)

Each card is a 128x80 scene, drawn at the same 2x detail as the rest of the
art. The game draws the white border and the "Greetings from" caption.
"""

import math
import os

import numpy as np

from make_sprites import birch, cypress, fern, fir, lighthouse, palm, pumpjack, saguaro, sign66, sign101, windmill
from spritekit import OUTLINE, RAMPS, Sprite, edge

W, H = 128, 80
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "postcards")
# A 4x4 ordered-dither pattern, for soft steps between sky colours.
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0


def card():
    return Sprite(W, H)


def sky(sp, colors, top=0, bottom=None):
    """Bands of colour from top to bottom, dithered where they meet."""
    bottom = H if bottom is None else bottom
    ys, xs = np.mgrid[0:H, 0:W]
    t = (ys - top) / max(1, bottom - top) * (len(colors) - 1)
    t = t + (BAYER[ys % 4, xs % 4] - 0.5) * 0.9
    index = np.clip(np.round(t), 0, len(colors) - 1).astype(int)
    for i, color in enumerate(colors):
        sp.put((index == i) & (ys >= top) & (ys < bottom), color)


def sun(sp, cx, cy, r, color="fff1b8", glow="ffd98a"):
    s = sp.s
    sp.put(s.circle(cx, cy, r + 2.5), glow, alpha=0.45)
    sp.put(s.circle(cx, cy, r), color)


def cloud(sp, cx, cy, size=1.0, color="ffffff", shade="dfe8f2"):
    s = sp.s
    puffs = s.ellipse(cx, cy, 7 * size, 2.6 * size) | s.circle(cx - 3 * size, cy - 1.5 * size, 3 * size) | \
        s.circle(cx + 2 * size, cy - 2.2 * size, 3.6 * size)
    sp.put(puffs, color)
    sp.put(puffs & s.below(cy + 0.6 * size), shade)


def ground(sp, y, ramp, texture=0.35, seed=1):
    s = sp.s
    sp.fill(s.rect(-1, y, W + 1, H + 1), ramp, mode="flat", outline=False, texture=texture, clump=2, seed=seed)


def water(sp, y0, y1, colors, seed=1):
    """Water with little sparkling ripples."""
    s = sp.s
    sp.put(s.rect(-1, y0, W + 1, y1), colors[1])
    sp.put(s.rect(-1, y0, W + 1, y0 + 1.2), colors[2])
    rng = np.random.RandomState(seed)
    for _ in range(int((y1 - y0) * 3)):
        x, y = rng.randint(0, W - 4), rng.randint(int(y0) + 2, int(y1))
        sp.put(s.rect(x, y, x + rng.randint(2, 6), y + 1), colors[rng.randint(0, 2) * 2])


def stamp(sp, other, x, y):
    """Pastes a sprite so that (x, y) is the middle of its bottom edge."""
    sp.paste(other, int(round(x - other.w / 2)), int(round(y - other.h)))


def building(sp, x0, top, x1, base, ramp="navy", windows="ffe9a0", seed=0, lit=0.35):
    s = sp.s
    body = s.rect(x0, top, x1, base)
    sp.fill(body, ramp, mode="vcyl", radius=3)
    rng = np.random.RandomState(seed)
    for wy in range(int(top) + 3, int(base) - 2, 3):
        for wx in range(int(x0) + 2, int(x1) - 1, 2):
            if rng.rand() < lit:
                sp.px([(wx, wy)], windows)


def pine(sp, x, base, height, seed=0):
    s = sp.s
    sp.fill(s.rect(x - 0.8, base - 3, x + 0.8, base), "wood", mode="flat")
    tree = s.empty()
    for i in range(3):
        top = base - height + i * height * 0.22
        width = height * (0.22 + i * 0.1)
        tree |= s.poly([(x, top), (x + width, top + height * 0.42), (x - width, top + height * 0.42)])
    sp.fill(tree, "green", mode="vcyl", texture=0.3, seed=seed, radius=3)


# --- The cards -----------------------------------------------------------------

def chicago():
    sp = card()
    s = sp.s
    sky(sp, ["7fb8e6", "9fcdee", "c3e2f4", "e6f2f6"], 0, 52)
    cloud(sp, 24, 12, 1.1)
    cloud(sp, 96, 8, 0.8)
    # The skyline, back to front, with the tallest tower and its two masts.
    for i, (x0, top, x1) in enumerate([(4, 34, 14), (13, 28, 21), (33, 30, 42), (58, 26, 66), (80, 32, 90),
                                       (100, 24, 108), (112, 33, 122)]):
        building(sp, x0, top, x1, 56, "steel", seed=i, lit=0.2)
    building(sp, 44, 10, 56, 56, "black", seed=11, lit=0.25)
    sp.fill(s.rect(46, 6, 50, 11) | s.rect(48.5, 6, 54, 11), "black", mode="flat")
    sp.put(s.rect(47.5, 0, 48.5, 6) | s.rect(52, 1, 53, 6), OUTLINE)
    for i, (x0, top, x1) in enumerate([(22, 22, 32), (66, 18, 76), (88, 28, 98)]):
        building(sp, x0, top, x1, 56, "navy", seed=20 + i)
    sp.fill(s.rect(35, 17, 42, 56), "cream", mode="vcyl", radius=2)
    sp.fill(s.poly([(35, 17), (38.5, 11), (42, 17)]), "cream", mode="flat")
    # Grant Park and the lake.
    sp.fill(s.rect(-1, 54, W + 1, 60), "leaf", mode="flat", outline=False, texture=0.4, seed=3)
    water(sp, 60, H, ["3d7fb5", "5f9fd0", "a9d4ee"], seed=4)
    stamp(sp, sign66(), 112, 66)
    return sp


def st_louis():
    sp = card()
    s = sp.s
    sky(sp, ["f2a65a", "f6c27a", "f9dc9e", "fbeac0"], 0, 56)
    sun(sp, 98, 40, 7)
    # The city under the arch.
    for i, (x0, top, x1) in enumerate([(6, 44, 16), (16, 38, 24), (88, 40, 98), (98, 36, 106), (108, 44, 120)]):
        building(sp, x0, top, x1, 58, "brown", windows="ffe2a0", seed=i, lit=0.3)
    # The Gateway Arch: a stainless-steel curve, lit on the left.
    for leg in (-1, 1):
        outer = [(64 + leg * 34 * math.sin(t / 30 * math.pi / 2), 58 - 52 * math.cos(t / 30 * math.pi / 2) ** 0.75)
                 for t in range(31)]
        sp.put(s.line(outer, width=4.2), RAMPS["steel"][3] if leg < 0 else RAMPS["steel"][2])
        sp.put(s.line(outer, width=1.0), RAMPS["steel"][4] if leg < 0 else RAMPS["steel"][1])
    sp.fill(s.rect(-1, 57, W + 1, 61), "leaf", mode="flat", outline=False, texture=0.3, seed=5)
    water(sp, 61, H, ["7a6a52", "9b8a6a", "d8c391"], seed=6)
    # A paddle steamer on the Mississippi.
    hull = s.rect(16, 66, 40, 70, r=1)
    sp.fill(hull, "white", mode="flat")
    sp.fill(s.rect(19, 62, 36, 66), "cream", mode="flat")
    sp.fill(s.rect(24, 56, 26, 62) | s.rect(29, 56, 31, 62), "black", mode="flat")
    sp.put(s.rect(16, 69, 40, 70), RAMPS["red"][2])
    return sp


def oklahoma_city():
    sp = card()
    s = sp.s
    sky(sp, ["6aaee0", "8cc3e8", "b5d8ef", "e4eef0"], 0, 52)
    cloud(sp, 30, 14, 1.3)
    cloud(sp, 92, 20, 1.0)
    # Rolling wheat to the horizon, in strips.
    sp.fill(s.rect(-1, 50, W + 1, H + 1), "gold", mode="flat", outline=False, texture=0.45, seed=7)
    for y in range(54, H, 5):
        wave = [(x, y + math.sin(x * 0.15 + y) * 0.8) for x in range(0, W + 1, 2)]
        sp.put(s.line(wave), RAMPS["gold"][1])
    stamp(sp, windmill(), 34, 62)
    stamp(sp, pumpjack(), 92, 70)
    # The state capitol's dome far off.
    sp.fill(s.rect(62, 42, 74, 51), "cream", mode="vcyl", radius=2)
    sp.fill(s.ellipse(68, 42, 4.5, 4), "cream")
    return sp


def amarillo():
    sp = card()
    s = sp.s
    sky(sp, ["4f9ad8", "79b4e2", "a7cfec", "d8e9f0"], 0, 56)
    cloud(sp, 100, 12, 1.0)
    sp.fill(s.rect(-1, 54, W + 1, H + 1), "gold", mode="flat", outline=False, texture=0.5, seed=8)
    sp.fill(s.rect(-1, 54, W + 1, 58), "orange", mode="flat", outline=False, texture=0.4, seed=9)
    # Cadillac Ranch: old cars buried nose-down in a row, painted every colour.
    colors = ["red", "cyan", "pink", "gold", "green", "purple", "blue"]
    for i in range(7):
        x = 10 + i * 16
        tilt = 0.32
        body = s.poly([(x, 70), (x + 5, 70), (x + 11, 70 - 26 * (1 - tilt)), (x + 6, 70 - 28 * (1 - tilt))])
        sp.fill(body, colors[i], mode="vcyl", texture=0.6, clump=1.5, seed=20 + i)
        fin = s.poly([(x + 8, 70 - 26 * (1 - tilt)), (x + 13, 70 - 31 * (1 - tilt)), (x + 11, 70 - 24 * (1 - tilt))])
        sp.fill(fin, colors[(i + 3) % len(colors)], mode="flat")
        sp.put(s.ellipse(x + 3, 70.5, 5, 1.4) & ~sp.filled, "2a1d36", alpha=0.25)
    return sp


def albuquerque():
    sp = card()
    s = sp.s
    sky(sp, ["8a8fd6", "c19ad6", "f0a8c0", "ffd0b0"], 0, 52)
    # The Sandia Mountains, pink at sunset.
    ridge = [(-1, 52), (8, 40), (18, 36), (30, 26), (42, 24), (56, 30), (70, 28), (84, 36), (100, 38), (116, 46),
             (129, 48), (129, 60), (-1, 60)]
    sp.fill(s.poly(ridge), "pink", mode="flat", texture=0.5, seed=10, outline=False)
    sp.put(s.poly(ridge) & s.below(44), RAMPS["purple"][2])
    # Hot-air balloons.
    for cx, cy, r, ramp, stripe in ((30, 14, 7, "red", "gold"), (74, 10, 5, "cyan", "white"),
                                     (104, 20, 6, "gold", "purple")):
        globe = s.ellipse(cx, cy, r, r * 1.15) | s.poly([(cx - r * 0.8, cy + r * 0.5), (cx + r * 0.8, cy + r * 0.5),
                                                          (cx + 1.5, cy + r * 1.6), (cx - 1.5, cy + r * 1.6)])
        sp.fill(globe, ramp)
        sp.put(globe & s.rect(cx - r * 0.3, cy - r * 2, cx + r * 0.3, cy + r * 2) & ~edge(globe), RAMPS[stripe][3])
        sp.put(s.line([(cx - 1.5, cy + r * 1.6), (cx - 1.2, cy + r * 1.6 + 3)]) |
               s.line([(cx + 1.5, cy + r * 1.6), (cx + 1.2, cy + r * 1.6 + 3)]), OUTLINE)
        sp.fill(s.rect(cx - 1.6, cy + r * 1.6 + 3, cx + 1.6, cy + r * 1.6 + 5.5), "wood", mode="flat")
    # Desert and adobe houses.
    sp.fill(s.rect(-1, 58, W + 1, H + 1), "orange", mode="flat", outline=False, texture=0.45, seed=11)
    for x0, y0, x1 in ((50, 60, 70), (72, 63, 86), (20, 66, 34)):
        sp.fill(s.rect(x0, y0, x1, y0 + 9, r=1), "cream", mode="flat")
        sp.put(s.rect(x0 + 3, y0 + 3, x0 + 5, y0 + 6), RAMPS["brown"][1])
        for vx in range(int(x0) + 2, int(x1) - 1, 4):
            sp.px([(vx, y0 + 1)], RAMPS["wood"][1])
    stamp(sp, saguaro(), 112, 76)
    return sp


def flagstaff():
    sp = card()
    s = sp.s
    sky(sp, ["4f8fd6", "77ace2", "a3c8ec", "d6e6f2"], 0, 50)
    # The San Francisco Peaks with snow on top.
    peaks = [(-1, 50), (20, 30), (34, 22), (44, 14), (54, 18), (64, 12), (78, 24), (96, 30), (129, 44), (129, 56),
             (-1, 56)]
    sp.fill(s.poly(peaks), "purple", mode="flat", texture=0.35, seed=12, outline=False)
    snow = s.poly([(30, 25), (44, 14), (54, 18), (64, 12), (76, 23), (68, 22), (62, 26), (54, 22), (46, 27),
                   (38, 24)])
    sp.put(snow & s.poly(peaks), "f4f8ff")
    sp.fill(s.rect(-1, 56, W + 1, H + 1), "leaf", mode="flat", outline=False, texture=0.4, seed=13)
    # A ponderosa pine forest.
    rng = np.random.RandomState(14)
    for i, x in enumerate(sorted(rng.uniform(2, 126, 14))):
        pine(sp, x, 62 + rng.uniform(0, 14), 16 + rng.uniform(0, 10), seed=30 + i)
    return sp


def santa_monica():
    sp = card()
    s = sp.s
    sky(sp, ["e9795c", "f39a68", "f8bf7c", "fbdc9c"], 0, 50)
    sun(sp, 92, 46, 8, "fff1c8", "ffb878")
    water(sp, 48, H, ["2f6f9a", "4b8fb8", "f8c890"], seed=15)
    # The pier, with the Ferris wheel.
    deck = s.rect(-1, 54, 84, 58)
    sp.fill(deck, "wood", mode="hcyl")
    for x in range(2, 84, 6):
        sp.fill(s.rect(x, 58, x + 1.5, 70), "wood", mode="flat")
    wheel_c, wheel_r = (30, 32), 18
    sp.put(s.circle(*wheel_c, wheel_r) & ~s.circle(*wheel_c, wheel_r - 1.6), RAMPS["red"][2])
    for k in range(12):
        a = k * math.pi / 6
        sp.put(s.line([wheel_c, (wheel_c[0] + math.cos(a) * wheel_r, wheel_c[1] + math.sin(a) * wheel_r)]),
               RAMPS["white"][3])
        car_at = (wheel_c[0] + math.cos(a) * wheel_r, wheel_c[1] + math.sin(a) * wheel_r + 1.5)
        sp.fill(s.rect(car_at[0] - 1.5, car_at[1] - 1, car_at[0] + 1.5, car_at[1] + 1.5), ["gold", "cyan", "pink"][k % 3],
                mode="flat", outline=False)
    sp.put(s.line([wheel_c, (wheel_c[0] - 8, 54)], width=1.5) | s.line([wheel_c, (wheel_c[0] + 8, 54)], width=1.5),
           RAMPS["white"][2])
    sp.fill(s.circle(*wheel_c, 2), "gold")
    # The roller coaster's hump and the end-of-the-trail sign.
    track = [(52 + x, 54 - 9 * math.sin(x / 26 * math.pi)) for x in range(0, 27)]
    sp.put(s.line(track, width=1.5), RAMPS["gold"][3])
    stamp(sp, sign66(), 72, 55)
    stamp(sp, palm(), 112, H)
    stamp(sp, palm(), 124, H + 4)
    return sp


# --- The Pacific Coast Highway ----------------------------------------------------

def big_sur():
    sp = card()
    s = sp.s
    sky(sp, ["86bde6", "a6d0ee", "c8e2f2", "e8f1f2"], 0, 44)
    cloud(sp, 100, 10, 1.0)
    water(sp, 44, H, ["2b6c9c", "3f86b8", "c9e6f2"], seed=21)
    # Green cliffs on both sides of the canyon.
    left = s.poly([(-1, 30), (14, 28), (30, 34), (38, 46), (36, H + 1), (-1, H + 1)])
    right = s.poly([(84, 46), (92, 32), (108, 26), (129, 24), (129, H + 1), (82, H + 1)])
    sp.fill(left | right, "leaf", mode="flat", texture=0.45, seed=22)
    sp.fill((left | right) & s.below(42), "brown", mode="flat", texture=0.4, seed=23, outline=False)
    # Surf at the cliffs' feet.
    sp.put(s.rect(30, 66, 90, 68) & ~(left | right), "ffffff")
    # Bixby Creek Bridge: a deck on columns over a big concrete arch.
    deck_y = 32
    sp.fill(s.rect(10, deck_y, 118, deck_y + 3), "cream", mode="hcyl")
    arch = [(36 + i, deck_y + 4 + 26 * (1 - math.sin(i / 56 * math.pi))) for i in range(0, 57)]
    sp.put(s.line(arch, width=3.0), RAMPS["cream"][2])
    sp.put(s.line(arch, width=1.0), RAMPS["cream"][3])
    for x in range(14, 116, 7):
        under = deck_y + 4 + (26 * (1 - math.sin((x - 36) / 56 * math.pi)) if 36 <= x <= 92 else 30)
        sp.put(s.rect(x, deck_y + 3, x + 1.6, min(under, 62)), RAMPS["cream"][1])
    stamp(sp, sign101(), 118, deck_y)
    return sp


def san_francisco():
    sp = card()
    s = sp.s
    sky(sp, ["9db4cc", "b8c8d8", "d3dce4", "e6e9ec"], 0, 50)
    # Hills over the water, the city on the far side.
    for i, x in enumerate(range(96, 128, 5)):
        building(sp, x, 44 - (i % 3) * 3, x + 4, 52, "white", windows="9db4cc", seed=40 + i, lit=0.3)
    water(sp, 50, H, ["2e5f86", "45789f", "b8d4e6"], seed=25)
    orange = "e8492a"
    deck = 40
    # The towers, the cables and the deck.
    for tx in (24, 78):
        sp.fill(s.rect(tx - 3, 6, tx - 1, deck + 22) | s.rect(tx + 1, 6, tx + 3, deck + 22), "red", mode="vcyl")
        for y in (10, 20, 30):
            sp.put(s.rect(tx - 3, y, tx + 3, y + 1.5), RAMPS["red"][1])
    cable = [(x, 8 + 0.0105 * (x - 51) ** 2) if 24 <= x <= 78 else (x, 8 + abs(x - (24 if x < 24 else 78)) * 1.0)
             for x in range(-2, 131)]
    sp.put(s.line(cable, width=1.2), orange)
    for x in range(2, 128, 4):
        top = [p[1] for p in cable if p[0] == x][0]
        if top < deck:
            sp.put(s.rect(x, top, x + 0.7, deck), RAMPS["red"][3])
    sp.fill(s.rect(-1, deck, W + 1, deck + 3), "red", mode="hcyl")
    # Fog rolling in under the deck.
    for cx in (10, 40, 70, 100):
        cloud(sp, cx, deck + 9, 1.6, "f2f4f6", "dde3ea")
    return sp


def eureka():
    sp = card()
    s = sp.s
    sky(sp, ["9fc4b2", "c2dcc6", "e0ecd4"], 0, H)
    # Sunbeams through the trees.
    for x0 in (40, 66, 92):
        sp.put(s.poly([(x0, 0), (x0 + 10, 0), (x0 - 4, H), (x0 - 16, H)]), "fff6c8", alpha=0.35)
    # Giant redwood trunks, the nearest widest.
    for x, w, ramp in ((6, 8, "brown"), (30, 14, "brown"), (70, 10, "brown"), (100, 20, "brown"), (52, 5, "wood"),
                       (88, 4, "wood")):
        trunk = s.poly([(x, -1), (x + w, -1), (x + w + w * 0.15, H + 1), (x - w * 0.15, H + 1)])
        sp.fill(trunk, ramp, mode="vcyl", texture=0.55, clump=0.8, seed=x)
    sp.fill(s.rect(-1, 68, W + 1, H + 1), "leaf", mode="flat", outline=False, texture=0.4, seed=26)
    for x in (16, 46, 62, 84, 120):
        stamp(sp, fern(), x, 74)
    # The road between the trees.
    sp.fill(s.poly([(48, H + 1), (58, 66), (64, 66), (82, H + 1)]), "steel", mode="flat")
    sp.put(s.line([(63, 72), (64.5, 80)]), RAMPS["gold"][3])
    return sp


def cannon_beach():
    sp = card()
    s = sp.s
    sky(sp, ["c7cfdc", "e2c9c2", "f4d2b0", "f9e3c0"], 0, 48)
    sun(sp, 28, 42, 6, "fff3d6", "f9cf9c")
    water(sp, 46, 60, ["5a7c99", "7a9ab4", "f4d9b8"], seed=27)
    # Wet sand that mirrors the sky, then dry sand.
    sp.fill(s.rect(-1, 60, W + 1, H + 1), "cream", mode="flat", outline=False, texture=0.35, seed=28)
    sp.put(s.rect(-1, 60, W + 1, 63), "e7d7c0")
    # Haystack Rock and the needles beside it.
    rock = s.poly([(62, 64), (66, 40), (72, 26), (80, 22), (88, 30), (94, 44), (98, 64)])
    sp.fill(rock, "black", mode="flat", texture=0.4, seed=29)
    sp.fill(rock & s.above(32), "leaf", mode="flat", outline=False, texture=0.5, seed=30)
    sp.fill(s.poly([(102, 62), (104, 50), (107, 47), (110, 62)]), "black", mode="flat")
    sp.put(s.ellipse(80, 64.5, 22, 1.6), RAMPS["black"][1], alpha=0.35)
    # Puffins flying home to the rock, with orange beaks.
    for x, y in ((44, 18), (53, 12), (60, 20)):
        sp.put(s.line([(x - 3, y - 1.5), (x, y)]) | s.line([(x, y), (x + 3, y - 1.5)]), RAMPS["black"][1])
        sp.px([(x, y)], RAMPS["black"][0])
        sp.px([(x + 1, y)], RAMPS["orange"][3])
    stamp(sp, fir(), 10, 62)
    stamp(sp, fir(), 120, 64)
    return sp


def seattle():
    sp = card()
    s = sp.s
    sky(sp, ["7fb2de", "9cc5e6", "bcd8ee", "dceaf2"], 0, 52)
    # Mount Rainier, snowy, far away.
    mountain = s.poly([(52, 50), (76, 22), (84, 20), (90, 24), (118, 50)])
    sp.fill(mountain, "steel", mode="flat", outline=False)
    sp.put(mountain & s.above(34), "f4f8ff")
    # The skyline.
    for i, (x0, top, x1) in enumerate([(4, 38, 12), (12, 32, 20), (21, 28, 28), (29, 36, 37), (90, 34, 98),
                                       (99, 30, 106), (107, 38, 116), (116, 42, 126)]):
        building(sp, x0, top, x1, 58, "navy" if i % 2 else "steel", seed=50 + i, lit=0.25)
    # The Space Needle.
    sp.fill(s.poly([(50, 58), (54, 26), (56, 26), (60, 58)]) & ~s.poly([(53.5, 58), (55, 32), (56.5, 58)]),
            "white", mode="flat")
    sp.fill(s.ellipse(55, 23, 9, 2.6), "white", mode="hcyl")
    sp.fill(s.rect(50, 20, 60, 23, r=1), "gold", mode="hcyl")
    sp.put(s.rect(54.5, 8, 55.5, 20), OUTLINE)
    sp.fill(s.ellipse(55, 32, 3.5, 1), "white", mode="flat")
    water(sp, 58, H, ["2e5878", "416f92", "b8d2e4"], seed=31)
    # A ferry crossing the Sound.
    sp.fill(s.rect(70, 64, 100, 69, r=1), "white", mode="flat")
    sp.fill(s.rect(76, 60, 94, 64), "white", mode="flat")
    sp.put(s.rect(70, 67, 100, 68), RAMPS["green"][2])
    sp.fill(s.rect(83, 56, 86, 60), "green", mode="flat")
    return sp


def itasca():
    """The Mississippi's source: a little stream over stepping stones, out of the lake."""
    sp = card()
    s = sp.s
    sky(sp, ["8fc3e8", "a9d2ee", "c8e2f2", "e2f0f4"], 0, 40)
    cloud(sp, 30, 10, 1.0)
    cloud(sp, 100, 14, 0.7)
    # The far shore of pines, then the lake.
    for i, x in enumerate(range(-2, 132, 6)):
        pine(sp, x, 40, 14 + (i * 5) % 7, seed=60 + i)
    water(sp, 40, 52, ["3e7bb0", "5e98c8", "b8dcf0"], seed=61)
    ground(sp, 52, "leaf", seed=62)
    # The stream winding towards us, and its stepping stones.
    stream = s.poly([(54, 52), (74, 52), (80, 60), (92, H + 1), (56, H + 1), (60, 62)])
    sp.put(stream, "6a9fcf")
    sp.put(stream & s.rect(0, 52, W, 53.5), "b8dcf0")
    for x, y, r in ((62, 56, 2.6), (70, 61, 3), (64, 67, 3.2), (76, 72, 3.4), (68, 77, 3.4)):
        sp.fill(s.ellipse(x, y, r, r * 0.55), "steel", radius=2, bias=0.1)
    # The post that marks the spot.
    sp.fill(s.rect(36, 56, 50, 65, r=1), "wood", mode="flat")
    sp.put(s.rect(38, 59, 48, 60) | s.rect(38, 62, 46, 63), RAMPS["cream"][3])
    sp.fill(s.rect(42, 65, 44, 72), "wood", mode="vcyl")
    stamp(sp, birch(), 14, 72)
    stamp(sp, fir(), 112, 74)
    return sp


def minneapolis():
    """The Stone Arch Bridge and St. Anthony Falls, with the city behind."""
    sp = card()
    s = sp.s
    sky(sp, ["f2b27a", "f6c996", "f7dcb2", "f4e8cc"], 0, 46)
    sun(sp, 26, 30, 6)
    for i, (x0, top, x1) in enumerate([(56, 22, 64), (64, 14, 72), (73, 26, 80), (82, 18, 90), (92, 28, 100),
                                       (101, 22, 108), (110, 30, 118)]):
        building(sp, x0, top, x1, 46, "navy" if i % 2 else "steel", windows="ffe2a0", seed=70 + i, lit=0.3)
    water(sp, 46, H, ["3b6f9c", "4f86b4", "a8cde6"], seed=71)
    # The falls: a step of white water across the river.
    sp.put(s.rect(-1, 50, W + 1, 54), "eaf4fb")
    for x in range(0, W, 3):
        sp.put(s.rect(x, 54, x + 1.5, 57), "c8e0f0")
    # The bridge: a long curve of stone arches.
    deck = 40
    sp.fill(s.rect(-1, deck, W + 1, deck + 4), "cream", mode="hcyl")
    for x in range(4, W, 18):
        pier = s.rect(x, deck + 4, x + 18, 62) & ~s.ellipse(x + 9, 62, 7, 13)
        sp.fill(pier, "cream", mode="flat", texture=0.3, seed=x)
    sp.put(s.rect(-1, deck - 1, W + 1, deck), RAMPS["cream"][1])
    return sp


def hannibal():
    """Tom Sawyer's fence, half whitewashed, and a riverboat on the Mississippi."""
    sp = card()
    s = sp.s
    sky(sp, ["9cc8ea", "b6d8ef", "d2e7f2", "ecf4f2"], 0, 44)
    cloud(sp, 90, 12, 1.2)
    # The far bank and the river.
    sp.fill(s.poly([(-1, 40), (30, 34), (70, 38), (110, 32), (W + 1, 36), (W + 1, 44), (-1, 44)]), "leaf",
            mode="flat", outline=False, texture=0.4, seed=80)
    water(sp, 44, 56, ["7d6c50", "998764", "d6c08e"], seed=81)
    # The paddle steamer, its red wheel at the back and two tall stacks.
    sp.fill(s.rect(70, 48, 108, 52, r=1), "white", mode="flat")
    sp.fill(s.rect(74, 43, 102, 48), "white", mode="flat")
    sp.fill(s.rect(78, 39, 96, 43), "white", mode="flat")
    sp.fill(s.rect(82, 26, 84.5, 39) | s.rect(88, 26, 90.5, 39), "black", mode="flat")
    paddle = s.circle(66, 47, 4.5) & ~s.circle(66, 47, 3.3)
    for i in range(4):
        a = i * math.pi / 4
        paddle |= s.line([(66 - 4 * math.cos(a), 47 - 4 * math.sin(a)), (66 + 4 * math.cos(a), 47 + 4 * math.sin(a))])
    sp.put(paddle, RAMPS["red"][2])
    sp.put(s.rect(70, 51, 108, 52), RAMPS["red"][2])
    cloud(sp, 80, 22, 0.5, "e6e6ea", "c8c8d0")
    # The grassy yard and the fence: whitewashed on the left, bare wood on the right.
    ground(sp, 56, "green", seed=82)
    for i, x in enumerate(range(4, 124, 6)):
        plank = s.poly([(x, 74), (x, 60), (x + 2.5, 57), (x + 5, 60), (x + 5, 74)])
        sp.fill(plank, "white" if i < 11 else "wood", mode="flat")
    sp.fill(s.rect(0, 63, W, 64.5) | s.rect(0, 70, W, 71.5), "wood", mode="flat", outline=False)
    sp.put(s.rect(0, 63, 66, 64.5) | s.rect(0, 70, 66, 71.5), RAMPS["white"][2])
    # The bucket and brush.
    sp.fill(s.rect(70, 72, 77, 78, r=1), "steel", mode="vcyl")
    sp.put(s.rect(70, 72, 77, 73.5), "ffffff")
    sp.put(s.line([(76, 72), (82, 64)], width=1.2), RAMPS["wood"][2])
    return sp


def memphis():
    """Beale Street at night: neon signs, a guitar and a blues club."""
    sp = card()
    s = sp.s
    sky(sp, ["1c1838", "2a2550", "3d3368", "54407a"], 0, 50)
    for x, y in ((10, 6), (30, 12), (52, 4), (80, 9), (104, 5), (120, 14)):
        sp.px([(x, y)], "fff6c8")
    # The street of brick buildings with lit windows.
    for i, (x0, top, x1) in enumerate([(-2, 22, 26), (26, 16, 52), (52, 26, 76), (76, 18, 102), (102, 24, 130)]):
        building(sp, x0, top, x1, 66, "brown" if i % 2 else "red", windows="ffd27a", seed=90 + i, lit=0.2)
    sp.fill(s.rect(-1, 66, W + 1, H + 1), "black", mode="flat", outline=False, texture=0.3, seed=91)
    sp.put(s.rect(-1, 66, W + 1, 67), RAMPS["black"][3])
    # Neon: the street sign, a glowing guitar and a club's lights.
    sp.fill(s.rect(30, 26, 48, 33, r=1), "black", mode="flat")
    sp.put(edge(s.rect(30, 26, 48, 33, r=1)), "4ef0ff")
    sp.put(s.rect(33, 29, 45, 30), "ff7ad9")
    body = s.circle(88, 42, 5) | s.circle(88, 35, 3.6)
    sp.put(s.circle(88, 39, 9), "ff7ad9", alpha=0.25)
    sp.put(edge(body), "ff7ad9")
    sp.put(s.rect(87.4, 20, 88.6, 33), "ffd84a")
    sp.put(s.rect(86, 19, 90, 22), "ffd84a")
    for x in range(56, 74, 3):
        sp.px([(x, 34)], "ffd84a" if x % 2 else "4ef0ff")
    # Reflections on the wet street.
    sp.put(s.rect(86, 68, 90, 70) | s.rect(87, 72, 89, 74), "ff7ad9", alpha=0.5)
    sp.put(s.rect(34, 69, 44, 70), "4ef0ff", alpha=0.5)
    return sp


def new_orleans():
    """The French Quarter: iron balconies, ferns and a jazz trumpet."""
    sp = card()
    s = sp.s
    sky(sp, ["7fb6e0", "9ccbea", "bfe0f2", "e4f1f4"], 0, 40)
    cloud(sp, 104, 10, 0.9)
    # Townhouses in bright colours.
    for i, (x0, x1, ramp) in enumerate([(-2, 30, "pink"), (30, 64, "gold"), (64, 98, "cyan"), (98, 130, "orange")]):
        sp.fill(s.rect(x0, 8 + (i % 2) * 4, x1, 74), ramp, mode="flat", texture=0.15, seed=100 + i)
        for x in range(x0 + 5, x1 - 4, 9):
            for y in (20, 50):
                sp.fill(s.rect(x, y, x + 5, y + 11, r=1), "navy", mode="flat")
                sp.put(s.rect(x - 1, y - 1.5, x + 6, y), "ffffff")
    # Two storeys of wrought-iron balconies.
    for y in (34, 64):
        sp.put(s.rect(-1, y, W + 1, y + 1.2), RAMPS["black"][1])
        for x in range(0, W, 3):
            sp.put(s.rect(x, y - 6, x + 0.8, y), RAMPS["black"][1])
        for x in range(1, W, 6):
            sp.put(s.circle(x + 1.5, y - 3, 1.4) & ~s.circle(x + 1.5, y - 3, 0.6), RAMPS["black"][1])
    # Hanging ferns.
    for x in (12, 48, 82, 116):
        sp.fill(s.ellipse(x, 37.5, 4, 2.4), "leaf", mode="flat", texture=0.4, seed=x)
    sp.fill(s.rect(-1, 74, W + 1, H + 1), "steel", mode="flat", outline=False, texture=0.3, seed=105)
    # A trumpet, and the notes it's playing.
    sp.fill(s.poly([(40, 70), (62, 66), (66, 62), (67, 73), (62, 70)]), "gold", radius=2)
    sp.fill(s.rect(46, 66, 50, 70), "gold", mode="flat")
    for x, y in ((72, 52), (80, 46), (88, 54)):
        sp.put(s.ellipse(x, y, 1.8, 1.3) | s.rect(x + 1, y - 6, x + 2, y), "ffffff")
    return sp


POSTCARDS = {
    "chicago": chicago, "st_louis": st_louis, "okc": oklahoma_city, "amarillo": amarillo,
    "albuquerque": albuquerque, "flagstaff": flagstaff, "santa_monica": santa_monica,
    "big_sur": big_sur, "san_francisco": san_francisco, "eureka": eureka, "cannon_beach": cannon_beach,
    "seattle": seattle, "itasca": itasca, "minneapolis": minneapolis, "hannibal": hannibal, "memphis": memphis,
    "new_orleans": new_orleans,
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, draw in POSTCARDS.items():
        draw().save_flat(os.path.join(OUT, name + ".png"))
    print("Wrote %d postcards to %s" % (len(POSTCARDS), os.path.normpath(OUT)))


if __name__ == "__main__":
    main()
