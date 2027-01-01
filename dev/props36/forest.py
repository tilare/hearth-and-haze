# Where every tree and shrub of the valley stands (54 in TECHNICAL.md). Only numpy. Called by dev/forest.sh, after the ground and the mountains.
#   woods with an edge of shrubs and leaves, firs further up and out; single oaks in the meadows; willows by the water; an avenue; orchards;
#   hedges along the fields; a few in yards. Nothing on roads, fields, farms, the river, or between the telescope and what it looks at.
# Writes out_slim/forest.* for dev/forest113.gd, and woods.bin for ground.py maps.
import os,sys,re,json,math,glob
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,D); import terrain as G; from sectors import slice_of
from trees import Tree,models
O=os.path.join(D,'out_slim'); P=os.path.join(D,'..','..'); sm=G.sm; EYE=np.array([0,1.7,-8.6])
RINGS=[0,105,185,285,395,9999]              # all in one of these rings and slices are drawn at the same level of detail
END=640.; STEP=4.5                          # how far out they stand, and how close in the thick of a wood
KIND=dict(slim=0,full=1,old=2,larch=3,oak=4,maple=5,birch=6,poplar=7,willow=8,apple=9,bush=10,fallen=11)
CONIFER=(0,1,2,3)
rng=np.random.default_rng(113)
_N=1100; _S=2.4; _T=np.fromfile(os.path.join(O,'range_heights.bin'),'f4').reshape(_N,_N)
def mountain(x,z):
    u,v=np.clip((x+_N*_S/2)/_S-.5,0,_N-1.01),np.clip((z+_N*_S/2)/_S-.5,0,_N-1.01); i,j=u.astype(int),v.astype(int); a,b=u-i,v-j
    return (_T[j,i]*(1-a)+_T[j,i+1]*a)*(1-b)+(_T[j+1,i]*(1-a)+_T[j+1,i+1]*a)*b
def ground(x,z): r=np.hypot(x,z); return np.where(r>430,np.maximum(mountain(x,z),G.height(x,z)),G.height(x,z))
def steep(x,z): e=2.; return np.hypot(ground(x+e,z)-ground(x-e,z),ground(x,z+e)-ground(x,z-e))/(2*e)
def free(x,z,wide):
    # room for a crown so many meters wide to each side
    ok=(G.road(x,z)>1.9+wide*.55)&(G.shore(x,z)>1.2+wide*.3)&~G.in_field(x,z,1.6+wide*.7)&(np.hypot(x-G.VILLAGE[0],z-G.VILLAGE[1]-0)>44+wide*.4)&(np.hypot(x-G.MILL[0],z-G.MILL[1])>11+wide)&(np.hypot(x-G.RUIN[0]-1,z-G.RUIN[1])>13+wide*.5)&(np.hypot(x,z)>31)
    for fx,fz,_,_ in G.FARMS: ok&=np.hypot(x-fx,z-fz)>16.5+wide*.6
    for px,pz,w,d,yaw,_ in G.PADDOCKS: t=math.radians(yaw); u,v=(x-px)*math.cos(t)-(z-pz)*math.sin(t),(x-px)*math.sin(t)+(z-pz)*math.cos(t); ok&=(np.abs(u)>w/2+1+wide*.5)|(np.abs(v)>d/2+1+wide*.5)
    ok&=np.hypot(x-G.DOCK[0]+4,z-G.DOCK[1]+2)>7+wide*.5
    ok&=np.hypot(x-G.BALLOON[0],z-G.BALLOON[1])>20+wide*.6          # the balloon needs room on all sides
    for i,r in((1,13),(3,6)): ok&=np.hypot(x-G.HILLS[i][0],z-G.HILLS[i][1])>r+wide*.4
    return ok
out=[]
def plant(kind,x,z,h,wide=1.,gold=None,warm=None):
    x,z,h=np.atleast_1d(np.asarray(x,float)),np.atleast_1d(np.asarray(z,float)),np.atleast_1d(np.asarray(h,float)); n=len(x); kind=np.broadcast_to(np.asarray(kind),n); h=np.broadcast_to(h,n)
    gold=np.zeros(n) if gold is None else np.broadcast_to(gold,n); warm=rng.uniform(0,1,n) if warm is None else np.broadcast_to(warm,n)
    out.append(np.stack([kind,x,z,h,h*np.broadcast_to(wide,n)*rng.uniform(.90,1.12,n),rng.uniform(0,math.tau,n),warm,gold,rng.uniform(0,1,n),rng.uniform(0,1,n)],1))
