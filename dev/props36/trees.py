# The trees of the valley (54 in TECHNICAL.md). Only numpy. Writes out_slim/trees.* for dev/forest113.gd: bash dev/forest.sh
# Every tree stands on 0, is about 1 m tall and carries its simpler versions along, made by hand and not worked out:
#   0 single boughs and leaves, for the telescope and close by   1 as seen from the balcony   2 far away   3 at the foot of the mountains
# Paint of the mesh: red how light it is (hollows are dark), green what it is (0 bark, .5 fruit, 1 leaf), blue how near the tip.
import os,sys,json,math
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)); O=os.path.join(D,'out_slim'); TAU=math.tau
# From which size of error (meters for a tree of 1 m) on a version is good enough; see "Trees" in 54
EDGES=(.105,.195,.355)
def V(*a): return np.array(a,float)
def unit(v): return v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def sm(a,b,x): t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
class Tree:
    all=[]
    def __init__(s,name,mat): s.name=name; s.mat=mat; s.lods=[[] for _ in range(4)]; Tree.all.append(s)
    def add(s,lod,v,n,c,f):
        v=np.asarray(v,float); c=np.broadcast_to(np.asarray(c,float),(len(v),3)); s.lods[lod].append((v,unit(np.asarray(n,float)),c,np.asarray(f,int)))
def stem(T,lod,P,R,seg,shade=(.35,.75),kind=0.):
    # a trunk or limb along points
    P=np.array(P,float); n=len(P); g=np.arange(seg)/seg*TAU; t=unit(np.gradient(P,axis=0)); a=unit(np.cross(t,np.tile(V(.31,.2,.93),(n,1)))); b=np.cross(t,a); d=a[:,None]*np.cos(g)[None,:,None]+b[:,None]*np.sin(g)[None,:,None]
    v=(P[:,None]+d*np.asarray(R,float)[:,None,None]).reshape(-1,3); I=np.arange(n*seg).reshape(n,seg); q=np.roll(I,-1,1); f=np.concatenate([np.stack([I[:-1],q[:-1],I[1:]],-1).reshape(-1,3),np.stack([q[:-1],q[1:],I[1:]],-1).reshape(-1,3)])
    k=np.repeat(np.linspace(0,1,n),seg); T.add(lod,v,d.reshape(-1,3),np.stack([shade[0]+(shade[1]-shade[0])*k,k*0+kind,k*0],1),f)
def cone(T,lod,y0,y1,r,seg,shade):
    g=np.arange(seg)/seg*TAU; v=np.concatenate([np.stack([np.sin(g)*r,np.full(seg,y0),np.cos(g)*r],1),[[0,y1,0]]]); n=v*V(1,0,1); n[:,1]=r*.5; n[-1]=V(0,1,0); i=np.arange(seg); T.add(lod,v,n,np.stack([np.full(seg+1,shade),np.ones(seg+1),np.zeros(seg+1)],1),np.stack([i,(i+1)%seg,np.full(seg,seg)],1))
def boughs(T,lod,rows,rng):
    # hanging branches like long leaves with a ridge, their edges ragged with twigs: y, angle, length, width, rise, droop, light
    st=np.array([0,.22,.42,.62,.82,1.]); wide=np.array([.25,.80,1.0,.74,.52,0.])
    for y,a,L,W,up,down,light in rows:
        s=st; rag=1+rng.uniform(-.16,.16,6); w=W*wide*rag; o=V(math.sin(a),0,math.cos(a)); side=V(math.cos(a),0,-math.sin(a)); bend=rng.uniform(-.10,.10)
        mid=V(0,y,0)+np.outer(s*L,o)+np.outer(bend*L*s*s,side); mid[:,1]+=L*(up*s-down*s*s+.16*s**5); v=[]; n=[]; c=[]
        for k in(-1,0,1):
            # twigs point outwards along the bough
            p=mid+np.outer(k*w,side)+np.outer(abs(k)*w*.55,o); p[:,1]-=abs(k)*w*.62; v.append(p); n.append(np.tile(o*.55+V(0,.85,0)+side*k*.55,(6,1))); c.append(np.stack([light*(.30+.62*s)-(0 if k==0 else .10),np.ones(6),np.clip(s+.25*abs(k),0,1)],1))
        i=np.arange(5); f=np.concatenate([np.stack([j*6+i,j*6+6+i,j*6+1+i],1) for j in(0,1)]+[np.stack([j*6+6+i,j*6+7+i,j*6+1+i],1) for j in(0,1)]); T.add(lod,np.concatenate(v),np.concatenate(n),np.concatenate(c),f)
