#!/usr/bin/env python3
"""Draws the souvenirs you pick up along the road: art/souvenirs/<id>.png.

Run it after changing anything here:  python3 tools/make_souvenirs.py
(needs numpy and Pillow, like make_sprites.py)

Each is a little 16x16 knick-knack (drawn 4x on the Garage shelf), standing
on the bottom of its square, as if on a shelf. The list of souvenirs and
where they come from is scripts/souvenirs.gd.
"""

import math
import os

from spritekit import OUTLINE, RAMPS, WHITE, Sprite

N = 16
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "souvenirs")


def shadow(sp, cx=8, rx=5):
    s = sp.s
    sp.put(s.ellipse(cx, 15.6, rx, 1.0) & ~sp.filled, "2a1d36", alpha=0.25)


def rocket():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp)
    for side in (1, -1):
        sp.fill(s.poly([(8 + 2 * side, 10), (8 + 5 * side, 15), (8 + 2 * side, 14)]), "red", mode="flat")
    body = s.poly([(8, 0.5), (10.5, 4), (10.5, 14), (5.5, 14), (5.5, 4)])
    sp.fill(body, "white", mode="vcyl")
    sp.fill(s.poly([(8, 0.5), (10.2, 3.6), (5.8, 3.6)]), "red", mode="flat", outline=False)
    sp.fill(s.circle(8, 7, 1.4), "glass", outline=False)
    sp.fill(s.rect(6.5, 14, 9.5, 15.5), "gold", mode="flat", outline=False, bias=0.2)
    return sp


def blue_whale():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    body = s.ellipse(7, 11, 6.5, 4) | s.poly([(12, 10), (15.5, 6), (15.5, 9), (13, 12)])
    sp.fill(body, "blue", radius=4)
    sp.put(s.ellipse(6, 13.5, 5, 1.6) & body, RAMPS["white"][3])
    sp.put(s.line([(2.5, 11.5), (5, 12.5), (8, 12)], 0.5), OUTLINE)
    sp.px([(4, 9)], OUTLINE)
    sp.put(s.line([(5, 6.5), (4, 4.5)], 0.5) | s.line([(5, 6.5), (6.5, 4.5)], 0.5), RAMPS["cyan"][4])
    return sp


def spray_can():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    sp.fill(s.rect(5, 4, 11, 15.5, r=1), "steel", mode="vcyl")
    sp.fill(s.rect(5, 7, 11, 12), "pink", mode="vcyl", outline=False)
    sp.fill(s.rect(6.5, 1.5, 9.5, 4), "white", mode="vcyl")
    sp.fill(s.rect(7.5, 0.5, 9, 2), "black", mode="flat", outline=False)
    sp.px([(12, 1), (13, 2), (14, 0), (13, 0)], RAMPS["pink"][3])
    return sp


def meteorite():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    rock = s.poly([(2, 15), (3, 10), (6, 7), (10, 7.5), (13.5, 10), (14, 15)])
    sp.fill(rock, "steel", bias=-0.25, texture=0.6, clump=1.0, seed=1)
    sp.px([(5, 10), (9, 9), (11, 12), (7, 13)], RAMPS["black"][1])
    sp.px([(8, 9), (12, 11)], RAMPS["white"][4])
    return sp


def petrified_wood():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.ellipse(8, 11, 7, 4.5), "wood", mode="flat", bias=-0.1)
    rings = [("purple", 3.8), ("orange", 3.0), ("red", 2.1), ("gold", 1.2)]
    for ramp, r in rings:
        sp.fill(s.ellipse(8, 10.5, r * 1.5, r), ramp, mode="flat", outline=False, texture=0.3, seed=int(r * 10))
    return sp


def ferris_wheel():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.put(s.line([(8, 7.5), (4, 15.5)], 0.8) | s.line([(8, 7.5), (12, 15.5)], 0.8), RAMPS["steel"][2])
    sp.put(s.circle(8, 7.5, 6.5) & ~s.circle(8, 7.5, 5.6), RAMPS["white"][3])
    for i in range(8):
        a = i * math.pi / 4
        sp.put(s.line([(8, 7.5), (8 + 6 * math.cos(a), 7.5 + 6 * math.sin(a))], 0.4), RAMPS["white"][2])
        x, y = 8 + 6.3 * math.cos(a), 7.5 + 6.3 * math.sin(a)
        sp.fill(s.rect(x - 0.9, y - 0.4, x + 0.9, y + 1.2), ["red", "gold", "cyan", "pink"][i % 4], mode="flat", outline=False)
    sp.fill(s.circle(8, 7.5, 1), "red", outline=False)
    return sp


def sea_otter():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    body = s.ellipse(9, 12.5, 6, 2.8) | s.circle(4, 9, 3.2)
    sp.fill(body, "brown", radius=3, bias=0.05)
    sp.fill(s.ellipse(4, 9.8, 2.2, 1.7), "cream", outline=False)
    sp.px([(3, 8), (5, 8)], OUTLINE)
    sp.px([(4, 9)], RAMPS["black"][1])
    sp.fill(s.ellipse(9, 10, 2.2, 1.5), "pink", radius=1, bias=0.1)
    sp.put(s.line([(7.5, 10), (8.5, 9.5)], 0.5) | s.line([(10.5, 10), (9.5, 9.5)], 0.5), RAMPS["pink"][1])
    sp.fill(s.ellipse(7, 11.3, 1, 0.8) | s.ellipse(11, 11.3, 1, 0.8), "brown", outline=False, bias=-0.15)
    sp.fill(s.ellipse(15, 12.5, 1.2, 1.6), "brown", outline=False, bias=-0.1)
    return sp


def cable_car():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.rect(1, 5, 15, 13.5, r=0.6), "red", mode="flat")
    sp.fill(s.rect(1, 3.5, 15, 5.5, r=0.8), "cream", mode="flat")
    sp.fill(s.rect(0.5, 9.5, 15.5, 11), "gold", mode="flat", outline=False)
    for x in (2.5, 6, 9.5, 12.5):
        sp.fill(s.rect(x, 6.2, x + 2, 9), "glass", mode="flat", outline=False)
    for x in (4, 12):
        sp.fill(s.circle(x, 14.3, 1.3), "black", outline=False)
    sp.put(s.line([(8, 3.5), (8, 0.5)], 0.6), RAMPS["steel"][1])
    return sp


def redwood_cone():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    cone = s.ellipse(8, 9.5, 4.5, 5.8)
    sp.fill(cone, "wood", radius=4)
    for y in (6, 9, 12):
        sp.put(s.line([(4.5, y), (8, y + 1.5), (11.5, y)], 0.5) & cone, RAMPS["brown"][1])
    sp.put(s.line([(8, 3.8), (8.5, 1)], 0.6), RAMPS["wood"][2])
    return sp


def space_needle():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    for a, b in (((4.5, 15.5), (7.3, 7)), ((11.5, 15.5), (8.7, 7))):
        sp.fill(s.line([a, b], 1.2), "white", mode="flat", outline=False, bias=-0.1)
    sp.put(s.line([(5.5, 12), (10.5, 12)], 0.6), RAMPS["white"][2])
    sp.fill(s.poly([(1, 5), (15, 5), (12.5, 8), (3.5, 8)]), "white", mode="flat")
    sp.fill(s.rect(3, 6, 13, 7), "glass", mode="flat", outline=False)
    sp.fill(s.poly([(3.5, 5), (8, 2.5), (12.5, 5)]), "orange", mode="flat")
    sp.put(s.line([(8, 2.5), (8, 0.2)], 0.6), RAMPS["steel"][2])
    return sp


def headwaters():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    jar = s.rect(4.5, 4, 11.5, 15.5, r=1.5)
    sp.fill(jar, "glass", mode="vcyl", bias=0.25)
    sp.put(s.rect(5, 8, 11, 15) & jar, RAMPS["blue"][3], alpha=0.8)
    sp.put(s.rect(5, 8, 11, 9), RAMPS["cyan"][4])
    sp.fill(s.rect(4, 2.5, 12, 4.5), "wood", mode="flat")
    sp.fill(s.rect(5.5, 10.5, 10.5, 13), "cream", mode="flat", outline=False)
    return sp


def blue_ox():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    for x in (4, 6, 10, 12):
        sp.fill(s.rect(x - 0.7, 11, x + 0.7, 15.5), "blue", mode="flat", bias=-0.2)
    sp.fill(s.ellipse(8.5, 10, 5.5, 3.2), "blue", radius=3)
    sp.fill(s.ellipse(2.8, 8, 2.4, 2.1), "blue", radius=2)
    sp.put(s.line([(1.5, 6.3), (0.5, 4)], 0.6) | s.line([(4, 6.3), (5, 4)], 0.6), RAMPS["cream"][3])
    sp.px([(2, 8)], OUTLINE)
    sp.put(s.line([(14, 9), (15, 12)], 0.4), RAMPS["navy"][1])
    return sp


