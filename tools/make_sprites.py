#!/usr/bin/env python3
"""Generates the placeholder pixel art in ../art from the text grids below.

Each character is one pixel, looked up in PALETTE ('.' is transparent).
Re-run after editing:  python3 tools/make_sprites.py

Once you have real art, draw over the PNGs in art/ (e.g. in Aseprite) and
stop using this script. Keep the canvas sizes and layout the same:
  pilot, hats, suits, extras: 16x22, all lined up on the same canvas
  vehicles: art/vehicles/<name>_<layer><frame>_{paint,lines}.png
    layer "back" is drawn behind the pilot, "front" in front of it.
    "paint" pixels are white/grey and get tinted by the equipped paint job.
"""

import os
import struct
import zlib

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art")

PALETTE = {
    "k": "1b1b2f",  # outline
    "w": "ffffff",
    "s": "f2c9a0",  # skin
    "h": "6b3e26",  # hair / leather
    "b": "3b6fd8",  # default jumpsuit
    "B": "27408b",  # trousers
    "r": "d8343b",
    "o": "f08a24",
    "y": "f5c542",
    "Y": "c9961a",  # dark gold
    "v": "5cc45a",  # green
    "c": "7fe0ff",  # glass / visor
    "C": "7fe0ff70",  # translucent glass
    "p": "8e44ad",  # purple
    "K": "2f2f45",  # black cloth
    "G": "8a8a9a",  # light grey
    "g": "4a4a5a",  # dark grey
    "l": "fff3a0",  # lights
    "e": "f5e6b8",  # dragon belly
    # Vehicle paint: drawn white/grey and tinted in-game by the equipped paint.
    "x": "ffffff",
    "X": "b4b4b4",
}
PAINT_CHARS = set("xX")

PILOT_W, PILOT_H = 16, 22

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

SUIT_FIRST_ROW = 15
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
    "suit_aviator": [
        "....kwwwwwwk....",
        "...khhhhhhhhk...",
        "...kshhkhhhsk...",
        "....khhhhhhk....",
    ],
    "suit_knight": [
        "....kGGGGGGk....",
        "...kGwGGGGGGk...",
        "...ksGGgGGGsk...",
        "....kggggggk....",
    ],
    "suit_royal": [
        "....kyyyyyyk....",
        "...kpppyppppk...",
        "...kspppyppsk...",
        "....kpppyppk....",
    ],
}

HELMET = [
    ".....kkkkkk.....",
    "....kyyyyyyk....",
    "...kyyyyyyyyk...",
    "..kyyyyyyyyyyk..",
    "..kyyyyykkkkkk..",
    "..kyyyykccccck..",
    "..kyyyykccccck..",
    "..kyyyyykkkkkk..",
    "..kkkkkk........",
]
# (top row, rows)
HATS = {
    "hat_cap": (4, [
        ".....kkkkkk.....",
        "....krrrrrrk....",
        "...krrrwrrrrk...",
        "...krrrrrrrrkkk.",
        "...kkkkkkkkkrrrk",
        "...........kkkk.",
    ]),
    "hat_helmet": (4, HELMET),
    "hat_gold": (4, [row.replace("y", "Y") for row in HELMET[:1]]
                 + ["....kYwYYYYk...."]
                 + [row.replace("y", "Y") for row in HELMET[2:]]),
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
    "hat_beanie": (3, [
        ".......kk.......",
        "......kwwk......",
        "....kkkkkkkk....",
        "...kvvvvvvvvk...",
        "...kvvvvvvvvk...",
        "...kwwwwwwwwk...",
        "...kkkkkkkkkk...",
    ]),
    "hat_pirate": (3, [
        "......kkkk......",
        "....kkKKKKkk....",
        "..kkKKKwKKKKkk..",
        ".kKKKKKKKKKKKKk.",
        "kkkkkkkkkkkkkkkk",
    ]),
    "hat_flowers": (5, [
        "....r..y..p.....",
        "...rwrvywyvpwp..",
        "....rvvyvvvpv...",
    ]),
    "hat_tophat": (0, [
        "....kkkkkkkk....",
        "....kKKKKKKk....",
        "....kKKKKKKk....",
        "....kKKKKKKk....",
        "....krrrrrrk....",
        "....kKKKKKKk....",
        "..kkkkkkkkkkkk..",
    ]),
}

