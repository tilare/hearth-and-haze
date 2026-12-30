# The little land under its dome: ground, houses, tower, mill, bridge, everybody who lives there, and the statue they build.
# ground(), walk(), BRIDGE and HOUSES stand in props/little_land.gd as well: change both. Scene: dev/shelves50.py.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from minikit import *
from carve import grain
C='res://props/curiosities/'; LAND,GLASS,WIN=C+'little_land.tres',C+'clear_glass.tres',C+'little_window.tres'; S_='props/little_land'
def ground(x,z):
    x=np.asarray(x,float); z=np.asarray(z,float); r=np.hypot(x,z); h=.060+.052*np.exp(-((x+.055)**2+(z+.052)**2)/.0022)+.024*np.exp(-((x-.070)**2+(z+.062)**2)/.0016)+.010*np.exp(-((x-.02)**2+(z+.10)**2)/.0012)+.0025*np.sin(x*55+1)*np.cos(z*48); h=h-.0125*np.exp(-(((x-.062)/.036)**2+((z-.030)/.026)**2)**2); return h-.022*sm(.118,.142,r)
def walk(t): a=t*TAU; r=.078+.012*math.sin(a*2+.6); return math.sin(a)*r-.006,math.cos(a)*r*.80+.030
W=np.array([walk(i/200) for i in range(200)]); g_=lambda x,z:float(ground(x,z)); way=lambda x,z:np.min(np.hypot(np.asarray(x)[...,None]-W[:,0],np.asarray(z)[...,None]-W[:,1]),-1)
TX,TZ=-.055,-.052; MX,MZ=.070,-.062; FIELD=(-.088,.022)
def new(n,seen=True,group=None): H=Hero(n,group=group or 'l_'+n,seen=seen); H.reach=.010; return H,Site(H,LAND)
def base():
    H=Shape('land_base'); H.add('wood_dark',lathe([(0,.010),(.150,.010),(.164,.011),(.171,.016),(.172,.022),(.163,.027),(.160,.032),(.167,.038),(.166,.044),(.157,.047),(0,.047)],60,110),grain('4c3026','8a5c40',4)); H.add('brass',hoop(.1545,.0042,110),'cf983a',(0,.0475,0)); H.add('brass',hoop(.1605,.0022,110),'b98830',(0,.0300,0))
    for i in range(6): a=(i+.5)*TAU/6; H.add('wood_dark',lathe([(0,0),(.012,0),(.017,.004),(.018,.009),(.013,.014),(0,.014)],24,28),grain('5a382a','8a5c40',i),(math.sin(a)*.146,0,math.cos(a)*.146))
    for i in range(16):
        a=i*TAU/16; d=V(math.sin(a),0,math.cos(a)); H.add('brass',at(plate(star(.0062,5,.45) if i%2 else crescent(.0062,20),.0022,.0006),d*.1712+V(0,.0190,0),(0,math.degrees(a),0)),'e0ac45')
    place(S_,'Visual/Land/Base','land_base',stay=True)
def dome():
    curve=lambda r,h,n=46:[(r*math.cos(t)**(2/2.35),.196+h*math.sin(t)**(2/2.35)) for t in np.linspace(0,PI/2-1e-4,n)]
    G=Hero('land_glass',group='lg'); G.put(GLASS,shell([(.1495,.048),(.1500,.060)]+curve(.1500,.1745)+[(0,.3705),(0,.3675)]+curve(.1472,.1715)[::-1]+[(.1472,.060),(.1467,.048)],150,80))
    K=Shape('land_knob'); K.add('brass',lathe([(0,.366),(.020,.366),(.024,.371),(.012,.376),(.008,.384),(.014,.392),(.016,.401),(.011,.411),(0,.414)],40,36),'d6a040'); K.add('brass',at(plate(crescent(.0085,24),.003,.0008),(0,.4215,-.0015)),'e6bd62')
    S=Hero('land_sky',group='ls'); S.put(C+'little_sky.tres',shell([(.1455,.052)]+curve(.1455,.1685)[:-1]+[(0.0005,.3645)],60,60),tint=1.0)
