# The aquarium: sand with ripples, pebbles, shells, the sunken tower, water plants and lily pads. Origin at the middle of the globe.
# fishing/hermit_crab.gd repeats height() and the places of the stones; fishing/fish.gd knows where the tower stands (TOWER) and how high the sand may come (FLOOR); the globe is .4925 inside
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
from sdf import *
exec(open(os.path.join(HERE,'dye.py')).read())
P='cream'; rng=np.random.default_rng(63); INSIDE=.4885
def col(h): return dye(P,h)
def grain(h,s=70,k=.3,seed=0): c=col(h); return lambda p:np.outer(1-k/2+k*noise3(p*s,seed),c)
TX,TZ=-.13,-.10
def height(x,z):
    # soft dunes, small ripples along them, a hollow washed out around the tower and a drift behind it
    x,z=np.asarray(x,float),np.asarray(z,float); y=-.306+.012*np.sin(x*9+1.2+z*3)+.009*np.sin(z*11-x*4+.6)
    way=x*.80+z*.60+.018*np.sin(x*14-z*17)+.010*np.sin(z*31+x*9); y=y+.0026*np.abs(np.sin(way*74))**.8*(.55+.45*np.sin(x*8-z*6))
    d=np.hypot(x-TX,z-TZ); y=y-.010*np.exp(-((d-.078)/.022)**2)+.012*np.exp(-((x-TX-.09)**2+(z-TZ-.07)**2)/.0040); return np.clip(y,-.332,-.280)
