#!/usr/bin/env python3
"""Draws the diner dishes your buddy eats along the way: art/food/<id>.png.

Run it after changing anything here:  python3 tools/make_food.py
(needs numpy and Pillow, like make_sprites.py)

Each is a 16x16 plate, bowl or slice, seen a little from above and sitting
on the bottom of its square (drawn over your buddy's head on the desktop,
and 4x on the Garage's diner menu board). Which stop serves which, and what
they're called, is scripts/diners.gd.
"""

import math
import os

from spritekit import OUTLINE, RAMPS, WHITE, Sprite, edge

N = 16
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "food")


def shadow(sp, cx=8, rx=6):
    s = sp.s
    sp.put(s.ellipse(cx, 15.2, rx, 1.0) & ~sp.filled, OUTLINE, alpha=0.25)


def plate(sp, ramp="white"):
    """A round plate, its rim catching the light."""
    s = sp.s
    shadow(sp, 8, 7)
    dish = s.ellipse(8, 12.6, 7.4, 2.6)
    sp.fill(dish, ramp, mode="flat", bias=0.15)
    sp.put(s.ellipse(8, 12.3, 5.4, 1.6) & dish, RAMPS[ramp][2])
    return dish


def bowl(sp, soup, ramp="white"):
    """A deep bowl, with `soup` in it; returns the soup's surface."""
    s = sp.s
    shadow(sp, 8, 6)
    body = s.ellipse(8, 9.6, 6.8, 5.2) & s.below(9.6)
    sp.fill(body | s.ellipse(8, 9.6, 6.8, 2), ramp, mode="hcyl", bias=0.1)
    top = s.ellipse(8, 9.6, 5.8, 1.5)
    sp.fill(top, soup, mode="flat", outline=False, bias=0.1)
    return top


def slice_of(sp, filling, top=None, crust="tan", lattice=False, height=3.0):
    """A slice of pie or cake on a plate: its top, its cut side and crust."""
    s = sp.s
    plate(sp)
    y = 11.0
    face = s.poly([(2.4, y - height), (13.2, y - height - 1.6), (13.6, y - 1.4), (2.4, y)])
    sp.fill(face, filling, mode="flat", bias=0.05)
    sp.put(face & s.below(y - 1.0) & ~s.right_of(13.0), RAMPS[crust][3])
    sp.put(face & s.right_of(12.4), RAMPS[crust][2])
    lid = s.poly([(2.4, y - height), (13.2, y - height - 1.6), (11.5, y - height - 3.2)])
    sp.fill(lid, top or filling, mode="flat", bias=0.25)
    if lattice:
        for x in (5, 8, 11):
            sp.put(s.line([(x, y - height - 0.2), (x + 1.2, y - height - 2.6)], 0.8) & lid, RAMPS[crust][3])
    return face, lid


def bun(sp, cx=8, cy=9.6, rx=5.6, ry=2.8, ramp="tan"):
    s = sp.s
    roll = s.ellipse(cx, cy, rx, ry)
    sp.fill(roll, ramp, radius=3, bias=0.2)
    return roll


# --- The dishes ---------------------------------------------------------------

def deep_dish():
    sp = Sprite(N, N)
    s = sp.s
    face, lid = slice_of(sp, "red", top="red", crust="tan", height=3.6)
    sp.put(s.rect(2.4, 6, 13.6, 7.4) & face, RAMPS["gold"][3])
    sp.px([(6, 5), (9, 4), (11, 4)], RAMPS["gold"][4])
    sp.px([(7, 4)], RAMPS["leaf"][2])
    return sp


def green_chile_stew():
    sp = Sprite(N, N)
    top = bowl(sp, "leaf")
    sp.px([(5, 9), (8, 10), (10, 9)], RAMPS["cream"][3])
    sp.px([(7, 9), (11, 10)], RAMPS["orange"][3])
    return sp


def chowder_bowl():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    loaf = s.ellipse(8, 9.6, 6.6, 5.4) & s.below(6.5)
    sp.fill(loaf, "tan", radius=4, bias=0.15, texture=0.2, seed=7)
    soup = s.ellipse(8, 8, 4.8, 1.4)
    sp.fill(soup, "cream", mode="flat", outline=False, bias=0.2)
    sp.px([(6, 8), (9, 8)], RAMPS["leaf"][2])
    return sp