def golden(x,z,much): return np.clip((G.noise(x,z,37,61)-.62)*1.7,0,.45)*much*rng.uniform(.3,1.2,len(x))+(rng.uniform(0,1,len(x))<.035*much)*rng.uniform(.35,.8,len(x))       # late summer: here and there one has begun
def woods(x,z):
    # 0 open meadow, above .5 forest. Closer to the mountains it closes in.
    r=np.hypot(x,z); a=G.noise(x,z,86,51)*.62+G.noise(x,z,33,52)*.28+G.noise(x,z,13,53)*.10
    a=a+.20*sm(200,360,r)+.12*sm(400,480,r)-.18*sm(105,50,r)
    # farmland lies open: fields, yards, roads, and what one sees of them from the balcony
    open_=np.zeros(np.shape(x))
    for fx,fz,fw,fd,_,_ in G.FIELDS: open_=np.maximum(open_,sm(46,14,np.hypot(x-fx,z-fz)-max(fw,fd)*.4))
    for fx,fz,_,_ in G.FARMS: open_=np.maximum(open_,sm(58,26,np.hypot(x-fx,z-fz)))
    open_=np.maximum(open_,sm(24,7,G.road(x,z))*sm(330,250,r)); open_=np.maximum(open_,sm(95,60,np.hypot(x-G.VILLAGE[0],z-G.VILLAGE[1]))); a=a-.17*open_-.05*sm(260,170,r)
    for hx,hz,hr,_,_ in G.HILLS: a=a-.10*sm(hr*.7,hr*.3,np.hypot(x-hx,z-hz))
    return sm(.42,.66,a)
def forest():
    n=int(END/STEP)+1; i,j=np.meshgrid(np.arange(-n,n+1),np.arange(-n,n+1)); x=((i+.5*(j%2))*STEP+rng.uniform(-.36,.36,i.shape)*STEP).ravel(); z=(j*STEP*.88+rng.uniform(-.36,.36,i.shape)*STEP).ravel(); r=np.hypot(x,z)
    k=r<END; x,z,r=x[k],z[k],r[k]; w=woods(x,z); u=rng.uniform(0,1,len(x)); y=ground(x,z)
    # the further out, the fewer and larger, since nobody can tell them apart there
    thin=1-.40*sm(200,400,r)-.22*sm(400,470,r); keep=(w>.5)&(u<thin*(.62+.38*sm(.5,.9,w))); up=np.where(r>430,y-G.height(x,z),0); ledge=np.maximum(steep(x,z),np.hypot(ground(x+7,z)-ground(x-7,z),ground(x,z+7)-ground(x,z-7))/14); keep&=(up<92)&(np.random.default_rng(7).uniform(0,1,len(x))<1-sm(-14,16,up-24-64*G.noise(x,z,46,54)**1.5)*.95)&(ledge<.80+.12*(G.noise(x,z,19,59)-.5))&(rng.uniform(0,1,len(x))<1-.75*sm(520,END,r))
    x,z,w,r,y=[a[keep] for a in(x,z,w,r,y)]; n=len(x); core=sm(.55,.95,w); wet=sm(38,8,G.shore(x,z))
    fir=sm(.36,.62,G.noise(x,z,64,55)*.75+.25*core+.22*sm(150,330,r)+.02*(y-12)-.35*wet); u=rng.uniform(0,1,n); v=rng.uniform(0,1,n); isfir=u<fir*(.45+.55*core)
    old=G.noise(x,z,48,56); con=np.where(v<.46,KIND['slim'],np.where(v<.80,KIND['full'],KIND['old'])); con=np.where((old>.69)&(v<.72),KIND['larch'],con)
    lea=np.where(v<.36,KIND['oak'],np.where(v<.78,KIND['maple'],KIND['birch'])); lea=np.where((G.noise(x,z,41,57)>.60)&(v<.70),KIND['birch'],lea)
    kind=np.where(isfir,con,lea); h=np.where(isfir,(9.5+9*rng.uniform(0,1,n)**1.4)*(.68+.44*core),rng.uniform(7.5,11.5,n)*(.78+.30*core))*(1+.22*sm(260,460,r))*(.86+.3*G.noise(x,z,24,58))
    ok=free(x,z,h*.18); plant(kind[ok],x[ok],z[ok],h[ok],np.where(isfir[ok],1.18,1.02),np.where(isfir[ok]&(kind[ok]!=3),0,golden(x[ok],z[ok],1.)))
