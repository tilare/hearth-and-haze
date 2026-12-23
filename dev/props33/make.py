# The joint, the tray, the Moon Caps, the hourglass and the inside of the tankard. Run through build33.sh.
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *
BRASS=hexc('d9ab54'); BRASS_L=hexc('ecc878'); BRASS_D=hexc('8a5f2a'); SILVER=hexc('b9c2d6'); WALNUT=hexc('6e452c'); WALNUT_D=hexc('41261a'); WALNUT_L=hexc('9a673f'); CREAM=hexc('eadcc0'); PAPER=hexc('f1e8d2')
def brass(p): return mix(BRASS,BRASS_L,.35+.5*nz(p,55))
def silver(p): return mix(SILVER,hexc('e6ebf6'),.4+.5*nz(p,55))
def wood(p,axis=0,s=1.0):
    # long grain along x (0) or y (1)
    q=(p[0]*7*s,p[1]*90*s,p[2]*90*s) if axis==0 else (p[0]*90*s,p[1]*7*s,p[2]*90*s)
    ring=.5+.5*math.sin(((p[2] if axis==0 else p[0])*150*s+3.5*nz(q,.35,3)+2.0*nz(q,.12,8))*1.0); f=nz(q,1.0,5)
    return mix(mix(WALNUT,WALNUT_D,.75*ring**3),WALNUT_L,.30+.55*f)
def moon_shape(r,cut=.62,off=.46,n=26):
    # crescent open to +x
    a0=math.acos(max(-1,min(1,(1+off*off-cut*cut)/(2*off)))); out=[(math.cos(a0+(TAU-2*a0)*i/n)*r,math.sin(a0+(TAU-2*a0)*i/n)*r) for i in range(n+1)]
    b0=math.atan2(math.sin(a0),math.cos(a0)-off); inn=[(off*r+math.cos(TAU-b0-(TAU-2*b0)*i/n)*cut*r,math.sin(TAU-b0-(TAU-2*b0)*i/n)*cut*r) for i in range(1,n)]
    return out+inn
def star_shape(r,k=5,inn=.45,a0=pi/2): return [(math.cos(a0+i*pi/k)*(r if i%2==0 else r*inn),math.sin(a0+i*pi/k)*(r if i%2==0 else r*inn)) for i in range(2*k)]

# ---------------------------------------------------------------- the joint, along -Z
def joint_radius(z):
    t=(-.027-z)/.092
    if t<=1: return .0065+(.0112-.0065)*max(t,0)+.00035*(1-sm(0,.25,t))
    return .0112*(1-sm(1.0,1.075,t))+.0021*sm(1.0,1.075,t)+.0014*sm(1.09,1.16,t)
def joint():
    T=Thing('joint_paper'); n=74; end=-.027-.092*1.16
    def f(u,v):
        z=-.0255+(end+.0255)*u; a=v*TAU; t=(-.027-z)/.092; r=joint_radius(z)
        # rolled by hand: never quite round, folds gathering toward the twist
        fold=sm(.86,1.06,t); r*=1+.030*math.sin(2*a+t*5)+.018*nz((math.cos(a)*1.4,math.sin(a)*1.4,t*9))+fold*.16*math.sin(7*a+t*26)*(1-.4*sm(1.08,1.16,t))
        # the paper's edge lies on top, winding once around on its way
        d=((v-.12-.10*t+.5)%1)-.5; r+=.00036*sm(-.035,.0,d)*(1-sm(.0,.006,d))*(1-fold)
        return V(math.cos(a)*r,math.sin(a)*r+.0010*math.sin(max(t,0)*pi),z)
    T.grid('paper',n,48,f,lambda p:mix(PAPER,hexc('d8c7a2'),.25+.5*nz(p,160)),wv=True)
    T.write(ao=.004,dark=.7)
    T=Thing('joint_filter')
    # card, rolled up; the spiral shows at the end
    T.grid('card',6,40,lambda u,v:V(math.cos(v*TAU)*(.0065-.0000*u),math.sin(v*TAU)*.0065,-.0285*u),lambda p:mix(hexc('d9a55e'),hexc('c58b45'),.5+.9*nz(p,220)) if p.z<-.0008 else hexc('b67d3c'),wv=True)
    for q in (.0095,.0245): T.tube('card',[(math.cos(i*TAU/36)*.00655,math.sin(i*TAU/36)*.00655,-q) for i in range(36)],.00022,hexc('8d5a2a'),closed=True,seg=5)
    def sp(u,v):
        a=u*TAU*2.6; r=.0012+.0051*u; return V(math.cos(a)*r,math.sin(a)*r,.0002-.010*v)
    T.grid('card',90,3,sp,lambda p:mix(hexc('efcf95'),hexc('7a4a22'),sm(0,-.004,p.z)))
    T.grid('card',1,30,lambda u,v:V(math.cos(v*TAU)*.0064*u,math.sin(v*TAU)*.0064*u,-.008),hexc('5d3718'),wv=True)
    T.write(ao=.004,dark=.55)
    T=Thing('joint_ember')
    # a lumpy cone of ash with the fire behind it; one unit wide, scaled to the paper where it burns
    def w(q): k=1+.22*nz(q,2.6,2)+.12*nz(q,6,4); return V(q.x*k,q.y*k,q.z*k)
    T.ball('ember',(1,1,.95),lambda p:mix(hexc('5b5552'),hexc('b9b2ac'),.5+.9*nz(p,3.2)),seg=26,rings=16,warp=w); T.write(ao=.2,dark=.6)

