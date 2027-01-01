# The wardrobe: a case with cornice, turned feet, leaves beside its crest, clothes on a rail, and two doors with one view of
# the valley between them, carved in layers and painted: night on the left door, day on the right.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
class Hero(Shape):
    # wood gets its grain by itself
    def put(s,m,p,pos=(0,0,0),r=None,k=1.0,tint=None):
        if tint is None and m in GRAIN: a,b=GRAIN[m]; f=by(m,grain(a,b,len(s.parts.get(m,[]))%9)); tint=lambda q:f(q)
        return Shape.put(s,m,p,pos,r,k,tint)
GRAIN=dict(wood=('94603c','5c3822'),wood_dark=('6a4028','3c2418'),wood_light=('b98450','80522e'))
def quilt(T,mat,x0,x1,y0,y1,z,out,nx,ny,deep=.010):
    # padded cloth with a button in every dimple; out is +1 or -1 along Z
    def f(u,v): a=u*nx; b=v*ny; p=min(abs(math.sin((a+b)*math.pi)),1)*min(abs(math.sin((a-b)*math.pi)),1); return V(x0+(x1-x0)*u,y0+(y1-y0)*v,z+out*deep*(p**.45))
    T.put(mat,sheet(nx*8,ny*8,f,(0,0,out)),tint=lambda p:.72+.45*np.clip((p[:,2]-z)*out/deep,0,1))
    for i in range(nx*2+1):
        for j in range(ny*2+1):
            if (i+j)%2==0 and 0<i<nx*2 and 0<j<ny*2: T.put('brass',ball(.0042,(1,1,.6),12,8),f(i/2/nx,j/2/ny)+V(0,0,out*.001))
def loop(P,r):
    # a frame with corners: one rod per side
    for a,b in zip(P,P[1:]+P[:1]): yield rope([V(*a),V(*b)],r)