def skirt(T,lod,y0,y1,r,points,turn,light,rng,wob=.10):
    # a whole tier at once, its rim a star of boughs that hang down
    m=points*2; g=np.arange(m)/m*TAU+turn; out=np.arange(m)%2==0; k=np.where(out,1.12+rng.uniform(-wob,wob,m)*1.6,.66); y=np.where(out,y0-r*.12+rng.uniform(-wob,wob,m)*.25*r,y0+(y1-y0)*.13); rim=np.stack([np.sin(g)*r*k,y,np.cos(g)*r*k],1)
    v=np.concatenate([rim,[[0,y1,0]]]); n=np.stack([np.sin(g),np.full(m,.75),np.cos(g)],1); n=np.concatenate([n,[[0,1,0]]]); c=np.stack([light*np.where(out,1.0,.50),np.ones(m),np.where(out,1,.25)],1); c=np.concatenate([c,[[light*.42,1,.1]]]); i=np.arange(m); T.add(lod,v,n,c,np.stack([i,(i+1)%m,np.full(m,m)],1))
def spruce(name,mat,R,tiers,foot,seed,power=.85,down=.55,up=.10,gaps=0.,lean=0.,thin=1.):
    T=Tree(name,mat); rng=np.random.default_rng(seed); env=lambda t:R*(1-t)**power*(.86+.14*np.sin(t*9+seed))*sm(-.12,.10,t)
    rows=[]; ys=np.linspace(0,1,tiers)**.93*.93
    for i,t in enumerate(ys):
        L=env(t)+.018; n=int(round((6.0+5.0*(1-t))*thin)); a0=i*2.39996
        for k in range(n):
            if rng.uniform()<gaps: continue
            l=L*rng.uniform(.78,1.18); rows.append((foot+(1-foot)*t*.97+rng.uniform(-.012,.012)+l*(down-up)*.45,a0+(k+rng.uniform(-.22,.22))/n*TAU,l,l*(.27 if thin>.9 else .20)*(1+.5*t),up,down,.80+.25*t+rng.uniform(-.08,.08)))
    boughs(T,0,rows,rng); cone(T,0,foot+.02,.97,R*.42*thin,7,.16); stem(T,0,[(0,-.04,0),(.004,foot+.06,0),(0,.5,0)],[.030,.022,.010],6); cone(T,0,.93,1.03,.012,5,.95)
    for lod,n,pts in((1,max(5,int(tiers*.62)),7),(2,4,5),(3,3,3)):
        for i in range(n):
            t=i/n; r=env(t)*(1.0 if lod==1 else 1.03)+.012; y=foot+(1-foot)*t; top=min(1.02,y+(1-foot)/n*(1.75 if lod==1 else 1.65)); skirt(T,lod,y-r*(down-up)*.35,top,r,pts,i*2.39996+seed,.84+.22*t,rng)
        if lod<3: stem(T,lod,[(0,-.04,0),(0,foot+.10,0)],[.028,.022],4 if lod==1 else 3)
    if lean:
        for L in T.lods:
            for v,*_ in L: v[:,0]+=lean*v[:,1]**2*(1.5-v[:,1])
    return T
