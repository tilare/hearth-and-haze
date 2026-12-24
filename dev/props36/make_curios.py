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

def ground(x,z):
    x=np.asarray(x,float); z=np.asarray(z,float); r=np.hypot(x,z); h=.060+.052*np.exp(-((x+.055)**2+(z+.052)**2)/.0022)+.024*np.exp(-((x-.070)**2+(z+.062)**2)/.0016)+.010*np.exp(-((x-.02)**2+(z+.10)**2)/.0012)+.0025*np.sin(x*55+1)*np.cos(z*48); h=h-.0125*np.exp(-(((x-.062)/.036)**2+((z-.030)/.026)**2)**2); return h-.022*sm(.118,.142,r)
def walk(t): a=t*TAU; r=.078+.012*math.sin(a*2+.6); return math.sin(a)*r-.006,math.cos(a)*r*.80+.030
def land():
    B=Hero('land_base',group='lb'); B.put('wood_dark',lathe([(0,0),(.158,0),(.170,.004),(.172,.012),(.163,.019),(.160,.026),(.166,.034),(.164,.042),(.156,.046),(0,.046)],40,80),tint=lambda p:.85+.3*noise3(np.column_stack([np.arctan2(p[:,0],p[:,2])*2,p[:,1]*120,p[:,0]*0]),2)); B.put('brass',hoop(.1545,.0042,80),(0,.0475,0)); 
    for i in range(12): a=i*TAU/12; B.put('brass',plate(star(.0085,5,.45) if i%2 else crescent(.0085),.0028,.0006),(math.sin(a)*.1715,.0085,math.cos(a)*.1715),(0,math.degrees(a),0))
    G=Hero('land_glass',group='lg'); o=[(.1495,.048),(.1500,.060),(.1500,.200),(.1490,.225),(.1400,.272),(.1200,.315),(.088,.348),(.045,.366),(.012,.3705),(0,.3705),(0,.3675),(.012,.3675),(.044,.3630),(.086,.3450),(.1175,.3125),(.1372,.2705),(.1462,.2245),(.1472,.200),(.1472,.060),(.1467,.048)]; G.put(GLASS,shell(o,110,80)); K=Hero('land_knob',group='lk'); K.put('brass',lathe([(0,.366),(.020,.366),(.024,.371),(.012,.376),(.008,.384),(.014,.392),(.016,.401),(.011,.411),(0,.414)],40,36))
    S=Hero('land_sky',group='ls'); S.put(C+'little_sky.tres',shell([(.1455,.052),(.1455,.200),(.1445,.224),(.1355,.269),(.116,.310),(.085,.342),(.043,.360),(0.0005,.3645)],60,60),tint=1.0)
    T=Hero('land_ground',group='land'); n=90
    def gp(u,v): r=.1445*math.sqrt(v) if v>0 else 1e-6; a=u*TAU; x,z=math.sin(a)*r,math.cos(a)*r; return V(x,float(ground(x,z)),z)
    W=np.array([walk(i/200) for i in range(200)])
    def gc(p):
        x,z=p[:,0],p[:,2]; d=np.min(np.hypot(x[:,None]-W[None,:,0],z[:,None]-W[None,:,1]),1); c=np.outer(.8+.45*noise3(p*70,3),col('6f9a4a')); c=mix(c,np.outer(.8+.4*noise3(p*160,5),col('8f8794')),sm(.086,.104,p[:,1])); c=mix(c,col('c9a873')*(.85+.3*noise3(p*200,6))[:,None],sm(.0072,.0045,d+.002*noise3(p*160,8))); return mix(c,col('d8c08a'),sm(.0535,.0505,p[:,1])*(np.hypot(x-.062,z-.030)<.05))
    T.put(LAND,sheet(120,46,gp,(0,1,0)),tint=gc); T.put(LAND,sheet(80,3,lambda u,v:V(math.sin(u*TAU)*.1446,.048+(float(ground(math.sin(u*TAU)*.1445,math.cos(u*TAU)*.1445))-.048)*v,math.cos(u*TAU)*.1446),(0,0,1)),tint=flat('5a3a28'))
    # the path crosses the pond on a bridge
    wet=[i for i in range(200) if ((W[i,0]-.062)/.050)**2+((W[i,1]-.030)/.037)**2<1]; n_=len(wet)
    for j,i in enumerate(wet):
        if j%2: continue
        d=W[(i+1)%200]-W[i]; T.put(LAND,block((.0165,.0016,.0040),.6),(W[i,0],.0598+.0075*math.sin(j/(n_-1)*math.pi),W[i,1]),(0,math.degrees(math.atan2(d[0],d[1])),0),tint=grain('8a5a34' if j%4 else '9a6a40',400))
    for s in(-1,1):
        q=[]
        for j,i in enumerate(wet): d=unit(V(*(W[(i+1)%200]-W[i]),0)); q.append((W[i,0]+d[1]*s*.0082,.0672+.0075*math.sin(j/(n_-1)*math.pi),W[i,1]-d[0]*s*.0082))
        T.put(LAND,rope(q[::3]+[q[-1]],.0008,8),tint=flat('6a4428')); [T.put(LAND,rope([c,(c[0],c[1]-.0085,c[2])],.0008,8),tint=flat('6a4428')) for c in q[::7]]
    print('BRIDGE',wet[0]/200,wet[-1]/200)
    P=Hero('land_pond',group='lp'); P.put(C+'little_pond.tres',sheet(40,8,lambda u,v:V(.062+math.sin(u*TAU)*.044*v,.0532,.030+math.cos(u*TAU)*.032*v),(0,1,0)),tint=1.0)
    rng=np.random.default_rng(12); LW=Hero('land_windows',group='lw')
    def cot(x,z,yaw,k,roof,wall='ead9b4'):
        y=float(ground(x,z))-.0015; R=rot(0,yaw,0); at=lambda m,p,o,r=(0,0,0),t=None,H=T:H.put(m,p,V(x,y,z)+R@(V(*o)*k),R@rot(*r),k,t)
        at(LAND,block((.030,.018,.022),1.2),(0,.009,0),t=grain(wall,160)); at(LAND,plate([(-.0135,0),(.0135,0),(0,.0135)],.028,.0010),(-.014,.0175,0),(0,90,0),t=flat(wall,.95))
        for s in(-1,1): at(LAND,block((.037,.0032,.0205),.9),(0,.0245,s*.0075),(s*43,0,0),t=lambda p:np.outer(.8+.35*(np.floor(p[:,2]*380)%2)+.2*noise3(p*400,1),col(roof)))
        at(LAND,block((.0045,.012,.0045),1),(.009,.033,.003),t=grain('8a7a78',400)); at(LAND,plate([(-.0032,0),(.0032,0),(.0032,.008),(0,.0102),(-.0032,.008)],.0012,.0003),(.0060,.001,.0108),t=flat('5a3a24'))
        for wx in(-.0065,): at(LAND,block((.0072,.0072,.0010),.5),(wx,.0100,.0112),t=flat('5a3a24')); at(C+'little_window.tres',block((.0054,.0054,.0012),.5),(wx,.0100,.0116),t=1.0,H=LW)
        for sx in(-1,1): at(C+'little_window.tres',block((.0012,.0050,.0050),.5),(sx*.0152,.0105,0),t=1.0,H=LW)
    cot(-.089,.066,40,1.0,'a8483c'); cot(-.040,.113,10,1.0,'7a5a9a','e4d0c0'); cot(.036,.119,-14,.95,'c08a3c'); cot(.104,-.004,-70,1.0,'a8483c','e8dcc4'); cot(.026,-.064,8,1.1,'5a7a8a')
    # their tower, with a wizard's hat of a roof
    tx,tz=-.055,-.052; ty=float(ground(tx,tz))-.004; T.put(LAND,lathe([(0,0),(.0175,0),(.0160,.006),(.0135,.030),(.0140,.052),(.0172,.056),(.0172,.064),(.0150,.065),(0,.065)],40,30),(tx,ty,tz),tint=lambda p:np.outer(.72+.35*((np.floor(p[:,1]*240)+np.floor(np.arctan2(p[:,0],p[:,2])*4+.5*(np.floor(p[:,1]*240)%2)))%2)*.7+.2*noise3(p*300,2),col('9a92a4')))
    T.put(LAND,lathe([(0,.064),(.0215,.064),(.0200,.067),(.0120,.084),(.0062,.102),(.0018,.118),(0,.120)],30,30,lambda q,g:q+np.stack([.012*sm(.085,.120,q[:,1])**1.5,0*g,0*g],1)),(tx,ty,tz),tint=lambda p:np.outer(.8+.4*(np.floor(p[:,1]*260)%2),col('6a3f8c')))
    for a,y in((20,.020),(60,.040),(-30,.046)): r=math.radians(a); LW.put(C+'little_window.tres',block((.0055,.0085,.0024),.6),(tx+math.sin(r)*.0140,ty+y,tz+math.cos(r)*.0140),(0,a,0),tint=1.0)
    def tree(x,z,s,kind):
        y=float(ground(x,z))-.001; T.put(LAND,rope([(x,y,z),(x,y+.012*s,z)],.0016*s),tint=flat('5a3a24'))
        if kind: 
            for q in range(3): T.put(LAND,lathe([(0,0),(.0088-.002*q,0),(.0080-.002*q,.0014),(.0012,.011),(0,.0115)],12,14),(x,y+(.007+.0072*q)*s,z),(0,q*20,0),s,tint=lambda p,q=q:np.outer(.7+30*np.clip(p[:,1],0,.02),col('3f6e50')))
        else:
            for q in range(4): a=q*1.9; T.put(LAND,ball(.0070*s,(1,.92,1),12,9),(x+math.sin(a)*.0045*s,y+(.0165+.003*math.cos(q*2.3))*s,z+math.cos(a)*.0045*s),tint=lambda p,c=['7f9a3e','c98a3a','6d8f44'][int(x*1000)%3]:np.outer(.75+30*np.clip(p[:,1]+.004,0,.02),col(c)))
    c=0; k=0
    while c<34 and k<3000:
        k+=1; a=rng.uniform(0,TAU); r=.132*math.sqrt(rng.random()); x,z=math.sin(a)*r,math.cos(a)*r
        if np.min(np.hypot(W[:,0]-x,W[:,1]-z))<.013 or math.hypot((x-.062)/.050,(z-.030)/.038)<1 or math.hypot(x-tx,z-tz)<.026 or min(math.hypot(x-p,z-q) for p,q in((-.089,.066),(-.040,.113),(.036,.119),(.104,-.004),(.026,-.064),(0,.030)))<.025 or z>.07 and rng.random()<.55: continue
        tree(x,z,rng.uniform(.8,1.35),z<.0 or rng.random()<.4); c+=1
    for x,z in((-.016,-.012),(-.034,.004),(.030,.002)): # stepping stones on the square, where the statue will stand
        pass
    T.put(LAND,lathe([(0,0),(.0165,0),(.0170,.0016),(.0155,.0030),(0,.0030)],14,32),(0,float(ground(0,.030))-.0006,.030),tint=grain('a8a0a8',300,.5))
    F=Hero('land_folk',group='lf',seen=False); F.put(LAND,lathe([(0,0),(.0036,0),(.0034,.003),(.0020,.0078),(0,.0082)],14,14),tint=(1.,1.,1.)); F.put(LAND,ball(.0024,(1,1,1),12,9),(0,.0098,0),tint=flat('e0aa84')); F.put(LAND,lathe([(0,.0112),(.0034,.0112),(.0018,.0124),(.0003,.0172),(0,.0174)],14,14,lambda q,g:q+np.stack([0*g,0*g,-.0014*sm(.013,.0175,q[:,1])],1)),tint=(.62,.62,.62))
    for s in(-1,1): F.put(LAND,rope([(s*.0022,.0066,0),(s*.0040,.0042,.0008)],.0007),tint=(.9,.9,.9))
    E=Hero('land_sheep',group='le',seen=False); [E.put(LAND,ball(.0026,(1,.9,1),10,8),(math.sin(q*2.1)*.0014,.0052+.0006*math.cos(q*3),-.0022+.0014*q),tint=flat('f2ece0')) for q in range(4)]; E.put(LAND,ball(.0016,(.9,1,1.2),10,8),(0,.0062,.0048),tint=flat('3a3036')); [E.put(LAND,rope([(x,.004,z),(x,0,z)],.0005),tint=flat('3a3036')) for x in(-.0014,.0014) for z in(-.002,.002)]
    # what they are building, in four steps: somebody very large, looking in
    st=grain('c4bccb',400,.4); parts=[Hero('land_statue_%d'%i,group='lst',seen=i==0) for i in range(4)]; y=float(ground(0,.030))+.0022
    parts[0].put(LAND,lathe([(0,0),(.0105,0),(.0105,.002),(.0090,.0032),(.0085,.0070),(.0098,.0080),(.0098,.0092),(0,.0092)],16,28),tint=st); parts[1].put(LAND,skin(join(.002,cap((0,.010,0),(0,.024,0),.0078,.0046),mirror(cap((.0050,.0225,0),(.0076,.0150,.0030),.0022,.0024))),(-.013,.008,-.010),(.013,.032,.010),.0008),tint=st)
    parts[2].put(LAND,skin(join(.0012,ell((0,.0315,0),(.0052,.0052,.0050)),ell((0,.0268,.0040),(.0036,.0062,.0022)),ell((0,.0312,.0054),(.0014,.0014,.0016))),(-.008,.018,-.008),(.008,.038,.010),.0006),tint=st); parts[3].put(LAND,lathe([(0,.0345),(.0098,.0345),(.0094,.0355),(.0050,.0362),(.0028,.0440),(.0004,.0520),(0,.0522)],24,26,lambda q,g:q+np.stack([.0030*sm(.042,.052,q[:,1]),0*g,0*g],1)),tint=st)
    O=Hero('land_cloud',group='lc',seen=False); [O.put(C+'little_cloud.tres',ball([.016,.021,.018,.013,.012][q],(1.15,.72,1),18,12),([-.024,-.004,.018,.033,.006][q],[0,.004,.001,-.003,-.004][q],[0,.004,-.003,.002,.013][q]),tint=1.0) for q in range(5)]
    N=Hero('land_sun',group='lsun',seen=False); N.put(C+'little_sun.tres',ball(.0085,(1,1,1),20,14),tint=1.0); M=Hero('land_moon',group='lmoon',seen=False); M.put(C+'little_moon.tres',plate(crescent(.095),.024,.004),(0,0,-.0012),(0,0,0),.1,tint=1.0)

