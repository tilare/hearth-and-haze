# The rug in the middle of the room: a tufted night sky around a sun. Every figure is a pad of wool of its own on
# the ground weave, so its outline stays sharp from any distance and light catches its edge.
# Its paint is the color itself, as a square root (dark wool needs the finer steps), read by trips/rug.gdshader.
# y 0 is the top of the ground weave; the node lies .026 above the floor.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
from mathutils.geometry import delaunay_2d_cdt
M='plum'; FLOOR=-.0205; EDGE=1.915; FIELD=1.375; WREATH=1.735
rng=np.random.default_rng(31)
def ground(p): return .0034*(noise3(np.stack([p[:,0]*2.1,0*p[:,0],p[:,1]*2.1],1),4)-.5)     # wool never lies quite flat
def crooked(p):
    # and nobody ties 4 m of rug perfectly round
    a=np.arctan2(p[:,0],p[:,1]); r=np.hypot(p[:,0],p[:,1]); k=1+(.0040*np.sin(a*3+1)+.0030*np.sin(a*7))*np.minimum(r,1)
    return p*k[:,None]
def lay(T,xz,y,f,c,follow=1.,smooth=None):
    # points on the rug, their height over the ground weave, triangles, colors
    xz=np.asarray(xz,float); w=crooked(xz); v=np.stack([w[:,0],np.asarray(y,float)+ground(xz)*follow,w[:,1]],1); f=np.asarray(f,int)
    f=np.where((np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])[:,1]>0)[:,None],f[:,::-1],f); n=-normals(v,f)
    p=Piece(v,n,f,None,(1,0,0),'sheet'); q=T.put(M,p); N=lambda k,s_:noise3(np.stack([xz[:,0]*k,0*xz[:,0]+s_,xz[:,1]*k],1),s_)
    c=c*(.84+.32*(.65*N(2.7,3)+.35*N(9.,8)))[:,None]          # where the pile was brushed one way or the other
    q.tint=2*np.sqrt(np.clip(c,0,1)); return q
def hue(h,xz,seed=0,much=.16): return col(h)[None]*(1-much/2+much*noise3(np.stack([xz[:,0]*9,0*xz[:,0]+seed,xz[:,1]*9],1),seed))[:,None]
def even(P,d,closed=True):
    P=np.asarray(P,float); Q=np.vstack([P,P[:1]]) if closed else P; L=np.r_[0,np.cumsum(np.hypot(*np.diff(Q,axis=0).T))]; n=max(6,int(round(L[-1]/d))); u=np.linspace(0,L[-1],n+1); u=u[:-1] if closed else u
    # corners stay corners
    if closed:
        D=np.diff(Q,axis=0); D/=np.maximum(np.hypot(*D.T),1e-9)[:,None]; turn=(D*np.roll(D,1,0)).sum(1)
        for s in L[:-1][turn<.80]: u[np.argmin(np.abs(u-s))]=s
    return np.stack([np.interp(u,L,Q[:,i]) for i in(0,1)],1)
