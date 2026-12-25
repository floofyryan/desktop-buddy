"""Fetches the towns along every trip's road from Overture Maps' divisions
(localities: cities, towns, villages and hamlets) and writes data/route_towns.json,
the small towns the big map names along the road when zoomed in.

From the project folder, after dump_trips.gd (see fetch.py):

    python3 tools/road_routes/fetch_towns.py

Keeps towns within NEAR_KM of a trip's road, with their population (0 where
Overture has none), Overture's prominence (higher is more important), and
where each trip passes them: [[trip id, mile], ...], for the towns-passed
achievements. Each entry is [name, lat, lon, population, prominence, passes].

Also writes data/route_town_marks.json, the same passes by trip: {trip id:
[mile, town index, mile, town index, ...]} in order, which the game reads at
start-up for the achievements without loading all the towns. To write just
that from route_towns.json:

    python3 tools/road_routes/fetch_towns.py --marks
"""
import json
import math
import os
import pickle
from concurrent.futures import ThreadPoolExecutor

import pyarrow.fs as pafs
import pyarrow.parquet as pq
import shapely

S = os.environ.get('ROAD_CACHE', 'road_cache')
RELEASE = 'overturemaps-us-west-2/release/2026-11-18.0/theme=divisions/type=division/'
OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'data', 'route_towns.json')
MARKS_OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'data', 'route_town_marks.json')
BOX = (-161.0, -64.0, 18.5, 67.0)  # west, east, south, north
# Southern Germany for the Romantic Road, with the Austrian villages just
# over the border from Füssen.
EUROPE = (9.0, 11.8, 47.3, 50.2)
EUROPE_COUNTRIES = ('DE', 'AT')
# Canada's towns only up the Alaska Highway and in the Rockies along the
# Icefields Parkway (not those just over the border from the other trips).
CANADA_NORTH_OF = 54.0
CANADA_ROCKIES = (-118.6, -115.2, 50.9, 53.2)  # west, east, south, north


def in_canada_trips(p):
    return p.y >= CANADA_NORTH_OF or (CANADA_ROCKIES[0] <= p.x <= CANADA_ROCKIES[1]
                                      and CANADA_ROCKIES[2] <= p.y <= CANADA_ROCKIES[3])
NEAR_KM = 5.0
fs = pafs.S3FileSystem(anonymous=True, region='us-west-2')


def localities():
    cache = S + '/localities.pkl'
    if os.path.exists(cache):
        return pickle.load(open(cache, 'rb'))
    path = [f.path for f in fs.get_file_info(pafs.FileSelector(RELEASE)) if f.path.endswith('.parquet')][0]
    with fs.open_input_file(path) as f:
        md = pq.ParquetFile(f).metadata
    columns = {md.schema.column(i).path: i for i in range(len(md.schema))}

    def overlaps(r):
        rg = md.row_group(r)
        stat = lambda name, which: getattr(rg.column(columns[name]).statistics, which)
        return any(not (stat('bbox.xmax', 'max') < box[0] or stat('bbox.xmin', 'min') > box[1]
                        or stat('bbox.ymax', 'max') < box[2] or stat('bbox.ymin', 'min') > box[3]) for box in (BOX, EUROPE))

    def read(r):
        with fs.open_input_file(path) as f:
            t = pq.ParquetFile(f).read_row_group(r, columns=['subtype', 'class', 'country', 'names', 'population',
                                                            'cartography', 'geometry'])
        rows = []
        cols = {name: t.column(name).to_pylist() for name in t.column_names}
        for i in range(t.num_rows):
            if cols['subtype'][i] != 'locality' or cols['country'][i] not in ('US', 'CA') + EUROPE_COUNTRIES:
                continue
            name = (cols['names'][i] or {}).get('primary')
            if not name:
                continue
            p = shapely.from_wkb(cols['geometry'][i])
            if p.geom_type != 'Point' or (cols['country'][i] == 'CA' and not in_canada_trips(p)):
                continue
            if cols['country'][i] in EUROPE_COUNTRIES and not (EUROPE[0] <= p.x <= EUROPE[1] and EUROPE[2] <= p.y <= EUROPE[3]):
                continue
            rows.append((name, round(p.y, 4), round(p.x, 4), cols['population'][i] or 0,
                         ((cols['cartography'][i] or {}).get('prominence') or 0), cols['class'][i] or ''))
        return rows

    groups = [r for r in range(md.num_row_groups) if overlaps(r)]
    print(len(groups), 'row groups', flush=True)
    out = []
    with ThreadPoolExecutor(12) as ex:
        for rows in ex.map(read, groups):
            out.extend(rows)
    pickle.dump(out, open(cache, 'wb'))
    return out


