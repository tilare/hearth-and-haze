# The wardrobe: a case with cornice and turned feet, two doors that share one medal, clothes on a rail.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from hero import *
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
def door(s,name,node):
    # the leaf in the space of its hinge. s=1: it reaches to +X
    T=Hero(name,(-.352*s,.93,.238),group=name); M=V(s,1,1); W='wood'
    def put(m,p,pos=(0,0,0),r=None,k=1.0,tint=None): 
        q=T.put(m,p,pos,r,k,tint); q.v=q.v*M; q.n=q.n*M; q.axis=q.axis*M; q.f=q.f if s>0 else q.f[:,::-1]
    w=.3508; zc=.013; d=.030
    for x in(.0245,w-.0225): put(W,block((.045,1.596,d),1.2),(x,0,zc))
    for y,h in((-.752,.092),(-.215,.060),(.764,.068)): put(W,block((w-.075,h,d*.94),1.2),(w/2+.001,y,zc))
    # an arch over the upper field, a molding around both
    x0,x1=.047,w-.045; xm=(x0+x1)/2; a=(x1-x0)/2; put(W,plate([(-a,0),(-a,-.095)]+[(-a+2*a*t,-.095+.075*math.sin(t*math.pi)**.75) for t in np.linspace(.03,.97,22)]+[(a,-.095),(a,0)],d*.80,.003),(xm,.733,.0015))
    put('wood_light',block((x1-x0+.012,.935,.012),.5),(xm,.272,.007),tint=(.80,.70,.66)); put('wood_light',block((x1-x0+.012,.475,.012),.5),(xm,-.478,.007),tint=(.80,.70,.66))
    put('brass',rope([(x0+.004,-.183,.0160),(x0+.004,.636,.0160)]+[(x0+.004+(x1-x0-.008)*t,.636+.075*math.sin(t*math.pi)**.75,.0160) for t in np.linspace(.03,.97,20)]+[(x1-.004,.636,.0160),(x1-.004,-.183,.0160)],.0036)); put('brass',rope([(x0+.004,-.183,.0160),(x1-.004,-.183,.0160)],.0036))
    [put('brass',q) for q in loop([(x0+.004,-.248,.0160),(x0+.004,-.702,.0160),(x1-.004,-.702,.0160),(x1-.004,-.248,.0160)],.0036)]
    # half of the medal: the moon has one door, the sun the other
    cx=.3505; cy=.235; R=.142; half=[(cx+math.cos(t)*R,cy+math.sin(t)*R) for t in np.linspace(math.pi/2,math.pi*1.5,36)]; put('plum_dark' if s>0 else 'amber',plate(half,.009,.002),(0,0,.0245)); put('brass',rope([(x,y,.0335) for x,y in half],.0062)); r2=[(cx+math.cos(t)*(R-.016),cy+math.sin(t)*(R-.016),.0335) for t in np.linspace(math.pi*.53,math.pi*1.47,30)]; put('brass',rope(r2,.0022))
    if s>0:
        put('brass',plate(crescent(.088),.007,.0016),(cx-.030,cy,.0325),(0,0,180)); 
        for x,y,r in((-.020,.052,.010),(-.018,-.048,.008),(-.034,.010,.013)): put('brass',plate(star(r,5,.42),.004,.0008),(cx+x,cy+y,.0325))
        for t in np.linspace(math.pi*.62,math.pi*1.38,6): put('brass',plate(star(.0085,4,.36),.003,.0006),(cx+math.cos(t)*(R+.030),cy+math.sin(t)*(R+.030),.0135))
    else:
        sun=[(cx+math.cos(t)*.058,cy+math.sin(t)*.058) for t in np.linspace(math.pi/2,math.pi*1.5,24)]; put('brass',plate(sun,.008,.002),(0,0,.0325))
        for i,t in enumerate(np.linspace(math.pi*.56,math.pi*1.44,9)): L=.112 if i%2==0 else .092; u=V(math.cos(t),math.sin(t),0); n=V(-u[1],u[0],0); o=V(cx,cy,0); q=[o+u*.066-n*.0075,o+u*L,o+u*.066+n*.0075]; put('brass',plate([(p[0],p[1]) for p in q],.005,.0012),(0,0,.0325))
        for t in np.linspace(math.pi*.62,math.pi*1.38,6): put('brass',ball(.0055,(1,1,.6),14,8),(cx+math.cos(t)*(R+.030),cy+math.sin(t)*(R+.030),.0150))
    # a vine in relief climbs the field
    vine=[V(xm+.045*math.sin(t*5.2+.4),-.165+.86*t,.0145) for t in np.linspace(0,1,40) if not(abs(-.165+.86*t-cy)<.175 and xm+.045*math.sin(t*5.2+.4)>.20)]
    low=[p for p in vine if p[1]<.1]; high=[p for p in vine if p[1]>.38]
    leaf=[(math.sin(t*math.pi)*.0085*(1-.35*t),-.002+.032*t) for t in np.linspace(0,1,12)]+[(-math.sin(t*math.pi)*.0085*(1-.35*t),-.002+.032*t) for t in np.linspace(.92,.08,10)]
    for P in(low,high):
        if len(P)>3:
            put('brass',rope(P,lambda t:.0038-.0012*t))
            for i in range(1,len(P)-1,2): dx=P[i+1]-P[i-1]; g=math.degrees(math.atan2(-dx[0],dx[1])); e=1 if (i//2)%2 else -1; put('leaf_gold',plate(leaf,.0045,.0016),P[i]+V(0,0,-.001),(0,0,g+e*48),1.0)
    # toadstools below, carved and painted
    for x,y,k in((xm-.030,-.640,1.0),(xm+.042,-.648,.72)):
        put('cream',lathe([(0,0),(.017,.002),(.014,.03),(.011,.07),(.012,.10),(0,.10)],18,20),(x,y,.013),None,(k,k,k*.42)); put('red_cap',lathe([(0,.150),(.020,.147),(.044,.128),(.056,.100),(.054,.090),(.030,.092),(0,.094)],22,32),(x,y,.013),None,(k,k,k*.34))
        for a_,b_,r in((-.022,.118,.0065),(.010,.130,.0075),(.034,.106,.0055),(-.040,.101,.0045)): put('cream',ball(r*k,(1,1,.45),12,8),(x+a_*k,y+b_*k,.013+.0165*k*(1-(a_/.06)**2)))
    put('wood_light',rope([(x0+.018,-.647,.0135),(xm-.02,-.641,.015),(xm+.03,-.650,.015),(x1-.018,-.645,.0135)],.0042,14))
    # pull, hinges
    put('brass',plate([(math.cos(t)*.015,math.sin(t)*.040) for t in np.linspace(0,TAU,30)[:-1]],.0035,.001),(w-.0225,-.045,.027)); put('brass',lathe([(0,.030),(.010,.0285),(.0150,.021),(.0140,.013),(.0065,.008),(.0060,0)],20,24),(w-.0225,-.045,.030),(90,0,0))
    for y in(-.60,0,.60): put('brass',rope([(-.0035,y-.030,.0300),(-.0035,y+.030,.0300)],.0058)); put('brass',ball(.0075,seg=14,rings=8),(-.0035,y+.034,.0300)); put('brass',ball(.0075,seg=14,rings=8),(-.0035,y-.034,.0300)); put('brass',block((.040,.030,.003),1),(.0200,y,.0290))
    # inside: padding, well clear of the wood, and a cord with a scarf
    qx0,qx1=.034,w-.034
    H=Hero(name+'_tmp',group=name); quilt(H,'plum',qx0,qx1,-.735,.735,-.0035,-1,2,8,.009); Hero.all.remove(H)
    for m,ps in H.parts.items():
        for q in ps: q.v=q.v*M; q.n=q.n*M; q.f=q.f if s>0 else q.f[:,::-1]; T.parts.setdefault(m,[]).append(q)
    [put('brass',q) for q in loop([(qx0-.003,-.738,-.0040),(qx0-.003,.738,-.0040),(qx1+.003,.738,-.0040),(qx1+.003,-.738,-.0040)],.0036)]
    place('props/wardrobe',node,name)
case(); clothes(); door(1,'wardrobe_door_l','Visual/LeftDoor/Leaf'); door(-1,'wardrobe_door_r','Visual/RightDoor/Leaf'); finish('wardrobe')
