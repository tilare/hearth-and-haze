# For models made by hand: shapes from shapes.py with a material by name, painted like everything else.
# Everything is in the game's own directions (Y up, meters), in the space of the node it goes to.
import json, os, re, sys
from round import *
MAT={}
for f in os.listdir(os.path.join(D,'..','..','materials')):
    if f.endswith('.tres'):
        t=open(os.path.join(D,'..','..','materials',f),encoding='utf8').read(); m=re.search(r'shader_parameter/stuff = (\d+)',t); MAT[f[:-5]]={10:1,11:2}.get(int(m[1]),int(m[1])) if m else 0       # bark is painted like wood, hewn stone like stone
def V(*a): return np.array(a,float)
def sm(a,b,x): t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
def rot(x=0,y=0,z=0):
    x,y,z=map(math.radians,(x,y,z)); cx,sx,cy,sy,cz,sz=math.cos(x),math.sin(x),math.cos(y),math.sin(y),math.cos(z),math.sin(z)
    return np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])@np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])@np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])
def spline(P,n):
    P=np.array(P,float); Q=np.concatenate([2*P[:1]-P[1:2],P,2*P[-1:]-P[-2:-1]]); m=len(P)-1; o=[]
    for i in range(n+1):
        t=i/n*m; k=min(int(t),m-1); f=t-k; a,b,c,d=Q[k:k+4]; o.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return np.array(o)
def hexc(h): return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)])
class Hero:
    all=[]
    def __init__(s,name,at=(0,0,0),group=None,seen=True): s.name=name; s.at=V(*at); s.group=group or name; s.seen=seen; s.parts={}; Hero.all.append(s)
    def put(s,mat,p,pos=(0,0,0),r=None,k=1.0,tint=None):
        k=np.array(k if isinstance(k,(tuple,list)) else (k,k,k),float); R=np.eye(3) if r is None else (rot(*r) if not isinstance(r,np.ndarray) else r)
        q=Piece((p.v*k)@R.T+V(*pos),unit(p.n/k)@R.T,p.f if np.prod(k)>0 else p.f[:,::-1],p.wear,R@p.axis,p.kind)
        t=tint(p.v) if callable(tint) else tint
        if t is not None: t=np.asarray(t,float); q.tint=np.broadcast_to(t.reshape(-1,1) if t.ndim==1 and len(t)==len(p.v) else t,(len(p.v),3))
        if getattr(p,'lay',None) is not None: q.lay=unit((p.lay*k)@R.T)
        if getattr(p,'extra',None) is not None: q.extra=p.extra          # alpha of the paint, for shaders that make use of it (fish)
        s.parts.setdefault(mat,[]).append(q); return q
def lathe(prof,n=0,seg=40,warp=None,axis=None,bevel=1.0):
    # profile of radius, height; n makes it a curve; warp(points, angle) bends every ring
    P=spline(prof,n) if n else np.array(prof,float); g=np.arange(seg)/seg*TAU; rows=[]
    for r,y in P:
        pole=r<1e-4; r=max(r,1e-5); q=np.stack([np.sin(g)*r,np.full(seg,y),np.cos(g)*r],1); q=warp(q,g) if warp else q; rows.append(q.mean(0)[None] if pole else q)
    if len(rows[0])>1: rows.insert(0,rows[0].mean(0)[None])
    if len(rows[-1])>1: rows.append(rows[-1].mean(0)[None])
    return turned(rows,bevel,axis if axis is not None else V(0,1,0))
def shell(prof,n=0,seg=40,warp=None,inward=False):
    # like lathe, but the profile closes in itself (out along one side, back along the other)
    P=spline(prof,n) if n else np.array(prof,float); g=np.arange(seg)/seg*TAU; rows=[]
    for r,y in P: q=np.stack([np.sin(g)*max(r,1e-5),np.full(seg,y),np.cos(g)*max(r,1e-5)],1); rows.append(warp(q,g) if warp else q)
    p=grid(rows,False,None,V(0,1,0)); d=(p.n[:,[0,2]]*p.v[:,[0,2]]).sum()
    if (d<0)!=inward: p.n=-p.n; p.f=p.f[:,::-1]
    return p
def ball(r,k=(1,1,1),seg=24,rings=12,warp=None):
    g=np.arange(seg)/seg*TAU; rows=[]
    for i in range(rings+1):
        b=i/rings*math.pi; q=np.stack([np.sin(b)*np.sin(g)*k[0],np.full(seg,math.cos(b)*k[1]),np.sin(b)*np.cos(g)*k[2]],1)*r; q=warp(q) if warp else q; rows.append(q[:1] if i in(0,rings) else q)
    return grid(rows,False,None,V(0,1,0))