def pad(T,P,h,c,d=.013,soft_=.0075,base=0.,seed=0,shade=None):
    # a figure with a round edge and a dark furrow around it. Narrow tips get lower and rounder by themselves
    P=even(P,d); a=((P[:,0]*np.roll(P[:,1],-1)-np.roll(P[:,0],-1)*P[:,1]).sum())/2; P=P if a>0 else P[::-1]; m=len(P)
    t=np.roll(P,-1,0)-np.roll(P,1,0); t/=np.maximum(np.hypot(*t.T),1e-9)[:,None]; inn=np.stack([-t[:,1],t[:,0]],1)
    D=P[None]-P[:,None]; q=(D*inn[:,None]).sum(2); rad=np.where(q>1e-5,(D**2).sum(2)/np.maximum(2*q,1e-9),9.).min(1); s=np.minimum(soft_,.62*rad)
    s=np.minimum(s,(np.roll(s,1)+np.roll(s,-1))/2+.0008); k=np.sqrt(s/soft_)
    rings=[(P-inn*.0040,-.0010*np.ones(m),.42),(P+inn*(s*.12)[:,None],base+h*.50*k,.72),(P+inn*(s*.90)[:,None],base+h*k,1.02)]
    top=rings[-1][0]; lo,hi=top.min(0),top.max(0); g=.042; X,Y=np.meshgrid(np.arange(lo[0]+g/2,hi[0],g),np.arange(lo[1]+g/2,hi[1],g)); I=np.stack([X.ravel(),Y.ravel()],1)
    if len(I):
        b=np.roll(top,-1,0); inside=np.zeros(len(I),bool)
        for u,w in zip(top,b): inside^=((u[1]>I[:,1])!=(w[1]>I[:,1]))&(I[:,0]<(w[0]-u[0])*(I[:,1]-u[1])/(w[1]-u[1]+1e-12)+u[0])
        I=I[inside]; I=I[(np.hypot(*(I[:,None]-top[None]).transpose(2,0,1)).min(1)>.012)] if len(I) else I
    vs=[Vector(p) for p in np.vstack([top,I])] ; o=delaunay_2d_cdt(vs,[(i,(i+1)%m) for i in range(m)],[],1,1e-7); C=np.array([list(p) for p in o[0]]); near=np.hypot(*(C[:,None]-top[None]).transpose(2,0,1)); ix=near.argmin(1); on=near.min(1)<1e-5
    n0=(len(rings)-1)*m; name=np.where(on,n0+ix,-1); extra=np.where(~on)[0]; name[extra]=len(rings)*m+np.arange(len(extra))
    xz=np.vstack([r[0] for r in rings]+[C[extra]]); y=np.concatenate([r[1] for r in rings]+[np.full(len(extra),base+h)]); lum_=np.concatenate([np.full(m,r[2]) for r in rings]+[np.full(len(extra),1.02)])
    J=np.arange(n0+m).reshape(len(rings),m); a_,b_,c_,d_=J[:-1],np.roll(J[:-1],-1,1),np.roll(J[1:],-1,1),J[1:]; F=[np.stack([a_,b_,c_],-1).reshape(-1,3),np.stack([a_,c_,d_],-1).reshape(-1,3)]
    F.append(np.array([[name[i] for i in t] for t in o[2] if len(t)==3]).reshape(-1,3)); C=hue(c,xz,seed) if shade is None else shade(xz); return lay(T,xz,y,np.concatenate(F),C*lum_[:,None])
def line(T,P,w,h,c,closed=False,d=.020,base=0.,taper=None,seed=0):
    # a raised line of yarn, w wide
    P=even(P,d,closed); n=len(P); t=(np.roll(P,-1,0)-np.roll(P,1,0)) if closed else np.gradient(P,axis=0); t/=np.maximum(np.hypot(*t.T),1e-9)[:,None]; s=np.stack([-t[:,1],t[:,0]],1); k=np.ones(n) if taper is None else np.array([taper(i/(n-1)) for i in range(n)])
    U=[(-1.25,-.05,.42),(-.72,.66,.86),(0,1.,1.05),(.72,.66,.86),(1.25,-.05,.42)]; m=len(U)
    xz=np.concatenate([P+s*(u*w/2*k)[:,None] for u,_,_ in U]); y=np.concatenate([base+h*q*np.sqrt(k)-(.001 if q<0 else 0) for _,q,_ in U]); L=np.repeat([l for *_,l in U],n); J=np.arange(n*m).reshape(m,n)
    b=np.roll(J,-1,1) if closed else J; A,B=(J,b) if closed else (J[:,:-1],J[:,1:]); F=np.concatenate([np.stack([A[:-1],B[:-1],B[1:]],-1).reshape(-1,3),np.stack([A[:-1],B[1:],A[1:]],-1).reshape(-1,3)])
    return lay(T,xz,y,F,hue(c,xz,seed)*L[:,None])