def km(a, b):
    k = math.cos(math.radians((a[0] + b[0]) / 2))
    return math.hypot((a[1] - b[1]) * k, a[0] - b[0]) * 111.2


def main():
    towns = localities()
    print(len(towns), 'localities')
    trips = json.load(open(S + '/trips.json'))
    lines = []
    legs = []  # (trip id, mile at the leg's start, its miles, its line)
    for trip in trips:
        pts = []
        for a, b in zip(trip['stops'], trip['stops'][1:]):
            leg = [(a['lat'], a['lon'])] + [tuple(v) for v in b['via']] + [(b['lat'], b['lon'])]
            legs.append((trip['id'], a['miles'], b['miles'] - a['miles'], shapely.LineString([(lon, lat) for lat, lon in leg])))
        for stop in trip['stops']:
            pts.extend([tuple(v) for v in stop['via']])
            pts.append((stop['lat'], stop['lon']))
        lines.append(shapely.LineString([(lon, lat) for lat, lon in pts]))
    roads = shapely.unary_union(lines)
    near = roads.buffer(NEAR_KM / 90.0)  # a rough first cut, in degrees
    stop_names = {(s['id']) for t in trips for s in t['stops']}
    kept = {}
    for name, lat, lon, pop, prominence, kind in towns:
        if not near.contains(shapely.Point(lon, lat)):
            continue
        nearest = shapely.ops.nearest_points(roads, shapely.Point(lon, lat))[0]
        if km((lat, lon), (nearest.y, nearest.x)) > NEAR_KM:
            continue
        point = shapely.Point(lon, lat)
        passes = {}
        for trip_id, start, length, line in legs:
            q = shapely.ops.nearest_points(line, point)[0]
            if km((lat, lon), (q.y, q.x)) > NEAR_KM:
                continue
            mile = round(start + length * line.project(point, normalized=True), 1)
            # The first time the trip goes by (a loop may pass a town twice).
            passes[trip_id] = min(passes.get(trip_id, mile), mile)
        key = (name, round(lat, 1), round(lon, 1))
        if key not in kept or kept[key][3] < pop:
            kept[key] = [name, lat, lon, pop, prominence, sorted([t, m] for t, m in passes.items())]
    out = sorted(kept.values(), key=lambda t: (-t[4], -t[3], t[0]))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w') as f:
        f.write('[\n' + ',\n'.join(json.dumps(t) for t in out) + '\n]\n')
    print('wrote', len(out), 'towns to', os.path.normpath(OUT))
    write_marks(out)


def write_marks(towns):
    marks = {}
    for i, town in enumerate(towns):
        for trip_id, mile in town[5]:
            marks.setdefault(trip_id, []).append((mile, i))
    with open(MARKS_OUT, 'w') as f:
        f.write('{\n' + ',\n'.join('%s: %s' % (json.dumps(trip_id), json.dumps([v for mark in sorted(marks[trip_id]) for v in mark]))
                                   for trip_id in sorted(marks)) + '\n}\n')
    print('wrote the passes of', len(marks), 'trips to', os.path.normpath(MARKS_OUT))


if __name__ == '__main__':
    import sys
    if sys.argv[1:] == ['--marks']:
        write_marks(json.load(open(OUT)))
    else:
        import shapely.ops
        main()