# ---------------------------------------------------------------- the tray, around its own middle, from the table up
def tray():
    T=Thing('tray'); A,B,R=.172,.127,.030
    def edge(s,d):
        # around the rounded rectangle, d inside of it
        a,b,r=A-d,B-d,max(R-d,.002); L=[2*(b-r),pi/2*r,2*(a-r),pi/2*r]*2; tot=sum(L); q=(s%1)*tot
        for i in range(8):
            if q<=L[i]+1e-9 or i==7: break
            q-=L[i]
        k=i//2; x=[(a,-(b-r)),(a-r,b),(-a,b-r),(-(a-r),-b)][k]; w=[(0,1),(-1,0),(0,-1),(1,0)][k]
        if i%2==0: return x[0]+w[0]*q,x[1]+w[1]*q
        c=[(a-r,b-r),(-(a-r),b-r),(-(a-r),-(b-r)),(a-r,-(b-r))][k]; g=k*pi/2+q/r; return c[0]+math.cos(g)*r,c[1]+math.sin(g)*r
    prof=[(.022,.0005),(.010,.0005),(.006,.002),(.0045,.006),(.001,.014),(-.0015,.023),(-.001,.0275),(.002,.0300),(.006,.0296),(.0088,.0265),(.0105,.020),(.0125,.0148),(.017,.0122),(.022,.0118)]
    P=spline(prof,30)
    T.grid('wood',160,30,lambda u,v:(lambda q,e:V(e[0],q[1],e[1]))(P[int(round(v*30))],edge(u,P[int(round(v*30))][0])),lambda p:mix(wood(p),WALNUT_L,.35*sm(.026,.031,p.y)),wu=True)
    fl=lambda x,z:.0118
    T.grid('wood',150,110,lambda u,v:(lambda x,z:V(x,.01185,z))((u*2-1)*(A-.0195),(v*2-1)*(B-.0195)),lambda p:wood(p),face='up')
    # inlay: a crescent holding a star, and a thin line all around
    T.plate('brass',[(x+.012,z+.045) for x,z in moon_shape(.030)],.0007,brass,at(0,.0117,0),bev=.0002); T.plate('brass',[(x+.028,z+.045) for x,z in star_shape(.0105)],.0007,brass,at(0,.0117,0),bev=.0002)
    for x,z in ((-.022,.030),(-.026,.058),(.052,.030),(.050,.062)): T.plate('brass',[(a+x,b+z) for a,b in star_shape(.0042,4,.36)],.0007,brass,at(0,.0117,0),bev=0)
    T.grid('brass',160,3,lambda u,v:(lambda e:V(e[0],.0118+.0005*math.sin(v*pi),e[1]))(edge(u,.0255+.0014*v)),brass,wu=True,face='up')
    for s in (-1,1):
        # handles, held by two studs
        T.tube('brass',[(s*.1725,.017,-.034),(s*.184,.0185,-.032),(s*.1915,.021,-.020),(s*.1935,.0225,0),(s*.1915,.021,.020),(s*.184,.0185,.032),(s*.1725,.017,.034)],lambda t:.0030+.0012*math.sin(t*pi),brass,n=30,seg=12)
        for z in (-.034,.034): T.lathe('brass',[(.0,.003),(.005,.0026),(.0075,.0008),(.0078,-.002)],brass,at(s*.1728,.017,z,0,0,-s*90),seg=20)
    T.write(ao=.03,dark=.45,ground=0.0)

    T=Thing('tray_things'); F=.0122
    # the grinder, lid a little askew
    g=at(-.108,F,.064); T.lathe('brass',[(0,0),(.0255,0),(.0268,.0012),(.0268,.0125),(.0255,.0138),(0,.0138)],brass,g,seg=64)
    lid=g@at(.0004,.0141,.0002,1.2,17,0)
    def knurl(p,a,u): k=1+(.022*math.cos(a*36) if .0020<p.y<.0125 else 0); return V(p.x*k,p.y,p.z*k)
    T.lathe('brass',[(0,0),(.0255,0),(.0275,.0014),(.0275,.0022),(.0272,.0024),(.0272,.0050),(.0272,.0080),(.0272,.0110),(.0272,.0122),(.0275,.0126),(.0275,.0138),(.0258,.0154),(.0200,.0157),(.0194,.0150),(0,.0150)],brass,lid,seg=144,warp=knurl)
    T.plate('brass',moon_shape(.0125),.0010,lambda p:BRASS_L,lid@at(-.001,.0149,0,0,35),bev=.0003)
    # papers: a booklet standing open, one leaf pulled halfway out
    b=at(.098,F,.066,0,-14); W,D=.072,.0165
    T.box('card',(W,.0032,D*2),lambda p:mix(hexc('6a2f4c'),hexc('4c2038'),.5+nz(p,120)),b@at(0,.0016,0),bev=.0009)
    T.grid('card',14,10,lambda u,v:V((u-.5)*W,.0034+.026*math.sin(v*1.25),-D-.004*v-.012*v*v),lambda p:mix(hexc('7a3857'),hexc('5a2742'),.5+nz(p,120)),b)
    T.grid('card',14,10,lambda u,v:V((u-.5)*W,.0026+.026*math.sin(v*1.25),-D-.0008-.004*v-.012*v*v),lambda p:hexc('4c2038'),b)
    T.plate('brass',[(x,z) for x,z in star_shape(.0075,8,.5)],.0004,brass,b@at(0,.0205,-.0212,72,0,0),bev=0)
    for i in range(4): T.grid('paper',12,8,lambda u,v,i=i:V((u-.5)*(W-.006)+.0004*i,.0036+.0006*i+.0006*math.sin(u*9+i),(v-.5)*(D*1.7)),lambda p:PAPER,b,face='up')
    T.grid('paper',22,14,lambda u,v:V((u-.5)*(W-.006)+.003,.0080+.0085*sm(.35,1,v)*(1+.25*math.sin(u*5))+.0012*math.sin(u*pi*2+v*3),-.010+v*.041),lambda p:mix(PAPER,hexc('fffaf0'),.5),b@at(0,0,0,0,5),face='up')
    # filter cards: two rolled ones and a pad
    c=at(.118,F,-.050,0,24); T.box('card',(.030,.0042,.019),lambda p:mix(hexc('d9a55e'),hexc('a8722f'),(.5+.5*math.sin(p.y*7000))*.6 if abs(p.z)>.0085 or abs(p.x)>.0142 else .1),c@at(0,.0021,0),bev=.0004,cuts=4)
    for x,z,r in ((.080,-.066,50),(.088,-.030,-18)): T.lathe('card',[(.0022,.024),(.0030,.0245),(.0052,.0244),(.0056,.0236),(.0056,.0008),(.0050,0),(.0030,0),(.0022,.001)],lambda p:mix(hexc('dcab66'),hexc('c08a46'),.5+nz(p,300)),at(x,F+.0056,z,90,r),seg=26)
    # the buds are in dev/props36/make_brew.py
    T.write(ao=.012,dark=.35,ground=F)

    T=Thing('ashtray')
    def notch(p,a,u):
        k=max(0,math.cos(a*3)); k=k**14; return V(p.x,min(p.y,.0285-.0085*k) if p.y>.012 else p.y,p.z)
    def glaze(p):
        r=math.hypot(p.x,p.z); a=math.atan2(p.x,p.z); drip=.0125+.0045*math.sin(a*5+1)+.003*math.sin(a*11); inside=r<.050 and p.y<.026
        return mix(mix(hexc('b06a42'),hexc('8b4c2e'),.5+nz(p,140)),mix(hexc('2f7f86'),hexc('6cc0b4'),.45+.9*nz(p,60)+(.35 if p.y>.027 else 0)),1 if inside else sm(drip-.0008,drip+.0008,p.y))
    T.lathe('glaze',[(0,.0008),(.040,.0008),(.0435,0),(.047,.0012),(.0535,.008),(.0600,.018),(.0628,.0262),(.0612,.0300),(.0570,.0300),(.0535,.0265),(.0500,.0160),(.0440,.0082),(.034,.0062),(.018,.0058),(0,.0058)],glaze,seg=120,n=60,warp=notch,sharp=180)
    T.write(ao=.03,dark=.5,ground=0)
    T=Thing('ash')
    def h(u,v): a=v*TAU; r=.040*u; return V(math.cos(a)*r,(.0125*(1-u*u)**1.2)*(1+.35*nz((math.cos(a)*u,math.sin(a)*u,0),2.4))+.0016*nz((math.cos(a)*u,math.sin(a)*u,1),9),math.sin(a)*r)
    T.grid('matte',16,48,h,lambda p:mix(hexc('8f8a8c'),hexc('d5d0cc'),.5+1.1*nz(p,260)),wv=True,face='up')
    for x,z,ry,rx in ((.010,.004,40,62),(-.014,.010,190,70)):
        m=at(x,.012,z,0,ry)@rot(rx,0,0); T.lathe('card',[(0,.012),(.0060,.012),(.0063,.0112),(.0063,-.004)],hexc('cf9a55'),m,seg=18); T.lathe('paper',[(.0064,-.004),(.0067,-.009),(.0050,-.0115),(0,-.012)],lambda p:mix(hexc('3b3230'),PAPER,sm(-.0105,-.007,p.y)),m,seg=18)
    T.write(ao=.01,dark=.45)

