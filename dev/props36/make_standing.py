# Three things that stand on the floor: the stand of the aquarium, the pedestal and frame of the hourglass, the stool.
# Their outlines are those of the older models, since people bump into them, sit on them and turn them.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
gold=lambda s,a='dca648',b='8e5a22':(lambda p:mix(flatc(p,a),flatc(p,b),sm(.48,.85,noise3(p*V(34,34,34)+s,s)))*(.86+.24*noise3(p*240,s+2))[:,None])
TWICE=full
def shining(q,a): q.extra=np.full(len(q.v),a); return q          # how much of painted_glow glows
def rows_(P,step=.006):
    # an outline with enough rings for what is carved into it
    o=[]
    for a,b in zip(P[:-1],P[1:]): a,b=V(*a),V(*b); n=max(1,int(np.linalg.norm(b-a)/step)); o+=[tuple(a+(b-a)*i/n) for i in range(n)]
    return o+[tuple(P[-1])]
def aquarium():
    # the glass is a ball of .51 around y 1.13; it rests in the ring of waves
    T=Shape('aquarium_stand'); T.reach=.09; B='brass'
    for i in range(3):
        a=PI+i*TAU/3; d=V(math.sin(a),0,math.cos(a)); e=V(math.cos(a),0,-math.sin(a)); W=lambda r,y,s=0:d*r+e*s+V(0,y,0)
        # a leg like a long stalk of kelp: out of a shell, in at the waist, out to the ring
        leg=[W(.392,.050),W(.352,.100),W(.270,.168),W(.205,.245),W(.170,.345),W(.160,.440),W(.190,.530),W(.245,.625),W(.318,.712),W(.380,.778)]
        T.add(B,sweep(leg,lambda t:np.concatenate([circ(1,20)])*V(.0185-.006*math.sin(PI*t)+.003*math.cos(t*TAU*9)*(.2<t<.8),.0150-.004*math.sin(PI*t)),90,tuple(d)),gold(i))
        T.add('copper',sweep([q+d*.0135*(1 if k<5 else 1) for k,q in enumerate(leg)],lambda t:boxy(.0060*(1-.5*abs(t*2-1)),.0045,10,3.),80,tuple(d)),'c07a4a')
        # its foot: a scallop shell lying on its back, with a pearl
        def shell_(u,v,d=d,e=e): g=(u-.5)*2.35; r=.078*(1-.06*abs(math.sin(u*PI*9)))*v; x,z=math.sin(g)*r,math.cos(g)*r; return W(.372+z,.0045+.030*(1-v**1.6)+.0060*math.cos(u*TAU*9)*v+.012*max(0,v-.85)/.15*.5,x)
        T.add(B,sheet(90,14,shell_,(0,1,0),True),gold(i+4,'e6b458','8a5622')); T.add(B,at(ball(1,(.030,.018,.026),20,12),W(.378,.020)),gold(i)); T.add('ivory',ball(.0115,(1,.9,1),20,14),'f4ead8',tuple(W(.402,.044)))
        # leaves that left the stalk, and curled ends under the ring
        for t,s,l in((.30,1,.085),(.36,-1,.075),(.66,1,.090),(.72,-1,.080)):
            q=spline(leg,40)[int(t*40)]; T.add(B,at(at(leafy(l,l*.30,1.0,.28,.05,6,16,lambda v:math.sin(PI*min(v**.62,1))**.8),(0,0,0)),q,aim(d*(.9 if t<.5 else .6)+e*s*.9+V(0,.55,0))),gold(i+7,'d8a646','7a8a4a'))
        for s in(-1,1): T.add(B,sweep([W(.318,.712),W(.348,.735,s*.040),W(.362,.752,s*.090),W(.352,.744,s*.122),W(.342,.726,s*.118),W(.346,.720,s*.100)],lambda t:circ(.0082-.0045*t,12),40),gold(i+2)); T.add(B,ball(.0068,(1,1,1),14,10),gold(1),tuple(W(.346,.722,s*.098)))
    # the ring: a crest of waves running around under the glass
    def crest(p,a): w=a*18/1.; up=sm(.795,.818,p[:,1]); r=1+.004*np.sin(w)*up; return p*np.stack([r,np.ones(len(p)),r],1)+V(0,1,0)*(.0075*np.sin(w+.7*np.sin(w))*up)[:,None]
    T.add(B,shell(rows_([(.376,.786),(.388,.776),(.400,.778),(.4085,.788),(.4040,.797),(.4100,.806),(.4115,.818),(.4055,.826),(.3970,.824),(.3900,.814),(.3800,.800),(.376,.786)],.004),0,216,crest),gold(3)); T.add('copper',hoop(.4075,.0042,120,.9),'c07a4a',(0,.7975,0))
    for j in range(18): a=(j+.18)*TAU/18; T.add(B,ball(.0052,(1,1,1),12,8),'f0cc70',(math.sin(a)*.4125,.8015,math.cos(a)*.4125))
    # the waist: three stalks held by a rope of copper; on a cushion below the glass lies a snail's house
    for y,r in((.428,.1640),(.446,.1660)): 
        for q in laid([(math.cos(t)*r,y,math.sin(t)*r) for t in np.arange(90)*TAU/90],.0115,.052,True): T.add('copper',q,gold(6,'c88450','7a4426'))
    T.add('wood_dark',lathe([(0,.424),(.140,.424),(.150,.430),(.150,.442),(.140,.448),(0,.448)],14,60),grain('6a4226','41281a',2)); T.add('plum',lathe([(0,.478),(.030,.476),(.050,.466),(.056,.456),(.050,.448),(0,.448)],26,44,lambda p,a:p*np.stack([1+.05*np.cos(a*4)*sm(.02,.05,np.hypot(p[:,0],p[:,2]))]*3,1)*V(1,0,1)+p*V(0,1,0)),cloth('8a4f92','54305c',2))
    sn=[]; 
    for t in np.linspace(0,1,70): a=t*TAU*2.6; r=.0245*(1-t)**1.1+.0005; sn.append((math.cos(a)*r,.486+.0150*t*1.2,math.sin(a)*r))
    T.add('ivory',sweep(sn,lambda t:circ(.0108*(1-t)**.9+.0008,14)),lambda p:mix(flatc(p,'f0e0c0'),flatc(p,'c07a5a'),sm(.2,.9,np.sin(p[:,0]*420+p[:,2]*330)))*(.9+.2*noise3(p*90,2))[:,None])
    # the lower shelf: old planks in a hoop of brass, a compass rose let into them
    T.add(B,hoop(.302,.0095,110,1.05),gold(5),(0,.106,0))
    for k in range(7):
        x0,x1=-.292+k*.0834,-.292+(k+1)*.0834-.0022; f=lambda u,v,x0=x0,x1=x1:(lambda x:(x,.1165-.0016*(2*u-1)**8,(v*2-1)*math.sqrt(max(.296**2-x*x,0))))(x0+(x1-x0)*u); T.add('wood_dark',sheet(8,44,f,(0,1,0)),grain('7c4e2e','4a2c1a',k)); g=lambda u,v,x0=x0,x1=x1:(lambda x:(x,.0955,(v*2-1)*math.sqrt(max(.296**2-x*x,0))))(x0+(x1-x0)*u); T.add('wood_dark',sheet(4,20,g,(0,-1,0)),'4a2c1a')
    up=rot(-90)
    T.add(B,at(plate(star(.115,8,.34),.0022,.0008),(0,.1160,0),up),gold(8)); T.add('copper',at(plate(star(.072,8,.42),.0018,.0007),(0,.1178,0),up@rot(0,0,22.5)),'c88450'); T.add(B,at(ring_z(.125,.0016,70),(0,.1168,0),up),'e0ac45'); T.add(B,ball(1,(.014,.006,.014),20,10),'f0cc70',(0,.1190,0))
    # the collar at the top: a rope of copper between two lips of brass
    T.add(B,shell([(.243,1.560),(.252,1.556),(.2575,1.562),(.2575,1.572),(.2500,1.580),(.243,1.578),(.243,1.560)],24,110),gold(9))
    for q in laid([(math.cos(t)*.2475,1.5870,math.sin(t)*.2475) for t in np.arange(120)*TAU/120],.0095,.046,True): T.add('copper',q,gold(6,'c88450','7a4426'))
    T.add(B,hoop(.2470,.0052,110,.9),gold(9),(0,1.6005,0))
    for j in range(12): a=j*TAU/12; T.add(B,at(plate(crescent(.0078,16) if j%2 else star(.0078,5,.46),.0024,.0008),(math.sin(a)*.2565,1.567,math.cos(a)*.2565),aim((math.sin(a),0,math.cos(a)))),'f0cc70')
    place('props/aquarium','Visual/Stand','aquarium_stand')
