# The soda fountain at the bar of the club, run by make_bliss.py, which has the tablets. Origin on the counter, meters of the
# counter, +X toward the mouse behind it, guests at -X, so +Z is on their right. JAR, WELL and LEVER are repeated in
# props/club/club_fizzer.gd, and the reach of her arms in ../reach110.py: change all.
C='res://props/club/%s.tres'; LIT=C%'club_glow'; BULB=C%'club_bulbs'; SWEETS=C%'club_sweets'; MOUSE=C%'club_mouse'
JAR=(.010,-.040); WELL=(0,.010); LEVER=(.006,.0360,.026); FX,FZ=-.004,.042; TOP=.0030
class At:
    def __init__(s,T,o,yaw=0,pitch=0,roll=0): s.T=T; s.o=V(*o); s.R=rot(pitch,yaw,roll)
    def put(s,m,p,pos=(0,0,0),r=None,k=1.0,tint=None):
        R=np.eye(3) if r is None else (rot(*r) if not isinstance(r,np.ndarray) else r); return s.T.put(m,p,s.R@V(*pos)+s.o,s.R@R,k,tint)
def oblong(x0,x1,z0,z1,r,n=14):
    o=[]
    for cx,cz,a0 in((x1-r,z1-r,0),(x0+r,z1-r,90),(x0+r,z0+r,180),(x1-r,z0+r,270)): o+=[(cx+math.cos(math.radians(a0+90*i/(n-1)))*r,cz+math.sin(math.radians(a0+90*i/(n-1)))*r) for i in range(n)]
    return o
