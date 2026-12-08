import math, json
from PIL import Image
from gen3 import *
W,H=COLS*TILE,ROWS*TILE
def hx(s): s=s.lstrip('#'); return tuple(int(s[i:i+2],16) for i in (0,2,4))
BASE={'grass':'#d3d3a0','wood':'#c3cf92','pine':'#b4c79a','hills':'#d9cfa4','mountain':'#cfc6c6','heath':'#d3c4cd','irish':'#cfd6a8'}
DUNE='#e8dcaa';SEA='#78a8bd';SEAN='#90bccb';RIV='#a8cdd8';SHAD='#3f6f8a';OUT='#3a3226';WAVE='#9cc4d2'
img=[[hx(SEA)]*W for _ in range(H)]
def px(x,y,c):
    if 0<=x<W and 0<=y<H: img[y][x]=hx(c) if isinstance(c,str) else c
def rect(x,y,w,h,c):
    for j in range(h):
        for i in range(w): px(x+i,y+j,c)
def art(rows,pal,cx,by):
    w=len(rows[0]);h=len(rows)
    ox=cx-w//2;oy=by-h
    for j,r in enumerate(rows):
        for i,ch in enumerate(r):
            if ch!='.': px(ox+i,oy+j,pal[ch])
TREE=(['..00..','.0110.','011210','011110','.0110.','..33..'],{'0':'#2f4d33','1':'#6e9b57','2':'#a9cb7c','3':'#5b4228'})
TREE2=(['..00..','.0110.','011110','011110','.0110.','..33..'],{'0':'#2f4d33','1':'#7aa85f','2':'#a9cb7c','3':'#5b4228'})
PINE=(['..0..','.010.','.010.','01110','01210','01110','..3..'],{'0':'#27473b','1':'#4f8466','2':'#7fb08b','3':'#5b4228'})
HILL=(['..000..','.01210.','0111110','0000000'],{'0':'#6b4a2b','1':'#c98f5a','2':'#e8bd8c'})
PEAK=(['...0...','..020..','..020..','.01110.','0111110','0000000'],{'0':'#4b4658','1':'#8c869c','2':'#f4f2f7'})
HOUSE=(['..R..','.RRR.','WWWWW','WWDWW'],{'R':'#a4543a','W':'#efe3c4','D':'#5b4228'})
def cbiome(fx,fy):
    lon,lat=m2ll((fx+.5)*CELL,(fy+.5)*CELL)
    best=None;bd=9
    for z in ZONES:
        d=math.hypot((lon-z[0])*0.6,lat-z[1])/z[2]
        if d<1 and d<bd: bd=d;best=z[3]
    if best:
        if bd>0.6 and hn(fx,fy,3)<0.45: return 'grass'
        return best
    return 'grass'
# place cells
snap=[]
def snapto(lon,lat):
    x,y=ll2m(lon,lat);fx=int(x/CELL);fy=int(y/CELL)
    best=None;bd=1e9
    for dy in range(-6,7):
        for dx in range(-6,7):
            gx,gy=fx+dx,fy+dy
            if not landf(gx,gy): continue
            nb=sum(1 for ax in(-1,0,1) for ay in(-1,0,1) if landf(gx+ax,gy+ay))
            if nb<6: continue
            d=dx*dx+dy*dy
            if d<bd: bd=d;best=(gx,gy)
    if best is None: return None
    return best,math.sqrt(bd)
places=[]
for n,lon,lat,rank,kind in PLACES:
    r=snapto(lon,lat)
    if r is None: print('NO SNAP',n); continue
    (gx,gy),d=r
    places.append((n,gx,gy,rank,kind))
    if d>2.5: print('moved',n,round(d,1))
placecells=set()
for n,gx,gy,rank,kind in places:
    for dx in(-1,0,1):
        for dy in(-1,0,1): placecells.add((gx+dx,gy+dy))