def band(T,rows,n,color):
    # rows of (radius or function of the angle, height, brightness); a ring around the middle
    g=np.arange(n)/n*TAU; R=[(r(g) if callable(r) else np.full(n,r)) for r,_,_ in rows]; xz=np.concatenate([np.stack([np.sin(g)*r,np.cos(g)*r],1) for r in R]); y=np.repeat([h for _,h,_ in rows],n).astype(float); L=np.repeat([l for *_,l in rows],n); J=np.arange(n*len(rows)).reshape(-1,n); b=np.roll(J,-1,1)
    F=np.concatenate([np.stack([J[:-1],b[:-1],b[1:]],-1).reshape(-1,3),np.stack([J[:-1],b[1:],J[1:]],-1).reshape(-1,3)]); return lay(T,xz,y,F,(color(xz) if callable(color) else hue(color,xz))*L[:,None])
def twist(T,R,r,c,c2,pitch=.046,y0=.0006):
    # a laid cord, half sunk into the weave: plump strands lying slanted side by side, a dark groove between them
    m=round(TAU*R/pitch); u=np.array([0,.14,.38,.62,.86]); t=(np.arange(m)[:,None]+u).ravel(); g0=t/m*TAU; n=len(t); k=6; o=[]; C=[]; A,B=col(c),col(c2); w=np.tile(np.array([0,.72,1.,1.,.72]),m); q=r*(.76+.27*w)
    for j in range(k):
        a=PI*1.24*(j/(k-1))-.12*PI; g=g0+(j/(k-1)-.5)*1.15*TAU/m; o.append(np.stack([(R-np.cos(a)*q)*np.sin(g),y0+np.sin(a)*q*.90,(R-np.cos(a)*q)*np.cos(g)],1)); C.append((A*w[:,None]+B*(1-w[:,None]))*(.55+.50*max(math.sin(a),0)))
    v=np.concatenate(o); J=np.arange(n*k).reshape(k,n); b=np.roll(J,-1,1); F=np.concatenate([np.stack([J[:-1],b[:-1],b[1:]],-1).reshape(-1,3),np.stack([J[:-1],b[1:],J[1:]],-1).reshape(-1,3)]); return lay(T,v[:,[0,2]],v[:,1],F,np.concatenate(C))
def pose(P,r,a,turn=0.,k=1.):
    # a figure drawn around its own middle, y outward: to radius r at angle a
    P=np.asarray(P,float)*k; c,s=math.cos(turn),math.sin(turn); P=P@np.array([[c,-s],[s,c]]); u=V(math.sin(a),math.cos(a)); v=V(math.cos(a),-math.sin(a)); return u*r+P[:,:1]*v+P[:,1:]*u
def curve(P,n=40): return spline([(a,b,0) for a,b in P],n)[:,:2]
def starry(r,k=5,inn=.50):
    # a fat star with soft points
    g=np.linspace(0,TAU,k*22,False); q=np.abs(((g/TAU*k)%1)-.5)*2; R=r*(inn+(1-inn)*q**1.5); return np.stack([np.sin(g)*R,np.cos(g)*R],1)
def leaf(L,W,bend=.12):
    v=np.linspace(0,1,26); w=W/2*np.sin(PI*v**.80)**.9; x=bend*L*np.sin(PI*v*.5)**2; return np.concatenate([np.stack([x+w,v*L],1),np.stack([x-w,v*L],1)[::-1][1:-1]]),np.stack([x,v*L],1)
def flame(L,W,wave):
    # a ray of the sun, straight or licking to one side
    v=np.linspace(0,1,40); w=W/2*(1-v**1.7)*(.80+.55*np.sin(PI*np.minimum(v*1.25,1))); x=wave*L*np.sin(v*TAU*.95)*v**.6; return np.concatenate([np.stack([x+w,v*L],1),np.stack([x-w,v*L],1)[::-1][1:]])
