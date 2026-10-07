#!/usr/bin/env python3
"""Generates the placeholder pixel art in ../art from the text grids below.

Each character is one pixel, looked up in PALETTE ('.' is transparent).
Re-run after editing:  python3 tools/make_sprites.py

Once you have real art, just draw over the PNGs in art/ (e.g. in Aseprite)
and stop using this script. Keep the canvas sizes and layout the same:
  pilot, hats, suits: 16x22, all lined up on the same canvas
  car layers:         32x20
"""

import os
import struct
import zlib

ART_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art")

PALETTE = {
    "k": "1b1b2f",  # outline
    "w": "ffffff",
    "s": "f2c9a0",  # skin
    "h": "6b3e26",  # hair
    "b": "3b6fd8",  # default jumpsuit
    "B": "27408b",  # trousers
    "r": "d8343b",
    "y": "f5c542",
    "c": "7fe0ff",  # glass / visor
    "p": "8e44ad",  # wizard purple
    "K": "2f2f45",  # tux jacket
    "G": "8a8a9a",  # light grey
    "g": "4a4a5a",  # tyre grey
    "l": "fff3a0",  # headlight
    # Car paint layer: drawn white/grey and tinted in-game by the equipped paint.
    "x": "ffffff",
    "X": "b4b4b4",
}
PAINT_CHARS = set("xX")

PILOT_W, PILOT_H = 16, 22
CAR_W, CAR_H = 32, 20

# --- Pilot -------------------------------------------------------------------

PILOT_HEAD_AND_BODY = [
    "................",  # 0  rows 0-5: headroom for hats
    "................",
    "................",
    "................",
    "................",
    "................",
    ".....kkkkkk.....",  # 6  head
    "....khhhhhhk....",
    "...khhhhhhhhk...",
    "...khhssssssk...",
    "...khsssksksk...",  # 10 eyes at cols 8 and 10
    "...khsssksksk...",
    "...kssssssssk...",
    "....kssssssk....",
    ".....kkkkkk.....",
    "....kbbbbbbk....",  # 15 torso (rows 15-18; suits replace these)
    "...kbbbbbbbbk...",
    "...ksbbbbbbsk...",
    "....kbbbbbbk....",
]
LEGS_STAND = [
    ".....kBk.kBk....",
    ".....kBk.kBk....",
    ".....kkk.kkk....",
]
LEGS_STRIDE = [
    "....kBk..kBk....",
    "...kBk....kBk...",
    "...kkk....kkk...",
]

SUITS = {
    "suit_racer": [
        "....krrwwrrk....",
        "...krrrwwrrrk...",
        "...ksrrwwrrsk...",
        "....krrwwrrk....",
    ],
    "suit_tux": [
        "....kKKrrKKk....",
        "...kKKKwwKKKk...",
        "...ksKKwwKKsk...",
        "....kKKwwKKk....",
    ],
    "suit_astro": [
        "....kwwwwwwk....",
        "...kwwwwwcwwk...",
        "...kwwwwwwwwk...",
        "....kGGGGGGk....",
    ],
}
SUIT_FIRST_ROW = 15

HATS = {
    "hat_cap": (4, [
        ".....kkkkkk.....",
        "....krrrrrrk....",
        "...krrrwrrrrk...",
        "...krrrrrrrrkkk.",
        "...kkkkkkkkkrrrk",
        "...........kkkk.",
    ]),
    "hat_helmet": (4, [
        ".....kkkkkk.....",
        "....kyyyyyyk....",
        "...kyyyyyyyyk...",
        "..kyyyyyyyyyyk..",
        "..kyyyyykkkkkk..",
        "..kyyyykccccck..",
        "..kyyyykccccck..",
        "..kyyyyykkkkkk..",
        "..kkkkkk........",
    ]),
    "hat_wizard": (0, [
        "...........k....",
        "..........kpk...",
        ".........kppk...",
        "........kpppk...",
        ".......kppppk...",
        "......kpppypk...",
        ".....kppppppk...",
        "....kppppppppk..",
        ".kkkkkkkkkkkkkk.",
    ]),
    "hat_crown": (4, [
        "....k...k...k...",
        "...kyk.kyk.kyk..",
        "...kyykyyykyyk..",
        "...kyyyyryyyyk..",
        "...kkkkkkkkkkk..",
    ]),
}

# --- Car ---------------------------------------------------------------------

CAR_BODY = [
    "", "", "", "", "", "", "", "", "",
    "kkkk",                               # 9  spoiler
    "kxxk..............kk",               # 10 windshield
    ".kk..............kck",
    ".kkkkkkkkkkkkkkkkcckkkkkkkkkk",      # 12 top edge; pilot sits behind it
    "kxxxxxxxxxxxxxxxxxxxxxxxxxxxxk",
    "kxxxxxxxxxxxxxxxxxxxxxxxxxxxxxlk",
    "kXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXk",
    "kxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxk",
    ".kkkkkkkkkkkkkkkkkkkkkkkkkkkkkk.",
]
WHEEL_FRAMES = [
    [".kkk.", "kgGgk", "kGwGk", "kgGgk", ".kkk."],
    [".kkk.", "kGgGk", "kgwgk", "kGgGk", ".kkk."],
]
WHEEL_POSITIONS = [(3, 15), (22, 15)]


# --- Helpers -----------------------------------------------------------------

def blank(w, h):
    return [["."] * w for _ in range(h)]


def stamp(grid, rows, x=0, y=0):
    for dy, row in enumerate(rows):
        for dx, ch in enumerate(row):
            if ch != ".":
                grid[y + dy][x + dx] = ch


def write_png(name, grid, keep=lambda ch: True, recolor=None):
    h, w = len(grid), len(grid[0])
    raw = bytearray()
    for row in grid:
        raw.append(0)
        for ch in row:
            if ch == "." or not keep(ch):
                raw += b"\x00\x00\x00\x00"
            else:
                raw += bytes.fromhex(PALETTE[ch]) + b"\xff"

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))

    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
           + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
           + chunk(b"IEND", b""))
    with open(os.path.join(ART_DIR, name + ".png"), "wb") as f:
        f.write(png)


def main():
    os.makedirs(ART_DIR, exist_ok=True)

    for name, legs in [("pilot_idle", LEGS_STAND), ("pilot_walk", LEGS_STRIDE)]:
        g = blank(PILOT_W, PILOT_H)
        stamp(g, PILOT_HEAD_AND_BODY + legs)
        write_png(name, g)

    for name, rows in SUITS.items():
        g = blank(PILOT_W, PILOT_H)
        stamp(g, rows, 0, SUIT_FIRST_ROW)
        write_png(name, g)

    for name, (top, rows) in HATS.items():
        g = blank(PILOT_W, PILOT_H)
        stamp(g, rows, 0, top)
        write_png(name, g)

    for i, wheel in enumerate(WHEEL_FRAMES):
        g = blank(CAR_W, CAR_H)
        stamp(g, CAR_BODY)
        for x, y in WHEEL_POSITIONS:
            stamp(g, wheel, x, y)
        if i == 0:
            write_png("car_paint", g, keep=lambda ch: ch in PAINT_CHARS)
        write_png("car_details_%d" % i, g, keep=lambda ch: ch not in PAINT_CHARS)

    print("Wrote sprites to", os.path.normpath(ART_DIR))


if __name__ == "__main__":
    main()