def edges():
    # shrubs and young trees where a wood ends
    m=5200; a=rng.uniform(0,math.tau,m); r=np.sqrt(rng.uniform(34**2,360**2,m)); x,z=np.sin(a)*r,np.cos(a)*r; w=woods(x,z); ok=(w>.22)&(w<.62)&free(x,z,1.2)&(rng.uniform(0,1,m)<.75); x,z=x[ok],z[ok]; v=rng.uniform(0,1,len(x))
    kind=np.where(v<.60,KIND['bush'],np.where(v<.76,KIND['full'],np.where(v<.90,KIND['birch'],KIND['maple']))); h=np.where(kind==KIND['bush'],rng.uniform(1.2,2.6,len(x)),rng.uniform(3.2,6.5,len(x))); plant(kind,x,z,h,1.1,np.where(kind==KIND['full'],0,golden(x,z,.8)))
    # what lies there since the last storm
    m=420; a=rng.uniform(0,math.tau,m); r=np.sqrt(rng.uniform(40**2,300**2,m)); x,z=np.sin(a)*r,np.cos(a)*r; w=woods(x,z); ok=(w>.30)&(w<.56)&free(x,z,4)&(steep(x,z)<.22); x,z=x[ok][:46],z[ok][:46]; plant(KIND['fallen'],x,z,rng.uniform(3.4,5.2,len(x)),1.)
def meadows():
    # single trees and little groups, each with room around it
    m=900; a=rng.uniform(0,math.tau,m); r=np.sqrt(rng.uniform(40**2,330**2,m)); x,z=np.sin(a)*r,np.cos(a)*r; ok=(woods(x,z)<.16)&free(x,z,6); got=[]
    for p in np.stack([x,z],1)[ok]:
        if len(got)<130 and all(np.hypot(*(p-q))>19 for q in got): got.append(p)
    for p in got:
        n=1 if rng.uniform()<.62 else rng.integers(2,5); q=p+(0 if n==1 else rng.normal(0,4.2,(n,2))); q=q.reshape(-1,2); q=q[free(q[:,0],q[:,1],3.5)]; v=rng.uniform(0,1,len(q)); kind=np.where(v<.52,KIND['oak'],np.where(v<.78,KIND['maple'],KIND['birch']))
        if len(q): plant(kind,q[:,0],q[:,1],rng.uniform(7.5,12.5,len(q))*(1 if n==1 else .82),1.08,golden(q[:,0],q[:,1],1.2)); b=p+rng.normal(0,5,(2,2)); b=b[free(b[:,0],b[:,1],1.)]; len(b) and plant(KIND['bush'],b[:,0],b[:,1],rng.uniform(1.0,1.9,len(b)),1.15)
def river():
    L=G.spline(G.RIVER,3.); d=np.gradient(L,axis=0); d/=np.linalg.norm(d,axis=1)[:,None]; c=[]
    for s in(-1,1):
        for k in range(0,len(L),2):
            if rng.uniform()<.52: continue
            q=L[k]+s*np.outer(np.arange(6,40,.5),[-d[k,1],d[k,0]]); e=G.shore(q[:,0],q[:,1]); w=rng.uniform(2.6,7.0); i=np.where(e>w)[0]
            if len(i): c.append(q[i[0]])
    for a in np.arange(0,math.tau,.13):
        if rng.uniform()<.5: q=np.array(G.LAKE[:2])+np.outer(np.arange(1,1.5,.01),[math.sin(a)*G.LAKE[2],math.cos(a)*G.LAKE[3]]); i=np.where(G.shore(q[:,0],q[:,1])>4)[0]; len(i) and c.append(q[i[0]])
    c=np.array(c); r=np.hypot(c[:,0],c[:,1]); c=c[(r<420)&(G.road(c[:,0],c[:,1])>6)&~G.in_field(c[:,0],c[:,1],4)&(np.hypot(c[:,0]-36,c[:,1]+183)>17)&(np.hypot(c[:,0]-G.RUIN[0],c[:,1]-G.RUIN[1])>18)]; v=rng.uniform(0,1,len(c)); kind=np.where(v<.40,KIND['willow'],np.where(v<.62,KIND['birch'],np.where(v<.72,KIND['poplar'],KIND['bush'])))
    h=np.where(kind==KIND['bush'],rng.uniform(1.2,2.4,len(c)),np.where(kind==KIND['willow'],rng.uniform(6.5,9.5,len(c)),rng.uniform(8,12,len(c)))); plant(kind,c[:,0],c[:,1],h,1.08,golden(c[:,0],c[:,1],.8))