def outward_up(q): return float(q.n[:,1].mean())
def bed():
    T=Hero('aquarium_bed',group='aquarium'); N,M=180,64; g=np.arange(N)/N*TAU; s,c=np.sin(g),np.cos(g); rim=np.full(N,.385)
    for _ in range(12): rim=np.sqrt(INSIDE**2-height(s*rim,c*rim)**2)
    top=[np.array([[0,height(0,0),0]])]+[np.stack([s*rim*t,height(s*rim*t,c*rim*t),c*rim*t],1) for t in np.linspace(1/M,1,M)]; low=[]
    for t in(.88,.70,.48,.25): r=rim*t; low.append(np.stack([s*r,-np.sqrt(INSIDE**2-r*r),c*r],1))
    under=np.stack([s*rim,height(s*rim,c*rim),c*rim],1); q=grid(top,False,None,V(0,1,0)); base=grid([under]+low+[np.array([[0,-INSIDE,0]])],False,None,V(0,1,0))   # two sheets, or the edge is shaded dark and ragged
    sand,dark,pale=col('d3b27c'),col('a88452'),col('ead3a2')
    def tint(p):
        d=height(p[:,0],p[:,2]); e=.006; hollow=(height(p[:,0]+e,p[:,2])+height(p[:,0]-e,p[:,2])+height(p[:,0],p[:,2]+e)+height(p[:,0],p[:,2]-e))/4-d
        k=np.clip(hollow/.0016,-1,1); return (np.tile(sand,(len(p),1))*(1-np.abs(k))[:,None]+np.maximum(k,0)[:,None]*dark+np.maximum(-k,0)[:,None]*pale)*(.90+.20*noise3(p*160,2)*1+.10*noise3(p*12,5))[:,None]
    if outward_up(q)<0: q=Piece(q.v,-q.n,q.f[:,::-1],q.wear,q.axis,q.kind)
    T.put(P,q,(0,0,0),tint=tint); T.put(P,base,(0,0,0),tint=lambda p:np.tile(sand*.92,(len(p),1)))
    hues=('8d9aa0','a99a90','6f7c86','c2ad8c','8a7698','b98a58','5f7f7c')
    put=lambda x,z,r,h,k:T.put(P,stone((r*2,r*1.35,r*1.7),k,7,.9,.7),(x,float(height(x,z))+r*.28,z),(rng.uniform(-12,12),rng.uniform(0,360),rng.uniform(-12,12)),tint=grain(h,120,.4,k))
    n=0
    for x,z,big in((.20,.13,.034),(-.02,.24,.026),(.10,-.23,.030),(-.27,-.02,.024),(.30,-.06,.022)):
        put(x,z,big,hues[n%7],n+1); n+=1
        for _ in range(5): a=rng.uniform(0,TAU); d=big+rng.uniform(.010,.034); put(x+math.sin(a)*d,z+math.cos(a)*d,rng.uniform(.006,.013),hues[int(rng.integers(7))],n+1); n+=1
    for _ in range(14): a=rng.uniform(0,TAU); d=.33*math.sqrt(rng.random()); x,z=math.sin(a)*d,math.cos(a)*d; (put(x,z,rng.uniform(.004,.008),hues[int(rng.integers(7))],n+1) if math.hypot(x-TX,z-TZ)>.09 else None); n+=1
    # a scallop, a snail shell, a starfish
    def fan(u,v): a=(u-.5)*2.3; r=.030*v**.8*(1+.05*np.cos((u-.5)*46)*v); return V(math.sin(a)*r,.010*math.sin(v*2.3)+.0016*math.cos((u-.5)*46)*v,math.cos(a)*r)
    x,z=.06,.17; T.put(P,sheet(72,18,fan,(0,1,0),True),(x,float(height(x,z))-.0060,z),(1,40,2),tint=lambda p:np.stack([mix(col('f0d9c4'),col('d98a72'),sm(.4,1,abs(math.sin(r*230)))) for r in np.hypot(p[:,0],p[:,2])]))
    x,z=.20,-.02; w=[]; 
    for t in np.linspace(0,1,70): a=t*TAU*2.6; r=.016*(1-t)**.9; w.append((math.sin(a)*r,.006+.030*t,math.cos(a)*r))
    T.put(P,rope(w,lambda t:.0105*(1-t)**.9+.0012,90),(x,float(height(x,z))+.004,z),(62,-30,0),tint=lambda p:mix(np.tile(col('e2c9a0'),(len(p),1)),col('a8683f'),sm(.45,.8,noise3(p*150,4))))
    x,z=-.05,.30; y=float(height(x,z))+.0045
    for i in range(5): a=i*TAU/5+.3; T.put(P,rope([(0,.0015,0),(math.sin(a)*.013,.0012,math.cos(a)*.013),(math.sin(a+.12)*.026,-.0015,math.cos(a+.12)*.026)],lambda t:.0066*(1-t)**.7+.0018,14),(x,y,z),tint=grain('d9743f',260,.5,i))
    T.put(P,ball(.0072,(1,.7,1),16,10),(x,y+.001,z),tint=grain('e08a50',260,.5,9))
    tower(T); place('props/aquarium','Visual/Water/Bed','aquarium_bed')
