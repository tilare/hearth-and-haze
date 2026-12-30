# The kitchen: a range of cast iron, the counter and the cabinet above it. The kettle, the tea jars and the cup are
# elsewhere (make_stock.py, make_tea.py); their places are measured, so tops, step and hinges have to stay where they are.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
K='props/kitchen'; W=('6d4430','9a6a44'); DK=('4c3026','7a523d'); LT=('8d6440','c1915f')
# the two halves follow the round wall: S is the frame of the stove, B that of counter and cabinet
A=math.radians(7.5); C_,S_=math.cos(A),math.sin(A)
FR=dict(S=(np.array([[C_,0,S_],[0,1,0],[-S_,0,C_]]),V(-.6591573,0,-.0067968)),B=(np.array([[C_,0,-S_],[0,1,0],[S_,0,C_]]),V(.6656839,0,-.0563683)))
def into(T,f):
    R,o=FR[f]
    for ps in T.parts.values():
        for q in ps:
            q.v=q.v@R.T+o; q.n=q.n@R.T; q.axis=R@np.asarray(q.axis,float)
            if getattr(q,'lay',None) is not None: q.lay=q.lay@R.T
def ironly(h,h2,seed=0):
    # cast iron: a little rough, lighter where hands and pots have polished it
    return lambda p:mix(flatc(p,h),flatc(p,h2),sm(.25,.8,noise3(p*19,seed)))*(.84+.30*noise3(p*260,seed+2))[:,None]
IR=ironly('37323d','4f4957'); IRL=ironly('4a4452','666070',3); SOOT=ironly('262229','35303a',5)
def bead(T,P,r=.0024,h='d6a040',m='brass',n=0): T.add(m,loop(dense(P,.012),r,n or int(sum(np.linalg.norm(V(*P[i])-V(*P[i-1])) for i in range(len(P)))/.0055),8),h)
def rect(x0,x1,y0,y1,z): return [(x0,y0,z),(x1,y0,z),(x1,y1,z),(x0,y1,z)]
def knob(T,p,r=.0145,h='cf983a',d=None):
    k=lathe([(0,0),(r*1.25,0),(r*1.32,r*.16),(r*.80,r*.34),(r*.46,r*.55),(r*.44,r*1.0),(r*.86,r*1.32),(r*1.0,r*1.75),(r*.80,r*2.15),(r*.34,r*2.32),(0,r*2.35)],34,26); T.add('brass',at(k,p,aim(d or (0,0,1))@rot(90,0,0)),h)
def vine(T,P,z,s=1.,side=1,m='brass',h='d6a040',h2='e6b452',n=0,r=.0019):
    # a stem on a flat board, with leaves to both sides
    Q=spline([(x,y,z) for x,y in P],60); T.add(m,cord(Q,lambda t:r*(1.25-.75*t),60,8),h); k=n or 7
    for i in range(k):
        j=int(6+50*i/(k-1)); p=Q[j]; d=unit(Q[min(j+2,60)]-Q[j-2]); q=side*(1 if i%2 else -1); a=math.atan2(d[1],d[0])+q*.85; L=.021*s*(1.12-.45*i/k)
        out=[(L*t,L*.27*math.sin(t*PI)**.8) for t in np.linspace(0,1,10)]+[(L*t,-L*.27*math.sin(t*PI)**.8) for t in np.linspace(1,0,10)[1:-1]]
        T.add(m,at(plate(out[::-1],.0030,.0011),(p[0],p[1],z+.0002),rot(0,0,math.degrees(a))),h2)
    T.add(m,plate(star(.0085*s,5,.45),.0034,.0010),h2,(Q[-1][0],Q[-1][1],z))
def framed(T,x,y,z,w,h,seed,arch=0.,m='wood_dark',c=DK,pm='wood',pc=W,st=.058,d=.024,foot=None):
    # a door or a side: two stiles, two rails, a raised field set back between them; z is its back
    f=foot or st
    for s in(-1,1): T.add(m,block((st,h,d),.9),grain(*c,seed+s),(x+s*(w-st)/2,y,z+d/2))
    i=w-2*st; T.add(m,block((i+.004,f,d*.94),.9),grain(*c,seed+3),(x,y-(h-f)/2,z+d/2))
    if arch: T.add(m,plate([(-i/2-.002,0),(-i/2-.002,-st-arch)]+[(-i/2+i*t,-st-arch+arch*math.sin(t*PI)**.72) for t in np.linspace(.03,.97,30)]+[(i/2+.002,-st-arch),(i/2+.002,0)],d*.90,.0035),grain(*c,seed+5),(x,y+h/2,z+d*.04))
    else: T.add(m,block((i+.004,st,d*.94),.9),grain(*c,seed+4),(x,y+(h-st)/2,z+d/2))
    ph=h-st-f; T.add(pm,block((i+.012,ph+.012,d*.42),.5),grain(*pc,seed+7),(x,y+(f-st)/2,z+d*.24))
    x0,x1=x-i/2+.0045,x+i/2-.0045; y0=y-h/2+f+.0045; y1=y+h/2-st-.0045; zz=z+d*.47
    top=[(x1,y1-arch,zz)]+[(x1+(x0-x1)*t,y1-arch+arch*math.sin(t*PI)**.72,zz) for t in np.linspace(.04,.96,26)]+[(x0,y1-arch,zz)] if arch else [(x1,y1,zz),(x0,y1,zz)]
    bead(T,[(x0,y0,zz),(x1,y0,zz)]+top); return zz