def case():
    T=Hero('wardrobe_case',group='wardrobe'); W='wood_dark'
    for x in(-.31,.31):
        for z in(-.18,.17): T.put(W,lathe([(0,0),(.020,.001),(.034,.010),(.040,.027),(.036,.044),(.024,.054),(.030,.064),(.030,.075),(0,.075)],24,28),(x,0,z)); T.put('brass',hoop(.0255,.0032,28),(x,.055,z))
    T.put('wood',block((.776,.052,.500),1.4),(0,.094,-.012)); T.put(W,block((.752,.022,.478),1.4),(0,.128,-.014))
    for s in(-1,1):
        # framed sides, turned corner posts
        T.put(W,block((.022,1.62,.432),.8),(s*.349,.94,-.024))
        for z,w in((-.215,.044),(.180,.044)): T.put(W,block((.016,1.60,w),1.2),(s*.366,.94,z))
        for y,h in((.175,.07),(.70,.055),(1.700,.07)): T.put(W,block((.0145,h,.40),1.2),(s*.3655,y,-.018))
        T.put('wood_light',block((.010,.44,.345),.6),(s*.3615,.44,-.018),tint=(.80,.70,.66)); T.put('wood_light',block((.010,.92,.345),.6),(s*.3615,1.20,-.018),tint=(.80,.70,.66))
        P=[(0,.140),(.0165,.140),(.0170,.165),(.0115,.180),(.0110,.215),(.0145,.24),(.0145,.60),(.0110,.63),(.0165,.66),(.0165,.68),(.0110,.71),(.0140,.74),(.0140,1.60),(.0110,1.63),(.0170,1.66),(.0175,1.715),(0,1.715)]
        def twist(q,g): y=q[:,1]; k=.10*np.cos(3*g-y*26)*((sm(.25,.29,y)*(1-sm(.56,.60,y)))+(sm(.75,.79,y)*(1-sm(1.55,1.59,y)))); return np.stack([q[:,0]*(1+k),y,q[:,2]*(1+k)],1)
        rows=[]; 
        for a,b in zip(P[:-1],P[1:]): n=max(1,int(abs(b[1]-a[1])/.012)); rows+=[(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n) for i in range(n)]
        T.put('wood',lathe(rows+[P[-1]],0,22,twist),(s*.3745,0,.196))
        for y in(.178,.67,1.645): T.put('brass',hoop(.0140,.0030,24),(s*.3745,y,.196))
    for i in range(6): T.put('wood',block((.112,1.62,.014),.8),(-.285+i*.114,.94,-.232),tint=.8+.08*(i%3))
    quilt(T,'plum',-.336,.336,.142,1.585,-.216,1,4,8,.012)
    T.put(W,block((.680,.020,.20),1.2),(0,1.598,-.118))
    # frieze with stars, cornice, a small crest. The cat needs the top flat
    T.put(W,block((.744,.066,.024),1.0),(0,1.758,.212)); T.put(W,block((.72,.03,.42),.8),(0,1.755,-.02))
    for i in range(9): x=(i-4)*.078; T.put('brass',plate(star(.012 if i%2==0 else .007,5 if i%2==0 else 4,.42),.0025,.0006),(x,1.758,.2235))
    T.put('wood',block((.792,.022,.512),1.6),(0,1.797,-.004)); T.put(W,block((.822,.020,.538),1.6),(0,1.817,0)); T.put('wood',block((.806,.026,.524),1.6),(0,1.842,0))
    a=.19; xy=[(-a,0)]+[(-a*math.cos(t*math.pi),.016+.040*math.sin(t*math.pi)**.8+.006*math.cos(t*math.pi*8)) for t in np.linspace(0,1,40)]+[(a,0)]; T.put(W,plate(xy,.020,.004),(0,1.852,.232))
    T.put('brass',plate(crescent(.019),.004,.001),(0,1.882,.252),(0,0,-90)); 
    for s in(-1,1): T.put('brass',plate(star(.009,5,.42),.003,.0007),(s*.055,1.874,.252)); T.put('brass',plate(star(.006,4,.4),.003,.0007),(s*.092,1.868,.252))
    # a wave along the cornice
    T.put('wood_light',sweep([(x,1.7972+.0052*math.sin(x*78),.2535) for x in np.linspace(-.388,.388,200)],lambda t:circ(.0036,8),0))
    for s in(-1,1):
        # leaves and a moonflower on either side of the crest
        for i,(x,l,g) in enumerate(((.215,.060,66),(.245,.055,98),(.275,.046,74),(.190,.040,110))): T.add('leaf',at(at(leafy(l,l*.52,.5,.22,.03,6,10),(0,0,0),rot(90)@rot(0,0,0)),(s*x,1.866+.006*(i%2),.250),rot(0,0,-s*g)@rot(0,180,0)),veins('7f9a4c','c0c878',l*.52,l,5,i+3))
        for i in range(5): T.add('cream',at(at(leafy(.021,.015,-.5,.1,.0,4,7),(0,0,0),rot(-62)),(s*.212,1.878,.262),rot(0,0,i*72)),'f2e6cc')
        T.add('amber',ball(.0048,(1,1,.8),12,8),'e6b04a',(s*.212,1.878,.266))
        # a star and a moon let into the sides
        T.put('wood_light',plate(star(.090,8,.42) if s>0 else crescent(.090,40,.80,.42),.0060,.0022),(s*.3665,1.24,-.018),(0,s*90,0))
    place('props/wardrobe','Visual/Case','wardrobe_case')