# ---- trees with leaves: a crown is what a hand would see reaching out from its middle, lumps upon lumps
def ico(n):
    p=(1+5**.5)/2; v=[(-1,p,0),(1,p,0),(-1,-p,0),(1,-p,0),(0,-1,p),(0,1,p),(0,-1,-p),(0,1,-p),(p,0,-1),(p,0,1),(-p,0,-1),(-p,0,1)]; v=[unit(V(*q)) for q in v]
    f=[(0,11,5),(0,5,1),(0,1,7),(0,7,10),(0,10,11),(1,5,9),(5,11,4),(11,10,2),(10,7,6),(7,1,8),(3,9,4),(3,4,2),(3,2,6),(3,6,8),(3,8,9),(4,9,5),(2,4,11),(6,2,10),(8,6,7),(9,8,1)]
    for _ in range(n):
        mid={}; g=[]
        def m(a,b):
            k=(min(a,b),max(a,b))
            if k not in mid: mid[k]=len(v); v.append(unit(v[a]+v[b]))
            return mid[k]
        for a,b,c in f: x,y,z=m(a,b),m(b,c),m(c,a); g+=[(a,x,z),(b,y,x),(c,z,y),(x,y,z)]
        f=g
    return np.array(v),np.array(f)
ICO=[ico(n) for n in range(4)]
def reach(d,lumps):
    # how far out the lumps go in every direction, and how deep the crease between them is
    r=[]
    for ox,oy,oz,q in lumps: o=V(ox,oy,oz); b=d@o; k=b*b-o@o+q*q; r.append(np.where(k>0,b+np.sqrt(np.maximum(k,0)),0))
    r=np.sort(np.array(r),0); return r[-1],r[-1]-r[-2] if len(r)>1 else r[-1]*0+1
def lumpy(n,r,size,seed,flat=1.,low=-.35):
    # lumps all around a middle one of radius r
    rng=np.random.default_rng(seed); o=[(0,0,0,r)]
    for i in range(n): y=low+(1-low)*(i+.5)/n; a=i*2.39996+rng.uniform(-.3,.3); h=math.sqrt(max(0,1-y*y)); k=r*rng.uniform(.70,.86); o.append((math.sin(a)*h*k,y*k*flat,math.cos(a)*h*k,r*size*rng.uniform(.85,1.18)))
    return o
