# What hangs on the wall of cloth, paper and boards, and the mat below the arch: star chart, the sign about the toad,
# the ring poster, doormat, cobwebs. What is written on them are Label3Ds of room/furnishings.tscn: notice and poster are
# made in the space of their text, so nothing but the text may stand further out than z 0 where it is written.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
S_='room/furnishings'; WALL=5.35
def all_(h,k=1.): return full(lambda p:flatc(p,h)*k)
def hung(yaw,o,roll=0.): R=rot(0,yaw)@rot(0,0,roll); return tuple(R.reshape(-1))+tuple(o)
def plank(w,h,d,seed,y=0.,z=0.,lean=0.,n=70):
    # a board along X with edges as the axe left them; its front at z
    def sec(t): e=min(t,1-t)*w; k=min(1,math.sqrt(max(1-(1-min(e/.007,1))**2,0))*.25+.75); top=1+.030*math.sin(t*7+seed)+.022*math.sin(t*17+seed*2); low=1+.030*math.sin(t*6+seed*3)+.020*math.sin(t*19+seed); q=boxy(h,d*(k*.3+.7),64,9.); return q*np.where(q[:,:1]>0,low,top)*V(k*.06+.94,1)
    return sweep([(x,y+lean*x,z-d/2) for x in np.linspace(-w/2,w/2,n)],sec,0,(0,0,1))
def nail(T,x,y,z,r=.008,h='c8943a',m='brass'): T.add(m,ball(r,(1,1,.55),18,10),h,(x,y,z))
def flat(P,w,h=.0012,n=0,closed=False):
    # a drawn line: P are x,y pairs
    P=[(a,b,0) for a,b in P]; f=lambda t:boxy(w(t) if callable(w) else w,h,6,2.); return sweep(P,f,n,(0,0,1),not closed,closed)
