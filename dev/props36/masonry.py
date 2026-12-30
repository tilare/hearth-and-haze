# Hewn stones, paving and flat reliefs, after "from masonry import *". Colors: cool grays with a hint of plum, no two
# stones alike; edges softened by age, never broken.
from carve import *
from mathutils.geometry import delaunay_2d_cdt
ROCKS=(('6f6878','9b92a2'),('7b7280','a89eac'),('655f70','8f8799'),('807680','aca1a6'),('6a6a7a','9498a8'),('867c84','b4a9ac')); MOSS=('46532f','6f7d46')
def rock(seed,k=1.,moss=0.,pick_=None,foot=0.):
    # one stone's own color. moss: how much of it, on what looks up; foot: darker toward the ground
    r=np.random.default_rng(int(abs(seed))*13+5); h,h2=ROCKS[int(r.integers(len(ROCKS))) if pick_ is None else pick_]; j=r.uniform(.86,1.14)*k; o=r.uniform(0,60,3); d=unit(r.normal(0,1,3))
    def f(p):
        q=p+o; e=max(float(np.ptp(p,0).max()),.05); t=(p-p.mean(0))@d/e; c=mix(flatc(p,h),flatc(p,h2),sm(.25,.78,noise3(q*7,3)+t*.35))*(.86+.28*noise3(q*24,5))[:,None]
        c=mix(c,c*V(1.10,1.0,.90),.6*sm(.5,.75,noise3(q*4.3,8)))      # a warm breath here and there
        if foot: c=c*(1-foot*sm(p[:,1].min()+.10,p[:,1].min(),p[:,1]))[:,None]
        if moss: m=moss*sm(.52,.70,noise3(p*3.1,21)*.65+noise3(p*17,22)*.35); c=mix(c,mix(flatc(p,MOSS[0]),flatc(p,MOSS[1]),noise3(p*60,23)),np.clip(m,0,.9))
        return c*j
    return f
def hewn(size,seed=0,n=8,bevel=.35,rough=1.,back=True):
    # a stone whose edges are worn unevenly
    p=stone(size,seed,n,bevel,rough*.55,back); h=np.array(size,float)/2; r=min(h.min()*.95,bevel*h.min()*1.2); q=p.v/h; e=np.sort(np.abs(q),1)[:,1]; o=seed*2.17
    a=noise3(p.v*V(9,9,9)+o,2); b=noise3(p.v*26+o,4); w=sm(.70,.98,e); d=unit(p.v-np.clip(p.v,-(h-r),h-r)+1e-9)
    p.v=p.v-d*((w*sm(.50,.85,a)*.45*r)+w*(b-.5)*.22*r)[:,None]+p.n*0; return p
def seg(p,a,b): d=b-a; t=np.clip(((p-a)@d)/max(d@d,1e-12),0,1); return np.linalg.norm(p-a-t[:,None]*d,axis=1)
def depth(P,xy):
    # how deep points lie inside an outline (below 0: outside)
    P=np.asarray(P,float); best=np.full(len(xy),9.); ins=np.zeros(len(xy),bool)
    for a,b in zip(P,np.roll(P,-1,0)):
        best=np.minimum(best,seg(xy,a,b)); c=(a[1]>xy[:,1])!=(b[1]>xy[:,1])
        if c.any(): ins^=c&(xy[:,0]<(b[0]-a[0])*(xy[:,1]-a[1])/(b[1]-a[1]+1e-15)+a[0])
    return np.where(ins,best,-best)
def ccw(P): P=np.asarray(P,float); return P if (P[:,0]*np.roll(P[:,1],-1)-np.roll(P[:,0],-1)*P[:,1]).sum()>0 else P[::-1]
def area(P): return abs((P[:,0]*np.roll(P[:,1],-1)-np.roll(P[:,0],-1)*P[:,1]).sum())/2
def inner(P): e=np.roll(P,-1,0)-np.roll(P,1,0); return unit(np.stack([-e[:,1],e[:,0]],1))
def tile(P,top,step=.05,rings=(.002,.005,.009,.015,.024),lines=(),groove=(.0045,.0022),drop=.03,seed=0):
    # an outline of x,y filled with points, looking to +Z; top(xy,d,l) is its height, d the distance to the rim and l the
    # depth inside the nearest of `lines` (outlines of inlays, along which the mesh is cut). Returns it with .d and .l
    P=ccw(P); pts=[P]; N=inner(P); rng=np.random.default_rng(seed)
    for o in rings: q=P+N*o; pts.append(q[depth(P,q)>=o*.93])
    loops=[(0,len(P))]; L=[ccw(np.asarray(l,float)) for l in lines]; at_=sum(map(len,pts))
    for l in L:
        loops.append((at_,len(l))); pts.append(l); at_+=len(l)
        for o in groove:
            for s in(-1,1): q=l+inner(l)*o*s; e=depth(l,q)*s; q=q[e>=o*.9]; pts.append(q); at_+=len(q)
    lo,hi=P.min(0),P.max(0); X,Y=np.meshgrid(np.arange(lo[0],hi[0],step),np.arange(lo[1],hi[1],step*.87)); X=X+(np.arange(len(X))%2)[:,None]*step/2; g=np.stack([X.ravel(),Y.ravel()],1); g=g+rng.uniform(-.2,.2,g.shape)*step
    if len(g):
        k=depth(P,g)>(rings[-1] if rings else 0)+step*.35
        for l in L: k&=np.abs(depth(l,g))>max(groove)+step*.12
        pts.append(g[k])
    xy=np.concatenate(pts); E=[(s+i,s+(i+1)%m) for s,m in loops for i in range(m)]; r=delaunay_2d_cdt([Vector(q) for q in xy],E,[],0,1e-6); v=np.array([q[:] for q in r[0]]); f=np.array([t for t in r[2] if len(t)==3]); f=f[depth(P,v[f].mean(1))>0]
    d=np.maximum(depth(P,v),0); l=np.full(len(v),-9.)
    for q in L: l=np.maximum(l,depth(q,v))
    z=top(v,d,l); w=np.column_stack([v,z]); edge=[a for a in range(len(v)) if d[a]<1e-5]; near={i:min(edge,key=lambda a:((v[a]-P[i])**2).sum()) for i in range(len(P))}; k=len(w); m=len(P)
    w=np.concatenate([w,np.column_stack([P,np.full(m,z[edge].min()-drop)])]); side=[]
    for i in range(m): j=(i+1)%m; a,b=near[i],near[j]; side+=[(k+i,k+j,b),(k+i,b,a)] if a!=b else [(k+i,k+j,b)]
    a,b,c=w[f[:,0]],w[f[:,1]],w[f[:,2]]; up=np.cross(b-a,c-a)[:,2]>0; f=np.where(up[:,None],f,f[:,::-1]); f=np.concatenate([f,np.array(side)]); n=np.zeros_like(w); c=np.cross(w[f[:,1]]-w[f[:,0]],w[f[:,2]]-w[f[:,0]])
    for i in range(3): np.add.at(n,f[:,i],c)
    d=np.concatenate([d,np.zeros(m)]); l=np.concatenate([l,np.full(m,-9.)]); p=Piece(w,unit(n),f[:,::-1],np.clip(1-d/.016,0,1)*.6,(1,0,0),'sheet'); p.d=d; p.l=l; return p