def crown(T,lods,c,lumps,k=(1,1,1),leaves=0,leaf=.05,hang=0.,seed=0,light=1.,coarse=0):
    c=V(*c); k=V(*k); rng=np.random.default_rng(seed+91)
    for lod in lods:
        d,f=ICO[max(0,(3,2,1,0)[lod]-coarse)]; r,gap=reach(d,lumps); big=max(r); r=r*(1+(.055 if lod<2 else .02)*np.sin(d[:,0]*17+seed)*np.sin(d[:,1]*15+1)*np.sin(d[:,2]*16+2))*(1.0 if lod<2 else 1.05); p=d*r[:,None]
        a,b,e=p[f[:,0]],p[f[:,1]],p[f[:,2]]; fn=np.cross(b-a,e-a); n=np.zeros_like(p)
        for j in range(3): np.add.at(n,f[:,j],fn)
        n=unit(unit(n)*.62+d*.38); n=unit(n/k); v=c+p*k; y=d[:,1]
        shade=light*(.40+.34*sm(-.7,.8,y)+.30*sm(.62,1.0,r/big))*(.62+.38*sm(0,.10*big,gap)); T.add(lod,v,n,np.stack([shade,np.ones(len(v)),.55*sm(.7,1.,r/big)],1),f)
        many=leaves if lod==0 else (leaves//6 if lod==1 else 0)
        if not many: continue
        area=np.linalg.norm(fn,axis=1)*(1.25+np.clip(unit(fn)[:,1],-1,1)); at=rng.choice(len(f),many,p=area/area.sum()); w=rng.dirichlet((1,1,1),many); q=np.einsum('ni,nij->nj',w,v[f[at]]); m=unit(np.einsum('ni,nij->nj',w,n[f[at]])); s0=np.einsum('ni,ni->n',w,shade[f[at]])
        s=leaf*rng.uniform(.7,1.35,many)*(1 if lod==0 else 1.9); dr=unit(m*.75+rng.normal(0,.55,(many,3))+V(0,-hang,0)); sd=unit(np.cross(dr,m+rng.normal(0,.3,(many,3)))); fat=.36 if hang<.5 else .20; s=s*(1 if hang<.5 else 1.7)
        P=np.stack([q-dr*s[:,None]*.35,q+dr*s[:,None]*.35+sd*s[:,None]*fat+m*s[:,None]*.10,q+dr*s[:,None],q+dr*s[:,None]*.35-sd*s[:,None]*fat+m*s[:,None]*.10],1).reshape(-1,3); i=np.arange(many)*4
        h=np.clip(s0+rng.uniform(-.06,.20,many),0,1.15); C=np.stack([np.repeat(h,4)*np.tile([.8,1,1.08,1],many),np.ones(many*4),np.tile([.3,.8,1,.8],many)],1); T.add(lod,P,np.repeat(m,4,0),C,np.concatenate([np.stack([i,i+1,i+2],1),np.stack([i,i+2,i+3],1)]))
def fruit(T,lods,c,lumps,k,n,r,seed):
    rng=np.random.default_rng(seed); d=unit(rng.normal(size=(n,3))*V(1,.7,1)); q,_=reach(d,lumps); p=V(*c)+d*q[:,None]*V(*k)*1.01
    for lod in lods:
        v,f=ICO[0]; v=v*r*(1 if lod==0 else 1.25)
        for a in p: T.add(lod,v+a,v,np.stack([.75+.35*v[:,1]/r,np.full(12,.5),np.zeros(12)],1),f)
def broad(name,mat,seed,trunk,masses,leaves,leaf=.05,hang=0.,limbs=True,apples=0):
    # masses: middle, how wide, lumps around it, size of these, stretch
    T=Tree(name,mat); rng=np.random.default_rng(seed); top=max(m[0][1] for m in masses); fork=trunk[1]
    for lod,seg in((0,8),(1,5),(2,3)):
        x=rng.uniform(-.012,.012,2); stem(T,lod,[(0,-.05,0),(0,.02,0),(x[0],fork*.55,x[1]),(0,fork,0),(0,top,0)][0 if lod<2 else 1:],[trunk[0]*1.75,trunk[0]*1.25,trunk[0],trunk[0]*.9,trunk[0]*.4][0 if lod<2 else 1:],seg)
        if limbs and lod<2:
            for i,m in enumerate(masses): c=V(*m[0]); stem(T,lod,[(0,fork*.72,0),c*V(.55,0,.55)+V(0,fork+(c[1]-fork)*.45,0),c],[trunk[0]*.62,trunk[0]*.42,trunk[0]*.2],5 if lod==0 else 3)
    whole=sum(m[1]**2 for m in masses)
    for i,(c,r,n,size,k) in enumerate(masses):
        L=lumpy(n,r*.72,size,seed+i*7); crown(T,(0,1,2,3),c,L,k,int(leaves*r*r/whole),leaf,hang,seed+i,1.,int(r<.3 and r<max(q[1] for q in masses) or len(masses)>3 and r<.18))
        if apples: fruit(T,(0,1),c,L,k,apples//len(masses),.021,seed+i)
    return T
def models():
    # conifers: a slim one, a broad one down to the ground, an old one with a bare foot, and a larch
    spruce('spruce_slim','conifer',.165,14,.07,1); spruce('spruce_full','conifer',.225,12,.03,2,.92,.50,.14); spruce('spruce_old','conifer',.205,12,.20,3,.62,.72,.06,.16,.035); spruce('larch','larch',.185,12,.13,4,.80,.30,.16,.08,-.02,.86)
    broad('oak','broad',5,(.042,.30),[((.0,.66,.0),.36,9,.62,(1,.86,1)),((.25,.53,.08),.22,6,.62,(1,.82,1)),((-.24,.55,.10),.23,6,.62,(1,.80,1)),((.02,.52,-.25),.21,6,.62,(1,.82,1))],620,.052)
    broad('maple','broad',6,(.034,.27),[((0,.60,0),.375,12,.55,(.92,1.12,.92))],560,.050,limbs=False)
    broad('birch','birch',7,(.019,.36),[((.02,.80,0),.17,6,.6,(.95,1.15,.95)),((-.08,.62,.05),.17,6,.6,(1,.95,1)),((.09,.52,-.05),.16,6,.6,(1,.90,1)),((0,.42,.07),.12,5,.6,(1,.8,1))],560,.038,.35)
    broad('poplar','birch',8,(.022,.14),[((0,.34,0),.135,8,.55,(.86,1.7,.86)),((.012,.68,.01),.115,8,.55,(.82,2.75,.82))],560,.038,-.5,limbs=False)
    broad('willow','willow',9,(.050,.34),[((0,.66,0),.33,9,.55,(1.10,.86,1.10)),((.24,.50,.05),.22,6,.6,(1,1.25,1)),((-.22,.48,.12),.22,6,.6,(1,1.30,1)),((.0,.47,-.24),.22,6,.6,(1,1.30,1)),((.05,.46,.25),.19,6,.6,(1,1.35,1))],760,.058,1.4)
    broad('apple','broad',10,(.050,.30),[((.06,.64,0),.34,9,.60,(1.05,.80,1.05)),((-.17,.56,.07),.25,6,.6,(1,.85,1))],460,.055,apples=26)
    T=Tree('bush','broad')
    for i,(c,r) in enumerate((((0,.40,0),.52),((.42,.30,.12),.36),((-.38,.30,-.10),.38))): crown(T,(0,1,2),c,lumpy(7,r*.72,.6,20+i,.9,-.1),(1,.95,1),110,.11,0,20+i,1.,1)
    crown(T,(3,),(0,.36,0),lumpy(7,.45,.6,20,.9,-.1),(1.4,.9,1.1))
    # what a storm has left: a trunk on the moss with its stump beside it
    T=Tree('fallen','conifer')
    for lod,seg in((0,9),(1,6),(2,4)):
        stem(T,lod,[(-.62,.10,.02),(-.60,.10,.02),(-.1,.105,-.02),(.45,.08,.02),(.62,.06,.05)],[.01,.085,.075,.05,.008],seg,(.6,.8)); stem(T,lod,[(-.95,-.05,.0),(-.95,.03,0),(-.95,.13,0),(-.95,.135,0)],[.14,.095,.085,.005],seg,(.5,.95))
        if lod<2: stem(T,lod,[(.05,.13,0),(.10,.27,.10)],[.028,.012],4); stem(T,lod,[(.25,.10,0),(.34,.20,-.12)],[.022,.008],4)
def write(name='trees'):
    head=[]; out=[]
    for T in Tree.all:
        v=[];n=[];c=[];F=[];o=0
        for L in T.lods:
            fs=[]
            for a,b,e,f in L: v.append(a);n.append(b);c.append(e);fs.append(f+o);o+=len(a)
            F.append(np.concatenate(fs) if fs else np.zeros((0,3),int))
        v,n,c=map(np.concatenate,(v,n,c)); lods=[[e,len(f)*3] for e,f in zip(getattr(T,'edges',EDGES),F[1:]) if len(f)]
        head.append([T.name,'res://materials/foliage_%s.tres'%T.mat,len(v),len(F[0])*3,lods]); out+=[v.astype('f4').tobytes(),n.astype('f4').tobytes(),np.concatenate([np.clip(c,0,1.2)/1.2,np.full((len(v),1),.5)],1).astype('f4').tobytes()]+[f.astype('u4').tobytes() for f in F if len(f)]
        print('TREE %-12s'%T.name,'triangles',[len(f) for f in F],'%.2f m wide'%(np.hypot(v[:,0],v[:,2]).max()*2),'%.2f tall'%v[:,1].max())
    json.dump(head,open(os.path.join(O,name+'.json'),'w')); open(os.path.join(O,name+'.bin'),'wb').write(b''.join(out))
if __name__=='__main__': models(); write()
