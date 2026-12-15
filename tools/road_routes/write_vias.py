"""Writes via points from vias_all.json into scripts/route.gd, replacing each
stop's `via` (or adding one after its `sight`), and each stop's `roads`: the
numbered roads the leg into it runs on. With --roads-only, only the roads.

Usage: write_vias.py road_cache/vias_all.json [--roads-only]"""
import json
import os
import re
import sys

ROUTE = os.path.join(os.path.dirname(__file__), '..', '..', 'scripts', 'route.gd')
vias = json.load(open(sys.argv[1]))
roads_only = '--roads-only' in sys.argv
text = open(ROUTE).read()


def match(text, start, open_ch, close_ch):
    depth, i, in_str = 0, start, False
    while i < len(text):
        c = text[i]
        if in_str:
            if c == '\\':
                i += 1
            elif c == '"':
                in_str = False
        elif c == '"':
            in_str = True
        elif c == open_ch:
            depth += 1
        elif c == close_ch:
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError('unbalanced')


def fmt(points):
    items = ['[%s, %s]' % (('%.3f' % lat).rstrip('0').rstrip('.'), ('%.3f' % lon).rstrip('0').rstrip('.'))
             for lat, lon in points]
    lines, line = [], ''
    for item in items:
        if line and len(line) + len(item) > 100:
            lines.append(line.rstrip())
            line = ''
        line += item + ', '
    lines.append(line.rstrip().rstrip(','))
    return 'via = [' + '\n\t\t\t'.join(lines) + ']'


def stop_at(text, trip, stop_id):
    """Where the stop starts in the trip's own list of stops (another trip may
    have a stop with the same id, like the two Marathons)."""
    entry = text.index('{id = "%s", name =' % trip, text.index('const TRIPS := ['))
    stops = re.search(r'stops = (\w+)', text[entry:]).group(1)
    return text.index('{id = "%s",' % stop_id, text.index('const %s := [' % stops))


def set_roads(text, trip, stop_id, roads):
    """Puts `roads = [...]` just before the stop's rewards, replacing any already there."""
    at = stop_at(text, trip, stop_id)
    end = match(text, at, '{', '}')
    body = text[at:end + 1]
    if 'roads = [' in body:
        r = body.index('roads = [')
        r_end = match(body, r + 8, '[', ']')
        body = re.sub(r',\s*$', '', body[:r]) + body[r_end + 1:]
    if roads:
        items = ', '.join('["%s", %s]' % (name, ('%.2f' % where).rstrip('0').rstrip('.')) for name, where in roads)
        r = body.index('rewards = [')
        body = body[:r] + 'roads = [%s],\n\t\t' % items + body[r:]
    return text[:at] + body + text[end + 1:]


count = 0
for trip, stops in vias.items():
    for stop_id, roads in stops.pop('_roads', {}).items():
        text = set_roads(text, trip, stop_id, roads)
    if roads_only:
        continue
    for stop_id, (lat, lon) in stops.pop('_at', {}).items():
        at = stop_at(text, trip, stop_id)
        end = match(text, at, '{', '}')
        body = text[at:end + 1]
        body = re.sub(r'lat = -?[0-9.]+, lon = -?[0-9.]+', 'lat = %s, lon = %s' % (
            ('%.3f' % lat).rstrip('0').rstrip('.'), ('%.3f' % lon).rstrip('0').rstrip('.')), body, count=1)
        text = text[:at] + body + text[end + 1:]
    for stop_id, points in stops.items():
        at = stop_at(text, trip, stop_id)
        end = match(text, at, '{', '}')
        body = text[at:end + 1]
        if points:
            new_via = fmt(points)
        if 'via = [' in body:
            v = body.index('via = [')
            v_end = match(body, v + 6, '[', ']')
            if points:
                body = body[:v] + new_via + body[v_end + 1:]
            else:
                body = re.sub(r',\s*$', '', body[:v]) + body[v_end + 1:]
        elif points:
            s = body.index('sight = "')
            s_end = s + len('sight = "')
            while body[s_end] != '"':
                s_end += 2 if body[s_end] == '\\' else 1
            body = body[:s_end + 1] + ', ' + new_via + body[s_end + 1:]
        text = text[:at] + body + text[end + 1:]
        count += 1
open(ROUTE, 'w').write(text)
print('updated', count, 'stops')