# ---------------------------------------------------------------- Moon Caps
TEAL=hexc('2b8f8c'); TEAL_D=hexc('17525f'); TEAL_L=hexc('8df0da'); PALE=hexc('e8fff4')
def moss_h(x,z): return .0435+.010*(1-(x/.150)**2-(z/.090)**2)+.007*nz((x,z,0),22)+.004*nz((x,z,2),60)
def cap(T,m,r,h,seed,moon=True):
    # bell with a curled edge; what glows is written into the last number of the color
    prof=[(0,h),(r*.22,h*.985),(r*.50,h*.86),(r*.74,h*.60),(r*.90,h*.28),(r*1.0,h*.04),(r*1.035,-h*.06),(r*1.0,-h*.115),(r*.93,-h*.07)]
    def warp(p,a,u): k=1+.022*math.sin(a*3+seed)*sm(.3,1,u)+.012*math.sin(a*7+seed*2)*sm(.6,1,u); return V(p.x*k,p.y+h*.030*math.sin(a*4+seed)*sm(.55,1,u),p.z*k)
    rnd=random.Random(seed); spots=[]
    while len(spots)<13:
        a=rnd.uniform(0,TAU); t=rnd.uniform(.12,.93)
        if abs(((a+pi)%TAU)-pi)<.75 and .18<t<.86 and moon: continue
        if all(math.hypot((a-b+pi)%TAU-pi,(t-c)*2.4)>.42 for b,c,_ in spots): spots.append((a,t,rnd.uniform(.055,.13)))
    def col(p):
        a=math.atan2(p.x,p.z); t=1-max(0,p.y)/h; rr=math.hypot(p.x,p.z)/r; c=mix(mix(TEAL_L,TEAL,sm(.0,.34,t)),TEAL_D,sm(.42,1.0,t)*.85); c=mix(c,TEAL_L,.55*sm(.93,1.04,rr)); g=.16+.35*sm(.95,1.04,rr)
        # fine streaks running down
        c=mix(c,TEAL_L,.16*max(0,math.sin(a*34+3*nz(p,60)))*sm(.35,.8,t))
        for b,q,s in spots:
            d=math.hypot(((a-b+pi)%TAU-pi)*max(rr,.15),(t-q)*1.1); k=1-sm(s*.72,s,d); c=mix(c,PALE,k*.9); g=max(g,k*.55)
        if moon:
            # the crescent it is named for, on the side that faces the room
            x=((a+pi)%TAU-pi)*max(rr,.2); y=(.50-t)*1.12; k=(1-sm(.275,.30,math.hypot(x,y)))*sm(.225,.25,math.hypot(x-.125,y-.045)); c=mix(c,hexc('fbffe9'),k); g=max(g,k*1.0)
        return (*c,g)
    P=spline(prof,54); T.grid('glow',54,110,lambda u,v:warp(V(math.sin(v*TAU)*max(P[int(round(u*54))][0],1e-5),P[int(round(u*54))][1],math.cos(v*TAU)*max(P[int(round(u*54))][0],1e-5)),v*TAU,u),col,m,wv=True)
    # gills, lit from within
    N=30
    T.grid('glow',5,60,lambda u,v:V(math.sin(v*TAU)*r*(.16+.79*u),h*(.40-.44*u**1.6),math.cos(v*TAU)*r*(.16+.79*u)),lambda p:(*hexc('2a6f78'),.35),m,wv=True,face='down')
    for i in range(N):
        a=i*TAU/N; e=.0011*r/.05
        T.grid('glow',7,2,lambda u,v,a=a:(lambda q,o:V(math.sin(a)*q+math.cos(a)*o,(h*(.40-.44*u**1.6))-v*h*.17*math.sin(pi*min(1,.12+u*.86)),math.cos(a)*q-math.sin(a)*o))(r*(.15+.80*u),(v-.5)*e*.6),lambda p:(*mix(hexc('bff5e4'),hexc('4fb7ae'),math.hypot(p.x,p.z)/r),.75),m)