def tower(T):
    # like the one it stands in, but it went down first
    R=rot(4,20,-7); O=V(TX,-.352,TZ); st=lambda m,q,p=(0,0,0),r=(0,0,0),tint=None:T.put(m,q,O+R@V(*p),R@(rot(*r) if isinstance(r,tuple) else r),tint=tint); W=('8c8a94','7a7884','9d968f','6d7480','a39ea6')
    rad=lambda y:np.interp(y,[0,.05,.27],[.064,.058,.051]); st(P,lathe([(0,0),(.058,0),(.052,.05),(.045,.272),(0,.272)],0,36),(0,0,0),tint=grain('4c4a55',80,.3))
    n=11; h=.0205
    for k in range(13):
        y=(k+.5)*h; r=rad(y)
        for i in range(n):
            a=(i+(k%2)*.5)/n*360; m=(a+180)%360-180
            if abs(m)<16 and .175<y<.232 or abs(m-10)<17 and y<.075: continue
            q=stone((TAU*r/n*.94,h*.93,.0125),k*n+i,5,.6,.7); st(P,q,(math.sin(math.radians(a))*(r-.0035),y,math.cos(math.radians(a))*(r-.0035)),(0,a,0),tint=lambda p,c=W[int(rng.integers(5))],k=k:mix(np.tile(col(c),(len(p),1)),col('5d8a5a'),np.clip(1.05-k*.12+.5*(noise3(p*90,k)-.5),0,.75))*(.85+.3*noise3(p*160,k))[:,None])
    for y,r in((.170,.0585),(.268,.0570)): st(P,hoop(r,.0062,44,1.0),(0,y,0),tint=grain('b3a99c',110,.35))
    # the window still has a light on. Nobody knows
    a=0; st(P,plate([(-.0105,-.018),(.0105,-.018),(.0105,.008)]+[(math.cos(t)*.0105,.008+math.sin(t)*.0105) for t in np.linspace(0,math.pi,12)][1:-1]+[(-.0105,.008)],.004,.001),(0,.202,.0500),tint=.4); st('window_light',plate([(-.0088,-.016),(.0088,-.016),(.0088,.008)]+[(math.cos(t)*.0088,.008+math.sin(t)*.0088) for t in np.linspace(0,math.pi,12)][1:-1]+[(-.0088,.008)],.003,.001),(0,.202,.0525))
    st(P,rope([(-.0125,.184,.054),(-.0125,.210,.054),(-.0085,.2205,.0535),(0,.2245,.053),(.0085,.2205,.0535),(.0125,.210,.054),(.0125,.184,.054)],.0030,30),tint=grain('b3a99c',110,.3)); st(P,rope([(0,.184,.0555),(0,.223,.0545)],.0013),tint=.35)
    b=math.radians(10); d=V(math.sin(b),0,math.cos(b)); o=d*.0575; st(P,plate([(-.015,.0),(.015,.0),(.015,.046)]+[(math.cos(t)*.015,.046+math.sin(t)*.015) for t in np.linspace(0,math.pi,14)][1:-1]+[(-.015,.046)],.005,.0012),(o[0],0,o[2]),(0,10,0),tint=grain('5a3a28',140,.5)); st('brass',ball(.0024),(o[0]+.009,.036,o[2]+.004))
    # the roof: rings of shingles, some gone
    st(P,lathe([(0,.118),(.004,.113),(.040,.050),(.072,.002),(.066,-.003),(0,0)],0,40),(0,.272,0),tint=grain('3d2540',90,.3))
    for k in range(8):
        y=.004+k*.0140; r=float(np.interp(y,[0,.050,.118],[.076,.043,.004])); m=max(6,int(TAU*r/.0165))
        for i in range(m):
            if rng.random()<.06 and k<6: continue
            a=(i+(k%2)*.5)/m*360; q=stone((TAU*r/m*.96,.0215,.0050),k*31+i,5,.75,.7); st(P,q,(math.sin(math.radians(a))*(r-.002),.272+y+.006,math.cos(math.radians(a))*(r-.002)),rot(0,a,0)@rot(-32,0,0),tint=grain(('6b3a72','7a4580','5a3164')[int(rng.integers(3))],110,.4,i))
    st('brass',ball(.0062,(1,1.1,1),16,12),(0,.394,0)); st('brass',rope([(0,.386,0),(0,.412,0)],.0014)); st('brass',plate(crescent(.0085),.0022,.0006),(0,.418,0))
# ------------------------------------------------ what grows there. Everything is rooted in the sand and stays inside the glass
G,R_,B_='weed_green','weed_red','weed_teal'; SURFACE=.294
def keep(q,far=.463):
    # inside the globe and below the surface
    q=np.array(q,float); q[1]=min(q[1],SURFACE-.004); r=np.linalg.norm(q); return q*(far/r) if r>far else q
