import math, sys
from PIL import Image, ImageDraw
from mapdata import *
COLS,ROWS=44,56; TILE=8; FINE=2; CELL=TILE//FINE
FC,FR=COLS*FINE,ROWS*FINE
K=0.5807; S=COLS/(12.8*K)
def ll2m(lon,lat): return ((lon+10.8)*K*S*TILE,(59.2-lat)*S*TILE)
def m2ll(x,y): return (x/(TILE*K*S)-10.8, 59.2-y/(TILE*S))
def inside(lon,lat,p):
    c=False
    for i in range(len(p)):
        a=p[i];b=p[i-1]
        if (a[1]>lat)!=(b[1]>lat) and lon<(b[0]-a[0])*(lat-a[1])/(b[1]-a[1])+a[0]: c=not c
    return c
def hn(x,y,s):
    v=math.sin(x*12.9898+y*78.233+s*37.719)*43758.5453
    return v-math.floor(v)
# fine kind: 0 GB,1 IE,2 sea
fk=[[2]*FC for _ in range(FR)]
for fy in range(FR):
    for fx in range(FC):
        lon,lat=m2ll((fx+.5)*CELL,(fy+.5)*CELL)
        for poly,k in LAND_POLYS:
            if inside(lon,lat,poly): fk[fy][fx]=k;break
# coarse tile
tk=[[2]*COLS for _ in range(ROWS)]
for ty in range(ROWS):
    for tx in range(COLS):
        cs=[fk[ty*2+j][tx*2+i] for j in range(2) for i in range(2)]
        land=[c for c in cs if c<2]
        if len(land)>=2: tk[ty][tx]=1 if land.count(1)>len(land)/2 else 0
def landf(fx,fy):
    return 0<=fx<FC and 0<=fy<FR and fk[fy][fx]<2
def biome(tx,ty):
    lon,lat=m2ll((tx+.5)*TILE,(ty+.5)*TILE)
    best=None;bd=9
    for z in ZONES:
        d=math.hypot((lon-z[0])*0.6,lat-z[1])/z[2]
        if d<1 and d<bd: bd=d;best=z[3]
    if best:
        if bd>0.7 and hn(tx,ty,3)<0.4: return 'grass'
        return best
    return 'grass'
if __name__=='__main__':
    bad=[]
    for n,lon,lat,*_ in PLACES+[(n,lo,la) for n,lo,la in REGIONS]:
        x,y=ll2m(lon,lat); fx=int(x/CELL); fy=int(y/CELL)
        ok=landf(fx,fy) and all(landf(fx+dx,fy+dy) for dx in(-1,0,1) for dy in(-1,0,1))
        if not ok: bad.append((n,landf(fx,fy)))
    print('not safely on land:',bad)
    print('land fine cells',sum(1 for r in fk for c in r if c<2))
