"""Paints the pixel art that dresses the Garage's buttons and panels as bits
of the garage (art/ui/): wooden planks nailed up for buttons, little painted
tags for the page buttons, a framed board with screws in the corners for
panels, and dark corrugated tin behind it all.

Each piece is drawn small and saved twice the size, pixel for pixel, so it
matches the chunky pixels of the garage room. scripts/ui_theme.gd cuts them
into nine-patches (the corners stay put; the middle repeats).

Run from the project folder:  python3 tools/make_ui.py
"""

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
from spritekit import rgba, write_png  # noqa: E402

OUT = os.path.join(os.path.dirname(__file__), "..", "art", "ui")
SCALE = 2

OUTLINE = "1a100c"
WOOD = ["2c1812", "4e2c1f", "6a3c28", "7d4a31", "94603f", "b07a52"]
PINE = ["3a2416", "6e4a2c", "9a6a3e", "b5824d", "c99a5f", "e0b77a"]
DARK = ["160f0c", "211813", "2b1f18", "34261d", "3f2e23", "4d392b"]
TIN = ["15110f", "1d1815", "251f1b", "2e2722", "3a322b"]
NAIL = ["2a2420", "6b625a", "a49a8e", "d8cfc2"]
GOLD = "f7cf4a"


def canvas(w, h):
    return np.zeros((h, w, 4), np.uint8)


def dot(img, x, y, color):
    if 0 <= x < img.shape[1] and 0 <= y < img.shape[0]:
        img[y, x] = rgba(color)


def rect(img, x0, y0, x1, y1, color):
    img[y0:y1, x0:x1] = rgba(color)


def grain(img, x0, y0, x1, y1, ramp, seed, across=True):
    """Wood: a mid colour with long streaks of darker and lighter grain and
    the odd knot, running along the board."""
    rng = np.random.default_rng(seed)
    rect(img, x0, y0, x1, y1, ramp[3])
    length = (x1 - x0) if across else (y1 - y0)
    rows = range(y0, y1) if across else range(x0, x1)
    for r in rows:
        k = 0
        while k < length:
            run = int(rng.integers(3, 12))
            pick = rng.random()
            shade = ramp[2] if pick < 0.28 else ramp[4] if pick < 0.4 else None
            if shade:
                for t in range(k, min(k + run, length)):
                    if across:
                        dot(img, x0 + t, r, shade)
                    else:
                        dot(img, r, y0 + t, shade)
            k += run + int(rng.integers(1, 5))
    if length > 20:
        kx = int(rng.integers(8, length - 8))
        mid = (y0 + y1) // 2 if across else (x0 + x1) // 2
        for d in (-1, 0, 1):
            if across:
                dot(img, x0 + kx + d, mid, ramp[1])
            else:
                dot(img, mid, y0 + kx + d, ramp[1])
        if across:
            dot(img, x0 + kx, mid - 1, ramp[2])
            dot(img, x0 + kx, mid + 1, ramp[2])


def nail(img, x, y):
    dot(img, x, y, NAIL[2])
    dot(img, x + 1, y, NAIL[1])
    dot(img, x, y + 1, NAIL[1])
    dot(img, x + 1, y + 1, NAIL[0])
    dot(img, x, y, NAIL[3])


def screw(img, x, y):
    for dx, dy in ((0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1), (0, 2), (1, 2), (2, 2)):
        dot(img, x + dx, y + dy, NAIL[1])
    dot(img, x, y, NAIL[2])
    dot(img, x + 1, y, NAIL[3])
    dot(img, x + 2, y + 2, NAIL[0])
    dot(img, x, y + 1, NAIL[0])
    dot(img, x + 1, y + 1, NAIL[0])
    dot(img, x + 2, y + 1, NAIL[0])


def plank(ramp, seed, lip=3, sunk=False, ring=None, nails=True, w=48, h=18):
    """A plank nailed up as a button: grain along it, a lit top edge, a darker
    underside (the "lip" that flattens when it's pressed) and a nail at each end."""
    img = canvas(w, h)
    top = lip if sunk else 0
    face_bottom = h - (0 if sunk else lip)
    rect(img, 1, top + 1, w - 1, face_bottom - 1, ramp[3])
    grain(img, 1, top + 1, w - 1, face_bottom - 1, ramp, seed)
    # Lit top edge, shaded bottom edge.
    rect(img, 1, top + 1, w - 1, top + 2, ramp[5])
    rect(img, 1, face_bottom - 2, w - 1, face_bottom - 1, ramp[2])
    if not sunk:
        # The plank's thickness below the face.
        rect(img, 1, face_bottom - 1, w - 1, h - 1, ramp[1])
        for x in range(3, w - 3, 7):
            dot(img, x, face_bottom, ramp[0])
    # Outline with the corners knocked off.
    edge = ring or OUTLINE
    rect(img, 1, top, w - 1, top + 1, edge)
    rect(img, 1, h - 1, w - 1, h, edge)
    rect(img, 0, top + 1, 1, h - 1, edge)
    rect(img, w - 1, top + 1, w, h - 1, edge)
    if nails:
        mid = (top + face_bottom) // 2 - 1
        nail(img, 3, mid)
        nail(img, w - 5, mid)
    return img