# Accessories. Ones listed in EXTRAS_BEHIND are drawn behind the pilot.
EXTRAS = {
    "extra_shades": (10, [
        ".......kwkwk....",
        "........k.k.....",
    ]),
    "extra_goggles": (8, [
        "...kkkkkkkkkk...",
        "...kGGkcckcck...",
    ]),
    "extra_scarf": (14, [
        "....krrrrrrk....",
        "..krrk..........",
        ".krrk...........",
        "..kk............",
    ]),
    "extra_cape": (15, [
        "....kk..........",
        "...kppk.........",
        "..kpppk.........",
        "..kpppk.........",
        ".kppppk.........",
        ".kpppk..........",
        ".kkkk...........",
    ]),
}

# --- Vehicles ----------------------------------------------------------------

CAR_W, CAR_H = 32, 20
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
CAR_DECALS = {
    "decal_stripes": [""] * 14 + [
        "..wwwwwwwwwwwwwwwwwwwwwwwwwww",
    ],
    "decal_flames": [""] * 13 + [
        "....................o.oyyyyyy",
        "..................ooyoyyyyyyy",
        "................o.ooyyyyyyyyy",
        "..................o.oyyyyyyyy",
    ],
    "decal_number": [""] * 13 + [
        "........wwwww",
        "........wkkkw",
        "........wwwkw",
        "........wwkww",
    ],
}

BOAT_W, BOAT_H = 32, 22
BOAT_SAIL = [
    "........k",
    "........kk",
    "........kwk",
    "........kwwk",
    "........kwwwk",
    "........kwrwwk",
    "........kwrwwwk",
    "........kwrwwwwk",
    "........kwrwwwwwk",
    "........kwwwwwwwwk",
    "........kwwwwwwwwwk",
    "........kwwwwwwwwwwk",
    "........kkkkkkkkkkkkk",
    "........k",
    "........k",
]
BOAT_HULL = [""] * 14 + [
    "kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk",
    "kxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxk",
    ".kxxxxkckxxxxkckxxxxkckxxxxxxxk.",
    ".kXXXXXXXXXXXXXXXXXXXXXXXXXXXXk.",
    "..kxxxxxxxxxxxxxxxxxxxxxxxxxxk..",
    "..kwwwwwwwwwwwwwwwwwwwwwwwwwwk..",
    "...kGGGGGGGGGGGGGGGGGGGGGGGGk...",
    "....kkkkkkkkkkkkkkkkkkkkkkkk....",
]

PLANE_W, PLANE_H = 36, 16
PLANE_BODY = [
    ".kk",
    ".kxk",
    ".kxxk",
    ".kxxxk..................kk",
    ".kxxxxk................kcck",
    ".kxxxxxkkkkkkkkkkkkkkkkkcckkkkkkk",
    ".kxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxk",
    "..kxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxkk",
    "..kXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXkk",
    "...kxxxxxxxxxxxxxxxxxxxxxxxxxxxxxk",
    "....kkkkkkkkkXXXXXXXXXXXXkkkkkkkk",
    "............kXXXXXXXXXXXXk",
    "............kkkkkkkkkkkkkk",
    "..............k.......k",
    ".............kGk.....kGk",
    "..............k.......k",
]
PROP_FRAMES = [
    # (column, rows) of the propeller blade
    (35, [3, 4, 5, 6, 9, 10, 11, 12]),
    (35, [5, 6, 9, 10]),
]

SHIP_W, SHIP_H = 32, 17
SHIP_BODY = [
    "............kkkkkkkk",
    "..........kkCCCCCCCCkk",
    ".........kCCCCCCCCCCwCk",
    "........kCCCCCCCCCCCCwCk",
    "........kCCCCCCCCCCCCCCk",
    ".......kCCCCCCCCCCCCCCCCk",
    ".......kCCCCCCCCCCCCCCCCk",
    ".......kCCCCCCCCCCCCCCCCk",
    ".......kCCCCCCCCCCCCCCCCk",
    "...kkkkkkkkkkkkkkkkkkkkkkkkkk",
    ".kkxxxxxxxxxxxxxxxxxxxxxxxxxxkk",
    "kxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxk",
    "kXX1XXXX2XXXX1XXXX2XXXX1XXXX2XXk",
    ".kkxxxxxxxxxxxxxxxxxxxxxxxxxxkk.",
    "...kkkkkkkkkkkkkkkkkkkkkkkkkk...",
    "..........kGGGGGGGGGGGk",
    "...........kkkkkkkkkkk",
]

