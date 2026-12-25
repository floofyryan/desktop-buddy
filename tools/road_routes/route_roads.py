"""Routes each trip leg along real roads (Overture Maps segments, fetched by
fetch.py) and prints/writes via points, and the numbered roads each leg runs
on (for the signs along the road on the big map). Usage: route_roads.py [trip ...]"""
import collections
import glob
import heapq
import json
import math
import os
import pickle
import sys

import shapely
from shapely.geometry import LineString
from corridors import ALL

S = os.environ.get('ROAD_CACHE', 'road_cache')
trips = {t['id']: t for t in json.load(open(S + '/trips.json'))}

# (network, ref) or ('name', substring) the trip should keep to.
I = lambda n: ('US:I', str(n))
US = lambda n: ('US:US', str(n))
# A German road by its number, whatever network OpenStreetMap files it under
# (Bundesstraßen are "B 25", Bavaria's Staatsstraßen "St 2268").
DE = lambda ref: ('ref', ref)
PREFER = {
    'route66': [('US:US:Historic', '66'), ('name', 'Route 66'), ('name', 'Historic Route 66')],
    'pacific': [('US:CA', '1'), US(101), ('US:OR', '101'), I(5)],
    'river': [('US:GRR', None), ('name', 'Great River Road'), US(61)],
    'i90': [I(90), I(94)],
    'blueridge': [('name', 'Skyline Drive', (-78.9, -78.0, 37.9, 38.95)), ('name', 'Blue Ridge Parkway'), ('name', 'Natchez Trace Parkway'),
                  US(441), I(40)],
    'gulf': [US(90), US(98), US(19), US(41), US(1), ('name', 'Overseas Highway'), I(275), ('US:AL', '182'), ('US:FL', '292')],
    'southwest': [I(15), ('US:UT', '9'), US(89), ('US:UT', '12'), ('US:UT', '24'), I(70), US(191), US(163), US(160),
                  ('US:AZ', '64'), ('US:US:Historic', '66'), US(93), I(11)],
    'newengland': [US(1), I(95), I(295), ('US:RI', '138'), ('US:RI', '114'), I(195), ('US:MA', '25'), US(6),
                   ('US:MA', '3'), I(93), ('US:MA', '1A'), ('US:MA', '127'), ('US:MA', '128'), ('US:ME', '3'),
                   ('name', 'Cadillac Summit Road'), ('name', 'Park Loop Road')],
    'colorado': [US(36), US(34), ('name', 'Trail Ridge Road'), US(40), I(70), US(24), ('US:CO', '91'), US(285), US(50), ('US:CO', '291'),
                 ('US:CO', '17'), ('name', 'Lane 6 North'), ('US:CO', '150'), US(160), I(25), ('name', 'Pikes Peak Highway')],
    'cascades': [I(5), ('US:WA', '7'), ('US:WA', '706'), US(12), ('US:WA', '504'), I(84), ('name', 'Historic Columbia River Highway'),
                 ('US:OR', '35'), US(26), US(97), ('US:OR', '138'), ('name', 'Rim Drive'), ('name', 'Timberline'),
                 ('name', 'Paradise'), ('name', 'Smith Rock'), ('name', 'Lava Butte')],
    'hillcountry': [I(35), I(10), US(290), US(87), US(90), US(385), US(67), ('US:TX', '17'), ('US:TX', '118'),
                    ('US:TX:RM', '12'), ('US:TX:RM', '965'), ('US:TX:RM', '1376'), ('US:TX:FM', '1376'),
                    ('name', 'Ranch Road 12'), ('name', 'Ranch to Market Road 12'), ('name', 'Ranch Road 965'),
                    ('US:TX', '16'), ('US:TX', '29'), US(377), ('name', 'Basin'), ('name', 'Ross Maxwell'), ('name', 'Santa Elena')],
    'greatlakes': [('US:MI', '72'), ('US:MI', '22'), US(31), I(75), ('US:MI', '28'), ('US:MI', '123'), ('US:MI', '77'),
                   ('US:MI:Alger', 'H-58'), ('name', 'H-58'), ('name', 'Whitefish Point'), US(41), ('US:MI', '26'),
                   ('US:MI', '38'), ('US:MI', '64'), ('US:MI', '107'), US(2), ('US:WI', '13'), I(535), US(53)],
    'pioneer': [US(24), US(40), I(70), US(75), ('US:KS', '99'), ('US:KS', '16'), US(77), US(36), ('US:NE', '15'), US(136),
                ('US:NE', '4'), US(281), US(34), US(30), I(80), US(26), ('US:NE', '92'), ('US:NE', '71'), I(25),
                ('US:WY', '220'), US(287), ('US:WY', '28'), US(191), ('US:WY', '372'), ('US:WY', '412'), US(189),
                ('US:ID', '34'), I(15), I(86), I(84), US(93), US(20), ('US:OR', '86'), US(197), ('US:OR', '216'),
                ('US:OR', '35'), ('US:OR', '213'), ('US:OR', '99E'), ('name', 'South Pass')],
    'atlantic': [('US:NC', '12'), US(158), US(64), US(17), US(70), ('US:NC', '24'), ('US:SC', '61'), US(21),
                 ('US:GA', '99'), ('US:GA', '520'), ('US:FL', 'A1A'), I(95), ('name', 'Ocean Highway'),
                 ('name', 'Virginia Dare Trail'), ('name', 'Croatan Highway')],
    'lincoln': [US(30), ('US:NJ', '27'), US(1), ('US:IL', '38'), ('US:IL', '31'), I(80), US(93), ('US:US:Alternate', '93'),
                US(50), ('name', 'Lincoln Highway'), ('name', 'Lincoln Way'), ('name', 'Geary'), ('name', 'Lancaster Avenue')],
    'alaska': [('CA:BC', '97'), ('CA:YT', '1'), ('US:AK', '2'), ('name', 'Alaska Highway'), ('name', 'Richardson Highway')],
    'hana': [('US:HI', '36'), ('US:HI', '360'), ('US:HI', '31'), ('name', 'Hana Highway'), ('name', 'Piilani Highway')],
    'icefields': [('CA:AB', '93'), ('name', 'Icefields Parkway'), ('CA:AB', '1A'), ('name', 'Bow Valley Parkway'),
                  ('CA:AB', '1'), ('name', 'Trans-Canada Highway'), ('name', 'Lake Louise Drive')],
    'sierra': [('US:CA', '178'), ('name', 'Badwater Road'), ('US:CA', '190'), US(395), ('US:CA', '136'), ('US:CA', '203'),
               ('US:CA', '158'), ('US:CA', '120'), ('name', 'Tioga Road'), ('name', 'Big Oak Flat Road'),
               ('name', 'Northside Drive'), ('name', 'Southside Drive'), ('name', 'Minaret Road'), ('name', 'Main Street')],
    'romantic': [('name', 'Romantische Straße'), DE('B 27'), DE('St 2296'), DE('L 578'), DE('St 578'), DE('B 290'),
                 DE('L 2251'), DE('L 1001'), DE('St 2268'), DE('B 25'), DE('St 2247'), DE('B 2'), DE('B 17'),
                 DE('B 23')],
    'bigsky': [US(89), US(191), US(26), US(287), ('name', 'Teton Park Road'), ('name', 'Grand Loop Road'),
               ('name', 'Norris Canyon Road'), ('name', 'Dunraven'), US(212), I(90), US(12), US(287), ('US:MT', '200'),
               US(93), ('US:MT', '35'), US(2), ('name', 'Going-to-the-Sun Road'), ('name', 'Going to the Sun Road')],
}
# Legs that need a hint: (trip, to-stop) -> extra preferences for that leg only.
LEG_PREFER = {}
CLASS_COST = {'motorway': 1.0, 'trunk': 1.0, 'primary': 1.15, 'secondary': 1.35}
OTHER_COST = 1.6
PREFERRED = 0.3
MAX_STUB_KM = 15.0
# Stops at the end of a road of their own, where going in and back out again
# is the visit (the Chisos Basin, down its one road from Basin Junction).
# Stops off the trip's main roads, down a lane of their own: the road goes
# right to them, not to the nearest point on the main road.
SNAP_ANY = {'wieskirche', 'friedberg', 'landsberg'}
NO_TRIM = {'wieskirche', 'friedberg', 'chisos_basin', 'whitefish_point', 'copper_harbor', 'porcupine_mountains', 'mammoth_lakes'}