def twine():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    ball = s.circle(8, 9, 6.3)
    sp.fill(ball, "cream", radius=6, bias=-0.05)
    for k in range(-3, 4):
        sp.put(s.line([(1.5, 9 + k * 1.8 - 3), (14.5, 9 + k * 1.8 + 3)], 0.4) & ball, RAMPS["wood"][3])
    for k in range(-2, 3):
        sp.put(s.line([(8 + k * 2.4 - 2, 2.6), (8 + k * 2.4 + 2, 15.4)], 0.35) & ball, RAMPS["cream"][1])
    sp.put(s.line([(13, 13), (14.5, 15.5), (15.5, 15)], 0.5), RAMPS["wood"][3])
    return sp


def whitewash_brush():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.line([(3, 2), (8.5, 9)], 1.4), "wood", mode="flat")
    sp.fill(s.poly([(7, 8.5), (10, 6.5), (14.5, 13), (11, 15.5)]), "steel", mode="flat")
    sp.fill(s.poly([(11, 15.5), (14.5, 13), (15.5, 15.5)]), "white", mode="flat", outline=False)
    sp.px([(2, 13), (4, 14), (3, 15)], RAMPS["white"][4])
    return sp


def arch_globe():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    sp.fill(s.poly([(3, 15.5), (4, 12.5), (12, 12.5), (13, 15.5)]), "wood", mode="flat")
    globe = s.circle(8, 7.5, 5.8)
    sp.fill(globe, "glass", bias=0.25)
    arch = s.ellipse(8, 11, 3.6, 7) & ~s.ellipse(8, 11.3, 2.4, 6) & s.above(11.5)
    sp.put(arch, RAMPS["steel"][2])
    sp.put(arch & s.left_of(7), RAMPS["steel"][4])
    for x, y in ((5, 5), (10, 4), (7, 3), (11, 8), (4.5, 9)):
        sp.px([(x, y)], "ffffff")
    return sp


def guitar_pick():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    pick = s.poly([(2.5, 4), (8, 2), (13.5, 4), (12.5, 9), (8, 15), (3.5, 9)])
    sp.fill(pick, "blue", radius=5, texture=0.3, seed=3)
    sp.put(s.line([(6, 6), (10, 6)], 0.5) | s.line([(6.5, 8), (9.5, 8)], 0.5), RAMPS["white"][4])
    return sp


def barrel():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    body = s.poly([(4, 1.5), (12, 1.5), (13.5, 8.5), (12, 15.5), (4, 15.5), (2.5, 8.5)])
    sp.fill(body, "wood", mode="vcyl")
    for x in (5.5, 8, 10.5):
        sp.put(s.line([(x, 2), (x, 15)], 0.35) & body, RAMPS["wood"][1])
    for y in (4, 13):
        sp.fill(s.rect(2, y, 14, y + 1.2) & s.poly([(3, 0), (13, 0), (15, 8.5), (13, 16), (3, 16), (1, 8.5)]) & body,
                "steel", mode="flat", outline=False)
    return sp


def cheese():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    wedge = s.poly([(1.5, 15.5), (1.5, 8), (14.5, 4.5), (14.5, 12)])
    sp.fill(wedge, "gold", mode="flat", bias=0.1)
    sp.fill(s.poly([(1.5, 8), (14.5, 4.5), (14.5, 6), (1.5, 9.5)]), "gold", mode="flat", outline=False, bias=0.3)
    for x, y, r in ((5, 12, 1.2), (9, 10, 0.9), (12, 8.5, 1), (8, 13, 0.7)):
        sp.put(s.circle(x, y, r), RAMPS["orange"][2])
    return sp


def corn():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    cob = s.ellipse(8, 7.5, 3, 6.5)
    sp.fill(cob, "gold", radius=3, texture=0.5, clump=0.6, seed=4)
    for side in (1, -1):
        sp.fill(s.poly([(8, 15.5), (8 + 4.5 * side, 6), (8 + 2 * side, 13)]), "leaf", mode="flat")
    return sp


def jackalope():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.ellipse(9, 12, 5, 3.3) | s.circle(4.5, 8.5, 2.6), "brown", radius=3, bias=0.1)
    sp.fill(s.ellipse(4, 4.5, 0.9, 2.2), "brown", outline=False)
    sp.put(s.line([(5.5, 6), (6.5, 1.5), (8.5, 0.5)], 0.5) | s.line([(6.2, 3), (5, 0.8)], 0.4)
           | s.line([(3.5, 6), (2.5, 2)], 0.5) | s.line([(2.8, 3.5), (1, 2.5)], 0.4), RAMPS["cream"][2])
    sp.fill(s.circle(14, 11, 1.4), "white", outline=False)
    sp.px([(4, 8)], OUTLINE)
    return sp


def granite():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    rock = s.poly([(2, 15.5), (3, 9), (7, 5), (12, 6), (14.5, 11), (14, 15.5)])
    sp.fill(rock, "steel", radius=5, bias=0.05, texture=0.7, clump=0.7, seed=5)
    sp.px([(6, 9), (9, 8), (11, 12), (5, 13), (8, 11)], RAMPS["pink"][2])
    return sp


def copper():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    nug = s.poly([(3, 15), (2.5, 10), (6, 7), (9, 8), (12, 6.5), (14, 10), (13, 15)])
    sp.fill(nug, "rust", radius=4, bias=0.2, texture=0.5, clump=0.8, seed=6)
    sp.px([(6, 9), (11, 8), (9, 11)], RAMPS["orange"][4])
    sp.px([(4, 13), (12, 13)], RAMPS["cyan"][2])
    return sp


def cornmeal():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    bag = s.poly([(3, 15.5), (2.5, 7), (4.5, 4), (11.5, 4), (13.5, 7), (13, 15.5)])
    sp.fill(bag, "cream", mode="vcyl", texture=0.3, seed=7)
    sp.fill(s.poly([(4.5, 4), (6, 1.5), (10, 1.5), (11.5, 4)]), "cream", mode="flat", bias=-0.1)
    sp.put(s.rect(4.5, 3.5, 11.5, 4.5), RAMPS["red"][2])
    sp.fill(s.circle(8, 10.5, 2.6), "red", mode="flat", outline=False)
    sp.fill(s.circle(8, 10.5, 1.2), "gold", mode="flat", outline=False)
    return sp


def boot():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    shape = s.poly([(4, 1), (10, 1), (10, 10), (14, 11.5), (15, 14.5), (3.5, 14.5), (3.5, 10)])
    sp.fill(shape, "brown", mode="flat", bias=0.05)
    sp.fill(s.rect(3, 14, 6.5, 15.6), "black", mode="flat", outline=False)
    sp.put(s.line([(5, 4), (7, 6), (9, 4)], 0.5) | s.line([(5, 7.5), (7, 9.5), (9, 7.5)], 0.5), RAMPS["gold"][4])
    sp.fill(s.rect(3.5, 0.5, 10.5, 2), "wood", mode="flat", outline=False)
    return sp


def magnolia():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    for side in (1, -1):
        sp.fill(s.ellipse(8 + 4.5 * side, 13, 3.5, 1.6), "green", mode="flat")
    for a in (-60, -20, 20, 60, 90):
        r = math.radians(a - 90)
        sp.fill(s.ellipse(8 + 3 * math.cos(r), 10 + 3 * math.sin(r), 2.2, 3.3), "white", radius=2, bias=0.1)
    sp.fill(s.circle(8, 10, 1.3), "gold", outline=False)
    return sp


def beads():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    for k, ramp in enumerate(("purple", "green", "gold")):
        for i in range(14):
            a = i / 13 * math.pi
            x, y = 8 + (5.5 - k * 0.8) * math.cos(a), 3 + (11 - k * 1.2) * math.sin(a) * 0.95
            sp.fill(s.circle(x + (k - 1) * 0.6, y + k * 0.4, 0.75), ramp, radius=1, bias=0.2, outline=False)
    return sp


def sand_dollar():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    disc = s.ellipse(8, 11, 6.5, 4.5)
    sp.fill(disc, "cream", radius=5, bias=0.1, texture=0.3, seed=8)
    for i in range(5):
        a = i * 2 * math.pi / 5 - math.pi / 2
        sp.put(s.line([(8 + 1 * math.cos(a), 11 + 0.7 * math.sin(a)), (8 + 3.5 * math.cos(a), 11 + 2.4 * math.sin(a))], 0.6),
               RAMPS["cream"][1])
    return sp


def flamingo():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    sp.put(s.line([(8, 10), (8, 15.5)], 0.6) | s.line([(8, 12), (10, 13)], 0.5), RAMPS["steel"][2])
    sp.fill(s.ellipse(8.5, 8.5, 4, 2.6), "pink", radius=3)
    sp.fill(s.line([(5, 8), (4, 4), (5.5, 1.8)], 1.1), "pink", mode="flat")
    sp.fill(s.circle(6, 2, 1.3), "pink", outline=False)
    sp.put(s.line([(7, 2), (8.5, 3.5)], 0.6), OUTLINE)
    return sp


