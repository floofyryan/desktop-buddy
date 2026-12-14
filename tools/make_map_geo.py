"""Builds scripts/map_shapes.gd, the trip map's state outlines, coast, lakes
and rivers, from Natural Earth's public-domain map data
(https://www.naturalearthdata.com, via github.com/nvkelso/natural-earth-vector).

Usage: python3 tools/make_map_geo.py [folder with the .geojson files]
Without a folder the files are downloaded. The shapes are cut to the area
around the trips and simplified to about a kilometre, fine enough for the big
map zoomed all the way in.
"""

import json
import os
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
OUT = os.path.join(os.path.dirname(__file__), "..", "scripts", "map_shapes.gd")

# Everything the map could show, with room to spare: [west, south, east, north].
BOX = (-126.0, 23.0, -64.0, 56.0)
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
}
TOLERANCE = 0.012  # degrees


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


def clip_polygon(ring):
    """Cuts a ring to BOX (Sutherland-Hodgman)."""
    west, south, east, north = BOX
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


def clip_line(line):
    """Splits a line into the runs that are inside BOX."""
    west, south, east, north = BOX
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


def tidy(points):
    out = []
    for x, y in points:
        p = [round(x, 2), round(y, 2)]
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
    for state in sorted(states, key=lambda s: -sum(len(p) for p in s["parts"])):
        taken = {other["tint"] for other in states if "tint" in other and other is not state and near(state, other)}
        state["tint"] = next((t for t in range(4) if t not in taken), 0)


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
        if parts:
            states.append({"name": props["name"], "us": props["adm0_a3"] == "USA", "parts": parts})
    colour(states)

    land = []
    for feature in load(folder, "land")["features"]:
        for ring in rings(feature["geometry"]):
            if area(ring) < 0.02 and not keys(ring):
                continue
            cut = clip_polygon([tuple(p) for p in ring])
            cut = tidy(simplify(cut + [cut[0]], TOLERANCE)[:-1]) if len(cut) >= 3 else []
            if len(cut) >= 3:
                land.append(cut)

    coasts = []
    for feature in load(folder, "coast")["features"]:
        for line in lines(feature["geometry"]):
            for run in clip_line(line):
                run = tidy(simplify(run, TOLERANCE))
                if len(run) >= 2:
                    coasts.append(run)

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

    rivers = []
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
        if props.get("adm0_a3") == "USA" and inside((lon, lat)):
            towns.append((props["name"], lat, lon, props.get("pop_max") or 0))
    towns.sort(key=lambda t: -t[3])

    summits = []
    for feature in load(folder, "peaks")["features"]:
        props = feature["properties"]
        lon, lat = feature["geometry"]["coordinates"][:2]
        if props.get("featurecla") == "mountain" and inside((lon, lat)):
            summits.append((props["name"], lat, lon, round((props.get("elevation") or 0) * 3.28084)))

    out = [
        "class_name MapShapes",
        "## The trip map's state outlines, coast, lakes and rivers, from Natural",
        "## Earth's public-domain map data. Made by tools/make_map_geo.py: don't",
        "## edit by hand. Lines and outlines are PackedFloat32Arrays of longitude,",
        "## latitude, longitude, latitude, ... (static vars, not consts: Godot 4.4 can't",
        "## make a constant of a packed array).",
        "",
        "## name, tint (0-3, so neighbours differ), whether Route 66 passes through,",
        "## whether it's in the US, and its outlines.",
        "static var STATES := [",
    ]
    for s in sorted(states, key=lambda s: s["name"]):
        out.append('\t{name = "%s", tint = %d, route = %s, us = %s, parts = %s},' % (
            s["name"].upper() if s["us"] else s["name"], s["tint"], str(s["name"] in ROUTE_STATES).lower(),
            str(s["us"]).lower(), "[" + ", ".join(pts(part) for part in s["parts"]) + "]"))
    out += ["]", "", "## The area these shapes cover, [west, south, east, north]: sea, apart from the land.",
            "const BOX := %s" % gd(list(BOX)), "", "## Land, including what's beyond the US.", "static var LAND := ["]
    for ring in land:
        out.append("\t%s," % pts(ring))
    out += ["]", "", "## The sea's edge.", "static var COASTS := ["]
    for c in coasts:
        out.append("\t%s," % pts(c))
    out += ["]", "", "## Lakes: name and outline.", "static var LAKES := ["]
    for lake in lakes:
        out.append('\t{name = "%s", points = %s},' % (lake["name"], pts(lake["points"])))
    out += ["]", "", "## Rivers: name, how thick to draw it, and its course.", "static var RIVERS := ["]
    for river in rivers:
        out.append('\t{name = "%s", width = %s, points = %s},' % (river["name"], gd(float(river["width"])),
                                                                  pts(river["points"])))
    out += ["]", "", "## Interstates: number and course.", "static var HIGHWAYS := ["]
    for road in highways:
        out.append('\t{name = "%s", points = %s},' % (road["name"], pts(road["points"])))
    out += ["]", "", "## National parks and monuments: short name and outline.", "static var PARKS := ["]
    for park in parks:
        out.append('\t{name = "%s", points = %s},' % (park["name"], pts(park["points"])))
    out += ["]", "", "## Towns and cities, biggest first: name, [lat, lon], population.", "const TOWNS := ["]
    for town in towns:
        out.append('\t["%s", %s, %d],' % (town[0], gd([round(town[1], 2), round(town[2], 2)]), town[3]))
    out += ["]", "", "## Named mountains: name, [lat, lon], height in feet.", "const SUMMITS := ["]
    for peak in summits:
        out.append('\t["%s", %s, %d],' % (peak[0], gd([round(peak[1], 2), round(peak[2], 2)]), peak[3]))
    out += ["]", ""]
    with open(OUT, "w") as f:
        f.write("\n".join(out))
    points = sum(len(r) for r in land) + sum(len(p) for s in states for p in s["parts"]) + sum(len(c) for c in coasts) + \
        sum(len(l["points"]) for l in lakes) + sum(len(r["points"]) for r in rivers)
    points += sum(len(r["points"]) for r in highways) + sum(len(p["points"]) for p in parks)
    print("%d states, %d coasts, %d lakes, %d rivers, %d highways, %d parks, %d towns, %d summits, %d points" % (
        len(states), len(coasts), len(lakes), len(rivers), len(highways), len(parks), len(towns), len(summits),
        points))


if __name__ == "__main__":
    main()
