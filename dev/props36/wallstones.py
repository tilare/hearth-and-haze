# Where the stones stand out of the plaster inside: in_walls.json, 12 numbers per stone (three rows of a transform).
# None may float, reach around a corner of the wall, touch another or anything in the room.
# First `bash build39.sh dump39` (all surfaces of the room), then `bash np.sh props36/wallstones.py [--write]`, then `bash made36.sh room`.
# Stones that touch something are cut back, or left out; empty places are filled up to HOW_MANY.
import json,math,os,sys
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)); F=os.path.join(D,'in_walls.json'); HOW_MANY=265
SIDE=math.radians(15); FLAT=5.5*math.cos(SIDE/2); HALF=5.5*math.sin(SIDE/2)       # the wall has 24 flat sides, the first one beside the middle of the arch
ROOM=.022; CORNER=.035; DEEP=.575       # joints between stones, to the corner, and how far a stone reaches from its middle (walls() in make_room.py makes them 1.15 as thick)
HOLES=[(0,1.75,-1,3.95),(-3,1.15,.75,3.15),(3,1.15,.75,3.15),(12.5,.93,0,2.86)]       # arch, windows and the niche of the orb: side they are centered before, half width, from, to
SKIP=('Shell','WallStones','Structure/Seam','Floor','Cobweb','/Arm/','Arm_','Skeleton','CatchModel','Flames','/Beam','/Wave','/Thread','Mirror/Glass','Portal')
def out(s): g=(s+.5)*SIDE; return np.array([math.sin(g),0,-math.cos(g)]),np.array([math.cos(g),0,math.sin(g)])      # away from the middle of the room, and clockwise
class Stone:
    def __init__(s,side,u,v,w,h,t,d,key): s.side,s.u,s.v,s.w,s.h,s.t,s.d,s.key=side%24,u,v,w,h,t,d,key
    def row(s):
        n,a=out(s.side); o=n*s.d+a*s.u+np.array([0,s.v,0]); return [round(float(x),6) for r in range(3) for x in(a[r]*s.w,s.h*(r==1),n[r]*s.t,o[r])]
def read():
    S=[]
    for key,a in json.load(open(F)).items():
        for m in np.array(a).reshape(-1,3,4):
            o=m[:,3]; w,h,t=np.linalg.norm(m[:,:3],axis=0); side=int(math.floor(math.atan2(o[0],-o[2])/SIDE)); n,a=out(side); z=m[:,2]/t; true=abs(z@n)>.9995
            S.append((Stone(side,float(o@a),float(o[1]),w,h,t,float(o@n),key),true))
    return S
def floats(q): return q.d+q.t*DEEP<FLAT+.012
def hole(q):
    for c,half,lo,hi in HOLES:
        a=((q.side+.5-c+12)%24-12)*2*HALF+q.u
        if abs(a)<half+q.w/2 and lo-q.h/2<q.v<hi+q.h/2: return True
    return False
