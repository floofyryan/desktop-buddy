"""Paints the pixel art that dresses the Garage's windows as part of the
garage (art/ui/), for scripts/ui_theme.gd to cut into nine-patches.

The rule it follows: character at the edges, calm where you read. Frames,
nails, screws and stitching carry the garage look; the surfaces that text
sits on (boards, planks, paper) keep their grain faint, so words stay easy
to read. Things you can press stand out (a lit top edge and a thick
underside that flattens when pressed); things you type in are sunk in;
what's chosen gets a gold rim.

  plank*     buttons: a plank nailed up at each end (gold-rimmed when on)
  tag*       page buttons: a little wooden tag with a string hole
  board      panels: dark boards in a wooden frame, screwed at the corners
  chalk      the sign at the top: a slate in a pine frame
  tin        behind everything: dark corrugated tin
  cubby*     item tiles: a recess with a wooden rim (gold when it's yours)
  slot*      text boxes and the trough of a progress bar: sunk in
  tape       a progress bar's fill: a tape measure (tinted by the game)
  paper      tooltips: a paper tag with a bit of tape
  canvas     the holiday banner: stitched canvas with grommets (tinted)
  switch_*   tick boxes: a toggle on a steel plate, lit gold when on
  fader      a slider's knob, like a mixing desk's
  brass      a scroll bar's grabber

Each piece is drawn small and saved twice the size, pixel for pixel, to
match the chunky pixels of the garage room.

Run from the project folder:  python3 tools/make_ui.py
"""

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
from spritekit import rgba, write_png  # noqa: E402

OUT = os.path.join(os.path.dirname(__file__), "..", "art", "ui")
SCALE = 2

OUTLINE = "140d0a"
# Ramps, darkest first: outline, shadow, low, base, high, edge-light.
WOOD = ["2c1812", "4e2c1f", "6e4029", "7d4a31", "8c5539", "b07a52"]
WOOD_LIT = ["35201a", "5b3626", "86553a", "94603f", "a26a46", "c99068"]
PINE = ["3a2416", "6e4a2c", "a77446", "b5824d", "c08b53", "e0b77a"]
DARK = ["120c0a", "1c1511", "271d17", "2b2019", "2f231b", "3d2e24"]
WEATHERED = ["1c1714", "2c2520", "403830", "443b33", "4a4037", "5e5349"]
SLATE = ["0f1412", "18201d", "1e2824", "212b27", "25302b", "33403a"]
TIN = ["141110", "191513", "1d1816", "211b18", "262019"]
NAIL = ["2a2420", "6b625a", "a49a8e", "e2d9cc"]
GOLD = ["7a5a10", "c99a1e", "f7cf4a", "ffe58a"]


def canvas(w, h):
    return np.zeros((h, w, 4), np.uint8)


def dot(img, x, y, color):
    if 0 <= x < img.shape[1] and 0 <= y < img.shape[0]:
        img[y, x] = rgba(color)


def rect(img, x0, y0, x1, y1, color):
    if x1 > x0 and y1 > y0:
        img[y0:y1, x0:x1] = rgba(color)


def grain(img, x0, y0, x1, y1, ramp, seed, across=True, busy=0.16):
    """Wood: the base colour with faint streaks a shade darker or lighter
    running along the board. `busy` is how much of it is streaked."""
    rng = np.random.default_rng(seed)
    rect(img, x0, y0, x1, y1, ramp[3])
    length = (x1 - x0) if across else (y1 - y0)
    rows = range(y0, y1) if across else range(x0, x1)
    for r in rows:
        k = int(rng.integers(0, 6))
        while k < length:
            run = int(rng.integers(4, 14))
            pick = rng.random()
            shade = ramp[2] if pick < busy else ramp[4] if pick < busy * 1.6 else None
            if shade:
                for t in range(k, min(k + run, length)):
                    if across:
                        dot(img, x0 + t, r, shade)
                    else:
                        dot(img, r, y0 + t, shade)
            k += run + int(rng.integers(2, 7))


def nail(img, x, y):
    dot(img, x, y, NAIL[3])
    dot(img, x + 1, y, NAIL[1])
    dot(img, x, y + 1, NAIL[1])
    dot(img, x + 1, y + 1, NAIL[0])


def screw(img, x, y):
    rect(img, x, y, x + 3, y + 3, NAIL[1])
    dot(img, x, y, NAIL[2])
    dot(img, x + 1, y, NAIL[3])
    for dx in range(3):
        dot(img, x + dx, y + 1, NAIL[0])
    dot(img, x + 2, y + 2, NAIL[0])