def fish_chips():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    for i, x in enumerate((3, 5, 4)):
        sp.fill(s.rect(x, 7 + i, x + 1.2, 12), "gold", mode="flat", bias=0.3)
    sp.fill(s.ellipse(10, 10, 4, 2), "gold", radius=2, bias=0.1, texture=0.3, seed=3)
    sp.fill(s.circle(13.2, 12.2, 1.2), "gold", mode="flat", bias=0.4)
    return sp


def _burger(patty="brown", extra="leaf"):
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    sp.fill(s.ellipse(8, 11.4, 5.4, 1.4), "tan", mode="flat")
    sp.fill(s.ellipse(8, 10.2, 5.6, 1.4), patty, mode="flat", bias=-0.1)
    sp.put(s.ellipse(8, 9.4, 5.8, 0.9), RAMPS[extra][3])
    top = s.ellipse(8, 8, 5.4, 3) & s.above(9)
    sp.fill(top, "tan", radius=3, bias=0.25)
    sp.px([(6, 6), (9, 6), (8, 7)], RAMPS["cream"][4])
    return sp


def juicy_lucy():
    sp = _burger()
    sp.put(sp.s.ellipse(8, 10.2, 2, 0.6), RAMPS["gold"][4])
    return sp


def beignets():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    for cx, cy in ((5, 10.5), (10.5, 10.5), (7.8, 8.4)):
        b = s.rect(cx - 2.4, cy - 1.8, cx + 2.4, cy + 1.8, r=1)
        sp.fill(b, "tan", radius=2, bias=0.2)
        sp.put(b & ~s.below(cy - 0.4) & ~s.above(cy - 1.6), RAMPS["white"][4])
    sp.px([(3, 8), (12, 8), (6, 6)], WHITE)
    return sp


def boston_cream():
    sp = Sprite(N, N)
    s = sp.s
    face, lid = slice_of(sp, "cream", top="brown", crust="cream", height=4.4)
    sp.put(s.rect(2.4, 8.4, 13.6, 9.4) & face, RAMPS["gold"][4])
    sp.put(s.rect(2.4, 6.4, 13.6, 7.2) & face, RAMPS["brown"][2])
    return sp


def wings():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    for cx, cy, a in ((5, 10.5, 1), (9, 11, -1), (7.5, 8.6, 1)):
        w = s.ellipse(cx, cy, 2.4, 1.5)
        sp.fill(w, "orange", radius=2, bias=0.05)
        sp.px([(int(cx), int(cy) - 1)], RAMPS["red"][2])
    for x in (12, 13.4):
        sp.fill(s.rect(x, 6.5, x + 1, 11.5), "leaf", mode="vcyl", bias=0.3)
    return sp


def biscuits():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    for cx in (5.4, 10.6):
        b = s.rect(cx - 2.6, 7.6, cx + 2.6, 11.6, r=1.2)
        sp.fill(b, "tan", mode="vcyl", bias=0.2)
        sp.put(b & s.below(9.2) & ~s.below(9.8), RAMPS["tan"][1])
    sp.fill(s.ellipse(8, 11, 5.2, 1.6), "cream", mode="flat", bias=0.1)
    sp.px([(6, 11), (9, 11)], RAMPS["steel"][2])
    return sp


def hot_chicken():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    sp.fill(s.rect(3, 10, 11, 12, r=0.5), "white", mode="flat", bias=0.2)
    sp.fill(s.ellipse(7, 8.8, 4.2, 2.4), "red", radius=2, bias=0.15, texture=0.3, seed=11)
    sp.fill(s.ellipse(12.2, 10.8, 1.6, 1.1), "leaf", mode="flat", bias=0.2)
    return sp


def gumbo():
    sp = Sprite(N, N)
    s = sp.s
    bowl(sp, "brown")
    sp.fill(s.ellipse(8.5, 9, 2.2, 1.2), "white", mode="flat", outline=False, bias=0.3)
    sp.px([(5, 10), (11, 10)], RAMPS["pink"][3])
    sp.px([(6, 9)], RAMPS["leaf"][2])
    return sp


def key_lime():
    sp = Sprite(N, N)
    slice_of(sp, "sage", top="cream", crust="tan", height=3.0)
    sp.px([(11, 4)], RAMPS["leaf"][3])
    return sp


