#!/usr/bin/env python3
"""Makes the pictures for the trip map's "Terrain" style: the land as seen
from above, its colour and its hills, under the map's roads and names.

    TERRAIN_CACHE=/somewhere python3 tools/make_terrain.py

writes art/terrain/<trip id>.jpg for each trip in scripts/route.gd (its map's
area and some way round it, in detail) and art/terrain/us.jpg (the whole
country, coarser, for zooming out past a trip's own picture), and
data/terrain.json with where each one goes: [west, east, north, south].
Beside each is <name>_snow.png, a smaller picture of where the mountains
are white in winter (--snow makes only those).

All are in plain longitude and latitude, as the map itself is, so the game
can draw them as they are. They're made from two public-domain sources:
- the colour of the land (forest, farmland, desert, snow and water) from
  Natural Earth's "Natural Earth I with Shaded Relief and Water", 1:50m
  (naturalearthdata.com), downloaded once into TERRAIN_CACHE;
- the shape of the land from the elevation tiles (Terrarium format) of the
  AWS Open Data Terrain Tiles, which come from SRTM, USGS NED, ETOPO1 and
  others (registry.opendata.aws/terrain-tiles), hill-shaded here. Tiles are
  kept in TERRAIN_CACHE, so running it again downloads nothing.
Needs numpy and Pillow.
"""

import http.client
import io
import json
import math
import os
import re
import sys
import time
import urllib.request
import zipfile
from concurrent.futures import ThreadPoolExecutor

import base64

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

Image.MAX_IMAGE_PIXELS = None
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
OUT = os.path.join(ROOT, "art", "terrain")
DATA = os.path.join(ROOT, "data", "terrain.json")
CACHE = os.environ.get("TERRAIN_CACHE", os.path.join(HERE, "terrain_cache"))

NE_URL = "https://naturalearth.s3.amazonaws.com/50m_raster/NE1_50M_SR_W.zip"
TILE_URL = "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{x}/{y}.png"

TRIP_SIZE = 4096  # px along the longer side of a trip's picture
MARGIN = 0.1  # how far round a trip's bounds its picture reaches, as a share of them
# A trip's picture reaches round it far enough for a map this much wider
# than it is tall, or this much taller than it is wide (in map units, where
# a degree of longitude is `lon_scale` of a degree of latitude).
WIDEST = 2.4
TALLEST = 1.4
US = [-130.0, -60.0, 55.0, 20.0]
US_PER_DEGREE = 24
MAX_TILE_ZOOM = 10
EXAGGERATE = 2.2  # hills drawn this many times steeper than they are, to read from above


def trips():
    """[(id, [west, east, north, south], lon_scale), ...] from scripts/route.gd."""
    text = open(os.path.join(ROOT, "scripts", "route.gd")).read()
    found = []
    for m in re.finditer(r'\{id = "(\w+)", name = "[^"]*",[^{}]*?bounds = \[([-\d., ]+)\], lon_scale = ([\d.]+)', text):
        found.append((m.group(1), [float(v) for v in m.group(2).split(",")], float(m.group(3))))
    return found


def natural_earth():
    """The Natural Earth picture of the world, as a numpy array (5400 x 10800 x 3)."""
    path = os.path.join(CACHE, "NE1_50M_SR_W.tif")
    if not os.path.exists(path):
        os.makedirs(CACHE, exist_ok=True)
        print("downloading Natural Earth...")
        data = urllib.request.urlopen(NE_URL).read()
        with zipfile.ZipFile(io.BytesIO(data)) as z:
            name = [n for n in z.namelist() if n.endswith(".tif")][0]
            with open(path, "wb") as f:
                f.write(z.read(name))
    return np.asarray(Image.open(path).convert("RGB"), np.float32) / 255.0


def tile(z, x, y):
    """Heights in metres of one 256x256 elevation tile."""
    path = os.path.join(CACHE, "terrarium", str(z), str(x), "%d.png" % y)
    if not os.path.exists(path):
        os.makedirs(os.path.dirname(path), exist_ok=True)
        for attempt in range(5):
            try:
                data = urllib.request.urlopen(TILE_URL.format(z=z, x=x, y=y), timeout=60).read()
                break
            except (OSError, http.client.HTTPException):
                if attempt == 4:
                    raise
                time.sleep(2 ** attempt)
        with open(path + ".part", "wb") as f:
            f.write(data)
        os.replace(path + ".part", path)
    rgb = np.asarray(Image.open(path).convert("RGB"), np.float32)
    return rgb[..., 0] * 256.0 + rgb[..., 1] + rgb[..., 2] / 256.0 - 32768.0


def merc_x(lon, z):
    return (lon + 180.0) / 360.0 * 256 * 2 ** z


def merc_y(lat, z):
    lat = np.radians(np.clip(lat, -85.0, 85.0))
    return (1.0 - np.log(np.tan(lat) + 1.0 / np.cos(lat)) / math.pi) / 2.0 * 256 * 2 ** z


