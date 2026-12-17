"""Boxes around each trip leg, padded a little: the area to fetch roads for."""
import json
import os

S = os.environ.get('ROAD_CACHE', 'road_cache')
trips=json.load(open(S+'/trips.json'))
M=0.25
# The Alaska Highway's stops are far apart, and the road wanders between them.
MARGIN={'alaska': 0.7, 'hana': 0.08}
def boxes(trip):
    out=[]
    m=MARGIN.get(trip['id'], M)
    st=trip['stops']
    for a,b in zip(st,st[1:]):
        pts=[(a['lon'],a['lat'])]+[(v[1],v[0]) for v in b['via']]+[(b['lon'],b['lat'])]
        for p,q in zip(pts,pts[1:]):
            out.append((min(p[0],q[0])-m,max(p[0],q[0])+m,min(p[1],q[1])-m,max(p[1],q[1])+m))
    return out
# Extra areas a trip's road may need that its current points don't reach,
# [west, east, south, north]: old Route 66's loop north through Peach Springs.
EXTRA = {'route66': [(-113.95, -112.75, 35.05, 35.75)]}
ALL={t['id']:boxes(t) + EXTRA.get(t['id'], []) for t in trips
     if not os.environ.get('ROAD_TRIPS') or t['id'] in os.environ['ROAD_TRIPS'].split(',')}
def hits(rg, bxs):
    _,_,_,x0,x1,y0,y1=rg
    return any(not(x1<b[0] or x0>b[1] or y1<b[2] or y0>b[3]) for b in bxs)