def jar_glass(name,prof,label=None):
    G=Hero(name+'_glass',group=name); o=[(0,.004)]+prof; inn=[(max(r-.0032,.0),y+(.003 if i<2 else 0)) for i,(r,y) in enumerate(prof)][::-1]; G.put(GLASS,shell(o+inn+[(0,.008)],90,56)); return G
SPEC=[[(.040,.0),(.052,.003),(.0555,.012),(.0560,.110),(.0520,.128),(.0440,.138),(.0430,.146),(.0470,.150)],[(.042,.0),(.056,.004),(.0620,.020),(.0620,.120),(.0570,.150),(.0450,.166),(.0425,.176),(.0460,.181)],[(.036,.0),(.046,.003),(.0490,.014),(.0490,.150),(.0450,.172),(.0360,.184),(.0350,.192),(.0390,.197)],[(.046,.0),(.060,.004),(.0640,.018),(.0610,.070),(.0500,.098),(.0440,.106),(.0440,.114),(.0480,.118)],[(.030,.0),(.044,.004),(.0540,.026),(.0580,.060),(.0520,.096),(.0360,.122),(.0280,.140),(.0275,.152),(.0315,.157)]]
FILL=[.112,.142,.150,.092,0]
def specimens():
    CAPS=[('brass',None),('wood_dark',None),('clay','8a5a7a'),('brass',None),('wood_light',None)]
    for i,prof in enumerate(SPEC):
        n='specimen_%d'%i; jar_glass(n,prof); r,y=prof[-1]; K=Hero(n+'_lid',group=n+'l'); m,h=CAPS[i]; t=dye(m,h) if h else None
        if i in(0,1,3): K.put(m,lathe([(0,y-.002),(r+.002,y-.002),(r+.004,y+.002),(r+.003,y+.010),(r-.006,y+.014),(.010,y+.017),(.007,y+.022),(.011,y+.029),(.007,y+.035),(0,y+.036)],40,48),tint=lambda p:.85+.3*noise3(p*120,i)); K.put('rope' if i!=0 else 'leather',hoop(r-.001,.0022,44),(0,y-.007,0))
        elif i==2: # cloth over the cork, tied down
            K.put(m,lathe([(0,y+.012),(r-.006,y+.010),(r+.001,y+.002),(r+.000,y-.007),(r+.011,y-.017),(r+.010,y-.019),(r-.002,y-.009)],30,72,lambda q,g:q*(1+.10*np.sin(g*12)*sm(y-.006,y-.018,q[:,1]))[:,None]*V(1,0,1)+q*V(0,1,0)),tint=lambda p:np.outer(.85+.3*noise3(p*90,3),t)); K.put('rope',hoop(r+.0012,.0020,44),(0,y-.007,0)); K.put('rope',rope([(.010,y-.007,r+.001),(.020,y-.024,r+.006),(.014,y-.034,r+.005)],.0011,8))
        else: K.put(m,lathe([(0,y-.016),(r-.0085,y-.016),(r-.004,y+.002),(r-.003,y+.012),(r-.007,y+.016),(0,y+.017)],26,36),tint=lambda p:.7+.6*noise3(p*200,7)); K.put('ink',lathe([(0,y+.016),(r-.008,y+.0165),(r-.001,y+.012),(r+.002,y-.002),(r+.001,y-.010),(r-.001,y-.004)],24,44,lambda q,g:q+np.stack([0*g,-.010*np.clip(np.sin(g*4+1),0,1)*(q[:,1]<y),0*g],1)),tint=np.array((2.2,.5,.5)))
        if FILL[i]: 
            Q=Hero(n+'_liquid',group=n+'q'); pr=np.array(prof); ys=np.linspace(.008,FILL[i],24); Q.put(C+'specimen_liquid.tres',lathe([(0,.0078)]+[(np.interp(q,pr[:,1],pr[:,0])-.0036,q) for q in ys]+[(0,FILL[i])],0,48),tint=1.0)
        rr=np.interp(.026,np.array(prof)[:,1],np.array(prof)[:,0]); Z=Hero(n+'_label',group=n+'p'); Z.put('paper',sheet(16,8,lambda u,v:V(math.sin((u-.5)*1.05*.034/rr*1.6)*(rr+.0006),.0125+.027*v+.001*math.sin(u*9),math.cos((u-.5)*1.05*.034/rr*1.6)*(rr+.0006)),(0,0,1)),tint=lambda p:.8+.3*noise3(p*150,i))
    # an eye, unclaimed. It looks along +Z
    E=Hero('spec_eye',group='se',seen=False); R=.0290
    def ec(p):
        d=np.hypot(p[:,0],p[:,1])/R; a=np.arctan2(p[:,1],p[:,0]); f=p[:,2]>0; c=np.tile(col('f0e4d4'),(len(p),1)); v=np.abs(np.sin(a*4.5+3*noise3(p*160,3)))**24*sm(.42,.9,d); c=mix(c,col('b83a34'),v*.8+.35*(~f)*noise3(p*90,1)); ir=np.outer(.7+.7*np.abs(np.sin(a*17+noise3(p*200,2)*3)),col('3f9a8a')); ir=mix(ir,col('e0b04a'),sm(.26,.17,d)*.8); c=mix(c,ir,sm(.445,.43,d)*f); c=mix(c,col('123a3a'),(np.abs(d-.43)<.022)*f*.8); return mix(c,col('060608'),sm(.185,.165,d)*f)
    E.put(HULL,ball(R,(1,1,1.04),72,54),tint=ec); E.put(HULL,rope([(0,0,-R*.95),(.004,-.004,-R*1.4),(-.002,-.014,-R*1.6),(.006,-.026,-R*1.45)],lambda t:.0062*(1-t)+.0012,16),tint=grain('c4564c',200))
    # something from the drain, with eight arms and an opinion
    O=Hero('spec_squid',group='sq',seen=False); hd=join(.010,ell((0,.098,0),(.0235,.0290,.0220)),ell((0,.074,.0),(.0190,.0140,.0180))); hd=join(.004,hd,mirror(ell((.0130,.0800,.0140),(.0072,.0072,.0060)))); spots=lambda p:mix(np.outer(.85+.3*noise3(p*90,2),col('b8628a')),col('7a3a6a'),sm(.60,.72,noise3(p*150,5))); O.put(WIGGLE,skin(hd,(-.032,.052,-.030),(.032,.135,.030),.0016),tint=spots)
    for s in(-1,1): O.put(WIGGLE,ball(.0056,(1,1,.8),18,12),(s*.0138,.0806,.0172),tint=lambda p:mix(np.tile(col('f0d060'),(len(p),1)),col('0a0a0c'),(np.abs(p[:,1])<.0014)*(p[:,2]>0)*1.0))
    for k in range(8):
        a=k*TAU/8+.2; l=.9+.2*rnd3(k); P=[(math.sin(a)*.012,.070,math.cos(a)*.012),(math.sin(a)*.026,.054,math.cos(a)*.026),(math.sin(a+.25)*.030,.034*l,math.cos(a+.25)*.030),(math.sin(a+.6)*.040,.016,math.cos(a+.6)*.040),(math.sin(a+1.0)*.034,.0135,math.cos(a+1.0)*.034),(math.sin(a+.9)*.027,.020,math.cos(a+.9)*.027)]; O.put(WIGGLE,rope(P,lambda t:.0068*(1-t)**.7+.0011,34),tint=spots)
        Q=spline(P,34); [O.put(WIGGLE,ball(.0017*(1-j/36)+.0004,(1,1,1),8,6),Q[j]*V(.90,1,.90)-V(0,.0010,0),tint=flat('f0c0c8')) for j in range(8,30,3)]
    # a mandrake, asleep. Two states of its face
    for nm,awake in(('spec_mandrake',0),('spec_mandrake_awake',1)):
        M=Hero(nm,group=nm,seen=False); body=join(.010,ell((0,.082,0),(.0205,.0270,.0185)),ell((0,.052,0),(.0170,.0220,.0160)),mirror(chain([(.008,.040,.0),(.0135,.024,.003),(.011,.0125,.006)],[.0095,.0060,.0028],10)),mirror(chain([(.017,.068,.0),(.027,.056,.006),(.021 if not awake else .034,.050 if not awake else .074,.015 if not awake else .010)],[.0062,.0046,.0026],10))); f=join(.004,body,ell((0,.081,.0185),(.0042,.0050,.0050)),mirror(ell((.0095,.0935,.0145),(.0070,.0022,.0040),(0,0,14 if awake else -10))))
        f=cut(.0015,f,mirror(ell((.0088,.0870,.0190),(.0042,.0042 if awake else .0009,.0060)))); f=cut(.0015,f,ell((0,.0695,.0190),(.0062,.0075,.0080) if awake else (.0060,.0010,.0060))); bark=lambda p:np.outer(.70+.45*noise3(p*V(260,60,260),3),col('b08a58')); M.put(HULL,skin(push(f,lambda p:.0011*(noise3(p*V(60,190,60),2)-.5)),(-.042,.006,-.026),(.042,.114,.032),.00125),tint=lambda p:mix(bark(p),col('3a2418'),(((np.abs(np.abs(p[:,0])-.0088)<.0036)*(np.abs(p[:,1]-.087)<(.0036 if awake else .0012))+(np.abs(p[:,0])<.0052)*(np.abs(p[:,1]-.0695)<(.0062 if awake else .0012)))*(p[:,2]>.004)>0)*.9))
        if awake: [M.put(HULL,ball(.0037,(1,1,.7),16,12),(s*.0090,.0868,.0148),tint=lambda p:mix(np.tile(col('fff0c0'),(len(p),1)),col('1a0c08'),sm(.0015,.0010,np.hypot(p[:,0],p[:,1]))*(p[:,2]>0))) for s in(-1,1)]
        for k in range(7): a=k*.9; M.put(WIGGLE,sheet(10,6,lambda u,v,a=a:V(math.sin(a)*(.003+.028*u)+math.cos(a)*(v-.5)*.017*math.sin(min(u*1.05,1)*math.pi)**.8,.106+.030*math.sin(u*2.2)-.006*abs(v-.5)*2,math.cos(a)*(.003+.028*u)-math.sin(a)*(v-.5)*.017*math.sin(min(u*1.05,1)*math.pi)**.8),(0,1,0),True),tint=lambda p:np.outer(.8+.4*noise3(p*200,2),col('5f8a42')))
    # the previous tenant's teeth: an upper and a lower row. The joint lies at the back
    for nm,up in(('spec_teeth_up',1),('spec_teeth_low',-1)):
        D_=Hero(nm,group=nm,seen=False); arc=lambda t:(math.sin((t-.5)*3.0)*.0290,math.cos((t-.5)*3.0)*.0310-.006); gum=[(arc(t)[0],up*.0095,arc(t)[1]) for t in np.linspace(0,1,24)]; D_.put(HULL,rope(gum,lambda t:.0072-.0016*abs(t-.5)),tint=grain('c25a62',160)); 
        for k in range(12): t=(k+.5)/12; x,z=arc(t); a=math.degrees((t-.5)*3.0); w=[.0062,.0062,.0066,.0060,.0062,.0074][min(k,11-k)]; D_.put(HULL,block((w,.0105 if k not in(3,8) else .0128,.0046 if 2<k<9 else .0068),2.2),(x*1.02,up*.0040,z*1.02+.001),(0,a,0),tint=flat('f4ead0' if k!=4 or up<0 else 'e8b840'))
    # last Tuesday: the hands of a clock that has stopped caring
    H=Hero('spec_hands',group='sh',seen=False); H.put('brass',ball(.0042,(1,1,.6),14,10)); H.put('brass',rope([(0,0,0),(0,.017,0),(0,.026,0)],lambda t:.0017*(1-.5*t))); H.put('brass',plate(crescent(.0045),.0014,.0003),(0,.026,-.0007),(0,0,-90)); M2=Hero('spec_hand2',group='sh2',seen=False); M2.put('brass',rope([(0,0,.002),(0,.032,.002)],lambda t:.0013*(1-.6*t)))