def avenue():
    # poplars on both sides of the way to the village, and along the one to the ruin
    for road,lo,hi,gap,off in((0,(-70,-124),(-30,-50),9.5,4.3),(2,(76,-196),(152,-180),12.,4.5)):
        L=G.spline(G.ROADS[road],1.); d=np.gradient(L,axis=0); d/=np.linalg.norm(d,axis=1)[:,None]; s=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(L,axis=0),axis=1))])
        for t in np.arange(4,s[-1]-2,gap):
            k=np.searchsorted(s,t); q=L[k]
            if not(lo[0]<q[0]<hi[0] and lo[1]<q[1]<hi[1]): continue
            for e in(-1,1):
                p=q+e*off*np.array([-d[k,1],d[k,0]])+rng.normal(0,.25,2)
                if G.road(p[:1],p[1:])[0]>3.4 and not G.in_field(p[:1],p[1:],1.6)[0] and G.shore(p[:1],p[1:])[0]>2: plant(KIND['poplar'],p[0],p[1],rng.uniform(10.5,13.5),1.05,rng.uniform(0,.25),.5)
ORCHARDS=[]
def orchards():
    # apple trees in rows, on the best level piece of grass near every farm, and one below the village
    g=np.arange(-260,261.); X,Z=np.meshgrid(g,g); good=(free(X.ravel(),Z.ravel(),2.6)&(steep(X.ravel(),Z.ravel())<.34)).reshape(X.shape)
    for fx,fz,_,_ in list(G.FARMS)+[(G.VILLAGE[0]-10,G.VILLAGE[1]+34,0,0)]:
        best=None
        for a in np.arange(0,math.tau,.2):
            for r in np.arange(21,56,3.):
                for yaw in(0,.5,1.):
                    U,V=np.meshgrid(np.arange(5)*6.2-12.4,np.arange(4)*6.2-9.3); cx,cz=fx+math.sin(a)*r,fz+math.cos(a)*r; x=cx+U*math.cos(yaw)+V*math.sin(yaw); z=cz-U*math.sin(yaw)+V*math.cos(yaw)
                    ok=good[np.clip(np.rint(z+260).astype(int),0,520),np.clip(np.rint(x+260).astype(int),0,520)]
                    for q in ORCHARDS: ok&=np.hypot(x-q[0],z-q[1])>24
                    m=ok.sum()-.10*r
                    if best is None or m>best[0]: best=(m,x[ok],z[ok],cx,cz)
        if best and len(best[1])>=9: x,z=best[1:3]; ORCHARDS.append(best[3:]); n=len(x); plant(KIND['apple'],x+rng.normal(0,.35,n),z+rng.normal(0,.35,n),rng.uniform(4.0,5.4,n),1.12,rng.uniform(0,.12,n),.5)
def yards():
    # beside houses: in the village, at farms, below the ruin
    v=[(*G.LINDEN,7.4,'maple',.10),(-24.5,8.8+4.,5.4,'apple',.1),(28,-19.5,5.6,'birch',.4),(-3.5,-19.0,5.6,'maple',.35),(9.8,-30.5,5.2,'apple',.1),(-26.6,-24.5,6.5,'oak',.15),(26.5,3.6,5.0,'birch',.3),(-8.5,33.5,5.4,'apple',.1),(13.6,31.5,6.4,'oak',.2),(-37.5,9.5,5.5,'birch',.3),(-23.5,-33.5,6.4,'maple',.25),(19.5,-33.8,5.8,'birch',.35),(7.4,-46.,7.,'oak',.1),(37.,3.5,5.4,'apple',.1),(-5.0,14.2,4.6,'apple',.1)]
    for a,b,h,k,g in v: plant(KIND[k],G.VILLAGE[0]+a,G.VILLAGE[1]+b,h,1.,g,.6)
    for x,z,yaw,_ in G.FARMS:
        t=math.radians(yaw)
        for a,b,h,k,g in((-10.5,4,8.5,'oak',.12),(0,-11,7.,'maple',.3)): plant(KIND[k],x+a*math.cos(t)+b*math.sin(t),z-a*math.sin(t)+b*math.cos(t),h,1.,g,.6)
    plant(KIND['oak'],187,-191,9,1.,.7,.8)