def km(a, b):
    k = math.cos(math.radians((a[1] + b[1]) / 2))
    return math.hypot((a[0] - b[0]) * k, a[1] - b[1]) * 111.2


def inside(coords, box):
    x, y = coords[len(coords) // 2]
    return box[0] <= x <= box[1] and box[2] <= y <= box[3]


def preferred(prefs, name, refs, coords=((0, 0),)):
    for pref in prefs:
        net, ref = pref[0], pref[1]
        if net == 'name':
            if ref in name and (len(pref) < 3 or inside(coords, pref[2])):
                return True
        elif net == 'ref':
            if any(german_ref(r) == ref for _, r in refs):
                return True
        else:
            for n, r in refs:
                if n == net and (ref is None or r == ref):
                    return True
    return False


def german_ref(ref):
    """A German road number written the usual way, "B 27" (OpenStreetMap has
    some as "B27")."""
    ref = (ref or '').replace(' ', '')
    for kind in ('St', 'B', 'L'):
        if ref.startswith(kind) and ref[len(kind):].isdigit():
            return kind + ' ' + ref[len(kind):]
    return ref


def load_rows(boxes):
    rows = []
    for f in glob.glob(S + '/rg/*.pkl'):
        for row in pickle.load(open(f, 'rb')):
            xs = [c[0] for c in row[4]]
            ys = [c[1] for c in row[4]]
            x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
            if any(not (x1 < b[0] or x0 > b[1] or y1 < b[2] or y0 > b[3]) for b in boxes):
                rows.append(row)
    return rows


def pieces(coords, conns):
    """Splits a segment at its connectors: [(from_id, to_id, coords)]."""
    cum = [0.0]
    for a, b in zip(coords, coords[1:]):
        cum.append(cum[-1] + km(a, b))
    total = cum[-1] or 1e-9
    def point_at(d):
        for i in range(1, len(cum)):
            if cum[i] >= d:
                t = 0 if cum[i] == cum[i - 1] else (d - cum[i - 1]) / (cum[i] - cum[i - 1])
                a, b = coords[i - 1], coords[i]
                return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t), i
        return coords[-1], len(coords)
    conns = sorted(conns, key=lambda c: c[1])
    out = []
    for (ida, ata), (idb, atb) in zip(conns, conns[1:]):
        pa, ia = point_at(ata * total)
        pb, ib = point_at(atb * total)
        out.append((ida, idb, [pa] + list(coords[ia:ib]) + [pb], (atb - ata) * total))
    return out