def shroom(T,x,z,y0,H,r,h,lean,seed,moon=True,turn=0):
    top=V(x+lean[0],y0+H,z+lean[1]); base=V(x,y0-.010,z); mid=base.lerp(top,.5)+V(-lean[0]*.35,0,-lean[1]*.35); R=r*.25
    T.tube('matte',[tuple(base),tuple(mid),tuple(top)],lambda t:R*(1.45-.62*sm(0,.5,t)+.10*sm(.7,1,t))*(1.0),lambda p:mix(hexc('f2e8d2'),hexc('b9a98e'),.35+.6*nz((p.x*3,p.y*.4,p.z*3),70)+.35*(1-sm(y0,y0+H*.35,p.y))),seg=18,n=22)
    d=(top-mid).normalized(); M=Matrix.Translation(top)@V(0,1,0).rotation_difference(d).to_matrix().to_4x4()@rot(0,turn,0)
    # a skirt around the stem
    sk=Matrix.Translation(top-d*H*.27)@V(0,1,0).rotation_difference(d).to_matrix().to_4x4()
    T.grid('matte',7,40,lambda u,v:(lambda a,q:V(math.sin(a)*q,.004*r/.05-.017*r/.05*u**1.4+.0022*r/.05*math.sin(a*7+seed)*u,math.cos(a)*q))(v*TAU,R*(.80+1.05*u**.8)),lambda p:mix(hexc('f7efdc'),hexc('cdbfa4'),.4+nz(p,120)),sk,wv=True,face='up')
    cap(T,M@at(0,-h*.34,0),r,h,seed,moon)