# ---------------- the hourglass (props/hourglass.gd): turns about X at y 1.12, needs a free circle of .43 around that, and stands on .7335
def hourglass():
    T=Shape('hourglass_pedestal'); T.reach=.08; M_='painted_stone'
    st=lambda s,k=1.:full(lambda p:k*(mix(mix(flatc(p,'8f8494'),flatc(p,'645b70'),sm(.35,.75,noise3(p*9,s))),flatc(p,'c0b2ba'),.55*sm(.55,.8,noise3(p*V(21,21,21),s+2)))*(.84+.26*noise3(p*85,s+4))[:,None]*(.70+.30*sm(0,.06,p[:,1]))[:,None]))
    def oct_(k): return lambda p,a:p*np.stack([1/np.maximum(np.cos((a+PI/8)%(PI/4)-PI/8),.9)**k]*3,1)*V(1,0,1)+p*V(0,1,0)
    chip=lambda p:p+.0026*(np.stack([noise3(p*17,i+3) for i in range(3)],1)-.5)*2
    # two worn steps, eight-sided, and a shaft that turns like a shell as it rises
    T.add(M_,lathe(rows_([(0,0),(.190,0),(.198,.006),(.200,.030),(.194,.046),(.180,.054),(.172,.056),(.172,.076),(.164,.090),(.148,.098),(0,.098)],.006),0,112,lambda p,a:chip(oct_(1)(p,a))),st(1))
    def twist(p,a):
        y=p[:,1]; k=sm(.115,.18,y)*sm(.585,.52,y); w=np.cos(8*a-y*9.5); flute=.012*k*(np.abs(w)**.6*np.sign(w)); r=1+flute/np.maximum(np.hypot(p[:,0],p[:,2]),.02); return chip(p*np.stack([r,np.ones(len(p)),r],1))
    T.add(M_,lathe(rows_([(.146,.092),(.142,.104),(.132,.112),(.128,.122),(.136,.132),(.134,.142),(.124,.160),(.1185,.220),(.1135,.320),(.1115,.420),(.1135,.510),(.1185,.555),(.126,.570),(.122,.580),(.128,.592)],.0055),0,176,twist),st(4,1.06))
    for y,r in((.1265,.1330),(.5745,.1275)): T.add('painted_brass',hoop(r,.0055,90,.9),TWICE(gold(2)),(0,y,0))
    # a capital of leaves carries the slab
    for i in range(16):
        a=i*TAU/16; d=V(math.sin(a),0,math.cos(a)); l=.088 if i%2==0 else .070; T.add(M_,at(leafy(l,.044,-.95 if 0 else -1.10,.24,.02,8,16,lambda v:math.sin(PI*min(.16+.84*v**.9,1))**.75),d*.121+V(0,.582,0),rot(0,math.degrees(a))@rot(-62 if i%2==0 else -74)),full(lambda p:mix(flatc(p,'a79aa6'),flatc(p,'7f8a72'),.5*sm(.4,.7,noise3(p*30,3)))*(.72+.45*sm(.58,.66,p[:,1]))[:,None]))
    T.add(M_,lathe(rows_([(0,.640),(.150,.640),(.166,.645),(.170,.652),(.168,.660),(.182,.668),(.198,.678),(.2025,.690),(.2025,.708),(.196,.720),(.184,.725),(0,.725)],.006),0,112,lambda p,a:chip(oct_(1)(p,a))),st(6,1.08))
    # the moon goes around the edge of the slab: a phase on each of its eight sides, full at the front
    for i in range(8):
        a=i*TAU/8; d=V(math.sin(a),0,math.cos(a)); R=rot(0,math.degrees(a)); o=d*.2035+V(0,.699,0); T.add(M_,at(turnz(lathe([(0,.0004),(.0150,.0004),(.0172,.0030),(.0188,.0026),(.0196,-.003)],20,36)),o,R),full(lambda p:flatc(p,'4c4458'))); k=[1.,.7,.0,-.7,-1.,-.7,0,.7][i]; r=.0140
        # lit from the side it grows on
        s=1 if 1<=i<=3 else -1; x=np.linspace(-PI/2,PI/2,22); lit=[(s*math.cos(t)*r,math.sin(t)*r) for t in x]+[(-s*k*math.cos(t)*r*.98,math.sin(t)*r) for t in x[::-1][1:-1]]
        if i!=4: T.add('painted_brass',at(plate(lit if s>0 else lit[::-1],.0042,.0014),o,R),TWICE(gold(3,'f0cc78','c08a3a')))
    # day on one side of the shaft, night on the other: small, in brass, let into the stone
    for s,sh in((1,0),(-1,1)):
        o=V(0,.365,s*.1225); R=rot(0,0 if s>0 else 180)
        if sh: T.add('painted_silver',at(plate(crescent(.030,36,.80,.42),.0060,.0020),o,R),full(lambda p:flatc(p,'c8d0e6'))); T.add('painted_silver',at(plate(star(.010,5,.46),.0050,.0016),o+V(-.012,.001,0),R),full(lambda p:flatc(p,'c8d0e6')))
        else:
            T.add('painted_brass',at(turnz(lathe([(0,.0090),(.0080,.0082),(.0135,.0058),(.0160,.0020),(.0165,-.006)],24,36)),o,R),TWICE(gold(3,'f0cc78','c08a3a')))
            for i in range(16): a=i*TAU/16; c_,s_=math.cos(a),math.sin(a); l=(.040,.030)[i%2]; T.add('painted_brass',at(sweep([(c_*(.0195+(l-.0195)*t)-s_*.0018*math.sin(t*6)*(i%2==0),s_*(.0195+(l-.0195)*t)+c_*.0018*math.sin(t*6)*(i%2==0),.0015) for t in np.linspace(0,1,9)],lambda t:boxy(max(.0006,.0056*(1-t)),.0050,10,3.),0,(0,0,1)),o,R),TWICE(gold(5)))
    # brass plate, and two arms like the necks of swans, each with a leaf where it bends
    T.add('painted_brass',lathe(rows_([(0,.7335),(.118,.7335),(.126,.7325),(.130,.7285),(.136,.7275),(.139,.7245),(.139,.7230)],.006),0,96,lambda p,a:p-V(0,1,0)*(.0010*np.cos(a*24)*sm(.085,.115,np.hypot(p[:,0],p[:,2]))*(p[:,1]>.730))[:,None]),TWICE(gold(1)))
    for s in(-1,1):
        arm=[(s*.128,.727,0),(s*.160,.731,0),(s*.196,.748,0),(s*.236,.800,0),(s*.251,.880,0),(s*.238,.965,0),(s*.229,1.045,0),(s*.2325,1.105,0)]; T.add('painted_brass',sweep(arm,lambda t:circ(.0135-.0062*sm(0,.6,t)+.0014*sm(.85,1,t),18)*V(1,1.12),60,(0,0,1)),TWICE(gold(2)))
        T.add('painted_brass',sweep([(s*.249,.895,0),(s*.272,.926,0),(s*.285,.962,0),(s*.276,.990,0),(s*.261,.985,0),(s*.258,.968,0),(s*.267,.962,0),(s*.271,.970,0)],lambda t:circ(.0066-.0034*t,12),44),TWICE(gold(3)))
        for z in(-1,1): T.add('painted_brass',at(leafy(.062,.020,.9,.25,.03,6,12),(s*.244,.845,z*.006),aim((s*.30,1.,z*.42))),TWICE(gold(4,'e6b85c','8a7a3a')))
        for q,r in(((s*.160,.731,0),.0172),((s*.2305,1.040,0),.0108)): T.add('painted_brass',ball(r,(1,.8,1),18,12),TWICE(gold(2)),q)
        T.add('painted_brass',at(lathe([(0,.0170),(.010,.0165),(.0145,.013),(.0155,.009),(.0215,.007),(.0235,.002),(.0235,-.004),(.0200,-.008),(0,-.009)],34,36),(s*.2315,1.12,0),rot(0,0,-s*90)),TWICE(gold(2))); T.add('painted_brass',at(plate(star(.0120,8,.5),.0020,.0008),(s*.2475,1.12,0),rot(0,90*s)),TWICE(gold(3,'f6d88a','d8a850')))
    place('props/hourglass','Visual/Foot','hourglass_pedestal')