def tassel(T,q,i,to,floor):
    # to() lays points (across, outward) onto the rug
    tilt=q.uniform(-.22,.22); L=q.uniform(.066,.082); c='d9c69a' if i%2 else 'c9b080'; rows=[]; C=[]
    for v,w,h in((0,.0058,.0085),(.20,.0088,.0110),(.32,.0062,.0078),(.50,.0115,.0070),(1.,.0165,.0022)):
        x=tilt*L*v*v+.004*math.sin(v*5+i)*v
        for u,z,l in((-1,0,.45),(-.55,.80,.9),(0,.84 if v>.4 else 1.05,1.05 if v<.4 else .74),(.55,.80,.95),(1,0,.45)): rows.append((x+u*w,v*L,floor+.0012+h*z+(.0085*(1-v/.3) if v<.3 else 0))); C.append(l*(.72 if abs(v-.32)<.01 else 1))
    R=np.array(rows); J=np.arange(len(R)).reshape(-1,5); F=np.concatenate([np.stack([J[:-1,:-1],J[1:,:-1],J[1:,1:]],-1).reshape(-1,3),np.stack([J[:-1,:-1],J[1:,1:],J[:-1,1:]],-1).reshape(-1,3)]); xz=to(R[:,:2]); lay(T,xz,R[:,2],F,hue(c,xz,i)*np.array(C)[:,None],follow=0)
