# Buds as they lie on the rolling tray: dense spears of pointed calyxes, frosted, with curling orange hairs. The tray, the four jars
# of pipeweed and the jar of the mice share them. Exec it after sdf and dye.py.
def leaf_piece(L,W,bend=.25,lobes=0,n=(14,8)):
    # a leaf along +Z, its top to +Y, with a fold along the middle
    def f(u,v): s=(v-.5)*2; w=W*math.sin(min(u*1.02,1)*math.pi)**.75*(1-.35*u)*(1+(.22*abs(math.sin(u*math.pi*lobes)) if lobes else 0)); return V(s*w,.22*W*abs(s)+bend*L*(.25-(u-.5)**2)-.0*u,u*L)
    return sheet(n[0],n[1],f,(0,1,0),True)
def frame(n,t): # rotation: +Y to n, +Z along t
    n=unit(V(*n)); t=V(*t); t=unit(t-n*(t@n)); return np.stack([np.cross(n,t),n,t],1)
KINDS=[dict(deep='3a2258',body='6f47a0',tip='a07ac8',low='3f5a34',hair='f08a2c',frost='efe6ff',mix=.18), # purple
       dict(deep='2f5224',body='7fb040',tip='c4dc78',low='4c7a30',hair='f2782a',frost='fbffe8',mix=.22),  # lime
       dict(deep='1f3d3a',body='4a9070',tip='9fd0a8',low='4a3a78',hair='ffab4a',frost='eefcff',mix=.45)]  # blue green, purple below
W_=alb('cream'); bud_col=lambda h:np.minimum(lin(h)*1.35/W_,1.9)
def bud(T,c,M,r,LL,kind,seed,fine=1.0,mat='cream',frost_mat='eye_gloss',frosty=None):
    # `fine` below 1: fewer and larger calyxes with fewer points, for buds seen from further away. `kind` is a number or a dict of colors
    q=np.random.default_rng(seed); K=KINDS[kind] if isinstance(kind,int) else kind; col=bud_col; big=fine**-.5; sg=lambda n:max(5,int(round(n*fine**.4))); N=int(150*(LL/.055 if fine==1 else 1)*fine); D1,B1,T1,L1=[col(K[k]) for k in('deep','body','tip','low')]; FR=col(K['frost'])
    prof=lambda t:r*(math.sin(math.pi*min(1,.16+t*.86))**.70)*(1-.28*t)*(1+.10*math.sin(t*19+seed)); at=lambda v:c+M@V(*v)
    T.put(mat,lathe([(0,0)]+[(prof(t)*.62,LL*t) for t in np.linspace(.03,.94,12)]+[(0,LL*.97)],24 if fine==1 else 0,16 if fine==1 else 9),c,M,tint=D1*.8); T.put(mat,rope([at((0,-.0075 if fine==1 else -.0010,0)),at((.0004,-.002,0)),at((0,.004,0))],.0019,4),tint=col('8a9a5a'))
    def put(p,o,R_,tint): T.put(mat,p,at(o),M@R_,tint=tint)
    frost=[]
    for i in range(N): # calyxes: a drop with a point, each overlapping the one above
        t=((i+.5)/N); a=i*2.39996+q.uniform(-.22,.22); w=prof(t); y=LL*(.02+.93*t); up=.75+1.6*t+q.uniform(-.15,.25); d=unit(V(math.sin(a),up,math.cos(a))); s=r*(.58-.16*t)*q.uniform(.82,1.2)*big; o=V(math.sin(a)*w*.74,y,math.cos(a)*w*.74)
        base=mix(B1[None],D1[None],q.uniform(0,.35))[0]; base=mix(base[None],L1[None],K['mix']*(1 if q.uniform()<.4 else 0))[0]*q.uniform(.86,1.16); n=unit(V(math.sin(a),.2,math.cos(a))); R_=frame(n,d)
        p=lathe([(0,-.10*s),(.30*s,.02*s),(.37*s,.25*s),(.28*s,.58*s),(.12*s,.88*s),(.0,1.12*s)],sg(14),sg(9)); p.v=p.v[:,[0,2,1]]*V(1,.72,1)+V(0,1,0)*(.10*(p.v[:,1:2]/s)**2*s); p.n=unit(p.n[:,[0,2,1]]); p.f=p.f[:,::-1]
        put(p,o,R_,lambda v,base=base,s=s:mix(mix(np.tile(D1,(len(v),1)),np.tile(base,(len(v),1)),sm(-.1,.45 if fine==1 else .62,v[:,2]/s)),np.tile(T1,(len(v),1)),.75*sm(.45,1.05,v[:,2]/s))+FR*(.30*sm(.35,.9,noise3(v*2600+i,2)))[:,None])
        for k in range(int(round(8*fine)) if frosty is None else frosty): # trichomes, like frost: a short stalk's head on the skin of it
            z=q.uniform(.2,1.0)*s; g=q.uniform(-1.2,1.2); rr=.34*s*(1-.75*max(0,z/s-.3)); frost.append(at(o+R_@V(math.sin(g)*rr,math.cos(g)*rr*.72+.10*(z/s)**2*s+.00022,z)))
        if q.uniform()<.30: # hairs that curl
            e=o+R_@V(0,.25*s,.9*s); h=q.uniform(.55,1.05)*r*.36; cu=(V(*q.uniform(-1,1,3))-.4*n)*h*.9; out_=unit(d+.6*n); T.put(mat,rope([at(e-out_*h*.15),at(e+out_*h*.35),at(e+out_*h*.75+cu*.5),at(e+out_*h*.80+cu*1.2)],lambda t,h=h:.00046*(1-.55*t),sg(7)),tint=col(K['hair'])*q.uniform(.75,1.15))
    for i in range(9 if fine==1 else 6): # sugar leaves between them
        t=q.uniform(.05,.72); a=i*2.4+q.uniform(-.3,.3); w=prof(t); d=unit(V(math.sin(a),.9+t,math.cos(a))); n=unit(V(math.sin(a),-.1,math.cos(a))); l=leaf_piece(r*q.uniform(.85,1.2),r*.15,.22,4,(14,8) if fine==1 else (6,4)); put(l,V(math.sin(a)*w*.62,LL*t,math.cos(a)*w*.62),frame(n,d),lambda v,l_=r:mix(np.tile(L1*.75,(len(v),1)),np.tile(T1,(len(v),1)),.6*sm(.3,1,v[:,2]/l_)))
    for f in frost: T.put(frost_mat,ball(.00026*q.uniform(.7,1.5),seg=5,rings=3),f,tint=FR/ FR.max())