def leaf(T,m,pts,width,tint,nu=4,nv=14,cup=.25,twist=0.,ripple=0.):
    # a blade along a curve: width(t), hollow by cup, turned by twist
    P=spline([tuple(q) for q in pts],nv); D_=unit(np.gradient(P,axis=0)); side=unit(np.cross(D_[0],V(.13,1,.21) if abs(D_[0][1])<.95 else V(1,.1,.2))); rows=[]
    for i in range(nv+1):
        i=min(i,len(P)-1); d=D_[i]; side=unit(side-d*(side@d)); up=np.cross(side,d); a=twist*i/nv; x=side*math.cos(a)+up*math.sin(a); y=np.cross(x,d); w=width(i/nv); rows.append([P[i]+x*u*w+y*(abs(u)*w*cup+ripple*w*math.sin(i*1.1+u*2.)*abs(u)) for u in np.linspace(-1,1,nu+1)])
    rows=np.array(rows); q=sheet(nu,nv,lambda u,v:rows[int(round(v*nv)),int(round(u*nu))],(0,1,0)); U,W=[a.ravel() for a in np.meshgrid(np.arange(nu+1)/nu,np.arange(nv+1)/nv,indexing='ij')]; mid=np.exp(-((U-.5)/.13)**2); T.put(m,q,tint=tint(W)*(1-.22*mid)[:,None])
def between(h0,h1,h2=None): return lambda W:mix(mix(np.tile(h0,(len(W),1)),h1,sm(0,.55,W)),h1 if h2 is None else h2,sm(.6,1,W))
def grass(T,x,z,n,tall,rng,m=G,w=.0042):
    # ribbons, the longest lie along the surface
    dark,light=V(.66,.76,.56),V(1.08,1.14,.84)
    for i in range(n):
        a=rng.uniform(0,TAU); o=V(x+math.sin(a)*rng.uniform(.004,.030),0,z+math.cos(a)*rng.uniform(.004,.030)); o[1]=float(height(o[0],o[2]))-.004; h=tall*rng.uniform(.38,1.1); out=V(math.sin(a),0,math.cos(a))*rng.uniform(.03,.13)+V(-x,0,-z)*.10; pts=[o,o+V(0,h*.33,0)+out*.12,o+V(0,h*.70,0)+out*.42,o+V(0,h*.98,0)+out,o+V(0,h*1.0,0)+out*1.7]
        k=rng.uniform(.82,1.15); leaf(T,m,[keep(q) for q in pts],lambda t,w=w*rng.uniform(.75,1.15):w*(.55+.45*min(t*5,1))*(1-max(t-.72,0)/.28)**.7+.0002,lambda W,k=k:between(dark,light*k,V(1.35,1.20,.75)*k)(W),3,18,.3,rng.uniform(-2.2,2.2))
def feather(T,x,z,tall,rng):
    # a stem with whorls of thread-thin leaves, smaller toward the tip
    y=float(height(x,z))-.004; lean=V(-x,0,-z)*rng.uniform(.05,.35)+V(rng.uniform(-.02,.02),0,rng.uniform(-.02,.02)); S=spline([tuple(keep(V(x,y,z)+lean*t**1.6+V(0,tall*t,0),.44)) for t in(0,.33,.66,1.)],40); T.put(R_,rope(S,lambda t:.0016*(1-.6*t)),tint=.65); n=int(tall/.0135)
    for i in range(n):
        t=(i+1.5)/(n+.8); c=S[int(t*(len(S)-1))]; size=.030*(1-.72*t**2.2)*min(1,.5+t*2.5); k=9; off=i*.37
        for j in range(k):
            a=off+j*TAU/k; d=V(math.sin(a),.35+.9*t*t,math.cos(a)); e=[c,c+unit(d)*size*.55,c+unit(d+V(0,.45,0))*size]; g=rng.uniform(.85,1.12); leaf(T,R_,[keep(q,.466) for q in e],lambda u,s=size:.0017*(1-u)**.5+.0002,lambda W,t=t,g=g:between(V(.62,.50,.60)*g,V(1.0,.95,.95)*g,V(1.5,1.25,.95)*g*(.75+.45*t))(W),1,4,0)