def shrimp_cocktail():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    cup = s.poly([(3, 5), (13, 5), (10, 10), (6, 10)])
    sp.fill(cup, "glass", mode="vcyl")
    sp.fill(s.rect(7.4, 10, 8.6, 14), "glass", mode="vcyl")
    sp.fill(s.ellipse(8, 14.4, 3, 0.9), "glass", mode="flat")
    sp.put(s.poly([(4, 6), (12, 6), (9.6, 9), (6.4, 9)]), RAMPS["red"][2])
    for x in (4, 7, 10):
        sp.fill(s.line([(x, 5.6), (x + 1, 3.2), (x + 2.4, 3.6)], 1.4), "pink", mode="flat", bias=0.2)
    sp.fill(s.circle(12.6, 4.6, 1.2), "gold", mode="flat", bias=0.3)
    return sp


def fry_bread():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    bread = s.ellipse(8, 10, 5.8, 2.6)
    sp.fill(bread, "tan", radius=3, bias=0.25, texture=0.3, seed=5)
    sp.put(s.line([(4, 9.4), (7, 10.6), (10, 9), (12, 10)], 0.6) & bread, RAMPS["gold"][4])
    return sp


def cheesecake():
    sp = Sprite(N, N)
    face, lid = slice_of(sp, "cream", top="red", crust="tan", height=3.6)
    sp.px([(6, 5), (9, 4)], RAMPS["red"][4])
    return sp


def lobster_roll():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    bun(sp, 8, 10.4, 6, 2.2)
    filling = s.ellipse(8, 8.4, 4.6, 1.8)
    sp.fill(filling, "pink", radius=2, bias=0.1, texture=0.3, seed=9)
    sp.px([(5, 8), (8, 7), (11, 8)], RAMPS["red"][3])
    sp.px([(7, 7)], RAMPS["leaf"][2])
    return sp


def omelette():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    egg = s.ellipse(8, 10.6, 5.6, 2.6) & s.below(8.6)
    sp.fill(egg, "gold", radius=3, bias=0.3)
    sp.px([(5, 10), (8, 11), (10, 10)], RAMPS["leaf"][2])
    sp.px([(6, 11), (11, 11)], RAMPS["red"][3])
    sp.px([(9, 10)], RAMPS["pink"][3])
    return sp


def donut():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    ring = s.ellipse(8, 9.6, 5, 2.8) & ~s.ellipse(8, 9.4, 1.6, 0.8)
    sp.fill(ring, "tan", radius=3, bias=0.15)
    icing = s.ellipse(8, 9.2, 4.4, 2.2) & ~s.ellipse(8, 9.4, 2, 1)
    sp.put(icing, RAMPS["pink"][3])
    sp.px([(5, 9), (7, 8), (10, 8), (11, 10), (6, 10)], WHITE)
    sp.px([(9, 10), (4, 10)], RAMPS["blue"][3])
    return sp


def cedar_salmon():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    plank = s.poly([(1, 12), (13, 10), (15, 12.6), (3, 14.6)])
    sp.fill(plank, "wood", mode="flat", bias=0.1)
    fillet = s.ellipse(8, 10.4, 5, 2.2)
    sp.fill(fillet, "orange", radius=2, bias=0.2)
    for x in (5, 7.5, 10):
        sp.put(s.line([(x, 9), (x + 1, 11.6)], 0.5) & fillet, RAMPS["pink"][4])
    sp.px([(12, 9)], RAMPS["gold"][4])
    return sp


def marionberry():
    sp = Sprite(N, N)
    slice_of(sp, "purple", top="purple", crust="tan", lattice=True, height=3.2)
    return sp


def brisket():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    for i, x in enumerate((3.2, 6.2, 9.2)):
        b = s.rect(x, 8 + (i % 2) * 0.6, x + 2.8, 12, r=0.6)
        sp.fill(b, "brown", mode="flat", bias=-0.05)
        sp.put(b & s.below(8.8 + (i % 2) * 0.6) & ~s.below(9.6 + (i % 2) * 0.6), RAMPS["pink"][3])
    sp.fill(s.ellipse(13, 11, 1.4, 1), "leaf", mode="flat", bias=0.3)
    sp.fill(s.rect(1.8, 10.4, 3.4, 12), "white", mode="flat")
    return sp


def peach_cobbler():
    sp = Sprite(N, N)
    s = sp.s
    bowl(sp, "orange")
    for x, y in ((5, 9), (8, 8.6), (11, 9.2), (6.6, 10)):
        sp.fill(s.circle(x, y, 1.2), "tan", mode="flat", outline=False, bias=0.25)
    sp.fill(s.ellipse(9, 8.4, 1.6, 0.9), "white", mode="flat", outline=False, bias=0.3)
    return sp


