# The curiosities above the apothecary table: two shelves of two boards, tuned crystals, a ship in a bottle that sails,
# a little land under glass, five specimens and a bottle of lightning. Every thing stands on 0 and faces +Z.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'dye.py')).read())
C='res://props/curiosities/'; LAND,SEA,HULL,GEM,WIGGLE,GLASS=C+'little_land.tres',C+'bottle_sea.tres',C+'bottle_ship.tres',C+'crystal.tres',C+'specimen.tres',C+'clear_glass.tres'
def col(h,k=1.0): return lin(h)*2*k
def flat(h,k=1.0): c=col(h,k); return lambda p:np.tile(c,(len(p),1))
def grain(h,s,k=.35,seed=0): c=col(h); return lambda p:np.outer(1-k/2+k*noise3(p*s,seed),c)

def shelf():
    # carved cheeks, two boards, an apron with a moon in it, stars along the edge
    T=Hero('curio_shelf'); n=36
    side=[(0,-.20),(.030,-.205),(.055,-.185),(.075,-.150),(.115,-.110),(.180,-.075),(.250,-.045),(.268,-.015),(.268,.020),(.245,.050),(.205,.085),(.180,.140),(.172,.220),(.178,.330),(.205,.410),(.245,.455),(.268,.480),(.268,.515),(.240,.550),(.190,.590),(.150,.640),(.120,.700),(.085,.735),(.045,.742),(.020,.725),(0,.70)]
    for s in(-1,1): T.put('wood_dark',plate([(-z,y) for z,y in side][::-1],.036,.006),(s*.603-.018,0,0),(0,90,0),tint=.95); 
    for y in(0,.50):
        T.put('wood',block((1.19,.036,.268),.9),(0,y-.018,.134),tint=lambda p:.9+.25*noise3(p*V(3,60,40),int(y*9))); T.put('wood_dark',rope([(-.585,y-.018,.270),(.585,y-.018,.270)],.012))
        a=[(-.585,-.036)]+[(x,-.036-.045*(.35+.65*abs(math.sin((x/.585+1)*math.pi*1.5)))) for x in np.linspace(-.585,.585,61)]+[(.585,-.036)]
        T.put('wood_dark',plate([(x,y+q+.004) for x,q in a][::-1],.018,.004),(0,0,.236))
        for k in(-1,0,1):
            x=k*.39; T.put('brass',plate(crescent(.020) if k==0 else star(.017,5,.45),.005,.0012),(x+(-.004 if k==0 else 0),y-.057,.253))
    T.put('wood_dark',block((1.17,.89,.005),.5),(0,.262,.0005),tint=.35)
    for i in range(9): x=-.52+i*.130; T.put('wood_dark',block((.127,.895,.010),.8),(x,.262,.006),tint=lambda p,i=i:np.outer((.50+.10*math.sin(i*2.7))*(.8+.4*noise3(p*V(70,4,1),i)),(.92,.84,1.02)))
    # a low back board that keeps things from the wall, and a rail with a carved crest
    T.put('wood_dark',block((1.17,.030,.018)),(0,.705,.012)); crest=[(-.30,.0)]+[(x,.055*math.cos(x/.30*math.pi/2)**1.3+.012*math.cos(x*52)*math.cos(x/.30*math.pi/2)) for x in np.linspace(-.29,.29,41)]+[(.30,.0)]; T.put('wood_dark',plate([(x,.715+y) for x,y in crest][::-1],.020,.005),(0,0,.004)); T.put('brass',plate(disc(.017),.006,.002),(0,.738,.022)); 
    for i in range(8): a=i*TAU/8; T.put('brass',rope([(math.cos(a)*.021,.738+math.sin(a)*.021,.025),(math.cos(a)*.030,.738+math.sin(a)*.030,.025)],lambda t:.0024*(1-t*.8)))

