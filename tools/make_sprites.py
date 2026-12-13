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

from spritekit import BLUSH, EYE, OUTLINE, PAINT, RAMPS, WHITE, Sprite

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art")
VEHICLES = os.path.join(ROOT, "vehicles")

PILOT_W, PILOT_H = 32, 44
EYES = [(18, 20), (23, 20)]  # top-left of each 2x3 eye


def art(name):
    return os.path.join(ROOT, name)


# --- Pilot ---------------------------------------------------------------------

def pilot_body(sp, legs=(0, 0), breathe=False):
    """The pilot, facing right. legs = (back leg dx, front leg dx) for walking."""
    s = sp.s
    # Legs and shoes first, so the body overlaps their tops.
    for i, (x0, dx) in enumerate(((11, legs[0]), (17.5, legs[1]))):
        lift = 1 if dx > 0 else 0
        sp.fill(s.rect(x0 + dx, 36, x0 + dx + 4.5, 42 - lift), "navy", mode="vcyl")
        sp.fill(s.rect(x0 + dx - 1, 40.5 - lift, x0 + dx + 6, 44 - lift, r=1.5), "brown", mode="hcyl")

    upper = Sprite(PILOT_W, PILOT_H)
    u = upper.s
    # Back arm, a shade darker since it's further away.
    upper.fill(u.rect(8, 29, 12.5, 36, r=2), "navy", mode="vcyl")
    upper.fill(u.circle(9.8, 36.8, 2.2), "skin", bias=-0.15)
    # Torso.
    upper.fill(u.rect(10, 28, 23.5, 38, r=3), "blue")
    upper.fill(u.rect(10, 34.5, 23.5, 37), "brown", mode="hcyl")
    upper.px([(18, 35), (19, 35), (18, 36), (19, 36)], RAMPS["gold"][3])
    upper.fill(u.poly([(12, 28), (21.5, 28), (19.5, 31), (16.7, 29.6), (14, 31)]), "white", mode="flat")
    upper.px([(17, y) for y in range(31, 34)], RAMPS["blue"][4])
    # Head.
    upper.fill(u.ellipse(16.5, 20, 9.5, 9), "skin", radius=4, bias=0.12)
    hair = (u.ellipse(15.5, 17.2, 10.3, 8.6) & (u.above(16.5) | (u.left_of(12) & u.above(26)))) \
        | u.poly([(19, 15), (26.5, 17.5), (25, 12)]) | u.poly([(13.5, 11), (15.5, 8.6), (18, 11)]) \
        | u.poly([(14, 15), (17.5, 15), (16, 19)]) | u.poly([(18.5, 15), (22, 15), (21.5, 18)])
    upper.fill(hair, "hair")
    upper.fill(u.ellipse(11.6, 22.2, 2.1, 2.6), "skin")
    # Face.
    for ex, ey in EYES:
        upper.px([(ex, ey), (ex + 1, ey), (ex, ey + 1), (ex + 1, ey + 1), (ex, ey + 2), (ex + 1, ey + 2)], EYE)
        upper.px([(ex, ey)], WHITE)
    upper.px([(15, 24), (16, 24), (24, 24)], BLUSH)
    upper.px([(21, 26), (22, 26)], RAMPS["skin"][0])
    # Front arm and hand.
    upper.fill(u.rect(20.5, 29, 25, 36, r=2), "blue", mode="vcyl")
    upper.fill(u.circle(23, 36.8, 2.2), "skin")
    if breathe:
        upper.shift(0, 1)
    sp.paste(upper)


def pilot(legs=(0, 0), breathe=False):
    sp = Sprite(PILOT_W, PILOT_H)
    pilot_body(sp, legs, breathe)
    return sp