def outline(img, x0, y0, x1, y1, color, corners=False):
    """A one-pixel ring, with the corners knocked off unless `corners`."""
    a = 0 if corners else 1
    rect(img, x0 + a, y0, x1 - a, y0 + 1, color)
    rect(img, x0 + a, y1 - 1, x1 - a, y1, color)
    rect(img, x0, y0 + a, x0 + 1, y1 - a, color)
    rect(img, x1 - 1, y0 + a, x1, y1 - a, color)


def plank(ramp, seed, lip=3, sunk=False, nails=True, ring=None, w=48, h=18):
    """A plank nailed up as a button. The face has a lit top edge; below it is
    the plank's thickness, which disappears when it's pressed in."""
    img = canvas(w, h)
    top = lip if sunk else 0
    face_bottom = h - (0 if sunk else lip)
    grain(img, 1, top + 1, w - 1, face_bottom - 1, ramp, seed)
    rect(img, 1, top + 1, w - 1, top + 2, ramp[5])
    rect(img, 1, face_bottom - 2, w - 1, face_bottom - 1, ramp[2])
    if not sunk:
        rect(img, 1, face_bottom - 1, w - 1, h - 1, ramp[1])
    outline(img, 0, top, w, h, ring or OUTLINE)
    if ring:
        outline(img, 1, top + 1, w - 1, h - 1, GOLD[1], corners=True)
    if nails:
        mid = (top + face_bottom) // 2 - 1
        nail(img, 3, mid)
        nail(img, w - 5, mid)
    return img