def rug():
    T=Shape('rug'); T.reach=.02
    night=lambda p:col('241c46')[None]*(.86+.28*noise3(np.stack([p[:,0]*2.6,0*p[:,0],p[:,1]*2.6],1),8))[:,None]+col('4a2a5c')[None]*(.32*sm(.55,1.,np.hypot(*p.T)/FIELD))[:,None]
    petal=lambda r,d,k=8:(lambda g:r*(1+d*np.cos(g*k)))
    # ground weave, from the middle outward; each part ends under the next cord
    band(T,[(.0005,0,1)]+[(r,0,1) for r in np.linspace(.05,.45,9)]+[(petal(.500,.03),0,1),(petal(.552,.055),0,.8)],240,'5c2038')
    band(T,[(petal(.552*q,.055),0,l) for q,l in((1.0,.6),(1.045,.9))]+[(petal(r,.045*(1-i/16)),0,1.) for i,r in enumerate(np.linspace(.60,FIELD+.01,17))],240,night)
    band(T,[(r,0,1) for r in np.linspace(FIELD-.005,WREATH+.005,9)],260,'54213c')
    band(T,[(r,0,1) for r in np.linspace(WREATH-.005,EDGE-.02,5)]+[(EDGE-.006,-.0014,.95),(EDGE+.004,-.006,.75),(EDGE+.006,-.012,.55),(EDGE+.002,FLOOR,.35)],280,'38224f')
    # the golden petals that have always been around the middle
    g=np.linspace(0,TAU,640,False); line(T,np.stack([np.sin(g),np.cos(g)],1)*petal(.555,.055)(g)[:,None],.040,.0072,'c08430',True)
    line(T,np.stack([np.sin(g),np.cos(g)],1)*petal(.515,.058)(g)[:,None],.010,.0036,'e0c890',True)
    # the sun
    for i in range(16):
        a=(i+.5)*TAU/16; big=i%2
        P=flame(.275 if big else .225,.082 if big else .064,0 if big else .070); pad(T,pose(P,.205,a if big else a),.0052,'cf9236' if big else 'b2582c',seed=i)
        if not big: continue
        line(T,pose(np.stack([0*np.linspace(0,1,8),np.linspace(.03,.17,8)],1),.205,a),.009,.0022,'8a4a1e',base=.0050,taper=lambda t:1-.7*t)
    pad(T,np.stack([np.sin(g),np.cos(g)],1)*.206,.0066,'d29a3e',soft_=.012,seed=40)
    line(T,np.stack([np.sin(g),np.cos(g)],1)*.176,.011,.0026,'8a4a1e',True,base=.0062)
    for i in range(8):
        P,m=leaf(.128,.066,0.); pad(T,pose(P,.026,i*TAU/8),.0040,'6a2c56' if i%2 else '7e3862',base=.0062,soft_=.0060,seed=50+i); line(T,pose(m[4:20],.026,i*TAU/8),.007,.0018,'d6a85a',base=.0100,taper=lambda t:1-.6*t)
    pad(T,np.stack([np.sin(g[::8]),np.cos(g[::8])],1)*.030,.0060,'e6d2a0',base=.0080,d=.006)
    # clouds along the horizon of the night: two banks of soft humps, the nearer with a bright hem
    def bank(top,seed,n):
        q=np.random.default_rng(seed); H=[]
        for s in range(8):
            for x,r in n: H.append(((s+x)*TAU/8+q.uniform(-.012,.012),r*q.uniform(.92,1.08)))
        def f(g):
            y=np.full(len(g),top)
            for a,r in H: d=np.abs((g-a+PI)%TAU-PI)*FIELD*.90; y=np.maximum(y,top-.02+np.sqrt(np.maximum(r*r-d*d,0)))
            return FIELD-y
        return f
    far=bank(.030,3,[(.0,.150),(.13,.115),(.27,.080),(-.13,.115),(-.27,.080),(.5,.060)]); near=bank(.016,5,[(.5,.120),(.37,.090),(.63,.090),(.24,.064),(.76,.064),(.0,.070),(.12,.050),(-.12,.050)])
    for f,h,c in((far,.0034,'3c3268'),(near,.0062,'5a4a86')): band(T,[(lambda a,f=f:f(a)-.0040,-.001,.42),(lambda a,f=f:f(a)+.001,h*.55,.75),(lambda a,f=f:f(a)+.006,h,1.05)]+[(lambda a,f=f,q=q:f(a)*(1-q)+FIELD*q+.006*(1-q),h*(1-.25*q),1.05-.33*q) for q in(.35,.7,1.)],600,c)
    G=np.linspace(0,TAU,2400,False)
    for f,off,w,h,b,c in((near,.013,.0085,.0024,.0056,'b9a6d2'),(far,.012,.0070,.0018,.0030,'6e5f9c')): line(T,np.stack([np.sin(G),np.cos(G)],1)*(f(G)+off)[:,None],w,h,c,True,d=.017,base=b)
    # in the night: four moons with a star in their lap, four comets
    mo=np.array(crescent(.128,56,cut=.80,off=.40)); mo=mo-mo.mean(0)*.0
    for i in range(4):
        a=(i+.5)*TAU/4; t=[.35,-.4,.3,-.35][i]; P=pose(mo@np.array([[0,1],[-1,0]]),.875,a,t); pad(T,P,.0060,'dcc794',seed=60+i,soft_=.010)
        pad(T,pose(starry(.043),.875,a,t)+0*P[0]+(pose([(0,.050)],.875,a,t)-pose([(0,0)],.875,a,t)),.0052,'c98a34',d=.006,soft_=.006,seed=70+i)
    for i in range(4):
        a=i*TAU/4; s=1 if i%2 else -1
        for j,(e,w,c) in enumerate(((.000,.022,'d9c8a0'),(.050,.017,'8f7fb8'),(-.050,.017,'c98a34'))):
            Q=curve([(0,0),(-.10*s,.026+e*.4),(-.21*s,.030+e*.9),(-.33*s,.004+e*1.25)],40); line(T,pose(Q+V(.13*s,0),.855,a),w,.0042,c,taper=lambda t:max(1-t**1.6,.08)*min(1,.5+t*5),d=.010,seed=80+j)
        pad(T,pose(starry(.074,5,.54)+V(.135*s,0),.855,a,0),.0066,'d9a044',d=.007,soft_=.009,seed=90+i)
    # small stars, where there is room
    taken=[(pose([(0,0)],.875,(i+.5)*TAU/4)[0],.190) for i in range(4)]+[(pose([(x*(1 if i%2 else -1),.01)],.855,i*TAU/4)[0],r) for i in range(4) for x,r in((.135,.115),(.02,.095),(-.08,.095),(-.17,.085))]
    q=np.random.default_rng(17); n=0
    for _ in range(6000):
        a,r=q.uniform(0,TAU),math.sqrt(q.uniform(.64**2,1.24**2)); p=V(math.sin(a)*r,math.cos(a)*r); size=.030 if n<14 else .020 if n<40 else .0095
        if n>=104: break
        if r>far(np.array([a]))[0]-size-.022 or any(np.hypot(*(p-c))<w+size+.012 for c,w in taken): continue
        taken.append((p,size+.022)); k=n; n+=1
        if size>.01: pad(T,pose(starry(size,5 if k%3 else 4,.46),0,0,q.uniform(0,TAU))+p,.0044,('e2d3a6','cf9a48','b3a3d6')[k%3],d=.0065,soft_=.0048,seed=k)
        else: u=np.linspace(0,TAU,9,False); pad(T,np.stack([np.cos(u),np.sin(u)],1)*size*q.uniform(.7,1.1)+p,.0036,('d8c89c','9a8cc4')[k%2],d=.004,soft_=.006,seed=k)
    # the wreath: a vine in waves, two leaves and a blossom or a berry in every bend
    mid=(FIELD+WREATH)/2; k=20; wave=lambda g:mid+.066*np.sin(g*k); on=lambda a:V(math.sin(a),math.cos(a))*wave(a)
    line(T,np.stack([np.sin(G),np.cos(G)],1)*wave(G)[:,None],.017,.0046,'7d8a58',True)
    for i in range(k*2):
        c=(i+.5)*TAU/(k*2); s=1 if i%2==0 else -1          # the crest of this wave, and which way it swings
        for j,(da,th,L,W) in enumerate(((-.03,.80,.098,.046),(.03,-.80,.092,.044),(.20,1.02,.108,.048))):
            # two hang into the bend beside the blossom, one leans on along the vine outside of it
            a=c+da*TAU/(k*2); th=(PI if (s>0)==(j<2) else 0)+(th if j<2 else th*s)+q.uniform(-.06,.06); P,m=leaf(L*q.uniform(.95,1.05),W,.12*(1 if j%2 else -1)); b=on(a); w=lambda X:pose(X,0,a,th)+b
            pad(T,w(P),.0048,('6f8a5c','8a9a5e','55785e')[(i+j)%3],d=.012,soft_=.0062,seed=i*3+j); line(T,w(m[3:21]),.0058,.0017,'c9c48c',base=.0046,d=.016,taper=lambda t:1-.75*t)
        # the blossom hangs into the bend
        a=c+.02; r=mid-s*.055; p=V(math.sin(a),math.cos(a))*r
        line(T,curve([on(c-.10*TAU/(k*2)),(on(c)+p)/2+V(math.cos(a),-math.sin(a))*.012,p],14),.009,.0036,'7d8a58')
        if i%2==0: 
            for j in range(5): P,_=leaf(.050,.036,0); pad(T,pose(P,.008,j*TAU/5+a)+p,.0058,'cfa0a8' if j%2 else 'dab4b0',d=.009,soft_=.0062,seed=i+j)
            u=np.linspace(0,TAU,13,False); pad(T,np.stack([np.cos(u),np.sin(u)],1)*.0145+p,.0050,'d39a3e',d=.005,base=.0050)
        else:
            for x,y in((0,0),(.026,.012),(-.022,.020)): u=np.linspace(0,TAU,13,False); pad(T,np.stack([np.cos(u),np.sin(u)],1)*.0165+p+pose([(x,y*-s)],0,a)[0],.0070,'a83e48',d=.005,soft_=.010,seed=i)
    # the rim: a row of half moons
    for i in range(72):
        a=(i+.5)*TAU/72; u=np.linspace(-PI/2,PI/2,22); P=np.stack([np.sin(u)*.056,np.cos(u)*.074],1); P=np.concatenate([P,np.stack([np.linspace(.050,-.050,9),.006*np.ones(9)],1)[1:-1]]); pad(T,pose(P,WREATH+.030,a),.0048,('8a6ea6','b98a3c','8a6ea6','a35a72')[i%4],d=.012,seed=i)
    twist(T,FIELD,.0140,'d0953c','8c5420'); twist(T,WREATH,.0140,'d0953c','8c5420'); twist(T,EDGE-.004,.0150,'8a4a72','3a1c40',.050,y0=-.0030)
    # tassels, combed by nobody
    N=228
    for i in range(N):
        a=(i+q.uniform(-.12,.12))*TAU/N; tassel(T,q,i,lambda P,a=a:pose(P,EDGE+.002,a),FLOOR)
    print('RUG',sum(len(p.v) for p in T.parts[M]),'points',sum(len(p.f) for p in T.parts[M]),'triangles',len(T.parts[M]),'pieces')
    place('room/tower_room','Decor/Rug','rug',keep=True,stay=True)