def rnd3(i): x=math.sin(i*127.1)*43758.5453; return x-math.floor(x)

def storm():
    # a flask that is not allowed to stand alone: brass foot, ribs, a coil, a knob in the middle where it all starts
    F=Hero('storm_foot',group='sf'); F.put('wood_dark',lathe([(0,0),(.080,0),(.086,.005),(.084,.014),(.074,.019),(0,.019)],26,56)); F.put('brass',lathe([(0,.018),(.066,.018),(.071,.024),(.066,.030),(.048,.033),(.044,.040),(0,.040)],30,56))
    for i in range(5): a=i*TAU/5+.3; s,c=math.sin(a),math.cos(a); F.put('brass',rope([(s*.060,.026,c*.060),(s*.083,.070,c*.083),(s*.085,.125,c*.085),(s*.064,.180,c*.064),(s*.030,.214,c*.030)],lambda t:.0034-.0010*t,30)); F.put('brass',ball(.0056,(1,1,1),14,10),(s*.064,.030,c*.064))
    for y,r in((.125,.0853),): F.put('brass',hoop(r,.0026,64),(0,y,0))
    F.put('copper',rope([(math.sin(t*TAU*7)*.0315,.205+.030*t,math.cos(t*TAU*7)*.0315) for t in np.linspace(0,1,150)],.0021)); F.put('brass',lathe([(0,.232),(.034,.232),(.037,.238),(.030,.246),(.012,.250),(.007,.258),(.0045,.300),(.010,.306),(.0125,.316),(.008,.327),(0,.330)],46,44))
    G=Hero('storm_glass',group='sg'); G.put(GLASS,shell([(0,.038),(.040,.038),(.062,.050),(.0775,.082),(.0790,.115),(.0720,.155),(.0520,.185),(.0310,.200),(.0285,.234),(.0255,.234),(.0280,.198),(.0500,.181),(.0690,.153),(.0758,.115),(.0744,.083),(.0600,.053),(.040,.0415),(0,.0415)],90,64))
    K=Hero('storm_core',group='sc',seen=False); K.put('brass',rope([(0,.235,0),(0,.170,0),(0,.128,0)],lambda t:.0036-.0012*t,12)); K.put('brass',ball(.0110,(1,1,1),24,16),(0,.118,0)); K.put('copper',hoop(.0118,.0016,30),(0,.118,0)); K.put('brass',lathe([(0,.040),(.018,.040),(.014,.047),(.005,.052),(.0040,.064),(0,.0665)],20,24))
WHO=[x for x in os.environ.get('WHO','').split(',') if x]
for n in('shelf','crystals','ship','land','specimens','storm'):
    if not WHO or n in WHO: globals()[n]()
finish('curios')