def build(trip_id):
    rows = load_rows(ALL[trip_id])
    prefs = PREFER[trip_id]
    adj = collections.defaultdict(list)
    pos = {}
    pref_nodes = set()
    for cls, name, refs, conns, coords in rows:
        good = preferred(prefs, name, refs, coords)
        cost = PREFERRED if good else CLASS_COST.get(cls, OTHER_COST)
        for a, b, line, length in pieces(coords, conns):
            pos[a] = line[0]
            pos[b] = line[-1]
            w = max(length, 1e-4) * cost
            label = road_label(prefs, name, refs, good)
            adj[a].append((b, w, line, good, label))
            adj[b].append((a, w, line[::-1], good, label))
            if good:
                pref_nodes.update((a, b))
    return adj, pos, pref_nodes, len(rows)


def nearest(pos, nodes, p, limit_km, count=1):
    found = []
    for n in nodes:
        q = pos[n]
        if abs(q[0] - p[0]) > 0.4 or abs(q[1] - p[1]) > 0.4:
            continue
        d = km(p, q)
        if d <= limit_km:
            found.append((d, n))
    found.sort()
    picks = [n for _, n in found[:count]]
    return picks if count > 1 else (picks[0] if picks else None)


def dijkstra(adj, start, goal, box):
    dist = {start: 0.0}
    back = {}
    heap = [(0.0, start)]
    while heap:
        d, n = heapq.heappop(heap)
        if n == goal:
            break
        if d > dist[n]:
            continue
        for m, w, line, good, label in adj[n]:
            x, y = line[-1]
            if not (box[0] <= x <= box[1] and box[2] <= y <= box[3]):
                continue
            nd = d + w
            if nd < dist.get(m, 1e18):
                dist[m] = nd
                back[m] = (n, line, good, label)
                heapq.heappush(heap, (nd, m))
    if goal not in back:
        return None
    lines, share, n = [], [0.0, 0.0], goal
    while n != start:
        p, line, good, label = back[n]
        length = sum(km(a, b) for a, b in zip(line, line[1:]))
        lines.append((line, length, label))
        share[0 if good else 1] += length
        n = p
    path = []
    runs = []
    for line, length, label in reversed(lines):
        path.extend(line if not path else line[1:])
        runs.append((length, label))
    return path, share, runs


