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

from make_sprites import umbrella as umbrella_art
from make_sprites import birch, cypress, fern, fir, lighthouse, palm, pumpjack, saguaro, sign66, sign101, windmill
from make_sprites import covered_wagon, pronghorn, sage
from make_sprites import bison, geyser, goat, moose
from make_sprites import glider, liveoak, seaoats, shrimpboat
from make_sprites import barn, lh_marker, silo, touring
from make_sprites import cache, caribou, fireweed, grizzly, pipeline, sheep, signposts, spruce
from make_sprites import bamboo, banana, eucalyptus, fruit_stand, taro
from make_sprites import elk
from make_sprites import joshua, halfdome, ponderosa, tufa
from make_sprites import cow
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


def boston():
    """Boston Harbor: brick and glass behind the water, and an old tall ship."""
    sp = card()
    s = sp.s
    sky(sp, ["86b8e2", "a6cdec", "c6e0f2", "e4f0f4"], 0, 48)
    cloud(sp, 22, 12, 0.9)
    for i, (x0, top, x1) in enumerate([(2, 26, 12), (12, 18, 22), (40, 22, 50), (50, 12, 60), (60, 28, 70),
                                       (86, 20, 96), (96, 30, 106), (108, 24, 118), (118, 32, 128)]):
        building(sp, x0, top, x1, 50, "cyan" if i % 3 == 1 else "steel", windows="eaf6ff", seed=110 + i, lit=0.2)
    # Old brick buildings on the wharf, one with a white steeple.
    for i, x0 in enumerate(range(20, 90, 12)):
        sp.fill(s.rect(x0, 36 + (i % 2) * 3, x0 + 12, 52), "red", mode="flat", texture=0.25, seed=120 + i)
        for wx in range(x0 + 2, x0 + 11, 3):
            sp.put(s.rect(wx, 42, wx + 1.5, 44) | s.rect(wx, 47, wx + 1.5, 49), "f3ead8")
    sp.fill(s.rect(76, 26, 80, 36), "white", mode="vcyl")
    sp.fill(s.poly([(75.5, 26.5), (78, 18), (80.5, 26.5)]), "white", mode="vcyl")
    water(sp, 52, H, ["2c5d86", "3f76a2", "a8cbe4"], seed=121)
    # The tall ship: black hull, three masts and furled sails.
    sp.fill(s.poly([(14, 62), (56, 62), (52, 70), (18, 70)]), "black", mode="flat")
    sp.put(s.rect(15, 64, 55, 65), RAMPS["white"][3])
    for x, top in ((24, 34), (35, 30), (46, 36)):
        sp.put(s.rect(x, top, x + 1, 62), RAMPS["wood"][1])
        for y in range(top + 4, 60, 7):
            sp.fill(s.rect(x - 6, y, x + 7, y + 2, r=1), "cream", mode="flat")
    sp.put(s.line([(56, 62), (64, 52)]), RAMPS["wood"][1])
    return sp


def buffalo():
    """Niagara Falls: a curve of white water, mist and a rainbow."""
    sp = card()
    s = sp.s
    sky(sp, ["8fc0e6", "abd2ee", "cde4f2", "e8f2f6"], 0, 40)
    # The far bank of trees.
    sp.fill(s.rect(-1, 26, W + 1, 34), "leaf", mode="flat", outline=False, texture=0.5, seed=130)
    # The horseshoe of falling water.
    falls = s.poly([(-1, 34), (40, 30), (70, 33), (100, 30), (W + 1, 34), (W + 1, 58), (-1, 58)])
    sp.put(falls, "e8f4fb")
    for x in range(0, W, 2):
        sp.put(s.rect(x, 34, x + 0.8, 56), "c6e2f2" if x % 4 else "f8fcff")
    sp.put(s.rect(-1, 30, W + 1, 34) & falls, "6aa7d4")
    # Mist at the bottom, and a rainbow in it.
    for i, color in enumerate(["e8584a", "f2a33a", "f2d94a", "6cc070", "4a8fe0", "8a5ac8"]):
        r = 40 - i * 1.6
        sp.put(s.circle(86, 70, r) & ~s.circle(86, 70, r - 1.6) & s.above(58), color, alpha=0.45)
    for cx in (10, 34, 58, 82, 106, 126):
        cloud(sp, cx, 58, 1.4, "f6fafd", "e2eef6")
    water(sp, 62, H, ["3e7aa6", "5b93bc", "c9e2f0"], seed=131)
    # A little tour boat in blue rain ponchos.
    sp.fill(s.rect(30, 68, 54, 73, r=1), "white", mode="flat")
    sp.fill(s.rect(34, 64, 50, 68), "white", mode="flat")
    sp.px([(36, 63), (39, 63), (42, 63), (45, 63), (48, 63)], RAMPS["blue"][3])
    return sp


def mitchell():
    """The Corn Palace: domes and towers on a hall covered in corn murals."""
    sp = card()
    s = sp.s
    sky(sp, ["5a9fe0", "7cb6ea", "a2ccf0", "cfe4f4"], 0, 60)
    cloud(sp, 104, 12, 1.0)
    hall = s.rect(14, 36, 114, 66)
    sp.fill(hall, "gold", mode="flat", texture=0.35, clump=1.0, seed=140)
    # Murals in corn of every colour.
    for i, (x0, ramp) in enumerate([(20, "red"), (44, "brown"), (68, "green"), (92, "orange")]):
        sp.fill(s.rect(x0, 42, x0 + 16, 56, r=1), ramp, mode="flat", texture=0.3, seed=141 + i)
        sp.put(s.circle(x0 + 8, 49, 3.5), RAMPS["cream"][3])
    for x in range(16, 113, 4):
        sp.put(s.rect(x, 36, x + 2, 38), RAMPS["red"][2])
    # The onion domes on their towers.
    for cx, top in ((14, 18), (40, 24), (64, 14), (88, 24), (114, 18)):
        sp.fill(s.rect(cx - 4, top + 8, cx + 4, 40), "cream", mode="vcyl")
        dome = s.ellipse(cx, top + 6, 5.5, 5) | s.poly([(cx - 3, top + 3), (cx, top - 3), (cx + 3, top + 3)])
        sp.fill(dome, "red" if cx % 2 else "gold", mode="hcyl")
        sp.put(s.rect(cx - 0.5, top - 6, cx + 0.5, top - 2), OUTLINE)
    sp.fill(s.rect(56, 54, 72, 66, r=2), "brown", mode="vcyl")
    sp.fill(s.rect(-1, 66, W + 1, H + 1), "steel", mode="flat", outline=False, texture=0.25, seed=145)
    return sp


def rapid_city():
    """Mount Rushmore: four faces carved in the granite above the pines."""
    sp = card()
    s = sp.s
    sky(sp, ["6aa6e0", "8ebdea", "b2d3f0", "d8e8f4"], 0, 60)
    cloud(sp, 20, 10, 0.9)
    cliff = s.poly([(-1, 70), (6, 30), (20, 18), (40, 10), (70, 8), (96, 14), (114, 26), (W + 1, 40), (W + 1, 70)])
    sp.fill(cliff, "steel", mode="flat", texture=0.35, clump=1.2, seed=150)
    # Four faces, each a little different.
    for i, (cx, cy, w) in enumerate(((30, 34, 9), (52, 30, 10), (74, 34, 9), (96, 40, 8))):
        face = s.ellipse(cx, cy, w, w * 1.45)
        sp.fill(face, "white", mode="vcyl", texture=0.15, seed=151 + i)
        brow = cy - w * 0.35
        sp.put(s.rect(cx - w * 0.65, brow, cx - w * 0.15, brow + 2) | s.rect(cx + w * 0.15, brow, cx + w * 0.65, brow + 2),
               RAMPS["steel"][1])
        sp.put(s.poly([(cx, brow + 2), (cx + 1.8, cy + w * 0.35), (cx - 1.2, cy + w * 0.35)]), RAMPS["steel"][2])
        sp.put(s.rect(cx - w * 0.4, cy + w * 0.7, cx + w * 0.4, cy + w * 0.8), RAMPS["steel"][1])
    # The rubble slope and the Black Hills pines.
    sp.fill(s.poly([(-1, 62), (40, 56), (90, 58), (W + 1, 54), (W + 1, H + 1), (-1, H + 1)]), "cream", mode="flat",
            texture=0.4, seed=155)
    for i, x in enumerate(range(-2, 132, 7)):
        pine(sp, x, 82 - (i % 3) * 2, 16 + (i * 7) % 6, seed=156 + i)
    return sp


def missoula():
    """Big Sky country: mountains, a meadow and a river with a fly fisher."""
    sp = card()
    s = sp.s
    sky(sp, ["3f83d4", "5c98dc", "84b3e6", "b4d1ee", "dbe8f2"], 0, 52)
    cloud(sp, 30, 14, 1.3)
    cloud(sp, 92, 8, 1.0)
    far = s.poly([(-1, 44), (14, 30), (28, 38), (46, 22), (62, 34), (80, 20), (98, 32), (116, 24), (W + 1, 34),
                  (W + 1, 52), (-1, 52)])
    sp.fill(far, "blue", mode="flat", outline=False, bias=0.1)
    sp.put(far & s.above(28), "f2f6fc")
    near = s.poly([(-1, 50), (20, 42), (40, 48), (70, 40), (100, 46), (W + 1, 42), (W + 1, 56), (-1, 56)])
    sp.fill(near, "green", mode="flat", outline=False, texture=0.4, seed=160)
    for i, x in enumerate(range(4, 128, 9)):
        pine(sp, x, 54 - (i % 2) * 2, 10, seed=161 + i)
    ground(sp, 56, "leaf", seed=162)
    river = s.poly([(30, 56), (58, 56), (76, 66), (110, H + 1), (40, H + 1), (44, 66)])
    sp.put(river, "5d97c9")
    for i in range(14):
        x = 46 + i * 4.5
        sp.put(s.rect(x, 60 + i * 1.3, x + 3, 61 + i * 1.3), "b8dcf0")
    # A fly fisher in the river, line curling out.
    sp.fill(s.rect(62, 62, 65, 70, r=1), "green", mode="flat")
    sp.fill(s.circle(63.5, 60.5, 1.6), "gold", radius=1)
    sp.put(s.line([(65, 63), (76, 52)]), RAMPS["wood"][2])
    line = [(76 + t, 52 - 4 * math.sin(t / 14 * math.pi)) for t in range(0, 22)]
    sp.put(s.line(line), "ffffff", alpha=0.7)
    return sp


def ridges(sp, top, colors, seed=0, step=10):
    """Rows of rounded blue ridges, fading with distance: the Blue Ridge haze."""
    s = sp.s
    rng = np.random.RandomState(seed)
    for i, color in enumerate(colors):
        base = top + i * step
        points = [(-1, H + 1)]
        for x in range(-4, W + 12, 8):
            points.append((x, base + rng.uniform(-4, 4) - 3 * math.sin((x + i * 30) / 22)))
        points.append((W + 1, H + 1))
        sp.put(s.poly(points), color)


def front_royal():
    """Skyline Drive at Mile 0: a stone overlook wall and ridge after blue ridge."""
    sp = card()
    s = sp.s
    sky(sp, ["9cc4e8", "b4d3ee", "cfe1f0", "e8eef2"], 0, 40)
    cloud(sp, 96, 12, 0.9)
    ridges(sp, 24, ["b5c7de", "98b0d2", "7a96c2", "5d7cae", "4a6a9c"], seed=170, step=8)
    sp.fill(s.rect(-1, 60, W + 1, H + 1), "leaf", mode="flat", outline=False, texture=0.4, seed=171)
    # The road curving along the ridge, and its low stone wall.
    road = s.poly([(-1, 70), (60, 64), (W + 1, 66), (W + 1, 74), (60, 72), (-1, 78)])
    sp.put(road, "6b6578")
    wall = s.poly([(-1, 66), (60, 60), (W + 1, 62), (W + 1, 66), (60, 64), (-1, 70)])
    sp.fill(wall, "steel", mode="flat", texture=0.6, clump=1.0, seed=172)
    for i, x in enumerate((8, 22, 106, 120)):
        sp.fill(s.circle(x, 58 - (i % 2) * 2, 6), "leaf" if i % 2 else "green", texture=0.4, seed=173 + i)
    return sp


def mabry_mill():
    """The old mill: a weathered wooden mill and its water wheel by the pond."""
    sp = card()
    s = sp.s
    sky(sp, ["8fbfe6", "acd0ee", "cbe1f2", "e6eff4"], 0, 44)
    cloud(sp, 24, 10, 1.0)
    ridges(sp, 28, ["a9bfdc", "8ba8cf"], seed=180, step=6)
    for i, x in enumerate(range(-4, 132, 10)):
        sp.fill(s.circle(x, 42 + (i % 3) * 2, 7), "green" if i % 2 else "leaf", texture=0.4, seed=181 + i)
    ground(sp, 46, "leaf", seed=182)
    # The mill: plank walls, a tin roof and the flume carrying water to the wheel.
    walls = s.rect(56, 34, 96, 58)
    sp.fill(walls, "wood", mode="flat", texture=0.3, seed=183)
    for x in range(58, 96, 3):
        sp.put(walls & s.rect(x, 0, x + 0.6, H), RAMPS["wood"][1])
    sp.fill(s.poly([(52, 36), (76, 24), (100, 36)]), "steel", mode="flat", texture=0.2, seed=184)
    sp.fill(s.rect(80, 44, 86, 52), "glass", mode="flat")
    sp.fill(s.rect(20, 30, 56, 33), "wood", mode="flat")
    for x in (24, 36, 48):
        sp.put(s.rect(x, 33, x + 1.2, 52), RAMPS["wood"][1])
    wheel = s.circle(48, 48, 11) & ~s.circle(48, 48, 8.5)
    sp.fill(wheel, "wood", mode="flat")
    for k in range(8):
        a = k * math.pi / 4
        sp.put(s.line([(48, 48), (48 + 10 * math.cos(a), 48 + 10 * math.sin(a))], 1.0), RAMPS["wood"][1])
    sp.put(s.rect(44, 33, 52, 38), "9fd0ee", alpha=0.8)
    water(sp, 60, H, ["3f7a8a", "5b98a6", "bfe0e6"], seed=185)
    return sp


def asheville():
    """Asheville: a grand old chateau with the mountains rolling away behind."""
    sp = card()
    s = sp.s
    sky(sp, ["f0b48a", "f4c99e", "f6dcb6", "f6ead0"], 0, 44)
    sun(sp, 100, 22, 5)
    ridges(sp, 30, ["b9a6c4", "9a8bb4", "7c74a2", "5f5e8e"], seed=190, step=7)
    # The chateau: stone walls, steep blue-grey roofs and a tower.
    sp.fill(s.rect(20, 44, 92, 64), "cream", mode="flat", texture=0.25, seed=191)
    sp.fill(s.poly([(18, 45), (30, 34), (82, 34), (94, 45)]), "navy", mode="flat", texture=0.2, seed=192)
    sp.fill(s.rect(40, 30, 50, 64), "cream", mode="vcyl")
    sp.fill(s.poly([(38.5, 31), (45, 18), (51.5, 31)]), "navy", mode="vcyl")
    for x in range(24, 90, 6):
        sp.fill(s.rect(x, 48, x + 3, 53), "glass", mode="flat")
        sp.fill(s.rect(x, 57, x + 3, 62), "glass", mode="flat")
    for x in (30, 62, 76):
        sp.fill(s.rect(x, 26, x + 3, 36), "steel", mode="flat")
    # The lawn and the long road in.
    ground(sp, 64, "leaf", seed=193)
    sp.put(s.poly([(52, 64), (60, 64), (80, H + 1), (40, H + 1)]), "d9cfae")
    for i, x in enumerate((6, 16, 104, 118)):
        sp.fill(s.circle(x, 62, 7), "green", texture=0.4, seed=194 + i)
    return sp


def trace_nashville():
    """Broadway at night: neon signs over the honky-tonks, and a guitar."""
    sp = card()
    s = sp.s
    sky(sp, ["1c1a3a", "2a2650", "3c3466", "5a4a7a"], 0, 40)
    for x, y in ((10, 6), (30, 12), (70, 4), (118, 10), (96, 18)):
        sp.px([(x, y)], "f4f0d8")
    building(sp, 76, 6, 92, 60, "navy", seed=200, lit=0.3)
    sp.fill(s.rect(80, 0, 84, 6) | s.rect(86, 0, 90, 6), "navy", mode="flat")
    neon = ["ff5fa2", "5fe0ff", "ffd84a", "8aff7a", "ff8a3c"]
    for i, (x0, top, x1) in enumerate([(-1, 28, 18), (18, 22, 38), (38, 30, 56), (56, 24, 76), (92, 26, 110),
                                       (110, 30, W + 1)]):
        sp.fill(s.rect(x0, top, x1, 66), "red" if i % 2 else "brown", mode="flat", texture=0.25, seed=201 + i)
        for wx in range(int(x0) + 3, int(x1) - 3, 5):
            sp.put(s.rect(wx, 52, wx + 3, 60), "ffd98a")
        color = neon[i % len(neon)]
        sign = s.rect(x0 + 3, top + 6, x1 - 3, top + 12, r=1)
        sp.put(sign, OUTLINE)
        sp.put(sign & ~edge(sign), color)
        sp.put(sign & s.rect(0, top + 8.6, W, top + 9.4), "ffffff", alpha=0.7)
    sp.fill(s.rect(-1, 66, W + 1, H + 1), "steel", mode="flat", outline=False, texture=0.2, seed=208)
    # A big guitar out front.
    body = s.circle(60, 72, 6) | s.circle(66, 68, 4.5)
    sp.fill(body, "gold", mode="flat")
    sp.put(s.circle(62, 71, 1.8), OUTLINE)
    sp.fill(s.poly([(68, 64), (82, 50), (84, 52), (70, 66)]), "wood", mode="flat")
    return sp


def trace_natchez():
    """Natchez: a white-columned mansion under live oaks hung with moss."""
    sp = card()
    s = sp.s
    sky(sp, ["8fc0e8", "aacfee", "c8e0f2", "e4eff4"], 0, 58)
    cloud(sp, 96, 10, 1.0)
    ground(sp, 58, "leaf", seed=210)
    house = s.rect(34, 28, 94, 60)
    sp.fill(house, "cream", mode="flat", texture=0.15, seed=211)
    sp.fill(s.poly([(30, 30), (64, 16), (98, 30)]), "steel", mode="flat")
    sp.fill(s.poly([(52, 30), (64, 22), (76, 30)]), "white", mode="flat")
    for x in range(38, 94, 8):
        sp.fill(s.rect(x, 30, x + 2.5, 60), "white", mode="vcyl")
    for x in range(42, 90, 8):
        sp.fill(s.rect(x, 36, x + 3, 42), "glass", mode="flat")
        sp.fill(s.rect(x, 48, x + 3, 54), "glass", mode="flat")
    sp.fill(s.rect(60, 50, 68, 60), "brown", mode="vcyl")
    sp.put(s.poly([(56, 60), (72, 60), (78, H + 1), (50, H + 1)]), "e8dcc0")
    # Live oaks on both sides, with Spanish moss hanging down.
    for cx, seed in ((12, 212), (116, 214)):
        sp.fill(s.rect(cx - 2, 40, cx + 2, 66), "brown", mode="vcyl")
        crown = s.ellipse(cx, 30, 20, 12)
        sp.fill(crown, "green", texture=0.45, clump=1.2, seed=seed)
        rng = np.random.RandomState(seed)
        for _ in range(10):
            x = cx + rng.uniform(-16, 16)
            y = 34 + rng.uniform(0, 6)
            sp.put(s.rect(x, y, x + 1, y + rng.uniform(4, 9)), "a9b48a")
    return sp


def gulf_nola():
    """A green streetcar under the live oaks of St. Charles Avenue."""
    sp = card()
    s = sp.s
    sky(sp, ["9cc8ec", "b6d6ef", "d0e4f2", "eaf1f4"], 0, 62)
    ground(sp, 60, "leaf", seed=220)
    sp.put(s.rect(-1, 62, W + 1, 70), "b8ad98")
    for y in (64, 68):
        sp.put(s.rect(-1, y, W + 1, y + 0.8), RAMPS["steel"][1])
    # Oaks arching over, hung with beads.
    for i, cx in enumerate((10, 46, 84, 120)):
        sp.fill(s.rect(cx - 2, 30, cx + 2, 62), "brown", mode="vcyl")
        sp.fill(s.ellipse(cx, 22, 24, 13), "green", texture=0.45, clump=1.2, seed=221 + i)
        rng = np.random.RandomState(221 + i)
        for _ in range(6):
            x, y = cx + rng.uniform(-18, 18), 26 + rng.uniform(0, 6)
            sp.px([(x, y), (x, y + 1)], ["e8b923", "8a5ac8", "4caf50"][rng.randint(0, 3)])
    # The streetcar.
    car = s.rect(34, 40, 92, 62, r=3)
    sp.fill(car, "green", mode="flat", texture=0.1, seed=225)
    sp.fill(s.rect(32, 37, 94, 41, r=2), "red", mode="hcyl")
    for x in range(38, 88, 7):
        sp.fill(s.rect(x, 44, x + 5, 51), "glass", mode="flat")
    sp.put(s.rect(34, 55, 92, 56), RAMPS["gold"][3])
    sp.put(s.line([(63, 37), (63, 30), (70, 22)], 0.8), OUTLINE)
    for x in (42, 84):
        sp.fill(s.circle(x, 63, 2.5), "black", radius=2)
    sp.put(s.rect(-1, 21.5, W + 1, 22.2), OUTLINE, alpha=0.5)
    return sp


def pensacola():
    """Sugar-white sand, a lifeguard stand and blue jets overhead."""
    sp = card()
    s = sp.s
    sky(sp, ["4f97e0", "6eabe6", "93c4ee", "c2dcf2"], 0, 44)
    cloud(sp, 100, 12, 0.9)
    water(sp, 40, 56, ["2fa59a", "48c0b2", "bdeee6"], seed=230)
    sp.fill(s.poly([(-1, 54), (60, 52), (W + 1, 55), (W + 1, H + 1), (-1, H + 1)]), "cream", mode="flat",
            outline=False, texture=0.2, seed=231)
    sp.put(s.rect(-1, 53.5, W + 1, 55), "ffffff", alpha=0.6)
    # The lifeguard stand.
    for x0, x1 in ((84, 88), (100, 96)):
        sp.put(s.line([(x0, 72), (x1, 50)], 1.2), RAMPS["white"][2])
    sp.fill(s.rect(82, 38, 104, 50), "red", mode="flat")
    sp.fill(s.poly([(80, 39), (93, 31), (106, 39)]), "red", mode="flat")
    sp.fill(s.rect(86, 41, 100, 46), "glass", mode="flat")
    sp.fill(s.rect(80, 50, 106, 52), "white", mode="flat")
    stamp(sp, umbrella_art(), 34, 72)
    # Four jets in a diamond, trailing smoke.
    for i, (x, y) in enumerate(((26, 12), (34, 7), (34, 17), (42, 12))):
        sp.put(s.rect(x - 22, y - 0.3, x - 2, y + 0.6), "ffffff", alpha=0.6)
        sp.fill(s.poly([(x - 3, y - 0.8), (x + 4, y), (x - 3, y + 0.8)]) | s.poly([(x - 1, y), (x - 3, y - 3), (x - 2, y)]) |
                s.poly([(x - 1, y), (x - 3, y + 3), (x - 2, y)]), "navy", mode="flat", outline=False)
        sp.px([(x, y)], RAMPS["gold"][3])
    return sp


def everglades():
    """The river of grass: sawgrass to the horizon, an airboat and a heron."""
    sp = card()
    s = sp.s
    sky(sp, ["f3c58b", "f6d6a3", "f2e4c2", "e4ecdc"], 0, 46)
    sun(sp, 96, 28, 6)
    for i, x in enumerate((8, 22, 108, 120)):
        sp.fill(s.ellipse(x, 36, 7, 5), "green", texture=0.4, seed=240 + i)
    sp.fill(s.rect(-1, 40, W + 1, 52), "leaf", mode="flat", outline=False, texture=0.5, clump=1, seed=244)
    rng = np.random.RandomState(245)
    for _ in range(90):
        x, y = rng.uniform(0, W), rng.uniform(40, 52)
        sp.put(s.line([(x, y), (x + rng.uniform(-1, 1), y - 3)], 0.5), RAMPS["gold"][2], alpha=0.8)
    water(sp, 52, H, ["5d8a7a", "79a796", "d6e6cf"], seed=246)
    # The airboat, fan and all.
    sp.fill(s.poly([(30, 60), (74, 60), (78, 57), (74, 64), (32, 64)]), "white", mode="flat")
    sp.fill(s.circle(36, 50, 8) & ~s.circle(36, 50, 6.8), "steel", mode="flat")
    sp.put(s.line([(30, 46), (42, 54)], 1.2) | s.line([(42, 46), (30, 54)], 1.2), RAMPS["wood"][2])
    sp.fill(s.rect(48, 50, 52, 60), "steel", mode="vcyl")
    sp.fill(s.rect(46, 48, 56, 51), "red", mode="flat")
    sp.put(s.rect(14, 62, 28, 63), "ffffff", alpha=0.7)
    # A heron in the shallows.
    sp.put(s.line([(104, 72), (104, 62)], 0.6) | s.line([(106, 72), (106, 62)], 0.6), RAMPS["steel"][1])
    sp.fill(s.ellipse(105, 59, 4, 3), "white", mode="flat")
    sp.put(s.line([(102, 58), (100, 51), (102, 48)], 0.9), RAMPS["white"][3])
    sp.put(s.poly([(102, 47.5), (107, 48.5), (102, 49)]), RAMPS["gold"][3])
    return sp


def miami():
    """Ocean Drive at dusk: pastel art deco hotels with neon, and palms."""
    sp = card()
    s = sp.s
    sky(sp, ["6b5aa8", "a46aa8", "e58aa0", "f7b98e"], 0, 56)
    hotels = [(2, 26, 28, "pink"), (30, 18, 58, "cyan"), (60, 28, 84, "gold"), (86, 22, 114, "white"),
              (116, 30, W + 1, "pink")]
    for i, (x0, top, x1, ramp) in enumerate(hotels):
        sp.fill(s.rect(x0, top, x1, 62), ramp, mode="flat", texture=0.1, seed=250 + i)
        sp.fill(s.rect((x0 + x1) / 2 - 2, top - 6, (x0 + x1) / 2 + 2, top), ramp, mode="flat")
        for y in range(top + 5, 58, 6):
            sp.put(s.rect(x0 + 2, y, x1 - 2, y + 1.2), RAMPS[ramp][1])
        sign = s.rect(x0 + 4, top + 1.5, x1 - 4, top + 3.5)
        sp.put(sign, ["ff5fa2", "5fe0ff", "fff06a", "ff5fa2", "5fe0ff"][i])
    sp.fill(s.rect(-1, 62, W + 1, 68), "cream", mode="flat", outline=False, texture=0.2, seed=256)
    water(sp, 68, H, ["3c6fa8", "5b8cc2", "f2b89a"], seed=257)
    for x, h in ((20, 30), (70, 34), (108, 28)):
        stamp(sp, palm(), x, 66)
    return sp


def key_west():
    """The southernmost point: a striped marker buoy and a sunset sail."""
    sp = card()
    s = sp.s
    sky(sp, ["f08a5a", "f4a56a", "f7c27e", "f8dba0"], 0, 50)
    sun(sp, 92, 44, 7, color="fff0b0", glow="ffc070")
    water(sp, 50, H, ["2f78a8", "4e98c4", "f4c48a"], seed=260)
    sp.put(s.rect(70, 51, 114, 52), "ffd59a", alpha=0.8)
    # A sailboat on the horizon.
    sp.fill(s.poly([(104, 47), (114, 47), (112, 50), (106, 50)]), "white", mode="flat", outline=False)
    sp.fill(s.poly([(108.5, 36), (108.5, 47), (115, 47)]), "white", mode="flat", outline=False)
    # The buoy: black, red and yellow bands on a concrete stand.
    sp.fill(s.rect(14, 70, 58, 78), "steel", mode="flat", texture=0.3, seed=261)
    buoy = s.ellipse(36, 48, 13, 24) & s.below(26) & s.above(70)
    sp.fill(buoy, "red", mode="hcyl")
    sp.fill(buoy & s.rect(0, 26, W, 34), "black", mode="hcyl", outline=False)
    sp.fill(buoy & s.rect(0, 56, W, 64), "gold", mode="hcyl", outline=False)
    sp.fill(buoy & s.rect(0, 64, W, 70), "black", mode="hcyl", outline=False)
    sp.put(edge(buoy), OUTLINE)
    for y, w in ((40, 16), (46, 14), (51, 12)):
        sp.put(s.rect(36 - w / 2, y, 36 + w / 2, y + 2), "f3ead8")
    sp.fill(s.ellipse(36, 26, 8, 2.5), "gold", mode="flat")
    return sp