def mooncaps():
    T=Thing('moon_caps'); K=.60
    # an oval bowl, turned from one piece, bark left on below
    def oval(p,a,u): b=1+(.012*nz((math.cos(a)*3,p.y*60,math.sin(a)*3),1)*(1 if p.y<.03 else 0)); return V(p.x*b,p.y,p.z*K*b)
    def bowl(p): q=wood((p.x,p.y*1.0,p.z),0,.8); return mix(mix(q,WALNUT_D,.55*(1-sm(.018,.030,p.y)) ),WALNUT_L,.55*sm(.041,.047,p.y))
    T.lathe('wood',[(0,.0005),(.095,.0005),(.104,.002),(.124,.012),(.143,.027),(.151,.041),(.1515,.0475),(.1475,.0500),(.1420,.0485),(.1385,.0430),(.130,.036)],bowl,seg=96,n=44,warp=oval,sharp=180)
    def moss(u,v): a=v*TAU; q=u*.1405; x=math.cos(a)*q; z=math.sin(a)*q*K; return V(x,moss_h(x,z)-.009*u**6,z)
    def mcol(p): return mix(mix(hexc('38552f'),hexc('6d8c40'),.5+1.0*nz(p,45)),hexc('a9bd5c'),.6*max(0,nz(p,150,4)))
    T.grid('matte',34,120,moss,mcol,wv=True,face='up'); rnd=random.Random(8)
    # cushions of moss, and stalks with spores
    for i in range(230):
        a=rnd.uniform(0,TAU); q=.134*math.sqrt(rnd.random()); x=math.cos(a)*q; z=math.sin(a)*q*K; s=rnd.uniform(.0028,.0075); k=mix(hexc('3d5c31'),hexc('8fa84c'),rnd.random())
        T.ball('matte',(s,s*rnd.uniform(.55,.9),s),lambda p,k=k,s=s:mix(k,hexc('c3d074'),.45*sm(0,1,p.y/s)),at(x,moss_h(x,z)-s*.15,z),seg=9,rings=6)
    for i in range(34):
        a=rnd.uniform(0,TAU); q=.125*math.sqrt(rnd.random()); x=math.cos(a)*q; z=math.sin(a)*q*K; y=moss_h(x,z); H=rnd.uniform(.010,.022); dx,dz=rnd.uniform(-.004,.004),rnd.uniform(-.004,.004); T.tube('matte',[(x,y,z),(x+dx*.4,y+H*.6,z+dz*.4),(x+dx,y+H,z+dz)],.00045,hexc('a8743c'),seg=5,n=5,cap=False); T.ball('matte',(.0011,.0019,.0011),hexc('d99a4a'),at(x+dx,y+H,z+dz),seg=7,rings=5)
    for x,z,s in ((-.108,.030,.011),(.112,-.022,.009),(.020,.062,.0085),(-.050,.058,.006)): T.ball('matte',(s*1.25,s*.75,s),lambda p:mix(hexc('8b8194'),hexc('5c5566'),.5+nz(p,90)),at(x,moss_h(x,z)+.001,z,0,rnd.uniform(0,90)),seg=16,rings=10,warp=lambda q:q*(1+.2*nz(q,70)))
    for x,z,H,r,h,l,sd,tn in ((-.022,-.018,.108,.047,.054,(-.006,.004),1,-8),(-.092,.002,.062,.034,.040,(-.012,.006),2,-26),(.034,-.046,.058,.030,.034,(.010,-.008),3,20),(-.058,.034,.024,.016,.019,(-.004,.006),4,-10),(.014,.030,.018,.0125,.015,(.003,.005),5,12),(-.120,-.022,.022,.013,.015,(-.007,-.002),6,-40)): shroom(T,x,z,moss_h(x,z),H,r,h,l,sd,r>.02,tn)
    T.write(ao=.02,dark=.40,ground=0)
    T=Thing('moon_cap_one'); shroom(T,0,0,.050,.062,.036,.042,(.005,.004),9,True,14); T.write(ao=.018,dark=.45)