def heights(box, w, h):
    """Heights for a w x h picture of `box`, from the elevation tiles at about its detail."""
    west, east, north, south = box
    per_degree = w / (east - west)
    z = min(MAX_TILE_ZOOM, max(1, math.ceil(math.log2(per_degree * 360.0 / 256.0))))
    x0, x1 = int(merc_x(west, z) // 256), int(merc_x(east, z) // 256)
    y0, y1 = int(merc_y(north, z) // 256), int(merc_y(south, z) // 256)
    wanted = [(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)]
    print("  %d elevation tiles at zoom %d" % (len(wanted), z))
    with ThreadPoolExecutor(16) as pool:
        tiles = dict(zip(wanted, pool.map(lambda xy: tile(z, *xy), wanted)))
    mosaic = np.zeros(((y1 - y0 + 1) * 256, (x1 - x0 + 1) * 256), np.float32)
    for (x, y), t in tiles.items():
        mosaic[(y - y0) * 256:(y - y0 + 1) * 256, (x - x0) * 256:(x - x0 + 1) * 256] = t
    lons = west + (np.arange(w) + 0.5) / w * (east - west)
    lats = north - (np.arange(h) + 0.5) / h * (north - south)
    px = merc_x(lons, z) - x0 * 256
    py = merc_y(lats, z) - y0 * 256
    return _bilinear(mosaic, py[:, None] + 0 * px[None, :], px[None, :] + 0 * py[:, None])


def _bilinear(image, y, x):
    y = np.clip(y - 0.5, 0, image.shape[0] - 1.001)
    x = np.clip(x - 0.5, 0, image.shape[1] - 1.001)
    y0, x0 = y.astype(int), x.astype(int)
    fy, fx = y - y0, x - x0
    if image.ndim == 3:
        fy, fx = fy[..., None], fx[..., None]
    return (image[y0, x0] * (1 - fy) * (1 - fx) + image[y0, x0 + 1] * (1 - fy) * fx
            + image[y0 + 1, x0] * fy * (1 - fx) + image[y0 + 1, x0 + 1] * fy * fx)


def colours(world, box, w, h):
    """The Natural Earth colours for a w x h picture of `box`."""
    west, east, north, south = box
    per = world.shape[1] / 360.0
    lons = west + (np.arange(w) + 0.5) / w * (east - west)
    lats = north - (np.arange(h) + 0.5) / h * (north - south)
    x = (lons + 180.0) * per
    y = (90.0 - lats) * per
    return _bilinear(world, y[:, None] + 0 * x[None, :], x[None, :] + 0 * y[:, None])


def hillshade(z, box, w, h):
    """Light from the north-west, 0 (shadow) to about 1.2 (facing the light)."""
    west, east, north, south = box
    lats = north - (np.arange(h) + 0.5) / h * (north - south)
    metres_x = (east - west) / w * 111320.0 * np.cos(np.radians(lats))[:, None]
    metres_y = (north - south) / h * 110540.0
    dzdx = np.gradient(z, axis=1) / metres_x * EXAGGERATE
    dzdy = np.gradient(z, axis=0) / metres_y * EXAGGERATE
    azimuth, altitude = math.radians(315.0), math.radians(45.0)
    slope = np.arctan(np.hypot(dzdx, dzdy))
    aspect = np.arctan2(-dzdx, dzdy)
    shade = np.sin(altitude) * np.cos(slope) + np.cos(altitude) * np.sin(slope) * np.cos(azimuth - aspect)
    return np.clip(shade / math.sin(altitude), 0.0, 1.4)


WATER = np.array([0.66, 0.80, 0.86], np.float32)
WATER_DEEP = np.array([0.52, 0.70, 0.80], np.float32)


def lakes(box, w, h):
    """Where the big lakes are, from data/map_shapes.json (the outlines the
    map draws): a boolean array. The lakes stand above sea level, so the
    heights alone don't find them, and Natural Earth's 1:50m picture shows
    even the Great Lakes as land."""
    shapes = json.load(open(os.path.join(ROOT, "data", "map_shapes.json")))
    west, east, north, south = box
    mask = Image.new("L", (w, h), 0)
    draw = ImageDraw.Draw(mask)
    for lake in shapes["lakes"]:
        pts = np.frombuffer(base64.b64decode(lake["points"]), np.float32).reshape(-1, 2)
        if pts[:, 0].max() < west or pts[:, 0].min() > east or pts[:, 1].max() < south or pts[:, 1].min() > north:
            continue
        xs = (pts[:, 0] - west) / (east - west) * w
        ys = (north - pts[:, 1]) / (north - south) * h
        draw.polygon(list(zip(xs.tolist(), ys.tolist())), fill=255)
    return np.asarray(mask) > 127


def picture(world, box, w, h):
    rgb = colours(world, box, w, h)
    z = heights(box, w, h)
    # Natural Earth's water is blue-grey; with the heights, find the coast
    # more sharply than its 1:50m picture shows.
    ne_water = (rgb[..., 2] > rgb[..., 0] + 0.04) & (rgb[..., 2] > rgb[..., 1] - 0.02)
    near_water = np.asarray(Image.fromarray((ne_water * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(9))) > 0
    water = (z <= 0.5) & near_water | (z < -20) | lakes(box, w, h)
    land = ~water
    # The land: Natural Earth's colours, lightened a little like a road
    # atlas, brighter on slopes facing the light and darker on the far side.
    base = rgb * 0.92 + 0.07
    # Snow on the highest peaks.
    snow = np.clip((z - 3500.0) / 700.0, 0.0, 1.0)[..., None]
    base = base * (1 - snow * 0.7) + np.array([0.96, 0.96, 0.98], np.float32) * snow * 0.7
    shade = hillshade(np.where(land, z, 0.0), box, w, h)[..., None]
    lit = base * (0.55 + 0.45 * shade)
    # The sea a little deeper blue away from the shore (blurred, as the
    # sea-floor data is patchy in places).
    depth = np.clip(-z / 1500.0, 0.0, 1.0)
    depth = np.asarray(Image.fromarray((depth * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(w / 150)),
                       np.float32)[..., None] / 255.0
    sea = WATER * (1 - depth) + WATER_DEEP * depth
    out = np.where(land[..., None], lit, sea)
    return Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))


SNOW_SCALE = 4  # the winter snow pictures are this many times smaller
# The snow line in deep winter, in metres: high in the south, low in the
# north (about 2,300 m in Colorado, 1,000 m on Mount Rainier), and lower in
# the colder east (about 450 m in the White Mountains).
SNOW_LINE_AT_35 = 3000.0
SNOW_LINE_FALL = 160.0  # metres lower each degree north of 35°
SNOW_LINE_EAST = 38.0  # metres lower each degree east of 100° W (up to 30°)
SNOW_DEPTH = 700.0  # metres above the line to full white


def snow(box, w, h):
    """Where the mountains are white in deep winter: a white picture whose
    alpha is how snowy each place is (the game fades it in over the winter)."""
    sw, sh = max(1, w // SNOW_SCALE), max(1, h // SNOW_SCALE)
    z = heights(box, sw, sh)
    west, east, north, south = box
    lats = north - (np.arange(sh) + 0.5) / sh * (north - south)
    lons = west + (np.arange(sw) + 0.5) / sw * (east - west)
    line = (SNOW_LINE_AT_35 - (lats[:, None] - 35.0) * SNOW_LINE_FALL
            - np.clip(lons[None, :] + 100.0, 0.0, 30.0) * SNOW_LINE_EAST)
    line = np.clip(line, 300.0, 3600.0)
    cover = np.clip((z - line) / SNOW_DEPTH, 0.0, 1.0)
    cover = np.where(z > 0.5, cover, 0.0) ** 0.8
    alpha = Image.fromarray((cover * 230).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
    white = Image.new("L", (sw, sh), 255)
    return Image.merge("LA", (white, alpha))


def main():
    snow_only = "--snow" in sys.argv
    if snow_only:
        sys.argv.remove("--snow")
    world = None if snow_only else natural_earth()
    os.makedirs(OUT, exist_ok=True)
    places = {}
    only = sys.argv[1:]
    jobs = [("us", US, US_PER_DEGREE)]
    for trip_id, (west, east, north, south), lon_scale in trips():
        wide, tall = (east - west) * lon_scale, north - south
        wide, tall = max(wide, tall * WIDEST), max(tall, wide / TALLEST)
        wide, tall = wide * (1 + 2 * MARGIN) / lon_scale, tall * (1 + 2 * MARGIN)
        mid_x, mid_y = (west + east) / 2, (north + south) / 2
        box = [round(mid_x - wide / 2, 3), round(mid_x + wide / 2, 3), round(mid_y + tall / 2, 3), round(mid_y - tall / 2, 3)]
        jobs.append((trip_id, box, TRIP_SIZE / max(box[1] - box[0], box[2] - box[3])))
    if os.path.exists(DATA):
        places = json.load(open(DATA))
    for name, box, per_degree in jobs:
        if only and name not in only:
            continue
        w = int(round((box[1] - box[0]) * per_degree))
        h = int(round((box[2] - box[3]) * per_degree))
        print("%s: %d x %d" % (name, w, h))
        if not snow_only:
            picture(world, box, w, h).save(os.path.join(OUT, name + ".jpg"), quality=82, optimize=True)
        snow(box, w, h).save(os.path.join(OUT, name + "_snow.png"), optimize=True)
        places[name] = box
    with open(DATA, "w") as f:
        json.dump(places, f, indent=1)
        f.write("\n")
    print("wrote", len(places), "pictures to", os.path.normpath(OUT))


if __name__ == "__main__":
    main()