DRAGON_W, DRAGON_H = 40, 21
DRAGON_BODY = [
    "", "", "", "", "", "",
    "............................kk",
    "...........................kxxk",
    "..........................kxxxk",
    "..........kkkkkkkkkkkkkkkkxxxxk",
    ".........kxxxxxxxxxxxxxxxxxxxk",
    "kk......kxxxxxxxxxxxxxxxxxxxxk",
    "kxk....kxxxxxxxxxxxxxxxxxxxxk",
    "kxxkkkkxxxxxxxxxxxxxxxxxxxxk",
    ".kxxxxxxxXXXXXXXXXXXXXXXXXXk",
    "..kkkkkkxeeeeeeeeeeeeeeeexk",
    "........kxeeeeeeeeeeeeeexk",
    ".........kkkxxkkkkkkkxxkk",
    "...........kxxk.....kxxk",
    "...........kxxk.....kxxk",
    "..........kkkkk....kkkkk",
]
DRAGON_HEAD = [
    "kk.kk.....",
    "kxkkxk....",
    "kxxxxxkkk.",
    "kxxwkxxxxk",
    "kxxxxxxxxk",
    "kxxxxxkkkk",
    ".kxxxxxxk.",
    "..kkkkkk..",
]
DRAGON_WINGS = [
    [  # up
        "........kk",
        ".........kXk",
        ".........kXXk",
        "..........kXXXk",
        "..........kXXXXkk",
        "...........kXXXXXXk",
        "...........kXXXkXXXk",
        "............kXXXkXXXXk",
        "............kXXXXkXXXXk",
        ".............kkkkkkkkkkk",
    ],
    [  # level
        "", "", "", "", "", "",
        "..kkk",
        "..kXXkkk",
        "...kXXXXkkk",
        "....kXXXkXXXkkkkkkkkkkk",
        ".....kkkkkkkkk",
    ],
]


CARPET_W, CARPET_H = 36, 8
CARPET_FRAMES = 4


def carpet_frame(phase):
    """A rippling carpet: flat under the pilot, waving more towards the ends."""
    import math
    g = blank(CARPET_W, CARPET_H)
    for col in range(2, CARPET_W - 2):
        amp = 1.3 * abs(col - 17) / 16.0
        y = 2 + round(math.sin(col * 0.45 - phase) * amp)
        middle = "r" if col % 4 == 0 else "x"
        for dy, ch in enumerate(["k", "y", middle, "X", "k"]):
            g[y + dy][col] = ch
    # Tassels.
    for col, y_col in [(0, 2), (1, 2), (CARPET_W - 2, CARPET_W - 3), (CARPET_W - 1, CARPET_W - 3)]:
        y = next(r for r in range(CARPET_H) if g[r][y_col] == "k")
        g[y + 1][col] = g[y + 3][col] = "y"
    return g


# --- Helpers -----------------------------------------------------------------

def blank(w, h):
    return [["."] * w for _ in range(h)]


def stamp(grid, rows, x=0, y=0):
    for dy, row in enumerate(rows):
        for dx, ch in enumerate(row):
            if ch != ".":
                if y + dy >= len(grid) or x + dx >= len(grid[0]):
                    raise ValueError("pixel (%d, %d) is outside the canvas" % (x + dx, y + dy))
                grid[y + dy][x + dx] = ch