def tag(ramp, seed, ring, w=32, h=14):
    """A page tag: a short wooden tag with a string hole at its left end."""
    img = canvas(w, h)
    grain(img, 1, 1, w - 1, h - 1, ramp, seed)
    rect(img, 1, 1, w - 1, 2, ramp[5])
    rect(img, 1, h - 2, w - 1, h - 1, ramp[2])
    outline(img, 0, 0, w, h, ring)
    if ring != OUTLINE:
        outline(img, 1, 1, w - 1, h - 1, ring, corners=True)
    dot(img, 4, h // 2 - 1, ramp[0])
    dot(img, 4, h // 2, ramp[0])
    dot(img, 5, h // 2 - 1, ramp[1])
    return img


def frame(img, ramp, f, seed):
    """A mitred wooden frame `f` pixels wide round the edge, screwed at the corners."""
    h, w = img.shape[:2]
    grain(img, 0, 0, w, f, ramp, seed + 1)
    grain(img, 0, h - f, w, h, ramp, seed + 2)
    grain(img, 0, f, f, h - f, ramp, seed + 3, across=False)
    grain(img, w - f, f, w, h - f, ramp, seed + 4, across=False)
    # Light from the top left: lit top and left edges, shaded bottom and right.
    rect(img, 0, 0, w, 1, ramp[5])
    rect(img, 0, 0, 1, h, ramp[4])
    rect(img, 0, h - 1, w, h, ramp[1])
    rect(img, w - 1, 0, w, h, ramp[1])
    for i in range(1, f):
        dot(img, i, i, ramp[2])
        dot(img, w - 1 - i, i, ramp[2])
        dot(img, i, h - 1 - i, ramp[2])
        dot(img, w - 1 - i, h - 1 - i, ramp[2])
    # The inside of the frame throws a shadow onto what's in it.
    rect(img, f, f, w - f, f + 1, DARK[0])
    rect(img, f, f, f + 1, h - f, DARK[0])
    for cx, cy in ((1, 1), (w - 4, 1), (1, h - 4), (w - 4, h - 4)):
        screw(img, cx, cy)


def board(seed, w=48, h=48, f=4):
    """A panel: calm dark boards standing on end, in a wooden frame."""
    img = canvas(w, h)
    x, k = f, 0
    while x < w - f:
        grain(img, x, f, min(x + 12, w - f), h - f, DARK, seed + k, across=False, busy=0.1)
        rect(img, x, f, x + 1, h - f, DARK[1])
        x += 12
        k += 1
    frame(img, WOOD, f, seed + 20)
    return img


def chalk(seed, w=48, h=48, f=4):
    """The sign at the top: a slate with the faintest chalk smudges, in pine."""
    img = canvas(w, h)
    rect(img, f, f, w - f, h - f, SLATE[3])
    rng = np.random.default_rng(seed)
    for _ in range(10):
        cx, cy = int(rng.integers(f, w - f)), int(rng.integers(f, h - f))
        for dx in range(int(rng.integers(3, 9))):
            dot(img, cx + dx, cy, SLATE[4])
    frame(img, PINE, f, seed + 20)
    return img


def tin(w=16, h=24):
    """Dark corrugated tin, low in contrast so it stays behind everything."""
    img = canvas(w, h)
    profile = [TIN[1], TIN[2], TIN[3], TIN[4], TIN[3], TIN[2], TIN[1], TIN[0]]
    for x in range(w):
        rect(img, x, 0, x + 1, h, profile[x % 8])
    for x in range(3, w, 8):
        dot(img, x, h - 3, TIN[4])
    return img


def cubby(rim, inside, seed, w=24, h=24):
    """A tile: a recess with a two-pixel rim. The inside is lit from the top
    left, so it reads as sunk in: shadow along the top and left inner edges."""
    img = canvas(w, h)
    rect(img, 2, 2, w - 2, h - 2, inside[3])
    rect(img, 2, 2, w - 2, 4, inside[1])
    rect(img, 2, 2, 4, h - 2, inside[1])
    rect(img, 2, h - 3, w - 2, h - 2, inside[4])
    rect(img, w - 3, 2, w - 2, h - 2, inside[4])
    grain(img, 0, 0, w, 2, rim, seed)
    grain(img, 0, h - 2, w, h, rim, seed + 1)
    grain(img, 0, 2, 2, h - 2, rim, seed + 2, across=False)
    grain(img, w - 2, 2, w, h - 2, rim, seed + 3, across=False)
    rect(img, 0, 0, w, 1, rim[5])
    outline(img, 0, 0, w, h, OUTLINE)
    return img


def gold_cubby(seed, w=24, h=24):
    img = cubby(WOOD, DARK, seed, w, h)
    outline(img, 0, 0, w, h, GOLD[2])
    outline(img, 1, 1, w - 1, h - 1, GOLD[1], corners=True)
    dot(img, 1, 1, GOLD[3])
    return img


def slot(ring, w=16, h=12):
    """Sunk in: a dark trough with a shadow inside its top edge and a lit lip below."""
    img = canvas(w, h)
    rect(img, 1, 1, w - 1, h - 1, DARK[2])
    rect(img, 1, 1, w - 1, 3, DARK[0])
    rect(img, 1, 1, 2, h - 1, DARK[1])
    outline(img, 0, 0, w, h, ring)
    rect(img, 1, h - 1, w - 1, h, WOOD[2] if ring == OUTLINE else ring)
    return img


def tape(w=16, h=5):
    """A tape measure, in greys for the game to tint: a mark every 4 pixels,
    a longer one every 16."""
    img = canvas(w, h)
    rect(img, 0, 0, w, h, "f4f4f4")
    rect(img, 0, h - 1, w, h, "b8b8b8")
    rect(img, 0, 0, w, 1, "ffffff")
    for x in range(0, w, 4):
        rect(img, x, 1, x + 1, 2 if x % 16 else 4, "3a3a3a")
    return img


def paper(w=24, h=20):
    """A paper tag: cream, with a strip of tape across its top left corner."""
    img = canvas(w, h)
    rect(img, 1, 1, w - 1, h - 1, "f6eedb")
    rect(img, 1, h - 2, w - 1, h - 1, "e2d6bb")
    outline(img, 0, 0, w, h, "6b5a44")
    for i in range(7):
        for t in range(3):
            dot(img, i + t - 1, 5 - i + t, "e8dca0" if t != 1 else "f1e7b4")
    return img


def banner(w=32, h=24):
    """Canvas, near white for the game to tint, with stitching inside the edge
    and a grommet at each corner."""
    img = canvas(w, h)
    rng = np.random.default_rng(3)
    rect(img, 0, 0, w, h, "e6e6e6")
    for y in range(h):
        for x in range(w):
            if (x + y) % 2 == 0 and rng.random() < 0.3:
                dot(img, x, y, "dadada")
    rect(img, 0, 0, w, 1, "ffffff")
    rect(img, 0, h - 1, w, h, "a8a8a8")
    rect(img, w - 1, 0, w, h, "b8b8b8")
    for x in range(3, w - 3):
        if x % 3 != 0:
            dot(img, x, 2, "8a8a8a")
            dot(img, x, h - 3, "8a8a8a")
    for y in range(3, h - 3):
        if y % 3 != 0:
            dot(img, 2, y, "8a8a8a")
            dot(img, w - 3, y, "8a8a8a")
    for cx, cy in ((4, 4), (w - 6, 4), (4, h - 6), (w - 6, h - 6)):
        rect(img, cx, cy, cx + 2, cy + 2, NAIL[2])
        dot(img, cx, cy, NAIL[3])
    return img


def switch(on, w=22, h=12):
    """A toggle on a little steel plate: the lever slides right and the slot
    lights up gold when it's on."""
    img = canvas(w, h)
    rect(img, 1, 0, w - 1, h, "8d857c")
    rect(img, 0, 1, w, h - 1, "8d857c")
    rect(img, 1, 1, w - 1, 2, "b9b1a6")
    rect(img, 1, h - 2, w - 1, h - 1, "5e574f")
    outline(img, 0, 0, w, h, OUTLINE)
    slot_color = GOLD[2] if on else "1a1411"
    rect(img, 3, 3, w - 3, h - 3, slot_color)
    rect(img, 3, 3, w - 3, 4, GOLD[1] if on else "0c0908")
    knob = w - 10 if on else 2
    rect(img, knob, 2, knob + 8, h - 2, NAIL[2])
    rect(img, knob, 2, knob + 8, 3, NAIL[3])
    rect(img, knob, h - 3, knob + 8, h - 2, NAIL[1])
    outline(img, knob, 2, knob + 8, h - 2, "3a332d")
    for y in range(4, h - 4):
        for gx in (2, 4):
            dot(img, knob + gx, y, NAIL[1])
            dot(img, knob + gx + 1, y, NAIL[3])
    return img


def fader(w=8, h=12):
    """A slider's knob: a mixing-desk fader cap with a line across it."""
    img = canvas(w, h)
    rect(img, 1, 1, w - 1, h - 1, NAIL[2])
    rect(img, 1, 1, w - 1, 2, NAIL[3])
    rect(img, 1, h - 2, w - 1, h - 1, NAIL[1])
    rect(img, 1, h // 2 - 1, w - 1, h // 2, "2a2420")
    rect(img, 1, h // 2, w - 1, h // 2 + 1, GOLD[2])
    outline(img, 0, 0, w, h, OUTLINE)
    return img


def brass(w=6, h=16):
    """A scroll bar's grabber: a brass slider with grip lines."""
    img = canvas(w, h)
    rect(img, 1, 1, w - 1, h - 1, "b8893a")
    rect(img, 1, 1, 2, h - 1, "e0b45c")
    rect(img, w - 2, 1, w - 1, h - 1, "7d5a22")
    for y in (h // 2 - 2, h // 2, h // 2 + 2):
        rect(img, 2, y, w - 2, y + 1, "7d5a22")
    outline(img, 0, 0, w, h, OUTLINE)
    return img


def save(name, img):
    big = img.repeat(SCALE, axis=0).repeat(SCALE, axis=1)
    write_png(os.path.join(OUT, name + ".png"), big)


def main():
    os.makedirs(OUT, exist_ok=True)
    save("plank", plank(WOOD, 1))
    save("plank_hover", plank(WOOD_LIT, 1))
    save("plank_pressed", plank(WOOD, 1, sunk=True))
    save("plank_on", plank(WOOD_LIT, 1, sunk=True, ring=GOLD[2]))
    save("plank_disabled", plank(WEATHERED, 1, nails=False))
    save("tag", tag(DARK, 5, OUTLINE))
    save("tag_hover", tag(WOOD, 5, OUTLINE))
    save("tag_on", tag(WOOD_LIT, 5, GOLD[2]))
    save("board", board(11))
    save("chalk", chalk(13))
    save("tin", tin())
    save("cubby", cubby(WOOD, DARK, 7))
    save("cubby_hover", cubby(WOOD_LIT, DARK, 7))
    save("cubby_on", gold_cubby(7))
    save("cubby_locked", cubby(WEATHERED, ["0c0908", "120e0c", "17120f", "1a1411", "1e1814", "2a221c"], 7))
    save("slot", slot(OUTLINE))
    save("tape", tape())
    save("paper", paper())
    save("canvas", banner())
    save("switch_off", switch(False))
    save("switch_on", switch(True))
    save("fader", fader())
    save("brass", brass())


if __name__ == "__main__":
    main()