def conch():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    shell = s.poly([(1.5, 12), (5, 5), (10, 3), (14.5, 6), (13, 11), (8, 15.5), (3, 15)])
    sp.fill(shell, "cream", radius=5, bias=0.05)
    sp.fill(s.ellipse(9, 11, 3.5, 2.8), "pink", radius=2, bias=0.1, outline=False)
    for k in range(3):
        sp.put(s.line([(4 + k * 3, 6 - k * 0.8), (6 + k * 3, 8)], 0.5), RAMPS["orange"][2])
    return sp


def dice():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    for x0, y0, ramp in ((1, 7.5, "red"), (7.5, 5, "white")):
        sp.fill(s.rect(x0, y0, x0 + 7.5, y0 + 8, r=1.2), ramp, radius=3, bias=0.1)
    sp.px([(3, 9), (6, 12), (4, 11)], "ffffff")
    sp.px([(9, 6), (13, 6), (9, 11), (13, 11), (11, 8)], OUTLINE)
    return sp


def mule():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    for x in (5, 6.5, 10.5, 12):
        sp.fill(s.rect(x - 0.5, 10.5, x + 0.5, 15.5), "brown", mode="flat", bias=-0.2)
    sp.fill(s.ellipse(8.5, 9.5, 4.8, 2.6), "steel", radius=2, bias=-0.1)
    sp.fill(s.poly([(4.5, 9), (2, 4.5), (3.5, 3.5), (6, 7.5)]) | s.ellipse(2, 5.5, 1.6, 1.4), "steel", mode="flat", bias=-0.1)
    sp.put(s.line([(2.5, 3.5), (2, 0.8)], 0.6) | s.line([(3.5, 3.5), (4.5, 1)], 0.6), RAMPS["steel"][1])
    sp.fill(s.rect(6, 6.5, 11, 8.5), "red", mode="flat")
    sp.px([(2, 5)], OUTLINE)
    return sp


def red_rock():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    rock = s.poly([(2, 15.5), (2.5, 9), (5, 6), (10.5, 5.5), (13.5, 8), (14, 15.5)])
    sp.fill(rock, "rust", mode="vcyl", texture=0.4, seed=9)
    for y in (8.5, 11, 13.5):
        sp.put(s.line([(2.5, y), (13.8, y + 0.4)], 0.4) & rock, RAMPS["orange"][3])
    return sp


def big_apple():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    apple = s.circle(5.8, 9.8, 4.6) | s.circle(10.2, 9.8, 4.6) | s.ellipse(8, 12, 5, 3.6)
    sp.fill(apple, "red", radius=5, bias=0.05)
    sp.put(s.line([(8, 5.5), (8.5, 2)], 0.6), RAMPS["wood"][1])
    sp.fill(s.ellipse(10.5, 3.5, 2, 1), "leaf", mode="flat")
    sp.px([(5, 8), (5, 9)], "ffffff")
    return sp


def ship_bottle():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    bottle = s.rect(1, 7, 13, 15.5, r=2.5) | s.rect(12, 9.5, 15.5, 13)
    sp.fill(bottle, "glass", mode="vcyl", bias=0.3)
    sp.fill(s.rect(14.5, 9.8, 15.8, 12.7), "wood", mode="flat", outline=False)
    sp.fill(s.poly([(3, 13), (11, 13), (10, 14.8), (4, 14.8)]), "wood", mode="flat", outline=False)
    sp.put(s.line([(7, 13), (7, 8)], 0.4), RAMPS["wood"][1])
    sp.fill(s.poly([(7.3, 8.3), (10, 12.5), (7.3, 12.5)]) | s.poly([(6.7, 9), (4.5, 12.5), (6.7, 12.5)]), "white",
            mode="flat", outline=False)
    return sp


def pebble():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.ellipse(8, 11.5, 6.5, 4), "steel", radius=5, bias=0.05, texture=0.4, seed=10)
    sp.put(s.rect(5.5, 10.5, 11, 12), RAMPS["black"][1], alpha=0.6)
    sp.px([(6, 11), (8, 11), (10, 11)], RAMPS["white"][3])
    return sp


def witch_hat():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.ellipse(8, 14, 7.5, 1.8), "purple", mode="flat", bias=-0.25)
    cone = s.poly([(3.5, 13.5), (7, 5), (9, 2.5), (13, 1), (10.5, 4), (12.5, 13.5)])
    sp.fill(cone, "purple", mode="vcyl", bias=-0.15)
    sp.fill(s.rect(4, 11, 12, 13) & cone, "gold", mode="flat", outline=False)
    sp.fill(s.rect(7, 10.8, 9, 13.2), "black", mode="flat", outline=False)
    return sp


def crab():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    for side in (1, -1):
        for k in range(3):
            sp.put(s.line([(8 + 3 * side, 12 + k * 0.7), (8 + 6.5 * side, 13.5 + k)], 0.5), RAMPS["red"][2])
        sp.put(s.line([(8 + 4 * side, 10), (8 + 6 * side, 7)], 0.6), RAMPS["red"][2])
        sp.fill(s.ellipse(8 + 6 * side, 5.5, 1.8, 1.6) & ~s.circle(8 + 6.3 * side, 4.3, 0.7), "red", radius=1, bias=0.1)
    sp.fill(s.ellipse(8, 11.5, 4.8, 3), "red", radius=3, bias=0.05)
    for side in (1, -1):
        sp.put(s.line([(8 + 1.2 * side, 9), (8 + 1.4 * side, 7)], 0.4), RAMPS["red"][1])
        sp.px([(int(8 + 1.4 * side), 6)], OUTLINE)
    return sp


def gold_nugget():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.ellipse(8, 13, 6.5, 2.8), "steel", mode="flat", bias=-0.1)
    sp.fill(s.ellipse(8, 12.3, 5.5, 2), "brown", mode="flat", outline=False, bias=-0.15)
    nug = s.poly([(5, 13), (5.5, 9.5), (8, 8), (11, 9), (11.5, 12.5)])
    sp.fill(nug, "gold", radius=3, bias=0.15, texture=0.4, clump=0.7, seed=11)
    sp.px([(7, 9), (9, 10)], "fff6c8")
    return sp


def sand_jar():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    jar = s.rect(4.5, 4, 11.5, 15.5, r=1.5)
    sp.fill(jar, "glass", mode="vcyl", bias=0.25)
    for k, ramp in enumerate(("cream", "orange", "cream", "rust")):
        y = 15 - (k + 1) * 2.2
        layer = s.poly([(5, y + 2.4 + 0.5 * math.sin(k)), (11, y + 2.2), (11, y), (5, y + 0.6)]) & jar
        sp.fill(layer, ramp, mode="flat", outline=False, bias=0.1 * k - 0.1)
    sp.fill(s.rect(4, 2.5, 12, 4.5), "wood", mode="flat")
    return sp


def donut():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    ring = s.ellipse(8, 11, 7, 4.3) & ~s.ellipse(8, 10.5, 2, 1.1)
    sp.fill(ring, "wood", radius=4, bias=0.2)
    sp.fill(s.ellipse(8, 10, 6.3, 3.2) & ~s.ellipse(8, 10.3, 2.4, 1.4), "cream", radius=3, bias=0.15, outline=False)
    for x, y, c in ((4, 9, "red"), (6, 8, "blue"), (11, 8.5, "gold"), (12, 10.5, "green"), (5, 11, "pink"), (10, 12, "cyan")):
        sp.px([(x, y)], RAMPS[c][3])
    return sp


def liberty_bell():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.rect(3, 1.5, 13, 3.2), "wood", mode="flat")
    sp.fill(s.rect(7, 2.5, 9, 4.5), "brown", mode="flat")
    bell = s.poly([(5.2, 6), (6.2, 4.2), (9.8, 4.2), (10.8, 6), (11.3, 11), (13, 13.5), (3, 13.5), (4.7, 11)])
    sp.fill(bell, "orange", mode="vcyl", bias=-0.2)
    sp.fill(s.ellipse(8, 13.6, 5, 1.1), "brown", mode="flat", outline=False)
    sp.put(s.line([(8.6, 13.3), (8.2, 11.5), (8.9, 9.5), (8.4, 8)], 0.35), RAMPS["brown"][0])
    sp.fill(s.circle(8, 14.4, 1), "steel", radius=1)
    return sp