def blink():
    """Closed eyes, drawn over the open ones."""
    sp = Sprite(PILOT_W, PILOT_H)
    for ex, ey in EYES:
        sp.px([(ex, ey), (ex + 1, ey), (ex, ey + 1), (ex + 1, ey + 1), (ex, ey + 2), (ex + 1, ey + 2)], RAMPS["skin"][2])
        sp.px([(ex - 1, ey + 1), (ex, ey + 2), (ex + 1, ey + 2), (ex + 2, ey + 1)], EYE)
    return sp


# --- Hats ----------------------------------------------------------------------

def hat_cap(sp):
    s = sp.s
    sp.fill(s.ellipse(25.5, 16.2, 6.5, 2), "red", bias=-0.25)
    sp.fill(s.ellipse(16, 16.5, 10.5, 8) & s.above(17), "red")
    sp.fill(s.circle(21, 12, 2), "white", mode="flat")
    sp.px([(15, 8), (16, 8)], RAMPS["red"][4])


def hat_beanie(sp):
    s = sp.s
    sp.fill(s.ellipse(16, 16, 10.6, 9) & s.above(15), "green")
    for x in range(8, 26, 3):
        sp.px([(x, y) for y in range(9, 14) if s.ellipse(16, 16, 10.6, 9)[y, x]], RAMPS["green"][1])
    sp.fill(s.rect(5.2, 12.5, 27, 18, r=2), "cream", mode="hcyl")
    for x in range(7, 26, 2):
        sp.px([(x, 14), (x, 15), (x, 16)], RAMPS["cream"][1])
    sp.fill(s.circle(15, 5.5, 3.2), "white")


def helmet(sp, ramp, stripe):
    s = sp.s
    shell = s.ellipse(16.5, 19, 11, 11) & s.above(26.5) & ~s.rect(20, 17.5, 30, 30)
    sp.fill(shell, ramp, radius=6)
    sp.fill(shell & s.rect(13.5, 0, 17, 40) & ~s.ellipse(16.5, 19, 9.5, 9.5), stripe, mode="vcyl", outline=False)
    sp.fill(s.rect(19, 13.5, 28.5, 19.5, r=2), "glass", mode="hcyl")
    sp.px([(21, 15), (22, 15)], WHITE)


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


HATS = {
    "hat_cap": hat_cap,
    "hat_beanie": hat_beanie,
    "hat_helmet": lambda sp: helmet(sp, "white", "red"),
    "hat_gold": lambda sp: helmet(sp, "gold", "white"),
    "hat_pirate": hat_pirate,
    "hat_tophat": hat_tophat,
    "hat_wizard": hat_wizard,
    "hat_crown": hat_crown,
    "hat_flowers": hat_flowers,
}


# --- Suits ---------------------------------------------------------------------

def suit(sp, body, sleeve=None, details=None, back_sleeve=None):
    """Torso and arms in new materials; the pilot's hands are redrawn on top."""
    s = sp.s
    sleeve = sleeve or body
    sp.fill(s.rect(8, 29, 12.5, 35.5, r=2), back_sleeve or sleeve, mode="vcyl", bias=-0.15)
    sp.fill(s.circle(9.8, 36.8, 2.2), "skin", bias=-0.15)
    sp.fill(s.rect(10, 28, 23.5, 38, r=3), body)
    if details:
        details(sp, s)
    sp.fill(s.rect(20.5, 29, 25, 35.5, r=2), sleeve, mode="vcyl")
    sp.fill(s.circle(23, 36.8, 2.2), "skin")


def racer_details(sp, s):
    sp.fill(s.rect(15, 28, 19.5, 38), "white", mode="vcyl", outline_against=s.empty())
    sp.fill(s.rect(10, 34.5, 23.5, 37), "black", mode="hcyl")
    sp.px([(21, 31), (22, 31), (21, 32)], RAMPS["gold"][3])


def aviator_details(sp, s):
    sp.fill(s.ellipse(16.7, 29, 7.5, 2.6), "cream", radius=2)
    sp.px([(17, y) for y in range(31, 38)], RAMPS["brown"][0])
    sp.px([(18, 32), (18, 35)], RAMPS["gold"][3])