def fountain():
    T=Hero('fizz_bar',group='fizz'); T.reach=.02; G=Hero('fizz_glow',group='fizz',seen=False); N=Hero('fizz_glass',group='fizz'); up=(-90,0,0); berry='a8324e'; cream='f0e4cc'
    # a slab of lacquer, so that all of it is one thing
    B=oblong(-.030,.036,-.062,.066,.012); flip=lambda o:[(x,-z) for x,z in o][::-1]; T.put(P,plate(flip(B),TOP,.0009),(0,0,0),up,tint=long('4a2450',2,.40)); T.put('brass',rope([(x,.0014,z) for x,z in B],.0011,0,True)); T.put('brass',rope([(x,TOP,z) for x,z in oblong(-.0270,.0330,-.0590,.0630,.0095)],.00035,0,True))
    for x,z,k in((-.0215,-.0535,0),(.0275,-.0535,1),(-.0215,.0585,1),(.0275,.0585,0)): T.put('brass',plate(star(.0028,5,.45) if k else crescent(.0026),.0005,.0001),(x,TOP-.0001,z),up)
    # the jar: a seat with a light under it, glass with a thick lip
    q=At(T,(JAR[0],TOP,JAR[1])); q.put('brass',lathe([(0,0),(.0150,0),(.0166,.0008),(.0170,.0022),(.0160,.0036),(.0142,.0042),(.0142,.0050),(0,.0050)],0,64)); [q.put('brass',ball(.0010,(1,1,1),10,7),(math.sin(a)*.0168,.0022,math.cos(a)*.0168)) for a in np.arange(16)/16*TAU]
    G.put(LIT,lathe([(0,.0054),(.0122,.0054),(.0132,.0046),(0,.0044)],0,48),(JAR[0],TOP,JAR[1]),tint=flat('ffc4a0',.62))
    N.put('bottle_glass',shell([(.0020,.0050),(.0132,.0050),(.0145,.0062),(.0149,.0090),(.0149,.0262),(.0140,.0292),(.0130,.0304),(.0134,.0320),(.0126,.0326),(.0120,.0310),(.0128,.0294),(.0139,.0262),(.0139,.0092),(.0130,.0064),(.0020,.0062)],0,64),(JAR[0],TOP,JAR[1])); q.put('brass',hoop(.0132,.0011,64,1,10),(0,.0318,0))
    # its lid leans against it
    l=At(T,(JAR[0]+.0010,TOP+.0098,JAR[1]-.0178),0,-74); l.put('brass',lathe([(0,0),(.0088,0),(.0095,.0006),(.0095,.0022),(.0086,.0032),(.0040,.0042),(0,.0044)],0,48),k=.95); l.put(P,ball(.0024,(1,1,1),16,10),(0,.0060,0),tint=flat(berry))
    k=np.random.default_rng(101); S=Hero('fizz_sweets',group='fizz'); S.reach=.006; names_=('star','heart','cat','moon','mushroom','toad'); n=0
    def drop_in(x,y,z,face):
        M=face@rot(0,0,k.uniform(0,360)); lay(S,names_[drop_in.n%6],(JAR[0]+x,TOP+y,JAR[1]+z),M,.21,SWEETS,None,face@V(0,0,1)); drop_in.n+=1
    drop_in.n=0; S.put(SWEETS,lathe([(0,.0062),(.0088,.0064),(.0092,.0250),(.0060,.0268),(0,.0270)],0,28),(JAR[0],TOP,JAR[1]),tint=grain('9a6a90',500,.6))
    for r_ in range(5):
        for i in range(9): a=(i+.5*(r_%2)+k.uniform(-.12,.12))/9*TAU; drop_in(math.sin(a)*.0112,.0092+r_*.0040+k.uniform(-.0006,.0006),math.cos(a)*.0112,rot(0,math.degrees(a),0)@rot(k.uniform(-34,14),k.uniform(-22,22),0))
    for r_,m in((.0088,7),(.0040,3)):
        for i in range(m): a=i/m*TAU+r_*90; drop_in(math.sin(a)*r_,.0272+(.0088-r_)*.25+k.uniform(-.0005,.0005),math.cos(a)*r_,rot(-90+k.uniform(-26,26),0,k.uniform(-20,20)))
    # the fountain: a foot of enamel, a fluted body, a globe of soda, and a crown
    q=At(T,(FX,TOP,FZ))
    q.put(P,lathe([(0,0),(.0182,0),(.0194,.0010),(.0192,.0028),(.0170,.0046),(.0130,.0062),(.0112,.0080),(0,.0082)],0,72),tint=grain(berry,160,.25)); q.put('brass',hoop(.0190,.0009,72,1),(0,.0022,0)); q.put('brass',hoop(.0114,.0013,60,1),(0,.0080,0))
    prof=[(0,.0080),(.0108,.0084),(.0132,.0130),(.0142,.0190),(.0136,.0250),(.0114,.0310),(.0096,.0345),(0,.0348)]; q.put(P,lathe(prof,50,72),tint=grain(cream,200,.24))
    for i in range(12): a=(i+.5)/12*TAU; q.put(P,rope([(math.sin(a)*(r-.0003),y,math.cos(a)*(r-.0003)) for r,y in spline(prof[1:-1],22)],lambda t:.0009+.0010*math.sin(t*math.pi),30),tint=grain(berry,200,.24))
    q.put('brass',lathe([(.0090,.0340),(.0108,.0342),(.0116,.0354),(.0108,.0368),(.0086,.0374),(.0070,.0392),(0,.0394)],0,56))
    c=.0478; N.put('bottle_glass',lathe([(math.sin(t)*.0104,c-math.cos(t)*.0104) for t in np.linspace(.42,math.pi-.42,26)],0,56),(FX,TOP,FZ)); G.put(LIT,lathe([(0,c-.0084)]+[(math.sin(t)*.0092,c-math.cos(t)*.0092) for t in np.linspace(.45,1.78,16)]+[(0,c+.0019)],0,44),(FX,TOP,FZ),tint=lambda p:np.outer(.26+.12*sm(-.002,.002,p[:,1]-TOP-c)+.10*noise3(p*500,2),col('ffa0c4')))
    for i in range(16): a=i*2.39996; r=.0088*math.sqrt(1-((i/16)*1.3-.75)**2) if abs((i/16)*1.3-.75)<1 else .004; G.put(LIT,ball(.00055+.0004*(i%3),(1,1,1),8,6),(FX+math.sin(a)*r,TOP+c-.0070+i*.00055,FZ+math.cos(a)*r),tint=flat('fff0f4',.55))
    for i in range(4): a=(i+.5)/4*TAU; q.put('brass',rope([(math.sin(a)*r,y,math.cos(a)*r) for r,y in((.0072,.0372),(.0104,.0415),(.0112,.0478),(.0104,.0541),(.0068,.0584))],.0008,24))
    q.put('brass',lathe([(0,.0570),(.0076,.0572),(.0084,.0584),(.0074,.0600),(.0046,.0616),(.0030,.0640),(0,.0642)],0,48))
    # what it is for, in neon, on a plate of its own
    s=At(T,(FX,TOP+.0735,FZ),-90); g=At(G,(FX-.0013,TOP+.0735,FZ),-90); o=[(x,z) for x,z in oblong(-.0195,.0195,-.0088,.0088,.0062)]; s.put(P,plate(o,.0022,.0007),(0,0,-.0014),tint=flat('2a1830')); s.put('brass',rope([(x,y,.0002) for x,y in o],.0009,0,True)); s.put('brass',rope([(0,-.0095,-.0005),(0,-.0088,-.0005)],.0022))
    L=.0108; W=.0062; t=.00072; h=L/2
    for i,ch in enumerate('FIZZ'):
        x0=(-.0148,-.0056,-.0012,.0078)[i]; w=W
        pts={'F':([(x0,-h,0),(x0,0,0),(x0,h,0)],[(x0,h,0),(x0+w*.5,h,0),(x0+w,h,0)],[(x0,.0006,0),(x0+w*.4,.0006,0),(x0+w*.8,.0006,0)]),'I':([(x0+.0014,-h,0),(x0+.0014,0,0),(x0+.0014,h,0)],),'Z':([(x0,h,0),(x0+w*.5,h,0),(x0+w,h,0)],[(x0+w,h,0),(x0+w*.5,0,0),(x0,-h,0)],[(x0,-h,0),(x0+w*.5,-h,0),(x0+w,-h,0)])}[ch]
        for r in pts: g.put(LIT,rope(r,t,8),(0,0,.0009),tint=flat(('ff5a92','ffd06a','62e0d0','ff5a92')[i],.62))
    for i in range(5): a=(i-2)*.42; T.put('brass',plate(star(.0024 if i!=2 else .0040,5,.45),.0010,.0003),(FX-.0004,TOP+.0735+.0098+.0022*math.cos(a*1.6),FZ+math.sin(a)*.017),(0,-90,0))
    # the arm over the well, its spout the nib of a pen, and what catches the drops
    T.put('brass',rope([(FX,TOP+.0255,FZ-.010),(FX+.0004,TOP+.0290,FZ-.0165),(FX+.0020,TOP+.0325,FZ-.0225),(.0000,TOP+.0328,WELL[1]+.0040),(0,TOP+.0300,WELL[1]+.0004),(0,TOP+.0272,WELL[1])],lambda t:.0021-.0004*t,40)); T.put('brass',ball(.0033,(1,1,1),18,12),(FX+.0020,TOP+.0322,FZ-.0215))
    T.put(P,lathe([(0,.0006),(.0006,0),(.0012,.0012),(.0017,.0034),(.0016,.0046),(0,.0048)],0,28),(0,TOP+.0236,WELL[1]),tint=flat('d8b46a')); T.put('brass',hoop(.0017,.0006,28,1),(0,TOP+.0276,WELL[1]))
    w=At(T,(WELL[0],TOP,WELL[1])); w.put('brass',lathe([(0,.0004),(.0092,.0004),(.0096,.0014),(.0104,.0018),(.0112,.0012),(.0114,0),(0,0)],0,60)); [w.put(P,ball(.0010,(1,.3,1),10,5),(math.sin(a)*r,.0005,math.cos(a)*r),tint=flat('2a1620')) for r,m in((0,1),(.0036,6),(.0070,12)) for a in np.arange(m)/m*TAU]
    # straws in a thimble, and a folded cloth
    h_=At(T,(-.0205,TOP,-.0440)); h_.put('brass',shell([(0,.0004),(.0044,.0004),(.0056,.0084),(.0060,.0088),(.0057,.0093),(.0050,.0087),(.0040,.0014),(0,.0012)],0,44,lambda q_,g:q_*np.stack([1-.03*(np.sin(g*18)*np.sin(q_[:,1]*3000)>.4)]*3,1)*V(1,0,1)+q_*V(0,1,0)))
    for i in range(6): a=i*2.4; h_.put(P,rope([(math.cos(a)*.0014,.0016,math.sin(a)*.0014),(math.cos(a)*.0036,.0110,math.sin(a)*.0036),(math.cos(a)*.0058,.0212+.0014*(i%3),math.sin(a)*.0058)],.00078,24),tint=lambda p,c=('d8385e','2f8f8a','e0a030')[i%3]:np.where((np.sin(p[:,1]*2600)>0)[:,None],col(c),col('f6eee0')))
    c_=At(T,(.0250,TOP,-.0085),12); [c_.put(P,stone((.0110-.0006*i,.0016,.0150-.0008*i),210+i,8,.7,.35),(0,.0008+i*.0014,0),tint=lambda p:np.where((np.abs(np.sin(p[:,2]*560))>.90)[:,None],col(berry),col('e8dcc8'))) for i in range(3)]
    # a box to stand on: sugar cubes, by the picture on it
    T.put(P,stone((.044,.0600,.058),952,9,.25,.08),(.066,-.0703,0),tint=grain('d8c8b0',60,.3)); T.put(P,block((.0445,.040,.0400),.6),(.066,-.0703,0),tint=grain('2f7a78',80,.3))