def gem(r,h,tip,seed,sides=6,lean=(0,0)):
    rng=np.random.default_rng(seed); a0=rng.uniform(0,TAU); R=[r*rng.uniform(.86,1.12) for _ in range(sides)]; low=[(math.cos(a0+i*TAU/sides)*R[i]*.86,-.012,math.sin(a0+i*TAU/sides)*R[i]*.86) for i in range(sides)]; sh=[(math.cos(a0+i*TAU/sides)*R[i],h-tip*rng.uniform(.80,1.15),math.sin(a0+i*TAU/sides)*R[i]) for i in range(sides)]
    top=(rng.uniform(-.2,.2)*r,h,rng.uniform(-.2,.2)*r); bm=bmesh.new(); L=[bm.verts.new(Vector(p)) for p in low]; S=[bm.verts.new(Vector(p)) for p in sh]; t=bm.verts.new(Vector(top)); bm.faces.new(L)
    for i in range(sides): j=(i+1)%sides; bm.faces.new([L[i],L[j],S[j]]); bm.faces.new([L[i],S[j],S[i]]); bm.faces.new([S[i],S[j],t])
    bmesh.ops.dissolve_limit(bm,angle_limit=.06,verts=bm.verts[:],edges=bm.edges[:]); bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]); bmesh.ops.bevel(bm,geom=[e for e in bm.edges],offset=min(r*.13,.0022),segments=3,profile=.5,affect='EDGES',clamp_overlap=True); bmesh.ops.triangulate(bm,faces=bm.faces[:]); bm.verts.index_update()
    v=np.array([q.co[:] for q in bm.verts]); f=np.array([[q.index for q in x.verts] for x in bm.faces]); bm.free(); p=soft(v,f[:,::-1],50); p.wear=np.zeros(len(p.v)); p.kind='skin'; return p
def crystals():
    # eight, from low to high, in a bed of pebbles. Their colors come from the scene
    T=Hero('crystal_bed',group='cbed'); T.put('wood_dark',lathe([(0,0),(.060,0),(.072,.006),(.080,.020),(.078,.026),(.070,.022),(.0,.018)],30,64,lambda q,g:q*V(6.6,1,.98)+V(0,.002,0)*np.sin(g*3)[:,None]),tint=lambda p:.8+.35*noise3(p*V(6,90,60),2)); rng=np.random.default_rng(3)
    for i in range(210):
        x=rng.uniform(-.47,.47); z=rng.uniform(-1,1)*.060*math.sqrt(max(1-(x/.49)**2,0)); s=rng.uniform(.006,.012); T.put(['stone','stone_dark','stone_light','slate'][i%4],ball(s,(1.2,.7,1),10,7,lambda v,i=i:v*(1+.12*np.sin(v[:,:1]*400+i))),(x,.022+.004*rng.random(),z),(0,rng.uniform(0,360),0),tint=rng.uniform(.75,1.2))
    H=[.205,.182,.166,.150,.136,.122,.108,.094]
    for i,h in enumerate(H):
        G=Hero('crystal_%d'%i,group='cr%d'%i); r=.0205-.0010*i; w=lambda p:np.tile((1.,1.,1.),(len(p),1)); kind=i%4
        G.put(GEM,gem(r*(1.15 if kind==2 else 1),h,h*(.20 if kind!=1 else .34),i*7+1,6 if kind!=3 else 8),(0,.020,0),(rng.uniform(-4,4),0,rng.uniform(-5,5)),tint=w)
        for k in range([5,4,6,3][kind]):
            a=k*2.4+i; q=h*rng.uniform(.26,.60); G.put(GEM,gem(r*rng.uniform(.42,.66),q,q*.3,i*31+k),(math.sin(a)*r*.95,.017,math.cos(a)*r*.80),(math.cos(a)*rng.uniform(12,30),0,-math.sin(a)*rng.uniform(12,30)),tint=w)

