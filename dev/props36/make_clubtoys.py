# What there is to play with in the Squeakeasy: a turning podium, a teapot full of fog, a party popper on wheels.
# Each has its foot at the origin and looks along +Z. Where they stand: club_plan.py
import sys,os; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'make_club.py'),encoding='utf8').read().split('def passage()')[0])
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
def teapot():
    T=Hero('club_teapot',group='teapot'); T.reach=.06; blue='3f6f96'
    ringed=lambda p:mix(np.outer(1-.09+.18*noise3(p*50,3),col('efe4cb')),col(blue),((np.abs(p[:,1]-.0205)<.0016)|(np.abs(p[:,1]-.0905)<.0016)|(np.abs(p[:,1]-.0865)<.0007))*.95)
    T.put(GLAZE,lathe([(0,.002),(.046,.002),(.062,.006),(.082,.0125),(.0865,.0150),(.0850,.0165),(.064,.0105),(.044,.0065),(0,.0065)],0,72,lambda q,g:q*np.stack([1+.022*np.sin(g*12)*sm(.055,.085,np.hypot(q[:,0],q[:,2]))]*3,1)*V(1,0,1)+q*V(0,1,0)),tint=lambda p:mix(np.outer(.92+.16*noise3(p*50,5),col('efe4cb')),col(blue),(np.hypot(p[:,0],p[:,2])>.079)*.9))
    T.put(GLAZE,lathe([(0,.0065),(.036,.0065),(.0375,.011),(.0350,.014),(.050,.022),(.0635,.036),(.0680,.052),(.0640,.069),(.0525,.083),(.0410,.0905),(.0385,.0945),(.0370,.0950),(.034,.092),(0,.090)],64,76),tint=ringed)
    T.put(GLAZE,rope([(0,.036,.050),(0,.043,.076),(0,.058,.0920),(0,.0780,.0990),(0,.0920,.1080)],lambda t:.0210-.0125*sm(0,.8,t)+.0014*sm(.9,1,t),40),tint=lambda p:mix(np.outer(.92+.16*noise3(p*50,6),col('efe4cb')),col(blue),(p[:,1]>.0880)*.9)); T.put('ink',ball(.0078,(1,.35,1),20,10),(0,.0924,.1083),(38,0,0))
    T.put(GLAZE,rope([(0,.078,-.050),(0,.0900,-.074),(0,.0860,-.100),(0,.062,-.1040),(0,.040,-.087),(0,.033,-.058)],lambda t:.0066+.0016*math.sin(t*math.pi),44),tint=ringed)
    # moons and stars around the belly, a gauge for no reason, and rivets where it was mended
    rad=lambda y:float(np.interp(y,[.036,.052,.069,.083],[.0635,.0680,.0640,.0525]))
    for i in range(14):
        a=i/14*TAU
        if min(abs(a),TAU-a)<.30 or abs(a-math.pi)<.3: continue
        y=.052+.009*(-1)**i; r=rad(y)+.0002; q=At(T,(math.sin(a)*r,y,math.cos(a)*r),math.degrees(a),math.degrees(math.atan2(rad(y+.004)-rad(y-.004),.008))); q.put(GLAZE,plate((crescent if i%2 else (lambda r:star(r,5,.45)))(.0072),.0011,.0004),tint=flat(blue if i%2 else GILT))
    b=math.radians(118); q=At(T,(math.sin(b)*.0655,.060,math.cos(b)*.0655),118,-6); q.put('brass',lathe([(0,0),(.0150,0),(.0162,.002),(.0156,.0058),(.0136,.0062),(.0130,.0046),(0,.0046)],0,40),(0,0,0),(90,0,0)); q.put(P,plate(disc(.0128,36),.0006,.0001),(0,0,.0046),tint=flat('f0e6cc')); [q.put('ink',block((.0008,.0026,.0004),.3),(math.sin(t)*.0104,math.cos(t)*.0104,.0053),(0,0,-math.degrees(t))) for t in np.linspace(-2.1,2.1,9)]; q.put('red_cap',plate([(-.0007,-.002),(.0007,-.002),(.0002,.0092),(-.0002,.0092)],.0005,.0001),(0,0,.0054),(0,0,-72)); q.put('brass',ball(.0016,(1,1,.6),12,7),(0,0,.0058))
    # a label hung around its neck, for the side everybody comes from
    c=math.radians(-TEA[2]+8); q=At(T,(math.sin(c)*.0695,.0520,math.cos(c)*.0695),-TEA[2]+8,-3); q.put(P,plate([(-.0255,-.0125),(.0255,-.0125),(.0255,.0095),(.0215,.0135),(-.0215,.0135),(-.0255,.0095)],.0012,.0004),tint=grain('d9bd86',90,.22,3)); [q.put('rope',rope([(s*.0205,.0108,.0014),(s*.0195,.022,-.0030),(s*.016,.0345,-.0165),(s*.010,.0405,-.0275)],.0007,20)) for s in(-1,1)]
    # the lid, which rattles, and the button on it. Both from their own foot
    L=Hero('club_teapot_lid',group='teapot'); L.put(GLAZE,lathe([(0,0),(.0355,0),(.0385,.0014),(.0380,.0040),(.0330,.0085),(.0270,.0112),(0,.0112)],0,64),tint=lambda p:mix(np.outer(.92+.16*noise3(p*50,8),col('efe4cb')),col(blue),((p[:,1]<.0043)&(np.hypot(p[:,0],p[:,2])>.034))*.9)); L.put('brass',lathe([(0,.0100),(.0280,.0104),(.0292,.0125),(.0290,.0162),(.0268,.0176),(.0256,.0165),(.0252,.0120),(0,.0120)],0,60)); [L.put('brass',ball(.0018,(1,.7,1),12,7),(math.sin(a)*.0274,.0175,math.cos(a)*.0274)) for a in np.arange(10)/10*TAU]
    B=Hero('club_teapot_button',group='teapot',seen=False); B.put(LIT,lathe([(0,.0145),(.010,.0142),(.0180,.0122),(.0228,.0082),(.0240,.0040),(.0238,-.004),(0,-.004)],0,56),tint=flat('ff3a34',.40))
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
for f in(podium,teapot,popper):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('clubtoys')
