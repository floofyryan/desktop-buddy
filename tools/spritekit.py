"""A tiny toolkit for painting shaded pixel art from shapes.

Each sprite is built from parts: a shape (ellipse, rounded rectangle,
polygon...) filled with a colour ramp. A part is shaded as if it were a
soft, rounded object lit from the top left, then given an outline in the
darkest colour of its ramp. Later parts are painted over earlier ones.

Outlines are "selective": the darkest colour only goes round the outside of
the sprite on its shadowed side. Where a part sits on another part, or its
edge faces the light, the outline is a step lighter, so shapes read as
solid objects instead of cut-out stickers. `texture` adds clumpy noise to
the shading, for leaves, wood, rock and straw.

A sprite has two layers, matching what the game loads:
  lines  ordinary colours, drawn as they are
  paint  greys that the game recolours with the equipped paint job
         (see scripts/paint.gdshader)

Ramps have five colours, darkest first: outline, shadow, base, light, highlight.
"""

import os
import struct
import zlib

import numpy as np
from PIL import Image, ImageDraw

# Light comes from the top left and slightly towards the viewer.
LIGHT = np.array([-0.5, -0.72, 0.55])
LIGHT = LIGHT / np.linalg.norm(LIGHT)
# Brightness thresholds between shadow / base / light / highlight.
THRESHOLDS = (0.30, 0.74, 0.93)

# The paint layer's greys. The paint shader maps these evenly spaced values
# onto a ramp built from the paint colour.
PAINT_GREYS = [92, 128, 164, 201, 237]
PAINT = ["%02x%02x%02x" % (g, g, g) for g in PAINT_GREYS]


def rgba(color):
    """'rrggbb' or 'rrggbbaa' -> (r, g, b, a)."""
    color = color.lstrip("#")
    if len(color) == 6:
        color += "ff"
    return tuple(int(color[i:i + 2], 16) for i in range(0, 8, 2))


# --- Masks ---------------------------------------------------------------------