def tux_details(sp, s):
    sp.fill(s.poly([(13, 28), (20.5, 28), (17, 37)]), "white", mode="flat")
    sp.fill(s.ellipse(15.5, 29.5, 1.6, 1.4) | s.ellipse(18.3, 29.5, 1.6, 1.4), "red", radius=1.5)
    sp.px([(17, 32), (17, 34)], OUTLINE)


def knight_details(sp, s):
    sp.fill(s.rect(10, 34.5, 23.5, 37), "brown", mode="hcyl")
    sp.px([(17, 35), (18, 35), (17, 36), (18, 36)], RAMPS["gold"][3])
    sp.fill(s.ellipse(11, 29.5, 3.2, 2.2), "steel", bias=0.1)
    sp.px([(15, 31), (16, 32), (17, 33), (18, 32), (19, 31)], RAMPS["steel"][1])


def astro_details(sp, s):
    sp.fill(s.rect(14, 30, 21, 34.5, r=1), "steel", mode="flat")
    sp.px([(15, 31)], RAMPS["red"][3])
    sp.px([(17, 31)], RAMPS["green"][3])
    sp.px([(19, 31)], RAMPS["gold"][3])
    sp.px([(15, 33), (16, 33), (17, 33), (18, 33), (19, 33)], RAMPS["cyan"][2])
    sp.fill(s.rect(10, 35, 23.5, 37.5), "steel", mode="hcyl")


def royal_details(sp, s):
    sp.fill(s.rect(15.5, 28, 18.5, 38), "gold", mode="vcyl", outline_against=s.empty())
    sp.fill(s.ellipse(16.7, 29, 8.5, 2.8), "white", radius=2)
    sp.px([(11, 29), (15, 30), (19, 29), (22, 30)], OUTLINE)