def box(w,h,r):
    # a rectangle with round corners, w and h from the middle to its sides
    o=[]
    for x,y,a in((w-r,h-r,0),(r-w,h-r,1),(r-w,r-h,2),(w-r,r-h,3)): o+=[(x+r*math.cos(t),y+r*math.sin(t)) for t in np.linspace(a*PI/2,(a+1)*PI/2,9)]
    return np.array(o)
def cording(T,P,r,c,c2,pitch=.046,y0=.0006):
    # twist() along any closed line
    L=np.hypot(*(np.roll(P,-1,0)-P).T).sum(); m=round(L/pitch); Q=np.vstack([P,P[:1]]); l=np.r_[0,np.cumsum(np.hypot(*np.diff(Q,axis=0).T))]; to=lambda s:np.stack([np.interp(s%L,l,Q[:,i]) for i in(0,1)],1); u=np.array([0,.14,.38,.62,.86]); s0=((np.arange(m)[:,None]+u).ravel())*L/m; n=len(s0); k=6; w=np.tile(np.array([0,.72,1.,1.,.72]),m); q=r*(.76+.27*w); A,B=col(c),col(c2); xz=[]; y=[]; C=[]
    for j in range(k):
        a=PI*1.24*(j/(k-1))-.12*PI; s=s0+(j/(k-1)-.5)*1.15*L/m; d=to(s+.012)-to(s-.012); d/=np.hypot(*d.T)[:,None]; xz.append(to(s)+np.stack([-d[:,1],d[:,0]],1)*(np.cos(a)*q)[:,None]); y.append(y0+np.sin(a)*q*.90); C.append((A*w[:,None]+B*(1-w[:,None]))*(.55+.50*max(math.sin(a),0)))
    J=np.arange(n*k).reshape(k,n); b=np.roll(J,-1,1); F=np.concatenate([np.stack([J[:-1],b[:-1],b[1:]],-1).reshape(-1,3),np.stack([J[:-1],b[1:],J[1:]],-1).reshape(-1,3)]); return lay(T,np.concatenate(xz),np.concatenate(y),F,np.concatenate(C))