def marmot():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.ellipse(8, 14, 6, 1.6), "steel", mode="flat", bias=-0.15)
    body = s.ellipse(8, 10.5, 4.2, 4) | s.ellipse(8, 6, 3, 2.7)
    sp.fill(body, "brown", radius=3, bias=0.3, texture=0.25, seed=4)
    sp.fill(s.ellipse(8, 11, 2.4, 2.6), "cream", mode="flat", outline=False, bias=-0.1)
    sp.fill(s.ellipse(8, 7, 1.4, 1), "cream", mode="flat", outline=False)
    for side in (1, -1):
        sp.fill(s.circle(8 + 2.4 * side, 4.4, 1.1), "brown", radius=1, bias=0.3, outline=False)
        sp.fill(s.ellipse(8 + 1.8 * side, 9.6, 1, 1.3), "brown", radius=1, bias=0.2)
    sp.px([(6, 6), (9, 6)], RAMPS["black"][0])
    sp.px([(7, 7), (8, 7)], RAMPS["brown"][0])
    return sp


def aspen_leaf():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    sp.put(s.line([(8, 15), (8.5, 12), (8, 10)], 0.45), RAMPS["wood"][1])
    leaf = s.poly([(8, 2), (11.5, 4), (13, 7), (12, 10), (8, 11), (4, 10), (3, 7), (4.5, 4)])
    sp.fill(leaf, "gold", radius=3, bias=0.15)
    sp.put(s.line([(8, 10.5), (8, 3)], 0.3), RAMPS["gold"][1])
    for side in (1, -1):
        sp.put(s.line([(8, 8), (8 + 3 * side, 6)], 0.25), RAMPS["gold"][1])
        sp.put(s.line([(8, 6), (8 + 2.3 * side, 4)], 0.25), RAMPS["gold"][1])
    return sp


def toy_train():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.rect(1, 14, 15, 15), "wood", mode="flat")
    sp.fill(s.rect(2, 8, 11, 12.5, r=1), "black", mode="vcyl", bias=0.1)
    sp.fill(s.rect(9, 4.5, 14, 12.5), "red", mode="flat", bias=0.05)
    sp.fill(s.rect(10, 6, 13, 8.5), "glass", mode="flat", outline=False)
    sp.fill(s.rect(8.5, 3.5, 14.5, 5), "black", mode="flat")
    sp.fill(s.poly([(3, 8.2), (3.5, 4), (6, 4), (6.5, 8.2)]), "black", mode="vcyl")
    sp.fill(s.rect(2.8, 3, 6.7, 4.2), "gold", mode="flat")
    sp.fill(s.poly([(0.5, 12.5), (2, 10.5), (2, 12.5)]), "steel", mode="flat")
    for x in (4, 7.5, 11.5):
        sp.fill(s.circle(x, 13, 1.6), "red", radius=1, bias=-0.1)
        sp.px([(int(x), 13)], RAMPS["gold"][3])
    return sp


def pumice():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    rock = s.poly([(2.5, 14), (3, 9.5), (6, 7), (10.5, 7.5), (13.5, 10), (13.5, 14)])
    sp.fill(rock, "cream", radius=3, bias=-0.15, texture=0.3, seed=21)
    for x, y in ((5, 10), (8, 9), (11, 11), (6, 12), (9, 12), (12, 13), (4, 13)):
        sp.px([(x, y)], RAMPS["cream"][1])
    return sp


def rose():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    sp.put(s.line([(8, 15), (8.5, 11), (8, 8)], 0.5), RAMPS["leaf"][1])
    sp.fill(s.ellipse(11, 11.5, 2, 1.1), "leaf", radius=1, bias=0.1)
    sp.fill(s.ellipse(5.5, 12.5, 1.8, 1), "leaf", radius=1, bias=0.1)
    bloom = s.ellipse(8, 5.5, 4, 3.6)
    sp.fill(bloom, "red", radius=3, bias=0.1)
    sp.put(s.line([(6, 5), (8, 3.5), (10, 5), (8, 7)], 0.4) & bloom, RAMPS["red"][1])
    sp.px([(7, 4)], RAMPS["pink"][3])
    return sp


def obsidian():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    shard = s.poly([(3, 14), (5, 8), (8, 3), (11, 6), (13.5, 14)])
    sp.fill(shard, "black", mode="flat", bias=0.2)
    sp.put(s.poly([(5.5, 13), (7, 8), (8, 5), (8.6, 8), (7.5, 13)]), RAMPS["black"][4])
    sp.px([(8, 5), (7, 7)], "eef0fa")
    return sp


def snow_globe():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.rect(3, 12, 13, 15.5, r=1), "wood", mode="flat")
    globe = s.circle(8, 7.5, 5.5)
    sp.fill(globe, "glass", mode="vcyl", bias=0.2)
    sp.fill(s.ellipse(8, 10, 4, 1.6) & globe, "blue", mode="flat", outline=False, bias=-0.15)
    sp.fill(s.poly([(4, 10), (5.5, 7), (7, 8.5), (8.5, 6.5), (11, 8), (12, 10)]) & ~s.ellipse(8, 10, 3.6, 1.3) & globe,
            "steel", mode="flat", outline=False)
    for x, y in ((5, 4), (9, 3), (11, 5), (7, 6), (10, 7)):
        sp.px([(x, y)], "ffffff")
    return sp


def tin_star():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        r = 6.5 if i % 2 == 0 else 2.8
        pts.append((8 + r * math.cos(a), 8 + r * math.sin(a)))
    star = s.poly(pts)
    sp.fill(star, "steel", radius=3, bias=0.15)
    sp.fill(s.circle(8, 8.3, 2.4) & star, "steel", mode="flat", bias=0.3, outline=False)
    sp.px([(6, 5), (7, 4)], "f4f6fa")
    return sp


def bat():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    wings = s.poly([(1, 5), (4, 7.5), (6, 6.5), (8, 8), (10, 6.5), (12, 7.5), (15, 5), (14, 10), (11.5, 9.5),
                    (10, 11.5), (8, 10.5), (6, 11.5), (4.5, 9.5), (2, 10)])
    sp.fill(wings, "purple", mode="flat", bias=-0.25)
    body = s.ellipse(8, 9, 2, 2.6) | s.poly([(6.3, 7), (6.5, 4.5), (7.6, 6.4)]) | s.poly([(9.7, 7), (9.5, 4.5), (8.4, 6.4)])
    sp.fill(body, "purple", radius=2, bias=-0.1)
    sp.px([(7, 8), (9, 8)], "ffe27a")
    return sp


def peach():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    fruit = s.circle(8, 9, 5.5)
    sp.fill(fruit, "orange", radius=4, bias=0.15)
    sp.put(s.ellipse(10, 9.5, 2.6, 4) & fruit, RAMPS["red"][3], alpha=0.55)
    sp.put(s.line([(8, 4.5), (8.6, 9), (8, 13)], 0.35) & fruit, RAMPS["orange"][1])
    sp.put(s.line([(8, 4), (8.5, 2.5)], 0.45), RAMPS["wood"][1])
    sp.fill(s.ellipse(10.5, 2.8, 2.2, 1), "leaf", radius=1, bias=0.1)
    return sp


def lights_jar():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    jar = s.rect(3.5, 4, 12.5, 15, r=2)
    sp.fill(jar, "glass", mode="vcyl", bias=-0.1)
    sp.fill(s.rect(4, 2, 12, 4.4, r=0.5), "steel", mode="hcyl")
    for x, y, c in ((6, 8, "ffe27a"), (10, 10, "ffd08a"), (8, 12, "fff4c0"), (9.5, 6.5, "ffb0a0")):
        sp.put(s.circle(x, y, 1.6) & jar, c, alpha=0.45)
        sp.px([(round(x), round(y))], c)
    return sp


def roadrunner():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    body = s.ellipse(7, 9, 3.6, 2.4) | s.poly([(4, 8.5), (0.5, 6), (1, 8), (4, 10)])
    head = s.circle(10.5, 5.5, 2)
    crest = s.poly([(9.5, 4), (8.5, 1), (10.5, 3.4), (11, 1.4), (11.6, 4)])
    sp.fill(body | head | crest, "brown", radius=2, bias=0.1)
    sp.put(s.ellipse(7.5, 10, 2.4, 1) & body, RAMPS["cream"][3])
    sp.put(s.poly([(12.2, 5.2), (15.5, 6), (12.2, 6.4)]), RAMPS["black"][2])
    sp.px([(11, 5)], OUTLINE)
    sp.px([(10, 6)], RAMPS["red"][3])
    sp.put(s.line([(6.5, 11), (5.5, 15)], 0.4) | s.line([(8, 11), (9, 15)], 0.4), RAMPS["steel"][2])
    return sp


def cherry_pie():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    tin = s.poly([(1, 10), (15, 10), (13.5, 14.5), (2.5, 14.5)])
    sp.fill(tin, "steel", mode="hcyl", bias=0.05)
    crust = s.ellipse(8, 9.6, 7.2, 3)
    sp.fill(crust, "wood", radius=3, bias=0.3)
    sp.fill(s.ellipse(8, 9.4, 5.6, 2.2), "red", mode="flat", bias=0.05, outline=False)
    for x in (4.6, 7, 9.4, 11.8):
        sp.put(s.rect(x, 7.4, x + 0.9, 11.4) & crust, RAMPS["wood"][3])
    sp.put(s.rect(2.8, 9, 13.2, 9.8) & crust, RAMPS["wood"][3])
    return sp