RX=np.array([(-.212,.0),(-.210,.030),(-.202,.066),(-.186,.091),(-.160,.104),(-.120,.1075),(.060,.1075),(.105,.103),(.140,.084),(.163,.058),(.180,.040),(.200,.0315),(.252,.0300),(.258,.0350),(.268,.0350),(.272,.031)])
CY=.150; WATER=-.045
def bottle_r(x,inn=.0045): return np.interp(x,RX[:,0],RX[:,1])-inn
def ship():
    G=Hero('bottle_glass_big',group='bg'); lie=(0,0,-90)     # turned around Y, laid along X: height becomes x
    prof=[(r,x) for x,r in RX]+[(.0255,.272),(.0250,.200),(.0335,.181),(.0520,.162)]; G.put(GLASS,shell(prof,110,72),(0,CY,0),lie); K=Hero('bottle_stand',group='bs')
    K.put('wood_light',lathe([(0,.222),(.0235,.222),(.0262,.268),(.0268,.292),(.0225,.298),(0,.299)],30,32,lambda q,g:q*(1+.02*np.sin(g*7+q[:,1]*90))[:,None]*V(1,0,1)+q*V(0,1,0)),(0,CY,0),lie,tint=lambda p:.7+.6*noise3(p*160,4)); K.put('red_cap',lathe([(.0285,.262),(.0372,.262),(.0385,.270),(.0375,.279),(.0290,.281)],20,40,lambda q,g:q+np.stack([0*g,-.010*np.clip(np.sin(g*3+.5),0,1)*(q[:,1]<.268),0*g],1)),(0,CY,0),lie)
    for x in(-.120,.075):
        a=[(-.098,.0),(-.098,.018),(-.086,.030),(-.088,.052),(-.092,.090),(-.086,.098)]+[(math.sin(t)*.1090,CY-math.cos(t)*.1090) for t in np.linspace(-.90,.90,25)]+[(.086,.098),(.092,.090),(.088,.052),(.086,.030),(.098,.018),(.098,.0),(.060,.0),(.045,.012),(-.045,.012),(-.060,.0)]
        K.put('wood_dark',plate([(z,y) for z,y in a],.022,.004),(x-.011,0,0),(0,90,0))
    for z in(-.070,.070): K.put('wood_dark',rope([(-.125,.024,z),(-.02,.020,z),(.080,.024,z)],.008,12))
    K.put('brass',block((.105,.026,.004),.8),(-.022,.034,.0935),(-8,0,0)); K.put('wood_dark',block((.20,.034,.012),.9),(-.022,.033,.084),(-8,0,0))
    # the sea: a skin on top that the shader moves, and below it what lies against the glass
    S=Hero('bottle_sea',group='sea'); xs=lambda u:-.2055+.3600*u; top=lambda x:math.sqrt(max(bottle_r(x)**2-WATER**2,1e-7)) if bottle_r(x)>-WATER else 1e-4
    S.put(SEA,sheet(120,44,lambda u,v:V(xs(u),CY+WATER,(v*2-1)*top(xs(u))),(0,1,0)),tint=1.0)
    def under(u,v): x=xs(u); r=max(bottle_r(x),-WATER+1e-5); a=math.acos(min(-WATER/r,1)); g=(v*2-1)*a; return V(x,CY-math.cos(g)*r,math.sin(g)*r)
    p=sheet(90,36,under,(0,-1,0)); S.put(SEA,p,tint=1.0)
    # a brig, small enough to have been folded
    B=Hero('bottle_brig',group='brig'); hull=join(.006,ell((0,.004,0),(.070,.028,.0205)),cap((.050,.012,0),(.078,.024,0),.009,.0035)); hull=both(.002,hull,lambda p:p[:,1]-(.016+.55*np.clip(np.abs(p[:,0]+.004)-.012,0,1)**1.35*np.where(p[:,0]<0,1.35,1.0))); hull=join(.003,hull,both(.002,ell((-.052,.024,0),(.020,.022,.0165)),lambda p:np.maximum(p[:,1]-.036,-(p[:,1]-.010))))
    deck=cut(.0015,hull,lambda p:np.maximum(np.maximum(np.abs(p[:,0]-.008)-.036,np.abs(p[:,2])-.0125),.0125-p[:,1])); planks=lambda p:mix(np.tile(col('7a4628'),(len(p),1))*(.75+.4*(np.floor(p[:,1]*330)%2)[:,None]),col('e8c87a'),np.exp(-((p[:,1]-.0095-.4*np.clip(np.abs(p[:,0])-.02,0,1)**1.3)/.0021)**2)*sm(.004,.009,np.abs(p[:,2]))); B.put(HULL,skin(deck,(-.085,-.03,-.026),(.09,.042,.026),.0014),tint=lambda p:mix(planks(p),col('3a6a66'),sm(-.004,-.007,p[:,1])))
    wd=grain('8a5a34',300); mast=lambda x,h,r:B.put(HULL,rope([(x,.004,0),(x-.002,h*.5,0),(x-.004,h,0)],lambda t:r*(1-.6*t),10),tint=wd); mast(.028,.104,.0024); mast(-.020,.118,.0026); B.put(HULL,rope([(.072,.022,0),(.106,.040,0)],lambda t:.0018*(1-.5*t),6),tint=wd); mast(-.058,.080,.0018)
    def sail(x,y0,y1,w0,w1,belly):
        q=sheet(14,12,lambda u,v:V(x+.003+belly*math.sin(u*math.pi)**.7*math.sin(max(v,.0)*math.pi*.85+.25),y1+(y0-y1)*v+.003*math.sin(u*math.pi)*v,(u*2-1)*(w1+(w0-w1)*v)),(1,0,0),True); B.put(HULL,q,tint=lambda p:np.outer(.86+.2*np.sin(p[:,2]*620)**2*.4+.1*noise3(p*200,2),col('f2e2c0'))); B.put(HULL,rope([(x,y1,-w1*1.12),(x,y1+.001,0),(x,y1,w1*1.12)],.0011,6),tint=wd)
    sail(.026,.038,.068,.0215,.0185,.012); sail(.025,.071,.092,.0170,.0135,.009); sail(-.022,.040,.075,.0235,.0200,.013); sail(-.023,.078,.104,.0185,.0140,.010)
    B.put(HULL,sheet(10,8,lambda u,v:V(-.060-.030*u*(1-v*.45),.034+.036*v,.006*math.sin(u*2.6)*math.sin(v*2.8)),(0,0,1),True),tint=flat('f2e2c0',.92)); B.put(HULL,sheet(10,6,lambda u,v:V(.104-.072*u*(1-v),.041+.050*v+.010*u*(1-v),.005*math.sin(u*3)*math.sin(v*3)),(0,0,1),True),tint=flat('eedcb4',.95))
    B.put(HULL,plate(crescent(.0085),.0012,.0002),(.0405,.056,0),(0,90,0),tint=flat('8d4f9a')); B.put(HULL,sheet(10,4,lambda u,v:V(-.024-.030*u,.119-.009*v,.004*math.sin(u*6)),(0,0,1),True),tint=flat('b83a34'))
    for a,b in(((.026,.100,0),(.104,.040,0)),((.026,.098,0),(-.021,.108,0)),((-.022,.112,0),(-.058,.078,0)),((-.058,.078,0),(-.074,.038,0))): B.put(HULL,rope([a,b],.00045),tint=flat('3a2a20'))
    for z in(-1,1):
        for x,h in((.026,.090),(-.022,.100)):
            for d in(-.008,-.003,.002): B.put(HULL,rope([(x,h,0),(x+d,.017,z*.0185)],.0004),tint=flat('3a2a20'))
    B.put(HULL,ball(.0042,(1,1.15,1),12,8),(-.075,.044,0),tint=(5.,3.2,1.2)); B.put(HULL,cap_ball((-.050,.0375,.004)),tint=flat('2f4a7a')); B.put(HULL,ball(.0028,(1,1,1),10,8),(-.050,.0450,.004),tint=flat('e0a880')); B.put(HULL,lathe([(0,.0000),(.0040,.0002),(.0022,.0010),(.0004,.0062),(0,.0064)],0,12),(-.050,.0467,.004),tint=flat('5a2f78'))
    # a rock with a light on it, and somebody who surfaces now and then
    L=Hero('bottle_light',group='bl'); L.put(HULL,skin(join(.010,ell((0,-.020,0),(.030,.034,.026)),ell((.012,-.014,.010),(.018,.022,.016)),ell((-.016,-.018,-.006),(.016,.022,.018))),(-.045,-.05,-.04),(.045,.03,.04),.002),tint=lambda p:mix(np.outer(.7+.6*noise3(p*150,3),col('6e6878')),col('5f7a48'),sm(.006,.014,p[:,1])*.8)); L.put(HULL,lathe([(0,.008),(.0098,.008),(.0090,.012),(.0066,.036),(.0072,.040),(.0088,.041),(.0088,.0435),(.0050,.0440),(0,.044)],26,24),tint=lambda p:np.where((np.floor((p[:,1])*130)%2>0)[:,None],col('c0483c'),col('f0e2c8'))); L.put(HULL,lathe([(0,.0520),(.0074,.0520),(.0060,.0555),(.0010,.0605),(0,.0607)],10,20),tint=flat('8a3a34')); 
    LL=Hero('bottle_lamp',group='bll'); LL.put(HULL,ball(.0046,(1,1,1),14,10),(0,.0478,0),tint=(1.,1.,1.))
    W=Hero('bottle_whale',group='bw'); wh=join(.008,ell((0,0,0),(.034,.0165,.0150)),chain([(-.022,.000,0),(-.044,.006,0),(-.056,.018,0)],[.0105,.0055,.0034],10),mirrorz(ell((-.062,.0215,.0085),(.0075,.0018,.0095),(0,-24,-16)))); W.put(HULL,skin(wh,(-.075,-.02,-.022),(.04,.03,.022),.0014),tint=lambda p:mix(np.outer(.85+.3*noise3(p*120,4),col('3f587e')),col('d8dce0'),sm(-.003,-.007,p[:,1]))); 
    for z in(-1,1): W.put(HULL,ball(.0014,(1,1,1),8,6),(.021,.0015,z*.0118),tint=flat('0c0c12'))