def cherry_pie():
    sp = Sprite(N, N)
    slice_of(sp, "red", top="red", crust="tan", lattice=True, height=3.2)
    return sp


def pasty():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    p = s.ellipse(8, 11, 5.8, 3.4) & s.above(11.6)
    sp.fill(p, "tan", radius=3, bias=0.2)
    for x in range(3, 14, 2):
        sp.px([(x, 7 + abs(8 - x) // 3)], RAMPS["tan"][1])
    return sp


def runza():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    b = s.rect(3, 7, 13, 12, r=2)
    sp.fill(b, "tan", radius=3, bias=0.25)
    sp.px([(7, 8), (9, 8)], RAMPS["cream"][4])
    return sp


def baked_potato():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    p = s.ellipse(8, 10, 5.8, 2.8)
    sp.fill(p, "brown", radius=3, bias=0.1, texture=0.3, seed=4)
    sp.fill(s.ellipse(8, 9.4, 3.4, 1.2), "cream", mode="flat", outline=False, bias=0.2)
    sp.fill(s.rect(7, 8, 9.4, 9.2), "gold", mode="flat", bias=0.4)
    sp.px([(6, 9), (10, 9)], RAMPS["leaf"][3])
    return sp


def bison_burger():
    return _burger(patty="black", extra="green")


def huckleberry_cone():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 3)
    cone = s.poly([(5, 7.6), (11, 7.6), (8, 15)])
    sp.fill(cone, "tan", mode="flat", bias=0.15)
    for k in range(3):
        sp.put(s.line([(5.5 + k * 2, 8), (8.5 + k, 13)], 0.4) & cone, RAMPS["tan"][1])
    scoop = s.circle(8, 5.4, 3.6) & s.above(8.2)
    sp.fill(scoop, "purple", radius=3, bias=0.35)
    sp.px([(7, 3), (9, 4), (6, 5)], RAMPS["purple"][1])
    return sp


def shrimp_grits():
    sp = Sprite(N, N)
    s = sp.s
    bowl(sp, "cream")
    for x in (5.6, 8.4, 11):
        sp.fill(s.line([(x - 1, 9.6), (x, 8.6), (x + 1, 9.6)], 1.2), "pink", mode="flat", outline=False, bias=0.2)
    sp.px([(7, 10), (10, 10)], RAMPS["leaf"][2])
    return sp


def pralines():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    for cx, cy in ((5, 11), (10.6, 11), (7.8, 9)):
        c = s.ellipse(cx, cy, 2.6, 1.4)
        sp.fill(c, "brown", radius=2, bias=0.3, texture=0.3, seed=int(cx * 10))
        sp.px([(int(cx), int(cy))], RAMPS["cream"][3])
    return sp


def shoofly():
    sp = Sprite(N, N)
    s = sp.s
    face, lid = slice_of(sp, "brown", top="tan", crust="tan", height=3.2)
    sp.px([(5, 6), (8, 5), (10, 5), (7, 6)], RAMPS["cream"][3])
    return sp


def pierogies():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    for cx, cy in ((5, 10.6), (10.6, 10.6), (7.8, 8.6)):
        d = s.ellipse(cx, cy + 0.6, 2.8, 1.8) & s.above(cy + 0.8)
        sp.fill(d, "cream", radius=2, bias=0.2)
    sp.px([(6, 10), (9, 9), (11, 10)], RAMPS["gold"][3])
    sp.px([(8, 11)], RAMPS["leaf"][2])
    return sp


def cinnamon_bun():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    bun = s.ellipse(8, 10, 6, 3.4)
    sp.fill(bun, "tan", radius=2, bias=0.15)
    swirl = [(8 + r * 0.9 * math.cos(r * 1.4), 9.6 + r * 0.45 * math.sin(r * 1.4)) for r in [x * 0.4 for x in range(13)]]
    sp.put(s.line(swirl, 0.5) & bun, RAMPS["brown"][2])
    sp.put(s.ellipse(8, 8.8, 4.2, 1.6) & bun, WHITE, alpha=0.75)
    return sp


def reindeer_dog():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    bun = s.ellipse(8, 11.4, 7, 2.4)
    sp.fill(bun, "tan", radius=2, bias=0.1)
    dog = s.line([(2, 9.8), (14, 9.2)], 1.5)
    sp.fill(dog, "red", mode="hcyl", bias=-0.15)
    sp.put(s.line([(3.5, 8.6), (6, 9.4), (8.5, 8.4), (11, 9.2), (13, 8.4)], 0.45), RAMPS["gold"][3])
    sp.px([(5, 8), (9, 8), (12, 8)], RAMPS["brown"][3])
    return sp


def shave_ice():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 4)
    cup = s.poly([(4.5, 9), (11.5, 9), (10.4, 15), (5.6, 15)])
    sp.fill(cup, "white", mode="hcyl", bias=0.1)
    ice = s.circle(8, 7.4, 4.4) & s.above(10)
    sp.fill(ice, "white", radius=3, bias=0.2)
    sp.put(ice & s.left_of(6.6), RAMPS["red"][3], alpha=0.85)
    sp.put(ice & s.right_of(6.6) & s.left_of(9.4), RAMPS["gold"][4], alpha=0.85)
    sp.put(ice & s.right_of(9.4), RAMPS["cyan"][3], alpha=0.85)
    sp.put(s.line([(10.5, 5), (13, 1.5)], 0.4), RAMPS["pink"][2])
    return sp


def banana_bread():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    loaf = s.rect(2, 6.5, 14, 13.5, r=2)
    sp.fill(loaf, "brown", mode="vcyl", bias=0.05, texture=0.25, seed=905)
    sp.put(s.ellipse(8, 7.2, 5, 1.4), RAMPS["brown"][3])
    # A thick slice cut off and leaning against it.
    slice_ = s.rect(10.5, 8, 14.5, 14.5, r=1)
    sp.fill(slice_, "tan", mode="flat", bias=0.15, texture=0.3, seed=906)
    sp.put(edge_of(s, slice_), RAMPS["brown"][2])
    return sp


def saskatoon_pie():
    sp = Sprite(N, N)
    s = sp.s
    slice_of(sp, "navy", top="navy", crust="tan", lattice=True, height=3.2)
    sp.fill(s.ellipse(12.6, 6.4, 1.8, 1.2), "white", mode="flat", bias=0.2)  # whipped cream
    return sp


def poutine():
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    boat = s.poly([(2, 9), (14, 9), (12.6, 14.6), (3.4, 14.6)])
    sp.fill(boat, "white", mode="hcyl", bias=0.1)
    sp.put(s.rect(2.4, 11, 13.6, 11.8) & boat, RAMPS["red"][2])
    for x0, y0, x1, y1 in ((3.4, 7.6, 7, 5.6), (5.4, 8, 9.4, 6.2), (8, 7.4, 12.6, 6), (10, 8.6, 13.4, 7.2), (4, 6.4, 7.4, 4.8)):
        fry = s.line([(x0, y0), (x1, y1)], 1.4)
        sp.put(fry, RAMPS["gold"][3])
        sp.put(fry & s.below((y0 + y1) / 2 + 0.4), RAMPS["gold"][2])
    gravy = s.ellipse(8.4, 8.2, 3.4, 1.2)
    sp.put(gravy, RAMPS["brown"][2], alpha=0.8)
    sp.px([(5, 7), (8, 6), (11, 7)], RAMPS["cream"][4])  # cheese curds
    return sp


def edge_of(s, mask):
    """The ring of pixels just inside a mask."""
    inner = mask.copy()
    inner[1:, :] &= mask[:-1, :]
    inner[:-1, :] &= mask[1:, :]
    inner[:, 1:] &= mask[:, :-1]
    inner[:, :-1] &= mask[:, 1:]
    return mask & ~inner


def sheepherder_bread():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp, "wood")
    # A round crusty loaf, scored on top, with a slice cut off and buttered.
    loaf = s.ellipse(7, 8.6, 5.4, 4.2) & s.above(11.6)
    sp.fill(loaf, "tan", mode="vcyl", radius=3, bias=-0.05, texture=0.3, seed=41)
    for x in (5, 7.5):
        sp.put(s.line([(x, 6), (x + 1.4, 9)], 0.35) & loaf, RAMPS["tan"][1])
    slab = s.rect(11, 7.6, 14, 12.2, r=1)
    sp.fill(slab, "cream", mode="flat", bias=0.2)
    sp.put(edge(slab), RAMPS["tan"][1])
    sp.fill(s.rect(11.6, 7, 13.4, 8.2, r=0.4), "gold", mode="flat", bias=0.35, outline=False)
    return sp