def hedges():
    for x,z,w,d,yaw,_ in G.FIELDS:
        a=math.radians(yaw)
        for p,q in(((-w/2-1.4,-d/2-1.2),(w/2+1.4,-d/2-1.2)),((-w/2-1.4,-d/2-1.2),(-w/2-1.4,d/2+1.2))):
            n=int(math.hypot(q[0]-p[0],q[1]-p[1])/1.55); t=np.arange(n+1)/n; u=p[0]+(q[0]-p[0])*t+rng.normal(0,.12,n+1); v=p[1]+(q[1]-p[1])*t+rng.normal(0,.12,n+1); X=x+u*math.cos(a)+v*math.sin(a); Z=z-u*math.sin(a)+v*math.cos(a); ok=(G.road(X,Z)>1.7)&(rng.uniform(0,1,n+1)<.96)
            plant(KIND['bush'],X[ok],Z[ok],rng.uniform(1.35,2.05,ok.sum()),.86,rng.uniform(0,.12,ok.sum()),.35)
def clear_views(q):
    # nothing between the telescope and what it has something to say about, nor before mill and bridge
    y=ground(q[:,1],q[:,2]); goal=[]
    for f in glob.glob(os.path.join(P,'stars/sights/*.tres')):
        m=re.search(r'place = Vector3\(([^)]*)\)',open(f,encoding='utf8').read())
        if m: p=np.array([float(v) for v in m[1].split(',')]); -200<p[1]<0 and goal.append((p,3.))
    goal+=[(np.array([36,-68,-183.]),9.),(np.array([G.MILL[0],-52,G.MILL[1]]),6.),(np.array([G.RUIN[0]-3,-50,G.RUIN[1]]),6.),(np.array([G.BALLOON[0],-62,G.BALLOON[1]]),11.)]; ok=np.ones(len(q),bool)
    for p,r in goal:
        d=p-EYE; L=np.hypot(d[0],d[2]); t=(q[:,1]*d[0]+(q[:,2]-EYE[2])*d[2])/L/L; off=np.abs(q[:,1]*d[2]-(q[:,2]-EYE[2])*d[0])/L; line=EYE[1]+d[1]*t; ok&=~((t>0)&(t<.995)&(off<r*t+q[:,4]*.25)&(y-70+q[:,3]>line-r*t*.6))
    print('FOREST',int((~ok).sum()),'felled for the view'); return q[ok]
def write():
    q=np.concatenate(out); q=clear_views(q); r=np.hypot(q[:,1],q[:,2]); y=ground(q[:,1],q[:,2])-.05-.35*np.clip(steep(q[:,1],q[:,2]),0,1)*np.where(q[:,0]==KIND['bush'],.6,1.)
    S=np.array([slice_of(a,b) for a,b in zip(q[:,1],q[:,2])]); R=np.searchsorted(RINGS,r,side='right')-1; c,s=np.cos(q[:,5]),np.sin(q[:,5]); w,h=q[:,4],q[:,3]; o=np.zeros(len(q))
    B=np.stack([w*c,o,w*s,q[:,1],o,h,o,y,-w*s,o,w*c,q[:,2],q[:,6],q[:,7],q[:,8],q[:,9]],1).astype('f4'); head=[]; raw=[]
    for k in range(len(Tree.all)):
        for i in range(8):
            for j in range(len(RINGS)-1):
                m=(q[:,0]==k)&(S==i)&(R==j)
                if m.any(): head.append([k,i,j,int(m.sum())]); raw.append(B[m].tobytes())
    json.dump(head,open(os.path.join(O,'forest.json'),'w')); open(os.path.join(O,'forest.bin'),'wb').write(b''.join(raw)); np.concatenate([q[:,:5],y[:,None]],1).astype('f4').tofile(os.path.join(O,'woods.bin'))
    tri=[[len(np.concatenate([a[3] for a in L])) if L else 0 for L in T.lods] for T in Tree.all]; print('FOREST',len(q),'in',len(head),'groups:',{T.name:int((q[:,0]==k).sum()) for k,T in enumerate(Tree.all)},'orchards',len(ORCHARDS)); print('FOREST rings',[int((R==j).sum()) for j in range(5)])
if __name__=='__main__': models(); forest(); edges(); meadows(); river(); avenue(); orchards(); yards(); hedges(); write()
