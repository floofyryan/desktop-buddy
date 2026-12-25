#!/usr/bin/env python3
"""Generates all of the game's pixel art in ../art.

Run it after changing anything here:  python3 tools/make_sprites.py
(needs numpy and Pillow: pip install numpy pillow)

Everything is painted from shapes with tools/spritekit.py, at twice the
game's "art pixel" resolution: the game draws these images at half size
(see Buddy.ART_RES), so 1 pixel here is 2 screen pixels.

To use hand-drawn art instead, draw over the PNGs in art/ (e.g. in Aseprite)
and stop running this script, keeping the canvas sizes and layout:
  pilot, hats, suits, extras: 32x44, all lined up on the same canvas
  vehicles: art/vehicles/<name>_<layer><frame>_{paint,lines}.png
    layer "back" is drawn behind the pilot, "front" in front of it.
    "paint" pixels are greys that get recoloured with the equipped paint
    (use only the five greys in spritekit.PAINT_GREYS).
"""

import math
import os

import numpy as np

from spritekit import BLUSH, EYE, OUTLINE, PAINT, RAMPS, WHITE, Shapes, Sprite, edge, rgba, write_png

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art")
VEHICLES = os.path.join(ROOT, "vehicles")

PILOT_W, PILOT_H = 32, 44
LOOK = os.path.join(ROOT, "look")
EYES = [(15, 18), (22, 18)]  # top-left of each eye: the far one, then the near one
MOUTH = "b0545a"
IRIS = "5b4a8c"  # the glow at the bottom of the eyes
# shade, base, light, and a soft shade between shade and base: tinted with
# the skin tone in game (any grey works: the shader maps it along the ramp).
SKIN_GREYS = [PAINT[1], PAINT[2], PAINT[3], "939393"]
HAIR_GREYS = PAINT  # tinted with the hair colour in game


def art(name):
    return os.path.join(ROOT, name)


# --- Pilot ---------------------------------------------------------------------
# A chibi pilot in a blue flight jacket, facing right in three-quarter view,
# in a flat, bold style: flat colours, dark outlines, simple strong features.
#
# The character is built from layers that players choose in the Garage's
# Character tab (see scripts/look.gd):
#   pilot_*.png         the body and a bald head; skin is in greys, tinted
#                       with the chosen skin tone
#   look/hair_<style>   hair in greys, tinted with the hair colour
#                       (_back: behind the body, _hat: what shows under a hat)
#   look/eyes_, brows_, mouth_, beard_, glasses_, blush
# Hats, suits and extras are drawn on the same 32x44 canvas, so the head
# (centred near (16.5, 18)) and torso (x 10-23.5, y 28-38) stay put.
#
# The head is placed pixel by pixel: at this size every pixel of a face
# matters. Rows of the canvas: (first column, last column), inclusive.

SKULL_ROWS = {8: (13, 20), 9: (10, 23), 10: (8, 25), 11: (7, 26), 12: (6, 26), 13: (6, 27), 14: (5, 27),
              15: (5, 27), 16: (5, 27), 17: (5, 27), 18: (5, 27), 19: (5, 27), 20: (5, 27), 21: (5, 27),
              22: (6, 27), 23: (7, 27), 24: (8, 26), 25: (10, 26), 26: (12, 25), 27: (14, 23)}
EAR_LINE = [(10, 17), (9, 18), (9, 19), (9, 20), (10, 21)]
EAR_SHADE = [(10, 18), (10, 19), (10, 20)]
NOSE = [(21, 22)]


def rows_mask(rows, w=PILOT_W, h=PILOT_H):
    m = np.zeros((h, w), bool)
    for y, (x0, x1) in rows.items():
        m[y, x0:x1 + 1] = True
    return m


def pts_mask(points, w=PILOT_W, h=PILOT_H):
    m = np.zeros((h, w), bool)
    for x, y in points:
        if 0 <= x < w and 0 <= y < h:
            m[int(y), int(x)] = True
    return m


def outline_of(mask):
    """Pixels just outside mask (4-neighbours)."""
    h, w = mask.shape
    p = np.pad(mask, 1, constant_values=False)
    near = p[0:h, 1:w + 1] | p[2:h + 2, 1:w + 1] | p[1:h + 1, 0:w] | p[1:h + 1, 2:w + 2]
    return near & ~mask


SKULL = rows_mask(SKULL_ROWS)


def pilot_head(sp, skin=SKIN_GREYS):
    """The bald head: skin, ear, nose and outline."""
    s = sp.s
    sp.put(SKULL, skin[1])
    # A soft shadow along the jaw and the back of the head, darker only
    # right under the chin.
    sp.put(SKULL & (s.rect(0, 26, 32, 28) | (s.rect(0, 22, 9.5, 28))), skin[3])
    sp.put(SKULL & s.rect(14, 27, 24, 28), skin[0])
    sp.put(pts_mask(EAR_SHADE + NOSE), skin[0])
    sp.put(pts_mask(EAR_LINE), OUTLINE)
    sp.put(pts_mask([(11, 10), (12, 10), (10, 11), (13, 9)]), skin[2])  # shine, for bald heads
    sp.put(outline_of(SKULL) & ~(sp.filled & s.above(26.5)), OUTLINE)


def pilot_body(sp, legs=(0, 0), breathe=False, skin=SKIN_GREYS):
    """The pilot, facing right, without hair or a face. legs = (back leg dx,
    front leg dx) for walking."""
    s = sp.s
    # Legs and boots first, so the jacket overlaps their tops. The far leg is darker.
    flat = dict(mode="flat", selout=False)
    for i, (x0, dx) in enumerate(((11, legs[0]), (17.5, legs[1]))):
        lift = 1 if dx > 0 else 0
        leg = s.rect(x0 + dx, 36, x0 + dx + 4.5, 41.5 - lift)
        sp.fill(leg, "navy", mode="vcyl", selout=False, bias=-0.3 if i == 0 else 0.05)
        boot = s.rect(x0 + dx - 1, 40 - lift, x0 + dx + 5.5, 44 - lift, r=1.2) | s.ellipse(x0 + dx + 4.5, 42.4 - lift, 2.6, 1.7)
        sp.fill(boot, "brown", **flat)
        sp.put(s.rect(x0 + dx - 0.5, 40.5 - lift, x0 + dx + 3, 41.5 - lift) & boot & ~edge(boot), RAMPS["brown"][3])

    upper = Sprite(PILOT_W, PILOT_H)
    u = upper.s
    # Back arm and hand, a shade darker since they're further away.
    upper.fill(u.rect(8, 29, 12.5, 35.5, r=2.2), "navy", mode="vcyl", selout=False, bias=-0.1)
    hand = u.circle(10, 36.2, 2)
    upper.put(hand, skin[0])
    upper.put(outline_of(hand), OUTLINE)
    # Jacket: collar, zip, badge and a slim belt.
    torso = u.rect(10, 28, 23.5, 38, r=3)
    # Lit from the left like the clothes (see suit()), with a pocket and seams.
    upper.fill(torso, "blue", mode="vcyl", radius=4, bias=0.05, selout=False)
    upper.put(torso & u.rect(12, 31.5, 15, 31.9) & ~edge(torso), RAMPS["blue"][1])
    upper.put(torso & u.rect(12, 32, 15, 33.5) & ~edge(torso) & ~u.rect(12, 32, 15, 32.6), RAMPS["blue"][1])
    upper.put(u.line([(17, 30), (17, 34)]), RAMPS["blue"][1])
    upper.px([(17, 30)], RAMPS["gold"][3])
    upper.px([(19, 31), (20, 31), (21, 31)], RAMPS["gold"][3])
    upper.px([(20, 32)], RAMPS["gold"][2])
    upper.fill(u.rect(10.3, 35, 23.2, 37), "brown", outline=False, **flat)
    upper.put(u.rect(10, 37, 23.5, 38) & torso & ~edge(torso), RAMPS["blue"][1])
    upper.fill(u.rect(16, 34.6, 19, 37.4), "gold", **flat)
    upper.px([(17, 36)], RAMPS["brown"][1])
    # Neck and collar.
    upper.put(u.rect(15, 26.5, 19.5, 29.5), skin[3])
    upper.put(u.rect(15, 26.5, 19.5, 28), skin[0])
    upper.fill(u.poly([(11.5, 28), (16.6, 28.5), (15.5, 31.5)]), "white", **flat)
    upper.fill(u.poly([(17.4, 28.5), (22.5, 28), (18.5, 31.5)]), "white", **flat)
    pilot_head(upper, skin)
    # Front arm, slightly bent, with a cuff and hand.
    arm = u.rect(20.5, 29, 25, 35.3, r=2.2)
    upper.fill(arm, "blue", mode="vcyl", selout=False)
    upper.put(u.rect(20.6, 34, 24.9, 35) & arm & ~edge(arm), RAMPS["blue"][3])
    upper.put(u.rect(21, 32, 23, 33) & arm & ~edge(arm), RAMPS["blue"][1])  # the elbow crease
    # Shadows that seat the jacket: under the collar and beside the arm.
    upper.put(torso & u.rect(19.5, 30, 20.5, 35) & ~edge(torso), RAMPS["blue"][1])
    hand = u.circle(22.9, 36.4, 2.1)
    upper.put(hand, skin[1])
    upper.put(outline_of(hand) & ~arm, OUTLINE)
    if breathe:
        upper.shift(0, 1)
    sp.paste(upper)


def pilot_hands(skin=SKIN_GREYS):
    """Just the hands (in skin greys), drawn over suits so they match the
    chosen skin tone. The back hand tucks behind the body."""
    sp = Sprite(PILOT_W, PILOT_H)
    u = sp.s
    torso = u.rect(10, 28, 23.5, 38, r=3)
    hand = u.circle(10, 36.2, 2)
    sp.put(hand & ~torso, skin[0])
    sp.put(outline_of(hand) & ~torso, OUTLINE)
    arm = u.rect(20.5, 29, 25, 35.3, r=2.2)
    hand = u.circle(22.9, 36.4, 2.1)
    sp.put(hand, skin[1])
    sp.put(outline_of(hand) & ~arm, OUTLINE)
    return sp


def pilot_hand_back(skin=SKIN_GREYS):
    """The back hand alone, for when the front one is raised (see below)."""
    sp = Sprite(PILOT_W, PILOT_H)
    u = sp.s
    torso = u.rect(10, 28, 23.5, 38, r=3)
    hand = u.circle(10, 36.2, 2)
    sp.put(hand & ~torso, skin[0])
    sp.put(outline_of(hand) & ~torso, OUTLINE)
    return sp


def pilot_hand_up(skin=SKIN_GREYS):
    """The front hand alone, outlined all round, in the same place as in
    pilot_hands(): seated in a ride, the game draws it raised (with what it
    holds) so it shows over the door or the rail."""
    sp = Sprite(PILOT_W, PILOT_H)
    u = sp.s
    hand = u.circle(22.9, 36.4, 2.1)
    sp.put(hand, skin[1])
    sp.put(hand & u.below(37.4) & u.left_of(23.5), skin[0])
    sp.put(outline_of(hand), OUTLINE)
    return sp


def pilot(legs=(0, 0), breathe=False, skin=SKIN_GREYS):
    sp = Sprite(PILOT_W, PILOT_H)
    pilot_body(sp, legs, breathe, skin)
    return sp


# --- Hair styles -----------------------------------------------------------------
# Each style is a mask over the canvas (in front of the face) and optionally
# one behind the body. Fringes are given column by column: hair covers the
# face down to that row.

CROWN_ROWS = {7: (12, 21), 8: (10, 23), 9: (8, 25), 10: (7, 26), 11: (6, 27), 12: (5, 27), 13: (5, 28),
              14: (4, 28)}
BACK_ROWS = {15: (4, 9), 16: (4, 9), 17: (4, 8), 18: (4, 7), 19: (4, 7), 20: (4, 7), 21: (4, 7), 22: (5, 7),
             23: (5, 7)}


def fringe(bottoms, top=15):
    m = np.zeros((PILOT_H, PILOT_W), bool)
    for x, bottom in bottoms.items():
        m[top:bottom + 1, x] = True
    return m


def circles(spec):
    m = np.zeros((PILOT_H, PILOT_W), bool)
    ys, xs = np.mgrid[0:PILOT_H, 0:PILOT_W]
    for cx, cy, r in spec:
        m |= (xs + 0.5 - cx) ** 2 + (ys + 0.5 - cy) ** 2 <= r * r
    return m


def poly_mask(points):
    return Shapes(PILOT_W, PILOT_H).poly(points)


SIDE_SWEPT = {9: 19, 10: 18, 11: 16, 12: 15, 13: 15, 14: 15, 15: 15, 16: 14, 17: 14, 18: 15, 19: 14, 20: 14,
              21: 14, 22: 14, 23: 15, 24: 14, 25: 14, 26: 15, 27: 15, 28: 14}
TUFT = [(17, 6), (18, 6), (18, 5), (19, 5), (19, 4), (20, 4), (21, 4), (20, 5)]


def hair_styles():
    """name -> (front mask, back mask or None, highlight pixels)"""
    crown = rows_mask(CROWN_ROWS)
    back = rows_mask(BACK_ROWS)
    styles = {}
    styles["short"] = (crown | back | fringe(SIDE_SWEPT) | pts_mask(TUFT), None,
                       [(10, 9), (11, 9), (12, 8), (13, 8), (9, 10), (16, 8), (17, 8), (8, 12), (6, 15), (19, 5)])
    buzz = (SKULL & ~Shapes(PILOT_W, PILOT_H).below(13.5)) | (SKULL & Shapes(PILOT_W, PILOT_H).left_of(8.5)
                                                              & ~Shapes(PILOT_W, PILOT_H).below(21.5))
    styles["buzz"] = (buzz, None, [])
    spikes = poly_mask([(6, 11), (7, 3), (11, 8), (13, 0), (16, 6), (20, 0.5), (21.5, 7), (26, 2), (25.5, 9),
                        (30, 8), (27.5, 13), (6, 13)])
    spiky_fringe = {9: 18, 10: 17, 11: 15, 12: 14, 13: 16, 14: 17, 15: 15, 16: 14, 17: 15, 18: 16, 19: 17,
                    20: 15, 21: 14, 22: 15, 23: 16, 24: 14, 25: 14, 26: 15, 27: 14, 28: 14}
    styles["spiky"] = (crown | back | spikes | fringe(spiky_fringe), None, [(12, 3), (19, 3), (24, 5), (9, 7)])
    crest = poly_mask([(12, 10), (11, 6), (13, 7), (13.5, 2), (16, 4.5), (17.5, 0), (19.5, 4), (22, 1.5),
                       (22.5, 5.5), (25.5, 4.5), (24, 9), (22, 10.5)])
    shaved = SKULL & ~Shapes(PILOT_W, PILOT_H).below(13.5)
    styles["mohawk"] = (crest | shaved, None, [(15, 4), (16, 5), (14, 6), (20, 4)])
    # Bob: a rounded helmet of hair cut bluntly at the jaw, with full bangs,
    # curving in a little at the ends.
    bob_bangs = {9: 18, 10: 17, 11: 16, **{x: 15 for x in range(12, 27)}, 27: 16, 28: 17}
    bob_window = SKULL & fringe({x: 43 for x in range(10, 29)}, top=0) & ~fringe(bob_bangs, top=0)
    bob_shape = (Shapes(PILOT_W, PILOT_H).ellipse(16.5, 14, 13.5, 9.5) & Shapes(PILOT_W, PILOT_H).above(17)) \
        | poly_mask([(3, 12), (11, 12), (11.5, 24), (10, 27.5), (6, 28), (3.5, 26), (2.5, 19)]) \
        | poly_mask([(25, 12), (30, 13), (30.5, 22), (29.5, 26.5), (27, 27), (26.5, 20)])
    styles["bob"] = ((crown | bob_shape) & ~bob_window, None,
                     [(11, 8), (12, 7), (13, 7), (14, 7), (8, 10), (5, 15), (5, 17), (28, 17)])
    # Long hair: a soft side-swept fringe, a lock falling over the near
    # shoulder in front of the face, and a full curtain down the back that
    # ends in tapered tips.
    s_ = Shapes(PILOT_W, PILOT_H)
    long_bangs = {9: 18, 10: 17, 11: 16, 12: 15, 13: 15, 14: 14, 15: 14, 16: 14, 17: 13, 18: 13, 19: 13, 20: 13,
                  21: 14, 22: 14, 23: 14, 24: 15, 25: 15, 26: 16, 27: 17, 28: 18}
    # The face shows through a window below the fringe; everything else
    # around it is hair.
    face_window = SKULL & fringe({x: 43 for x in range(10, 29)}, top=0) & ~fringe(long_bangs, top=0)
    dome = s_.ellipse(16.5, 14, 13.5, 9.5) & s_.above(17)
    near_lock = poly_mask([(24.5, 11), (29.5, 12), (31, 19), (30.5, 26), (29.5, 32), (27.5, 36), (26, 31),
                           (26, 24), (25, 18)])
    far_side = poly_mask([(3, 10), (10, 10), (11, 18), (10.5, 24), (9, 30), (6.5, 33.5), (3.5, 30), (2.5, 22),
                          (2.5, 15)])
    long_back = poly_mask([(2, 11), (13, 11), (14, 22), (14, 31), (13, 37), (11.5, 40), (10, 37.5), (8.5, 40.5),
                           (6.5, 37.5), (4.5, 40), (3, 36.5), (1.5, 37), (0.5, 30), (0.5, 20)])
    styles["long"] = ((crown | dome | near_lock | far_side) & ~face_window, long_back,
                      [(11, 8), (12, 7), (13, 7), (14, 7), (8, 10), (28, 16), (28, 17), (29, 22), (4, 16), (4, 17)])
    # Long waves: the same, rippling and a little fuller.
    wave_lock = poly_mask([(24.5, 11), (29.5, 12), (31.5, 17), (30, 22), (31.5, 27), (30.5, 32), (31.5, 36),
                           (28.5, 38), (27.5, 33), (26.5, 29), (27.5, 24), (25.5, 19)])
    wave_side = poly_mask([(3, 10), (10, 10), (11, 17), (9.5, 21), (10.5, 26), (9, 31), (10, 34), (6.5, 36),
                           (4, 32), (2, 27), (3, 22), (1.5, 16)])
    wave_back = poly_mask([(1, 11), (13.5, 11), (15, 20), (15.5, 28), (14, 33), (15, 37), (13, 41), (11, 38.5),
                           (9, 41.5), (7, 38.5), (5, 41.5), (3, 38), (1, 39), (0, 34), (1, 29), (0, 24), (1, 18)])
    styles["wavy"] = ((crown | dome | wave_lock | wave_side) & ~face_window, wave_back,
                      [(11, 8), (12, 7), (13, 7), (14, 7), (8, 10), (29, 15), (28, 25), (29, 31), (4, 15), (3, 24)])
    # Pigtails: two bunches tied low at the sides, hanging in soft curves.
    pig_left = circles([(3.2, 19, 3.4), (2.6, 24.5, 3.0), (3.2, 29, 2.2)]) | poly_mask([(5, 14), (1, 18), (6.5, 18)])
    pig_right = circles([(29.6, 18.5, 2.6), (30, 23.5, 2.4), (29.5, 28, 1.8)]) | poly_mask([(26, 13), (31, 17), (27, 18)])
    straight = {x: (15 if x % 4 else 16) for x in range(9, 29)}
    styles["pigtails"] = (crown | back | pig_left | fringe(straight), pig_right,
                          [(11, 9), (12, 8), (13, 8), (2, 21), (2, 22), (29, 20), (29, 21)])
    # A side braid over the near shoulder, in plaited sections.
    braid = poly_mask([(25, 13), (29, 14), (29.5, 20), (28.5, 26), (28, 33), (26.5, 36), (25, 33), (25.5, 26),
                       (26, 20)])
    styles["braid"] = (crown | back | fringe(long_bangs, top=12) | braid, None,
                       [(11, 9), (12, 8), (13, 8), (14, 8), (5, 14)])
    # Pixie cut: short and close, with a long swept fringe and a soft nape.
    pixie_fringe = {9: 19, 10: 18, 11: 18, 12: 17, 13: 17, 14: 17, 15: 16, 16: 16, 17: 16, 18: 15, 19: 15,
                    20: 15, 21: 14, 22: 14, 23: 14, 24: 14, 25: 13, 26: 13, 27: 13, 28: 13}
    pixie_tufts = poly_mask([(9, 9), (11, 5.5), (13, 8), (15, 5), (17, 7.5), (19.5, 5.5), (20.5, 8.5)])
    styles["pixie"] = (crown | back | pixie_tufts | fringe(pixie_fringe, top=12), None,
                       [(11, 9), (12, 8), (13, 8), (12, 6), (16, 6), (20, 8), (21, 8), (22, 8), (25, 10)])
    # A top knot: hair pulled up into a round bun, with wisps framing the face.
    knot = circles([(14.5, 4.2, 4.3)])
    wisps = poly_mask([(25.5, 13), (28, 14), (28.5, 19), (27.5, 22), (26.5, 18)])
    styles["topbun"] = (crown | back | knot | wisps | fringe(straight), None,
                        [(12, 2), (13, 1), (14, 1), (11, 9), (12, 8), (13, 8)])
    tail = poly_mask([(7, 11), (3, 13), (0.5, 20), (1, 28), (3.5, 33), (5.5, 27), (6, 19), (8.5, 14)])
    styles["ponytail"] = (crown | back | fringe(SIDE_SWEPT), tail, [(10, 9), (11, 9), (12, 8), (13, 8), (2, 20),
                                                                     (2, 23)])
    buns = circles([(8.5, 6.5, 4.2), (24.5, 5.5, 4.2)])
    straight = {x: (15 if x % 4 else 16) for x in range(9, 29)}
    styles["buns"] = (crown | back | buns | fringe(straight), None, [(7, 4), (8, 4), (23, 3), (24, 3), (12, 8)])
    afro = circles([(16.5, 12.5, 12.5), (6, 9.5, 5), (27, 9.5, 5), (5, 14, 4.5), (28, 14, 3.5), (5, 19, 4.6),
                    (28, 18, 3.6), (11, 5, 4.2), (22, 5, 4.2), (16.5, 4, 3.6)])
    afro &= ~(SKULL & Shapes(PILOT_W, PILOT_H).below(15.5) & Shapes(PILOT_W, PILOT_H).right_of(10.5))
    styles["afro"] = (afro, None, [(9, 4), (10, 3), (14, 2), (6, 8), (5, 9)])
    curls = crown | back | circles([(7, 9, 3), (11, 6, 3), (16, 5, 3), (21, 5.5, 3), (25.5, 8, 3), (28, 12.5, 2.6),
                                    (5, 13, 3), (4.5, 18, 2.6)])
    curly_fringe = {9: 18, 10: 17, 11: 16, 12: 15, 13: 16, 14: 16, 15: 15, 16: 16, 17: 16, 18: 15, 19: 16,
                    20: 16, 21: 15, 22: 16, 23: 16, 24: 15, 25: 15, 26: 16, 27: 15, 28: 14}
    styles["curly"] = (curls | fringe(curly_fringe), None, [(10, 5), (15, 3), (20, 4), (6, 8), (26, 7)])
    swoop = {9: 18, 10: 17, 11: 15, 12: 14, 13: 14, 14: 14, 15: 14, 16: 13, 17: 13, 18: 13, 19: 13, 20: 13,
             21: 13, 22: 13, 23: 13, 24: 13, 25: 13, 26: 13, 27: 13, 28: 13}
    swept = crown | back | fringe(swoop, top=13) | poly_mask([(18, 7), (25, 6), (29, 9), (29, 13), (22, 9)])
    styles["sidepart"] = (swept, None, [(13, 8), (14, 8), (15, 8), (20, 8), (21, 8), (22, 8), (23, 8), (26, 9)])
    styles["bald"] = (np.zeros((PILOT_H, PILOT_W), bool), None, [])
    return styles


# Which styles show texture lines (strands, curls, stubble) inside the hair.
# Round parts of a style, shaded as balls: (cx, cy, r).
HAIR_BALLS = {
    "buns": [(8.5, 6.5, 4.2), (24.5, 5.5, 4.2)],
    "topbun": [(14.5, 4.2, 4.3)],
    "pigtails": [(3.2, 19, 3.4), (2.6, 24.5, 3.0), (29.6, 18.5, 2.6), (30, 23.5, 2.4)],
}


def _hair_depth(mask):
    """For each hair pixel: rows down from the top of the hair in its column,
    and whether it's at the bottom of a lock (no hair below)."""
    h, w = mask.shape
    depth = np.zeros((h, w), int)
    for x in range(w):
        ys = np.nonzero(mask[:, x])[0]
        if len(ys):
            depth[:, x] = np.arange(h) - ys[0]
    tips = mask & ~np.roll(mask, -1, axis=0)
    return depth, tips


def strands(sp, mask, colors):
    """Straight hair: a glossy band across the crown broken by strands, strand
    lines running down to darker tips, and shadow at the back and in the
    lengths."""
    s = sp.s
    depth, tips = _hair_depth(mask)
    xs = np.broadcast_to(np.arange(PILOT_W), mask.shape)
    ys = np.broadcast_to(np.arange(PILOT_H)[:, None], mask.shape)
    gap = (xs % 4) == 1  # the gaps between strands
    # Shadow first: the back of the head, the far side and the lengths
    # below the ears, in alternating strands so they read as hair.
    back = mask & (ys >= 14) & ((xs <= 8) | (ys >= 24)) & ((xs + ys // 5) % 3 != 0)
    sp.put(back, colors[1])
    sp.put(mask & (ys >= 30) & ((xs + 1) % 3 != 0), colors[1])
    # The sheen: an arc two or three rows down from the top of the hair.
    band = mask & (depth >= 2) & (depth <= 3) & (ys <= 14) & ~(gap & (depth == 3) & (xs % 8 == 1))
    sp.put(band & ~((depth == 3) & ((xs % 5) == 0)), colors[3])
    sp.put(band & (depth == 2) & (xs >= 8) & (xs <= 15), colors[4])
    # Strand lines leading into each tip, and the tips themselves darker.
    lead = np.roll(tips, -1, axis=0) | np.roll(tips, -2, axis=0)
    sp.put(mask & lead & gap & (ys >= 9), colors[1])
    sp.put(tips & (ys >= 11), colors[1])
    sp.put(tips & (ys >= 11) & (xs % 4 == 0) & (ys >= 28), colors[0])


def curls(sp, mask, colors):
    """Curly hair: fat ringlets, each a shaded little C, lit more on top."""
    s = sp.s
    sp.put(mask & s.below(16), colors[1])
    for row, cy in enumerate(np.arange(1.5, 42, 3.6)):
        for cx in np.arange(1.0 + (row % 2) * 2.2, 33, 4.4):
            ring = s.circle(cx, cy, 2.5) & mask
            if ring.sum() < 6:
                continue
            sp.put(ring, colors[2])
            sp.put(ring & ~s.circle(cx - 0.6, cy - 0.8, 2.2), colors[1])
            if cy < 16:
                sp.put(ring & s.circle(cx - 0.9, cy - 1.0, 0.9), colors[3])
            if cy < 9:
                sp.put(ring & s.circle(cx - 1.1, cy - 1.2, 0.5), colors[4])


def hair_sprite(mask, highlights, style, colors=HAIR_GREYS, skull_edge=True, shaved=False):
    """shaved: draw the whole mask as stubble (a mohawk under a hat)."""
    sp = Sprite(PILOT_W, PILOT_H)
    s = sp.s
    mask = mask & s.rect(1, 1, PILOT_W - 1, PILOT_H - 1)  # leave room for the outline
    if not mask.any():
        return sp
    curly = style in ("curly", "afro")
    sp.put(mask, colors[2])
    if curly:
        curls(sp, mask, colors)
    elif style not in ("buzz", "mohawk"):
        strands(sp, mask, colors)
    # Buns, knots and bunches: shaded as balls of their own, with a crease
    # where they meet the head.
    for cx, cy, r in HAIR_BALLS.get(style, []):
        ball = s.circle(cx, cy, r) & mask
        sp.fill(ball, colors, mode="dome", outline=False, bias=0.05)
        sp.put(edge(ball, mask & ~ball) & s.below(cy), colors[1])
    if style == "buzz":
        ys, xs = np.nonzero(mask)
        sp.put(pts_mask([(x, y) for x, y in zip(xs, ys) if (x + y) % 2]), colors[1])
    if style == "mohawk":
        # Shaved sides: a fine stubble pattern; the crest stands on top.
        side = mask & SKULL
        if not shaved:
            side &= ~poly_mask([(12, 10), (13, 6), (22.5, 5.5), (22, 10.5)])
        sp.erase(side)
        ys, xs = np.nonzero(side)
        sp.put(pts_mask([(x, y) for x, y in zip(xs, ys) if (x + y) % 2 == 0]), colors[1])
    if style == "braid":
        # Plaited sections: each one lit on top and shadowed underneath.
        plait = mask & s.below(19.5) & s.right_of(24.5)
        for y in range(20, 36, 3):
            sp.put(plait & s.rect(0, y, 32, y + 1), colors[1])
            sp.put(plait & s.rect(0, y + 1, 32, y + 2) & s.right_of(26.5), colors[3])
        sp.put(plait & s.rect(0, 33, 32, 34.2), RAMPS["pink"][2])  # the tie
    if style == "pigtails":
        for tie in (s.rect(1, 15.5, 7, 16.8), s.rect(27, 15.3, 32, 16.5)):
            sp.put(tie & mask, RAMPS["pink"][2])
    if style == "topbun":
        sp.put(mask & s.rect(10, 7.5, 19, 9) & ~SKULL, RAMPS["pink"][2])
    skin = SKULL & ~mask
    edge_px = outline_of(mask) & ~SKULL
    if style in ("buzz", "mohawk"):
        sp.put(mask & outline_of(skin) & sp.filled, colors[1])
        if shaved:
            return sp
    else:
        sp.put(mask & outline_of(skin), OUTLINE)
    sp.put(edge_px, OUTLINE)
    return sp


def hat_hair(style, front, highlights):
    """What shows of a hair style under a hat: the hair hugging the head and
    everything below the hat's band. Big hair puffs out under the brim, and
    a mohawk's crest is squashed flat, leaving stubble."""
    s = Shapes(PILOT_W, PILOT_H)
    if not front.any():
        return Sprite(PILOT_W, PILOT_H)
    hugging = SKULL | outline_of(SKULL)
    if style == "mohawk":
        return hair_sprite(front & SKULL, highlights, style, shaved=True)
    mask = front & (~s.above(12.5) | hugging)
    if style in ("afro", "curly"):
        big = style == "afro"
        puffs = circles([(4.5, 16, 5.5 if big else 3.6), (5, 22, 4.5 if big else 2.8),
                         (29, 15.5, 4.2 if big else 2.6)])
        mask |= puffs & ~s.above(11.5) & ~(SKULL & s.right_of(10.5))
    return hair_sprite(mask, highlights, style)


# --- Faces -----------------------------------------------------------------------
# Drawn over the head in fixed colours (eyes, mouths, glasses) or hair greys
# (beards). EYES gives where the eyes go.

def face_sprite(points_by_color):
    sp = Sprite(PILOT_W, PILOT_H)
    for color, points in points_by_color:
        sp.put(pts_mask(points), color)
    return sp


def eye_styles():
    out = {}
    dots, sparkle, happy, big, big_sparkle, sleepy, wide_white, wide_pupil, round_ = [], [], [], [], [], [], [], [], []
    for ex, ey in EYES:
        dots += [(ex + dx, ey + dy) for dx in range(2) for dy in range(3)]
        sparkle += [(ex, ey)]
        happy += [(ex - 1, ey + 2), (ex, ey + 1), (ex + 1, ey + 1), (ex + 2, ey + 2)]
        big += [(ex + dx, ey + dy) for dx in range(2) for dy in range(-1, 3)]
        big_sparkle += [(ex, ey - 1)]
        sleepy += [(ex - 1, ey + 1), (ex, ey + 1), (ex + 1, ey + 1), (ex + 2, ey + 1), (ex, ey + 2), (ex + 1, ey + 2)]
        wide_white += [(ex + dx, ey + dy) for dx in range(2) for dy in range(3)]
        wide_pupil += [(ex + 1, ey + 1), (ex + 1, ey + 2)]
        round_ += [(ex, ey + 1), (ex + 1, ey + 1), (ex, ey + 2), (ex + 1, ey + 2)]
    # Bright eyes: tall and glossy, with a lash line on top, a big catchlight
    # and a lighter glow at the bottom of the iris.
    lash, iris, glow, shine, shine2 = [], [], [], [], []
    for ex, ey in EYES:
        lash += [(ex, ey - 1), (ex + 1, ey - 1)]
        shine += [(ex, ey)]
        iris += [(ex + 1, ey), (ex, ey + 1), (ex + 1, ey + 1)]
        glow += [(ex, ey + 2), (ex + 1, ey + 2)]
    out["dot"] = face_sprite([(OUTLINE, lash + iris), (IRIS, glow), (WHITE, shine)])
    # Big: three wide, with two catchlights.
    big_lash, big_iris, big_glow, big_shine = [], [], [], []
    for ex, ey in EYES:
        big_lash += [(ex - 1, ey - 1), (ex, ey - 1), (ex + 1, ey - 1)]
        big_shine += [(ex - 1, ey), (ex + 1, ey + 1)]
        big_iris += [(ex, ey), (ex + 1, ey), (ex - 1, ey + 1), (ex, ey + 1), (ex - 1, ey + 2)]
        big_glow += [(ex, ey + 2), (ex + 1, ey + 2)]
    out["big"] = face_sprite([(OUTLINE, big_lash + big_iris), (IRIS, big_glow), (WHITE, big_shine)])
    out["round"] = face_sprite([(OUTLINE, round_), (IRIS, [(ex + 1, ey + 2) for ex, ey in EYES]),
                                (WHITE, [(ex, ey + 1) for ex, ey in EYES])])
    out["wide"] = face_sprite([(WHITE, wide_white), (OUTLINE, wide_pupil)])
    out["happy"] = face_sprite([(OUTLINE, happy)])
    out["sleepy"] = face_sprite([(OUTLINE, sleepy)])
    # Lashes: the bright eyes with a flick of lashes at the outer corners.
    lashes = []
    for i, (ex, ey) in enumerate(EYES):
        lashes += [(ex + 2, ey - 1), (ex + 2, ey)] if i == 1 else [(ex - 1, ey - 1), (ex - 1, ey)]
        lashes += [(ex, ey - 1), (ex + 1, ey - 1)]
    out["lashes"] = face_sprite([(OUTLINE, lash + iris + lashes), (IRIS, glow), (WHITE, shine)])
    return out


def blink():
    """Closed eyes, drawn instead of the open ones: little arcs."""
    points = []
    for ex, ey in EYES:
        points += [(ex - 1, ey + 1), (ex, ey + 2), (ex + 1, ey + 2), (ex + 2, ey + 1)]
    return face_sprite([(OUTLINE, points)])


def brow_styles():
    out = {"none": Sprite(PILOT_W, PILOT_H)}
    normal, thick, arched, angry = [], [], [], []
    for i, (ex, ey) in enumerate(EYES):
        y = ey - 2
        normal += [(ex - 1, y), (ex, y), (ex + 1, y)]
        thick += [(ex - 1, y), (ex, y), (ex + 1, y), (ex + 2, y), (ex - 1, y - 1), (ex, y - 1), (ex + 1, y - 1)]
        arched += [(ex - 1, y), (ex, y - 1), (ex + 1, y - 1), (ex + 2, y)]
        angry += [(ex - 1, y - 1), (ex, y - 1), (ex + 1, y), (ex + 2, y)] if i == 0 else \
            [(ex - 1, y), (ex, y), (ex + 1, y - 1), (ex + 2, y - 1)]
    out["normal"] = face_sprite([(OUTLINE, normal)])
    out["thick"] = face_sprite([(OUTLINE, thick)])
    out["arched"] = face_sprite([(OUTLINE, arched)])
    out["serious"] = face_sprite([(OUTLINE, angry)])
    return out


def mouth_styles():
    return {
        "smile": face_sprite([(OUTLINE, [(18, 24), (19, 24), (17, 23), (20, 23)])]),
        "grin": face_sprite([(OUTLINE, [(16, 22), (22, 22), (17, 23), (21, 23), (17, 24), (18, 24), (19, 24),
                                        (20, 24), (21, 24)]),
                             (WHITE, [(17, 22), (18, 22), (19, 22), (20, 22), (21, 22)]),
                             (MOUTH, [(18, 23), (19, 23), (20, 23)])]),
        "neutral": face_sprite([(OUTLINE, [(18, 24), (19, 24), (20, 24)])]),
        "open": face_sprite([(OUTLINE, [(18, 23), (19, 23), (17, 24), (20, 24), (18, 25), (19, 25)]),
                             (MOUTH, [(18, 24), (19, 24)])]),
        "lips": face_sprite([("c4405e", [(17, 23), (21, 23), (18, 24), (19, 24), (20, 24)]),
                             ("e8738c", [(18, 23), (20, 23)])]),
        "smirk": face_sprite([(OUTLINE, [(17, 24), (18, 24), (19, 24), (20, 23), (21, 23)])]),
    }


def blush():
    # Soft round cheeks: a warm middle fading out at the ends.
    return face_sprite([(BLUSH, [(13, 22), (24, 22), (25, 22)]), ("f7aaa3", [(12, 22), (14, 22), (23, 22), (26, 22)])])


def beard_styles(colors=HAIR_GREYS):
    s = Shapes(PILOT_W, PILOT_H)
    out = {"none": Sprite(PILOT_W, PILOT_H)}
    stubble = Sprite(PILOT_W, PILOT_H)
    jaw = SKULL & s.below(21.5) & s.right_of(10.5)
    ys, xs = np.nonzero(jaw)
    stubble.put(pts_mask([(x, y) for x, y in zip(xs, ys) if (x + y) % 2 == 0 and not (17 <= x <= 21 and 23 <= y <= 24)]),
                colors[1])
    out["stubble"] = stubble
    mustache = pts_mask([(17, 22), (18, 22), (19, 22), (20, 22), (21, 22), (16, 23), (17, 23), (21, 23), (22, 23)])
    sp = Sprite(PILOT_W, PILOT_H)
    sp.put(mustache, colors[2])
    sp.put(pts_mask([(16, 23), (22, 23)]), colors[1])
    out["mustache"] = sp
    goatee = mustache | pts_mask([(x, y) for x in range(17, 22) for y in range(25, 28)])
    sp = Sprite(PILOT_W, PILOT_H)
    sp.put(goatee, colors[2])
    sp.put(outline_of(goatee) & ~SKULL, OUTLINE)
    sp.put(pts_mask([(17, 27), (21, 27)]), colors[1])
    out["goatee"] = sp
    full = (SKULL & s.below(20.5) & s.right_of(9.5)) | rows_mask({28: (13, 24), 29: (15, 22)})
    full &= ~pts_mask([(x, y) for x in range(17, 22) for y in range(23, 25)])
    sp = Sprite(PILOT_W, PILOT_H)
    sp.put(full, colors[2])
    sp.put(full & ~np.roll(full, 1, axis=0), colors[1])
    sp.put(outline_of(full) & ~SKULL, OUTLINE)
    out["beard"] = sp
    return out


def glasses_styles():
    out = {"none": Sprite(PILOT_W, PILOT_H)}
    frame_square, frame_round, lenses = [], [], []
    for ex, ey in EYES:
        x0, x1, y0, y1 = ex - 1, ex + 2, ey - 1, ey + 3
        box = [(x, y0) for x in range(x0, x1 + 1)] + [(x, y1) for x in range(x0, x1 + 1)] + \
              [(x0, y) for y in range(y0, y1 + 1)] + [(x1, y) for y in range(y0, y1 + 1)]
        frame_square += box
        frame_round += [p for p in box if p not in ((x0, y0), (x1, y0), (x0, y1), (x1, y1))]
        lenses += [(x, y) for x in range(x0 + 1, x1) for y in range(y0 + 1, y1)]
    bridge = [(18, 18), (19, 18), (20, 18)]
    arm = [(13, 18), (12, 18), (11, 18), (10, 17)]
    out["square"] = face_sprite([(OUTLINE, frame_square + bridge + arm)])
    out["round"] = face_sprite([(OUTLINE, frame_round + bridge + arm)])
    for name in ("square", "round"):
        # Light lenses, drawn under the eyes, so glasses show up on every skin tone.
        out[name + "_lens"] = face_sprite([("eef3ff", lenses)])
    shades = face_sprite([(OUTLINE, frame_square + bridge + arm + lenses)])
    shades.put(pts_mask([(EYES[0][0], EYES[0][1]), (EYES[1][0], EYES[1][1])]), "6a7fb8")
    out["shades"] = shades
    return out


def tint(sprite, color, greys=PAINT):
    """Recolours a sprite's greys like the game's paint shader (for the tray icon)."""
    paint = np.array(rgba(color)[:3], float) / 255.0
    outline = (paint * 0.28) * 0.55 + np.array([0.13, 0.08, 0.2]) * 0.45
    shadow = (paint * 0.68) * 0.82 + np.array([0.25, 0.2, 0.45]) * 0.18
    light = paint * 0.72 + np.array([1.0, 0.96, 0.85]) * 0.28
    high = paint * 0.4 + np.array([1.0, 0.98, 0.92]) * 0.6
    ramp = [outline, shadow, paint, light, high]
    for layer in (sprite.lines, sprite.paint):
        for i, g in enumerate(greys):
            v = rgba(g)[0]
            sel = (layer[..., 0] == v) & (layer[..., 1] == v) & (layer[..., 2] == v) & (layer[..., 3] > 0)
            layer[sel, :3] = (ramp[i] * 255).clip(0, 255).astype(np.uint8)
    return sprite


# --- Hats ----------------------------------------------------------------------
# Under a hat the hair is squashed flat to the head (hat_hair): exactly the
# skull grown by two pixels. A hat that doesn't cover that leaves a ring of
# hair sticking up round it, so most hats sit on a fitted crown (fitted())
# the shape of the head, cut off at the hat's band.

HEAD_FIT = SKULL | outline_of(SKULL)
HEAD_FIT = HEAD_FIT | outline_of(HEAD_FIT)


def fitted(band):
    """The top of the head (with its squashed hair) above the band line."""
    return HEAD_FIT & (np.mgrid[0:PILOT_H, 0:PILOT_W][0] + 0.5 < band)


def fit(draw, ramp, band, **fill):
    """A hat drawn over a fitted crown in its own material, so it sits on
    the head instead of in a ring of hair."""
    def drawn(sp):
        sp.fill(fitted(band), ramp, radius=fill.pop("radius", 5), bias=fill.pop("bias", 0.0), **fill)
        draw(sp)
    return drawn


def hat_shadow(sp, perch=False):
    """The shadow a hat casts on the head and hair just under it: two soft
    rows, only over the head (never out in the air)."""
    hat = sp.filled
    head = HEAD_FIT | SKULL
    if perch:
        head = HEAD_FIT  # perched things sit on the hair
    head = head & (np.mgrid[0:PILOT_H, 0:PILOT_W][0] < 18)  # keep the eyes clear
    one = np.roll(hat, 1, axis=0) & ~hat & head
    two = np.roll(hat, 2, axis=0) & ~hat & ~one & head
    sp.put(one, OUTLINE, alpha=0.32)
    sp.put(two, OUTLINE, alpha=0.14)


def hat_cap(sp):
    s = sp.s
    sp.fill(s.ellipse(25.5, 16.2, 6.5, 2), "red", bias=-0.25)
    sp.fill(s.ellipse(16, 16.5, 10.5, 8) & s.above(17) | fitted(16.5), "red", radius=5)
    sp.fill(s.circle(21, 12, 2), "white", mode="flat")
    sp.px([(15, 8), (16, 8)], RAMPS["red"][4])


def hat_beanie(sp):
    s = sp.s
    knit = s.ellipse(16, 16, 10.6, 9) & s.above(15) | fitted(15)
    sp.fill(knit, "green", radius=5)
    for x in range(6, 28, 3):
        sp.px([(x, y) for y in range(6, 14) if knit[y, x] and not edge(knit)[y, x]], RAMPS["green"][1])
    sp.fill(s.rect(3.5, 12.5, 29.5, 18, r=2), "cream", mode="hcyl")
    for x in range(5, 29, 2):
        sp.px([(x, 14), (x, 15), (x, 16)], RAMPS["cream"][1])
    sp.fill(s.circle(15.5, 4, 3.2), "white", texture=0.3, seed=52)


def helmet(sp, ramp, stripe):
    """An open-face racing helmet: a shell round the head with the face
    open, a stripe over the top and the visor flipped up on the brow."""
    s = sp.s
    shell = (HEAD_FIT | outline_of(HEAD_FIT)) & s.above(25) & ~s.rect(12.5, 14.5, 31, 30, r=3)
    sp.fill(shell, ramp, radius=6)
    sp.fill(shell & s.rect(14, 0, 18, 40) & s.above(14) & ~edge(shell), stripe, mode="vcyl", outline=False)
    sp.put(edge(shell) & s.rect(12, 14, 14, 26), RAMPS[ramp][1])  # the padded rim
    sp.fill(s.rect(12.5, 11.2, 29, 14.8, r=1.6), "glass", mode="hcyl")
    sp.px([(15, 12), (16, 12), (24, 12)], WHITE)
    sp.fill(s.circle(9.5, 18.5, 1.3), "steel", radius=1, bias=0.2)


def hat_pirate(sp):
    s = sp.s
    sp.fill(s.poly([(7, 14), (10, 6), (16.5, 3.5), (23, 6), (26, 14)]), "black")
    sp.fill(s.ellipse(16.5, 14.5, 13.5, 3.2), "black", bias=-0.1)
    sp.fill(s.ellipse(16.5, 14.5, 13.5, 3.2) & ~s.ellipse(16.5, 14.2, 12.4, 2.2), "gold", mode="flat", outline=False)
    sp.fill(s.circle(16.5, 9, 2.4), "white", mode="flat")
    sp.px([(15, 9), (17, 9)], EYE)
    sp.px([(14, 12), (19, 12), (15, 11), (18, 11)], RAMPS["white"][2])


def hat_tophat(sp):
    s = sp.s
    sp.fill(s.rect(9, 0, 24, 13), "black", mode="vcyl")
    sp.fill(s.rect(9, 8.5, 24, 11.5), "red", mode="vcyl", outline=False)
    sp.fill(s.ellipse(16.5, 13, 12.5, 2.6), "black", bias=0.05)


def hat_stars(sp):
    """A tall hat in stripes and stars, for driving every trip."""
    s = sp.s
    crown = s.rect(9.5, 0, 23.5, 13)
    sp.fill(crown, "white", mode="vcyl")
    for x in (11.5, 15.5, 19.5):
        sp.fill(crown & s.rect(x, 4, x + 2, 13), "red", mode="vcyl", outline=False)
    sp.fill(s.rect(9.5, 0, 23.5, 4), "blue", mode="vcyl", outline_against=s.empty())
    sp.px([(12, 2), (16, 1), (20, 2)], WHITE)
    sp.fill(s.ellipse(16.5, 13, 12.5, 2.6), "blue", bias=0.05)


def hat_wizard(sp):
    s = sp.s
    sp.fill(s.poly([(7, 14), (26, 14), (21, 7), (18, 1), (12, 0.5), (15, 4), (13, 9)]), "purple", radius=5)
    sp.fill(s.ellipse(16.5, 14, 13.5, 3), "purple", bias=-0.1)
    sp.fill(s.rect(9.5, 10.5, 24, 13), "gold", mode="hcyl", outline_against=s.empty())
    for x, y in [(15, 6), (19, 9)]:
        sp.px([(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], RAMPS["gold"][3])
        sp.px([(x, y)], WHITE)


def hat_crown(sp):
    s = sp.s
    crown = s.poly([(7.5, 15), (7.5, 4.5), (11.5, 9), (14, 2.5), (16.5, 7.5), (19, 2.5), (21.5, 9), (25.5, 4.5), (25.5, 15)])
    sp.fill(crown, "gold", radius=4)
    sp.fill(s.rect(7.5, 11.5, 25.5, 15), "gold", mode="hcyl", bias=0.1)
    for (x, y), c in [((11, 13), "red"), ((16, 13), "cyan"), ((21, 13), "green")]:
        sp.px([(x, y), (x + 1, y)], RAMPS[c][2])
        sp.px([(x, y)], RAMPS[c][4])
    for x, y in [(7, 4), (14, 2), (19, 2), (25, 4)]:
        sp.px([(x, y), (x + 1, y)], WHITE)


def hat_flowers(sp):
    s = sp.s
    ring = s.ellipse(16.5, 15.5, 11, 4.5) & ~s.ellipse(16.5, 16.5, 9.5, 3.5) & s.above(16)
    sp.fill(ring, "leaf", mode="flat")
    for i, x in enumerate(range(7, 27, 3)):
        y = 12.5 + abs(x - 16.5) * 0.15
        sp.fill(s.ellipse(x + 1.5, y + 1, 1.6, 1), "leaf", outline=False, bias=0.2)
    for (x, y), c in [((9, 13), "pink"), ((14, 11), "white"), ((19, 11), "gold"), ((24, 13), "pink")]:
        petals = s.circle(x + 0.5, y + 0.5, 2.3)
        sp.fill(petals, c, radius=2, bias=0.15)
        sp.px([(x, y)], RAMPS["gold"][3] if c != "gold" else RAMPS["orange"][2])


def hat_cowboy(sp):
    s = sp.s
    sp.fill(s.rect(9.5, 4.5, 23.5, 14, r=3.5), "brown", mode="vcyl")
    sp.put(s.rect(15.5, 4.5, 17.5, 7) & ~edge(s.rect(9.5, 4.5, 23.5, 14, r=3.5)), RAMPS["brown"][1])  # the dent
    sp.fill(s.rect(9, 11, 24, 13.5), "black", mode="hcyl", outline=False)
    sp.px([(14, 12), (15, 12)], RAMPS["gold"][3])
    brim = s.ellipse(16.5, 14.2, 15, 2.6) | s.circle(2.6, 12.6, 1.6) | s.circle(30.4, 12.6, 1.6)
    sp.fill(brim, "brown", bias=0.05)


def hat_bucket(sp):
    s = sp.s
    sp.fill(s.rect(8.5, 5.5, 24.5, 14, r=4), "cream", mode="vcyl")
    sp.fill(s.rect(8.5, 10.5, 24.5, 13), "orange", mode="hcyl", outline=False)
    sp.fill(s.poly([(5, 17.5), (8, 12.5), (25, 12.5), (28, 17.5)]), "cream", bias=0.1)


def hat_bow(sp):
    s = sp.s
    loops = s.poly([(18.5, 5), (22.5, 8), (18.5, 11.5)]) | s.poly([(27.5, 5), (23.5, 8), (27.5, 11.5)])
    sp.fill(loops, "pink", radius=2)
    sp.fill(s.circle(23, 8.2, 1.6), "pink", mode="flat", bias=0.2)


def hat_headband(sp):
    """A soft band over the top of the head, with a little knot on the side."""
    s = sp.s
    band = s.ellipse(16.5, 15, 11.8, 6.6) & ~s.ellipse(16.5, 15.8, 11.8, 6.2) & s.above(15)
    band |= s.ellipse(16.5, 14.6, 11.8, 6.6) & ~s.ellipse(16.5, 15.8, 11.8, 6.2) & s.above(15)
    sp.fill(band, "purple", mode="hcyl", radius=1.5)
    sp.fill(s.circle(6.3, 12.3, 1.7) | s.circle(4.6, 13.6, 1.3), "purple", radius=1.5, bias=0.1)


def hat_clip(sp):
    """A pair of star clips holding the fringe back."""
    s = sp.s
    for cx, cy in ((23.5, 11.5), (26.5, 13)):
        star = s.poly([(cx, cy - 1.9), (cx + 0.6, cy - 0.5), (cx + 2, cy - 0.4), (cx + 0.9, cy + 0.5),
                       (cx + 1.3, cy + 1.9), (cx, cy + 1.1), (cx - 1.3, cy + 1.9), (cx - 0.9, cy + 0.5),
                       (cx - 2, cy - 0.4), (cx - 0.6, cy - 0.5)])
        sp.fill(star, "gold", radius=1.2, bias=0.15)


def hat_visor(sp):
    s = sp.s
    # Just a band and a long bill: the hair shows through on top.
    sp.fill(s.rect(7, 11.5, 25.5, 15, r=1.5), "white", mode="hcyl")
    sp.fill(s.ellipse(27, 15, 6.5, 1.8), "cyan", bias=-0.2)
    sp.px([(10, 13), (11, 13)], RAMPS["cyan"][3])


def hat_sailor(sp):
    s = sp.s
    sp.fill(s.ellipse(16.5, 11.5, 11, 4.5) | s.rect(7, 11, 26, 15, r=1), "white")
    sp.fill(s.rect(7, 12.5, 26, 15), "navy", mode="hcyl", outline=False)
    sp.fill(s.ellipse(26, 15.6, 5, 1.6), "black", bias=-0.2)
    sp.fill(s.circle(16.5, 10, 1.8), "gold", radius=1)


def hat_ranger(sp):
    s = sp.s
    crown = s.poly([(10, 13.5), (11, 6), (14, 4), (16.5, 6), (19, 4), (22, 6), (23, 13.5)])
    sp.fill(crown, "wood", radius=3)
    sp.fill(s.rect(10, 10.5, 23, 13), "brown", mode="hcyl", outline=False)
    sp.fill(s.ellipse(16.5, 14, 15, 2.2), "wood", bias=0.05)


def hat_fisher(sp):
    s = sp.s
    sp.fill(s.ellipse(16.5, 14, 11, 9.5) & s.above(14.5) | fitted(14.5), "gold", radius=5)
    brim = s.poly([(3, 15), (8, 12.5), (25, 12.5), (31, 17), (29, 19.5), (24, 16), (9, 16)])
    sp.fill(brim, "gold", bias=0.1)
    sp.px([(12, 8), (13, 7)], RAMPS["gold"][4])


# The Great River Road.

def hat_boater(sp):
    s = sp.s
    sp.fill(s.rect(9.5, 7, 23.5, 13.5, r=1), "cream", mode="vcyl", texture=0.25, seed=41)
    sp.fill(s.rect(9.5, 10.2, 23.5, 12.6), "red", mode="hcyl", outline=False)
    sp.fill(s.ellipse(16.5, 13.8, 14, 2), "cream", bias=0.05, texture=0.25, seed=42)
    sp.px([(11, 8), (12, 8), (13, 8)], RAMPS["cream"][4])


def hat_captain(sp):
    s = sp.s
    sp.fill(s.ellipse(16.5, 10.5, 11.5, 4.5) | s.rect(7, 10, 26, 14.5, r=1), "white")
    sp.fill(s.rect(7, 11.5, 26, 14.5), "black", mode="hcyl", outline=False)
    sp.fill(s.ellipse(26, 15.4, 5.5, 1.7), "black", bias=-0.2)
    sp.put(s.rect(22, 14, 30, 14.8) & s.ellipse(26, 15.4, 5.5, 1.7), RAMPS["gold"][3])
    sp.fill(s.circle(16.5, 12.8, 1.7), "gold", radius=1)
    sp.px([(16, 12)], RAMPS["gold"][4])


def hat_trapper(sp):
    s = sp.s
    sp.fill(s.ellipse(16.5, 14, 10.8, 9.5) & s.above(14) | fitted(14), "brown", radius=5)
    sp.fill(s.rect(6.5, 13, 11.5, 23, r=2.2), "cream", mode="flat", texture=0.35, seed=43)
    sp.fill(s.rect(5.5, 11.5, 27.5, 16, r=2), "cream", mode="hcyl", texture=0.35, seed=44)
    sp.px([(14, 7), (15, 6), (19, 7)], RAMPS["brown"][3])


def hat_fedora(sp):
    s = sp.s
    sp.fill(s.rect(9.5, 5.5, 23.5, 13.5, r=3), "black", mode="vcyl")
    sp.put(s.rect(15, 5.5, 18, 7.5) & ~edge(s.rect(9.5, 5.5, 23.5, 13.5, r=3)), RAMPS["black"][1])  # the pinch
    sp.fill(s.rect(9, 10.5, 24, 12.8), "red", mode="hcyl", outline=False)
    sp.fill(s.ellipse(16.5, 13.6, 12.5, 2.2), "black", bias=0.05)


# Interstate 90.

def hat_tricorn(sp):
    s = sp.s
    sp.fill(s.ellipse(16.5, 11, 7.5, 5) & s.above(12), "black")
    brim = s.poly([(3, 14.5), (8.5, 7.5), (16.5, 10), (24.5, 7.5), (30, 14.5), (16.5, 16.5)])
    sp.fill(brim, "black", radius=2)
    sp.put(edge(brim) & s.above(12.5), RAMPS["gold"][3])
    sp.fill(s.circle(25, 10.5, 1.4), "white", radius=1)


def hat_earmuffs(sp):
    s = sp.s
    band = s.ellipse(15.5, 15.5, 10.2, 10.8) & ~s.ellipse(15.5, 15.5, 8.6, 9.2) & s.above(16)
    sp.fill(band, "steel", mode="hcyl")
    sp.fill(s.ellipse(9, 18.5, 3, 3.8), "pink", radius=2.5, texture=0.3, seed=51, bias=0.1)
    sp.fill(s.ellipse(27.6, 18, 1.4, 3), "pink", radius=1, bias=-0.2)


def hat_propeller(sp):
    s = sp.s
    dome = s.ellipse(16.5, 15.5, 10.8, 9.5) & s.above(15) | fitted(15)
    for i, (x0, x1, ramp) in enumerate([(0, 10, "red"), (10, 16.5, "gold"), (16.5, 23, "blue"), (23, 40, "green")]):
        sp.fill(dome & s.rect(x0, 0, x1, 40), ramp, mode="hcyl", outline=False)
    sp.put(edge(dome), OUTLINE)
    sp.put(s.rect(16, 2.5, 17, 6.5), RAMPS["steel"][2])
    sp.fill(s.ellipse(12.5, 2.5, 4, 1.1), "red", radius=1)
    sp.fill(s.ellipse(20.5, 2.5, 4, 1.1), "gold", radius=1)
    sp.fill(s.circle(16.5, 2.5, 1), "steel", radius=1)


def hat_miner(sp):
    s = sp.s
    sp.fill(s.ellipse(16.5, 15, 10.5, 8.5) & s.above(15) | fitted(15), "gold", radius=6)
    sp.put(s.rect(15.5, 6.5, 17.5, 15) & s.ellipse(16.5, 15, 9.5, 7.5), RAMPS["gold"][4])
    sp.fill(s.ellipse(16.5, 15.2, 12.5, 1.9), "gold", bias=-0.05)
    sp.fill(s.rect(23.5, 9.5, 28.5, 14, r=1), "steel", mode="vcyl")
    sp.fill(s.circle(27.5, 11.8, 1.6), "gold", radius=1, bias=0.5, outline=False)
    sp.px([(27, 11)], WHITE)


# Blue Ridge and the Natchez Trace.

def hat_coonskin(sp):
    s = sp.s
    crown = fitted(15.5) | s.ellipse(16.5, 13, 12, 9) & s.above(15.5)
    sp.fill(crown, "brown", texture=0.45, clump=1.5, seed=61, radius=5)
    sp.fill(s.rect(4, 12.5, 29.5, 16, r=1.4), "brown", mode="hcyl", texture=0.4, seed=62, bias=-0.1)
    # The ringed tail hanging down the back.
    tail = s.poly([(4.5, 13), (8.5, 13), (7.6, 24), (5.8, 26.5), (3.6, 24)])
    sp.fill(tail, "wood", mode="vcyl", texture=0.25, seed=63)
    for y in (16, 19.5, 23):
        sp.put(tail & s.rect(0, y, 40, y + 1.6) & ~edge(tail), RAMPS["black"][2])
    sp.put(tail & s.below(25) & ~edge(tail), RAMPS["black"][1])


def hat_strawhat(sp):
    s = sp.s
    sp.fill(s.ellipse(16.5, 11, 7.5, 5.5) & s.above(13), "gold", texture=0.4, seed=64)
    sp.fill(s.ellipse(16.5, 13.8, 15.5, 2.6), "gold", bias=0.05, texture=0.45, seed=65)
    sp.fill(s.rect(9.2, 10.4, 23.8, 12.4), "red", mode="hcyl", outline=False)
    sp.px([(12, 7), (13, 6.5), (20, 14), (8, 14)], RAMPS["gold"][4])


def hat_newsboy(sp):
    s = sp.s
    crown = fitted(14.5) | s.ellipse(15, 11, 13, 5.5) & s.above(14.5)
    sp.fill(crown, "brown", texture=0.5, clump=1.0, seed=66, radius=4)
    sp.fill(s.ellipse(25.5, 14.6, 5.2, 1.5), "brown", bias=-0.25, texture=0.3, seed=67)
    sp.put(crown & s.line([(6, 12), (15.5, 7.6), (25, 12)]) & ~edge(crown), RAMPS["brown"][1])
    sp.fill(s.circle(15.5, 7.2, 1.1), "brown", radius=1, bias=0.25)


# The Gulf Coast and the Keys.

def hat_parrot(sp):
    """A green parrot perched on top of the head."""
    s = sp.s
    body = s.ellipse(17, 6.5, 3.6, 4.6)
    sp.fill(s.poly([(14, 8), (10, 13), (12.5, 13), (16, 9.5)]), "red", mode="flat")
    sp.fill(body, "leaf", radius=3, bias=0.1)
    sp.fill(s.circle(19, 3.2, 2.6), "leaf", radius=2, bias=0.2)
    sp.fill(s.poly([(21, 2.5), (23.5, 3.6), (21.2, 5.2)]), "gold", mode="flat")
    sp.px([(19.5, 2.5)], OUTLINE)
    sp.fill(s.ellipse(15.5, 7, 1.8, 2.8), "cyan", mode="flat", bias=-0.1)
    sp.put(s.rect(16, 10.6, 19, 11.6), RAMPS["gold"][2])


def hat_panama(sp):
    s = sp.s
    sp.fill(s.ellipse(16.5, 10.5, 7.8, 5.2) & s.above(13.2), "cream", texture=0.3, seed=68)
    sp.put(s.line([(12, 7), (16.5, 5.5), (21, 7)]), RAMPS["cream"][1])
    sp.fill(s.rect(8.8, 10.2, 24.2, 12.6), "black", mode="hcyl", outline=False)
    sp.fill(s.ellipse(16.5, 13.6, 13.5, 2.2), "cream", bias=0.05, texture=0.25, seed=69)



def hat_sunhat(sp):
    """A wide-brimmed desert sun hat, with a cord under the chin."""
    s = sp.s
    sp.fill(s.ellipse(16.5, 11, 7.5, 5.5) & s.above(13.4), "cream", texture=0.2, seed=171)
    sp.fill(s.rect(9, 10.6, 24, 12.8), "orange", mode="hcyl", outline=False)
    brim = s.ellipse(16.5, 14, 16, 2.8) | s.poly([(1, 14.5), (0.5, 17), (4, 15.5)]) | s.poly([(32, 14.5), (32.5, 17), (29, 15.5)])
    sp.fill(brim, "cream", bias=0.05, texture=0.2, seed=172)
    sp.put(s.line([(10, 16), (12, 25), (16, 27)], 0.6), RAMPS["brown"][2])


def hat_bandana(sp):
    """A red bandana tied over the head, its knot at the back."""
    s = sp.s
    cap = s.ellipse(16.5, 13, 10.5, 7.5) & s.above(14) | fitted(14)
    sp.fill(cap, "red", texture=0.15, seed=173)
    for x, y in [(12, 8), (17, 7), (22, 9), (14, 11), (20, 12), (25, 12), (9, 12)]:
        sp.px([(x, y)], RAMPS["white"][4])
    sp.fill(s.poly([(6.5, 11), (2, 9), (1.5, 14), (6.5, 13.5)]), "red", mode="flat", bias=-0.1)
    sp.fill(s.poly([(6.5, 13), (2.5, 17.5), (5, 18), (7.5, 14)]), "red", mode="flat", bias=-0.2)
    sp.fill(s.circle(6.5, 12.5, 1.6), "red", radius=1, bias=0.1)

def hat_lobster(sp):
    """A red lobster sitting on top of the head, claws up."""
    s = sp.s
    tail = s.poly([(9, 10), (5.5, 8), (5, 12.5), (9, 12)])
    body = s.ellipse(16, 10, 7, 3.2)
    sp.fill(tail, "red", mode="flat", bias=-0.1)
    sp.fill(body, "red", radius=3, bias=0.1)
    for x in (12, 15, 18):
        sp.put(s.rect(x, 7.6, x + 0.7, 12.4), RAMPS["red"][1])
    for cx, cy in ((25.5, 4.5), (27, 9.5)):
        sp.put(s.line([(21.5, 9.5), (cx - 1.5, cy + 0.5)], 0.9), RAMPS["red"][2])
        claw = s.circle(cx, cy, 2.3) & ~s.poly([(cx + 0.5, cy), (cx + 3, cy - 1.2), (cx + 3, cy + 1)])
        sp.fill(claw, "red", radius=1.5, bias=0.15)
    sp.put(s.line([(22, 8), (28, 1.5)], 0.4) | s.line([(22, 9), (30, 6)], 0.4), RAMPS["red"][1])
    sp.px([(21, 8)], OUTLINE)


def hat_puffin(sp):
    """A puffin perched on the head, with its bright striped beak."""
    s = sp.s
    sp.fill(s.ellipse(16.5, 7.5, 3.8, 5), "black", radius=3, bias=0.15)
    sp.fill(s.ellipse(17.6, 9, 2.2, 3.4), "white", radius=2, outline=False)
    sp.fill(s.circle(18, 3, 2.6), "black", radius=2, bias=0.2)
    sp.fill(s.ellipse(18.6, 3.6, 1.5, 1.4), "white", mode="flat", outline=False)
    beak = s.poly([(20, 1.6), (23.6, 3.2), (20, 5.2)])
    sp.fill(beak, "orange", mode="flat", bias=0.15)
    sp.put(beak & s.rect(20, 0, 21, 8), RAMPS["gold"][3])
    sp.px([(19, 3)], OUTLINE)
    sp.put(s.rect(15, 12, 16.4, 13) | s.rect(18, 12, 19.4, 13), RAMPS["orange"][2])


def hat_ski(sp):
    """A knitted ski hat with a pom-pom, a white band and a snowflake."""
    s = sp.s
    cap = s.ellipse(16.5, 12.5, 9.5, 7.5) & s.above(14.2) | fitted(14.2)
    sp.fill(cap, "blue", texture=0.25, seed=221)
    for x in range(9, 25, 2):
        sp.put(cap & s.rect(x, 5, x + 0.5, 14.2), RAMPS["blue"][1], alpha=0.6)
    sp.fill(s.rect(3.5, 11.2, 29.5, 14.6, r=1), "white", mode="hcyl")
    sp.px([(16, 12), (17, 12), (16, 13), (17, 13), (15, 12), (18, 13)], RAMPS["red"][2])
    sp.fill(s.circle(16.5, 3.6, 2.8), "red", radius=2, texture=0.3, seed=222)


def hat_marmot(sp):
    """A yellow-bellied marmot perched on the head, from the rocks on the tundra."""
    s = sp.s
    body = s.ellipse(16, 8.5, 5, 4.5)
    sp.fill(body, "brown", radius=3, bias=0.1, texture=0.3, seed=223)
    sp.fill(s.ellipse(17.5, 9.8, 2.6, 2.8), "gold", radius=2, outline=False, bias=-0.1)
    sp.fill(s.circle(19.5, 4.2, 2.8), "brown", radius=2, bias=0.15)
    sp.fill(s.ellipse(21, 5, 1.3, 1), "cream", mode="flat", outline=False)
    sp.px([(20, 3)], OUTLINE)
    sp.px([(22, 5)], RAMPS["black"][2])
    sp.fill(s.circle(18, 1.8, 0.9), "brown", mode="flat")
    sp.fill(s.ellipse(10.5, 11, 2.8, 1.4), "brown", mode="flat", bias=-0.15)
    sp.put(s.rect(14, 12.4, 15.4, 13.4) | s.rect(18, 12.4, 19.4, 13.4), RAMPS["brown"][1])



def hat_raven(sp):
    """A glossy raven perched on the head, the Yukon's bird, looking about."""
    s = sp.s
    tail = s.poly([(12, 9.5), (6.5, 11.5), (7, 13), (12.5, 12)])
    sp.fill(tail, "navy", mode="flat", bias=-0.25)
    body = s.ellipse(15.5, 9, 5.2, 3.6)
    sp.fill(body, "navy", radius=3, bias=-0.15, texture=0.15, seed=227)
    wing = s.ellipse(14.5, 8.6, 3.6, 2) & s.below(7.2)
    sp.put(wing, RAMPS["navy"][2])
    sp.put(s.line([(12, 7.8), (17.5, 7.2)], 0.35), RAMPS["steel"][3], alpha=0.6)
    sp.fill(s.circle(20, 5, 2.6), "navy", radius=2, bias=-0.1)
    beak = s.poly([(21.8, 3.8), (25.6, 5.2), (21.8, 6.4)])
    sp.fill(beak, "black", mode="flat", bias=0.1)
    sp.px([(21, 4)], RAMPS["white"][3])
    sp.put(s.rect(14, 12.4, 15.2, 13.4) | s.rect(17, 12.4, 18.2, 13.4), RAMPS["black"][2])


def hat_hibiscus(sp):
    """A big red hibiscus tucked over one ear, with a sprig of green leaves."""
    s = sp.s
    cx, cy = 24.5, 11.5
    for k in range(2):
        a = 2.4 + k * 0.9
        sp.fill(s.ellipse(cx + math.cos(a) * 3.2, cy + math.sin(a) * 2.2, 2.2, 1.2), "leaf", mode="flat", bias=0.05)
    petals = s.empty()
    for k in range(5):
        a = -math.pi / 2 + k * 2 * math.pi / 5
        petals |= s.circle(cx + math.cos(a) * 2.3, cy + math.sin(a) * 2.3, 2.1)
    sp.fill(petals, "red", radius=2.5, bias=0.15)
    for k in range(5):
        a = -math.pi / 2 + k * 2 * math.pi / 5
        sp.put(s.line([(cx, cy), (cx + math.cos(a) * 2.6, cy + math.sin(a) * 2.6)], 0.35), RAMPS["red"][1], alpha=0.6)
    sp.fill(s.circle(cx, cy, 1.0), "pink", mode="flat", outline=False, bias=-0.2)
    sp.put(s.line([(cx, cy), (cx + 2.4, cy - 3.2)], 0.4), RAMPS["gold"][3])
    sp.px([(round(cx + 2.4), round(cy - 3.4)), (round(cx + 1.6), round(cy - 3.4))], RAMPS["gold"][4])


def hat_toque(sp):
    """A red-and-white striped toque from Lake Louise, its cuff folded up and
    a big white pom-pom on top."""
    s = sp.s
    cap = s.ellipse(16, 16, 10.6, 9) & s.above(15) | fitted(15)
    sp.fill(cap, "red", radius=5, texture=0.2, seed=233)
    for y in (6.4, 10):
        sp.put(cap & s.rect(0, y, 32, y + 1.5) & ~edge(cap), RAMPS["white"][3])
    for x in range(6, 28, 3):
        sp.px([(x, y) for y in range(6, 13) if cap[y, x] and not edge(cap)[y, x]], RAMPS["red"][1])
    sp.fill(s.rect(3.5, 12.5, 29.5, 18, r=2), "white", mode="hcyl")
    for x in range(5, 29, 2):
        sp.px([(x, 14), (x, 15), (x, 16)], RAMPS["red"][2])
    sp.fill(s.circle(15.5, 4, 3.2), "white", texture=0.3, seed=234)



def hat_alpine(sp):
    """A green felt Alpine hat from Füssen, with a braided cord round the
    band and a tuft of chamois hair and an edelweiss tucked in it."""
    s = sp.s
    crown = s.poly([(10, 13.5), (10.5, 7.5), (13, 4.5), (16.5, 5.6), (20, 4.5), (22.5, 7.5), (23, 13.5)]) | fitted(13)
    sp.fill(crown, "green", radius=4, bias=-0.1, texture=0.2, seed=241)
    sp.fill(s.rect(10, 10.8, 23, 13), "wood", mode="hcyl", outline=False)
    sp.put(s.line([(10.5, 12), (22.5, 12)], 0.4), RAMPS["gold"][3])
    sp.fill(s.ellipse(16.5, 14, 14.5, 2.0), "green", bias=-0.05)
    brush = s.empty()
    for k in range(5):
        brush |= s.line([(22, 11), (23.5 + k * 0.7, 3.5 + k * 0.6)], 0.5)
    sp.fill(brush, "tan", mode="flat", bias=-0.1)
    sp.fill(s.circle(20.5, 11.5, 1.5), "white", mode="flat", bias=0.1)
    sp.px([(20, 11)], RAMPS["gold"][3])


def hat_desertcap(sp):
    """A khaki desert cap from the Furnace Creek store, with a long peak and
    a flap hanging down behind to keep the sun off the neck."""
    s = sp.s
    flap = s.poly([(4.5, 14), (12, 14), (12.5, 22.5), (8, 23.5), (4, 21.5)])
    sp.fill(flap, "cream", mode="flat", bias=-0.2, texture=0.2, seed=241)
    for x in (6.5, 9.5):
        sp.put(s.line([(x, 16), (x, 22)], 0.25) & flap, RAMPS["cream"][1])
    sp.fill(s.ellipse(25.5, 16.2, 7, 2), "cream", bias=-0.3)
    crown = s.ellipse(16, 16.5, 10.5, 8) & s.above(17) | fitted(16.5)
    sp.fill(crown, "cream", radius=5, texture=0.15, seed=242)
    sp.put(crown & s.rect(0, 14.6, 32, 16) & ~edge(crown), RAMPS["brown"][2])
    sp.px([(15, 8), (16, 8)], RAMPS["cream"][4])

def hat_bigfoot(sp):
    """A little shaggy Bigfoot plush perched on the head, from the Cascade woods."""
    s = sp.s
    body = s.ellipse(16, 8, 4.6, 5)
    sp.fill(body, "brown", radius=3, bias=0.05, texture=0.45, clump=0.8, seed=224)
    sp.fill(s.ellipse(16.6, 9, 2.4, 2.8), "wood", radius=2, outline=False, bias=0.1)
    sp.fill(s.circle(17.5, 2.8, 2.7), "brown", radius=2, bias=0.1, texture=0.4, seed=225)
    sp.fill(s.ellipse(18.4, 3.4, 1.7, 1.3), "wood", mode="flat", outline=False, bias=0.2)
    sp.px([(18, 3), (20, 3)], OUTLINE)
    for x in (11.5, 20.5):
        sp.fill(s.ellipse(x, 8.5, 1.4, 3), "brown", radius=1, bias=-0.1)
    sp.put(s.rect(13.5, 12.4, 15.2, 13.4) | s.rect(17, 12.4, 18.7, 13.4), RAMPS["brown"][0])

def hat_armadillo(sp):
    """A little armadillo perched on the head, curled half into a ball, from the Hill Country."""
    s = sp.s
    shell = s.ellipse(15.5, 8.5, 6, 4.2) & s.above(11.5)
    sp.fill(shell, "steel", radius=3, bias=0.1, texture=0.2, seed=226)
    for x in (12, 14.5, 17, 19.5):
        sp.put(s.line([(x, 5), (x - 0.4, 11)], 0.35) & shell, RAMPS["steel"][1])
    sp.fill(s.poly([(20.5, 8.5), (24.5, 9.5), (24, 11), (20.5, 11.4)]), "pink", mode="flat", bias=-0.1)
    sp.fill(s.ellipse(21.2, 6.4, 0.8, 1.6), "pink", mode="flat", bias=-0.2)
    sp.px([(22, 9)], OUTLINE)
    sp.put(s.line([(9.8, 10.5), (7.5, 12.5)], 0.5), RAMPS["steel"][2])
    sp.put(s.rect(12.5, 11.4, 14, 12.6) | s.rect(17, 11.4, 18.5, 12.6), RAMPS["pink"][1])


def hat_moose(sp):
    """A headband with a pair of moose antlers, broad and flat with a row of
    tines along the top, from the north woods."""
    s = sp.s
    for side in (-1, 1):
        cx = 16.5 + side * 9
        top = [(cx + side * dx, 1.2 if k % 2 == 0 else 3.4) for k, dx in enumerate((-4.4, -3.2, -2, -0.8, 0.4, 1.6, 2.8, 4))]
        palm = s.poly([(cx - side * 4.8, 4.4)] + top + [(cx + side * 4.6, 5.2), (cx + side * 2.4, 7.4), (cx - side * 2.2, 7.8)])
        stem = s.line([(16.5 + side * 5, 11), (16.5 + side * 6.5, 8.5), (cx - side * 1.5, 6.5)], 2)
        sp.fill(stem, "wood", mode="vcyl", bias=0.1)
        sp.fill(palm, "wood", radius=2, bias=0.2, texture=0.2, seed=230 + side)
        sp.put(s.line([(cx - side * 3, 6.2), (cx + side * 3.4, 5.2)], 0.35) & palm, RAMPS["wood"][1])
    sp.fill(s.rect(7, 10.6, 26, 12.6, r=0.8), "brown", mode="hcyl")


def hat_bonnet(sp):
    """A calico sunbonnet for the Pioneer Trail: a deep hood round the head,
    sprigged with little flowers, a frilled brim framing the face and ties
    under the chin."""
    s = sp.s
    hood = (s.ellipse(15.5, 15.5, 12.6, 11) & s.above(24.5) & ~s.rect(13, 14.5, 30, 30, r=4)) | fitted(15)
    sp.fill(hood, "blue", mode="vcyl", bias=0.05, radius=5)
    for x, y in ((10, 7), (15, 5), (20, 6), (24, 9), (8, 12), (13, 10), (18, 10), (22, 12.5), (6, 17), (8, 21), (11, 18)):
        if hood[int(y), int(x)]:
            sp.px([(x, y)], RAMPS["cream"][3])
    frill = s.rect(11.5, 11.5, 29.5, 15, r=1.6) | s.rect(11.5, 13, 14, 25, r=1.2)
    sp.fill(frill, "cream", mode="hcyl")
    for x in range(13, 29, 2):
        sp.px([(x, 14)], RAMPS["cream"][1])
    for y in range(16, 25, 2):
        sp.px([(12, y)], RAMPS["cream"][1])
    sp.fill(s.line([(13, 25), (15.5, 28.5)], 0.8) | s.line([(26, 15), (25, 26)], 0.6), "blue", mode="flat", outline=False)


def hat_bison(sp):
    """A shaggy bison cap for Yellowstone: a woolly brown dome with a curly
    fringe over the brow and a short curved horn on each side."""
    s = sp.s
    for side in (-1, 1):
        x = 16.5 + side * 9
        horn = s.poly([(x - side * 1, 11), (x + side * 2.5, 10.5), (x + side * 4.6, 7.5), (x + side * 4.4, 3.2),
                       (x + side * 3.2, 4), (x + side * 2.6, 7.4), (x, 8)])
        sp.fill(horn, "cream", radius=1.5, bias=0.1)
        sp.put(horn & s.above(5.5) & ~edge(horn), RAMPS["black"][3])
    dome = fitted(14) | s.ellipse(16.5, 9.5, 10.5, 6.5)
    sp.fill(dome, "brown", mode="dome", radius=5, bias=0.1, texture=0.45, clump=1.2, seed=360)
    fringe = s.empty()
    for x in range(5, 29, 3):
        fringe |= s.circle(x + 0.5, 13.6 + 0.08 * abs(x - 16), 1.9)
    sp.fill(fringe, "wood", mode="flat", bias=0.15, texture=0.4, seed=361)


def hat_shrimp(sp):
    """A shrimp cap for the shrimp docks of the Georgia coast: a navy cap with
    a big pink shrimp curled over the crown, tail fanned, feelers waving."""
    s = sp.s
    sp.fill(fitted(15), "navy", radius=5)
    sp.fill(s.ellipse(25.5, 15, 5.4, 1.6), "navy", bias=-0.3)
    body = s.ellipse(16.5, 7, 7.5, 4.6) & ~s.ellipse(17.5, 9.8, 4.2, 2.6)
    sp.fill(body, "pink", mode="vcyl", bias=0.05)
    for x in (12, 15, 18, 21):
        sp.put(s.line([(x, 3.2), (x + 0.6, 6.2)], 0.3) & body & ~edge(body), RAMPS["pink"][1])
    tail = s.poly([(9.2, 7.5), (6.5, 5), (6.2, 9), (8.5, 9.6)])
    sp.fill(tail, "orange", mode="flat", bias=0.1)
    sp.px([(23, 5)], OUTLINE)
    for dy in (0, 1.4):
        sp.put(s.line([(23.6, 6 + dy), (27.5, 2 + dy), (29.5, 3 + dy)], 0.3), RAMPS["orange"][2])


def hat_motoring(sp):
    """A motoring cap and goggles for the open road: a tweed flat cap with a
    short peak, the goggles pushed up on the front."""
    s = sp.s
    crown = fitted(14.5) | s.ellipse(16, 10, 12.5, 5.5) & s.above(14.5)
    sp.fill(crown, "brown", mode="vcyl", bias=0.15, texture=0.35, seed=371, radius=4)
    sp.fill(s.poly([(21, 12.5), (29.5, 12.7), (29, 15), (21, 15)]), "brown", mode="flat", bias=-0.15)
    sp.fill(s.rect(4.5, 12.4, 27, 14.6, r=0.6), "wood", mode="hcyl")
    for cx in (15, 22):
        sp.fill(s.circle(cx, 12.6, 2.4), "gold", radius=1, bias=0.2)
        sp.fill(s.circle(cx, 12.6, 1.4), "glass", radius=1, bias=0.3, outline=False)
    sp.put(s.line([(17.4, 12.6), (19.6, 12.6)], 0.4), RAMPS["gold"][1])


# Hats that sit on top of the hair (perch = true in Catalog.HATS).
PERCHED = {"hat_bow", "hat_headband", "hat_clip", "hat_crown", "hat_flowers", "hat_visor", "hat_parrot",
           "hat_lobster", "hat_puffin", "hat_marmot", "hat_bigfoot", "hat_armadillo", "hat_moose", "hat_raven", "hat_hibiscus"}

HATS = {
    "hat_motoring": hat_motoring,
    "hat_shrimp": hat_shrimp,
    "hat_moose": hat_moose,
    "hat_bonnet": hat_bonnet,
    "hat_bison": hat_bison,
    "hat_bigfoot": hat_bigfoot,
    "hat_armadillo": hat_armadillo,
    "hat_ski": hat_ski,
    "hat_marmot": hat_marmot,
    "hat_raven": hat_raven,
    "hat_hibiscus": hat_hibiscus,
    "hat_toque": hat_toque,
    "hat_alpine": hat_alpine,
    "hat_desertcap": hat_desertcap,
    "hat_lobster": hat_lobster,
    "hat_puffin": hat_puffin,
    "hat_sunhat": fit(hat_sunhat, "cream", 13.5),
    "hat_bandana": hat_bandana,
    "hat_parrot": hat_parrot,
    "hat_panama": fit(hat_panama, "cream", 13.5),
    "hat_stars": fit(hat_stars, "blue", 13),
    "hat_coonskin": hat_coonskin,
    "hat_strawhat": fit(hat_strawhat, "gold", 13.5),
    "hat_newsboy": hat_newsboy,
    "hat_tricorn": fit(hat_tricorn, "black", 14),
    "hat_earmuffs": hat_earmuffs,
    "hat_propeller": hat_propeller,
    "hat_miner": hat_miner,
    "hat_boater": fit(hat_boater, "cream", 13.5),
    "hat_captain": fit(hat_captain, "white", 13.5),
    "hat_trapper": hat_trapper,
    "hat_fedora": fit(hat_fedora, "black", 13.5),
    "hat_cowboy": fit(hat_cowboy, "brown", 14),
    "hat_visor": hat_visor,
    "hat_sailor": fit(hat_sailor, "white", 13.5),
    "hat_ranger": fit(hat_ranger, "wood", 14),
    "hat_fisher": hat_fisher,
    "hat_bucket": fit(hat_bucket, "cream", 14),
    "hat_bow": hat_bow,
    "hat_headband": hat_headband,
    "hat_clip": hat_clip,
    "hat_cap": hat_cap,
    "hat_beanie": hat_beanie,
    "hat_helmet": lambda sp: helmet(sp, "white", "red"),
    "hat_gold": lambda sp: helmet(sp, "gold", "white"),
    "hat_pirate": fit(hat_pirate, "black", 14),
    "hat_tophat": fit(hat_tophat, "black", 13),
    "hat_wizard": fit(hat_wizard, "purple", 14),
    "hat_crown": hat_crown,
    "hat_flowers": hat_flowers,
}


# --- Suits ---------------------------------------------------------------------

def _darker_lookup():
    """Each ramp colour -> the next darker one in its ramp (never the outline)."""
    table = {}
    for name, ramp in RAMPS.items():
        for i in range(2, len(ramp)):
            key = rgba(ramp[i])
            table.setdefault(key, (rgba(ramp[i - 1]), name == "paint"))
    return table


DARKER = _darker_lookup()


def darken(sp, mask):
    """Shades what's already drawn in mask one step darker within its own
    ramp: a shadow that keeps every colour (and paint stays paint)."""
    for layer in (sp.lines, sp.paint):
        ys, xs = np.nonzero(mask & (layer[..., 3] == 255))
        for y, x in zip(ys, xs):
            hit = DARKER.get(tuple(int(v) for v in layer[y, x]))
            if hit:
                layer[y, x] = hit[0]


def suit(sp, body, sleeve=None, details=None, back_sleeve=None, after=None, shadows=True, hem=38, flare=0.0,
         vent=False):
    """Torso and arms in new materials. The game draws the hands on top
    (art/look/hands.png), in the chosen skin tone. "paint" parts are in greys,
    recoloured with the clothes colour chosen in the Garage.

    Cloth is lit from the left like a tube, not pillow-shaded, and gets the
    shadows that make it sit on the body: under the chin, beside the front
    arm, a crease at the elbow and where the hem tucks under. Coats pass a
    lower `hem` (and `flare` for a swing), so they hang over the legs; `vent`
    splits the front below the waist."""
    s = sp.s
    sleeve = sleeve or body
    back = s.rect(8, 29, 12.5, 35.5, r=2)
    sp.fill(back, back_sleeve or sleeve, mode="vcyl", bias=-0.2)
    # Shoulders that slope from the neck instead of a box.
    torso = s.rect(10, 28.5, 23.5, 38, r=2.5) | s.rect(11, 28, 22.5, 30, r=1)
    if hem > 38:
        torso |= s.poly([(10, 34), (24, 34), (24 + flare, hem), (10 - flare, hem)])
    sp.fill(torso, body, mode="vcyl", radius=4, bias=0.05)
    if vent and hem > 38:
        sp.put(s.rect(16.5, 37.5, 17.5, hem) & torso, _ramp_of(body)[0], paint=body == "paint")
    if details:
        details(sp, s)
    if shadows:
        inner = torso & ~edge(torso)
        darken(sp, inner & s.rect(0, 28, 32, 29))                    # the chin's shadow
        darken(sp, inner & s.ellipse(17.2, 28.6, 3.6, 1.6) & s.below(29))
        darken(sp, inner & s.rect(19.5, 30, 20.5, 37))                # beside the arm
        if not (sp.filled & ~torso & s.below(hem + 0.5)).any():       # (not under a skirt)
            darken(sp, inner & s.rect(0, hem - 1.2, 32, hem))         # the hem tucks under
    arm = s.rect(20.5, 29, 25, 35.5, r=2)
    sp.fill(arm, sleeve, mode="vcyl")
    if shadows:
        crease = s.empty()
        crease[32, 21:23] = True
        darken(sp, crease & arm & ~edge(arm))
    if after:
        after(sp, s, torso, arm)


def _ramp_of(name):
    return PAINT if name == "paint" else RAMPS[name]


def tone(ramp, i):
    """(colour, paint) for put(): step i of a ramp name."""
    return _ramp_of(ramp)[i], ramp == "paint"


def put_tone(sp, mask, ramp, i):
    color, paint = tone(ramp, i)
    sp.put(mask, color, paint=paint)


def px_tone(sp, points, ramp, i):
    color, paint = tone(ramp, i)
    sp.px(points, color, paint=paint)


def collar_points(sp, s, ramp, depth=30.5, spread=4.2, bias=0.25):
    """A shirt collar: two points either side of the neck."""
    left = s.poly([(16.9 - spread, 28), (16.6, 28.4), (15.4, depth)])
    right = s.poly([(17.4, 28.4), (17.1 + spread, 28), (18.6, depth)])
    sp.fill(left | right, ramp, mode="flat", bias=bias)
    put_tone(sp, edge(left, right) | edge(right, left), ramp, 1)
    return left | right


def placket(sp, s, ramp, top=30, bottom=38, buttons=(31, 33, 35), button="white", x=17):
    """A button stand down the front with buttons on it."""
    put_tone(sp, s.rect(x, top, x + 1, bottom), ramp, 1)
    for y in buttons:
        px_tone(sp, [(x, y)], button, 3)


def zipper(sp, s, top=29, bottom=38, x=17):
    sp.put(s.rect(x, top, x + 1, bottom), RAMPS["steel"][2])
    sp.px([(x, top)], RAMPS["steel"][4])


def pocket(sp, s, x, y, ramp, w=3, h=2, flap=True):
    """A patch pocket: a seam line, and a flap that catches the light."""
    box = s.rect(x, y, x + w, y + h)
    put_tone(sp, edge(box) & ~s.above(y + 0.5) if not flap else s.rect(x, y + 1, x + w, y + 1.8), ramp, 1)
    if flap:
        put_tone(sp, s.rect(x, y, x + w, y + 1), ramp, 3)


def band(sp, s, mask, ramp, ribbed=False):
    """A cuff, waistband or neckband, ribbed with little vertical lines."""
    sp.fill(mask, ramp, mode="hcyl", outline=False)
    if ribbed:
        put_tone(sp, mask & (np.floor(s.xs) % 2 == 0) & ~edge(mask, ~mask & s.above(40)), ramp, 1)


def cuff(sp, s, arm, ramp, ribbed=False):
    band(sp, s, arm & s.rect(0, 34, 32, 35.5) & ~edge(arm), ramp, ribbed)


def waistband(sp, s, torso, ramp, ribbed=False, y=36.5):
    band(sp, s, torso & s.rect(0, y, 32, 38) & ~edge(torso), ramp, ribbed)


def flower(sp, x, y, petal, center="gold"):
    """A five-pixel blossom."""
    sp.px([(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)], RAMPS[petal][3])
    sp.px([(x - 1, y - 1)], RAMPS[petal][4])
    sp.px([(x, y)], RAMPS[center][4])


# --- Tops ---

def racer_details(sp, s):
    sp.fill(s.rect(15, 28, 19.5, 38), "white", mode="vcyl", outline_against=s.empty())
    put_tone(sp, s.rect(15, 28, 16, 38), "white", 1)
    sp.fill(s.rect(10, 34.5, 23.5, 37), "black", mode="hcyl")
    sp.px([(21, 31), (22, 31), (21, 32)], RAMPS["gold"][3])
    sp.px([(12, 31), (13, 31)], RAMPS["white"][3])
    sp.px([(12, 32)], RAMPS["gold"][3])
    zipper(sp, s, 29, 34)


def racer_after(sp, s, torso, arm):
    put_tone(sp, arm & s.rect(0, 31, 32, 32) & ~edge(arm), "white", 3)


def aviator_details(sp, s):
    """A leather bomber: sheepskin collar, zip, ribbed waist and patch."""
    zipper(sp, s, 30, 37)
    waistband(sp, s, sp.filled & s.rect(10, 28, 24, 38), "black", ribbed=True)
    sp.fill(s.rect(12, 31, 15, 33, r=0.6), "gold", mode="flat")
    sp.px([(13, 32)], RAMPS["red"][2])
    collar_points(sp, s, "cream", depth=31, spread=5, bias=0.1)
    put_tone(sp, s.rect(12, 28, 13, 29) | s.rect(21, 28, 22, 29), "cream", 1)


def aviator_after(sp, s, torso, arm):
    cuff(sp, s, arm, "black", ribbed=True)


def tux_details(sp, s):
    sp.fill(s.poly([(13.5, 28), (20.5, 28), (17, 36.5)]), "white", mode="flat")
    # Satin lapels, a bow tie and studs.
    for pts in ([(13.5, 28), (15, 28), (17, 35), (16.4, 36)], [(20.5, 28), (19, 28), (17, 35), (17.6, 36)]):
        put_tone(sp, s.poly(pts), "black", 3)
    sp.fill(s.ellipse(15.5, 29.4, 1.6, 1.2) | s.ellipse(18.4, 29.4, 1.6, 1.2), "red", radius=1.5)
    sp.px([(16, 29), (17, 29)], RAMPS["red"][1])
    sp.px([(17, 31), (17, 33)], OUTLINE)
    sp.px([(21, 32)], RAMPS["white"][4])  # a pocket square
    sp.px([(22, 32)], RAMPS["white"][3])


def knight_details(sp, s):
    """Plate armour: a breastplate with a ridge, a red tabard and a belt."""
    plate = s.rect(10.5, 28.5, 23, 36)
    put_tone(sp, s.rect(16.5, 29, 17.5, 35) & plate, "steel", 4)
    put_tone(sp, s.rect(17.5, 29, 18.5, 35) & plate, "steel", 1)
    tabard = s.poly([(14, 33), (20, 33), (20, 38), (17, 39.5), (14, 38)])
    sp.fill(tabard, "red", mode="vcyl", outline_against=s.empty())
    sp.px([(17, 35), (16, 36), (17, 36), (18, 36), (17, 37)], RAMPS["gold"][3])
    sp.fill(s.rect(10, 33, 23.5, 34.5), "brown", mode="hcyl")
    sp.px([(17, 33)], RAMPS["gold"][4])
    sp.px([(18, 33)], RAMPS["gold"][2])


def knight_after(sp, s, torso, arm):
    # A round pauldron on the front shoulder, and plates down the arm.
    sp.fill(s.ellipse(22.6, 30.2, 3, 2.3), "steel", radius=2, bias=0.1)
    put_tone(sp, arm & s.rect(0, 33, 32, 33.6) & ~edge(arm), "steel", 1)


def astro_details(sp, s):
    sp.fill(s.rect(14, 30, 21, 34.5, r=1), "steel", mode="flat")
    sp.px([(15, 31)], RAMPS["red"][3])
    sp.px([(17, 31)], RAMPS["green"][3])
    sp.px([(19, 31)], RAMPS["gold"][3])
    sp.px([(15, 33), (16, 33), (17, 33), (18, 33), (19, 33)], RAMPS["cyan"][2])
    sp.fill(s.rect(10, 35, 23.5, 37.5), "steel", mode="hcyl")
    sp.px([(12, 36)], RAMPS["red"][3])
    # The helmet ring round the neck.
    sp.fill(s.rect(11, 28, 22.5, 29.4, r=0.6) & ~SKULL, "steel", mode="hcyl")


def astro_after(sp, s, torso, arm):
    sp.px([(21, 30), (22, 30)], RAMPS["red"][2])  # the flag patch
    sp.px([(23, 30)], RAMPS["white"][4])
    cuff(sp, s, arm, "steel")


def royal_details(sp, s):
    """A velvet robe trimmed in ermine, with a gold chain of office."""
    trim = s.rect(15, 30, 19, 41)
    sp.fill(trim, "white", mode="vcyl", outline_against=s.empty())
    cape = s.rect(9.5, 28, 24, 31, r=1.5) & ~SKULL
    sp.fill(cape, "white", mode="hcyl", radius=2)
    for x, y in [(11, 29), (14, 30), (17, 29), (20, 30), (23, 29), (16, 33), (18, 36), (16, 39)]:
        sp.px([(x, y)], RAMPS["black"][1])
    chain = [(12, 31), (13, 32), (14, 32), (15, 33), (16, 33), (17, 34), (18, 33), (19, 33), (20, 32), (21, 32), (22, 31)]
    sp.px(chain, RAMPS["gold"][3])
    sp.px([(17, 35)], RAMPS["gold"][4])
    sp.px([(17, 36)], RAMPS["red"][3])


def royal_after(sp, s, torso, arm):
    band(sp, s, arm & s.rect(0, 34, 32, 35.5), "white")
    sp.px([(22, 35)], RAMPS["black"][1])


def hoodie_details(sp, s):
    # The hood, bunched up behind the neck, with drawstrings and a pocket.
    sp.fill(s.ellipse(16.7, 28.4, 8.4, 2.6) & ~SKULL, "paint", radius=2, bias=0.15)
    sp.put(s.ellipse(17.2, 28.2, 4.2, 1.2) & ~SKULL, PAINT[0], paint=True)
    sp.px([(15, 30), (15, 31), (15, 32), (19, 30), (19, 31), (19, 32)], RAMPS["white"][3])
    sp.px([(15, 33), (19, 33)], RAMPS["white"][2])
    pouch = s.poly([(13, 34), (21, 34), (22, 37.5), (12, 37.5)])
    sp.put(edge(pouch) & ~s.below(37), PAINT[1], paint=True)
    sp.put(s.rect(13, 34.6, 21, 35.4) & ~edge(pouch), PAINT[3], paint=True)
    waistband(sp, s, sp.filled & s.rect(10, 28, 24, 38), "paint", ribbed=True, y=37)


def hoodie_after(sp, s, torso, arm):
    cuff(sp, s, arm, "paint", ribbed=True)


def sweater_after(sp, s, torso, arm):
    for y in (31, 34):
        stripe = s.rect(0, y, 32, y + 1.5)
        sp.put(stripe & torso & ~edge(torso), RAMPS["cream"][3])
        sp.put(stripe & arm & ~edge(arm), RAMPS["cream"][2])
    band(sp, s, s.rect(12, 28, 22, 29) & ~SKULL, "paint", ribbed=True)
    waistband(sp, s, torso, "paint", ribbed=True, y=37)


def overalls_details(sp, s):
    bib = s.rect(12.5, 30.5, 21.5, 38, r=1)
    sp.fill(bib | s.rect(10, 35, 23.5, 38, r=2), "paint", mode="flat")
    put_tone(sp, edge(bib | s.rect(10, 35, 23.5, 38, r=2), s.rect(0, 28, 32, 38)) & s.above(36), "paint", 1)
    sp.put(s.line([(12, 28), (13, 31)]) | s.line([(21.5, 28), (20.5, 31)]), PAINT[1], paint=True)
    sp.px([(13, 31), (21, 31)], RAMPS["gold"][3])
    sp.put(edge(s.rect(15, 32, 19.5, 35)) & ~s.below(34.5), PAINT[1], paint=True)
    # Stitching on the pocket and the side seams.
    sp.px([(11, 36), (22, 36)], PAINT[3], paint=True)


def flared_skirt(sp, s, top=34, hem=41, flare=3.5, pleats=4, ramp="paint", scallop=False, bow=None):
    """A skirt from the waist (top) flaring out to the hem: soft vertical
    folds, each a shadow with a highlight beside it, and a lighter hem."""
    l0, r0 = 10.5, 23.5
    skirt = s.poly([(l0, top), (r0, top), (r0 + flare, hem), (l0 - flare, hem)])
    if scallop:
        skirt = skirt & s.above(hem - 1)
        skirt |= circles([(x, hem - 1, 1.1) for x in np.arange(l0 - flare + 1, r0 + flare - 0.5, 2.2)])
    sp.fill(skirt, ramp, mode="vcyl", radius=5, selout=False)
    inner = skirt & ~edge(skirt)
    for k in range(1, pleats):
        u = k / pleats
        xt = l0 + (r0 - l0) * u
        xb = (l0 - flare) + (r0 - l0 + 2 * flare) * u
        fold = s.line([(xt, top + 2), (xb, hem - 1.5)])
        put_tone(sp, fold & inner, ramp, 1)
        shine = s.line([(xt + 1, top + 2.5), (xb + 1, hem - 1.5)]) & ~fold
        put_tone(sp, shine & inner & s.left_of(19), ramp, 3)
    put_tone(sp, inner & s.rect(0, hem - 2, 32, hem - 1) & s.left_of(20), ramp, 3)
    return skirt


def collar(sp, s, ramp="white", width=5.5):
    """A rounded Peter Pan collar."""
    shape = (s.ellipse(15, 28.8, width / 2, 1.7) | s.ellipse(18.6, 28.8, width / 2, 1.7)) & ~SKULL
    sp.fill(shape, ramp, radius=1.2, bias=0.1)
    px_tone(sp, [(17, 29), (16, 29)], ramp, 1)


def dress_details(sp, s):
    flared_skirt(sp, s, pleats=3)
    # A darker sash with a white bow in the middle.
    sp.fill(s.rect(10.5, 33.5, 23.5, 35), "paint", mode="hcyl", bias=-0.25, outline_against=s.empty())
    sp.px([(14, 33), (19, 33), (14, 34), (15, 34), (18, 34), (19, 34), (14, 35), (19, 35)], RAMPS["white"][3])
    sp.px([(16, 34), (17, 34)], RAMPS["white"][4])
    sp.px([(15, 35), (18, 35), (15, 36), (18, 36)], RAMPS["white"][2])
    collar(sp, s)


def sundress_details(sp, s):
    # A sleeveless dress over a white tee: straps, a sweetheart neckline,
    # a sash and a scalloped hem.
    sp.fill(s.rect(10.5, 28, 23, 31.5, r=1.5) & ~SKULL, "white", mode="flat")
    bodice = s.rect(11, 30, 23, 35) & ~s.poly([(14.5, 29.5), (17, 31.8), (19.5, 29.5)])
    sp.fill(bodice, "paint", mode="vcyl", outline_against=s.empty())
    sp.put(s.line([(12.5, 28), (12.5, 30)]) | s.line([(21.5, 28), (21.5, 30)]), PAINT[2], paint=True)
    flared_skirt(sp, s, top=34.5, hem=41, flare=3, pleats=3)
    sp.fill(s.rect(10.5, 34, 23.5, 35.2), "white", mode="hcyl", outline_against=s.empty())


def blouse_details(sp, s):
    # A white blouse with a ruffled collar, tucked into a pleated skirt.
    for x, y in ((13.5, 29), (16.7, 29.4), (20, 29)):
        sp.fill(s.ellipse(x, y, 1.9, 1.3) & ~SKULL, "white", radius=1, bias=0.15)
    sp.px([(17, 31), (17, 33)], RAMPS["white"][1])
    skirt = flared_skirt(sp, s, top=34.5, hem=40.5, flare=2, pleats=4)
    sp.fill(s.rect(10.5, 34, 23.5, 35.4), "paint", mode="hcyl", bias=-0.2, outline_against=s.empty())
    return skirt


def cardigan_details(sp, s):
    # An open cardigan over a white top: the top shows down the middle.
    sp.fill(s.rect(14.5, 28, 19.5, 38) & ~SKULL, "white", mode="vcyl", outline_against=s.empty())
    sp.put(s.line([(14.5, 29), (14.5, 37)]) | s.line([(19.5, 29), (19.5, 37)]), PAINT[1], paint=True)
    sp.px([(13, 31), (13, 33), (13, 35)], RAMPS["cream"][3])
    sp.put(s.rect(10.5, 36.5, 14.5, 38) | s.rect(19.5, 36.5, 23, 38), PAINT[1], paint=True)  # the ribbing


def cardigan_after(sp, s, torso, arm):
    cuff(sp, s, arm, "paint", ribbed=True)


def ruffle_details(sp, s):
    # A top with three tiers of ruffles down the front.
    for i, y in enumerate((30, 32.6, 35.2)):
        half = 5.2 + i * 0.5
        tier = s.rect(16.7 - half, y - 1, 16.7 + half, y + 1.2)
        sp.fill(tier, "paint", mode="hcyl", radius=1.2, bias=0.2, outline_against=s.empty())
        # A frilly white edge, scalloped.
        for x in np.arange(16.7 - half + 0.5, 16.7 + half, 1.0):
            sp.px([(int(x), int(y + 1.4) + (int(x) % 2))], RAMPS["white"][3 - int(x) % 2])
    sp.fill(s.ellipse(16.7, 28.6, 4.5, 1.4) & ~SKULL, "white", mode="flat")


def puff_details(sp, s):
    # A dress with big puffed sleeves, a white collar and a full skirt.
    flared_skirt(sp, s, top=34, hem=42, flare=4, pleats=5)
    put_tone(sp, s.rect(10.5, 34, 23.5, 35), "paint", 1)
    collar(sp, s, width=6)
    sp.px([(17, 31), (17, 33)], RAMPS["white"][3])


def puff_after(sp, s, torso, arm):
    sp.fill(s.ellipse(22.8, 30.2, 2.9, 2.4), "paint", radius=2, bias=0.1)
    sp.put(s.rect(20.8, 32.4, 25, 33.2) & s.ellipse(22.8, 31, 3.2, 2.6), PAINT[1], paint=True)


def varsity_after(sp, s, torso, arm):
    band(sp, s, s.rect(12, 28, 22, 29.2) & ~SKULL, "cream", ribbed=True)
    waistband(sp, s, torso, "cream", ribbed=True, y=37)
    cuff(sp, s, arm, "paint", ribbed=True)
    sp.fill(s.rect(18.5, 30.5, 21.5, 33.5, r=0.5), "cream", mode="flat")
    sp.px([(19, 31), (20, 31), (19, 32)], RAMPS["red"][2])
    for y in (31, 33, 35):
        sp.px([(17, y)], RAMPS["cream"][3])


def cowboy_details(sp, s):
    for panel in (s.poly([(10, 28.5), (15, 29), (16.5, 38), (10, 38)]), s.poly([(18, 29), (23.5, 28.5), (23.5, 38), (17.5, 38)])):
        sp.fill(panel & s.rect(10, 28, 23.5, 38, r=3), "brown", mode="vcyl", radius=3)
    # A bandana and a sheriff's star.
    sp.fill(s.poly([(13.5, 28), (20.5, 28), (17, 31.8)]), "red", mode="flat")
    sp.px([(16, 29), (18, 29), (17, 30)], RAMPS["white"][3])
    star = [(21, 31), (20, 32), (21, 32), (22, 32), (21, 33), (20, 34), (22, 34)]
    sp.px(star, RAMPS["gold"][3])
    sp.px([(21, 32)], RAMPS["gold"][4])


def hawaii_details(sp, s):
    """A loud shirt: a few big hibiscus and leaves, and a camp collar."""
    for x, y in [(16, 33), (13, 34), (19, 35), (20, 31)]:
        sp.px([(x, y), (x + 1, y + 1)], RAMPS["green"][3])
        sp.px([(x + 1, y)], RAMPS["green"][2])
    for x, y, petal in [(12, 31, "pink"), (18, 33, "orange"), (14, 36, "gold"), (21, 37, "pink")]:
        flower(sp, x, y, petal, "white" if petal == "gold" else "gold")
    collar_points(sp, s, "white", depth=31, spread=4.5)
    put_tone(sp, s.rect(16.5, 31, 17.5, 38), "cyan", 1)


def hawaii_after(sp, s, torso, arm):
    flower(sp, 22, 31, "pink")
    cuff(sp, s, arm, "cyan")


def raincoat_details(sp, s):
    """A yellow sou'wester coat: a wide collar, toggles and flapped pockets."""
    put_tone(sp, s.rect(16.5, 30, 17.5, 40.5), "gold", 1)
    collar_points(sp, s, "gold", depth=31, spread=5, bias=0.45)
    for y in (32, 35):
        sp.px([(15, y), (16, y), (18, y), (19, y)], RAMPS["brown"][2])
    for x in (11, 19.5):
        pocket(sp, s, x, 36.5, "gold", w=3)


def raincoat_after(sp, s, torso, arm):
    cuff(sp, s, arm, "gold")


def flannel_details(sp, s):
    shirt = s.rect(10, 28, 23.5, 38, r=3)
    inner = shirt & ~edge(shirt)
    xs, ys = np.floor(s.xs), np.floor(s.ys)
    sp.put(inner & ((xs - 11) % 4 == 0), RAMPS["black"][2])
    sp.put(inner & ((ys - 30) % 4 == 0), RAMPS["black"][2])
    sp.put(inner & ((xs - 11) % 4 == 0) & ((ys - 30) % 4 == 0), RAMPS["black"][1])
    sp.put(inner & ((xs - 13) % 4 == 0) & ((ys - 32) % 4 == 0), RAMPS["red"][3])
    collar_points(sp, s, "red", depth=30.5, bias=0.3)
    placket(sp, s, "red", top=31, buttons=(32, 35), button="white")


def flannel_after(sp, s, torso, arm):
    inner = arm & ~edge(arm)
    sp.put(inner & ((np.floor(s.ys) - 30) % 4 == 0), RAMPS["black"][2])
    sp.put(inner & (np.floor(s.xs) == 23), RAMPS["black"][2])


def parka_details(sp, s):
    """A long winter parka: a fur-trimmed hood ruff, zip and drawstring waist."""
    zipper(sp, s, 30, 40)
    put_tone(sp, s.rect(10.5, 34, 23.5, 34.8) & s.left_of(16.5), "orange", 1)
    put_tone(sp, s.rect(17.5, 34, 23.5, 34.8), "orange", 1)
    sp.px([(15, 35), (19, 35)], RAMPS["steel"][3])
    for x in (11, 19.5):
        pocket(sp, s, x, 36, "orange", w=3.5)
    ruff = circles([(x, 28.4 + 0.4 * (abs(x - 17) > 4), 1.35) for x in np.arange(10.4, 24, 1.6)]) & ~SKULL
    sp.fill(ruff, "cream", radius=1.5, texture=0.35, seed=45, bias=0.1)


def parka_after(sp, s, torso, arm):
    band(sp, s, arm & s.rect(0, 34, 32, 35.5), "cream")


def bandleader_details(sp, s):
    for y in (30.5, 32.5, 34.5):
        sp.put(s.rect(13.5, y, 20.5, y + 0.8), RAMPS["gold"][3])
        sp.px([(13, int(y)), (20, int(y))], RAMPS["gold"][4])
    put_tone(sp, s.rect(16.5, 29.5, 17.5, 37), "navy", 1)
    # A standing gold collar and a red stripe down the side.
    band(sp, s, s.rect(12, 28, 22, 29.3) & ~SKULL, "gold")
    put_tone(sp, s.rect(10.5, 36.5, 23, 37.5), "gold", 2)


def bandleader_after(sp, s, torso, arm):
    sp.fill(s.ellipse(22.7, 29.6, 3, 1.4), "gold", radius=1.2, bias=0.1)
    sp.px([(21, 31), (22, 31), (23, 31), (24, 31)], RAMPS["gold"][2])
    cuff(sp, s, arm, "red")


def peacoat_details(sp, s):
    """A double-breasted wool peacoat with wide lapels."""
    for pts in ([(11.5, 28), (16.6, 28.3), (15.5, 30.5), (13.5, 33.5)], [(17.4, 28.3), (22, 28), (20.5, 33.5), (18.5, 30.5)]):
        sp.fill(s.poly(pts), "navy", mode="flat", bias=0.35)
    sp.fill(s.poly([(15.6, 28.4), (18.4, 28.4), (17, 31)]), "white", mode="flat")
    for y in (33, 35.5, 38):
        sp.px([(14, int(y)), (19, int(y))], RAMPS["gold"][3])
    put_tone(sp, s.rect(16.5, 33, 17.5, 40), "navy", 1)


def peacoat_after(sp, s, torso, arm):
    sp.px([(22, 34), (23, 34)], RAMPS["gold"][2])


def denim_details(sp, s):
    collar_points(sp, s, "blue", depth=31, bias=0.3)
    for x in (12, 18.5):
        pocket(sp, s, x, 31.5, "blue", w=3.5)
        sp.px([(int(x) + 1, 32)], RAMPS["gold"][3])
    put_tone(sp, s.rect(16.5, 31, 17.5, 38), "blue", 1)
    for y in (33, 35.5):
        sp.px([(17, int(y))], RAMPS["gold"][3])
    sp.px([(x, 36) for x in range(11, 23, 2)], RAMPS["gold"][2])  # the stitched waist


def denim_after(sp, s, torso, arm):
    cuff(sp, s, arm, "blue")


def lifeguard_details(sp, s):
    sp.fill(s.rect(14.5, 31, 19.5, 33), "white", mode="flat")
    sp.fill(s.rect(16, 29.5, 18, 34.5), "white", mode="flat")
    put_tone(sp, s.rect(14.5, 32.5, 19.5, 33) | s.rect(17.5, 29.5, 18, 34.5), "white", 2)
    # A whistle on a lanyard.
    sp.put(s.line([(12.5, 28.5), (13.5, 33.5)]) | s.line([(21.5, 28.5), (20.5, 33.5)]), RAMPS["white"][3])
    sp.px([(20, 34), (21, 34)], RAMPS["steel"][3])
    sp.px([(20, 35)], RAMPS["steel"][2])
    waistband(sp, s, sp.filled & s.rect(10, 28, 24, 38), "white", y=37)


def guayabera_details(sp, s):
    shirt = s.rect(10, 28, 23.5, 38, r=3)
    for x in (13, 20):
        put_tone(sp, shirt & s.rect(x, 30.5, x + 1, 34) & ~edge(shirt), "cream", 4)
    for x in (11, 19.5):
        pocket(sp, s, x, 35, "cream", w=3)
    placket(sp, s, "cream", top=30, buttons=(31, 33, 35), button="brown")
    collar_points(sp, s, "cream", depth=30.5, bias=0.35)


def rhinestone_details(sp, s):
    """A white stage suit: a pink yoke with a gold fringe, and rhinestones."""
    yoke = s.poly([(10, 28.5), (23.5, 28.5), (23.5, 30.5), (17, 32), (10, 30.5)]) & s.rect(10, 28, 23.5, 38, r=2.5)
    sp.fill(yoke, "pink", mode="hcyl", outline_against=s.empty())
    fringe = s.poly([(10.5, 30.5), (17, 32), (23, 30.5), (23, 31.6), (17, 33.1), (10.5, 31.6)])
    sp.put(fringe & (np.floor(s.xs) % 2 == 1) & ~yoke, RAMPS["gold"][3])
    for x, y in [(12, 34), (21, 34), (14, 36), (19, 36)]:
        sp.px([(x, y)], RAMPS["cyan"][4])
    placket(sp, s, "white", top=32, buttons=(33, 35), button="gold")


def rhinestone_after(sp, s, torso, arm):
    for x in range(21, 26, 2):
        sp.put(s.rect(x, 35, x + 0.8, 37.5), RAMPS["gold"][3])


def fleece_details(sp, s):
    """A half-zip fleece: stand-up collar, a chest pocket and contrast panels."""
    band(sp, s, s.rect(12.5, 28, 21.5, 29.6) & ~SKULL, "leaf")
    zipper(sp, s, 28, 33)
    sp.px([(17, 33)], RAMPS["steel"][4])
    sp.px([(18, 30), (18, 31)], RAMPS["leaf"][1])
    put_tone(sp, s.rect(10.5, 30, 12, 37), "black", 3)
    put_tone(sp, s.rect(19, 31, 21, 31.8), "leaf", 1)
    waistband(sp, s, sp.filled & s.rect(10, 28, 24, 38), "black", y=37)


def fleece_after(sp, s, torso, arm):
    put_tone(sp, arm & s.rect(0, 29, 32, 31) & ~edge(arm), "black", 3)
    cuff(sp, s, arm, "black")


def ranger_details(sp, s):
    """A khaki ranger's shirt: pockets with flaps, a badge and a shoulder patch."""
    for x in (11.5, 18.5):
        pocket(sp, s, x, 31, "cream", w=3.5, h=3)
        sp.px([(int(x) + 1, 32)], RAMPS["brown"][2])
    sp.px([(13, 30)], RAMPS["gold"][4])  # the badge
    sp.px([(14, 30), (13, 31)], RAMPS["gold"][2])
    placket(sp, s, "cream", top=30, buttons=(31, 34), button="brown")
    collar_points(sp, s, "leaf", depth=30, spread=4)
    sp.fill(s.rect(10, 35.5, 23.5, 37), "brown", mode="hcyl")
    sp.px([(17, 35), (17, 36)], RAMPS["gold"][3])


def ranger_after(sp, s, torso, arm):
    sp.fill(s.rect(21.5, 30, 24, 32.5, r=0.8), "brown", mode="flat", bias=0.1)
    sp.px([(22, 31), (23, 31)], RAMPS["leaf"][3])


def poncho_details(sp, s):
    """A woven poncho in desert stripes, with a fringe."""
    cloth = s.poly([(9, 28.5), (24.5, 28.5), (26, 37), (16.7, 39.5), (7.5, 37)])
    sp.fill(cloth, "cream", mode="vcyl", radius=4)
    inner = cloth & ~edge(cloth)
    xs = np.floor(s.xs)
    for y, ramp in ((30, "red"), (32.5, "cyan"), (35, "orange")):
        put_tone(sp, inner & s.rect(0, y, 40, y + 1), ramp, 2)
        zig = s.rect(0, y + 1, 40, y + 2) & (xs % 2 == 0)
        put_tone(sp, inner & zig, ramp, 1)
    for x in range(8, 26):
        y = int(37 + 2.5 * (1 - abs(x - 16.7) / 9.5))
        if x % 2 == 0:
            sp.px([(x, y)], RAMPS["cream"][1])
    sp.fill(s.ellipse(16.7, 28.4, 4.5, 1.4) & ~SKULL, "brown", radius=1, bias=0.1)


def bibs_details(sp, s):
    """Orange fisherman's bib overalls with braces, over a navy shirt."""
    sp.fill(s.rect(11.5, 31.5, 22, 38, r=1.5), "orange", mode="vcyl")
    sp.fill(s.rect(13, 30, 20.5, 33), "orange", mode="vcyl", outline=False)
    for x in (13, 19.5):
        sp.put(s.rect(x, 28, x + 1, 30.5), RAMPS["orange"][2])
    sp.px([(13, 31), (20, 31)], RAMPS["steel"][3])
    pocket(sp, s, 15, 33, "orange", w=3.5)


def cableknit_details(sp, s):
    """A cream fisherman's sweater: a roll neck and two twisted cables."""
    for x in (12, 19):
        for y in range(30, 37):
            k = (y - 30) % 3
            sp.px([(x + (0 if k else 1), y)], RAMPS["cream"][1])
            if k == 1:
                sp.px([(x + 1, y)], RAMPS["cream"][3])
    band(sp, s, s.rect(11.5, 28, 22.5, 29.8, r=0.8) & ~SKULL, "cream", ribbed=True)
    waistband(sp, s, sp.filled & s.rect(10, 28, 24, 38), "cream", ribbed=True, y=37)


def cableknit_after(sp, s, torso, arm):
    cuff(sp, s, arm, "cream", ribbed=True)


def puffer_details(sp, s):
    """A puffy down jacket, quilted in rounded bands, zipped up to the chin."""
    jacket = sp.filled & ~edge(sp.filled)
    for y in (31, 34):
        put_tone(sp, s.rect(8, y, 26, y + 0.8) & jacket, "red", 1)
        put_tone(sp, s.rect(8, y + 1, 26, y + 1.8) & jacket & s.left_of(19), "red", 4)
    zipper(sp, s, 28, 38)
    band(sp, s, s.rect(12, 28, 22, 29.6, r=0.6) & ~SKULL, "red")


def puffer_after(sp, s, torso, arm):
    for y in (31, 33.5):
        put_tone(sp, arm & s.rect(0, y, 40, y + 0.8) & ~edge(arm), "red", 1)


SUITS = {
    "suit_puffer": lambda sp: suit(sp, "red", details=puffer_details, after=puffer_after),
    "suit_bibs": lambda sp: suit(sp, "navy", details=bibs_details),
    "suit_cableknit": lambda sp: suit(sp, "cream", details=cableknit_details, after=cableknit_after),
    "suit_ranger": lambda sp: suit(sp, "cream", details=ranger_details, after=ranger_after),
    "suit_poncho": lambda sp: suit(sp, "cream", details=poncho_details),
    "suit_lifeguard": lambda sp: suit(sp, "red", details=lifeguard_details),
    "suit_guayabera": lambda sp: suit(sp, "cream", details=guayabera_details),
    "suit_rhinestone": lambda sp: suit(sp, "white", details=rhinestone_details, after=rhinestone_after),
    "suit_fleece": lambda sp: suit(sp, "leaf", details=fleece_details, after=fleece_after),
    "suit_peacoat": lambda sp: suit(sp, "navy", details=peacoat_details, after=peacoat_after, hem=40, flare=0.5,
                                    vent=True),
    "suit_denim": lambda sp: suit(sp, "blue", details=denim_details, after=denim_after),
    "suit_parka": lambda sp: suit(sp, "orange", details=parka_details, after=parka_after, hem=40.5, flare=0.8),
    "suit_bandleader": lambda sp: suit(sp, "navy", details=bandleader_details, after=bandleader_after),
    "suit_raincoat": lambda sp: suit(sp, "gold", details=raincoat_details, after=raincoat_after, hem=40.5,
                                     flare=1.2),
    "suit_flannel": lambda sp: suit(sp, "red", details=flannel_details, after=flannel_after),
    "suit_hoodie": lambda sp: suit(sp, "paint", details=hoodie_details, after=hoodie_after),
    "suit_sweater": lambda sp: suit(sp, "paint", after=sweater_after),
    "suit_overalls": lambda sp: suit(sp, "white", details=overalls_details),
    "suit_dress": lambda sp: suit(sp, "paint", details=dress_details),
    "suit_sundress": lambda sp: suit(sp, "paint", sleeve="white", back_sleeve="white", details=sundress_details),
    "suit_blouse": lambda sp: suit(sp, "white", details=blouse_details),
    "suit_cardigan": lambda sp: suit(sp, "paint", details=cardigan_details, after=cardigan_after),
    "suit_ruffle": lambda sp: suit(sp, "paint", details=ruffle_details),
    "suit_puff": lambda sp: suit(sp, "paint", details=puff_details, after=puff_after),
    "suit_varsity": lambda sp: suit(sp, "paint", sleeve="cream", back_sleeve="cream", after=varsity_after),
    "suit_cowboy": lambda sp: suit(sp, "white", details=cowboy_details),
    "suit_hawaii": lambda sp: suit(sp, "cyan", details=hawaii_details, after=hawaii_after),
    "suit_racer": lambda sp: suit(sp, "red", details=racer_details, after=racer_after),
    "suit_aviator": lambda sp: suit(sp, "brown", details=aviator_details, after=aviator_after),
    "suit_tux": lambda sp: suit(sp, "black", details=tux_details),
    "suit_knight": lambda sp: suit(sp, "steel", details=knight_details, after=knight_after),
    "suit_astro": lambda sp: suit(sp, "white", details=astro_details, after=astro_after),
    "suit_royal": lambda sp: suit(sp, "purple", details=royal_details, after=royal_after, hem=41.5, flare=1.5),
}


# --- Extras --------------------------------------------------------------------

def extra_shades(sp):
    s = sp.s
    sp.put(s.line([(12, 20), (17, 20)]), OUTLINE)
    sp.fill(s.rect(16.5, 18.5, 21, 23, r=1), "black", mode="flat")
    sp.fill(s.rect(21.5, 18.5, 26, 23, r=1), "black", mode="flat")
    sp.px([(21, 19), (21, 20)], OUTLINE)
    sp.px([(18, 19), (23, 19), (19, 20), (24, 20)], RAMPS["cyan"][3])


def extra_scarf(sp):
    s = sp.s
    tail = s.poly([(9, 28.5), (13.5, 29), (11, 36), (7.5, 35.5)])
    sp.fill(tail, "red", mode="vcyl", bias=-0.1)
    sp.fill(s.ellipse(16.7, 28.8, 8, 2.6), "red", mode="hcyl")
    for x in range(11, 23, 4):
        sp.px([(x, 28), (x, 29), (x + 1, 28), (x + 1, 29)], RAMPS["white"][3])
    sp.px([(8, 33), (9, 33), (10, 33), (11, 33)], RAMPS["white"][3])


def extra_goggles(sp):
    s = sp.s
    strap = (s.ellipse(16.5, 19.5, 10.2, 9.2) & ~s.ellipse(16.5, 22.5, 10.2, 9.2)) & s.below(11.5) & s.above(19)
    sp.fill(strap, "brown", mode="flat")
    for cx in (19.5, 24.5):
        sp.fill(s.circle(cx, 15.5, 2.7), "gold", radius=1.5)
        sp.fill(s.circle(cx, 15.5, 1.6), "glass", outline=False)
        sp.px([(int(cx) - 1, 14)], WHITE)


def extra_cape(sp):
    """A hero's cape hanging from the shoulders, flaring out behind with a
    gold lining showing at the edges and a wavy hem."""
    s = sp.s
    cape = s.poly([(9, 27.5), (24, 27.5), (27, 33), (29.5, 43.5), (3.5, 43.5), (6, 33)])
    hem = circles([(x, 43.2, 1.4) for x in np.arange(4.5, 29.5, 2.8)])
    cape = (cape & s.above(42.5)) | (hem & s.below(41))
    sp.fill(cape, "red", mode="vcyl", radius=6)
    put = cape & ~edge(cape)
    sp.put(put & s.rect(4, 31, 6.5, 44) & ~s.halfplane(6, 33, 3.5, 43.5), RAMPS["gold"][3])
    for x in (9, 13):
        sp.put(s.line([(x, 34), (x - 1.5, 42)], 0.5) & put, RAMPS["red"][1])
    sp.fill(s.circle(9.5, 28.5, 1.4), "gold", radius=1, bias=0.3)


def extra_backpack(sp):
    """A hiking pack on the back: a bedroll strapped on top, a flap, a
    pocket and a strap over the shoulder."""
    s = sp.s
    pack = s.rect(1.5, 26.5, 11, 39.5, r=2.5)
    sp.fill(pack, "rust", mode="vcyl", radius=4)
    sp.fill(s.rect(1.5, 26.5, 11, 31.5, r=2.5), "rust", bias=0.25, radius=2)
    sp.px([(4, 31), (5, 31)], RAMPS["gold"][3])
    sp.fill(s.rect(2.5, 33.5, 7, 38, r=1), "rust", mode="flat", bias=-0.3)
    sp.put(s.rect(2.5, 33.5, 7, 34.4), RAMPS["rust"][3])
    roll = s.rect(0.5, 23.2, 12.5, 27, r=1.8)
    sp.fill(roll, "cream", mode="hcyl")
    for x in (3, 9.5):
        sp.put(roll & s.rect(x, 22, x + 1, 28), RAMPS["brown"][2])
    sp.fill(s.rect(11, 27, 13, 33, r=0.8), "brown", mode="vcyl")


def extra_bowtie(sp):
    s = sp.s
    wings = s.poly([(12.8, 27.8), (17, 29.4), (12.8, 31.8)]) | s.poly([(21.2, 27.8), (17, 29.4), (21.2, 31.8)])
    sp.fill(wings, "red", radius=1.5)
    sp.px([(14, 29), (15, 30), (19, 29), (18, 30)], RAMPS["red"][1])
    sp.fill(s.rect(16, 28.3, 18.2, 30.9, r=0.5), "red", mode="flat", bias=0.25)


def extra_lei(sp):
    s = sp.s
    for i, x in enumerate(range(10, 25, 2)):
        y = 29.3 + 1.6 * math.sin((x - 10) / 14 * math.pi)
        color = ["pink", "gold", "white", "orange"][i % 4]
        sp.fill(s.circle(x + 0.5, y, 1.5), color, radius=1, bias=0.15)


def extra_camera(sp):
    s = sp.s
    sp.put(s.line([(12, 28.5), (15.5, 32)]) | s.line([(21.5, 28.5), (19.5, 32)]), RAMPS["black"][2])
    sp.fill(s.rect(13.5, 31.5, 21.5, 36, r=1), "black", mode="hcyl")
    sp.fill(s.circle(17.5, 33.8, 1.8), "steel", radius=1)
    sp.px([(17, 33)], RAMPS["cyan"][4])
    sp.px([(20, 32)], RAMPS["red"][3])


def extra_binoculars(sp):
    s = sp.s
    sp.put(s.line([(12, 28.5), (15, 32)]) | s.line([(21.5, 28.5), (20, 32)]), RAMPS["brown"][1])
    for x in (15.5, 19.5):
        sp.fill(s.rect(x - 1.8, 31.5, x + 1.8, 36.5, r=1), "green", mode="vcyl")
        sp.fill(s.rect(x - 1.5, 35.5, x + 1.5, 37, r=0.5), "black", mode="flat")


def extra_rod(sp):
    s = sp.s
    # Over the shoulder, behind the pilot, with the line and a bobber hanging.
    sp.put(s.line([(9, 37), (1, 4)], width=1.2), RAMPS["wood"][2])
    sp.fill(s.circle(8, 33, 1.6), "steel", radius=1)
    sp.put(s.line([(1.2, 4.5), (1.2, 15)]), "ffffff", alpha=0.6)
    sp.fill(s.circle(1.5, 16.5, 1.3), "red", radius=1)
    sp.put(s.rect(0, 16.5, 3, 18), RAMPS["white"][3])


def extra_lasso(sp):
    """A coiled rope lasso held at the side, its loop hanging open."""
    s = sp.s
    coil = s.empty()
    for r in (3.6, 2.6):
        coil |= s.ellipse(25.5, 37.5, r, r * 1.25) & ~s.ellipse(25.5, 37.5, r - 0.7, r * 1.25 - 0.7)
    sp.fill(coil, "cream", mode="flat", bias=-0.1)
    loop = s.ellipse(27.5, 30, 3.2, 4.2) & ~s.ellipse(27.5, 30, 2.5, 3.5)
    sp.fill(loop, "cream", mode="flat", bias=-0.1, outline=False)


def extra_basket(sp):
    """A coiled sweetgrass basket from the Charleston market, held at the side."""
    s = sp.s
    bowl = s.ellipse(25.5, 36, 4.6, 3.2) & s.below(34.5)
    sp.fill(bowl | s.rect(21, 33.4, 30, 35, r=0.8), "cream", mode="flat", bias=-0.05)
    for y in (35.6, 37.2):
        sp.put(s.line([(21.5, y), (29.5, y)], 0.3) & bowl, RAMPS["wood"][3])


def extra_roadmap(sp):
    """A road map of the whole route, unfolded in one hand, a red line on it."""
    s = sp.s
    page = s.poly([(19.5, 29), (30.5, 28), (31, 36.5), (20, 37.5)])
    sp.fill(page, "cream", mode="flat", bias=0.05)
    for x in (23.2, 27):
        sp.put(s.line([(x, 28.6), (x + 0.3, 37.2)], 0.25) & page, RAMPS["cream"][1])
    sp.put(s.line([(21, 35.5), (24, 33), (27, 33.8), (30, 30.5)], 0.35) & page, RAMPS["red"][2])
    sp.put(s.line([(20.5, 31), (25, 31.5)], 0.25) & page, RAMPS["blue"][3])


def extra_goldpan(sp):
    """A steel gold pan from Destruction Bay, held up to the light, a few
    flakes of Klondike gold caught in the bottom."""
    s = sp.s
    pan = s.ellipse(27, 31, 6.4, 3)
    sp.fill(pan, "steel", radius=2, bias=0.25)
    bottom = s.ellipse(27.4, 31.5, 4.2, 1.7)
    sp.fill(bottom, "steel", mode="flat", outline=False, bias=-0.3)
    sp.put(s.ellipse(28, 32, 2.6, 0.9), RAMPS["brown"][2])
    sp.px([(27, 31), (29, 32), (26, 32), (28, 31)], RAMPS["gold"][4])

def extra_beads(sp):
    s = sp.s
    colors = ["purple", "green", "gold"]
    for strand, (dip, base) in enumerate([(2.0, 29.2), (4.2, 29.8)]):
        for i, x in enumerate(range(10, 25, 2)):
            y = base + dip * math.sin((x - 10) / 14 * math.pi)
            sp.fill(s.circle(x + 0.5 + strand, y, 1.05), colors[(i + strand) % 3], radius=1, bias=0.2)


def extra_canteen(sp):
    """A round water canteen in a felt cover, carried by its strap so it
    hangs from the front hand, the steel cap showing past the fingers."""
    s = sp.s
    sp.put(s.line([(22.4, 35.6), (26.6, 35.6), (27.2, 37)], width=1), RAMPS["brown"][2])
    flask = s.circle(26.2, 40.6, 3.4)
    sp.fill(flask, "leaf", radius=3, texture=0.2, seed=52, bias=0.15)
    seam = s.circle(26.2, 40.6, 2.6) & ~s.circle(26.2, 40.6, 2.0)
    sp.put(seam & s.left_of(26.2), RAMPS["cream"][2])
    sp.put(seam & ~s.left_of(26.2), RAMPS["leaf"][1])
    sp.fill(s.rect(25.4, 36.2, 27.6, 37.8, r=0.4), "steel", mode="hcyl")
    sp.px([(24, 39)], RAMPS["leaf"][4])


def extra_lantern(sp):
    """A camp lantern swinging from the hand by its bail, glowing warm."""
    s = sp.s
    sp.put(s.circle(26, 37.8, 2.8) & ~s.circle(26, 37.8, 1.9) & s.above(37.8), RAMPS["black"][2])
    sp.fill(s.ellipse(26.5, 38.4, 3.4, 1.3), "black", mode="hcyl", bias=0.2)
    sp.px([(27, 37)], RAMPS["black"][3])
    glass = s.rect(23.4, 38.8, 29.6, 42.6, r=0.6)
    sp.fill(glass, "gold", mode="flat", bias=0.5)
    sp.put(glass & ~edge(glass) & s.rect(24.8, 39.6, 28.2, 42), RAMPS["gold"][4])
    sp.px([(26, 40), (27, 40)], WHITE)
    sp.put(s.rect(23.4, 38.8, 24.2, 42.6) | s.rect(28.8, 38.8, 29.6, 42.6), RAMPS["black"][2])
    sp.fill(s.rect(22.8, 42.4, 30.2, 44, r=0.5), "black", mode="hcyl", bias=0.2)


def extra_banjo(sp):
    """A banjo slung on the back: the neck over the shoulder, the round drum
    by the hip, with its strings."""
    s = sp.s
    neck = s.line([(7.5, 33), (2.5, 12)], width=2)
    sp.fill(neck, "wood", mode="vcyl", bias=0.1)
    sp.fill(s.rect(0.8, 8, 4.4, 12.5, r=0.8), "wood", mode="flat", bias=-0.1)
    sp.px([(1, 9), (4, 10), (1, 11)], RAMPS["steel"][3])
    sp.fill(s.circle(7.5, 35.5, 4.8), "steel", radius=2, bias=0.1)
    sp.fill(s.circle(7.5, 35.5, 3.7), "cream", radius=2, outline=False, bias=0.1)
    sp.put(s.line([(7.5, 33), (7.5, 38.5)], 0.3), RAMPS["cream"][1])
    sp.px([(7, 37), (8, 37)], RAMPS["brown"][2])


def extra_stick(sp):
    s = sp.s
    stick = s.line([(25.5, 26), (27.5, 44)], width=1.8)
    sp.fill(stick, "wood", mode="flat")
    sp.fill(s.circle(25.4, 25.6, 1.5), "wood", radius=1, bias=0.2)
    sp.put(stick & s.rect(0, 31, 40, 32.5), RAMPS["red"][2])


def extra_snorkel(sp):
    s = sp.s
    strap = (s.ellipse(16.5, 19.5, 10.2, 9.2) & ~s.ellipse(16.5, 22.5, 10.2, 9.2)) & s.below(11.5) & s.above(19)
    sp.fill(strap, "black", mode="flat")
    mask = s.rect(16.5, 13, 27, 18.5, r=2)
    sp.fill(mask, "cyan", radius=2)
    sp.fill(s.rect(17.8, 14.2, 25.8, 17.4, r=1.2), "glass", outline=False)
    sp.px([(19, 15), (24, 15)], WHITE)
    tube = s.line([(26, 22), (28.5, 18), (28.5, 6)], 1.4)
    sp.fill(tube, "orange", mode="flat")
    sp.fill(s.rect(27.3, 4.5, 29.7, 6.5, r=0.5), "orange", mode="flat", bias=0.2)


def extra_floatie(sp):
    """A rubber ring around the waist, with a duck head at the front."""
    s = sp.s
    ring = (s.ellipse(16.5, 37, 10, 4.2) & ~s.ellipse(16.5, 35.2, 7, 1.6)) & s.below(34.5)
    sp.fill(ring, "gold", radius=2)
    for x in (10, 15.5, 21):
        sp.put(ring & s.rect(x, 0, x + 1.6, 48) & ~edge(ring), RAMPS["red"][3])
    sp.fill(s.circle(25.5, 33.5, 2.3), "gold", radius=2, bias=0.15)
    sp.fill(s.poly([(27.3, 33.2), (29.5, 34), (27.3, 34.8)]), "orange", mode="flat")
    sp.px([(26, 33)], OUTLINE)



def extra_map(sp):
    """A folded trail map held out in front."""
    s = sp.s
    paper = s.poly([(21, 30), (29.5, 28.5), (30.5, 35), (22, 36.5)])
    sp.fill(paper, "cream", mode="flat")
    sp.put(s.line([(25.3, 29.3), (26.3, 35.8)]) & paper, RAMPS["cream"][1])
    sp.put(s.line([(22, 34), (24, 32), (27, 33), (29.5, 30.5)], 0.6) & paper, RAMPS["red"][2])
    sp.px([(23, 31), (28, 34)], RAMPS["leaf"][2])
    sp.px([(29, 30)], RAMPS["red"][3])


def extra_bolo(sp):
    """A bolo tie: a cord with a turquoise and silver clasp."""
    s = sp.s
    for x in (15.5, 17.5):
        sp.put(s.line([(x, 29), (x + (x - 16.5) * 0.6, 36)], 0.6), RAMPS["black"][2])
    sp.fill(s.ellipse(16.5, 31, 2.2, 1.8), "steel", radius=1.5, bias=0.2)
    sp.fill(s.ellipse(16.5, 31, 1.2, 1), "cyan", radius=1, outline=False, bias=0.1)
    sp.px([(15, 36), (18, 36)], RAMPS["steel"][3])

def extra_buoy(sp):
    """A striped lobster buoy on a rope, held at the side."""
    s = sp.s
    sp.put(s.line([(24, 33), (26.5, 36)], 0.6), RAMPS["cream"][1])
    buoy = s.ellipse(27.5, 40, 2.6, 4.2)
    sp.fill(buoy, "red", radius=2)
    sp.put(buoy & s.rect(0, 39, 40, 40.6), RAMPS["white"][4])
    sp.put(buoy & s.below(42.6), RAMPS["gold"][3])
    sp.fill(s.rect(27, 35, 28.2, 36.4), "wood", mode="flat")


def extra_blueberries(sp):
    """A little tin pail heaped with wild Maine blueberries."""
    s = sp.s
    sp.put(s.circle(23, 37.6, 2.8) & ~s.circle(23, 37.6, 2.1) & s.above(37.6), RAMPS["steel"][1])
    pail = s.poly([(19.6, 38.4), (26.4, 38.4), (25.7, 44), (20.3, 44)])
    sp.fill(pail, "steel", mode="vcyl")
    sp.put(pail & s.rect(0, 40.4, 40, 41) & ~edge(pail), RAMPS["steel"][1])
    heap = circles([(x, 38.2, 1.1) for x in (20.6, 22.2, 23.8, 25.4)] + [(21.4, 37.2, 1), (23, 37, 1), (24.6, 37.3, 1)])
    sp.fill(heap & s.above(39), "navy", radius=1, bias=0.2)
    sp.px([(21, 37), (23, 36), (24, 38), (20, 38)], RAMPS["blue"][4])


def extra_skis(sp):
    """A pair of skis held upright at the side, tips curled."""
    s = sp.s
    for x, ramp in ((26, "red"), (28.2, "white")):
        ski = s.rect(x, 26, x + 1.6, 45, r=0.6) | s.ellipse(x + 0.8, 26, 1.2, 1.6)
        sp.fill(ski, ramp, mode="vcyl")
    sp.put(s.rect(25.5, 36, 30.4, 37.2), RAMPS["black"][2])


def extra_sandboard(sp):
    """A sandboard for the dunes, tucked under the arm."""
    s = sp.s
    board = s.poly([(21, 41), (31, 30), (33, 31.5), (23, 42.5)])
    sp.fill(board, "orange", mode="flat", bias=0.05)
    sp.put(board & s.line([(22.5, 41.2), (31.8, 31.2)], 0.5), RAMPS["gold"][3])
    sp.put(s.rect(25.5, 35.5, 28, 36.5) & board, RAMPS["black"][2])



def extra_coffee(sp):
    """A paper cup of coffee in the hand, with a sleeve and a lid, steaming."""
    s = sp.s
    cup = s.poly([(23.5, 32.5), (29, 32.5), (28.2, 39.5), (24.3, 39.5)])
    sp.fill(cup, "white", mode="vcyl")
    sp.fill(cup & s.rect(18, 34.5, 32, 37.5) & ~edge(cup), "wood", mode="flat", outline=False, bias=0.1)
    sp.fill(s.rect(23, 31.2, 29.5, 32.8, r=0.6), "black", mode="hcyl", bias=0.25)
    sp.put(s.line([(26.5, 30), (27.5, 28.5), (26.8, 27), (27.6, 25.5)], 0.4), RAMPS["white"][3], alpha=0.55)


def extra_iceaxe(sp):
    """An ice axe held at the side, its head up by the shoulder."""
    s = sp.s
    sp.fill(s.rect(26.6, 27, 28, 45, r=0.5), "orange", mode="vcyl")
    head = s.poly([(23, 27.5), (27, 26), (31.5, 26.8), (32, 28), (27.5, 28.2), (23.5, 29)])
    sp.fill(head, "steel", mode="hcyl", bias=0.15)
    sp.put(s.rect(26.6, 44, 28, 45.5), RAMPS["steel"][2])

def extra_peaches(sp):
    """A little bushel basket of Hill Country peaches, carried at the side."""
    s = sp.s
    basket = s.poly([(21, 37), (29, 37), (28, 44), (22, 44)])
    sp.fill(basket, "wood", mode="vcyl", texture=0.3, seed=227)
    for y in (39, 41.5):
        sp.put(s.rect(21, y, 29, y + 0.5) & basket, RAMPS["wood"][1])
    for x, y in ((22.8, 36), (25, 35.3), (27.2, 36), (24, 34), (26.2, 34.2)):
        sp.fill(s.circle(x, y, 1.3), "orange", radius=1, bias=0.1)
        sp.px([(round(x - 0.6), round(y - 0.7))], RAMPS["red"][3])
    sp.put(s.line([(25.6, 32.6), (26.6, 32)], 0.35), RAMPS["leaf"][2])


def extra_paddle(sp):
    """A kayak paddle held across the body, a blade at each end, for paddling
    under the Pictured Rocks."""
    s = sp.s
    sp.fill(s.line([(15.5, 25.5), (30.5, 37.5)], 0.65), "black", mode="flat", bias=0.15)
    for (x, y), tip in (((14.2, 23.8), -1), ((31.8, 39), 1)):
        blade = s.ellipse(x, y, 2.6, 4)
        sp.fill(blade, "gold", mode="vcyl", bias=0.05)
        sp.put(s.line([(x, y - 2.4), (x, y + 2.4)], 0.3) & blade, RAMPS["gold"][1])

def extra_fiddle(sp):
    """A fiddle held by its neck at the side, with its bow, for the campfire."""
    s = sp.s
    sp.fill(s.rect(25.4, 30, 26.8, 36, r=0.4), "black", mode="flat")
    sp.fill(s.ellipse(26.1, 29.4, 1.1, 1.3), "wood", mode="flat")
    body = s.circle(26.1, 38.6, 2.4) | s.circle(26.1, 42, 2.8) | s.rect(24.4, 38.6, 27.8, 42)
    sp.fill(body, "wood", mode="vcyl", bias=0.35)
    sp.put(s.rect(25.3, 39.5, 27, 40.1), RAMPS["black"][2])
    sp.put(s.line([(25, 41.2), (24.8, 42.8)], 0.25) | s.line([(27.2, 41.2), (27.4, 42.8)], 0.25), RAMPS["black"][1])
    sp.put(s.line([(29.5, 30), (31, 43.5)], 0.3), RAMPS["cream"][3])
    sp.put(s.line([(29, 30), (30.5, 43.5)], 0.3), RAMPS["wood"][1])


def extra_passport(sp):
    """The road-trip passport, every page stamped, held out in front: navy
    covers with a gold crest, a pink and a blue stamp showing on the page."""
    s = sp.s
    page = s.poly([(21, 30.5), (29, 29.5), (29.8, 35.5), (21.8, 36.6)])
    sp.fill(page, "cream", mode="flat", bias=0.15)
    sp.put(s.line([(25, 30), (25.8, 36)], 0.6), RAMPS["navy"][1])
    sp.px([(22, 32), (23, 33)], RAMPS["pink"][2])
    sp.px([(27, 31), (28, 32), (27, 33)], RAMPS["blue"][2])
    cover = s.poly([(20.4, 30.2), (21.4, 30), (22.2, 37), (21.2, 37.2)])
    sp.fill(cover, "navy", mode="flat")
    sp.px([(29, 34)], RAMPS["gold"][4])


def extra_ukulele(sp):
    """A little koa-wood ukulele from a stand in Nahiku, held by its neck at the side."""
    s = sp.s
    sp.fill(s.rect(25.5, 29.5, 26.9, 36.5, r=0.4), "wood", mode="flat", bias=-0.2)
    sp.fill(s.rect(25.1, 28.2, 27.3, 30, r=0.5), "brown", mode="flat")
    sp.px([(24, 28), (28, 29)], RAMPS["cream"][3])
    body = s.circle(26.2, 38.2, 2.2) | s.circle(26.2, 41.4, 2.8) | s.rect(24.3, 38.2, 28.1, 41.4)
    sp.fill(body, "gold", mode="vcyl", bias=0.0, texture=0.2, seed=231)
    sp.fill(s.circle(26.2, 39.2, 0.9), "brown", mode="flat", outline=False, bias=-0.4)
    sp.fill(s.rect(24.9, 42, 27.5, 42.8), "brown", mode="flat", outline=False)
    sp.put(s.line([(25.9, 30), (25.9, 42.2)], 0.2) | s.line([(26.6, 30), (26.6, 42.2)], 0.2), RAMPS["cream"][3], alpha=0.7)


def extra_bearbell(sp):
    """A brass bear bell on a red strap, jingled on the trail so the bears hear
    you coming: from the shop at Saskatchewan Crossing."""
    s = sp.s
    sp.put(s.line([(26, 29), (26.4, 33.6)], 0.55), RAMPS["red"][2])
    bell = s.ellipse(26.5, 36.6, 2.5, 2.9) & s.above(37.6) | s.rect(23.6, 36.6, 29.4, 38.4, r=0.6)
    sp.fill(bell, "gold", radius=2, bias=0.2)
    sp.fill(s.rect(25.8, 33.4, 27.2, 34.4), "gold", mode="flat", bias=-0.2)
    sp.fill(s.circle(26.5, 39.2, 0.9), "brown", mode="flat", bias=-0.1)
    sp.px([(25, 35)], RAMPS["white"][3])



def extra_lebkuchen(sp):
    """A big gingerbread heart on a ribbon, iced with swirls: from the
    Christmas market stalls of Augsburg."""
    s = sp.s
    sp.put(s.line([(12.5, 28.5), (16.5, 31.5)], 0.5) | s.line([(21.5, 28.5), (18.5, 31.5)], 0.5), RAMPS["red"][2])
    heart = s.circle(15.6, 33, 2.6) | s.circle(19.4, 33, 2.6) | s.poly([(13.1, 33.8), (17.5, 39), (21.9, 33.8)])
    sp.fill(heart, "wood", radius=2, bias=0.1)
    icing = (s.circle(15.6, 33, 1.9) | s.circle(19.4, 33, 1.9) | s.poly([(13.9, 33.8), (17.5, 37.8), (21.1, 33.8)])) \
        & ~(s.circle(15.6, 33, 1.3) | s.circle(19.4, 33, 1.3) | s.poly([(14.6, 33.8), (17.5, 36.8), (20.4, 33.8)]))
    sp.put(icing, RAMPS["white"][4])
    sp.px([(17, 34), (18, 34)], RAMPS["pink"][3])


def extra_fan(sp):
    """A folding paper fan, painted with a sunset, fanned open: for the
    hottest place on Earth."""
    s = sp.s
    cx, cy = 26.5, 38.5
    fan = s.circle(cx, cy, 7.2) & s.above(cy + 0.5) & ~s.circle(cx, cy, 1.6)
    for i, c in enumerate(("orange", "gold", "red", "orange", "gold", "red")):
        a0 = math.pi + i * math.pi / 6
        a1 = a0 + math.pi / 6
        wedge = s.poly([(cx, cy), (cx + math.cos(a0) * 9, cy + math.sin(a0) * 9), (cx + math.cos(a1) * 9, cy + math.sin(a1) * 9)])
        sp.fill(fan & wedge, c, mode="flat", bias=0.15, outline=False)
    sp.put(edge(fan), OUTLINE)
    for i in range(1, 6):
        a = math.pi + i * math.pi / 6
        sp.put(s.line([(cx, cy), (cx + math.cos(a) * 7, cy + math.sin(a) * 7)], 0.2) & fan, RAMPS["brown"][2], alpha=0.8)
    sp.fill(s.rect(cx - 0.7, cy - 0.5, cx + 0.7, cy + 4.5, r=0.4), "wood", mode="flat")

EXTRAS = {
    "extra_paddle": extra_paddle,
    "extra_fiddle": extra_fiddle,
    "extra_lasso": extra_lasso,
    "extra_basket": extra_basket,
    "extra_roadmap": extra_roadmap,
    "extra_goldpan": extra_goldpan,
    "extra_ukulele": extra_ukulele,
    "extra_passport": extra_passport,
    "extra_bearbell": extra_bearbell,
    "extra_lebkuchen": extra_lebkuchen,
    "extra_fan": extra_fan,
    "extra_coffee": extra_coffee,
    "extra_peaches": extra_peaches,
    "extra_iceaxe": extra_iceaxe,
    "extra_skis": extra_skis,
    "extra_sandboard": extra_sandboard,
    "extra_buoy": extra_buoy,
    "extra_blueberries": extra_blueberries,
    "extra_map": extra_map,
    "extra_bolo": extra_bolo,
    "extra_snorkel": extra_snorkel,
    "extra_floatie": extra_floatie,
    "extra_banjo": extra_banjo,
    "extra_stick": extra_stick,
    "extra_canteen": extra_canteen,
    "extra_lantern": extra_lantern,
    "extra_rod": extra_rod,
    "extra_beads": extra_beads,
    "extra_lei": extra_lei,
    "extra_camera": extra_camera,
    "extra_binoculars": extra_binoculars,
    "extra_backpack": extra_backpack,
    "extra_bowtie": extra_bowtie,
    "extra_shades": extra_shades,
    "extra_scarf": extra_scarf,
    "extra_goggles": extra_goggles,
    "extra_cape": extra_cape,
}


# --- Vehicles ------------------------------------------------------------------
# Each vehicle's canvas is laid out to match the positions in its script
# (scripts/vehicles/<name>.gd), doubled. "paint" parts are recoloured in game.

CAR_W, CAR_H = 64, 40
CAR_WHEELS = [(14, 33.5), (50, 33.5)]


def car_body(s):
    """A 50s convertible: tail fin at the back, a long hood, round fenders."""
    body = s.rect(1, 20, 63.5, 33.5, r=5)
    body |= s.poly([(0.5, 27), (1, 17.5), (3.5, 15.5), (13, 19.5), (13, 27)])  # tail fin
    body |= s.ellipse(51, 25.5, 12.5, 6.5) | s.ellipse(14, 26, 11, 6.5)  # fenders
    return body & s.above(34)


def car_side(s):
    """Where decals may go: the car's side, minus the wheel arches."""
    side = car_body(s) & ~s.ellipse(14, 33.5, 8.6, 8.6) & ~s.ellipse(50, 33.5, 8.6, 8.6)
    return side & ~s.below(31.5) & ~s.above(22.5)


def wheel(sp, cx, cy, angle, r=6.5, whitewall=True):
    s = sp.s
    sp.fill(s.circle(cx, cy, r), "rubber", radius=2)
    if whitewall:
        sp.put(s.circle(cx, cy, r - 1.6) & ~s.circle(cx, cy, r - 2.8), RAMPS["white"][3])
    sp.fill(s.circle(cx, cy, r * 0.45), "steel", radius=2, bias=0.15)
    for a in (angle, angle + math.pi / 2):
        dx, dy = math.cos(a) * r * 0.42, math.sin(a) * r * 0.42
        sp.put(s.line([(cx - dx, cy - dy), (cx + dx, cy + dy)]) & s.circle(cx, cy, r * 0.45), RAMPS["steel"][1])
    sp.px([(int(cx), int(cy))], RAMPS["steel"][4])


def car_back():
    """The seat behind the pilot."""
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    sp.fill(s.rect(3, 9.5, 12, 24, r=3), "cream", mode="vcyl")
    sp.put(s.rect(6.5, 11, 7.3, 22), RAMPS["cream"][1])
    return sp


def car(spoke_angle):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    body = car_body(s)
    sp.fill(body, "paint", mode="hcyl", radius=6)
    for cx, cy in CAR_WHEELS:
        sp.fill(s.ellipse(cx, cy, 8.6, 8.6) & body, "rubber", mode="flat", outline=False)
    # Chrome: the trim spear along the side, door handle, bumpers.
    sp.put(s.line([(3, 23.5), (57, 23.5)]) & body, RAMPS["steel"][3])
    sp.put(s.line([(3, 24.5), (57, 24.5)]) & body, RAMPS["steel"][1])
    sp.put(s.line([(30, 21), (30, 31)]) & body, PAINT[1], paint=True)
    sp.fill(s.rect(33, 21.6, 36.5, 22.6, r=0.5), "steel", mode="flat", bias=0.3, outline=False)
    sp.fill(s.rect(55, 28, 64, 31.5, r=1.5), "steel", mode="hcyl", bias=0.15)
    sp.fill(s.rect(0, 28, 7, 31.5, r=1.5), "steel", mode="hcyl", bias=0.15)
    # Lights.
    sp.fill(s.circle(60.5, 23.5, 2.4), "steel", radius=1.5, bias=0.2)
    sp.fill(s.circle(60.8, 23.4, 1.5), "gold", radius=1, bias=0.4, outline=False)
    sp.fill(s.rect(0.5, 18, 2.5, 22.5, r=0.8), "red", mode="vcyl", bias=0.2)
    # Steering wheel and windscreen (leaning back, in a chrome frame).
    sp.fill(s.ellipse(35.5, 16.5, 1.3, 3.4), "rubber", mode="flat")
    sp.put(s.line([(36, 19), (38.5, 21)]), RAMPS["rubber"][2])
    frame = s.poly([(42, 20.5), (38, 8), (40.5, 8), (44.5, 20.5)])
    sp.fill(frame, "glass", mode="vcyl", outline=False)
    sp.put(edge(frame), RAMPS["steel"][2])
    sp.put(s.line([(41.5, 18), (39.8, 11)]), WHITE)
    for cx, cy in CAR_WHEELS:
        wheel(sp, cx, cy, spoke_angle)
    return sp


def decal(kind):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    side = car_side(s)
    if kind == "stripes":
        sp.put(side & s.rect(0, 26.5, 64, 28), RAMPS["white"][3])
        sp.put(side & s.rect(0, 29, 64, 30.5), RAMPS["white"][3])
    elif kind == "number":
        sp.fill(s.circle(25, 26, 4.6), "white", radius=2)
        digit = [(23, 24), (24, 24), (25, 24), (26, 24), (26, 25), (25, 26), (25, 27), (24, 28), (24, 29)]
        sp.px(digit, OUTLINE)
    elif kind == "flames":
        flames = s.poly([(62, 22), (50, 22), (46, 24), (38, 23), (43, 26), (34, 27), (42, 28.5), (37, 31),
                         (50, 30), (62, 30)]) & side
        sp.fill(flames, "orange", mode="flat")
        inner = s.poly([(62, 24), (52, 24), (46, 26), (51, 27), (44, 29), (62, 28.5)]) & side
        sp.fill(inner, "gold", mode="flat", outline=False)
    elif kind == "wave":
        crest = s.empty()
        for x in range(30, 62, 8):
            crest |= s.circle(x, 28, 3.2) & ~s.circle(x + 1.6, 26.8, 2.2)
        sp.fill((crest | s.rect(28, 28.5, 64, 30.5)) & side, "white", mode="flat")
        sp.put(s.rect(28, 29.5, 64, 30.5) & side, RAMPS["cyan"][3])
    elif kind == "star":
        points = [(25 + (4.8 if i % 2 == 0 else 2.0) * math.cos(-math.pi / 2 + i * math.pi / 5),
                   26 + (4.8 if i % 2 == 0 else 2.0) * math.sin(-math.pi / 2 + i * math.pi / 5)) for i in range(10)]
        sp.fill(s.poly(points), "white", radius=2)
    elif kind == "paddle":
        wheel_shape = s.circle(25, 26, 4.8) & ~s.circle(25, 26, 3.6)
        for i in range(4):
            a = i * math.pi / 4
            wheel_shape |= s.line([(25 - 4.2 * math.cos(a), 26 - 4.2 * math.sin(a)),
                                   (25 + 4.2 * math.cos(a), 26 + 4.2 * math.sin(a))])
        sp.fill(wheel_shape & side, "white", mode="flat")
        sp.fill(s.circle(25, 26, 1.3), "red", mode="flat", outline=False)
    elif kind == "notes":
        notes = s.ellipse(22, 29, 1.8, 1.3) | s.ellipse(29, 28, 1.8, 1.3) | s.rect(23, 22, 24, 29) | \
            s.rect(30, 21, 31, 28) | s.poly([(23, 22), (31, 21), (31, 22.8), (23, 23.8)]) | \
            s.ellipse(38, 27, 1.8, 1.3) | s.rect(39, 21.5, 40, 27) | s.poly([(40, 21.5), (42.5, 24), (40, 23.5)])
        sp.fill(notes & side, "white", mode="flat")
    elif kind == "fleur":
        fleur = s.poly([(25, 20.5), (27, 24), (25, 28.5), (23, 24)]) | \
            s.poly([(24, 27.5), (19.5, 22.5), (18.8, 25), (20.5, 27.8)]) | \
            s.poly([(26, 27.5), (30.5, 22.5), (31.2, 25), (29.5, 27.8)]) | s.rect(21.5, 27, 28.5, 28.6) | \
            s.poly([(23.5, 28.6), (26.5, 28.6), (25, 31.5)])
        sp.fill(fleur & side, "gold", mode="flat")
    elif kind == "lobster":
        body = s.ellipse(27, 26.5, 5.5, 2) | s.poly([(21.5, 26.5), (18.5, 24.5), (18.5, 28.5)])
        claws = s.circle(34, 23.5, 1.8) | s.circle(34, 29.5, 1.8) | s.line([(31, 25.5), (33, 24)]) | \
            s.line([(31, 27.5), (33, 29)])
        sp.fill((body | claws) & side, "red", mode="flat")
        sp.put(s.rect(24, 25, 25, 28) | s.rect(27, 25, 28, 28), RAMPS["red"][1])
    elif kind == "leaf":
        points = []
        for i in range(10):
            a = -math.pi / 2 + i * math.pi / 5
            r = 5.2 if i % 2 == 0 else 2.6
            points.append((25 + r * math.cos(a), 25.5 + r * math.sin(a)))
        sp.fill((s.poly(points) | s.line([(25, 27), (25, 31)])) & side, "orange", mode="flat")
        sp.put(s.line([(25, 22), (25, 29)]) & side, RAMPS["orange"][1])
    elif kind == "bison":
        bison = s.ellipse(26, 26.5, 6, 3) | s.circle(21.5, 24.8, 3.2) | s.ellipse(19, 27, 2.2, 2) | \
            s.rect(22, 28, 23.3, 31) | s.rect(29, 28, 30.3, 31) | s.poly([(18, 23), (17.2, 21.5), (19, 22.5)])
        sp.fill(bison & side, "brown", mode="flat")
        sp.put(s.circle(21.5, 24.2, 2.4) & side, RAMPS["brown"][1])
    elif kind == "stickers":
        # Luggage-label stickers from the trips: a red oval, a blue shield,
        # a gold star and a green tag, each with a white border.
        sp.fill(s.ellipse(17, 25, 3.6, 2.6) & side, "white", mode="flat")
        sp.fill(s.ellipse(17, 25, 2.6, 1.7) & side, "red", mode="flat", outline=False)
        shield = s.poly([(22.5, 22), (27.5, 22), (27.5, 25.5), (25, 28), (22.5, 25.5)])
        sp.fill(shield & side, "white", mode="flat")
        sp.fill(s.poly([(23.4, 22.8), (26.6, 22.8), (26.6, 25.2), (25, 26.8), (23.4, 25.2)]) & side, "blue",
                mode="flat", outline=False)
        star = [(32 + (3.2 if i % 2 == 0 else 1.4) * math.cos(-math.pi / 2 + i * math.pi / 5),
                 25.5 + (3.2 if i % 2 == 0 else 1.4) * math.sin(-math.pi / 2 + i * math.pi / 5)) for i in range(10)]
        sp.fill(s.poly(star) & side, "gold", mode="flat")
        sp.fill(s.rect(36.5, 23, 41.5, 27.5, r=0.8) & side, "white", mode="flat")
        sp.fill(s.rect(37.3, 23.8, 40.7, 26.7) & side, "green", mode="flat", outline=False)
    elif kind == "compass":
        ring = s.circle(25, 26, 4.8) & ~s.circle(25, 26, 4)
        star = s.poly([(25, 20.6), (26, 25), (30.4, 26), (26, 27), (25, 31.4), (24, 27), (19.6, 26), (24, 25)])
        sp.fill((ring | star) & side, "white", mode="flat")
        sp.put(s.poly([(25, 20.6), (26, 25), (24, 25)]) & side, RAMPS["red"][2])
    elif kind == "flamingo":
        sp.fill((s.ellipse(27, 25.5, 4.2, 2.6) | s.poly([(23, 25), (21.5, 20), (22.5, 20), (24.5, 25)])) & side, "pink",
                mode="flat")
        sp.fill(s.circle(22, 19.5, 1.5) & side, "pink", mode="flat")
        sp.put(s.poly([(21, 19.4), (19, 20.8), (20.6, 21)]) & side, RAMPS["black"][2])
        sp.put((s.line([(27, 28), (27, 32)], 0.6) | s.line([(28.5, 28), (30, 30.5), (28.5, 32)], 0.6)) & side,
               RAMPS["pink"][1])
    elif kind == "palm":
        sp.fill(s.line([(26, 32), (27, 26), (29, 21)], 2.0) & side, "wood", mode="flat")
        fronds = s.empty()
        for a in (-2.7, -2.0, -1.2, -0.4, 0.3):
            tip = (29 + 7 * math.cos(a), 21 + 5 * math.sin(a) + 2.5)
            fronds |= s.line([(29, 21), ((29 + tip[0]) / 2, min(21, tip[1]) - 1.5), tip], 1.8)
        sp.fill(fronds & side, "leaf", mode="flat")
    elif kind == "sunset":
        sun = s.circle(30, 29, 6) & s.above(29)
        sp.fill(sun & side, "orange", mode="flat")
        for y in (24.5, 26.5, 28):
            sp.put(sun & s.rect(0, y, 64, y + 0.6) & side, RAMPS["pink"][2])
        sp.put(s.rect(22, 29, 38, 29.8) & side, RAMPS["orange"][1])
    elif kind == "guitar":
        body = s.circle(24, 27, 3.3) | s.circle(28, 27, 2.5)
        sp.fill(body & side, "gold", mode="flat")
        sp.put(s.circle(25.5, 27, 1) & side, RAMPS["brown"][0])
        sp.fill(s.rect(30, 26.4, 40, 27.6) & side, "wood", mode="flat")
        sp.fill(s.rect(39.5, 25.6, 42, 28.4, r=0.5) & side, "wood", mode="flat")
    elif kind == "firefly":
        for x, y in [(22, 25), (28, 28.5), (35, 24.5), (41, 28), (47, 25.5)]:
            sp.put(s.circle(x, y, 1.9) & side, RAMPS["gold"][4], alpha=0.45)
            sp.put(s.circle(x, y, 0.9) & side, "f4ff9a")
    elif kind == "dogwood":
        for cx in (26, 38):
            for dx, dy in [(0, -2.2), (2.2, 0), (0, 2.2), (-2.2, 0)]:
                petal = s.ellipse(cx + dx, 27 + dy, 1.6, 1.6)
                sp.fill(petal & side, "white", mode="flat")
                sp.put(s.circle(cx + dx * 1.45, 27 + dy * 1.45, 0.6) & side, RAMPS["pink"][2])
            sp.put(s.circle(cx, 27, 0.9) & side, RAMPS["gold"][3])
    elif kind == "lighthouse":
        tower = s.poly([(30, 31), (31.5, 22), (34.5, 22), (36, 31)])
        sp.fill(tower & side, "white", mode="flat")
        sp.put(tower & (s.rect(0, 24.5, 64, 26) | s.rect(0, 28, 64, 29.5)) & side, RAMPS["red"][2])
        sp.fill(s.rect(31, 19.5, 35, 22) & side, "gold", mode="flat")
        sp.put(s.poly([(30.5, 19.5), (33, 17.5), (35.5, 19.5)]) & side, RAMPS["red"][1])
        sp.put(s.poly([(35, 20), (44, 18), (44, 22.5)]) & side, RAMPS["gold"][4], alpha=0.6)
    elif kind == "whale":
        whale = s.ellipse(30, 28, 7, 2.6) | s.poly([(23.5, 27.5), (19, 24.5), (20.5, 27.5), (18.5, 30), (23.5, 29)])
        sp.fill(whale & side, "navy", mode="flat", bias=0.2)
        sp.put(s.ellipse(31, 29.6, 5.5, 1) & side, RAMPS["steel"][3])
        sp.put(s.line([(35, 25.4), (34, 22.5)], 0.5) | s.line([(35, 25.4), (36.8, 22.8)], 0.5), RAMPS["cyan"][3])
        sp.px([(35, 27)], OUTLINE)
    elif kind == "anchor":
        anchor = s.rect(29.5, 21.5, 30.8, 31) | s.rect(26.5, 23, 33.8, 24.2)
        anchor |= s.circle(30.15, 20.8, 1.4) & ~s.circle(30.15, 20.8, 0.6)
        anchor |= (s.circle(30.15, 27.3, 4) & ~s.circle(30.15, 27.3, 2.8)) & s.below(27.3)
        anchor |= s.poly([(25, 27), (27.5, 26.5), (26.4, 28.6)]) | s.poly([(35.3, 27), (32.8, 26.5), (33.9, 28.6)])
        sp.fill(anchor & side, "navy", mode="flat", bias=0.2)
    elif kind == "arch":
        rock = (s.ellipse(34, 30, 9, 8) & ~s.ellipse(34, 31, 5.5, 5.5)) & s.above(31.2)
        rock |= s.rect(24, 28, 27.5, 31.2) | s.rect(40.5, 28, 44, 31.2)
        sp.fill(rock & side, "orange", mode="flat")
        sp.put(s.rect(22, 30.4, 46, 31.2) & side, RAMPS["orange"][1])
    elif kind == "lizard":
        lizard = s.ellipse(32, 27, 6, 1.6) | s.circle(38.5, 26.6, 1.7) | s.line([(26.5, 27), (21, 25.5), (19, 27)], 1)
        for x, d in ((29.5, 1), (35, 1)):
            lizard |= s.line([(x, 27), (x - 1, 24.5)], 0.8) | s.line([(x, 27), (x + d, 29.5)], 0.8)
        sp.fill(lizard & side, "green", mode="flat", bias=0.15)
        sp.px([(39, 26)], OUTLINE)
        sp.px([(31, 27), (34, 27)], RAMPS["gold"][3])
    elif kind == "milkyway":
        band = s.poly([(12, 31), (20, 26), (36, 23), (56, 23), (56, 25.5), (38, 26), (22, 29), (14, 31)]) & side
        sp.fill(band, "purple", mode="flat", bias=0.15)
        for x, y in [(15, 25), (22, 23), (27, 27), (31, 24), (40, 24), (45, 28), (50, 24), (54, 29), (36, 30), (18, 29)]:
            sp.px([(x, y)], RAMPS["white"][4] if (x + y) % 3 else RAMPS["gold"][4])
    elif kind == "columbine":
        for i in range(5):
            a = -math.pi / 2 + i * 2 * math.pi / 5
            petal = s.ellipse(30 + 3 * math.cos(a), 26.5 + 3 * math.sin(a), 1.8, 1.8)
            sp.fill(petal & side, "blue", mode="flat", bias=0.25)
        sp.fill(s.circle(30, 26.5, 1.8) & side, "white", mode="flat", outline=False)
        sp.put(s.circle(30, 26.5, 0.7) & side, RAMPS["gold"][3])
        sp.put(s.line([(30, 30), (31, 31.5)], 0.5) & side, RAMPS["leaf"][2])
    elif kind == "elk":
        elk = s.ellipse(32, 27.5, 5, 2.3) | s.rect(28, 28, 29, 31) | s.rect(35, 28, 36, 31) | s.rect(30, 28, 31, 31)
        elk |= s.poly([(36, 26.5), (38.5, 23.5), (40, 24), (38, 27.5)]) | s.ellipse(39.3, 24, 1.5, 1)
        for d in (-1, 1):
            elk |= s.line([(38.5, 23), (37 + d, 19.5), (35 + d * 1.5, 18.5)], 0.5)
            elk |= s.line([(37.6 + d * 0.3, 21), (39.5 + d * 0.5, 20)], 0.5)
        sp.fill(elk & side, "brown", mode="flat", bias=0.1)
        sp.put(s.ellipse(29, 27, 1.3, 1.5) & side, RAMPS["cream"][2])
    elif kind == "aspen":
        for cx, cy, ramp in ((27, 26, "gold"), (33, 27.5, "gold"), (38.5, 25.5, "orange")):
            leaf = s.circle(cx, cy, 2.4) | s.poly([(cx - 2.3, cy - 0.3), (cx, cy - 3.8), (cx + 2.3, cy - 0.3)])
            sp.fill(leaf & side, ramp, mode="flat", bias=0.2)
            sp.put(s.line([(cx, cy - 2.6), (cx, cy + 3.5)], 0.4) & side, RAMPS["brown"][2])
    elif kind == "orca":
        orca = s.ellipse(33, 27, 7, 2.6) | s.poly([(25, 26), (27, 25), (24.5, 23.5), (23.5, 25), (24, 27), (23.5, 29.5), (26, 28)])
        orca |= s.poly([(33, 24.8), (34, 20.5), (35.5, 25)])
        sp.fill(orca & side, "black", mode="flat", bias=0.15)
        sp.put(s.ellipse(37.5, 26, 1.4, 0.7) & side, RAMPS["white"][4])
        sp.put(s.ellipse(33, 28.6, 4, 0.9) & side, RAMPS["white"][3])
    elif kind == "volcano":
        cone = s.poly([(26, 31), (32, 23.5), (35, 23.5), (42, 31)]) & side
        sp.fill(cone, "steel", mode="flat", bias=-0.1)
        sp.put(s.poly([(30.4, 25.5), (32, 23.5), (35, 23.5), (37, 26), (35, 25), (33.5, 26.2), (32, 25)]) & side, RAMPS["white"][4])
        for k, (x, y, r) in enumerate(((33.5, 21, 1.6), (35.5, 19, 1.9), (34, 16.8, 1.5))):
            sp.fill(s.circle(x, y, r) & side, "steel", mode="flat", bias=0.25 - k * 0.05, outline=False)
    elif kind == "salmon":
        fish = s.ellipse(33, 27, 6, 2.2) | s.poly([(27.5, 27), (24.5, 24.5), (25.5, 27), (24.5, 29.5)])
        sp.fill(fish & side, "red", mode="flat", bias=0.05)
        sp.put(s.ellipse(33, 28.2, 4.5, 0.8) & side, RAMPS["pink"][3])
        sp.put(s.poly([(36, 25.3), (39, 26.6), (36, 27)]) & side, RAMPS["leaf"][2])
        sp.px([(37, 26)], OUTLINE)
    elif kind == "bat":
        for k, (x, y, w) in enumerate(((32, 25, 4.5), (39, 22.5, 3), (26, 22, 2.6), (44, 26.5, 2.2), (36, 29, 2))):
            wing = s.poly([(x - w, y - 0.6 * w), (x - w * 0.45, y + 0.1 * w), (x, y - 0.25 * w),
                           (x + w * 0.45, y + 0.1 * w), (x + w, y - 0.6 * w), (x + w * 0.6, y + 0.45 * w),
                           (x, y + 0.35 * w), (x - w * 0.6, y + 0.45 * w)])
            sp.fill(wing & side, "black", mode="flat", bias=0.1 + 0.05 * k)
        sp.fill(s.circle(46, 19.5, 2.6) & side & ~s.circle(47.2, 18.8, 2.2), "gold", mode="flat", bias=0.2, outline=False)
    elif kind == "longhorn":
        face = s.poly([(31, 24), (35, 24), (34.4, 30), (33, 31.5), (31.6, 30)])
        horns = s.line([(31.2, 24.6), (27, 24.2), (24.5, 22.3), (23.5, 20.8)], 0.8) \
            | s.line([(34.8, 24.6), (39, 24.2), (41.5, 22.3), (42.5, 20.8)], 0.8)
        sp.fill(horns & side, "cream", mode="flat", bias=0.1)
        sp.fill(face & side, "orange", mode="flat", bias=-0.15)
        sp.put(s.rect(31.5, 26, 34.5, 27.2) & face & side, RAMPS["white"][3])
        sp.px([(32, 26), (34, 26)], OUTLINE)
    elif kind == "roadrunner":
        bird = s.ellipse(32, 27, 4.5, 1.8) | s.poly([(28, 26.5), (22, 24.5), (22.5, 26), (28, 28)]) \
            | s.circle(36.8, 24.5, 1.6) | s.poly([(36, 25.5), (35, 27.5), (34, 26.5)])
        crest = s.poly([(36, 23.2), (35, 20.8), (37.2, 22.8), (37.4, 21), (38, 23.2)])
        sp.fill((bird | crest) & side, "brown", mode="flat", bias=0.1)
        sp.put(s.poly([(38.2, 24.2), (42, 24.8), (38.2, 25.3)]) & side, RAMPS["black"][2])
        sp.px([(37, 24)], RAMPS["red"][3])
        for a, b in (((31, 28.5), (29, 31.5)), ((33, 28.5), (34.5, 31.5))):
            sp.put(s.line([a, b], 0.4) & side, RAMPS["steel"][2])
        sp.put(s.line([(18, 27), (21, 27)], 0.35) & side, RAMPS["white"][3])
        sp.put(s.line([(17, 29), (20.5, 29)], 0.35) & side, RAMPS["white"][3])
    elif kind == "cherry":
        for x, y in ((30, 28.2), (35.5, 28.8)):
            sp.fill(s.circle(x, y, 2.3) & side, "red", mode="flat", bias=0.1)
            sp.px([(round(x - 0.8), round(y - 1))], RAMPS["white"][3])
        stems = s.line([(30.3, 26), (33.5, 21.5)], 0.35) | s.line([(35.5, 26.6), (33.5, 21.5)], 0.35)
        sp.put(stems & side, RAMPS["leaf"][1])
        sp.fill(s.ellipse(36.2, 21.8, 2.6, 1.2) & side, "leaf", mode="flat", bias=0.1)
    elif kind == "bridge":
        # Two towers, the main cable swooping between them, and the deck,
        # low on the door under the chrome trim.
        towers = s.rect(28, 24.4, 29.8, 31) | s.rect(41, 24.4, 42.8, 31)
        deck = s.rect(17, 29, 59, 30.4)
        cables = s.line([(17, 28.6), (28.9, 24.8)], 0.55) | s.line([(28.9, 24.8), (32, 26.8), (35.4, 27.6), (38.8, 26.8), (41.9, 24.8)], 0.55) \
            | s.line([(41.9, 24.8), (59, 28.6)], 0.55)
        sp.fill((towers | deck | cables) & side, "white", mode="flat", bias=0.1)
    elif kind == "pony":
        # A Pony Express rider at full gallop, low over the horse's neck.
        horse = s.ellipse(34, 26.5, 6, 2.6) | s.poly([(38.5, 25), (42.5, 22.2), (44.2, 23.2), (41, 27)])
        legs = s.line([(29.5, 27.5), (26.8, 30.8)], 0.55) | s.line([(31, 28), (30.2, 31.2)], 0.55) \
            | s.line([(37.5, 28), (40.5, 30.4)], 0.55) | s.line([(38.5, 27.6), (42, 28.4)], 0.55)
        tail = s.line([(28.2, 25.8), (25.5, 24.8)], 0.6)
        rider = s.ellipse(35, 23, 1.7, 1.2) | s.circle(37.2, 21.6, 1.1)
        sp.fill((horse | legs | tail) & side, "brown", mode="flat", bias=-0.05)
        sp.fill(rider & side, "black", mode="flat", bias=0.05)
    elif kind == "chimney":
        # Chimney Rock: a cone of a hill with the tall thin spire on top.
        rock = s.poly([(24, 31.5), (31, 27), (33.6, 26.5), (34, 20.5), (35, 19.5), (36, 20.5), (36.4, 26.5), (39, 27), (46, 31.5)])
        sp.fill(rock & side, "cream", mode="flat", bias=-0.1)
        sp.put(s.line([(34.6, 21), (34.8, 26)], 0.3) & side, RAMPS["cream"][1])
    elif kind == "geyser":
        # A geyser going up: a white plume rising from a little mound.
        plume = s.poly([(34, 30), (33, 24), (31.5, 19), (33.5, 16), (36, 17.5), (38.5, 16), (40.5, 19.5), (38.5, 24), (38, 30)])
        sp.fill(plume & side, "white", mode="flat", bias=0.1)
        sp.fill(s.ellipse(36, 30.8, 5, 1.3) & side, "cream", mode="flat", bias=-0.1, outline=False)
    elif kind == "liveoak":
        # A spreading live oak hung with Spanish moss.
        crown = s.ellipse(36, 24.5, 9, 3.2) | s.ellipse(30, 25.8, 4.5, 2.4) | s.ellipse(42, 25.8, 4.5, 2.4)
        trunk = s.rect(35, 26.5, 37, 31) | s.line([(36, 27.5), (31, 26)], 0.5) | s.line([(36, 27.5), (41, 26)], 0.5)
        sp.fill(trunk & side, "wood", mode="flat", bias=0.1)
        sp.fill(crown & side, "green", mode="flat", bias=-0.1)
        moss = s.empty()
        for x in (28.5, 31.5, 34.5, 38.5, 41.5, 44):
            moss |= s.line([(x, 27), (x + 0.3, 29.5)], 0.35)
        sp.put(moss & side, "a7b39a")
    elif kind == "turtle":
        # A loggerhead sea turtle paddling along.
        shell = s.ellipse(35, 26.5, 5.2, 3.6)
        flippers = s.poly([(32, 24), (29, 21.5), (31.5, 24.8)]) | s.poly([(38, 24), (41.5, 21.8), (39, 25)]) \
            | s.poly([(32, 29), (29.5, 31), (33, 29.8)]) | s.poly([(38, 29), (41, 30.8), (37.5, 29.8)])
        head = s.circle(41, 26.5, 1.7)
        sp.fill((flippers | head) & side, "green", mode="flat", bias=0.1)
        sp.fill(shell & side, "brown", mode="flat", bias=0.05)
        sp.put(s.line([(31, 26.5), (39, 26.5)], 0.3) & shell & side, RAMPS["brown"][1])
    elif kind == "kite":
        # A diamond kite flying high over the dunes, its tail in bows.
        kite = s.poly([(38, 21), (41.5, 24.5), (38, 29), (34.5, 24.5)])
        sp.fill(kite & side, "red", mode="flat", bias=0.05)
        sp.fill(s.poly([(38, 21), (41.5, 24.5), (38, 24.5)]) & side, "gold", mode="flat", outline=False)
        tail = s.line([(38, 29), (35.5, 30.5), (32, 30), (29, 31)], 0.35)
        sp.put(tail & side, RAMPS["white"][3])
        sp.px([(35, 30), (31, 30), (29, 31)], RAMPS["blue"][3])
    elif kind == "lh":
        # The highway's marker: red, white and blue bands with a blue L.
        band = s.rect(31, 21.5, 41, 30.5)
        sp.fill(band & s.above(24.5) & side, "red", mode="flat", bias=0.05)
        sp.fill(band & s.below(24.5) & s.above(27.5) & side, "white", mode="flat", bias=0.05, outline=False)
        sp.fill(band & s.below(27.5) & side, "blue", mode="flat", bias=0.05, outline=False)
        sp.put((s.rect(34.5, 24.8, 35.6, 27.2) | s.rect(34.5, 26.3, 37.6, 27.2)) & side, RAMPS["blue"][2])
    elif kind == "corn":
        # An ear of corn, husks peeled back.
        ear = s.ellipse(36, 25.5, 2.6, 5.2)
        husk = s.poly([(36, 31), (31.5, 24.5), (34, 28)]) | s.poly([(36, 31), (40.5, 24.5), (38, 28)])
        sp.fill(ear & side, "gold", mode="flat", bias=0.15)
        for y in (22.5, 24.5, 26.5, 28.5):
            sp.put(s.line([(34, y), (38, y)], 0.25) & ear & side, RAMPS["gold"][2])
        sp.fill(husk & side, "leaf", mode="flat", bias=0.05)
    elif kind == "beehive":
        # A coiled straw beehive with a bee buzzing by.
        hive = s.ellipse(35, 27, 5, 4.6) & s.above(30.5)
        sp.fill(hive & side, "gold", mode="flat", bias=0.05)
        for y in (24.5, 26.5, 28.5):
            sp.put(s.line([(30, y), (40, y)], 0.3) & hive & side, RAMPS["gold"][1])
        sp.fill(s.circle(35, 29.4, 0.9) & side, "black", mode="flat", outline=False)
        sp.fill(s.ellipse(41.8, 22.8, 1.3, 0.9) & side, "gold", mode="flat")
        sp.px([(42, 23)], OUTLINE)
    elif kind == "milepost":
        # The Mile 0 post: a white cairn-like post with a black number plate.
        post = s.rect(33, 20.5, 39, 31, r=0.6)
        sp.fill(post & side, "white", mode="flat", bias=0.05)
        sp.fill(s.rect(32, 19.5, 40, 21.5, r=0.4) & side, "red", mode="flat", outline=False)
        sp.fill(s.rect(34, 23, 38, 27) & side, "black", mode="flat", outline=False)
        sp.px([(35, 24), (36, 24), (35, 25), (36, 25), (35, 26), (36, 26)], RAMPS["white"][3])
    elif kind == "aurora":
        # Curtains of northern lights, green fading to violet at the top.
        for i, x in enumerate(range(24, 50, 3)):
            top = 20 + 2.2 * math.sin(i * 0.9)
            sp.put(s.rect(x, top, x + 2, top + 3) & side, RAMPS["purple"][3], alpha=0.8)
            sp.put(s.rect(x, top + 3, x + 2, top + 8 + 1.5 * math.cos(i * 1.3)) & side, RAMPS["green"][3], alpha=0.9)
        for x, y in ((27, 22), (41, 21), (47, 24)):
            sp.px([(x, y)], RAMPS["white"][3])
    elif kind == "gecko":
        # A green gecko climbing up the door, toes spread.
        body = s.ellipse(36, 26, 1.7, 3.6) | s.circle(36, 21.8, 1.6)
        tail = s.line([(36, 29.2), (35, 31), (33, 31.4), (32, 30.4)], 0.8)
        legs = s.empty()
        for (x0, y0, x1, y1) in ((35, 24, 32.4, 22.6), (37, 24, 39.6, 22.6), (35, 28, 32.6, 29.4), (37, 28, 39.4, 29.4)):
            legs |= s.line([(x0, y0), (x1, y1)], 0.55) | s.circle(x1, y1, 0.75)
        sp.fill((body | tail | legs) & side, "green", mode="flat", bias=0.15)
        for x, y in ((36, 25), (35, 27), (37, 27)):
            sp.px([(x, y)], RAMPS["gold"][3])
        sp.px([(35, 21), (37, 21)], OUTLINE)
    elif kind == "plumeria":
        # Three plumeria blossoms: five white petals round a yellow heart.
        for cx, cy, r in ((30, 26.5, 2.6), (36.5, 24.5, 3), (42, 27, 2.4)):
            petals = s.empty()
            for k in range(5):
                a = -math.pi / 2 + k * 2 * math.pi / 5 + cx * 0.1
                petals |= s.ellipse(cx + math.cos(a) * r * 0.62, cy + math.sin(a) * r * 0.62, r * 0.55, r * 0.55)
            sp.fill(petals & side, "white", mode="flat", bias=0.05)
            sp.fill(s.circle(cx, cy, r * 0.42) & side, "gold", mode="flat", outline=False, bias=0.1)
        sp.fill(s.ellipse(33.5, 29.6, 2.8, 1.1) & side, "leaf", mode="flat", bias=0.05)
    elif kind == "rainbow":
        # A rainbow arching over a little waterfall.
        for i, c in enumerate(("red", "orange", "gold", "green", "blue", "purple")):
            r = 9 - i * 0.9
            arc = s.circle(36, 31, r) & ~s.circle(36, 31, r - 0.9) & s.above(31)
            sp.put(arc & side, RAMPS[c][3])
        sp.fill(s.rect(35, 24, 37, 31) & side, "cyan", mode="flat", bias=0.2, outline=False)
        sp.put(s.ellipse(36, 31, 3, 0.8) & side, RAMPS["white"][3])
    elif kind == "mapleleaf":
        # A red maple leaf: eleven points, and a short stem.
        cx, cy = 36, 25.5
        leaf = s.poly([(cx, cy - 6), (cx + 1.4, cy - 3.2), (cx + 3, cy - 4.2), (cx + 2.6, cy - 0.8), (cx + 5.6, cy - 2.4),
                       (cx + 4.8, cy - 0.6), (cx + 6, cy + 0.2), (cx + 3.2, cy + 2.6), (cx + 3.6, cy + 3.8), (cx + 0.4, cy + 3.2),
                       (cx + 0.4, cy + 4), (cx - 0.4, cy + 4), (cx - 0.4, cy + 3.2), (cx - 3.6, cy + 3.8), (cx - 3.2, cy + 2.6),
                       (cx - 6, cy + 0.2), (cx - 4.8, cy - 0.6), (cx - 5.6, cy - 2.4), (cx - 2.6, cy - 0.8), (cx - 3, cy - 4.2),
                       (cx - 1.4, cy - 3.2)])
        sp.fill(leaf & side, "red", mode="flat", bias=0.1)
        sp.put(s.rect(cx - 0.4, cy + 3.2, cx + 0.4, cy + 6.5) & side, RAMPS["red"][1])
    elif kind == "pretzel":
        # A big brown pretzel, its two loops crossed over, with salt on top.
        knot = (s.circle(32.8, 24.8, 3.4) & ~s.circle(32.8, 24.8, 2.0)) | (s.circle(39.2, 24.8, 3.4) & ~s.circle(39.2, 24.8, 2.0)) \
            | s.line([(33, 28.6), (39.4, 22.6)], 1.3) | s.line([(39, 28.6), (32.6, 22.6)], 1.3) \
            | (s.ellipse(36, 27.5, 6.5, 3.4) & ~s.ellipse(36, 27.2, 5.0, 2.3) & s.below(27.5))
        sp.fill(knot & side, "wood", mode="flat", bias=0.15)
        sp.px([(31, 23), (34, 22), (38, 22), (41, 24), (36, 29)], RAMPS["white"][4])
    elif kind == "castle":
        # A white fairy-tale castle: towers with pointed blue roofs.
        walls = s.rect(30, 27, 43, 31) | s.rect(33.5, 24, 36.5, 27) | s.rect(39, 25, 41.2, 27) | s.rect(30, 25.5, 31.8, 27)
        sp.fill(walls & side, "white", mode="flat", bias=0.05)
        roofs = s.poly([(33, 24.3), (35, 20.8), (37, 24.3)]) | s.poly([(38.6, 25.3), (40.1, 22.3), (41.6, 25.3)]) \
            | s.poly([(29.6, 25.8), (30.9, 23.4), (32.2, 25.8)])
        sp.fill(roofs & side, "blue", mode="flat", bias=0.0)
        for x in (32.5, 35.5, 39.5):
            sp.put(s.rect(x, 28.4, x + 0.8, 29.8) & side, RAMPS["blue"][1])
    elif kind == "edelweiss":
        # An edelweiss: a star of woolly white petals round a yellow heart.
        petals = s.empty()
        for i in range(8):
            a = i * math.pi / 4
            petals |= s.ellipse(36 + 3.1 * math.cos(a), 25.5 + 3.1 * math.sin(a), 1.6, 1.6)
        sp.fill(petals & side, "white", mode="flat", bias=0.1)
        sp.fill(s.circle(36, 25.5, 1.7) & side, "gold", mode="flat", bias=0.1)
        sp.put(s.line([(36, 28.5), (36.6, 31)], 0.5) & side, RAMPS["green"][2])
    elif kind == "visa":
        # A round blue entry stamp, tilted, with a ring and a plane in the middle.
        ring = s.circle(36, 25.5, 5.2) & ~s.circle(36, 25.5, 4.2)
        sp.put(ring & side, RAMPS["blue"][2])
        sp.put(s.circle(36, 25.5, 3.2) & ~s.circle(36, 25.5, 2.6) & side, RAMPS["blue"][2])
        sp.put((s.line([(34, 26.8), (38.2, 24.2)], 0.6) | s.line([(35.4, 24.4), (36.8, 26.6)], 0.5)) & side, RAMPS["blue"][2])
        for x in (29.5, 42.5):
            sp.put(s.rect(x - 0.4, 24.6, x + 0.4, 26.4) & side, RAMPS["blue"][2])
    elif kind == "glacier":
        # A glacier tongue spilling down between two dark peaks.
        rock = s.poly([(27, 31), (32, 20), (36, 25), (40, 19.5), (46, 31)])
        sp.fill(rock & side, "steel", mode="flat", bias=-0.35)
        ice = s.poly([(32, 20), (34.6, 23.2), (36, 25), (38, 22), (40, 19.5), (39, 25), (37.6, 31), (33.2, 31), (34, 25)])
        sp.fill(ice & side, "cyan", mode="flat", bias=0.25)
        for y in (24, 26.6, 29):
            sp.put(s.line([(34.4, y), (38.6, y - 0.6)], 0.3) & ice & side, RAMPS["blue"][3], alpha=0.8)
        sp.put((s.poly([(32, 20), (33.6, 22.2), (31, 23)]) | s.poly([(40, 19.5), (41.6, 22.4), (39.4, 22)])) & side, RAMPS["white"][4])
    elif kind == "thermometer":
        # The big roadside thermometer: a tall white column, red to the top.
        col = s.rect(34.6, 18.5, 37.8, 30, r=1.4)
        sp.fill(col & side, "white", mode="flat", bias=0.05)
        sp.fill(s.rect(35.6, 21, 36.8, 29, r=0.5) & side, "red", mode="flat", bias=0.15, outline=False)
        sp.fill(s.circle(36.2, 29.6, 2.1) & side, "red", radius=1, bias=0.15)
        for y in (22, 24, 26):
            sp.put(s.rect(38.2, y, 39.6, y + 0.5) & side, RAMPS["black"][2])
    elif kind == "halfdome":
        # Half Dome: the sheer cut face on the left, the round back on the right.
        dome = s.poly([(30.5, 31), (31.2, 20), (32.6, 18.2), (37, 18), (41, 20.5), (44, 25), (45.5, 31)])
        sp.fill(dome & side, "steel", mode="flat", bias=0.15)
        sp.put(s.rect(30, 18, 33.6, 31) & dome & side, RAMPS["steel"][1])
        sp.put(s.rect(27, 29.5, 47, 31) & side, RAMPS["green"][2])
    elif kind == "northpole":
        # A candy-striped North Pole with a gold ball on top.
        pole = s.rect(35, 20.5, 37.4, 31)
        sp.fill(pole & side, "white", mode="flat", bias=0.05)
        for y in (21.5, 24.5, 27.5):
            sp.put(s.poly([(35, y + 1.5), (37.4, y), (37.4, y + 1.2), (35, y + 2.7)]) & side, RAMPS["red"][2])
        sp.fill(s.circle(36.2, 19.6, 1.6) & side, "gold", radius=1, bias=0.2)
    elif kind == "goat":
        # A mountain goat on a ledge: shaggy and white, with little black horns.
        body = s.ellipse(35, 26, 4.6, 2.6) | s.poly([(38.5, 24.5), (41.5, 22.5), (42.5, 24), (40, 27)])
        legs = s.rect(31.5, 27, 32.5, 30.5) | s.rect(33.5, 27, 34.5, 30.5) | s.rect(36.5, 27, 37.5, 30.5) | s.rect(38.5, 27, 39.5, 30.5)
        sp.fill((body | legs) & side, "white", mode="flat", bias=0.05)
        sp.put(s.line([(41, 22.6), (40.4, 20.8)], 0.35) & side, RAMPS["black"][1])
    elif kind == "teton":
        # Three jagged peaks, the tallest in the middle, snow on their tops.
        peaks = s.poly([(24, 31), (29, 24), (31, 25), (35, 18.5), (37, 21), (38.5, 20), (42, 25), (44, 24), (48, 31)])
        sp.fill(peaks & side, "steel", mode="flat", bias=-0.05)
        sp.fill(s.poly([(33.2, 21.5), (35, 18.5), (37, 21), (36, 22.5), (35, 21.5), (34, 22.8)]) & side, "white", mode="flat", outline=False)
    elif kind == "wagonwheel":
        ring = s.circle(36, 26.5, 4.6) & ~s.circle(36, 26.5, 3.6)
        spokes = s.rect(-2, -2, -1, -1)
        for i in range(6):
            a = i * math.pi / 6
            dx, dy = math.cos(a) * 3.8, math.sin(a) * 3.8
            spokes |= s.line([(36 - dx, 26.5 - dy), (36 + dx, 26.5 + dy)], 0.35)
        sp.fill((ring | spokes | s.circle(36, 26.5, 1.1)) & side, "wood", mode="flat", bias=0.1)
    elif kind == "moose":
        body = s.ellipse(33.5, 26, 5.5, 2.7) | s.poly([(37, 23.5), (39.5, 22.8), (40.2, 26), (37.5, 27)])
        head = s.poly([(39.5, 23), (43.5, 24.3), (44, 26.2), (41.5, 26.4), (39.5, 25.6)])
        legs = s.rect(29.5, 27.5, 30.6, 31.5) | s.rect(31.8, 27.5, 32.9, 31.5) | s.rect(35, 27.5, 36.1, 31.5) | s.rect(37.4, 27.5, 38.5, 31.5)
        antlers = s.ellipse(39.4, 20.6, 2.6, 1.1) | s.line([(40, 22.8), (39.4, 21.2)], 0.4)
        sp.fill((body | head | legs) & side, "brown", mode="flat", bias=-0.05)
        sp.fill(antlers & side, "cream", mode="flat", bias=0.05)
        sp.px([(42, 24)], OUTLINE)
    elif kind == "mountain":
        peaks = s.poly([(30, 31), (38, 22.5), (42, 26.5), (48, 21), (58, 31)]) & side
        sp.fill(peaks, "white", mode="flat")
        sp.put(s.poly([(30, 31), (38, 25), (42, 28.5), (48, 24), (58, 31)]) & side, RAMPS["steel"][2])
    return sp


# The skateboard sits under the pilot's shoes: scripts/vehicles/skateboard.gd.
SKATE_W, SKATE_H = 56, 12
SKATE_WHEELS = [(12, 8.8), (44, 8.8)]


def skateboard(spin):
    sp = Sprite(SKATE_W, SKATE_H)
    s = sp.s
    # Trucks, then the deck with kicked-up tails, then the wheels.
    for cx, _ in SKATE_WHEELS:
        sp.fill(s.poly([(cx - 4, 6), (cx + 4, 6), (cx + 1.5, 9), (cx - 1.5, 9)]), "steel", mode="hcyl")
    deck = s.line([(1, 1.5), (5, 5.5), (51, 5.5), (55, 1.5)], width=3)
    sp.fill(deck, "paint", mode="hcyl", radius=1.5)
    sp.put(s.line([(2, 0.5), (5.5, 4.2), (50.5, 4.2), (54, 0.5)]) & deck, RAMPS["rubber"][2])
    for cx, cy in SKATE_WHEELS:
        sp.fill(s.circle(cx, cy, 2.8), "gold", radius=1.5, bias=0.2)
        sp.fill(s.circle(cx, cy, 1.1), "steel", mode="flat", outline=False, bias=0.2)
        mark = (int(cx) + (1 if spin else -1), int(cy) - (1 if spin else 0))
        sp.px([mark], RAMPS["gold"][1])
    return sp


# The bicycle: the pilot stands on the pedals with a hand on the grip
# (scripts/vehicles/bike.gd). "back" is behind the pilot, "front" in front.
BIKE_W, BIKE_H = 68, 36
BIKE_WHEELS = [(12, 25), (54, 25)]
BIKE_CRANK = (33, 24)


def bike_wheel(sp, cx, cy, angle):
    s = sp.s
    r = 10
    sp.fill(s.circle(cx, cy, r) & ~s.circle(cx, cy, r - 2.2), "rubber", mode="flat")
    sp.put(s.circle(cx, cy, r - 2.2) & ~s.circle(cx, cy, r - 3.2), RAMPS["steel"][3])
    for i in range(3):
        a = angle + i * math.pi / 3
        dx, dy = math.cos(a) * (r - 3), math.sin(a) * (r - 3)
        sp.put(s.line([(cx - dx, cy - dy), (cx + dx, cy + dy)]), RAMPS["steel"][2])
    sp.fill(s.circle(cx, cy, 1.8), "steel", radius=1)


def bike_back(angle):
    sp = Sprite(BIKE_W, BIKE_H)
    s = sp.s
    for cx, cy in BIKE_WHEELS:
        bike_wheel(sp, cx, cy, angle)
    bx, by = BIKE_CRANK
    # Handlebar and saddle, then the frame over them.
    sp.fill(s.line([(47, 13), (46, 10), (42, 11), (39, 16)], width=2), "steel", mode="flat")
    sp.fill(s.circle(45, 8.2, 1.8), "gold", radius=1, bias=0.2)
    sp.fill(s.line([(29, 16), (28, 14)], width=2), "steel", mode="flat")
    sp.fill(s.ellipse(27, 13.5, 4.5, 1.8), "brown", bias=0.1)
    frame = s.empty()
    for a, b in [((12, 25), (bx, by)), ((12, 25), (29, 16)), ((bx, by), (29, 16)), ((29, 16), (47, 14)),
                 ((bx, by), (48, 16)), ((47, 13), (49, 17)), ((49, 17), (54, 25))]:
        frame |= s.line([a, b], width=2.4)
    sp.fill(frame, "paint", mode="flat")
    sp.fill(s.circle(bx, by, 3.2), "steel", radius=1.5)
    sp.px([(bx, by)], RAMPS["steel"][1])
    return sp


def bike_front(pedal):
    """The near crank and pedal, and the grip the pilot's hand holds."""
    sp = Sprite(BIKE_W, BIKE_H)
    s = sp.s
    bx, by = BIKE_CRANK
    end = (37, 25.5) if pedal == 0 else (32, 27.5)
    sp.fill(s.line([(bx, by), end], width=2), "steel", mode="flat")
    sp.fill(s.rect(end[0] - 2.5, end[1] - 0.5, end[0] + 2.5, end[1] + 1.5, r=0.5), "black", mode="flat")
    sp.fill(s.rect(37.5, 15.5, 40.5, 19.5, r=1), "rubber", mode="vcyl")
    return sp


# The surfboard: the pilot stands on it, riding a wave
# (scripts/vehicles/surfboard.gd draws the water and the curl).
SURF_W, SURF_H = 64, 14


def surfboard():
    sp = Sprite(SURF_W, SURF_H)
    s = sp.s
    # The fin under the tail (mostly under the water), then the board: a flat
    # deck with the nose rocking up at the front, round rails, two stripes
    # across near the nose, a black traction pad on the tail and its leash
    # plug.
    sp.fill(s.poly([(5, 5), (12, 5.5), (8, 13), (6, 12)]), "rubber", mode="flat")
    board = s.poly([(0.6, 3.6), (3, 2), (12, 1.5), (40, 1.4), (52, 1.6), (58, 1.0), (62, 0.2), (63.8, 0.4),
                    (63, 2), (58, 4.4), (48, 6.4), (30, 7), (10, 7), (3, 6.4), (0.4, 5)])
    sp.fill(board, "paint", mode="hcyl", radius=2, bias=0.1)
    # The rail: the lower edge in shadow, a bright line along the deck.
    sp.put(board & ~edge(board) & s.halfplane(0, 5.4, 64, 4.6), PAINT[1], paint=True)
    sp.put(board & ~edge(board) & s.rect(2, 2, 57, 2.8), PAINT[4], paint=True)
    for x0, w in ((44, 2), (47.5, 1)):
        sp.put(board & ~edge(board) & s.rect(x0, 0, x0 + w, 8), RAMPS["white"][3])
    pad = board & ~edge(board) & s.rect(1.5, 2.5, 10.5, 3.6)
    sp.put(pad, RAMPS["rubber"][3])
    sp.px([(3, 3), (6, 3), (9, 3)], RAMPS["rubber"][2])
    sp.px([(2, 4)], RAMPS["steel"][3])
    return sp


BOAT_W, BOAT_H = 64, 44


def boat_back():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    sp.fill(s.poly([(22, 6), (22, 24), (6, 24)]), "white", radius=4, bias=-0.1)
    sp.fill(s.poly([(27, 3), (27, 25), (47, 25), (40, 14)]), "white", radius=6)
    sp.fill(s.poly([(27, 17), (27, 20), (45, 20), (43, 17)]) & s.poly([(27, 3), (27, 25), (47, 25), (40, 14)]),
            "red", mode="flat", outline=False)
    sp.fill(s.rect(23.5, 1, 26.5, 29), "wood", mode="vcyl")
    sp.fill(s.poly([(26, 0), (34, 2), (26, 4.5)]), "red", mode="flat")
    sp.fill(s.rect(17, 24.5, 46, 26.5, r=1), "wood", mode="hcyl")
    return sp


def boat_front():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    hull = s.poly([(0, 27), (57, 27), (64, 21), (61, 33), (53, 42.5), (9, 42.5), (2, 36)])
    sp.fill(hull, "paint", radius=6)
    sp.fill(hull & s.rect(0, 33, 64, 35), "white", mode="hcyl", outline_against=s.empty())
    sp.fill(hull & s.below(38.5), "paint", mode="flat", bias=-0.6, outline=False)
    sp.put(hull & s.rect(0, 38, 64, 39), PAINT[1], paint=True)
    sp.fill(s.poly([(0, 26), (57, 26), (64, 20), (64, 23), (58, 29), (0, 29)]), "wood", mode="hcyl")
    for cx in (14, 24):
        sp.fill(s.circle(cx, 31, 2.3), "steel", radius=1)
        sp.fill(s.circle(cx, 31, 1.2), "glass", outline=False)
    return sp


# The airboat (Gulf Coast): a flat hull, a raised seat and a big caged fan
# at the stern, its blades turning. Shares the sailboat's little sea.
def airboat_back(turn):
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    cx, cy, r = 13, 17, 12
    # Rudders behind the fan.
    for x in (2.5, 5):
        sp.fill(s.rect(x, 10, x + 1.6, 30), "steel", mode="vcyl")
    cage = s.circle(cx, cy, r) & ~s.circle(cx, cy, r - 1.4)
    blades = s.empty()
    for k in range(2):
        a = turn * math.pi / 3 + k * math.pi
        tip = (cx + math.cos(a) * (r - 2.5), cy + math.sin(a) * (r - 2.5))
        side = (math.cos(a + math.pi / 2) * 1.8, math.sin(a + math.pi / 2) * 1.8)
        blades |= s.poly([(cx, cy), (tip[0] + side[0], tip[1] + side[1]), (tip[0] - side[0], tip[1] - side[1])])
    sp.fill(blades, "wood", mode="flat", texture=0.2, seed=turn)
    sp.fill(s.circle(cx, cy, 2.2), "steel", radius=2)
    sp.fill(cage, "steel", mode="flat")
    for k in range(6):
        a = k * math.pi / 3
        sp.put(s.line([(cx, cy), (cx + math.cos(a) * (r - 0.7), cy + math.sin(a) * (r - 0.7))], 0.5), RAMPS["steel"][3],
               alpha=0.7)
    # The engine block and the seat on its stand.
    sp.fill(s.rect(18, 20, 28, 31, r=1.5), "steel", mode="vcyl")
    sp.fill(s.rect(30, 20, 46, 23, r=1), "paint", mode="hcyl")
    sp.fill(s.rect(36, 23, 39, 34), "steel", mode="vcyl")
    return sp


def airboat_front():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    hull = s.poly([(0, 33), (60, 33), (64, 30), (62, 37), (57, 41.5), (3, 41.5), (0, 38)])
    sp.fill(hull, "paint", radius=4)
    sp.fill(hull & s.rect(0, 36.5, 64, 38), "white", mode="hcyl", outline_against=s.empty())
    sp.fill(s.rect(0, 32, 61, 34.2, r=0.8), "steel", mode="hcyl")
    return sp


# The lobster boat (New England coast): a high white bow, a wheelhouse
# forward, and lobster traps and a buoy stacked on the open deck at the
# stern. Shares the sailboat's little sea.
def lobsterboat_back():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    # A whip antenna and a radar dome on the wheelhouse roof.
    sp.put(s.line([(44, 10), (46, 0.5)], 0.5), RAMPS["steel"][2])
    sp.fill(s.rect(36, 8.5, 42, 11, r=1), "white", mode="hcyl")
    house = s.poly([(30, 12), (50, 12), (54, 27), (30, 27)])
    sp.fill(house, "white", mode="vcyl")
    sp.fill(s.rect(27, 10.5, 52, 12.8, r=0.6), "white", mode="hcyl", bias=0.1)
    sp.fill(s.poly([(48, 14.5), (50.8, 14.5), (53, 22), (48, 22)]), "glass", mode="flat")
    sp.fill(s.rect(36.5, 14.5, 45, 20.5, r=0.6), "glass", mode="flat")
    # Traps stacked at the stern: green wire boxes with a darker mesh.
    for x, y in ((2, 19), (10.5, 19), (5.5, 11.5)):
        trap = s.rect(x, y, x + 8, y + 7.5, r=0.6)
        sp.fill(trap, "leaf", mode="flat", bias=0.05)
        for k in range(1, 4):
            sp.put(trap & s.rect(x + k * 2, y, x + k * 2 + 0.5, y + 7.5), RAMPS["leaf"][1])
        sp.put(trap & s.rect(x, y + 3.5, x + 8, y + 4.1), RAMPS["leaf"][1])
    sp.put(s.line([(14, 13), (18.5, 17.5)], 0.5), RAMPS["cream"][1])
    buoy = s.ellipse(19.5, 20.5, 2.2, 3.4)
    sp.fill(buoy, "gold", radius=2)
    sp.put(buoy & s.rect(0, 20, 40, 21.4), RAMPS["red"][2])
    sp.fill(s.rect(19, 16, 20, 17.4), "wood", mode="flat")
    return sp


def lobsterboat_front():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    hull = s.poly([(0, 28), (50, 28), (63.5, 21.5), (61.5, 31), (54, 42.5), (7, 42.5), (1.5, 37)])
    sp.fill(hull, "paint", radius=6)
    sp.fill(hull & s.rect(0, 37.5, 64, 39), "white", mode="hcyl", outline_against=s.empty())
    sp.fill(hull & s.below(39), "red", mode="flat", bias=-0.3, outline=False)
    sp.fill(s.poly([(0, 27), (50, 27), (63.5, 20.5), (64, 23), (51, 29.6), (0, 29.6)]), "white", mode="hcyl")
    return sp


# The outrigger canoe (Road to Hana): a long slim hull with a curled-up bow
# piece, a float (the ama) on the near side tied on with two curved booms,
# a lei on the bow and the buddy paddling. The paddle sweeps through four
# frames. Shares the sailboat's little sea.
def outrigger_back():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    # The far boom ends, peeking over the hull's far gunwale.
    for x in (17, 43):
        sp.fill(s.rect(x - 0.8, 27, x + 0.8, 30), "wood", mode="vcyl")
    return sp


def outrigger_front(stroke):
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    # The hull: long and low, with the bow piece curling up at the front.
    hull = s.poly([(1, 29.5), (52, 29.5), (58, 27.5), (63, 21), (64, 22.5), (61, 30), (55, 37.5),
                   (8, 37.5), (2.5, 34)])
    sp.fill(hull, "paint", radius=5)
    sp.fill(hull & s.below(35), "paint", mode="flat", bias=-0.6, outline=False)
    sp.fill(s.poly([(0, 28.5), (52, 28.5), (58, 26.5), (62.5, 20.5), (64, 21.5), (59, 29), (53, 31), (0, 31)]),
            "wood", mode="hcyl")
    # A lei draped over the bow: little pink, red and gold flowers.
    for k, (x, y) in enumerate(((53.5, 30.5), (55.5, 31.8), (57.5, 32.0), (59.2, 30.9), (60.3, 29.0))):
        sp.fill(s.circle(x, y, 1.05), ("pink", "red", "gold")[k % 3], radius=1)
    # The ama, a slim float on the near side, and the curved booms that hold it.
    ama = s.poly([(4, 35.5), (52, 35.5), (57, 34), (55, 38), (8, 38.5), (3, 37.5)])
    sp.fill(ama, "wood", radius=3, texture=0.15, seed=7)
    for x in (17, 43):
        sp.fill(s.line([(x, 29.5), (x + 1.5, 32.5), (x + 2.2, 35.8)], 1.6), "wood", mode="flat")
        sp.put(s.line([(x - 0.3, 30.5), (x + 0.9, 33.5)], 0.5), RAMPS["cream"][2])
        # Lashings where the boom meets the hull and the float.
        sp.fill(s.rect(x - 1.1, 30.6, x + 1.4, 31.6), "cream", mode="flat", outline=False)
    # The paddle, its shaft from the buddy's hands to a blade in the water.
    # The stroke goes from a reach forward to a pull back past the hip.
    a = [0.45, 0.05, -0.4, 0.15][stroke]
    top = (30 - math.sin(a) * 4, 17 if stroke < 3 else 15)
    length = 23 if stroke < 3 else 19  # lifted clear of the water on the way back
    tip = (top[0] + math.sin(a) * length, top[1] + math.cos(a) * length)
    blade_mid = (top[0] + math.sin(a) * (length - 4), top[1] + math.cos(a) * (length - 4))
    sp.put(s.line([top, blade_mid], 1.2), RAMPS["wood"][1])
    sp.fill(s.line([top, blade_mid], 0.9), "wood", mode="flat", outline=False)
    sp.fill(s.line([blade_mid, tip], 3.0), "wood", mode="flat", bias=0.1)
    sp.fill(s.circle(top[0], top[1] - 0.5, 1.1), "wood", radius=1)
    return sp


# The car ferry (Cascade Volcanoes): a double-ended Puget Sound ferry, white
# decks and green trim, a wheelhouse at each end and a stack in the middle,
# little cars parked on the car deck. Same size and waterline as the sailboat.
def ferry_back():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    # A squat funnel at the stern end, white with a black top and a green band.
    sp.fill(s.poly([(49, 12), (50.5, 4), (57.5, 4), (59, 12)]), "white", mode="vcyl")
    sp.fill(s.rect(50.3, 3, 57.7, 5.2), "black", mode="flat")
    sp.fill(s.rect(50, 7.5, 58, 9), "green", mode="flat", outline=False)
    # The passenger deck: a long white cabin with a row of windows.
    cabin = s.rect(6, 13, 58, 21)
    sp.fill(cabin, "white", mode="vcyl")
    for x in range(9, 56, 4):
        sp.fill(s.rect(x, 15, x + 2.5, 18), "glass", mode="flat", outline=False)
    sp.fill(s.rect(4, 11.5, 60, 13.5, r=0.5), "green", mode="hcyl")
    # A wheelhouse at each end (the stern one under the funnel).
    for x in (6, 38):
        sp.fill(s.rect(x, 7, x + 8, 12), "white", mode="vcyl")
        sp.fill(s.rect(x + 1, 8.5, x + 7, 10.5), "glass", mode="flat", outline=False)
        sp.fill(s.rect(x - 0.5, 6, x + 8.5, 7.5, r=0.4), "green", mode="hcyl")
    # The open car deck under it, with little cars parked nose to tail.
    sp.fill(s.rect(4, 21, 60, 27), "black", mode="flat", bias=0.15, outline=False)
    for x, ramp in ((7, "red"), (16, "blue"), (25, "gold"), (34, "white"), (43, "leaf"), (52, "steel")):
        sp.fill(s.rect(x, 23, x + 7, 26.5, r=1), ramp, mode="vcyl", bias=0.1)
        sp.fill(s.rect(x + 1.5, 22, x + 5, 23.5, r=0.6), "glass", mode="flat", outline=False)
    return sp


def ferry_front():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    hull = s.poly([(0, 26), (64, 26), (62, 34), (57, 42.5), (7, 42.5), (2, 34)])
    sp.fill(hull, "paint", radius=6)
    sp.fill(hull & s.below(36), "green", mode="flat", bias=-0.1, outline=False)
    sp.fill(s.rect(0, 25, 64, 28, r=0.5), "white", mode="hcyl")
    for x in range(6, 60, 6):
        sp.px([(x, 31), (x + 1, 31)], RAMPS["black"][1])
    return sp

# The river tube (Hill Country and Big Bend): a big black inner tube with the
# pilot sitting down in it, and a cooler (in the paint colour) riding along
# behind in a tube of its own. Same size and waterline as the sailboat.
def tube_back():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    ring = s.ellipse(26, 33, 17, 6.5) & ~s.ellipse(26, 31.5, 9, 2.6)
    sp.fill(ring, "black", mode="hcyl", radius=4, bias=0.25)
    # The shine along the far side of the tube.
    sp.put(s.ellipse(22, 28.4, 7, 0.7), RAMPS["black"][3])
    sp.px([(17, 28), (18, 28)], RAMPS["black"][4])
    # The cooler's tube and the cooler sitting in it: its lid and handle, a
    # white band with a latch, and the rope tying it on.
    sp.fill(s.ellipse(54, 36, 9, 4), "black", mode="hcyl", radius=3, bias=0.2)
    sp.put(s.ellipse(52, 33.2, 5, 0.6), RAMPS["black"][3])
    cooler = s.rect(48, 26.5, 60, 34.5, r=1)
    sp.fill(cooler, "paint", radius=3)
    sp.put(cooler & ~edge(cooler) & s.rect(48, 30, 60, 31), RAMPS["white"][3])
    sp.put(cooler & ~edge(cooler) & s.rect(58, 28, 59, 34), PAINT[1], paint=True)
    sp.fill(s.rect(47.5, 25, 60.5, 28, r=1), "white", mode="hcyl")
    sp.fill(s.rect(53, 28.6, 55, 30.6), "steel", mode="flat")
    sp.put(s.rect(52, 23.6, 56, 24.6) | s.rect(52, 23.6, 53, 25.5) | s.rect(55, 23.6, 56, 25.5), RAMPS["steel"][2])
    sp.put(s.line([(42.5, 33.5), (46, 35.6)], 0.4), RAMPS["wood"][3])
    return sp


def tube_front():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    near = (s.ellipse(26, 33, 17, 6.5) & ~s.ellipse(26, 31.5, 9, 2.6)) & s.below(31.5)
    sp.fill(near, "black", mode="hcyl", radius=4, bias=0.2)
    # A glint along the near side, the moulding seam, and a red repair patch.
    sp.put(s.ellipse(24, 35.2, 9, 0.7) & near & ~edge(near), RAMPS["black"][3])
    sp.px([(17, 35), (18, 35)], RAMPS["black"][4])
    sp.put(s.ellipse(26, 37.6, 15, 0.6) & s.below(37.6) & near & ~edge(near), RAMPS["black"][1])
    patch = s.rect(11.5, 34.5, 14.5, 37, r=0.5)
    sp.fill(patch & near, "red", mode="flat", bias=-0.2)
    # The buddy's boots hanging over the front of the tube.
    for cx in (35.5, 39.2):
        sp.fill(s.ellipse(cx, 31.6, 2, 1.4), "brown", mode="flat", bias=0.1)
    # The valve stem.
    sp.fill(s.rect(36, 34.5, 37.5, 36.2), "steel", mode="flat", outline=False)
    sp.fill(s.ellipse(54, 37.5, 9, 2.6) & s.below(36.5), "black", mode="hcyl", radius=3, bias=0.15)
    return sp


# The lake freighter (the Great Lakes): a long ore boat, its pilothouse right
# up at the bow and its engine house and stack at the stern, a long deck of
# hatch covers between them. Same size and waterline as the sailboat. It
# faces left, like the other boats, so the bow is at x = 0; the stack is
# where the ferry's is, which is where the smoke comes out.
def freighter_back():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    # The stern deckhouse with its rows of portholes, and the stack.
    sp.fill(s.poly([(50, 14), (50.5, 4), (57.5, 4), (58, 14)]), "black", mode="vcyl", bias=0.1)
    sp.fill(s.rect(50.3, 7, 57.7, 9.6), "red", mode="flat", outline=False)
    sp.fill(s.rect(45, 14, 62, 26), "white", mode="vcyl")
    for y in (16.5, 20.5):
        for x in range(47, 61, 3):
            sp.fill(s.rect(x, y, x + 1.6, y + 1.6), "glass", mode="flat", outline=False)
    sp.fill(s.rect(44.5, 13, 62.5, 14.5, r=0.4), "steel", mode="hcyl")
    # The pilothouse up at the bow, tall with a wide band of windows, and its mast.
    sp.put(s.line([(7.5, 11), (7.5, 3)], 0.45), RAMPS["steel"][2])
    sp.fill(s.rect(2, 12, 15, 26), "white", mode="vcyl")
    sp.fill(s.rect(3, 13.6, 14, 16.6), "glass", mode="flat", outline=False)
    sp.fill(s.rect(1.5, 11, 15.5, 12.6, r=0.4), "steel", mode="hcyl")
    # The long deck of hatch covers.
    sp.fill(s.rect(15, 23.6, 45, 26), "rust", mode="flat", bias=-0.1, outline=False)
    for x in (16.5, 21.1, 25.7, 30.3, 34.9, 39.5):
        sp.fill(s.rect(x, 22.6, x + 3.4, 25.2, r=0.4), "steel", mode="hcyl", bias=0.05)
    return sp


def freighter_front():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    hull = s.poly([(0, 25), (64, 25), (63.5, 34), (62, 42.5), (5, 42.5), (2.2, 38), (0.6, 31)])
    sp.fill(hull, "paint", radius=4)
    # Red below the waterline, a white rail along the deck, and the anchor at the bow.
    sp.fill(hull & s.below(39.2), "red", mode="flat", bias=-0.15, outline=False)
    sp.fill(s.rect(0, 24.6, 64, 26.6, r=0.4), "white", mode="hcyl")
    sp.fill(s.circle(6, 29.5, 1.3), "black", mode="flat", outline=False)
    sp.put(s.rect(5.4, 30.2, 6.6, 32.6), RAMPS["black"][1])
    return sp


# The covered wagon (the Pioneer Trail): a wooden box on big spoked wheels
# under a white canvas top on hoops, pulled by an ox in a yoke. Same size and
# ground line as the car; the box takes the paint. Two frames: the wheels
# turn and the ox takes a step.
def wagon_back():
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The canvas bonnet, puckered at each end, over the box.
    top = s.poly([(1.5, 24), (0.5, 15), (3, 9), (8, 6.5), (16, 5.5), (24, 6.5), (29.5, 9), (32.5, 15), (32, 24)])
    sp.fill(top, "cream", mode="vcyl", bias=0.15)
    for x in (9, 16.5, 24):
        sp.put(s.line([(x, 6.6), (x + (x - 16.5) * 0.12, 23.5)], 0.45) & top, RAMPS["cream"][1])
    sp.put(edge(top) & s.below(14) & s.rect(0, 0, 4, 40), RAMPS["cream"][0])
    return sp


def spoked_wheel(sp, cx, cy, r, angle):
    s = sp.s
    rim = s.circle(cx, cy, r) & ~s.circle(cx, cy, r - 1.2)
    spokes = s.rect(-2, -2, -1, -1)
    for i in range(6):
        a = angle + i * math.pi / 6
        dx, dy = math.cos(a) * (r - 0.6), math.sin(a) * (r - 0.6)
        spokes |= s.line([(cx - dx, cy - dy), (cx + dx, cy + dy)], 0.4)
    sp.fill(spokes, "wood", mode="flat", bias=-0.05)
    sp.fill(rim, "wood", mode="flat", bias=-0.15)
    sp.put(s.circle(cx, cy, r) & ~s.circle(cx, cy, r - 0.5), RAMPS["black"][1])
    sp.fill(s.circle(cx, cy, 1.3), "black", mode="flat", bias=0.2)


def wagon(step):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    turn = step * math.pi / 12
    # The tongue out to the yoke, and the box with its plank lines.
    sp.fill(s.line([(32, 29.5), (47.5, 26.5)], 0.7), "wood", mode="flat", bias=-0.1)
    box = s.poly([(1, 21.5), (34, 21.5), (34, 30), (2.5, 30)])
    sp.fill(box, "paint", mode="hcyl", radius=3)
    for y in (24.4, 27.2):
        sp.put(s.line([(1.8, y), (33.5, y)], 0.3) & box, PAINT[1], paint=True)
    sp.fill(s.rect(14, 21.5, 15.4, 30), "wood", mode="flat", bias=-0.1, outline=False)
    spoked_wheel(sp, 9, 32, 8, turn)
    spoked_wheel(sp, 28.5, 34, 6, turn * 1.3)
    # The lantern hanging off the front hoop.
    sp.fill(s.line([(33.2, 15), (36.5, 17.5), (37.5, 20)], 0.35), "black", mode="flat", outline=False)
    sp.fill(s.rect(36.4, 20.5, 38.6, 24, r=0.5), "gold", mode="vcyl", bias=0.3)
    # The ox: a big brown body, its legs plodding, head low with short horns, and the yoke over its neck.
    near = (0, 1.5) if step % 2 == 0 else (1.5, 0)
    legs = s.rect(-2, -2, -1, -1)
    for x, lift in ((47, near[0]), (50, near[1]), (57, near[1]), (60, near[0])):
        legs |= s.rect(x - 0.9, 29, x + 0.9, 39.6 - lift)
    sp.fill(legs, "brown", mode="flat", bias=-0.2)
    body = s.ellipse(53.5, 26.5, 8.5, 5.2)
    sp.fill(body, "brown", mode="vcyl", bias=0.05)
    sp.fill(s.ellipse(52, 30, 3.5, 1.6) & body, "cream", mode="flat", bias=-0.05, outline=False)
    head = s.poly([(59, 22.5), (63.5, 25.5), (63.5, 29), (61, 29.5), (59, 27)])
    sp.fill(head, "brown", mode="flat", bias=0.1)
    sp.px([(61, 25)], OUTLINE)
    sp.fill(s.line([(59.6, 22.8), (60.5, 20.2), (62, 19.6)], 0.5), "cream", mode="flat", outline=False)
    sp.fill(s.line([(46.5, 20.5), (47.5, 27.5)], 0.9) | s.rect(44.5, 20, 50, 21.6, r=0.6), "wood", mode="flat", bias=0.1)
    sp.fill(s.line([(44.5, 26.8), (43.5, 25)], 0.3), "black", mode="flat", outline=False)
    sp.put(s.line([(45.5, 26.5), (51, 26)], 0.25), RAMPS["black"][1])
    return sp


# The dog sled (Alaska Highway): a wooden sled on long runners, the buddy in
# the basket, the handlebar behind, and two huskies out front in harness,
# running in four frames. Same size and seat as the wagon.
def dogsled_back():
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The handlebar, curving up behind the basket.
    bow = s.line([(2.5, 36), (1.5, 26), (2.5, 19), (5, 17.5)], 0.9)
    sp.fill(bow, "wood", mode="flat", bias=0.05)
    sp.fill(s.line([(4.5, 17.6), (7, 18.2)], 1.0), "black", mode="flat", bias=0.2)
    return sp


def husky(sp, cx, step, lead):
    """A sled husky running, facing right, its legs in step `step` of 4."""
    s = sp.s
    a = step * 2 * math.pi / 4 + (math.pi if lead else 0)
    bob = -round(abs(math.sin(a)) * 2) / 2
    top, foot = 31.5 + bob, 39.6
    reach, reach2 = 2.2 * math.cos(a), 2.2 * math.cos(a - 1.2)
    far = s.line([(cx + 3, top), (cx + 4 + reach, foot)], 1.4) | s.line([(cx - 3.5, top), (cx - 4.5 - reach, foot)], 1.4)
    near = s.line([(cx + 4, top), (cx + 4.5 + reach2 * 0.6, foot)], 1.4) | s.line([(cx - 2.5, top), (cx - 3.5 - reach2 * 0.6, foot)], 1.4)
    sp.fill(far, "steel", mode="flat", bias=-0.3)
    tail = s.line([(cx - 5, 28.5 + bob), (cx - 7, 25.5 + bob), (cx - 5.5, 24 + bob), (cx - 4, 25.5 + bob)], 1.3)
    sp.fill(tail, "steel", mode="vcyl", bias=0.1)
    sp.put(s.circle(cx - 5.5, 24.2 + bob, 0.8) & tail, RAMPS["white"][3])
    body = s.ellipse(cx, 29.5 + bob, 6, 2.8)
    sp.fill(body, "steel", mode="vcyl", bias=0.05, texture=0.15, seed=520 + step)
    sp.put(s.ellipse(cx + 0.5, 31.6 + bob, 4.5, 1) & body, RAMPS["white"][3])
    sp.put(s.ellipse(cx - 1, 27.4 + bob, 3.5, 1) & body & ~edge(body), RAMPS["steel"][1])
    sp.fill(near, "steel", mode="flat", bias=0.0)
    # The harness: a red band round the chest and back.
    sp.put(s.line([(cx + 2.5, 27.2 + bob), (cx + 3.2, 32 + bob)], 0.7) & body, RAMPS["red"][2])
    sp.put(s.line([(cx - 4, 27.2 + bob), (cx + 2.5, 27.2 + bob)], 0.45) & body, RAMPS["red"][2])
    hx, hy = cx + 6.5, 26.5 + bob
    for ex in (hx - 1.6, hx + 0.4):
        sp.fill(s.poly([(ex - 1, hy - 1.5), (ex + 0.2, hy - 4.5), (ex + 1.2, hy - 1.5)]), "steel", mode="flat", bias=-0.1)
    head = s.circle(hx, hy, 2.4) | s.ellipse(hx + 2.4, hy + 0.9, 1.8, 1.1)
    sp.fill(head, "steel", mode="dome", bias=0.1)
    sp.put(head & s.below(hy + 0.2) & ~edge(head), RAMPS["white"][3])
    sp.put(s.rect(hx - 0.3, hy - 2, hx + 0.5, hy) & head & ~edge(head), RAMPS["white"][3])
    sp.px([(int(hx + 1), int(hy - 1))], RAMPS["blue"][3])
    sp.px([(int(hx + 4), int(hy + 0.5))], OUTLINE)


def dogsled(step):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The gangline out to the dogs.
    sp.put(s.line([(30, 31), (38, 29.5), (50, 29.5)], 0.35), RAMPS["black"][2])
    husky(sp, 52, step, True)
    husky(sp, 39, step, False)
    # The runners, curling up at the front, and the brush bow.
    runners = s.line([(0, 38.5), (27, 38.5), (31, 37), (32.5, 34.5)], 0.9)
    sp.fill(runners, "wood", mode="flat", bias=-0.15)
    sp.fill(s.line([(28, 36.5), (31.5, 33), (31.5, 30)], 0.7), "wood", mode="flat", bias=-0.05)
    for x in (4, 14, 24):
        sp.fill(s.rect(x, 33, x + 1.2, 38.5), "wood", mode="flat", bias=-0.1)
    # The basket: painted sides with a rail along the top.
    basket = s.poly([(2, 24), (30, 24), (29, 33), (3, 33)])
    sp.fill(basket, "paint", mode="hcyl", radius=3)
    for y in (27, 30):
        sp.put(s.line([(2.5, y), (29.5, y)], 0.3) & basket, PAINT[1], paint=True)
    sp.fill(s.rect(1.5, 23, 30.5, 24.6, r=0.6), "wood", mode="hcyl", bias=0.05)
    return sp


# The paddle steamer (Great River Road): a white cabin with two tall
# stacks behind the pilot, and a red paddle wheel turning at the stern.
# Same size and waterline as the sailboat, so it shares its little sea.
def steamer_back():
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    for x in (23, 29.5):
        sp.fill(s.rect(x, 2, x + 4, 15), "black", mode="vcyl")
        sp.fill(s.rect(x - 1, 0.5, x + 5, 3, r=0.5), "gold", mode="hcyl", bias=0.2)
    sp.fill(s.rect(9, 7.5, 20, 13.5, r=1), "white", mode="vcyl")
    sp.fill(s.rect(8, 6, 21, 8, r=0.5), "red", mode="hcyl")
    sp.fill(s.rect(11, 9.5, 18, 11.5), "glass", mode="flat", outline=False)
    cabin = s.rect(6, 15, 40, 27)
    sp.fill(cabin, "white", mode="vcyl")
    sp.fill(s.rect(4, 13, 42, 15.5, r=0.5), "red", mode="hcyl")
    for x in range(9, 38, 5):
        sp.fill(s.rect(x, 17.5, x + 2.5, 21.5), "glass", mode="flat", outline=False)
    sp.put(cabin & s.rect(6, 23.5, 40, 24.3), RAMPS["white"][1])
    for x in range(7, 40, 3):
        sp.put(s.line([(x, 24), (x, 26.5)]), RAMPS["white"][1])
    return sp


def steamer_front(turn):
    sp = Sprite(BOAT_W, BOAT_H)
    s = sp.s
    # The stern wheel: a red rim with paddles, turning a third of a gap a frame.
    cx, cy, r = 8, 31, 7.5
    sp.fill(s.circle(cx, cy, r) & ~s.circle(cx, cy, r - 2), "red", radius=1)
    for k in range(8):
        a = (k + turn / 3.0) * math.pi / 4
        sp.put(s.line([(cx, cy), (cx + math.cos(a) * (r - 0.5), cy + math.sin(a) * (r - 0.5))], 1.4), RAMPS["wood"][2])
    sp.fill(s.circle(cx, cy, 1.6), "steel", radius=1)
    hull = s.poly([(13, 27), (57, 27), (64, 22), (61, 32), (55, 41), (15, 41), (12, 35)])
    sp.fill(hull, "paint", radius=6)
    sp.fill(hull & s.rect(0, 33, 64, 35), "white", mode="hcyl", outline_against=s.empty())
    sp.fill(hull & s.below(38.5), "paint", mode="flat", bias=-0.6, outline=False)
    sp.fill(s.poly([(12, 26), (57, 26), (64, 20), (64, 23), (58, 29), (12, 29)]), "wood", mode="hcyl")
    return sp


# The off-roader (canyon country): an open-top 4x4 with a roll bar, a spare
# wheel on the back and big knobbly tyres. Same size and seat as the car.
OFFROAD_WHEELS = [(14, 32.5), (50, 32.5)]


def offroad_back():
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    sp.fill(s.rect(4, 10, 11.5, 23, r=2.5), "black", mode="vcyl")
    # The roll bar over the seat.
    bar = s.line([(3.5, 22), (5, 5), (14, 5), (15, 20)], 1.6)
    sp.fill(bar, "black", mode="flat", bias=0.1)
    return sp


def knobbly(sp, cx, cy, turn, r=7.6):
    s = sp.s
    tyre = s.circle(cx, cy, r)
    sp.fill(tyre, "rubber", radius=2)
    for i in range(10):
        a = turn + i * math.pi / 5
        sp.put(s.circle(cx + math.cos(a) * (r - 0.6), cy + math.sin(a) * (r - 0.6), 0.9) & tyre, RAMPS["rubber"][4])
    sp.fill(s.circle(cx, cy, r * 0.48), "steel", radius=2, bias=0.05)
    for i in range(5):
        a = turn + i * 2 * math.pi / 5
        sp.px([(int(cx + math.cos(a) * r * 0.3), int(cy + math.sin(a) * r * 0.3))], RAMPS["steel"][1])
    sp.px([(int(cx), int(cy))], RAMPS["steel"][4])


def offroad(turn):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The spare wheel on the tailgate.
    knobbly(sp, 3.5, 21, turn, r=4.2)
    body = s.rect(3, 17.5, 62, 29, r=1.5) | s.poly([(40, 17.5), (44, 15.5), (62, 15.5), (63, 18), (63, 25), (40, 25)])
    for cx, cy in OFFROAD_WHEELS:
        body &= ~(s.circle(cx, cy, 9.2) & s.above(26.5))
    sp.fill(body, "paint", mode="hcyl", radius=4)
    # Flared arches, a running board and a step under the door.
    for cx, cy in OFFROAD_WHEELS:
        flare = (s.circle(cx, cy, 10.2) & ~s.circle(cx, cy, 8.6)) & s.above(29)
        sp.fill(flare, "black", mode="flat")
    sp.fill(s.rect(23, 28, 41, 30), "black", mode="flat")
    sp.put(s.line([(21, 19.5), (21, 27)]) & body, PAINT[1], paint=True)
    sp.put(s.line([(40, 19.5), (40, 27)]) & body, PAINT[1], paint=True)
    # Grille slots, a round headlight and a bumper.
    for y in (17.5, 19.5, 21.5, 23.5):
        sp.put(s.rect(61.2, y, 63, y + 0.8), RAMPS["black"][2])
    sp.fill(s.circle(58.5, 18.5, 2.2), "steel", radius=1.5, bias=0.2)
    sp.fill(s.circle(58.6, 18.4, 1.3), "gold", radius=1, bias=0.4, outline=False)
    sp.fill(s.rect(56, 26, 64, 29, r=1), "black", mode="hcyl", bias=0.1)
    sp.fill(s.rect(0.5, 25, 6, 28, r=1), "black", mode="hcyl", bias=0.1)
    sp.fill(s.rect(3, 17.8, 4.5, 20.5, r=0.5), "red", mode="vcyl", bias=0.2)
    # Steering wheel and an upright windscreen.
    sp.fill(s.ellipse(35.5, 15, 1.3, 3.2), "rubber", mode="flat")
    sp.put(s.line([(36, 17.5), (38.5, 19)]), RAMPS["rubber"][2])
    frame = s.poly([(40, 17.5), (39, 6), (41.5, 6), (42.5, 17.5)])
    sp.fill(frame, "glass", mode="vcyl", outline=False)
    sp.put(edge(frame), RAMPS["black"][2])
    sp.put(s.line([(40.5, 15), (40, 9)]), WHITE)
    for cx, cy in OFFROAD_WHEELS:
        knobbly(sp, cx, cy, turn)
    return sp


# The dune buggy (Death Valley): a short fibreglass tub on a tube frame, an
# air-cooled engine out in the open at the back, a fat sand tyre behind and
# a skinny one in front, and a roll cage over the seat. Same size and seat
# as the car.
BUGGY_WHEELS = [(13, 31.5, 8.6), (51, 33.0, 7.0)]


def buggy_back():
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    sp.fill(s.rect(5, 11, 12, 24, r=2.5), "black", mode="vcyl")
    cage = s.line([(5, 23), (6.5, 4.5), (16, 4.5), (25, 21)], 1.4)
    sp.fill(cage, "steel", mode="flat", bias=0.15)
    return sp


def sand_tyre(sp, cx, cy, turn, r):
    s = sp.s
    tyre = s.circle(cx, cy, r)
    sp.fill(tyre, "rubber", radius=2)
    for i in range(8):
        a = turn + i * math.pi / 4
        sp.put(s.line([(cx + math.cos(a) * (r - 1.8), cy + math.sin(a) * (r - 1.8)),
                       (cx + math.cos(a) * (r - 0.3), cy + math.sin(a) * (r - 0.3))], 0.9) & tyre, RAMPS["rubber"][4])
    sp.fill(s.circle(cx, cy, r * 0.5), "white", radius=2, bias=0.05)
    sp.fill(s.circle(cx, cy, r * 0.22), "steel", radius=1, bias=0.2)
    sp.px([(int(cx + math.cos(turn) * r * 0.36), int(cy + math.sin(turn) * r * 0.36))], RAMPS["steel"][1])


def buggy(turn):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The engine hanging out the back, with its fan shroud and pipes.
    sp.fill(s.rect(1, 19, 9, 27, r=1.5), "steel", mode="vcyl", bias=0.05)
    for y in (20.5, 22.5, 24.5):
        sp.put(s.line([(2, y), (8, y)], 0.3), RAMPS["steel"][1])
    sp.put(s.line([(1.5, 27.5), (0.5, 30)], 0.6), RAMPS["black"][2])
    # The tub: high behind the seat, dipping low past the door, up over the
    # front wheel to a short snub nose.
    tub = s.poly([(8, 18), (21, 21.5), (34, 21.5), (40, 22), (46, 19), (58, 20.5), (62, 24), (61, 29), (8, 29)])
    for cx, cy, r in BUGGY_WHEELS:
        tub &= ~(s.circle(cx, cy, r + 1.4) & s.above(cy + 2))
    sp.fill(tub, "paint", mode="hcyl", radius=4)
    sp.put(s.line([(42, 22.6), (59, 23.2)], 0.35) & tub, PAINT[4], paint=True)
    # A racing number roundel on the side.
    sp.fill(s.circle(30, 25.4, 2.4), "white", mode="flat", bias=0.1)
    sp.put(s.line([(30, 24), (30, 27)], 0.3), RAMPS["black"][2])
    # The tube frame under the tub, the front bumper bar and twin lamps on top.
    sp.put(s.line([(8, 29.5), (61, 29.5)], 0.6), RAMPS["steel"][2])
    sp.fill(s.rect(59, 28, 64, 30, r=0.8), "steel", mode="hcyl", bias=0.1)
    for x in (52.5, 56.5):
        sp.fill(s.circle(x, 18.2, 1.6), "black", radius=1, bias=0.1)
        sp.fill(s.circle(x + 0.3, 18.1, 0.9), "gold", mode="flat", bias=0.4, outline=False)
    sp.fill(s.rect(8.5, 19.5, 10, 22, r=0.4), "red", mode="vcyl", bias=0.2)
    # A little flag on a whip aerial.
    sp.put(s.line([(3, 19), (2, 2)], 0.3), RAMPS["black"][3])
    sp.fill(s.poly([(2, 2), (7, 3.4), (2.2, 5)]), "orange", mode="flat", bias=0.2)
    # Steering wheel and a low windscreen.
    sp.fill(s.ellipse(34.5, 17, 1.2, 3.0), "rubber", mode="flat")
    sp.put(s.line([(35, 19.5), (38, 21.5)]), RAMPS["rubber"][2])
    frame = s.poly([(39.5, 21.5), (39, 13.5), (41.2, 13.5), (42, 21.5)])
    sp.fill(frame, "glass", mode="vcyl", outline=False)
    sp.put(edge(frame), RAMPS["black"][2])
    for cx, cy, r in BUGGY_WHEELS:
        sand_tyre(sp, cx, cy, turn, r)
    return sp


# The glacier snowcoach (the Icefields Parkway): a tall red coach on huge
# balloon tyres, with a white roof and big windows, like the ones that
# carry visitors up onto the Athabasca Glacier. Taller than the car (64 px,
# with the same wheels' bottom), so the roof clears the buddy's head.
COACH_H = 64
COACH_WHEELS = [(14, 54.5), (50, 54.5)]


def snowcoach_back():
    """The inside: the far side's windows and the seat behind the pilot."""
    sp = Sprite(CAR_W, COACH_H)
    s = sp.s
    sp.fill(s.rect(3, 12, 38, 40), "steel", mode="flat", bias=-0.25, outline=False)
    for x0 in (4, 20):
        pane = s.rect(x0, 15, x0 + 14, 30, r=1.5)
        sp.fill(pane, "glass", mode="vcyl", bias=0.1, outline=False)
        sp.put(s.line([(x0 + 3, 28), (x0 + 9, 17)], 0.5) & pane, WHITE, alpha=0.5)
    sp.fill(s.rect(3, 33.5, 12, 48, r=3), "navy", mode="vcyl")
    return sp


def balloon_tyre(sp, cx, cy, turn, r=9.4):
    s = sp.s
    tyre = s.circle(cx, cy, r)
    sp.fill(tyre, "rubber", radius=3)
    for i in range(12):
        a = turn + i * math.pi / 6
        sp.put(s.line([(cx + math.cos(a) * (r - 2.2), cy + math.sin(a) * (r - 2.2)),
                       (cx + math.cos(a) * (r - 0.4), cy + math.sin(a) * (r - 0.4))], 0.8) & tyre, RAMPS["rubber"][4])
    sp.fill(s.circle(cx, cy, r * 0.42), "white", radius=2, bias=0.05)
    sp.fill(s.circle(cx, cy, r * 0.18), "steel", radius=1, bias=0.1)
    sp.px([(int(cx + math.cos(turn) * r * 0.3), int(cy + math.sin(turn) * r * 0.3))], RAMPS["steel"][1])


def snowcoach(turn):
    sp = Sprite(CAR_W, COACH_H)
    s = sp.s
    # The lower body, cut round the wheels.
    body = s.rect(1.5, 39, 62.5, 52, r=1.5) | s.rect(22, 50, 42, 61, r=1)
    for cx, cy in COACH_WHEELS:
        body &= ~(s.circle(cx, cy, 11) & s.above(52))
    sp.fill(body, "paint", mode="hcyl", radius=4)
    sp.put(s.rect(2.5, 46, 61.5, 47.2) & body, WHITE, alpha=0.85)
    for cx, cy in COACH_WHEELS:
        flare = (s.circle(cx, cy, 11.6) & ~s.circle(cx, cy, 10.2)) & s.above(52)
        sp.fill(flare, "black", mode="flat")
    # The cab in front of the pilot: a raked windscreen over the dashboard.
    cab = s.poly([(37, 39), (37, 12), (54, 12), (62.5, 30), (62.5, 39)])
    sp.fill(cab & ~s.poly([(40, 30), (40, 14.5), (52.5, 14.5), (59.5, 30)]), "paint", mode="hcyl", radius=3)
    glass = s.poly([(40, 30), (40, 14.5), (52.5, 14.5), (59.5, 30)])
    sp.fill(glass, "glass", mode="vcyl", outline=False, bias=0.1)
    sp.put(edge(glass), RAMPS["black"][2])
    sp.put(s.line([(46, 28), (50, 17)], 0.6) & glass, WHITE, alpha=0.6)
    sp.fill(s.ellipse(35.5, 32, 1.3, 3.2), "rubber", mode="flat")
    # The rear pillar, and the roof with a stripe and a rack.
    sp.fill(s.rect(1.5, 9, 4.5, 40), "paint", mode="hcyl")
    roof = s.rect(0.5, 4, 63, 12.5, r=2)
    sp.fill(roof, "white", mode="hcyl", bias=0.1)
    sp.put(s.rect(1.5, 9.2, 62, 10.4) & roof, PAINT[2], paint=True)
    for x in (8, 20, 32):
        sp.put(s.rect(x, 2.2, x + 1, 4), RAMPS["steel"][2])
    sp.put(s.rect(6, 1.6, 36, 2.6), RAMPS["steel"][3])
    # Lights and bumpers.
    sp.fill(s.rect(58.5, 41, 62.5, 44.5, r=1), "gold", mode="flat", bias=0.3)
    sp.fill(s.rect(1, 41, 3.5, 44.5, r=0.8), "red", mode="flat", bias=0.2)
    sp.fill(s.rect(56, 49.5, 64, 52.5, r=1), "black", mode="hcyl", bias=0.1)
    sp.fill(s.rect(0, 49.5, 6, 52.5, r=1), "black", mode="hcyl", bias=0.1)
    for cx, cy in COACH_WHEELS:
        balloon_tyre(sp, cx, cy, turn)
    return sp




# The touring car (the Lincoln Highway): an open tourer from the brass era,
# tall and boxy, with wooden spoked wheels, a brass radiator and lamps, and
# the top folded back behind the seat. Same size and seat as the car.
TOURING_WHEELS = [(14, 32), (50, 32)]


def touring_back():
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The top folded down behind the seat, its bows sticking up.
    sp.fill(s.rect(1.5, 12, 11, 17.5, r=2.2), "black", mode="vcyl", bias=0.15)
    for x in (3.5, 7.5):
        sp.put(s.line([(x, 12.5), (x + 1.5, 9.5)], 0.45), RAMPS["wood"][2])
    sp.fill(s.rect(4, 13, 12.5, 24, r=2.5), "black", mode="vcyl", bias=0.25)
    return sp


def wood_wheel(sp, cx, cy, turn, r=7.6):
    s = sp.s
    sp.fill(s.circle(cx, cy, r), "rubber", radius=2)
    sp.fill(s.circle(cx, cy, r - 1.7) & ~s.circle(cx, cy, r - 2.8), "wood", mode="flat", outline=False, bias=0.1)
    for i in range(6):
        a = turn + i * math.pi / 6
        dx, dy = math.cos(a) * (r - 2.2), math.sin(a) * (r - 2.2)
        sp.put(s.line([(cx - dx, cy - dy), (cx + dx, cy + dy)], 0.4), RAMPS["wood"][3])
    sp.fill(s.circle(cx, cy, 1.6), "gold", radius=1, bias=0.3)


def touring(turn):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The body: a tall tub for the seats and a long low hood.
    tub = s.rect(3, 15, 36, 28, r=2.5)
    hood = s.poly([(35, 18), (56, 19), (57, 27.5), (35, 28)])
    body = tub | hood
    sp.fill(body, "paint", mode="hcyl", radius=4)
    sp.put(s.line([(36, 18.5), (56, 19.5)], 0.3), PAINT[4], paint=True)
    sp.put(s.line([(20, 17), (20, 27)]) & body, PAINT[1], paint=True)
    for x in (41, 44, 47, 50):
        sp.put(s.line([(x, 21.5), (x, 25.5)], 0.3), PAINT[1], paint=True)
    # Black fenders arching over the wheels, joined by the running board.
    for cx, cy in TOURING_WHEELS:
        fender = (s.circle(cx, cy, 10) & ~s.circle(cx, cy, 8.4)) & s.above(cy + 0.5)
        sp.fill(fender, "black", mode="flat", bias=0.1)
    sp.fill(s.rect(22, 28, 42, 29.6, r=0.6), "black", mode="flat", bias=0.1)
    # The brass radiator, a big headlamp and a little side lamp.
    radiator = s.rect(56.5, 15.5, 61, 28, r=1)
    sp.fill(radiator, "gold", mode="vcyl", bias=0.15)
    for y in range(17, 27, 2):
        sp.put(s.line([(57.5, y), (60, y)], 0.3) & radiator, RAMPS["gold"][1])
    sp.fill(s.circle(61.2, 21.5, 2.4), "gold", radius=1.5, bias=0.25)
    sp.fill(s.circle(61.6, 21.4, 1.4), "cream", radius=1, bias=0.4, outline=False)
    sp.fill(s.rect(37.5, 15.5, 40, 18.5, r=0.8), "gold", mode="vcyl", bias=0.2)
    sp.fill(s.rect(1, 17, 3, 21, r=0.6), "red", mode="vcyl", bias=0.2)
    # The bulb horn on the side, and the steering wheel on its tall column.
    sp.put(s.line([(52, 17.5), (55.5, 15.5)], 0.4), RAMPS["gold"][2])
    sp.fill(s.circle(51.5, 17.5, 1.2), "black", mode="flat", outline=False)
    sp.put(s.line([(31, 22), (34.5, 13)], 0.45), RAMPS["black"][2])
    sp.fill(s.ellipse(34.5, 12.5, 1.2, 3.0), "wood", mode="flat")
    # An upright windscreen in a brass frame.
    frame = s.rect(36, 5.5, 38.4, 18)
    sp.fill(frame, "glass", mode="vcyl", outline=False)
    sp.put(edge(frame), RAMPS["gold"][2])
    sp.put(s.line([(36.9, 16), (36.9, 8)]), WHITE)
    for cx, cy in TOURING_WHEELS:
        wood_wheel(sp, cx, cy, turn)
    return sp


# The little steam engine (Colorado): a narrow-gauge park railway engine
# with a balloon stack, a brass dome and a cowcatcher; the boiler takes the
# paint. The buddy rides on the seat at the back. Same size and ground line
# as the car; it runs on rails (see Scenery._draw_rails).
TRAIN_DRIVERS = [(28, 34.5), (40, 34.5)]
TRAIN_SMALL = [(8, 36.5), (16, 36.5), (52, 36.5)]


def train_back():
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The seat's back and the coal bunker behind it.
    sp.fill(s.rect(2, 16, 6, 30, r=1), "wood", mode="vcyl")
    sp.fill(s.rect(1, 13, 7, 17, r=1), "black", mode="flat", texture=0.4, seed=231)
    return sp


def train(turn):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The tender the buddy sits in, and the frame under everything.
    sp.fill(s.rect(2, 24, 21, 31, r=1), "black", mode="hcyl", bias=0.1)
    sp.put(s.rect(2, 25.5, 21, 26.3), RAMPS["gold"][2])
    sp.fill(s.rect(2, 30, 58, 32.5), "black", mode="flat")
    # The cab's front plate with its round window, then the boiler.
    sp.fill(s.rect(19, 12, 23, 31, r=0.6), "black", mode="vcyl", bias=0.05)
    sp.fill(s.circle(21, 17, 1.2), "glass", mode="flat", outline=False)
    boiler = s.rect(22, 17, 55, 29.5, r=2)
    sp.fill(boiler, "paint", mode="hcyl", radius=4)
    for x in (30, 44):
        sp.put(boiler & s.rect(x, 17, x + 0.8, 29.5), RAMPS["gold"][2])
    sp.fill(s.ellipse(55, 23.2, 1.8, 6.2), "black", mode="flat")
    # The brass dome, the balloon stack and the lamp.
    sp.fill(s.ellipse(35, 16.5, 3.4, 3.2) & s.above(17.2), "gold", radius=2, bias=0.15)
    stack = s.rect(47.5, 8, 51.5, 17.5) | s.poly([(45, 2.5), (54, 2.5), (51.5, 8), (47.5, 8)])
    sp.fill(stack, "black", mode="vcyl", bias=0.05)
    sp.put(s.rect(45, 2.5, 54, 3.5), RAMPS["steel"][2])
    sp.fill(s.rect(54, 11, 59, 16, r=0.6), "black", mode="flat")
    sp.fill(s.circle(58.3, 13.5, 1.6), "gold", radius=1, bias=0.4, outline=False)
    # The bell, the cylinder and the cowcatcher.
    sp.fill(s.ellipse(41, 15.8, 1.6, 1.6) & s.above(16.8), "gold", radius=1, bias=0.2)
    sp.fill(s.rect(45, 28, 53, 32.5, r=1), "steel", mode="hcyl")
    catcher = s.poly([(55, 29.5), (60, 29.5), (63.5, 38.5), (55, 38.5)])
    sp.fill(catcher, "red", mode="flat", bias=0.05)
    for x in (57, 59, 61):
        sp.put(catcher & s.line([(x - 1.5, 30), (x + 1, 38.5)], 0.5), RAMPS["red"][1])
    # Wheels: red drivers with spokes, small wheels under the tender and the front.
    for cx, cy in TRAIN_SMALL:
        sp.fill(s.circle(cx, cy, 3.5), "red", radius=2)
        sp.fill(s.circle(cx, cy, 1), "steel", mode="flat", outline=False)
    for cx, cy in TRAIN_DRIVERS:
        wheel = s.circle(cx, cy, 5.5)
        sp.fill(wheel, "red", radius=3)
        sp.put(wheel & ~s.circle(cx, cy, 4.6), RAMPS["black"][2])
        for i in range(4):
            a = turn + i * math.pi / 4
            sp.put(s.line([(cx - 4.2 * math.cos(a), cy - 4.2 * math.sin(a)), (cx + 4.2 * math.cos(a), cy + 4.2 * math.sin(a))],
                          0.5), RAMPS["red"][1])
        sp.fill(s.circle(cx, cy, 1.3), "steel", mode="flat", outline=False)
    # The rods: coupling the drivers, and the main rod back from the cylinder.
    pins = [(cx + 2.8 * math.cos(turn), cy + 2.8 * math.sin(turn)) for cx, cy in TRAIN_DRIVERS]
    sp.fill(s.line(pins, 0.8), "steel", mode="flat", outline=False)
    sp.put(s.line([pins[1], (47, 30.5)], 0.6), RAMPS["steel"][3])
    for x, y in pins:
        sp.px([(int(x), int(y))], RAMPS["steel"][4])
    return sp

# The snowmobile (I-90): a long hood and windscreen, a rubber track at the
# back and a ski at the front. Same size and ground line as the car.
def snowmobile_back():
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    sp.fill(s.rect(2, 11, 9, 25, r=3), "black", mode="vcyl")
    return sp


def snowmobile(tread):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    # The ski and its strut.
    sp.fill(s.rect(43, 29, 46, 37), "black", mode="hcyl")
    ski = s.poly([(30, 37.5), (57, 37.5), (61, 35.5), (63.5, 32.5), (64, 34), (60, 38.5), (57, 39.7), (30, 39.7)])
    sp.fill(ski, "steel", mode="hcyl", radius=1)
    # The track, its lugs creeping along, and the bogie wheels inside it.
    track = s.rect(2, 28, 34, 39.8, r=5)
    sp.fill(track, "rubber", mode="hcyl", radius=2)
    for x in range(4 + tread * 2, 33, 4):
        sp.put(s.rect(x, 28, x + 1.5, 29.2) & track, RAMPS["rubber"][4])
        sp.put(s.rect(x, 38.6, x + 1.5, 39.8) & track, RAMPS["rubber"][3])
    for x in (8, 15, 22, 29):
        sp.fill(s.circle(x, 34, 2.6), "steel", radius=1.5, bias=0.1)
    # The body: a seat ridge at the back, then the hood sloping up to the nose.
    body = s.poly([(1, 27), (3, 21), (22, 21), (30, 23), (46, 18.5), (56, 21), (63, 27), (60, 31), (34, 32),
                   (1, 31)])
    sp.fill(body, "paint", mode="hcyl", radius=5)
    sp.fill(s.rect(2, 17.5, 24, 21.5, r=2), "black", mode="vcyl")
    sp.put(s.line([(3, 28.5), (58, 28.5)]) & body, RAMPS["white"][3])
    sp.put(s.line([(3, 29.5), (58, 29.5)]) & body, PAINT[1], paint=True)
    # Headlight, handlebar and windscreen.
    sp.fill(s.ellipse(58.5, 23.5, 2.6, 1.8), "gold", radius=1, bias=0.4)
    sp.put(s.line([(37, 21), (34.5, 14)], 1.2), RAMPS["black"][2])
    sp.fill(s.rect(32.5, 12.5, 36.5, 14.5, r=0.8), "black", mode="flat")
    screen = s.poly([(43, 20), (38, 9), (41, 8.5), (46.5, 19)])
    sp.fill(screen, "glass", mode="vcyl", outline=False)
    sp.put(edge(screen), RAMPS["black"][3])
    sp.put(s.line([(42, 17), (40, 11)]), WHITE)
    return sp


# The hot air balloon: a striped envelope with its ropes (behind the pilot)
# and a wicker basket the pilot stands in (in front).
BALLOON_W, BALLOON_H = 48, 80


def balloon_back():
    sp = Sprite(BALLOON_W, BALLOON_H)
    s = sp.s
    envelope = s.ellipse(24, 18, 21, 18) | s.poly([(6, 26), (42, 26), (31, 40), (17, 40)])
    sp.fill(envelope, "paint", radius=12)
    for x0 in (10, 22, 34):
        stripe = envelope & s.poly([(x0 - 2, 0), (x0 + 2, 0), (x0 + 1 - (x0 - 24) * 0.25, 40), (x0 - 1 - (x0 - 24) * 0.25, 40)])
        sp.fill(stripe, "white", mode="vcyl", outline_against=s.empty())
    sp.fill(s.rect(17, 39, 31, 42, r=0.8), "wood", mode="hcyl")
    for a, b in [((17.5, 42), (13.5, 63)), ((30.5, 42), (34.5, 63)), ((22, 42), (20, 63)), ((26, 42), (28, 63))]:
        sp.put(s.line([a, b], 0.8), RAMPS["brown"][1])
    return sp


def balloon_front():
    sp = Sprite(BALLOON_W, BALLOON_H)
    s = sp.s
    basket = s.rect(13, 62, 35, 79.5, r=1.5)
    sp.fill(basket, "wood", mode="vcyl", texture=0.3, seed=99)
    for y in range(64, 79, 3):
        sp.put(basket & s.rect(0, y, 48, y + 0.7) & ~edge(basket), RAMPS["wood"][1])
    for x in range(16, 34, 4):
        sp.put(basket & s.rect(x, 62, x + 0.7, 80) & ~edge(basket), RAMPS["wood"][3])
    sp.fill(s.rect(12, 61, 36, 63.5, r=1), "brown", mode="hcyl")
    return sp


PLANE_W, PLANE_H = 72, 32


def plane(prop_frame):
    sp = Sprite(PLANE_W, PLANE_H)
    s = sp.s
    # Tail fin and tail plane, behind the body.
    sp.fill(s.poly([(1, 1), (7, 1), (15, 11), (3, 13)]), "paint", radius=3, bias=-0.1)
    # Landing gear.
    sp.put(s.line([(34, 21), (32, 27)], 2), RAMPS["steel"][1])
    sp.fill(s.circle(32, 28.4, 3.4), "rubber", radius=1.5)
    sp.px([(32, 28)], RAMPS["steel"][3])
    # Body.
    body = s.ellipse(38, 15.5, 30, 7.5) | s.poly([(2, 10), (14, 9), (14, 21), (5, 17)])
    sp.fill(body, "paint", radius=6)
    sp.put(body & s.rect(26, 8, 47, 11.5), PAINT[0], paint=True)  # cockpit
    sp.fill(s.ellipse(37, 19.5, 15, 2.8), "paint", bias=-0.25, radius=2)  # wing
    sp.fill(s.circle(17, 15, 3), "white", radius=1.5)
    sp.fill(s.circle(17, 15, 1.5), "red", mode="flat", outline=False)
    # Engine and spinner.
    sp.fill(s.rect(57, 8.5, 66, 22.5, r=4), "steel", mode="hcyl")
    for x in (59, 62):
        sp.put(s.line([(x, 11), (x, 20)]), RAMPS["steel"][1])
    sp.fill(s.ellipse(67, 15.5, 3, 3.5), "red", radius=2)
    # Windscreen.
    sp.fill(s.poly([(46, 10), (48.5, 2.5), (52, 2.5), (52, 10)]), "glass", mode="vcyl")
    # Propeller: a long blade, then a blur.
    if prop_frame == 0:
        sp.fill(s.rect(68, 1, 70.5, 30, r=1), "steel", mode="vcyl")
    else:
        sp.put(s.rect(68.5, 2, 70.5, 29), RAMPS["steel"][3], alpha=0.35)
        sp.fill(s.rect(68, 11, 70.5, 20, r=1), "steel", mode="vcyl")
    return sp


GLIDER_W, GLIDER_H = 80, 52


def glider(flex):
    """A biplane glider like the first ones flown off the dunes at Kitty Hawk:
    two long fabric wings braced with spruce struts and wires, an elevator
    out in front, a twin rudder behind and skids to land on. `flex`: the
    wingtips lifted a little, for a gentle flap in the wind. The pilot sits
    on the lower wing, between the struts."""
    sp = Sprite(GLIDER_W, GLIDER_H)
    s = sp.s
    upper, lower = 4, 40
    # Skids under it all.
    sp.fill(s.line([(16, 50), (62, 50), (67, 46)], 0.8), "wood", mode="flat")
    for x in (22, 54):
        sp.put(s.line([(x, lower + 3), (x - 2, 50)], 0.5), RAMPS["wood"][2])
    # Twin rudder at the back, on its booms.
    sp.put(s.line([(10, 18), (16, upper + 4)], 0.4) | s.line([(10, 30), (16, lower)], 0.4), RAMPS["wood"][2])
    sp.fill(s.rect(1, 14, 4.5, 34, r=1) | s.rect(6, 15, 9.5, 33, r=1), "paint", mode="hcyl", bias=0.1)
    # The wings, seen a little from above: thin slanted planks of fabric.
    for top in (upper, lower):
        y0 = top - flex
        wing = s.poly([(13, y0 + 2.2), (18, y0), (66, y0), (69, y0 + 2.2), (64, y0 + 3.6), (14, y0 + 3.6)])
        sp.fill(wing, "paint", mode="vcyl", radius=2, bias=0.1)
        for x in range(20, 64, 6):
            sp.put(s.line([(x, y0 + 0.6), (x - 0.8, y0 + 3.2)], 0.25) & wing, PAINT[1], paint=True)
    # Struts and the crossed bracing wires between the wings (none across
    # the middle bay, where the pilot sits).
    for x in (16, 28, 52, 64):
        sp.fill(s.rect(x, upper + 3.6 - flex, x + 1.2, lower - flex), "wood", mode="flat", outline=False)
    for a, b in ((16, 28), (52, 64)):
        sp.put(s.line([(a + 0.6, upper + 4 - flex), (b + 0.6, lower - flex)], 0.2)
               | s.line([(b + 0.6, upper + 4 - flex), (a + 0.6, lower - flex)], 0.2), RAMPS["steel"][2], alpha=0.8)
    # The elevator out in front, on its booms.
    sp.put(s.line([(66, upper + 10), (74, 21)], 0.4) | s.line([(66, lower), (74, 24)], 0.4), RAMPS["wood"][2])
    sp.fill(s.poly([(71, 21), (79, 21.6), (79, 23.4), (71, 24)]), "paint", mode="hcyl", bias=0.15)
    return sp


CARPET_W, CARPET_H = 72, 16
CARPET_FRAMES = 4


def carpet(phase):
    """A flying carpet rippling in the wind: a woven border, diamond
    medallions, and cream tassels at both ends that swing with the ripple."""
    sp = Sprite(CARPET_W, CARPET_H)
    s = sp.s
    top = []
    for x in range(CARPET_W):
        ends = min(x, CARPET_W - 1 - x)
        amp = 0.8 + 1.2 * max(0.0, 1 - ends / 20)
        top.append(7 + math.sin(x * 0.16 - phase) * amp)
    rug = s.empty()
    for x in range(4, CARPET_W - 4):
        y0 = int(round(top[x]))
        rug[y0:y0 + 7, x] = True
    sp.fill(rug, "paint", mode="hcyl", radius=2, selout=False)
    border, inner, gold, blue = s.empty(), s.empty(), [], []
    for x in range(5, CARPET_W - 5):
        y0 = int(round(top[x]))
        border[y0 + 1, x] = border[y0 + 5, x] = True
        if x % 10 == 9:
            gold += [(x, y0 + 2), (x - 1, y0 + 3), (x + 1, y0 + 3), (x, y0 + 4)]
            blue += [(x, y0 + 3)]
        elif x % 10 == 4:
            blue += [(x, y0 + 3)]
    sp.put(border, RAMPS["gold"][3])
    sp.px(gold, RAMPS["gold"][4])
    sp.px(blue, RAMPS["cyan"][3])
    # Tassels: little cream threads hanging off each end, the far ends lagging.
    for x0, d in ((4, -1), (CARPET_W - 5, 1)):
        y0 = int(round(top[x0]))
        for k, dy in enumerate((1, 3, 5)):
            sway = int(round(math.sin(phase + k) * 0.6))
            sp.px([(x0 + d, y0 + dy), (x0 + 2 * d, y0 + dy + sway)], RAMPS["cream"][3 - k % 2])
            sp.px([(x0 + 3 * d, y0 + dy + sway)], RAMPS["cream"][2])
    return sp


SHIP_W, SHIP_H = 64, 42
DOME = ["2a4e74b0", "7fc8ec2c", "a8e4f820", "d0f4ff40", "ffffffd0"]


def spaceship(blink):
    """The flying saucer: a glass dome tall enough for the pilot's whole head
    (and hair), on a saucer with blinking lights round the rim."""
    sp = Sprite(SHIP_W, SHIP_H)
    s = sp.s
    sp.fill(s.ellipse(32, 25, 15, 23.4) & s.above(28), DOME, radius=5)
    sp.px([(22, 12), (22, 13), (23, 10), (23, 11), (24, 8), (25, 7)], WHITE)
    sp.fill(s.ellipse(32, 36, 13, 5) & s.below(33), "steel", radius=3)
    sp.fill(s.ellipse(32, 39.5, 5, 2.2), "cyan", radius=1, bias=0.3)
    sp.fill(s.ellipse(32, 30.5, 31.5, 6.5), "paint", radius=4)
    sp.fill(s.ellipse(32, 32, 31.5, 2.6), "steel", mode="hcyl", outline_against=s.empty())
    for i, x in enumerate(range(6, 60, 8)):
        on = (i + blink) % 2 == 0
        sp.fill(s.circle(x + 0.5, 32, 1.5), "gold" if on else "orange", radius=1, bias=0.4 if on else -0.3,
                outline=False)
    return sp


DRAGON_W, DRAGON_H = 80, 42
WING_UP = [(36, 20), (26, 1), (14, 0), (3, 4), (11, 8), (2, 11), (13, 14), (7, 17), (26, 20)]
WING_LEVEL = [(36, 21), (20, 10), (2, 7), (8, 13), (0, 15), (9, 19), (3, 23), (24, 23)]


def dragon_wing(points):
    sp = Sprite(DRAGON_W, DRAGON_H)
    s = sp.s
    sp.fill(s.poly(points), "paint", radius=4, bias=0.25)
    root = points[0]
    for tip in points[1:-1:2]:
        sp.put(s.line([root, tip]), PAINT[1], paint=True)
    return sp


def tube(s, points, radii):
    """A smooth, tapering tube through `points`, `radii` wide at each point."""
    mask = s.empty()
    for (x0, y0), (x1, y1), r0, r1 in zip(points, points[1:], radii, radii[1:]):
        steps = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 1
        for i in range(steps + 1):
            t = i / steps
            mask |= s.circle(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, r0 + (r1 - r0) * t)
    return mask


def dragon_body():
    sp = Sprite(DRAGON_W, DRAGON_H)
    s = sp.s
    # Tail, tapering to a golden spade.
    tail = tube(s, [(26, 25), (17, 26), (10, 23), (5.5, 18), (3.5, 12.5)], [4.2, 3.4, 2.6, 1.9, 1.3])
    sp.fill(tail, "paint", mode="hcyl", radius=3)
    sp.fill(s.poly([(3.5, 14), (0, 9), (3.5, 3.5), (7, 9)]), "gold", radius=2, bias=0.1)
    # Far legs, a shade darker, then the body.
    sp.fill(tube(s, [(33, 31), (34, 36), (33.5, 39.5)], [3.0, 2.5, 2.2]), "paint", mode="vcyl", bias=-0.35)
    sp.fill(tube(s, [(44, 31), (45.5, 36), (45, 39.5)], [2.8, 2.3, 2.0]), "paint", mode="vcyl", bias=-0.35)
    body = s.ellipse(38, 25.5, 16.5, 8.8)
    sp.fill(body, "paint", radius=7)
    # Belly plates.
    belly = s.ellipse(39, 30.5, 13, 4.3) & body
    sp.fill(belly, "cream", mode="hcyl", outline=False)
    for x in range(30, 52, 3):
        sp.put(s.line([(x, 27), (x - 0.5, 35)]) & belly, RAMPS["cream"][1])
    # Near hind leg: a strong haunch, shin and clawed foot.
    sp.fill(s.ellipse(26.5, 29, 5.6, 6.6), "paint", radius=4, bias=0.05)
    sp.fill(tube(s, [(26, 33), (24.5, 37), (25, 39.3)], [3.4, 2.8, 2.5]), "paint", mode="vcyl")
    sp.fill(s.ellipse(26.5, 40.2, 4.6, 1.9), "paint", mode="hcyl", radius=1.5)
    sp.px([(29, 41), (30, 41), (27, 41)], RAMPS["cream"][4])
    # Neck in a gentle S, plates down its front.
    neck_path = [(47, 25), (53, 21.5), (56.5, 16.5), (58.5, 11), (61, 7.5)]
    neck = tube(s, neck_path, [6.2, 5.2, 4.4, 3.9, 3.6])
    sp.fill(neck, "paint", radius=4)
    throat = tube(s, [(52.5, 26), (57, 21.5), (60.5, 16), (62, 11)], [2.4, 2.2, 2.0, 1.6]) & neck
    sp.fill(throat, "cream", mode="vcyl", outline=False)
    for y in range(13, 26, 3):
        sp.put(s.line([(54, y + 1.5), (63, y - 0.5)]) & throat, RAMPS["cream"][1])
    # Near front leg.
    sp.fill(tube(s, [(49, 28.5), (51.5, 34), (50.5, 39)], [3.8, 3.0, 2.5]), "paint", mode="vcyl")
    sp.fill(s.ellipse(52, 40.2, 4.2, 1.8), "paint", mode="hcyl", radius=1.5)
    sp.px([(54, 41), (55, 41), (52, 41)], RAMPS["cream"][4])
    # Spikes along the back and neck, smallest at the ends.
    for x, y, h in ((27, 18.5, 2.6), (32, 17.3, 3.4), (37, 16.8, 3.8), (42, 17.3, 3.4), (47, 18.8, 3.0),
                    (52, 16.5, 2.6), (55, 12.5, 2.3)):
        sp.fill(s.poly([(x - 1.8, y + 0.8), (x + 0.6, y - h), (x + 2, y + 0.8)]), "gold", radius=2)
    # Head: skull, tapered snout, jaw, horns, eye with a brow.
    sp.fill(s.poly([(58, 7.5), (52, 0), (63.5, 4.5)]), "cream", radius=2)
    sp.fill(s.ellipse(65.5, 8.5, 6.2, 5.2), "paint", radius=4)
    snout = s.poly([(66, 4.5), (73, 6), (77.5, 8), (78.5, 10.5), (77, 12.8), (69, 13.8), (65, 12.5)])
    sp.fill(snout, "paint", radius=3.5)
    sp.put(s.line([(69.5, 11.6), (77.5, 11)]), PAINT[0], paint=True)
    sp.px([(76, 8), (75, 8)], PAINT[0], paint=True)
    sp.fill(s.poly([(62, 6), (58, 1), (66, 4)]), "cream", radius=1.5, bias=0.2)
    sp.px([(66, 7), (67, 7), (66, 8), (67, 8), (66, 9), (67, 9)], WHITE)
    sp.px([(67, 8), (67, 9)], EYE)
    sp.put(s.line([(64.5, 5.6), (68.5, 6.2)]), PAINT[0], paint=True)
    sp.px([(71, 13), (74, 13)], WHITE)
    # Saddle.
    sp.fill(s.rect(26, 17.5, 46, 22.5, r=2), "red", mode="hcyl")
    sp.fill(s.rect(26, 21, 46, 22.5) & s.rect(26, 17.5, 46, 22.5, r=2), "gold", mode="flat", outline=False)
    sp.fill(s.ellipse(36, 24, 1.6, 2), "gold", radius=1, bias=0.2)
    return sp


# --- Roadside scenery ------------------------------------------------------------
# Props that pass by behind the buddy on the road trip (scripts/scenery.gd).
# Each is drawn standing on the bottom row of its canvas.

def prop(w, h):
    return Sprite(w, h)


def ground_shadow(sp, cx, rx, ry=1.6):
    """A soft shadow where a prop meets the ground."""
    s = sp.s
    sp.put(s.ellipse(cx, sp.h - 0.5, rx, ry) & ~sp.filled, "2a1d36", alpha=0.2)


def leaves(sp, blobs, ramp="leaf", seed=1, clump=2.2):
    """A leafy canopy from overlapping blobs, with clumps of light and shade
    and a few bright leaves on the sunny side."""
    s = sp.s
    canopy = s.empty()
    for cx, cy, r in blobs:
        canopy |= s.ellipse(cx, cy, r, r * 0.9)
    sp.fill(canopy, ramp, radius=max(r for _, _, r in blobs) * 0.9, texture=0.55, clump=clump, seed=seed)
    rng = np.random.RandomState(seed)
    ys, xs = np.nonzero(canopy)
    sunny = [(x, y) for x, y in zip(xs, ys) if x + y < np.percentile(xs + ys, 35)]
    picks = rng.choice(len(sunny), size=min(len(sunny), max(3, len(sunny) // 25)), replace=False) if sunny else []
    sp.px([sunny[i] for i in picks], RAMPS[ramp][4])
    return canopy


# Trees that change with the seasons: green in summer, blossom in spring,
# turning in autumn and bare in winter (scripts/scenery.gd picks which).
SEASONS = ("spring", "autumn", "winter")


def canopy(sp, blobs, season, trunk_top, ramp="leaf", autumn="orange", seed=1, clump=2.2):
    """Leaves for the season, or bare branches reaching where they'd be."""
    s = sp.s
    if season == "winter":
        tx, ty = trunk_top
        for cx, cy, r in blobs:
            mid = (tx + (cx - tx) * 0.55, ty + (cy - ty) * 0.55 - 1)
            sp.put(s.line([(tx, ty), mid, (cx, cy - r * 0.3)], 1.0), RAMPS["wood"][1])
            sp.put(s.line([mid, (cx + (r * 0.5 if cx >= tx else -r * 0.5), cy - r * 0.8)], 0.8), RAMPS["wood"][2])
        return None
    leafy = leaves(sp, blobs, ramp=autumn if season == "autumn" else ramp, seed=seed, clump=clump)
    if season == "spring":
        rng = np.random.RandomState(seed + 7)
        ys, xs = np.nonzero(leafy)
        picks = rng.choice(len(xs), size=max(4, len(xs) // 9), replace=False)
        sp.px([(xs[i], ys[i]) for i in picks], RAMPS["pink"][3 if rng.rand() < 0.5 else 4])
    return leafy


def tree(season="summer"):
    sp = prop(30, 38)
    s = sp.s
    trunk = s.poly([(11.5, 38), (13, 35.5), (13.5, 24), (10, 19), (12, 18.5), (15, 22), (18, 17), (19.5, 18),
                    (17, 24), (17, 35.5), (19, 38)])
    sp.fill(trunk, "wood", mode="vcyl", texture=0.25, clump=1.2, seed=3)
    canopy(sp, [(15, 11, 9.5), (7, 16, 6.5), (23, 16, 6.5), (10, 7, 6), (21, 8, 6), (15, 20, 5.5)], season,
           (15, 20), seed=4)
    ground_shadow(sp, 15, 9)
    return sp


def fence():
    sp = prop(24, 13)
    s = sp.s
    for y in (3.5, 8):
        sp.fill(s.rect(0, y, 24, y + 2.5), "wood", mode="hcyl", outline=False, texture=0.35, clump=3, seed=int(y))
        sp.put(s.rect(0, y + 2.5, 24, y + 3), RAMPS["wood"][0], alpha=0.5)
    for x in (2, 14):
        sp.fill(s.poly([(x, 2), (x + 1.75, 0.8), (x + 3.5, 2), (x + 3.5, 13), (x, 13)]), "wood", mode="vcyl",
                texture=0.3, clump=1.5, seed=x)
        sp.px([(x + 1, 5), (x + 1, 9.5)], RAMPS["steel"][2])
    return sp


def corn():
    sp = prop(16, 26)
    s = sp.s
    ground_shadow(sp, 8, 7, 1.2)
    for x, h, lean in ((3, 19, -1), (8, 25, 0.5), (12.5, 17, 1)):
        top = (x + lean, 26 - h)
        sp.fill(s.line([(x, 26), top], width=1.6), "leaf", mode="flat")
        for i, f in enumerate((0.35, 0.6, 0.8)):
            y = 26 - h * f
            d = -1 if i % 2 else 1
            sp.put(s.line([(x + lean * f, y), (x + lean * f + d * 3, y - 1.5), (x + lean * f + d * 4.5, y + 1)]),
                   RAMPS["green"][3 if d < 0 else 2])
        sp.put(s.line([top, (top[0] - 1, top[1] - 2.5)]) | s.line([top, (top[0] + 1, top[1] - 2)]), RAMPS["gold"][3])
    sp.fill(s.ellipse(9.6, 11, 1.3, 2.8), "gold", radius=1.2)
    sp.put(s.line([(10.5, 8), (11.5, 9.5), (10.5, 14)]), RAMPS["leaf"][2])
    return sp


def hay():
    """A round hay bale lying on its side."""
    sp = prop(22, 16)
    s = sp.s
    roll = s.rect(6, 1.5, 21.5, 16, r=3)
    sp.fill(roll, "gold", mode="hcyl", radius=6, texture=0.4, clump=1.5, seed=7)
    for x in range(10, 21, 3):
        sp.put(s.line([(x, 2.5), (x + 0.5, 15)]) & roll & ~edge(roll), RAMPS["gold"][1])
    face = s.ellipse(6.5, 8.6, 5.6, 7.2)
    sp.fill(face, "gold", mode="flat", bias=0.3)
    for r in (2.0, 4.3):
        ring = [(6.5 + math.cos(t / 12 * math.tau) * r * 0.75, 8.6 + math.sin(t / 12 * math.tau) * r) for t in range(13)]
        sp.put(s.line(ring), RAMPS["gold"][1])
    sp.px([(6, 8), (7, 9)], RAMPS["gold"][1])
    ground_shadow(sp, 11, 10)
    return sp


def barn():
    sp = prop(40, 34)
    s = sp.s
    ground_shadow(sp, 20, 19)
    walls = s.rect(4, 15, 36, 34)
    sp.fill(walls, "red", mode="flat", texture=0.25, clump=1.0, seed=11)
    for x in range(6, 36, 3):
        sp.put(s.rect(x, 16, x + 0.6, 34) & walls, RAMPS["red"][1])
    roof = s.poly([(1, 17), (6, 8), (20, 2), (34, 8), (39, 17), (36, 17), (32, 10), (20, 5), (8, 10), (4, 17)])
    roof_top = s.poly([(1.5, 16.5), (6, 8), (20, 2), (34, 8), (38.5, 16.5), (20, 13)])
    gable = s.poly([(5, 16), (8.5, 9.5), (20, 4.5), (31.5, 9.5), (35, 16)])
    sp.fill(gable, "red", mode="flat", texture=0.2, clump=1.0, seed=12)
    for x in range(8, 33, 3):
        sp.put(s.rect(x, 5, x + 0.6, 16) & gable, RAMPS["red"][1])
    sp.fill(roof & ~gable | (roof_top & ~gable & s.above(9)), "black", mode="hcyl", radius=2)
    sp.fill(s.poly([(1, 17.5), (6, 8), (20, 1.5), (34, 8), (39, 17.5), (37, 17.5), (33, 9.5), (20, 3.8),
                    (7, 9.5), (3, 17.5)]), "steel", mode="hcyl", radius=1.5)
    door = s.rect(14, 21, 26, 34)
    sp.fill(door, "white", mode="flat")
    sp.fill(s.rect(15.2, 22.2, 24.8, 34), "red", mode="flat", bias=-0.25, texture=0.2, seed=13, outline=False)
    sp.put(s.line([(15, 22), (25, 33.5)], 1.2) | s.line([(25, 22), (15, 33.5)], 1.2) | s.rect(19.6, 21, 20.4, 34),
           RAMPS["white"][3])
    sp.fill(s.rect(16.5, 9.5, 23.5, 15), "white", mode="flat")
    sp.fill(s.rect(17.5, 10.5, 22.5, 15), "brown", mode="flat", bias=-0.3, outline=False)
    sp.put(s.rect(17.5, 12, 22.5, 15), RAMPS["gold"][2])
    sp.put(s.rect(17.5, 13.5, 22.5, 15), RAMPS["gold"][3])
    return sp


def silo():
    sp = prop(16, 38)
    s = sp.s
    ground_shadow(sp, 8, 8)
    body = s.rect(2, 9, 14, 38)
    sp.fill(body, "steel", mode="vcyl", texture=0.15, clump=2, seed=21)
    for y in range(12, 38, 4):
        sp.put(s.rect(2, y, 14, y + 0.6) & body, RAMPS["steel"][1])
    sp.fill(s.ellipse(8, 9.5, 6.2, 7) & s.above(10), "steel", radius=3, bias=0.1)
    sp.fill(s.rect(7, 0.5, 9, 4), "steel", mode="vcyl")
    sp.put(s.rect(12.2, 12, 13.2, 37), RAMPS["steel"][0])
    for y in range(13, 37, 2):
        sp.px([(12, y)], RAMPS["steel"][3])
    return sp


def windmill():
    sp = prop(22, 42)
    s = sp.s
    for a, b in (((6, 42), (10, 10)), ((16, 42), (12, 10)), ((7, 34), (15, 26)), ((15, 34), (7, 26)),
                 ((8, 24), (14, 17)), ((14, 24), (8, 17))):
        sp.put(s.line([a, b]), RAMPS["steel"][1])
    sp.fill(s.rect(9, 7, 13, 11), "steel", mode="flat")
    for i in range(8):
        a = i * math.pi / 4
        sp.put(s.line([(11, 8), (11 + math.cos(a) * 8, 8 + math.sin(a) * 8)], 2), RAMPS["white"][2 if i % 2 else 3])
    sp.fill(s.poly([(12, 7), (21, 6), (21, 10), (12, 9)]), "red", mode="flat")
    return sp


def grass():
    sp = prop(16, 10)
    s = sp.s
    rng = np.random.RandomState(5)
    for i in range(9):
        x = 1 + i * 1.7 + rng.rand()
        h = 4 + rng.rand() * 6
        lean = rng.rand() * 3 - 1.5
        color = RAMPS["gold"][2 + i % 2] if i % 3 else RAMPS["leaf"][2 + i % 2]
        sp.put(s.line([(x, 10), (x + lean * 0.5, 10 - h * 0.6), (x + lean, 10 - h)]), color)
    return sp


def pumpjack():
    sp = prop(32, 24)
    s = sp.s
    ground_shadow(sp, 16, 15)
    sp.fill(s.rect(2, 20, 30, 24, r=1), "steel", mode="hcyl", bias=-0.3)
    sp.fill(s.poly([(10, 21), (15, 8), (17, 8), (22, 21), (19.5, 21), (16, 11), (12.5, 21)]), "steel", mode="flat",
            bias=-0.2)
    sp.fill(s.poly([(3, 7), (27, 4.5), (27.5, 7.5), (3.5, 10)]), "black", mode="hcyl")
    sp.fill(s.poly([(25.5, 2.5), (31, 2), (31.5, 13), (27, 11)]), "black", radius=2)
    sp.put(s.line([(29, 12.5), (29, 21)]), RAMPS["steel"][3])
    sp.fill(s.circle(6.5, 15, 4.2), "red", radius=2.5)
    sp.fill(s.circle(6.5, 15, 1.4), "steel", radius=1)
    sp.fill(s.circle(16, 8, 1.6), "gold", radius=1)
    return sp


def saguaro():
    sp = prop(22, 38)
    s = sp.s
    ground_shadow(sp, 11, 6)
    left = s.rect(1.5, 9, 5.5, 22, r=2) | s.rect(1.5, 18.5, 10, 22.5, r=2)
    right = s.rect(16.5, 5, 20.5, 17, r=2) | s.rect(12, 13.5, 20.5, 17.5, r=2)
    trunk = s.rect(7.5, 1, 14.5, 38, r=3.5)
    for part in (left, right, trunk):
        sp.fill(part, "green", mode="vcyl", texture=0.2, clump=3, seed=31)
    for x0, x1, y0, y1 in ((9.5, 9.5, 3, 37), (12.5, 12.5, 3, 37), (3.5, 3.5, 10, 21), (18.5, 18.5, 6, 16)):
        sp.put(s.line([(x0, y0), (x1, y1)]), RAMPS["green"][1])
    rng = np.random.RandomState(9)
    ys, xs = np.nonzero(trunk | left | right)
    pick = rng.choice(len(xs), 14, replace=False)
    sp.px([(xs[i], ys[i]) for i in pick], RAMPS["cream"][4])
    sp.fill(s.circle(11, 1.8, 1.9), "pink", radius=1)
    sp.fill(s.circle(18.5, 4.5, 1.3), "pink", radius=1)
    return sp


def barrel_cactus():
    sp = prop(14, 12)
    s = sp.s
    ground_shadow(sp, 7, 6, 1.2)
    sp.fill(s.ellipse(7, 7, 6, 5), "green", mode="vcyl", radius=3, texture=0.15, seed=33)
    for x in (4, 7, 10):
        sp.put(s.line([(x, 3), (x, 11)]) & s.ellipse(7, 7, 5, 4.2), RAMPS["green"][1])
        sp.px([(x, 4), (x, 7), (x, 10)], RAMPS["cream"][4])
    for dx in (-1.6, 0, 1.6):
        sp.fill(s.circle(7 + dx, 2.2, 1.2), "orange" if dx else "gold", radius=1)
    return sp


def rock():
    sp = prop(22, 12)
    s = sp.s
    ground_shadow(sp, 10, 10)
    big = s.poly([(0.5, 12), (2, 6), (6, 2), (11, 1), (15, 4), (16.5, 8), (17, 12)])
    sp.fill(big, "orange", radius=4, bias=-0.2, texture=0.45, clump=1.6, seed=41)
    sp.put(s.line([(8, 3), (9, 6), (7.5, 9)]), RAMPS["orange"][1])
    sp.fill(s.poly([(15, 12), (16.5, 8.5), (19.5, 8), (21.5, 12)]), "orange", radius=2, bias=-0.35, texture=0.3,
            seed=42)
    return sp


def mesa():
    sp = prop(58, 26)
    s = sp.s
    outline = [(0, 26), (5, 19), (7, 13), (9, 12), (11, 5), (13, 3), (21, 2.5), (24, 1.5), (35, 2), (40, 3),
               (42, 8), (44, 10), (46, 14), (51, 19), (58, 26)]
    shape = s.poly(outline)
    sp.fill(shape, "orange", mode="vcyl", radius=10, bias=-0.05, texture=0.35, clump=2.5, seed=51)
    # Bands of rock, the cap catching the sun and scree at the foot.
    rng = np.random.RandomState(52)
    for y in (8, 12.5, 17):
        wobble = [(x, y + math.sin(x * 0.4 + y) * 0.6) for x in range(0, 59, 2)]
        sp.put(s.line(wobble) & shape & ~edge(shape), RAMPS["orange"][1])
    sp.put(s.poly([(11.5, 5), (13.5, 3.4), (21, 3), (24, 2.2), (35, 2.6), (39.5, 3.6), (40, 5)]) & ~edge(shape),
           RAMPS["orange"][4])
    scree = s.poly([(2, 26), (8, 21), (14, 22), (20, 25), (40, 25), (46, 21), (52, 21), (56, 26)])
    sp.fill(scree & shape, "orange", mode="flat", bias=-0.25, texture=0.4, clump=1, seed=53, outline=False)
    for _ in range(10):
        x, y = rng.randint(3, 55), rng.randint(22, 26)
        if shape[y, x]:
            sp.px([(x, y)], RAMPS["orange"][3])
    return sp


def tumbleweed():
    sp = prop(13, 12)
    s = sp.s
    ground_shadow(sp, 6.5, 5, 1)
    rng = np.random.RandomState(61)
    for i in range(14):
        a = rng.rand() * math.tau
        b = a + 1.5 + rng.rand() * 2
        p0 = (6.5 + math.cos(a) * 5.5, 6 + math.sin(a) * 4.8)
        p1 = (6.5 + math.cos(b) * 5.5, 6 + math.sin(b) * 4.8)
        sp.put(s.line([p0, (6.5 + rng.rand() * 2 - 1, 6 + rng.rand() * 2 - 1), p1]), RAMPS["wood"][2 + i % 3])
    return sp


def palm():
    sp = prop(32, 46)
    s = sp.s
    ground_shadow(sp, 16, 7)
    trunk = s.poly([(13.5, 46), (18, 46), (17.5, 30), (17.5, 20), (17, 10), (15, 10), (15.5, 20), (14.5, 30)])
    sp.fill(trunk, "wood", mode="vcyl", bias=0.1)
    for y in range(13, 46, 3):
        sp.put(s.line([(13.5, y + 1), (16, y), (18.5, y + 1)]) & trunk, RAMPS["wood"][1])
    for tip, mid, side in (((1, 15), (7, 7), 1), ((31, 15), (25, 7), -1), ((3, 4), (9, 3), 1), ((29, 4), (23, 3), -1),
                           ((12, 0), (14, 2), 1), ((21, 1), (19, 2), -1)):
        frond = s.line([(16, 9), mid, tip], width=2.6)
        sp.fill(frond, "leaf", mode="flat", texture=0.2, seed=int(tip[0]))
        for t in (0.35, 0.6, 0.85):
            x = 16 + (tip[0] - 16) * t
            y = 9 + (mid[1] - 9) * t * 1.4 + (tip[1] - mid[1]) * max(0, t - 0.5)
            sp.put(s.line([(x, y), (x - side * 0.8, y + 2.5)]), RAMPS["leaf"][1])
    sp.fill(s.circle(15, 10.5, 1.7) | s.circle(17.5, 11, 1.7), "brown", radius=1)
    return sp


def bush():
    sp = prop(18, 11)
    s = sp.s
    ground_shadow(sp, 9, 8, 1.2)
    leaves(sp, [(5, 6.5, 4.5), (12, 6, 5), (9, 4.5, 4)], seed=71, clump=1.6)
    sp.px([(4, 4), (12, 2), (14, 6), (7, 7)], RAMPS["pink"][3])
    sp.px([(4, 5), (12, 3)], RAMPS["pink"][1])
    return sp


def bolts(sp, points):
    """The bolts holding a sign to its post, each with a little rust streak."""
    for x, y in points:
        sp.px([(x, y)], RAMPS["steel"][4])
        sp.put(sp.s.rect(x, y + 1, x + 1, y + 2) & sp.filled, "6b3a2a", alpha=0.35)


def post_foot(sp, cx, ramp="leaf"):
    """Where a sign's post meets the ground: a soft shadow and a tuft of grass."""
    ground_shadow(sp, cx, 3.2)
    h = sp.h
    sp.px([(int(cx) - 2, h - 1), (int(cx) - 1, h - 2), (int(cx) - 1, h - 1), (int(cx) + 2, h - 1),
           (int(cx) + 2, h - 2), (int(cx) + 3, h - 1)], RAMPS[ramp][2])
    sp.px([(int(cx) - 1, h - 3), (int(cx) + 2, h - 3)], RAMPS[ramp][3])


def us_shield(sp):
    """A US route marker on an 18-wide sign: a white shield on a black plate,
    the way they look by the road. The game writes the number on."""
    s = sp.s
    sp.fill(s.rect(0, 0, 18, 15.6, r=1), "black", mode="flat", bias=-0.2)
    shield = s.poly([(2, 2), (5.5, 1), (9, 2.4), (12.5, 1), (16, 2), (16, 8.4), (12.8, 11.8), (9, 13.6),
                     (5.2, 11.8), (2, 8.4)])
    sp.put(shield, RAMPS["white"][3])
    sp.put(shield & s.rect(0, 0, 4, 20), RAMPS["white"][4])
    bolts(sp, [(9, 0), (9, 14)])
    post_foot(sp, 9)


def sign66():
    """A Route 66 shield on a post."""
    sp = prop(16, 28)
    s = sp.s
    sp.fill(s.rect(7, 12, 9.5, 28), "wood", mode="vcyl")
    # The old US 66 shield on its black plate, with the band across the top.
    sp.fill(s.rect(0, 0, 16, 15.6, r=1), "black", mode="flat", bias=-0.2)
    shield = s.poly([(1.6, 1.8), (5, 0.9), (8, 2.2), (11, 0.9), (14.4, 1.8), (14.4, 8.4), (11.6, 11.8), (8, 13.6),
                     (4.4, 11.8), (1.6, 8.4)])
    sp.put(shield, RAMPS["white"][3])
    sp.put(shield & s.rect(0, 0, 3.6, 20), RAMPS["white"][4])
    sp.put(shield & s.rect(2.5, 3, 13.5, 4.6), RAMPS["black"][2])
    bolts(sp, [(8, 0), (8, 14)])
    post_foot(sp, 8)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp


def sign101():
    """A US 101 shield on a post, for the Pacific coast."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp


def fir():
    """A tall Douglas fir, for the Pacific Northwest."""
    sp = prop(22, 48)
    s = sp.s
    sp.fill(s.rect(9.5, 38, 12.5, 48), "wood", mode="vcyl")
    tree = s.empty()
    for i in range(5):
        top = 1 + i * 7.5
        width = 4 + i * 2
        tree |= s.poly([(11, top), (11 + width, top + 11), (11 - width, top + 11)])
    sp.fill(tree, "green", mode="vcyl", texture=0.35, clump=1.5, seed=7, radius=4)
    ground_shadow(sp, 11, 7)
    return sp


def fern():
    sp = prop(16, 9)
    s = sp.s
    for tip in [(1, 3), (4, 0.5), (8, 0), (12, 0.5), (15, 3)]:
        sp.fill(s.line([(8, 9), tip], width=1.6), "leaf", mode="flat")
    sp.px([(3, 4), (6, 2), (10, 2), (13, 4)], RAMPS["leaf"][3])
    return sp


def lighthouse():
    sp = prop(16, 44)
    s = sp.s
    tower = s.poly([(4, 44), (5.5, 12), (10.5, 12), (12, 44)])
    sp.fill(tower, "white", mode="vcyl")
    for y0 in (16, 26, 36):
        sp.fill(tower & s.rect(0, y0, 16, y0 + 4), "red", mode="vcyl", outline=False)
    sp.fill(s.rect(4.5, 6, 11.5, 12), "glass", mode="vcyl")
    sp.px([(7, 8), (8, 8)], RAMPS["gold"][4])
    sp.fill(s.poly([(3.5, 6.5), (8, 1), (12.5, 6.5)]), "red")
    sp.fill(s.rect(3, 11.5, 13, 13.5), "black", mode="hcyl")
    ground_shadow(sp, 8, 6)
    return sp


def pole():
    sp = prop(14, 42)
    s = sp.s
    sp.fill(s.rect(6, 2, 8.5, 42), "wood", mode="vcyl")
    sp.fill(s.rect(1, 4, 13, 6), "wood", mode="hcyl")
    sp.px([(2, 3), (7, 3), (12, 3)], RAMPS["steel"][3])
    return sp


def birch(season="summer"):
    """A white birch, for the north woods."""
    sp = prop(18, 40)
    s = sp.s
    ground_shadow(sp, 9, 5)
    trunk = s.poly([(8, 40), (10.8, 40), (10.2, 10), (8.6, 10)])
    sp.fill(trunk, "white", mode="vcyl")
    for x, y in [(9, 14), (10, 19), (8, 24), (10, 29), (9, 34), (8, 37)]:
        sp.px([(x, y), (x + 1, y)], RAMPS["black"][2])
    canopy(sp, [(9, 9, 6), (4.5, 13, 4), (14, 12, 4.5), (9, 4, 4)], season, (9.5, 12), ramp="green", autumn="gold",
           seed=81, clump=1.8)
    return sp


def cypress():
    """A bald cypress with Spanish moss, for the delta."""
    sp = prop(30, 44)
    s = sp.s
    ground_shadow(sp, 15, 11)
    trunk = s.poly([(8, 44), (22, 44), (18, 37), (17, 16), (13, 16), (12, 37)])
    sp.fill(trunk, "wood", mode="vcyl", texture=0.3, seed=82)
    for x in (4, 26):
        sp.fill(s.poly([(x - 1.5, 44), (x, 40), (x + 1.5, 44)]), "wood", mode="flat")
    leaves(sp, [(15, 10, 8), (7, 14, 5.5), (23, 13, 6), (15, 4, 5.5)], ramp="green", seed=83, clump=1.6)
    for i, x in enumerate((5, 9, 12, 19, 22, 26)):
        length = 6 + (i * 3) % 5
        sp.put(s.line([(x, 14), (x + 0.4, 14 + length)]), "9aa889")
        sp.put(s.line([(x + 0.8, 15), (x + 1, 14 + length * 0.7)]), "6f7d62")
    return sp


def cotton():
    sp = prop(14, 12)
    s = sp.s
    for tip in [(3, 3), (7, 1), (11, 3)]:
        sp.put(s.line([(7, 12), tip]), RAMPS["brown"][2])
    sp.fill(s.ellipse(4, 7, 2.2, 1.2) | s.ellipse(10.5, 7.5, 2.2, 1.2), "leaf", mode="flat", outline=False)
    for x, y in [(3, 3), (7, 1.5), (11, 3), (5, 6)]:
        sp.fill(s.circle(x, y, 1.6), "white", radius=1, bias=0.15)
    return sp


def sign_grr():
    """The Great River Road's green sign with a white pilot's wheel."""
    sp = prop(16, 28)
    s = sp.s
    sp.fill(s.rect(7, 12, 9.5, 28), "wood", mode="vcyl")
    sp.fill(s.rect(1, 0, 15, 13, r=1), "green", mode="flat")
    wheel_shape = s.circle(8, 6.5, 3.8) & ~s.circle(8, 6.5, 2.7) | s.circle(8, 6.5, 1.1)
    for i in range(8):
        a = i * math.pi / 4
        wheel_shape |= s.line([(8 + 2.5 * math.cos(a), 6.5 + 2.5 * math.sin(a)),
                               (8 + 5.2 * math.cos(a), 6.5 + 5.2 * math.sin(a))])
    sp.put(wheel_shape & s.rect(1.5, 0.5, 14.5, 12.5), "ffffff")
    board = s.rect(1, 0, 15, 13, r=1)
    sp.put(edge(board & ~edge(board)) & ~wheel_shape, RAMPS["white"][3])
    bolts(sp, [(8, 1)])
    post_foot(sp, 8)
    return sp


def maple(season="summer"):
    """A sugar maple, for New England: blazing orange and red in autumn."""
    sp = prop(26, 36)
    s = sp.s
    ground_shadow(sp, 13, 8)
    sp.fill(s.poly([(11.5, 36), (14.5, 36), (14, 18), (12, 18)]), "wood", mode="vcyl")
    canopy(sp, [(13, 13, 9), (6, 17, 5.5), (20, 16, 6), (13, 6, 6)], season, (13, 18), seed=91, clump=1.8)
    if season == "autumn":
        sp.px([(5, 13), (19, 9), (22, 19), (9, 7)], RAMPS["red"][3])
    return sp


def church():
    """A white New England church with a tall steeple."""
    sp = prop(26, 48)
    s = sp.s
    ground_shadow(sp, 13, 12)
    sp.fill(s.rect(3, 30, 23, 48), "white", mode="vcyl")
    sp.fill(s.poly([(1.5, 31), (13, 23), (24.5, 31)]), "black", mode="flat")
    sp.fill(s.rect(9.5, 12, 16.5, 30), "white", mode="vcyl")
    sp.fill(s.poly([(9, 12.5), (13, 0), (17, 12.5)]), "white", mode="vcyl")
    sp.fill(s.rect(11, 15, 15, 19, r=1.5), "black", mode="flat")
    for x in (6, 17):
        sp.fill(s.rect(x, 34, x + 3, 40, r=1), "glass", mode="vcyl")
    sp.fill(s.rect(11, 39, 15, 48, r=1), "brown", mode="vcyl")
    return sp


def stonewall():
    sp = prop(24, 8)
    s = sp.s
    for i, (x, y, w) in enumerate([(1, 4.5, 4), (6, 5, 5), (12, 4.5, 4), (17, 5, 5.5), (3.5, 1.5, 4), (9, 2, 4.5),
                                    (14.5, 1.5, 4), (19.5, 2, 3.5)]):
        sp.fill(s.ellipse(x + w / 2, y + 1, w / 2 + 0.4, 1.9), "steel", radius=1.5, bias=-0.1 + (i % 3) * 0.08)
    return sp


def sign90():
    """A blue Interstate shield with its red top."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    shield = s.poly([(1, 1), (5, 0.3), (9, 1.5), (13, 0.3), (17, 1), (17, 7), (14, 11.5), (9, 14), (4, 11.5), (1, 7)])
    sp.fill(shield, "blue", mode="flat")
    inner = shield & ~edge(shield)
    sp.put(inner & s.above(4) & ~edge(inner), RAMPS["red"][2])
    sp.put(edge(inner), RAMPS["white"][4])
    bolts(sp, [(9, 2), (9, 12)])
    post_foot(sp, 9)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp


def sign_brp():
    """A brown wooden Blue Ridge Parkway sign with carved letters."""
    sp = prop(22, 18)
    s = sp.s
    for x in (3, 17):
        sp.fill(s.rect(x, 8, x + 2, 18), "wood", mode="vcyl")
    board = s.rect(0.5, 1, 21.5, 10, r=1)
    sp.fill(board, "brown", mode="flat", texture=0.25, seed=95)
    sp.put(edge(board) & ~s.empty(), RAMPS["brown"][0])
    for y, xs in ((3.5, range(2, 20, 2)), (6.5, range(4, 18, 2))):
        sp.px([(x, int(y)) for x in xs], RAMPS["cream"][3])
    bolts(sp, [(4, 2), (18, 2)])
    for x in (4, 18):
        post_foot(sp, x)
    return sp


def cabin():
    """A log cabin with a stone chimney, like the old mills and homesteads on the Parkway."""
    sp = prop(30, 24)
    s = sp.s
    ground_shadow(sp, 15, 13)
    walls = s.rect(3, 11, 25, 24)
    sp.fill(walls, "wood", mode="flat", texture=0.2, seed=96)
    for y in range(12, 24, 2):
        sp.put(walls & s.rect(0, y, 40, y + 0.6), RAMPS["wood"][1])
    sp.fill(s.poly([(0.5, 12), (14, 3), (27.5, 12)]), "brown", mode="flat", texture=0.3, seed=97)
    sp.fill(s.rect(23, 2, 28, 24), "steel", mode="flat", texture=0.5, clump=1.2, seed=98)
    sp.fill(s.rect(7, 14, 11, 18), "glass", mode="flat")
    sp.fill(s.rect(15, 15, 19.5, 24), "brown", mode="vcyl")
    return sp


def sign_mm():
    """A little green Florida Keys mile marker on its post."""
    sp = prop(8, 20)
    s = sp.s
    sp.fill(s.rect(3, 9, 5, 20), "steel", mode="vcyl")
    board = s.rect(0.5, 0.5, 7.5, 10, r=0.8)
    sp.fill(board, "green", mode="flat")
    sp.put(edge(board) & ~s.empty(), RAMPS["white"][4])
    sp.px([(2, 3), (3, 3), (4, 3), (5, 3)], WHITE)
    sp.px([(3, 6), (4, 6), (3, 7), (4, 7)], WHITE)
    post_foot(sp, 4, "sage")
    return sp


def mangrove():
    """A mangrove: a round green crown on a tangle of stilt roots."""
    sp = prop(26, 26)
    s = sp.s
    for x0, x1 in ((4, 9), (8, 12), (13, 13), (18, 14), (22, 16)):
        sp.put(s.line([(x0, 26), (x0 + (x1 - x0) * 0.5, 20), (x1, 15)], 0.9), RAMPS["wood"][1])
    sp.fill(s.rect(12, 12, 14.5, 18), "wood", mode="vcyl")
    leaves(sp, [(13, 9, 7), (7, 11, 4.5), (19, 10, 5), (13, 5, 5)], ramp="green", seed=161)
    return sp


def marker():
    """A channel marker standing in the water: a green daymark on a piling."""
    sp = prop(10, 26)
    s = sp.s
    sp.fill(s.rect(3.5, 7, 6.5, 26), "wood", mode="vcyl")
    board = s.rect(0.5, 0.5, 9.5, 9.5)
    sp.fill(board, "green", mode="flat")
    sp.put(edge(board) & ~s.empty(), RAMPS["white"][4])
    sp.px([(4, 3), (5, 3), (5, 4), (5, 5), (5, 6)], WHITE)
    return sp


def pelican():
    """A brown pelican perched on top of an old piling."""
    sp = prop(16, 26)
    s = sp.s
    sp.fill(s.rect(3, 14, 8, 26), "wood", mode="vcyl")
    sp.put(s.rect(2.6, 13.4, 8.4, 14.6), RAMPS["wood"][3])
    sp.fill(s.ellipse(5.5, 10.5, 4.6, 3.4) | s.poly([(0.5, 9), (3, 8.5), (3, 12)]), "brown", radius=2)
    sp.put(s.poly([(3.5, 9), (8.5, 8.6), (6.5, 11)]), RAMPS["brown"][3])
    sp.fill(s.line([(8.2, 9), (9.2, 4.5)], 1.6), "cream", mode="flat")
    sp.fill(s.circle(9.6, 3.4, 2.2), "white", radius=1, bias=0.1)
    sp.put(s.poly([(10.8, 2.8), (15.6, 6.4), (15.2, 7.4), (10.8, 5.2)]), RAMPS["orange"][3])
    sp.put(s.poly([(10.8, 5.0), (15.2, 7.4), (12, 7.6)]), RAMPS["orange"][1])
    sp.px([(9.5, 2.5)], OUTLINE)
    sp.put(s.line([(4.5, 13.5), (4.5, 14)], 0.6) | s.line([(6.5, 13.5), (6.5, 14)], 0.6), RAMPS["orange"][1])
    return sp


def umbrella():
    """A striped beach umbrella in the sand."""
    sp = prop(22, 22)
    s = sp.s
    ground_shadow(sp, 11, 8)
    sp.put(s.line([(11, 6), (12, 22)], 0.9), RAMPS["white"][2])
    canopy = s.ellipse(11, 7, 10.5, 5.5) & s.above(7.5)
    sp.fill(canopy, "red", mode="flat")
    for k in range(-2, 3, 2):
        sp.put(canopy & s.poly([(11 + k * 2.2 - 1.1, 7.5), (11 + k * 2.2 + 1.1, 7.5), (11 + k * 0.6, 1.5)]), RAMPS["white"][4])
    sp.put(edge(canopy) & ~s.empty(), OUTLINE)
    return sp


def flamingo():
    sp = prop(12, 22)
    s = sp.s
    ground_shadow(sp, 6, 3)
    sp.put(s.line([(6, 13), (6, 22)], 0.6) | s.line([(7, 13), (9, 17), (7, 18)], 0.6), RAMPS["pink"][1])
    sp.fill(s.ellipse(6.5, 11, 4, 2.6), "pink", radius=2)
    sp.fill(s.poly([(3.5, 10.5), (2.2, 4), (3.6, 4), (4.8, 10)]), "pink", mode="flat")
    sp.fill(s.circle(3, 3.2, 1.6), "pink", radius=1, bias=0.1)
    sp.put(s.poly([(4.2, 3.2), (6.4, 4.4), (4.4, 4.8)]), RAMPS["black"][2])
    sp.px([(2.5, 2.5)], OUTLINE)
    return sp


# Holiday props (scripts/scenery.gd puts them by the road on the day).

def snowman():
    sp = prop(16, 24)
    s = sp.s
    ground_shadow(sp, 8, 6)
    sp.fill(s.circle(8, 18, 5.6), "white", radius=4)
    sp.fill(s.circle(8, 10.2, 4.2), "white", radius=3)
    sp.fill(s.circle(8, 4.6, 3.2), "white", radius=2)
    sp.fill(s.rect(5, 0, 11, 2.6) | s.rect(3.8, 2.2, 12.2, 3.2), "black", mode="flat")
    sp.px([(7, 4), (9, 4)], OUTLINE)
    sp.put(s.poly([(8, 5), (11.5, 5.6), (8, 6.2)]), RAMPS["orange"][3])
    sp.fill(s.rect(4.5, 7.2, 11.5, 8.6), "red", mode="hcyl")
    sp.fill(s.rect(9.5, 7.5, 11.2, 12), "red", mode="flat")
    for y in (9.5, 12, 14.5):
        sp.px([(8, y)], OUTLINE)
    sp.put(s.line([(4, 10), (0.5, 6.5)], 0.8), RAMPS["wood"][1])
    sp.put(s.line([(12, 10), (15.5, 7)], 0.8), RAMPS["wood"][1])
    return sp


def pumpkin():
    sp = prop(14, 11)
    s = sp.s
    ground_shadow(sp, 7, 6)
    body = s.ellipse(4.5, 6.5, 4, 4) | s.ellipse(9.5, 6.5, 4, 4) | s.ellipse(7, 6.5, 4.5, 4.2)
    sp.fill(body, "orange", radius=3)
    for x in (4.8, 9.2):
        sp.put(body & s.rect(x, 3, x + 0.6, 10) & ~edge(body), RAMPS["orange"][1])
    sp.fill(s.rect(6.3, 0.5, 7.8, 3), "green", mode="flat")
    # A carved face (lit from inside after dark: see LAMPS in scenery.gd).
    face = s.poly([(4, 5), (5.8, 5), (4.9, 3.9)]) | s.poly([(8.2, 5), (10, 5), (9.1, 3.9)]) | \
        s.poly([(4, 7.2), (10, 7.2), (9, 9), (5, 9)])
    sp.put(face, RAMPS["brown"][0])
    return sp


def flag():
    """Stars and stripes on a flagpole, for the Fourth of July."""
    sp = prop(18, 40)
    s = sp.s
    sp.fill(s.rect(1.5, 1.5, 3, 40), "steel", mode="vcyl")
    sp.fill(s.circle(2.25, 1.2, 1.2), "gold", radius=1)
    cloth = s.poly([(3, 3), (17, 3.5), (17, 13.5), (3, 13)])
    sp.fill(cloth, "white", mode="flat", outline=False)
    for i in range(0, 7):
        y = 3 + i * 1.5
        sp.put(cloth & s.rect(3, y, 18, y + 0.75), RAMPS["red"][2])
    sp.put(cloth & s.rect(3, 3, 9.5, 8.2), RAMPS["blue"][2])
    sp.px([(5, 4), (7, 4), (6, 5), (8, 5), (5, 6), (7, 6)], WHITE)
    sp.put(edge(cloth), OUTLINE)
    return sp


SNOW = rgba("f4f8ff")
SNOW_SHADE = rgba("c9dcf2")


def arch():
    """A sandstone arch: a great span of red rock with the sky through it."""
    sp = prop(44, 34)
    s = sp.s
    ground_shadow(sp, 22, 18)
    rock = s.poly([(1, 34), (3, 20), (6, 9), (12, 3), (22, 1), (32, 3), (38, 9), (41, 20), (43, 34)])
    rock &= ~(s.ellipse(22, 25, 12.5, 15) & s.above(34.5))
    rock |= s.poly([(0, 34), (2, 28), (8, 30), (10, 34)]) | s.poly([(34, 34), (36, 29), (42, 28), (44, 34)])
    sp.fill(rock, "rust", mode="vcyl", radius=8, texture=0.35, clump=2, seed=181)
    for y in (6, 11):
        wobble = [(x, y + math.sin(x * 0.5) * 0.5) for x in range(0, 45, 2)]
        sp.put(s.line(wobble) & rock & ~edge(rock), RAMPS["rust"][1])
    sp.put(s.poly([(10, 4), (12, 3), (22, 1.5), (32, 3), (34, 4.5), (22, 3)]) & rock & ~edge(rock), RAMPS["rust"][4])
    return sp


def hoodoo():
    """Hoodoos: thin orange spires of rock, each with a cap of harder stone."""
    sp = prop(24, 36)
    s = sp.s
    ground_shadow(sp, 12, 11)
    for i, (x, top, w) in enumerate([(5, 12, 3.2), (12.5, 2, 4), (19, 9, 3)]):
        spire = s.poly([(x - w - 1.5, 36), (x - w, top + 18), (x - w + 0.8, top + 10), (x - w * 0.6, top + 3),
                        (x + w * 0.6, top + 3), (x + w - 0.8, top + 10), (x + w, top + 18), (x + w + 1.5, 36)])
        sp.fill(spire, "orange", mode="vcyl", radius=3, bias=-0.05 * i, texture=0.3, clump=1.4, seed=182 + i)
        for y in range(int(top) + 7, 34, 5):
            sp.put(spire & s.rect(0, y, 30, y + 0.8) & ~edge(spire), RAMPS["cream"][3])
        sp.fill(s.ellipse(x, top + 2, w + 0.8, 2.2), "cream", radius=1.5, bias=-0.1, texture=0.3, seed=185 + i)
    return sp


def juniper():
    """A twisted Utah juniper, low and blue-green."""
    sp = prop(22, 18)
    s = sp.s
    ground_shadow(sp, 11, 8)
    sp.fill(s.line([(9, 18), (10, 13), (8, 9)], 1.6) | s.line([(10, 14), (14, 10)], 1.2), "wood", mode="flat")
    leaves(sp, [(7, 8, 5), (14, 7, 5), (11, 4.5, 4), (17, 10, 3.5)], ramp="sage", seed=186, clump=1.6)
    sp.px([(6, 6), (13, 5), (16, 8), (9, 9)], RAMPS["blue"][4])
    return sp


def sage():
    """A clump of silvery sagebrush."""
    sp = prop(14, 8)
    s = sp.s
    ground_shadow(sp, 7, 6, 1.1)
    leaves(sp, [(4, 5, 3.4), (9.5, 4.5, 3.8), (7, 3.5, 3)], ramp="sage", seed=187, clump=1.2)
    sp.px([(3, 3), (8, 2), (11, 4)], RAMPS["sage"][4])
    return sp


def wildflowers():
    """Desert wildflowers after the spring rains: orange globemallow, yellow
    brittlebush and purple lupine."""
    sp = prop(20, 10)
    s = sp.s
    ground_shadow(sp, 10, 8, 1.1)
    leaves(sp, [(4, 7, 3), (10, 6.5, 3.6), (16, 7, 3.2)], ramp="sage", seed=191, clump=1.2)
    for x in (2.5, 6, 14.5):
        sp.put(s.rect(x, 1.5, x + 0.6, 6), RAMPS["leaf"][2])
    sp.fill(s.rect(2, 1, 3.6, 3.5, r=0.6) | s.rect(14, 0.5, 15.6, 3, r=0.6), "purple", mode="flat", outline=False)
    sp.px([(5, 3), (6, 2), (7, 3), (12, 4), (13, 3), (17, 4), (18, 3)], RAMPS["orange"][3])
    sp.px([(9, 3), (10, 2), (11, 3), (9, 4), (16, 5), (3, 5), (19, 5)], RAMPS["gold"][4])
    return sp


def sign12():
    """A Utah state route sign: a white beehive with the road's number."""
    sp = prop(16, 26)
    s = sp.s
    sp.fill(s.rect(6.8, 12, 9.2, 26), "steel", mode="vcyl")
    hive = s.poly([(1, 13), (1.5, 9), (3, 5), (5.5, 2.2), (8, 1), (10.5, 2.2), (13, 5), (14.5, 9), (15, 13)])
    sp.fill(hive, "white", mode="flat")
    sp.put(edge(hive), OUTLINE)
    # The beehive's courses, faint, and the bolts.
    for y in (5, 9):
        sp.put(hive & ~edge(hive) & s.rect(0, y, 16, y + 0.9), RAMPS["white"][2], alpha=0.5)
    bolts(sp, [(8, 3), (8, 11)])
    post_foot(sp, 8)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp



# The camp the buddy pitches by the road when it stops for the night (see
# Camp in scripts/camp.gd): a little A-frame tent, open with the door
# tied back while it sits up by the fire, zipped shut once it turns in,
# and the logs of the campfire (the flames are drawn by the game).
def camp_tent(shut):
    sp = Sprite(32, 24)
    s = sp.s
    ground_shadow(sp, 16, 15)
    tent = s.poly([(2, 23.5), (15, 3), (17, 3), (30, 23.5)])
    sp.fill(tent, "orange", mode="hcyl", bias=0.05, texture=0.15, seed=1201)
    # The ridge seam and the guy lines out to their pegs.
    sp.put(s.line([(16, 3), (16, 23)], 0.5) & tent, RAMPS["orange"][1])
    sp.put(s.line([(15, 3), (13.5, 1)], 0.6), RAMPS["wood"][2])
    door = s.poly([(10.5, 23.5), (16, 9), (21.5, 23.5)])
    if shut:
        sp.put(door & ~edge(tent), RAMPS["orange"][2])
        sp.put(s.line([(16, 9.5), (16, 23)], 0.5), RAMPS["steel"][3])
    else:
        sp.put(door, RAMPS["navy"][0])
        # The flap tied back to one side.
        sp.fill(s.poly([(16, 9), (21.5, 23.5), (23.5, 22), (17.5, 10)]), "orange", mode="flat", bias=0.25, outline=False)
        sp.put(s.ellipse(15, 22.4, 3.4, 1.1) & door, RAMPS["red"][2])  # the sleeping bag inside
    for x, y in ((0.6, 23.5), (31.4, 23.5)):
        sp.put(s.rect(x - 0.5, y - 1, x + 0.5, y), RAMPS["wood"][1])
    return sp


def camp_logs():
    sp = Sprite(16, 8)
    s = sp.s
    # A ring of stones round two crossed logs.
    for x in (1.5, 4.5, 11.5, 14.5):
        sp.fill(s.ellipse(x, 6.4, 1.6, 1.2), "steel", radius=1, bias=0.05)
    sp.fill(s.line([(3, 6.6), (13, 3.6)], 1.8), "wood", mode="hcyl", bias=-0.05)
    sp.fill(s.line([(3.4, 3.6), (12.6, 6.6)], 1.8), "brown", mode="hcyl")
    sp.put(s.ellipse(8, 5.2, 2.4, 1), RAMPS["orange"][3])
    sp.fill(s.ellipse(8, 7, 2, 1), "steel", radius=1, bias=-0.1)
    return sp


def heart_sign():
    """A yard sign with a big red heart, for Valentine's Day."""
    sp = prop(16, 24)
    s = sp.s
    ground_shadow(sp, 8, 4)
    sp.fill(s.rect(7.2, 12, 8.8, 24), "wood", mode="vcyl")
    heart = s.circle(5, 6, 3.6) | s.circle(11, 6, 3.6) | s.poly([(1.6, 7.2), (14.4, 7.2), (8, 14.5)])
    sp.fill(heart, "red", radius=4)
    sp.put(s.circle(4.4, 5, 1.1) & heart, RAMPS["red"][4])
    sp.put(s.circle(11.6, 8.5, 0.6) & heart, RAMPS["pink"][3])
    return sp


def pot_of_gold():
    """A black pot heaped with gold coins and a little rainbow rising out of
    it, for St. Patrick's Day."""
    sp = prop(22, 22)
    s = sp.s
    ground_shadow(sp, 11, 6)
    bands = ["red", "orange", "gold", "green", "blue", "purple"]
    for i, band in enumerate(bands):
        r = 10.5 - i * 0.9
        arc = s.ellipse(18, 15, r, r) & ~s.ellipse(18, 15, r - 0.9, r - 0.9) & s.rect(0, 0, 22, 13) & s.rect(0, 0, 18, 22)
        sp.put(arc, RAMPS[band][3])
    pot = s.ellipse(9, 17.5, 5.5, 4.2) & s.rect(0, 14, 22, 22)
    sp.fill(pot, "black", radius=4)
    sp.fill(s.rect(3, 13.4, 15, 14.8, r=0.6), "black", mode="hcyl")
    coins = s.ellipse(9, 13.4, 5, 1.8) & s.rect(0, 11, 22, 13.6)
    sp.fill(coins, "gold", radius=2)
    sp.px([(6, 12), (9, 11), (12, 12), (8, 12)], RAMPS["gold"][4])
    return sp


def cornshock():
    """A shock of dried corn stalks tied round the middle, with a pumpkin
    and gourds at its foot, for Thanksgiving."""
    sp = prop(20, 30)
    s = sp.s
    ground_shadow(sp, 10, 8)
    bundle = s.poly([(8.5, 1), (11.5, 1), (12.5, 14), (17, 29), (3, 29), (7.5, 14)])
    sp.fill(bundle, "tan", mode="vcyl", texture=0.35, seed=321)
    for x0, x1 in ((9.2, 6), (10, 9.5), (10.8, 13), (9.6, 4.5), (10.4, 15.5)):
        sp.put(s.line([(x0, 3), (x1, 28)], 0.4) & bundle & ~edge(bundle), RAMPS["tan"][1])
    for x, y, d in ((8, 6, -1), (12, 9, 1), (7.5, 19, -1), (13.5, 21, 1)):
        leaf = s.line([(x, y + 3), (x + d * 3.5, y - 0.5)], 1.0)
        sp.fill(leaf, "tan", mode="flat", bias=0.15)
    sp.fill(s.rect(6.8, 13.6, 13.2, 15.4), "brown", mode="hcyl")
    sp.fill(s.ellipse(6, 26.5, 3.6, 3), "orange", radius=3)
    sp.put(s.rect(5.6, 22.6, 6.6, 24), RAMPS["green"][1])
    sp.fill(s.ellipse(14, 27.5, 2.4, 2), "gold", radius=2)
    sp.fill(s.ellipse(17.2, 28, 1.8, 1.6), "green", radius=1)
    return sp


def balloons():
    """Three balloons tied to a post, for your buddy's birthday."""
    sp = prop(16, 30)
    s = sp.s
    ground_shadow(sp, 8, 3)
    sp.fill(s.rect(7.2, 20, 8.8, 30), "wood", mode="vcyl")
    for cx, cy, colour in ((4.5, 6, "red"), (11.5, 5, "blue"), (8, 10.5, "gold")):
        sp.put(s.line([(cx, cy + 4), (8, 20.5)], 0.35), RAMPS["white"][1])
        sp.fill(s.ellipse(cx, cy, 3.2, 3.8), colour, radius=3)
        sp.put(s.poly([(cx - 0.8, cy + 4.4), (cx + 0.8, cy + 4.4), (cx, cy + 3.4)]), RAMPS[colour][1])
        sp.put(s.circle(cx - 1.1, cy - 1.4, 0.8), RAMPS[colour][4])
    return sp


def save_prop(sp, name):
    """Saves a prop, and beside it <name>_snow.png: snow lying on every top
    edge, two pixels deep, drawn over the prop when it's snowing."""
    folder = os.path.join(ROOT, "scenery")
    sp.save_flat(os.path.join(folder, name + ".png"))
    out = sp.paint.copy()
    sel = sp.lines[..., 3] > 0
    out[sel] = sp.lines[sel]
    solid = out[..., 3] >= 200
    above = np.zeros_like(solid)
    above[1:] = solid[:-1]
    top = solid & ~above
    second = np.zeros_like(top)
    second[1:] = top[:-1]
    second &= solid
    snow = np.zeros_like(out)
    snow[top] = SNOW
    snow[second & ~top] = SNOW_SHADE
    write_png(os.path.join(folder, name + "_snow.png"), snow)


def shack():
    """A grey-shingled lobster shack with buoys hung on the wall."""
    sp = prop(30, 24)
    s = sp.s
    ground_shadow(sp, 15, 13)
    walls = s.rect(3, 10, 27, 24)
    sp.fill(walls, "steel", mode="flat", texture=0.3, seed=181)
    for y in range(11, 24, 2):
        sp.put(walls & s.rect(0, y, 40, y + 0.5), RAMPS["steel"][1], alpha=0.6)
    sp.fill(s.poly([(0.5, 11), (15, 2), (29.5, 11)]), "red", mode="flat", texture=0.2, seed=182)
    sp.fill(s.rect(6, 14, 10, 18), "glass", mode="flat")
    sp.fill(s.rect(19, 15, 23.5, 24), "white", mode="vcyl")
    for i, (x, ramp) in enumerate(((12, "gold"), (14.5, "red"), (17, "white"), (25, "cyan"))):
        b = s.ellipse(x, 18 + (i % 2), 1, 1.8)
        sp.fill(b, ramp, radius=1, bias=0.1)
        sp.put(b & s.rect(0, 18.4 + (i % 2), 40, 19 + (i % 2)), RAMPS["red" if ramp != "red" else "white"][2])
    return sp


def traps():
    """Lobster traps stacked on the dock, a buoy on top."""
    sp = prop(22, 18)
    s = sp.s
    ground_shadow(sp, 11, 10)
    for i, (x, y) in enumerate(((1, 10), (11, 10), (6, 3))):
        trap = s.rect(x, y, x + 10, y + 8, r=0.6)
        sp.fill(trap, "leaf" if i != 1 else "gold", mode="flat", bias=0.05)
        ramp = RAMPS["leaf" if i != 1 else "gold"]
        for k in range(1, 5):
            sp.put(trap & s.rect(x + k * 2, y, x + k * 2 + 0.5, y + 8), ramp[1])
        sp.put(trap & s.rect(x, y + 3.8, x + 10, y + 4.4), ramp[1])
    buoy = s.ellipse(18.5, 6, 2, 3.2)
    sp.fill(buoy, "red", radius=2)
    sp.put(buoy & s.rect(0, 5.6, 40, 6.8), RAMPS["white"][4])
    return sp


def sign_us1():
    """A US 1 shield on a post, for the Atlantic coast."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp


def covered_bridge():
    """A red covered bridge over a creek, on stone abutments."""
    sp = prop(44, 22)
    s = sp.s
    # The creek under it, and the stone at each end.
    sp.fill(s.ellipse(22, 20.5, 16, 1.8), "cyan", mode="flat", outline=False)
    for x in (1, 37):
        sp.fill(s.rect(x, 13, x + 6, 22, r=0.6), "steel", mode="flat", texture=0.35, seed=201 + x)
    walls = s.rect(3, 7, 41, 15.5)
    sp.fill(walls, "red", mode="flat", texture=0.25, clump=1.0, seed=203)
    for x in range(5, 40, 2):
        sp.put(walls & s.rect(x, 7, x + 0.5, 15.5), RAMPS["red"][1], alpha=0.7)
    # A long window under the eaves, dark inside.
    sp.fill(s.rect(9, 9, 35, 10.6), "black", mode="flat", outline=False)
    roof = s.poly([(1, 7.5), (5, 2), (39, 2), (43, 7.5)])
    sp.fill(roof, "steel", mode="flat", bias=-0.15, texture=0.2, seed=204)
    sp.put(roof & s.rect(0, 6.6, 44, 7.6), RAMPS["steel"][1])
    # The portal's white trim at the near end.
    sp.put(s.rect(3, 7, 4, 15.5) | s.rect(40, 7, 41, 15.5), RAMPS["white"][3])
    return sp


def cider_stand():
    """A farm stand in the fall: an awning, crates of apples, a jug of cider,
    pumpkins and a sign."""
    sp = prop(30, 22)
    s = sp.s
    ground_shadow(sp, 15, 14)
    for x in (2, 26):
        sp.fill(s.rect(x, 6, x + 1.5, 22), "wood", mode="vcyl")
    awning = s.poly([(0.5, 7), (2, 2), (28, 2), (29.5, 7)])
    sp.fill(awning, "white", mode="flat", outline=False)
    for i, x in enumerate(range(1, 29, 4)):
        sp.put(awning & s.rect(x, 0, x + 2, 8), RAMPS["red"][2])
    sp.fill(s.rect(3, 13, 27, 18), "wood", mode="flat", texture=0.25, seed=211)
    for x in (4, 11, 18):
        sp.put(s.rect(x, 12, x + 6, 13.4), RAMPS["wood"][1])
        sp.px([(x + 1, 11), (x + 3, 11), (x + 5, 11), (x + 2, 10), (x + 4, 10)],
              RAMPS["red" if x != 11 else "gold"][3])
    sp.fill(s.rect(23, 8.5, 25.5, 13, r=0.6), "brown", mode="flat")
    sp.put(s.rect(23.6, 8, 24.9, 8.6), RAMPS["white"][3])
    for x in (6, 15):
        b = s.ellipse(x, 20, 2.6, 2)
        sp.fill(b, "orange", radius=2)
        sp.put(s.rect(x - 0.3, 17.4, x + 0.4, 18.4), RAMPS["green"][2])
    sp.fill(s.rect(19, 18.5, 27, 22), "cream", mode="flat")
    sp.put(s.rect(20, 19.6, 26, 20.2) | s.rect(20, 20.8, 24, 21.4), RAMPS["red"][1])
    return sp


def ice_cream():
    """A summer ice-cream stand: a pink and white striped awning, a big cone
    on the roof for a sign, tubs in the counter and a striped stool."""
    sp = prop(30, 30)
    s = sp.s
    ground_shadow(sp, 15, 14)
    # The cone on the roof: a big waffle cone with a pink and a mint scoop.
    cone = s.poly([(10.5, 7), (19.5, 7), (15, 12.5)])
    sp.fill(cone, "tan", mode="flat", bias=0.15)
    for k in range(-2, 3):
        sp.put(cone & s.line([(15 + k * 2.2 - 2, 7), (15 + k * 2.2 + 2, 12)], 0.45), RAMPS["brown"][2])
        sp.put(cone & s.line([(15 + k * 2.2 + 2, 7), (15 + k * 2.2 - 2, 12)], 0.45), RAMPS["brown"][2])
    sp.fill(s.circle(15, 5.3, 3.4) & ~s.rect(0, 7.2, 30, 9), "pink", radius=3.4)
    sp.fill(s.circle(15, 2.6, 2.4), "green", radius=2.4, bias=0.35)
    sp.px([(14, 0), (16, 1)], RAMPS["red"][2])
    for x in (2, 26):
        sp.fill(s.rect(x, 14, x + 1.5, 30), "white", mode="vcyl")
    awning = s.poly([(0.5, 17), (2, 11.5), (28, 11.5), (29.5, 17)])
    sp.fill(awning, "white", mode="flat", outline=False)
    for x in range(1, 29, 4):
        sp.put(awning & s.rect(x, 10, x + 2, 18), RAMPS["pink"][2])
    # Scalloped edge.
    for x in range(1, 29, 3):
        sp.put(s.circle(x + 1.5, 17, 1.2) & ~s.rect(0, 0, 30, 17), RAMPS["pink"][1])
    sp.fill(s.rect(3, 22, 27, 28), "cyan", mode="flat", texture=0.15, seed=741)
    for i, x in enumerate((5, 10, 15)):
        sp.put(s.rect(x, 20.5, x + 4, 22), RAMPS["steel"][3])
        sp.fill(s.ellipse(x + 2, 20.6, 1.8, 1), ("pink", "cream", "brown")[i], mode="flat")
    # A menu board on the counter, and a striped stool.
    sp.fill(s.rect(20.5, 18.5, 26, 22), "black", mode="flat")
    sp.put(s.rect(21.5, 19.5, 25, 20) | s.rect(21.5, 20.8, 24, 21.2), RAMPS["white"][3])
    sp.put(s.rect(3, 24.5, 27, 25.3), RAMPS["white"][3])
    return sp


def fair():
    """A county fair in the summer: a Ferris wheel with little gondolas and a
    red and white striped tent at its foot."""
    sp = prop(48, 52)
    s = sp.s
    ground_shadow(sp, 24, 22)
    cx, cy, r = 20, 21, 17
    # The A-frame legs.
    for foot in (10, 30):
        sp.fill(s.line([(cx, cy), (foot, 52)], 1.6), "steel", mode="flat")
    sp.put(s.line([(13, 44), (27, 44)], 0.8), RAMPS["steel"][1])
    # Spokes, then the rim (red and white, two rings).
    for k in range(12):
        a = k * math.pi / 6
        sp.put(s.line([(cx, cy), (cx + r * math.cos(a), cy + r * math.sin(a))], 0.6), RAMPS["steel"][2])
    rim = s.circle(cx, cy, r) & ~s.circle(cx, cy, r - 1.4)
    sp.fill(rim, "red", mode="flat")
    sp.put(s.circle(cx, cy, r - 4) & ~s.circle(cx, cy, r - 4.6), RAMPS["steel"][3])
    sp.fill(s.circle(cx, cy, 2.2), "gold", radius=2)
    # Gondolas hanging from the rim, in fair colours.
    colours = ["gold", "blue", "green", "pink", "orange", "cyan"]
    for k in range(12):
        a = k * math.pi / 6 + math.pi / 12
        gx, gy = cx + r * math.cos(a), cy + r * math.sin(a)
        if gy + 4 > 50:
            continue
        sp.put(s.line([(gx, gy), (gx, gy + 1.6)], 0.5), RAMPS["steel"][1])
        sp.fill(s.rect(gx - 1.8, gy + 1.4, gx + 1.8, gy + 4.2, r=0.8), colours[k % len(colours)], mode="flat")
    # The tent: a striped cone roof over a drum, with a pennant.
    tent_roof = s.poly([(30, 40), (39.5, 31), (47.5, 40)])
    sp.fill(tent_roof, "white", mode="flat")
    for k in range(-3, 4):
        sp.put(tent_roof & s.poly([(39.5 + k * 2.6 - 1.2, 40), (39.5, 31), (39.5 + k * 2.6 + 1.2, 40)]),
               RAMPS["red"][2])
    body = s.rect(31, 40, 47, 52)
    sp.fill(body, "white", mode="flat")
    for x in range(31, 47, 4):
        sp.put(body & s.rect(x, 40, x + 2, 52), RAMPS["red"][2])
    sp.fill(s.rect(37, 45, 42, 52, r=1), "black", mode="flat", outline=False)
    sp.put(s.line([(39.5, 31), (39.5, 27)], 0.5), RAMPS["steel"][1])
    sp.put(s.poly([(39.7, 27), (43, 28), (39.7, 29)]), RAMPS["gold"][3])
    return sp


def aspen(season="summer"):
    """A quaking aspen, white trunks in a little grove: gold in the fall."""
    sp = prop(20, 40)
    s = sp.s
    ground_shadow(sp, 10, 7)
    for x0, top in ((5, 14), (12.5, 9)):
        trunk = s.poly([(x0, 40), (x0 + 2.2, 40), (x0 + 1.7, top), (x0 + 0.6, top)])
        sp.fill(trunk, "white", mode="vcyl")
        for k, y in enumerate(range(int(top) + 3, 38, 4)):
            sp.px([(int(x0) + k % 2, y)], RAMPS["black"][2])
    canopy(sp, [(6, 12, 4.5), (13.5, 7, 5.5), (10, 15, 4), (16, 13, 3.5)], season, (12, 14), ramp="leaf",
           autumn="gold", seed=301, clump=1.4)
    return sp


def ponderosa():
    """A ponderosa pine: an orange-barked trunk and clumps of long needles."""
    sp = prop(24, 46)
    s = sp.s
    ground_shadow(sp, 12, 7)
    sp.fill(s.poly([(10.5, 46), (13.5, 46), (13, 8), (11, 8)]), "orange", mode="vcyl", texture=0.35, seed=302)
    for y0, x0, x1 in ((10, 4, 13), (16, 13, 21), (22, 3, 12), (28, 12, 20)):
        sp.put(s.line([(12, y0 + 3), ((x0 + x1) / 2, y0 + 1)], 0.8), RAMPS["wood"][1])
    leaves(sp, [(12, 6, 5), (8, 13, 4.5), (17, 18, 4.5), (7, 24, 4), (16, 29, 3.8), (12, 2.5, 3)], ramp="green",
           seed=303, clump=1.5)
    return sp


def dune():
    """A sand dune, rippled by the wind, with a sharp crest."""
    sp = prop(56, 22)
    s = sp.s
    shape = s.poly([(0, 22), (8, 18), (16, 12), (23, 7), (28, 4.5), (32, 4), (35, 5.5), (40, 10), (47, 16), (56, 22)])
    sp.fill(shape, "cream", mode="flat", radius=8, bias=-0.1, texture=0.25, clump=2, seed=304)
    shade = s.poly([(32, 4), (35, 5.5), (40, 10), (47, 16), (56, 22), (36, 22)]) & shape
    sp.put(shade & ~edge(shape), RAMPS["orange"][2], alpha=0.55)
    for k in range(4):
        y = 10 + k * 3.2
        sp.put(s.line([(8 + k * 3, y + 4), (20, y + 1), (30 - k, y + 2)], 0.5) & shape & ~edge(shape), RAMPS["cream"][1])
    return sp


def rabbitbrush():
    """A clump of rabbitbrush, its yellow flowers out in the fall."""
    sp = prop(14, 9)
    s = sp.s
    ground_shadow(sp, 7, 6, 1.1)
    leaves(sp, [(4, 6, 3), (9.5, 5.5, 3.4), (7, 4, 2.8)], ramp="sage", seed=305, clump=1.2)
    sp.px([(3, 3), (5, 2), (7, 1), (9, 2), (11, 3), (6, 4), (10, 4), (2, 5), (12, 5)], RAMPS["gold"][4])
    return sp


def snowfence():
    """A slatted wooden snow fence, set to catch the drifts off the road."""
    sp = prop(30, 14)
    s = sp.s
    for x in (2, 15, 28):
        sp.fill(s.rect(x - 0.8, 0, x + 0.8, 14), "wood", mode="vcyl")
    for x in range(1, 30, 2):
        sp.fill(s.rect(x, 2, x + 1, 13), "wood", mode="flat", bias=-0.1, outline=False)
    sp.put(s.rect(0, 4, 30, 4.6) | s.rect(0, 10, 30, 10.6), RAMPS["steel"][2])
    return sp


def elk():
    """A bull elk, grazing by the road with his antlers up."""
    sp = prop(26, 26)
    s = sp.s
    ground_shadow(sp, 13, 9)
    body = s.ellipse(14, 16, 8, 4.2)
    neck = s.poly([(7, 15), (5, 8), (8, 7), (11, 14)])
    head = s.poly([(3, 7.5), (8, 6.5), (8.5, 9), (2, 10.5), (1, 9.5)])
    legs = s.empty()
    for x in (8.5, 10.5, 17.5, 19.5):
        legs |= s.rect(x, 18, x + 1.3, 26)
    sp.fill(legs, "brown", mode="flat", bias=-0.2)
    sp.fill(body | neck | head, "wood", mode="vcyl", texture=0.25, seed=306)
    sp.fill(s.ellipse(21, 16, 2.6, 3), "cream", outline=False)
    sp.put(neck & ~edge(neck), RAMPS["brown"][1], alpha=0.7)
    antler = s.line([(6.5, 7), (8, 3), (11, 0.8)], 0.6) | s.line([(8, 3), (6.5, 0.5)], 0.5) \
        | s.line([(9.5, 1.7), (10, 0)], 0.5) | s.line([(5.5, 7), (4, 2.5), (1.5, 0.8)], 0.6) | s.line([(4.2, 3.5), (5.5, 0.6)], 0.5)
    sp.put(antler, RAMPS["cream"][2])
    sp.px([(4, 8)], OUTLINE)
    return sp


def sign_us24():
    """A US 24 shield on a post, for the Colorado Rockies."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp



def stump():
    """An old-growth stump, mossy and ferny, from the logging days."""
    sp = prop(22, 14)
    s = sp.s
    ground_shadow(sp, 11, 10)
    trunk = s.poly([(2, 14), (4, 5), (18, 4), (20, 14)])
    sp.fill(trunk, "wood", mode="vcyl", texture=0.35, seed=310)
    sp.fill(s.ellipse(11, 4.5, 7, 1.8), "cream", mode="flat", bias=-0.1)
    sp.put(s.ellipse(11, 4.5, 4, 1) & ~s.ellipse(11, 4.5, 3, 0.6), RAMPS["wood"][2])
    moss = s.poly([(2, 14), (3, 9), (6, 8), (7, 12), (11, 10), (14, 12), (17, 7), (20, 9), (20, 14)]) & trunk
    sp.fill(moss, "leaf", mode="flat", texture=0.5, clump=0.8, seed=311, outline=False)
    sp.put(s.line([(15, 1), (16.5, 4.5)], 0.5) | s.line([(18, 1.5), (16.5, 4.5)], 0.5), RAMPS["green"][2])
    return sp


def volcano():
    """A snowy volcano far off on the horizon, its glaciers catching the light."""
    sp = prop(64, 30)
    s = sp.s
    cone = s.poly([(0, 30), (14, 20), (24, 10), (29, 5), (35, 5), (40, 10), (50, 20), (64, 30)])
    sp.fill(cone, "steel", mode="flat", radius=10, bias=-0.15, texture=0.2, clump=2, seed=312)
    snow = s.poly([(17, 17.5), (24, 10), (29, 5), (35, 5), (40, 10), (47, 17.5), (43, 16), (40, 19), (36, 15),
                   (32, 20), (28, 15), (24, 19.5), (21, 16)]) & cone
    sp.fill(snow, "white", mode="flat", outline=False, bias=0.1)
    sp.put(snow & s.rect(32, 0, 64, 30), RAMPS["white"][2], alpha=0.6)
    sp.put(cone & s.below(26), RAMPS["green"][1], alpha=0.5)
    return sp


def waterfall():
    """A waterfall dropping off a mossy cliff into a pool."""
    sp = prop(30, 40)
    s = sp.s
    cliff = s.poly([(0, 40), (1, 8), (5, 2), (12, 0), (20, 0.5), (26, 3), (29, 9), (30, 40)])
    sp.fill(cliff, "black", mode="vcyl", radius=6, bias=0.3, texture=0.4, clump=1.5, seed=313)
    sp.fill(cliff & s.poly([(0, 14), (6, 10), (9, 16), (0, 22)]), "leaf", mode="flat", texture=0.5, seed=314, outline=False)
    sp.fill(cliff & s.poly([(30, 12), (24, 9), (21, 17), (30, 24)]), "leaf", mode="flat", texture=0.5, seed=315, outline=False)
    fall = s.poly([(12, 1), (18, 1), (19.5, 36), (10.5, 36)])
    sp.fill(fall, "cyan", mode="vcyl", bias=0.25, outline=False)
    for x in (13, 15.5, 17.5):
        sp.put(s.line([(x, 2), (x + (x - 15) * 0.1, 35)], 0.35), RAMPS["white"][4], alpha=0.7)
    sp.fill(s.ellipse(15, 37.5, 10, 2.4), "cyan", mode="flat", bias=-0.1)
    sp.put(s.ellipse(15, 36.5, 5, 1.3), "ffffff", alpha=0.7)
    return sp


def lavarock():
    """A heap of black, glassy lava rock and a juniper's worth of sage."""
    sp = prop(22, 11)
    s = sp.s
    ground_shadow(sp, 10, 10)
    heap = s.poly([(0.5, 11), (2, 6), (5, 3), (9, 2), (12, 4), (15, 3), (18.5, 6), (21, 11)])
    sp.fill(heap, "black", radius=3, bias=0.2, texture=0.55, clump=0.7, seed=316)
    sp.px([(6, 4), (13, 5), (9, 3), (16, 7)], RAMPS["black"][4])
    return sp


def sign_us97():
    """A US 97 shield on a post, for the Cascade volcanoes."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp


def longhorn():
    """A Texas longhorn grazing behind the fence, its horns wider than it is."""
    sp = prop(30, 20)
    s = sp.s
    ground_shadow(sp, 15, 10)
    legs = s.empty()
    for x in (10, 12, 19, 21):
        legs |= s.rect(x, 14, x + 1.3, 20)
    sp.fill(legs, "brown", mode="flat", bias=-0.1)
    body = s.ellipse(16, 12, 7.5, 4) | s.poly([(9, 11), (6, 12.5), (5, 16), (8, 16.5), (10, 13)])
    sp.fill(body, "orange", mode="vcyl", texture=0.3, seed=320)
    sp.fill(s.ellipse(19, 11, 3, 2.4), "white", mode="flat", outline=False, bias=0.1)
    sp.fill(s.ellipse(13.5, 13.5, 2, 1.6), "white", mode="flat", outline=False, bias=0.05)
    sp.fill(s.poly([(4, 15), (7, 15), (6.8, 18.2), (4.4, 18.2)]), "white", mode="flat")
    horns = s.line([(4.6, 14.6), (1.5, 13.8), (0.5, 11.5)], 0.6) | s.line([(6.6, 14.6), (9.8, 13.6), (11.4, 11.2)], 0.6)
    sp.put(horns, RAMPS["cream"][3])
    sp.put(s.line([(23.5, 11), (25, 15)], 0.4), RAMPS["brown"][1])
    sp.px([(5, 16)], OUTLINE)
    return sp


def peach_stand():
    """A roadside peach stand: a tin roof, a table of baskets and a hand-painted sign."""
    sp = prop(30, 22)
    s = sp.s
    ground_shadow(sp, 15, 14)
    for x in (2, 26):
        sp.fill(s.rect(x, 6, x + 1.5, 22), "wood", mode="vcyl")
    roof = s.poly([(0.5, 7), (2, 3), (28, 3), (29.5, 7)])
    sp.fill(roof, "steel", mode="flat", outline=True)
    for x in range(2, 29, 3):
        sp.put(roof & s.rect(x, 0, x + 1, 8), RAMPS["steel"][3])
    sp.fill(s.rect(3, 13, 27, 18), "wood", mode="flat", texture=0.25, seed=321)
    for x in (4, 11, 18):
        sp.fill(s.rect(x, 10.5, x + 6, 13.2, r=0.6), "wood", mode="flat", bias=0.15)
        sp.px([(x + 1, 10), (x + 3, 10), (x + 5, 10), (x + 2, 9), (x + 4, 9)], RAMPS["orange"][3])
    sign = s.rect(9, 18.5, 22, 22)
    sp.fill(sign, "white", mode="flat")
    sp.put(s.rect(10.5, 19.6, 20.5, 20.4), RAMPS["orange"][2])
    return sp


def ocotillo():
    """An ocotillo: a fountain of tall thorny canes, red flowers at the tips."""
    sp = prop(18, 30)
    s = sp.s
    ground_shadow(sp, 9, 7)
    for i, (top, lean) in enumerate(((2, -7), (0.5, -3.5), (0, 0), (1, 3.5), (3, 7), (5, -5), (4.5, 5))):
        cane = s.line([(9 + lean * 0.1, 30), (9 + lean * 0.6, 16), (9 + lean, top)], 0.55)
        sp.put(cane, RAMPS["sage"][1 + i % 2])
        sp.px([(round(9 + lean * 0.8), round(top + 8)), (round(9 + lean * 0.7), round(top + 13))], RAMPS["leaf"][3])
        sp.fill(s.ellipse(9 + lean, top + 0.6, 0.7, 1.4), "red", mode="flat", outline=False, bias=0.1)
    return sp


def yucca():
    """A yucca: a spiky rosette on a short trunk, with a stalk of cream flowers."""
    sp = prop(16, 28)
    s = sp.s
    ground_shadow(sp, 8, 6)
    sp.fill(s.rect(7, 20, 9.2, 28), "brown", mode="vcyl", texture=0.3, seed=322)
    for i in range(11):
        a = math.pi + i * math.pi / 10
        leaf = s.line([(8, 19), (8 + math.cos(a) * 7, 19 + math.sin(a) * 6.5)], 0.55)
        sp.put(leaf, RAMPS["sage"][2 + i % 2])
    sp.put(s.line([(8, 19), (8.4, 4)], 0.5), RAMPS["wood"][2])
    for y in range(2, 11, 2):
        sp.fill(s.circle(8.4 + (1 if y % 4 else -1), y, 1.1), "cream", mode="flat", outline=False, bias=0.1)
    return sp


def sign_us90():
    """A US 90 shield on a post, for the Hill Country and Big Bend."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp

def cherry_tree():
    """A tart cherry tree in an orchard row, round and full, hung with red cherries."""
    sp = prop(24, 28)
    s = sp.s
    ground_shadow(sp, 12, 8)
    sp.fill(s.rect(11, 17, 13.2, 28), "brown", mode="vcyl", texture=0.3, seed=330)
    leaves(sp, [(12, 11, 7.5), (7, 13, 4.5), (17, 13, 4.5), (12, 6.5, 5)], seed=331)
    for x, y in ((6, 12), (9, 15), (14, 9), (17, 14), (11, 12), (19, 11), (8, 9), (15, 16)):
        sp.px([(x, y)], RAMPS["red"][2])
        sp.px([(x, y - 1)], RAMPS["red"][3])
    return sp


def pasty_shack():
    """A little roadside pasty shop with a big hand-painted sign on the roof."""
    sp = prop(30, 24)
    s = sp.s
    ground_shadow(sp, 15, 14)
    sp.fill(s.rect(3, 11, 27, 24), "wood", mode="flat", texture=0.3, seed=332)
    for y in range(13, 24, 3):
        sp.put(s.rect(3, y, 27, y + 0.5), RAMPS["wood"][1])
    sp.fill(s.poly([(1, 11.5), (15, 6), (29, 11.5)]), "green", mode="flat")
    sp.fill(s.rect(9, 16, 15, 24), "brown", mode="flat")
    sp.fill(s.rect(18, 15, 24.5, 19.5), "glass", mode="flat")
    sign = s.rect(5, 0, 25, 5.5)
    sp.fill(sign, "white", mode="flat")
    sp.fill(s.ellipse(15, 3, 4, 1.6) & s.below(2.6), "gold", mode="flat", bias=0.05)
    sp.put(s.rect(6.5, 1.5, 9.5, 2.3) | s.rect(20.5, 1.5, 23.5, 2.3), RAMPS["red"][2])
    for x in (9, 21):
        sp.fill(s.rect(x, 5.5, x + 1, 7.5), "wood", mode="flat")
    return sp


def sign_us2():
    """A US 2 shield on a post, for the Great Lakes."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp

# The horse (Big Sky Country): a bay horse trotting along, the buddy up in a
# western saddle. It's bigger than the car (88x56), so the horse stands tall
# under its rider. The horse is in the back layer, under the rider; the saddle
# and its blanket, which takes the paint, are in front, over the rider's legs.
# Four frames: a trot, the legs moving in diagonal pairs.
HORSE_W, HORSE_H = 88, 56
HORSE_K = 1.375  # drawn at the car's 64x40 proportions, scaled up
HORSE_LEGS = [(-0.3, 0.32), (0.0, 0.0), (0.32, -0.3), (0.0, 0.0)]


def _hk(points):
    return [(x * HORSE_K, y * HORSE_K) for x, y in points]


def _rot(point, about, angle):
    dx, dy = point[0] - about[0], point[1] - about[1]
    return (about[0] + dx * math.cos(angle) - dy * math.sin(angle), about[1] + dx * math.sin(angle) + dy * math.cos(angle))


def horse_leg(s, top, swing, lift, hind):
    """A leg from `top` (the shoulder or stifle, in the car's units), swung
    forward by `swing` (radians) and, if `lift`, bent to pick the hoof up.
    A front leg is straight to the knee; a hind leg angles back to the hock.
    Returns (upper, lower, hoof) masks: the upper leg's in the coat colour,
    the lower in black (a bay's points)."""
    x, y = top
    joint = (x - 1.6, y + 6.0) if hind else (x + 0.3, y + 6.2)
    fetlock = (joint[0] + (0.6 if hind else 0.0), y + 10.6)
    hoof = (fetlock[0] + 0.7, y + 12.4)
    joint = _rot(joint, top, -swing)
    bend = -swing * (1.9 if lift else 1.0) + (0.9 if lift and not hind else 0.0) - (0.5 if lift and hind else 0.0)
    fetlock = _rot((joint[0] + (fetlock[0] - x), joint[1] + 4.6), joint, bend)
    hoof = _rot((fetlock[0] + 0.7, fetlock[1] + 1.8), fetlock, bend * 0.6)
    upper = s.line(_hk([(x, y - 1.5), top, joint]), (3.4 if hind else 2.8) * HORSE_K)
    upper |= s.line(_hk([top, joint]), 2.4 * HORSE_K)
    lower = s.line(_hk([joint, fetlock]), 1.55 * HORSE_K) | s.circle(joint[0] * HORSE_K, joint[1] * HORSE_K, 1.05 * HORSE_K)
    lower |= s.line(_hk([fetlock, hoof]), 1.5 * HORSE_K)
    hx, hy = hoof[0] * HORSE_K, hoof[1] * HORSE_K
    angle = -swing * 0.5
    k = HORSE_K
    corners = [_rot(p, (hx, hy), angle) for p in [(hx - 0.75 * k, hy - 0.9 * k), (hx + 0.85 * k, hy - 0.9 * k),
                                                    (hx + 1.15 * k, hy + 0.55 * k), (hx - 0.75 * k, hy + 0.55 * k)]]
    return upper, lower & ~s.empty(), s.poly(corners)


def horse_back(step):
    """A bay horse in profile, facing right: deep chest, round hindquarters,
    an arched neck under a black mane, a head with a white blaze and pricked
    ears, and jointed legs (knees in front, hocks behind) going black below
    the joints, trotting in diagonal pairs."""
    sp = Sprite(HORSE_W, HORSE_H)
    s = sp.s
    k = HORSE_K
    a, b = HORSE_LEGS[step]
    lift_a, lift_b = a > 0.1, b > 0.1
    legs = []
    # Far legs first (darker), then the body, then the near legs over it.
    for top, swing, lift, hind, near in (((20.5, 26.5), b, lift_b, True, False), ((40.5, 26.0), a, lift_a, False, False),
                                         ((23.0, 26.5), a, lift_a, True, True), ((42.5, 26.0), b, lift_b, False, True)):
        legs.append((horse_leg(s, top, swing, lift, hind), near))
    for (upper, lower, hoof), near in legs:
        if near:
            continue
        sp.fill(upper, "brown", mode="flat", bias=-0.35)
        sp.fill(lower, "black", mode="flat", bias=-0.2)
        sp.fill(hoof, "black", mode="flat", bias=-0.2, outline=False)
    sway = (step % 2) * 1.0
    tail = s.poly(_hk([(16.5, 15.5), (13.5, 17.5), (11.5 - sway, 22), (10.5 - sway, 28.5), (11.5 - sway, 31.5),
                       (13.5 - sway, 30.5), (14 - sway * 0.5, 25), (16, 20.5), (18, 18)]))
    sp.fill(tail, "black", mode="vcyl", bias=0.15, texture=0.35, clump=1.5, seed=362)
    barrel = s.ellipse(31.5 * k, 21.5 * k, 11.5 * k, 6.6 * k)
    rump = s.circle(20.5 * k, 19.6 * k, 6.2 * k) | s.ellipse(21.5 * k, 23 * k, 5.4 * k, 5.2 * k)
    chest = s.circle(41 * k, 20.8 * k, 5.6 * k) | s.ellipse(42.5 * k, 23.5 * k, 3.6 * k, 3.6 * k)
    neck = s.poly(_hk([(36, 16.5), (39.5, 12.5), (43.5, 9), (47.5, 7), (50.5, 9.5), (50.2, 13), (47.5, 18.5), (46, 23),
                       (40, 24.5)]))
    head = s.poly(_hk([(47.2, 7.4), (49.5, 5.6), (52, 6.2), (55.5, 9.2), (58.3, 12.2), (58.8, 14.2), (57.8, 15.6),
                       (55.8, 15.8), (53.8, 14.8), (51, 14.2), (49, 12.5)])) | s.circle(51.2 * k, 11.5 * k, 2.5 * k)
    coat = barrel | rump | chest | neck | head
    sp.fill(coat, "brown", mode="vcyl", bias=0.12, texture=0.12, seed=363)
    # A darker muzzle, the blaze down the face, an eye and a nostril.
    muzzle = head & s.circle(58 * k, 14.2 * k, 2.2 * k)
    sp.put(muzzle & ~edge_of(s, head), RAMPS["brown"][1])
    blaze = s.poly(_hk([(51.6, 6.6), (52.6, 6.8), (57.6, 12.6), (57.2, 13.6)])) & head
    sp.put(blaze & ~edge_of(s, head), RAMPS["white"][3])
    sp.px([(int(51.9 * k), int(9.4 * k)), (int(52.4 * k), int(9.4 * k))], OUTLINE)
    sp.px([(int(52.1 * k), int(9.0 * k))], RAMPS["white"][4])
    sp.px([(int(57.6 * k), int(14.2 * k))], RAMPS["black"][0])
    # The ears, pricked forward.
    sp.fill(s.poly(_hk([(47.4, 7.6), (47.8, 3.9), (49.4, 6.8)])), "brown", mode="flat", bias=-0.2)
    sp.fill(s.poly(_hk([(48.6, 6.8), (49.6, 3.4), (50.8, 6.4)])), "brown", mode="flat", bias=0.05)
    # The mane along the crest, and a forelock.
    mane = s.poly(_hk([(47.6, 6.8), (49.2, 7.2), (46.4, 10.2), (43.2, 13.4), (40, 16.6), (37.4, 17.6), (36.4, 16.4),
                       (39.2, 12.8), (43, 9.2)]))
    sp.fill(mane, "black", mode="flat", bias=0.15, texture=0.3, clump=1.2, seed=364, outline=False)
    sp.fill(s.poly(_hk([(49.2, 6.6), (51.4, 6.4), (50.6, 8.6)])), "black", mode="flat", bias=0.1, outline=False)
    for (upper, lower, hoof), near in legs:
        if not near:
            continue
        sp.fill(upper, "brown", mode="flat", bias=-0.05)
        sp.fill(lower, "black", mode="flat", bias=0.1)
        sp.fill(hoof, "steel", mode="flat", bias=-0.3, outline=False)
    # The bridle and reins, back to the rider's hands.
    leather = RAMPS["black"][1]
    sp.put(s.line(_hk([(50.2, 7.4), (52.6, 13.6)]), 0.45) | s.line(_hk([(52.6, 13.6), (57.4, 13.2)]), 0.45), leather)
    sp.put(s.line(_hk([(53.6, 14.4), (46.5, 14.8), (38.5, 16.2)]), 0.45), leather)
    return sp


def edge_of(s, mask):
    """The outermost pixels of a mask (where the outline goes)."""
    m = np.pad(mask, 1, constant_values=False)
    inner = m[:-2, 1:-1] & m[2:, 1:-1] & m[1:-1, :-2] & m[1:-1, 2:]
    return mask & ~inner


def horse_front():
    sp = Sprite(HORSE_W, HORSE_H)
    s = sp.s
    k = HORSE_K
    blanket = s.poly(_hk([(22, 17), (35, 17), (35.5, 25.5), (22.5, 25.5)]))
    sp.fill(blanket, "paint", mode="hcyl", radius=2)
    sp.put(s.rect(22.3 * k, 23.6 * k, 35.3 * k, 24.4 * k) & blanket, PAINT[1], paint=True)
    seat = s.poly(_hk([(23, 15.5), (24.5, 18), (33, 18), (34.5, 12.5), (36, 12.5), (36, 19), (24, 20.5)]))
    sp.fill(seat, "brown", mode="vcyl", bias=0.15)
    skirt = s.rect(25.5 * k, 18 * k, 33.5 * k, 23.5 * k, r=1.6)
    sp.fill(skirt, "brown", mode="flat", bias=0.05)
    sp.put(s.line(_hk([(29.5, 23.5), (29.5, 27.5)]), 0.45), RAMPS["black"][1])
    sp.fill(s.rect(27.8 * k, 27 * k, 31.2 * k, 28.6 * k, r=0.5), "steel", mode="flat")
    return sp


def teton():
    """The Teton peaks far off: a jagged wall of granite rising straight up
    from the valley, snow in the gullies."""
    sp = prop(64, 34)
    s = sp.s
    range_ = s.poly([(0, 34), (6, 24), (10, 22), (15, 14), (18, 16), (23, 6), (26, 9), (29, 1.5), (31, 3), (33.5, 8),
                     (37, 5), (41, 13), (45, 11), (50, 19), (56, 20), (64, 34)])
    sp.fill(range_, "steel", mode="flat", radius=8, bias=-0.2, texture=0.25, clump=2, seed=364)
    snow = s.empty()
    for pts in ([(27.5, 5), (29, 1.5), (31, 3), (32.5, 7), (30.5, 9), (29.5, 6.5), (28, 9)],
                [(21.5, 10), (23, 6), (26, 9), (24, 12)], [(35.5, 8), (37, 5), (39.5, 10), (37.5, 12)],
                [(14, 17), (15, 14), (18, 16), (16.5, 19)], [(44, 13.5), (45, 11), (47.5, 15.5)]):
        snow |= s.poly(pts)
    sp.fill(snow & range_, "white", mode="flat", outline=False, bias=0.1)
    sp.put(range_ & s.below(29), RAMPS["green"][1], alpha=0.6)
    return sp


def geyser():
    """A geyser erupting from its white sinter mound: a column of water and
    steam billowing up, with a hot pool steaming beside it."""
    sp = prop(30, 44)
    s = sp.s
    mound = s.poly([(2, 44), (7, 39), (12, 37.5), (18, 37.5), (23, 39), (28, 44)])
    sp.fill(mound, "cream", mode="flat", radius=6, bias=0.15, texture=0.3, seed=365)
    sp.fill(s.ellipse(22, 42.5, 4, 1.1), "cyan", mode="flat", bias=0.1, outline=False)
    sp.put(mound & s.below(42.5) & s.rect(0, 0, 9, 44), RAMPS["orange"][2], alpha=0.6)
    column = s.poly([(13.5, 38), (12.5, 22), (14, 12), (16, 12), (17.5, 22), (16.5, 38)])
    steam = s.circle(15, 9, 5) | s.circle(10.5, 12, 3.8) | s.circle(19.5, 11.5, 4.2) | s.circle(13, 4.5, 3.6) \
        | s.circle(18, 5.5, 3.2) | s.circle(11, 20, 2.6) | s.circle(19, 19, 2.4)
    sp.fill(steam, "white", mode="flat", radius=4, bias=0.05)
    sp.fill(column, "white", mode="vcyl", bias=0.2, outline=False)
    sp.put(s.line([(15, 37), (15, 13)], 0.35), RAMPS["cyan"][3], alpha=0.7)
    return sp


def bison():
    """A bison grazing by the road: a great shaggy hump and head, lean behind."""
    sp = prop(30, 22)
    s = sp.s
    ground_shadow(sp, 15, 11)
    legs = s.empty()
    for x in (6, 8.5, 20, 22.5):
        legs |= s.rect(x, 15, x + 1.6, 22)
    sp.fill(legs, "brown", mode="flat", bias=-0.25)
    rear = s.ellipse(20, 12.5, 7.5, 4.6)
    hump = s.poly([(3, 15), (2, 9), (5, 3.5), (10, 2), (15, 4.5), (17, 9), (16, 16), (8, 17)])
    head = s.poly([(0.5, 9.5), (4, 8), (5.5, 13), (3.5, 17.5), (0.5, 16.5)])
    sp.fill(rear, "brown", mode="vcyl", bias=0.05, texture=0.2, seed=366)
    sp.fill(hump | head, "wood", mode="vcyl", bias=-0.15, texture=0.45, clump=1.2, seed=367)
    sp.fill(s.poly([(1.5, 15.5), (4, 14.5), (4.5, 19), (2, 19)]), "brown", mode="flat", bias=-0.2, outline=False)
    sp.put(s.line([(2.5, 8.8), (1.5, 6.8)], 0.45) | s.line([(4.5, 8.2), (5.2, 6.2)], 0.45), RAMPS["cream"][1])
    sp.px([(2, 11)], OUTLINE)
    sp.fill(s.line([(27.5, 11), (28.5, 16)], 0.4), "brown", mode="flat", outline=False)
    return sp


def moose():
    """A moose standing in the willows: long legs, a heavy muzzle and broad
    flat antlers."""
    sp = prop(28, 30)
    s = sp.s
    ground_shadow(sp, 14, 9)
    legs = s.empty()
    for x in (8, 10.5, 19, 21.5):
        legs |= s.rect(x, 17, x + 1.4, 30)
    sp.fill(legs, "black", mode="flat", bias=0.15)
    body = s.ellipse(15.5, 14, 9, 5) | s.poly([(9, 10), (11, 7), (14, 9)])
    head = s.poly([(8, 9.5), (4, 9), (1, 12), (1, 15), (3.5, 16), (6, 14), (9, 14)])
    sp.fill(body | head, "brown", mode="vcyl", bias=0.0, texture=0.25, seed=368)
    sp.fill(s.poly([(6.5, 14.5), (7.5, 19), (8.5, 14.5)]), "brown", mode="flat", bias=-0.2, outline=False)
    antler = s.poly([(4, 6), (2, 2.5), (3.5, 1), (5, 3), (6, 0.5), (7.5, 2.5), (9, 0.6), (10, 3), (11.5, 1.5), (12, 4.5), (8.5, 8)])
    sp.fill(antler, "cream", mode="flat", bias=-0.1)
    sp.px([(5, 11)], OUTLINE)
    return sp


def goat():
    """A mountain goat on the rocks: shaggy white coat, a beard and short black horns."""
    sp = prop(22, 24)
    s = sp.s
    rock_ = s.poly([(0, 24), (2, 17), (8, 15.5), (15, 16), (20, 18), (22, 24)])
    sp.fill(rock_, "steel", mode="flat", radius=4, bias=-0.15, texture=0.3, seed=369)
    legs = s.empty()
    for x in (5, 7, 13, 15):
        legs |= s.rect(x, 11, x + 1.3, 16.5)
    sp.fill(legs, "white", mode="flat", bias=-0.2)
    body = s.ellipse(11, 9, 6.5, 3.8) | s.poly([(5, 8), (3, 4), (1, 5), (1.5, 8), (4, 11)])
    sp.fill(body, "white", mode="vcyl", bias=0.05, texture=0.2, seed=370)
    sp.fill(s.poly([(1.5, 8), (2, 11.5), (3.5, 9)]), "white", mode="flat", bias=-0.1, outline=False)
    sp.put(s.line([(3, 4.2), (3.6, 1.6)], 0.4) | s.line([(2, 4.6), (2.2, 2)], 0.4), RAMPS["black"][1])
    sp.px([(2, 6)], OUTLINE)
    return sp


def liveoak():
    """A live oak, broader than it is tall, its limbs hung with Spanish moss."""
    sp = prop(48, 34)
    s = sp.s
    ground_shadow(sp, 24, 16)
    trunk = s.poly([(19, 34), (29, 34), (27, 24), (26, 18), (22, 18), (21, 24)])
    limbs = s.line([(24, 22), (10, 15), (4, 13)], 2.0) | s.line([(25, 21), (38, 14), (45, 13)], 2.0) | s.line([(24, 20), (25, 10)], 1.6)
    sp.fill(trunk | limbs, "wood", mode="vcyl", texture=0.3, seed=401)
    leaves(sp, [(10, 10, 7), (24, 7, 8), (38, 10, 7.5), (17, 12, 6), (31, 12, 6), (3, 13, 3.5), (45, 13, 3.5)],
           ramp="leaf", seed=402, clump=1.6)
    for i, x in enumerate((4, 8, 12, 16, 21, 28, 33, 37, 41, 45)):
        length = 5 + (i * 7) % 6
        y = 14 if x < 14 or x > 34 else 16
        sp.put(s.line([(x, y), (x + 0.3, y + length)]), "a7b39a")
        sp.put(s.line([(x + 0.8, y + 1), (x + 1, y + length * 0.7)]), "7d8a6e")
    return sp


def seaoats():
    """Sea oats on a little dune, their seed heads nodding in the wind."""
    sp = prop(22, 16)
    s = sp.s
    mound = s.ellipse(11, 16, 11, 5)
    sp.fill(mound, "cream", mode="flat", radius=4, bias=-0.05, texture=0.2, seed=403)
    for i, x in enumerate((4, 7, 10, 13, 16, 19)):
        top = 2 + (i % 3)
        sp.put(s.line([(x, 13), (x + 1.5, top)], 0.35), RAMPS["sage"][3])
        sp.px([(int(x + 1.5), top), (int(x + 2), top + 1), (int(x + 1), top + 2)], RAMPS["gold"][2])
    return sp


def shrimpboat():
    """A shrimp boat at the dock, its outriggers up and nets hanging."""
    sp = prop(44, 30)
    s = sp.s
    sp.put(s.rect(0, 27, 44, 30), "3a7fb0", alpha=0.85)
    hull = s.poly([(2, 21), (42, 19), (39, 28), (6, 28)])
    sp.fill(hull, "white", mode="flat", radius=3, bias=0.05)
    sp.put(s.rect(5, 25.5, 41, 27) & hull, RAMPS["red"][2])
    sp.fill(s.rect(26, 13, 36, 20, r=1), "white", mode="flat")
    sp.fill(s.rect(28, 14.5, 34, 16.5), "glass", mode="flat", outline=False)
    sp.fill(s.rect(19, 2, 20.5, 20), "wood", mode="flat")
    for tip in ((4, 6), (36, 5)):
        sp.put(s.line([(19.8, 4), tip], 0.6), RAMPS["steel"][2])
        sp.put(s.line([tip, (tip[0] + 1, tip[1] + 10)], 0.3) | s.line([tip, (tip[0] - 1.5, tip[1] + 9)], 0.3), RAMPS["green"][3], alpha=0.8)
    return sp


def sign_us17():
    """A US 17 shield on a post, for the Atlantic coast."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    return sp


def sign_us89():
    """A US 89 shield on a post, for Big Sky Country."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp


def sign_us30():
    """A US 30 shield on a post, for the Lincoln Highway."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS).
    return sp


def lh_marker():
    """One of the concrete posts set along the Lincoln Highway in 1928: red,
    white and blue bands round the top with a blue L, and a little bronze
    medallion below."""
    sp = prop(8, 22)
    s = sp.s
    post = s.rect(1, 1, 7, 22, r=0.8)
    sp.fill(post, "cream", mode="vcyl", bias=-0.1)
    sp.fill(s.rect(1, 2, 7, 4.5) & post, "red", mode="vcyl", outline=False)
    sp.fill(s.rect(1, 7, 7, 9.5) & post, "blue", mode="vcyl", outline=False)
    sp.put(s.rect(3, 4.8, 3.9, 6.8) | s.rect(3, 6, 5.2, 6.8), RAMPS["blue"][2])
    sp.fill(s.circle(4, 13, 1.4), "brown", radius=1, bias=0.2, outline=False)
    return sp


# --- The Alaska Highway -------------------------------------------------------


def spruce():
    """A black spruce of the northern forest: tall, skinny and ragged, with
    short drooping boughs and a club of cones at the top."""
    sp = prop(14, 46)
    s = sp.s
    sp.fill(s.rect(6.3, 36, 7.7, 46), "wood", mode="vcyl")
    tree = s.ellipse(7, 4, 1.8, 3.2)
    for i in range(9):
        y = 6 + i * 3.6
        half = 2.2 + i * 0.55 + (0.8 if i % 2 else 0)
        tree |= s.poly([(7, y - 1.5), (7 + half, y + 2.6), (7 + half * 0.4, y + 2.2), (7, y + 3.2),
                        (7 - half * 0.4, y + 2.2), (7 - half, y + 2.6)])
    sp.fill(tree, "green", mode="vcyl", texture=0.4, clump=1.3, seed=501, radius=3, bias=-0.15)
    ground_shadow(sp, 7, 5)
    return sp


def caribou():
    """A caribou bull: brown coat, a pale shaggy neck and great swept-back
    antlers with a shovel over the nose."""
    sp = prop(28, 28)
    s = sp.s
    ground_shadow(sp, 14, 9)
    legs = s.empty()
    for x in (9, 11, 19, 21):
        legs |= s.rect(x, 19, x + 1.3, 28)
    sp.fill(legs, "brown", mode="flat", bias=-0.1)
    body = s.ellipse(15, 17, 8, 4.2)
    neck = s.poly([(8, 16), (6, 10), (9, 9), (12, 15)])
    head = s.poly([(3, 10), (8, 9), (8.5, 12), (2, 13), (1.5, 11.5)])
    sp.fill(body | head, "brown", mode="vcyl", texture=0.25, seed=502, bias=0.05)
    sp.fill(neck, "cream", mode="vcyl", texture=0.3, seed=503)
    sp.fill(s.poly([(7.5, 15), (8.5, 20), (11, 16)]), "cream", mode="flat", outline=False)  # the mane
    sp.fill(s.ellipse(22.5, 16.5, 1.6, 2.2), "cream", outline=False)
    antler = s.line([(7, 9), (9, 4), (12, 1.5), (14, 1)], 0.6) | s.line([(9.5, 3.5), (11, 0.5)], 0.5) \
        | s.line([(6, 9), (5, 4), (7, 0.8)], 0.6) | s.line([(5.2, 5), (3, 3)], 0.5) | s.line([(7.5, 8), (4.5, 7)], 0.7)
    sp.put(antler, RAMPS["cream"][2])
    sp.px([(4, 10)], OUTLINE)
    return sp


def sheep():
    """A white Dall sheep on the rocks, with heavy golden horns curling round."""
    sp = prop(22, 24)
    s = sp.s
    rock_ = s.poly([(0, 24), (2, 17), (8, 15.5), (15, 16), (20, 18), (22, 24)])
    sp.fill(rock_, "steel", mode="flat", radius=4, bias=-0.15, texture=0.3, seed=504)
    legs = s.empty()
    for x in (5, 7, 13, 15):
        legs |= s.rect(x, 11, x + 1.2, 16.5)
    sp.fill(legs, "white", mode="flat", bias=-0.2)
    body = s.ellipse(11, 9, 6.5, 3.6) | s.poly([(5, 8), (3.5, 4.5), (1, 5.5), (1.5, 8.5), (4, 11)])
    sp.fill(body, "white", mode="vcyl", bias=0.08, texture=0.15, seed=505)
    horn = s.circle(5, 5, 2.3) & ~s.circle(5, 5, 1.1) & ~s.rect(0, 5.5, 4.2, 9)
    sp.fill(horn, "tan", mode="flat", bias=0.1)
    sp.px([(2, 6)], OUTLINE)
    return sp


def grizzly():
    """A grizzly bear ambling along the verge, its shoulder hump high."""
    sp = prop(28, 18)
    s = sp.s
    ground_shadow(sp, 14, 11)
    legs = s.empty()
    for x in (6, 9, 18, 21):
        legs |= s.rect(x, 11, x + 2.4, 18, r=0.6)
    sp.fill(legs, "brown", mode="flat", bias=-0.25)
    body = s.ellipse(15, 9, 10, 5.5) | s.ellipse(9, 6.5, 5, 4.5)
    head = s.ellipse(4, 8.5, 3.6, 3) | s.ellipse(1.5, 9.5, 1.6, 1.2)
    sp.fill(body | head, "brown", mode="vcyl", texture=0.4, clump=1.2, seed=506, bias=0.05)
    sp.put(body & s.above(6) & s.rect(4, 0, 22, 6), RAMPS["tan"][3], alpha=0.55)  # the grizzled back
    sp.fill(s.circle(5.5, 5.8, 1.1), "brown", outline=False, bias=-0.1)
    sp.px([(3, 8), (0, 9)], OUTLINE)
    return sp


def fireweed():
    """A clump of fireweed, tall pink spikes that fill the clearings in summer."""
    sp = prop(14, 18)
    s = sp.s
    for i, (x, top) in enumerate(((3, 4), (6, 1), (8.5, 3), (11, 5.5), (4.5, 7))):
        sp.put(s.line([(x, 18), (x + 0.3, top + 4)], 0.35), RAMPS["green"][2])
        spike = s.ellipse(x + 0.3, top + 3, 1.2, 3.2)
        sp.fill(spike, "pink", mode="flat", bias=0.1 - 0.05 * i, texture=0.3, seed=507 + i, outline=False)
        sp.px([(int(x), top)], RAMPS["purple"][2])
    sp.fill(s.ellipse(7, 16.5, 6.5, 2), "leaf", mode="flat", texture=0.4, seed=512)
    return sp


def cache():
    """A trapper's log cache up on four tall posts, out of reach of the bears,
    with a little ladder leaning on it."""
    sp = prop(18, 32)
    s = sp.s
    ground_shadow(sp, 9, 7)
    posts = s.empty()
    for x in (3.5, 13):
        posts |= s.rect(x, 14, x + 1.6, 32)
    sp.fill(posts, "wood", mode="vcyl")
    sp.put(posts & s.rect(0, 16, 18, 18.5), RAMPS["steel"][3])  # tin to stop climbers
    box = s.rect(2, 6, 16, 14.5)
    sp.fill(box, "wood", mode="flat", texture=0.2, seed=513)
    for y in (8, 10, 12):
        sp.put(box & s.rect(0, y, 18, y + 0.5), RAMPS["wood"][1])
    sp.fill(s.poly([(0.5, 7), (9, 1), (17.5, 7)]), "brown", mode="flat", texture=0.3, seed=514)
    sp.fill(s.rect(7.5, 8.5, 10.5, 13), "brown", mode="flat")
    sp.put(s.line([(15, 32), (11, 14.5)], 0.45) | s.line([(17, 32), (13, 14.5)], 0.45), RAMPS["wood"][2])
    for t in (0.25, 0.5, 0.75):
        sp.put(s.line([(15 - 4 * t, 32 - 17.5 * t), (17 - 4 * t, 32 - 17.5 * t)], 0.35), RAMPS["wood"][2])
    return sp


def signposts():
    """A corner of the Sign Post Forest at Watson Lake: posts crowded with
    signs from home towns all over the world."""
    sp = prop(30, 30)
    s = sp.s
    ground_shadow(sp, 15, 13)
    for x in (4, 13, 23):
        sp.fill(s.rect(x, 2, x + 2, 30), "wood", mode="vcyl")
    colours = ["white", "blue", "green", "gold", "red", "cream", "steel", "orange", "white", "navy"]
    k = 0
    for x0, tops in ((0, (3, 8, 12.5, 17, 21)), (9, (2, 6.5, 11, 15.5, 20)), (19, (4, 9, 13, 18, 22.5))):
        for i, y in enumerate(tops):
            w = 8 + (k * 3) % 4
            board = s.rect(x0 + (k % 2), y, x0 + (k % 2) + w, y + 3.4, r=0.4)
            sp.fill(board, colours[k % len(colours)], mode="flat", bias=0.05)
            sp.px([(int(x0 + 2 + (k % 2) + j), int(y + 1.5)) for j in range(0, w - 3, 2)], OUTLINE)
            k += 1
    return sp


def pipeline():
    """The Trans-Alaska Pipeline running past on its zig-zag of H-shaped
    supports, silver in the sun."""
    sp = prop(48, 16)
    s = sp.s
    supports = s.empty()
    for x in (4, 18, 32, 44):
        supports |= s.rect(x, 7, x + 1, 16) | s.rect(x + 3, 7, x + 4, 16) | s.rect(x, 8, x + 4, 9)
    sp.fill(supports, "steel", mode="flat", bias=-0.2)
    pipe = s.rect(0, 3.5, 48, 7.5)
    sp.fill(pipe, "steel", mode="hcyl", bias=0.35, texture=0.08, seed=515)
    sp.put(s.rect(0, 4.5, 48, 5.2), RAMPS["white"][4])
    for x in (12, 25, 38):
        sp.put(s.rect(x, 3.5, x + 0.6, 7.5), RAMPS["steel"][2])  # joints
    return sp


def icefield():
    """The St. Elias Mountains far off over Kluane: white peaks and
    glaciers above dark ridges."""
    sp = prop(64, 34)
    s = sp.s
    range_ = s.poly([(0, 34), (5, 25), (9, 21), (14, 12), (17, 14), (22, 5), (25, 7), (28.5, 1), (32, 4), (35, 9),
                     (39, 6), (43, 12), (47, 10), (53, 18), (58, 21), (64, 34)])
    sp.fill(range_, "steel", mode="flat", radius=8, bias=-0.25, texture=0.25, clump=2, seed=516)
    snow = range_ & s.above(19)
    snow |= range_ & s.poly([(10, 24), (14, 16), (18, 26)]) | range_ & s.poly([(40, 22), (44, 13), (49, 24)])
    sp.fill(snow, "white", mode="flat", outline=False, bias=0.12, texture=0.12, seed=517)
    sp.put(range_ & s.below(27), RAMPS["green"][0], alpha=0.55)
    return sp


def sign_akhwy():
    """A brown Alaska Highway sign on two posts. The game writes ALCAN on it."""
    sp = prop(24, 22)
    s = sp.s
    for x in (4, 18):
        sp.fill(s.rect(x, 9, x + 2, 22), "wood", mode="vcyl")
    board = s.rect(0.5, 1, 23.5, 11, r=1)
    sp.fill(board, "brown", mode="flat", texture=0.2, seed=518)
    sp.put(edge(board), RAMPS["cream"][2])
    bolts(sp, [(5, 2), (19, 2)])
    for x in (5, 19):
        post_foot(sp, x)
    return sp


def chimney():
    """Chimney Rock: a cone of a hill with a tall thin spire of rock on top,
    off in the distance across the Platte valley."""
    sp = prop(26, 40)
    s = sp.s
    hill = s.poly([(0, 40), (6, 30), (10, 25.5), (11.5, 25), (14.5, 25), (16, 25.5), (20, 30), (26, 40)])
    spire = s.poly([(11.4, 25.5), (11.8, 8), (12.4, 4), (13.2, 3), (14, 4), (14.4, 8), (14.8, 25.5)])
    sp.fill(hill | spire, "cream", mode="vcyl", bias=-0.05, texture=0.25, seed=340)
    for y in (11, 17, 22, 29, 34):
        sp.put(s.line([(0, y), (26, y + 0.6)], 0.35) & (hill | spire), RAMPS["cream"][1])
    sp.fill(s.rect(11.6, 2.5, 14.6, 4.5, r=0.8) & spire, "white", mode="flat", outline=False)
    return sp


def covered_wagon():
    """An old covered wagon left by the roadside, its canvas patched."""
    sp = prop(30, 22)
    s = sp.s
    ground_shadow(sp, 15, 13)
    top = s.poly([(3, 12), (2, 6), (6, 2.5), (15, 1.5), (24, 2.5), (28, 6), (27, 12)])
    sp.fill(top, "cream", mode="vcyl", bias=0.1)
    for x in (9, 15, 21):
        sp.put(s.line([(x, 1.8), (x, 11.5)], 0.35) & top, RAMPS["cream"][1])
    sp.fill(s.rect(17, 5, 20, 8), "cream", mode="flat", bias=-0.15, outline=False)
    sp.fill(s.rect(2.5, 11.5, 27.5, 16, r=0.5), "wood", mode="hcyl", texture=0.3, seed=341)
    for cx, r in ((7, 5.2), (23, 4.4)):
        rim = s.circle(cx, 22 - r, r) & ~s.circle(cx, 22 - r, r - 1)
        spokes = s.rect(-2, -2, -1, -1)
        for i in range(4):
            a = i * math.pi / 4
            spokes |= s.line([(cx - math.cos(a) * r, 22 - r - math.sin(a) * r), (cx + math.cos(a) * r, 22 - r + math.sin(a) * r)], 0.35)
        sp.fill(rim | spokes, "wood", mode="flat", bias=-0.15)
    return sp


def pronghorn():
    """A pronghorn, tan with a white rump, its little horns up, out in the sagebrush."""
    sp = prop(18, 15)
    s = sp.s
    ground_shadow(sp, 9, 6, 1)
    legs = s.rect(4, 8, 5, 15) | s.rect(6, 8, 7, 15) | s.rect(11, 8, 12, 15) | s.rect(13, 8, 14, 15)
    sp.fill(legs, "orange", mode="flat", bias=-0.25)
    body = s.ellipse(9, 7.5, 6, 2.8) | s.poly([(13, 6), (15, 1.8), (16.6, 2.6), (15.5, 7)])
    sp.fill(body, "orange", mode="vcyl", bias=-0.1)
    sp.fill(s.ellipse(9, 9.3, 4.5, 1.1) & body, "white", mode="flat", outline=False)
    sp.fill(s.circle(3.6, 7, 1.6) & body, "white", mode="flat", outline=False)
    sp.fill(s.line([(15.4, 2), (15.1, 0)], 0.35) | s.line([(16.2, 2.2), (16.4, 0.2)], 0.35), "black", mode="flat", outline=False)
    return sp


def sign_us26():
    """A US 26 shield on a post, for the Pioneer Trail."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS), in the same font as the rest.
    return sp


# --- The Road to Hana -----------------------------------------------------------


def banana():
    """A banana plant: broad ragged leaves fanning out of a green stalk, and
    a bunch of green bananas hanging under a purple flower."""
    sp = prop(26, 36)
    s = sp.s
    ground_shadow(sp, 13, 6)
    sp.fill(s.poly([(11, 36), (15, 36), (14.5, 14), (11.5, 14)]), "leaf", mode="vcyl", bias=-0.15, texture=0.2, seed=601)
    for i, (tip, mid) in enumerate((((1, 20), (5, 10)), ((25, 18), (21, 9)), ((5, 3), (9, 5)), ((22, 1), (17, 4)),
                                    ((13, 0), (13.5, 6)))):
        leaf = s.line([(13, 14), mid, tip], 3.4)
        sp.fill(leaf, "leaf", mode="flat", bias=0.05 - 0.04 * i, texture=0.25, seed=602 + i)
        sp.put(s.line([(13, 14), mid, tip], 0.35), RAMPS["leaf"][3], alpha=0.7)
        # The tears in the leaves where the wind has shredded them.
        for t in (0.45, 0.75):
            x = mid[0] + (tip[0] - mid[0]) * t
            y = mid[1] + (tip[1] - mid[1]) * t
            sp.erase(s.line([(x, y + 1.4), (x + 0.4, y + 2.6)], 0.45) & leaf & ~s.line([(13, 14), mid, tip], 0.6))
    bunch = s.ellipse(16.5, 19.5, 2.4, 3.4)
    sp.fill(bunch, "green", mode="flat", bias=0.15, texture=0.3, seed=607)
    for y in (17.5, 19.5, 21.5):
        sp.put(s.line([(14.5, y), (18.5, y + 0.5)], 0.3) & bunch, RAMPS["green"][1])
    sp.put(s.line([(15, 15), (16.5, 16.2)], 0.4), RAMPS["leaf"][1])
    sp.fill(s.ellipse(16.8, 24.4, 1.2, 1.8), "purple", mode="flat", bias=0.1)
    return sp


def eucalyptus():
    """A rainbow eucalyptus: a smooth trunk streaked green, orange, blue and
    purple where the bark peels, under a high airy crown."""
    sp = prop(30, 48)
    s = sp.s
    ground_shadow(sp, 15, 7)
    trunk = s.poly([(11, 48), (19, 48), (17.5, 30), (17, 18), (20.5, 10), (19, 9.5), (15.5, 15), (12, 9), (10.5, 10),
                    (13.5, 19), (13, 30)])
    sp.fill(trunk, "tan", mode="vcyl", bias=0.05)
    rng = np.random.RandomState(608)
    colours = ["green", "orange", "blue", "purple", "gold", "red"]
    for i in range(16):
        x = rng.uniform(11.5, 18.5)
        y = rng.uniform(12, 44)
        streak = s.line([(x, y), (x + rng.uniform(-0.6, 0.6), y + rng.uniform(3, 7))], rng.uniform(0.6, 1.1))
        sp.put(streak & trunk, RAMPS[colours[i % len(colours)]][2 + i % 2], alpha=0.85)
    leaves(sp, [(6, 8, 5), (14, 4.5, 5.5), (23, 7, 5.5), (10, 11, 4), (20, 11, 4)], seed=609, clump=1.4)
    return sp


def bamboo():
    """A stand of tall bamboo, segmented green canes with sprays of narrow leaves."""
    sp = prop(18, 48)
    s = sp.s
    ground_shadow(sp, 9, 6)
    for i, (x, top, lean) in enumerate(((3, 4, -1.2), (7, 0, -0.3), (10.5, 2, 0.4), (14, 6, 1.2))):
        cane = s.line([(x, 48), (x + lean, top)], 1.6)
        sp.fill(cane, "leaf" if i % 2 else "green", mode="vcyl", bias=0.1)
        for y in range(int(top) + 5, 46, 6):
            t = (48 - y) / (48 - top)
            sp.put(s.rect(x + lean * t - 1, y, x + lean * t + 1, y + 0.6), RAMPS["green"][0], alpha=0.8)
        for k, y in enumerate((top + 3, top + 12, top + 20)):
            t = (48 - y) / (48 - top)
            cx = x + lean * t
            d = -1 if (i + k) % 2 else 1
            sp.put(s.line([(cx, y), (cx + d * 4, y + 2)], 0.7) | s.line([(cx, y + 1), (cx + d * 3.2, y + 4)], 0.6), RAMPS["leaf"][3])
    return sp


def taro():
    """A taro patch: big heart-shaped leaves standing up out of the flooded lo'i."""
    sp = prop(30, 16)
    s = sp.s
    water = s.rect(0, 12, 30, 16, r=1)
    sp.fill(water, "cyan", mode="flat", bias=-0.25)
    sp.put(s.line([(2, 13.5), (9, 13.5)], 0.4) | s.line([(16, 14.5), (24, 14.5)], 0.4), RAMPS["white"][3], alpha=0.6)
    for i, (x, y, flip) in enumerate(((4, 6, 1), (10, 3, -1), (15.5, 5, 1), (21, 2.5, -1), (26, 6.5, 1))):
        sp.put(s.line([(x, 13), (x + flip * 0.6, y + 3)], 0.4), RAMPS["leaf"][1])
        leaf = s.ellipse(x + flip * 1.2, y + 1.5, 3, 2.3) & ~s.poly([(x - flip * 0.5, y + 3.6), (x + flip * 1.4, y + 1.8),
                                                                   (x - flip * 2, y + 5)])
        sp.fill(leaf, "leaf", mode="flat", bias=0.08 - 0.04 * (i % 2))
        sp.put(s.line([(x, y + 3), (x + flip * 2.6, y)], 0.3) & leaf, RAMPS["leaf"][3])
    return sp


def fruit_stand():
    """A banana bread stand in the jungle: a little shack under a tin roof,
    bunches of bananas hanging from the eave and a hand-painted yellow sign."""
    sp = prop(30, 26)
    s = sp.s
    ground_shadow(sp, 15, 14)
    for x in (2, 26):
        sp.fill(s.rect(x, 6, x + 1.5, 26), "wood", mode="vcyl")
    roof = s.poly([(0, 7), (3, 2), (27, 2), (30, 7)])
    sp.fill(roof, "rust", mode="flat", texture=0.3, seed=610)
    for x in range(2, 29, 3):
        sp.put(roof & s.rect(x, 0, x + 0.8, 8), RAMPS["rust"][3])
    sp.fill(s.rect(3, 15, 27, 20), "wood", mode="flat", texture=0.25, seed=611)
    # Loaves on the counter, and bananas and coconuts.
    for x in (5, 10.5):
        sp.fill(s.rect(x, 12.5, x + 4.5, 15, r=1), "brown", mode="vcyl", bias=0.15)
    for x in (17, 20):
        sp.fill(s.circle(x, 13.6, 1.5), "brown", radius=1, bias=-0.15)
    sp.fill(s.ellipse(24, 13.6, 2, 1.4), "gold", mode="flat", bias=0.1)
    for x in (7, 19):
        sp.fill(s.ellipse(x, 9.5, 1.6, 2.2), "gold", mode="flat", bias=0.05)
        sp.put(s.rect(x - 0.2, 7, x + 0.3, 7.6), RAMPS["brown"][1])
    sign = s.rect(7, 20.5, 23, 24.5)
    sp.fill(sign, "gold", mode="flat", bias=0.15)
    sp.put(s.rect(8.5, 21.8, 21.5, 22.4) | s.rect(8.5, 23, 17, 23.5), RAMPS["brown"][1])
    return sp


def onelane():
    """A yellow ONE LANE BRIDGE sign: there are dozens on the road to Hana."""
    sp = prop(16, 26)
    s = sp.s
    sp.fill(s.rect(7, 12, 9, 26), "steel", mode="vcyl")
    board = s.poly([(8, 0), (16, 8), (8, 16), (0, 8)])
    sp.fill(board, "gold", mode="flat", bias=0.15)
    sp.put(edge(board), RAMPS["black"][1])
    # The little picture: a road squeezing down to one lane across a bridge.
    sp.put(s.rect(4.5, 6.2, 11.5, 7) | s.rect(4.5, 9.4, 11.5, 10.2), RAMPS["black"][1])
    sp.put(s.line([(3.5, 5), (5, 6.4)], 0.5) | s.line([(12.5, 5), (11, 6.4)], 0.5) | s.line([(3.5, 11.6), (5, 10)], 0.5)
           | s.line([(12.5, 11.6), (11, 10)], 0.5), RAMPS["black"][1])
    post_foot(sp, 8)
    return sp


def sign_hi360():
    """A Hawaii route marker on a post: a white rounded shield with a pointed
    top on a black plate. The game writes 360 on it."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    sp.fill(s.rect(0, 0, 18, 15.6, r=1), "black", mode="flat", bias=-0.2)
    shield = s.poly([(9, 1), (15.5, 3.6), (16, 9), (13.5, 12.6), (9, 14.2), (4.5, 12.6), (2, 9), (2.5, 3.6)])
    sp.put(shield, RAMPS["white"][3])
    sp.put(shield & s.rect(0, 0, 4.5, 20), RAMPS["white"][4])
    bolts(sp, [(9, 0), (9, 14)])
    post_foot(sp, 9)
    return sp


def sign_ab93():
    """An Alberta highway marker on a post: a white shield on a black plate,
    with a green band along the foot. The game writes 93 on it."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    sp.fill(s.rect(0, 0, 18, 15.6, r=1), "black", mode="flat", bias=-0.2)
    shield = s.poly([(2.5, 1.4), (15.5, 1.4), (15.5, 9.5), (13, 13), (9, 14.4), (5, 13), (2.5, 9.5)])
    sp.put(shield, RAMPS["white"][3])
    sp.put(shield & s.rect(0, 0, 4.5, 20), RAMPS["white"][4])
    sp.put(shield & s.below(11.2), RAMPS["green"][2])
    bolts(sp, [(9, 0), (9, 14)])
    post_foot(sp, 9)
    return sp



def sign_us395():
    """A US 395 shield on a post, for the road up the east side of the Sierra."""
    sp = prop(18, 28)
    s = sp.s
    sp.fill(s.rect(8, 12, 10.5, 28), "wood", mode="vcyl")
    us_shield(sp)
    # The number is written on in the game (Scenery.SIGN_NUMBERS).
    return sp


def joshua():
    """A Joshua tree: a shaggy trunk forking into crooked arms, each ending
    in a spiky green tuft."""
    sp = prop(30, 44)
    s = sp.s
    ground_shadow(sp, 15, 8)
    limbs = s.line([(15, 44), (15, 26), (10, 18), (8, 10)], 2.4) | s.line([(15, 27), (21, 20), (22, 12)], 2.0) \
        | s.line([(10.5, 19), (5, 16), (4, 11)], 1.6) | s.line([(20.5, 21), (25, 19), (26.5, 14)], 1.5)
    sp.fill(limbs, "brown", mode="vcyl", texture=0.5, clump=0.8, seed=371)
    for x, y, r in ((8, 9, 3.4), (22, 11, 3.6), (4, 10, 2.6), (26.5, 13, 2.6)):
        tuft = s.empty()
        for k in range(9):
            a = -math.pi / 2 + (k - 4) * 0.36
            tuft |= s.line([(x, y + 1.5), (x + math.cos(a) * r * 1.4, y + 1.5 + math.sin(a) * r * 1.4)], 0.45)
            tuft |= s.line([(x, y + 1.5), (x + math.cos(a + math.pi) * r * 0.7, y + 1.5 + math.sin(a + math.pi) * r * 0.5)], 0.45)
        tuft |= s.circle(x, y + 1.5, r * 0.5)
        sp.fill(tuft, "leaf", mode="flat", bias=0.0)
    return sp


def tufa():
    """Mono Lake's tufa towers: knobbly pale limestone spires standing up out
    of the still blue water."""
    sp = prop(44, 30)
    s = sp.s
    sp.fill(s.ellipse(22, 27.5, 21, 2.4), "cyan", mode="flat", bias=-0.1, outline=False)
    for cx, w, h, seed in ((9, 4.5, 14, 381), (19, 6, 22, 382), (29, 4, 12, 383), (36, 5, 17, 384)):
        tower = s.poly([(cx - w, 28), (cx - w * 0.8, 20), (cx - w * 0.55, 28 - h * 0.7), (cx - w * 0.2, 28 - h),
                        (cx + w * 0.3, 28 - h * 0.9), (cx + w * 0.6, 28 - h * 0.55), (cx + w * 0.9, 22), (cx + w, 28)])
        for k in range(3):
            tower |= s.circle(cx + (k - 1) * w * 0.45, 28 - h * (0.35 + 0.2 * k), w * 0.35)
        sp.fill(tower, "cream", mode="vcyl", radius=3, bias=-0.05, texture=0.45, clump=1.2, seed=seed)
    sp.put(s.rect(0, 26.6, 44, 27.2), RAMPS["cyan"][3], alpha=0.7)
    return sp


def halfdome():
    """Half Dome far off down the valley: a granite dome with one side
    sheared clean away, over the dark pines."""
    sp = prop(56, 36)
    s = sp.s
    dome = s.poly([(8, 36), (11, 20), (12.5, 6), (15, 3), (24, 2), (33, 5), (41, 12), (48, 22), (54, 36)])
    sp.fill(dome, "steel", mode="flat", radius=8, bias=0.1, texture=0.25, clump=2, seed=385)
    face = s.poly([(8, 36), (11, 20), (12.5, 6), (15, 3), (17, 3.5), (18, 18), (17, 36)])
    sp.put(face & dome & ~edge(dome), RAMPS["steel"][1])
    for x in (13, 15.5):
        sp.put(s.line([(x, 8), (x - 0.6, 32)], 0.3) & dome & ~edge(dome), RAMPS["steel"][0], alpha=0.6)
    sp.put(s.line([(17.5, 4), (18, 30)], 0.3) & dome, RAMPS["steel"][3], alpha=0.6)
    sp.put(dome & s.below(30), RAMPS["green"][1], alpha=0.7)
    for x in range(2, 56, 5):
        sp.fill(s.poly([(x, 36), (x + 2.2, 28 + (x % 3)), (x + 4.4, 36)]), "leaf", mode="flat", bias=-0.35, outline=False)
    return sp


# The Romantic Road, through southern Germany.

def sign_romantic():
    """A brown tourist-route sign on a post, the kind that marks the Romantic
    Road all the way down: white letters on brown. The game writes RS on."""
    sp = prop(22, 28)
    s = sp.s
    sp.fill(s.rect(10, 12, 12.5, 28), "steel", mode="vcyl")
    sp.fill(s.rect(0, 0, 22, 14.6, r=1), "brown", mode="flat", bias=-0.1)
    sp.put(edge(s.rect(1.5, 1.5, 20.5, 13.1, r=0.5)) & s.rect(1.5, 1.5, 20.5, 13.1, r=0.5), RAMPS["white"][3])
    bolts(sp, [(11, 0), (11, 13)])
    post_foot(sp, 11)
    return sp


def halftimber():
    """A Franconian half-timbered house: white plaster crossed with dark oak
    beams, a steep red tile roof, and geraniums in the window boxes."""
    sp = prop(30, 42)
    s = sp.s
    ground_shadow(sp, 15, 14)
    walls = s.rect(3, 17, 27, 42)
    sp.fill(walls, "cream", mode="flat", bias=0.25, texture=0.15, seed=501)
    beams = s.empty()
    for y in (17, 29, 41):
        beams |= s.rect(3, y, 27, y + 1.2)
    for x in (3, 9, 15, 21, 25.8):
        beams |= s.rect(x, 17, x + 1.2, 42)
    beams |= s.line([(4, 28.5), (9.5, 18)], 0.9) | s.line([(21.5, 18), (26.5, 28.5)], 0.9)
    beams |= s.line([(4, 40.5), (9.5, 30)], 0.9) | s.line([(21.5, 30), (26.5, 40.5)], 0.9)
    sp.put(beams & walls, RAMPS["brown"][1])
    gable = s.poly([(3, 17.5), (15, 1), (27, 17.5)])
    sp.fill(gable, "cream", mode="flat", bias=0.2, texture=0.15, seed=502)
    gbeams = s.line([(15, 3), (15, 17)], 1.0) | s.rect(5, 11, 25, 12) | s.line([(8, 16.5), (13, 11.5)], 0.8) \
        | s.line([(22, 16.5), (17, 11.5)], 0.8)
    sp.put(gbeams & gable, RAMPS["brown"][1])
    roof = s.poly([(0.5, 19), (15, -1), (29.5, 19), (27.5, 19), (15, 2.5), (2.5, 19)])
    sp.fill(roof, "red", mode="hcyl", radius=1.5, bias=-0.1)
    for x, y in ((5, 21), (17, 21), (5, 32), (17, 32), (12, 6.5)):
        w = 3 if y == 6.5 else 4
        sp.fill(s.rect(x + 0.6, y, x + 0.6 + w, y + 4.5), "glass", mode="flat")
        if y > 10:
            sp.put(s.rect(x, y + 4.5, x + w + 1.2, y + 5.6), RAMPS["red"][2])
            sp.px([(int(x + 1), int(y + 4)), (int(x + 3), int(y + 4))], RAMPS["pink"][3])
    sp.fill(s.rect(11, 33, 14.6, 42, r=1.5), "wood", mode="vcyl")
    return sp


def vineyard():
    """Rows of vines staked up the slope of the Tauber valley."""
    sp = prop(34, 22)
    s = sp.s
    slope = s.poly([(0, 22), (0, 14), (34, 4), (34, 22)])
    sp.fill(slope, "leaf", mode="flat", bias=-0.25, texture=0.3, seed=503, outline=False)
    for i in range(5):
        x0 = 2 + i * 7
        top = 14 - i * 2.2
        sp.put(s.line([(x0, 22), (x0 + 3, top)], 0.5), RAMPS["wood"][1])
        vine = s.empty()
        for k in range(4):
            y = top + 1.5 + k * 1.8
            vine |= s.ellipse(x0 + 2.4 - k * 0.4, y, 2.2, 1.1)
        sp.fill(vine, "leaf", mode="flat", bias=0.15, texture=0.4, clump=1.0, seed=504 + i)
        if i % 2 == 0:
            sp.px([(int(x0 + 2), int(top + 4)), (int(x0 + 3), int(top + 6))], RAMPS["purple"][2])
    return sp


def onion():
    """A white Bavarian chapel with an onion dome on its tower."""
    sp = prop(26, 46)
    s = sp.s
    ground_shadow(sp, 13, 12)
    sp.fill(s.rect(4, 30, 22, 46), "white", mode="vcyl")
    sp.fill(s.poly([(2.5, 31), (13, 24), (23.5, 31)]), "red", mode="flat", bias=-0.1)
    sp.fill(s.rect(9, 14, 17, 31), "white", mode="vcyl")
    sp.fill(s.ellipse(13, 13.2, 4.6, 1.6), "green", mode="hcyl", bias=-0.2)
    dome = s.ellipse(13, 9.5, 5.2, 3.6) | s.poly([(9, 8), (13, 3.5), (17, 8)])
    sp.fill(dome, "green", mode="dome", bias=0.0)
    sp.fill(s.rect(11.8, 2, 14.2, 4.5), "green", mode="vcyl", bias=-0.1)
    sp.fill(s.circle(13, 1.6, 1.3), "green", mode="dome", outline=False)
    sp.put(s.rect(12.7, -1, 13.3, 1), RAMPS["gold"][3])
    sp.fill(s.rect(11, 18, 15, 21, r=1.5), "black", mode="flat")
    sp.fill(s.rect(12, 23, 14, 23 + 2), "gold", mode="flat", outline=False)
    for x in (6, 18):
        sp.fill(s.rect(x - 1, 34, x + 1.5, 40, r=1), "glass", mode="vcyl")
    sp.fill(s.rect(11, 39, 15, 46, r=1.5), "brown", mode="vcyl")
    return sp


def maypole():
    """A Bavarian maypole: a tall pole striped blue and white, a wreath and
    little signs of the village trades up its sides."""
    sp = prop(16, 52)
    s = sp.s
    ground_shadow(sp, 8, 4)
    pole = s.rect(7, 3, 9.2, 52)
    sp.fill(pole, "white", mode="vcyl", outline=False)
    for y in range(4, 52, 4):
        sp.put(s.poly([(7, y + 2), (9.2, y), (9.2, y + 1.8), (7, y + 3.8)]) & pole, RAMPS["blue"][3])
    sp.fill(s.poly([(5, 4), (8, 0), (11, 4), (8, 3)]), "leaf", mode="flat")
    sp.fill(s.ellipse(8, 8, 4.5, 1.3) & ~s.ellipse(8, 8, 2.5, 0.6), "leaf", mode="flat", outline=False)
    for y, side in ((15, -1), (23, 1), (31, -1), (39, 1)):
        x0 = 9.2 if side > 0 else 2
        sp.put(s.rect(x0 if side > 0 else 5.5, y + 1, (x0 + 1.5) if side > 0 else 7, y + 1.5), RAMPS["black"][2])
        sp.fill(s.rect(x0 + (1.5 if side > 0 else 0), y - 1, x0 + (6 if side > 0 else 3.5), y + 3, r=0.5),
                "cream", mode="flat")
        sp.px([(int(x0 + (3 if side > 0 else 1.5)), y + 1)], RAMPS["red"][2])
    return sp


def castle():
    """A castle on a wooded hill: walls, a keep and a round tower with
    a pointed red roof, flag flying."""
    sp = prop(48, 44)
    s = sp.s
    hill = s.poly([(0, 44), (6, 34), (14, 29), (34, 28), (42, 33), (48, 44)])
    sp.fill(hill, "leaf", mode="flat", bias=-0.15, texture=0.45, clump=1.6, seed=505)
    walls = s.rect(10, 20, 38, 30)
    for x in range(10, 38, 3):
        walls |= s.rect(x, 18.5, x + 1.6, 20)
    sp.fill(walls, "cream", mode="flat", bias=0.0, texture=0.25, seed=506)
    keep = s.rect(14, 9, 22, 21)
    for x in range(14, 22, 3):
        keep |= s.rect(x, 7.5, x + 1.6, 9)
    sp.fill(keep, "cream", mode="vcyl", texture=0.2, seed=507)
    tower = s.rect(29, 11, 35, 21)
    sp.fill(tower, "white", mode="vcyl")
    sp.fill(s.poly([(28, 11.5), (32, 2), (36, 11.5)]), "red", mode="vcyl")
    sp.put(s.rect(31.7, -1, 32.3, 3), RAMPS["black"][2])
    sp.put(s.poly([(32.3, -0.5), (35.5, 0.5), (32.3, 1.6)]), RAMPS["red"][3])
    for x, y in ((17, 12), (31, 14), (24, 23), (13, 23), (34, 23)):
        sp.fill(s.rect(x, y, x + 1.6, y + 2.8, r=0.6), "black", mode="flat", outline=False)
    sp.fill(s.rect(22.5, 25, 26, 30, r=1.6), "brown", mode="flat")
    return sp


def cow():
    """A brown Allgäu cow with a bell round her neck, grazing."""
    sp = prop(26, 18)
    s = sp.s
    ground_shadow(sp, 13, 10)
    legs = s.empty()
    for x in (6, 8.5, 17, 19.5):
        legs |= s.rect(x, 11, x + 1.6, 18)
    sp.fill(legs, "tan", mode="flat", bias=-0.15)
    body = s.ellipse(13.5, 8.5, 8.5, 4.5)
    sp.fill(body, "tan", mode="vcyl", bias=0.05)
    head = s.poly([(5.5, 6), (2, 9), (1, 13), (3.5, 14.5), (6, 11)])
    sp.fill(head, "tan", mode="flat", bias=0.1)
    sp.fill(s.ellipse(2.2, 13.5, 1.6, 1.1), "cream", mode="flat", outline=False)
    sp.put(s.line([(4.5, 6.5), (3.5, 4.5)], 0.5), RAMPS["cream"][3])
    sp.put(s.line([(22, 7), (24.5, 11)], 0.5), RAMPS["tan"][1])
    sp.put(s.rect(5.5, 11.5, 7, 12), RAMPS["red"][1])
    sp.fill(s.circle(6.2, 13.2, 1.1), "gold", mode="dome", outline=False)
    sp.px([(3, 9)], OUTLINE)
    return sp


def towerwall():
    """A stretch of old town wall with a covered walkway and a gate tower,
    its steep red roof and clock face."""
    sp = prop(40, 44)
    s = sp.s
    ground_shadow(sp, 20, 18)
    wall = s.rect(0, 26, 40, 44)
    sp.fill(wall, "tan", mode="flat", bias=0.1, texture=0.4, clump=1.2, seed=508)
    sp.fill(s.poly([(0, 26.5), (0, 22), (40, 22), (40, 26.5)]), "red", mode="hcyl", radius=1, bias=-0.15)
    for x in range(2, 40, 5):
        sp.put(s.rect(x, 22.5, x + 0.8, 26), RAMPS["wood"][1])
    tower = s.rect(13, 10, 27, 44)
    sp.fill(tower, "cream", mode="vcyl", texture=0.25, seed=509)
    sp.fill(s.poly([(12, 10.5), (20, -0.5), (28, 10.5)]), "red", mode="vcyl")
    sp.fill(s.circle(20, 15.5, 2.6), "white", mode="flat")
    sp.put(s.line([(20, 15.5), (20, 13.6)], 0.4) | s.line([(20, 15.5), (21.5, 15.5)], 0.4), RAMPS["black"][2])
    sp.fill(s.rect(16.5, 32, 23.5, 44, r=3.4), "black", mode="flat", bias=-0.1)
    sp.fill(s.rect(17.5, 21, 19, 24, r=0.6), "black", mode="flat", outline=False)
    sp.fill(s.rect(21, 21, 22.5, 24, r=0.6), "black", mode="flat", outline=False)
    return sp


def alps():
    """The Alps far off over the meadows: grey limestone peaks with snow in
    their folds, blue in the distance."""
    sp = prop(70, 32)
    s = sp.s
    far = s.poly([(0, 32), (5, 22), (11, 18), (17, 10), (21, 13), (27, 4), (31, 8), (36, 6), (42, 14), (48, 9),
                  (53, 3), (57, 7), (62, 14), (66, 18), (70, 32)])
    sp.fill(far, "steel", mode="flat", radius=8, bias=-0.1, texture=0.25, clump=2, seed=510)
    snow = s.empty()
    for pts in ([(25, 7), (27, 4), (31, 8), (28.5, 10)], [(51.5, 6), (53, 3), (57, 7), (54, 9)],
                [(15.5, 13), (17, 10), (21, 13), (18, 15)], [(46.5, 11), (48, 9), (50, 13)], [(34, 8), (36, 6), (39, 11)]):
        snow |= s.poly(pts)
    sp.fill(snow & far, "white", mode="flat", outline=False, bias=0.1)
    sp.put(far & s.below(26), RAMPS["green"][1], alpha=0.7)
    return sp

SCENERY = {
    "tree": tree, "fence": fence, "corn": corn, "hay": hay, "barn": barn, "silo": silo,
    "windmill": windmill, "grass": grass, "pumpjack": pumpjack,
    "saguaro": saguaro, "barrel_cactus": barrel_cactus, "rock": rock, "mesa": mesa, "tumbleweed": tumbleweed,
    "palm": palm, "bush": bush, "sign66": sign66, "pole": pole,
    "sign101": sign101, "fir": fir, "fern": fern, "lighthouse": lighthouse,
    "birch": birch, "cypress": cypress, "cotton": cotton, "sign_grr": sign_grr,
    "maple": maple, "church": church, "stonewall": stonewall, "sign90": sign90,
    "sign_brp": sign_brp, "cabin": cabin, "snowman": snowman, "pumpkin": pumpkin, "flag": flag,
    "heart_sign": heart_sign, "pot_of_gold": pot_of_gold, "cornshock": cornshock, "balloons": balloons,
    "sign_mm": sign_mm, "mangrove": mangrove, "umbrella": umbrella, "flamingo": flamingo,
    "marker": marker, "pelican": pelican,
    "arch": arch, "hoodoo": hoodoo, "juniper": juniper, "sage": sage, "sign12": sign12,
    "shack": shack, "traps": traps, "sign_us1": sign_us1, "wildflowers": wildflowers,
    "covered_bridge": covered_bridge, "cider_stand": cider_stand, "ice_cream": ice_cream, "fair": fair,
    "aspen": aspen, "ponderosa": ponderosa, "dune": dune, "rabbitbrush": rabbitbrush, "snowfence": snowfence,
    "elk": elk, "sign_us24": sign_us24,
    "stump": stump, "volcano": volcano, "waterfall": waterfall, "lavarock": lavarock, "sign_us97": sign_us97,
    "longhorn": longhorn, "peach_stand": peach_stand, "ocotillo": ocotillo, "yucca": yucca, "sign_us90": sign_us90,
    "cherry_tree": cherry_tree, "pasty_shack": pasty_shack, "sign_us2": sign_us2,
    "chimney": chimney, "covered_wagon": covered_wagon, "pronghorn": pronghorn, "sign_us26": sign_us26,
    "teton": teton, "geyser": geyser, "bison": bison, "moose": moose, "goat": goat, "sign_us89": sign_us89,
    "liveoak": liveoak, "seaoats": seaoats, "shrimpboat": shrimpboat, "sign_us17": sign_us17,
    "sign_us30": sign_us30, "lh_marker": lh_marker,
    "spruce": spruce, "caribou": caribou, "sheep": sheep, "grizzly": grizzly, "fireweed": fireweed, "cache": cache,
    "signposts": signposts, "pipeline": pipeline, "icefield": icefield, "sign_akhwy": sign_akhwy,
    "banana": banana, "eucalyptus": eucalyptus, "bamboo": bamboo, "taro": taro, "fruit_stand": fruit_stand,
    "onelane": onelane, "sign_hi360": sign_hi360, "sign_ab93": sign_ab93,
    "sign_us395": sign_us395, "joshua": joshua, "tufa": tufa, "halfdome": halfdome,
    "sign_romantic": sign_romantic, "halftimber": halftimber, "vineyard": vineyard, "onion": onion,
    "maypole": maypole, "castle": castle, "cow": cow, "towerwall": towerwall, "alps": alps,
}


# --- Companions ------------------------------------------------------------------
# Animals that trot along behind your ride: 28x22 image px, facing right,
# sitting, asleep, and in RUN_FRAMES frames of a bounding run.

RUN_FRAMES = 4
# Where the last companion drawn has its head: (x, y, radius) in image px.
# main() writes them all to scripts/companion_anchors.gd, so the game can
# put a collar, a bandana or a bow on it.
LAST_HEAD = [0, 0, 0]

PETS = {
    "dog": {"coat": "wood", "belly": "cream", "ear": "brown", "tail": "wood"},
    "cat": {"coat": "orange", "belly": "cream", "ear": "orange", "tail": "orange"},
    "raccoon": {"coat": "steel", "belly": "white", "ear": "black", "tail": "steel"},
    "marmot": {"coat": "brown", "belly": "gold", "ear": "brown", "tail": "brown"},
    "jackrabbit": {"coat": "cream", "belly": "white", "ear": "cream", "tail": "white"},
    "otter": {"coat": "brown", "belly": "cream", "ear": "brown", "tail": "brown"},
    "bison": {"coat": "rust", "belly": "orange", "ear": "rust", "tail": "rust"},
    "prairiedog": {"coat": "tan", "belly": "cream", "ear": "tan", "tail": "tan"},
    "husky": {"coat": "black", "belly": "white", "ear": "black", "tail": "black"},
    "goat": {"coat": "white", "belly": "cream", "ear": "white", "tail": "white"},
    # The gator has a long low body of its own (see gator()).
    "gator": {"gator": True, "coat": "leaf", "belly": "sage"},
    # Birds waddle on two feet (see bird()).
    "puffin": {"bird": True, "coat": "black", "belly": "white", "beak": "orange", "feet": "orange"},
    "goose": {"bird": True, "coat": "wood", "belly": "cream", "beak": "black", "feet": "black"},
    # The nene, Hawaii's own goose: barred brown, a black face with buff
    # cheeks, and a pale neck in dark furrows.
    "nene": {"bird": True, "coat": "tan", "belly": "cream", "beak": "black", "feet": "black"},
    "pelican": {"bird": True, "coat": "steel", "belly": "white", "beak": "gold", "feet": "black"},
    # The roadrunner: a streaky brown cuckoo of the desert, long-legged, with
    # a shaggy crest, a long tail cocked up behind and a long straight bill.
    "roadrunner": {"bird": True, "coat": "wood", "belly": "cream", "beak": "black", "feet": "steel"},
}


def pet(kind, pose):
    """A companion in one pose, chibi style: a big head with a shining eye
    and a blush, a round body, paws, and each one's own tail and ears."""
    look = PETS[kind]
    if look.get("bird"):
        return bird(kind, pose)
    if look.get("gator"):
        return gator(pose)
    sp = Sprite(28, 22)
    s = sp.s
    ground_shadow(sp, 14, 9)
    coat, belly = look["coat"], look["belly"]
    dark = RAMPS[coat][1]
    if pose == "sleep":
        # Curled up in a ball, the tail wrapped round the front, head tucked.
        body = s.ellipse(12.5, 16.2, 9, 5)
        sp.fill(body, coat, radius=4, bias=0.1, texture=0.2, seed=401)
        sp.put(s.ellipse(12.5, 19.6, 6.5, 1.4) & body & ~edge(body), RAMPS[belly][3])
        _pet_marks(sp, kind, body, 12.5, 13)
        if kind == "jackrabbit":
            puff = s.circle(4.4, 16.5, 2.4)
            sp.fill(puff, "white", radius=1)
            sp.put(puff & ~edge(puff), RAMPS["white"][4])
        else:
            tail = s.line([(4.5, 18), (7, 20.6), (15, 20.8), (18, 19.5)] if kind not in ("marmot", "prairiedog", "bison")
                          else [(4.5, 18.5), (3, 20.5)], 3 if kind in ("raccoon", "marmot", "otter") else 2)
            sp.fill(tail, look["tail"], mode="hcyl", bias=0.05)
        if kind == "raccoon":
            for x in (8, 12, 16):
                sp.put(tail & s.rect(x, 0, x + 1.4, 22) & ~edge(tail), RAMPS["black"][2])
        hx, hy = 20.5, 14.8
        _pet_head(sp, kind, look, hx, hy, asleep=True)
        return sp
    sit = pose == "sit"
    # Round the run: the legs stretch out and gather in, the body rises
    # between strides, and the tail swings behind.
    a = 0.0 if sit else int(pose[3:]) * 2 * math.pi / RUN_FRAMES
    step = 0 if sit else math.sin(a) * 1.2
    bob = 0 if sit else -round(abs(math.sin(a)) * 2) / 2
    if sit and kind == "prairiedog":
        # Sitting bolt upright on its haunches, on the lookout.
        body = s.ellipse(12.5, 15, 4.6, 6.2)
        tail_pts = [(9, 20.2), (6, 20.6)]
        far = s.rect(11.6, 19, 13.6, 21.2, r=0.6)
        near = s.rect(14.4, 19, 16.4, 21.3, r=0.6)
        hx, hy = 14, 6.4
    elif sit:
        body = s.ellipse(10.5, 16.8, 5.8, 4.4) | s.ellipse(14.5, 13.8, 3.8, 5.2)
        tail_pts = {"raccoon": [(6, 19.6), (1.5, 18.5)], "marmot": [(6, 19.6), (3, 19.2)],
                    "jackrabbit": [(5.6, 18.6)], "otter": [(6, 20), (1, 20.4)], "prairiedog": [(6, 19.6), (3.4, 18.6)],
                    "bison": [(6, 17), (4.6, 20.4)], "goat": [(6, 17.6), (4.6, 16.2)]}.get(kind, [(6, 20), (2.5, 19.5), (2, 15.5)])
        far = s.rect(13.2, 15, 15, 21.2, r=0.6)
        near = s.rect(15.6, 15, 17.6, 21.3, r=0.6)
        hx, hy = 17.2, 8
    else:
        body = s.ellipse(12.5, 13.6 + bob, 8, 4.3)
        reach, reach2 = 2.6 * math.cos(a), 2.6 * math.cos(a - 1.2)
        top, foot = 15.5 + bob, 20.6 + bob * 0.5
        far = s.line([(17, top), (18.5 + reach, foot)], 2) | s.line([(8.5, top), (7 - reach, foot)], 2)
        near = s.line([(18.6, top), (19.5 + reach2 * 0.6, foot)], 2) | s.line([(6.6, top), (5.5 - reach2 * 0.6, foot)], 2)
        tail_pts = {"dog": [(5, 12), (2.4, 9.5), (2.6, 6 + step)],
                    "husky": [(5.4, 11.4), (3, 9.6), (3.2, 7 + step * 0.4), (5.4, 6.4), (7.4, 8)],
                    "cat": [(5, 12.5), (1.8, 11), (1.6, 7.5), (3, 5 + step)],
                    "raccoon": [(5, 12.5), (0.8, 11.5 + step)],
                    "marmot": [(5, 12.5), (2, 12 + step)],
                    "jackrabbit": [(4.6, 11.5 + step * 0.5)],
                    "otter": [(5, 13), (0.8, 14 + step * 0.6)],
                    "prairiedog": [(5, 12.5), (2.4, 10.6 + step)],
                    "bison": [(5, 11.5), (3.2, 15.5 + step * 0.6)],
                    "goat": [(5, 11.5), (3.4, 9.6 + step * 0.3)]}[kind]
        tail_pts = [(x, y + bob) for x, y in tail_pts]
        hx, hy = 21.2, 9.4 + bob * 0.6
    if kind == "jackrabbit":
        # Long hind legs, and a white puff of a tail.
        if not sit:
            far = far | s.line([(8.5, top), (6.6 - reach, foot - 0.4)], 2.6)
        tail = s.circle(*tail_pts[0], 2.5)
    else:
        tail = s.line(tail_pts, {"raccoon": 3, "marmot": 3, "otter": 3.4, "bison": 1.4, "goat": 2.4}.get(kind, 2))
    sp.fill(far, coat, mode="vcyl", bias=-0.35)
    _pet_paws(sp, far, kind, look)
    sp.fill(tail, look["tail"], mode="vcyl", bias=0.4 if kind == "jackrabbit" else 0.05, texture=0.2, seed=403)
    if kind == "jackrabbit":
        sp.put(tail & ~edge(tail), RAMPS["white"][4])
        sp.put(tail & ~edge(tail) & s.below(tail_pts[0][1] + 0.8), RAMPS["cream"][3])
    elif kind == "bison":
        sp.fill(s.circle(*tail_pts[-1], 1.1), "brown", radius=1)
    elif kind == "prairiedog":
        sp.put(s.circle(*tail_pts[-1], 1.2) & tail, RAMPS["black"][2])
    elif kind in ("marmot", "otter", "goat"):
        pass
    elif kind == "raccoon":
        for x in (1.5, 3.5) if not sit else (2.5, 4.5):
            sp.put(tail & s.rect(x, 0, x + 1, 22) & ~edge(tail), RAMPS["black"][2])
    else:
        tip = s.circle(*tail_pts[-1], 1.2) & tail & ~edge(tail)
        sp.put(tip, RAMPS[belly][3] if kind in ("dog", "husky") else RAMPS[coat][3])
    sp.fill(body, coat, radius=4, bias=0.1, texture=0.2, seed=401)
    under = s.ellipse(12.5, 17.2 + bob, 5.5, 1.5) if not sit else s.ellipse(15, 15.5, 2.2, 3.6)
    if sit and kind == "prairiedog":
        under = s.ellipse(14.6, 15.4, 2.4, 4.4)
    sp.put(under & body & ~edge(body), RAMPS[belly][3])
    _pet_marks(sp, kind, body, 12 if not sit else 10.5, 10.5 + bob if not sit else 13)
    sp.fill(near, coat, mode="vcyl", bias=0.05)
    _pet_paws(sp, near, kind, look)
    if sit and kind == "prairiedog":
        # Little front paws held up at its chest.
        sp.fill(s.ellipse(16.6, 12.6, 1.6, 1.2), coat, mode="flat", bias=0.2)
    _pet_head(sp, kind, look, hx, hy)
    return sp


def bird(kind, pose):
    """A puffin or a goose, chibi style: a round body on two webbed feet that
    waddle when it runs, its wings lifting, the head turned to you."""
    look = PETS[kind]
    sp = Sprite(28, 22)
    s = sp.s
    ground_shadow(sp, 14, 7)
    coat, belly = look["coat"], look["belly"]
    asleep = pose == "sleep"
    run = pose.startswith("run")
    a = int(pose[3:]) * 2 * math.pi / RUN_FRAMES if run else 0.0
    sway = round(math.sin(a)) * 0.6 if run else 0.0
    lift = -0.5 if run and int(pose[3:]) % 2 else 0.0
    if not asleep:
        # The feet: the far one first, stepping forward as the near one steps back.
        for fx, d, near in ((13.5, 1, False), (11, -1, True)):
            step = (math.cos(a) * 1.6 * d) if run else 0.0
            top = 14.4 if kind == "roadrunner" else 17
            foot = s.ellipse(fx + step + 1.2, 20.4, 2.2, 0.9) | s.rect(fx + step - 0.3, top, fx + step + 0.7, 20.4)
            sp.fill(foot, look["feet"], mode="flat", bias=0.05 if near else -0.3)
    if kind == "pelican":
        cx, cy = 11 + sway, (17 if asleep else 14.2) + lift
        body = s.ellipse(cx, cy, 7, 4.8)
        sp.fill(body, coat, radius=4, bias=0.05, texture=0.15, seed=421)
        sp.put(s.ellipse(cx + 1.4, cy + 2.6, 4.6, 1.6) & body & ~edge(body), RAMPS["brown"][2])
        if not asleep:
            neck = s.line([(cx + 4.4, cy - 2), (cx + 5.6, cy - 6), (cx + 5, cy - 9)], 2.6)
            sp.fill(neck, "white", mode="vcyl", bias=0.1)
            hx, hy = cx + 5.4, cy - 10.4
        else:
            hx, hy = cx + 5, cy - 3.4
    elif kind == "roadrunner":
        cx, cy = 12 + sway, (17 if asleep else 12.4) + lift
        # The long tail, cocked up behind (down along the ground asleep).
        tail = (s.poly([(cx - 3, cy - 1.4), (cx - 11.5, cy - 7.5), (cx - 10.5, cy - 5.2), (cx - 2.4, cy + 1.2)])
                if not asleep else s.poly([(cx - 3, cy - 1), (cx - 11.5, cy + 1), (cx - 11, cy + 2.6), (cx - 2.4, cy + 2)]))
        sp.fill(tail, coat, mode="flat", bias=-0.15, texture=0.2, seed=441)
        sp.put(tail & s.ellipse(cx - 11, cy - (6.4 if not asleep else -1.8), 1.6, 1.6), RAMPS["white"][3])
        body = s.ellipse(cx, cy, 5.6, 3.4 if not asleep else 3.2)
        sp.fill(body, coat, radius=3, bias=0.15, texture=0.25, seed=443)
        sp.put(s.ellipse(cx + 1.6, cy + 1.6, 3.6, 1.6) & body & ~edge(body), RAMPS[belly][3])
        # Streaks down its back and breast.
        for k in range(5):
            sx, sy = cx - 3.4 + k * 1.6, cy - 1.6 + (k % 2) * 1.2
            sp.px([(round(sx), round(sy)), (round(sx) + 1, round(sy) + 1)], RAMPS["brown"][1])
        if not asleep:
            neck = s.line([(cx + 3.6, cy - 1), (cx + 5, cy - 4.4)], 2.2)
            sp.fill(neck, coat, mode="vcyl", bias=0.1)
            hx, hy = cx + 5.6, cy - 5.6
        else:
            hx, hy = cx + 4.6, cy - 2.6
    elif kind == "puffin":
        cx, cy = 12 + sway, (16.5 if asleep else 13.2) + lift
        body = s.ellipse(cx, cy, 5.6 if not asleep else 7, 6.4 if not asleep else 4.6)
        sp.fill(body, coat, radius=4, bias=0.15)
        sp.put(s.ellipse(cx + 2, cy + 1.4, 3.4, 4.6 if not asleep else 3) & body & ~edge(body), RAMPS[belly][3])
        sp.put(s.ellipse(cx + 2.6, cy + 2.2, 1.6, 3) & body & ~edge(body), RAMPS[belly][4])
        hx, hy = cx + 3.4 + (0 if not asleep else 2), cy - (6.4 if not asleep else 2.4)
    else:
        cx, cy = 11 + sway, (17 if asleep else 14.6) + lift
        body = s.ellipse(cx, cy, 7, 4.4)
        sp.put(s.poly([(cx - 6.4, cy - 1.6), (cx - 9.2, cy - 3.4), (cx - 8.4, cy - 0.4)]), RAMPS["black"][2])
        sp.fill(body, coat, radius=4, bias=0.15, texture=0.15, seed=411)
        sp.put(s.ellipse(cx + 1, cy + 2.4, 5, 1.6) & body & ~edge(body), RAMPS[belly][3])
        if kind == "nene":
            # The bars across its back.
            for row, y in enumerate((cy - 2.2, cy - 0.2)):
                for k in range(4):
                    bx = cx - 5 + k * 2.4 + row * 1.2
                    sp.px([(round(bx), round(y))], RAMPS["brown"][1])
                    sp.px([(round(bx) + 1, round(y))], RAMPS["cream"][3])
        if not asleep:
            neck = s.line([(cx + 4.4, cy - 1.6), (cx + 6.4, cy - 6.4), (cx + 6.8, cy - 9)], 2.6)
            sp.fill(neck, "cream" if kind == "nene" else "black", mode="vcyl", bias=0.1)
            if kind == "nene":
                for t in (0.3, 0.55, 0.8):
                    nx, ny = cx + 4.4 + 2.4 * t, cy - 1.6 - 7.4 * t
                    sp.put(s.line([(nx - 0.6, ny), (nx + 0.6, ny - 0.3)], 0.35) & neck, RAMPS["brown"][2])
            hx, hy = cx + 7.4, cy - 10
        else:
            hx, hy = cx + 5, cy - 3
    # The wing, lifting off the side as it runs.
    flap = (abs(math.sin(a)) * 2.2) if run else 0.0
    wing = s.ellipse(cx - 1.4, cy - 0.4 - flap * 0.5, 3.4, 2.6 if not flap else 2.2) & ~s.halfplane(cx - 6, cy + 3, cx + 4, cy - 4 - flap)
    sp.fill(wing, coat, mode="flat", bias=-0.25)
    sp.put(edge(wing) & body & ~edge(body), RAMPS[coat][0])
    # The head.
    head = s.circle(hx, hy, 3.6 if kind == "puffin" else 2.8)
    LAST_HEAD[:] = [hx, hy, 3.6 if kind == "puffin" else 2.8]
    sp.fill(head, {"goose": "black", "nene": "black", "pelican": "white"}.get(kind, coat), radius=3, bias=0.2)
    if kind == "roadrunner":
        # A shaggy crest, a patch of blue and red skin behind the eye, and a
        # long straight bill.
        crest = s.poly([(hx - 2.4, hy - 1.2), (hx - 3.6, hy - 4.6), (hx - 1.2, hy - 2.6), (hx - 0.6, hy - 4.8),
                        (hx + 0.4, hy - 2.4), (hx + 1.6, hy - 2)])
        sp.fill(crest, "brown", mode="flat", bias=0.05)
        sp.px([(int(hx) - 1, int(hy)), (int(hx) - 2, int(hy))], RAMPS["blue"][3])
        sp.px([(int(hx) - 2, int(hy) + 1)], RAMPS["red"][3])
        bill = s.poly([(hx + 1.8, hy - 0.4), (hx + 7.2, hy + 0.4), (hx + 1.8, hy + 1.2)])
        sp.fill(bill, look["beak"], mode="flat", bias=0.25)
    elif kind == "pelican":
        # The long bill with its pouch, and a yellow crown.
        sp.put(s.ellipse(hx - 0.4, hy - 2, 2, 1) & head & ~edge(head), RAMPS["gold"][3])
        pouch = s.poly([(hx + 1.6, hy + 0.4), (hx + 9.4, hy + 1.2), (hx + 5, hy + 4.4), (hx + 1.6, hy + 2.6)])
        sp.fill(pouch, "orange", mode="flat", bias=-0.1)
        bill = s.poly([(hx + 1.6, hy - 0.8), (hx + 9.8, hy + 0.4), (hx + 9.8, hy + 1.4), (hx + 1.6, hy + 0.8)])
        sp.fill(bill, look["beak"], mode="flat", bias=0.2)
    elif kind == "puffin":
        sp.put(s.ellipse(hx + 0.8, hy + 0.4, 2.4, 2.4) & head & ~edge(head), RAMPS["white"][3])
        beak = s.poly([(hx + 2.4, hy - 1.4), (hx + 6, hy + 0.6), (hx + 2.4, hy + 2.6)])
        sp.fill(beak, look["beak"], mode="flat", bias=0.2)
        sp.put(beak & s.rect(hx + 2.4, hy - 2, hx + 3.4, hy + 3), RAMPS["gold"][3])
        sp.put(beak & s.rect(hx + 4.4, hy - 2, hx + 6, hy + 3) & ~edge(beak), RAMPS["red"][2])
    else:
        # The white chinstrap (the nene's buff cheek) and a black bill.
        cheek = RAMPS["tan"][3] if kind == "nene" else RAMPS["white"][4]
        sp.put(s.ellipse(hx - 0.2, hy + 1, 1.4, 1.6) & head & ~edge(head), cheek)
        sp.fill(s.ellipse(hx + 3, hy + 0.6, 1.8, 0.9), "black", mode="flat", bias=0.3)
    ex, ey = int(hx + 0.6), int(hy - 1)
    if asleep:
        sp.px([(ex, ey + 1), (ex + 1, ey + 1)], OUTLINE)
    else:
        sp.px([(ex, ey), (ex, ey + 1)], OUTLINE)
        sp.px([(ex, ey)], WHITE)
    sp.px([(ex - 1, ey + 2)], RAMPS["pink"][3])
    return sp


def gator(pose):
    """A baby alligator: a long low green body on four stubby legs, a ridged
    tail swinging as it scuttles, and a big toothy grin."""
    look = PETS["gator"]
    sp = Sprite(28, 22)
    s = sp.s
    ground_shadow(sp, 13, 11)
    asleep = pose == "sleep"
    run = pose.startswith("run")
    a = int(pose[3:]) * 2 * math.pi / RUN_FRAMES if run else 0.0
    swing = math.sin(a) * 1.4 if run else 0.0
    y = 17.4 if asleep else 16
    # Legs: the far pair first, splayed out to the side, stepping in turn.
    for lx, phase, near in ((16.5, 0, False), (8, math.pi, False), (18, math.pi / 2, True), (9.5, 3 * math.pi / 2, True)):
        if asleep:
            break
        d = math.cos(a + phase) * 1.4 if run else 0.0
        leg = s.line([(lx, y + 1), (lx + d + 0.6, 20.6)], 2)
        sp.fill(leg, "leaf", mode="flat", bias=0.05 if near else -0.35)
        if near:
            sp.px([(int(lx + d + 1), 21)], RAMPS["leaf"][1])
    # The tail, then the body and head in one.
    tail = s.poly([(6, y - 2.4), (0.4, y + 0.6 + swing), (6, y + 2.6)])
    sp.fill(tail, "leaf", mode="flat", bias=0.05, texture=0.2, seed=431)
    y -= 1
    body = s.ellipse(12, y, 7.2, 4)
    head = s.circle(19.6, y - 1.8, 4.2) | s.ellipse(24.2, y - 0.2, 3.6, 2.2)
    LAST_HEAD[:] = [19.6, y - 1.8, 4.2]
    sp.fill(body | head, "leaf", radius=3, bias=0.15, texture=0.2, seed=433)
    sp.put(s.ellipse(14, y + 2, 7, 1.2) & (body | head) & ~edge(body | head), RAMPS["sage"][3])
    # Ridges along the back and tail.
    for x in range(7, 16, 2):
        sp.px([(x, int(y - 3.2))], RAMPS["leaf"][1])
    ex, ey = 19, int(y - 5)
    # The eye up on top of the head, the nostril, and the grin with teeth.
    sp.fill(s.circle(ex + 0.5, ey + 1, 1.8), "leaf", radius=1, bias=0.25)
    if asleep:
        sp.px([(ex, ey + 1), (ex + 1, ey + 1)], OUTLINE)
    else:
        sp.px([(ex, ey), (ex + 1, ey), (ex, ey + 1), (ex + 1, ey + 1)], OUTLINE)
        sp.px([(ex + 1, ey)], WHITE)
    sp.px([(26, int(y - 1.4))], OUTLINE)
    sp.put(s.line([(20, y + 0.6), (26.6, y + 0.8)], 0.4) & head & ~edge(head), RAMPS["leaf"][0])
    if not asleep:
        sp.px([(22, int(y + 1.6)), (25, int(y + 1.6))], WHITE)
    sp.px([(ex - 2, ey + 3)], RAMPS["pink"][3])
    return sp


def _pet_paws(sp, legs, kind, look):
    """Paws: the bottom two rows of each leg, a shade lighter (black for the raccoon)."""
    s = sp.s
    paws = legs & s.below(19.5) & ~edge(legs, s.above(19.5) | ~legs)
    sp.put(legs & s.below(19.6), RAMPS["black"][2] if kind == "raccoon" else RAMPS[look["belly"]][2])
    sp.put(edge(legs) & s.below(19.6), OUTLINE)


def _pet_marks(sp, kind, body, x, y):
    """Markings on the back: the cat's stripes, the dog's patch, the raccoon's dark saddle."""
    s = sp.s
    inner = body & ~edge(body)
    if kind == "cat":
        for dx in (-3, 0, 3):
            sp.put(s.line([(x + dx, y), (x + dx - 0.6, y + 2.6)], 1) & inner, RAMPS["orange"][1])
    elif kind == "dog":
        sp.put(s.ellipse(x - 1.5, y + 0.8, 3, 1.8) & inner, RAMPS["brown"][2])
    elif kind == "raccoon":
        sp.put(s.ellipse(x, y + 0.2, 5, 1.4) & inner, RAMPS["steel"][1])
    elif kind == "bison":
        # The hump over the shoulders, a shade darker.
        sp.put(s.ellipse(x + 5, y - 0.4, 3.6, 2) & inner, RAMPS["rust"][1])
    elif kind == "goat":
        # Shaggy: a fringe of long coat hanging under the belly.
        for dx in (-4, -2, 0, 2, 4):
            sp.px([(int(x + dx), int(y + 6.4))], RAMPS["white"][2])
    elif kind == "marmot":
        # Grizzled: light flecks along the back.
        sp.px([(int(x + dx), int(y + (dx % 2))) for dx in (-4, -2, 0, 2, 4)], RAMPS["cream"][2])


def _pet_head(sp, kind, look, hx, hy, asleep=False):
    s = sp.s
    coat, belly = look["coat"], look["belly"]
    # Ears behind the head first.
    if kind in ("cat", "husky"):
        w = 2.6 if kind == "husky" else 2
        for bx, bias in ((hx - 2.8, -0.25), (hx + 1.2, 0.05)):
            ear = s.poly([(bx - w, hy - 2.4), (bx, hy - 7.4), (bx + w, hy - 2.4)])
            sp.fill(ear, coat, mode="flat", bias=bias)
            sp.px([(int(bx), int(hy - 4))], RAMPS["pink"][2] if kind == "cat" else RAMPS["white"][3])
    elif kind == "goat":
        # Two slim black horns sweeping back, and small ears out sideways.
        for bx, bias in ((hx - 1.8, -0.3), (hx + 0.4, 0.0)):
            horn = s.line([(bx, hy - 3.6), (bx - 0.8, hy - 6.4), (bx - 2.2, hy - 7.4)], 1.6)
            sp.fill(horn, "black", mode="flat", bias=bias + 0.3)
        sp.fill(s.ellipse(hx - 4.4, hy - 1.6, 1.8, 1), "white", mode="flat", bias=-0.2)
    elif kind in ("raccoon", "marmot", "otter", "prairiedog", "bison"):
        for ex, ey in ((hx - 2.4, hy - 4), (hx + 1.6, hy - 4.4)):
            if kind == "bison":
                # Little horn buds, and the ears sticking out sideways.
                sp.fill(s.poly([(ex - 1, ey + 0.6), (ex, ey - 1.8), (ex + 1, ey + 0.6)]), "cream", mode="flat", bias=-0.1)
                continue
            r = {"raccoon": 1.8, "otter": 1.1, "prairiedog": 1.1}.get(kind, 1.4)
            sp.fill(s.circle(ex, ey + (1 if kind == "otter" else 0), r), look["ear"], radius=1, bias=0.2)
            sp.px([(int(ex), int(ey - 1))], RAMPS["white"][3] if kind == "raccoon" else RAMPS[look["ear"]][3])
    elif kind == "jackrabbit":
        # Great long ears standing up (laid flat along the back when asleep),
        # pink inside, with black tips.
        for bx, lean, bias in ((hx - 2.4, -3.4, -0.3), (hx - 0.2, -2.2, 0.05)):
            tip = (bx - 7 + lean * 0.3, hy - 2.6) if asleep else (bx + lean, hy - 10)
            ear = s.line([(bx, hy - 3), tip], 3.4)
            sp.fill(ear, "cream", mode="flat", bias=bias)
            mid = (bx + (tip[0] - bx) * 0.8, hy - 3 + (tip[1] - hy + 3) * 0.8)
            sp.put(s.line([(bx, hy - 3.6), mid], 1) & ear & ~edge(ear), RAMPS["pink"][3])
            sp.put(s.circle(*tip, 1.1) & ear, RAMPS["black"][2])
    LAST_HEAD[:] = [hx, hy, 4.6]
    head = s.circle(hx, hy, 4.6)
    snout_len = 3 if kind in ("dog", "husky") else 2.2
    snout = s.ellipse(hx + 3.4, hy + 1.6, snout_len, 2)
    sp.fill(head | snout, coat, radius=3, bias=0.15)
    sp.put(snout & ~edge(head | snout) & s.below(hy + 1), RAMPS[belly][3])
    nose_x = int(hx + 3.4 + snout_len - 0.6)
    sp.px([(nose_x, int(hy + 0.8))], OUTLINE)
    if kind == "otter":
        sp.put(s.ellipse(hx + 2.4, hy + 0.6, 3.4, 2.6) & (head | snout) & ~edge(head | snout), RAMPS["cream"][3])
        sp.px([(nose_x, int(hy + 0.8)), (nose_x - 1, int(hy + 0.8))], OUTLINE)
        sp.px([(nose_x - 1, int(hy + 2)), (nose_x - 2, int(hy + 2))], RAMPS["cream"][4])
    if kind == "bison":
        sp.put(snout & ~edge(head | snout), RAMPS["brown"][2])
        sp.put(s.ellipse(hx - 0.6, hy - 2.6, 2.8, 1.6) & head & ~edge(head), RAMPS["rust"][1])
    if kind == "goat":
        # A white beard under the chin.
        beard = s.poly([(hx + 1.6, hy + 2.8), (hx + 4, hy + 2.8), (hx + 2.4, hy + 6.6)])
        sp.fill(beard, "white", mode="flat", bias=0.1)
    if kind == "raccoon":
        mask = s.ellipse(hx + 1, hy - 0.2, 3.6, 1.5) & head
        sp.put(mask & ~edge(head), RAMPS["black"][2])
        sp.put(s.rect(hx - 1, hy - 2.6, hx + 3, hy - 1.7) & head & ~edge(head), RAMPS["white"][3])
    if kind == "cat":
        sp.px([(int(hx - 1), int(hy - 3)), (int(hx), int(hy - 3.5)), (int(hx + 1), int(hy - 3))], RAMPS["orange"][1])
    if kind == "husky":
        # The white mask: the muzzle, the cheeks and a spot over each eye.
        face = head | snout
        sp.put((s.ellipse(hx + 2.2, hy + 1.8, 3.8, 2.2) | s.ellipse(hx + 1.6, hy - 2.4, 1.2, 0.7)) & face & ~edge(face),
               RAMPS["white"][3])
        sp.px([(nose_x, int(hy + 0.8))], OUTLINE)
    ex, ey = int(hx + 1), int(hy - 1)
    if asleep:
        sp.px([(ex - 1, ey + 1), (ex, ey + 2), (ex + 1, ey + 1)], OUTLINE)
    else:
        sp.px([(ex, ey), (ex + 1, ey), (ex, ey + 1), (ex + 1, ey + 1)], OUTLINE)
        sp.px([(ex + 1, ey)], WHITE)
        if kind == "husky":
            sp.px([(ex, ey + 1)], RAMPS["cyan"][2])
    sp.px([(ex - 1, ey + 2)], RAMPS["pink"][3])
    if kind == "dog":
        # A floppy ear over the back of the head, and a red collar with a tag.
        ear = s.poly([(hx - 3.4, hy - 3.2), (hx - 0.4, hy - 4.8), (hx + 0.2, hy - 3), (hx - 1, hy + 2), (hx - 3.2, hy + 1)])
        sp.fill(ear, look["ear"], mode="vcyl", bias=-0.05)
        if not asleep:
            collar = s.line([(hx - 3.6, hy + 3), (hx + 0.5, hy + 4.4)], 2)
            sp.fill(collar, "red", mode="flat", bias=0.1)
            sp.px([(int(hx - 1), int(hy + 5))], RAMPS["gold"][4])


def main():
    os.makedirs(VEHICLES, exist_ok=True)
    os.makedirs(os.path.join(ROOT, "scenery"), exist_ok=True)
    for name, draw in SCENERY.items():
        save_prop(draw(), name)
        if name in ("tree", "birch", "maple", "aspen"):
            for season in SEASONS:
                save_prop(draw(season), "%s_%s" % (name, season))

    def vehicle(name, layer, frames):
        for i, sp in enumerate(frames):
            sp.save(os.path.join(VEHICLES, "%s_%s%d" % (name, layer, i)))

    os.makedirs(os.path.join(ROOT, "pets"), exist_ok=True)
    heads = {}
    for kind in PETS:
        for pose in ["sit", "sleep"] + ["run%d" % i for i in range(RUN_FRAMES)]:
            pet(kind, pose).save_flat(os.path.join(ROOT, "pets", "%s_%s.png" % (kind, pose)))
            heads["%s_%s" % (kind, pose)] = [round(v, 2) for v in LAST_HEAD]
    with open(os.path.join(ROOT, "..", "scripts", "companion_anchors.gd"), "w") as f:
        f.write("class_name CompanionAnchors\n## Written by tools/make_sprites.py: where each companion's head is in\n"
                "## each of its pictures (art/pets/<kind>_<pose>.png), [x, y, radius] in image px.\n\n"
                "const HEADS := {\n")
        for key, head in heads.items():
            f.write('\t"%s": Vector3(%s, %s, %s),\n' % (key, *head))
        f.write("}\n")
    vehicle("skateboard", "front", [skateboard(0), skateboard(1)])
    vehicle("bike", "back", [bike_back(0.0), bike_back(math.pi / 6)])
    vehicle("bike", "front", [bike_front(0), bike_front(1)])
    vehicle("car", "back", [car_back()])
    vehicle("car", "front", [car(0.0), car(math.pi / 4)])
    for kind in ("stripes", "number", "flames", "wave", "star", "mountain", "paddle", "notes", "fleur", "lobster", "leaf",
                 "bison", "compass", "guitar", "firefly", "dogwood", "flamingo", "palm", "sunset", "stickers", "arch", "lizard", "milkyway",
                 "lighthouse", "whale", "anchor", "columbine", "elk", "aspen", "orca", "volcano", "salmon", "bat", "longhorn", "roadrunner",
                 "cherry", "bridge", "moose", "pony", "chimney", "wagonwheel", "geyser", "goat", "teton",
                 "liveoak", "turtle", "kite", "lh", "corn", "beehive",
                 "milepost", "aurora", "northpole", "gecko", "plumeria", "rainbow", "mapleleaf", "glacier", "visa", "thermometer", "halfdome",
                 "pretzel", "castle", "edelweiss"):
        decal(kind).save_flat(os.path.join(VEHICLES, "decal_%s.png" % kind))
    vehicle("boat", "back", [boat_back()])
    vehicle("airboat", "back", [airboat_back(i) for i in range(3)])
    vehicle("airboat", "front", [airboat_front()])
    vehicle("boat", "front", [boat_front()])
    vehicle("lobsterboat", "back", [lobsterboat_back()])
    vehicle("lobsterboat", "front", [lobsterboat_front()])
    vehicle("outrigger", "back", [outrigger_back()])
    vehicle("outrigger", "front", [outrigger_front(i) for i in range(4)])
    vehicle("ferry", "back", [ferry_back()])
    vehicle("ferry", "front", [ferry_front()])
    vehicle("tube", "back", [tube_back()])
    vehicle("tube", "front", [tube_front()])
    vehicle("freighter", "back", [freighter_back()])
    vehicle("freighter", "front", [freighter_front()])
    vehicle("wagon", "back", [wagon_back()])
    vehicle("wagon", "front", [wagon(0), wagon(1)])
    vehicle("dogsled", "back", [dogsled_back()])
    vehicle("dogsled", "front", [dogsled(i) for i in range(4)])
    vehicle("horse", "back", [horse_back(i) for i in range(4)])
    vehicle("horse", "front", [horse_front()])
    vehicle("surfboard", "front", [surfboard()])
    vehicle("steamer", "back", [steamer_back()])
    vehicle("steamer", "front", [steamer_front(i) for i in range(3)])
    vehicle("offroad", "back", [offroad_back()])
    vehicle("train", "back", [train_back()])
    vehicle("train", "front", [train(0.0), train(math.pi / 2)])
    vehicle("offroad", "front", [offroad(0.0), offroad(math.pi / 10)])
    vehicle("buggy", "back", [buggy_back()])
    vehicle("buggy", "front", [buggy(0.0), buggy(math.pi / 8)])
    os.makedirs(os.path.join(ROOT, "camp"), exist_ok=True)
    camp_tent(False).save_flat(os.path.join(ROOT, "camp", "tent_open.png"))
    camp_tent(True).save_flat(os.path.join(ROOT, "camp", "tent_shut.png"))
    camp_logs().save_flat(os.path.join(ROOT, "camp", "logs.png"))
    vehicle("snowcoach", "back", [snowcoach_back()])
    vehicle("snowcoach", "front", [snowcoach(0.0), snowcoach(math.pi / 12)])
    vehicle("touring", "back", [touring_back()])
    vehicle("touring", "front", [touring(0.0), touring(math.pi / 12)])
    vehicle("snowmobile", "back", [snowmobile_back()])
    vehicle("snowmobile", "front", [snowmobile(0), snowmobile(1)])
    vehicle("plane", "front", [plane(0), plane(1)])
    vehicle("glider", "front", [glider(0), glider(1)])
    vehicle("carpet", "front", [carpet(i * 2 * math.pi / CARPET_FRAMES) for i in range(CARPET_FRAMES)])
    vehicle("spaceship", "front", [spaceship(0), spaceship(1)])
    vehicle("balloon", "back", [balloon_back()])
    vehicle("balloon", "front", [balloon_front()])
    vehicle("dragon", "back", [dragon_wing(WING_UP), dragon_wing(WING_LEVEL)])
    vehicle("dragon", "front", [dragon_body()])

    # The character's parts (see scripts/look.gd).
    os.makedirs(LOOK, exist_ok=True)

    def look(name, sp):
        path = os.path.join(LOOK, name + ".png")
        if sp.filled.any():
            sp.save_flat(path)
        elif os.path.exists(path):
            os.remove(path)

    styles = hair_styles()
    for name, (front, back, highlights) in styles.items():
        hair = hair_sprite(front, highlights, name)
        look("hair_" + name, hair)
        look("hair_%s_hat" % name, hat_hair(name, front, highlights))
        look("hair_%s_back" % name, hair_sprite(back, highlights, name) if back is not None else Sprite(PILOT_W, PILOT_H))
    for kind, parts in (("eyes", eye_styles()), ("brows", brow_styles()), ("mouth", mouth_styles()),
                        ("beard", beard_styles()), ("glasses", glasses_styles())):
        for name, sp in parts.items():
            look("%s_%s" % (kind, name), sp)
    look("blush", blush())
    look("hands", pilot_hands())
    look("hand_back", pilot_hand_back())
    look("hand_up", pilot_hand_up())

    # Tray icon: the default character's head and shoulders.
    front, _, highlights = styles["short"]
    default = pilot(skin=[RAMPS["skin"][1], RAMPS["skin"][2], RAMPS["skin"][3], "e8a283"])
    for part in (eye_styles()["dot"], brow_styles()["normal"], mouth_styles()["smile"], blush(),
                 tint(hair_sprite(front, highlights, "short"), RAMPS["hair"][2])):
        default.paste(part)
    icon = Sprite(32, 32)
    icon.paste(default, 0, 0)
    icon.save_flat(art("tray_icon.png"))
    for items in (HATS, SUITS, EXTRAS):
        for name, draw in items.items():
            sp = Sprite(PILOT_W, PILOT_H)
            draw(sp)
            if items is HATS:
                hat_shadow(sp, perch=name in PERCHED)
            sp.save_flat(art(name + ".png"))
    pilot().save_flat(art("pilot_idle.png"))
    pilot(breathe=True).save_flat(art("pilot_breathe.png"))
    pilot(legs=(-2, 2)).save_flat(art("pilot_walk.png"))
    pilot(legs=(2, -2)).save_flat(art("pilot_walk2.png"))
    blink().save_flat(art("pilot_blink.png"))
    print("Wrote sprites to", os.path.normpath(ROOT))


if __name__ == "__main__":
    main()