def frame():
    # what turns with the glass: the sun's end in brass (up by day), the moon's in silver. The glass is .262 high either way and .1125 wide
    T=Shape('hourglass_frame',group='frame'); T.reach=.03; silver=lambda p:mix(flatc(p,'c2cbe0'),flatc(p,'7c86a4'),sm(.50,.85,noise3(p*40,3)))*(.88+.22*noise3(p*240,4))[:,None]
    for e in(1,-1):
        mat,c='painted_brass' if e>0 else 'painted_silver',TWICE(gold(1) if e>0 else silver); F=(lambda q:q) if e>0 else (lambda q:at(q,(0,0,0),rot(180)))
        def petals(p,a): r=np.hypot(p[:,0],p[:,2]); return p+V(0,1,0)*(.0018*np.abs(np.sin(a*8))**.8*sm(.055,.075,r)*sm(.142,.125,r)*(p[:,1]>.298))[:,None]
        T.add(mat,F(lathe(rows_([(0,.306),(.050,.306),(.120,.3035),(.143,.302),(.1505,.2975),(.1530,.291),(.1500,.2855),(.1430,.2835),(.1410,.2790),(.1450,.2745),(.1435,.2690),(.1360,.2660),(.1000,.2650),(.0880,.2640),(.0850,.2560),(.0800,.2480),(.0745,.2475),(.0725,.262),(.040,.2635),(0,.2635)],.0045),0,112,petals)),c)
        for q in laid([(math.cos(t)*.1510,.2910*e,math.sin(t)*.1510) for t in np.arange(100)*TAU/100],.0075,.036,True): T.add(mat,q,c)
        T.add(mat,F(lathe(rows_([(.032,.304),(.026,.309),(.016,.312),(.011,.3165),(.0135,.320),(.010,.3235),(0,.3235)],.003),0,32)),c)
    T.add('painted_glow',shining(ball(1,(.0205,.0205,.0120),28,18),.55),full(lambda p:mix(flatc(p,'ffc65c'),flatc(p,'ffe9a8'),sm(.335,.365,p[:,1]))),(0,.345,0))
    for i in range(16):
        a=i*TAU/16; c_,s_=math.cos(a),math.sin(a); l=.0370 if i%2==0 else .0300
        if .345+s_*l>.3175: T.add('painted_brass',sweep([(c_*(.0190+(l-.0190)*t)-s_*.0016*math.sin(t*6)*(i%2==0),.345+s_*(.0190+(l-.0190)*t)+c_*.0016*math.sin(t*6)*(i%2==0),0) for t in np.linspace(0,1,9)],lambda t:boxy(max(.0006,.0074*(1-t)),.0050,12,3.),0,(0,0,1)),TWICE(gold(5,'f2d080','c88f3c')))
    T.add('painted_glow',shining(at(plate(crescent(.0300,40,.80,.40),.0110,.0036),(-.003,-.346,-.0055)),.40),full(lambda p:flatc(p,'dfe9ff'))); T.add('painted_silver',at(plate(star(.0085,5,.46),.0050,.0014),(.0130,-.346,-.0025)),TWICE(silver))
    # four posts like twisted sweets, held in the middle by the hoop it turns in
    for i in range(4):
        a=PI/4+i*PI/2; x,z=math.sin(a)*.128,math.cos(a)*.128; half=[(.0040,.268),(.0098,.2655),(.0102,.2560),(.0062,.2490),(.0060,.2400),(.0092,.2310),(.0092,.2230),(.0064,.2140),(.0070,.2000),(.0072,.1100),(.0070,.0480),(.0095,.0360),(.0066,.0260),(.0068,.0180),(.0108,.0120),(.0120,0)]
        tw=lambda p,g:(lambda k:p*np.stack([k,np.ones(len(p)),k],1))(1+.17*np.cos(3*g-p[:,1]*150)*sm(.046,.060,np.abs(p[:,1]))*sm(.206,.192,np.abs(p[:,1])))
        T.add('painted_brass',at(lathe(rows_(half+[(r,-y) for r,y in half[::-1][1:]],.0035),0,26,tw),(x,0,z)),TWICE(gold(i))); T.add('painted_brass',cord([(math.sin(a)*.136,-.006,math.cos(a)*.136),(math.sin(a)*.190,-.006,math.cos(a)*.190)],.0046,8,12),TWICE(gold(2))); T.add('painted_brass',ball(.0066,(1,1,1),14,10),TWICE(gold(2)),(math.sin(a)*.164,-.006,math.cos(a)*.164))
    T.add('painted_brass',shell(rows_([(.1840,-.0110),(.1960,-.0110),(.1988,-.0085),(.1975,-.0060),(.1988,-.0032),(.1960,-.0010),(.1840,-.0010),(.1820,-.0030),(.1820,-.0085),(.1840,-.0110)],.003),0,128),TWICE(gold(2)))
    # hours on its side, longer at the quarters
    for i in range(24): a=(i+.5)*TAU/24; T.add('painted_brass',ball(.0022 if i%6 else .0036,(1,1,1),10,7),TWICE(gold(3,'f6d88a','d8a850')),(math.sin(a)*.1985,-.0060,math.cos(a)*.1985))
    for s in(-1,1): T.add('painted_brass',sweep([(s*.196,-.005,0),(s*.210,-.001,0),(s*.228,0,0)],lambda t:circ(.0068-.0012*math.sin(PI*t),14),10),TWICE(gold(2)))
    T.add('painted_brass',sweep([(math.cos(t)*.0205,0,math.sin(t)*.0205) for t in np.arange(44)*TAU/44],lambda t:circ(.0054,12),0,None,False,True),TWICE(gold(2))); place('props/hourglass','Visual/Glass/Cradle','hourglass_frame')
