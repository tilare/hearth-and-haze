# What there is to play with in the Squeakeasy: a turning podium, a tin that makes fog, a party popper on wheels.
# Each has its foot at the origin and looks along +Z. Where they stand: club_plan.py
import sys,os; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'make_club.py'),encoding='utf8').read().split('def passage()')[0])
src_=open(os.path.join(HERE,'make_club.py'),encoding='utf8').read(); exec(src_[src_.index("DARKW='3a2430'"):src_.index('def tuft(')]); exec(src_[src_.index('def candle(T,i)'):src_.index('def candles()')])
candles_=FOG_CANDLES; CANDLES=[None]*8
GLAZE='res://materials/painted_glaze.tres'; BULB=C%'club_bulbs'; DARKW='3a2430'; GILT='b98a3c'
def spin(r,y=0): return lathe(r,0,72)
def laid(q,m,p,y,x=0,z=0,yaw=0,tint=None): q.put(m,p,(x,y,z),(-90,yaw,0),tint=tint)   # a plate flat on something, face up
def podium():
    # below: the case of a pocket watch, two steps high, that somebody opened and never closed
    T=Hero('club_podium',group='podium'); T.reach=.05
    T.put('brass',lathe([(0,0),(PR-.010,0),(PR-.002,.004),(PR,.011),(PR-.004,.0185),(PR-.012,.0215),(PR-.018,.0195),(PR-.022,.0205),(.10,.0205),(0,.0205)],0,88,lambda q,g:q*np.stack([1+.0045*np.sin(g*88)*sm(.004,.010,q[:,1])*sm(.0185,.012,q[:,1])*(np.hypot(q[:,0],q[:,2])>PR-.006)]*3,1)*V(1,0,1)+q*V(0,1,0)))
    T.put(P,spin([(.112,.0208),(.146,.0208),(.146,.0214),(.112,.0214)]),tint=grain('ece0c4',70,.18,2))
    N='XII I II III IIII V VI VII VIII IX X XI'.split()
    for i in range(12): a=i/12*TAU; laid(T,'ink',plate([(-.0014-.0011*len(N[i]),-.006),(.0014+.0011*len(N[i]),-.006),(.0014+.0011*len(N[i]),.006),(-.0014-.0011*len(N[i]),.006)],.0006,.0002),.0212,math.sin(a)*.1395,math.cos(a)*.1395,math.degrees(a))
    a=math.radians(140); T.put('brass',lathe([(0,0),(.010,0),(.0115,.003),(.0115,.012),(.010,.015),(0,.016)],0,30,lambda q,g:q*np.stack([1+.05*np.sin(g*15)]*3,1)*V(1,0,1)+q*V(0,1,0)),(math.sin(a)*(PR-.004),.0105,math.cos(a)*(PR-.004)),(90,140,0)); T.put('brass',hoop(.016,.0026,32),(math.sin(a)*(PR+.026),.0040,math.cos(a)*(PR+.026)))
    G=Hero('club_podium_glow',group='podium',seen=False)
    for i in range(16):
        a=(i+.5)/16*TAU; o=(math.sin(a)*(PR-.017),.0205,math.cos(a)*(PR-.017)); T.put('brass',lathe([(0,.002),(.0058,.0022),(.0066,0),(0,0)],0,18),o); G.put(BULB,ball(.0046,(1,1,1),14,9),(o[0],o[1]+.0042,o[2]),tint=flat(('ffc86a','ff7fae')[i%2],.62))
    # what turns: the cogwheel, and on it a lid of inlaid wood to dance on
    K=Hero('club_cog',group='podium'); K.reach=.04; n=30; g=[]
    for i in range(n):
        for d,r in((-.36,.1085),(-.25,PT+.0065),(.0,PT+.0080),(.25,PT+.0065),(.36,.1085)): a=(i+d)/n*TAU; g.append((math.cos(a)*r,math.sin(a)*r))
    laid(K,'brass',plate(g,.0165,.0022),.0245); K.put('brass',spin([(0,.0205),(.060,.0205),(.060,.026),(0,.026)]))
    K.put('brass',hoop(.1010,.0030,96),(0,.0412,0)); K.put(P,spin([(0,.0480),(.092,.0480),(.0960,.0466),(.0965,.0410),(0,.0410)]),tint=lambda p:np.outer(.86+.30*noise3(p*V(30,30,160),4),V(1,1,1))*np.where((np.floor(np.arctan2(p[:,0],p[:,2])/TAU*10+.05)%2<1)[:,None],col('7a4a30'),col('9a6a40')))
    laid(K,'brass',plate(star(.060,8,.52),.0009,.0003),.0477); laid(K,P,plate(star(.036,8,.52),.0009,.0003),.0482,tint=flat('8e2f44')); laid(K,'brass',plate(crescent(.0135),.0010,.0003),.0488)
    for i in range(10): a=i/10*TAU; laid(K,'brass',plate(star(.0062,5,.45),.0008,.0002),.0477,math.sin(a)*.079,math.cos(a)*.079,math.degrees(a))
    for i in range(6): a=(i+.5)/6*TAU; K.put('iron',lathe([(0,.0024),(.0032,.0022),(.0038,0),(0,0)],0,18),(math.sin(a)*.1065,.0405,math.cos(a)*.1065),tint=2.4)