SUITS = {
    "suit_racer": lambda sp: suit(sp, "red", details=racer_details),
    "suit_aviator": lambda sp: suit(sp, "brown", details=aviator_details),
    "suit_tux": lambda sp: suit(sp, "black", details=tux_details),
    "suit_knight": lambda sp: suit(sp, "steel", details=knight_details),
    "suit_astro": lambda sp: suit(sp, "white", details=astro_details),
    "suit_royal": lambda sp: suit(sp, "purple", details=royal_details),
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
    s = sp.s
    cape = s.poly([(9, 27.5), (21, 28), (17, 40), (13, 44), (0, 44), (0, 37), (3, 31)])
    sp.fill(cape, "red", mode="vcyl", radius=5)
    sp.fill(cape & s.below(41), "gold", mode="flat", outline=False)


EXTRAS = {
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
    body = s.rect(1, 19, 63.5, 33.5, r=6) | s.ellipse(14, 27, 10, 8.5) | s.ellipse(50, 27, 10, 8.5)
    return body & s.above(34)


def car_side(s):
    """Where decals may go: the car's side, minus the wheel arches."""
    side = car_body(s) & ~s.ellipse(14, 33.5, 8.2, 8.2) & ~s.ellipse(50, 33.5, 8.2, 8.2)
    return side & ~s.below(32) & ~s.above(21)


def wheel(sp, cx, cy, angle, r=6.5):
    s = sp.s
    sp.fill(s.circle(cx, cy, r), "rubber", radius=2)
    sp.fill(s.circle(cx, cy, r * 0.5), "steel", radius=2, bias=0.1)
    for a in (angle, angle + math.pi / 2):
        dx, dy = math.cos(a) * r * 0.45, math.sin(a) * r * 0.45
        sp.put(s.line([(cx - dx, cy - dy), (cx + dx, cy + dy)]), RAMPS["steel"][1])
    sp.px([(int(cx), int(cy))], RAMPS["steel"][4])


def car(spoke_angle):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    body = car_body(s)
    sp.fill(body, "paint", radius=5)
    for cx, cy in CAR_WHEELS:
        sp.fill(s.ellipse(cx, cy, 8.2, 8.2) & body, "rubber", mode="flat", outline=False)
    # Door, handle and the trim along the top.
    sp.put(s.line([(31, 21), (31, 31)]), PAINT[1], paint=True)
    sp.put(s.line([(34, 23), (37, 23)]), PAINT[4], paint=True)
    sp.fill(s.rect(2, 19, 62, 21, r=1) & body, "paint", mode="hcyl", bias=0.25)
    # Lights and bumpers.
    sp.fill(s.ellipse(60.5, 23.5, 2.3, 2.3), "gold", radius=1.5, bias=0.3)
    sp.fill(s.rect(0.5, 21.5, 3.5, 25.5, r=1), "red", mode="flat")
    sp.fill(s.rect(56, 27.5, 64, 31, r=1.5), "steel", mode="hcyl")
    sp.fill(s.rect(0, 27.5, 6, 31, r=1.5), "steel", mode="hcyl")
    # Windscreen.
    sp.fill(s.poly([(38, 20), (40.5, 9), (44, 9), (42, 20)]), "glass", mode="vcyl")
    sp.put(s.line([(40, 20), (42, 10)]), WHITE)
    for cx, cy in CAR_WHEELS:
        wheel(sp, cx, cy, spoke_angle)
    return sp


def decal(kind):
    sp = Sprite(CAR_W, CAR_H)
    s = sp.s
    side = car_side(s)
    if kind == "stripes":
        sp.put(side & s.rect(0, 23.5, 64, 25), RAMPS["white"][3])
        sp.put(side & s.rect(0, 26.5, 64, 28), RAMPS["white"][3])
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
        sp.fill(s.circle(cx, cy, 3.2), "cream", radius=1.5, bias=0.1)
        mark = (int(cx) + (1 if spin else -1), int(cy) - (1 if spin else 0))
        sp.px([mark], RAMPS["cream"][1])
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


CARPET_W, CARPET_H = 72, 16
CARPET_FRAMES = 4


def carpet(phase):
    sp = Sprite(CARPET_W, CARPET_H)
    s = sp.s
    top = []
    for x in range(CARPET_W):
        ends = min(x, CARPET_W - 1 - x)
        amp = 0.8 + 1.4 * max(0.0, 1 - ends / 20)
        top.append(7.5 + math.sin(x * 0.2 - phase) * amp)
    rug = s.empty()
    for x in range(3, CARPET_W - 3):
        y0 = int(round(top[x]))
        rug[y0:y0 + 7, x] = True
    sp.fill(rug, "paint", mode="hcyl", radius=2)
    border = s.empty()
    pattern = []
    for x in range(4, CARPET_W - 4):
        y0 = int(round(top[x]))
        border[y0 + 1, x] = True
        border[y0 + 5, x] = True
        if x % 8 == 4:
            pattern += [(x, y0 + 2), (x - 1, y0 + 3), (x, y0 + 3), (x + 1, y0 + 3), (x, y0 + 4)]
    sp.put(border, RAMPS["gold"][3])
    sp.px(pattern, RAMPS["cyan"][3])
    for x in (0, 1, 2, CARPET_W - 3, CARPET_W - 2, CARPET_W - 1):
        y0 = int(round(top[min(max(x, 3), CARPET_W - 4)]))
        sp.px([(x, y0 + 1), (x, y0 + 3), (x, y0 + 5)], RAMPS["gold"][2 if x in (1, CARPET_W - 2) else 3])
    return sp


SHIP_W, SHIP_H = 64, 34
DOME = ["2a4e7470", "7fc8ec24", "a8e4f81c", "d0f4ff38", "ffffffc0"]


def spaceship(blink):
    sp = Sprite(SHIP_W, SHIP_H)
    s = sp.s
    sp.fill(s.ellipse(32, 18, 13.5, 14.5) & s.above(20), DOME, radius=5)
    sp.px([(24, 9), (25, 8), (26, 7), (24, 10)], WHITE)
    sp.fill(s.ellipse(32, 28, 13, 5) & s.below(25), "steel", radius=3)
    sp.fill(s.ellipse(32, 31.5, 5, 2.2), "cyan", radius=1, bias=0.3)
    sp.fill(s.ellipse(32, 22.5, 31.5, 6.5), "paint", radius=4)
    sp.fill(s.ellipse(32, 24, 31.5, 2.6), "steel", mode="hcyl", outline_against=s.empty())
    for i, x in enumerate(range(6, 60, 8)):
        on = (i + blink) % 2 == 0
        sp.fill(s.circle(x + 0.5, 24, 1.5), "gold" if on else "orange", radius=1, bias=0.4 if on else -0.3,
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


def dragon_body():
    sp = Sprite(DRAGON_W, DRAGON_H)
    s = sp.s
    tail = s.poly([(24, 24), (14, 23), (6, 19), (2, 12), (5, 12), (8, 16), (15, 19), (24, 19)])
    sp.fill(tail, "paint", mode="hcyl", radius=3)
    sp.fill(s.poly([(0, 14), (1.5, 5), (6, 11)]), "gold", radius=2)
    sp.fill(s.rect(22, 29, 29.5, 40.5, r=3), "paint", mode="vcyl", bias=-0.2)
    for i in range(3):
        sp.px([(22 + i * 3, 40), (23 + i * 3, 40)], RAMPS["cream"][3])
    sp.fill(s.ellipse(38, 26, 19, 9.5), "paint", radius=7)
    sp.fill(s.ellipse(41, 31, 14, 4.6) & s.ellipse(38, 26, 18, 8.5), "cream", mode="hcyl", outline=False)
    for x in range(30, 52, 4):
        sp.put(s.line([(x, 28), (x, 35)]) & s.ellipse(41, 31, 13.5, 4.2), RAMPS["cream"][1])
    neck = s.poly([(47, 23), (55, 12), (63, 9), (65, 17), (55, 30)])
    sp.fill(neck, "paint", mode="vcyl", radius=4)
    sp.fill(s.rect(48, 30, 55.5, 41, r=3), "paint", mode="vcyl")
    for i in range(3):
        sp.px([(48 + i * 3, 41), (49 + i * 3, 41)], RAMPS["cream"][3])
    # Spikes along the back.
    for x in range(28, 50, 5):
        sp.fill(s.poly([(x, 18.5), (x + 2, 14), (x + 4, 18)]), "gold", radius=2)
    # Head.
    sp.fill(s.poly([(61, 7), (55, 0.5), (64, 4.5)]), "cream", radius=2)
    sp.fill(s.ellipse(66, 11, 8, 6.5), "paint", radius=4)
    sp.fill(s.ellipse(73, 13.5, 6.5, 4), "paint", radius=3)
    sp.put(s.line([(69, 16), (78, 15)]), PAINT[0], paint=True)
    sp.px([(77, 12)], PAINT[0], paint=True)
    sp.px([(67, 8), (68, 8), (67, 9), (68, 9)], WHITE)
    sp.px([(68, 8), (68, 9)], EYE)
    sp.px([(66, 7), (67, 7), (68, 7)], PAINT[1], paint=True)
    # Saddle.
    sp.fill(s.rect(26, 17.5, 46, 22.5, r=2), "red", mode="hcyl")
    sp.fill(s.rect(26, 21, 46, 22.5) & s.rect(26, 17.5, 46, 22.5, r=2), "gold", mode="flat", outline=False)
    return sp


# --- Roadside scenery ------------------------------------------------------------
# Props that pass by behind the buddy on the road trip (scripts/scenery.gd).
# Each is drawn standing on the bottom row of its canvas.

def prop(w, h):
    return Sprite(w, h)


def tree():
    sp = prop(26, 34)
    s = sp.s
    sp.fill(s.rect(11, 20, 15, 34), "wood", mode="vcyl")
    canopy = s.circle(13, 13, 10) | s.circle(7, 17, 6) | s.circle(19, 17, 6.5)
    sp.fill(canopy, "leaf", radius=6)
    return sp


def fence():
    sp = prop(24, 12)
    s = sp.s
    sp.fill(s.rect(0, 3, 24, 5.5), "wood", mode="hcyl", outline=False)
    sp.fill(s.rect(0, 7.5, 24, 10), "wood", mode="hcyl", outline=False)
    for x in (2, 14):
        sp.fill(s.rect(x, 1, x + 3.5, 12), "wood", mode="vcyl")
    return sp


def corn():
    sp = prop(14, 24)
    s = sp.s
    for x, h in ((2, 18), (7, 23), (11, 16)):
        sp.fill(s.rect(x, 24 - h, x + 2, 24), "leaf", mode="vcyl")
        sp.fill(s.poly([(x + 1, 24 - h * 0.6), (x - 2, 24 - h * 0.45), (x + 1, 24 - h * 0.5)]), "green", mode="flat",
                outline=False)
    sp.fill(s.ellipse(9.5, 9, 1.4, 3), "gold", radius=1)
    return sp


def hay():
    sp = prop(16, 13)
    s = sp.s
    sp.fill(s.ellipse(8, 7, 7.8, 6), "gold", radius=4)
    sp.put(s.circle(10, 7, 3) & ~s.circle(10, 7, 2), RAMPS["gold"][1])
    return sp


def barn():
    sp = prop(36, 32)
    s = sp.s
    sp.fill(s.poly([(2, 14), (18, 3), (34, 14), (34, 32), (2, 32)]), "red", radius=8)
    sp.fill(s.poly([(0, 15), (18, 1.5), (36, 15), (34, 16), (18, 4.5), (2, 16)]), "white", mode="flat")
    sp.fill(s.rect(12, 18, 24, 32), "white", mode="flat")
    sp.fill(s.rect(13.5, 19.5, 22.5, 32), "red", mode="flat", bias=-0.6)
    sp.put(s.line([(14, 20), (22, 31)]) | s.line([(22, 20), (14, 31)]), RAMPS["white"][2])
    sp.fill(s.rect(15, 9, 21, 13), "white", mode="flat")
    return sp


def silo():
    sp = prop(14, 36)
    s = sp.s
    sp.fill(s.rect(1, 8, 13, 36), "steel", mode="vcyl")
    sp.fill(s.ellipse(7, 8.5, 6, 6) & s.above(9), "steel", radius=3)
    for y in (16, 24, 32):
        sp.put(s.rect(1, y, 13, y + 1) & ~s.rect(0, 0, 1.6, 40) & ~s.rect(12.4, 0, 14, 40), RAMPS["steel"][1])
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
    sp = prop(14, 9)
    s = sp.s
    for x, h, c in ((1, 6, 2), (4, 9, 3), (7, 7, 2), (10, 8, 3), (12, 5, 2)):
        sp.put(s.line([(x, 9), (x + 1, 9 - h)]), RAMPS["gold"][c] if x % 2 else RAMPS["leaf"][c])
    return sp


def pumpjack():
    sp = prop(30, 22)
    s = sp.s
    sp.fill(s.rect(2, 19, 28, 22), "black", mode="flat")
    sp.put(s.line([(10, 20), (15, 7)], 2) | s.line([(20, 20), (15, 7)], 2), RAMPS["steel"][1])
    sp.fill(s.poly([(3, 6), (27, 4), (27, 7), (3, 9)]), "black", mode="hcyl")
    sp.fill(s.poly([(25, 2), (30, 2), (30, 13), (26, 12)]), "black", radius=2)
    sp.put(s.line([(28, 13), (28, 20)]), RAMPS["steel"][2])
    sp.fill(s.circle(6, 14, 4), "red", radius=2)
    return sp


def saguaro():
    sp = prop(20, 36)
    s = sp.s
    sp.fill(s.rect(1, 8, 4.8, 21, r=1.9) | s.rect(1, 17.5, 9, 21, r=1.7), "green", mode="vcyl")
    sp.fill(s.rect(15.2, 4, 19, 16, r=1.9) | s.rect(11, 12.5, 19, 16, r=1.7), "green", mode="vcyl")
    sp.fill(s.rect(7, 1, 13, 36, r=3), "green", mode="vcyl")
    for y in range(5, 34, 4):
        sp.px([(8, y), (11, y + 2)], RAMPS["green"][1])
    sp.fill(s.circle(10, 1.8, 1.8), "pink", radius=1)
    return sp


def barrel_cactus():
    sp = prop(12, 11)
    s = sp.s
    sp.fill(s.ellipse(6, 6.5, 5.5, 4.8), "green", mode="vcyl", radius=3)
    for x in (3, 6, 9):
        sp.put(s.line([(x, 3), (x, 10)]) & s.ellipse(6, 6.5, 4.6, 4), RAMPS["green"][1])
    sp.fill(s.circle(6, 2, 1.6), "orange", radius=1)
    return sp


def rock():
    sp = prop(18, 11)
    s = sp.s
    sp.fill(s.poly([(0, 11), (2, 5), (7, 1), (13, 2), (17, 7), (18, 11)]), "orange", radius=4, bias=-0.15)
    return sp


def mesa():
    sp = prop(50, 24)
    s = sp.s
    sp.fill(s.poly([(0, 24), (7, 8), (10, 3), (34, 2), (39, 8), (44, 12), (50, 24)]), "orange", mode="hcyl",
            radius=8, bias=-0.1)
    for y in (9, 15):
        sp.put(s.rect(0, y, 50, y + 1) & s.poly([(1, 24), (8, 8), (11, 4), (33, 3), (38, 9), (43, 13), (49, 24)]),
               RAMPS["orange"][1])
    return sp


def tumbleweed():
    sp = prop(12, 11)
    s = sp.s
    for a in range(0, 360, 40):
        r = math.radians(a)
        sp.put(s.line([(6 + math.cos(r) * 5, 5.5 + math.sin(r) * 4.5), (6 - math.cos(r + 1) * 4, 5.5 - math.sin(r + 1) * 4)]),
               RAMPS["wood"][3 if a % 80 else 2])
    return sp


def palm():
    sp = prop(30, 44)
    s = sp.s
    trunk = s.poly([(13, 44), (17, 44), (17, 22), (16, 10), (14, 10), (14.5, 22)])
    sp.fill(trunk, "wood", mode="vcyl")
    for y in range(14, 44, 3):
        sp.put(s.rect(13, y, 18, y + 1) & trunk, RAMPS["wood"][1])
    for pts in ([(15, 9), (3, 8), (0, 14), (6, 10)], [(15, 9), (27, 8), (30, 14), (24, 10)],
                [(15, 9), (8, 2), (2, 3), (9, 5)], [(15, 9), (22, 2), (28, 3), (21, 5)], [(15, 9), (14, 0), (17, 0), (16, 5)]):
        sp.fill(s.poly(pts), "leaf", mode="flat")
    sp.fill(s.circle(14, 10, 1.6) | s.circle(17, 10.5, 1.6), "brown", radius=1)
    return sp


def bush():
    sp = prop(16, 10)
    s = sp.s
    sp.fill(s.ellipse(5, 6, 5, 4) | s.ellipse(11, 5.5, 5, 4.5), "leaf", radius=3)
    sp.px([(4, 4), (12, 3)], RAMPS["pink"][3])
    return sp


def sign66():
    """A Route 66 shield on a post."""
    sp = prop(16, 28)
    s = sp.s
    sp.fill(s.rect(7, 12, 9.5, 28), "wood", mode="vcyl")
    shield = s.poly([(1, 1), (5, 0), (8, 1.5), (11, 0), (15, 1), (15, 8), (12, 12), (8, 14), (4, 12), (1, 8)])
    sp.fill(shield, "white", mode="flat")
    sp.fill(s.rect(2.5, 2.5, 13.5, 4.5), "black", mode="flat", outline=False)
    six = [(0, 0), (1, 0), (2, 0), (0, 1), (0, 2), (1, 2), (2, 2), (0, 3), (2, 3), (0, 4), (1, 4), (2, 4)]
    sp.px([(4 + x, 6 + y) for x, y in six] + [(9 + x, 6 + y) for x, y in six], OUTLINE)
    return sp


def pole():
    sp = prop(14, 42)
    s = sp.s
    sp.fill(s.rect(6, 2, 8.5, 42), "wood", mode="vcyl")
    sp.fill(s.rect(1, 4, 13, 6), "wood", mode="hcyl")
    sp.px([(2, 3), (7, 3), (12, 3)], RAMPS["steel"][3])
    return sp


SCENERY = {
    "tree": tree, "fence": fence, "corn": corn, "hay": hay, "barn": barn, "silo": silo,
    "windmill": windmill, "grass": grass, "pumpjack": pumpjack,
    "saguaro": saguaro, "barrel_cactus": barrel_cactus, "rock": rock, "mesa": mesa, "tumbleweed": tumbleweed,
    "palm": palm, "bush": bush, "sign66": sign66, "pole": pole,
}


def main():
    os.makedirs(VEHICLES, exist_ok=True)
    os.makedirs(os.path.join(ROOT, "scenery"), exist_ok=True)
    for name, draw in SCENERY.items():
        draw().save_flat(os.path.join(ROOT, "scenery", name + ".png"))

    def vehicle(name, layer, frames):
        for i, sp in enumerate(frames):
            sp.save(os.path.join(VEHICLES, "%s_%s%d" % (name, layer, i)))

    vehicle("skateboard", "front", [skateboard(0), skateboard(1)])
    vehicle("bike", "back", [bike_back(0.0), bike_back(math.pi / 6)])
    vehicle("bike", "front", [bike_front(0), bike_front(1)])
    vehicle("car", "front", [car(0.0), car(math.pi / 4)])
    for kind in ("stripes", "number", "flames"):
        decal(kind).save_flat(os.path.join(VEHICLES, "decal_%s.png" % kind))
    vehicle("boat", "back", [boat_back()])
    vehicle("boat", "front", [boat_front()])
    vehicle("plane", "front", [plane(0), plane(1)])
    vehicle("carpet", "front", [carpet(i * 2 * math.pi / CARPET_FRAMES) for i in range(CARPET_FRAMES)])
    vehicle("spaceship", "front", [spaceship(0), spaceship(1)])
    vehicle("dragon", "back", [dragon_wing(WING_UP), dragon_wing(WING_LEVEL)])
    vehicle("dragon", "front", [dragon_body()])

    # Tray icon: the pilot's head and shoulders.
    icon = Sprite(32, 32)
    icon.paste(pilot(), 0, -3)
    icon.save_flat(art("tray_icon.png"))
    for items in (HATS, SUITS, EXTRAS):
        for name, draw in items.items():
            sp = Sprite(PILOT_W, PILOT_H)
            draw(sp)
            sp.save_flat(art(name + ".png"))
    pilot().save_flat(art("pilot_idle.png"))
    pilot(breathe=True).save_flat(art("pilot_breathe.png"))
    pilot(legs=(-2, 2)).save_flat(art("pilot_walk.png"))
    pilot(legs=(2, -2)).save_flat(art("pilot_walk2.png"))
    blink().save_flat(art("pilot_blink.png"))
    print("Wrote sprites to", os.path.normpath(ROOT))


if __name__ == "__main__":
    main()