def fudge():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    box = s.rect(1.5, 9, 14.5, 15)
    sp.fill(box, "white", mode="vcyl", bias=-0.05)
    sp.put(s.rect(1.5, 11, 14.5, 12.4), RAMPS["red"][2])
    for x, ramp in ((2.5, "brown"), (7, "cream"), (10.5, "brown")):
        sp.fill(s.rect(x, 5, x + 3.8, 9.2, r=0.4), ramp, mode="flat", bias=0.1)
    sp.put(s.rect(7.3, 6.6, 10.6, 7.4), RAMPS["brown"][2])
    return sp


def petoskey_stone():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    stone = s.ellipse(8, 10, 6.5, 4.5)
    sp.fill(stone, "steel", radius=4, bias=-0.05)
    # The fossil coral's little six-sided cells, each with a dark eye.
    for x, y in ((4.5, 9), (7.5, 8), (10.5, 9), (6, 11.5), (9, 11.5), (12, 11.5), (7.5, 13.5)):
        sp.put(s.circle(x, y, 1.4) & stone, RAMPS["steel"][3])
        sp.px([(round(x), round(y))], RAMPS["black"][2])
    sp.px([(5, 7), (6, 6)], "f4f6fa")
    return sp


def pasty():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    crust = s.ellipse(8, 11, 7, 4) & s.below(6.5)
    sp.fill(crust, "gold", radius=3, bias=0.05)
    # The crimped edge along the top.
    for x in range(2, 15, 2):
        sp.put(s.circle(x, 8.4 - 0.08 * (x - 8) ** 2 + 1.5, 0.8) & crust, RAMPS["wood"][2])
    sp.px([(6, 10), (9, 11)], RAMPS["wood"][1])
    return sp


def agate():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    stone = s.ellipse(8, 9.5, 5.5, 5)
    sp.fill(stone, "orange", radius=4, bias=-0.1)
    # The bands of a Lake Superior agate.
    for r, ramp in ((4, "red"), (3, "cream"), (2, "red"), (1, "cream")):
        sp.put(s.ellipse(8.4, 9.8, r * 1.15, r) & ~s.ellipse(8.4, 9.8, r * 1.15 - 0.6, r - 0.6) & stone, RAMPS[ramp][2])
    sp.px([(5, 6), (6, 5)], "fff4e0")
    return sp


def trail_guide():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    book = s.poly([(2.5, 5), (13, 4), (13.5, 14.5), (3, 15)])
    sp.fill(book, "brown", mode="flat", bias=0.05)
    sp.fill(s.poly([(3.6, 13.6), (13, 13.2), (13.2, 14.4), (3.8, 14.8)]), "cream", mode="flat", outline=False)
    sp.put(s.rect(5, 7, 11, 7.6) | s.rect(5, 9, 10, 9.5), RAMPS["gold"][3])
    sp.fill(s.poly([(11, 4.2), (12.6, 4.1), (12.4, 8.5), (11.8, 7.6), (11.2, 8.5)]), "red", mode="flat", outline=False)
    return sp


def mail_pouch():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    bag = s.rect(2.5, 5.5, 13.5, 14.5, r=1.5)
    sp.fill(bag, "wood", mode="vcyl", bias=0.0)
    flap = s.poly([(2.5, 5.5), (13.5, 5.5), (13.5, 9), (8, 11), (2.5, 9)])
    sp.fill(flap, "brown", mode="flat", bias=0.05)
    sp.fill(s.rect(7, 9.6, 9, 11.6, r=0.4), "gold", mode="flat", bias=0.2)
    sp.fill(s.line([(3.5, 5.5), (5.5, 1.5), (10.5, 1.5), (12.5, 5.5)], 0.5), "brown", mode="flat", outline=False)
    return sp


def chimney_model():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    rock = s.poly([(1, 15), (5, 11), (7, 10), (7.3, 3), (8, 1.5), (8.7, 3), (9, 10), (11, 11), (15, 15)])
    sp.fill(rock, "cream", mode="vcyl", bias=-0.05)
    sp.put(s.rect(1, 12.5, 15, 13) & rock, RAMPS["cream"][1])
    return sp


def soda_water():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    bottle = s.rect(5, 6.5, 11, 15, r=1.5) | s.rect(6.8, 2, 9.2, 7)
    sp.fill(bottle, "glass", mode="vcyl", bias=0.0)
    sp.fill(s.rect(5, 9, 11, 12.5), "cream", mode="flat", outline=False)
    sp.put(s.rect(6, 10.3, 10, 10.9), RAMPS["red"][2])
    sp.fill(s.rect(6.5, 1, 9.5, 2.6), "steel", mode="flat", bias=0.1)
    sp.px([(7, 7), (9, 13), (8, 5)], RAMPS["white"][3])
    return sp


def potato():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    spud = s.ellipse(8, 10.5, 7, 4.3)
    sp.fill(spud, "wood", radius=3, bias=0.2, texture=0.2, seed=61)
    sp.px([(4, 9), (9, 8), (11, 11), (6, 12)], RAMPS["wood"][1])
    return sp


def huckleberry_jam():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    jar = s.rect(3.5, 5, 12.5, 15, r=1.5)
    sp.fill(jar, "purple", mode="vcyl", bias=-0.1)
    sp.fill(s.rect(3.5, 8.5, 12.5, 12), "cream", mode="flat", outline=False)
    sp.fill(s.circle(8, 10.2, 1.1), "purple", mode="flat", outline=False)
    sp.fill(s.rect(3, 2.5, 13, 5.5, r=0.6), "red", mode="flat", bias=0.05)
    for x in (4, 6, 8, 10, 12):
        sp.px([(x, 3)], RAMPS["white"][3])
    return sp


def antler_arch():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    arch = s.empty()
    for k in range(9):
        a = math.pi * k / 8
        x, y = 8 - math.cos(a) * 5.5, 14 - math.sin(a) * 10
        arch |= s.circle(x, y, 1.5)
    sp.fill(arch & ~s.ellipse(8, 14.5, 3.6, 8.2), "cream", mode="flat", bias=-0.05, texture=0.3, seed=71)
    return sp


def geyser_globe():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    sp.fill(s.rect(3.5, 12, 12.5, 15, r=0.8), "wood", mode="vcyl", bias=0.1)
    globe = s.circle(8, 7.5, 5.2)
    sp.fill(globe, "glass", mode="vcyl")
    sp.fill(s.poly([(7.2, 11.5), (7, 6), (6, 3.5), (8, 2.8), (10, 3.6), (9, 6), (8.8, 11.5)]) & globe, "white", mode="flat", outline=False)
    sp.fill(s.ellipse(8, 11.6, 3.5, 0.9) & globe, "cream", mode="flat", outline=False)
    sp.px([(5, 6), (11, 8), (6, 9)], RAMPS["white"][4])
    return sp


def bison_plush():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.ellipse(10, 10.5, 4.5, 3.2), "brown", mode="vcyl", bias=0.1)
    sp.fill(s.circle(5.5, 8.5, 3.8), "wood", mode="vcyl", bias=-0.05, texture=0.4, seed=72)
    sp.fill(s.rect(5, 12, 6.5, 15) | s.rect(11, 12.5, 12.5, 15), "brown", mode="flat", bias=-0.2)
    sp.fill(s.line([(3, 6), (2, 4)], 0.45) | s.line([(7, 5.5), (8, 3.6)], 0.45), "cream", mode="flat", outline=False)
    sp.px([(4, 9), (6, 9)], OUTLINE)
    return sp


def gold_pan():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    pan = s.ellipse(8, 10, 7, 4)
    sp.fill(pan, "steel", mode="vcyl", bias=0.05)
    sp.fill(s.ellipse(8, 10.3, 4.6, 2.4), "steel", mode="flat", bias=-0.25, outline=False)
    sp.px([(7, 10), (9, 11), (8, 9)], RAMPS["gold"][3])
    return sp


def flathead_cherries():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sack = s.poly([(3, 6), (13, 6), (13.5, 15), (2.5, 15)])
    sp.fill(sack, "cream", mode="vcyl", bias=-0.05)
    for x, y in ((5.5, 5.5), (8, 4.5), (10.5, 5.5)):
        sp.fill(s.circle(x, y, 1.8), "red", mode="flat", bias=-0.15)
    sp.fill(s.line([(8, 3), (9, 0.8)], 0.3), "leaf", mode="flat", outline=False)
    sp.put(s.rect(4, 10, 12, 11), RAMPS["red"][2])
    return sp


