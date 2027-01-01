# What the groups of the great renewal (trinkets, catches, greens, props) share. After "from sdf import *".
from sdf import *
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'dye.py')).read())
PI=math.pi
def col(h): return lin(h)
def lum(c,m): return np.asarray(c)/np.maximum(alb(m),.01)
def paint_(m,h,amount=.3,scale=30.,seed=0,h2=None,k=1.):
    # a color for a shape: grain between h and (if given) h2
    a=col(h)*k; b=a if h2 is None else col(h2)*k
    def f(p): n=noise3(p*scale,seed); return np.minimum(lum(mix(np.tile(a,(len(p),1)),np.tile(b,(len(p),1)),sm(.3,.7,n))*(1-amount/2+amount*noise3(p*scale*2.7,seed+5))[:,None],m),1.97)
    return f
def by(m,f): return lambda p:np.minimum(lum(f(p),m),1.97)       # f gives linear colors
def flatc(p,h,k=1.): return np.tile(col(h)*k,(len(p),1))
def full(f): return lambda p:2*np.maximum(f(p),0)**(1/2.2)       # for painted_* (materials whose whole color is the paint): f gives linear colors
class Shape(Hero):
    def add(s,m,shape,h=None,pos=(0,0,0),r=None,k=1.,g=.3,sc=30.,seed=0,h2=None,own=False):
        # a function gets points where they end up, or with own=True as they are in the shape
        q=s.put(m,shape,pos,r,k,None if h is None or callable(h) else paint_(m,h,g,sc,seed,h2))
        if callable(h): q.tint=by(m,h)(shape.v if own or getattr(h,'own',0) else q.v)
        return q
def frames(P,up=None):
    P=np.array(P,float); T=unit(np.gradient(P,axis=0)); u=V(*up) if up is not None else (V(0,1,0) if abs(T[0][1])<.9 else V(1,0,0)); X=[];U=[]
    for t in T: x=unit(np.cross(t,u)); w=unit(np.cross(x,t)); X.append(x);U.append(w); u=u if up is not None else w
    return T,np.array(X),np.array(U)