def starring():
    # stars that go around with the day; the large one leads (props/hourglass.gd turns it)
    T=Shape('hourglass_stars',group='stars'); T.reach=.02; T.add('painted_brass',shell(rows_([(.1850,.0006),(.1950,.0006),(.1965,.0020),(.1965,.0065),(.1950,.0080),(.1850,.0080),(.1835,.0065),(.1835,.0020),(.1850,.0006)],.003),0,128),TWICE(gold(7,'d8a248','a06c30')))
    for i in range(16):
        a=i*TAU/16; big=i==0; r=.0225 if big else(.0130 if i%4==0 else .0088); R=rot(0,math.degrees(a)); o=V(math.sin(a)*.1880,.0062+r*.86,math.cos(a)*.1880); glow=big or i%4==0
        q=plate(star(r,8 if big else 5,.46),.0042,.0014); T.add('painted_glow' if glow else 'painted_brass',shining(at(q,o-R@V(0,0,.0021),R),.9 if big else .35),full(lambda p,big=big:flatc(p,'ffd98a' if big else 'bfe9ff')) if glow else TWICE(gold(3,'f2d080','c88f3c')))
        if big: T.add('painted_brass',at(plate(star(.0110,8,.55),.0062,.0016),o-R@V(0,0,.0031),R),TWICE(gold(3,'ffe9a8','e6b85c')))
    place('props/hourglass','Visual/Glass/StarRing','hourglass_stars')