def glacier_pebbles():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    for (x, y, r), ramp in zip(((5, 11, 2.3), (9.5, 12, 2.6), (12.5, 9.5, 1.9), (7.5, 8, 2), (11, 6, 1.6)),
                               ("red", "green", "blue", "rust", "cyan")):
        sp.fill(s.ellipse(x, y, r, r * 0.8), ramp, mode="vcyl", bias=0.0)
    return sp


def lighthouse_model():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    tower = s.poly([(6, 4.5), (10, 4.5), (11, 15), (5, 15)])
    sp.fill(tower, "white", mode="vcyl")
    for i in range(3):
        y0 = 5.5 + i * 3.2
        stripe = s.poly([(4, y0), (12, y0 + 2.2), (12, y0 + 3.4), (4, y0 + 1.2)]) & s.poly([(6.5, 4.5), (9.5, 4.5), (10.5, 14.5), (5.5, 14.5)])
        sp.put(stripe, RAMPS["black"][2])
    sp.fill(s.rect(6.2, 2.5, 9.8, 4.6), "gold", mode="flat")
    sp.fill(s.poly([(5.5, 2.6), (8, 0.5), (10.5, 2.6)]), "black", mode="flat")
    sp.fill(s.rect(4.5, 14, 11.5, 15.5), "red", mode="flat", outline=False)
    return sp


def first_flight():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.rect(7.5, 9, 8.5, 15), "wood", mode="flat")
    sp.fill(s.rect(4, 14, 12, 15.5), "wood", mode="flat", bias=-0.1)
    for y in (3, 7):
        sp.fill(s.rect(0.5, y, 15.5, y + 1.3), "cream", mode="flat")
    for x in (3, 8, 13):
        sp.put(s.line([(x, 4.3), (x, 7)], 0.3), RAMPS["wood"][1])
    sp.fill(s.rect(6, 4.6, 7.4, 6.6), "cream", mode="flat", outline=False)
    return sp


def pirate_flag():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 6, 4)
    sp.fill(s.rect(3, 1, 4.2, 15), "wood", mode="flat")
    flag = s.poly([(4.2, 1.5), (14, 2.5), (13.5, 8.5), (4.2, 8)])
    sp.fill(flag, "black", mode="flat", bias=0.1)
    sp.fill(s.circle(9, 4.5, 1.6), "white", mode="flat", outline=False)
    sp.put(s.line([(6.8, 6.8), (11.2, 6.8)], 0.4) & flag, RAMPS["white"][3])
    sp.px([(8, 4), (10, 4)], OUTLINE)
    sp.fill(s.rect(1.5, 14, 6, 15.5), "steel", mode="flat")
    return sp


def sweetgrass_rose():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 3)
    sp.fill(s.line([(8, 7), (8, 15)], 0.6), "sage", mode="flat")
    sp.fill(s.ellipse(5.5, 11, 2.2, 1), "sage", mode="flat")
    sp.fill(s.circle(8, 5, 4), "cream", mode="vcyl", bias=-0.25)
    for r in (2.8, 1.6):
        sp.put(s.circle(8, 5, r) & ~s.circle(8, 5, r - 0.5), RAMPS["cream"][1])
    return sp


def pralines():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.rect(1.5, 10, 14.5, 15.5, r=0.6), "white", mode="flat", bias=-0.1)
    for i, x in enumerate((4, 8, 12)):
        sp.fill(s.ellipse(x, 10, 2.2, 1.6), "gold", mode="vcyl", bias=-0.2)
        sp.px([(x - 1, 9), (x + 1, 10)], RAMPS["brown"][2])
    sp.put(s.rect(1.5, 12.5, 14.5, 13.3), RAMPS["pink"][2])
    return sp


def fort_cannon():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.poly([(2, 9), (13.5, 6), (14.5, 8.5), (3, 12)]), "gold", mode="vcyl", bias=-0.1)
    sp.fill(s.circle(3, 10.5, 1.8), "gold", mode="flat", bias=-0.2)
    sp.fill(s.rect(4, 11, 12, 13.5), "wood", mode="flat")
    for x in (5.5, 10.5):
        sp.fill(s.circle(x, 13.5, 2), "wood", mode="flat", bias=-0.2)
    sp.px([(14, 7)], OUTLINE)
    return sp


def time_ball():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.rect(6, 12, 10, 15), "black", mode="flat")
    ball = s.circle(8, 7.5, 5)
    sp.fill(ball, "glass", mode="vcyl", bias=0.1)
    for x, y in ((6, 5), (9, 4), (11, 7), (7, 9), (10, 10), (5, 8)):
        sp.px([(x, y)], WHITE)
    sp.px([(8, 7), (6, 7)], RAMPS["pink"][3])
    return sp


def stovepipe_hat():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.ellipse(8, 13.5, 6.5, 1.6), "black", mode="flat", bias=0.15)
    sp.fill(s.rect(4.5, 2, 11.5, 13.5, r=0.6), "black", mode="hcyl", bias=0.15)
    sp.put(s.rect(4.5, 10.5, 11.5, 12), RAMPS["steel"][1])
    return sp


def coffee_pot():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    pot = s.rect(3.5, 5, 12, 14.5, r=1.5) | s.poly([(4, 5), (6, 2.5), (9.5, 2.5), (11.5, 5)])
    sp.fill(pot, "steel", mode="hcyl", bias=0.05)
    sp.fill(s.poly([(12, 7), (15, 5), (15.5, 6), (12, 9.5)]), "steel", mode="flat", bias=-0.1)
    sp.fill(s.line([(3.5, 6.5), (1.2, 8.5), (3.5, 12)], 0.6), "black", mode="flat", outline=False)
    sp.fill(s.rect(6.5, 9.5, 9, 14.5), "red", mode="flat", outline=False)
    sp.fill(s.circle(7.8, 1.8, 0.9), "black", mode="flat", outline=False)
    return sp


def incline_car():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.put(s.line([(0.5, 15), (15.5, 7)], 0.5), RAMPS["steel"][1])
    car = s.poly([(3, 6), (13, 6), (13, 12), (3, 14)])
    sp.fill(car, "red", mode="hcyl", bias=0.05)
    for x in (4.5, 8.5):
        sp.fill(s.rect(x, 7.2, x + 2.8, 9.6), "glass", mode="flat", outline=False)
    sp.fill(s.rect(2.5, 4.8, 13.5, 6.2), "cream", mode="flat")
    return sp


def highway_post():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    post = s.rect(5.5, 1.5, 10.5, 15, r=0.6)
    sp.fill(post, "cream", mode="hcyl", bias=-0.1)
    sp.fill(s.rect(5.5, 2.5, 10.5, 4.3) & post, "red", mode="hcyl", outline=False)
    sp.fill(s.rect(5.5, 6.3, 10.5, 8.1) & post, "blue", mode="hcyl", outline=False)
    sp.px([(7, 4), (7, 5), (7, 6), (8, 6)], RAMPS["blue"][2])
    sp.fill(s.circle(8, 11, 1.1), "brown", mode="flat", outline=False)
    return sp


def summit_pennant():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.rect(1.5, 2, 3, 15), "wood", mode="vcyl")
    flag = s.poly([(3, 3), (15, 7), (3, 11)])
    sp.fill(flag, "red", mode="flat", bias=0.05)
    sp.put(s.poly([(4.5, 9.5), (7, 6.5), (8.5, 8), (10, 7.2)]) & flag, WHITE)
    return sp


def wooden_boat():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    hull = s.poly([(1, 9), (15, 8.5), (13, 13.5), (3, 13.5)])
    sp.fill(hull, "wood", mode="hcyl", bias=0.05)
    sp.put(s.line([(2, 10.8), (14, 10.4)], 0.3) & hull, RAMPS["cream"][3])
    sp.fill(s.poly([(8, 8.6), (10.5, 5.8), (11.5, 5.8), (11, 8.6)]), "glass", mode="flat")
    sp.fill(s.rect(1, 12.5, 15, 15), "blue", mode="flat", outline=False, bias=-0.1)
    return sp


def jade_stone():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    stone = s.ellipse(8, 11.5, 5.6, 3.6)
    sp.fill(stone, "green", radius=3, bias=0.15)
    sp.put(s.ellipse(6.5, 10.2, 1.8, 0.8), WHITE, alpha=0.6)
    return sp


def sign_post():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    sp.fill(s.rect(7.2, 3, 8.8, 15), "wood", mode="vcyl")
    for y, x0, x1, ramp in ((3.5, 2, 12, "green"), (7, 5, 15, "blue"), (10.5, 1, 10, "red")):
        sp.fill(s.rect(x0, y, x1, y + 2.6), ramp, mode="flat", bias=0.05)
        sp.put(s.rect(x0 + 1.5, y + 1.1, x1 - 1.5, y + 1.6), WHITE, alpha=0.8)
    return sp


