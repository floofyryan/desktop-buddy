"""Boxes around each trip leg, padded a little: the area to fetch roads for."""
import json
import os

S = os.environ.get('ROAD_CACHE', 'road_cache')
trips=json.load(open(S+'/trips.json'))
M=0.25
def boxes(trip):
    out=[]
    st=trip['stops']
    for a,b in zip(st,st[1:]):
        pts=[(a['lon'],a['lat'])]+[(v[1],v[0]) for v in b['via']]+[(b['lon'],b['lat'])]
        for p,q in zip(pts,pts[1:]):
            out.append((min(p[0],q[0])-M,max(p[0],q[0])+M,min(p[1],q[1])-M,max(p[1],q[1])+M))
    return out
ALL={t['id']:boxes(t) for t in trips}
def hits(rg, bxs):
    _,_,_,x0,x1,y0,y1=rg
    return any(not(x1<b[0] or x0>b[1] or y1<b[2] or y0>b[3]) for b in bxs)