def cap_ball(at): q=lathe([(0,0),(.0034,.0),(.0030,.0050),(.0016,.0072),(0,.0074)],12,14); q.v=q.v+V(*at)*V(1,1,1)-V(0,.002,0); return q
def mirrorz(f):
    def g(p): q=p.copy(); q[:,2]=np.abs(q[:,2]); return f(q)
    return g


def storm():
    # a flask that is not allowed to stand alone: brass foot, ribs, a coil, a knob in the middle where it all starts
    F=Hero('storm_foot',group='sf'); F.put('wood_dark',lathe([(0,0),(.080,0),(.086,.005),(.084,.014),(.074,.019),(0,.019)],26,56)); F.put('brass',lathe([(0,.018),(.066,.018),(.071,.024),(.066,.030),(.048,.033),(.044,.040),(0,.040)],30,56))
    for i in range(5): a=i*TAU/5+.3; s,c=math.sin(a),math.cos(a); F.put('brass',rope([(s*.060,.026,c*.060),(s*.083,.070,c*.083),(s*.085,.125,c*.085),(s*.064,.180,c*.064),(s*.030,.214,c*.030)],lambda t:.0034-.0010*t,30)); F.put('brass',ball(.0056,(1,1,1),14,10),(s*.064,.030,c*.064))
    for y,r in((.125,.0853),): F.put('brass',hoop(r,.0026,64),(0,y,0))
    F.put('copper',rope([(math.sin(t*TAU*7)*.0315,.205+.030*t,math.cos(t*TAU*7)*.0315) for t in np.linspace(0,1,150)],.0021)); F.put('brass',lathe([(0,.232),(.034,.232),(.037,.238),(.030,.246),(.012,.250),(.007,.258),(.0045,.300),(.010,.306),(.0125,.316),(.008,.327),(0,.330)],46,44))
    G=Hero('storm_glass',group='sg'); G.put(GLASS,shell([(0,.038),(.040,.038),(.062,.050),(.0775,.082),(.0790,.115),(.0720,.155),(.0520,.185),(.0310,.200),(.0285,.234),(.0255,.234),(.0280,.198),(.0500,.181),(.0690,.153),(.0758,.115),(.0744,.083),(.0600,.053),(.040,.0415),(0,.0415)],90,64))
    K=Hero('storm_core',group='sc',seen=False); K.put('brass',rope([(0,.235,0),(0,.170,0),(0,.128,0)],lambda t:.0036-.0012*t,12)); K.put('brass',ball(.0110,(1,1,1),24,16),(0,.118,0)); K.put('copper',hoop(.0118,.0016,30),(0,.118,0)); K.put('brass',lathe([(0,.040),(.018,.040),(.014,.047),(.005,.052),(.0040,.064),(0,.0665)],20,24))
WHO=[x for x in os.environ.get('WHO','').split(',') if x]
for n in('shelf','crystals','ship','storm'):
    if not WHO or n in WHO: globals()[n]()
finish('curios')