def near(a,b): return a.side==b.side and abs(a.u-b.u)<(a.w+b.w)/2+ROOM and abs(a.v-b.v)<(a.h+b.h)/2+ROOM
names,_=json.load(open(os.path.join(D,'..','isolated','room39.json'))); T=np.fromfile(os.path.join(D,'..','isolated','room39.bin'),'<f4').reshape(-1,3,3); pts=[]; who=[]; i=0
for k,(n,c) in enumerate(names):
    t=T[i//3:(i+c)//3]; i+=c
    if any(x in n for x in SKIP): continue
    t=t[(np.hypot(t[:,:,0],t[:,:,2]).max(1)>5.1)&(np.hypot(t[:,:,0],t[:,:,2]).min(1)<9)]
    if not len(t): continue
    L=np.maximum(np.linalg.norm(t[:,1]-t[:,0],axis=1),np.maximum(np.linalg.norm(t[:,2]-t[:,0],axis=1),np.linalg.norm(t[:,2]-t[:,1],axis=1))); steps=np.ceil(L/.012).astype(int).clip(1,300)
    for m in np.unique(steps):
        w=t[steps==m]; a,b=np.meshgrid(np.arange(m+1),np.arange(m+1),indexing='ij'); s=a+b<=m; a,b=a[s]/m,b[s]/m
        p=(w[:,None,0]+(w[:,1]-w[:,0])[:,None]*a[None,:,None]+(w[:,2]-w[:,0])[:,None]*b[None,:,None]).reshape(-1,3); p=p[(np.hypot(p[:,0],p[:,2])>5.1)&(np.hypot(p[:,0],p[:,2])<5.6)]; pts.append(p); who.append(np.full(len(p),k))
pts=np.concatenate(pts); who=np.concatenate(who); g=np.arctan2(pts[:,0],-pts[:,2]); side=np.floor(g/SIDE).astype(int)%24; IN=[]
for s in range(24): n,a=out(s); k=side==s; p=pts[k]; IN.append((p@a,p[:,1],p@n,who[k]))
def touched(q,room=.012):
    u,v,d,w=IN[q.side]; return (np.abs(u-q.u)<q.w/2+room)&(np.abs(v-q.v)<q.h/2+room)&(d>q.d-q.t*DEEP-.008)&(d<FLAT+.03)
def name(q,h): return sorted({names[k][0].replace('TowerRoom/','') for k in np.unique(IN[q.side][3][h])})
def cut_back(q):
    # the largest part of the stone that is free: from one of its four sides
    h=touched(q)
    if not h.any(): return True
    u,v=IN[q.side][0][h],IN[q.side][1][h]; best=None
    for side,(a,b,lo,hi) in dict(l=(u.max()+.016,q.u+q.w/2,q.v-q.h/2,q.v+q.h/2),r=(q.u-q.w/2,u.min()-.016,q.v-q.h/2,q.v+q.h/2),b=(q.u-q.w/2,q.u+q.w/2,v.max()+.016,q.v+q.h/2),t=(q.u-q.w/2,q.u+q.w/2,q.v-q.h/2,v.min()-.016)).items():
        if b-a>.17 and hi-lo>.15 and (b-a>.8*(hi-lo)) and (best is None or (b-a)*(hi-lo)>best[0]): best=((b-a)*(hi-lo),a,b,lo,hi)
    if not best: return False
    _,a,b,lo,hi=best; q.u,q.w,q.v,q.h=(a+b)/2,b-a,(lo+hi)/2,hi-lo; return True
def bad(q,others): return floats(q) or hole(q) or abs(q.u)+q.w/2>HALF-CORNER+.02 or touched(q,0).any() or any(near(q,o) for o in others)
if __name__=='__main__':
    S=[]; count=dict(turned=0,left_out=0,cut=0)
    for q,true in read():
        if not true or floats(q) or hole(q): count['turned']+=1; continue
        over=abs(q.u)+q.w/2-(HALF-CORNER)
        if over>0: q.w-=over; q.u-=math.copysign(over/2,q.u)
        was=(q.w,q.h); h=touched(q); what=name(q,h) if h.any() else ''
        if not cut_back(q) or q.w<.16 or any(near(q,o) for o in S): count['left_out']+=1; print('out',round(math.degrees((q.side+.5)*SIDE)),round(q.v,2),what); continue
        if (q.w,q.h)!=was: count['cut']+=1; print('cut',round(math.degrees((q.side+.5)*SIDE)),round(q.v,2),what)
        S.append(q)
    rng=np.random.default_rng(43); old=list(S); new=0
    for turn in range(60000):
        if len(S)>=HOW_MANY: break
        m=old[rng.integers(len(old))]; w=rng.uniform(.26,.56) if turn<30000 else rng.uniform(.20,.40); h=.262 if turn<30000 else rng.uniform(.17,.262); L=HALF-CORNER-w/2
        q=Stone(int(rng.integers(24)),rng.uniform(-L,L),.2+.31*int(rng.integers(13)),w,h,m.t,m.d,'12'[int(rng.integers(2))])
        if bad(q,S) or touched(q).any(): continue
        S.append(q); new+=1
    print(count,'new',new,'now',len(S),'wrong',sum(bad(q,[o for o in S if o is not q]) for q in S))
    if '--write' in sys.argv: json.dump({k:[x for q in S if q.key==k for x in q.row()] for k in '12'},open(F,'w'))