def sternwheeler():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    sp.fill(s.poly([(2.5, 11), (15, 11), (14, 14), (3, 14)]), "white", mode="hcyl", bias=0.05)
    sp.fill(s.rect(4, 8, 14, 11), "white", mode="flat", bias=0.15)
    sp.fill(s.rect(6, 5.5, 12, 8), "white", mode="flat", bias=0.2)
    sp.fill(s.rect(9, 1.5, 10.5, 5.5), "black", mode="flat")
    sp.fill(s.rect(0.5, 8.5, 3, 14), "red", mode="flat")
    sp.px([(5, 9), (7, 9), (9, 9), (11, 9), (13, 9)], RAMPS["navy"][2])
    return sp


def candy_cane():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 3)
    cane = s.line([(7, 15), (7, 6), (7.6, 3.2), (9.6, 1.8), (11.6, 3.2), (12.2, 6)], 2.4)
    sp.fill(cane, "white", mode="hcyl", bias=0.15)
    for y in (13, 10, 7):
        sp.put(s.poly([(5, y + 1.6), (9, y), (9, y + 1.4), (5, y + 3)]) & cane, RAMPS["red"][2])
    sp.put(s.rect(9, 0, 10.6, 5) & cane, RAMPS["red"][2])
    return sp


def ulu():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.rect(3, 13.4, 13, 15, r=0.5), "wood", mode="flat")
    blade = s.ellipse(8, 10, 5.6, 4.2) & s.below(9)
    sp.fill(blade, "steel", mode="hcyl", bias=0.2)
    sp.put(s.line([(3.6, 10.6), (12.4, 10.6)], 0.3), WHITE, alpha=0.6)
    sp.fill(s.rect(6.6, 6, 9.4, 9), "steel", mode="flat")
    sp.fill(s.rect(3.5, 3.6, 12.5, 6.4, r=1.2), "wood", mode="hcyl", bias=0.1)
    return sp


def lei():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    colours = ["pink", "gold", "white", "red", "purple", "orange"]
    for k in range(14):
        a = k * 2 * math.pi / 14
        x, y = 8 + math.cos(a) * 5.2, 9.5 + math.sin(a) * 3.8
        sp.fill(s.circle(x, y, 1.35), colours[k % len(colours)], radius=1, bias=0.15)
    return sp


def mini_surfboard():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 3)
    board = s.ellipse(8, 8, 2.8, 7)
    sp.fill(board, "white", mode="hcyl", bias=0.1)
    sp.put(board & s.rect(7.4, 0, 8.6, 16), RAMPS["cyan"][2])
    sp.put(board & s.rect(0, 10, 16, 11.4), RAMPS["red"][2])
    sp.fill(s.poly([(7, 14), (9, 14), (8, 15.6)]), "navy", mode="flat", outline=False)
    return sp


def coconut():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    nut = s.ellipse(8, 9.6, 5, 5)
    sp.fill(nut, "brown", radius=4, texture=0.35, seed=901)
    sp.put(s.ellipse(8, 9, 3, 1.4), RAMPS["cream"][3])
    sp.px([(6, 9), (8, 8), (10, 9)], RAMPS["red"][2])  # a painted hibiscus
    sp.px([(7, 12), (9, 12)], RAMPS["brown"][0])
    sp.put(s.rect(10, 2, 11, 5.5), RAMPS["green"][2])  # a little straw
    sp.put(s.rect(10.8, 2, 12.4, 2.8), RAMPS["green"][2])
    return sp


def black_sand():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    jar = s.rect(4.5, 4, 11.5, 15, r=1.6)
    sp.fill(jar, "glass", mode="hcyl", bias=0.2)
    sp.fill(s.rect(5.2, 9, 10.8, 14.4, r=1.2), "black", mode="flat", outline=False, texture=0.6, clump=0.6, seed=902)
    sp.px([(6, 11), (9, 12), (7, 13)], RAMPS["steel"][3])
    sp.fill(s.rect(5, 2.4, 11, 4.4, r=0.6), "wood", mode="vcyl")
    return sp


def survivor_shirt():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    shirt = s.poly([(4, 3), (6.5, 2), (9.5, 2), (12, 3), (15, 6), (13, 8), (12, 7), (12, 15), (4, 15), (4, 7), (3, 8), (1, 6)])
    sp.fill(shirt, "gold", mode="flat", bias=0.05, texture=0.15, seed=903)
    sp.put(s.ellipse(8, 2.4, 1.8, 1.2), RAMPS["gold"][1])
    # The winding road printed on the front, under "I SURVIVED".
    sp.put(s.rect(5.5, 5, 10.5, 5.8), RAMPS["brown"][1])
    sp.put(s.line([(6, 13.5), (9.5, 12), (6.5, 10), (9.5, 8)], 0.6), RAMPS["brown"][1])
    return sp


def maple_syrup():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    # A glass jug of amber syrup with a red maple-leaf label and a little handle.
    jug = s.ellipse(8, 10.6, 4.6, 4.4) | s.rect(6.4, 3, 9.6, 7)
    sp.fill(jug, "orange", mode="hcyl", bias=-0.05)
    sp.put(s.rect(6.8, 3.2, 9.2, 6.4) & jug, RAMPS["glass"][3], alpha=0.8)
    sp.fill(s.rect(5, 9, 11, 13, r=0.6), "white", mode="flat", outline=False, bias=0.15)
    sp.px([(8, 9), (7, 10), (8, 10), (9, 10), (6, 11), (8, 11), (10, 11), (8, 12)], RAMPS["red"][2])
    sp.fill(s.rect(6.2, 1.2, 9.8, 3), "red", mode="flat")
    sp.put(s.ellipse(5.6, 10, 0.6, 2) & jug, WHITE, alpha=0.5)
    return sp


def red_canoe():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    hull = s.poly([(0.5, 8.6), (2.6, 10), (13.4, 10), (15.5, 8.6), (14, 12.6), (2, 12.6)])
    sp.fill(hull, "red", mode="hcyl", bias=0.1)
    sp.put(s.rect(2.6, 9.4, 13.4, 10.2), RAMPS["wood"][3])
    for x in (5.5, 10.5):
        sp.put(s.rect(x, 9.4, x + 0.8, 11.6), RAMPS["wood"][2])
    paddle = s.line([(9, 2), (12.6, 9)], 0.7) | s.ellipse(12.8, 9.4, 1, 1.8)
    sp.fill(paddle, "wood", mode="flat", bias=0.1)
    return sp


def inukshuk():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    for x0, y0, x1, y1 in ((4, 11, 6.6, 15), (9.4, 11, 12, 15), (3, 8.6, 13, 11), (5.6, 5, 10.4, 8.6), (1, 3.4, 15, 5),
                           (6.4, 0.8, 9.6, 3.4)):
        sp.fill(s.rect(x0, y0, x1, y1, r=0.6), "steel", mode="flat", bias=0.05, texture=0.3, seed=int(x0 * 10 + y0))
    return sp


def glacier_water():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 3)
    bottle = s.rect(5, 5, 11, 15, r=1.6) | s.rect(6.6, 2.4, 9.4, 5)
    sp.fill(bottle, "glass", mode="hcyl", bias=0.25)
    sp.put(s.rect(5.6, 8, 10.4, 14.4) & bottle, RAMPS["cyan"][3], alpha=0.6)
    sp.fill(s.rect(5, 9.4, 11, 12.4), "white", mode="flat", outline=False, bias=0.1)
    sp.put(s.poly([(6, 12), (8, 9.8), (10, 12)]), RAMPS["cyan"][2])
    sp.fill(s.rect(6.4, 1, 9.6, 2.6), "navy", mode="flat")
    return sp


def edge_of(s, mask):
    """The ring of pixels just inside a mask."""
    inner = mask.copy()
    inner[1:, :] &= mask[:-1, :]
    inner[:-1, :] &= mask[1:, :]
    inner[:, 1:] &= mask[:, :-1]
    inner[:, :-1] &= mask[:, 1:]
    return mask & ~inner


def badwater_salt():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    # A little shaker of salt from the lowest place in North America.
    shaker = s.rect(5, 4.4, 11, 14.6, r=1.8)
    sp.fill(shaker, "glass", mode="hcyl", bias=0.25)
    sp.put(s.rect(5.6, 7, 10.4, 14) & shaker, RAMPS["white"][4])
    sp.fill(s.rect(5, 9, 11, 12, r=0.4), "navy", mode="flat", outline=False)
    sp.put(s.rect(6, 10.2, 10, 10.8), RAMPS["white"][3])
    sp.fill(s.ellipse(8, 3.8, 3, 1.6) | s.rect(5, 3.8, 11, 5), "steel", mode="hcyl", bias=0.2)
    sp.px([(7, 3), (9, 3)], OUTLINE)
    return sp