def write_png(path, grid, keep=lambda ch: True, scale=1):
    """Writes the grid as an RGBA PNG. Returns False (and writes nothing) if no pixel is kept."""
    h, w = len(grid) * scale, len(grid[0]) * scale
    raw = bytearray()
    any_pixel = False
    for row in grid:
        line = bytearray([0])
        for ch in row:
            if ch == "." or not keep(ch):
                px = b"\x00\x00\x00\x00"
            else:
                rgba = PALETTE[ch]
                px = bytes.fromhex(rgba if len(rgba) == 8 else rgba + "ff")
                any_pixel = True
            line += px * scale
        raw += bytes(line) * scale
    if not any_pixel:
        return False

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))

    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
           + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
           + chunk(b"IEND", b""))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png)
    return True


def pilot_overlay(name, top, rows):
    g = blank(PILOT_W, PILOT_H)
    stamp(g, rows, 0, top)
    write_png(os.path.join(ROOT, name + ".png"), g)


def vehicle_layer(name, layer, frames):
    """Writes each frame of a vehicle layer as a tintable paint PNG and a fixed-colour lines PNG."""
    for i, g in enumerate(frames):
        base = os.path.join(ROOT, "vehicles", "%s_%s%d" % (name, layer, i))
        write_png(base + "_paint.png", g, keep=lambda ch: ch in PAINT_CHARS)
        write_png(base + "_lines.png", g, keep=lambda ch: ch not in PAINT_CHARS)


def canvas(w, h, *parts):
    g = blank(w, h)
    for rows, x, y in parts:
        stamp(g, rows, x, y)
    return g


# --- Main --------------------------------------------------------------------

def main():
    # Pilot
    for name, legs in [("pilot_idle", LEGS_STAND), ("pilot_walk", LEGS_STRIDE)]:
        pilot_overlay(name, 0, PILOT_HEAD_AND_BODY + legs)
    for name, rows in SUITS.items():
        pilot_overlay(name, SUIT_FIRST_ROW, rows)
    for name, (top, rows) in list(HATS.items()) + list(EXTRAS.items()):
        pilot_overlay(name, top, rows)

    # Tray icon: the pilot's head, 2x.
    head = canvas(16, 16, (PILOT_HEAD_AND_BODY[4:], 0, 0))
    write_png(os.path.join(ROOT, "tray_icon.png"), head, scale=2)

    # Car
    frames = []
    for wheel in WHEEL_FRAMES:
        frames.append(canvas(CAR_W, CAR_H, (CAR_BODY, 0, 0), (wheel, 3, 15), (wheel, 22, 15)))
    vehicle_layer("car", "front", frames)
    for name, rows in CAR_DECALS.items():
        write_png(os.path.join(ROOT, "vehicles", name + ".png"), canvas(CAR_W, CAR_H, (rows, 0, 0)))

    # Boat
    vehicle_layer("boat", "back", [canvas(BOAT_W, BOAT_H, (BOAT_SAIL, 0, 0))])
    vehicle_layer("boat", "front", [canvas(BOAT_W, BOAT_H, (BOAT_HULL, 0, 0))])

    # Plane
    frames = []
    for col, rows in PROP_FRAMES:
        g = canvas(PLANE_W, PLANE_H, (PLANE_BODY, 0, 0))
        for r in rows:
            g[r][col] = "g"
        frames.append(g)
    vehicle_layer("plane", "front", frames)

    # Spaceship: lights 1 and 2 blink alternately.
    frames = []
    for on, off in [("1", "2"), ("2", "1")]:
        rows = [r.replace(on, "l").replace(off, "r") for r in SHIP_BODY]
        frames.append(canvas(SHIP_W, SHIP_H, (rows, 0, 0)))
    vehicle_layer("spaceship", "front", frames)

    # Dragon: wings flap behind the pilot; the body is in front.
    vehicle_layer("dragon", "back", [canvas(DRAGON_W, DRAGON_H, (w, 0, 0)) for w in DRAGON_WINGS])
    vehicle_layer("dragon", "front", [canvas(DRAGON_W, DRAGON_H, (DRAGON_BODY, 0, 0), (DRAGON_HEAD, 30, 2))])

    # Magic carpet
    import math
    vehicle_layer("carpet", "front", [carpet_frame(i * 2 * math.pi / CARPET_FRAMES) for i in range(CARPET_FRAMES)])

    print("Wrote sprites to", os.path.normpath(ROOT))


if __name__ == "__main__":
    main()