def las_vegas():
    """The Strip at night: neon signs and a starburst against the desert hills."""
    sp = card()
    s = sp.s
    sky(sp, ["1a1740", "2b2160", "4a2c7a", "7a3f8a"], 0, 64)
    for x, y in ((10, 6), (30, 12), (58, 5), (88, 9), (120, 14), (70, 16)):
        sp.px([(x, y)], "ffffff")
    sp.fill(s.poly([(-1, 46), (20, 36), (40, 42), (70, 34), (98, 41), (W + 1, 36), (W + 1, 64), (-1, 64)]),
            "purple", mode="flat", outline=False, bias=-0.3)
    towers = [(4, 24, 18), (20, 14, 34), (38, 28, 50), (80, 20, 96), (100, 10, 114), (116, 26, W + 1)]
    for i, (x0, top, x1) in enumerate(towers):
        building(sp, x0, top, x1, 64, ramp="navy", windows=["ffe9a0", "ffb0e0", "a0f0ff"][i % 3], seed=270 + i, lit=0.5)
    # A big neon sign on a pole, with a starburst on top.
    sp.fill(s.rect(63, 40, 65, 64), "steel", mode="vcyl")
    board = s.rect(52, 26, 76, 40, r=3)
    sp.fill(board, "pink", mode="flat")
    sp.put(edge(board) & ~s.empty(), "ffd0f0")
    for x in range(55, 74, 3):
        sp.px([(x, 28), (x + 1, 37)], "fff06a")
    sp.put(s.rect(56, 31, 72, 32.5), "5fe0ff")
    sp.put(s.rect(58, 34, 70, 35), "ffffff")
    for a in range(8):
        ang = a * math.pi / 4
        sp.put(s.line([(64, 20), (64 + math.cos(ang) * 5, 20 + math.sin(ang) * 5)], 0.7), "fff06a")
    sp.put(s.circle(64, 20, 1.6), "ffffff")
    sp.fill(s.rect(-1, 64, W + 1, H + 1), "black", mode="flat", outline=False)
    for x in range(2, W, 10):
        sp.put(s.rect(x, 71, x + 5, 72), "fff06a", alpha=0.8)
    for x, c in ((20, "ff5050"), (34, "ff5050"), (90, "ffffff"), (104, "ffffff")):
        sp.put(s.rect(x, 66, x + 4, 67), c, alpha=0.9)
    return sp


def zion():
    """Zion Canyon: red and cream cliffs towering over the green river valley."""
    sp = card()
    s = sp.s
    sky(sp, ["4f97e0", "6eabe6", "9cc8ee", "cfe3f2"], 0, 40)
    cloud(sp, 64, 10, 0.8)
    left = s.poly([(-1, 4), (10, 2), (22, 8), (30, 20), (38, 44), (44, 62), (-1, 62)])
    right = s.poly([(W + 1, 0), (112, 4), (100, 14), (92, 30), (84, 46), (80, 62), (W + 1, 62)])
    back = s.poly([(30, 62), (40, 34), (46, 26), (50, 24), (74, 24), (80, 28), (86, 36), (92, 62)])
    sp.put(back, "d99a82")
    sp.put(back & s.above(29), "ecc7a8")
    for y in (38, 48):
        sp.put(back & s.rect(-1, y, W + 1, y + 0.8), "c98670")
    for i, cliff in enumerate((left, right)):
        sp.fill(cliff, "orange", mode="vcyl", radius=10, texture=0.4, clump=2, seed=281 + i)
        sp.put(cliff & s.above(16) & ~edge(cliff), RAMPS["cream"][3])
        sp.put(cliff & s.rect(-1, 16, W + 1, 19) & ~edge(cliff), RAMPS["cream"][2])
        for y in (26, 36, 46):
            sp.put(cliff & s.rect(-1, y, W + 1, y + 0.8) & ~edge(cliff), RAMPS["orange"][1])
    sp.fill(s.rect(-1, 62, W + 1, H + 1), "leaf", mode="flat", outline=False, texture=0.4, seed=284)
    river = s.poly([(50, 62), (60, 62), (66, 70), (60, H + 1), (40, H + 1), (52, 70)])
    sp.put(river, "6fb3cc")
    sp.put(river & s.above(64), "9fd0e0")
    for x, y, r in ((20, 66, 5), (34, 72, 6), (86, 68, 5), (104, 74, 7)):
        sp.fill(s.ellipse(x, y, r, r * 0.8), "green", texture=0.4, seed=285 + x)
    return sp


def arches():
    """Delicate Arch at sunset, with snowy mountains far away through it."""
    sp = card()
    s = sp.s
    sky(sp, ["5b7fcf", "8c9ad8", "e8a7a0", "f6c58c"], 0, 52)
    sp.fill(s.poly([(-1, 52), (20, 44), (34, 46), (52, 40), (70, 45), (90, 42), (W + 1, 47), (W + 1, 54), (-1, 54)]),
            "purple", mode="flat", outline=False, bias=-0.1)
    sp.put(s.poly([(48, 42), (52, 40), (57, 42), (52, 42.5)]) | s.poly([(86, 43), (90, 42), (95, 44)]), "ffffff")
    sp.fill(s.rect(-1, 54, W + 1, H + 1), "orange", mode="flat", outline=False, texture=0.4, clump=2, seed=290)
    sp.fill(s.poly([(-1, 64), (30, 60), (60, 66), (W + 1, 62), (W + 1, H + 1), (-1, H + 1)]), "rust", mode="flat",
            outline=False, texture=0.4, seed=291)
    # The arch: two legs, the left one thinner, and a lumpy span.
    arch = s.ellipse(64, 46, 22, 30) & ~s.ellipse(64, 50, 16, 26) & s.above(64)
    arch |= s.poly([(44, 64), (46, 50), (50, 50), (52, 64)]) | s.poly([(78, 64), (79, 48), (84, 48), (88, 64)])
    sp.fill(arch, "rust", mode="vcyl", radius=6, texture=0.35, clump=1.5, seed=292)
    sp.put(arch & s.rect(0, 16, W, 19) & ~edge(arch), RAMPS["rust"][4])
    sp.fill(s.ellipse(64, 66, 30, 3), "rust", mode="flat", outline=False, bias=-0.25)
    return sp


def monument_valley():
    """Buttes and mesas rising from red sand, with the road running straight at them."""
    sp = card()
    s = sp.s
    sky(sp, ["3f86d8", "5f9de0", "8dbbe8", "c6dcec"], 0, 50)
    cloud(sp, 30, 12, 0.7)
    cloud(sp, 104, 18, 0.6)
    sp.fill(s.rect(-1, 50, W + 1, H + 1), "rust", mode="flat", outline=False, texture=0.35, clump=2, seed=300)
    shapes = [s.poly([(6, 51), (10, 36), (12, 22), (30, 22), (31, 36), (36, 51)]),
              s.poly([(40, 51), (44, 38), (45, 18), (52, 18), (53, 30), (58, 30), (59, 38), (64, 51)]),
              s.poly([(52, 30), (53, 26), (55, 26), (56, 30)]),
              s.poly([(88, 51), (92, 40), (93, 26), (104, 26), (105, 40), (110, 51)]),
              s.poly([(110, 51), (114, 34), (120, 34), (124, 51)])]
    for i, rock in enumerate(shapes):
        sp.fill(rock, "rust", mode="vcyl", radius=5, texture=0.35, clump=1.5, seed=301 + i, bias=0.05)
    sp.fill(s.poly([(56, H + 1), (63, 50), (65, 50), (80, H + 1)]), "black", mode="flat", outline=False, bias=0.2)
    for y in range(54, H, 6):
        t = (y - 50) / 30
        sp.put(s.rect(64 - 0.4 - t * 0.6, y, 64 + 0.4 + t * 0.6, y + 1 + t * 2), "fff06a")
    rng = np.random.RandomState(306)
    for _ in range(14):
        x, y = rng.randint(0, W), rng.randint(56, H - 2)
        if not (50 < x < 82):
            sp.put(s.ellipse(x, y, 2, 1.4), RAMPS["sage"][2])
    return sp