class Shapes:
    """Makes boolean masks the size of one canvas. Coordinates are pixel edges:
    a pixel's centre is at (x + 0.5, y + 0.5)."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.ys, self.xs = np.mgrid[0:h, 0:w] + 0.5

    def empty(self):
        return np.zeros((self.h, self.w), bool)

    def ellipse(self, cx, cy, rx, ry):
        return ((self.xs - cx) / rx) ** 2 + ((self.ys - cy) / ry) ** 2 <= 1.0

    def circle(self, cx, cy, r):
        return self.ellipse(cx, cy, r, r)

    def rect(self, x0, y0, x1, y1, r=0.0):
        """Rectangle from (x0, y0) to (x1, y1), with corners rounded by r."""
        x = np.clip(self.xs, x0 + r, x1 - r)
        y = np.clip(self.ys, y0 + r, y1 - r)
        inside = (self.xs >= x0) & (self.xs <= x1) & (self.ys >= y0) & (self.ys <= y1)
        if r <= 0:
            return inside
        return inside & ((self.xs - x) ** 2 + (self.ys - y) ** 2 <= r * r)

    def poly(self, points):
        img = Image.new("L", (self.w, self.h), 0)
        ImageDraw.Draw(img).polygon([(float(x), float(y)) for x, y in points], fill=255)
        return np.array(img) > 0

    def line(self, points, width=1.0):
        img = Image.new("L", (self.w, self.h), 0)
        ImageDraw.Draw(img).line([(float(x), float(y)) for x, y in points], fill=255, width=max(1, int(round(width))))
        return np.array(img) > 0

    def below(self, y):
        return self.ys >= y

    def above(self, y):
        return self.ys < y

    def left_of(self, x):
        return self.xs < x

    def right_of(self, x):
        return self.xs >= x

    def halfplane(self, x0, y0, x1, y1):
        """Pixels to the right of the line from (x0, y0) to (x1, y1)."""
        return (x1 - x0) * (self.ys - y0) - (y1 - y0) * (self.xs - x0) > 0


# --- Shading -------------------------------------------------------------------

def distance_inside(mask, axes="xy"):
    """Distance from each pixel in `mask` to the nearest pixel outside it."""
    h, w = mask.shape
    big = 1e6
    d = np.where(mask, big, 0.0)
    steps = []
    if "x" in axes:
        steps += [(0, 1, 1.0), (0, -1, 1.0)]
    if "y" in axes:
        steps += [(1, 0, 1.0), (-1, 0, 1.0)]
    if axes == "xy":
        steps += [(1, 1, 1.414), (1, -1, 1.414), (-1, 1, 1.414), (-1, -1, 1.414)]
    padded = np.zeros((h + 2, w + 2))
    for _ in range(max(h, w)):
        padded[1:-1, 1:-1] = d
        new = d.copy()
        for dy, dx, cost in steps:
            new = np.minimum(new, padded[1 + dy:h + 1 + dy, 1 + dx:w + 1 + dx] + cost)
        new = np.where(mask, new, 0.0)
        if np.array_equal(new, d):
            break
        d = new
    return d


def noise(w, h, clump=2.0, seed=0):
    """Smooth random values in -0.5..0.5, in blobs about `clump` pixels wide.
    The same seed always gives the same pattern."""
    rng = np.random.RandomState(seed)
    gw, gh = int(w / clump) + 2, int(h / clump) + 2
    grid = Image.fromarray((rng.rand(gh, gw) * 255).astype(np.uint8))
    big = grid.resize((int(gw * clump) + 1, int(gh * clump) + 1), Image.BILINEAR)
    return np.array(big, float)[:h, :w] / 255.0 - 0.5


def light_levels(mask, mode="dome", radius=None, bias=0.0, light=LIGHT, extra=None):
    """Ramp index (1 = shadow .. 4 = highlight) for each pixel of a shaded shape.

    mode: dome (round like a pillow), hcyl (a horizontal tube: lit on top),
    vcyl (a vertical tube: lit on the left), flat (base colour only).
    radius: how far in from the edge the shape stops curving (default: fully round).
    bias: added to the brightness; positive is lighter.
    extra: an array added to the brightness (e.g. noise for texture).
    """
    levels = np.zeros(mask.shape, int)
    if not mask.any():
        return levels
    if mode == "flat" and extra is None:
        levels[mask] = 2
        return levels
    if mode == "flat":
        brightness = np.full(mask.shape, (THRESHOLDS[0] + THRESHOLDS[1]) / 2) + bias
    else:
        axes = {"dome": "xy", "hcyl": "y", "vcyl": "x"}[mode]
        d = distance_inside(mask, axes)
        r = radius if radius else max(d.max(), 1.0)
        height = np.sqrt(np.clip(d / r, 0.0, 1.0)) * r
        gy, gx = np.gradient(height)
        n = np.stack([-gx, -gy, np.ones_like(height)], axis=-1)
        n /= np.linalg.norm(n, axis=-1, keepdims=True)
        brightness = n @ light + bias
    if extra is not None:
        brightness = brightness + extra
    t0, t1, t2 = THRESHOLDS
    levels[mask] = 2
    levels[mask & (brightness < t0)] = 1
    levels[mask & (brightness >= t1)] = 3
    levels[mask & (brightness >= t2)] = 4
    return levels


def edge(mask, against=None):
    """Pixels of `mask` next to a pixel outside it (4-neighbours). With `against`,
    only edges that face a pixel in `against` count."""
    h, w = mask.shape
    p = np.pad(mask, 1, constant_values=False)
    outside = [~p[0:h, 1:w + 1], ~p[2:h + 2, 1:w + 1], ~p[1:h + 1, 0:w], ~p[1:h + 1, 2:w + 2]]
    if against is not None:
        a = np.pad(against, 1, constant_values=False)
        neigh = [a[0:h, 1:w + 1], a[2:h + 2, 1:w + 1], a[1:h + 1, 0:w], a[1:h + 1, 2:w + 2]]
        outside = [o & n for o, n in zip(outside, neigh)]
    return mask & (outside[0] | outside[1] | outside[2] | outside[3])


# --- Sprites -------------------------------------------------------------------

class Sprite:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.s = Shapes(w, h)
        self.lines = np.zeros((h, w, 4), np.uint8)
        self.paint = np.zeros((h, w, 4), np.uint8)

    @property
    def filled(self):
        return (self.lines[..., 3] > 0) | (self.paint[..., 3] > 0)

    def put(self, mask, color, paint=False, alpha=None):
        """Sets every pixel in mask to one colour."""
        c = np.array(rgba(color), float)
        if alpha is not None:
            c[3] = alpha * 255
        target, other = (self.paint, self.lines) if paint else (self.lines, self.paint)
        if c[3] >= 255:
            target[mask] = c.astype(np.uint8)
            other[mask] = 0
            return
        # Translucent: blend over what's in this layer.
        a = c[3] / 255.0
        dst = target[mask].astype(float)
        out_a = a + dst[:, 3:4] / 255.0 * (1 - a)
        rgb = (c[:3] * a + dst[:, :3] * (dst[:, 3:4] / 255.0) * (1 - a)) / np.maximum(out_a, 1e-6)
        target[mask] = np.concatenate([rgb, out_a * 255], axis=1).clip(0, 255).astype(np.uint8)

    def fill(self, mask, ramp, mode="dome", outline=True, radius=None, bias=0.0, paint=None,
             outline_against=None, light=LIGHT, texture=0.0, clump=2.0, seed=None, selout=True):
        """Paints a shaded part. ramp is a list of five colours, darkest first,
        or "paint" for the recolourable paint layer. texture (0..1) roughens
        the shading in blobs `clump` pixels wide."""
        if isinstance(ramp, str):
            ramp = RAMPS[ramp]
        if paint is None:
            paint = ramp is RAMPS["paint"]
        extra = None
        if texture:
            if seed is None:
                seed = int(mask.sum() * 7 + np.argmax(mask)) % (2 ** 31)
            extra = noise(self.w, self.h, clump, seed) * texture
        levels = light_levels(mask, mode, radius, bias, light, extra)
        if outline:
            outline_px = edge(mask, outline_against)
            levels[outline_px] = 0
            if selout:
                levels[self._soft_edges(mask, outline_px)] = 1
        for i, color in enumerate(ramp):
            sel = mask & (levels == i)
            if sel.any():
                self.put(sel, color, paint)
        return mask

    def _soft_edges(self, mask, outline_px):
        """Outline pixels that get the lighter outline colour: those that only
        touch parts already drawn (inner lines), and those that only face
        up or left, towards the light."""
        h, w = mask.shape
        opaque = (self.lines[..., 3] == 255) | (self.paint[..., 3] == 255)
        filled = np.pad(opaque, 1, constant_values=False)
        m = np.pad(mask, 1, constant_values=False)
        up, down = (slice(0, h), slice(1, w + 1)), (slice(2, h + 2), slice(1, w + 1))
        left, right = (slice(1, h + 1), slice(0, w)), (slice(1, h + 1), slice(2, w + 2))
        open_ = {k: ~m[v] for k, v in (("u", up), ("d", down), ("l", left), ("r", right))}
        to_air = {k: ~m[v] & ~filled[v] for k, v in (("u", up), ("d", down), ("l", left), ("r", right))}
        inner = ~(to_air["u"] | to_air["d"] | to_air["l"] | to_air["r"])
        lit = (open_["u"] | open_["l"]) & ~(open_["d"] | open_["r"])
        return outline_px & (inner | lit)

    def px(self, points, color, paint=False):
        """Sets single pixels: points is a list of (x, y)."""
        mask = self.s.empty()
        for x, y in points:
            if 0 <= x < self.w and 0 <= y < self.h:
                mask[int(y), int(x)] = True
        self.put(mask, color, paint)

    def erase(self, mask):
        self.lines[mask] = 0
        self.paint[mask] = 0

    def outline_outside(self, color, mask=None):
        """Adds a 1px outline around everything drawn so far (or around mask)."""
        filled = self.filled if mask is None else mask
        h, w = filled.shape
        p = np.pad(filled, 1, constant_values=False)
        near = p[0:h, 1:w + 1] | p[2:h + 2, 1:w + 1] | p[1:h + 1, 0:w] | p[1:h + 1, 2:w + 2]
        self.put(near & ~self.filled, color)

    def shift(self, dx, dy, mask=None):
        """Moves pixels (all, or those in mask) by dx, dy."""
        for layer in (self.lines, self.paint):
            src = layer.copy()
            if mask is not None:
                layer[mask] = 0
                src[~mask] = 0
            else:
                layer[:] = 0
            moved = np.roll(np.roll(src, dy, axis=0), dx, axis=1)
            sel = moved[..., 3] > 0
            layer[sel] = moved[sel]

    def paste(self, other, x=0, y=0):
        """Draws another sprite on top of this one at (x, y)."""
        for dst, src in ((self.lines, other.lines), (self.paint, other.paint)):
            for sy in range(other.h):
                ty = sy + y
                if not 0 <= ty < self.h:
                    continue
                for sx in range(other.w):
                    tx = sx + x
                    if not 0 <= tx < self.w or src[sy, sx, 3] == 0:
                        continue
                    if src[sy, sx, 3] == 255:
                        self.lines[ty, tx] = 0
                        self.paint[ty, tx] = 0
                    dst[ty, tx] = src[sy, sx]

    def copy(self):
        c = Sprite(self.w, self.h)
        c.lines = self.lines.copy()
        c.paint = self.paint.copy()
        return c

    def save(self, base):
        """Writes <base>_lines.png and <base>_paint.png. An empty layer's file is
        deleted instead, so the game doesn't load an old one."""
        for name, pixels in (("lines", self.lines), ("paint", self.paint)):
            path = "%s_%s.png" % (base, name)
            if pixels[..., 3].any():
                write_png(path, pixels)
            elif os.path.exists(path):
                os.remove(path)
                if os.path.exists(path + ".import"):
                    os.remove(path + ".import")

    def save_flat(self, path):
        """Writes both layers as one image (for sprites without paint)."""
        out = self.paint.copy()
        sel = self.lines[..., 3] > 0
        out[sel] = self.lines[sel]
        write_png(path, out)