def lever():
    # turns about its foot
    T=Hero('fizz_lever',group='fizz'); T.reach=.01; d=V(.018,.0150,-.0020); T.put('brass',ball(.0026,(1,1,1),16,10)); T.put('brass',rope([(0,0,0),tuple(d*.5+V(-.0012,.0012,0)),tuple(d)],lambda t:.0012-.0002*t,16)); T.put(P,ball(.0034,(1,1,1),22,14),tuple(d),tint=flat('c83048'))
def tongs():
    # in her right paw, which is at the origin; heights of a mouse. Alone, and with a tablet of each kind in it. Its tip: TIP in ../reach110.py
    a=(7*3+1.5)/24*.88; TIP=V(0,-.020,.125); k=.17/.138
    def pair(T,gap):
        for s in(-1,1): q=rope([(0,.024,-.050),(s*.013,.016,-.010),(s*.017,.004,.040),(s*(gap+.006),-.012,.095),(s*gap,-.020,.135)],lambda t:.0085-.0040*t,26); q.extra=np.full(len(q.v),a); T.put(MOUSE,q,tint=flat('e2b45c'))
    T=Hero('mousecup_fizz_tongs'); T.reach=.04; pair(T,.011)
    for n in names: T=Hero('mousecup_fizz_'+n); T.reach=.04; pair(T,.0078*k); lay(T,n,TIP+V(0,-.004,.006),rot(0,90,0)@rot(0,0,0),k,MOUSE,(7*3+.5)/24*.88)
def polish():
    # a glass and the cloth around it, between both paws
    T=Hero('mousecup_fizz_polish'); T.reach=.04; e=lambda q,c,sh: (setattr(q,'extra',np.full(len(q.v),(7*3+sh+.5)/24*.88)),T.put(MOUSE,q,(.050,-.020,.030),(12,0,-16),tint=c))
    e(shell([(0,-.050),(.036,-.050),(.040,-.040),(.050,.075),(.053,.080),(.047,.080),(.040,.0),(0,-.040)],0,40),flat('bcd8dc'),1)
    c=lambda u,v:(lambda b:V(math.sin(b)*(.053+.006*math.sin(u*31+v*5)),-.030+.062*v+.008*math.sin(u*17),math.cos(b)*(.053+.006*math.sin(u*31+v*5))))(u*4.6-3.4); e(sheet(60,10,c,(0,0,1),True),lambda p:np.where((np.abs(np.sin(p[:,1]*120))>.92)[:,None],col('a8324e'),col('f0e6d6')),0)
fountain(); lever(); tongs(); polish()
