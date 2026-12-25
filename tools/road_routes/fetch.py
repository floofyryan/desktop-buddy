"""Fetches the bigger roads around every trip from Overture Maps (open data on
AWS S3, read anonymously), keeping only what route_roads.py needs.

The whole job, from the project folder (pip install pyarrow shapely):

    godot --headless --path . --script res://tools/road_routes/dump_trips.gd
    python3 tools/road_routes/fetch.py          # about 3 minutes, ~500 MB cache
    python3 tools/road_routes/route_roads.py    # writes road_cache/vias_all.json
    python3 tools/road_routes/write_vias.py road_cache/vias_all.json
    python3 tools/road_routes/fetch_towns.py    # data/route_towns.json

ROAD_CACHE sets the cache folder (default ./road_cache). Each trip's roads are
picked in route_roads.py's PREFER table.
"""
import json
import os
import pickle
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

import pyarrow.fs as pafs
import pyarrow.parquet as pq
import shapely

from corridors import ALL, hits

S = os.environ.get('ROAD_CACHE', 'road_cache')
RELEASE = 'overturemaps-us-west-2/release/2026-11-18.0/theme=transportation/type=segment/'
fs = pafs.S3FileSystem(anonymous=True, region='us-west-2')


def build_index():
    """Every row group's bounding box, so only the ones near a trip are read."""
    files = [f.path for f in fs.get_file_info(pafs.FileSelector(RELEASE))]

    def meta(path):
        with fs.open_input_file(path) as f:
            md = pq.ParquetFile(f).metadata
        columns = {md.schema.column(i).path: i for i in range(len(md.schema))}
        groups = []
        for r in range(md.num_row_groups):
            rg = md.row_group(r)
            stat = lambda name, which: getattr(rg.column(columns[name]).statistics, which)
            groups.append([r, rg.num_rows, rg.total_byte_size, stat('bbox.xmin', 'min'), stat('bbox.xmax', 'max'),
                           stat('bbox.ymin', 'min'), stat('bbox.ymax', 'max')])
        return path, groups

    with ThreadPoolExecutor(16) as ex:
        return dict(ex.map(meta, files))


if not os.path.exists(S + '/index.json'):
    json.dump(build_index(), open(S + '/index.json', 'w'))
idx=json.load(open(S+'/index.json'))
allboxes=[b for bx in ALL.values() for b in bx]
jobs=[(p,rg[0]) for p,rgs in idx.items() for rg in rgs if hits(rg,allboxes)]
print(len(jobs),'row groups', flush=True)
os.makedirs(S+'/rg',exist_ok=True)
KEEP={'motorway','trunk','primary','secondary'}
WORDS=('Parkway','Trace','Overseas','Skyline Drive')
def job(p,r):
    out=S+'/rg/%s_%d.pkl'%(os.path.basename(p)[:10],r)
    if os.path.exists(out): return 0
    for attempt in range(4):
        try:
            with fs.open_input_file(p) as f:
                t=pq.ParquetFile(f).read_row_group(r, columns=['subtype','class','names','routes','connectors','geometry'])
            break
        except Exception as e:
            if attempt==3: raise
            time.sleep(2+attempt*3)
    sub=t.column('subtype').to_pylist(); cls=t.column('class').to_pylist()
    names=t.column('names').to_pylist(); routes=t.column('routes').to_pylist()
    conns=t.column('connectors').to_pylist(); geom=t.column('geometry').to_pylist()
    rows=[]
    for i in range(len(sub)):
        if sub[i]!='road': continue
        name=(names[i] or {}).get('primary') or ''
        refs0=routes[i] or []
        tagged=any((r.get('network')=='US:US:Historic' and r.get('ref')=='66') or r.get('network')=='US:GRR' for r in refs0)
        if cls[i] not in KEEP and not tagged and not any(w in name for w in WORDS): continue
        g=shapely.from_wkb(geom[i])
        coords=[(round(x,6),round(y,6)) for x,y in g.coords]
        refs=[(r.get('network'),r.get('ref')) for r in (routes[i] or [])]
        rows.append((cls[i],name,refs,[(c['connector_id'],c['at']) for c in (conns[i] or [])],coords))
    pickle.dump(rows,open(out,'wb'))
    return len(rows)
done=0; t0=time.time()
with ThreadPoolExecutor(12) as ex:
    futs=[ex.submit(job,p,r) for p,r in jobs]
    for f in as_completed(futs):
        f.result(); done+=1
        if done%50==0: print(done, round(time.time()-t0), flush=True)
print('done', round(time.time()-t0))