def write_png(path, pixels):
    """Writes an RGBA array as a PNG (byte-identical across runs, so re-running
    the generator doesn't create noise in git)."""
    h, w = pixels.shape[:2]
    raw = b"".join(b"\x00" + pixels[y].astype(np.uint8).tobytes() for y in range(h))

    def chunk(tag, data):
        c = tag + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


# --- Palette ---------------------------------------------------------------------
# Cosy, slightly hue-shifted ramps: shadows lean purple, highlights lean warm.

RAMPS = {
    "paint": PAINT,
    "skin": ["7a3b3f", "d98a73", "f6b994", "ffd5b3", "ffe8d2"],
    "hair": ["3a1e2c", "6b3530", "8f4d34", "b56c43", "d48f5c"],
    "blue": ["1f2350", "2f4196", "4466cc", "6890e6", "a3c2f7"],
    "navy": ["191a33", "262b57", "353f7d", "4a5799", "6575b5"],
    "white": ["4b4767", "aaa8c8", "d9d9eb", "f3f1fa", "ffffff"],
    "red": ["4b1431", "9c2640", "d6404c", "f06a5d", "ffa08a"],
    "orange": ["5a2129", "b8502a", "ec8233", "f9a64b", "ffd08a"],
    "gold": ["5b2f22", "b06a24", "e5a530", "f7cf4a", "fff2a6"],
    "green": ["1e3a35", "2e7349", "4ba65a", "79cf6c", "b5ec98"],
    "leaf": ["1e3a35", "2b6045", "3f8a4c", "62ad59", "92d27a"],
    "purple": ["2a1840", "553078", "7d48a8", "a06ccc", "cba3ec"],
    "pink": ["5a1e43", "b0476f", "e8739a", "f7a0bd", "ffd0e0"],
    "black": ["0f0d1a", "1f1c30", "2e2a45", "433e5e", "605a80"],
    "steel": ["2a2940", "626380", "9496b0", "c1c4d8", "eef0fa"],
    "wood": ["3a1f22", "6e3a2c", "9a5636", "bf7a47", "d99d62"],
    "cream": ["6b4a3a", "c9a27e", "ecd2a8", "f7e6c4", "fff6e3"],
    "brown": ["2e1a1e", "5a2f26", "7d4630", "a3623f", "c4845a"],
    "cyan": ["1d3a5c", "3a7fb0", "6cc0e6", "9fe2f7", "e0fbff"],
    "glass": ["2a4e74cc", "7fc8ecb0", "a8e4f8a0", "d0f4ffb0", "ffffffe0"],
    "rubber": ["0f0d1a", "1f1c2e", "2d2a40", "3d3956", "54506f"],
    "sage": ["2f3a33", "56664f", "7d8a6e", "a3ad8e", "c9cfb0"],
    "rust": ["4a1a1f", "8c3328", "b8502f", "d9774a", "f2a676"],
    "tan": ["4a2e1e", "9a6a40", "c4955e", "e0b97f", "f4dcaa"],
}

OUTLINE = "2a1d36"
EYE = "2a1d36"
BLUSH = "f28b8b"
WHITE = "ffffff"