def mat():
    # the mat before the hearth: a fire between two moons, plainer than the rug. Seen from the room the fire burns upward, toward +X
    T=Shape('hearth_mat'); T.reach=.02; W,H=.535,.725; q=np.random.default_rng(8); floor=-.0145; to=lambda P,x=0.,y=0.,k=1.,t=0.:(np.asarray(P,float)@np.array([[math.cos(t),math.sin(t)],[-math.sin(t),math.cos(t)]])*k+V(x,y))[:,::-1]
    pad(T,box(W,H,.05),.0,'38224f',d=.03,seed=3); pad(T,box(W-.085,H-.085,.03),.0008,'54213c',d=.03,seed=4,soft_=.004)
    cording(T,even(box(W-.085,H-.085,.03),.01),.0120,'d0953c','8c5420',y0=.0010); cording(T,even(box(W,H,.05),.01),.0140,'8a4a72','3a1c40',.050,y0=-.0030)
    # the fire: three tongues, one in the other
    seg=lambda P,n=16:curve(P,n)[:-1]; fire=np.concatenate([seg([(.0,.0),(.075,.010),(.122,.070),(.122,.150),(.098,.205),(.112,.275)],26),seg([(.112,.275),(.060,.232),(.040,.275),(.010,.410)]),seg([(.010,.410),(-.012,.315),(-.050,.245),(-.072,.222),(-.118,.262)]),seg([(-.118,.262),(-.104,.175),(-.126,.095),(-.075,.012),(0,0)],22)])
    pad(T,to(fire,0,-.265,1.30),.0050,'a8452a',d=.014,soft_=.010,seed=1); pad(T,to(fire*V(-1,1),0,-.238,.86),.0040,'d08232',d=.012,base=.0045,soft_=.009,seed=2); pad(T,to(fire,.004,-.215,.46),.0034,'ecd29a',d=.010,base=.0080,soft_=.007,seed=5)
    for s in(-1,1):
        # a moon on each side, open toward the fire, a sprig below it and a few sparks
        mo=np.array(crescent(.092,44,cut=.80,off=.40)); pad(T,to(mo*V(-s,1),s*.415,.085,1,s*.25),.0052,'dcc794',soft_=.009,seed=6+s); pad(T,to(starry(.030),s*.372,.098),.0046,'c98a34',d=.007,soft_=.005,seed=9+s)
        st=curve([(s*.130,-.262),(s*.24,-.250),(s*.35,-.205),(s*.455,-.115)],24); line(T,st[:,::-1],.013,.0040,'7d8a58')
        for j,(k,side) in enumerate(((5,1),(9,-1),(13,1),(17,-1),(24,0))):
            P,m=leaf(.098-.004*j,.044,.10*side); d=st[min(k+1,24)]-st[max(k-1,0)]; th=math.atan2(d[1],d[0])-PI/2+side*s*.80; g=lambda X:to(X,*st[k],1.,th); pad(T,g(P),.0046,('6f8a5c','8a9a5e','55785e')[j%3],d=.012,soft_=.006,seed=20+j); line(T,g(m[3:21]),.0058,.0017,'c9c48c',base=.0044,d=.016,taper=lambda t:1-.75*t)
        for x,y,r in((.225,.225,.020),(.300,-.045,.017),(.505,.255,.017),(.235,.040,.010),(.355,.265,.010),(.520,-.030,.010)): pad(T,to(starry(r,5 if r>.012 else 4,.48),s*x,y,1.,q.uniform(0,6)),.0042,'e2d3a6' if r<.018 else 'cf9a48',d=.006,soft_=.0048,seed=int(r*1000))
    # dots in the border, tassels at both ends
    for p in even(box(W-.042,H-.042,.04),.098): u=np.linspace(0,TAU,11,False); pad(T,np.stack([np.cos(u),np.sin(u)],1)*.0125+p,.0044,'b98a3c',d=.006,soft_=.007)
    for s in(-1,1):
        for i in range(19): x=(i-9)*.0535+q.uniform(-.005,.005); tassel(T,q,i,lambda P,x=x,s=s:np.stack([P[:,0]+x,s*(H+.004+P[:,1])],1),floor)
    print('MAT',sum(len(p.f) for p in T.parts[M]),'triangles'); place('room/tower_room','Decor/HearthRug','hearth_mat',keep=True,at=(3.65,.020,-.45))
run('rug',rug,mat)