class Smaller:
    # puts everything down K times as large, around o
    def __init__(s,T,o,K,R=None): s.T=T; s.o=V(*o); s.K=K; s.R=np.eye(3) if R is None else R
    def put(s,m,p,pos=(0,0,0),r=None,k=1.0,tint=None): R=np.eye(3) if r is None else (rot(*r) if not isinstance(r,np.ndarray) else r); return s.T.put(m,p,s.o+s.R@V(*pos)*s.K,s.R@R,k*s.K,tint)
def jarful(T,R,h,kinds,seed,fine=.22,r=.0150,L=.046,around=8,layers=3,top=5):
    # a jar full of them, its floor at zero: rings along the glass, a few on top, and in the middle, where nobody looks, a dark lump
    q=np.random.default_rng(seed); H_=h-r*1.2; K0=kinds[0]
    T.put('cream',lathe([(0,.001),(R*.60,.001),(R*.62,h*.4),(R*.55,h*.80),(0,h*.86)],12,20),tint=bud_col(K0['deep'])*.38)
    n=0
    def one(a,d,y,yaw,pitch,rr):
        nonlocal n; M=rot(0,yaw,0)@rot(pitch,0,0); LL=L*q.uniform(.85,1.12); bud(T,V(math.sin(a)*d,y,math.cos(a)*d)-M@V(0,LL*.47,0),M,rr,LL,kinds[n%len(kinds)],seed*50+n,fine,frosty=1 if n%2 else 0); n+=1
    for j in range(layers):
        y=r+(H_-r)*(j+.25)/layers
        for i in range(around): a=(i+.5*(j%2)+q.uniform(-.12,.12))/around*TAU; rr=r*q.uniform(.90,1.08); one(a,R-rr*1.04,y+q.uniform(-.003,.003),math.degrees(a)+90*(1 if q.uniform()<.5 else -1)+q.uniform(-10,10),q.uniform(25,95),rr)
    for i in range(top): a=(i+q.uniform(-.2,.2))/max(top-1,1)*TAU; one(a,0 if i==top-1 else R*.50,h-r*(.6 if i<top-1 else .15),q.uniform(0,360),q.uniform(70,100),r)