def clothes():
    # what else there is: on a brass rail, and on the shelf above
    T=Hero('wardrobe_clothes',group='wardrobe'); T.put('brass',rope([(-.336,1.515,-.135),(.336,1.515,-.135)],.0075)); 
    for s in(-1,1): T.put('brass',lathe([(0,0),(.018,.001),(.018,.007),(.010,.010),(0,.010)],12,20),(s*.336,1.515,-.135),(0,0,s*90))
    C=['pine','plum','slate','red_cap','lavender','sage','amber','plum_dark','leather']; rng=np.random.default_rng(3)
    for i,m in enumerate(C):
        x=(i-4)*.074; low=.60+.22*rng.uniform(0,1)*(1 if i%3 else .4); sd=i*1.7; g0=rng.uniform(0,6)
        def fold(q,g,sd=sd,low=low): y=q[:,1]; h=np.clip((1.47-y)/(1.47-low),0,1); k=1+(.10+.16*h)*np.sin(7*g+sd+2.0*np.sin(y*5+sd))+.05*np.sin(13*g+sd*3); return np.stack([q[:,0]*k*.50+.006*math.sin(sd)*h,y+.012*np.sin(3*g+sd)*sm(.9,1,h),q[:,2]*k],1)
        T.put(m,lathe([(0,1.478),(.012,1.476),(.036,1.462),(.054,1.440),(.056,1.38),(.052,1.25),(.054,1.05),(.062,low+.05),(.064,low),(.058,low+.004),(0,low+.03)],44,40,fold),(x,0,-.135),tint=lambda p,low=low:1.08-.25*sm(low+.25,low,p[:,1])); T.put('brass',rope([(x,1.470,-.135),(x,1.500,-.135),(x+.001,1.524,-.129),(x,1.528,-.137),(x,1.518,-.145)],.0022,12))
        if i%2==0: T.put('amber',lathe([(.030,0),(.034,.004),(.034,.012),(.030,.016)],0,28,lambda q,g:q*V(1.02,1,1.75)),(x,low+.040,-.135))
    for i,(m,x) in enumerate((('red_cap',-.255),('cream',-.195),('pine',-.225))): T.put(m,lathe([(0,-.085),(.018,-.085),(.028,-.078),(.030,0),(.028,.078),(.018,.085),(0,.085)],24,24,lambda q,g:q*(1+.05*np.sin(q[:,1:2]*70+g[:,None]*2)*V(1,0,1))),(x,1.637 if i<2 else 1.684,-.12),(90,0,0))
    # a round hat box, and a hat nobody admits to
    T.put('lavender',lathe([(0,0),(.074,0),(.076,.004),(.076,.060),(0,.060)],0,40),(.02,1.609,-.125)); T.put('plum',lathe([(0,.080),(.074,.080),(.080,.076),(.080,.056),(.0765,.056)],0,40),(.02,1.609,-.125)); T.put('amber',hoop(.0775,.0035,40,1.4),(.02,1.640,-.125))
    T.put('leaf',lathe([(0,.074),(.020,.072),(.036,.060),(.044,.020),(.048,.010),(.080,.004),(.083,0),(.045,.002),(0,.002)],30,36,lambda q,g:q+V(0,1,0)*(.008*np.sin(g*2)*sm(.05,.08,np.hypot(q[:,0],q[:,2])))[:,None]),(.235,1.609,-.125)); T.put('amber',hoop(.0462,.0040,36,1.5),(.235,1.623,-.125))
    place('props/wardrobe','Visual/Others','wardrobe_clothes')
LAND=dict(night=dict(sky=('20285c','6a5298'),hills=('4a5490','38487c','2f5266','2a4a48','263e36'),river='8fb6d8'),day=dict(sky=('7fb2cc','f7c48a'),hills=('a4a4c4','8aa4a0','84a870','6c9650','557e3e'),river='c8e8e4'))
def height(k,X):
    # the same five ridges on both doors: X is the distance from the middle, negative on the left door
    return (.235+.090*abs(math.sin(X*13+.7))**1.3+.030*math.sin(X*41),.170+.045*math.sin(X*11+2)+.016*math.sin(X*29),.095+.040*math.sin(X*9+.4)+.008*math.sin(X*33),.015+.040*math.sin(X*8+3.6),-.085+.026*math.sin(X*10+1.2))[k]
