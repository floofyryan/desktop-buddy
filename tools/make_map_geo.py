"""Builds data/map_shapes.json (read by scripts/map_shapes.gd), the trip map's
state outlines, coast, lakes
and rivers, from Natural Earth's public-domain map data
(https://www.naturalearthdata.com, via github.com/nvkelso/natural-earth-vector).

Usage: python3 tools/make_map_geo.py [folder with the .geojson files]
Without a folder the files are downloaded. The shapes are cut to the area
around the trips and simplified to about a kilometre, fine enough for the big
map zoomed all the way in.
"""

import base64
import json
import math
import os
import struct
import sys
import urllib.request

SOURCE = "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/"
FILES = {
    "states": "ne_50m_admin_1_states_provinces_lakes.geojson",
    "coast": "ne_50m_coastline.geojson",
    "land": "ne_50m_land.geojson",
    "lakes": "ne_10m_lakes.geojson",
    "rivers": "ne_10m_rivers_lake_centerlines.geojson",
    "towns": "ne_10m_populated_places_simple.geojson",
    "roads": "ne_10m_roads.geojson",
    "parks": "ne_10m_parks_and_protected_lands_area.geojson",
    "peaks": "ne_10m_geography_regions_elevation_points.geojson",
    "land10": "ne_10m_land.geojson",
    "coast10": "ne_10m_coastline.geojson",
    "states10": "ne_10m_admin_1_states_provinces_lakes.geojson",
    "rivers_eu": "ne_10m_rivers_europe.geojson",
}
# Expressways in the data that aren't interstates (they're US or state routes).
NOT_INTERSTATES = {"1", "99", "101"}
# Kinds of park and how they're written on the map, and the shorthand some
# names already carry, which is taken off.
PARK_KINDS = {
    "National Park": "N.P.", "National Park and Preserve": "N.P.", "National Monument": "N.M.",
    "National Monument and Preserve": "N.M.", "National Preserve": "Preserve", "National Recreation Area": "N.R.A.",
}
PARK_SHORTHAND = [" NM & PRES", " N PRES", " NRA", " NM"]
OUT = os.path.join(os.path.dirname(__file__), "..", "data", "map_shapes.json")

# Everything the map could show, with room to spare: [west, south, east, north].
BOX = (-161.0, 18.5, -64.0, 67.0)
ROUTE_STATES = {"California", "Arizona", "New Mexico", "Texas", "Oklahoma", "Kansas", "Missouri", "Illinois"}
# Rivers worth drawing, and how much: 2 the big ones, 1 the rest.
RIVERS = {
    "Mississippi": 2, "Missouri": 2, "Rio Grande": 1.5, "Colorado": 1.5, "Arkansas": 1.5, "Ohio": 1.5,
    "Canadian": 1, "Red": 1, "Prairie Dog Town Fork Red": 1, "Pecos": 1, "Gila": 1, "Green": 1, "San Juan": 1,
    "Illinois": 1, "Kansas": 1, "Platte": 1, "South Platte": 1, "North Platte": 1, "Republican": 1,
    "Osage": 1, "Brazos": 1, "Double Mountain Fork Brazos": 1, "Little Colorado": 1, "Wabash": 1,
    "Des Moines": 1, "Snake": 1, "Sacramento": 1, "San Joaquin": 1, "Tennessee": 1, "White": 1,
    "Humboldt": 1, "Grand": 1, "Kaskaskia": 1, "Cumberland": 1, "Trinity": 1,
    "Hudson": 1, "Connecticut": 1, "Mohawk": 1, "Yellowstone": 1.5, "Bighorn": 1, "Clark Fork": 1, "Powder": 1,
    "Cheyenne": 1, "James": 1, "St. Lawrence": 1.5, "Red River of the North": 1,
    # Up the Alaska Highway.
    "Yukon": 2, "Tanana": 1.5, "Liard": 1.5, "Peace": 1.5, "Teslin": 1, "Muskwa": 1, "Fort Nelson": 1, "Chena": 1,
}
TOLERANCE = 0.012  # degrees

# Southern Germany and round it, for the Romantic Road: [west, south, east,
# north]. Its states and provinces come from the 1:10m data (the 1:50m data
# has none for Europe), named in English; its rivers by their English names.
EUROPE = (5.5, 45.5, 16.0, 55.2)
EUROPE_COUNTRIES = ("DEU", "AUT", "CHE")
EUROPE_RIVERS = {"Donau": ("Danube", 2), "Rhein": ("Rhine", 2), "Rhine": ("Rhine", 2), "Main": ("Main", 1.5),
                 "Inn": ("Inn", 1.5), "Neckar": ("Neckar", 1), "Isar": ("Isar", 1), "Regnitz": ("Regnitz", 1)}