def stove():
    T=Shape('kitchen_stove'); T.reach=.10
    # belly: one casting, a little fuller in the middle
    T.add('iron',sweep([(0,y,0) for y in(.180,.196,.215,.300,.420,.540,.660,.735,.752,.766)],lambda t:boxy(.832+.040*math.sin(PI*min(1,t*1.02))**.6,.532+.030*math.sin(PI*min(1,t*1.02))**.6,72,9.),50,(0,0,1)),IR)
    T.add('iron',sweep([(0,.150,0),(0,.158,0),(0,.176,0),(0,.186,0)],lambda t:boxy(.880,.584,72,9.),8,(0,0,1)),IRL); bead(T,[(x*.440,.168,z*.292) for x,z in((-1,-1),(1,-1),(1,1),(-1,1))],.0042,'b87a3c','copper')
    # legs that end in paws
    for sx in(-1,1):
        for sz in(-1,1):
            D_=unit(V(sx,0,sz*.9)); o=V(sx*.375,0,sz*.232); T.add('iron',sweep([o+V(0,.165,0)-D_*.012,o+D_*.026+V(0,.130,0),o+D_*.028+V(0,.092,0),o+D_*.012+V(0,.055,0),o+D_*.018+V(0,.028,0),o+D_*.034+V(0,.017,0)],lambda t:boxy(.074-.044*float(sm(0,.62,t))+.026*float(sm(.72,.95,t)),.070-.042*float(sm(0,.62,t))+.006*float(sm(.72,.95,t)),20,3.),34),IRL)
            for k in(-1,0,1): a=math.atan2(D_[0],D_[2])+k*.52; e=o+D_*.024+V(math.sin(a)*.026,0,math.cos(a)*.026); T.add('brass',ball(.0118,(1,.95,1.25),18,12),'b98434',e+V(0,.0112,0),(0,math.degrees(a),0))
    # turned columns at the front corners
    for s in(-1,1): T.add('iron',lathe([(0,.186),(.030,.186),(.032,.194),(.026,.204),(.022,.214),(.024,.226),(.0205,.240),(.0190,.450),(.0205,.690),(.024,.704),(.022,.716),(.026,.726),(.032,.738),(.030,.750),(0,.750)],110,36,lambda q,g:q*(1+((.045*np.abs(np.cos(g*4))-.02)*sm(.24,.27,q[:,1])*sm(.69,.66,q[:,1]))[:,None]*V(1,0,1))),IRL,(s*.418,0,.270)); [T.add('brass',hoop(.0252,.0034,40),'c08a34',(s*.418,y,.270)) for y in(.220,.710)]
    # top: a plate with a rolled edge, a copper molding below it
    T.add('iron',block((.944,.0420,.644),.75),IRL,(0,.7965,0)); T.add('copper',sweep([(0,.761,0),(0,.766,0),(0,.774,0),(0,.779,0)],lambda t:boxy(.944+.012*math.sin(t*PI),.644+.012*math.sin(t*PI),72,14.),8,(0,0,1)),'b8713c')
    for x in(-.20,.20):
        T.add('soot',lathe([(0,.8150),(.127,.8150),(.1285,.8180),(.1255,.8205),(.1220,.8200),(.1205,.8180),(.1185,.8180),(.1170,.8215),(.1140,.8238),(.0860,.8238),(.0845,.8222),(.0825,.8222),(.0810,.8238),(.0500,.8238),(.0485,.8222),(.0465,.8222),(.0450,.8238),(0,.8238)],0,72),lambda p:SOOT(p)*1.25,(x,0,.02))
        T.add('iron',block((.026,.0022,.010),1.),'19161d',(x,.8240,.020-.0665))
    for x in(-1,1):
        for z in(-1,1): T.add('iron',at(lathe([(0,.0032),(.0090,.0026),(.0110,0),(0,-.002)],8,18),(x*.440,.8172,z*.290)),IRL)
    # behind the plates a crest with the moon in it
    a=[(-.445,0),(.445,0),(.445,.030)]+[(x,.030+.058*math.exp(-(x/.150)**2)+.026*math.exp(-((abs(x)-.340)/.060)**2)) for x in np.linspace(.440,-.440,90)]+[(-.445,.030)]; T.add('iron',plate(a,.018,.005),IRL,(0,.8160,-.318)); T.add('brass',plate(disc(.0200,34),.0040,.0012),'d6a040',(.0,.8560,-.2985)); [T.add('brass',plate(crescent(.0150,28),.0036,.0010),'d6a040',(s*.055,.8480,-.2985),(0,0,0 if s>0 else 180)) for s in(-1,1)]; [T.add('brass',plate(star(.0110,5,.45),.0034,.0010),'d6a040',(s*.340,.8430,-.2985)) for s in(-1,1)]
    # the firebox: an arched mouth, embers behind a rising sun
    X=-.200; Y=.500; w=.150; h=.110; zf=.2820; arc=lambda k,o=0.:[(X-w*k,Y-h*k-o),(X+w*k,Y-h*k-o),(X+w*k,Y)]+[(X+math.cos(t)*w*k,Y+math.sin(t)*w*k) for t in np.linspace(0,PI,40)[1:-1]]+[(X-w*k,Y)]
    T.add('soot',plate(arc(1.20,.012),.026,.006),lambda p:IRL(p),(0,0,zf-.006)); T.add('soot',plate(arc(.86),.0040,.0010),SOOT,(0,0,zf+.0195)); T.add('ember',plate(arc(.76),.0030,.0008),None,(0,0,zf+.0225)); c0=(X,Y-h*.76)
    edge=lambda t:(lambda d:next(k for k in np.linspace(.23,.05,400) if (lambda x,y:abs(x-X)<w*.79 and (y<Y or math.hypot(x-X,y-Y)<w*.79))(c0[0]+d[0]*k,c0[1]+d[1]*k)))((math.cos(t),math.sin(t)))
    zr=zf+.0305
    for i in range(9): t=.16+(PI-.32)*i/8; e=edge(t); T.add('iron',sweep([(c0[0]+math.cos(t)*k,c0[1]+math.sin(t)*k,zr) for k in np.linspace(.046,e,16)],lambda q,i=i:boxy((.0135-.006*q) if i%2==0 else .0085*(1-.25*q),.011,14,3.),0,(0,0,1)),IRL)
    T.add('iron',plate([(math.cos(t)*.052,math.sin(t)*.052) for t in np.linspace(0,PI,30)],.0130,.0040),IRL,(c0[0],c0[1]-.001,zr-.0060)); T.add('brass',cord([(c0[0]+math.cos(t)*.052,c0[1]+math.sin(t)*.052,zr+.0040) for t in np.linspace(0,PI,30)],.0030,40,8),'c08a34')
    for s in(-1,1): T.add('ink',ball(.0050,(1,1.2,.5),14,10),'0f0d12',(c0[0]+s*.0175,c0[1]+.0250,zr+.0070))       # it looks out a little sleepily
    T.add('ink',cord([(c0[0]+x,c0[1]+.0125-.0055*math.cos(x*110),zr+.0072) for x in np.linspace(-.0125,.0125,12)],.0014,16,7),'0f0d12')
    T.add('iron',loop([(x,y,zf+.0240) for x,y in (lambda q:[tuple(v) for v in dense([V(a_,b_,0)[:2] for a_,b_ in q],.02)])(arc(.90))],.0125,220,14),IRL); T.add('brass',loop([(x,y,zf+.0190) for x,y in [tuple(v) for v in dense([V(a_,b_,0)[:2] for a_,b_ in arc(1.10,.006)],.02)]],.0040,220,8),'b98434')
    for y in(-.055,.055): T.add('brass',lathe([(0,-.021),(.0085,-.021),(.0095,-.016),(.0082,-.012),(.0082,.012),(.0095,.016),(.0085,.021),(0,.021)],0,22),'c08a34',(X-w*1.17,Y+y-.02,zf+.0240)); T.add('brass',plate([(0,-.008),(.045,-.004),(.050,0),(.045,.004),(0,.008)],.0050,.0015),'c08a34',(X-w*1.16,Y+y-.02,zf+.0210))
    H=V(X+w*1.10,Y-.012,zf+.026); T.add('brass',lathe([(0,0),(.012,0),(.013,.003),(.006,.006),(.0055,.020),(0,.021)],20,20),'c08a34',H,(90,0,0)); T.add('brass',sweep([H+V(0,.004,.018),H+V(0,-.022,.026),H+V(0,-.052,.030),H+V(0,-.082,.024)],lambda t:circ(.0052+.0030*math.sin(t*PI)+.0009*math.sin(t*130),12),90),'d6a040'); T.add('brass',ball(.0092,(1,.9,1),18,12),'e0ac45',H+V(0,-.088,.0230))
    # the oven: a panel with a moon and stars, a dial that says how hot it thinks it is
    x=.205; y=.470; w2,h2=.322,.378; T.add('soot',block((w2+.022,h2+.022,.018),.9),IRL,(x,y,zf-.001)); T.add('iron',block((w2,h2,.026),1.1),IR,(x,y,zf+.0100)); r=rect(x-w2/2+.026,x+w2/2-.026,y-h2/2+.026,y+h2/2-.026,zf+.0232); T.add('iron',loop(dense(r,.016),.0072,200,12),IRL)
    mx,my=x-.004,y-.040; T.add('copper',plate(crescent(.0840,54),.0110,.0040),'c07a44',(mx,my,zf+.0215),(0,0,8)); T.add('copper',loop([(mx+math.cos(t)*.1000,my+math.sin(t)*.1000,zf+.0236) for t in np.arange(40)/40*TAU],.0026,110,8),'b8713c')
    for q in((.034,.030,.0170,5),(.062,-.006,.0100,5),(.026,-.034,.0100,5),(.050,.062,.0075,4)): T.add('brass',plate(star(q[2],q[3],.45),.0060,.0018),'d6a040',(mx+q[0],my+q[1],zf+.0225))
    for i in range(12): t=i/12*TAU; T.add('copper',ball(.0032,(1,1,.7),10,7),'c98a50',(mx+math.cos(t)*.1125,my+math.sin(t)*.1125,zf+.0240))
    dy=y+.1130; T.add('brass',at(lathe([(0,0),(.0305,0),(.0320,.004),(.0320,.009),(.0285,.012),(.0270,.0095),(0,.0095)],0,44),(x,dy,zf+.0200),(90,0,0)),'cf983a'); T.add('cream',at(lathe([(0,.0100),(.0268,.0100),(.0268,.0092),(0,.0092)],0,40),(x,dy,zf+.0200),(90,0,0)),'eadcb8')
    for i in range(9): t=math.radians(-120+i*30); T.add('ink' if i<7 else 'red_cap',block((.0015,.0055,.0008),1.),None,(x+math.sin(t)*.0215,dy+math.cos(t)*.0215,zf+.0302),(0,0,-math.degrees(t)))
    T.add('red_cap',plate([(-.0016,-.005),(.0016,-.005),(.0004,.0205),(-.0004,.0205)],.0010,.0003),'b03a2c',(x,dy,zf+.0304),(0,0,-46)); T.add('brass',ball(.0034,(1,1,.6),14,8),'e0ac45',(x,dy,zf+.0312))
    for s in(-1,1): T.add('brass',lathe([(0,-.021),(.0085,-.021),(.0095,-.016),(.0082,-.012),(.0082,.012),(.0095,.016),(.0085,.021),(0,.021)],0,22),'c08a34',(x+w2/2+.010,y+s*.120,zf+.0130))
    knob(T,(x-w2/2+.0150,y-.020,zf+.0220),.0100)
    # ash drawer under both
    T.add('iron',block((.500,.052,.016),1.),IRL,(-.015,.2320,zf-.0020)); knob(T,(-.015,.2320,zf+.0060),.0095)
    # rail for towels
    T.add('brass',cord([(-.412,.735,.360),(0,.735,.360),(.412,.735,.360)],.0098,20,18),'d6a040')
    for s in(-1,1): T.add('brass',ball(.0165,(1,1,1),24,16),'e0ac45',(s*.418,.735,.360)); T.add('brass',cord([(s*.385,.700,.283),(s*.385,.706,.315),(s*.385,.722,.345),(s*.385,.735,.360)],lambda t:.0100-.0020*t,20,14),'c08a34'); T.add('brass',at(lathe([(0,0),(.019,0),(.020,.004),(.012,.008),(0,.009)],0,24),(s*.385,.700,.283),(90,0,0)),'c08a34')
    # a cloth thrown over it, hemmed and striped
    def cloth_(u,v):
        g=(u-.5)*2; fold=.0042*math.sin(u*14+.6)+.0014*math.sin(u*25+v*3); L=[.150,.262][0]*0+.0; s=v*.440-.165                 # along the cloth, 0 on the rail
        if abs(s)<.022: a=s/.022*PI/2; y,z=.735+math.cos(a)*.0150,.360+math.sin(a)*.0150
        else: k=1 if s>0 else -1; y=.735-(abs(s)-.022); z=.360+k*(.0150+.020*min(1,abs(s)*3)*(.35 if k>0 else -.28)); 
        grow=1+.10*sm(.03,.25,abs(s)); return (.262+g*.098*grow+.010*math.sin(s*9)*sm(.05,.25,abs(s)),y+.006*math.sin(u*9)*sm(.12,.27,abs(s)),z+fold*float(sm(.012,.12,abs(s)))*(1 if s>0 else .5))
    # the stripes are strips of their own, or thinning would smear them
    def laid(v0,v1,n,o):
        q=sheet(64,n,lambda u,v:cloth_(u,v0+(v1-v0)*v),(0,0,1)); s_=np.sign(q.v[:,2]-.360); s_[q.v[:,1]>.735]=0; q=q if (q.n[:,2]*s_).sum()>0 else Piece(q.v,-q.n,q.f[:,::-1],None,q.axis,q.kind); return Piece(q.v+q.n*o,q.n,q.f,None,q.axis,q.kind)
    q=laid(0,1,90,.0011); T.add('cream',q,cloth('d8caa6','e4d8b8',4)); T.add('cream',Piece(q.v-q.n*.0022,-q.n,q.f[:,::-1],None,q.axis,q.kind),cloth('b8a988','c8ba98',4))
    for a_,b_ in((.352,.372),(.380,.387),(.900,.945),(.957,.972),(.838,.848),(.060,.095)): T.add('sage',laid(a_,b_,max(2,int((b_-a_)*90)),.0019),cloth('5f7f6c','789a80',5))
    # the flue: rolled sheets with seams, a damper, a bend, a rose where it leaves
    F=V(-.24,.81,-.19); T.add('iron',lathe([(0,.0),(.094,.0),(.097,.008),(.088,.016),(.076,.030),(.069,.046),(.069,.058),(0,.058)],40,44),IRL,F); T.add('soot',cord([F+V(0,.03,0),F+V(0,.5,0),F+V(0,1.0,0),F+V(0,1.30,0),F+V(0,1.42,-.012),F+V(0,1.490,-.070),F+V(0,1.512,-.140),F+V(0,1.518,-.200)],.0610,110,40),lambda p:SOOT(p)*(1.1+.25*noise3(p*V(30,4,30),7))[:,None])
    for y in(.340,.780,1.220): T.add('iron',lathe([(0,-.014),(.0625,-.014),(.0665,-.010),(.0672,0),(.0665,.010),(.0625,.014),(0,.014)],0,44),IRL,F+V(0,y,0)); [T.add('brass',ball(.0036,(1,1,1),10,7),'b98434',F+V(math.sin(a)*.0668,y,math.cos(a)*.0668)) for a in np.arange(8)/8*TAU]
    T.add('iron',cord([F+V(-.080,.560,0),F+V(.090,.560,0)],.0048,6,10),IRL); T.add('brass',cord([F+V(.084+.017*math.cos(t),.560+.017*math.sin(t),0) for t in np.linspace(-PI*.95,PI*.95,30)],.0036,60,9),'c08a34')
    T.add('iron',at(lathe([(0,0),(.112,0),(.117,.006),(.110,.013),(.094,.017),(.084,.026),(.068,.030),(0,.030)],40,56,lambda q,g:q*(1+(.030*np.cos(g*12)*sm(.080,.105,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1))),F+V(0,1.518,-.200),(90,0,0)),IRL)
    # an iron pot that has been simmering at nothing since before anyone moved in
    P=V(-.20,.8235,.022); T.add('iron',lathe([(0,.012),(.050,.012),(.080,.022),(.104,.050),(.113,.082),(.108,.112),(.098,.130),(.104,.137),(.107,.142),(.103,.147),(0,.147)],60,64),IRL,P); [T.add('iron',lathe([(0,0),(.010,0),(.013,.008),(.015,.030),(0,.040)],14,18),IRL,P+V(math.sin(a)*.064,0,math.cos(a)*.064)) for a in(.5,.5+TAU/3,.5+2*TAU/3)]
    T.add('copper',lathe([(0,.146),(.103,.146),(.107,.149),(.102,.154),(.080,.163),(.050,.170),(.018,.173),(0,.174)],40,60),lambda p:flatc(p,'b8713c')*(.75+.5*noise3(p*30,8))[:,None],P); T.add('brass',lathe([(0,.171),(.010,.171),(.007,.177),(.007,.182),(.014,.189),(.015,.197),(.009,.204),(0,.206)],28,24),'d6a040',P)
    for s in(-1,1): T.add('iron',cord([P+V(s*.104,.106,-.030),P+V(s*.128,.112,-.026),P+V(s*.138,.114,0),P+V(s*.128,.112,.026),P+V(s*.104,.106,.030)],.0062,30,12),IRL)
    T.add('brass',plate(star(.017,8,.5),.0040,.0012),'b98434',P+V(0,.078,.1115),(6,0,0))
    into(T,'S'); place(K,'Visual/Stove','kitchen_stove')
def counter():
    T=Shape('kitchen_counter'); T.reach=.09
    # top: three boards, a line of brass let into them, a molding below
    for i,z in enumerate((-.1865,0,.1865)): T.add('wood',block((1.280,.050,.1885),.6),grain('74492f','a5734a',i+2),(.0015*(-1)**i,.8450,z))
    for q in(1.,.978): bead(T,[(x*.622*q,.8696,z*(.262+(q-1)*.622)) for x,z in((-1,-1),(1,-1),(1,1),(-1,1))],.0015 if q==1 else .0009)
    bead(T,[(x*.618,.8130,z*.258) for x,z in((-1,-1),(1,-1),(1,1),(-1,1))],.0095,'5c3b2b','wood_dark')
    # case: a dark core that nobody sees, corners turned out of one post each, sides as frames
    T.add('wood_dark',block((1.130,.690,.420),.3),grain('3a251e','533629',5),(0,.4560,-.014)); T.add('wood_dark',block((1.170,.034,.470),.8),grain(*DK,6),(0,.1050,-.002))
    for s in(-1,1):
        for z in(-.224,.224): T.add('wood_dark',lathe([(0,.122),(.027,.122),(.027,.170),(.0215,.180),(.026,.190),(.0205,.202),(.0190,.215),(.0235,.330),(.0260,.450),(.0235,.570),(.0190,.690),(.0205,.704),(.026,.716),(.0215,.726),(.027,.736),(.027,.806),(0,.806)],120,40,lambda q,g,s=s:q*(1+((.055*np.abs(np.cos(g*4))-.030)*sm(.235,.275,q[:,1])*sm(.675,.635,q[:,1]))[:,None]*V(1,0,1))),grain(*DK,s+z*9+11),(s*.578,0,z)); T.add('wood_dark',lathe([(0,0),(.024,0),(.035,.008),(.040,.024),(.034,.044),(.024,.056),(.030,.066),(.040,.074),(.042,.090),(0,.090)],50,40),grain(*DK,s+z*7+17),(s*.552,0,z*.92))
        n=T; k=len(T.parts.get('wood_dark',[])); L=Shape.__new__(Shape); L.parts={}; framed(L,0,.470,0,.400,.660,s*3+24,0,st=.056); vine(L,[(-.012,.270),(.030,.360),(-.028,.460),(.024,.560),(.0,.650)],.0125,1.5,s,n=9,r=.0026)
        for m,ps in L.parts.items():
            for q in ps: q.v=q.v@rot(0,90*s,0).T+V(s*.564,0,0); q.n=q.n@rot(0,90*s,0).T; q.axis=rot(0,90*s,0)@np.asarray(q.axis,float); T.parts.setdefault(m,[]).append(q)
    # apron with waves
    a=[(-.535,0)]+[(x,-.030-.016*math.cos(x/.535*PI*4)) for x in np.linspace(-.535,.535,121)]+[(.535,0)]; T.add('wood_dark',plate(a[::-1],.020,.005),grain(*DK,31),(0,.1040,.2160)); [T.add('brass',plate(star(.0100,5,.45) if i%2 else crescent(.0105,26),.0034,.0010),'d6a040',((i-1.5)*.2675,.0790,.2360)) for i in range(4)]
    z=.2000; T.add('wood_dark',block((.050,.690,.022),.8),grain(*DK,34),(0,.4650,.2010)); T.add('wood_dark',block((1.100,.022,.020),.8),grain(*DK,33),(0,.6400,.2000))
    for x in(-.285,.285):
        # a drawer with a cup to pull it by
        T.add('wood_dark',block((.532,.150,.026),.6),grain('4c3026','6d4836',x*9+35),(x,.7240,z)); T.add('wood',block((.498,.112,.026),1.1),grain(*W,x*9+37),(x,.7240,z+.0150)); bead(T,rect(x-.228,x+.228,.6865,.7615,z+.0282),.0017)
        for s in(-1,1): T.add('brass',plate(star(.0110,4,.34),.0032,.0010),'d6a040',(x+s*.150,.7240,z+.0280))
        c=lambda u,v:(x+math.sin((u-.5)*PI)*.0400*math.sin(v*PI*.5+.0),.7120+.0290*math.cos(v*PI*.5)*1.0,z+.0285+math.cos((u-.5)*PI)*.0230*math.sin(v*PI*.5)); T.add('brass',sheet(26,14,c,(0,0,1),True),'d6a040'); T.add('brass',plate([(-.047,-.008),(.047,-.008),(.047,.026),(.030,.034),(-.030,.034),(-.047,.026)],.0030,.0010),'b98434',(x,.7120,z+.0270))
        # a door below it
        zz=framed(T,x,.3900,z-.0020,.524,.484,x*9+43,.040,d=.030,st=.060); s=1 if x>0 else -1; knob(T,(x-s*.232,.4050,z+.0275),.0125); [T.add('brass',lathe([(0,-.019),(.0070,-.019),(.0082,-.014),(.0068,-.010),(.0068,.010),(.0082,.014),(.0070,.019),(0,.019)],0,20),'c08a34',(x+s*.2640,y,z+.0240)) for y in(.230,.550)]
        if s<0: # a cup, and what rises from it
            Q=[(-.062,.030),(.062,.030),(.056,-.004),(.038,-.034),(.020,-.046),(-.020,-.046),(-.038,-.034),(-.056,-.004)]; T.add('brass',plate([tuple(v) for v in spline([(a_,b_,0) for a_,b_ in Q[2:]],40)[:,:2]][::-1]+[(.062,.030),(-.062,.030)],.0052,.0018),'d6a040',(x-.008,.350,zz)); T.add('brass',cord([(x+.046,.368,zz+.002),(x+.076,.370,zz+.002),(x+.080,.346,zz+.002),(x+.058,.326,zz+.002),(x+.034,.322,zz+.002)],.0042,30,9),'d6a040'); T.add('brass',plate([(-.070,-.005),(.070,-.005),(.052,-.013),(-.052,-.013)][::-1],.0044,.0014),'d6a040',(x-.008,.3010,zz))
            for k in(-1,0,1): T.add('brass',cord([(x-.008+k*.028+.010*math.sin(t*6+k),.396+t*(.095-.018*abs(k)),zz+.0006) for t in np.linspace(0,1,24)],lambda t:.0030*math.sin(max(t,.04)*PI*.97)**.6+.0004,40,8),'e6b452')
        else: # the bush it comes from, and the moon it is picked by
            for k in(-1,0,1): vine(T,[(x+k*.010,.215),(x+k*.040,.275),(x+k*.082,.330-.012*abs(k)),(x+k*.108,.390-.030*abs(k)+.045*(k==0))],zz,1.35,k or 1,n=7)
            T.add('brass',plate(crescent(.0300,34),.0044,.0014),'e6b452',(x+.062,.498,zz)); [T.add('brass',plate(star(r,5,.45),.0032,.0010),'e6b452',(x+a_,b_,zz)) for a_,b_,r in((-.080,.488,.0105),(-.040,.520,.0070),(.112,.468,.0070))]
    # the step for the jars has a small drawer for each of them
    T.add('wood',block((.852,.020,.186),.9),grain('74492f','a5734a',61),(.115,.9350,-.1640)); T.add('wood_dark',block((.826,.058,.160),.4),grain('4c3026','6d4836',62),(.115,.8960,-.1680)); m=['lilac','clay','slate','leaf']; g=['8a78bd','b0512c','4a6aa8','6f8f35']
    for i in range(4): x=-.17+i*.19; T.add('wood',block((.178,.043,.014),1.2),grain(*W,i+64),(x,.8975,-.0880)); T.add(m[i],plate(disc(.0125,26),.0022,.0007),g[i],(x-.0500,.8975,-.0812)); T.add('brass',loop([(x-.0500+math.cos(t)*.0128,.8975+math.sin(t)*.0128,-.0796) for t in np.arange(20)/20*TAU],.0012,40,7),'d6a040'); knob(T,(x+.012,.8975,-.0815),.0062)
    for s in(-1,1): T.add('wood_dark',lathe([(0,.870),(.013,.870),(.0145,.878),(.0095,.888),(.012,.902),(.0095,.914),(.0145,.922),(0,.925)],30,24),grain(*DK,s+70),(.115+s*.413,0,-.0860))
    # a jar of spoons, glazed, the glaze run down
    J=V(.540,.8700,.020); T.add('clay',lathe([(0,0),(.043,0),(.047,.005),(.052,.030),(.058,.070),(.056,.096),(.049,.110),(.053,.118),(.056,.121),(.052,.124),(.046,.118),(.046,.060),(0,.055)],70,56),lambda p:mix(flatc(p,'a9583a'),flatc(p,'3f7a78'),sm(-.003,.003,(p[:,1]-.8700)-(.052+.012*np.sin(np.arctan2(p[:,0]-.54,p[:,2]-.02)*5)+.007*np.sin(np.arctan2(p[:,0]-.54,p[:,2]-.02)*11+1))))*(.80+.4*noise3(p*50,5))[:,None],J)
    def tool(i,lean,L,kind):
        a=i*1.257+.4; d=unit(V(math.cos(a)*lean,1,math.sin(a)*lean*.8)); p0=J+V(-math.cos(a)*.018,.062,-math.sin(a)*.018); e=p0+d*L; M=stand(d)@rot(0,[40,-20,10,70,-50][i],0)
        if kind=='wood': T.add('wood_light',cord([p0,(p0+e)/2,e],lambda t:.0058-.0012*math.sin(t*PI),16,12),grain(*LT,i+80)); T.add('wood_light',at(ball(.0240,(1,1.45,.30),24,16,lambda q:q-np.outer(sm(.017,0,np.hypot(q[:,0],q[:,1]*.7))*(q[:,2]>0)*.0062,V(0,0,1))),e+d*.022,M),grain(*LT,i+81))
        elif kind=='whisk':
            T.add('wood_light',cord([p0,(p0+e)/2,e],.0062,12,12),grain(*LT,i+82)); [T.add('brass',cord([e+M@V(math.cos(b)*.021*math.sin(t*PI)**.8*1.,t*.080 if t<.5 else .080*t,math.sin(b)*.021*math.sin(t*PI)**.8) for t in np.linspace(0,1,16)],.0012,26,6),'e0ac45') for b in np.arange(7)/7*TAU]; T.add('brass',hoop(.0062,.0020,18),'c08a34',e,M)
        elif kind=='fork':
            T.add('brass',cord([p0,(p0+e)/2,e],lambda t:.0042+.0010*t,16,10),'c08a34'); [T.add('brass',cord([e,e+M@V(k*.010,.012,0),e+M@V(k*.0095,.052,.004)],.0026,16,9),'c08a34') for k in(-1,0,1)]
        else: T.add('copper',cord([p0,(p0+e)/2,e],.0040,12,10),'b8713c'); T.add('copper',at(ball(.0270,(1,.9,.55),24,16,lambda q:q-np.outer(sm(.022,.008,np.hypot(q[:,0],q[:,1]))*(q[:,2]>0)*.0150,V(0,0,1))),e+d*.018,M),'c07a44')
    for i,q in enumerate(((.34,.190,'wood'),(.30,.155,'whisk'),(.36,.205,'wood'),(.32,.175,'fork'),(.30,.185,'ladle'))): tool(i,*q)
    # saucer, board with a loaf of time cut off, and the light to do all this by
    T.add('cream',lathe([(0,.8702),(.042,.8702),(.046,.8712),(.050,.8740),(.076,.8790),(.0885,.8840),(.0900,.8862),(.0870,.8866),(.0720,.8820),(.050,.8775),(.040,.8768),(0,.8768)],60,64,lambda q,g:q*(1+(.018*np.cos(g*10)*sm(.055,.085,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1))),lambda p:mix(flatc(p,'b3a688'),flatc(p,'3f6a76'),np.maximum(sm(.0030,.0015,np.abs(np.hypot(p[:,0]+.42,p[:,2]-.10)-.0815)),sm(.0016,.0008,np.abs(np.hypot(p[:,0]+.42,p[:,2]-.10)-.0700)))*(p[:,1]>.8765))*(.90+.14*noise3(p*40,6))[:,None],(-.42,0,.10))
    M=rot(0,-9,0); o=V(.255,.8705,.125); out=[(x,y) for x,y in boxy(.300,.196,60,7.)]; n=[(x,y) for x,y in boxy(.300,.196,60,7.) if x>-.1499]; T.add('wood_light',at(at(plate(boxy(.300,.196,72,6.).tolist(),.0190,.0050),(0,0,0),(-90,0,0)),o,M),grain(*LT,90)); T.add('wood_light',at(at(plate(boxy(.110,.052,40,3.2).tolist(),.0180,.0050),(-.186,.0004,0),(-90,0,0)),o,M),grain(*LT,91)); T.add('wood_dark',at(lathe([(0,.0186),(.0085,.0186),(.0085,.0194),(0,.0194)],0,22),o+M@V(-.218,0,0),M),'2c1c16'); T.add('wood_dark',at(loop([(x,.0192,y) for x,y in boxy(.264,.160,48,6.)],.0013,180,6),o,M),'6a4630')
    k0=o+V(0,.0205,0); T.add('silver',at(at(plate([(-.066,-.004),(.050,-.004),(.066,.002),(.070,.010),(.040,.0115),(-.066,.012)],.0022,.0008),(0,0,0),(-90,0,0)),k0+M@V(.018,0,.030),M@rot(0,24,0)),'aab0b8'); T.add('wood_dark',at(cord([(-.066,.0014,-.0040),(-.095,.0030,-.0040),(-.128,.0030,-.0010)],lambda t:.0062+.0016*math.sin(t*PI),18,12),k0+M@V(.018,0,.030),M@rot(0,24,0)),grain('3a251e','5a3a2c',93))
    for i in range(15): a=i*2.4; r=.010+.0044*i; T.add('leaf' if i%3 else 'leaf_gold',at(leafy(.0145,.0062,.6,.25,nu=5,nv=6),k0+M@V(-.052+math.cos(a)*r*.62,.0004,-.026+math.sin(a)*r*.42),M@rot(4,a*70,3)),['5f7a3a','7a9a46','b39a4a'][i%3])
    c=V(-.560,.8702,-.140); T.add('brass',lathe([(0,0),(.052,0),(.057,.004),(.060,.010),(.056,.0115),(.050,.0070),(.024,.0060),(.020,.012),(.0215,.026),(.0285,.034),(.0270,.036),(0,.036)],60,48),'cf983a',c); T.add('brass',cord([c+V(-.050,.007,.026),c+V(-.074,.012,.042),c+V(-.084,.028,.046),c+V(-.070,.036,.038),c+V(-.055,.022,.028)],.0036,40,10),'d6a040')
    T.add('wax',lathe([(0,.030),(.0215,.030),(.0220,.060),(.0215,.100),(.0225,.112),(.0205,.1175),(.0150,.1150),(.006,.1120),(0,.1115)],40,36,lambda q,g:q*(1+(.05*np.cos(g*3+1)+.05*np.cos(g*5))[:,None]*V(1,0,1))),'ead9b0',c)
    for a,L in((.6,.050),(2.6,.030),(4.4,.062)): T.add('wax',cord([c+V(math.sin(a)*.0215,.113,math.cos(a)*.0215),c+V(math.sin(a)*.0238,.113-L*.5,math.cos(a)*.0238),c+V(math.sin(a)*.0236,.113-L,math.cos(a)*.0236)],lambda t:.0032+.0020*t*t,16,10),'ead9b0')
    T.add('ink',cord([c+V(0,.110,0),c+V(.0006,.122,0)],.0011,4,6),'1c1410')
    # rail with what hangs there, under the cabinet
    zr=-.262; T.add('brass',cord([(-.505,1.430,zr),(0,1.430,zr),(.505,1.430,zr)],.0066,10,14),'c08a34'); [T.add('brass',ball(.0120,(1,1,1),20,12),'d6a040',(s*.510,1.430,zr)) for s in(-1,1)]; [(T.add('brass',cord([(s*.440,1.430,zr),(s*.440,1.452,zr-.010),(s*.440,1.478,zr-.004)],.0050,16,10),'c08a34')) for s in(-1,1)]
    for i in range(5):
        x=-.36+i*.18; m,h=(('copper','b8713c'),('iron','5a5462'),('copper','b8713c'),('wood_light','a5734a'),('brass','c08a34'))[i]; L=(.205,.190,.160,.215,.180)[i]; z=zr+.004
        T.add('iron' if m!='brass' else 'brass',cord([(x,1.4180,z+.012),(x,1.4350,z+.0135),(x,1.4420,z-.002),(x,1.4320,z-.013),(x,1.4100,z-.004),(x,1.3950,z)],.0024,34,8),'5a5462' if m!='brass' else h); y1=1.398; T.add(m,sweep([(x,y1,z),(x,y1-L*.35,z+.001),(x,y1-L*.72,z+.002)],lambda t:boxy(.0120-.0040*math.sin(t*PI),.0060,14,3.),16,(0,0,1)),h if m!='wood_light' else grain(*LT,95)); e=V(x,y1-L*.72,z+.002)
        if i in(0,2): T.add(m,at(shell([(.001,-.026+0*i),(.018,-.0235),(.031,-.012),(.036,.004),(.0375,.005),(.0345,.0055),(.029,-.009),(.016,-.0195),(.001,-.022)],50,40),e+V(0,-.026,.022),(12,0,0),.86 if i else 1.06),h)
        elif i==1: T.add(m,at(lathe([(0,0),(.040,.0),(.042,.0025),(.039,.0050),(0,.0040)],20,44),e+V(0,-.034,.002),(90,0,0)),h); [T.add('ink',at(lathe([(0,.0052),(.0042,.0052),(.0042,.0046),(0,.0046)],0,12),e+V(math.cos(a)*r,-.034+math.sin(a)*r,.002),(90,0,0)),'141118') for r,k in((0,1),(.014,6),(.0275,11)) for a in np.arange(k)/k*TAU]
        elif i==3: T.add(m,at(ball(.030,(1,1.35,.26),26,18),e+V(0,-.030,0)),grain(*LT,96)); T.add('wood_dark',plate(crescent(.0105,24),.0016,.0005),'4c3026',e+V(0,-.030,.0074))
        else: [T.add('brass',cord([e+V(math.cos(b)*.022*math.sin(t*PI)**.8,-.078*t if t>0 else 0,math.sin(b)*.022*math.sin(t*PI)**.8) for t in np.linspace(0,1,16)],.0012,24,6),'e0ac45') for b in np.arange(8)/8*TAU]
    into(T,'B'); place(K,'Visual/Counter','kitchen_counter')
def cabinet():
    T=Shape('kitchen_cabinet'); T.reach=.09; cz=-.15
    for i in range(6): T.add('wood_dark',block((.1905,.720,.016),.8),grain('3f2821','5e3f30',i+2),((i-2.5)*.1880,1.8800,cz-.1280))
    for s in(-1,1):
        T.add('wood',block((.026,.740,.262),.7),grain(*W,s+9),(s*.5570,1.8800,cz-.004)); 
        for z in(-1,1): T.add('wood_dark',block((.012,.730,.044),1.),grain(*DK,s+z+13),(s*.5740,1.8800,cz-.004+z*.108))
        for y in(1.5450,1.8800,2.2150): T.add('wood_dark',block((.012,.048,.258),1.),grain(*DK,s+17),(s*.5740,y,cz-.004))
        for y,k in((1.7125,0),(2.0475,1)): T.add('brass',at(plate(crescent(.034,32) if k else star(.026,8,.55),.0034,.0011),(s*.5695,y,cz-.004),(0,90*s,0)),'c99538')
    for i,y in enumerate((1.5200,1.8800,2.2400)): T.add('wood',block((1.100,.024,.256),.8),grain(*W,i+21),(0,y,cz-.002))
    # cornice, and a frieze that hangs below
    T.add('wood',block((1.236,.026,.330),1.),grain('74492f','a5734a',25),(0,2.2745,cz+.010)); T.add('wood_dark',sweep([(0,2.236,cz+.004),(0,2.246,cz+.004),(0,2.256,cz+.006),(0,2.264,cz+.008)],lambda t:boxy(1.160+.052*t*t,.284+.030*t*t,64,18.),10,(0,0,1)),grain(*DK,26)); bead(T,[(x*.590,2.2560,cz+.007+z*.1535) for x,z in((-1,-1),(1,-1),(1,1),(-1,1))],.0028)
    T.add('wood_dark',block((1.176,.024,.296),.9),grain(*DK,28),(0,1.5010,cz)); a=[(-.560,0)]+[(x,-.018-.013*math.cos(x/.560*PI*6)) for x in np.linspace(-.560,.560,141)]+[(.560,0)]; T.add('wood_dark',plate(a[::-1],.014,.004),grain(*DK,29),(0,1.4920,cz+.1240))
    for s in(-1,1): T.add('wood_dark',at(plate([(0,0),(.190,0),(.170,-.020),(.110,-.030),(.060,-.056),(.034,-.100),(.020,-.128),(0,-.128)][::-1],.022,.006),(s*.500+.011,1.4910,cz-.130),(0,-90,0)),grain(*DK,s+33))
    # plates that have not been needed yet
    c=lambda i:(lambda p:mix(flatc(p,'e8dcc0'),flatc(p,['4f7f8c','8a4a5a','6f8a5a','b07a3a'][i]),sm(.0045,.0025,np.abs(np.hypot(p[:,0]+.33,p[:,2]-cz)-(.094-.003*i))))*(.88+.16*noise3(p*40,i))[:,None])
    for i in range(4): T.add('cream',lathe([(0,.0),(.052,.0),(.056,.0020),(.078,.0060),(.102-.003*i,.0140),(.104-.003*i,.0162),(.100-.003*i,.0168),(.078,.0105),(.052,.0060),(0,.0056)],44,60),c(i),(-.33+.002*(-1)**i,1.5325+.0118*i,cz+.003*(i%2)))
    # two cups, one with its handle turned to the wall, and one that lost it
    for i,(x,h,h2,r) in enumerate(((-.420,'b0603c','7a3a28',30),(-.270,'5a7f92','34566a',200),(-.130,'8a78a8','5a4a7a',None))):
        o=V(x,1.8925,cz+.022); T.add('clay' if i==0 else 'slate' if i==1 else 'lavender',lathe([(0,0),(.028,0),(.031,.004),(.038,.022),(.043,.050),(.0455,.076),(.0445,.0785),(.0420,.076),(.039,.048),(.030,.016),(0,.012)],56,48),lambda p,h=h,h2=h2,o=o,i=i:mix(flatc(p,h),flatc(p,h2),sm(.030,.022,p[:,1]-o[1]+.004*np.sin(np.arctan2(p[:,0]-o[0],p[:,2]-o[2])*4+i)))*(.84+.3*noise3(p*60,i))[:,None],o)
        if r is not None: q=rot(0,r,0); T.add('clay' if i==0 else 'slate',cord([o+q@V(0,.064,.041),o+q@V(0,.068,.062),o+q@V(0,.050,.072),o+q@V(0,.030,.062),o+q@V(0,.022,.037)],.0052,30,12),h)
    # a jar with a cork, empty, and a bowl of beaten copper
    J=V(.360,1.8925,cz); T.add('bottle_glass',shell([(0,.002),(.050,.002),(.056,.008),(.057,.040),(.056,.105),(.049,.126),(.041,.136),(.041,.146),(.044,.150),(.040,.151),(.037,.146),(.037,.136),(.045,.122),(.052,.104),(.053,.040),(.050,.010),(0,.008)],0,56),None,J); T.add('wood_light',lathe([(0,.128),(.036,.128),(.0385,.152),(.0395,.166),(.036,.170),(0,.171)],24,36),grain(*LT,41),J); T.add('rope',hoop(.0425,.0022,40),None,J+V(0,.1400,0))
    T.add('cream',at(plate(boxy(.050,.034,40,5.).tolist(),.0012,.0004),J+V(0,.066,.0565)),'ddcda2'); T.add('ink',at(plate([(-.014,.004),(.014,.004),(.014,.001),(-.014,.001)],.0006,.0002),J+V(0,.066,.0580)),'4a3a30')
    T.add('copper',shell([(0,.002),(.040,.002),(.046,.004),(.076,.026),(.099,.056),(.103,.061),(.099,.063),(.094,.058),(.070,.030),(.040,.0090),(0,.0080)],70,64),lambda p:flatc(p,'b8713c')*(.62+.62*noise3(p*85,4))[:,None],(.10,1.5325,cz))
    # a cobweb has moved in; and one crumb
    o=V(.5430,2.2270,cz+.030); e=[o+V(math.cos(math.radians(183+i*21.5)),math.sin(math.radians(183+i*21.5)),.10*math.sin(i))*(.165-.012*(i%2)) for i in range(5)]
    for p in e: T.add('cobweb',cord([o,(o+p)/2+V(0,-.003,0),p],.0008,10,6))
    for r in(.28,.45,.62,.80):
        for a_,b_ in zip(e,e[1:]): T.add('cobweb',cord([o+(a_-o)*r,o+((a_+b_)/2-o)*r*.93,o+(b_-o)*r],.0006,8,5))
    T.add('amber',ball(.0065,(1.3,.8,1),12,8,lambda q:q*(1+.25*noise3(q*300,3)[:,None])),'c98a45',(.24,1.5385,cz+.06))
    into(T,'B'); place(K,'Visual/Cabinet','kitchen_cabinet')
def doors():
    for s,n in((-1,'Left'),(1,'Right')):
        T=Shape('kitchen_door_'+n.lower(),group='kitchendoors'); T.reach=.07; w=.5715; x=-s*w/2; zz=framed(T,x,0,.0005,w-.003,.706,s*4+7,.058,st=.062,d=.027,m='wood',c=W,pm='wood_dark',pc=('5c3b2b','825640'))
        # half the phases of the moon on each, over a branch in flower
        ph=((-.150,'c',.0200),(-.052,'h',.0245),(.052,'g',.0285)) 
        for k,(dx,q,r) in enumerate(ph):
            X=x-s*dx*1.0; Y=.150+.026*(1-(dx/.16)**2)-.012
            if q=='c': T.add('brass',plate(crescent(r,32),.0044,.0014),'d6a040',(X,Y,zz),(0,0,180 if s<0 else 0))
            elif q=='h': T.add('brass',plate([(math.cos(t)*r*(1 if s<0 else -1),math.sin(t)*r) for t in (np.linspace(-PI/2,PI/2,24) if s<0 else np.linspace(PI/2,-PI/2,24))],.0044,.0014),'dba844',(X-(r*.4 if s<0 else -r*.4),Y,zz))
            else: T.add('brass',plate(disc(r,40),.0044,.0014),'e6b452',(X,Y,zz)); T.add('brass',loop([(X+math.cos(t)*(r+.008),Y+math.sin(t)*(r+.008),zz+.0006) for t in np.arange(30)/30*TAU],.0013,80,7),'c08a34')
        T.add('brass',plate(star(.0110,5,.45),.0034,.0010),'d6a040',(x+s*.115,.150,zz))
        m=lambda P:[(x+a_*(1 if s<0 else -1),b_) for a_,b_ in P]
        vine(T,m([(-.155,-.262),(-.140,-.170),(-.070,-.120),(-.010,-.060),(-.020,.010),(.010,.062)]),zz,1.7,-s,n=11,r=.0026); vine(T,m([(-.120,-.150),(-.030,-.190),(.050,-.170),(.110,-.110),(.140,-.030)]),zz,1.5,-s,n=8,r=.0022)
        knob(T,(-s*(w-.034),-.100,.0265),.0130); [T.add('brass',lathe([(0,-.022),(.0070,-.022),(.0084,-.016),(.0068,-.012),(.0068,.012),(.0084,.016),(.0070,.022),(0,.022)],0,20),'c08a34',(-s*.0060,y,.0270)) for y in(-.250,.250)]
        place(K,'Visual/%sHinge/%sDoor/Panel'%(n,n),'kitchen_door_'+n.lower())
run('kitchen',stove,counter,cabinet,doors)