def door(s,name,node):
    # the leaf in the space of its hinge. s=1, the left one, reaches to +X; the other is its mirror image
    T=Hero(name,(-.352*s,.93,.238),group=name); M=V(s,1,1); W='wood'; T.reach=.03
    def turn(q): q.v=q.v*M; q.n=q.n*M; q.axis=np.asarray(q.axis,float)*M; q.f=q.f if s>0 else q.f[:,::-1]; return q
    def put(m,p,pos=(0,0,0),r=None,k=1.0,tint=None): return turn(T.put(m,p,pos,r,k,tint))
    def add(m,p,h,pos=(0,0,0),r=None): return turn(T.add(m,p,h,pos,r))
    w=.3508; zc=.013; d=.030; P_='painted_matte'; L=LAND['night' if s>0 else 'day']; X=lambda x:(x-w)*s
    for x in(.0245,w-.0225): put(W,block((.045,1.596,d),1.2),(x,0,zc))
    for y,h in((-.752,.092),(-.215,.060),(.764,.068)): put(W,block((w-.075,h,d*.94),1.2),(w/2+.001,y,zc))
    x0,x1=.047,w-.045; xm=(x0+x1)/2; a=(x1-x0)/2; put(W,plate([(-a,0),(-a,-.095)]+[(-a+2*a*t,-.095+.075*math.sin(t*math.pi)**.75) for t in np.linspace(.03,.97,22)]+[(a,-.095),(a,0)],d*.80,.003),(xm,.733,.0015))
    # paint, a little uneven. Nothing stronger: the thinning smears patches into large stains
    def worn(c,seed=0): return full(lambda p:c(p)*(.94+.12*noise3(p*V(14,14,14),seed))[:,None])
    low,top=-.186,.712
    add(P_,sheet(22,60,lambda u,v:(x0-.006+(x1-x0+.012)*u,low+(top-low)*v,.0125),(0,0,1)),worn(lambda p:mix(flatc(p,L['sky'][1]),flatc(p,L['sky'][0]),sm(.22,.62,p[:,1])),1)); put(W,block((x1-x0+.012,.935,.010),.5),(xm,.272,.0062))
    for k in range(5):
        z=.0135+.0022*k; n=52
        def f(u,v,k=k,z=z): x=x0-.005+(x1-x0+.010)*u; h=height(k,X(x)); return (x,low+(h-low)*v,z+.0036*(1-v**10)**.5+.0010*math.sin(x*60+v*9+k))
        c=L['hills'][k]; add(P_,sheet(n,24,f,(0,0,1)),worn(lambda p,c=c,k=k:flatc(p,c)*(.80+.34*sm(-.10,0.,p[:,1]-np.array([height(k,X(abs(x))) for x in p[:,0]])))[:,None],k+3))
        if k==0: add(P_,sheet(n,4,lambda u,v:(lambda x:(x,height(0,X(x))-.030*v*(.6+.4*math.sin(x*90)),.0176+.0010*(1-v)))(x0-.005+(x1-x0+.010)*u),(0,0,1)),worn(lambda p:flatc(p,'dfe4f6' if s>0 else 'fdf2e4'),9))
    # a river from the hills to the foot of the picture, passing below the middle of the doors
    def river(u,v): y=.045-.225*v; c=(-.155 if s>0 else .060)+(.050 if s>0 else .020)*math.sin(v*6.5)+(.090 if s>0 else .065)*v; x=w+(c+(u-.5)*(.006+.040*v**1.6))*s; return (min(max(x,x0-.004),x1+.004),y,.0272+.0006*math.sin(v*40))
    add(P_,sheet(4,40,river,(0,0,1)),worn(lambda p:flatc(p,L['river'])*(.85+.25*np.sin(p[:,1]*260))[:,None],12))
    hill=lambda k,x:height(k,X(x))
    def fir(x,k,h,c,j): y=hill(k,x)-.008; [add(P_,plate([(x-h*.26*(1-.24*i),y+h*.24*i),(x+h*.26*(1-.24*i),y+h*.24*i),(x,y+h*(.46+.27*i))],.0030,.0011),worn(lambda p,i=i:flatc(p,c)*(.8+.15*i),j),(0,0,.0165+.0022*k+.0008*i)) for i in range(3)]
    dark=s>0
    for j,(x,k,h) in enumerate(((.068,2,.052),(.092,2,.062),(.118,2,.046),(.285,2,.050),(.060,3,.070),(.088,3,.058),(.268,3,.060),(.292,3,.074)) if dark else ((.070,2,.050),(.284,2,.048),(.296,3,.062),(.064,3,.060),(.090,3,.072))): fir(x,k,h,('2c4a54' if k==2 else '24403c') if dark else ('5f8a5c' if k==2 else '4a7a40'),j)
    if dark:
        # the tower itself, awake as ever, under a moon and every star there was paint for
        o=V(.205,hill(3,.205)-.012,.0232); add(P_,plate([(-.0215,0),(-.0165,.120),(.0165,.120),(.0215,0)],.0070,.0026),worn(lambda p:mix(flatc(p,'9a94b4'),flatc(p,'6c6a90'),sm(.4,.6,noise3(p*V(90,140,90),2))),14),tuple(o)); add(P_,plate([(-.0270,.116),(-.0120,.160),(-.0030,.212),(.0045,.220),(.0120,.162),(.0270,.116)],.0084,.0030),worn(lambda p:flatc(p,'7c4a90'),15),tuple(o))
        for x,y in((0,.084),(-.005,.040)): add('painted_glow',(lambda q:(setattr(q,'extra',np.full(len(q.v),.45)),q)[1])(plate([(-.0042,-.007),(-.0042,.003),(0,.0085),(.0042,.003),(.0042,-.007)],.0016,.0005)),full(lambda p:flatc(p,'ffc860')),tuple(o+V(x,y,.0068)))
        put('brass',plate(crescent(.046,44,.80,.42),.0070,.0026),(.128,.560,.0130),(0,0,-20)); g=np.random.default_rng(8)
        for i in range(34):
            x,y=g.uniform(x0+.014,x1-.014),g.uniform(.345,.665); r=(.0085,.0052,.0040,.0062)[i%4]
            if math.hypot(x-.128,y-.560)>.066 and not(abs(x-.205)<.035 and y<.30): put('brass',plate(star(r*1.15,5 if i%2 else 4,.42),.0026,.0008),(x,y,.0142),(0,0,g.uniform(0,70)))
    else:
        c=V(.150,.545,.0130); put('brass',turnz(lathe([(0,.0090),(.016,.0082),(.0290,.0058),(.0335,.0020),(.034,0)],30,44)),tuple(c))
        for i in range(20): t=i*TAU/20; l=(.074,.057)[i%2]; co,si=math.cos(t),math.sin(t); put('brass' if i%2==0 else 'amber',sweep([tuple(c+V(co*(.0375+(l-.0375)*q)-si*.0034*math.sin(q*6)*(i%2==0),si*(.0375+(l-.0375)*q)+co*.0034*math.sin(q*6)*(i%2==0),.0014)) for q in np.linspace(0,1,9)],lambda q:boxy(max(.0007,.0092*(1-q)),.0046,10,3.),0,(0,0,1)))
        for x,y,k in((.262,.470,1.),(.085,.425,.8),(.245,.630,.7)): add(P_,plate([(x+(q[0])*k,y+q[1]*k) for q in [(-.036,0),(-.034,.010),(-.022,.013),(-.016,.022),(0,.025),(.012,.019),(.024,.016),(.034,.008),(.036,0)]],.0044,.0020),worn(lambda p:flatc(p,'fdeedd'),16),(0,0,.0128))
        # two houses by the river, one tree nobody has cut, three birds
        for i,(x,wd,h,roof) in enumerate(((.168,.030,.024,'b8573c'),(.212,.025,.021,'a86a3c'))):
            o=V(x,hill(3,x)-.012,.0232); add(P_,plate([(-wd/2,0),(-wd/2,h),(wd/2,h),(wd/2,0)],.0062,.0016),worn(lambda p:flatc(p,'f0dcb8'),17+i),tuple(o)); add(P_,plate([(-wd*.66,h-.002),(-wd*.30,h+.020),(wd*.30,h+.020),(wd*.66,h-.002)],.0080,.0024),worn(lambda p,roof=roof:flatc(p,roof),19+i),tuple(o)); add(P_,plate([(-.0035,0),(-.0035,.011),(.0035,.011),(.0035,0)],.0016,.0005),worn(lambda p:flatc(p,'6a4630'),21),tuple(o+V(.002,0,.0060)))
        o=V(.118,hill(3,.118)-.010,.0232); add(P_,rope([tuple(o),tuple(o+V(.001,.030,.001))],.0040),worn(lambda p:flatc(p,'7a5236'),3)); [add(P_,ball(r,(1,.9,.28),18,12),worn(lambda p,q=q:flatc(p,q),5),tuple(o+V(x,y,.002))) for x,y,r,q in((-.012,.040,.016,'6f9a44'),(.013,.042,.016,'628c3e'),(0,.056,.017,'84ae52'))]
        for x,y in((.215,.385),(.236,.400),(.200,.408)): add('ink',cord([(x-.008,y+.003,.0145),(x-.004,y+.005,.0147),(x,y,.0147),(x+.004,y+.005,.0147),(x+.008,y+.003,.0145)],.0010,12,6),'3a3048')
    # carved rope around the view, a line of brass inside it
    way=[(x0+.002,-.184,.0200),(x0+.002,.10,.0200),(x0+.002,.40,.0200),(x0+.002,.636,.0200)]+[(x0+.002+(x1-x0-.004)*t,.636+.075*math.sin(t*math.pi)**.75,.0200) for t in np.linspace(.03,.97,20)]+[(x1-.002,.636,.0200),(x1-.002,.40,.0200),(x1-.002,.10,.0200),(x1-.002,-.184,.0200)]
    for q in laid(way,.0110,.034,True): put('wood_light',q)
    # below: a hollow with ferns and toadstools, as in the forest
    lo,hi=-.704,-.246; add(P_,sheet(20,30,lambda u,v:(x0-.006+(x1-x0+.012)*u,lo+(hi-lo)*v,.0110-.0030*math.sin(u*PI)*math.sin(v*PI)),(0,0,1)),worn(lambda p:mix(flatc(p,'2e4438'),flatc(p,'4a3450') if dark else flatc(p,'7a8a58'),sm(-.60,-.28,p[:,1])),22)); put(W,block((x1-x0+.012,.475,.006),.5),(xm,-.478,.0040))
    for q in laid([(x0+.002,lo+.002,.0195),(x0+.002,-.50,.0195),(x0+.002,hi-.002,.0195),(xm,hi-.002,.0195),(x1-.002,hi-.002,.0195),(x1-.002,-.50,.0195),(x1-.002,lo+.002,.0195),(xm,lo+.002,.0195)],.0110,.034,True): put('wood_light',q)
    add(P_,sheet(30,8,lambda u,v:(x0+(x1-x0)*u,lo+.004+(.052+.014*math.sin(u*8+s)+.006*math.sin(u*23))*v,.0130+.0100*(1-v**4)**.5),(0,0,1)),worn(lambda p:mix(flatc(p,'5f7a40'),flatc(p,'38502e'),sm(.4,.7,noise3(p*50,2))),24))
    for i,(x,h,b) in enumerate(((.082,.215,14),(.100,.170,-12),(.262,.190,-16),(.285,.235,8),(.238,.120,-26))):
        # ferns, leaflet by leaflet
        W_=[V(x+math.sin(math.radians(b))*h*t*t,lo+.040+h*t,.0165+.0060*math.sin(t*PI)) for t in np.linspace(0,1,16)]; hue=('4f7a50','6a945a')[i%2]; add('leaf',cord([tuple(q) for q in W_],lambda t:.0024*(1-.7*t),16,7),hue)
        for j in range(3,16):
            for e in(-1,1): l=.034*math.sin(PI*min(1,(j-1)/15.5))**.7+.004; add('leaf',at(at(leafy(l,l*.32,.4,.2,0,4,6),(0,0,0),rot(90)@rot(0,0,0)),tuple(W_[j]),rot(0,0,180-e*58-b*.6)),hue)
    for x,y,k in((xm-.022,-.668,1.35),(xm+.048,-.672,.90),(xm-.070,-.670,.66)):
        add('cream',lathe([(0,0),(.018,.002),(.014,.03),(.011,.07),(.012,.10),(0,.10)],22,24),'efe2c6',(x,y,.0190)).v[:]; q=T.parts['cream'][-1]; q.v=(q.v-V(x*s,y,.0190))*V(k,k,k*.42)+V(x*s,y,.0190)
        q=add('red_cap',lathe([(0,.150),(.020,.147),(.044,.128),(.056,.100),(.054,.090),(.030,.092),(0,.094)],26,36),paint_('red_cap','cc4438',.3,40,2,'9a2c30'),(x,y,.0190)); q.v=(q.v-V(x*s,y,.0190))*V(k,k,k*.34)+V(x*s,y,.0190)
        for a_,b_,r in((-.022,.118,.0065),(.010,.130,.0075),(.034,.106,.0055),(-.040,.101,.0045),(-.004,.104,.0050)): add('cream',ball(r*k,(1,1,.45),12,8),'f6ecd8',(x+a_*k,y+b_*k,.0190+.0185*k*(1-(a_/.06)**2)))
    # round things lie flat on the wood: behind it is the padding of the inside
    for m in('red_cap','cream','leaf',P_):
        for q in T.parts.get(m,[]): q.v[:,2]=np.maximum(q.v[:,2],.0045)
    # pulls: a moon and a sun to take hold of, each on a plate; hinges like leaves
    o=V(w-.0225,-.045,.027); put('brass',plate([(math.cos(t)*.0155,math.sin(t)*.044) for t in np.linspace(0,TAU,34)[:-1]],.0035,.0012),tuple(o)); put('brass',cord([(o[0],o[1],.030),(o[0],o[1],.044)],.0052,4,12))
    if dark: put('brass',plate(crescent(.0200,34,.80,.42),.0080,.0032),(o[0]-.003,o[1],.0420),(0,0,180))
    else: put('brass',turnz(lathe([(0,.0100),(.0075,.0088),(.0120,.0050),(.0125,0),(0,0)],24,30)),(o[0],o[1],.0420)); [put('brass',plate([(-.0030,.0125),(0,.0205),(.0030,.0125)],.0050,.0014),(o[0],o[1],.0430),(0,0,i*36)) for i in range(10)]
    for y in(-.60,0,.60): put('brass',at(leafy(.052,.024,.0,.10,0,6,10),(.004,y,.0292),rot(0,90)@rot(0,0,90)))
    for y in(-.60,0,.60): put('brass',rope([(-.0035,y-.030,.0300),(-.0035,y+.030,.0300)],.0058)); put('brass',ball(.0075,seg=14,rings=8),(-.0035,y+.034,.0300)); put('brass',ball(.0075,seg=14,rings=8),(-.0035,y-.034,.0300)); put('brass',block((.040,.030,.003),1),(.0200,y,.0290))
    # inside: padding, well clear of the wood, and a cord with a scarf
    qx0,qx1=.034,w-.034
    H=Hero(name+'_tmp',group=name); quilt(H,'plum',qx0,qx1,-.735,.735,-.0035,-1,2,8,.009); Hero.all.remove(H)
    for m,ps in H.parts.items():
        for q in ps: q.v=q.v*M; q.n=q.n*M; q.f=q.f if s>0 else q.f[:,::-1]; T.parts.setdefault(m,[]).append(q)
    [put('brass',q) for q in loop([(qx0-.003,-.738,-.0040),(qx0-.003,.738,-.0040),(qx1+.003,.738,-.0040),(qx1+.003,-.738,-.0040)],.0036)]
    place('props/wardrobe',node,name)
case(); clothes(); door(1,'wardrobe_door_l','Visual/LeftDoor/Leaf'); door(-1,'wardrobe_door_r','Visual/RightDoor/Leaf'); finish('wardrobe')