def load(folder, key):
    name = FILES[key]
    if folder:
        with open(os.path.join(folder, name)) as f:
            return json.load(f)
    with urllib.request.urlopen(SOURCE + name) as response:
        return json.load(response)


def simplify(points, tolerance):
    """Douglas-Peucker."""
    if len(points) < 3:
        return points
    keep = [False] * len(points)
    keep[0] = keep[-1] = True
    stack = [(0, len(points) - 1)]
    while stack:
        a, b = stack.pop()
        (ax, ay), (bx, by) = points[a], points[b]
        dx, dy = bx - ax, by - ay
        length = (dx * dx + dy * dy) ** 0.5
        far, index = 0.0, -1
        for i in range(a + 1, b):
            px, py = points[i]
            if length == 0:
                d = ((px - ax) ** 2 + (py - ay) ** 2) ** 0.5
            else:
                d = abs(dy * px - dx * py + bx * ay - by * ax) / length
            if d > far:
                far, index = d, i
        if far > tolerance:
            keep[index] = True
            stack += [(a, index), (index, b)]
    return [p for p, k in zip(points, keep) if k]


def clip_polygon(ring, box=BOX):
    """Cuts a ring to a box, BOX unless another is given (Sutherland-Hodgman)."""
    west, south, east, north = box
    edges = [
        (lambda p: p[0] >= west, lambda p, q: (west, p[1] + (q[1] - p[1]) * (west - p[0]) / (q[0] - p[0]))),
        (lambda p: p[0] <= east, lambda p, q: (east, p[1] + (q[1] - p[1]) * (east - p[0]) / (q[0] - p[0]))),
        (lambda p: p[1] >= south, lambda p, q: (p[0] + (q[0] - p[0]) * (south - p[1]) / (q[1] - p[1]), south)),
        (lambda p: p[1] <= north, lambda p, q: (p[0] + (q[0] - p[0]) * (north - p[1]) / (q[1] - p[1]), north)),
    ]
    points = ring
    for inside, cross in edges:
        if not points:
            break
        out = []
        for i, p in enumerate(points):
            q = points[i - 1]
            if inside(p):
                if not inside(q):
                    out.append(cross(q, p))
                out.append(p)
            elif inside(q):
                out.append(cross(q, p))
        points = out
    return points


def clip_line(line, box=BOX):
    """Splits a line into the runs that are inside a box (BOX unless another is given)."""
    west, south, east, north = box
    runs, run = [], []
    for p in line:
        if west <= p[0] <= east and south <= p[1] <= north:
            run.append(p)
        elif run:
            runs.append(run)
            run = []
    if run:
        runs.append(run)
    return [r for r in runs if len(r) >= 2]


def in_box(p, box):
    west, south, east, north = box
    return west <= p[0] <= east and south <= p[1] <= north


def rings(geometry):
    if geometry["type"] == "Polygon":
        return [geometry["coordinates"][0]]
    return [polygon[0] for polygon in geometry["coordinates"]]


def lines(geometry):
    if geometry["type"] == "LineString":
        return [geometry["coordinates"]]
    return geometry["coordinates"]


def area(ring):
    return abs(sum(ring[i - 1][0] * p[1] - p[0] * ring[i - 1][1] for i, p in enumerate(ring))) / 2.0


def tidy(points, digits=2):
    out = []
    for x, y in points:
        p = [round(x, digits), round(y, digits)]
        if not out or out[-1] != p:
            out.append(p)
    return out


def gd(value):
    """GDScript for a list of points, numbers or nested lists."""
    if isinstance(value, list):
        return "[" + ", ".join(gd(v) for v in value) + "]"
    if isinstance(value, float):
        return ("%.2f" % value).rstrip("0").rstrip(".") if value != int(value) else "%.1f" % value
    return str(value)


def pts(points, indent="\t\t\t"):
    """A line or ring of [lon, lat] points as a flat PackedFloat32Array
    (lon, lat, lon, lat, ...): far smaller in memory than an array of pairs."""
    flat = [gd(float(v)) for p in points for v in p]
    out, line = [], "PackedFloat32Array(["
    for i, v in enumerate(flat):
        chunk = v + (", " if i < len(flat) - 1 else "")
        if len(line) + len(chunk) > 110 and line.strip():
            out.append(line.rstrip())
            line = indent
        line += chunk
    out.append(line + "])")
    return "\n".join(out)


