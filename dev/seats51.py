# The rocking chair may not stand further out than z -6.86, or nobody gets past the telescope.
# Looks for places for the two chairs and the lantern's table on the balcony: after seats51.gd,
# "$BLENDER" --background --python dev/seats51.py. Real shapes, the rocking chair in every tilt it can reach.
import json,os,math,numpy as np
from mathutils.kdtree import KDTree
from mathutils import Vector
D=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'isolated','seats51.json')))
def thin(p,g=.025): p=np.asarray(p,float); return p[np.unique(np.round(p/g).astype(int),axis=0,return_index=True)[1]]
P={k:thin(v) for k,v in D.items() if v}
def tree(p):
    t=KDTree(len(p)); [t.insert(q,i) for i,q in enumerate(p)]; t.balance(); return t
R=1.15; rolls=[]
for a in(-.24,-.12,0,.12,.24):
    p=P['rock']; y,z=p[:,1]-R,p[:,2]; rolls.append(np.stack([p[:,0],y*math.cos(a)-z*math.sin(a)+R,y*math.sin(a)+z*math.cos(a)+R*a],1))
rock=thin(np.concatenate(rolls),.035); chair=thin(P['chair'],.03); table=thin(P['table'],.03)
low=lambda p:p[p[:,1]>.03]
still={k:tree(low(P[k])) for k in('lemon','rail','posts','wall','scope','planter','rod','line','sock1','sock2','sock3') if k in P}
def put(p,x,z,yaw): a=math.radians(yaw); c,s=math.cos(a),math.sin(a); return np.stack([p[:,0]*c+p[:,2]*s+x,p[:,1],-p[:,0]*s+p[:,2]*c+z],1)
def gap(p,t,enough=9): 
    m=enough
    for q in p: 
        d=t.find(Vector(q))[2]
        if d<m: m=d
    return m
def edge(p): # only the outline counts
    keep=[]
    for y in np.unique(np.round(p[:,1]/.12)):
        q=p[np.round(p[:,1]/.12)==y]; a=np.round(np.arctan2(q[:,2]-q[:,2].mean(),q[:,0]-q[:,0].mean())/.09); r=np.hypot(q[:,2]-q[:,2].mean(),q[:,0]-q[:,0].mean()); o=np.lexsort((-r,a)); keep.append(q[o][np.unique(a[o],return_index=True)[1]])
    return np.concatenate(keep)
rock,chair=low(edge(rock)),low(edge(chair)); T=tree(low(table)); te=low(edge(table)); print('POINTS',len(rock),len(chair),len(te))
def report(r,t,c):
    a,b,u=put(rock,*r),put(chair,*c),put(te,*t,0); tt=tree(u); out={'rock-table':gap(a,tt),'chair-table':gap(b,tt),'rock-chair':gap(a,tree(b))}
    for k,s in still.items(): out['rock-'+k],out['chair-'+k],out['table-'+k]=gap(a,s),gap(b,s),gap(u,s)
    return {k:round(v,3) for k,v in sorted(out.items(),key=lambda q:q[1])[:9]}
print('NOW',report((1.36,-6.72,180),(1.87,-6.5),(2.36,-6.64,205)))
hard=[s for k,s in still.items()]; rng=np.random.default_rng(1)
def worst(v):
    rx,rz,ry,tx,tz,cx,cz,cy=v; a,b,u=put(rock,rx,rz,ry),put(chair,cx,cz,cy),put(te,tx,tz,0); tt=tree(u); m=.2; m=gap(a,tt,m); m=gap(b,tt,m); m=gap(a,tree(b),m)
    if m<best[0]-.05: return m
    for s in hard: m=min(m,gap(a,s,m),gap(b,s,m),gap(u,s,m))
    # the rocking chair stays out of the way through the arch, the chairs look at the valley
    left=a[:,0].min(); side=max(0,abs(rz-cz)-.2)+max(0,-6.86-rz)+max(0,-6.98-cz)+max(0,math.hypot(tx-rx,tz-rz)-.86)+max(0,math.hypot(tx-cx,tz-cz)-.80); return m-3*max(0,.86-left)-2*side-.01*(max(0,abs(ry-177)-6)+max(0,abs(cy-200)-14))
best=[-9,None]; V=np.array([.08,.10,4,.08,.10,.08,.10,6.])
for start in range(8):
    v=np.array([1.25,-6.85,174,1.93,-6.46,2.43,-6.95,203.])+rng.normal(size=8)*V*.6; b=[-9,v]; 
    for i in range(260):
        w=b[1]+rng.normal(size=8)*V*(.9*.993**i)*(rng.random(8)<.5); best_=best[0]; best[0]=b[0]; m=worst(w); best[0]=best_
        if m>b[0]: b=[m,w]
    print('TRY',round(b[0],3),np.round(b[1],2),flush=True)
    if b[0]>best[0]: best=b
v=best[1]; print('BEST',np.round(v,3).tolist(),report(v[:3],v[3:5],v[5:]))