def worn(b=.011,wave_=.0022,seed=0,dip=0.):
    # the top of a paving stone: a round rim, a surface that feet have smoothed
    def f(v,d,l): t=np.clip(d/b,0,1); q=np.column_stack([v,0*d+seed*.7]); return -b*(1-np.sqrt(np.maximum(1-(1-t)**2,0)))+wave_*(noise3(q*5,2)-.5)*2*t+wave_*.5*(noise3(q*21,3)-.5)*t-dip*np.exp(-((l)/.0022)**2)
    return f
def soften(P,k=2):
    for _ in range(k): P=(np.roll(P,1,0)+2*P+np.roll(P,-1,0))/4
    return P
def paver(P,joint=.013,seed=0,step=.02):
    # an outline drawn in by half a joint, with round corners and a slightly unsteady hand; None if nothing is left
    P=soften(np.array(dense(ccw(P),step))); N=inner(P); o=joint/2+.003*(noise3(np.column_stack([P*8,0*P[:,0]+seed]),4)-.3); q=P+N*o[:,None]; q=q[depth(P,q)>=o*.9]
    return q if len(q)>8 and area(q)>.0045 else None
def trim(P,f):
    # what is left of an outline where f(xy) is below 0; along the cut it follows f
    P=np.array(dense(ccw(P),.015)); s=f(P)<0
    if s.all(): return P
    if not s.any(): return None
    P=np.roll(P,-int(np.argmax(~s)),0); s=f(P)<0; o=[]; n=len(P); g=lambda q:np.stack([(f(q+e)-f(q-e))/2e-4 for e in(V(1e-4,0),V(0,1e-4))],1)
    def onto(q):
        for _ in range(8): G=g(q); q=q-(f(q)/np.maximum((G*G).sum(1),1e-6))[:,None]*G
        return q
    runs=[]; i=0
    while i<n:
        if s[i]:
            j=i
            while j+1<n and s[j+1]: j+=1
            runs.append((i,j)); i=j+1
        else: i+=1
    ends=[(onto((P[a]+P[a-1])[None]/2)[0],onto((P[b]+P[(b+1)%n])[None]/2)[0]) for a,b in runs]
    for k,(a,b) in enumerate(runs):
        o+=[ends[k][0]]+list(P[a:b+1])+[ends[k][1]]; to=ends[(k+1)%len(runs)][0]; e=ends[k][1]; m=max(1,int(np.linalg.norm(to-e)/.02)); q=np.array([e+(to-e)*t for t in np.linspace(0,1,m+1)[1:-1]]); 
        if len(q): o+=list(onto(q))
    return np.array(o)
def arc_(c,r0,r1,a0,a1):
    # a piece of a ring, angles in degrees clockwise from north; x and -z of the room
    G=lambda r,a,b:[(c[0]+math.sin(g)*r,-c[2]+math.cos(g)*r) for g in np.radians(np.linspace(a,b,max(2,int(abs(b-a)*math.pi/180*r/.03)+1)))]; return np.array(G(r1,a0,a1)+G(r0,a1,a0))
def lay(p,y=0.): q=at(p,(0,y,0),(-90,0,0)); q.d,q.l=p.d,p.l; return q           # from a plan to the floor
def pillow(h,b): return lambda v,d,l:h*np.sqrt(np.maximum(1-(1-np.clip(d/b,0,1))**2,0))
def circle(r,n=40,c=(0,0)): return [(c[0]+math.cos(i*TAU/n)*r,c[1]+math.sin(i*TAU/n)*r) for i in range(n)]
def turned_(P,a,o=(0,0),k=1.): c,s=math.cos(math.radians(a)),math.sin(math.radians(a)); P=np.array(P,float)*k; return np.stack([P[:,0]*c-P[:,1]*s+o[0],P[:,0]*s+P[:,1]*c+o[1]],1)
def old_brass(h='a87c38',h2='6b4a22'):
    # polished where hands and cloths reach, dark in the creases
    return lambda p:mix(flatc(p,h2),flatc(p,h),sm(.2,.7,noise3(p*60,3)))