ring_=lambda r,x=0,y=0,n=90,k=1.:[(x+math.cos(a)*r,y+math.sin(a)*r*k) for a in np.arange(n)*TAU/n]
def chart():
    T=Shape('star_chart'); T.reach=.02; W_,H_=1.02,.745; R=.292
    bend=lambda q:(setattr(q,'v',q.v+np.stack([0*q.v[:,0],0*q.v[:,0],q.v[:,0]**2/(2*WALL)+.0035*np.sin(q.v[:,0]*11+1)*sm(.35,-.35,q.v[:,1])],1)),q)[1]
    def put(h,q,x=0,y=0,z=0,r=None,m='painted_paper',k=1.): return T.add(m,bend(at(q,(x,y,z-.007),r)),all_(h,k) if m.startswith('painted') else h)
    def sky(p):
        q=p*V(1,1,0); far=np.hypot(p[:,0],p[:,1]); c=mix(flatc(p,'2b3180'),flatc(p,'1a1e54'),sm(.10,.62,far)); cloud=sm(.45,.85,noise3(q*6+V(3,0,0),4))*np.exp(-((p[:,1]-.45*p[:,0]-.01)/.13)**2)
        c=mix(c,flatc(p,'5c4c98'),.75*cloud); worn=sm(.55,.8,noise3(q*16,8)); edge=sm(.46,.50,np.abs(p[:,0]))+sm(.335,.365,np.abs(p[:,1])); return full(lambda _:c*(.86+.24*noise3(q*70,2)+.18*worn)[:,None]*(1+.9*np.clip(edge,0,1)*worn)[:,None])(p)
    T.add('painted_paper',bend(sheet(110,84,lambda u,v:((u-.5)*W_,(v-.5)*H_,-.0085+.0008*math.sin(v*9+u*4)),(0,0,1))),sky)
    gold='e6bd62'; pale='f2e6c4'
    # a border of two lines with a wave between
    for d,w in((.020,.0032),(.052,.0016)): a,b=W_/2-d,H_/2-d+.004; put(gold,flat(dense([(-a,-b),(a,-b),(a,b),(-a,b)],.02),w,.0012,0,True),z=.0008)
    for s in(-1,1):
        put(pale,flat([(x,s*(H_/2-.032)+.0055*math.sin(x*62)) for x in np.linspace(-.46,.46,230)],.0016),z=.0006); put(pale,flat([(s*(W_/2-.036)+.0055*math.sin(y*62),y) for y in np.linspace(-.325,.325,170)],.0016),z=.0006)
    # the wheel of the sky: degrees, hours, a tilted path of the sun
    for r,w in((R,.0038),(R-.020,.0014),(R-.088,.0012),(.100,.0012)): put(gold,flat(ring_(r,n=140),w,.0014,0,True),z=.0008)
    for i in range(72): a=i*TAU/72; l=.018 if i%6==0 else .009; put(gold,flat([(math.cos(a)*(R-l),math.sin(a)*(R-l)),(math.cos(a)*(R-.001),math.sin(a)*(R-.001))],.0020 if i%6==0 else .0012),z=.0007)
    for i in range(6): a=i*TAU/12+.2; u=V(math.cos(a),math.sin(a)); put(gold,flat([tuple(u*t) for t in np.linspace(-(R-.021),-.034,8)],.0009),z=.0004); put(gold,flat([tuple(u*t) for t in np.linspace(.034,R-.021,8)],.0009),z=.0004)
    put('e88a5a',flat(ring_(.196,.045,.036,120),.0022,.0014,0,True),z=.0010)
    for i in range(12): a=i*TAU/12+.1; put('e88a5a',plate(disc(.0042,14),.0016,.0005),.045+math.cos(a)*.196,.036+math.sin(a)*.196,.0008)
    # the pole star in its middle, and figures nobody has confirmed: a kettle, a snail, a boot, a fish, a hat
    put(pale,plate(star(.027,8,.36),.0026,.0009),z=.0008); put(gold,plate(star(.013,8,.55),.0018,.0006),z=.0032)
    FIG=[((-.155,.135),.105,[(-.5,-.2),(-.35,.35),(.3,.35),(.42,-.2),(-.5,-.2),None,(.42,.1),(.75,.45),None,(-.35,.35),(-.1,.68),(.15,.66),(.3,.35)]),((.165,.150),.095,[(-.7,-.35),(.55,-.35),(.72,.05),(.60,.34),None,(.55,-.35),(-.1,-.1),(-.35,.28),(-.05,.55),(.25,.32),(.08,.08)]),((-.165,-.130),.100,[(-.3,.7),(.12,.7),(.14,-.05),(.62,-.25),(.60,-.55),(-.34,-.55),(-.3,.7)]),((.150,-.155),.100,[(-.75,.02),(-.2,.36),(.35,.02),(-.2,-.34),(-.75,.02),None,(.35,.02),(.78,.34),(.70,-.34),(.35,.02)]),((.01,-.215),.060,[(-.8,-.35),(.8,-.35),None,(-.42,-.35),(-.1,.6),(.24,.86),None,(-.1,.6),(.42,-.35)])]
    g=np.random.default_rng(4)
    for (cx,cy),k,P in FIG:
        prev=None; seen=set()
        for q in P:
            if q is None: prev=None; continue
            a=V(cx+q[0]*k,cy+q[1]*k)
            if prev is not None: d=(a-prev)/max(np.linalg.norm(a-prev),1e-6); put(pale,flat([tuple(prev+d*.009),tuple((a+prev)/2),tuple(a-d*.009)],.0013),z=.0007)
            if q not in seen: seen.add(q); r=g.uniform(.0070,.0125); put(pale,plate(star(r,(5,4,6)[len(seen)%3],.40),.0022,.0007),a[0],a[1],.0008,rot(0,0,g.uniform(0,60)))
            prev=a
    for i in range(90):
        x,y=g.uniform(-.44,.44),g.uniform(-.30,.30); r=math.hypot(x,y)
        if abs(r-R)<.03 or (r>R and abs(abs(x)-.385)<.085 and abs(y)<.11): continue
        s=g.uniform(.0016,.0038); put(pale if i%3 else 'a8c4f0',plate(star(s*1.6,4,.4) if i%4==0 else disc(s*.6,8),.0012,.0003),x,y,.0007)
    # sun and moon beside the wheel, as they look this year
    X=-.385; put(gold,plate(disc(.033,40),.0034,.0012),X,0,.0010); put('f6dc96',plate(disc(.024,36),.0016,.0008),X,0,.0042)
    for i in range(16):
        a=i*TAU/16; l=(.074,.054)[i%2]; c,s=math.cos(a),math.sin(a); put(gold if i%2 else 'f0a85c',flat([(X+c*(.039+(l-.039)*t)-s*.0035*math.sin(t*6)*(i%2==0),s*(.039+(l-.039)*t)+c*.0035*math.sin(t*6)*(i%2==0)) for t in np.linspace(0,1,9)],lambda t:max(.0008,.0085*(1-t)),.0018),z=.0010)
    put(pale,plate(crescent(.056,40,.80,.42),.0034,.0012),.385,0,.0010); put('b8c8ee',plate(star(.015,5,.45),.0024,.0008),.405,.004,.0010)
    for i,y in enumerate((.105,-.105)):
        put(pale,plate(disc(.016,26) if i else crescent(.016,20,.9,.25),.0020,.0007),.385,y,.0008); put(gold,plate(star(.016,6,.5),.0020,.0007),-.385,y,.0008)
    # rollers with knobs, the cloth going around them; cord, nail, tassels
    for y in(-1,1):
        Y=y*(H_/2+.014); T.add('wood',at(lathe([(0,-.535),(.0115,-.535),(.0125,-.528),(.0125,.528),(.0115,.535),(0,.535)],30,20),(0,Y,.020),rot(0,0,90)),grain('8a5632','5a341e',y+2))
        T.add('painted_paper',sweep([(x,Y,.020) for x in np.linspace(-W_/2,W_/2,30)],lambda t:circ(.0150,20),0),lambda p:sky(p*V(1,.9,0)))
        for s in(-1,1): T.add('brass',at(lathe([(0,.046),(.006,.044),(.0085,.036),(.0050,.028),(.0120,.022),(.0165,.012),(.0150,.003),(.0135,0),(.0135,-.018),(0,-.018)],36,24),(s*.535,Y,.020),rot(0,0,-90*s)),'c8943a')
        for s in(-1,1): T.add('painted_paper',bend(sheet(20,4,lambda u,v:((u-.5)*W_,y*(H_/2-.006+.018*v),-.007+.026*v**1.5),(0,0,1))),sky)
    for s in(-1,1):
        for q in laid(spline([(s*.44,H_/2+.026,.016),(s*.22,H_/2+.085,.008),(0,H_/2+.137,.006)],30),.0042,.018): T.add('rope',q,twine('c8a468','8a6a3c'))
        T.add('rope',hoop(.0155,.0040,26),'b8925a',(s*.44,H_/2+.014,.020),(0,0,90))
        y=-H_/2-.030; T.add('rope',cord([(s*.500,y+.010,.022),(s*.502,y-.020,.022)],.0018,6,8),'c8a468'); T.add('amber',ball(.0085,(1,1,1),16,10),'d8a03c',(s*.502,y-.026,.022)); T.add('amber',lathe([(0,0),(.0055,-.001),(.0068,-.010),(.0095,-.040),(.0088,-.046),(0,-.043)],20,40,lambda p,a:p*np.stack([1+.13*np.cos(a*11)]*3,1)*V(1,0,1)+p*V(0,1,0)),paint_('amber','d8a03c',.4,300,1,'a8702a'),(s*.502,y-.031,.022))
    T.add('iron',cord([(0,H_/2+.137,-.02),(0,H_/2+.137,.010),(0,H_/2+.147,.016)],.0035,10,10),None); place(S_,'StarChart','star_chart',at=hung(142.5,(-3.257,2.12,4.245)))