def wrap(text, indent="\t\t\t"):
    """Breaks a long line of points after commas, about 110 characters wide."""
    out, line = [], ""
    for piece in text.split("], "):
        chunk = piece + ("], " if not piece.endswith("]]") else "")
        if len(line) + len(chunk) > 110 and line:
            out.append(line.rstrip())
            line = indent
        line += chunk
    out.append(line.rstrip(", "))
    return "\n".join(out)


def colour(states):
    """Gives neighbouring states different tints (0-3)."""
    def near(a, b):
        sa = {(round(x, 1), round(y, 1)) for part in a["parts"] for x, y in part}
        return any((round(x, 1), round(y, 1)) in sa for part in b["parts"] for x, y in part)
    # Biggest first, by their points inside the box the map had before it
    # reached Alaska, so the states there keep the tints they had.
    old = lambda x, y: -126.0 <= x <= -64.0 and 23.0 <= y <= 56.0
    size = lambda s: sum(1 for p in s["parts"] for x, y in p if old(x, y))
    for state in sorted(states, key=lambda s: (-size(s), -sum(len(p) for p in s["parts"]))):
        taken = {other["tint"] for other in states if "tint" in other and other is not state and near(state, other)}
        state["tint"] = next((t for t in range(4) if t not in taken), 0)


# The Florida Keys, too small for the 1:50m data: each a strip along its
# middle line, (lon, lat) points, and how wide it is in degrees.
KEYS = [
    ([(-80.25, 25.33), (-80.36, 25.17), (-80.45, 25.08), (-80.53, 25.02)], 0.06),  # Key Largo
    ([(-80.56, 24.99), (-80.64, 24.92), (-80.72, 24.87)], 0.045),  # Islamorada
    ([(-80.78, 24.85), (-80.86, 24.80)], 0.035),  # Long Key
    ([(-80.98, 24.75), (-81.06, 24.72), (-81.14, 24.70)], 0.05),  # Marathon
    ([(-81.24, 24.67), (-81.27, 24.655)], 0.035),  # Bahia Honda
    ([(-81.33, 24.70), (-81.37, 24.64)], 0.07),  # Big Pine Key
    ([(-81.44, 24.65), (-81.52, 24.64), (-81.58, 24.62)], 0.05),  # Cudjoe and Sugarloaf
    ([(-81.70, 24.57), (-81.76, 24.56), (-81.81, 24.55)], 0.06),  # Key West
]


# Hawaii's islands are small enough that the 1:50m outlines miss the shape
# of their coasts (the Road to Hana would run inland), so there the outlines
# come from the 1:10m data instead.
HAWAII = (-161.0, 18.5, -154.5, 22.5)


def in_hawaii(points):
    west, south, east, north = HAWAII
    return all(west <= p[0] <= east and south <= p[1] <= north for p in points)


def hawaii_rings(folder):
    """Hawaii's islands at 1:10m, simplified a little finer than the rest."""
    out = []
    for feature in load(folder, "land10")["features"]:
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.002 or not in_hawaii(ring):
                continue
            cut = tidy(simplify([tuple(p) for p in ring] + [tuple(ring[0])], TOLERANCE * 0.3)[:-1], 3)
            if len(cut) >= 3:
                out.append(cut)
    return out


def key_strips():
    """Outlines for the Keys: each middle line thickened into a rounded strip."""
    strips = []
    for line, width in KEYS:
        left, right = [], []
        for i, (x, y) in enumerate(line):
            a = line[max(0, i - 1)]
            b = line[min(len(line) - 1, i + 1)]
            dx, dy = b[0] - a[0], b[1] - a[1]
            length = math.hypot(dx, dy) or 1.0
            nx, ny = -dy / length * width / 2, dx / length * width / 2
            left.append((round(x + nx, 3), round(y + ny, 3)))
            right.append((round(x - nx, 3), round(y - ny, 3)))
        strips.append(left + right[::-1])
    return strips