# rivers raster to cells
rivercells=set()
rivlines=[]
def seg_px(a,b,wid,col,cellmark=True):
    (x0,y0),(x1,y1)=ll2m(*a),ll2m(*b)
    n=int(max(abs(x1-x0),abs(y1-y0)))+1
    for k in range(n+1):
        t=k/n;x=int(x0+(x1-x0)*t);y=int(y0+(y1-y0)*t)
        if cellmark:
            rivercells.add((x//CELL,y//CELL))
        rivlines.append((x,y,wid,col))
for r in RIVERS:
    for i in range(len(r)-1): seg_px(r[i],r[i+1],2,RIV)
for a,b,w in LAKE_LINES: seg_px(a,b,w,RIV)
def coast(fx,fy): return not landf(fx+1,fy) or not landf(fx-1,fy) or not landf(fx,fy+1) or not landf(fx,fy-1)
# ground
for fy in range(FR):
    for fx in range(FC):
        x=fx*CELL;y=fy*CELL
        tx,ty=fx//2,fy//2
        if landf(fx,fy):
            bm=cbiome(fx,fy) if fk[fy][fx]==0 else 'irish'
            c=BASE[bm]
            if bm=='grass' and coast(fx,fy) and hn(fx,fy,5)<0.5: c=DUNE
            rect(x,y,CELL,CELL,c)
            n=hn(fx,fy,11)
            if n<0.25:
                rect(x+int(hn(fx,fy,12)*2),y+int(hn(fx,fy,13)*2),2,2,tuple(min(255,v+8) for v in hx(c)))
            elif n>0.8:
                rect(x+int(hn(fx,fy,12)*2),y+int(hn(fx,fy,13)*2),2,2,tuple(max(0,v-9) for v in hx(c)))
        else:
            near=any(landf(fx+dx,fy+dy) for dx in range(-2,3) for dy in range(-2,3))
            rect(x,y,CELL,CELL,SEAN if near else SEA)
            if not near and hn(fx,fy,4)<0.3:
                for i,(dx,dy) in enumerate([(0,2),(1,1),(2,2),(3,1)]): px(x+dx,y+dy,WAVE)
# sprites
order=[]
for fy in range(FR):
    for fx in range(FC):
        if not landf(fx,fy): continue
        tx,ty=fx//2,fy//2
        bm=cbiome(fx,fy) if fk[fy][fx]==0 else 'irish'
        if (fx,fy) in rivercells or (fx,fy) in placecells: continue
        cst=coast(fx,fy)
        r=hn(fx,fy,2);jx=int(hn(fx,fy,22)*3)-1;jy=int(hn(fx,fy,23)*2)
        cx=fx*CELL+2+jx;by=fy*CELL+CELL+jy
        x=fx*CELL;y=fy*CELL
        if bm=='wood' and not cst and r<0.8: art(*(TREE if r<0.4 else TREE2),cx,by)
        elif bm=='pine' and not cst and r<0.8: art(*PINE,cx,by)
        elif bm=='hills' and not cst and r<0.3: art(*HILL,cx,by)
        elif bm=='mountain' and not cst and r<0.42: art(*(PEAK if r<0.3 else HILL),cx,by)
        elif bm=='heath':
            for i in range(4): px(x+int(hn(fx,fy,30+i)*4),y+int(hn(fx,fy,40+i)*4),'#9a6fa8')
            if r<0.3: px(x+int(hn(fx,fy,50)*4),y+int(hn(fx,fy,51)*4),'#d6b84a')
        elif bm in('grass','irish') and not cst:
            if r<0.06: art(*TREE2,cx,by)
            elif r<0.30:
                for i in range(2): px(x+int(hn(fx,fy,60+i)*4),y+1+int(hn(fx,fy,70+i)*3),'#a5b878')
            elif r<0.42:
                px(x+int(hn(fx,fy,80)*4),y+int(hn(fx,fy,81)*4),'#f2ecd0' if r<0.36 else '#e6c35a')
            if bm=='grass' and 0.45<r<0.6:
                rect(x,y+2,4,1,'#c1c98c')
# rivers, lakes
for x,y,w,c in rivlines:
    # only draw over land or near coast
    if landf(x//CELL,y//CELL) or True:
        rect(x,y,w,w,c)
for poly in LAKE_POLYS:
    for y in range(H):
        for x in range(W):
            lon,lat=m2ll(x,y)
            if inside(lon,lat,poly): px(x,y,RIV)
# coast outline & shadow
for fy in range(FR):
    for fx in range(FC):
        x=fx*CELL;y=fy*CELL
        if landf(fx,fy):
            if not landf(fx,fy-1): rect(x,y,CELL,1,OUT)
            if not landf(fx,fy+1): rect(x,y+CELL-1,CELL,1,OUT)
            if not landf(fx-1,fy): rect(x,y,1,CELL,OUT)
            if not landf(fx+1,fy): rect(x+CELL-1,y,1,CELL,OUT)
        else:
            if landf(fx,fy-1): rect(x,y,CELL,1,SHAD)
            if landf(fx-1,fy): rect(x,y,1,CELL,SHAD)
# houses
for n,gx,gy,rank,kind in places:
    cx=gx*CELL+2;cy=gy*CELL+3
    cnt={1:5,2:3,3:2,4:1}[rank]
    offs=[(0,0),(-5,2),(5,1),(-3,-3),(4,-3)]
    for i in range(cnt):
        ox,oy=offs[i]; art(*HOUSE,cx+ox,cy+oy+3)
out=Image.new('RGB',(W,H))
out.putdata([p for r in img for p in r])
out.save('lod_full.png')
json.dump([(n,gx,gy,rank,kind) for n,gx,gy,rank,kind in places],open('places_snapped.json','w'))
def crop(name,lon,lat,w=60,h=48,s=10):
    x,y=ll2m(lon,lat);x=int(x);y=int(y)
    c=out.crop((x-w//2,y-h//2,x+w//2,y+h//2)).resize((w*s,h*s),Image.NEAREST);c.save(name)
crop('c_scot.png',-4.2,57.0,80,60,8)
crop('c_sw.png',-3.3,51.0,80,60,8)
crop('c_ne.png',-1.5,54.0,80,60,8)
out.resize((W*3,H*3),Image.NEAREST).save('lod_full3.png')