def land():
    H,S=new('land_ground'); L=Hero('land_windows',group='lw'); L.reach=.010; S.L=L; S.lmat=WIN; rng=np.random.default_rng(12); at_=lambda x,z,k,yaw=0.,sink=0.:S.at((x,g_(x,z)-sink,z),(0,yaw,0),k)
    def gp(u,v): r=.1445*v**.62 if v>0 else 1e-6; a=u*TAU; x,z=math.sin(a)*r,math.cos(a)*r; return V(x,g_(x,z)+(.0007*(noise3(V(x,0,z)[None]*230,5)[0]-.5) if way(x,z)>.008 else 0),z)
    def look(p):
        x,z=p[:,0],p[:,2]; d=way(x,z); q=p*V(1,0,1); c=mix(dy('5c8f3e')[None],dy('8fb452')[None],sm(.3,.7,noise3(q*60,3))); c=mix(c,dy('b8b85a')[None],sm(.60,.75,noise3(q*34+4,8))*.55); c=c*(.82+.36*noise3(q*330,4))[:,None]
        rock=np.outer(.72+.55*noise3(p*V(240,420,240),5),dy('9a8f98')); c=mix(c,rock,sm(.086,.100,p[:,1]+.004*(noise3(q*200,9)-.5))*sm(.030,.022,np.hypot(x-TX,z-TZ))); c=mix(c,rock,sm(.72,.60,1/np.sqrt(1+((ground(x+1e-3,z)-ground(x-1e-3,z))/2e-3)**2+((ground(x,z+1e-3)-ground(x,z-1e-3))/2e-3)**2))*.8*(np.hypot(x,z)<.118))
        # a plowed field, the square, the path with its cobbles, sand around the pond
        fx,fz=(x-FIELD[0])*.90+(z-FIELD[1])*.44,-(x-FIELD[0])*.44+(z-FIELD[1])*.90
        in_=sm(.0165,.0150,np.abs(fx))*sm(.0125,.0112,np.abs(fz)); c=mix(c,mix(dy('6a4228')[None],dy('8f6038')[None],np.abs(((fz*250)%1)-.5)*2),in_)
        stones=lambda s:np.abs(noise3(q*s,6)-.5)*2; pave=mix(dy('a08468')[None],dy('dcc49a')[None],sm(.02,.28,stones(300)))
        c=mix(c,pave,sm(.0066,.0050,d+.0022*(noise3(q*170,8)-.5))); c=mix(c,mix(dy('9a8a8c')[None],dy('cfc0b8')[None],sm(.02,.30,stones(260))),sm(.0295,.0275,np.hypot(x,z-.030)+.002*(noise3(q*150,2)-.5)))
        wet=((x-.062)/.0475)**2+((z-.030)/.035)**2; c=mix(c,dy('dcc48c')[None]*(.85+.3*noise3(q*300,6))[:,None],sm(1.12,.98,wet)*sm(.0068,.009,d)); return np.minimum(c,1.97)
    q=sheet(260,150,gp,(0,1,0)); S.add(q,look)
    def soil(p): t=p[:,1]+.0012*np.sin(np.arctan2(p[:,0],p[:,2])*9); return np.minimum(mix(mix(dy('4a3024')[None],dy('8a5c3c')[None],((np.floor(t*420)%2))),dy('6f9a42')[None],sm(-.0032,-.0018,p[:,1]-ground(p[:,0]*.999,p[:,2]*.999)))*(.8+.4*noise3(p*400,3))[:,None],1.97)
    S.add(sheet(200,10,lambda u,v:V(math.sin(u*TAU)*.1446,.048+(g_(math.sin(u*TAU)*.1445,math.cos(u*TAU)*.1445)-.048)*v,math.cos(u*TAU)*.1446),(0,0,1)),soil)
    # ---- the bridge: an arch of stone with a rail of the same
    wet=[i for i in range(200) if ((W[i,0]-.062)/.050)**2+((W[i,1]-.030)/.037)**2<1]; n=len(wet); side=lambda i:unit(V(*(W[(i+1)%200]-W[i-1]),0))[:2]; up=lambda t:.0608+.0075*math.sin(t*PI)
    mid=lambda t:(W[wet[0]]*0+np.array([np.interp(t*(n-1),range(n),W[wet,k]) for k in(0,1)])); nor=lambda t:(lambda d:V(d[1],0,-d[0]))(unit(V(*(mid(min(t+.02,1))-mid(max(t-.02,0))),0)))
    B=lambda t,s,y:V(mid(t)[0],0,mid(t)[1])+nor(t)*s+V(0,y,0); st=gr('8f8592','c0b4b4',330,3)
    S.add(sheet(46,5,lambda u,v:B(u,(v-.5)*.0150,up(u)-.0002),(0,1,0),True),lambda p:np.minimum(mix(dy('8a7f86')[None],dy('c8bab2')[None],sm(.02,.25,np.abs(noise3(p*V(1,0,1)*300,6)-.5)*2)),1.97))
    for s in(-1,1):
        def wall_(u,v,s=s): lo=.0535+.0065*max(math.sin(np.clip((u-.16)/.68,0,1)*PI),0)**.55*(1.15 if .16<u<.84 else 0); return B(u,s*.0086,lo+(up(u)+.0002-lo)*v)
        S.add(sheet(60,6,wall_,tuple(nor(.5)*s),True),st)
        S.add(sheet(60,4,lambda u,v,s=s:B(u,s*(.0086-.0172*v*.999),.0535+.0074*max(math.sin(np.clip((u-.16)/.68,0,1)*PI),0)**.55*(1 if .16<u<.84 else 0)),(0,-1,0),True),st) if s>0 else None
        for j in range(17): t=(j+.5)/17; S.add(stone((.0042,.0036,.0026),j+20*(s>0),4,.6,.7),st,tuple(B(t,s*.0084,up(t)+.0016)),(0,math.degrees(math.atan2(nor(t)[0],nor(t)[2])),0))
        for t in(.03,.97): p=B(t,s*.0084,up(t)); S.add(stone((.0044,.0085,.0044),int(t*9)+s,4,.6,.6),st,tuple(p+V(0,.0032,0))); S.add(cord([p+V(0,.006,0),p+V(0,.0130,0)],.0006,3,6),'3a2c30'); S.light(ball(.0015,(1,1.25,1),8,6),tuple(p+V(0,.0142,0))); S.add(lathe([(0,.0158),(.0021,.0158),(.0004,.0178),(0,.0178)],0,8),'3a2c30',(p[0],p[1],p[2]))
    print('BRIDGE',wet[0]/200,wet[-1]/200)
    # ---- houses at HOUSES, each turned to the path
    for i,(x,z,yaw,roof,wl,sh) in enumerate(((-.089,.066,40,('8a3f34','b8604a'),'ead9b4','4f7a78'),(-.040,.113,172,('5a4486','8a6ab0'),'e8d4c4','a87a3c'),(.036,.119,190,('a87430','d49e4c'),'eadfc2','7a4a78'),(.104,-.004,-70,('8a3f34','b8604a'),'e8dcc4','4a6a8a'),(.026,-.064,8,('3f6478','6a94a4'),'efe0c0','a8483c'))):
        cottage(at_(x,z,.0320,yaw,.0012),roof,wl,i*3+1,sh)
        q=at_(x,z,.0320,yaw)       # a garden: a fence, something that grows, a barrel, a lamp by the door
        for sx in(-1,1):
            for j in range(4): px=sx*(.62+.0*j); pz=.44+.10*j; w=q.R@V(px*q.k,0,pz*q.k); y=(g_(x+w[0],z+w[2])-g_(x,z))/q.k; q.add(block((.035,.20,.035),1.),gr('9a7450','c8a478',9,j),(px,y+.08,pz))
        q.add(lathe([(0,0),(.055,0),(.070,.07),(.055,.14),(0,.14)],16,14),lambda p:np.minimum(mix(dy('7a4c2c')[None],dy('a8743f')[None],np.floor(np.arctan2(p[:,0],p[:,2])*3)%2),1.97),(-.56,.0,.30)); r2=np.random.default_rng(i+40)
        for j in range(12): px,pz=r2.uniform(-.5,-.02),r2.uniform(.50,.72); w=q.R@V(px*q.k,0,pz*q.k); y=(g_(x+w[0],z+w[2])-g_(x,z))/q.k; q.add(ball(.034,(1,.8,1),8,6),gr('4f7f38','8ab050',30,j),(px,y+.015,pz)); q.add(ball(.017,(1,1,1),7,5),('d8503f','f0c04a','e08ab8','f4ecd8')[j%4],(px,y+.047,pz))
        q.light(ball(.026,(1,1.2,1),8,6),(.33,.42,.46)); q.add(cord([(.33,.56,.36),(.33,.55,.46),(.33,.46,.46)],.010,6,6),'3a2c30')
    # ---- their tower on its rock, and steps up to it
    tower(at_(TX,TZ,.0640,34,.006),3)
    for j in range(17):
        a=math.radians(20+j*7.5); r=.0215+.00118*(16-j); x,z=TX+math.sin(a)*r,TZ+math.cos(a)*r; S.add(stone((.0066,.0026,.0046),j,4,.6,.6),st,(x,g_(x,z)+.0004,z),(0,math.degrees(a)+80,0))
    for j in range(16): a=rng.uniform(0,TAU); r=rng.uniform(.020,.034); x,z=TX+math.sin(a)*r,TZ+math.cos(a)*r; k=rng.uniform(.0035,.0085); S.add(stone((k*1.2,k,k),j+60,5,.6,1.2),gr('7f7686','aca0a8',300,j),(x,g_(x,z)-.0005,z),(rng.uniform(-14,14),rng.uniform(0,360),rng.uniform(-14,14)))
    # ---- the mill on the other hill. Its sails are a model of their own
    m=at_(MX,MZ,.036,-20,.0014); m.add(lathe([(0,0),(.33,0),(.31,.10),(.245,.62),(.215,1.0),(0,1.0)],0,44),lambda p:np.minimum(mix(gr('e8dcc4','f6ecd8',8)(p),gr('8a7f88','b0a4a8',14)(p),sm(.24,.18,p[:,1]+.05*np.sin(np.arctan2(p[:,0],p[:,2])*7))),1.97)); m.add(cord([(math.sin(a)*.235,.70,math.cos(a)*.235) for a in np.linspace(0,TAU,24)],.022,40,8),gr(WOOD_,WOOD2,9))
    hat=lathe([(0,.98),(.27,.98),(.275,1.02),(.235,1.16),(.14,1.28),(.03,1.33),(0,1.33)],24,40); m.add(hat,lambda p:np.minimum(mix(dy('7a4030')[None],dy('b86a48')[None],(np.floor(p[:,1]*26)+np.floor(np.arctan2(p[:,0],p[:,2])*5))%2*.6)*(.8+.4*noise3(p*30,2))[:,None],1.97)); m.add(cord([(0,1.12,.10),(0,1.13,.36)],.035,4,10),gr(WOOD_,WOOD2,9)); window(m,(0,.66,.232),0,.10,.12); m.light(ball(.05,(1,1,.4),10,8),(0,.86,.215)); a=[(-.075,0),(.075,0),(.075,.20)]+[(.075*math.cos(g),.20+.075*math.sin(g)) for g in np.linspace(.3,PI-.3,8)]+[(-.075,.20)]; m.add(plate(a,.02,.004),gr('5f3a24','85572f',16),(0,.02,.300),(-7,0,0))
    # ---- a boat and reeds in the pond, a jetty
    b=S.at((.079,.0537,.016),(0,38,0),.0135); hull=both(.03,cut(.02,ell((0,.16,0),(.54,.25,.24)),ell((0,.24,0),(.46,.22,.18))),lambda p:p[:,1]-.19-.22*p[:,0]**2); b.add(skin(hull,(-.62,-.15,-.3),(.62,.45,.3),.030),gr('8a4a34','b8704a',8)); [b.add(block((.07,.03,.40),1.),gr(WOOD2,'b08558',9),(x,.16,0)) for x in(-.15,.2)]; b.add(cord([(-.35,.24,.05),(.45,.26,.30)],.018,4,6),gr(WOOD2,'b08558',9))
    for j in range(44):
        a=rng.uniform(0,TAU); k=rng.uniform(.90,1.04); x,z=.062+math.sin(a)*.0465*k,.030+math.cos(a)*.0340*k
        if way(x,z)<.0125 or (.9<a<1.6): continue
        h=rng.uniform(.005,.0105); l=rng.uniform(-.002,.002); y=.0528; S.add(cord([(x,y,z),(x+l*.4,y+h*.6,z),(x+l,y+h,z)],lambda t:.00042*(1-.7*t),4,5),('5f8a3c','87a44a')[j%2]); 
        if j%3==0: S.add(cap_((x+l,y+h,z)),'6a4024')
    for j in range(5): S.add(block((.0125,.0010,.0026),.8),gr('8a6440','b89060',300,j),(.0985-.0002*j,.0562,.0330+.0031*j-.004),(0,-6,0)); 
    for j in range(6): a=j*1.1; x,z=.048+.010*math.sin(a*2.2),.018+.007*math.cos(a*1.7); S.add(lathe([(0,0),(.0021,0),(.0019,.0004),(0,.0004)],0,12),('5f9a48','7ab458')[j%2],(x,.0534,z)); S.add(ball(.0008,(1,.8,1),7,5),'f4b8d0',(x,.0541,z)) if j%2 else None
    # ---- the field, hay, a fence around the sheep, a well, a market stall, washing, a signpost
    R=rot(0,-26,0); fpos=lambda a,b:V(FIELD[0],0,FIELD[1])+V(.90*a-.44*b,0,.44*a+.90*b)
    for i in range(-2,3):
        for j in range(13):
            p=fpos(-.0135+j*.00225,i*.0048+.0002); 
            if way(p[0],p[2])<.0075: continue
            y=g_(p[0],p[2]); c=i%2; S.add(ball(.00125,(1,.85,1),8,6),gr('5f9a3c','a4c85a',500,j),(p[0],y+.0008,p[2])) if c else S.add(cord([(p[0],y,p[2]),(p[0]+.0004,y+.0050,p[2])],lambda t:.0005+.0007*sm(.5,.9,t),5,6),gr('c89a3c','ecca6a',500,j))
    def fence(P,step=.0052):
        Q=np.array(dense(P,step,False)); pt=[(x,g_(x,z),z) for x,z in Q]
        for x,y,z in pt: S.add(block((.0009,.0058,.0009),1.),gr('8a6844','b8946a',500),(x,y+.0022,z))
        for y_ in(.0022,.0040): S.add(cord([(x,y+y_,z) for x,y,z in pt],.00042,len(pt)*2,6),gr('8a6844','b8946a',500))
    fence([(-.0585,.013),(-.053,.0235),(-.034,.0265),(-.0195,.0125),(-.0215,-.008)]); fence([(-.030,-.0165),(-.0455,-.0105),(-.0565,.002)])
    for x,z in((-.049,-.004),(-.0525,.0015)): S.add(lathe([(0,0),(.0034,0),(.0040,.0016),(.0032,.0040),(.0012,.0058),(0,.0060)],20,20,lambda q,g:q*(1+.05*np.sin(g*9))[:,None]),gr('c89a3c','ecca70',420),(x,g_(x,z),z))
    w=at_(.0205,.0065,.0105); w.add(shell([(.30,0),(.46,0),(.46,.34),(.42,.40),(.32,.38),(.30,.30)],0,28),gr('8f8592','c0b4b4',14)); w.add(lathe([(0,.20),(.31,.20),(0,.201)],0,20),'2a4a5a'); [w.add(post((s*.40,.3,0),(s*.40,1.05,0),.07),gr(WOOD_,WOOD2,9)) for s in(-1,1)]
    for s in(-1,1): q=shingles(.56,.48,3,'8a3f34','b8604a',2,0,0,8,.03,.04); w.add(q,q.look,(0,1.25,0),rot(0,0 if s>0 else 180,0)@rot(38,0,0))
    w.add(cord([(-.44,.86,0),(.44,.86,0)],.045,4,8),gr(WOOD_,WOOD2,9)); w.add(cord([(0,.86,0),(0,.52,0)],.014,3,5),'c8a878'); w.add(lathe([(0,.36),(.09,.36),(.11,.52),(0,.52)],0,12),gr(WOOD_,WOOD2,9))
    q=at_(-.0245,.0465,.0135,152)
    for sx in(-1,1):
        for sz in(-.28,.28): q.add(post((sx*.46,0,sz),(sx*.46,.72 if sz<0 else .60,sz),.05),gr(WOOD_,WOOD2,9))
    q.add(block((1.02,.10,.40),1.),gr('8a6440','b89060',9),(0,.27,.12)); q.add(sheet(24,6,lambda u,v:V((u-.5)*1.16,.80-.24*v-.03*math.sin(v*PI),-.36+.86*v+.0*u),(0,1,0),True),lambda p:np.where((np.floor(p[:,0]*6.9+20)%2>0)[:,None],dy('b8483f')[None],dy('f4e8d0')[None])); r2=np.random.default_rng(5)
    for j in range(16): q.add(ball(.052,(1,.95,1),8,6),('d8703a','c8483f','8ab048','e8c050')[j//4],(-.40+.115*(j%8),.35,.02+.17*(j//8)+r2.uniform(-.02,.02)))
    a,b_=V(.0585,0,.1010),V(.0705,0,.0905)
    for p in(a,b_): y=g_(p[0],p[2]); S.add(cord([(p[0],y,p[2]),(p[0],y+.0115,p[2])],.0005,3,6),gr(WOOD_,WOOD2,400))
    A=lambda t:a+(b_-a)*t+V(0,g_(*(a+(b_-a)*t)[[0,2]])+.0112-.0016*math.sin(t*PI),0); S.add(cord([A(t) for t in np.linspace(0,1,9)],.00022,16,5),'d8c8a0')
    for j,c in enumerate(('c8483f','f0e8dc','5a7ab0','e0b04a')): t0=.13+.20*j; S.add(sheet(5,6,lambda u,v,t0=t0,j=j:A(t0+.14*u)-V(.0004*math.sin(v*3+j),.0046*v,.0006*math.sin(v*2.4+j)),(1,0,1),True),c)
    p=(-.0325,.0850); y=g_(*p); S.add(cord([(p[0],y,p[1]),(p[0],y+.0120,p[1])],.0006,3,6),gr(WOOD_,WOOD2,400)); [S.add(plate([(-.0036,-.0011),(.0030,-.0011),(.0044,0),(.0030,.0011),(-.0036,.0011)],.0007,.0002),gr('a8804f','d0a870',400),(p[0],y+.0105-.0028*j,p[1]),(0,(30,200)[j],0)) for j in(0,1)]
    # ---- trees, bushes, flowers, stones
    keep=[(-.089,.066,.030),(-.040,.113,.030),(.036,.119,.030),(.104,-.004,.030),(.026,-.064,.030),(0,.030,.030),(TX,TZ,.031),(MX,MZ,.023),(FIELD[0],FIELD[1],.020),(-.038,.008,.026),(.0205,.0065,.011),(-.0245,.0465,.013),(.064,.096,.012),(.104,.036,.011)]; P=[]; n=k=0
    while n<52 and k<9000:
        k+=1; a=rng.uniform(0,TAU); r=.134*math.sqrt(rng.random()); x,z=math.sin(a)*r,math.cos(a)*r
        if way(x,z)<.0115 or ((x-.062)/.052)**2+((z-.030)/.040)**2<1 or any(math.hypot(x-p,z-q)<w for p,q,w in keep) or any(math.hypot(x-p,z-q)<.0085 for p,q in P): continue
        if z>.06 and rng.random()<.60: continue       # nothing tall before the houses
        P.append((x,z)); n+=1; h=rng.uniform(.80,1.25)*(.8 if z>.06 else 1)
        if z<.02 and rng.random()<.72: pine(at_(x,z,.0225*h,rng.uniform(0,360)),n)
        else: broad(at_(x,z,.0190*h,rng.uniform(0,360)),n,(('4f7a35','93b052'),('b0702c','e8a848'),('4a7a48','86b068'),('a84a34','dc8048'))[n%4])
    k=n=0
    while n<230 and k<9000:
        k+=1; a=rng.uniform(0,TAU); r=.138*math.sqrt(rng.random()); x,z=math.sin(a)*r,math.cos(a)*r
        if way(x,z)<.0075 or ((x-.062)/.050)**2+((z-.030)/.037)**2<1 or any(math.hypot(x-p,z-q)<w*.62 for p,q,w in keep if w!=.026): continue
        n+=1; y=g_(x,z)
        if n%5==0: s=rng.uniform(.0014,.0030); S.add(ball(s,(1.2,.85,1),9,7,lambda q,n=n:q*(1+.16*np.sin(q[:,:1]*1900+n))),gr('557f38','8ab04c',420,n),(x,y+s*.35,z))
        elif n%11==0: s=rng.uniform(.0016,.0030); S.add(stone((s*1.4,s,s),n,4,.6,1.),gr('8a808a','b4a8ac',400,n),(x,y,z),(0,n*37,0))
        else:
            c=('f4ecd8','f0c04a','d85a4a','c88ad0')[int(noise3(V(x,0,z)[None]*38,3)[0]*7)%4]; [S.add(ball(.00068,(1,.8,1),6,4),c,(x+.0016*math.sin(j*2.1+n),y+.0011+.0004*(j%2),z+.0016*math.cos(j*2.1+n))) for j in range(3)]
    # where the statue will stand
    y=g_(0,.030); S.add(lathe([(0,0),(.0180,0),(.0180,.0012),(.0150,.0013),(.0150,.0024),(.0125,.0025),(.0125,.0032),(0,.0032)],0,48),gr('a89ca4','d0c4c4',420),(0,y-.0008,.030))
    Q=Hero('land_pond',group='lp'); Q.put(C+'little_pond.tres',sheet(80,14,lambda u,v:V(.062+math.sin(u*TAU)*.0455*v,.0532,.030+math.cos(u*TAU)*.0335*v),(0,1,0)),tint=1.0)
    H2,s=new('land_sails',False)       # around their own axle, looking along +Z; one unit long
    for i in range(4):
        q=s.at((0,0,0),(0,0,i*90+12)); q.add(post((0,-.04,0),(0,1.,0),.045),gr(WOOD_,WOOD2,9)); 
        for j in range(8): q.add(post((.0,.24+.10*j,.0),(.23,.24+.10*j,.0),.020,6),gr(WOOD_,WOOD2,9))
        q.add(post((.23,.22,0),(.23,.96,0),.022,6),gr(WOOD_,WOOD2,9)); q.add(sheet(6,10,lambda u,v:V(.015+.205*u,.23+.72*v,.012+.022*math.sin(u*PI)),(0,0,1),True),gr('e8dcc0','fbf2de',9,i))
    s.add(lathe([(0,-.04),(.085,-.04),(.085,.04),(.05,.07),(0,.075)],0,20),gr(WOOD_,WOOD2,9),(0,0,0),(90,0,0))
def cap_(p): return at(ball(.0008,(1,2.0,1),7,6),p)
def folk():
    # somebody in a coat (white paint takes its color), with a scarf, a nose and a tall hat. Three of them differ in build
    H,S=new('land_folk',False); u=S.at((0,0,0),None,.0172)       # one unit from the soles to the tip of the hat
    coat=join(.03,lathe_f([(.0,.02),(.215,.02),(.205,.12),(.150,.34),(.105,.50),(.0,.54)]),mirror(cap((.10,.44,.0),(.205,.25,.055),.050,.040))); u.add(skin(push(coat,lambda p:.010*np.sin(np.arctan2(p[:,0],p[:,2])*8)*sm(.36,.1,p[:,1])),(-.30,-.02,-.26),(.30,.60,.28),.017),lambda p:np.outer(np.minimum(.98-.25*sm(.10,.02,p[:,1]),1.),(1.,1.,1.)))
    u.add(ball(.115,(1,1.02,.98),24,16),gr('e8b08a','f0c4a0',9),(0,.615,.012)); u.add(ball(.034,(1,.9,1.1),12,8),'e89a7a',(0,.600,.128)); [u.add(ball(.0155,(1,1.2,.7),8,6),'1c1418',(x,.640,.112)) for x in(-.042,.042)]; [u.add(ball(.040,(1,1,1),10,8),'e8b08a',(x,.235,.062)) for x in(-.212,.212)]
    u.add(cord([(math.sin(a)*.112,.515+.012*math.cos(a),math.cos(a)*.105+.008) for a in np.linspace(0,TAU,14)],.034,30,9),'d8a83c'); u.add(cord([(.05,.50,.10),(.075,.42,.150),(.07,.32,.155)],lambda t:.030-.006*t,8,8),'d8a83c'); [u.add(ball(.055,(1,.55,1.5),12,8),'4a3024',(x,.02,.05)) for x in(-.075,.075)]
    u.add(lathe([(0,.665),(.185,.660),(.190,.672),(.108,.690),(.092,.80),(.055,.92),(.012,.995),(0,1.)],50,26,lambda q,g:q+np.stack([.05*sm(.80,1.,q[:,1])**1.4,0*g,-.10*sm(.78,1.,q[:,1])**1.3],1)),lambda p:np.outer(.62+.10*noise3(p*14,3),(1.,1.,1.))); u.add(cord([(math.sin(a)*.108,.698,math.cos(a)*.108) for a in np.linspace(0,TAU,14)],.012,24,6),'e6bd62')
    H,S=new('land_sheep',False); u=S.at((0,0,0),None,.0098); f=join(.05,*[ell((.13*math.sin(q*2.1),.56+.05*math.cos(q*3),-.26+.13*q),(.23,.21,.20)) for q in range(5)])
    u.add(skin(push(f,lambda p:.045*(noise3(p*13,3)-.4)),(-.45,.22,-.60),(.45,.92,.52),.030),gr('e4dccb','fffaf0',12)); u.add(skin(join(.03,ell((0,.62,.44),(.105,.115,.165),(-18,0,0)),mirror(ell((.13,.68,.36),(.075,.030,.045),(0,0,-24)))),(-.26,.42,.2),(.26,.82,.66),.020),'40343a'); u.add(ball(.10,(1.1,.7,1),12,9),'fffaf0',(0,.76,.33)); [u.add(ball(.020,(1,1,1),6,5),'f4ecd8',(x,.665,.545)) for x in(-.062,.062)]; [u.add(cord([(x,.40,z),(x,0,z+.02)],.045,4,8),'40343a') for x in(-.12,.12) for z in(-.22,.20)]
def lathe_f(P):
    # a turned body as a soft shape
    R=np.array(P,float)[:,0]; Y=np.array(P,float)[:,1]
    def f(p): r=np.hypot(p[:,0],p[:,2]); return np.maximum((r-np.interp(p[:,1],Y,R))*.93,np.maximum(Y[0]-p[:,1],p[:,1]-Y[-1]))
    return f
def statue():
    # somebody very large, looking in: in four steps, from the pedestal to the hat. It is the wizard, as seen from below
    st=gr('b4aab8','ddd2d4',330,4); P=[new('land_statue_%d'%i,i==0,'lst') for i in range(4)]; y0=.0030
    a=P[0][1]; a.add(lathe([(0,0),(.0104,0),(.0104,.0014),(.0092,.0024),(.0084,.0030),(.0080,.0078),(.0092,.0088),(.0098,.0094),(.0098,.0106),(0,.0106)],0,44),st,(0,y0,0)); a.add(plate(star(.0022,5,.45),.0007,.0002),'e6bd62',(0,y0+.0054,.0079))
    u=lambda i:P[i][1].at((0,y0+.0106,0),None,.0360)      # one unit is the wizard from sole to hat
    folds=lambda p:.014*np.sin(np.arctan2(p[:,0],p[:,2])*9+p[:,1]*6)*sm(.42,.05,p[:,1]); body=join(.03,lathe_f([(0,0),(.225,0),(.205,.08),(.150,.28),(.115,.42),(.085,.50),(0,.52)]),mirror(chain([(.085,.455,0),(.165,.375,.02),(.150,.300,.120),(.060,.320,.165)],[.052,.062,.066,.040],14)),mirror(ell((.040,.325,.175),(.036,.028,.030)))); u(1).add(skin(push(body,folds),(-.30,-.02,-.28),(.30,.60,.28),.0125),st); u(1).add(cord([(math.sin(a)*.148,.285,math.cos(a)*.148) for a in np.linspace(0,TAU,20)],.012,40,8),st)
    head=join(.012,ell((0,.590,0),(.078,.098,.080)),ell((0,.585,.088),(.020,.034,.030)),mirror(ell((.082,.590,-.005),(.018,.030,.014)))); beard=push(join(.03,ell((0,.505,.055),(.072,.080,.046)),ell((0,.415,.080),(.050,.090,.034)),ell((0,.345,.090),(.026,.060,.022))),lambda p:.007*np.sin(p[:,0]*160+4*np.sin(p[:,1]*20))); brow=mirror(ell((.036,.640,.070),(.034,.012,.016),(0,0,14))); h=join(.010,head,beard,brow); h=cut(.006,h,mirror(ell((.035,.608,.085),(.021,.017,.018)))); u(2).add(skin(h,(-.12,.25,-.10),(.12,.72,.14),.0085),st); [u(2).add(ball(.0165,(1,1,.8),12,9),st,(x,.608,.070)) for x in(-.035,.035)]
    hat=lathe([(0,.655),(.190,.650),(.198,.660),(.190,.672),(.105,.690),(.092,.76),(.066,.86),(.036,.95),(.008,1.01),(0,1.012)],70,56,lambda q,g:q+np.stack([.085*sm(.78,1.01,q[:,1])**1.5,.014*np.sin(g*2+1)*sm(.12,.19,np.hypot(q[:,0],q[:,2]))-.04*sm(.9,1.01,q[:,1]),-.02*sm(.8,1.,q[:,1])],1)); u(3).add(hat,st); u(3).add(cord([(math.sin(a)*.106,.700,math.cos(a)*.106) for a in np.linspace(0,TAU,16)],.011,30,8),st); u(3).add(plate(star(.026,5,.45),.012,.003),'e6bd62',(0,.725,.100),(-9,0,0))
def heaven():
    O=Hero('land_cloud',group='lc',seen=False); r=np.random.default_rng(3); f=join(.007,*[ell((-.032+.0128*j,.003*math.sin(j*2.1),r.uniform(-.005,.005)),(r.uniform(.013,.017),(.008,.012,.016,.0155,.012,.008)[j],r.uniform(.012,.016))) for j in range(6)],ell((.004,.011,0),(.013,.012,.012)),ell((-.012,.008,.004),(.012,.011,.011)))
    O.put(C+'little_cloud.tres',skin(both(.004,push(f,lambda p:.0040*(noise3(p*150,3)-.5)),lambda p:-p[:,1]-.0065),(-.056,-.014,-.028),(.052,.030,.028),.0020),tint=1.0)
    N=Hero('land_sun',group='lsun',seen=False); N.put(C+'little_sun.tres',ball(.0085,(1,1,1),28,20),tint=1.0)
    for i in range(12): a=i/12*TAU; d=V(math.sin(a),math.cos(a),0); N.put(C+'little_sun.tres',cord([d*.0100,d*(.0128 if i%2 else .0145)],lambda t:.0010*(1-t*.8),4,7),tint=1.0)
    M=Hero('land_moon',group='lmoon',seen=False); M.put(C+'little_moon.tres',plate(crescent(.095,40),.024,.006),(0,0,-.0012),(0,0,0),.1,tint=1.0)
run('land',base,dome,land,folk,statue,heaven)