def sweep(P,sec,n=0,up=None,ends=True,closed=False):
    # sec(t) gives a ring of (k,2) offsets, across and up; it runs along the curve P
    P=spline(P,n) if n else np.array(P,float); T,X,U=frames(P,up); m=len(P); rows=[]
    if closed: T=unit(np.roll(P,-1,0)-np.roll(P,1,0)); X=unit(np.cross(T,U)); U=np.cross(X,T)
    for i in range(m): s=np.asarray(sec(i/(m-1)),float); rows.append(P[i]+s[:,:1]*X[i]+s[:,1:]*U[i])
    if ends and not closed: rows=[P[0][None],P[0]+(rows[0]-P[0])*.7-T[0]*0]+rows+[P[-1]+(rows[-1]-P[-1])*.7,P[-1][None]]
    p=grid(rows,closed,None,None,'rope'); p.axis=unit(P[m//2]-P[m//2-1]); return p
def circ(r,k=12,f=1.): g=np.arange(k)/k*TAU; return np.stack([np.cos(g)*r,np.sin(g)*r*f],1)
def boxy(w,h,k=24,q=4.):
    # a rounded rectangle
    g=np.arange(k)/k*TAU; c,s=np.cos(g),np.sin(g); l=(np.abs(c)**q+np.abs(s)**q)**(-1/q); return np.stack([c*l*w/2,s*l*h/2],1)
def cord(P,r,n=24,k=12,up=None):
    R=r if callable(r) else (lambda t:r); return sweep(P,lambda t:circ(max(R(t),1e-5),k),n,up)
def loop(P,r,n=48,k=12):
    Q=np.array(P,float); Q=np.concatenate([Q,Q[:1]]); m=len(P); o=[]
    for i in range(n):
        t=i/n*m; j=int(t); f=t-j; a,b,c,d=(Q[(j+q)%m] for q in(-1,0,1,2)); o.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return sweep(o,lambda t:circ(r,k),0,None,False,True)
def turnz(p): return Piece(p.v[:,[0,2,1]]*V(1,-1,1),p.n[:,[0,2,1]]*V(1,-1,1),p.f,p.wear,V(0,0,1),p.kind)      # what was turned about Y looks to +Z
def ring_z(R,r,seg=48,flat=1.): return turnz(hoop(R,r,seg,flat))
def leafy(L,W,curl=0.,fold=.2,wavy=0.,nu=8,nv=12,shape=None,droop=0.,tooth=0.,ph=0.):
    # a leaf from 0 along +Z, its face up: length, width, how it bends down, folds along the middle
    shape=shape or (lambda v:math.sin(PI*min(max(v,0),1)**.72)**.85)
    def f(u,v):
        x=(u*2-1); w=W/2*(shape(v)*(1+tooth*math.sin(v*62+ph)*abs(x))+.02); a=curl*v; z=L*(math.sin(a)/curl if abs(curl)>1e-3 else v); y=-L*((1-math.cos(a))/curl if abs(curl)>1e-3 else 0)
        return (x*w,y+abs(x)*w*fold+wavy*W*math.sin(v*17+x*2.4+ph)*abs(x)-droop*v*v,z)
    return sheet(nu,nv,f,(0,1,0),True)
def veins(h,h2,W,L,n=7,seed=0,dry=0.):
    a,b=col(h),col(h2)
    def f(p):
        x=np.abs(p[:,0])/(W/2); v=np.clip(p[:,2]/L,0,1); m=np.maximum(sm(.09,.03,x),.75*sm(.20,.06,np.abs(((v*n-x*1.1)%1)-.5)*2)*sm(1.1,.2,x)); c=mix(np.tile(a,(len(p),1)),np.tile(b,(len(p),1)),m*.75)
        c=c*(.78+.42*noise3(p*(9/L),seed))[:,None]; return c if not dry else mix(c,col('6a3a1c'),dry*sm(.5,.75,noise3(p*(14/L),seed+3)))
    f.own=1; return f
def merged(ps):
    v=np.concatenate([p.v for p in ps]); n=np.concatenate([p.n for p in ps]); o=0; f=[]
    for p in ps: f.append(p.f+o); o+=len(p.v)
    q=Piece(v,n,np.concatenate(f),None,ps[0].axis,ps[0].kind); return q
def at(p,pos=(0,0,0),r=None,k=1.):
    R=np.eye(3) if r is None else (r if isinstance(r,np.ndarray) else rot(*r)); k=np.array(k if isinstance(k,(tuple,list)) else(k,k,k),float)
    return Piece((p.v*k)@R.T+V(*pos),unit(p.n/k)@R.T,p.f if np.prod(k)>0 else p.f[:,::-1],p.wear,R@np.asarray(p.axis,float),p.kind)
def aim(d,roll=0.):
    # turns +Z to d
    d=unit(V(*d)); return rot(-math.degrees(math.asin(np.clip(d[1],-1,1))),math.degrees(math.atan2(d[0],d[2])),roll)
def stand(d):
    # turns +Y to d
    d=unit(V(*d)); y=V(0,1,0); a=np.cross(y,d); s=np.linalg.norm(a); c=y@d
    if s<1e-6: return np.eye(3) if c>0 else rot(180)
    a=a/s; K=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]]); return np.eye(3)+K*s+K@K*(1-c)
def gear(r,n,d=.18):
    o=[]
    for i in range(n):
        for a,q in((-.30,1-d),(-.20,1.),(.20,1.),(.30,1-d)): g=(i+a)/n*TAU; o.append((math.cos(g)*r*q,math.sin(g)*r*q))
    return o
def kids(scene,node):
    # the children of a node, which a new model replaces
    t=open(os.path.join(D,'..','..',scene+'.tscn'),encoding='utf8').read(); return [node+'/'+n for n in re.findall(r'\[node name="([^"]*)"[^\]\n]*parent="%s"'%re.escape(node),t)]
def on(scene,node,name,keep=(),**o): place(scene,node,name,[k for k in kids(scene,node) if k.split('/')[-1] not in keep],**o)
def run(name,*fs):
    for f in fs:
        if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
    finish(name)
def dense(P,d,closed=True):
    # straight sides cut into short pieces, so that a loop along them keeps its corners
    P=[np.array(p,float) for p in P]; o=[]
    for i in range(len(P) if closed else len(P)-1):
        a,b=P[i],P[(i+1)%len(P)]; n=max(1,int(np.linalg.norm(b-a)/d)); o+=[a+(b-a)*j/n for j in range(n)]
    return o if closed else o+[P[-1]]
def hit(f,o,d,far=.5):
    # where a ray from o along d meets a soft shape
    o=V(*o); d=unit(V(*d)); t=0.
    for _ in range(120):
        h=float(f((o+d*t)[None])[0]); t+=h*.7
        if abs(h)<1e-5 or t>far: break
    return o+d*t