def rope(pts,r,n=0,closed=False):
    P=spline(pts,n) if n else np.array(pts,float); R=[r(i/(len(P)-1)) for i in range(len(P))] if callable(r) else [r]*len(P); return tube(P,R,closed,8)
def hoop(R,r,seg=40,flat=1.0,n=12):
    g=np.arange(seg)/seg*TAU; h=np.arange(n)/n*TAU; rows=[np.stack([np.sin(a)*(R+np.cos(h)*r),np.sin(h)*r*flat,np.cos(a)*(R+np.cos(h)*r)],1) for a in g]; p=grid(rows,True); c=np.concatenate([np.tile(V(math.sin(a)*R,0,math.cos(a)*R),(n,1)) for a in g])
    if np.einsum('ij,ij->',p.n,p.v-c)<0: p.n=-p.n; p.f=p.f[:,::-1]
    return p
def block(size,bevel=1.0): return rounded(V(0,0,0),[V(1,0,0),V(0,1,0),V(0,0,1)],[float(x) for x in size],bevel)
def sheet(nu,nv,f,up=(0,0,1),both=False):
    # f(u,v) to a point; both makes it visible from behind too
    P=np.array([[f(i/nu,j/nv) for j in range(nv+1)] for i in range(nu+1)],float); v=P.reshape(-1,3); I=np.arange(len(v)).reshape(nu+1,nv+1); q=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); t=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); n=normals(v,t)
    if (n@V(*up)).sum()<0: n=-n; t2=t
    else: t2=t[:,::-1]
    p=Piece(v,n,t2,None,(0,1,0),'sheet')
    if both: p=Piece(np.concatenate([v,v]),np.concatenate([n,-n]),np.concatenate([t2,t2[:,::-1]+len(v)]),None,(0,1,0),'sheet')
    return p
def plate(xy,h,bevel=.0006,round_=0):
    # an outline of x,y pairs, facing +Z, h thick
    xy=np.array(xy,float); n=len(xy); W=np.concatenate([np.column_stack([xy,np.zeros(n)]),np.column_stack([xy,np.full(n,h)])]); bm=bmesh.new(); vs=[bm.verts.new(Vector(p)) for p in W]
    bm.faces.new(vs[:n][::-1]); top=bm.faces.new(vs[n:])
    for i in range(n): bm.faces.new([vs[i],vs[(i+1)%n],vs[(i+1)%n+n],vs[i+n]])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    if bevel: bmesh.ops.bevel(bm,geom=list(top.edges),offset=bevel,segments=2,profile=.5,affect='EDGES',clamp_overlap=True)
    bmesh.ops.triangulate(bm,faces=bm.faces[:]); bm.verts.index_update(); v=np.array([q.co[:] for q in bm.verts]); f=np.array([[q.index for q in t.verts] for t in bm.faces]); bm.free(); p=soft(v,f[:,::-1],35); p.wear=(np.abs(p.n[:,2])<.9)*(p.v[:,2]>h*.5)*1.0; p.axis=V(1,0,0); return p
def star(r,k=5,inn=.45): return [(math.sin(i*math.pi/k)*(r if i%2==0 else r*inn),math.cos(i*math.pi/k)*(r if i%2==0 else r*inn)) for i in range(2*k)]
def crescent(r,n=20,cut=.80,off=.42):
    a0=math.acos((1+off*off-cut*cut)/(2*off)); o=[(math.cos(a0+(TAU-2*a0)*i/n)*r,math.sin(a0+(TAU-2*a0)*i/n)*r) for i in range(n+1)]; b0=math.atan2(math.sin(a0),math.cos(a0)-off); return o+[((off+math.cos(TAU-b0-(TAU-2*b0)*i/n)*cut)*r,math.sin(TAU-b0-(TAU-2*b0)*i/n)*cut*r) for i in range(1,n)]
def disc(r,n=28,k=1.0): return [(math.cos(i*TAU/n)*r,math.sin(i*TAU/n)*r*k) for i in range(n)]
def wave(p,s=1.0,o=0.0):
    p=np.asarray(p)*s+o; return (np.sin(p[...,0]*1.7+np.sin(p[...,1]*1.3+1))+np.sin(p[...,1]*2.1+np.sin(p[...,2]*1.9))+np.sin(p[...,2]*1.5+np.sin(p[...,0]*2.3+2)))/3