def fish_tacos():
    sp = Sprite(N, N)
    s = sp.s
    plate(sp)
    for cx in (5.2, 10.8):
        shell = s.ellipse(cx, 10.4, 3.6, 2.6) & s.below(9.6)
        sp.fill(shell, "cream", mode="flat", bias=0.15)
        sp.fill(s.ellipse(cx, 9.4, 3.0, 1.3), "gold", mode="flat", bias=0.1, outline=False, texture=0.4, seed=int(cx * 10))
        sp.px([(int(cx) - 1, 8), (int(cx) + 1, 9)], RAMPS["leaf"][3])
        sp.px([(int(cx), 8)], RAMPS["red"][3])
    sp.fill(s.circle(13.4, 13, 1.2), "leaf", mode="flat", bias=0.3)  # a lime wedge
    return sp



def schneeball():
    """A Rothenburg Schneeball: strips of pastry balled up, fried and dusted
    with sugar like a snowball."""
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 6)
    sp.fill(s.ellipse(8, 13, 6.4, 1.8), "white", mode="hcyl", bias=0.1)
    ball = s.circle(8, 8, 5)
    sp.fill(ball, "gold", mode="dome", bias=0.05)
    for y in (5, 7.4, 9.8):
        sp.put(s.line([(3.6, y), (12.4, y + 1.2)], 0.4) & ball, RAMPS["gold"][1])
    sp.put(ball & s.above(7.4), RAMPS["white"][4], alpha=0.75)
    sp.px([(6, 9), (9, 10), (11, 8)], RAMPS["white"][4])
    return sp