def film_reel():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    reel = s.circle(8, 8.4, 6)
    sp.fill(reel, "steel", mode="flat", bias=0.1)
    for a in range(0, 360, 60):
        r = math.radians(a + 30)
        sp.fill(s.circle(8 + math.cos(r) * 3.4, 8.4 + math.sin(r) * 3.4, 1.4), "black", mode="flat", outline=False)
    sp.fill(s.circle(8, 8.4, 1), "white", mode="flat", outline=False)
    sp.fill(s.rect(10, 12.4, 16, 14.6), "black", mode="flat")
    for x in (11, 13, 15):
        sp.px([(x, 13)], RAMPS["white"][3])
    return sp


def bristlecone_cone():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    cone = s.ellipse(8, 8.8, 3.6, 5.6)
    sp.fill(cone, "brown", mode="vcyl", bias=0.05)
    for y in range(5, 15, 2):
        for x in (6, 8, 10):
            if cone[y, x]:
                sp.px([(x + (y // 2) % 2, y)], RAMPS["wood"][3])
    sp.put(s.line([(8, 3.4), (8.6, 1.2)], 0.4), RAMPS["wood"][2])
    for x, y in ((6, 6), (10, 9), (7, 12)):
        sp.px([(x, y)], RAMPS["white"][3])  # little sticky drops of resin
    return sp


def halfdome_globe():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 5)
    sp.fill(s.rect(3.4, 12, 12.6, 15, r=0.8), "wood", mode="hcyl")
    glass = s.circle(8, 7.4, 5.4)
    sp.fill(glass, "glass", mode="flat", bias=0.2)
    dome = s.poly([(4.4, 11.4), (5.6, 6.4), (6.8, 4.6), (9, 4.8), (11, 7.4), (11.8, 11.4)]) & glass
    sp.fill(dome, "steel", mode="flat", outline=False, bias=0.1)
    sp.put(s.rect(5, 4, 7, 12) & dome, RAMPS["steel"][1])
    sp.px([(4, 5), (10, 3), (12, 6), (6, 2)], RAMPS["white"][4])
    sp.put(s.ellipse(5.6, 5.4, 0.8, 1.6) & glass, WHITE, alpha=0.5)
    return sp



def nutcracker():
    """A wooden nutcracker soldier from Rothenburg's year-round Christmas shop."""
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    sp.fill(s.rect(5.4, 13, 10.6, 15), "black", mode="flat")
    sp.fill(s.rect(5.8, 9.4, 7.6, 13) | s.rect(8.4, 9.4, 10.2, 13), "white", mode="vcyl")
    sp.fill(s.rect(5, 5.6, 11, 9.8, r=0.6), "red", mode="vcyl")
    sp.put(s.rect(5, 8.6, 11, 9.2), RAMPS["gold"][3])
    sp.fill(s.rect(5.6, 3, 10.4, 5.8, r=0.8), "skin", mode="flat", bias=0.1)
    sp.fill(s.rect(5.2, 0.4, 10.8, 3, r=0.6), "black", mode="vcyl")
    sp.put(s.rect(6.4, 4.6, 9.6, 5.4), RAMPS["white"][4])
    sp.px([(7, 3), (9, 3)], OUTLINE)
    return sp


def limewood_angel():
    """A little angel carved in pale limewood, after Riemenschneider's altar."""
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    wings = s.ellipse(4.6, 7, 2.6, 4) | s.ellipse(11.4, 7, 2.6, 4)
    sp.fill(wings, "cream", mode="flat", bias=-0.05)
    robe = s.poly([(6.4, 6), (9.6, 6), (11.4, 15), (4.6, 15)])
    sp.fill(robe, "cream", mode="vcyl", bias=0.1, texture=0.3, seed=71)
    for x in (7, 9):
        sp.put(s.line([(x, 8), (x - 0.6 + (x - 8) * 0.8, 14.6)], 0.3), RAMPS["cream"][1])
    sp.fill(s.circle(8, 4, 2), "cream", mode="dome", bias=0.15)
    sp.put(s.circle(8, 2.6, 2.4) & ~s.circle(8, 2.6, 1.8) & s.above(2.6), RAMPS["gold"][3])
    return sp


def suevite():
    """A chip of suevite, the grey stone the meteorite made, flecked with glass."""
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    stone = s.poly([(2, 12), (3.4, 7), (7, 4.6), (12, 5.4), (14.4, 9), (13.4, 13.4), (6, 14.4)])
    sp.fill(stone, "steel", mode="dome", texture=0.55, clump=1.0, seed=72, bias=-0.05)
    sp.px([(5, 9), (9, 7), (11, 11), (7, 12), (12, 8)], RAMPS["cyan"][3])
    sp.px([(6, 7), (10, 10)], "4a3a3a")
    return sp


def swan():
    """A white swan figurine, King Ludwig's emblem, from Hohenschwangau."""
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    body = s.ellipse(8.6, 11.4, 5.6, 2.8) | s.poly([(11, 9), (14.6, 7.4), (14, 10.6)])
    neck = s.line([(5, 10), (4, 6), (5, 3), (7, 2.6)], 1.3)
    sp.fill(body | neck, "white", mode="dome", bias=0.15)
    sp.fill(s.poly([(7, 2.2), (9.4, 3), (7.2, 3.6)]), "orange", mode="flat", outline=False)
    sp.px([(6, 2)], OUTLINE)
    sp.put(s.ellipse(8, 14.2, 6.4, 1.0), RAMPS["cyan"][3], alpha=0.7)
    return sp


SOUVENIRS = {
    "nutcracker": nutcracker, "limewood_angel": limewood_angel, "suevite": suevite, "swan": swan,
    "rocket": rocket, "blue_whale": blue_whale, "spray_can": spray_can, "meteorite": meteorite,
    "petrified_wood": petrified_wood, "ferris_wheel": ferris_wheel, "sea_otter": sea_otter, "cable_car": cable_car,
    "redwood_cone": redwood_cone, "space_needle": space_needle, "headwaters": headwaters, "blue_ox": blue_ox,
    "twine": twine, "whitewash_brush": whitewash_brush, "arch_globe": arch_globe, "guitar_pick": guitar_pick,
    "barrel": barrel, "cheese": cheese, "corn": corn, "jackalope": jackalope, "granite": granite, "copper": copper,
    "cornmeal": cornmeal, "boot": boot, "magnolia": magnolia, "beads": beads, "sand_dollar": sand_dollar,
    "flamingo": flamingo, "conch": conch, "dice": dice, "mule": mule, "red_rock": red_rock, "big_apple": big_apple,
    "ship_bottle": ship_bottle, "pebble": pebble, "witch_hat": witch_hat, "crab": crab, "gold_nugget": gold_nugget,
    "sand_jar": sand_jar, "donut": donut, "liberty_bell": liberty_bell, "marmot": marmot,
    "aspen_leaf": aspen_leaf, "toy_train": toy_train,
    "pumice": pumice, "rose": rose, "obsidian": obsidian, "snow_globe": snow_globe,
    "tin_star": tin_star, "bat": bat, "peach": peach, "lights_jar": lights_jar, "roadrunner": roadrunner,
    "cherry_pie": cherry_pie, "fudge": fudge, "petoskey_stone": petoskey_stone, "pasty": pasty, "agate": agate,
    "trail_guide": trail_guide, "mail_pouch": mail_pouch, "chimney_model": chimney_model, "soda_water": soda_water,
    "potato": potato, "huckleberry_jam": huckleberry_jam,
    "antler_arch": antler_arch, "geyser_globe": geyser_globe, "bison_plush": bison_plush, "gold_pan": gold_pan,
    "flathead_cherries": flathead_cherries, "glacier_pebbles": glacier_pebbles,
    "lighthouse_model": lighthouse_model, "first_flight": first_flight, "pirate_flag": pirate_flag,
    "sweetgrass_rose": sweetgrass_rose, "pralines": pralines, "fort_cannon": fort_cannon,
    "time_ball": time_ball, "stovepipe_hat": stovepipe_hat, "coffee_pot": coffee_pot, "incline_car": incline_car,
    "highway_post": highway_post, "summit_pennant": summit_pennant, "wooden_boat": wooden_boat,
    "jade_stone": jade_stone, "sign_post": sign_post, "sternwheeler": sternwheeler, "candy_cane": candy_cane, "ulu": ulu,
    "lei": lei, "mini_surfboard": mini_surfboard, "coconut": coconut, "black_sand": black_sand,
    "survivor_shirt": survivor_shirt,
    "maple_syrup": maple_syrup, "red_canoe": red_canoe, "inukshuk": inukshuk, "glacier_water": glacier_water,
    "badwater_salt": badwater_salt, "film_reel": film_reel, "bristlecone_cone": bristlecone_cone,
    "halfdome_globe": halfdome_globe,
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, draw in SOUVENIRS.items():
        draw().save_flat(os.path.join(OUT, name + ".png"))
    print("Wrote %d souvenirs to %s" % (len(SOUVENIRS), os.path.normpath(OUT)))


if __name__ == "__main__":
    main()