# ---------------------------------------------------------------- the hourglass
HALF=.262
def bulb(y): t=min(abs(y)/HALF,1); return .0125+.100*max(0,math.sin(pi*t**1.15*.80))**1.3
def hourglass():
    ST,ST_D,ST_L=hexc('8a7f8d'),hexc('5b5364'),hexc('b3a8b2')
    def stone(p): return mix(mix(ST,ST_D,.35+.8*nz(p,14)),ST_L,.55*max(0,nz(p,70,3))+.12)
    T=Thing('hourglass_foot')
    T.box('stone',(.42,.058,.42),stone,at(0,.029,0),bev=.012,cuts=10); T.box('stone',(.365,.034,.365),stone,at(0,.073,0),bev=.013,cuts=10)
    tap=lambda c:V(c.x*(1-.10*(c.y+.27)/.54),c.y,c.z*(1-.0*(c.y+.27)/.54))
    T.box('stone',(.312,.54,.312),stone,at(0,.355,0),bev=.020,cuts=16,taper=lambda c:V(c.x*(1.0-.06*(c.y/.54+.5)),c.y,c.z*(1.0-.06*(c.y/.54+.5))))
    T.box('stone',(.345,.030,.345),stone,at(0,.636,0),bev=.012,cuts=8); T.box('stone',(.385,.030,.385),stone,at(0,.664,0),bev=.012,cuts=8); T.box('stone',(.425,.044,.425),stone,at(0,.703,0),bev=.011,cuts=8)
    # the moon goes through its phases below the top, in brass and slate
    for side in range(4):
        S=rot(0,side*90,0)
        for i in range(5):
            m=S@at((i-2)*.054,.592-.0,.1475,86.6,0,0); r=.0195 if i==2 else .0165
            T.lathe('stone',[(0,.0016),(r,.0016),(r*1.18,.0036),(r*1.30,.0030),(r*1.36,-.002)],lambda p:mix(ST_D,hexc('3a3446'),.6) if math.hypot(p.x,p.z)<r*1.02 else ST_L,m,seg=36)
            if i==2: T.lathe('brass',[(0,.0056),(r*.55,.0048),(r*.86,.0030),(r*.92,.0012)],brass,m,seg=32,n=8)
            elif i in (0,4): T.plate('brass',[(x*(1 if i==0 else -1),z) for x,z in moon_shape(r*.92,.80,.42)],.0036,brass,m,bev=.0006)
            else: T.plate('brass',[(math.cos(pi/2+pi*j/16)*r*.92*(1 if i==1 else -1),math.sin(pi/2+pi*j/16)*r*.92) for j in range(17)],.0036,brass,m,bev=.0006)
        if side:
            # stars on the other three sides; the front is left to whoever lives there
            for x,y,r in ((0,.36,.045),(-.062,.47,.018),(.070,.44,.014),(.060,.25,.020),(-.066,.24,.013),(-.028,.17,.012)): T.plate('stone',star_shape(r,4 if r<.03 else 8,.36 if r<.03 else .5),.006,ST_L,S@at(x,y,.1500,88.4,0,0),bev=.002)
    # a brass plate on top, and two arms like the necks of swans
    T.lathe('brass',[(.0,.7335),(.120,.7335),(.127,.7320),(.129,.7285),(.129,.7240)],brass,seg=64)
    for s in (-1,1):
        T.tube('brass',[(s*.135,.728,0),(s*.190,.745,0),(s*.236,.800,0),(s*.250,.880,0),(s*.236,.965,0),(s*.228,1.045,0),(s*.2325,1.105,0)],lambda t:.0125-.0052*sm(0,.6,t)+.0014*sm(.85,1,t),brass,n=40,seg=16,flat=1.0)
        T.tube('brass',[(s*.246,.905,0),(s*.272,.930,0),(s*.284,.965,0),(s*.272,.990,0),(s*.259,.978,0),(s*.263,.962,0),(s*.270,.964,0)],lambda t:.0062-.0030*t,brass,n=36,seg=12)
        T.lathe('brass',[(0,.017),(.010,.0165),(.0145,.013),(.0155,.009),(.0215,.007),(.0235,.002),(.0235,-.004),(.0200,-.008),(0,-.009)],brass,at(s*.2315,1.12,0,0,0,-s*90),seg=36,n=0)
        T.lathe('stone',[(.175,.0)]*2,ST,at(0,-9,0),seg=3) if False else None
    T.write(ao=.05,dark=.40,ground=0)

    T=Thing('hourglass_cradle')
    for end in (1,-1):
        c=brass if end>0 else silver; M=Matrix.Scale(end,4,(0,1,0))
        # the caps: a broad moulded plate, and a socket that takes the glass
        T.lathe('brass' if end>0 else 'silver',[(0,.306),(.050,.306),(.120,.3035),(.143,.302),(.1505,.2975),(.1530,.291),(.1500,.2855),(.1430,.2835),(.1410,.2790),(.1450,.2745),(.1435,.2690),(.1360,.2660),(.1000,.2650),(.0880,.2640),(.0850,.2560),(.0800,.2480),(.0745,.2475),(.0725,.262),(.040,.2635),(0,.2635)],c,M,seg=96)
        for i in range(24): T.ball('brass' if end>0 else 'silver',.0042,c,M@at(math.sin(i*TAU/24)*.1525,.2915,math.cos(i*TAU/24)*.1525),seg=9,rings=6)
    # what stands on them: the sun on one end, the moon on the other
    T.lathe('brass',[(.030,.305),(.024,.310),(.013,.314),(.011,.319)],brass,seg=32,n=10)
    T.ball('glow',(.0205,.0205,.0120),lambda p:(*mix(hexc('ffc65c'),hexc('ffe9a8'),.5+.5*p.y/.02),.55),at(0,.345,0),seg=30,rings=18)
    for i in range(16):
        a=i*TAU/16; L=.0145 if i%2==0 else .0085; w=.0040 if i%2==0 else .0030; b=.0210
        P=[(b-.003,-w),(b+L*.35,-w*.75 if i%2==0 else -w*.5),(b+L,0),(b+L*.35,w*.55),(b-.003,w)]
        if .345+math.sin(a)*(b+L)>.312: T.plate('brass',[(x,z) for x,z in P],.0052,lambda p:BRASS_L,at(0,.345,0)@rot(90,0,0)@rot(0,-math.degrees(a),0)@at(0,-.0026,0),bev=.0010)
    T.lathe('silver',[(.030,.305),(.024,.310),(.013,.314),(.010,.3185)],silver,Matrix.Scale(-1,4,(0,1,0)),seg=32,n=10)
    T.plate('glowm',moon_shape(.0300,.80,.40),.0110,(*hexc('dfe9ff'),.40),at(-.003,-.346,-.0055)@rot(90,0,0),bev=.0034)
    T.plate('silver',star_shape(.0085,5),.0050,silver,at(.0130,-.346,-.0025)@rot(90,0,0),bev=.0012)
    # four turned posts
    for i in range(4):
        a=pi/4+i*pi/2; pr=[(.0040,.268),(.0095,.2660),(.0100,.2560),(.0062,.2490),(.0056,.2380),(.0084,.2280),(.0088,.2200),(.0060,.2100),(.0050,.1700),(.0058,.1100),(.0078,.0600),(.0088,.0360),(.0066,.0240),(.0064,.0180),(.0105,.0120),(.0118,0)]
        T.lathe('brass',spline(pr,44)+[(r,-y) for r,y in reversed(spline(pr,44)[:-1])],brass,at(math.sin(a)*.128,0,math.cos(a)*.128),seg=22,sharp=180)
        T.tube('brass',[(math.sin(a)*.136,-.006,math.cos(a)*.136),(math.sin(a)*.190,-.006,math.cos(a)*.190)],.0042,brass,seg=10)
    # the hoop it turns in
    T.lathe('brass',[(.1840,-.0110),(.1960,-.0110),(.1985,-.0085),(.1985,-.0030),(.1960,-.0010),(.1840,-.0010),(.1820,-.0030),(.1820,-.0085),(.1840,-.0110)],brass,seg=120)
    for s in (-1,1): T.tube('brass',[(s*.196,-.004,0),(s*.210,-.001,0),(s*.226,0,0)],.0062,brass,seg=14)
    T.tube('brass',[(math.cos(i*TAU/40)*.0205,0,math.sin(i*TAU/40)*.0205) for i in range(40)],.0052,brass,closed=True,seg=12)
    T.write(ao=.03,dark=.45)

    T=Thing('hourglass_ring')
    # stars that go around with the day; one of them is larger and leads
    T.lathe('brass',[(.1850,.0006),(.1950,.0006),(.1965,.0020),(.1965,.0065),(.1950,.0080),(.1850,.0080),(.1835,.0065),(.1835,.0020),(.1850,.0006)],lambda p:BRASS_D,seg=120)
    for i in range(16):
        a=i*TAU/16; big=i==0; r=.0215 if big else (.0125 if i%4==0 else .0088); c=(*hexc('ffd98a'),.9) if big else ((*hexc('bfe9ff'),.35) if i%4==0 else BRASS_L)
        T.plate('glow' if len(c)>3 else 'brass',star_shape(r,8 if big else 5,.46),.0042,c,rot(0,math.degrees(a),0)@at(0,.0060+r*.86,.1880)@rot(90,0,0),bev=.0011)
    T.write(ao=.02,dark=.55)

    T=Thing('hourglass_glass'); N=72
    T.grid('glass',N,64,lambda u,v:(lambda y:V(math.sin(v*TAU)*bulb(y),y,math.cos(v*TAU)*bulb(y)))((u*2-1)*HALF),(1,1,1),wv=True); T.write()
    # sand: the shader shapes it. UV.x says how far along, UV.y whether it is the side (0) or the top (1)
    T=Thing('hourglass_sand')
    def side(u,v): return V(math.sin(v*TAU),u,math.cos(v*TAU))
    for k in (0,1):
        n=28; vs=[];uv=[]; W=48
        for i in range(n+1):
            for j in range(W): a=j*TAU/W; vs.append(V(math.sin(a)*(1.0 if k==0 else max(i/n,1e-4))*.1,i/n*.1,math.cos(a)*(1.0 if k==0 else max(i/n,1e-4))*.1)); uv.append((i/n,float(k)))
        T.add('sand',vs,[(i*W+j,(i+1)*W+j,(i+1)*W+(j+1)%W,i*W+(j+1)%W) for i in range(n) for j in range(W)],(1,1,1),sharp=180,uv=uv)
    T.write()