def wheel(T,x,y,z,r,w,c,seed):
    # a cotton reel lying on its side, with thread still on it
    q=At(T,(x-w/2,y,z),0,0,-90); spool(q,0,0,0,r,w,c,34); T.put('brass',lathe([(0,.0040),(.0030,.0034),(.0042,.0012),(.0042,0),(0,0)],0,20),(x+math.copysign(w/2,x),y,z),(0,0,-90*math.copysign(1,x)))
def fogger():
    # built by mice out of a tin of soup. It looks along +Z, and whoever presses the button stands at -X
    T=Hero('club_fogger',group='fogger'); T.reach=.05; TIN_='c9ced6'
    for i,(x,z) in enumerate(((-1,-1),(1,-1),(-1,1),(1,1))): wheel(T,x*.0470,.0190,z*.0440,.0190,.0190,('8e2f44','24505a','d9a23c','6a3a72')[i],i)
    for z in(-.044,.044): pencil(T,(-.060,.019,z),(.060,.019,z),.0036,('c8942e','3f6f96')[z>0],False)
    # two ice cream sticks along, three matches across, all tied together
    for sx in(-1,1): T.put(P,stone((.0170,.0042,.150),40+sx,7,.8,.2),(sx*.0215,.0256,0),tint=long('d9b27a',2,.34,3+sx)); [T.put('rope',hoop(.0050,.0011,18,1),(sx*.0215,.0225,z),(90,0,0),(1.9,1,1)) for z in(-.0445,-.0415,.0415,.0445)]
    for i,z in enumerate((-.066,0,.062)): T.put(P,block((.066,.0040,.0040),1.4),(0,.0296,z),tint=long('e0c08a',0,.3,i)); T.put('red_cap',ball(.0036,(1.35,1,1),16,10),(.0345 if i%2 else -.0345,.0296,z))
    # a jar lid for the candles, so that nothing burns that should not
    T.put('brass',shell([(0,.0),(.0230,.0),(.0255,.0012),(.0262,.0050),(.0250,.0054),(.0242,.0020),(.0220,.0012),(0,.0012)],0,52),(0,.0278,.001),k=(1,1,1.38))
    # paper clips, bent until they held a tin
    for z in(-.0400,.0300):
        T.put('iron',rope([(-.0290,.0285,z),(-.0420,.0420,z),(-.0445,.0700,z),(-.0432,.0960,z),(-.0500,.1050,z)],.0021,30),tint=2.1); T.put('iron',rope([(.0290,.0285,z),(.0420,.0420,z),(.0445,.0700,z),(.0432,.0960,z),(.0500,.1050,z)],.0021,30),tint=2.1)
    # a matchbox on end, with a slanted cap for the button. Its striking side looks at the tin
    bx,bz=-.0830,-.0370; T.put(P,stone((.0330,.0540,.0520),51,10,.35,.12),(bx,.0275,bz),tint=lambda p:mix(np.outer(.86+.28*noise3(p*60,3),col('2f5f66')),col('e3c98f'),((np.abs(p[:,1])<.0175)&(np.abs(p[:,2])<.0195))*.9))
    T.put(P,plate(star(.0125,5,.45),.0012,.0004),(bx-.0170,.0265,bz),(0,-90,0),tint=flat('b8303c')); T.put(P,block((.052,.0050,.010),1),(bx,.0025,bz),(0,90,0),tint=long('4a2f22',0))
    q=At(T,(bx,.0585,bz),-90,55); q.put(P,stone((.0480,.0130,.0440),57,9,.5,.12),(0,-.0035,0),tint=grain('e3c98f',80,.28,4)); q.put('brass',lathe([(0,.0010),(.0190,.0014),(.0198,.0040),(.0190,.0066),(.0172,.0070),(.0162,.0052),(.0160,.0010)],0,56),(0,.0018,0)); [q.put('brass',ball(.0019,(1,.6,1),12,7),(sx*.0195,.0030,sz*.0180)) for sx in(-1,1) for sz in(-1,1)]
    T.put('ink',rope([(bx+.016,.020,bz),(bx+.030,.012,bz+.004),(-.034,.013,-.020),(-.026,.024,-.012)],.0015,26))
    # a needle for a mast, and a slice of slate for the sign on it
    T.put('brass',rope([(bx+.0130,.0300,bz-.012),(bx+.0130,.120,bz-.012),(bx+.0130,.2130,bz-.012)],lambda t:.0022-.0008*t,10)); T.put('red_cap',ball(.0046,(1,1,1),18,11),(bx+.0130,.2140,bz-.012))
    q=At(T,(bx+.0100,.1770,bz),-90,-4); q.put(P,stone((.0860,.0440,.0060),61,10,.7,.18),(0,0,0),tint=grain('241a2c',70,.35,5)); [q.put('brass',ball(.0021,(1,1,.6),12,7),(x*.0385,y*.0175,.0032)) for x in(-1,1) for y in(-1,1)]; q.put('rope',hoop(.0040,.0011,18,1),(-.012,.0225,-.0020),(0,0,90)); q.put('rope',hoop(.0040,.0011,18,1),(-.012,-.0225,-.0020),(0,0,90))
    for i in range(3): k=candles_[i]; CANDLES[:]=[k]*8; candle(T,i)
    # the tin, about its own middle, so that it may shake. The lathe's +Y is the way forward, its -Z is up
    B=Hero('club_fogger_tin',group='fogger'); B.reach=.05; R=.0400; L=.0580
    def dents(p,g):
        k=np.ones(len(p))
        for a0,y0,s,d in((2.3,.022,.020,.085),(-2.5,-.030,.016,.070),(1.2,-.012,.013,.055)): e=np.angle(np.exp(1j*(g-a0)))*R; k-=d*np.exp(-(e*e+(p[:,1]-y0)**2)/(s*s*.5))
        return p*np.stack([k,np.ones(len(p)),k],1)
    rings=[(R*(.965 if i%2 else .990),-L+.010+i*.0060) for i in range(4)]
    B.put(P,lathe([(0,-L+.004),(R*.88,-L+.004),(R*.92,-L),(R*1.03,-L),(R*1.05,-L+.003),(R*.99,-L+.007)]+rings+[(R*.98,-L+.034+i*.0052) for i in range(12)]+[(R*(.990 if i%2 else .965),L-.028+i*.0060) for i in range(4)]+[(R*.99,L-.006),(R*1.05,L-.003),(R*1.03,L),(R*.92,L),(R*.88,L-.004),(0,L-.004)],0,72,dents),(0,0,0),(90,0,0),tint=grain('a9b0bb',60,.34,6))
    # its label: green, cream, green, with peas on it and a thin line of gold
    for y0,y1,c,k in((-.0415,-.0300,'5f8a3f',1.006),(-.0300,.0020,'efdcb0',1.007),(.0020,.0135,'5f8a3f',1.006)): B.put(P,shell([(R*.985,y0)]+[(R*k,y0+(y1-y0)*i/6) for i in range(7)]+[(R*.985,y1)],0,72,dents),(0,0,0),(90,0,0),tint=grain(c,70,.26,2))
    for y in(-.0300,.0020): B.put('brass',shell([(R*.99,y-.0007),(R*1.012,y-.0007),(R*1.012,y+.0007),(R*.99,y+.0007)],0,72,dents),(0,0,0),(90,0,0))
    for y in(-.0357,.0077):
        for i in range(12): t=math.radians(-150+i*20); B.put(P,ball(.0030,(1,1,.6),10,6),(math.sin(t)*R*1.004,math.cos(t)*R*1.004,y),tint=flat('a6c46a'))
    # a funnel for a mouth, tied on
    B.put('brass',shell([(.0095,-.004),(.0112,-.004),(.0116,.010),(.0128,.018),(.0230,.036),(.0345,.050),(.0362,.0520),(.0356,.0545),(.0335,.0525),(.0215,.0375),(.0112,.0195),(.0100,.010)],0,64),(0,-.004,L),(82,0,0)); B.put('ink',lathe([(0,.0170),(.0106,.0170),(.0106,.0150),(0,.0150)],0,28),(0,-.004,L),(82,0,0)); [B.put('rope',hoop(.0124,.0016,30),(0,-.0045-.0004*i,L+.0035+.0028*i),(82+i*4,0,0)) for i in range(3)]
    # a straw from the back over the top, with its bend, down into the neck of the funnel
    pts=[(.012,.006,-L+.002),(.016,.010,-L-.018),(.021,.034,-L-.022),(.022,.0530,-L+.004),(.021,.0560,-.010),(.017,.0545,.030),(.010,.0440,.056),(.004,.0110,.0700)]
    sp_=spline(pts,112); rad=lambda t:.0050+(.0010*math.sin(t*330) if .24<t<.36 or .80<t<.90 else 0)
    for i in range(28): B.put(P,rope(sp_[i*4:i*4+5],lambda t,i=i:rad((i+t)/28)),tint=flat('c8323e' if i%2 else 'f2ead8'))
    [B.put('brass',hoop(.0056,.0016,24),(.012,.006,-L+.0005),(90,0,0))]
    # the gauge: a pocket watch that lost its hands but one. Towards whoever presses
    q=At(B,(-R*.975,.0100,.0290),-90,-12); q.put('brass',lathe([(0,-.004),(.0200,-.004),(.0222,-.001),(.0226,.0030),(.0214,.0056),(.0190,.0060),(.0182,.0042),(0,.0040)],0,56),(0,0,0),(90,0,0)); q.put('brass',hoop(.0060,.0014,22),(0,.0290,0),(90,0,0)); q.put('brass',lathe([(0,0),(.0034,0),(.0040,.002),(.0034,.0046),(0,.005)],0,18),(0,.0212,0))
    q.put(P,plate(disc(.0184,44),.0008,.0001),(0,0,.0036),tint=lambda p:mix(np.tile(col('f0e6cc'),(len(p),1)),col('c8323e'),0*p[:,0]))
    for t in np.linspace(-2.1,2.1,11): q.put('ink',block((.0010,.0036,.0004),.3),(math.sin(t)*.0150,math.cos(t)*.0150,.0045),(0,0,-math.degrees(t)))
    for a0,a1,c in((-2.1,-.55,'6a8fae'),(-.50,.95,'5f9a4a'),(1.0,2.1,'c8323e')): w=np.linspace(a0,a1,16); q.put(P,plate([(math.sin(t)*.0122,math.cos(t)*.0122) for t in w]+[(math.sin(t)*.0098,math.cos(t)*.0098) for t in w[::-1]],.0004,.0001),(0,0,.0043),tint=flat(c))
    N=Hero('club_fogger_needle',group='fogger'); N.put('red_cap',plate([(-.0012,-.0045),(.0012,-.0045),(.0003,.0142),(-.0003,.0142)],.0007,.0002)); N.put('brass',ball(.0024,(1,1,.6),16,9),(0,0,.0007))
    # the valve, a thimble that hops when the pressure is up. From its own foot
    H_=Hero('club_fogger_lid',group='fogger'); H_.put('brass',lathe([(0,.0004),(.0100,.0004),(.0112,0),(.0116,.0016),(.0104,.0030),(.0098,.0100),(.0086,.0165),(.0060,.0196),(0,.0204)],0,52,lambda q,g:q*np.stack([1-.022*(np.sin(g*20)*np.sin(q[:,1]*1300)>.35)*(q[:,1]>.004)]*3,1)*V(1,0,1)+q*V(0,1,0)))
    # what one presses, and what says so
    B_=Hero('club_fogger_button',group='fogger',seen=False); B_.put(LIT,lathe([(0,.0118),(.0070,.0114),(.0122,.0094),(.0150,.0058),(.0154,.0020),(.0152,-.002),(0,-.002)],0,56),tint=flat('ff1410',.46))
    S=Hero('club_fogger_sign',group='fogger',seen=False); r_=.0021; c='ff5aa8'
    for pts in([(-.0105,-.0110,0),(-.0105,.0110,0),(.0030,.0110,0)],[(-.0105,.0010,0),(-.0005,.0010,0)]): S.put(LIT,rope(pts,r_),(-.0215,0,0),tint=flat(c,.5))
    S.put(LIT,hoop(1,.0021/.0095,44),(0,0,0),(90,0,0),(.0088,.0112,.0095),tint=flat('ffd25a',.5))
    w=np.linspace(.75,1.68-TAU,26); S.put(LIT,rope([(math.sin(t)*.0088,math.cos(t)*.0112,0) for t in w]+[(.0092,-.0010,0),(.0015,-.0010,0)],r_),(.0235,0,0),tint=flat('58d8ff',.5))
    A=Hero('club_fogger_arrow',group='fogger',seen=False)
    for pts in([(0,0,0),(0,-.0200,0),(0,-.0400,0)],[(-.0120,-.0290,0),(0,-.0415,0),(.0120,-.0290,0)]): A.put(LIT,rope(pts,.0021),tint=flat('ff2a18',.5))