def stool():
    # the seat lies at .42, a hand's breadth hollower in the middle; the cat knows it too
    T=Shape('stool'); T.reach=.06; rings=lambda p:mix(flatc(p,'c8935c'),flatc(p,'8e5a34'),sm(-.2,.9,np.sin(np.hypot(p[:,0]-.021,p[:,2]+.012)*260+2.6*noise3(p*11,4)))*.62)*(.84+.30*noise3(p*V(38,38,38),2))[:,None]*(1-.35*sm(.006,.0,np.abs(((np.arctan2(p[:,0]-.02,p[:,2])*1.7)%TAU)-2.2)*np.hypot(p[:,0],p[:,2])))[:,None]
    def seat(q,g):
        r=np.hypot(q[:,0],q[:,2]); k=1+.020*np.sin(g*3+1)+.008*np.sin(g*7+2); dip=.010*np.exp(-(r/.10)**2)*(q[:,1]>0); bark=.0035*noise3(np.stack([g*6,q[:,1]*30,0*g],1),3)*sm(.17,.19,r); return q*np.stack([k+bark*4,np.ones(len(q)),k+bark*4],1)-V(0,1,0)*dip[:,None]
    T.add('wood_light',at(lathe(rows_([(0,-.030),(.12,-.032),(.172,-.028),(.188,-.014),(.190,.002),(.186,.014),(.170,.024),(.12,.027),(.06,.026),(0,.026)],.0055),0,104,seat),(0,.394,0)),rings)
    # a vine cut into its edge, leaves and all
    vine=[(math.sin(t)*.1905,.3925+.0060*math.sin(t*9),math.cos(t)*.1905) for t in np.arange(140)*TAU/140]; k=lambda P:[(x*(1+.020*math.sin(math.atan2(x,z)*3+1)+.008*math.sin(math.atan2(x,z)*7+2)),y,z*(1+.020*math.sin(math.atan2(x,z)*3+1)+.008*math.sin(math.atan2(x,z)*7+2))) for x,y,z in P]
    T.add('wood_dark',sweep(k(vine),lambda t:circ(.0026,8),0,None,False,True),'6a4226')
    for i in range(18):
        a=i*TAU/18+.1; s=1 if i%2 else -1; o=V(*k([(math.sin(a)*.1910,.3925+.0060*math.sin(a*9),math.cos(a)*.1910)])[0]); R=rot(0,math.degrees(a)); T.add('wood_dark',at(at(leafy(.021,.0115,.35,.2,0,5,8),(0,0,0),rot(-90 if s>0 else 90)@rot(0,38)),o+R@V(0,0,.0010),R),'7c5230')
    # three legs through the seat, wedged; what shows of them on top is part of the pattern
    for i in range(3):
        a=TAU*i/3; d=V(math.sin(a),0,math.cos(a)); foot,top=d*.200+V(0,.004,0),d*.106+V(0,.384,0); way=[tuple(foot+(top-foot)*t) for t in np.linspace(0,1,64)]; f=lambda t:.0195*(.72+.10*sm(.0,.05,t)+.46*math.exp(-((t-.40)/.17)**2)+.34*math.exp(-((t-.155)/.016)**2)+.20*math.exp(-((t-.205)/.014)**2)+.34*math.exp(-((t-.735)/.016)**2)+.18*math.exp(-((t-.785)/.014)**2))
        T.add('wood_dark',sweep(way,lambda t:circ(f(t),18)),grain('7c5030','4a2e1c',i)); T.add('brass',at(lathe([(0,0),(.0165,0),(.0172,.006),(.0166,.020),(.0150,.022)],20,24),tuple(foot-V(0,.004,0)),stand(top-foot)),'c8943a')
        u=V(math.sin(a),0,math.cos(a))*.106; T.add('wood_dark',at(lathe([(0,.0012),(.0150,.0012),(.0158,0),(.0158,-.004)],12,26),(u[0],.4202,u[2])),'6a4226'); T.add('wood_light',at(block((.027,.0016,.0036),.9),(u[0],.4216,u[2]),rot(0,math.degrees(a))),'d8a870')
        b=TAU*(i+1)/3; e=V(math.sin(b),0,math.cos(b)); h=.118+.020*i; p0,p1=d*.171+V(0,h,0),e*.171+V(0,h,0); way=[tuple(p0+(p1-p0)*t) for t in np.linspace(0,1,40)]; T.add('wood_dark',sweep(way,lambda t:circ(.0078+.0062*math.sin(PI*t)**1.5+.0035*math.exp(-((t-.5)/.03)**2),14)),grain('8a5a38','54341f',i+4))
    place('props/stool','Visual/Stool','stool')
run('standing',aquarium,hourglass,frame,starring,stool)