# ---------------------------------------------------------------- the inside of the mug
def beer():
    bpy.ops.import_scene.gltf(filepath=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/models/quaternius_fantasy_props/Mug.gltf'))
    o=[q for q in bpy.data.objects if q.type=='MESH'][0]; me=o.data; vs=[o.matrix_world@v.co for v in me.vertices]; vs=[V(v.x,v.z,-v.y)*.9 for v in vs]; tree=BVHTree.FromPolygons(vs,[p.vertices for p in me.polygons]); bpy.data.objects.remove(o)
    def wall(y,a):
        q=tree.ray_cast(V(0,min(y,.146),0),V(math.cos(a),0,math.sin(a))); return q[3] if q[0] else .05
    T=Thing('beer_lace'); T.grid('lace',26,72,lambda u,v:(lambda y,a:V(math.cos(a)*(wall(y,a)-.0007),y,math.sin(a)*(wall(y,a)-.0007)))(.050+.098*u,v*TAU),(1,1,1),wv=True); T.write(no_ao=('lace',))
    T=Thing('beer_top'); vs=[];uv=[];W=80;n=34
    # the last third of the rings is the edge of the foam, folded down
    for i in range(n+1):
        for j in range(W): a=j*TAU/W; r=max(i/n,1e-4); vs.append(V(math.cos(a)*r*.0525,-.0001*i,math.sin(a)*r*.0525)); uv.append((i/n,j/W))
    T.add('beer',vs,[(i*W+j,(i+1)*W+j,(i+1)*W+(j+1)%W,i*W+(j+1)%W) for i in range(n) for j in range(W)],(1,1,1),sharp=180,uv=uv); T.write(no_ao=('beer',))
    print('WALL',min(wall(.13,i*TAU/72) for i in range(72)),max(wall(.13,i*TAU/72) for i in range(72)))
bpy.ops.wm.read_factory_settings(use_empty=True)
jobs={'joint':joint,'tray':tray,'mooncaps':mooncaps,'hourglass':hourglass,'beer':beer}
for a in (sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else jobs) or jobs: jobs[a]()