def popper():
    # the gun carriage: two coat buttons, two matches, a cork so it does not run off
    T=Hero('club_popper',group='popper'); T.reach=.05; y=.056
    for s in(-1,1):
        q=At(T,(s*.0480,.0420,0),0,0,0); q.put(P,lathe([(0,-.0026),(.030,-.0026),(.0335,-.0052),(.0405,-.0050),(.0420,-.0018),(.0420,.0018),(.0405,.0050),(.0335,.0052),(.030,.0026),(0,.0026)],0,60),(0,0,0),(0,0,90),tint=grain('8e2f44',60,.35,s+3)); [q.put('ink',lathe([(0,-.0029),(.0036,-.0029),(.0040,-.0022),(.0040,.0022),(.0036,.0029),(0,.0029)],0,16),(0,math.sin(a)*.0115,math.cos(a)*.0115),(0,0,90)) for a in np.arange(4)*TAU/4+.785]; q.put('brass',lathe([(0,.0095),(.0040,.0085),(.0055,.0050),(.0055,0),(0,0)],0,20),(0,0,0),(0,0,-90*s))
        T.put(P,rope([(s*.0330,.0600,.0220),(s*.0335,.0560,0),(s*.0320,.0260,-.0450),(s*.0300,.0060,-.0800)],.0058,24),tint=long('d2a468',2)); T.put('red_cap',ball(.0085,(1,1,1.2),18,11),(s*.0330,.0605,.0270)); T.put('brass',hoop(.0068,.0016,20),(s*.0335,.0560,0),(90,0,0))
    T.put('brass',rope([(-.050,.042,0),(.050,.042,0)],.0034)); T.put('brass',rope([(-.036,.0560,0),(.036,.0560,0)],.0030)); T.put('brass',rope([(-.0310,.0150,-.0640),(.0310,.0150,-.0640)],.0026)); T.put(P,lathe([(0,0),(.0120,0),(.0132,.004),(.0140,.020),(.0125,.0235),(0,.0240)],0,30),(.0,0,.0560),(0,0,0),tint=grain('b98d5c',110,.4,2)); T.put('rope',rope([(-.036,.044,.004),(-.020,.030,.034),(0,.0215,.046),(.020,.030,.034),(.036,.044,.004)],.0014,26))
    # the tube, about its own pivot, along +Z: striped paper, gold ends, stars
    A=Hero('club_popper_tube',group='popper'); A.reach=.04; tw=lambda p:np.floor((np.arctan2(p[:,0],p[:,2])/TAU*4-p[:,1]*17)%2)
    A.put(P,lathe([(0,-.0440),(.0150,-.0440),(.0220,-.0400)]+[(.0235+.0095*t,-.030+.125*t) for t in np.linspace(0,1,34)]+[(.0312,.0962),(.0285,.0940),(.0250,.030),(0,.030)],0,96),(0,0,0),(90,0,0),tint=lambda p:np.where((tw(p)<1)[:,None],col('e8c25c'),col('3f7f8c'))*(.90+.18*noise3(p*70,4))[:,None]*np.where((p[:,1]>.02)&(np.hypot(p[:,0],p[:,2])<.0292)&(p[:,1]<.094),.35,1.)[:,None])
    for z,r in((-.0395,.0222),(.0930,.0330),(.0040,.0262)): A.put('brass',hoop(r,.0026,56),(0,0,z),(90,0,0))
    for i in range(9): a=i*2.4; z=-.024+i*.0125; r=.0240+(z+.03)*.0755; A.put('brass',plate(star(.0052,5,.45),.0008,.0003),(math.sin(a)*r,math.cos(a)*r,z),rot(0,0,0) if 0 else np.stack([V(math.cos(a),-math.sin(a),0),V(0,0,1),V(math.sin(a),math.cos(a),0)],1))
    # what keeps it all in until it does not: tissue paper, gathered and tied
    Q=Hero('club_popper_paper',group='popper'); Q.put(P,lathe([(.0322,-.004),(.0322,.0010),(.0260,.0075),(.0120,.0125),(.0050,.0160),(.0040,.0190),(.0120,.0280),(.0135,.0290),(.0050,.0215),(0,.0215)],0,60,lambda q,g:q*np.stack([1+.09*np.sin(g*14)*sm(-.002,.008,q[:,1])]*3,1)*V(1,0,1)+q*V(0,1,0)),(0,0,.0950),(90,0,0),tint=grain('e0708c',80,.30,2)); Q.put('rope',hoop(.0052,.0014,20),(0,0,.1130),(90,0,0))
    # the string and its ring, from where they leave the tube
    S=Hero('club_popper_string',group='popper'); S.put('rope',rope([(0,0,0),(0,-.004,-.016),(0,-.011,-.032)],.0014,16)); S.put('brass',hoop(.0105,.0019,34),(0,-.0205,-.0375),(0,0,90)); S.put('red_cap',ball(.0034),(0,-.0095,-.0325))
for f in(podium,fogger,popper):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('clubtoys')