def kasspatzen():
    """Allgäu Kässpatzen: soft egg noodles in melted mountain cheese, crispy
    fried onions on top, in an iron pan."""
    sp = Sprite(N, N)
    s = sp.s
    shadow(sp, 8, 7)
    pan = s.ellipse(8, 10.4, 6.4, 3.4)
    sp.fill(pan, "black", mode="hcyl")
    sp.put(s.rect(13.6, 9.6, 16, 10.6), RAMPS["black"][2])
    food = s.ellipse(8, 9.8, 5.2, 2.4)
    sp.fill(food, "gold", mode="flat", bias=0.25, texture=0.5, clump=0.8, seed=81, outline=False)
    sp.px([(5, 9), (7, 8), (9, 9), (11, 8), (8, 10), (6, 10)], RAMPS["brown"][2])
    sp.px([(10, 10), (4, 10)], RAMPS["green"][3])
    return sp


FOOD = {
    "schneeball": schneeball, "kasspatzen": kasspatzen,
    "deep_dish": deep_dish, "green_chile_stew": green_chile_stew, "chowder_bowl": chowder_bowl,
    "fish_chips": fish_chips, "juicy_lucy": juicy_lucy, "beignets": beignets, "boston_cream": boston_cream,
    "wings": wings, "biscuits": biscuits, "hot_chicken": hot_chicken, "gumbo": gumbo, "key_lime": key_lime,
    "shrimp_cocktail": shrimp_cocktail, "fry_bread": fry_bread, "cheesecake": cheesecake,
    "lobster_roll": lobster_roll, "omelette": omelette, "donut": donut, "cedar_salmon": cedar_salmon,
    "marionberry": marionberry, "brisket": brisket, "peach_cobbler": peach_cobbler, "cherry_pie": cherry_pie,
    "pasty": pasty, "runza": runza, "baked_potato": baked_potato, "bison_burger": bison_burger,
    "huckleberry_cone": huckleberry_cone, "shrimp_grits": shrimp_grits, "pralines": pralines,
    "shoofly": shoofly, "pierogies": pierogies, "cinnamon_bun": cinnamon_bun, "reindeer_dog": reindeer_dog,
    "shave_ice": shave_ice, "banana_bread": banana_bread, "saskatoon_pie": saskatoon_pie, "poutine": poutine,
    "sheepherder_bread": sheepherder_bread, "fish_tacos": fish_tacos,
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, draw in FOOD.items():
        draw().save_flat(os.path.join(OUT, name + ".png"))
    print("Wrote %d dishes to %s" % (len(FOOD), os.path.normpath(OUT)))


if __name__ == "__main__":
    main()