def grand_canyon():
    """The Grand Canyon: layer after layer of red rock fading away, the river far below."""
    sp = card()
    s = sp.s
    sky(sp, ["4a8ad8", "6aa0e0", "9ec0e8", "d8e4ec"], 0, 30)
    ridges = [(26, "c99a8a", 0.0), (34, "c8826a", 1.0), (42, "b8684e", 2.0), (52, "a5503a", 3.0), (62, "8c3d30", 4.0)]
    for i, (y, color, phase) in enumerate(ridges):
        pts = [(-1, H + 1)]
        for x in range(-1, W + 3, 4):
            step = (x // 12) % 2
            pts.append((x, y + math.sin(x * 0.11 + phase) * 3 + step * 2))
        pts.append((W + 1, H + 1))
        sp.put(s.poly(pts), color)
        sp.put(s.line(pts[1:-1], 0.6), RAMPS["cream"][3], alpha=0.5)
    river = s.line([(40, 74), (56, 71), (70, 73), (90, 70)], 1.2)
    sp.put(river, "5ea08e")
    sp.fill(s.poly([(-1, 60), (18, 58), (30, 66), (36, H + 1), (-1, H + 1)]), "brown", mode="flat", outline=False,
            texture=0.3, seed=310)
    for x, base, h in ((8, 60, 22), (20, 61, 16)):
        pine(sp, x, base, h, seed=311 + x)
    return sp


def hoover_dam():
    """Hoover Dam: a great curved wall of concrete between canyon walls, Lake Mead behind."""
    sp = card()
    s = sp.s
    sky(sp, ["4f97e0", "6eabe6", "93c4ee", "c8def0"], 0, 30)
    water(sp, 24, 32, ["2f6fa8", "4e8fc4", "bfe0f2"], seed=320)
    for i, side in enumerate((s.poly([(-1, 10), (14, 14), (30, 26), (40, 50), (38, H + 1), (-1, H + 1)]),
                              s.poly([(W + 1, 8), (114, 14), (98, 26), (90, 50), (92, H + 1), (W + 1, H + 1)]))):
        sp.fill(side, "rust", mode="vcyl", radius=8, texture=0.4, clump=2, seed=321 + i)
    dam = s.poly([(30, 30), (98, 30), (92, 72), (64, 76), (36, 72)])
    sp.fill(dam, "cream", mode="flat", texture=0.15, seed=323)
    for x in range(36, 94, 6):
        sp.put(dam & s.rect(x, 33, x + 0.8, 74), RAMPS["cream"][1])
    sp.fill(s.rect(28, 27, 100, 31), "steel", mode="flat")
    for x in (46, 58, 70, 82):
        sp.fill(s.rect(x, 20, x + 5, 28), "cream", mode="vcyl")
        sp.fill(s.rect(x - 0.5, 19, x + 5.5, 21), "steel", mode="flat")
    sp.fill(s.rect(36, 72, 92, H + 1), "cyan", mode="flat", outline=False, bias=-0.2)
    sp.put(s.rect(54, 74, 74, 75), "ffffff", alpha=0.6)
    return sp


def philadelphia():
    """Independence Hall's brick tower, with the Liberty Bell in front."""
    sp = card()
    s = sp.s
    sky(sp, ["78aee0", "96c2ea", "b8d6f0", "dcebf4"], 0, 58)
    cloud(sp, 22, 12, 0.8)
    cloud(sp, 108, 20, 0.7)
    # The hall: red brick, white trim, rows of tall windows.
    sp.fill(s.rect(4, 40, 124, 64), "rust", mode="vcyl", texture=0.08, seed=440)
    sp.fill(s.poly([(2, 41), (10, 34), (118, 34), (126, 41)]), "steel", mode="flat")
    sp.fill(s.rect(2, 40, 126, 42), "white", mode="flat")
    for x in list(range(9, 50, 8)) + list(range(80, 121, 8)):
        sp.fill(s.rect(x, 45, x + 4, 52, r=1.5), "glass", mode="flat")
        sp.fill(s.rect(x, 55, x + 4, 62), "glass", mode="flat")
    # The tower and its white steeple with the clock.
    sp.fill(s.rect(50, 22, 78, 64), "rust", mode="vcyl", texture=0.08, seed=441)
    sp.fill(s.rect(56, 50, 72, 64, r=6), "brown", mode="flat")
    sp.fill(s.rect(48, 20, 80, 23), "white", mode="flat")
    sp.fill(s.rect(54, 9, 74, 21), "white", mode="vcyl")
    sp.fill(s.circle(64, 15, 4), "cream", radius=2)
    sp.put(s.line([(64, 15), (64, 12)], 0.4) | s.line([(64, 15), (66, 16)], 0.4), RAMPS["black"][1])
    sp.fill(s.poly([(56, 9), (64, 3), (72, 9)]), "white", mode="vcyl")
    sp.put(s.rect(63.5, 0, 64.5, 4), RAMPS["steel"][2])
    # The lawn and the path, and the bell on its frame.
    sp.fill(s.rect(-1, 64, W + 1, H + 1), "leaf", mode="flat", outline=False, texture=0.3, seed=442)
    sp.put(s.poly([(54, H + 1), (60, 64), (68, 64), (74, H + 1)]), "e8dcc0")
    sp.fill(s.rect(86, 60, 120, 63), "wood", mode="flat")
    for x in (88, 117):
        sp.fill(s.rect(x - 1, 60, x + 1, 77), "wood", mode="vcyl")
    bell = s.poly([(96, 67), (98, 63.5), (108, 63.5), (110, 67), (111, 73), (114, 77), (92, 77), (95, 73)])
    sp.fill(bell, "orange", mode="vcyl", bias=-0.25)
    sp.put(s.line([(104, 77), (103, 74), (104.5, 70), (103.5, 67)], 0.5), RAMPS["brown"][0])
    return sp


def ne_nyc():
    """New York Harbor: the Statue of Liberty in front of the Manhattan skyline."""
    sp = card()
    s = sp.s
    sky(sp, ["7fb0de", "9cc4e8", "bcd8ef", "dcebf3"], 0, 50)
    cloud(sp, 100, 12, 1.0)
    for i, (x0, top, x1) in enumerate([(46, 30, 53), (53, 22, 60), (60, 14, 66), (66, 26, 73), (73, 8, 78),
                                       (78, 20, 86), (86, 30, 93), (93, 18, 99), (99, 28, 108), (108, 34, 118),
                                       (118, 30, 128)]):
        building(sp, x0, top, x1, 50, "steel" if i % 3 else "navy", windows="eaf6ff", seed=400 + i, lit=0.25)
    # A spire on the tallest tower.
    sp.put(s.rect(75, 1, 76, 8), RAMPS["steel"][3])
    water(sp, 50, H, ["2c5d86", "3f76a2", "a8cbe4"], seed=401)
    # Liberty Island and the statue's stone pedestal.
    sp.fill(s.ellipse(24, 70, 26, 5), "leaf", mode="flat", outline=False, texture=0.3, seed=402)
    sp.fill(s.poly([(14, 68), (34, 68), (31, 52), (17, 52)]), "cream", mode="vcyl", texture=0.15, seed=403)
    sp.fill(s.rect(16, 48, 32, 53), "cream", mode="vcyl")
    statue = s.poly([(19, 48), (29, 48), (27, 30), (21, 30)]) | s.circle(24, 26, 3.2) | s.rect(27, 14, 30, 30, r=1.2)
    sp.fill(statue, "sage", mode="vcyl", radius=3, bias=0.15)
    sp.put(s.rect(19, 37, 27, 38) | s.rect(20, 43, 28, 44), RAMPS["sage"][1])
    for a in range(-2, 3):
        sp.put(s.line([(24 + a * 1.6, 23.5), (24 + a * 2.6, 19.5)], 0.6), RAMPS["sage"][3])
    sp.put(s.rect(18, 32, 21, 38), RAMPS["sage"][1])
    sp.fill(s.ellipse(28.5, 12, 2, 2.6), "gold", radius=1, bias=0.3)
    sp.put(s.circle(28.5, 11, 3.5), "ffd98a", alpha=0.35)
    # A ferry crossing.
    sp.fill(s.poly([(70, 62), (100, 62), (97, 67), (73, 67)]), "orange", mode="flat")
    sp.fill(s.rect(76, 57, 94, 62), "white", mode="flat")
    for x in range(78, 93, 3):
        sp.px([(x, 59)], "2c5d86")
    return sp


def ne_newport():
    """Newport's Cliff Walk: a grand stone mansion on a lawn above the rocks."""
    sp = card()
    s = sp.s
    sky(sp, ["6fa8e0", "8dbce8", "afd2ef", "d4e8f4"], 0, 44)
    cloud(sp, 30, 10, 0.8)
    cloud(sp, 104, 18, 0.7)
    water(sp, 40, H, ["2f6fa8", "4e8fc4", "d4ecf6"], seed=410)
    sp.fill(s.poly([(124, 37), (127, 37), (126.5, 40), (124.5, 40)]), "white", mode="flat", outline=False)
    sp.fill(s.poly([(125.5, 30), (125.5, 37), (128, 37)]), "white", mode="flat", outline=False)
    lawn = s.poly([(-1, 34), (88, 36), (96, 44), (100, 56), (-1, 60)])
    sp.fill(lawn, "leaf", mode="flat", outline=False, texture=0.3, seed=411)
    rocks = s.poly([(-1, 58), (100, 54), (108, 62), (118, 70), (124, H + 1), (-1, H + 1)])
    sp.fill(rocks, "steel", mode="vcyl", radius=6, texture=0.45, clump=2, seed=412)
    for x, y in ((104, 64), (112, 70), (118, 76)):
        sp.put(s.ellipse(x, y, 4, 1.2), "ffffff", alpha=0.7)
    # The mansion: pale stone, a row of tall windows, a low red-tiled roof.
    sp.fill(s.rect(18, 18, 76, 38), "cream", mode="vcyl", texture=0.12, seed=413)
    sp.fill(s.poly([(16, 19), (22, 12), (72, 12), (78, 19)]), "rust", mode="flat", texture=0.2, seed=414)
    sp.fill(s.poly([(38, 18), (47, 8), (56, 18)]), "cream", mode="flat")
    for x in range(21, 74, 6):
        sp.fill(s.rect(x, 22, x + 3, 28, r=1.2), "glass", mode="flat")
        sp.fill(s.rect(x, 31, x + 3, 37), "glass", mode="flat")
    for x in (24, 70):
        sp.fill(s.rect(x - 1, 8, x + 2, 13), "cream", mode="vcyl")
    # The Cliff Walk path along the edge.
    sp.put(s.line([(-1, 54), (40, 52), (80, 51), (96, 50)], 1.2), "e8dcc0")
    return sp


def ne_boston():
    """Beacon Hill in autumn: brick row houses, gas lamps, and the Freedom Trail's red line."""
    sp = card()
    s = sp.s
    sky(sp, ["7fb0de", "9fc6e8", "c2dcf0", "e4eff4"], 0, 30)
    sp.fill(s.poly([(96, 30), (101, 4), (106, 30)]), "white", mode="vcyl")
    sp.fill(s.rect(97, 22, 105, 36), "white", mode="vcyl")
    for i, x0 in enumerate(range(-2, 128, 18)):
        top = 14 + (i % 3) * 4
        sp.fill(s.rect(x0, top, x0 + 18, 64), "red", mode="flat", texture=0.25, seed=420 + i)
        sp.fill(s.rect(x0, top - 2, x0 + 18, top), "black", mode="flat")
        for wx in (x0 + 3, x0 + 8, x0 + 13):
            for wy in range(top + 4, 52, 9):
                sp.fill(s.rect(wx, wy, wx + 3, wy + 5), "glass", mode="flat")
                sp.put(s.rect(wx - 0.5, wy + 5, wx + 3.5, wy + 6), "f3ead8")
        sp.fill(s.rect(x0 + 6, 55, x0 + 11, 64, r=1.5), "black", mode="vcyl", bias=0.2)
        sp.px([(x0 + 10, 60)], "f7cf4a")
    # Brick sidewalk with the red line of the Freedom Trail, and the street.
    sp.fill(s.rect(-1, 64, W + 1, 71), "rust", mode="flat", texture=0.4, seed=430)
    sp.put(s.rect(-1, 66.5, W + 1, 68.5), RAMPS["red"][2])
    sp.fill(s.rect(-1, 71, W + 1, H + 1), "steel", mode="flat", texture=0.3, seed=431)
    for x in (30, 84):
        sp.fill(s.rect(x, 46, x + 1.6, 65), "black", mode="flat")
        sp.fill(s.rect(x - 1.5, 41, x + 3, 47, r=1), "black", mode="flat")
        sp.put(s.rect(x - 0.5, 42.5, x + 2, 45.5), "ffe9a0")
    # Autumn trees along the sidewalk.
    for i, x in enumerate((8, 58, 112)):
        sp.fill(s.rect(x - 1, 50, x + 1, 65), "wood", mode="flat")
        sp.fill(s.circle(x, 42, 9) | s.circle(x - 6, 47, 6) | s.circle(x + 6, 46, 6), "orange", mode="dome",
                texture=0.45, clump=1.5, seed=432 + i, radius=4)
    return sp


def portland_me():
    """Portland Head Light: a white tower and keeper's house on the rocks, surf below."""
    sp = card()
    s = sp.s
    sky(sp, ["6aa4dc", "8cbbe6", "b2d4ef", "dbeaf4"], 0, 40)
    cloud(sp, 96, 12, 1.1)
    water(sp, 36, H, ["2a5f8f", "3f7bab", "d8eef8"], seed=440)
    rocks = s.poly([(-1, 44), (30, 40), (60, 44), (84, 50), (100, 62), (110, H + 1), (-1, H + 1)])
    sp.fill(rocks, "steel", mode="vcyl", radius=8, texture=0.5, clump=2, seed=441)
    sp.fill(s.poly([(-1, 44), (30, 40), (62, 44), (70, 47), (-1, 50)]), "leaf", mode="flat", outline=False,
            texture=0.3, seed=442)
    for x, y in ((88, 56), (98, 64), (106, 72), (112, 78)):
        sp.put(s.ellipse(x, y, 5, 1.4), "ffffff", alpha=0.8)
    # The keeper's house: white with a red roof.
    sp.fill(s.rect(36, 30, 62, 44), "white", mode="vcyl")
    sp.fill(s.poly([(34, 31), (40, 24), (58, 24), (64, 31)]), "red", mode="flat")
    sp.fill(s.rect(52, 20, 55, 25), "red", mode="flat")
    for x in (40, 47, 54):
        sp.fill(s.rect(x, 34, x + 3, 38), "glass", mode="flat")
    # The tower, its black lantern and the beam.
    tower = s.poly([(18, 44), (30, 44), (27.5, 12), (20.5, 12)])
    sp.fill(tower, "white", mode="vcyl")
    sp.fill(s.rect(19.5, 10, 28.5, 12.5), "black", mode="flat")
    sp.fill(s.rect(21, 5, 27, 10), "gold", mode="flat", bias=0.3)
    sp.fill(s.poly([(20, 5.5), (24, 1), (28, 5.5)]), "black", mode="flat")
    sp.put(s.poly([(27, 6), (60, 2), (60, 10)]), "fff2a6", alpha=0.35)
    return sp


def acadia():
    """Sunrise from Cadillac Mountain: pink granite, spruce, and islands in the bay."""
    sp = card()
    s = sp.s
    sky(sp, ["5b5f9e", "a06c9c", "e88a7a", "f6b07a", "f9d79c"], 0, 44)
    sun(sp, 84, 42, 7, color="fff0b0", glow="ffc070")
    water(sp, 42, H, ["4a5e8e", "7f80a8", "f8c890"], seed=450)
    sp.put(s.rect(64, 44, 104, 45), "ffd59a", alpha=0.8)
    for i, (cx, w, h) in enumerate(((22, 18, 4), (52, 12, 3), (110, 20, 5), (124, 10, 3))):
        isle = s.ellipse(cx, 46, w, h) & s.above(46)
        sp.fill(isle, "navy", mode="flat", outline=False, texture=0.3, seed=451 + i)
    granite = s.poly([(-1, 56), (20, 52), (44, 58), (70, 60), (96, 56), (W + 1, 62), (W + 1, H + 1), (-1, H + 1)])
    sp.fill(granite, "steel", mode="vcyl", radius=8, texture=0.45, clump=2, seed=455)
    sp.put(granite, "e8739a", alpha=0.3)
    for x, h, seed in ((6, 26, 456), (14, 18, 457), (112, 24, 458), (121, 30, 459)):
        pine(sp, x, 60 + (x % 5), h, seed=seed)
    return sp


def peaks(sp, base, points, color, snow=None, seed=0):
    """A jagged range of mountains along `base`, with snow on the tops."""
    s = sp.s
    shape = s.poly([(-1, H + 1)] + points + [(W + 1, H + 1)])
    sp.fill(shape, color, mode="vcyl", radius=10, texture=0.35, clump=2, seed=seed, outline=False)
    if snow:
        for x, y in points:
            if y < base - 6:
                cap = s.poly([(x - 7, y + 6), (x, y), (x + 7, y + 6), (x + 3, y + 5), (x, y + 7), (x - 3, y + 5)])
                sp.put(cap & shape, snow)
    return shape


def co_denver():
    """Denver at dusk: towers downtown, the Front Range snowy behind."""
    sp = card()
    s = sp.s
    sky(sp, ["4d6fb0", "8a86c0", "e09aa8", "f6c494"], 0, 46)
    peaks(sp, 46, [(-1, 40), (12, 30), (22, 36), (36, 24), (48, 34), (60, 28), (74, 38), (90, 22), (104, 32),
                   (118, 26), (W + 1, 34)], "purple", snow="f2e6f0", seed=500)
    sp.fill(s.rect(-1, 62, W + 1, H + 1), "brown", mode="flat", outline=False, texture=0.3, seed=501)
    for i, (x0, top, x1) in enumerate(((30, 40, 38), (40, 30, 48), (50, 36, 56), (58, 24, 66), (68, 34, 75),
                                         (77, 42, 84), (86, 38, 92))):
        building(sp, x0, top, x1, 64, ramp="navy", seed=502 + i, lit=0.45)
    sp.fill(s.poly([(58, 24), (62, 18), (66, 24)]), "steel", mode="flat")
    sp.put(s.rect(-1, 64, W + 1, 66), "4a4458")
    return sp


def trail_ridge():
    """Trail Ridge Road above the trees: tundra, the road winding on, peaks all around."""
    sp = card()
    s = sp.s
    sky(sp, ["2f6fd0", "4f8ee0", "84b6ec", "cfe2f2"], 0, 40)
    cloud(sp, 24, 10, 0.8)
    cloud(sp, 100, 16, 0.6)
    peaks(sp, 40, [(-1, 34), (14, 18), (26, 28), (40, 14), (56, 26), (70, 20), (86, 30), (100, 12), (116, 24),
                   (W + 1, 18)], "steel", snow="ffffff", seed=510)
    tundra = s.poly([(-1, 46), (30, 42), (64, 48), (98, 44), (W + 1, 48), (W + 1, H + 1), (-1, H + 1)])
    sp.fill(tundra, "sage", mode="flat", outline=False, texture=0.45, clump=1.5, seed=511)
    road = s.line([(-2, 74), (30, 66), (70, 60), (96, 54), (130, 50)], 3.0)
    sp.put(road, "6b6578")
    sp.put(s.line([(-2, 74), (30, 66), (70, 60), (96, 54), (130, 50)], 0.4), "fff06a", alpha=0.8)
    rng = np.random.RandomState(512)
    for _ in range(30):
        x, y = rng.randint(0, W), rng.randint(50, H)
        sp.px([(x, y)], ["e8e0ff", "f6d84a", "9a7fd8"][rng.randint(0, 3)])
    for x, y in ((18, 58), (104, 70), (112, 60)):
        sp.fill(s.ellipse(x, y, 5, 3), "steel", radius=3, texture=0.4, seed=513 + x)
    return sp


def leadville():
    """Harrison Avenue: false-fronted brick buildings at two miles high, peaks behind."""
    sp = card()
    s = sp.s
    sky(sp, ["3a7ad8", "5e96e2", "93bde9", "d2e4f0"], 0, 40)
    peaks(sp, 40, [(-1, 30), (18, 16), (34, 26), (52, 12), (70, 24), (88, 14), (110, 26), (W + 1, 20)],
          "steel", snow="ffffff", seed=520)
    sp.fill(s.rect(-1, 64, W + 1, H + 1), "steel", mode="flat", outline=False, bias=-0.15, texture=0.2, seed=521)
    fronts = [(4, 34, 24, "red"), (26, 40, 42, "orange"), (44, 30, 66, "rust"), (68, 38, 84, "cream"),
              (86, 32, 106, "red"), (108, 42, 126, "gold")]
    for i, (x0, top, x1, ramp) in enumerate(fronts):
        sp.fill(s.rect(x0, top, x1, 66), ramp, mode="flat", texture=0.25, seed=522 + i)
        sp.fill(s.rect(x0 - 1, top - 2, x1 + 1, top + 1), ramp, mode="flat", bias=-0.2)
        for wx in range(int(x0) + 3, int(x1) - 3, 6):
            sp.fill(s.rect(wx, top + 5, wx + 3, top + 10), "glass", mode="flat")
        sp.fill(s.rect((x0 + x1) / 2 - 2, 58, (x0 + x1) / 2 + 2, 66), "wood", mode="flat")
    sp.fill(s.rect(46, 44, 64, 50), "black", mode="flat")
    return sp


def great_sand_dunes():
    """The tallest dunes in North America, piled up below the Sangre de Cristos, a creek at their feet."""
    sp = card()
    s = sp.s
    sky(sp, ["3c7ed6", "5d98e0", "8fbbe8", "d6e6f0"], 0, 36)
    cloud(sp, 30, 12, 0.7)
    peaks(sp, 36, [(-1, 28), (16, 14), (30, 22), (46, 8), (62, 20), (80, 10), (98, 22), (116, 14), (W + 1, 24)],
          "navy", snow="ffffff", seed=530)
    for i, pts in enumerate(([(-1, 56), (14, 44), (28, 36), (40, 34), (52, 42), (70, 52), (-1, 60)],
                             [(30, 60), (54, 44), (72, 30), (80, 29), (92, 38), (112, 48), (W + 1, 52), (W + 1, 62)],
                             [(-1, 62), (40, 54), (78, 48), (110, 56), (W + 1, 58), (W + 1, 66), (-1, 66)])):
        dune = s.poly(pts)
        sp.fill(dune, "cream", mode="flat", outline=False, bias=-0.05 * i, texture=0.2, seed=531 + i)
        crest = max(pts, key=lambda p: -p[1])
        sp.put(dune & s.poly([crest, (crest[0] + 40, H), (W + 1, H), (W + 1, crest[1])]), RAMPS["orange"][2], alpha=0.45)
    water(sp, 66, 72, ["6a9ac0", "8ab8d8", "e8f4fa"], seed=535)
    sp.fill(s.rect(-1, 72, W + 1, H + 1), "cream", mode="flat", outline=False, bias=-0.15, texture=0.3, seed=536)
    return sp


def pikes_peak():
    """The top of Pikes Peak at sunrise: purple mountain majesties above a sea of cloud."""
    sp = card()
    s = sp.s
    sky(sp, ["3b3f86", "7a5fa0", "d8789a", "f6a878", "fbd89a"], 0, 50)
    sun(sp, 98, 46, 6, color="fff2b8", glow="ffc278")
    for i, (y, color) in enumerate(((46, "f0d0d8"), (50, "e4bccc"), (54, "d8aac0"))):
        pts = [(-1, H + 1)] + [(x, y + 2 * math.sin(x * 0.18 + i)) for x in range(-1, W + 4, 4)] + [(W + 1, H + 1)]
        sp.put(s.poly(pts), color)
    summit = s.poly([(-1, 40), (16, 30), (34, 34), (52, 46), (70, 58), (86, H + 1), (-1, H + 1)])
    sp.fill(summit, "purple", mode="vcyl", radius=10, texture=0.45, clump=1.8, seed=540)
    sp.put(summit & s.poly([(-1, 40), (16, 30), (34, 34), (52, 46), (30, 44)]), "f2b8b0", alpha=0.5)
    sp.fill(s.rect(10, 22, 13, 31), "wood", mode="flat")
    sp.fill(s.rect(4, 22, 20, 26), "cream", mode="flat")
    return sp


def volcano_cone(sp, cx, base, half, top, color="steel", snow="ffffff", seed=0, crater=False):
    """A lone volcano: a broad cone with glaciers down from the top."""
    s = sp.s
    flat = 3 if not crater else 6
    shape = s.poly([(cx - half, base), (cx - flat, top), (cx + flat, top), (cx + half, base)])
    sp.fill(shape, color, mode="vcyl", radius=8, texture=0.25, clump=2, seed=seed, outline=False)
    drop = (base - top) * 0.45
    cap = s.poly([(cx - flat - drop * half / (base - top), top + drop), (cx - flat, top), (cx + flat, top),
                  (cx + flat + drop * half / (base - top), top + drop)] +
                 [(cx + flat + drop * half / (base - top) * (1 - k / 6.0), top + drop * (0.7 if k % 2 else 1.0))
                  for k in range(1, 6)]) & shape
    sp.put(cap, snow)
    sp.put(cap & s.rect(cx, 0, W + 1, H + 1), RAMPS["white"][2], alpha=0.5)
    return shape


def cv_seattle():
    """Elliott Bay from the ferry: the skyline and the Space Needle, Mount Rainier behind."""
    sp = card()
    s = sp.s
    sky(sp, ["7fb0de", "9fc6ea", "c4ddf0", "e6f0f4"], 0, 44)
    volcano_cone(sp, 92, 44, 34, 14, color="navy", snow="f4f6fa", seed=600)
    for i, (x0, top, x1) in enumerate(((8, 30, 16), (16, 22, 24), (24, 28, 30), (30, 16, 37), (37, 26, 44),
                                         (44, 20, 50), (50, 32, 58))):
        building(sp, x0, top, x1, 46, "steel" if i % 2 else "navy", windows="eaf6ff", seed=601 + i, lit=0.2)
    # The Space Needle.
    sp.put(s.line([(66, 46), (68, 22)], 0.7) | s.line([(70, 46), (68, 22)], 0.7), RAMPS["white"][3])
    sp.fill(s.ellipse(68, 20, 6, 1.6), "white", mode="flat")
    sp.fill(s.poly([(66, 19), (68, 12), (70, 19)]), "white", mode="flat")
    water(sp, 46, H, ["2e5f80", "40789c", "a8cce0"], seed=602)
    # Another ferry out on the bay, on its way across: white decks, a green
    # band, its wheelhouse and stack, and a wake behind it.
    sp.put(s.poly([(14, 55.5), (40, 55.5), (34, 57), (8, 57)]), "d8eaf4")
    sp.fill(s.poly([(17, 53.5), (44, 53.5), (42, 56), (19, 56)]), "white", mode="flat")
    sp.fill(s.rect(18, 54.6, 43, 55.6), "green", mode="flat")
    sp.fill(s.rect(22, 50.5, 39, 53.6), "white", mode="flat")
    sp.put(s.rect(23, 51.3, 38, 52.2), "3a5a78")
    sp.fill(s.rect(28.5, 48.5, 31.5, 50.6), "white", mode="flat")
    sp.put(s.rect(28.5, 48.5, 31.5, 49.3), "2e2e3a")
    # A small one far off toward the islands.
    sp.fill(s.rect(96, 49.4, 104, 50.6), "white", mode="flat")
    sp.fill(s.rect(98.5, 48.2, 101.5, 49.5), "white", mode="flat")
    # The ferry's bow rail and the wake in the foreground.
    sp.fill(s.rect(-1, 70, W + 1, H + 1), "white", mode="flat")
    sp.fill(s.rect(-1, 67, W + 1, 70), "green", mode="flat")
    for x in range(4, W, 10):
        sp.fill(s.rect(x, 60, x + 1.5, 68), "white", mode="flat")
    sp.put(s.rect(-1, 60, W + 1, 61.5), RAMPS["white"][3])
    return sp


def paradise():
    """Paradise on Mount Rainier: lupine and paintbrush in the meadow, the glaciers above."""
    sp = card()
    s = sp.s
    sky(sp, ["3a78d4", "5a94e0", "8fbbe9", "d4e6f2"], 0, 50)
    volcano_cone(sp, 64, 60, 70, 8, color="steel", seed=610)
    meadow = s.poly([(-1, 52), (30, 48), (70, 54), (104, 50), (W + 1, 54), (W + 1, H + 1), (-1, H + 1)])
    sp.fill(meadow, "leaf", mode="flat", outline=False, texture=0.4, clump=1.4, seed=611)
    rng = np.random.RandomState(612)
    for _ in range(120):
        x, y = rng.randint(0, W), rng.randint(54, H)
        sp.px([(x, y)], ["7a68c8", "9a84e0", "e0503c", "f6f0ff"][rng.randint(0, 4)])
    for x in (8, 112, 120):
        pine(sp, x, 66, 24, seed=613 + x)
    return sp


def johnston_ridge():
    """Mount St. Helens from the ridge: the crater open to the north, a lava dome inside."""
    sp = card()
    s = sp.s
    sky(sp, ["5a88c8", "7ea2d4", "aec6e4", "dfe6ee"], 0, 50)
    cone = s.poly([(-1, 62), (26, 40), (44, 24), (52, 30), (60, 44), (72, 44), (80, 28), (90, 24), (108, 40), (W + 1, 56),
                   (W + 1, H + 1), (-1, H + 1)])
    sp.fill(cone, "steel", mode="vcyl", radius=8, texture=0.35, clump=2, seed=620, outline=False)
    sp.put(s.poly([(40, 28), (44, 24), (48, 27)]) & cone, "ffffff")
    sp.put(s.poly([(84, 26), (90, 24), (96, 28)]) & cone, "ffffff")
    sp.fill(s.ellipse(66, 46, 10, 4), "brown", mode="flat", bias=-0.2, texture=0.4, seed=621, outline=False)
    sp.put(s.circle(66, 38, 3), "ffffff", alpha=0.35)
    # The blast zone: grey pumice plain, fallen logs all lying the same way.
    sp.fill(s.rect(-1, 60, W + 1, H + 1), "cream", mode="flat", outline=False, bias=-0.3, texture=0.35, seed=622)
    for x, y in ((10, 66), (34, 72), (60, 64), (84, 70), (104, 74), (22, 76)):
        sp.put(s.line([(x, y), (x + 12, y - 2)], 0.6), RAMPS["steel"][1])
    for x in (16, 50, 96):
        sp.fill(s.ellipse(x, 70, 3, 1.4), "leaf", mode="flat", texture=0.4, seed=623 + x)
    return sp


def multnomah_falls():
    """Multnomah Falls dropping down the mossy cliff, the little stone bridge across it."""
    sp = card()
    s = sp.s
    sky(sp, ["8fb4d0", "a8c6da", "c8dbe6"], 0, 12)
    cliff = s.rect(-1, 0, W + 1, H + 1)
    sp.fill(cliff, "black", mode="vcyl", bias=0.25, texture=0.45, clump=1.6, seed=630, outline=False)
    for i, pts in enumerate(([(-1, 0), (30, 0), (24, 30), (36, 60), (-1, H)], [(W + 1, 0), (90, 0), (98, 26), (86, 58), (W + 1, H)])):
        sp.fill(s.poly(pts), "leaf", mode="flat", outline=False, texture=0.5, clump=1.2, seed=631 + i)
    fall = s.poly([(58, -1), (66, -1), (68, 54), (56, 54)])
    sp.fill(fall, "cyan", mode="vcyl", bias=0.35, outline=False)
    for x in (59, 62, 65):
        sp.put(s.line([(x, 0), (x + (x - 62) * 0.2, 54)], 0.35), "ffffff", alpha=0.8)
    sp.fill(s.ellipse(62, 56, 14, 3), "white", mode="flat", outline=False)
    # The arched stone bridge across the lower falls.
    bridge = s.rect(42, 50, 82, 56) & ~s.ellipse(62, 60, 12, 7)
    sp.fill(bridge, "cream", mode="flat", texture=0.25, seed=633)
    sp.fill(s.rect(42, 48.5, 82, 50.5), "cream", mode="flat", bias=-0.15)
    water(sp, 62, H, ["3d7088", "4f88a2", "cde6ee"], seed=634)
    for x in (6, 22, 108, 122):
        pine(sp, x, 72, 26, seed=635 + x)
    return sp


def timberline():
    """Timberline Lodge: stone and timber under Mount Hood's snowy peak."""
    sp = card()
    s = sp.s
    sky(sp, ["3a78d4", "5c96e0", "95bfe9", "d8e8f2"], 0, 44)
    hood = s.poly([(14, 58), (46, 22), (58, 6), (62, 6), (74, 22), (108, 58)])
    sp.fill(hood, "steel", mode="vcyl", radius=6, texture=0.3, clump=2, seed=640, outline=False)
    sp.put(hood & s.above(34), "ffffff")
    sp.put(hood & s.above(34) & s.rect(60, 0, W, H), RAMPS["white"][2], alpha=0.5)
    sp.fill(s.rect(-1, 56, W + 1, H + 1), "white", mode="flat", outline=False, bias=-0.15, texture=0.15, seed=641)
    # The lodge: a steep roof, a stone base and a tall central chimney.
    sp.fill(s.rect(20, 58, 108, 72), "cream", mode="flat", texture=0.3, seed=642)
    sp.fill(s.poly([(16, 59), (40, 44), (88, 44), (112, 59)]), "brown", mode="flat", texture=0.25, seed=643)
    sp.fill(s.poly([(52, 58), (64, 36), (76, 58)]), "brown", mode="flat", bias=-0.1)
    sp.fill(s.rect(61, 28, 67, 46), "steel", mode="vcyl", texture=0.3, seed=644)
    for x in range(26, 104, 8):
        sp.fill(s.rect(x, 62, x + 4, 68), "glass", mode="flat")
    for x in (4, 12, 116, 124):
        pine(sp, x, 74, 22, seed=645 + x)
    return sp


def crater_lake():
    """Crater Lake from the rim: deep blue water, Wizard Island, the cliffs all round."""
    sp = card()
    s = sp.s
    sky(sp, ["3c80d8", "5e9ae2", "94c0ea", "d8e8f2"], 0, 30)
    cloud(sp, 96, 10, 0.7)
    rim = s.poly([(-1, 36), (20, 28), (50, 30), (78, 26), (104, 30), (W + 1, 28), (W + 1, H + 1), (-1, H + 1)])
    sp.fill(rim, "steel", mode="vcyl", radius=6, texture=0.35, clump=1.8, seed=650, outline=False)
    lake = s.ellipse(64, 54, 62, 18)
    sp.fill(lake, "blue", mode="flat", bias=-0.25, outline=False)
    sp.put(lake & s.ellipse(64, 48, 58, 10), RAMPS["blue"][1], alpha=0.5)
    island = s.poly([(24, 56), (32, 46), (36, 44), (40, 46), (48, 56)])
    sp.fill(island, "leaf", mode="flat", texture=0.4, seed=651)
    sp.fill(s.poly([(33, 46), (36, 43.5), (39, 46)]), "brown", mode="flat")
    sp.fill(s.rect(-1, 70, W + 1, H + 1), "brown", mode="flat", outline=False, texture=0.3, seed=652)
    for x in (6, 18, 112, 124):
        pine(sp, x, H, 26, seed=653 + x)
    return sp


def live_oak(sp, x, base, size=1.0, seed=0):
    """A spreading live oak, wider than it is tall."""
    s = sp.s
    sp.fill(s.poly([(x - 1.5 * size, base), (x - 1 * size, base - 6 * size), (x + 1 * size, base - 6 * size),
                    (x + 1.5 * size, base)]), "wood", mode="vcyl")
    crown = s.ellipse(x, base - 9 * size, 10 * size, 4.5 * size) | s.ellipse(x - 5 * size, base - 7 * size, 6 * size, 3.5 * size) \
        | s.ellipse(x + 6 * size, base - 7.5 * size, 6 * size, 3.5 * size)
    sp.fill(crown, "green", mode="vcyl", radius=4, texture=0.45, clump=1.2, seed=seed)


def tx_san_antonio():
    """The Alamo's old limestone chapel with its curved top, live oaks beside it."""
    sp = card()
    s = sp.s
    sky(sp, ["4a8fd6", "6fa8e0", "9cc5ec", "d2e6f2"], 0, 58)
    cloud(sp, 24, 14, 1.0)
    cloud(sp, 104, 10, 0.8)
    ground(sp, 60, "leaf", seed=700)
    sp.fill(s.rect(-1, 64, W + 1, H + 1), "cream", mode="flat", outline=False, texture=0.3, seed=701)
    live_oak(sp, 14, 62, 1.1, seed=702)
    live_oak(sp, 114, 62, 1.0, seed=703)
    front = s.rect(34, 30, 94, 64)
    hump = s.poly([(48, 30), (52, 24), (58, 21), (64, 18), (70, 21), (76, 24), (80, 30)]) | s.ellipse(64, 20, 7, 4)
    sp.fill(front | hump, "cream", mode="vcyl", radius=6, texture=0.35, clump=1.2, seed=704)
    sp.fill(s.rect(57, 44, 71, 64) & ~s.below(64) | s.ellipse(64, 44, 7, 5) & s.above(44), "brown", mode="flat")
    sp.put(s.rect(63.5, 40, 64.5, 64), RAMPS["brown"][1])
    for x in (40, 82):
        sp.fill(s.rect(x, 34, x + 6, 42) | s.ellipse(x + 3, 34, 3, 2.4), "black", mode="flat", bias=0.3)
        sp.fill(s.rect(x, 48, x + 6, 58) | s.ellipse(x + 3, 48, 3, 2.4), "black", mode="flat", bias=0.3)
    for x in (38, 48, 78, 88):
        sp.put(s.rect(x, 32, x + 2, 62), RAMPS["cream"][2], alpha=0.8)
    sp.put(s.rect(34, 29, 94, 30.6), RAMPS["cream"][1])
    return sp


def tx_austin():
    """Dusk on the river: bats pouring out from under the bridge, the Capitol dome beyond."""
    sp = card()
    s = sp.s
    sky(sp, ["3e3f8a", "7a5aa0", "d27a8e", "f2a66e", "f8d08a"], 0, 50)
    # The Capitol dome and the skyline.
    for i, (x0, top, x1) in enumerate(((2, 32, 14), (14, 26, 22), (92, 24, 100), (100, 30, 112), (112, 20, 120))):
        building(sp, x0, top, x1, 50, "navy", windows="ffe08a", seed=710 + i, lit=0.3)
    sp.fill(s.rect(40, 38, 72, 50), "pink", mode="vcyl", radius=4, bias=-0.2)
    sp.fill(s.rect(49, 30, 63, 38), "pink", mode="vcyl", radius=3, bias=-0.1)
    for x in range(50, 63, 3):
        sp.put(s.rect(x, 31, x + 1, 37), RAMPS["pink"][1])
    dome = s.ellipse(56, 30, 6, 6) & s.above(30)
    sp.fill(dome | s.rect(55.2, 20, 56.8, 25), "pink", mode="vcyl", radius=3)
    sp.put(s.circle(56, 19.5, 1.2), RAMPS["gold"][3])
    water(sp, 54, H, ["3a3c74", "4d4f8c", "f2a66e"], seed=711)
    # The bridge: a long deck on low arches.
    deck = s.rect(-1, 48, W + 1, 52)
    sp.fill(deck, "black", mode="flat", bias=0.2)
    for x in range(4, W, 16):
        sp.fill(s.rect(x, 52, x + 3, 56), "black", mode="flat", bias=0.25)
    # Bats streaming up in a ribbon from under the bridge.
    rng = np.random.RandomState(712)
    for k in range(240):
        t = rng.rand()
        spread = 2 + t * 9
        x = 74 + t * 50 + 6 * math.sin(t * 7) + rng.randn() * spread * 0.6
        y = 49 - t * 44 + 3 * math.sin(t * 11 + 1) + rng.randn() * spread * 0.4
        sp.px([(int(x), int(y))], "1e1a2e")
        if rng.rand() < 0.3:
            sp.px([(int(x) - 1, int(y) - 1), (int(x) + 1, int(y) - 1)], "1e1a2e")
    return sp


def fredericksburg():
    """Peach orchard rows on the rolling Hill Country, a stand by the road."""
    sp = card()
    s = sp.s
    sky(sp, ["5b9edc", "82b6e4", "b0d2ee", "e2eef2"], 0, 44)
    sun(sp, 104, 12, 5)
    hills = s.poly([(-1, 46), (20, 40), (44, 44), (70, 38), (96, 43), (W + 1, 39), (W + 1, H + 1), (-1, H + 1)])
    sp.fill(hills, "leaf", mode="vcyl", radius=8, texture=0.4, clump=2, seed=720, outline=False)
    for row, (y, size) in enumerate(((50, 0.55), (58, 0.75), (68, 1.0))):
        for i in range(9 - row * 2):
            x = 8 + i * (16 + row * 6) + row * 5
            base = y + 2
            sp.fill(s.rect(x - 0.6 * size, base - 5 * size, x + 0.6 * size, base), "wood", mode="flat")
            crown = s.circle(x, base - 7 * size, 5 * size)
            sp.fill(crown, "green", mode="vcyl", radius=3, texture=0.4, seed=721 + row * 10 + i)
            for dx, dy in ((-2, -6), (2, -8), (0, -5), (3, -6)):
                sp.px([(int(x + dx * size), int(base + dy * size))], RAMPS["orange"][3])
    sp.fill(s.rect(-1, 72, W + 1, H + 1), "cream", mode="flat", outline=False, texture=0.3, seed=722)
    return sp


def enchanted_rock():
    """A great pink granite dome rising over the oaks."""
    sp = card()
    s = sp.s
    sky(sp, ["4c90d8", "74abe2", "a4cbec", "d6e8f2"], 0, 56)
    cloud(sp, 20, 12, 0.9)
    dome = s.ellipse(70, 62, 54, 40) & s.above(62)
    sp.fill(dome, "orange", mode="vcyl", radius=12, texture=0.45, clump=2.4, seed=730, bias=0.05)
    sp.put(dome, "d8a094", alpha=0.6)
    sp.put(dome & s.rect(70, 0, W + 1, H), "a8706c", alpha=0.35)
    for x0, y0, x1, y1 in ((40, 36, 52, 54), (78, 26, 92, 46), (98, 40, 108, 56)):
        sp.put(s.line([(x0, y0), (x1, y1)], 0.5) & dome, RAMPS["pink"][1], alpha=0.6)
    # A few hikers going up.
    for x, y in ((52, 40), (56, 37), (61, 34)):
        sp.px([(x, y), (x, y + 1)], "2a2440")
    ground(sp, 62, "green", seed=731)
    for x in (8, 30, 98, 120):
        live_oak(sp, x, 70, 0.8, seed=732 + x)
    return sp


def marfa():
    """Night on the grassland outside Marfa, the mystery lights glowing over the mountains."""
    sp = card()
    s = sp.s
    sky(sp, ["0f1230", "1c2148", "2c2f5e", "45407a"], 0, 54)
    rng = np.random.RandomState(740)
    for _ in range(70):
        sp.px([(rng.randint(0, W), rng.randint(0, 44))], "ffffff" if rng.rand() < 0.6 else "c8d0ff")
    peaks(sp, 54, [(-1, 50), (16, 44), (30, 48), (46, 42), (62, 47), (80, 45), (100, 49), (W + 1, 46)], "navy", seed=741)
    sp.fill(s.rect(-1, 54, W + 1, H + 1), "sage", mode="flat", outline=False, texture=0.4, seed=742, bias=-0.45)
    for x, y, c in ((40, 46, "ffe27a"), (58, 43, "ffd08a"), (63, 44, "fff4c0"), (92, 47, "ffb8a0")):
        sp.put(s.circle(x, y, 4.5), c, alpha=0.18)
        sp.put(s.circle(x, y, 2.6), c, alpha=0.4)
        sp.put(s.circle(x, y, 1.3), c, alpha=0.9)
        sp.px([(x, y)], "ffffff")
    # The viewing area's fence, and a lone yucca.
    for x in range(4, W, 10):
        sp.put(s.rect(x, 62, x + 1, 68), RAMPS["brown"][1])
    sp.put(s.rect(-1, 64, W + 1, 64.6), RAMPS["brown"][2])
    for i in range(9):
        a = math.pi + i * math.pi / 8
        sp.put(s.line([(110, 70), (110 + math.cos(a) * 6, 70 + math.sin(a) * 5)], 0.5), "2c3a30")
    return sp


def chisos_basin():
    """The Window: a notch in the ring of the Chisos Mountains, the desert glowing beyond at sunset."""
    sp = card()
    s = sp.s
    sky(sp, ["4a5aa6", "8a6aa8", "e08a7a", "f6b672", "fad890"], 0, 46)
    sp.fill(s.rect(-1, 44, W + 1, 56), "orange", mode="flat", outline=False, texture=0.3, seed=750, bias=0.2)
    left = s.poly([(-1, 8), (14, 4), (28, 12), (40, 22), (54, 40), (58, 60), (-1, 60)])
    right = s.poly([(W + 1, 6), (112, 10), (98, 16), (84, 26), (72, 40), (68, 60), (W + 1, 60)])
    sp.fill(left, "rust", mode="vcyl", radius=10, texture=0.45, clump=2, seed=751, outline=False)
    sp.fill(right, "rust", mode="vcyl", radius=10, texture=0.45, clump=2, seed=752, outline=False, bias=-0.15)
    sp.put(right & s.rect(84, 0, W + 1, H), RAMPS["rust"][1], alpha=0.4)
    ground(sp, 58, "sage", seed=753)
    for x in (16, 36, 92, 112):
        for i in range(9):
            a = math.pi + i * math.pi / 8
            sp.put(s.line([(x, 70), (x + math.cos(a) * 7, 70 + math.sin(a) * 6)], 0.6), RAMPS["sage"][2 + i % 2])
    sp.put(s.line([(64, 58), (60, 66), (66, 74), (62, H + 1)], 1.0), RAMPS["cream"][2])
    return sp


def santa_elena():
    """Santa Elena Canyon: the Rio Grande sliding out between sheer cliffs 1,500 feet high."""
    sp = card()
    s = sp.s
    sky(sp, ["3a86d4", "62a2de", "94c2ea", "cae2f0"], 0, 30)
    left = s.poly([(-1, 2), (40, 4), (52, 6), (56, 54), (-1, 56)])
    right = s.poly([(W + 1, 0), (84, 3), (70, 6), (66, 54), (W + 1, 56)])
    sp.fill(left, "orange", mode="vcyl", radius=10, texture=0.4, clump=2.2, seed=760, outline=False, bias=-0.15)
    sp.fill(right, "orange", mode="vcyl", radius=10, texture=0.4, clump=2.2, seed=761, outline=False, bias=-0.3)
    for y in range(10, 54, 7):
        sp.put(s.rect(-1, y, W + 1, y + 0.8) & (left | right), RAMPS["orange"][1], alpha=0.5)
    sp.fill(s.poly([(52, 6), (70, 6), (66, 54), (56, 54)]) & ~left & ~right, "orange", mode="flat", outline=False, bias=-0.55,
            texture=0.3, seed=765)
    water(sp, 54, 66, ["4a7a6a", "5c9080", "a8c8b0"], seed=762)
    sp.fill(s.poly([(-1, 58), (40, 60), (60, 66), (W + 1, 62), (W + 1, H + 1), (-1, H + 1)]) & s.below(64),
            "leaf", mode="flat", outline=False, texture=0.5, seed=763)
    sp.fill(s.rect(-1, 72, W + 1, H + 1), "cream", mode="flat", outline=False, texture=0.3, seed=764)
    return sp



# --- The Great Lakes ----------------------------------------------------------

def birch_tree(sp, x, base, height, seed=0):
    """A white birch: a slim pale trunk with dark marks and a light green crown."""
    s = sp.s
    sp.fill(s.rect(x - 0.9, base - height * 0.7, x + 0.9, base), "white", mode="vcyl")
    for k in range(3):
        y = base - 3 - k * height * 0.2
        sp.px([(int(x), int(y)), (int(x - 1), int(y))], OUTLINE)
    sp.fill(s.ellipse(x, base - height * 0.75, height * 0.28, height * 0.32), "leaf", mode="vcyl", radius=3,
            texture=0.4, clump=1.4, seed=seed)


def laker(sp, x0, x1, deck, hull="red", seed=0):
    """A Great Lakes freighter side on, bow to the left: the pilothouse at
    the bow, the engine house and stack at the stern, hatches between."""
    s = sp.s
    length = x1 - x0
    sp.fill(s.rect(x1 - length * 0.16, deck - 7, x1 - 1, deck), "white", mode="vcyl")
    sp.fill(s.rect(x1 - length * 0.11, deck - 12, x1 - length * 0.05, deck - 7), "black", mode="flat")
    sp.put(s.rect(x1 - length * 0.11, deck - 10.5, x1 - length * 0.05, deck - 9), RAMPS["red"][2])
    sp.fill(s.rect(x0 + 1, deck - 8, x0 + length * 0.12, deck), "white", mode="vcyl")
    sp.put(s.rect(x0 + 2, deck - 7, x0 + length * 0.12 - 1, deck - 5.5), RAMPS["glass"][2])
    for x in np.arange(x0 + length * 0.15, x1 - length * 0.18, 4.0):
        sp.put(s.rect(x, deck - 1.4, x + 2.6, deck), RAMPS["steel"][2])
    body = s.poly([(x0, deck), (x1, deck), (x1 - 1, deck + 6), (x0 + 3, deck + 6)])
    sp.fill(body, hull, mode="flat", bias=-0.05, seed=seed)
    sp.put(s.rect(x0 + 1, deck, x1, deck + 0.9), "ffffff")


def sleeping_bear():
    """The Sleeping Bear Dunes: a great sandy bluff dropping to the blue of Lake Michigan."""
    sp = card()
    s = sp.s
    sky(sp, ["3f86d8", "62a0e2", "93c0ec", "d0e6f4"], 0, 40)
    cloud(sp, 96, 12, 1.0)
    water(sp, 38, H, ["1e78a8", "2f9cc4", "9fe0ea"], seed=760)
    sp.put(s.rect(-1, 38, W + 1, 50), "39b4c8", alpha=0.35)
    dune = s.poly([(-1, 18), (20, 16), (44, 20), (62, 30), (84, 52), (96, 66), (104, H + 1), (-1, H + 1)])
    sp.fill(dune, "cream", mode="flat", outline=False, texture=0.35, clump=2, seed=761)
    sp.put(dune & s.poly([(44, 20), (62, 30), (84, 52), (96, 66), (104, H + 1), (70, H + 1), (40, 30)]), "d8b98a", alpha=0.6)
    sp.fill(s.poly([(-1, 16), (24, 14), (40, 18), (-1, 22)]), "leaf", mode="flat", outline=False, texture=0.5, seed=762)
    rng = np.random.RandomState(763)
    for _ in range(40):
        x, y = rng.randint(0, 50), rng.randint(24, H)
        if dune[y, x]:
            sp.put(s.line([(x, y), (x + rng.choice([-1, 1]), y - 3)], 0.4), RAMPS["sage"][2])
    # Climbers going up the slope.
    for x, y in ((70, 46), (74, 50), (79, 56)):
        sp.px([(x, y), (x, y + 1)], "2a2440")
        sp.px([(x, y - 1)], "e0503c")
    return sp


def traverse_city():
    """Rows of cherry trees on the hills above the blue of Grand Traverse Bay."""
    sp = card()
    s = sp.s
    sky(sp, ["4a90da", "72aae2", "a8cceb", "dceaf2"], 0, 34)
    cloud(sp, 28, 10, 0.9)
    water(sp, 30, 42, ["2766a8", "3a86c4", "b8e0f0"], seed=770)
    sp.fill(s.poly([(70, 30), (100, 26), (W + 1, 28), (W + 1, 32), (70, 32)]), "green", mode="flat", outline=False, seed=771)
    hill = s.poly([(-1, 44), (30, 40), (64, 42), (100, 38), (W + 1, 42), (W + 1, H + 1), (-1, H + 1)])
    sp.fill(hill, "leaf", mode="flat", outline=False, texture=0.4, clump=1.6, seed=772)
    rng = np.random.RandomState(773)
    for row, (y, size) in enumerate(((50, 3.2), (60, 4.2), (73, 5.6))):
        for x in np.arange(-2 + row * 4, W + 6, size * 3.6):
            crown = s.ellipse(x, y - size, size * 1.4, size)
            sp.fill(s.rect(x - 0.5, y - size * 0.3, x + 0.6, y + 0.8), "wood", mode="flat", outline=False)
            sp.fill(crown, "green", mode="vcyl", radius=2, texture=0.4, seed=774 + int(x) + row)
            for _ in range(int(size * 2)):
                cx, cy = x + rng.uniform(-size, size), y - size + rng.uniform(-size * 0.6, size * 0.6)
                sp.px([(int(cx), int(cy))], RAMPS["red"][3])
    return sp


def mackinaw_city():
    """The Mackinac Bridge striding across the Straits at sunset, five miles long."""
    sp = card()
    s = sp.s
    sky(sp, ["2e3c7a", "6a4e8e", "c86a7a", "f09a62", "f8cc7a"], 0, 50)
    sun(sp, 96, 44, 6, "fff0b0", "ffc070")
    water(sp, 50, H, ["24406e", "3a5f8e", "f4b070"], seed=780)
    sp.put(s.rect(88, 52, 104, H), "f8c27a", alpha=0.25)
    deck_y = 46
    towers = [(38, 14), (86, 14)]
    cable = s.line([(-1, 36), (38, 14), (50, 28), (62, 33), (74, 28), (86, 14), (W + 1, 36)], 1)
    sp.put(cable, "c8e0c0")
    for x in range(-1, W + 1, 3):
        y = 14 + ((x - 62) / 24.0) ** 2 * 19 if 38 <= x <= 86 else (36 - (x + 1) * 22 / 39 if x < 38 else 14 + (x - 86) * 22 / 42)
        sp.put(s.rect(x, y, x + 0.5, deck_y), "a8c8a0", alpha=0.8)
    for x, top in towers:
        sp.fill(s.rect(x - 2.5, top - 2, x - 0.5, deck_y + 10) | s.rect(x + 0.5, top - 2, x + 2.5, deck_y + 10), "green", mode="hcyl")
        for y in (top + 4, top + 14, top + 24):
            sp.put(s.rect(x - 2.5, y, x + 2.5, y + 1.2), RAMPS["green"][1])
    sp.fill(s.rect(-1, deck_y, W + 1, deck_y + 2.4), "green", mode="flat", bias=-0.1)
    sp.put(s.rect(-1, deck_y + 2.4, W + 1, deck_y + 3.2), RAMPS["black"][1])
    for x in range(4, W, 12):
        sp.fill(s.rect(x, deck_y + 3, x + 2.4, 58), "steel", mode="flat", bias=-0.2, outline=False)
    return sp


def sault_ste_marie():
    """The Soo Locks: a long freighter rising in the lock, the walls lined with watchers."""
    sp = card()
    s = sp.s
    sky(sp, ["4a8ed8", "6ea6e0", "a4c8ea", "d8e8f2"], 0, 40)
    cloud(sp, 30, 12, 1.1)
    cloud(sp, 100, 8, 0.7)
    for x in (4, 14, 24, 104, 116, 126):
        pine(sp, x, 40, 16, seed=790 + x)
    sp.fill(s.rect(-1, 38, W + 1, 42), "green", mode="flat", outline=False, texture=0.4, seed=791)
    # The lock: water between two concrete walls.
    sp.fill(s.rect(-1, 42, W + 1, 48), "steel", mode="flat", outline=False, texture=0.2, seed=795, bias=-0.05)
    water(sp, 48, 62, ["2c5a8a", "3e74a6", "a8d2ea"], seed=792)
    laker(sp, 10, 116, 52, hull="red", seed=793)
    sp.fill(s.rect(-1, 62, W + 1, H + 1), "steel", mode="flat", outline=False, texture=0.25, seed=794, bias=0.1)
    sp.put(s.rect(-1, 62, W + 1, 63.2), RAMPS["steel"][3])
    # Watchers along the near wall, and the yellow rail.
    sp.put(s.rect(-1, 64.5, W + 1, 65.4), RAMPS["gold"][3])
    rng = np.random.RandomState(796)
    for x in range(6, W - 4, 9):
        x += rng.randint(-2, 3)
        sp.px([(x, 66), (x, 67), (x, 68)], ["e0503c", "3a86c4", "f6d25c", "f0f0f0"][rng.randint(0, 4)])
        sp.px([(x, 65)], "f0c8a0")
    return sp


def tahquamenon_falls():
    """Tahquamenon Falls: a wide curtain of water the colour of root beer, foaming below."""
    sp = card()
    s = sp.s
    sky(sp, ["6a9ed6", "8ab4e0", "b8d2ea"], 0, 26)
    for x in range(-2, W + 4, 7):
        pine(sp, x, 30 + (x * 7) % 5, 18 + (x * 13) % 7, seed=800 + x)
    sp.fill(s.rect(-1, 28, W + 1, 34), "brown", mode="flat", outline=False, texture=0.35, seed=801)
    # The river above, the lip, and the falls.
    sp.fill(s.rect(-1, 32, W + 1, 38), "rust", mode="flat", outline=False, bias=-0.1)
    fall = s.poly([(-1, 37), (W + 1, 37), (W + 1, 58), (-1, 58)])
    sp.fill(fall, "wood", mode="vcyl", bias=-0.05, outline=False)
    rng = np.random.RandomState(802)
    for _ in range(70):
        x = rng.randint(0, W)
        sp.put(s.line([(x, 38 + rng.randint(0, 6)), (x, 44 + rng.randint(0, 14))], 0.4),
               ["f0d8b0", "fff4e0", "c88a4a"][rng.randint(0, 3)], alpha=0.7)
    sp.put(s.rect(-1, 37, W + 1, 38.5), "f6e4c0")
    sp.fill(s.rect(-1, 56, W + 1, 62), "white", mode="flat", outline=False, texture=0.3, seed=803)
    water(sp, 62, H, ["5a3a22", "7a5230", "f0d8b0"], seed=804)
    for x in (4, 118):
        pine(sp, x, H, 30, seed=805 + x)
    return sp


def munising():
    """Pictured Rocks: sandstone cliffs streaked with colour over clear green water, a kayak below."""
    sp = card()
    s = sp.s
    sky(sp, ["3a86d6", "62a0e0", "9cc4ea", "d6e8f2"], 0, 30)
    cloud(sp, 104, 9, 0.9)
    cliff = s.poly([(-1, 10), (60, 14), (96, 22), (W + 1, 26), (W + 1, 60), (-1, 60)])
    sp.fill(cliff, "cream", mode="vcyl", texture=0.4, clump=1.6, seed=810, outline=False)
    rng = np.random.RandomState(811)
    for i in range(18):
        x = 4 + i * 7 + rng.randint(-2, 3)
        color = ["c2603a", "e09a3a", "4a8a6a", "3a6aa0", "7a3a2a"][rng.randint(0, 5)]
        streak = s.poly([(x, 14 + i * 0.7), (x + 3, 14 + i * 0.7), (x + 2 + rng.randint(0, 3), 58), (x - 1, 58)]) & cliff
        sp.put(streak, color, alpha=0.55)
    sp.put(cliff & s.rect(-1, 52, W + 1, 60), "4a3a2a", alpha=0.35)
    sp.fill(s.poly([(-1, 8), (60, 12), (96, 20), (W + 1, 24), (W + 1, 27), (96, 23), (60, 15), (-1, 12)]), "green",
            mode="flat", outline=False, texture=0.5, seed=812)
    for x in range(2, W, 9):
        pine(sp, x, 11 + x * 0.11, 12, seed=813 + x)
    water(sp, 60, H, ["1a7a7a", "2aa0a0", "aaeee4"], seed=814)
    kayak = s.ellipse(44, 69, 8, 1.6)
    sp.fill(kayak, "gold", mode="flat")
    sp.px([(44, 66), (44, 67)], "e0503c")
    sp.put(s.line([(40, 63), (48, 71)], 0.4), RAMPS["black"][2])
    return sp


def copper_harbor():
    """Copper Harbor's lighthouse on the rocky tip of the Keweenaw, Lake Superior all round."""
    sp = card()
    s = sp.s
    sky(sp, ["2f6fc4", "4f8ad2", "86b2e2", "cfe2f2"], 0, 42)
    cloud(sp, 24, 14, 1.2)
    water(sp, 42, H, ["1a3f6e", "2c5c92", "b4d4ee"], seed=820)
    rock = s.poly([(30, 56), (52, 50), (80, 48), (112, 52), (W + 1, 54), (W + 1, H + 1), (24, H + 1)])
    sp.fill(rock, "rust", mode="flat", outline=False, texture=0.45, clump=1.6, seed=821)
    sp.fill(s.poly([(56, 50), (80, 47.5), (108, 51), (W + 1, 52), (W + 1, 56), (60, 54)]), "green", mode="flat",
            outline=False, texture=0.5, seed=822)
    stamp(sp, lighthouse(), 72, 50)
    sp.fill(s.rect(84, 40, 98, 50), "white", mode="vcyl")
    sp.fill(s.poly([(82, 40), (91, 34), (100, 40)]), "red", mode="flat")
    for x in (106, 114, 122):
        pine(sp, x, 52, 20, seed=823 + x)
    for x in (100, 110):
        birch_tree(sp, x, 54, 14, seed=826 + x)
    # A moose on the far shore.
    sp.put(s.ellipse(14, 44, 3, 1.4) | s.rect(12, 44, 12.8, 47) | s.rect(15.5, 44, 16.3, 47) | s.rect(16.4, 42, 18.6, 44), "3a2a22")
    return sp


def duluth():
    """Duluth's aerial lift bridge, its span raised for a freighter coming in off the lake."""
    sp = card()
    s = sp.s
    sky(sp, ["3c7ccc", "5c96d8", "92bce8", "d4e6f2"], 0, 46)
    cloud(sp, 30, 10, 0.9)
    # The city climbing the hill behind.
    hill = s.poly([(-1, 30), (40, 24), (90, 28), (W + 1, 22), (W + 1, 52), (-1, 52)])
    sp.fill(hill, "green", mode="flat", outline=False, texture=0.45, clump=1.4, seed=830)
    rng = np.random.RandomState(831)
    for _ in range(40):
        x, y = rng.randint(0, W - 4), rng.randint(30, 48)
        if hill[y, x]:
            sp.fill(s.rect(x, y, x + 3, y + 2.4), ["cream", "red", "white", "steel"][rng.randint(0, 4)], mode="flat", outline=False)
    water(sp, 52, H, ["1a3f6e", "2a5a92", "b0d0ec"], seed=832)
    # The towers, the raised span and its counterweights.
    for x in (30, 98):
        sp.fill(s.rect(x - 4, 10, x + 4, 62), "steel", mode="flat", bias=-0.15, outline=False)
        sp.put(s.rect(x - 3, 11, x + 3, 61) & ~(s.line([(x - 3, 11), (x + 3, 20)], 1) | s.line([(x + 3, 20), (x - 3, 29)], 1)
            | s.line([(x - 3, 29), (x + 3, 38)], 1) | s.line([(x + 3, 38), (x - 3, 47)], 1) | s.line([(x - 3, 47), (x + 3, 56)], 1)), "9cc0e8")
    span = s.rect(26, 10, 102, 16)
    sp.fill(span, "steel", mode="flat", bias=-0.2)
    sp.put(span & ~(s.rect(26, 11, 102, 15) & ~s.empty()), RAMPS["steel"][1])
    for x in range(30, 99, 6):
        sp.put(s.line([(x, 11), (x + 3, 15)], 1) | s.line([(x + 3, 11), (x, 15)], 1), RAMPS["steel"][1])
    sp.fill(s.rect(26, 16, 102, 18), "steel", mode="flat")
    sp.fill(s.rect(-1, 60, 26, 64) | s.rect(102, 60, W + 1, 64), "cream", mode="flat", outline=False, bias=-0.1)
    laker(sp, 40, 92, 62, hull="black", seed=833)
    return sp


# --- The Pioneer Trail ---------------------------------------------------------

def butte(sp, pts, ramp="cream", seed=0, bands=(), bias=-0.05):
    """A butte or bluff of pale clay and sandstone, with darker bands across it."""
    s = sp.s
    shape = s.poly(pts)
    sp.fill(shape, ramp, mode="vcyl", bias=bias, outline=False, texture=0.3, clump=1.4, seed=seed)
    for y in bands:
        sp.put(s.rect(-1, y, W + 1, y + 1) & shape, RAMPS[ramp][1])
    return shape


def prairie(sp, y, seed=0, ramp="sage"):
    """Rolling grassland from y down, with a few clumps of sage."""
    ground(sp, y, ramp, texture=0.4, seed=seed)
    rng = np.random.RandomState(seed + 1)
    bush = sage()
    for _ in range(5):
        stamp(sp, bush, rng.randint(6, W - 6), rng.randint(y + 6, H))


def pioneer_independence():
    """The courthouse square in Independence, with a covered wagon setting off."""
    sp = card()
    s = sp.s
    sky(sp, ["5b8fd0", "84aee0", "c2d8ee"], 0, 50)
    cloud(sp, 98, 12, 0.9)
    ground(sp, 58, "wood", texture=0.3, seed=901)
    # The red-brick courthouse with its white clock tower.
    sp.fill(s.rect(30, 26, 98, 58), "red", mode="flat", bias=-0.05)
    for x in range(36, 94, 8):
        sp.fill(s.rect(x, 32, x + 4, 39), "glass", mode="flat", outline=False)
        sp.fill(s.rect(x, 45, x + 4, 52), "glass", mode="flat", outline=False)
    sp.fill(s.poly([(26, 27), (64, 18), (102, 27)]), "white", mode="flat")
    sp.fill(s.rect(56, 6, 72, 20), "white", mode="vcyl")
    sp.fill(s.circle(64, 13, 4), "cream", mode="flat")
    sp.put(s.line([(64, 13), (64, 10.5)], 0.5) | s.line([(64, 13), (66, 13)], 0.5), OUTLINE)
    sp.fill(s.poly([(54, 6.5), (64, 0), (74, 6.5)]), "green", mode="flat")
    sp.fill(s.rect(58, 50, 70, 58), "brown", mode="flat")
    stamp(sp, covered_wagon(), 18, 74)
    stamp(sp, covered_wagon(), 112, 70)
    return sp


def pioneer_kearney():
    """Sandhill cranes in their thousands on the sandbars of the Platte at sunset."""
    sp = card()
    s = sp.s
    sky(sp, ["c46a6a", "e8956a", "f2c27a", "f6e0a8"], 0, 44)
    sun(sp, 92, 38, 6)
    ground(sp, 44, "sage", texture=0.35, seed=910)
    water(sp, 52, H, ["5d6f8c", "8f8fa8", "e8b890"], seed=911)
    rng = np.random.RandomState(912)
    for _ in range(10):
        x = rng.randint(0, W - 20)
        sp.fill(s.ellipse(x + 10, rng.randint(58, 76), rng.randint(8, 14), 1.6), "cream", mode="flat", outline=False)
    for _ in range(70):
        x, y = rng.randint(2, W - 2), rng.randint(54, 78)
        sp.put(s.rect(x, y - 3, x + 2, y), "6f6f78")
        sp.px([(x + 1, y - 4)], "c03a3a")
    for _ in range(14):
        x, y = rng.randint(4, W - 10), rng.randint(6, 30)
        sp.put(s.line([(x, y), (x + 3, y - 1.5), (x + 6, y)], 0.45), "4a3a48")
    return sp


def pioneer_chimney_rock():
    """Chimney Rock standing over the Platte valley, a wagon train going by."""
    sp = card()
    s = sp.s
    sky(sp, ["4a86cf", "78a8df", "b8d4ee", "e6eef4"], 0, 56)
    cloud(sp, 28, 14, 1.1)
    butte(sp, [(30, 58), (48, 44), (56, 40), (60, 39.5), (61, 14), (62.5, 6), (64, 4.5), (65.5, 6), (67, 14), (68, 39.5),
               (72, 40), (80, 44), (100, 58)], seed=920, bands=(18, 26, 34, 48))
    sp.fill(s.rect(61.5, 4, 66.5, 8), "white", mode="flat", outline=False)
    prairie(sp, 56, seed=921)
    for x in (24, 54, 84):
        stamp(sp, covered_wagon(), x, 72)
    return sp


def pioneer_scotts_bluff():
    """Scotts Bluff rising over Mitchell Pass, the old trail winding through."""
    sp = card()
    s = sp.s
    sky(sp, ["3e7fcc", "6a9edb", "b0cfee"], 0, 50)
    cloud(sp, 104, 10, 0.8)
    butte(sp, [(-1, 60), (-1, 18), (14, 12), (40, 11), (52, 16), (56, 30), (60, 60)], seed=930, bands=(20, 28, 38, 48))
    butte(sp, [(70, 60), (76, 26), (88, 18), (114, 16), (W + 1, 20), (W + 1, 60)], seed=931, bands=(24, 34, 46))
    prairie(sp, 58, seed=932)
    trail = s.poly([(52, 80), (60, 66), (64, 58), (68, 58), (70, 66), (64, 80)])
    sp.fill(trail, "wood", mode="flat", outline=False, bias=0.2)
    stamp(sp, covered_wagon(), 64, 66)
    return sp


def pioneer_fort_laramie():
    """Old Fort Laramie: the white two-storey officers' quarters and the parade ground."""
    sp = card()
    s = sp.s
    sky(sp, ["5a92d4", "8cb6e2", "cfe0ee"], 0, 44)
    butte(sp, [(-1, 46), (20, 36), (50, 40), (80, 34), (W + 1, 40), (W + 1, 48), (-1, 48)], ramp="sage", seed=940)
    ground(sp, 46, "sage", texture=0.35, seed=941)
    sp.fill(s.rect(18, 28, 98, 56), "white", mode="flat", bias=-0.05)
    sp.fill(s.rect(14, 24, 102, 29), "steel", mode="flat")
    sp.fill(s.rect(14, 40, 102, 42), "white", mode="flat", bias=-0.2)
    for x in range(22, 96, 10):
        sp.fill(s.rect(x, 31, x + 4, 37), "glass", mode="flat", outline=False)
        sp.fill(s.rect(x, 45, x + 4, 51), "glass", mode="flat", outline=False)
        sp.fill(s.rect(x - 2, 42, x - 1, 56), "white", mode="flat", bias=-0.2, outline=False)
    sp.fill(s.rect(110, 6, 111, 56), "steel", mode="flat", outline=False)
    sp.fill(s.rect(111, 6, 122, 13), "red", mode="flat", outline=False)
    sp.put(s.rect(111, 6, 116, 9.5), "2a4a8a")
    for y in (7.5, 10.5, 12.5):
        sp.put(s.rect(116, y, 122, y + 0.8), "ffffff")
    ground(sp, 58, "wood", texture=0.25, seed=942)
    return sp


def pioneer_independence_rock():
    """Independence Rock, a great whale of granite in the sagebrush, names painted on its side."""
    sp = card()
    s = sp.s
    sky(sp, ["3a7ccc", "6ea2dc", "aecbea", "d8e6f0"], 0, 54)
    cloud(sp, 96, 14, 1.0)
    rock = s.ellipse(58, 56, 52, 22) & s.above(58)
    sp.fill(rock, "steel", mode="vcyl", bias=0.15, texture=0.35, clump=1.6, seed=950, outline=False)
    rng = np.random.RandomState(951)
    for _ in range(16):
        x, y = rng.randint(20, 96), rng.randint(42, 56)
        if rock[y, x]:
            sp.put(s.rect(x, y, x + rng.randint(3, 7), y + 1), ["fff4d0", "c84a3a", "2a2238"][rng.randint(0, 3)])
    prairie(sp, 56, seed=952)
    stamp(sp, pronghorn(), 110, 72)
    return sp


def pioneer_south_pass():
    """South Pass: a wide, gentle saddle over the Divide, the Wind River peaks off to the north."""
    sp = card()
    s = sp.s
    sky(sp, ["2f6fc4", "5f96d6", "a6c8ea"], 0, 46)
    peaks = s.poly([(-1, 40), (10, 26), (18, 32), (28, 18), (38, 30), (46, 22), (56, 36), (64, 40), (-1, 44)])
    sp.fill(peaks, "steel", mode="vcyl", bias=0.05, outline=False)
    sp.put(peaks & s.above(27), "ffffff")
    sp.fill(s.poly([(-1, 44), (40, 38), (80, 42), (W + 1, 38), (W + 1, 52), (-1, 52)]), "sage", mode="flat", outline=False,
            texture=0.35, seed=960)
    prairie(sp, 50, seed=961)
    # The marker stone at the summit.
    sp.fill(s.rect(86, 52, 94, 68, r=1), "cream", mode="vcyl", bias=-0.1)
    sp.put(s.rect(87.5, 56, 92.5, 57) | s.rect(87.5, 59, 92.5, 60), RAMPS["cream"][1])
    stamp(sp, covered_wagon(), 46, 70)
    return sp


def pioneer_twin_falls():
    """Shoshone Falls pouring over a horseshoe of black basalt into the Snake River canyon."""
    sp = card()
    s = sp.s
    sky(sp, ["4886d0", "7cabe0", "c0d8ee"], 0, 22)
    walls = s.rect(-1, 16, W + 1, H + 1)
    sp.fill(walls, "black", mode="vcyl", bias=0.25, texture=0.4, clump=1.5, seed=970, outline=False)
    falls = s.poly([(20, 30), (108, 30), (104, 64), (24, 64)])
    sp.fill(falls, "white", mode="flat", outline=False, bias=-0.05)
    rng = np.random.RandomState(971)
    for _ in range(40):
        x = rng.randint(24, 104)
        sp.put(s.rect(x, 30, x + 1, 64) & falls, ["c8dcec", "ffffff"][rng.randint(0, 2)])
    sp.fill(s.rect(-1, 26, W + 1, 31), "sage", mode="flat", outline=False, texture=0.3, seed=972)
    water(sp, 64, H, ["1f5f6a", "2f7f7a", "e8f2f4"], seed=973)
    sp.put(s.ellipse(64, 64, 46, 5), "ffffff", alpha=0.6)
    return sp


def pioneer_boise():
    """Boise, the city of trees, green along its river under the brown foothills."""
    sp = card()
    s = sp.s
    sky(sp, ["4f8bd2", "86b2e2", "c8dcee"], 0, 40)
    sp.fill(s.poly([(-1, 34), (30, 22), (62, 28), (96, 18), (W + 1, 26), (W + 1, 46), (-1, 46)]), "wood", mode="flat",
            outline=False, bias=0.2, texture=0.3, seed=980)
    # The capitol dome among the trees.
    sp.fill(s.rect(44, 34, 84, 52), "cream", mode="flat", bias=0.1)
    sp.fill(s.ellipse(64, 30, 8, 7) & s.above(32), "cream", mode="vcyl", bias=0.1)
    sp.fill(s.rect(62.5, 18, 65.5, 24), "cream", mode="flat", bias=0.1)
    for x in range(48, 82, 5):
        sp.fill(s.rect(x, 38, x + 1.6, 50), "cream", mode="flat", bias=-0.15, outline=False)
    ground(sp, 52, "green", texture=0.35, seed=981)
    rng = np.random.RandomState(982)
    for x in list(range(4, 44, 9)) + list(range(88, 126, 9)):
        sp.fill(s.circle(x, rng.randint(46, 52), rng.randint(5, 8)), "leaf", mode="flat", outline=False, texture=0.4, seed=x)
    water(sp, 66, H, ["2c6a8a", "3e86a8", "c6e0ee"], seed=983)
    return sp


def pioneer_baker_city():
    """Flagstaff Hill above Baker City: the old ruts winding down the sage-covered slope to the valley."""
    sp = card()
    s = sp.s
    sky(sp, ["3f7fcc", "73a6de", "b6d2ec"], 0, 40)
    peaks = s.poly([(-1, 34), (16, 20), (30, 28), (48, 14), (66, 26), (84, 16), (104, 28), (W + 1, 22), (W + 1, 40), (-1, 40)])
    sp.fill(peaks, "navy", mode="vcyl", bias=0.25, outline=False)
    sp.put(peaks & s.above(22), "ffffff")
    sp.fill(s.rect(-1, 38, W + 1, 50), "green", mode="flat", outline=False, texture=0.4, seed=990)
    prairie(sp, 48, seed=991)
    ruts = s.line([(10, 80), (34, 70), (62, 62), (92, 56), (128, 52)], 1.2) | s.line([(14, 80), (38, 71), (64, 63.5), (94, 57.5), (128, 54)], 1.2)
    sp.put(ruts, RAMPS["wood"][2])
    return sp


def pioneer_the_dalles():
    """The Columbia River at The Dalles, wide and blue between dry brown hills, Mount Hood beyond."""
    sp = card()
    s = sp.s
    sky(sp, ["4a88d0", "7eaee0", "c2daee"], 0, 40)
    cone = s.poly([(70, 36), (90, 10), (94, 8), (98, 10), (118, 36)])
    sp.fill(cone, "steel", mode="vcyl", bias=0.2, outline=False)
    sp.put(cone & s.above(22), "ffffff")
    hills = s.poly([(-1, 40), (24, 28), (52, 36), (76, 30), (104, 38), (W + 1, 32), (W + 1, 52), (-1, 52)])
    sp.fill(hills, "wood", mode="flat", outline=False, bias=0.25, texture=0.35, seed=1000)
    water(sp, 50, 66, ["2a5c90", "3e78b0", "d0e4f2"], seed=1001)
    ground(sp, 66, "sage", texture=0.35, seed=1002)
    # A raft with a wagon on it, floating down the river.
    sp.fill(s.rect(30, 56, 52, 59), "wood", mode="flat")
    stamp(sp, covered_wagon(), 41, 58)
    return sp


def pioneer_oregon_city():
    """Willamette Falls at Oregon City, the end of the trail, firs on the bluffs."""
    sp = card()
    s = sp.s
    sky(sp, ["6c96c8", "98b8dc", "d0e0ec"], 0, 30)
    cloud(sp, 30, 10, 1.2)
    sp.fill(s.rect(-1, 22, W + 1, 44), "green", mode="flat", outline=False, texture=0.45, clump=1.4, seed=1010)
    for x in range(4, 128, 8):
        pine(sp, x, 30 + (x * 7) % 9, 16, seed=x)
    falls = s.poly([(-1, 44), (W + 1, 40), (W + 1, 56), (-1, 58)])
    sp.fill(falls, "white", mode="flat", outline=False, bias=-0.1)
    rng = np.random.RandomState(1011)
    for _ in range(50):
        x = rng.randint(0, W)
        sp.put(s.rect(x, 40, x + 1, 58) & falls, ["c0d8e8", "ffffff"][rng.randint(0, 2)])
    sp.fill(s.rect(-1, 40, W + 1, 44), "black", mode="flat", bias=0.3, outline=False)
    water(sp, 56, H, ["2a5470", "3c7090", "e0eef4"], seed=1012)
    sp.put(s.rect(-1, 56, W + 1, 60), "ffffff", alpha=0.6)
    return sp


def tetons(sp, y, seed=0, snow=True):
    """The Teton Range: a wall of jagged grey peaks, the Grand in the middle."""
    s = sp.s
    peaks = s.poly([(-1, y), (8, y - 12), (14, y - 9), (24, y - 26), (30, y - 20), (38, y - 38), (42, y - 34), (46, y - 40),
                    (52, y - 28), (60, y - 32), (70, y - 18), (80, y - 22), (92, y - 8), (104, y - 12), (W + 1, y - 2), (W + 1, y)])
    sp.fill(peaks, "steel", mode="vcyl", bias=0.0, texture=0.25, clump=1.5, seed=seed, outline=False)
    if snow:
        sp.put(peaks & s.above(y - 27), "ffffff", alpha=0.9)
        for x, h in ((26, 18), (40, 26), (58, 20), (78, 12)):
            sp.put(s.line([(x, y - h - 4), (x + 3, y - h + 10)], 0.6) & peaks, "f2f6fa")
    return peaks


def bigsky_jackson():
    """Jackson's town square: an arch of shed elk antlers, the boardwalk and the hills behind."""
    sp = card()
    s = sp.s
    sky(sp, ["3f7ccc", "78a8e0", "c4dcf0"], 0, 44)
    sp.fill(s.poly([(-1, 44), (20, 26), (40, 34), (70, 20), (100, 32), (W + 1, 24), (W + 1, 48), (-1, 48)]), "leaf",
            mode="flat", outline=False, texture=0.4, seed=1100)
    for x0 in (4, 74, 98):
        sp.fill(s.rect(x0, 40, x0 + 22, 60), "wood", mode="flat", texture=0.3, seed=x0, outline=False)
        sp.fill(s.rect(x0 - 1, 37, x0 + 23, 41), "brown", mode="flat", outline=False)
        sp.put(s.rect(x0 + 4, 46, x0 + 9, 53) | s.rect(x0 + 13, 46, x0 + 18, 53), "ffe9a0")
    ground(sp, 60, "cream", seed=1101)
    arch = s.empty()
    for k in range(17):
        a = math.pi * k / 16
        arch |= s.circle(50 - math.cos(a) * 18, 64 - math.sin(a) * 26, 3.2)
    arch &= ~s.ellipse(50, 66, 12, 21)
    sp.fill(arch, "cream", mode="flat", bias=-0.05, texture=0.45, clump=1.2, seed=1102)
    return sp


def bigsky_jenny_lake():
    """The Grand Teton rising straight up behind Jenny Lake."""
    sp = card()
    s = sp.s
    sky(sp, ["2f6cc0", "6a9ad8", "b8d4ee"], 0, 46)
    cloud(sp, 100, 10, 1.0)
    tetons(sp, 50, seed=1110)
    sp.fill(s.rect(-1, 46, W + 1, 54), "green", mode="flat", outline=False, texture=0.45, seed=1111)
    for x in range(2, 128, 7):
        pine(sp, x, 52 + (x * 5) % 4, 10, seed=x + 1110)
    water(sp, 56, H, ["1e5a8a", "3a86b8", "d8ecf8"], seed=1112)
    return sp


def bigsky_old_faithful():
    """Old Faithful going up, white against the blue, the inn's roof in the pines."""
    sp = card()
    s = sp.s
    sky(sp, ["3878c8", "74a4dc", "c0d8ee"], 0, 56)
    for x in range(0, 128, 6):
        pine(sp, x, 56, 12 + (x * 3) % 6, seed=x + 1120)
    sp.fill(s.poly([(92, 50), (104, 38), (116, 50)]), "brown", mode="flat", outline=False)
    sp.fill(s.rect(94, 50, 114, 56), "wood", mode="flat", outline=False)
    ground(sp, 56, "cream", seed=1121)
    plume = s.poly([(42, 64), (40, 40), (34, 24), (38, 12), (46, 6), (54, 10), (58, 22), (54, 40), (52, 64)])
    sp.fill(plume | s.circle(38, 16, 7) | s.circle(52, 12, 8) | s.circle(30, 26, 5) | s.circle(58, 24, 5), "white",
            mode="vcyl", bias=0.1, outline=False)
    sp.fill(s.poly([(44, 64), (45.5, 30), (48.5, 30), (50, 64)]), "white", mode="flat", outline=False, bias=0.2)
    sp.fill(s.ellipse(47, 65, 18, 4), "cream", mode="flat", outline=False, bias=0.15)
    stamp(sp, bison(), 92, 64)
    return sp


def bigsky_grand_prismatic():
    """Grand Prismatic Spring from above: rings of blue, green, yellow and orange in a cloud of steam."""
    sp = card()
    s = sp.s
    sky(sp, ["5a8ccc", "92b8e0", "d4e4f2"], 0, 24)
    for x in range(0, 128, 7):
        pine(sp, x, 24, 8, seed=x + 1130)
    ground(sp, 22, "cream", seed=1131)
    for (rx, ry), color in zip(((60, 24), (52, 20), (44, 17), (36, 14), (26, 10), (16, 6)),
                               ("b8502a", "ec8233", "e5c13a", "8cc06a", "3aa0c8", "1f6fae")):
        sp.put(s.ellipse(64, 52, rx, ry), color)
    sp.put(s.ellipse(50, 44, 30, 8), "ffffff", alpha=0.5)
    sp.put(s.ellipse(80, 50, 22, 5), "ffffff", alpha=0.35)
    return sp


def bigsky_canyon():
    """The Lower Falls dropping into the yellow-walled Grand Canyon of the Yellowstone."""
    sp = card()
    s = sp.s
    sky(sp, ["3c78c8", "76a6dc", "c2d8ee"], 0, 20)
    for x in range(0, 128, 6):
        pine(sp, x, 20, 9, seed=x + 1140)
    left = s.poly([(-1, 18), (40, 18), (50, 40), (54, 80), (-1, 81)])
    right = s.poly([(W + 1, 18), (80, 18), (72, 40), (70, 80), (W + 1, 81)])
    sp.fill(left | right, "gold", mode="vcyl", bias=0.1, texture=0.4, clump=1.5, seed=1141, outline=False)
    sp.put((left | right) & s.rect(-1, 30, W + 1, 34), RAMPS["orange"][2], alpha=0.6)
    sp.put((left | right) & s.rect(-1, 52, W + 1, 55), RAMPS["cream"][3], alpha=0.6)
    falls = s.poly([(56, 22), (66, 22), (66, 66), (56, 66)])
    sp.fill(falls, "white", mode="flat", outline=False)
    sp.fill(s.poly([(40, 18), (80, 18), (72, 40), (66, 22), (56, 22), (50, 40)]), "green", mode="flat", outline=False, seed=1142, texture=0.4)
    sp.fill(s.poly([(54, 66), (70, 66), (70, 81), (54, 81)]), "cyan", mode="vcyl", outline=False)
    sp.put(s.ellipse(61, 68, 10, 3), "ffffff", alpha=0.7)
    return sp


def bigsky_mammoth():
    """Mammoth Hot Springs: terraces of white travertine stepping down the hill."""
    sp = card()
    s = sp.s
    sky(sp, ["4a84cc", "84b0e0", "c8dcf0"], 0, 30)
    sp.fill(s.poly([(-1, 30), (30, 16), (70, 24), (100, 12), (W + 1, 22), (W + 1, 34), (-1, 34)]), "sage", mode="flat",
            outline=False, texture=0.4, seed=1150)
    sp.fill(s.rect(-1, 33, W + 1, H + 1), "cream", mode="flat", outline=False, bias=-0.1, texture=0.35, seed=1156)
    for k, (x0, x1, y) in enumerate(((10, 118, 34), (14, 108, 44), (22, 98, 54), (30, 90, 64), (40, 82, 72))):
        step = s.poly([(x0, y), (x1, y), (x1 + 4, y + 10), (x0 - 4, y + 10)])
        sp.fill(step, "white", mode="vcyl", bias=0.05, texture=0.2, seed=1151 + k, outline=False)
        sp.put(s.rect(x0, y + 1, x1, y + 3), ["d9b07a", "e8c088", "c48a5a"][k % 3], alpha=0.8)
        sp.put(s.rect(x0 + 4, y - 0.5, x1 - 4, y + 1), "7fc8e0", alpha=0.7)
    sp.put(s.ellipse(40, 30, 14, 5), "ffffff", alpha=0.45)
    return sp


def bigsky_helena():
    """Helena: the capitol's copper dome and the old cathedral spires under the hills."""
    sp = card()
    s = sp.s
    sky(sp, ["3f78c4", "7aa8dc", "c6dcf0"], 0, 48)
    sp.fill(s.poly([(-1, 46), (24, 30), (50, 38), (82, 22), (W + 1, 36), (W + 1, 50), (-1, 50)]), "sage", mode="flat",
            outline=False, texture=0.4, seed=1160)
    sp.fill(s.rect(-1, 48, W + 1, H + 1), "sage", mode="flat", outline=False, bias=-0.1, texture=0.35, seed=1163)
    for x in (30, 40):
        sp.fill(s.poly([(x, 52), (x, 24), (x + 3, 14), (x + 6, 24), (x + 6, 52)]), "steel", mode="vcyl", outline=False)
    sp.fill(s.rect(64, 44, 112, 62), "cream", mode="vcyl", outline=False)
    sp.fill(s.rect(80, 34, 96, 44), "cream", mode="vcyl", outline=False)
    sp.fill(s.ellipse(88, 34, 8, 8) & s.above(34), "green", mode="vcyl", bias=0.1, outline=False)
    for x in range(67, 110, 5):
        sp.put(s.rect(x, 48, x + 1.5, 60), RAMPS["cream"][1])
    building(sp, 2, 50, 24, 64, ramp="brown", seed=1161)
    ground(sp, 62, "leaf", seed=1162)
    return sp


def bigsky_lake_mcdonald():
    """Lake McDonald: red, green and blue pebbles under clear water, the peaks beyond."""
    sp = card()
    s = sp.s
    sky(sp, ["3470c0", "6c9cd8", "b8d4ee"], 0, 30)
    peaks = s.poly([(-1, 30), (14, 14), (26, 22), (44, 6), (60, 20), (78, 10), (96, 22), (112, 12), (W + 1, 24), (W + 1, 32), (-1, 32)])
    sp.fill(peaks, "steel", mode="vcyl", outline=False, texture=0.3, seed=1170)
    sp.put(peaks & s.above(14), "ffffff")
    sp.fill(s.rect(-1, 28, W + 1, 36), "green", mode="flat", outline=False, texture=0.45, seed=1171)
    water(sp, 36, 52, ["2a6c96", "4a8cb8", "d8ecf8"], seed=1172)
    sp.put(s.rect(-1, 52, W + 1, H + 1), "6fa9b8")
    rng = np.random.RandomState(1173)
    for _ in range(140):
        x, y = rng.randint(0, W), rng.randint(52, H)
        r = 1.2 + (y - 52) / 12
        color = ["b0443a", "4a8a4c", "3a5f9e", "c87a3a", "7a4a8a"][rng.randint(0, 5)]
        sp.put(s.ellipse(x, y, r * 1.3, r), color)
    sp.put(s.rect(-1, 52, W + 1, H + 1), "9fd8f0", alpha=0.25)
    return sp


def bigsky_logan_pass():
    """Logan Pass: a mountain goat on the meadow, the Garden Wall and Going-to-the-Sun Road behind."""
    sp = card()
    s = sp.s
    sky(sp, ["2e68bc", "6496d4", "b0ceec"], 0, 40)
    cloud(sp, 30, 12, 1.1)
    wall = s.poly([(-1, 44), (10, 20), (22, 26), (36, 8), (50, 18), (64, 12), (82, 26), (98, 16), (116, 28), (W + 1, 22), (W + 1, 50), (-1, 50)])
    sp.fill(wall, "steel", mode="vcyl", outline=False, texture=0.3, clump=1.5, seed=1180)
    sp.put(wall & s.above(18), "ffffff")
    sp.put(s.line([(-1, 40), (40, 34), (80, 38), (W + 1, 32)], 0.8), "8a8496")
    ground(sp, 48, "leaf", seed=1181)
    rng = np.random.RandomState(1182)
    for _ in range(60):
        x, y = rng.randint(0, W), rng.randint(50, H)
        sp.put(s.rect(x, y, x + 1, y + 1), ["fff28a", "f0a0c8", "ffffff", "c8a0f0"][rng.randint(0, 4)])
    stamp(sp, goat(), 70, 70)
    return sp


def bigsky_st_mary():
    """Wild Goose Island, a little tuft of trees in the wind-ruffled blue of St. Mary Lake."""
    sp = card()
    s = sp.s
    sky(sp, ["3a74c4", "78a6dc", "c4dcf0"], 0, 40)
    mts = s.poly([(-1, 42), (16, 18), (30, 28), (50, 10), (70, 26), (90, 14), (110, 30), (W + 1, 24), (W + 1, 44), (-1, 44)])
    sp.fill(mts, "steel", mode="vcyl", outline=False, texture=0.3, seed=1190)
    sp.put(mts & s.above(20), "ffffff")
    sp.put(mts & s.below(34), RAMPS["leaf"][1], alpha=0.7)
    water(sp, 42, H, ["1f4f86", "2f6aa8", "d0e4f4"], seed=1191)
    sp.fill(s.ellipse(64, 54, 9, 2.2), "cream", mode="flat", outline=False, bias=-0.1)
    for x in (58, 62, 66, 70):
        pine(sp, x, 54, 8 + (x % 3), seed=x + 1192)
    return sp


def atl_dunes(sp, y, seed=0):
    """A sandy dune line with sea oats along it."""
    s = sp.s
    dune = s.poly([(-1, y + 4), (20, y - 2), (44, y + 2), (70, y - 4), (96, y + 1), (W + 1, y - 2), (W + 1, H + 1), (-1, H + 1)])
    sp.fill(dune, "cream", mode="flat", outline=False, texture=0.35, clump=1.5, seed=seed)
    return dune


def atl_hatteras():
    """The black-and-white spiral of the Hatteras lighthouse above the dunes."""
    sp = card()
    s = sp.s
    sky(sp, ["3a7cc8", "78aade", "c8e0f2"], 0, 60)
    cloud(sp, 24, 14, 1.0)
    cloud(sp, 104, 22, 0.8)
    water(sp, 54, 70, ["2a6ea8", "3f8cc4", "e8f4fc"], seed=1201)
    atl_dunes(sp, 62, seed=1202)
    tower = s.poly([(58, 12), (70, 12), (73, 66), (55, 66)])
    sp.fill(tower, "white", mode="vcyl", outline=False)
    for k in range(5):
        y0 = 14 + k * 11
        sp.put(s.poly([(50, y0), (78, y0 + 6), (78, y0 + 11), (50, y0 + 5)]) & tower, RAMPS["black"][2])
    sp.fill(s.rect(57, 6, 71, 12), "gold", mode="flat", outline=False, bias=0.2)
    sp.fill(s.poly([(56, 6), (64, 1), (72, 6)]), "black", mode="flat", outline=False)
    sp.fill(s.rect(53, 64, 75, 70), "red", mode="flat", outline=False, bias=-0.1)
    for x in (12, 26, 96, 112):
        stamp(sp, seaoats(), x, 72 + x % 5)
    return sp


def atl_kitty_hawk():
    """A glider over the big sand hill at Kill Devil Hills, the granite monument on top."""
    sp = card()
    s = sp.s
    sky(sp, ["2f72c4", "6ea2da", "bcd8f0"], 0, 72)
    cloud(sp, 96, 12, 1.1)
    hill = s.ellipse(44, 80, 62, 30)
    sp.fill(hill, "leaf", mode="vcyl", outline=False, texture=0.45, seed=1211, bias=0.1)
    sp.fill(s.poly([(38, 52), (50, 52), (48, 32), (40, 32)]), "white", mode="vcyl", outline=False, bias=-0.1)
    sp.fill(s.poly([(39, 32), (44, 26), (49, 32)]), "white", mode="flat", outline=False, bias=-0.2)
    sp.fill(s.rect(-1, 70, W + 1, H + 1), "cream", mode="flat", outline=False, texture=0.35, seed=1212)
    stamp(sp, glider(0), 94, 44)
    return sp


def atl_beaufort_nc():
    """Wild ponies on the island across from Beaufort's sailboats."""
    sp = card()
    s = sp.s
    sky(sp, ["4a84cc", "88b2e0", "d4e4f2"], 0, 40)
    water(sp, 40, 66, ["2a6ea8", "4a8cc0", "e0f0fa"], seed=1221)
    for x in (24, 60, 98):
        sp.fill(s.poly([(x - 10, 44), (x + 10, 44), (x + 7, 48), (x - 7, 48)]), "white", mode="flat", outline=False, bias=-0.1)
        sp.fill(s.poly([(x, 20), (x, 43), (x + 11, 43)]), "white", mode="flat", outline=False)
        sp.put(s.rect(x - 0.5, 18, x + 0.5, 44), RAMPS["wood"][1])
    atl_dunes(sp, 58, seed=1222)
    for x, flip in ((40, 0), (76, 1)):
        body = s.ellipse(x, 66, 8, 3.6)
        neck = s.poly([(x + (6 if not flip else -6), 64), (x + (11 if not flip else -11), 57), (x + (14 if not flip else -14), 59), (x + (9 if not flip else -9), 66)])
        legs = s.rect(x - 6, 68, x - 4.6, 75) | s.rect(x + 4.6, 68, x + 6, 75)
        sp.fill(body | neck | legs, "brown", mode="vcyl", outline=False, bias=0.05 * flip)
        sp.put(s.line([(x + (9 if not flip else -9), 58), (x + (5 if not flip else -5), 63)], 0.8), RAMPS["black"][1])
    return sp


def atl_wilmington():
    """The riverfront at sunset, an old battleship moored across the Cape Fear River."""
    sp = card()
    s = sp.s
    sky(sp, ["3a4a8a", "a0608a", "f0a070", "ffd8a0"], 0, 52)
    sun(sp, 92, 40, 7)
    ship = s.poly([(14, 44), (90, 44), (84, 52), (20, 52)])
    sp.fill(ship, "steel", mode="flat", outline=False, bias=-0.2)
    sp.fill(s.rect(36, 34, 64, 44) | s.rect(46, 24, 54, 34) | s.rect(49, 14, 51, 24), "steel", mode="flat", outline=False, bias=-0.3)
    sp.put(s.rect(66, 41, 84, 42) | s.rect(18, 41, 32, 42), RAMPS["steel"][1])
    water(sp, 52, H, ["5a4a7a", "a06a7a", "ffc890"], seed=1231)
    sp.fill(s.rect(-1, 66, W + 1, 70), "wood", mode="flat", outline=False, texture=0.4, seed=1232)
    for x in range(4, 128, 20):
        sp.fill(s.rect(x, 70, x + 2, H + 1), "brown", mode="flat", outline=False)
    return sp


def atl_myrtle_beach():
    """The big wheel on the boardwalk and a long, crowded beach."""
    sp = card()
    s = sp.s
    sky(sp, ["2f78cc", "6aa8e0", "c4e0f4"], 0, 48)
    sun(sp, 18, 14, 6)
    cx, cy, r = 86, 30, 22
    ring = s.circle(cx, cy, r) & ~s.circle(cx, cy, r - 2)
    for k in range(12):
        a = 2 * math.pi * k / 12
        ring |= s.line([(cx, cy), (cx + math.cos(a) * r, cy + math.sin(a) * r)], 0.4)
    sp.put(ring, "f3f1fa")
    for k in range(12):
        a = 2 * math.pi * k / 12 + 0.13
        sp.put(s.rect(cx + math.cos(a) * r - 1.6, cy + math.sin(a) * r, cx + math.cos(a) * r + 1.6, cy + math.sin(a) * r + 3),
               ["d6404c", "e5a530", "4466cc", "4ba65a"][k % 4])
    sp.put(s.poly([(cx, cy), (cx - 10, 56), (cx + 10, 56)]) & ~s.poly([(cx, cy + 4), (cx - 7, 56), (cx + 7, 56)]), "c1c4d8")
    water(sp, 48, 58, ["2a74b0", "48a0d0", "f0fafe"], seed=1241)
    sp.fill(s.rect(-1, 58, W + 1, H + 1), "cream", mode="flat", outline=False, texture=0.3, seed=1242)
    rng = np.random.RandomState(1243)
    for _ in range(9):
        x, y = rng.randint(4, 124), rng.randint(62, 76)
        sp.put(s.poly([(x - 5, y), (x, y - 4), (x + 5, y)]), ["d6404c", "e5a530", "4466cc", "e8739a"][rng.randint(0, 4)])
        sp.put(s.rect(x, y, x + 0.8, y + 4), "6e3a2c")
    return sp


def atl_charleston():
    """Rainbow Row: pastel houses along the old harbour street."""
    sp = card()
    s = sp.s
    sky(sp, ["3c7cc8", "7aaade", "cce2f4"], 0, 60)
    cloud(sp, 30, 10, 0.9)
    colors = ["f7a0bd", "f9d48a", "a3d8c8", "c8b0ec", "f6b994", "9fc8ee", "f3f1fa", "b5ec98"]
    x = -2
    for k, c in enumerate(colors):
        w = 15 + (k * 7) % 5
        top = 22 + (k * 5) % 9
        sp.put(s.rect(x, top, x + w, 68), c)
        sp.put(s.rect(x, top - 2, x + w, top), "6e6a8a")
        for wy in (top + 5, top + 17, top + 29):
            for wx in (x + 3, x + w - 6):
                sp.put(s.rect(wx, wy, wx + 3, wy + 6), "3a3a5a")
                sp.put(s.rect(wx - 1, wy, wx, wy + 6) | s.rect(wx + 3, wy, wx + 4, wy + 6), "2e7349")
        x += w
    sp.fill(s.rect(-1, 68, W + 1, H + 1), "steel", mode="flat", outline=False, texture=0.3, seed=1251)
    stamp(sp, palm(), 120, 72)
    return sp


def atl_savannah():
    """A square under live oaks hung with grey moss."""
    sp = card()
    s = sp.s
    sky(sp, ["5a8ccc", "9cc0e4", "e0ecf6"], 0, 62)
    sp.fill(s.rect(52, 30, 76, 62), "cream", mode="vcyl", outline=False)
    sp.fill(s.poly([(50, 30), (64, 20), (78, 30)]), "cream", mode="flat", outline=False, bias=-0.2)
    for x in range(55, 76, 5):
        sp.put(s.rect(x, 34, x + 1.5, 60), RAMPS["cream"][1])
    ground(sp, 60, "leaf", seed=1261)
    sp.fill(s.rect(-1, 66, W + 1, 70), "cream", mode="flat", outline=False, bias=-0.1)
    canopy = s.ellipse(12, 14, 34, 16) | s.ellipse(116, 12, 32, 16) | s.ellipse(64, 2, 40, 10)
    sp.fill(canopy, "leaf", mode="vcyl", outline=False, texture=0.55, clump=1.4, seed=1262, bias=-0.15)
    sp.fill(s.poly([(14, 66), (20, 66), (22, 20), (12, 20)]) | s.poly([(108, 66), (114, 66), (116, 20), (106, 20)]),
            "brown", mode="vcyl", outline=False, texture=0.3, seed=1263)
    rng = np.random.RandomState(1264)
    for _ in range(40):
        x = rng.randint(0, W)
        y0 = 10 + rng.randint(0, 14)
        if canopy[min(H - 1, y0), x]:
            sp.put(s.line([(x, y0), (x + rng.uniform(-1, 1), y0 + rng.randint(6, 16))], 0.5), "a3ad8e", alpha=0.85)
    return sp


def atl_jekyll_island():
    """Driftwood Beach: bleached oak trunks lying on the sand at low tide."""
    sp = card()
    s = sp.s
    sky(sp, ["e8a070", "f4c890", "fbe6c0"], 0, 44)
    sun(sp, 96, 36, 8, color="fff4d0", glow="ffd8a0")
    water(sp, 44, 54, ["b08a7a", "d8a888", "fff0d8"], seed=1271)
    sp.fill(s.rect(-1, 54, W + 1, H + 1), "cream", mode="flat", outline=False, texture=0.3, seed=1272, bias=-0.1)
    trunk = s.poly([(16, 72), (56, 64), (60, 70), (18, 79)])
    branches = s.line([(40, 70), (34, 46), (28, 34)], 2.4) | s.line([(34, 48), (44, 36)], 1.6) | \
        s.line([(28, 36), (20, 28)], 1.3) | s.line([(54, 67), (70, 52)], 1.8) | s.line([(70, 52), (78, 46)], 1.2)
    sp.fill(trunk | branches, "white", mode="vcyl", outline=False, bias=-0.15, texture=0.35, seed=1273)
    sp.put(s.line([(12, 74), (6, 60)], 1.6) | s.line([(96, 70), (122, 65)], 2.0), RAMPS["white"][2])
    return sp


def atl_st_augustine():
    """The old stone fort's corner bastion and watchtower over Matanzas Bay."""
    sp = card()
    s = sp.s
    sky(sp, ["3474c4", "74a6dc", "c8e0f2"], 0, 50)
    cloud(sp, 100, 12, 1.0)
    water(sp, 44, H, ["2a74a8", "4892c4", "e8f6fc"], seed=1281)
    wall = s.poly([(-1, 34), (60, 34), (90, 52), (90, 72), (-1, 72)])
    sp.fill(wall, "cream", mode="vcyl", outline=False, texture=0.5, clump=1.2, seed=1282, bias=-0.05)
    sp.put(s.rect(-1, 34, 60, 37), RAMPS["cream"][4])
    for x in range(2, 60, 10):
        sp.put(s.rect(x, 30, x + 6, 34), RAMPS["cream"][2])
    sp.fill(s.rect(70, 30, 80, 44), "cream", mode="vcyl", outline=False, bias=-0.1)
    sp.fill(s.ellipse(75, 30, 6, 3), "cream", mode="flat", outline=False, bias=-0.25)
    sp.put(s.rect(73, 34, 77, 40), "3a3a5a")
    sp.put(s.rect(48, 14, 49, 34), RAMPS["wood"][1])
    sp.put(s.rect(49, 14, 60, 18), "d6404c")
    sp.put(s.rect(49, 18, 60, 22), "f7cf4a")
    sp.put(s.rect(49, 22, 60, 26), "d6404c")
    return sp


# --- The Lincoln Highway ----------------------------------------------------------


def lh_times_square():
    """Times Square at dusk: tall towers hung with bright signs, yellow cabs."""
    sp = card()
    s = sp.s
    sky(sp, ["2c2a5a", "5a3f7a", "a2577a", "e48a6a"], 0, 60)
    rng = np.random.RandomState(1401)
    for i, (x0, top, x1) in enumerate([(-2, 14, 18), (18, 4, 34), (34, 20, 48), (80, 18, 94), (94, 2, 112), (112, 12, 130)]):
        building(sp, x0, top, x1, 66, "navy", windows="ffe9a0", seed=1402 + i, lit=0.3)
    # The signs, in every colour, on the towers either side.
    colors = ["f24a6a", "ffd23a", "3ad6f2", "6af24a", "f29a3a", "c86af2"]
    for i, (x0, y0, w, h) in enumerate([(2, 22, 14, 8), (20, 10, 12, 14), (21, 30, 11, 6), (36, 28, 10, 9),
                                         (82, 26, 10, 7), (96, 8, 14, 10), (97, 22, 12, 12), (114, 18, 12, 9),
                                         (2, 40, 13, 6), (96, 40, 13, 7)]):
        c = colors[i % len(colors)]
        sp.put(s.rect(x0 - 1, y0 - 1, x0 + w + 1, y0 + h + 1), "1a1830")
        sp.put(s.rect(x0, y0, x0 + w, y0 + h), c)
        for _ in range(3):
            x = x0 + rng.randint(1, max(2, w - 3))
            y = y0 + rng.randint(1, max(2, h - 2))
            sp.put(s.rect(x, y, x + 2, y + 1), "ffffff")
    # The far end of the square, the street and the cabs.
    building(sp, 48, 30, 80, 66, "purple", windows="ffe9a0", seed=1410, lit=0.4)
    sp.put(s.rect(-1, 66, W + 1, H + 1), "3a3a4a")
    sp.put(s.rect(-1, 72, W + 1, 73), "e0b23a")
    for x in (20, 70, 104):
        cab = s.rect(x, 67, x + 14, 72, r=1.5) | s.rect(x + 3, 64.5, x + 10, 67.5, r=1)
        sp.fill(cab, "gold", mode="hcyl", bias=0.1)
        sp.put(s.rect(x + 4, 65.2, x + 9, 66.8), "9ad0ee")
        for wx in (x + 3, x + 11):
            sp.put(s.circle(wx, 72.5, 1.6), "1a1830")
    return sp


def lh_lancaster():
    """Farm country: a horse and buggy passing a stone barn and silos."""
    sp = card()
    s = sp.s
    sky(sp, ["6aa4dc", "9cc4e8", "d6e8f4"], 0, 48)
    cloud(sp, 30, 12, 1.0)
    cloud(sp, 96, 8, 0.8)
    sp.fill(s.ellipse(40, 56, 80, 12), "leaf", mode="flat", outline=False, texture=0.3, seed=1421, bias=0.1)
    ground(sp, 52, "leaf", seed=1422)
    # Rows of crops running away up the hill.
    for i in range(7):
        sp.put(s.line([(0, 56 + i * 3.4), (W, 54 + i * 3.8)], 0.5), RAMPS["green"][1])
    stamp(sp, barn(), 84, 54)
    stamp(sp, silo(), 104, 54)
    stamp(sp, silo(), 112, 53)
    # The road, and the buggy: a black box on tall wheels behind a brown horse.
    sp.put(s.rect(-1, 70, W + 1, 76), "6e6a64")
    sp.fill(s.rect(30, 56, 46, 68, r=1.5), "black", mode="hcyl", bias=0.2)
    sp.put(s.rect(32, 58, 38, 63), "3a3a4a")
    for cx in (33, 44):
        sp.put(s.circle(cx, 70, 4) & ~s.circle(cx, 70, 3), "1a1828")
        sp.put(s.line([(cx - 3, 70), (cx + 3, 70)], 0.3) | s.line([(cx, 67), (cx, 73)], 0.3), "4a4a5a")
    horse = s.ellipse(56, 63, 6, 3.2) | s.poly([(60, 62), (64, 56), (66, 57.5), (63, 63)])
    horse |= s.rect(51.5, 64, 52.8, 71) | s.rect(54, 64, 55.3, 71) | s.rect(58, 64, 59.3, 71) | s.rect(60, 64, 61.3, 71)
    sp.fill(horse, "brown", mode="flat", bias=0.05)
    sp.put(s.line([(46, 62), (52, 62)], 0.4), "2a2228")
    sp.put(s.rect(-1, 76, W + 1, H + 1), RAMPS["leaf"][2])
    return sp


def lh_gettysburg():
    """The battlefield: a split-rail fence, a cannon and the monuments on the ridge."""
    sp = card()
    s = sp.s
    sky(sp, ["7aaede", "a8c8ea", "e8eef4"], 0, 46)
    cloud(sp, 92, 12, 1.1)
    sp.fill(s.ellipse(64, 50, 90, 8), "green", mode="flat", outline=False, texture=0.3, seed=1431, bias=-0.1)
    for x in (12, 28, 46, 110, 120):
        sp.fill(s.ellipse(x, 42, 6, 5) | s.ellipse(x + 4, 44, 5, 4), "green", mode="vcyl", outline=False,
                texture=0.4, seed=1432 + x, bias=-0.15)
    # A monument with a figure on top, and a domed one along the ridge.
    sp.fill(s.rect(70, 26, 76, 46), "cream", mode="vcyl", bias=-0.05)
    sp.fill(s.rect(68, 44, 78, 48), "cream", mode="vcyl")
    sp.fill(s.rect(71.5, 20, 74.5, 26) | s.circle(73, 18.5, 1.6), "steel", mode="flat")
    sp.fill(s.rect(88, 36, 100, 48), "cream", mode="vcyl", bias=-0.1)
    sp.fill(s.ellipse(94, 36, 6, 4) & s.above(36), "sage", mode="vcyl")
    ground(sp, 48, "leaf", seed=1433)
    # The split-rail fence zig-zagging across the field.
    for i, x in enumerate(range(-4, W + 8, 12)):
        y = 60 + (i % 2) * 2
        sp.put(s.line([(x, y), (x + 12, y + (2 if i % 2 == 0 else -2))], 0.6), RAMPS["wood"][2])
        sp.put(s.line([(x, y - 3), (x + 12, y - 3 + (2 if i % 2 == 0 else -2))], 0.6), RAMPS["wood"][3])
    # A cannon on its wooden carriage.
    sp.fill(s.poly([(20, 66), (44, 62), (45, 64.5), (21, 69)]), "black", mode="vcyl", bias=0.2)
    sp.fill(s.rect(22, 67, 34, 70), "wood", mode="flat")
    sp.put(s.circle(30, 71, 4.5) & ~s.circle(30, 71, 3.5), RAMPS["wood"][1])
    sp.put(s.line([(26, 71), (34, 71)], 0.4) | s.line([(30, 67), (30, 75)], 0.4), RAMPS["wood"][2])
    return sp


def lh_pittsburgh():
    """Three rivers, yellow bridges, and the city's towers on the point."""
    sp = card()
    s = sp.s
    sky(sp, ["5a8ccc", "8cb4e0", "d8e6f2"], 0, 50)
    cloud(sp, 24, 10, 1.0)
    # The steep green hill across the river, with the incline running up it.
    sp.fill(s.poly([(70, 52), (100, 18), (W + 1, 14), (W + 1, 52)]), "green", mode="vcyl", outline=False,
            texture=0.4, seed=1441, bias=-0.1)
    sp.put(s.line([(82, 52), (112, 18)], 0.6), RAMPS["steel"][1])
    sp.fill(s.rect(94, 34, 100, 39), "red", mode="flat")
    # The towers on the point.
    for i, (x0, top, x1) in enumerate([(4, 24, 12), (12, 14, 20), (20, 26, 27), (27, 8, 34), (34, 20, 42), (42, 30, 50), (50, 22, 58)]):
        building(sp, x0, top, x1, 52, "steel" if i % 2 else "navy", windows="eaf6ff", seed=1442 + i, lit=0.3)
    water(sp, 52, H, ["2e5f7e", "3f7896", "a8cbe4"], seed=1450)
    # A yellow bridge with its suspension curves.
    sp.put(s.rect(-1, 58, 80, 60), "e8b830")
    for x0 in (0, 40):
        for k in range(21):
            t = k / 20
            x = x0 + t * 40
            y = 58 - 10 * (1 - (2 * t - 1) ** 2)
            sp.put(s.rect(x, y, x + 1.5, y + 1.2), "e8b830")
            if k % 4 == 0:
                sp.put(s.rect(x, y, x + 0.5, 58), "c89820")
    for x in (0, 40, 80):
        sp.put(s.rect(x - 1, 44, x + 1.5, 60), "c89820")
    return sp


def lh_ames():
    """The Iowa prairie: corn to the horizon and a bell tower over the trees."""
    sp = card()
    s = sp.s
    sky(sp, ["5a96d8", "8cb8e6", "dceaf4"], 0, 48)
    cloud(sp, 20, 14, 1.2)
    cloud(sp, 74, 8, 0.9)
    for x in range(-4, W + 4, 9):
        sp.fill(s.ellipse(x, 46, 7, 4.5), "green", mode="vcyl", outline=False, texture=0.4, seed=1460 + x, bias=-0.2)
    sp.fill(s.rect(92, 16, 100, 46), "brown", mode="vcyl", bias=0.05)
    sp.fill(s.poly([(91, 16), (96, 8), (101, 16)]), "sage", mode="flat")
    sp.put(s.rect(94, 20, 98, 26), "3a2a2a")
    sp.put(s.circle(96, 30, 2), "fff4d0")
    ground(sp, 48, "gold", seed=1461)
    # Rows of corn, tall in the front.
    rng = np.random.RandomState(1462)
    for row, y in enumerate((54, 60, 67, 75)):
        for x in range(-2, W + 2, 4 + row):
            h = 4 + row * 2.4
            sp.put(s.line([(x, y), (x + rng.uniform(-0.6, 0.6), y - h)], 0.4 + row * 0.15), RAMPS["leaf"][2 + row % 2])
            sp.put(s.line([(x, y - h * 0.5), (x + 2 + row, y - h * 0.8)], 0.3), RAMPS["leaf"][3])
            if row >= 2 and rng.rand() < 0.5:
                sp.put(s.ellipse(x + 0.8, y - h * 0.55, 0.8, 1.6), RAMPS["gold"][3])
    return sp


def lh_north_platte():
    """A big rail yard on the plains: long trains under a wide sky at sunset."""
    sp = card()
    s = sp.s
    sky(sp, ["4a5a9a", "9a6a9a", "e8906a", "f8c87a"], 0, 56)
    sun(sp, 96, 50, 7, color="fff0b0", glow="f8a060")
    ground(sp, 54, "sage", seed=1471)
    for y in (60, 66, 73):
        sp.put(s.rect(-1, y, W + 1, y + 0.6), "6a5a50")
        sp.put(s.rect(-1, y + 1.4, W + 1, y + 2), "6a5a50")
    colors = ["a8503a", "3a5a7a", "c89a3a", "5a6a4a", "8a3a3a"]
    for row, (y, x0) in enumerate(((60, -6), (66, 20), (73, -12))):
        for k in range(9):
            x = x0 + k * 17
            sp.put(s.rect(x, y - 7, x + 15, y, r=0.6), colors[(k + row) % len(colors)])
            sp.put(s.rect(x, y - 7, x + 15, y - 6), "2a2228", alpha=0.3)
            sp.put(s.circle(x + 3, y + 0.6, 1) | s.circle(x + 12, y + 0.6, 1), "2a2228")
    # A tall water tower against the sunset.
    sp.put(s.rect(20, 34, 21, 54) | s.rect(27, 34, 28, 54), "3a3040")
    sp.put(s.ellipse(24, 30, 7, 6), "3a3040")
    return sp


def lh_cheyenne():
    """Frontier days: a rodeo rider on a bucking horse, the grandstand behind."""
    sp = card()
    s = sp.s
    sky(sp, ["4a8ad6", "88b4e4", "d8e8f4"], 0, 42)
    cloud(sp, 100, 10, 1.0)
    sp.fill(s.rect(-1, 30, W + 1, 44), "cream", mode="flat", outline=False)
    for x in range(0, W, 4):
        sp.put(s.rect(x, 32, x + 2, 42), ["e86a5a", "4a6ad6", "f2d24a", "ffffff"][(x // 4) % 4])
    sp.put(s.rect(-1, 28, W + 1, 31), "8a3a3a")
    ground(sp, 44, "wood", seed=1481)
    sp.put(s.rect(-1, 52, W + 1, 53.5), RAMPS["wood"][4])
    for x in range(0, W, 10):
        sp.put(s.rect(x, 44, x + 1.2, 54), RAMPS["wood"][1])
    # The bucking horse rearing up, and its rider waving a hat.
    body = s.poly([(50, 64), (70, 52), (74, 56), (54, 68)]) | s.circle(52, 66, 4) | s.circle(72, 54, 4)
    neck = s.poly([(69, 52), (75, 42), (80, 44), (76, 55)]) | s.ellipse(80, 42, 4.2, 2.6)
    legs = s.line([(52, 67), (50, 76)], 1.2) | s.line([(56, 68), (57, 76)], 1.2) \
        | s.line([(72, 57), (78, 61), (81, 57)], 1.1) | s.line([(75, 55), (81, 56), (83, 52)], 1.1)
    sp.fill(body | neck | legs, "brown", mode="flat", bias=0.05)
    sp.put(s.line([(49, 63), (44, 69)], 1.0) | s.line([(74, 44), (71, 50)], 0.8), "2a2228")
    rider = s.rect(59, 42, 65, 54, r=1.5)
    sp.fill(rider, "blue", mode="flat")
    sp.put(s.circle(62, 39, 2.6), "f0b890")
    sp.put(s.line([(64, 44), (69, 34)], 0.8), "f0b890")
    sp.fill(s.ellipse(70, 32.5, 4, 1.4) | s.rect(68.5, 30, 71.5, 32.5), "wood", mode="flat")
    sp.put(s.line([(60, 54), (58, 60)], 0.9), "3a4a7a")
    return sp


def lh_salt_lake_city():
    """The city under the snowy Wasatch, the salt lake shining beyond."""
    sp = card()
    s = sp.s
    sky(sp, ["5a96d8", "8cb8e6", "d8e8f4"], 0, 40)
    peaks = s.poly([(-2, 44), (14, 20), (26, 30), (40, 12), (56, 28), (72, 16), (90, 30), (104, 18), (130, 40), (130, 50), (-2, 50)])
    sp.fill(peaks, "steel", mode="vcyl", outline=False, texture=0.3, seed=1491, bias=-0.1)
    snow = s.poly([(14, 20), (19, 26), (9, 26)]) | s.poly([(40, 12), (47, 21), (33, 21)]) | s.poly([(72, 16), (78, 23), (66, 23)]) \
        | s.poly([(104, 18), (110, 25), (98, 25)])
    sp.put(snow & peaks, "f4f6fa")
    ground(sp, 48, "sage", seed=1492)
    for i, (x0, top, x1) in enumerate([(34, 36, 42), (42, 30, 50), (50, 38, 56), (60, 34, 68), (68, 40, 74)]):
        building(sp, x0, top, x1, 56, "steel", windows="eaf6ff", seed=1493 + i, lit=0.25)
    # A domed hall on the hill, and the lake shining white with salt.
    sp.fill(s.rect(84, 44, 108, 56), "cream", mode="vcyl")
    sp.fill(s.ellipse(96, 44, 5, 5) & s.above(44), "cream", mode="vcyl", bias=0.1)
    sp.put(s.rect(95.5, 36, 96.5, 40), RAMPS["cream"][1])
    water(sp, 62, H, ["8ab0c8", "b8d4e4", "f4f8fa"], seed=1498)
    sp.put(s.rect(-1, 60, W + 1, 62), "efeadf")
    return sp


def lh_lake_tahoe():
    """A deep blue lake in the mountains, granite boulders and pines on the shore."""
    sp = card()
    s = sp.s
    sky(sp, ["4a8ad6", "7eaee2", "cfe2f4"], 0, 40)
    hills = s.poly([(-2, 42), (20, 22), (44, 34), (70, 16), (96, 32), (116, 20), (130, 30), (130, 44), (-2, 44)])
    sp.fill(hills, "green", mode="vcyl", outline=False, texture=0.35, seed=1501, bias=-0.2)
    sp.put(s.poly([(70, 16), (76, 22), (64, 22)]) & hills, "eef2f8")
    water(sp, 42, H, ["1a4e8a", "2264a8", "6aa6de"], seed=1502)
    # Granite boulders on the near shore.
    for x, y, r in ((6, 74, 8), (20, 78, 6), (98, 76, 9), (116, 72, 7)):
        sp.fill(s.ellipse(x, y, r, r * 0.7), "cream", mode="vcyl", bias=-0.25)
    for x, h in ((112, 40), (124, 46), (4, 34)):
        pine(sp, x, 70, h, seed=1503 + x)
    # A varnished wooden boat out on the water.
    sp.fill(s.poly([(48, 60), (76, 59), (72, 64), (52, 64)]), "wood", mode="hcyl", bias=0.1)
    sp.put(s.line([(50, 61), (74, 60.5)], 0.3), RAMPS["cream"][3])
    sp.put(s.line([(40, 62), (50, 62.5)], 0.4), "e4f0fa")
    return sp


def lh_lincoln_park():
    """The end of the road: the Golden Gate from the cliffs of Lincoln Park,
    with one of the highway's red, white and blue posts."""
    sp = card()
    s = sp.s
    sky(sp, ["6a9cd8", "9cc0e6", "dce8f4"], 0, 44)
    sp.put(s.rect(-1, 30, W + 1, 40), "e8eef4", alpha=0.55)
    sp.fill(s.poly([(70, 44), (96, 30), (W + 1, 28), (W + 1, 44)]), "green", mode="vcyl", outline=False,
            texture=0.3, seed=1511, bias=-0.15)
    water(sp, 44, H, ["2a5a86", "3a72a0", "a8cbe4"], seed=1512)
    # The bridge: two red towers and the long sweep of cable.
    red = "c8462e"
    for x in (20, 70):
        sp.put(s.rect(x, 14, x + 3, 50), red)
        sp.put(s.rect(x - 1, 22, x + 4, 23) | s.rect(x - 1, 32, x + 4, 33), red)
    sp.put(s.rect(-1, 42, 100, 44), red)
    for k in range(121):
        x = -10 + k * 0.92
        if x < 21:
            y = 40 - 25 * ((x + 10) / 30) ** 2
        elif x < 71:
            y = 40 - 25 * ((x - 46) / 25) ** 2
        else:
            y = 40 - 25 * ((101 - x) / 30) ** 2
        sp.put(s.rect(x, y, x + 1.3, y + 1), red)
        if k % 6 == 0 and y < 41:
            sp.put(s.rect(x, y, x + 0.5, 42), red, alpha=0.6)
    # The cliff in front, cypress trees and the marker post.
    sp.fill(s.poly([(-2, 62), (40, 58), (70, 66), (W + 1, 64), (W + 1, H + 1), (-2, H + 1)]), "leaf", mode="flat",
            outline=False, texture=0.35, seed=1513)
    sp.fill(s.ellipse(104, 52, 18, 6) | s.ellipse(116, 48, 12, 5), "green", mode="vcyl", outline=False,
            texture=0.4, seed=1514, bias=-0.25)
    sp.put(s.rect(104, 54, 106, 64) | s.rect(114, 52, 116, 64), RAMPS["wood"][1])
    stamp(sp, lh_marker(), 30, 72)
    return sp


# --- The Alaska Highway --------------------------------------------------------

def spruces(sp, xs, base, seed=0, scale=1.0):
    """A row of black spruce, the tall skinny trees of the north."""
    s = sp.s
    rng = np.random.RandomState(seed)
    for x in xs:
        h = rng.uniform(14, 24) * scale
        tree = s.empty()
        for i in range(5):
            y = base - h + i * h * 0.18
            w = 1.2 + i * 0.7 * scale
            tree |= s.poly([(x, y - 1), (x + w, y + h * 0.2), (x - w, y + h * 0.2)])
        sp.fill(tree | s.rect(x - 0.4, base - 2, x + 0.4, base), "green", mode="flat", outline=False,
                bias=-0.35 + rng.uniform(-0.05, 0.05))


def ak_dawson_creek():
    """Mile 0: the white milepost in the middle of the street, a grain elevator behind."""
    sp = card()
    s = sp.s
    sky(sp, ["5a96d8", "8cbce8", "d8eaf4"], 0, 50)
    cloud(sp, 30, 12, 1.1)
    cloud(sp, 104, 18, 0.8)
    # The old grain elevator, red with its name in white.
    sp.fill(s.rect(86, 14, 104, 54), "red", mode="vcyl", bias=-0.05)
    sp.fill(s.poly([(84, 14), (95, 6), (106, 14)]), "red", mode="flat", bias=-0.2)
    sp.put(s.rect(88, 20, 102, 22), "f4efe6")
    sp.fill(s.rect(104, 32, 116, 54), "red", mode="vcyl", bias=-0.15)
    for i, (x0, top, x1) in enumerate([(2, 38, 18), (18, 42, 34), (60, 40, 76)]):
        building(sp, x0, top, x1, 56, "brown", windows="fff1c0", seed=1600 + i, lit=0.3)
    ground(sp, 56, "steel", texture=0.15, seed=1601)
    sp.put(s.rect(-1, 64, W + 1, 65), "f2e6a0")
    # The milepost: a white cairn with flags on top and its big sign.
    sp.fill(s.rect(42, 34, 56, 70), "white", mode="vcyl", bias=0.05)
    sp.fill(s.rect(40, 68, 58, 72), "steel", mode="flat")
    sp.fill(s.rect(38, 22, 60, 32), "white", mode="flat")
    sp.put(s.rect(39, 23, 59, 26), "c8402e")
    sp.put(s.rect(43, 28, 55, 30), "2a2238")
    for x, color in ((44, "d8333f"), (54, "3a5fb0")):
        sp.put(s.rect(x, 8, x + 0.6, 22), "6a6a70")
        sp.put(s.rect(x + 0.6, 8, x + 6, 12), color)
    return sp


def ak_fort_nelson():
    """The Northern Rockies rising over the boreal forest, a river winding through."""
    sp = card()
    s = sp.s
    sky(sp, ["6aa0dc", "9cc4ea", "e2eef6"], 0, 44)
    peaks = s.poly([(-2, 40), (16, 22), (30, 30), (48, 14), (62, 28), (80, 18), (98, 30), (114, 20), (130, 34), (130, 46), (-2, 46)])
    sp.fill(peaks, "steel", mode="vcyl", outline=False, texture=0.3, seed=1610, bias=-0.05)
    snow = s.poly([(48, 14), (54, 21), (42, 21)]) | s.poly([(80, 18), (85, 23), (75, 23)]) | s.poly([(114, 20), (118, 25), (110, 25)])
    sp.put(snow & peaks, "f4f6fa")
    ground(sp, 44, "leaf", texture=0.45, seed=1611)
    spruces(sp, range(-2, W + 4, 5), 50, seed=1612, scale=0.6)
    # The river winding down through the forest.
    bend = [(64, 50), (56, 56), (72, 62), (50, 70), (64, H + 2)]
    sp.put(s.line(bend, 5), "4a7fae")
    sp.put(s.line(bend, 2), "8cbce0")
    spruces(sp, range(-4, 40, 7), H + 2, seed=1613, scale=1.4)
    spruces(sp, range(92, W + 6, 7), H + 2, seed=1614, scale=1.4)
    return sp


def ak_muncho_lake():
    """Jade-green Muncho Lake under the mountains, a stone sheep on the shore."""
    sp = card()
    s = sp.s
    sky(sp, ["5a8ed4", "8ab8e6", "d6e6f4"], 0, 40)
    cloud(sp, 92, 10, 1.0)
    peaks = s.poly([(-2, 42), (10, 16), (28, 34), (44, 8), (66, 32), (84, 12), (104, 30), (120, 18), (130, 26), (130, 44), (-2, 44)])
    sp.fill(peaks, "brown", mode="vcyl", outline=False, texture=0.35, seed=1620, bias=-0.15)
    snow = s.poly([(44, 8), (50, 16), (38, 16)]) | s.poly([(84, 12), (89, 18), (79, 18)]) | s.poly([(10, 16), (14, 22), (6, 22)])
    sp.put(snow & peaks, "f4f6fa")
    spruces(sp, range(-2, W + 4, 6), 46, seed=1621, scale=0.5)
    water(sp, 46, 70, ["1f7a6a", "2f9a86", "8ed8c4"], seed=1622)
    # The gravel shore in front.
    sp.fill(s.poly([(-2, 68), (60, 70), (W + 1, 66), (W + 1, H + 1), (-2, H + 1)]), "cream", mode="flat",
            outline=False, texture=0.5, clump=1, seed=1623, bias=-0.2)
    stamp(sp, sheep(), 30, 74)
    stamp(sp, fireweed(), 104, 78)
    stamp(sp, fireweed(), 116, 80)
    return sp


def ak_watson_lake():
    """The Sign Post Forest: thousands of signs from hometowns everywhere."""
    sp = card()
    s = sp.s
    sky(sp, ["5a96d8", "8cbce8", "d8eaf4"], 0, 44)
    cloud(sp, 20, 10, 0.9)
    spruces(sp, range(-2, W + 4, 6), 46, seed=1630, scale=0.8)
    ground(sp, 46, "leaf", texture=0.4, seed=1631)
    rng = np.random.RandomState(1632)
    colors = ["f2f2ea", "2f6f45", "3a5fb0", "d8333f", "e8b830", "f08a3a", "6a3a8a", "2a2238"]
    for k, x in enumerate(range(6, W, 14)):
        top = rng.uniform(10, 20)
        sp.fill(s.rect(x, top, x + 2, 76), "wood", mode="vcyl", bias=0.05)
        y = top + 1
        while y < 66:
            w = rng.uniform(6, 13)
            h = rng.uniform(2.4, 4.4)
            left = x - w * rng.uniform(0.2, 0.8)
            c = colors[rng.randint(len(colors))]
            sp.put(s.rect(left, y, left + w, y + h), c)
            sp.put(s.rect(left + 1, y + h * 0.4, left + w - 1, y + h * 0.4 + 0.6),
                   "2a2238" if c in ("f2f2ea", "e8b830") else "f2f2ea", alpha=0.7)
            y += h + rng.uniform(0.4, 1.4)
    return sp


def ak_whitehorse():
    """The sternwheeler S.S. Klondike on the bank of the Yukon River."""
    sp = card()
    s = sp.s
    sky(sp, ["5a90d6", "88b6e6", "d8e8f4"], 0, 40)
    hills = s.poly([(-2, 36), (24, 24), (52, 30), (80, 20), (108, 28), (130, 22), (130, 44), (-2, 44)])
    sp.fill(hills, "green", mode="vcyl", outline=False, texture=0.35, seed=1640, bias=-0.25)
    spruces(sp, range(-2, W + 4, 5), 44, seed=1641, scale=0.45)
    water(sp, 44, H, ["2a6a8a", "3f86a6", "a8d4e8"], seed=1642)
    # The boat: a white hull, two decks, a tall stack and the red paddle wheel at the stern.
    sp.fill(s.poly([(22, 52), (104, 52), (100, 60), (26, 60)]), "white", mode="hcyl", bias=0.05)
    sp.fill(s.rect(28, 44, 96, 52), "white", mode="flat", bias=0.1)
    sp.fill(s.rect(36, 37, 86, 44), "white", mode="flat", bias=0.15)
    sp.fill(s.rect(52, 32, 68, 37), "white", mode="flat", bias=0.2)
    for x in range(31, 95, 4):
        sp.put(s.rect(x, 46, x + 2, 49), "3a4a5a")
    for x in range(39, 85, 4):
        sp.put(s.rect(x, 39, x + 2, 41.5), "3a4a5a")
    sp.put(s.rect(26, 50.5, 102, 52), "2a2238")
    sp.fill(s.rect(60, 18, 64, 32), "black", mode="vcyl")
    sp.fill(s.rect(13, 45, 25, 60), "red", mode="flat", bias=-0.1)
    for y in (48, 51, 54, 57):
        sp.put(s.rect(13, y, 25, y + 0.6), RAMPS["red"][1])
    sp.put(s.rect(24, 62, 104, 63), "e4f0fa", alpha=0.5)
    return sp


def ak_tok():
    """The northern lights rippling over the spruce on a winter night."""
    sp = card()
    s = sp.s
    sky(sp, ["0e1430", "16224a", "1e3058", "26406a"], 0, 60)
    rng = np.random.RandomState(1650)
    for _ in range(70):
        sp.px([(rng.randint(0, W), rng.randint(0, 50))], "e8eefa" if rng.rand() < 0.7 else "a8b8e0")
    # Curtains of green light, violet at the top, swaying across the sky.
    for x in range(-2, W + 2):
        top = 14 + 7 * math.sin(x / 13.0) + 3 * math.sin(x / 5.3)
        length = 18 + 8 * math.sin(x / 9.0 + 1)
        sp.put(s.rect(x, top - 4, x + 1, top), "8a5ac8", alpha=0.35)
        sp.put(s.rect(x, top, x + 1, top + length * 0.4), "6af0b0", alpha=0.75)
        sp.put(s.rect(x, top + length * 0.4, x + 1, top + length), "3ac890", alpha=0.35)
    ground(sp, 64, "white", texture=0.15, seed=1651)
    sp.put(s.rect(-1, 64, W + 1, H + 1), "26406a", alpha=0.4)
    spruces(sp, range(-2, W + 4, 6), 66, seed=1652, scale=0.9)
    # A little log cabin with a lit window.
    sp.fill(s.rect(84, 60, 104, 72), "wood", mode="flat", bias=-0.35)
    sp.fill(s.poly([(82, 61), (94, 53), (106, 61)]), "white", mode="flat", bias=-0.2)
    sp.put(s.rect(90, 64, 94, 68), "ffd46a")
    sp.put(s.rect(98, 52, 100, 57), "3a2a2a")
    return sp


def ak_delta_junction():
    """The end of the Alaska Highway: its milepost, the pipeline zigzagging by."""
    sp = card()
    s = sp.s
    sky(sp, ["6aa0dc", "9cc4ea", "e2eef6"], 0, 44)
    peaks = s.poly([(-2, 40), (20, 26), (40, 34), (60, 22), (84, 34), (108, 24), (130, 32), (130, 46), (-2, 46)])
    sp.fill(peaks, "steel", mode="vcyl", outline=False, texture=0.3, seed=1660, bias=0.05)
    sp.put(s.poly([(20, 26), (26, 31), (14, 31)]) & peaks, "f4f6fa")
    sp.put(s.poly([(60, 22), (66, 28), (54, 28)]) & peaks, "f4f6fa")
    sp.put(s.poly([(108, 24), (114, 30), (102, 30)]) & peaks, "f4f6fa")
    ground(sp, 46, "sage", texture=0.4, seed=1661)
    spruces(sp, range(-2, W + 4, 7), 50, seed=1662, scale=0.5)
    # The pipeline on its supports, zigzagging away.
    zig = [(-2, 58), (30, 52), (60, 60), (96, 50), (W + 2, 56)]
    for a, b in zip(zig, zig[1:]):
        for t in np.linspace(0, 1, 6):
            x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
            sp.put(s.rect(x - 0.4, y, x + 0.4, y + 5), "6a6a70")
    sp.put(s.line(zig, 2.2), "b9bec4")
    sp.put(s.line([(x, y - 0.6) for x, y in zig], 0.6), "e8ecf0")
    # The end-of-highway post: brown with white words.
    sp.fill(s.rect(40, 62, 44, 78), "wood", mode="flat")
    sp.fill(s.rect(28, 50, 72, 64, r=1), "brown", mode="flat", bias=-0.1)
    sp.put(s.rect(30, 52, 70, 53), "f4efe6")
    sp.put(s.rect(32, 55, 68, 57), "f4efe6")
    sp.put(s.rect(40, 59, 60, 61), "f4efe6")
    sp.fill(s.rect(56, 62, 60, 78), "wood", mode="flat")
    return sp


def ak_fairbanks():
    """The midnight sun over the Chena River, a riverboat and a log cache on the bank."""
    sp = card()
    s = sp.s
    sky(sp, ["6a7ab8", "c88aa0", "f2b07a", "fbe0a0"], 0, 50)
    sun(sp, 92, 42, 6, color="fff4c0", glow="f8b070")
    hills = s.poly([(-2, 44), (30, 38), (64, 44), (98, 36), (130, 42), (130, 52), (-2, 52)])
    sp.fill(hills, "purple", mode="flat", outline=False, bias=-0.35)
    spruces(sp, range(-2, W + 4, 5), 52, seed=1670, scale=0.5)
    water(sp, 52, H, ["3a4a7a", "5a6a9a", "f6c890"], seed=1671)
    sp.put(s.rect(80, 54, 104, 56), "fff0b0", alpha=0.6)
    # A sternwheeler going by, and a cache on stilts on the near bank.
    sp.fill(s.poly([(36, 62), (76, 62), (73, 67), (39, 67)]), "white", mode="hcyl")
    sp.fill(s.rect(42, 56, 70, 62), "white", mode="flat", bias=0.1)
    sp.put(s.rect(54, 50, 57, 56), "2a2238")
    sp.fill(s.rect(30, 60, 36, 67), "red", mode="flat")
    sp.fill(s.poly([(-2, 72), (40, 74), (W + 1, 72), (W + 1, H + 1), (-2, H + 1)]), "leaf", mode="flat",
            outline=False, texture=0.4, seed=1672, bias=-0.3)
    stamp(sp, cache(), 112, 78)
    return sp


# --- The Road to Hana -----------------------------------------------------------

def jungle(sp, base, seed=0, ramp="leaf", height=10):
    """A bank of rainforest: lumpy green crowns in two shades."""
    s = sp.s
    rng = np.random.RandomState(seed)
    crowns = s.empty()
    for x in range(-4, W + 6, 6):
        crowns |= s.circle(x + rng.uniform(-2, 2), base - rng.uniform(height * 0.4, height), rng.uniform(4, 7))
    crowns |= s.rect(-1, base - height * 0.5, W + 1, base + 1)
    sp.fill(crowns, ramp, mode="flat", outline=False, texture=0.5, clump=1.2, seed=seed, bias=-0.25)


def haleakala(sp, base, colour="6f8f6a"):
    """Haleakala's long gentle slope rising off to the right, clouds round its waist."""
    s = sp.s
    slope = s.poly([(-2, base), (30, base - 6), (70, base - 16), (104, base - 24), (130, base - 28), (130, base + 1), (-2, base + 1)])
    sp.put(slope, colour)
    sp.put(slope & s.below(base - 4), "5f7f5a")
    for x, y in ((80, base - 22), (106, base - 26)):
        cloud(sp, x, y, 0.9, color="f4f6fa", shade="d6dde8")


def hi_kahului():
    """Mile 0: palms along Kahului harbour, Haleakala rising green behind."""
    sp = card()
    s = sp.s
    sky(sp, ["5a9ae0", "8cc2ee", "d4ecf8"], 0, 46)
    sun(sp, 22, 14, 5)
    haleakala(sp, 46)
    water(sp, 46, 60, ["1f6fb0", "2f8fd0", "a8e0f4"], seed=1700)
    sp.fill(s.rect(-1, 58, W + 1, 62), "cream", mode="flat", outline=False, texture=0.4, seed=1701)
    ground(sp, 62, "leaf", texture=0.35, seed=1702)
    sp.put(s.rect(-1, 70, W + 1, 76), "5a5a66")
    sp.put(s.rect(6, 72.6, 20, 73.4) | s.rect(40, 72.6, 54, 73.4) | s.rect(74, 72.6, 88, 73.4) | s.rect(108, 72.6, 122, 73.4), "f4efe6")
    for x in (14, 44, 92, 118):
        stamp(sp, palm(), x, 70)
    # A little white ship at the pier.
    sp.fill(s.poly([(54, 52), (78, 52), (76, 56), (56, 56)]), "white", mode="hcyl")
    sp.fill(s.rect(60, 48, 72, 52), "white", mode="flat", bias=0.1)
    sp.put(s.rect(65, 45, 67, 48), "c8402e")
    return sp


def hi_paia():
    """Pa'ia's painted wooden storefronts under the palms, a surfboard on a roof rack."""
    sp = card()
    s = sp.s
    sky(sp, ["58a0e4", "8cc6f0", "d8eef8"], 0, 40)
    cloud(sp, 96, 10, 1.1)
    for i, (x0, x1, top, colour) in enumerate(((2, 30, 30, "gold"), (32, 60, 26, "cyan"), (62, 92, 32, "pink"),
                                                 (94, 126, 28, "green"))):
        front = s.rect(x0, top, x1, 64)
        sp.fill(front, colour, mode="flat", bias=-0.05, texture=0.15, seed=1710 + i)
        sp.fill(s.rect(x0 - 1, top + 9, x1 + 1, top + 12), "white", mode="flat", bias=0.1)  # the awning
        for wx in range(x0 + 3, x1 - 4, 8):
            sp.fill(s.rect(wx, top + 15, wx + 5, top + 23), "glass", mode="flat")
        sp.put(s.rect(x0 + 4, top + 3, x1 - 4, top + 6), "f4efe6")
        sp.fill(s.rect((x0 + x1) / 2 - 2.5, 54, (x0 + x1) / 2 + 2.5, 64), "brown", mode="flat")
    ground(sp, 64, "steel", texture=0.15, seed=1714)
    sp.put(s.rect(-1, 64, W + 1, 66), "cdbf9c")
    # A little car parked out front with a surfboard on top.
    sp.fill(s.rect(44, 66, 76, 74, r=2), "red", mode="vcyl")
    sp.fill(s.rect(50, 62, 70, 67, r=2), "red", mode="vcyl", bias=0.1)
    sp.fill(s.rect(52, 63, 68, 66), "glass", mode="flat", outline=False)
    sp.fill(s.ellipse(60, 60.5, 16, 1.4), "white", mode="hcyl")
    sp.put(s.rect(50, 60, 70, 61), "2fb5c8")
    for x in (50, 70):
        sp.fill(s.circle(x, 74, 3), "black", radius=2)
    stamp(sp, palm(), 10, 70)
    stamp(sp, palm(), 116, 72)
    return sp


def hi_keanae():
    """The Ke'anae peninsula: taro patches on black lava, the surf bursting white."""
    sp = card()
    s = sp.s
    sky(sp, ["5a94d8", "90c0e8", "dcecf6"], 0, 34)
    cloud(sp, 30, 10, 1.2, color="f4f6fa", shade="d6dde8")
    # The green cliffs behind, cut by valleys.
    cliffs = s.poly([(-2, 40), (10, 18), (30, 14), (46, 26), (64, 12), (88, 20), (100, 10), (130, 16), (130, 44), (-2, 44)])
    sp.fill(cliffs, "leaf", mode="vcyl", outline=False, texture=0.5, clump=1.2, seed=1720, bias=-0.2)
    water(sp, 40, H, ["1f5f9a", "2f7fbe", "a0d8f0"], seed=1721)
    # The lava peninsula and the bright taro patches on it.
    lava = s.poly([(-2, 54), (40, 48), (84, 50), (112, 58), (104, 66), (70, 70), (20, 70), (-2, 68)])
    sp.fill(lava, "black", mode="flat", outline=False, texture=0.5, clump=1, seed=1722, bias=0.05)
    for x0, y0, x1, y1 in ((8, 54, 28, 60), (30, 52, 54, 58), (56, 54, 80, 61), (14, 61, 40, 67), (44, 61, 70, 67)):
        sp.fill(s.rect(x0, y0, x1, y1), "leaf", mode="flat", outline=False, texture=0.55, clump=0.8, seed=x0, bias=0.15)
    # The little stone church, and the surf bursting on the point.
    sp.fill(s.rect(82, 50, 94, 58), "cream", mode="flat")
    sp.fill(s.poly([(81, 50), (88, 45), (95, 50)]), "red", mode="flat")
    for x, y, r in ((108, 58, 5), (114, 55, 4), (100, 66, 4)):
        sp.put(s.circle(x, y, r), "f4f8fc")
        sp.put(s.circle(x + 1, y + 1, r * 0.6), "d6e6f2")
    stamp(sp, banana(), 12, H)
    return sp


def hi_waianapanapa():
    """The black-sand beach at Wai'anapanapa: turquoise water, a sea arch and palms."""
    sp = card()
    s = sp.s
    sky(sp, ["4c90dc", "86c0ee", "d6ecf8"], 0, 40)
    cloud(sp, 100, 12, 1.0)
    water(sp, 36, 62, ["17608f", "2ea6c0", "b0eaf0"], seed=1730)
    # The lava headland with its arch.
    head = s.poly([(70, 62), (78, 40), (96, 34), (118, 38), (130, 44), (130, 62)])
    sp.fill(head & ~s.ellipse(98, 58, 7, 9), "black", mode="flat", outline=False, texture=0.5, clump=1, seed=1731, bias=0.1)
    sp.fill(s.poly([(78, 40), (96, 34), (118, 38), (124, 42), (90, 41)]), "leaf", mode="flat", outline=False,
            texture=0.5, seed=1732)
    # The black sand, glittering, and the foam along its edge.
    sand = s.poly([(-2, 62), (40, 58), (70, 60), (W + 1, 64), (W + 1, H + 1), (-2, H + 1)])
    sp.fill(sand, "black", mode="flat", outline=False, texture=0.6, clump=0.6, seed=1733, bias=0.15)
    sp.put(s.line([(-2, 61.5), (40, 57.5), (70, 59.5), (W + 1, 63.5)], 1.2), "f2f8fc")
    rng = np.random.RandomState(1734)
    for _ in range(40):
        x, y = rng.randint(0, W), rng.randint(66, H)
        sp.px([(x, y)], "8a8a9a")
    stamp(sp, palm(), 14, 64)
    stamp(sp, palm(), 34, 62)
    return sp


def hi_hana_town():
    """Hana Bay: a crescent of sand, the pier and the red cinder cone of Ka'uiki Head."""
    sp = card()
    s = sp.s
    sky(sp, ["5a9ae0", "92c6ee", "dceef8"], 0, 40)
    cloud(sp, 24, 12, 1.0)
    cloud(sp, 80, 8, 0.8)
    jungle(sp, 44, seed=1740, height=12)
    water(sp, 44, 64, ["1f6fb0", "2f9fd0", "b0e4f4"], seed=1741)
    cone = (s.ellipse(112, 58, 22, 22) | s.ellipse(124, 50, 10, 16)) & s.above(64)
    sp.fill(cone, "rust", mode="flat", outline=False, texture=0.4, seed=1742, bias=-0.05)
    sp.fill(cone & s.above(44), "leaf", mode="flat", outline=False, texture=0.5, seed=1743)
    sp.fill(s.rect(60, 54, 92, 57), "wood", mode="hcyl")
    for x in range(62, 92, 6):
        sp.fill(s.rect(x, 57, x + 1.4, 64), "wood", mode="flat", outline=False)
    sand = s.poly([(-2, 60), (30, 64), (70, 66), (W + 1, 66), (W + 1, H + 1), (-2, H + 1)])
    sp.fill(sand, "cream", mode="flat", outline=False, texture=0.4, seed=1744)
    # An outrigger canoe pulled up on the sand.
    sp.fill(s.poly([(30, 70), (70, 70), (66, 74), (34, 74)]), "red", mode="hcyl")
    sp.fill(s.rect(32, 76, 68, 77.5), "wood", mode="flat")
    for x in (40, 60):
        sp.put(s.line([(x, 71), (x + 1, 76.5)], 0.8), "6b4a2a")
    stamp(sp, palm(), 10, 66)
    return sp


def hi_kipahulu():
    """The Pools of 'Ohe'o: waterfalls stepping down through the rocks to the sea, bamboo above."""
    sp = card()
    s = sp.s
    sky(sp, ["5c98dc", "92c4ec", "dceaf6"], 0, 30)
    cloud(sp, 40, 10, 1.1, color="f4f6fa", shade="d6dde8")
    jungle(sp, 34, seed=1750, height=14)
    for x in (100, 112, 122):
        stamp(sp, bamboo(), x, 40)
    rock = s.rect(-1, 34, W + 1, H + 1)
    sp.fill(rock, "black", mode="flat", outline=False, texture=0.5, clump=1.2, seed=1751, bias=0.2)
    # The pools, stepping down, each spilling into the next.
    for i, (x0, y0, x1, y1) in enumerate(((50, 36, 74, 42), (38, 46, 70, 53), (24, 57, 64, 65), (6, 69, 58, 78))):
        sp.fill(s.ellipse((x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2), "cyan", mode="flat",
                outline=False, bias=-0.1 - 0.05 * i)
        sp.put(s.ellipse((x0 + x1) / 2 - 2, y0 + 1.5, (x1 - x0) / 4, 0.8), "e6f6fc")
    for x, y0, y1 in ((60, 41, 48), (52, 52, 59), (40, 64, 71)):
        sp.put(s.rect(x - 2, y0, x + 2, y1), "e6f6fc")
        sp.put(s.rect(x - 1, y0, x, y1), "a8dcf0")
    # The ferns and ginger on the rocks.
    for x, y in ((84, 52), (92, 66), (100, 76), (78, 72)):
        sp.fill(s.ellipse(x, y, 7, 3), "leaf", mode="flat", outline=False, texture=0.5, seed=x, bias=0.05)
    sp.fill(s.circle(94, 64, 1.6), "red", mode="flat", outline=False)
    stamp(sp, banana(), 116, H)
    return sp


def rockies(sp, base, points, rock="steel", snow="f4f6fa", seed=0, bias=-0.1):
    """Grey limestone peaks with snow lying in the gullies and on the tops."""
    s = sp.s
    shape = s.poly([(-2, base)] + points + [(W + 2, base)])
    sp.fill(shape, rock, mode="vcyl", outline=False, texture=0.4, clump=1.4, seed=seed, bias=bias)
    for x, y in points:
        if y < base - 12:
            cap = s.poly([(x - 6, y + 7), (x, y), (x + 6, y + 7), (x + 2, y + 5.5), (x, y + 9), (x - 2, y + 5.5)])
            sp.put(cap & shape, snow)
    return shape


def ab_banff():
    """The Banff Springs Hotel, a castle in the spruce, Mount Rundle behind and the Bow below."""
    sp = card()
    s = sp.s
    sky(sp, ["4a86d0", "84b4e6", "d4e6f4"], 0, 40)
    cloud(sp, 28, 10, 0.9)
    # Rundle's long tilted slab.
    rockies(sp, 46, [(-2, 40), (40, 30), (82, 12), (96, 16), (120, 34), (W + 2, 40)], seed=1800)
    spruces(sp, range(-2, W + 4, 5), 54, seed=1801, scale=0.7)
    # The hotel: stone walls, green copper roofs, rows of lit windows.
    for x0, top, x1 in ((30, 34, 44), (44, 26, 60), (60, 32, 74)):
        sp.fill(s.rect(x0, top, x1, 56), "cream", mode="flat", texture=0.3, seed=x0)
        sp.fill(s.poly([(x0 - 1, top), ((x0 + x1) / 2, top - 6), (x1 + 1, top)]), "sage", mode="flat")
        for y in range(top + 3, 54, 4):
            for x in range(int(x0) + 2, int(x1) - 1, 3):
                sp.px([(x, y)], "4a4060")
    spruces(sp, range(0, W + 4, 7), 62, seed=1802, scale=0.6)
    water(sp, 62, H, ["1f6a8a", "3a8ab0", "a8d8e8"], seed=1803)
    return sp


def ab_lake_louise():
    """Lake Louise: turquoise water, the Victoria Glacier at the far end, a red canoe."""
    sp = card()
    s = sp.s
    sky(sp, ["3f7fd0", "7cb0e6", "d0e4f4"], 0, 36)
    cloud(sp, 96, 8, 0.8)
    rockies(sp, 48, [(-2, 20), (14, 10), (30, 26), (50, 14), (64, 18), (78, 14), (98, 24), (112, 8), (W + 2, 18)], seed=1810)
    # The glacier hanging between the peaks at the end of the lake.
    sp.put(s.poly([(40, 22), (56, 16), (74, 18), (88, 28), (76, 38), (48, 38)]), "eef6fa")
    sp.put(s.poly([(48, 34), (76, 34), (72, 38), (52, 38)]), "c8e4f0")
    spruces(sp, range(-2, 40, 5), 50, seed=1811, scale=0.9)
    spruces(sp, range(92, W + 4, 5), 50, seed=1812, scale=0.9)
    water(sp, 44, H, ["1a9a9a", "2fb8b0", "9ae6dc"], seed=1813)
    # The red canoe out on the water, with a paddler.
    sp.fill(s.poly([(56, 64), (78, 64), (74, 67), (60, 67)]), "red", mode="hcyl")
    sp.fill(s.circle(66, 60, 1.6), "skin", mode="flat")
    sp.put(s.rect(65, 61.5, 67.4, 64), "3a7fb0")
    sp.put(s.line([(70, 58), (73, 67)], 0.7), "6b4a2a")
    return sp


def ab_peyto_lake():
    """Peyto Lake from the lookout: a wolf's head of milky turquoise down in the valley."""
    sp = card()
    s = sp.s
    sky(sp, ["3a7ccc", "78ace2", "d2e4f2"], 0, 30)
    rockies(sp, 40, [(-2, 22), (16, 8), (34, 22), (56, 6), (74, 20), (96, 4), (114, 18), (W + 2, 12)], seed=1820)
    sp.fill(s.rect(-1, 34, W + 1, H + 1), "green", mode="flat", outline=False, texture=0.5, clump=1.5, seed=1821,
            bias=-0.3)
    # The lake, shaped like a wolf's head with its snout pointing to you.
    lake = s.poly([(44, 40), (70, 36), (90, 42), (84, 54), (74, 62), (64, 72), (56, 62), (40, 52)])
    sp.put(lake, "22b8c4")
    sp.put(lake & s.ellipse(62, 44, 12, 4), "7ae0e0")
    sp.put(edge(lake), "1a8a9a")
    spruces(sp, range(-2, 42, 5), 76, seed=1822, scale=0.8)
    spruces(sp, range(94, W + 4, 5), 76, seed=1823, scale=0.8)
    # The boardwalk rail at the lookout.
    sp.fill(s.rect(-1, 74, W + 1, 75.4), "wood", mode="hcyl")
    for x in range(4, W, 12):
        sp.fill(s.rect(x, 74, x + 1.4, H + 1), "wood", mode="flat", outline=False)
    return sp


def ab_columbia_icefield():
    """The Athabasca Glacier spilling off the Columbia Icefield, a big-wheeled snowcoach on the ice."""
    sp = card()
    s = sp.s
    sky(sp, ["4a80c8", "8ab4e0", "dce8f2"], 0, 34)
    cloud(sp, 20, 8, 1.0, color="f4f6fa", shade="d6dde8")
    rockies(sp, 44, [(-2, 26), (18, 10), (36, 24), (60, 16), (84, 26), (102, 6), (W + 2, 20)], seed=1830)
    ground(sp, 44, "brown", texture=0.55, seed=1832)
    # The tongue of ice, crevassed, coming down to the moraine.
    ice = s.poly([(30, 26), (88, 24), (100, 46), (84, 64), (44, 64), (28, 46)])
    sp.fill(ice, "white", mode="vcyl", outline=False, texture=0.3, seed=1831)
    for y in range(32, 62, 5):
        sp.put(s.line([(40 + (y % 3), y), (58, y + 1.4), (80 - (y % 4), y)], 0.6), "a8d0e6")
    sp.put(s.poly([(-1, 66), (W + 1, 64), (W + 1, H + 1), (-1, H + 1)]), "8a8478")
    # The snowcoach: a red bus on huge tyres.
    sp.fill(s.rect(52, 50, 74, 58), "red", mode="hcyl")
    sp.fill(s.rect(54, 51.5, 72, 54), "glass", mode="flat", outline=False)
    for x in (56, 70):
        sp.fill(s.circle(x, 59, 3), "black", radius=2)
    return sp


def ab_athabasca_falls():
    """Athabasca Falls thundering into its quartzite gorge, Mount Kerkeslin behind."""
    sp = card()
    s = sp.s
    sky(sp, ["4a86d0", "86b6e6", "d6e8f4"], 0, 34)
    rockies(sp, 40, [(-2, 30), (22, 18), (44, 6), (64, 18), (88, 26), (W + 2, 30)], rock="rust", seed=1840)
    spruces(sp, range(-2, W + 4, 5), 44, seed=1841, scale=0.7)
    # The gorge walls.
    rock = s.rect(-1, 42, W + 1, H + 1) & ~s.poly([(50, 42), (78, 42), (72, H + 1), (56, H + 1)])
    sp.fill(rock, "tan", mode="flat", outline=False, texture=0.55, clump=1.2, seed=1842, bias=-0.1)
    # The falls: white water dropping, spray at the foot.
    sp.put(s.poly([(50, 42), (78, 42), (72, H + 1), (56, H + 1)]), "e8f6fa")
    for x in (56, 62, 68, 73):
        sp.put(s.line([(x, 44), (x - 1, 70)], 0.7), "a8dcf0")
    for x, y, r in ((60, 72, 6), (70, 74, 5), (64, 78, 6)):
        sp.put(s.circle(x, y, r), "f6fbfd")
    sp.put(s.rect(50, 40, 78, 43), "3fa8c8")
    return sp


def ab_jasper():
    """Jasper: rusty Pyramid Mountain over the town, the train in the station, an elk on the lawn."""
    sp = card()
    s = sp.s
    sky(sp, ["4a86d0", "86b6e6", "d8e8f4"], 0, 40)
    cloud(sp, 30, 12, 0.9)
    rockies(sp, 48, [(-2, 34), (20, 24), (44, 10), (58, 16), (70, 8), (92, 28), (W + 2, 32)], rock="rust",
            snow="f2ece6", seed=1850)
    spruces(sp, range(-2, W + 4, 6), 52, seed=1851, scale=0.6)
    ground(sp, 52, "leaf", texture=0.4, seed=1852)
    # The stone station, and the train standing at it.
    sp.fill(s.rect(14, 44, 46, 56), "cream", mode="flat", texture=0.4, seed=1853)
    sp.fill(s.poly([(12, 44), (30, 38), (48, 44)]), "brown", mode="flat")
    sp.fill(s.rect(-1, 56, 96, 63), "steel", mode="hcyl")
    sp.put(s.rect(-1, 58, 96, 59), "d8333f")
    for x in range(4, 94, 8):
        sp.put(s.rect(x, 56.8, x + 5, 57.8), "cfe6f2")
    sp.put(s.rect(-1, 63, W + 1, 64), "4a4458")
    stamp(sp, elk(), 110, 76)
    return sp


def ca_badwater():
    """Badwater Basin: white salt flats cracked into hexagons, 282 feet below
    sea level, the bare brown Panamints across the valley."""
    sp = card()
    s = sp.s
    sky(sp, ["3a7ed6", "6aa0e2", "b8d4ee", "f0e8d8"], 0, 40)
    sun(sp, 104, 12, 5, color="fffbe8", glow="fff0b8")
    peaks(sp, 40, [(-1, 34), (18, 22), (36, 28), (54, 16), (74, 24), (96, 14), (114, 26), (W + 1, 30)],
          "tan", seed=2000)
    sp.put(s.rect(-1, 38, W + 1, 44), "c8a878", alpha=0.6)
    sp.fill(s.rect(-1, 44, W + 1, H + 1), "white", mode="flat", outline=False, texture=0.2, seed=2001)
    # The salt's honeycomb ridges, wider towards you.
    for row, y in enumerate((48, 53, 59, 66, 74)):
        w = 6 + row * 4
        for x in range(-(row % 2) * w // 2, W + w, w):
            sp.put(s.line([(x, y), (x + w / 2, y - 1.5 - row * 0.6), (x + w, y)], 0.3 + row * 0.08), "d8d0c4")
    # The boardwalk out onto the salt, and the sea-level sign high on the cliff.
    sp.put(s.poly([(56, 44), (64, 44), (76, H + 1), (44, H + 1)]), "a8845a")
    for y in range(47, H, 4):
        sp.put(s.rect(40, y, 80, y + 0.6) & s.poly([(56, 44), (64, 44), (76, H + 1), (44, H + 1)]), "7a5a3a")
    return sp


def ca_mesquite_dunes():
    """The Mesquite Flat dunes at sunset, long shadows, a dune buggy cresting one."""
    sp = card()
    s = sp.s
    sky(sp, ["5a5aa8", "c878a0", "f4a878", "fcd898"], 0, 44)
    sun(sp, 30, 22, 6, color="fff0c0", glow="ffc078")
    peaks(sp, 44, [(-1, 40), (24, 30), (48, 36), (70, 26), (98, 34), (W + 1, 30)], "purple", seed=2010)
    for i, pts in enumerate(([(-1, 62), (20, 50), (40, 44), (56, 50), (80, 62), (-1, 66)],
                             [(40, 66), (70, 48), (88, 40), (100, 42), (116, 52), (W + 1, 56), (W + 1, 68)],
                             [(-1, 66), (50, 60), (90, 58), (W + 1, 64), (W + 1, H + 1), (-1, H + 1)])):
        dune = s.poly(pts)
        sp.fill(dune, "cream", mode="flat", outline=False, bias=0.05 - 0.06 * i, texture=0.2, seed=2011 + i)
        crest = min(pts, key=lambda p: p[1])
        sp.put(dune & s.poly([crest, (crest[0] + 40, H + 1), (W + 1, H + 1), (W + 1, crest[1])]), RAMPS["purple"][2],
               alpha=0.45)
    # The buggy up on the crest, flag flying.
    sp.fill(s.poly([(82, 41), (86, 37.5), (96, 37.5), (98, 41)]), "orange", mode="flat")
    for x in (84, 95):
        sp.fill(s.circle(x, 41.5, 2), "black", radius=1)
    sp.put(s.line([(83, 38), (82.5, 31)], 0.3), "2a2238")
    sp.put(s.poly([(82.5, 31), (86, 32), (82.6, 33)]), "e85a3a")
    return sp


def ca_lone_pine():
    """The Alabama Hills' round boulders, Mount Whitney and the Sierra wall behind, lit pink at dawn."""
    sp = card()
    s = sp.s
    sky(sp, ["4a6ab8", "8aa0d8", "e8b8c8", "f8dcc0"], 0, 34)
    peaks(sp, 34, [(-1, 28), (12, 18), (24, 22), (36, 12), (48, 16), (60, 6), (66, 9), (74, 7), (86, 18), (100, 12),
                   (116, 22), (W + 1, 18)], "steel", snow="fce8ec", seed=2020)
    sp.put(s.rect(-1, 30, W + 1, 40) & s.below(30), "e8a8a0", alpha=0.25)
    ground(sp, 52, "tan", seed=2021)
    sp.put(s.rect(-1, 40, W + 1, 52), "b8a888")
    for x, y, rx, ry, seed in ((20, 50, 16, 10, 2022), (40, 54, 12, 9, 2023), (96, 50, 20, 12, 2024),
                               (78, 58, 10, 7, 2025), (114, 58, 12, 8, 2026)):
        sp.fill(s.ellipse(x, y, rx, ry) & s.above(y + ry * 0.5), "orange", mode="vcyl", radius=6, bias=-0.3,
                texture=0.4, clump=1.2, seed=seed)
    # The natural arch the movie cowboys rode past.
    arch = s.ellipse(62, 60, 12, 9) & ~s.ellipse(62, 63, 6, 5) & s.above(66)
    sp.fill(arch, "orange", mode="vcyl", radius=4, bias=-0.2, texture=0.4, seed=2027)
    stamp(sp, sage(), 10, H)
    stamp(sp, joshua(), 118, H)
    return sp


def ca_bishop():
    """Bishop Creek in October: aspens gone gold against the dark granite, a fisherman's cabin."""
    sp = card()
    s = sp.s
    sky(sp, ["3c7ed6", "6aa2e4", "b8d6f0"], 0, 34)
    peaks(sp, 38, [(-1, 26), (20, 10), (40, 18), (58, 6), (80, 20), (104, 8), (W + 1, 22)], "steel", snow="ffffff", seed=2030)
    ground(sp, 50, "leaf", seed=2031)
    rng = np.random.RandomState(2032)
    for x in range(-2, W + 4, 6):
        h = rng.uniform(16, 24)
        crown = s.ellipse(x, 52 - h * 0.6, 4, h * 0.45)
        sp.fill(crown, rng.choice(["gold", "orange", "gold"]), mode="flat", outline=False, texture=0.5, seed=int(x) + 2033,
                bias=rng.uniform(-0.1, 0.15))
        sp.put(s.rect(x - 0.5, 52 - h * 0.3, x + 0.5, 54), "f0ece4")
    water(sp, 62, 70, ["2f6a9a", "4f8fc0", "b8dcf0"], seed=2034)
    ground(sp, 70, "leaf", seed=2035)
    sp.fill(s.rect(96, 52, 114, 62), "wood", mode="flat", texture=0.4, seed=2036)
    sp.fill(s.poly([(94, 53), (105, 46), (116, 53)]), "red", mode="flat")
    sp.put(s.rect(101, 56, 105, 60), "4a4060")
    return sp


def ca_mono_lake():
    """Mono Lake at dawn: the tufa towers standing in still water, the Sierra snowy behind."""
    sp = card()
    s = sp.s
    sky(sp, ["5a7ac0", "a8b8e0", "f0c8c0", "fce4c0"], 0, 40)
    peaks(sp, 38, [(-1, 30), (16, 22), (34, 28), (52, 18), (72, 26), (92, 20), (114, 28), (W + 1, 26)],
          "navy", snow="fce8ec", seed=2040)
    water(sp, 40, H, ["4a7ab0", "8ab0d8", "f8e0d0"], seed=2041)
    sp.put(s.rect(-1, 40, W + 1, 50), "e8c8c0", alpha=0.3)
    stamp(sp, tufa(), 30, 62)
    stamp(sp, tufa(), 92, 58)
    # Their reflections, and a pale shore with the gulls.
    sp.put(s.rect(14, 62, 46, 68), "b8b0a0", alpha=0.35)
    sp.put(s.rect(74, 58, 110, 63), "b8b0a0", alpha=0.35)
    sp.fill(s.rect(-1, 72, W + 1, H + 1), "cream", mode="flat", outline=False, texture=0.3, seed=2042)
    for x, y in ((60, 30), (66, 27), (73, 31)):
        sp.put(s.line([(x - 2, y), (x, y - 1), (x + 2, y)], 0.3), "2a2238")
    return sp


def ca_yosemite_valley():
    """Tunnel View: El Capitan on the left, Bridalveil Fall on the right, Half Dome at the far end."""
    sp = card()
    s = sp.s
    sky(sp, ["3a7ad0", "6aa0e2", "b8d4ee", "d8e4ec"], 0, 56)
    cloud(sp, 96, 8, 0.8)
    stamp(sp, halfdome(), 64, 54)
    sp.put(s.rect(-1, 30, W + 1, 56), "d8e4ec", alpha=0.3)
    # El Capitan's great wall, and the cliffs across from it.
    cap = s.poly([(-1, 12), (12, 8), (22, 10), (30, 20), (34, 48), (-1, 52)])
    sp.fill(cap, "steel", mode="vcyl", radius=8, bias=0.1, texture=0.3, clump=2, seed=2050, outline=False)
    sp.put(s.poly([(22, 10), (30, 20), (34, 48), (28, 48)]) & cap, RAMPS["steel"][1])
    right = s.poly([(W + 1, 14), (112, 16), (100, 26), (94, 50), (W + 1, 54)])
    sp.fill(right, "steel", mode="vcyl", radius=8, bias=-0.05, texture=0.3, clump=2, seed=2051, outline=False)
    sp.put(s.rect(104, 26, 106, 50) & right, "eef6fa")
    for y in (44, 47, 50):
        sp.put(s.circle(105, y, 2.6), "f6fbfd", alpha=0.7)
    # The valley floor full of pines.
    rng = np.random.RandomState(2052)
    for x in range(-2, W + 4, 4):
        h = rng.uniform(10, 18)
        tree = s.poly([(x, 66 - h), (x + 3, 66), (x - 3, 66)])
        sp.fill(tree, "green", mode="flat", outline=False, bias=-0.3 + rng.uniform(-0.08, 0.08))
    sp.fill(s.rect(-1, 64, W + 1, H + 1), "green", mode="flat", outline=False, bias=-0.45, texture=0.4, seed=2053)
    return sp



# --- The Romantic Road ----------------------------------------------------------

def gabled_house(sp, x0, base, w, h, wall, roof="red", stepped=False, timber=False, seed=0):
    """A tall German town house standing gable-end on to the street: its
    front, a steep roof or a stepped gable, rows of little windows."""
    s = sp.s
    gable_h = w * 0.9
    body = s.rect(x0, base - h, x0 + w, base)
    sp.fill(body, wall, mode="flat", texture=0.2, seed=seed, bias=0.1)
    if stepped:
        steps = s.empty()
        n = 4
        for i in range(n):
            inset = w * i / (2 * n)
            steps |= s.rect(x0 + inset, base - h - gable_h * (i + 1) / n, x0 + w - inset, base - h)
        sp.fill(steps, wall, mode="flat", texture=0.2, seed=seed + 1, bias=0.15)
    else:
        sp.fill(s.poly([(x0 - 0.5, base - h), (x0 + w / 2, base - h - gable_h), (x0 + w + 0.5, base - h)]), roof,
                mode="flat", bias=-0.05)
        sp.fill(s.poly([(x0 + 1.5, base - h), (x0 + w / 2, base - h - gable_h + 2.5), (x0 + w - 1.5, base - h)]), wall,
                mode="flat", outline=False, bias=0.15)
    if timber:
        for y in range(int(base - h), int(base), 6):
            sp.put(s.rect(x0, y, x0 + w, y + 0.8), RAMPS["brown"][1])
        for x in (x0, x0 + w / 2 - 0.4, x0 + w - 0.8):
            sp.put(s.rect(x, base - h, x + 0.8, base), RAMPS["brown"][1])
    for y in range(int(base - h) + 2, int(base) - 4, 6):
        for x in np.arange(x0 + 1.5, x0 + w - 2, 3.2):
            sp.put(s.rect(x, y, x + 1.6, y + 2.4), "3a3550")
            sp.px([(int(x), y)], "a8d4ec")
    sp.put(s.rect(x0 + w / 2 - 1.2, base - 4.5, x0 + w / 2 + 1.2, base), RAMPS["brown"][1])


def alps_range(sp, base, points, seed=0):
    """Grey limestone Alps with snowy tops, running off both sides of the card."""
    s = sp.s
    shape = s.poly([(-40, H + 40)] + points + [(W + 40, H + 40)])
    sp.fill(shape, "steel", mode="flat", texture=0.35, clump=2, seed=seed, outline=False, bias=-0.05)
    for x, y in points:
        if y < base - 6:
            cap = s.poly([(x - 7, y + 6), (x, y), (x + 7, y + 6), (x + 3, y + 5), (x, y + 7), (x - 3, y + 5)])
            sp.put(cap & shape, "f4f6fa")
    return shape


def cobbles(sp, y, seed=0):
    s = sp.s
    sp.fill(s.rect(-1, y, W + 1, H + 1), "steel", mode="flat", outline=False, texture=0.5, clump=1.0, seed=seed,
            bias=-0.05)
    rng = np.random.RandomState(seed)
    for _ in range(140):
        x, yy = rng.randint(0, W), rng.randint(int(y) + 1, H)
        sp.px([(x, yy)], RAMPS["steel"][1])


def de_wurzburg():
    """Würzburg: the Marienberg Fortress on its vineyard hill over the Main,
    the saints along the Old Main Bridge, at sunset."""
    sp = card()
    s = sp.s
    sky(sp, ["5a6fb8", "b88ac0", "f0a890", "f8d6a0"], 0, 46)
    sun(sp, 100, 30, 6)
    hill = s.poly([(-1, 56), (10, 44), (30, 32), (56, 28), (80, 34), (104, 46), (W + 1, 52), (W + 1, 60), (-1, 60)])
    sp.fill(hill, "leaf", mode="flat", outline=False, texture=0.4, seed=2101, bias=-0.15)
    for i, x in enumerate(range(4, 120, 6)):
        top = 40 + abs(x - 56) * 0.25
        sp.put(s.line([(x, 58), (x + 6, top)], 0.6) & hill, RAMPS["leaf"][3])
    # The fortress along the hilltop.
    sp.fill(s.rect(32, 20, 80, 31), "cream", mode="flat", texture=0.3, seed=2102)
    sp.fill(s.poly([(31, 21), (56, 14), (81, 21)]), "red", mode="flat", bias=-0.1)
    sp.fill(s.rect(50, 8, 58, 22), "cream", mode="vcyl")
    sp.fill(s.ellipse(54, 8, 4.5, 2.5), "green", mode="dome")
    sp.fill(s.rect(53.4, 2, 54.6, 7), "green", mode="flat")
    for x in range(35, 78, 4):
        sp.put(s.rect(x, 24, x + 1.5, 26.5), "3a3550")
    water(sp, 60, H + 1, ["2d5a8a", "4a7fb0", "f0c890"], seed=2103)
    # The Old Main Bridge, its arches and its statues.
    deck = s.rect(-1, 56, W + 1, 61)
    sp.fill(deck, "tan", mode="flat", texture=0.3, seed=2104)
    for x in range(6, W, 22):
        sp.put(s.ellipse(x + 8, 62, 7, 4) & s.below(60.5), "2d5a8a")
    for x in range(10, W, 16):
        sp.fill(s.rect(x - 1, 48, x + 1, 56) | s.circle(x, 47, 1.4), "tan", mode="flat", bias=-0.2)
    return sp


def de_rothenburg():
    """The Plönlein in Rothenburg: a crooked yellow half-timbered house where
    the lane forks, a gate tower on either side."""
    sp = card()
    s = sp.s
    sky(sp, ["4a8ad8", "8ab8e8", "d6e8f6"], 0, 50)
    cloud(sp, 96, 10, 0.8)
    # The Siebers Tower, tall on the left, and the Kobolzell gate lower on the right.
    sp.fill(s.rect(20, 14, 36, 64), "tan", mode="vcyl", texture=0.35, seed=2111)
    sp.fill(s.poly([(18, 15), (28, 0), (38, 15)]), "red", mode="vcyl")
    sp.fill(s.rect(24, 48, 32, 64, r=4), "black", mode="flat", bias=0.2)
    sp.fill(s.rect(92, 30, 112, 64), "tan", mode="vcyl", texture=0.35, seed=2112)
    sp.fill(s.poly([(90, 31), (102, 18), (114, 31)]), "red", mode="vcyl")
    sp.fill(s.rect(97, 50, 107, 64, r=5), "black", mode="flat", bias=0.2)
    # Houses back along both lanes.
    gabled_house(sp, 4, 64, 14, 22, "pink", seed=2113)
    gabled_house(sp, 114, 64, 14, 20, "cream", seed=2114)
    # The Plönlein house itself, half-timbered yellow, narrow and leaning.
    gabled_house(sp, 48, 66, 26, 26, RAMPS["gold"], timber=True, seed=2115)
    sp.fill(s.rect(50, 58, 72, 59.5), "red", mode="flat", outline=False)
    gabled_house(sp, 74, 64, 16, 22, "cream", timber=True, seed=2116)
    gabled_house(sp, 36, 64, 12, 20, "white", seed=2117)
    cobbles(sp, 64, seed=2118)
    # The fountain at the fork, with flowers.
    sp.fill(s.rect(56, 66, 68, 72, r=1), "steel", mode="hcyl")
    sp.put(s.rect(57, 66, 67, 67), "6cc0e6")
    sp.px([(58, 65), (61, 65), (64, 65), (66, 65)], "e8506a")
    return sp


def de_dinkelsbuhl():
    """Dinkelsbühl: a street of painted gabled houses in every colour, and
    the night watchman with his lantern and halberd."""
    sp = card()
    s = sp.s
    sky(sp, ["24285a", "3a3f80", "6a5a9a", "c08aa0"], 0, 46)
    sp.put(s.circle(100, 12, 4), "f4f0d8")
    rng = np.random.RandomState(2121)
    for x in range(0, 140, 5):
        sp.px([(rng.randint(0, W), rng.randint(0, 24))], "ffffff")
    colours = [RAMPS["pink"], RAMPS["gold"], RAMPS["cyan"], RAMPS["green"], RAMPS["cream"], RAMPS["orange"], RAMPS["white"]]
    x = -4
    for i in range(8):
        w = 15 + (i * 5) % 5
        gabled_house(sp, x, 66, w, 22 + (i * 7) % 8, colours[i % len(colours)], stepped=i % 2 == 0, seed=2122 + i)
        x += w + 1
    cobbles(sp, 66, seed=2130)
    # The lamplit windows.
    for wx, wy in ((10, 52), (26, 48), (44, 56), (78, 50), (96, 54), (112, 48)):
        sp.put(s.rect(wx, wy, wx + 1.6, wy + 2.4), "ffd870")
    # The night watchman, in his long black cloak.
    sp.fill(s.poly([(60, 76), (62, 62), (66, 62), (68, 76)]), "black", mode="flat", bias=0.1)
    sp.fill(s.circle(64, 59.5, 2.6), "skin", mode="dome")
    sp.fill(s.ellipse(64, 57.2, 4.5, 1.2) | s.rect(62, 54.5, 66, 57.5), "black", mode="flat")
    sp.put(s.line([(70, 50), (70, 77)], 0.6), RAMPS["wood"][2])
    sp.fill(s.poly([(68.5, 51), (70, 47), (71.5, 51)]), "steel", mode="flat")
    sp.put(s.circle(58, 68, 3.5), "ffd870", alpha=0.35)
    sp.fill(s.rect(56.6, 66, 59.4, 70, r=0.6), "gold", mode="flat")
    return sp


def de_nordlingen():
    """Nördlingen from the air: a ring of red roofs inside its round wall,
    St. George's tower Daniel in the middle, the crater's rim beyond."""
    sp = card()
    s = sp.s
    sky(sp, ["5a96dc", "9cc4ec", "dcecf6"], 0, 26)
    ridges(sp, 20, ["8aa880", "6f9a64"], seed=2141, step=5)
    ground(sp, 30, "leaf", texture=0.4, seed=2142)
    for y in range(34, H, 7):
        sp.put(s.rect(-1, y, W + 1, y + 2.5), "c8b86a", alpha=0.45)
    town = s.ellipse(64, 56, 54, 19)
    sp.fill(town, "red", mode="flat", texture=0.6, clump=1.2, seed=2143, bias=-0.05)
    rng = np.random.RandomState(2144)
    for _ in range(90):
        x, y = rng.uniform(14, 114), rng.uniform(40, 72)
        if town[int(y), int(x)]:
            sp.put(s.rect(x, y, x + rng.uniform(2, 4), y + 1.6), ["f06a5d", "9c2640", "ecd2a8"][rng.randint(0, 3)])
    sp.put(edge(town) | edge(s.ellipse(64, 56, 53, 18)), "ecd2a8")
    # St. George's church and its tall tower.
    sp.fill(s.rect(52, 50, 72, 60), "cream", mode="flat")
    sp.fill(s.poly([(51, 51), (62, 45), (73, 51)]), "red", mode="flat", bias=-0.15)
    sp.fill(s.rect(59, 24, 65, 52), "cream", mode="vcyl", texture=0.2, seed=2145)
    sp.fill(s.rect(58, 32, 66, 34), "cream", mode="flat", bias=-0.1)
    sp.fill(s.poly([(59, 25), (62, 18), (65, 25)]), "steel", mode="vcyl")
    return sp


def de_augsburg():
    """Augsburg's Renaissance town hall, its two green-domed towers, the
    Perlach Tower beside it and the Augustus Fountain in the square."""
    sp = card()
    s = sp.s
    sky(sp, ["4a8ad8", "8ab8e8", "d8eaf6"], 0, 67)
    cloud(sp, 20, 12, 0.9)
    # The Perlach Tower, tall and slim with its onion cap.
    sp.fill(s.rect(98, 10, 106, 66), "cream", mode="vcyl", texture=0.25, seed=2151)
    sp.fill(s.ellipse(102, 9, 5, 3.5) | s.poly([(98, 9), (102, 2), (106, 9)]), "green", mode="dome")
    sp.fill(s.circle(102, 18, 2.2), "white", mode="flat")
    # The town hall.
    hall = s.rect(26, 26, 92, 66)
    sp.fill(hall, "cream", mode="flat", texture=0.2, seed=2152, bias=0.15)
    sp.fill(s.poly([(46, 26), (59, 12), (72, 26)]), "cream", mode="flat", bias=0.1)
    sp.fill(s.circle(59, 20, 2.6), "gold", mode="dome")
    for tx in (28, 80):
        sp.fill(s.rect(tx, 14, tx + 10, 66), "cream", mode="vcyl")
        sp.fill(s.ellipse(tx + 5, 13, 5.5, 3.6) | s.poly([(tx + 1, 13), (tx + 5, 5), (tx + 9, 13)]), "green", mode="dome")
    for y in (31, 40, 49):
        for x in range(40, 79, 5):
            sp.put(s.rect(x, y, x + 2.4, y + 5), "3a3550")
    sp.fill(s.rect(54, 56, 64, 66, r=4), "brown", mode="flat")
    cobbles(sp, 66, seed=2153)
    # The fountain.
    sp.fill(s.ellipse(20, 72, 14, 3), "steel", mode="hcyl")
    sp.fill(s.rect(18.6, 58, 21.4, 71), "steel", mode="vcyl")
    sp.fill(s.circle(20, 56, 2.4) | s.rect(18.4, 52, 21.6, 56), "gold", mode="dome", bias=-0.2)
    return sp


def de_wieskirche():
    """The Wieskirche, a plain white church alone in its meadow, with the
    Ammergau mountains behind and cows grazing in front."""
    sp = card()
    s = sp.s
    sky(sp, ["3f82d8", "80b2ea", "d0e6f8"], 0, 40)
    alps_range(sp, 40, [(-16, 34), (16, 22), (30, 28), (46, 16), (62, 26), (80, 18), (98, 28), (114, 20), (W + 16, 34)],
               seed=2161)
    spruces(sp, range(-2, W + 4, 5), 46, seed=2162, scale=0.5)
    ground(sp, 44, "green", texture=0.35, seed=2163)
    rng = np.random.RandomState(2164)
    for _ in range(60):
        sp.px([(rng.randint(0, W), rng.randint(56, H))], ["ffffff", "f7cf4a", "f7a0bd"][rng.randint(0, 3)])
    # The church: the oval nave, the choir behind and the tower.
    sp.fill(s.rect(36, 34, 80, 58), "white", mode="vcyl")
    sp.fill(s.poly([(34, 35), (58, 24), (82, 35)]), "red", mode="flat", bias=-0.1)
    sp.fill(s.rect(80, 30, 96, 58), "white", mode="vcyl")
    sp.fill(s.poly([(79, 31), (88, 26), (97, 31)]), "red", mode="flat", bias=-0.1)
    sp.fill(s.rect(96, 18, 104, 58), "white", mode="vcyl")
    sp.fill(s.ellipse(100, 17, 5, 3.4) | s.poly([(96, 17), (100, 9), (104, 17)]), "green", mode="dome")
    for x in range(40, 78, 7):
        sp.fill(s.rect(x, 40, x + 3, 48, r=1.4), "glass", mode="flat")
    sp.fill(s.rect(54, 48, 62, 58, r=3.6), "brown", mode="flat")
    stamp(sp, cow(), 22, 70)
    stamp(sp, cow(), 110, 76)
    return sp


def de_schwangau():
    """Neuschwanstein: King Ludwig's white castle on its crag above the
    gorge, the forest and the mountains all round."""
    sp = card()
    s = sp.s
    sky(sp, ["3a7ed6", "7ab0ea", "cce4f8"], 0, 44)
    alps_range(sp, 44, [(-16, 30), (14, 18), (28, 26), (42, 10), (58, 22), (76, 14), (94, 24), (112, 16), (W + 16, 34)],
               seed=2171)
    crag = s.poly([(30, H + 1), (38, 60), (48, 52), (80, 50), (94, 58), (104, H + 1)])
    sp.fill(crag, "steel", mode="flat", texture=0.4, seed=2172, bias=-0.2)
    for xs, base in ((range(-2, 40, 4), 66), (range(96, W + 4, 4), 68), (range(-2, W + 4, 6), H + 6)):
        spruces(sp, xs, base, seed=2173 + base, scale=0.7)
    # The castle: the white palace, the tall keep, slim towers with blue
    # pointed roofs.
    sp.fill(s.rect(46, 30, 82, 52), "white", mode="vcyl", texture=0.15, seed=2174)
    sp.fill(s.poly([(45, 31), (64, 22), (83, 31)]), "blue", mode="flat", bias=-0.15)
    for tx, top, w in ((50, 16, 6), (70, 10, 7), (79, 22, 5), (44, 26, 5)):
        sp.fill(s.rect(tx, top, tx + w, 52), "white", mode="vcyl")
        sp.fill(s.poly([(tx - 1, top + 1), (tx + w / 2, top - w * 1.4), (tx + w + 1, top + 1)]), "blue", mode="vcyl")
    for y in (36, 44):
        for x in range(49, 81, 4):
            sp.put(s.rect(x, y, x + 1.6, y + 3), "3a3550")
    sp.fill(s.rect(56, 42, 64, 52), "cream", mode="flat", bias=-0.1)
    return sp


def de_fussen():
    """Füssen: the High Castle over the old town and the turquoise Lech, the
    Alps behind."""
    sp = card()
    s = sp.s
    sky(sp, ["4a8ad8", "88b8ea", "d6eaf8"], 0, 40)
    alps_range(sp, 42, [(-16, 28), (18, 14), (34, 24), (52, 8), (70, 20), (88, 12), (108, 24), (W + 16, 34)],
               seed=2181)
    hill = s.poly([(-1, 60), (14, 40), (40, 34), (70, 38), (96, 52), (W + 1, 60)])
    sp.fill(hill, "leaf", mode="flat", outline=False, texture=0.45, seed=2182, bias=-0.2)
    # The High Castle, its walls painted with false windows and towers.
    sp.fill(s.rect(22, 22, 66, 40), "cream", mode="flat", texture=0.15, seed=2183, bias=0.1)
    sp.fill(s.poly([(21, 23), (44, 15), (67, 23)]), "red", mode="flat", bias=-0.1)
    sp.fill(s.rect(56, 10, 64, 40), "cream", mode="vcyl")
    sp.fill(s.poly([(55, 11), (60, 2), (65, 11)]), "red", mode="vcyl")
    for x in range(26, 54, 5):
        sp.put(s.rect(x, 28, x + 2, 31.5), "8a8478")
    gabled_house(sp, 72, 58, 12, 12, "pink", seed=2184)
    gabled_house(sp, 86, 58, 12, 14, "cream", seed=2185)
    gabled_house(sp, 100, 58, 12, 11, RAMPS["gold"], seed=2186)
    water(sp, 60, H + 1, ["2a8a8a", "4fb8b0", "b8ecea"], seed=2187)
    return sp


POSTCARDS = {
    "chicago": chicago, "st_louis": st_louis, "okc": oklahoma_city, "amarillo": amarillo,
    "albuquerque": albuquerque, "flagstaff": flagstaff, "santa_monica": santa_monica,
    "big_sur": big_sur, "san_francisco": san_francisco, "eureka": eureka, "cannon_beach": cannon_beach,
    "seattle": seattle, "itasca": itasca, "minneapolis": minneapolis, "hannibal": hannibal, "memphis": memphis,
    "new_orleans": new_orleans, "boston": boston, "buffalo": buffalo, "mitchell": mitchell, "rapid_city": rapid_city,
    "missoula": missoula, "front_royal": front_royal, "mabry_mill": mabry_mill, "asheville": asheville,
    "trace_nashville": trace_nashville, "trace_natchez": trace_natchez, "gulf_nola": gulf_nola, "pensacola": pensacola,
    "everglades": everglades, "miami": miami, "key_west": key_west,
    "las_vegas": las_vegas, "zion": zion, "arches": arches, "monument_valley": monument_valley,
    "grand_canyon": grand_canyon, "hoover_dam": hoover_dam,
    "philadelphia": philadelphia, "ne_nyc": ne_nyc, "ne_newport": ne_newport, "ne_boston": ne_boston, "portland_me": portland_me, "acadia": acadia,
    "co_denver": co_denver, "trail_ridge": trail_ridge, "leadville": leadville, "great_sand_dunes": great_sand_dunes,
    "pikes_peak": pikes_peak,
    "cv_seattle": cv_seattle, "paradise": paradise, "johnston_ridge": johnston_ridge, "multnomah_falls": multnomah_falls,
    "timberline": timberline, "crater_lake": crater_lake,
    "tx_san_antonio": tx_san_antonio, "tx_austin": tx_austin, "fredericksburg": fredericksburg,
    "enchanted_rock": enchanted_rock, "marfa": marfa, "chisos_basin": chisos_basin, "santa_elena": santa_elena,
    "sleeping_bear": sleeping_bear, "traverse_city": traverse_city, "mackinaw_city": mackinaw_city,
    "sault_ste_marie": sault_ste_marie, "tahquamenon_falls": tahquamenon_falls, "munising": munising,
    "copper_harbor": copper_harbor, "duluth": duluth,
    "independence": pioneer_independence, "kearney": pioneer_kearney, "chimney_rock": pioneer_chimney_rock,
    "scotts_bluff": pioneer_scotts_bluff, "fort_laramie": pioneer_fort_laramie, "independence_rock": pioneer_independence_rock,
    "south_pass": pioneer_south_pass, "twin_falls": pioneer_twin_falls, "boise": pioneer_boise,
    "baker_city": pioneer_baker_city, "the_dalles": pioneer_the_dalles, "oregon_city": pioneer_oregon_city,
    "jackson": bigsky_jackson, "jenny_lake": bigsky_jenny_lake, "old_faithful": bigsky_old_faithful,
    "grand_prismatic": bigsky_grand_prismatic, "canyon": bigsky_canyon, "mammoth": bigsky_mammoth,
    "helena": bigsky_helena, "lake_mcdonald": bigsky_lake_mcdonald, "logan_pass": bigsky_logan_pass,
    "st_mary": bigsky_st_mary,
    "hatteras": atl_hatteras, "kitty_hawk": atl_kitty_hawk, "beaufort_nc": atl_beaufort_nc,
    "wilmington": atl_wilmington, "myrtle_beach": atl_myrtle_beach, "charleston": atl_charleston,
    "savannah": atl_savannah, "jekyll_island": atl_jekyll_island, "st_augustine": atl_st_augustine,
    "times_square": lh_times_square, "lancaster": lh_lancaster, "gettysburg": lh_gettysburg,
    "pittsburgh": lh_pittsburgh, "ames": lh_ames, "north_platte": lh_north_platte, "cheyenne": lh_cheyenne,
    "salt_lake_city": lh_salt_lake_city, "lake_tahoe": lh_lake_tahoe, "lincoln_park": lh_lincoln_park,
    "dawson_creek": ak_dawson_creek, "fort_nelson": ak_fort_nelson, "muncho_lake": ak_muncho_lake,
    "watson_lake": ak_watson_lake, "whitehorse": ak_whitehorse, "tok": ak_tok, "delta_junction": ak_delta_junction,
    "fairbanks": ak_fairbanks,
    "kahului": hi_kahului, "paia": hi_paia, "keanae": hi_keanae, "waianapanapa": hi_waianapanapa,
    "hana_town": hi_hana_town, "kipahulu": hi_kipahulu,
    "banff": ab_banff, "lake_louise": ab_lake_louise, "peyto_lake": ab_peyto_lake,
    "columbia_icefield": ab_columbia_icefield, "athabasca_falls": ab_athabasca_falls, "jasper": ab_jasper,
    "badwater": ca_badwater, "stovepipe_wells": ca_mesquite_dunes, "lone_pine": ca_lone_pine, "bishop": ca_bishop,
    "mono_lake": ca_mono_lake, "yosemite_valley": ca_yosemite_valley,
    "wurzburg": de_wurzburg, "rothenburg": de_rothenburg, "dinkelsbuhl": de_dinkelsbuhl, "nordlingen": de_nordlingen,
    "augsburg": de_augsburg, "wieskirche": de_wieskirche, "schwangau": de_schwangau, "fussen": de_fussen,
}



def main():
    os.makedirs(OUT, exist_ok=True)
    for name, draw in POSTCARDS.items():
        draw().save_flat(os.path.join(OUT, name + ".png"))
    print("Wrote %d postcards to %s" % (len(POSTCARDS), os.path.normpath(OUT)))


if __name__ == "__main__":
    main()