def coins(T,x,z,tall,rng):
    # round leaves in pairs on a thin stem, each pair at right angles to the one below
    y=float(height(x,z))-.004; lean=V(-x,0,-z)*rng.uniform(.0,.3)+V(rng.uniform(-.03,.03),0,rng.uniform(-.03,.03)); S=spline([tuple(keep(V(x,y,z)+lean*t**1.5+V(0,tall*t,0),.44)) for t in(0,.33,.66,1.)],40); T.put(B_,rope(S,lambda t:.0017*(1-.5*t)),tint=(.8,.75,.7)); n=max(3,int(tall/.021)); a0=rng.uniform(0,TAU)
    for i in range(n+1):
        t=(i+1)/(n+1.); c=S[int(t*(len(S)-1))]; r=.0125*(1-.45*t)*rng.uniform(.88,1.1)
        for s in(0,math.pi):
            a=a0+i*math.pi/2+s+rng.uniform(-.2,.2); d=V(math.sin(a),.25+.55*t,math.cos(a)); d=unit(d); g=rng.uniform(.85,1.15); leaf(T,B_,[c,c+d*r*.5+V(0,.001,0),c+d*r*1.2+V(0,.0005,0),c+d*r*2.2-V(0,.002,0)],lambda u,r=r:r*(.06 if u<.12 else 1.02*math.sqrt(max(1-((u-.58)/.44)**2,0))+.0002),lambda W,g=g:between(V(.70,.80,.72)*g,V(1.05,1.05,.98)*g,V(1.28,1.18,.92)*g)(W),6,12,.18)
def moss(T,x,y,z,r,rng,n=46):
    # a cushion of short, bent blades
    for i in range(n):
        a=rng.uniform(0,TAU); f=math.sqrt(rng.random()); d=V(math.sin(a)*f,1.15-f*.8,math.cos(a)*f); o=V(x+d[0]*r*.8,y+r*.10*(1-f*f),z+d[2]*r*.8); h=r*rng.uniform(.55,.95); g=rng.uniform(.75,1.2); leaf(T,G,[o,o+unit(d)*h*.6,o+unit(d+V(0,-.35,0))*h],lambda u:.0018*(1-u)**.6+.0002,lambda W,g=g:between(V(.45,.55,.35)*g,V(.95,1.1,.62)*g,V(1.5,1.45,.75)*g)(W),1,4,0)
def weed():
    T=Hero('aquarium_weed'); rng=np.random.default_rng(41)
    for x,z,n,h in((-.30,-.14,10,.50),(-.20,-.27,11,.56),(.27,-.17,10,.50),(-.33,.07,6,.32)): grass(T,x,z,n,h,rng)
    for x,z,h in((.02,-.31,.30),(.055,-.295,.37),(.035,-.27,.22),(.33,.05,.25),(.325,.09,.19)): feather(T,x,z,h,rng)
    for x,z,h in((.165,-.265,.23),(.19,-.24,.17),(.15,-.24,.12),(-.31,.17,.20),(-.285,.195,.14),(-.30,.145,.10),(.245,.19,.09)): coins(T,x,z,h,rng)
    for x,z,r in((.205,.165,.022),(-.045,.232,.020),(-.265,.012,.018),(-.055,-.055,.020),(-.20,-.045,.018),(.12,-.205,.020),(.08,.29,.017)): moss(T,x,float(height(x,z))+.001,z,r,rng)
    # a lawn before it, that nobody mows
    for i in range(120):
        a=rng.uniform(-.9,1.1); d=rng.uniform(.27,.345); x,z=math.sin(a)*d,math.cos(a)*d; y=float(height(x,z)); g=rng.uniform(.8,1.2); h=rng.uniform(.012,.034); b=rng.uniform(0,TAU); o=V(math.sin(b),0,math.cos(b))*h*.4; leaf(T,G,[V(x,y-.002,z),V(x,y+h*.6,z)+o*.3,V(x,y+h,z)+o],lambda u:.0016*(1-u)**.6+.0002,lambda W,g=g:between(V(.5,.6,.45)*g,V(1.1,1.15,.7)*g)(W),1,4,0)
    place('props/aquarium','Visual/Water/Weed','aquarium_weed',stay=True)