def keys(ring):
    """Whether a little island is one of the Florida Keys, which the Overseas
    Highway hops along, so they're kept however small."""
    return area(ring) >= 0.0004 and all(-82.0 <= p[0] <= -80.2 and 24.4 <= p[1] <= 25.4 for p in ring)


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else None

    states = []
    for feature in load(folder, "states")["features"]:
        props = feature["properties"]
        if props.get("adm0_a3") not in ("USA", "MEX", "CAN"):
            continue
        parts = []
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.02:
                continue  # little islands
            cut = clip_polygon([tuple(p) for p in ring])
            cut = tidy(simplify(cut + [cut[0]], TOLERANCE)[:-1]) if len(cut) >= 3 else []
            if len(cut) >= 3:
                parts.append(cut)
        if props["name"] == "Hawaii":
            parts = hawaii_rings(folder)
        if parts:
            states.append({"name": props["name"], "us": props["adm0_a3"] == "USA", "parts": parts})
    for feature in load(folder, "states10")["features"]:
        props = feature["properties"]
        if props.get("adm0_a3") not in EUROPE_COUNTRIES:
            continue
        parts = []
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.002:
                continue
            cut = clip_polygon([tuple(p) for p in ring], EUROPE)
            cut = tidy(simplify(cut + [cut[0]], TOLERANCE * 0.6)[:-1]) if len(cut) >= 3 else []
            if len(cut) >= 3:
                parts.append(cut)
        if parts:
            states.append({"name": props.get("name_en") or props["name"], "us": False, "parts": parts})
    colour(states)

    land = []
    for feature in load(folder, "land")["features"]:
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.02 and not keys(ring) or in_hawaii(ring):
                continue
            cut = clip_polygon([tuple(p) for p in ring])
            cut = tidy(simplify(cut + [cut[0]], TOLERANCE)[:-1]) if len(cut) >= 3 else []
            if len(cut) >= 3:
                land.append(cut)

    for feature in load(folder, "land")["features"]:
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.02:
                continue
            cut = clip_polygon([tuple(p) for p in ring], EUROPE)
            cut = tidy(simplify(cut + [cut[0]], TOLERANCE)[:-1]) if len(cut) >= 3 else []
            if len(cut) >= 3:
                land.append(cut)

    land.extend(key_strips())
    land.extend(hawaii_rings(folder))

    coasts = []
    for feature in load(folder, "coast")["features"]:
        for line in lines(feature["geometry"]):
            if in_hawaii(line):
                continue
            for run in clip_line(line):
                run = tidy(simplify(run, TOLERANCE))
                if len(run) >= 2:
                    coasts.append(run)
    for feature in load(folder, "coast")["features"]:
        for line in lines(feature["geometry"]):
            for run in clip_line(line, EUROPE):
                run = tidy(simplify(run, TOLERANCE))
                if len(run) >= 2:
                    coasts.append(run)
    coasts.extend(strip + [strip[0]] for strip in key_strips())
    coasts.extend(ring + [ring[0]] for ring in hawaii_rings(folder))

    lakes = []
    for feature in load(folder, "lakes")["features"]:
        props = feature["properties"]
        rank = props.get("scalerank")
        if rank is None or rank > 6 or not props.get("name"):
            continue
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.01:
                continue
            cut = clip_polygon([tuple(p) for p in ring])
            if len(cut) >= 3:
                cut = tidy(simplify(cut + [cut[0]], TOLERANCE * 0.6)[:-1])
                lakes.append({"name": props["name"], "points": cut})

    # The lakes of the Alpine foothills (the Bodensee, the Ammersee, the
    # Forggensee by Füssen) are smaller than the ones kept in America.
    for feature in load(folder, "lakes")["features"]:
        props = feature["properties"]
        if not props.get("name") or (props.get("scalerank") or 99) > 10:
            continue
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.001:
                continue
            cut = clip_polygon([tuple(p) for p in ring], EUROPE)
            if len(cut) >= 3:
                cut = tidy(simplify(cut + [cut[0]], TOLERANCE * 0.4)[:-1])
                if len(cut) >= 3:
                    lakes.append({"name": props["name"], "points": cut})

    rivers = []
    for key in ("rivers", "rivers_eu"):
        for feature in load(folder, key)["features"]:
            props = feature["properties"]
            if props.get("name") not in EUROPE_RIVERS or props.get("featurecla") == "Lake Centerline" \
                    or not feature["geometry"]:
                continue
            name, width = EUROPE_RIVERS[props["name"]]
            for line in lines(feature["geometry"]):
                for run in clip_line(line, EUROPE):
                    run = tidy(simplify(run, TOLERANCE))
                    if len(run) >= 2:
                        rivers.append({"name": name, "width": width, "points": run})
    for feature in load(folder, "rivers")["features"]:
        name = feature["properties"].get("name")
        if name not in RIVERS or feature["properties"].get("featurecla") == "Lake Centerline":
            continue
        for line in lines(feature["geometry"]):
            for run in clip_line(line):
                run = tidy(simplify(run, TOLERANCE))
                if len(run) >= 2:
                    rivers.append({"name": name, "width": RIVERS[name], "points": run})

    west, south, east, north = BOX
    inside = lambda p: west <= p[0] <= east and south <= p[1] <= north

    highways = []
    for feature in load(folder, "roads")["features"]:
        props = feature["properties"]
        if props.get("sov_a3") != "USA" or props.get("type") != "Major Highway" or not props.get("expressway") \
                or (props.get("scalerank") or 99) > 7 or not props.get("name") or props["name"] in NOT_INTERSTATES:
            continue
        for line in lines(feature["geometry"]):
            for run in clip_line(line):
                run = tidy(simplify(run, TOLERANCE))
                if len(run) >= 2:
                    highways.append({"name": "I-" + props["name"], "points": run})

    parks = []
    for feature in load(folder, "parks")["features"]:
        name = feature["properties"].get("name") or ""
        kind = PARK_KINDS.get(feature["properties"].get("unit_type"))
        if not kind:
            continue
        for shorthand in PARK_SHORTHAND:
            if name.endswith(shorthand):
                name = name[: -len(shorthand)]
        name = "%s %s" % (name, kind)
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.003 or not any(inside(p) for p in ring):
                continue
            cut = tidy(simplify(clip_polygon([tuple(p) for p in ring]) + [ring[0]], TOLERANCE * 0.6)[:-1])
            if len(cut) >= 3:
                parks.append({"name": name, "points": cut})

    towns = []
    for feature in load(folder, "towns")["features"]:
        props = feature["properties"]
        lon, lat = feature["geometry"]["coordinates"][:2]
        if props.get("adm0_a3") == "USA" and inside((lon, lat)) or props.get("adm0_a3") in EUROPE_COUNTRIES \
                and in_box((lon, lat), EUROPE):
            towns.append((props["name"], lat, lon, props.get("pop_max") or 0))
    towns.sort(key=lambda t: -t[3])

    summits = []
    for feature in load(folder, "peaks")["features"]:
        props = feature["properties"]
        lon, lat = feature["geometry"]["coordinates"][:2]
        if props.get("featurecla") == "mountain" and (inside((lon, lat)) or in_box((lon, lat), EUROPE)):
            summits.append((props["name"], lat, lon, round((props.get("elevation") or 0) * 3.28084)))

    # The shapes go in a JSON file, each outline packed as base64 32-bit
    # floats: Godot reads that far faster than it compiles the same numbers
    # written out as a script. scripts/map_shapes.gd loads it.
    blob = lambda points: base64.b64encode(struct.pack("<%df" % (2 * len(points)), *[v for p in points for v in p])).decode()
    data = {
        "box": list(BOX),
        "states": [{"name": s["name"].upper() if s["us"] else s["name"], "tint": s["tint"],
                    "route": s["name"] in ROUTE_STATES, "us": s["us"], "parts": [blob(part) for part in s["parts"]]}
                   for s in sorted(states, key=lambda s: s["name"])],
        "land": [blob(ring) for ring in land],
        "coasts": [blob(c) for c in coasts],
        "lakes": [{"name": l["name"], "points": blob(l["points"])} for l in lakes],
        "rivers": [{"name": r["name"], "width": float(r["width"]), "points": blob(r["points"])} for r in rivers],
        "highways": [{"name": r["name"], "points": blob(r["points"])} for r in highways],
        "parks": [{"name": p["name"], "points": blob(p["points"])} for p in parks],
        "towns": [[t[0], [round(t[1], 2), round(t[2], 2)], t[3]] for t in towns],
        "summits": [[p[0], [round(p[1], 2), round(p[2], 2)], p[3]] for p in summits],
    }
    with open(OUT, "w") as f:
        json.dump(data, f, separators=(",", ":"))
    points = sum(len(r) for r in land) + sum(len(p) for s in states for p in s["parts"]) + sum(len(c) for c in coasts) + \
        sum(len(l["points"]) for l in lakes) + sum(len(r["points"]) for r in rivers)
    points += sum(len(r["points"]) for r in highways) + sum(len(p["points"]) for p in parks)
    print("%d states, %d coasts, %d lakes, %d rivers, %d highways, %d parks, %d towns, %d summits, %d points" % (
        len(states), len(coasts), len(lakes), len(rivers), len(highways), len(parks), len(towns), len(summits),
        points))


if __name__ == "__main__":
    main()