# Small areas where a trip leaves the big roads, [west, east, south, north]:
# every drivable road wholly inside is kept, whatever its class. Acadia's
# Park Loop Road and the summit road up Cadillac Mountain; the Pikes Peak
# Highway up from Cascade; the road into the Great Sand Dunes.
LOCAL = {'acadia': (-68.32, -68.14, 44.28, 44.45), 'pikes_peak': (-105.1, -104.95, 38.82, 38.97),
         'sand_dunes': (-105.92, -105.45, 37.6, 37.8),
         # Paradise on Mount Rainier, Timberline Lodge, Smith Rock, Lava Butte
         # and Crater Lake's Rim Drive.
         'paradise': (-121.82, -121.70, 46.73, 46.80), 'timberline': (-121.77, -121.69, 45.29, 45.34),
         'smith_rock': (-121.20, -121.10, 44.33, 44.40), 'lava_butte': (-121.38, -121.33, 43.89, 43.93),
         'crater_lake': (-122.25, -122.0, 42.85, 43.02),
         # The Hill Country's ranch roads (Wimberley, Luckenbach, Enchanted
         # Rock) and Big Bend's park roads (the Chisos Basin, Ross Maxwell
         # Scenic Drive down to Santa Elena Canyon).
         'wimberley': (-98.16, -97.85, 29.9, 30.3), 'luckenbach': (-98.90, -98.70, 30.15, 30.30),
         'enchanted_rock': (-98.90, -98.78, 30.27, 30.52), 'chisos': (-103.45, -103.05, 29.20, 29.75),
         'santa_elena': (-103.66, -103.28, 29.10, 29.40),
         # The Great Lakes: the road out to Whitefish Point, Alger County's
         # H-58 past Pictured Rocks, the tip of the Keweenaw at Copper Harbor
         # and the road up to Lake of the Clouds.
         'whitefish': (-85.05, -84.90, 46.60, 46.78), 'h58': (-86.70, -85.95, 46.38, 46.70),
         'copper_harbor': (-87.98, -87.82, 47.42, 47.48), 'porkies': (-89.85, -89.55, 46.74, 46.86),
         # The Pioneer Trail: the road down into South Pass City.
         'south_pass': (-108.85, -108.74, 42.43, 42.52),
         # Big Sky Country: the park roads through Grand Teton, Yellowstone's
         # Grand Loop, and the Going-to-the-Sun Road over Glacier.
         'teton_park': (-110.80, -110.50, 43.60, 43.92), 'yellowstone': (-110.90, -110.35, 44.38, 45.05),
         'sun_road': (-114.00, -113.40, 48.50, 48.80),
         # The Road to Hana, a winding two-lane road round Maui's east end.
         'hana': (-156.50, -155.95, 20.60, 20.97),
         # The Icefields Parkway: the road up to Lake Louise from the village.
         'lake_louise': (-116.26, -116.15, 51.40, 51.44),
         # Death Valley to Yosemite: Badwater Road, Mammoth's main street and
         # the roads round Yosemite Valley.
         'badwater': (-116.90, -116.74, 36.20, 36.47), 'mammoth_lakes': (-119.00, -118.88, 37.62, 37.67),
         'yosemite_valley': (-119.66, -119.55, 37.70, 37.78),
         # The Romantic Road: the lanes up through the meadows to the
         # Wieskirche, and into Friedberg's old town on its hill.
         'wieskirche': (10.80, 11.00, 47.64, 47.78), 'friedberg': (10.94, 11.01, 48.34, 48.37)}
DRIVE = KEEP | {'tertiary', 'unclassified', 'service', 'residential'}
for key, (x0, x1, y0, y1) in LOCAL.items():
    for n, (p, r) in enumerate((p, rg[0]) for p, rgs in idx.items() for rg in rgs
                               if not (rg[4] < x0 or rg[3] > x1 or rg[6] < y0 or rg[5] > y1)):
        out = S + '/rg/%s_%d_%d.pkl' % (key, n, r)
        if os.path.exists(out):
            continue
        with fs.open_input_file(p) as f:
            t = pq.ParquetFile(f).read_row_group(r, columns=['subtype', 'class', 'names', 'routes', 'connectors', 'geometry'])
        rows = []
        for sub, cls, names, routes, conns, geom in zip(*[t.column(c).to_pylist() for c in
                                                          ['subtype', 'class', 'names', 'routes', 'connectors', 'geometry']]):
            coords = [(round(x, 6), round(y, 6)) for x, y in shapely.from_wkb(geom).coords]
            if sub != 'road' or cls not in DRIVE or not all(x0 <= x <= x1 and y0 <= y <= y1 for x, y in coords):
                continue
            rows.append((cls, (names or {}).get('primary') or '', [(q.get('network'), q.get('ref')) for q in (routes or [])],
                         [(c['connector_id'], c['at']) for c in (conns or [])], coords))
        pickle.dump(rows, open(out, 'wb'))
        print(key, len(rows), 'roads')