def tag(ramp, seed, ring, w=32, h=14):
    """A little painted tag for picking a page: a rounded end with a hole."""
    img = canvas(w, h)
    rect(img, 1, 1, w - 1, h - 1, ramp[3])
    grain(img, 1, 1, w - 1, h - 1, ramp, seed)
    rect(img, 1, 1, w - 1, 2, ramp[5])
    rect(img, 1, h - 2, w - 1, h - 1, ramp[2])
    rect(img, 1, 0, w - 1, 1, ring)
    rect(img, 1, h - 1, w - 1, h, ring)
    rect(img, 0, 1, 1, h - 1, ring)
    rect(img, w - 1, 1, w, h - 1, ring)
    # A string hole at the left end.
    dot(img, 3, h // 2 - 1, ramp[0])
    dot(img, 3, h // 2, ramp[0])
    dot(img, 4, h // 2 - 1, ramp[1])
    return img


def board(seed, w=40, h=40):
    """A panel: dark boards inside a frame of lighter wood, screwed at the corners."""
    img = canvas(w, h)
    f = 4
    # The boards, standing on end, with dark seams between them.
    x = f
    k = 0
    while x < w - f:
        bw = 9
        grain(img, x, f, min(x + bw, w - f), h - f, DARK, seed + k, across=False)
        rect(img, x, f, x + 1, h - f, DARK[0])
        x += bw
        k += 1
    # The frame.
    for side in ("top", "bottom", "left", "right"):
        if side == "top":
            grain(img, 0, 0, w, f, WOOD, seed + 40)
            rect(img, 0, 0, w, 1, WOOD[5])
        elif side == "bottom":
            grain(img, 0, h - f, w, h, WOOD, seed + 41)
            rect(img, 0, h - 1, w, h, WOOD[1])
        elif side == "left":
            grain(img, 0, f, f, h - f, WOOD, seed + 42, across=False)
            rect(img, 0, 0, 1, h, WOOD[4])
        else:
            grain(img, w - f, f, w, h - f, WOOD, seed + 43, across=False)
            rect(img, w - 1, 0, w, h, WOOD[1])
    # The inner edge throws a shadow onto the boards.
    rect(img, f, f, w - f, f + 1, DARK[0])
    rect(img, f, f, f + 1, h - f, DARK[0])
    # Mitred corners and an outline.
    for i in range(f):
        dot(img, i, i, WOOD[1])
        dot(img, w - 1 - i, i, WOOD[1])
        dot(img, i, h - 1 - i, WOOD[1])
        dot(img, w - 1 - i, h - 1 - i, WOOD[1])
    for cx, cy in ((1, 1), (w - 4, 1), (1, h - 4), (w - 4, h - 4)):
        screw(img, cx, cy)
    return img


def tin(w=16, h=24):
    """Corrugated tin, dark, for behind everything: ribs every 8 pixels."""
    img = canvas(w, h)
    profile = [TIN[1], TIN[2], TIN[3], TIN[4], TIN[3], TIN[2], TIN[1], TIN[0]]
    for x in range(w):
        rect(img, x, 0, x + 1, h, profile[x % 8])
    rng = np.random.default_rng(7)
    for _ in range(6):
        x, y = int(rng.integers(0, w)), int(rng.integers(0, h))
        dot(img, x, y, TIN[0])
    # A faint rivet line where two sheets overlap.
    for x in range(1, w, 8):
        dot(img, x + 2, h - 3, TIN[4])
    rect(img, 0, h - 1, w, h, TIN[0])
    return img


def save(name, img):
    big = img.repeat(SCALE, axis=0).repeat(SCALE, axis=1)
    write_png(os.path.join(OUT, name + ".png"), big)


def main():
    os.makedirs(OUT, exist_ok=True)
    save("plank", plank(WOOD, 1))
    save("plank_hover", plank([c for c in WOOD[1:]] + ["c99068"], 1))
    save("plank_pressed", plank(WOOD, 1, sunk=True))
    weathered = ["1c1714", "2c2520", "3a322b", "443b33", "4f453c", "5e5349"]
    save("plank_disabled", plank(weathered, 1, nails=False))
    save("tag", tag(DARK, 5, OUTLINE))
    save("tag_hover", tag(WOOD, 5, OUTLINE))
    save("tag_on", tag(WOOD, 5, GOLD))
    save("board", board(11))
    save("tin", tin())


if __name__ == "__main__":
    main()