def lilies():
    # origin on the surface. Pads with a notch, veins and a raised rim, one flower, and a float that has come loose from somebody's line
    T=Hero('aquarium_lilies')
    for x,z,r,yaw in((-.20,.10,.062,20),(-.13,.19,.046,150),(-.255,-.01,.040,260),(.18,-.17,.050,80)):
        nu,nv=44,9
        def f(u,v,r=r): a=.16+u*(TAU-.32); k=r*v*(1+.018*math.sin(a*9)); return V(math.sin(a)*k,.0016+.0075*max(v-.80,0)**1.5*8*r/.05*(1+.35*math.sin(a*5))+.0006*math.cos(a*11)*v,math.cos(a)*k)
        q=sheet(nu,nv,f,(0,1,0)); U,W=[k.ravel() for k in np.meshgrid(np.arange(nu+1)/nu,np.arange(nv+1)/nv,indexing='ij')]; vein=np.abs(np.cos((.16+U*(TAU-.32))*5.5))**14*(1-W*.7); C=mix(np.tile(V(.95,1.05,.62),(len(U),1)),V(.70,.86,.60),sm(.1,.8,W)); C=mix(C,V(1.35,.85,.62),sm(.86,1.,W)*.75); T.put(G,q,(x,0,z),(0,yaw,0),tint=C*(1+.28*vein)[:,None]*(.94+.12*noise3(q.v*160,3))[:,None])
        T.put(G,rope([(x,.001,z),(x*.99,-.05,z*.99),(x*.93+.01,-.13,z*.93),(x*.86,-.24,z*.86+.01),(x*.82,-.60,z*.82)],.0011,24),tint=(.8,.75,.5))
    x,z=-.168,.128
    for k,(n,r,up,h) in enumerate(((9,.0235,.35,'e7a9b8'),(8,.0195,.95,'f3cdd4'),(6,.0140,1.9,'fbe9e6'))):
        for i in range(n):
            a=(i+k*.5)*TAU/n; d=unit(V(math.sin(a),up,math.cos(a))); o=V(x,.004,z); e=[o,o+d*r*.45,o+unit(d+V(0,.30,0))*r]; c0,c1=dye(P,h),dye(P,'fff6ee'); leaf(T,P,e,lambda u,r=r:r*.26*math.sin(min(u*1.05+.08,1)*math.pi)**.8+.0002,lambda W,c0=c0,c1=c1:mix(np.tile(c0,(len(W),1)),c1,sm(.75,.1,W)),4,7,.45)
            leaf(T,P,e[::1],lambda u,r=r:r*.255*math.sin(min(u*1.05+.08,1)*math.pi)**.8+.0002,lambda W,c0=c0:np.tile(c0*.9,(len(W),1)),4,7,.45)
    for i in range(14): a=i*2.4; T.put(P,rope([(x,.006,z),(x+math.sin(a)*.0035,.0135,z+math.cos(a)*.0035)],.0007),tint=dye(P,'e8b23c'))
    x,z=.10,.21; M=rot(14,0,-20); at=V(x,.002,z); T.put(P,ball(.0105,(1,1.05,1),28,20),at,M,tint=lambda p:mix(np.tile(dye(P,'f2ead8'),(len(p),1)),dye(P,'c23b2e'),sm(-.0004,.0004,p[:,1]))); T.put(P,hoop(.0104,.0007,30),at,M,tint=dye(P,'2c2430')); T.put('brass',rope([(0,.010,0),(0,.019,0)],.0009),at,M); T.put('brass',hoop(.0022,.0006,16),at+M@V(0,.0208,0),M@rot(90,0,0))
    place('props/aquarium','Visual/Water/Surface/Lilies','aquarium_lilies',stay=True)
bed(); weed(); lilies(); finish('aquarium')