def stone(size,seed=0,n=6,bevel=.35,rough=1.0,back=True):
    # a hewn stone: a box with fat round edges, no two alike. back=False leaves out the side at -Z
    h=np.array(size,float)/2; r=min(h.min()*.95,bevel*h.min()*2*.6+.0); rng=np.random.default_rng(seed if seed>=0 else 9999-seed); vs=[]; fs=[]; k=0; t=np.linspace(-1,1,n+1); t=np.sign(t)*(1-(1-np.abs(t))**1.7)
    for ax in range(3):
        for sg in(-1,1):
            if not back and ax==2 and sg<0: continue
            u,w=[i for i in range(3) if i!=ax]; A,B=np.meshgrid(t,t,indexing='ij'); P=np.zeros((n+1,n+1,3)); P[...,ax]=sg; P[...,u]=A; P[...,w]=B; vs.append(P.reshape(-1,3)*h); I=np.arange((n+1)**2).reshape(n+1,n+1)+k; k+=(n+1)**2
            q=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); q=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); fs.append(q)
    v=np.concatenate(vs); f=np.concatenate(fs); inn=np.clip(v,-(h-r),h-r); d=unit(v-inn); v=inn+d*r
    sk=rng.uniform(-1,1,(3,3))*.035*rough; np.fill_diagonal(sk,0); v=v+(v/h)@sk*h.min()*2; v=v+d*(wave(v/h.min(),1.1,seed*3.7)*.055+wave(v/h.min(),2.6,seed*1.3)*.022)[:,None]*h.min()*rough
    c=np.einsum('ij,ij->i',np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]),d[f].sum(1)); f=np.where(c[:,None]<0,f[:,::-1],f)
    key={}; ix=np.array([key.setdefault(tuple(np.round(p,5)),len(key)) for p in v]); w=np.zeros((len(key),3)); w[ix]=v; g=ix[f]; g=g[(g[:,0]!=g[:,1])&(g[:,1]!=g[:,2])&(g[:,0]!=g[:,2])]; nn=normals(w,g)
    if np.einsum('ij,ij->',nn,w)<0: nn=-nn; g=g[:,::-1]
    e=np.sort(np.abs(w)/h,1)[:,1]; p=Piece(w,nn,g[:,::-1],np.clip((e-.72)/.2,0,1)*.7,(1,0,0),'stone'); return p
def clip(v,f,val):
    # cuts triangles along val = 0: the parts above and below, as lists of corners with weights
    out=([],[])
    for t in f:
        s=val[t]; 
        for side,sg in((0,1),(1,-1)):
            P=[]
            for i in range(3):
                a,b=t[i],t[(i+1)%3]; x,y=s[i]*sg,s[(i+1)%3]*sg
                if x>=0: P.append((a,a,0.0))
                if (x>=0)!=(y>=0): P.append((a,b,x/(x-y)))
            for i in range(1,len(P)-1): out[side].append((P[0],P[i],P[i+1]))
    return out
def finish(name):
    groups={}
    for h in Hero.all: groups.setdefault(h.group,[]).append(h)
    head=[]; blob=b''
    for g,hs in groups.items():
        done=[]
        for h in hs: done.append(({'path':h.name,'seen':h.seen},np.ones(3),np.eye(3),h.at,[({'res':'res://materials/%s.tres'%m if m in MAT else m,'mat':[m,MAT.get(m,0)]},ps,None) for m,ps in h.parts.items()],dict(reach=getattr(h,'reach',.11))))
        paint('hero_tmp_'+name,done,np.random.default_rng(len(g)*7+3)); t=os.path.join(D,'out','hero_tmp_'+name); head+=json.load(open(t+'.json')); blob+=open(t+'.bin','rb').read(); os.remove(t+'.json'); os.remove(t+'.bin')
    json.dump(head,open(os.path.join(D,'out','hero_'+name+'.json'),'w')); open(os.path.join(D,'out','hero_'+name+'.bin'),'wb').write(blob); json.dump(PLACES,open(os.path.join(D,'out','place_'+name+'.json'),'w')); print('HERO',name,[h['path'] if isinstance(h,dict) else h[0] for h in head])
PLACES=[]
def place(scene,node,mesh,remove=(),keep=False,at=None,stay=False):
    # stay: the node keeps its transform. Otherwise: the mesh goes to a node; its own transform goes away (or becomes at), its material too unless keep
    PLACES.append(dict(scene=scene,node=node,mesh=mesh,remove=list(remove),keep=keep,at=at,stay=stay))
