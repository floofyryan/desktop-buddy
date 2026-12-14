#!/usr/bin/env python3
"""Draws the postcards you collect at Route 66's big stops: art/postcards/<stop id>.png.

Run it after changing anything here:  python3 tools/make_postcards.py
(needs numpy and Pillow, like make_sprites.py)

Each card is a 128x80 scene, drawn at the same 2x detail as the rest of the
art. The game draws the white border and the "Greetings from" caption.
"""

import math
import os

import numpy as np

from make_sprites import mesa, palm, pumpjack, saguaro, sign66, windmill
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


POSTCARDS = {
    "chicago": chicago, "st_louis": st_louis, "okc": oklahoma_city, "amarillo": amarillo,
    "albuquerque": albuquerque, "flagstaff": flagstaff, "santa_monica": santa_monica,
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, draw in POSTCARDS.items():
        draw().save_flat(os.path.join(OUT, name + ".png"))
    print("Wrote %d postcards to %s" % (len(POSTCARDS), os.path.normpath(OUT)))


if __name__ == "__main__":
    main()