def notice():
    T=Shape('toad_notice'); T.reach=.03; w,w2='b07a48','7c4e2c'
    for y,h,s,x in((.0985,.190,1,0),(-.0960,.184,4,.006)): T.add('wood_light',at(plank(.700-.02*(s>1),h,.026,s,0,-.0030),(x,y,0),rot(0,0,.5*(1 if s>1 else -1))),grain(w,w2,s,1.))
    for x in(-.255,.262): T.add('wood_dark',at(plank(.400,.046,.014,x*9,0,0),(x,0,-.026),rot(0,0,90)),grain('6a4226','41281a',3))
    for x in(-.300,.305):
        for y in(.150,.045,-.048,-.150): T.add('wood_dark',ball(.0085,(1,1,.40),16,8),'4c2e1c',(x+.006*math.sin(y*40),y,-.0030))
    # a carved line around each board, as far as the letters leave room
    for y0,y1 in((.022,.176),(-.172,-.022)):
        P=dense([(-.325,y0),(.325,y0),(.325,y1),(-.325,y1)],.03); P=[(x+.003*math.sin(y*50+x*9),y+.0025*math.sin(x*22+y0*90)) for x,y in P]; T.add('wood_dark',at(flat(P,.0045,.0016,0,True),(0,0,-.0028)),'5a341e')
    for s in(-1,1):
        for q in laid(spline([(s*.262,.172,.004),(s*.262,.205,.002),(s*.135,.262,-.006),(0,.322,-.010)],34),.0085,.032): T.add('rope',q,twine('c8a468','86643a'))
        T.add('rope',ball(.013,(1,.9,.8),16,10),'b08a52',(s*.262,.165,.003))
    T.add('iron',cord([(0,.318,-.034),(0,.320,-.002),(0,.332,.008)],.0052,10,12),None); T.add('iron',ball(.010,(1,1,.5),16,8),None,(0,.333,.008),(-40,0,0))
    # a disc below it, for those who cannot read: the toad himself, unlicked and pleased about it
    for s in(-1,1):
        for j in range(4): T.add('brass',at(ring_z(.0066,.0016,20),(s*.030,-.198-.0105*j,-.014),rot(0,90*(j%2))),'c8943a')
    c=V(0,-.302,-.016); T.add('wood_light',at(turnz(lathe([(0,.009),(.060,.009),(.066,.011),(.072,.008),(.073,0),(.070,-.008),(0,-.008)],50,60,lambda p,a:p*np.stack([1+.012*np.sin(a*3+1)]*3,1)*V(1,0,1)+p*V(0,1,0))),c),grain('a87044','74482a',7))
    f=c[2]+.0095; m='leaf'; green=paint_(m,'7f9a4c',.5,90,2,'5a743a'); tad=lambda q,p,h=green,mm=m:T.add(mm,at(q,(c[0]+p[0],c[1]+p[1],f+p[2])),h)
    tad(ball(1,(.041,.027,.011),26,16),(0,-.014,0)); tad(ball(1,(.033,.018,.012),26,16),(0,.007,.001)); tad(ball(1,(.028,.016,.0105),22,14),(0,-.020,.004),paint_(m,'c8c084',.3,90,3))
    for s in(-1,1):
        tad(ball(1,(.0115,.0115,.010),18,12),(s*.019,.025,.001)); tad(ball(1,(.0075,.0075,.0045),16,10),(s*.019,.026,.0085),'e0a33a','amber'); tad(ball(1,(.0052,.0016,.002),12,8),(s*.019,.026,.0126),'1e1620','ink'); tad(ball(1,(.014,.011,.009),18,12),(s*.034,-.026,.002)); [tad(ball(1,(.0042,.0036,.004),10,8),(s*(.026+.0075*i),-.039,.004)) for i in range(3)]
    tad(cord([(-.022,.004,.0100),(-.012,-.0025,.0120),(0,-.004,.0128),(.012,-.0025,.0120),(.022,.004,.0100)],.0011,18,8),(0,0,0),'3c4a28')
    place(S_,'Notice','toad_notice',at=(-.92300016,.040299058,-.38268343,.043619387,.99904823,0,.3823192,-.016692417,-.9238795,2.044295,1.62,4.9353642))