# Roads whose ways in OpenStreetMap carry only their names, though they're
# signed with a number: their numbers, for the sign on the map.
NUMBERED = {'Icefields Parkway': 'AB 93', 'Bow Valley Parkway': 'AB 1A', 'Trans-Canada Highway': 'AB 1',
            'Tioga Road': 'CA 120', 'Badwater Road': 'CA 178'}


def road_label(prefs, name, refs, good):
    """The road's name for its sign: "I-15", "US 89", "UT 12", or the name of
    a road that has no number (a parkway); None for an unnumbered street."""
    def fmt(net, ref):
        if not net:
            return None
        ref = ref or ''
        if net == 'US:I':
            return 'I-' + ref
        if net == 'US:US':
            return 'US ' + ref
        if net == 'US:US:Historic':
            return 'Historic ' + ref
        if net == 'US:GRR':
            return 'Great River Road'
        if (net.startswith('US:') or net.startswith('CA:')) and len(net) == 5 and ref:
            return net[3:] + ' ' + ref
        return None
    # In Germany the number is the whole label: B 25, St 2268.
    german = [german_ref(r) for _, r in refs if german_ref(r)[:2] in ('B ', 'St', 'L ')]
    for pref in prefs:
        if pref[0] == 'name':
            if pref[1] in name and good:
                if german:
                    return german[0]
                return NUMBERED.get(pref[1], pref[1])
            continue
        if pref[0] == 'ref':
            if pref[1] in german:
                return pref[1]
            continue
        for net, ref in refs:
            if net == pref[0] and (pref[1] is None or ref == pref[1]) and fmt(net, ref):
                return fmt(net, ref)
    for rank in ('US:I', 'US:US'):
        for net, ref in refs:
            if net == rank and ref:
                return fmt(net, ref)
    for net, ref in refs:
        if fmt(net, ref or ''):
            return fmt(net, ref or '')
    if german:
        return sorted(german, key=lambda r: not r.startswith('B '))[0]
    return None


def leg_roads(runs, least=0.12):
    """The roads a leg runs on, in order, each with how far along the leg the
    middle of its stretch is (0 to 1). Short stretches are left out."""
    total = sum(length for length, _ in runs) or 1e-9
    merged = []
    for length, label in runs:
        if merged and merged[-1][1] == label:
            merged[-1][0] += length
        else:
            merged.append([length, label])
    out, at = [], 0.0
    for length, label in merged:
        if label and length / total >= least and length >= 4.0:
            out.append([label, round((at + length / 2) / total, 2)])
        at += length
    return out


