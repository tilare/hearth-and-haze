# Where the mushrooms and ferns of Wisecaps stand: only where a whole one fits without touching anything, and out of the way.
# First `bash build39.sh dump39` (all surfaces of the room), then this, then `bash build39.sh fungi39`.
import json,sys,os,math
os.chdir(os.path.dirname(os.path.abspath(__file__)))
import numpy as np
R=np.random.default_rng(39); names,views=json.load(open('isolated/room39.json')); T=np.fromfile('isolated/room39.bin','<f4').reshape(-1,3,3)
C=.02; LO=np.array([-5.7,-.1,-5.7]); N=np.array([570,270,570]); full=np.zeros(N,bool)
SKIP=('Structure/Seam','/Arm/','CatchModel','Portal','DustMotes','Steam')
i=0; keep=np.ones(len(T),bool); bodies=np.zeros(len(T),bool)
for n,c in names:
    if n.startswith('BODY:'): bodies[i//3:(i+c)//3]=True
    elif any(k in n for k in SKIP): keep[i//3:(i+c)//3]=False
    i+=c
B=T[bodies]; T=T[keep&~bodies]; T=T[(np.abs(T[:,:,[0,2]]).max((1,2))<8)]
def fill(t):
    # points on every triangle, close enough to leave no hole
    e=np.maximum(np.linalg.norm(t[:,1]-t[:,0],axis=1),np.maximum(np.linalg.norm(t[:,2]-t[:,0],axis=1),np.linalg.norm(t[:,2]-t[:,1],axis=1))); k=np.ceil(e/(C*.7)).astype(int).clip(1,900)
    for m in np.unique(k):
        q=t[k==m]; a,b=np.meshgrid(np.arange(m+1),np.arange(m+1),indexing='ij'); s=a+b<=m; a,b=a[s]/m,b[s]/m
        for j in range(0,len(q),max(1,4000000//len(a))):
            w=q[j:j+max(1,4000000//len(a))]; p=w[:,None,0]+(w[:,1]-w[:,0])[:,None]*a[None,:,None]+(w[:,2]-w[:,0])[:,None]*b[None,:,None]
            g=((p.reshape(-1,3)-LO)/C).astype(int); g=g[((g>=0)&(g<N)).all(1)]; full[g[:,0],g[:,1],g[:,2]]=True
fill(B[np.abs(B[:,:,[0,2]]).max((1,2))<8]); solid=np.argwhere(full)*C+LO+C/2; full[:]=False                   # what one bumps into
fill(T)
# The wall itself
x=LO[0]+C*(np.arange(N[0])+.5); z=LO[2]+C*(np.arange(N[2])+.5); rad=np.hypot(x[:,None],z[None]); full|=(rad>5.42)[:,None,:]
# Everything within a hand's breadth of the air in the middle of the room; what is not is the inside of something.
def grow(a,k):
    a=a.copy()
    for _ in range(k):
        b=a.copy(); b[1:]|=a[:-1]; b[:-1]|=a[1:]; b[:,1:]|=a[:,:-1]; b[:,:-1]|=a[:,1:]; b[:,:,1:]|=a[:,:,:-1]; b[:,:,:-1]|=a[:,:,1:]; a=b
    return a
tight=grow(full,2); free=~tight; free[:,:6]=False; air=np.zeros_like(free); s=((np.array([.2,1.5,.2])-LO)/C).astype(int); air[tuple(s)]=True
last=0
while air.sum()!=last:
    last=air.sum()
    for ax in range(3):
        for sgn in(1,-1):
            # sweep along the axis as far as it is free
            f=np.moveaxis(free,ax,0)[::sgn]; a=np.moveaxis(air,ax,0)[::sgn]; run=np.zeros(f.shape[1:],bool)
            for k in range(len(f)): run=(run|a[k])&f[k]; a[k]|=run
print('air',round(air.sum()*C**3,1),'m3')
# the plants themselves, as made by props36/make_grove.py: one point for every bit of them
def shapes():
    H=json.load(open('props36/out_slim/hero_grove.json')); raw=open('props36/out_slim/hero_grove.bin','rb').read(); o=0; S={}
    for name,surfs,*_ in H:
        P=[]
        for s in surfs:
            c,k=int(s[1]),int(s[2]); v=np.frombuffer(raw,'<f4',c*3,o).reshape(-1,3); f=np.frombuffer(raw,'<u4',k,o+c*52).reshape(-1,3); o+=c*52+k*4; t=v[f]; P+=[v,t.mean(1),(t[:,0]+t[:,1])/2,(t[:,1]+t[:,2])/2,(t[:,2]+t[:,0])/2]
        P=np.concatenate(P); g=np.unique((P/.018).round().astype(int),axis=0)*.018; S[name[6:]]=g
    return S
SHAPES=shapes(); KINDS=('honey','violet','pale'); NAMES={f:['%s_%s'%(f,k) for k in KINDS] for f in 'abc'}|{'d':['fern_1'],'e':['fern_2']}
FORMS={f:(float(np.percentile(np.hypot(*SHAPES[n[0]][:,[0,2]].T),97)),0) for f,n in NAMES.items()}; print(FORMS,{k:v.max(0).round(2).tolist() for k,v in SHAPES.items()})
def body(n,h,ry,rx,rz): return SHAPES[n]*h@rot(ry,rx,rz).T
TAU=2*math.pi
def rot(y,x,z):
    c,s=math.cos,math.sin; return np.array([[c(y),0,s(y)],[0,1,0],[-s(y),0,c(y)]])@np.array([[1,0,0],[0,c(x),-s(x)],[0,s(x),c(x)]])@np.array([[c(z),-s(z),0],[s(z),c(z),0],[0,0,1]])
def seg(p,a,b): a,b=np.array(a),np.array(b); t=np.clip(np.dot(p-a,b-a)/max(1e-9,np.dot(b-a,b-a)),0,1); return float(np.linalg.norm(p-a-(b-a)*t))
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'props36')); import rail
LINE=np.concatenate([rail.WAY[k][::3] for k in(0,2,4)])                                # where the train runs in the room
def allowed(x,y,z,h,w,fern=False):
    """Out of the way of eyes, hands, feet, doors and the cat. w is the radius of the cap."""
    h*=.62 if fern else 1; p2=np.array([x,z]); p3=np.array([x,y+h*.9,z]); top=y+h
    near=LINE[np.hypot(LINE[:,0]-x,LINE[:,2]-z)<.085+w]
    if len(near) and np.any((near[:,1]+.20>y)&(near[:,1]-.05<top)): return False         # the train has to get past
    if y<.1 and abs(x)<1.15+w and z<-3.4: return False                              # the way out
    if y>4.2 and math.hypot(x,z)+h*.35>5.22: return False                                  # no head room where the roof comes down
    if y<.3 and math.hypot(x+5.358,z+.1)<.24+w: return False                       # the odd cap (trips/odd_cap.tscn)
    for v in views:
        k,n,px,py,pz,dx,dy,dz=v[:8]; q=np.array([px,pz])
        if k=='door':
            d=p2-q; f=np.array([dx,dz]); f/=np.linalg.norm(f); ahead=float(d@f); side=abs(float(d@np.array([f[1],-f[0]])))
            if y<2 and ahead>-.3 and ahead<3.2 and side<.55+w+ahead*.42: return False    # the small door and the view out of it
        elif k=='cat' and abs(py-y)<.6 and np.linalg.norm(p2-q)<.42+w: return False
        elif k=='seat':
            if np.linalg.norm(p2-np.array(v[8:10]))<.40+w or (top>.5 and seg(p3,(px,py,pz),(px+dx*2.2,py-.3,pz+dz*2.2))<.45+w): return False
        elif k=='lean':
            if seg(p3,(px-dx*.4,py-dy*.4,pz-dz*.4),(px+dx*1.5,py+dy*1.5,pz+dz*1.5))<.36+w: return False
            if y<.1 and top>.25 and np.linalg.norm(p2-np.array([px-dx*.3,pz-dz*.3]))<.45+w: return False
        elif k=='use':
            f=np.array([dx,dz]); f/=max(1e-9,np.linalg.norm(f))
            if abs(py-y)<1.6 and top>max(.22,py-.45) and seg(p2,q,q-f*1.1)<.30+w: return False
            if top>py-.1 and np.linalg.norm(p2-q)<.32+w and y<py+.3: return False
    if y<.1 and top>.25 and math.hypot(x-3.5,z+2.6)<1.35+w: return False              # the hammock swings
    if y<.1 and h>.6 and any(math.hypot(x-a,z-c)<1.15 for a,b,c,q,k in taken if k>.6): return False # spread out
    # before the mirror, the doors of the wardrobe, under the swinging hammock, where the kitchen works
    for (cx,cz),(fx,fz),half,deep in [((-2.07,4.44),(.42,-.91),.62,2.0),((.87,4.95),(-.17,-.98),.72,1.0),((-5.0,1.0),(.99,-.13),1.25,.75),((3.14,-2.64),(-.77,.64),1.35,.75),((-.58,4.9),(.12,-.99),.75,1.3)]:
        d=p2-np.array([cx,cz]); a=d[0]*fx+d[1]*fz; b=abs(d[0]*fz-d[1]*fx)
        if y<.1 and -.6<a<deep+w and b<half+w: return False
    return True
out=[]; taken=[]
def fits(x,y,z,h,n,e):
    P=body(n,h,*e)+(x,y,z); P=P[P[:,1]>y+.03]; g=((P-LO)/C).astype(int)
    if ((g<1)|(g>=N-1)).any(): return False
    if full[g[:,0],g[:,1],g[:,2]].any(): return False
    if n[0]!='f' and ((solid-(x,y+h*.88+.03,z))**2).sum(1).min()<(h*.17+.03)**2: return False        # its cap touches no body either, as the test asks
    c=P[P[:,1]>y+.6*(P[:,1].max()-y)]; g=((c-LO)/C).astype(int); return air[g[:,0],g[:,1],g[:,2]].mean()>.55
near=np.zeros(N[[0,2]],bool); near=full[:,8:60].any(1)
def put(count,sizes,place,forms='abbcc',tries=26000,gap=.02):
    got=0
    for _ in range(tries):
        if got>=count: return got
        f=forms[R.integers(len(forms))]; h=float(R.uniform(*sizes)); w=FORMS[f][0]*h; at=place(w)
        if at is None: continue
        x,y,z=at; big=(.10 if h>.3 else .17)*(f not in 'de'); names=NAMES[f]; n=names[len(out)%len(names)]; e=(float(R.uniform(0,TAU)),float(R.uniform(-big,big)),float(R.uniform(-big,big)))
        if any(math.hypot(x-a,z-c)<(w+q)*(.93 if abs(h-k)<.25*max(h,k) else .60)+gap and abs(y-b)<1 for a,b,c,q,k in taken): continue
        if any(abs(y-b)<1 and math.hypot(x-a,z-c)<max(w,q)+.05 and abs(h-k)<.24*(max(w,q)/.3) for a,b,c,q,k in taken): continue
        if not allowed(x,y,z,h,w,f in 'de') or not fits(x,y,z,h,n,e): continue
        taken.append((x,y,z,w,h)); out.append(dict(x=round(x,4),y=round(y,4),z=round(z,4),rx=round(e[1],3),ry=round(e[0],3),rz=round(e[2],3),h=round(h,3),mesh=n)); got+=1
    return got
def ground(r0,r1):
    def g(w):
        a=R.uniform(0,TAU); r=math.sqrt(R.uniform(r0*r0,r1*r1)); return math.sin(a)*r,-.012,-math.cos(a)*r
    return g
def beside(w):
    # a smaller one beside one that already stands
    q=[t for t in taken if t[1]<.1 and t[4]>.3]; 
    if not q: return None
    t=q[R.integers(len(q))]; a=R.uniform(0,TAU); r=t[3]*R.uniform(.5,1.3)+w; return t[0]+math.sin(a)*r,-.012,t[2]+math.cos(a)*r
def on_top(r0,r1,lo,hi,a0=0,a1=TAU):
    # on a beam or the mantel: its upper side is looked up in the grid
    def g(w):
        a=R.uniform(a0,a1); r=R.uniform(r0,r1); x,z=math.sin(a)*r,-math.cos(a)*r; i,k=int((x-LO[0])/C),int((z-LO[2])/C); j0,j1=int((lo-LO[1])/C),int((hi-LO[1])/C)
        m=int(max(1,.09*w/.3/C)); c=full[i-m:i+m+1,j0:j1,k-m:k+m+1]
        if not c.any((1)).all(): return None
        t=(j1-j0-1)-np.argmax(c[:,::-1],axis=1)
        if t.max()-t.min()>1: return None
        return x,LO[1]+(j0+t.min())*C-.006,z
    return g
print('large',put(9,(.58,1.05),ground(3.6,5.2)),'ferns',put(10,(.75,1.35),ground(3.2,5.2),'de'),put(12,(.40,.72),ground(2.5,5.2),'de'),'middle',put(12,(.30,.55),beside),put(9,(.28,.52),ground(2.9,5.2)),'small',put(20,(.10,.26),beside),put(24,(.07,.22),ground(1.9,5.2)),'small ferns',put(12,(.18,.36),ground(2.2,5.2),'de'))
print('mantel',put(5,(.09,.20),on_top(4.7,5.4,1.3,1.75,1.25,1.9)),'beams',put(12,(.20,.52),on_top(4.6,5.3,3.95,4.45),tries=60000))
# they sprout in no order
o=[out[i] for i in R.permutation(len(out))]; json.dump(o,open('fungi39.json','w'),indent=0); print(len(o),'plants')