def poster():
    T=Shape('ring_poster'); T.reach=.02; W_,H_=.620,.800; cx,cy=-.020,.330
    g=np.random.default_rng(7); wob=lambda t,s:.0035*math.sin(t*21+s)+.0022*math.sin(t*47+s*2)+.0016*math.sin(t*90+s*5)
    def lift(x,y):
        # two old folds, one corner that came loose, hollows between the tacks
        u,v=(x-cx)/W_,(y-cy)/H_; z=x*x/(2*WALL)-.0065+.0030*abs(math.sin(v*PI*3))**.5*(0 if abs(v)<.5 else 1); z+=-.0022*math.exp(-((v-.17)/.010)**2)-.0022*math.exp(-((v+.17)/.010)**2)-.0018*math.exp(-(u/.012)**2); k=max(0,(u+(-v))-.80)/.20; z+=.040*k**2; return z
    def f(u,v): x=cx+(u-.5)*W_+wob(v,1)*(1 if u>.5 else -1)*(abs(u-.5)>.499); y=cy+(v-.5)*H_+wob(u,4)*(1 if v>.5 else -1)*(abs(v-.5)>.499); return (x,y,lift(x,y))
    def old(p):
        q=p*V(1,1,0); u,v=np.abs(p[:,0]-cx)/(W_/2),np.abs(p[:,1]-cy)/(H_/2); e=sm(.84,1.0,np.maximum(u,v)+.10*noise3(q*12,2)); c=mix(flatc(p,'ead9ae'),flatc(p,'b98a52'),e*.75); mug=np.hypot(p[:,0]-.175,p[:,1]-.125); c=mix(c,flatc(p,'b07c44'),.55*np.exp(-((mug-.052)/.0045)**2)*sm(.25,.5,noise3(q*18,5))+.16*(mug<.05)); fold=np.exp(-((np.abs((p[:,1]-cy)/H_)-.17)/.006)**2)+np.exp(-((p[:,0]-cx)/W_/.007)**2); return c*(.88+.20*noise3(q*40,3))[:,None]*(1-.16*np.clip(fold,0,1))[:,None]
    T.add('paper',sheet(60,80,f,(0,0,1),True),old)
    def draw(h,q,x=0,y=0,z=0,r=None,m='plum'): q=at(q,(x,y,z),r); q.v=q.v+np.stack([0*q.v[:,0],0*q.v[:,0],[lift(a,b) for a,b in q.v[:,:2]]],1); return T.add(m,q,h)
    # five rings on their way up, each larger and lazier than the one before; the line they travel on
    way=[V(-.196,.118),V(-.118,.212),V(-.030,.318),V(.072,.442),V(.172,.566)]; rad=(.026,.041,.056,.071,.088); tilt=52
    for i,(o,r) in enumerate(zip(way,rad)):
        a0=math.radians(tilt); u=V(math.cos(a0),math.sin(a0)); w=V(-u[1],u[0]); k=.56+.05*i
        def P(rr,wob_=0.,o=o,i=i): return [tuple(o+w*math.cos(t)*rr*(1+wob_*math.sin(t*5+i))+u*math.sin(t)*rr*k*(1+wob_*math.sin(t*4+i*2))) for t in np.arange(110)*TAU/110]
        draw('7a4a86',flat(P(r,.018),lambda t,r=r,i=i:r*.26*(1+.20*math.sin(t*TAU*3+i)),.0030,0,True),z=.0012); draw('b48ac0',flat(P(r*1.02,.018),r*.085,.0014,0,True),z=.0032); draw('43264e',flat(P(r*1.16,.022),.0021,.0012,0,True),z=.0012); draw('43264e',flat(P(r*.83,.022),.0016,.0012,0,True),z=.0012)
        # wisps that come off the back
        for j in range(1+i//2):
            b=2.6+j*.9+i*.4; c=o+w*math.cos(b)*r*1.2+u*math.sin(b)*r*k*1.2; d=unit(c-o); e=V(-d[1],d[0]); draw('8a5c96',flat([tuple(c+d*r*.30*t+e*r*.22*math.sin(t*5)*t) for t in np.linspace(.15,1,14)],lambda t:.0036*(1-t)+.0006),z=.0010)
    for a,b in zip(way[:-1],way[1:]):
        for t in np.linspace(.34,.60,3): p,q=a+(b-a)*t,a+(b-a)*(t+.055); draw('3a2620',flat([tuple(p),tuple((p+q)/2),tuple(q)],.0026),z=.0010,m='ink')
    d=unit(V(.172,.566)-V(.072,.442)); e=V(-d[1],d[0]); tip=V(.262,.678); draw('3a2620',flat([tuple(V(.205,.607)),tuple(V(.235,.644)),tuple(tip)],.0026),z=.0010,m='ink'); [draw('3a2620',flat([tuple(tip),tuple(tip-d*.011+e*s*.006),tuple(tip-d*.022+e*s*.014)],.0026),z=.0010,m='ink') for s in(-1,1)]
    # the pipe they come from, drawn with some affection
    o=V(-.232,.073); bowl=[(-.022,.030),(-.026,.004),(-.020,-.016),(0,-.024),(.018,-.018),(.024,.000),(.021,.030)]; draw('8a5230',plate([tuple(o+V(*q)) for q in spline([(a,b,0) for a,b in bowl],30)[:,:2]],.0030,.0011),z=.0006); draw('3a2620',flat([tuple(o+V(-.024,.031)),tuple(o+V(0,.034)),tuple(o+V(.023,.031))],.0052,.002),z=.0026,m='ink')
    draw('8a5230',flat([tuple(o+V(.016,-.014)),tuple(o+V(.060,-.020)),tuple(o+V(.120,-.008)),tuple(o+V(.172,.004))],lambda t:.0105-.0045*t,.0030,26),z=.0012); draw('d6a040',flat([tuple(o+V(.118,-.0085)),tuple(o+V(.126,-.0070))],.0105,.003),z=.0022,m='brass')
    # notes at the side: one, two, three, four, five, and how long each took
    for i,(w_,r) in enumerate(zip(way[1:],rad[1:])):
        x,y=w_[0]+r*1.15+.016,w_[1]-r*.95
        if x<.255: [draw('3a2620',flat([(x+.0075*j,y-.008),(x+.0075*j+.001,y+.008)],.0021),z=.0010,m='ink') for j in range(i+2)]
    for s in(-1,1): draw('3a2620',flat([(s*.118-.005*s,.0+.030),(s*.06,.027),(0,.030)],.0016,.0012,12),z=.0010,m='ink')
    for x,y in((-.300,.700),(.262,.698),(-.300,-.040)): T.add('brass',at(lathe([(0,.0085),(.0050,.0078),(.0082,.0050),(.0086,.0022),(.0075,.0005),(0,0)],30,24),(x,y,lift(x,y)),rot(90)),'d6a040')
    place(S_,'RingTheory','ring_poster',at=(-.3825523,-.010017485,-.9238795,-.02617695,.99965733,0,.92356294,.024184348,-.38268343,4.936562,1.8495896,2.0570815))
def mat():
    # thick cords of coir, sewn side by side, with a plait around them. The words lie at .0215: nothing may be higher than .0205
    T=Shape('doormat'); T.reach=.02; W_,D_=.86,.43; n=27; g=np.random.default_rng(3)
    coir=lambda s:(lambda p:mix(flatc(p,'d8b47c'),flatc(p,'a67c48'),sm(.25,.8,noise3(p*V(90,160,160)+s,s)))*(.80+.36*sm(-.6,.6,np.sin((p[:,0]+(1 if s%2 else -1)*p[:,2])*330)))[:,None])
    for i in range(n):
        z=(i+.5)/n*D_-D_/2; r=D_/n/2*1.16; e=g.uniform(-.004,.004); T.add('rope',sweep([(x,.0098,z+.0016*math.sin(x*15+i*2)) for x in np.linspace(-W_/2+e,W_/2+e,32)],lambda t,r=r,i=i:circ(r*(1+.035*math.sin(t*150+i*2)),8,1.02),0),coir(i))
    for x in np.linspace(-.38,.38,5): T.add('rope',sweep([(x+.002*math.sin(z*40),.0185+.0012*math.cos((z/D_+.5)*n*TAU+PI),z) for z in np.linspace(-D_/2,D_/2,110)],lambda t:circ(.0011,6),0),'8a6236') if abs(x)>.36 else None
    a,b=W_/2+.012,D_/2+.012; P=dense([(-a,-b),(a,-b),(a,b),(-a,b)],.02); P=[(x*(1-.010*(abs(z)>b*.97 and abs(x)>a*.95)),.0102,z) for x,z in P]
    for j,q in enumerate(laid(P,.0100,.060,True)): T.add('plum' if j==1 else 'rope',q,cloth('7a4a80','54305c',j) if j==1 else coir(j+40))
    # the short ends are frayed
    for s in(-1,1):
        for i in range(52):
            z=(i+.5)/52*(D_+.02)-(D_+.02)/2; l=g.uniform(.020,.034); T.add('rope',cord([(s*(a+.008),.0085,z),(s*(a+.012+l*.5),.0060,z+g.uniform(-.003,.003)),(s*(a+.012+l),.0024,z+g.uniform(-.006,.006))],lambda t:.0024*(1-.55*t),5,5),coir(i%5))
    # a moon and a star worn into opposite corners, where nobody treads
    lay=lambda q,x,z,r=0:at(q,(x,.0186,z),rot(-90)@rot(0,0,r)); T.add('plum',lay(plate(crescent(.027,30),.0024,.0009),-.372,-.158,20),'7a4a80'); T.add('amber',lay(plate(star(.024,5,.46),.0024,.0009),.372,.158,10),'c8943a')
    place(S_,'Doormat','doormat',at=(0,0,-4.78))
def web(name,C,to,lh,lv,seed,caught=None):
    # a quarter of a web in a corner: C its corner on the wall, to the direction (+1, -1) in which it runs along the round wall
    T=Shape(name); g=np.random.default_rng(seed); r0=math.hypot(C[0],C[2]); a0=math.atan2(C[0],C[2]); hue='d8d2dc'
    def at_(u,v): k=u*v*(1-u*.4-v*.4); r=r0-.004-.11*k; a=a0+to*u*lh/r0; return V(math.sin(a)*r,C[1]+v*lv,math.cos(a)*r)
    n=8; A=[(0 if i==0 else PI/2 if i==n else (i+g.uniform(-.22,.22))/n*PI/2) for i in range(n+1)]; L=[g.uniform(.80,1.0) if 0<i<n else 1. for i in range(n+1)]; L=[l*(1+.10*math.sin(2*a)) for l,a in zip(L,A)]; p=lambda i,t:(math.cos(A[i])*L[i]*t,math.sin(A[i])*L[i]*t)
    for i in range(n+1): P=[at_(*p(i,t)) for t in np.linspace(0,1.03,9)]; T.add('cobweb',cord(P,lambda t:.00105-.0004*t,14,5),hue)
    m=9
    for j in range(1,m+1):
        t=(j/m)**.88*.97
        for i in range(n):
            if g.uniform()<(.05 if j<m-1 else .22): continue          # a thread is missing here and there
            a,b=V(*p(i,t)),V(*p(i+1,t*(1+.012*g.uniform(-1,1)))); mid=(a+b)/2*(1-.085-.03*g.uniform()); T.add('cobweb',cord([at_(*a),at_(*(a*.25+mid*.75)),at_(*(b*.25+mid*.75)),at_(*b)],.00062,7,4),hue)
    for i in range(3):
        # torn threads with dust on them
        e=at_(*p(2+2*i,.45+.2*i)); l=g.uniform(.05,.11); T.add('cobweb',cord([e,e+V(.004,-l*.5,0),e+V(-.002,-l,.002)],.0006,8,4),hue); T.add('cobweb',ball(.0021,(1,1.5,1),8,6),'b8b0bc',tuple(e+V(-.002,-l,.002)))
    for i in range(16): T.add('cobweb',ball(g.uniform(.0009,.0017),(1,1,1),7,5),'ece6f0',tuple(at_(*p(int(g.integers(1,n)),g.uniform(.2,.95)))))
    if caught:
        o=at_(.42,.36); d=unit(V(-o[0],0,-o[2])); R=aim(d); 
        if caught=='star': T.add('brass',at(plate(star(.014,5,.46),.0022,.0008),o,R@rot(0,0,17)),'e0ac45')
        else: T.add('leaf',at(at(leafy(.045,.024,.5,.25,.02,6,10),(0,0,-.02)),o,R@rot(90)@rot(0,35)),veins('b8743a','e0b060',.024,.045,5,2))
    return T
def webs():
    for n,C,to,lh,lv,s,c in(('Cobweb',(-2.567,3.121,4.642),-1,.31,.34,1,'leaf'),('Cobweb2',(-4.545,3.181,-2.722),1,.30,.30,2,None),('Cobweb3',(5.137,3.901,-.812),-1,.42,.42,3,'star'),('Cobweb4',(.733,3.751,5.250),1,.40,.40,4,None)): web(n.lower(),C,to,lh,lv,s,c); place(S_,n,n.lower())
run('hangings',chart,notice,poster,mat,webs)