def route_trip(trip_id, tolerance):
    adj, pos, pref_nodes, count = build(trip_id)
    all_nodes = list(pos)
    stops = trips[trip_id]['stops']
    result = {}
    report = []
    prev_end = None
    moved = {}
    legs = []
    roads = {}
    for a, b in zip(stops, stops[1:]):
        pa, pb = (a['lon'], a['lat']), (b['lon'], b['lat'])
        sa = prev_end or nearest(pos, pref_nodes, pa, 12) or nearest(pos, all_nodes, pa, 25)
        sb = (b['id'] in SNAP_ANY and nearest(pos, all_nodes, pb, 1.5)) or nearest(pos, pref_nodes, pb, 12) \
            or nearest(pos, all_nodes, pb, 25)
        m = 0.6
        box = (min(pa[0], pb[0]) - m, max(pa[0], pb[0]) + m, min(pa[1], pb[1]) - m, max(pa[1], pb[1]) + m)
        got = dijkstra(adj, sa, sb, box) if sa and sb else None
        if not got:
            starts = [sa] if prev_end else nearest(pos, pref_nodes, pa, 15, 6) + nearest(pos, all_nodes, pa, 25, 3)
            for ca in starts:
                for cb in nearest(pos, pref_nodes, pb, 15, 6) + nearest(pos, all_nodes, pb, 25, 3):
                    got = dijkstra(adj, ca, cb, box)
                    if got:
                        sa, sb = ca, cb
                        break
                if got:
                    break
        if not got:
            report.append('%s -> %s: NO ROUTE' % (a['id'], b['id']))
            prev_end = None
            continue
        path, share, runs = got
        roads[b['id']] = leg_roads(runs)
        # A short leg on unnamed pieces (a town's main street, a bridge) is
        # still on the road the last leg ended on.
        if not roads[b['id']] and roads.get(a['id']):
            roads[b['id']] = [[roads[a['id']][-1][0], 0.5]]
        if a['id'] not in moved:
            moved[a['id']] = pos[sa]
        moved[b['id']] = pos[sb]
        prev_end = sb
        legs.append([b['id'], list(path)])
        road_km = share[0] + share[1]
        miles = (b['miles'] - a['miles']) * 1.609
        report.append('%-16s -> %-16s road %5.0f km vs %5.0f km listed  on preferred %3.0f%%  moved %.1f km' % (
            a['id'], b['id'], road_km, miles, 100 * share[0] / max(road_km, 1e-9), km(pb, pos[sb])))
    # Where a leg runs into town and the next leg leaves the same way, cut the
    # stub off both and put the stop where the road branches. (Unless it's a
    # real dead end, like Cedar Key, where the stub is the way there.)
    for i in range(len(legs) - 1):
        into, out = legs[i][1], legs[i + 1][1]
        n = 0
        stop = into[-1]
        while n + 1 < min(len(into), len(out)) and km(into[-2 - n], out[1 + n]) < min(
                0.3, 0.35 * min(km(into[-2 - n], stop), km(out[1 + n], stop))):
            n += 1
        stub = sum(km(p, q) for p, q in zip(into[-1 - n:], into[-n:])) if n else 0.0
        if n and stub <= MAX_STUB_KM and legs[i][0] not in NO_TRIM:
            legs[i][1] = into[:-n]
            legs[i + 1][1] = out[n:]
            moved[legs[i][0]] = legs[i][1][-1]
            report.append('  trimmed a %.1f km stub at %s' % (stub, legs[i][0]))
    for stop_id, path in legs:
        pts = list(LineString(path).simplify(tolerance).coords)[1:-1] if len(path) > 1 else []
        result[stop_id] = [[round(y, 3), round(x, 3)] for x, y in pts]
    result['_at'] = {k: [round(v[1], 3), round(v[0], 3)] for k, v in moved.items()}
    result['_roads'] = roads
    return result, report, count


# Simplify each leg to vias about a kilometre apart, finer on the Road to
# Hana, whose whole length is barely half a degree and all curves.
TOLERANCE = {'hana': 0.003, 'icefields': 0.006, 'sierra': 0.008, 'romantic': 0.006}

if __name__ == '__main__':
    out = {}
    for trip_id in sys.argv[1:] or list(PREFER):
        result, report, count = route_trip(trip_id, TOLERANCE.get(trip_id, 0.012))
        print('==', trip_id, count, 'road pieces')
        print('\n'.join(report), flush=True)
        out[trip_id] = result
    json.dump(out, open(S + '/vias_%s.json' % '_'.join(sys.argv[1:] or ['all']), 'w'))
