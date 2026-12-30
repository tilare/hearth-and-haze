# Furniture and tools that were plainer than what stands beside them: perch, bell, record crate, record player,
# apothecary table, the toad's stump, watering can. Every function writes one prop, in the space of its nodes.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
from carve import *
def bark(h,h2,moss=None,seed=0,up=None):
    # furrows along the trunk, moss where up(p) says so
    a,b,m=col(h),col(h2),col(moss or '6f8a45')
    def f(p):
        n=noise3(p*V(70,9,70),seed); c=mix(np.tile(a,(len(p),1)),np.tile(b,(len(p),1)),sm(.32,.68,n))*(.72+.5*noise3(p*V(190,30,190),seed+2))[:,None]
        return c if up is None else mix(c,np.tile(m,(len(p),1))*(.6+.8*noise3(p*240,seed+4))[:,None],up(p)*sm(.40,.62,noise3(p*22,seed+7)))
    return f
def perch():
    S='props/raven_perch'; T=Shape('perch')
    # a branch that was once struck by lightning, stuck into stones, its fork grown into a bar
    post=[(0,.02,0),(.010,.25,.006),(-.012,.52,-.008),(.010,.80,-.004),(-.006,1.08,-.010),(.004,1.30,-.006),(0,1.432,0)]
    f=chain(post,[.050,.040,.0365,.0355,.034,.034,.034],60)
    bar=[(-.400,1.520,-.012),(-.345,1.478,.006),(-.230,1.446,.004),(-.10,1.4495,0),(.10,1.4495,0),(.215,1.447,-.003),(.310,1.470,-.010),(.352,1.512,-.022)]
    f=join(.030,f,chain(bar,[.0085,.018,.0265,.0280,.0280,.0265,.0195,.0100],60))
    for c,d,r,e in(((.010,.40,.030),(.052,.455,.052),.017,.012),((-.024,.70,-.028),(-.075,.765,-.055),.017,.0085),((.02,1.16,-.02),(.085,1.235,-.055),.013,.0050),((-.295,1.462,0),(-.325,1.41,.028),.012,.0055)): f=join(.018,f,cap(c,d,r,e))
    for c,r in(((.030,.62,.016),.022),((-.030,.95,.012),.020),((.012,.18,.036),.024)): f=join(.016,f,ell(c,(r,r*1.25,r)))
    run_=lambda p:np.where((p[:,1]>1.42)[:,None],p*V(9,78,78),p*V(78,9,78)); f=push(f,lambda p:.0066*(noise3(run_(p),3)-.45)*(1-.80*np.exp(-((p[:,0])/.12)**2)*sm(1.40,1.43,p[:,1])))
    claw=lambda p:sm(.55,.95,np.sin(p[:,0]*330+np.sin(p[:,2]*60)*1.4))*sm(1.448,1.463,p[:,1])*sm(.35,.55,noise3(p*V(28,1,28),9))*sm(.27,.20,np.abs(p[:,0]))
    base=lambda p,b=bark('43322c','8a6a50',None,1,lambda p:sm(.50,.05,p[:,1])*.9+.55*sm(.002,-.03,p[:,2])*sm(1.2,.4,p[:,1])):b(np.where((p[:,1]>1.42)[:,None],p[:,[1,0,2]]+V(0,0,3),p))
    # the bark itself is drawn by the material; the grain runs up the trunk and along the bar
    along=lambda p,n:np.where((sm(1.40,1.45,p[:,1])>.5)[:,None],V(1,0,0),V(0,1,0))
    T.add('bark',skin(f,(-.42,.0,-.12),(.37,1.55,.10),.0032,2,along),lambda p:mix(base(p),flatc(p,'d2a878'),np.maximum(claw(p)*.95,.75*sm(1.468,1.476,p[:,1])*sm(.16,.06,np.abs(p[:,0])))))
    for c,d,r in(((.052,.455,.052),(.6,.72,.35),.0118),((-.075,.765,-.055),(-.55,.75,-.33),.0083)): T.add('wood_light',at(lathe([(0,-.002),(r,-.002),(r*.98,.0006),(0,.0010)],0,20),c,stand(d)),lambda p,c=c,r=r:mix(flatc(p,'c9996a'),flatc(p,'8a5c3a'),.5+.5*np.sin(np.linalg.norm(p-V(*c),axis=1)*2600)))
    # a last green twig
    tw=[(.085,1.235,-.055),(.115,1.285,-.070),(.125,1.335,-.068)]; T.add('wood',cord(tw,lambda t:.0045-.003*t,10,8),'5b463a')
    for q,d,l in(((.112,1.28,-.069),(.9,.4,.1),.050),((.118,1.305,-.070),(-.6,.6,-.5),.044),((.125,1.335,-.068),(.25,1,.35),.052),((.123,1.325,-.069),(.6,.7,-.6),.040)): T.add('leaf',at(leafy(l,l*.55,.5,.16,.02),q,aim(d,20)),veins('5f7f45','a5b56a',l*.55,l,6))
    # the stones it is wedged into
    rng=np.random.default_rng(4)
    for i in range(9):
        a=i/9*TAU+.2*rng.uniform(-1,1); r=.122+.018*rng.uniform(-1,1); w=.100+.022*rng.uniform(-1,1); h=.076+.026*rng.uniform(-1,1); T.add('stone_dark',stone((w,h,.112),40+i,8,.8),lambda p,i=i:mix(mix(flatc(p,'5d5662'),flatc(p,'857c86'),noise3(p*26,i))*(.8+.4*noise3(p*120,i+3))[:,None],flatc(p,'647a42'),.8*sm(.045,.085,p[:,1])*sm(.50,.66,noise3(p*30,11))),(math.sin(a)*r,h*.48,math.cos(a)*r),(rng.uniform(-5,5),math.degrees(a),rng.uniform(-8,8)))
    for i in range(6): a=i/6*TAU+.5; T.add('stone_dark',stone((.080,.066,.082),60+i,7,.8),'6d6570',(math.sin(a)*.060,.055+.012*(i%3),math.cos(a)*.060),(8*(i%2),math.degrees(a),6))
    # hammered brass, held by a forged hand; the crumbs lie at 1.345
    ham=lambda q,g:q*(1+.0022/.08*np.stack([noise3(np.stack([np.cos(g)*4,q[:,1]*110,np.sin(g)*4],1)*1.7,2)*2-1,0*g,noise3(np.stack([np.cos(g)*4,q[:,1]*110,np.sin(g)*4],1)*1.7,2)*2-1],1))
    T.add('brass',shell([(0,1.310),(.030,1.311),(.058,1.319),(.077,1.334),(.0855,1.350),(.0885,1.353),(.0885,1.357),(.0850,1.3575),(.0815,1.352),(.0735,1.3445),(.050,1.3435),(0,1.3435)],40,72,ham),lambda p:mix(flatc(p,'c08a34'),flatc(p,'6e4a2a'),.75*sm(1.352,1.343,p[:,1])*sm(.086,.060,np.hypot(p[:,0],p[:,2]-.205)))*(.72+.55*noise3(p*170,6))[:,None],(0,0,.205))
    T.add('iron',hoop(.0790,.0042,64),'3f3a45',(0,1.334,.205),g=.5); T.add('iron',cord([(0,1.235,.020),(0,1.248,.060),(0,1.292,.098),(0,1.333,.126)],lambda t:.0070-.0022*t,24,12),'3f3a45',g=.5)
    for s in(-1,1): T.add('iron',cord([(0,1.262,.070),(s*.030,1.290,.108),(s*.058,1.322,.146),(s*.0705,1.334,.168)],lambda t:.0050-.0016*t,24,10),'3f3a45',g=.5)
    for y in(1.226,1.250): T.add('iron',hoop(.0375,.0048,40),'3f3a45',(.001,y,-.006),g=.5)
    # the tray: one old board with a carved moon and a lip, on a stub and a strut
    n=34; o=[]
    for i in range(n): t=i/n*TAU; c,s=math.cos(t),math.sin(t); l=(abs(c)**5+abs(s)**5)**-.2; o.append((c*l*.140+.003*math.sin(3*t),s*l*.106+.002*math.cos(5*t)))
    T.add('wood',at(plate(dense(o,.012)[::-1],.018,.006),(0,1.0076,.130),(90,0,0)),grain('7a5032','a5754a',2)); T.add('wood_dark',loop([(x*.955,1.0085,.130+y*.945) for x,y in o],.0072,96,14),grain('4f3227','7a5139',5))
    T.add('wood_dark',at(plate(crescent(.030,30),.0012,.0003),(.082,1.0080,.180),(-90,0,20)),'3d271f'); T.add('wood_dark',at(plate(star(.0095,5,.45),.0012,.0003),(.104,1.0080,.158),(-90,0,0)),'3d271f')
    T.add('wood_dark',cord([(0,.880,.022),(-.003,.905,.060),(.003,.950,.100),(0,.990,.140)],lambda t:.0125-.003*t,20,14),grain('4f3227','77503a',3)); 
    for y in(.878,.990): T.add('rope',cord([V(math.cos(a)*(.0385+.0006*k),y+.0052*(a/TAU-1),math.sin(a)*(.0385+.0006*k)-.006) for k in(1,) for a in np.linspace(0,2.9*TAU,90)],.0032,0,8),'a08558',g=.5,sc=160)
    place(S,'Visual/Post','perch',['Visual/'+q for q in('Foot','Bar','Arm','Bowl','BowlInside','TrayBoard','TrayLip','TrayBrace')])
def bell():
    S='props/brass_bell'; T=Shape('bell_bracket')
    o=[(-.040,-.118),(-.018,-.124),(0,-.140),(.018,-.124),(.040,-.118),(.052,-.098),(.046,-.070),(.050,0),(.050,.130),(.046,.176),(.052,.200),(.040,.216),(.018,.222),(0,.240),(-.018,.222),(-.040,.216),(-.052,.200),(-.046,.176),(-.050,.130),(-.050,0),(-.046,-.070),(-.052,-.098)]
    T.add('wood_dark',plate(dense(o,.008),.030,.007),grain('4c3026','75503a',4)); T.add('wood_dark',plate([(x*.70,y*.80+.010) for x,y in dense(o,.008)],.006,.0025),grain('5f3e2e','85604a',7),(0,0,.029))
    # forged iron: a bar that ends in a scroll, a strut, leaves
    T.add('iron',sweep([(0,.160,.028),(0,.161,.12),(0,.162,.22),(0,.163,.300)],lambda t:boxy(.026-.006*t,.019-.004*t,20,5),40,(0,1,0)),'403a46',g=.55,sc=60)
    T.add('iron',sweep([(0,.163+.030-.030*math.cos(t)*math.exp(-t*.16),.298+.034*math.sin(t)*math.exp(-t*.16)) for t in np.linspace(0,7.6,60)],lambda t:boxy(.018-.007*t,.013-.007*t,16,4),0,(1,0,0)),'403a46',g=.55,sc=60)
    T.add('iron',sweep([(0,-.045,.034),(0,-.010,.058),(0,.060,.072),(0,.118,.110),(0,.147,.180),(0,.152,.232)],lambda t:boxy(.017-.004*t,.012,16,4),50,(1,0,0)),'403a46',g=.55,sc=60)
    T.add('iron',sweep([(0,.070+.020*math.sin(t)*math.exp(-t*.14),.098-.026*math.cos(t)*math.exp(-t*.14)) for t in np.linspace(0,7.2,56)],lambda t:boxy(.012-.005*t,.009-.004*t,14,4),0,(1,0,0)),'403a46',g=.55,sc=60)
    for y,z in((-.045,.032),(.160,.032)):
        T.add('iron',at(plate(disc(.024,30,.9),.007,.003),(0,y,z)),'403a46',g=.5)
        for s in(-1,1): T.add('brass',ball(.0050,(1,1,.7),16,10),'cf983a',(s*.0135,y,z+.0072))
    for y in(-.092,.192): T.add('brass',turnz(lathe([(0,.0052),(.0052,.0036),(.0070,0),(0,-.001)],10,22)),'cf983a',(0,y,.0305))
    T.add('brass',plate(crescent(.0165,30),.0045,.0014),'dba844',(-.004,.060,.0340))
    T.add('iron',cord([(0,.158,.280),(0,.146,.280)],.0052,6),'403a46')
    place(S,'Visual/Part','bell_bracket',['Visual/Part2'])
    B=Shape('bell_body')          # hangs from 0 and swings about it
    pr=[(0,-.0560),(.0165,-.0565),(.0300,-.0600),(.0400,-.0690),(.0452,-.0840),(.0480,-.1080),(.0510,-.1400),(.0565,-.1720),(.0660,-.2010),(.0800,-.2260),(.0960,-.2460),(.1085,-.2590),(.1135,-.2680),(.1125,-.2745),(.1075,-.2765),(.1015,-.2740),(.0930,-.2590),(.0770,-.2350),(.0610,-.2070),(.0510,-.1760),(.0450,-.1420),(.0410,-.1080),(.0370,-.0840),(.0300,-.0720),(.0150,-.0680),(0,-.0675)]
    gold=lambda p:(mix(flatc(p,'d79f3a'),flatc(p,'8c5f2c'),sm(.55,.80,noise3(p*V(26,40,26),3)))*(.80+.36*noise3(p*V(130,190,130),5))[:,None])*(1-.70*sm(.0,.006,(-.060-p[:,1])*0+np.interp(-p[:,1],[.06,.09,.14,.2,.26,.28],[.030,.043,.049,.063,.106,.110])-np.hypot(p[:,0],p[:,2])))[:,None]
    B.add('brass',shell(pr,110,96),gold)
    for y,r,q in((-.0755,.0432,.0022),(-.0810,.0452,.0012),(-.2065,.0692,.0019),(-.2130,.0730,.0012),(-.2560,.1062,.0030)): B.add('brass',hoop(r,q,96),'e6b450',(0,y,0))
    rad=lambda y:float(np.interp(-y,[.0840,.1080,.1400,.1720,.2010,.2260,.2460],[.0452,.0480,.0510,.0565,.0660,.0800,.0960]))
    def lay(shape,g,y,h='efc25c',lift=.0002):
        # laid onto the bell, tilted as it is there
        t=math.degrees(math.atan2(rad(y-.004)-rad(y+.004),.008)); B.add('brass',at(shape,(math.sin(g)*(rad(y)+lift),y,math.cos(g)*(rad(y)+lift)),rot(0,math.degrees(g),0)@rot(-t,0,0)),h)
    for i in range(8):                                                             # the phases of the moon, and stars between them
        g=i/8*TAU; k=[1,.75,.0,-.75,1,.75,0,-.75][i]; r=.0115
        if i%4==0: lay(plate(disc(r,32),.0022,.0008),g,-.150)
        elif k==0: lay(at(ring_z(r-.0010,.0012,36),(0,0,.0008)),g,-.150)
        else: lay(at(plate(crescent(r,28),.0022,.0007),(0,0,0),(0,0,0 if k>0 else 180)),g,-.150)
        lay(plate(star(.0050,5,.45),.0018,.0005),g+TAU/16,-.150)
    for i in range(24): lay(at(leafy(.018,.010,.0,.05,0,4,8),(0,0,.0008),(-90,0,0)) if False else plate([(math.sin(t)*.0042*abs(math.sin(t/2))**.6,-.0095*math.cos(t)) for t in np.linspace(0,TAU,22,False)],.0016,.0005),i/24*TAU,-.2330,'dca744')
    # crown: a hoop through the hook
    B.add('brass',lathe([(0,-.050),(.012,-.0500),(.0165,-.0535),(.0180,-.0600),(0,-.062)],20,32),'d79f3a'); B.add('brass',sweep([(math.sin(t)*.0165,-.030-math.cos(t)*.0235,0) for t in np.linspace(.35,TAU-.35,40)],lambda t:circ(.0050+.0014*abs(2*t-1),14),0,(0,0,1)),'cf983a')
    B.add('iron',sweep([(0,.012,.0),(0,-.004,.0005),(0,-.012,.010),(0,-.024,.0125),(0,-.0335,.004),(0,-.0325,-.0085),(0,-.026,-.011)],lambda t:circ(.0046-.0012*t,12),40,(1,0,0)),'403a46')
    # clapper and a braided cord with a tassel
    B.add('iron',lathe([(0,-.080),(.0045,-.082),(.0050,-.150),(.0060,-.225),(.0110,-.2450),(.0215,-.2640),(.0245,-.2790),(.0205,-.2920),(.0100,-.2985),(.0070,-.3060),(.0045,-.3110),(0,-.3115)],50,32),'45404c',g=.4)
    for j in range(3):
        a=j/3*TAU; B.add('plum',cord([(math.sin(t*9+a)*.0048,-.300-t*.018-0,math.sin(2*(t*9+a))*.0026) for t in np.linspace(0,7.4,190)],.0036,0,8),['8a4a78','6a3560','a8663c'][j],g=.35,sc=190)
    y=-.4330; B.add('amber',ball(.0092,(1,.92,1),24,16),'c98a34',(0,y-.004,0)); B.add('brass',hoop(.0070,.0018,28),'dba844',(0,y-.0125,0))
    rng=np.random.default_rng(3)
    for i in range(46): g=i*2.4; r=.0055*math.sqrt((i+.5)/46); B.add('plum',cord([(math.sin(g)*r,y-.011,math.cos(g)*r),(math.sin(g)*r*1.5,y-.025,math.cos(g)*r*1.5),(math.sin(g)*r*2.0+rng.uniform(-.0012,.0012),y-.052-rng.uniform(0,.006),math.cos(g)*r*2.0)],.0011,8,6),'8a4a78' if i%4 else 'c98a34',g=.4,sc=200)
    place(S,'Visual/Bell/Part','bell_body',['Visual/Bell/Part%d'%i for i in(2,3,4,5)])
def crate():
    S='props/record_crate'; T=Shape('record_crate')
    # the low table: three boards, a scalloped apron, turned legs
    for i,(x,w) in enumerate(((-.166,.166),(.002,.168),(.169,.164))): T.add('wood',block((w,.036,.640),.9),grain('6f4630','94643f',i+2),(x,.3400+.0012*(i%2),0),(0,.3*(i-1),0))
    for s in(-1,1): T.add('wood_dark',block((.470,.016,.052),.9),grain('4c3026','6d4836',s+6),(0,.3180,s*.225))
    for s in(-1,1):
        a=[(-.200,0)]+[(x,-.036-.012*math.cos(x/.2*PI*2)*(1 if abs(x)>.05 else 1)) for x in np.linspace(-.200,.200,41)]+[(.200,0)]; T.add('wood_dark',plate(a[::-1],.016,.004),grain('4c3026','6d4836',8),(0,.3215,s*.262-.008))
        a=[(-.270,0)]+[(x,-.036-.012*math.cos(x/.27*PI*2)) for x in np.linspace(-.270,.270,41)]+[(.270,0)]; T.add('wood_dark',at(plate(a[::-1],.016,.004),(s*.195-.008,.3215,0),(0,90,0)),grain('4c3026','6d4836',9))
    leg=[(0,0),(.0165,0),(.0215,.004),(.0225,.014),(.0180,.026),(.0145,.036),(.0165,.046),(.0215,.052),(.0165,.058),(.0190,.080),(.0265,.125),(.0285,.160),(.0245,.196),(.0180,.214),(.0230,.222),(.0265,.229),(.0230,.236),(.0195,.242),(.0195,.250),(0,.250)]
    for x in(-1,1):
        for z in(-1,1): T.add('wood_dark',lathe(leg,90,36),grain('4c3026','744d38',x+z*2+9),(x*.190,0,z*.258)); T.add('wood_dark',block((.054,.082,.054),1.),grain('4c3026','744d38',x+z*2+3),(x*.190,.284,z*.258)); T.add('brass',hoop(.0205,.0022,36),'c08a34',(x*.190,.0195,z*.258))
    # the crate: thin slats that have been carried about a lot, nails, rope to carry it by
    for i in range(4): T.add('wood_dark',block((.094,.016,.540),.9),grain('4f3529','70503c',i+20),((i-1.5)*.0985,.3690,0))
    rng=np.random.default_rng(9)
    def slat(l,h,y,pos,yaw,seed):
        t=.0145; q=sweep([(-l/2,0,0),(-l/4,rng.uniform(-.002,.002),rng.uniform(-.0012,.0012)),(l/4,rng.uniform(-.002,.002),rng.uniform(-.0012,.0012)),(l/2,0,0)],lambda u:boxy(t,h*(1+.035*math.sin(u*9+seed)),28,7),36,(0,1,0)); T.add('wood_light',at(q,V(*pos)+V(0,y,0),(rng.uniform(-.6,.6),yaw,rng.uniform(-.5,.5))),grain('8d6440','c1915f',seed))
    for s in(-1,1):
        for j,y in enumerate((.4205,.5180)):
            slat(.560,.086,y,(s*.1962,0,0),90,11+j+s*3); slat(.404,.086,y,(0,0,s*.2762),0,31+j+s*3)
            for z in(-.262,.262):
                for d in(-.018,.018): T.add('iron',at(lathe([(0,.0020),(.0032,.0012),(.0040,0),(0,-.001)],8,14),(s*.2036,y+d,z+rng.uniform(-.003,.003)),stand((s,0,0))),'544e5c')
            for x in(-.185,.185):
                for d in(-.018,.018): T.add('iron',at(lathe([(0,.0020),(.0032,.0012),(.0040,0),(0,-.001)],8,14),(x+rng.uniform(-.003,.003),y+d,s*.2836),stand((0,0,s))),'544e5c')
        for x in(-1,1): T.add('wood_dark',block((.026,.212,.026),1.),grain('5a3a2b','80583f',s+x*2+40),(x*.1745,.4760,s*.2555))
        # rope handles
        T.add('rope',cord([(-.070,.5250,s*.2790),(-.072,.5230,s*.2930),(-.060,.5040,s*.3040),(-.025,.4880,s*.3080),(.025,.4870,s*.3080),(.060,.5030,s*.3040),(.072,.5230,s*.2930),(.070,.5250,s*.2790)],.0068,60,12),twine('a4885a','6f5836'))
        for x in(-1,1): T.add('rope',ball(.0115,(1,1,.8),18,12),twine('a4885a','6f5836'),(x*.071,.5240,s*.2880))
    T.add('ink',plate(crescent(.0230,34),.0010,.0003),'4a2e20',(-.028,.4210,.2836)); T.add('ink',plate(star(.0100,5,.45),.0010,.0003),'4a2e20',(.016,.4270,.2836)); T.add('ink',plate(star(.0065,5,.45),.0010,.0003),'4a2e20',(.040,.4140,.2836))
    place(S,'Visual/Part','record_crate',['Visual/Part%d'%i for i in range(2,19)])
def player():
    S='props/record_player'; T=Shape('record_cabinet')
    # top: a molded edge and a line of brass let into it
    for i in range(3): T.add('wood',block((1.000,.060,.1665+.004),.55),grain('6d4430','966641',i+3),(0,.7700,(i-1)*.1660))
    e=[(-.480,-.230),(.480,-.230),(.480,.230),(-.480,.230)]; T.add('brass',loop([(x,.7996,z) for x,z in dense(e,.02)],.0017,260,8),'d6a040'); T.add('brass',loop([(x*.985,.7994,z*.967) for x,z in dense(e,.02)],.0010,260,8),'c08a34')
    T.add('wood_dark',loop([(x*1.0,.7370,z*1.0) for x,z in dense([(-.484,-.232),(.484,-.232),(.484,.232),(-.484,.232)],.02)],.0085,220,12),grain('4c3026','6d4836',3))
    # case: sides as frames with a panel, a back of boards, the middle wall, a floor
    for s in(-1,1):
        T.add('wood_dark',block((.028,.660,.420),.6),grain('4a2f26','6b4735',s+4),(s*.4500,.3950,0))
        for z in(-1,1): T.add('wood_dark',block((.016,.640,.056),.9),grain('553628','7a523d',s+z+8),(s*.4660,.3950,z*.180))
        for y in(.105,.395,.685): T.add('wood_dark',block((.016,.056,.420),.9),grain('553628','7a523d',s+9),(s*.4660,y,0))
        for y in(.250,.540): T.add('brass',at(plate(crescent(.040,34) if y>.4 else star(.030,8,.55),.004,.0012),(s*.4645,y,0),(0,90*s,0)),'c99538')
    for i in range(9): T.add('wood_dark',block((.1040,.690,.020),.8),grain('3f2821','5e3f30',i+12),((i-4)*.1030,.3800,-.2100))
    T.add('wood_dark',block((.040,.672,.400),.7),grain('4a2f26','6b4735',21),(.1000,.3900,-.004)); T.add('wood_dark',block((.900,.040,.426),.6),grain('4a2f26','6b4735',23),(0,.0560,0))
    for x0,x1 in((-.436,.080),(.120,.436)):                                     # a carved arch over each half
        w=x1-x0; a=[(x0,0)]+[(x0+w*t,-.052+.036*abs(math.sin(t*PI))**.7+.006*math.cos(t*TAU*2)*0) for t in np.linspace(0,1,50)]+[(x1,0)]; T.add('wood_dark',plate(a[::-1],.018,.005),grain('553628','7a523d',25),(0,.7340,.196)); T.add('brass',plate(star(.0085,5,.45),.0030,.0008),'dba844',((x0+x1)/2,.7265,.2135)) if w<.4 else T.add('brass',plate(crescent(.0085,24),.0030,.0008),'dba844',((x0+x1)/2,.7265,.2135))
    for x in(-1,1):
        T.add('wood_dark',block((.044,.670,.030),1.),grain('553628','7a523d',x+30),(x*.4530,.3950,.2090)); T.add('brass',at(sweep([(math.sin(t)*(.0125-.0013*t),math.cos(t)*(.0125-.0013*t),0) for t in np.linspace(0,8,50)],lambda t:circ(.0020,8),0),(x*.4530,.690,.2250)),'d6a040')
        for z in(-1,1): T.add('wood_dark',lathe([(0,0),(.022,0),(.032,.006),(.036,.018),(.031,.031),(.022,.038),(0,.040)],30,36),grain('4a2f26','6b4735',x+z+40),(x*.430,0,z*.190))
    # what stands in it: records, one pulled out a little, and three books
    rng=np.random.default_rng(12); c=['6a3560','b9803a','d8c8a2','55704a','a04038','8a76a8','3f5a6e','c98a5a']; x=-.405
    for i in range(26):
        t=rng.uniform(.0105,.0165); h=.300+rng.uniform(-.004,.004); z=(.0 if i!=15 else .046)+rng.uniform(-.006,.006); a=-6.2+3.4*sm(0,26,i)+rng.uniform(-.4,.4); k=c[int(rng.integers(8))]
        R=rot(0,0,a); P=V(x+.026,.0772,z); m={'d8c8a2':'cream','b9803a':'amber','a04038':'red_cap','55704a':'leaf','c98a5a':'wood_light'}.get(k,'lilac')
        T.add(m,at(at(block((t,h,h),1.),(0,h/2,0)),P,R),lambda p,k=k,i=i:flatc(p,k)*(.80+.30*noise3(p*40,i))[:,None]*(1-.30*sm(.55,.75,noise3(p*V(160,30,160),i)))[:,None])
        T.add('ink',at(at(block((t*.42,h*.94,.012),1.),(0,h/2,h/2-.0010)),P,R),'241f28')
        if i%3==0: T.add('brass' if i%2 else 'cream',at(at(block((t*.75,.040,.0030),1.),(0,h*.74,h/2+.0002)),P,R),'d6a040' if i%2 else 'dccfae')
        x+=t+.0022
        if x>.032: break
    tome(T,.275,.050,.265,(.270,.0765,0),-8,'leather',seed=2); tome(T,.245,.048,.245,(.268,.1275,.004),2,'leaf',seed=3); tome(T,.262,.046,.235,(.272,.1765,-.002),11,'plum',seed=4)
    # the player's own case, with moons along the front, a crank at its side
    T.add('wood_light',block((.404,.018,.364),.9),grain('7d5434','a97c4e',50),(.180,.8080,0)); T.add('wood_light',block((.420,.020,.380),.9),grain('7d5434','a97c4e',51),(.180,.9300,0))
    for q in((0,.1700),(0,-.1700)): T.add('wood_light',block((.396,.112,.020),.6),grain('8d6440','bd8f5e',52),(.180,.8680,q[1]))
    for q in(-.188,.188): T.add('wood_light',block((.020,.112,.350),.6),grain('8d6440','bd8f5e',53),(.180+q,.8680,0))
    for q in(-1,1):
        for z in(-1,1): T.add('wood_light',lathe([(0,.0),(.0140,.0),(.0155,.006),(.0120,.014),(.0135,.060),(.0120,.106),(.0155,.112),(0,.114)],40,28),grain('7d5434','a97c4e',54),(.180+q*.192,.8130,z*.172)); T.add('brass',ball(.0085,(1,.7,1),20,12),'cf983a',(.180+q*.198,.8010,z*.178))
    for i,k in enumerate((0,1,2,1,0)):
        X=.180+(i-2)*.058; r=.0125+.0035*(2-abs(i-2)); 
        if k==2: T.add('brass',plate(disc(r,34),.0036,.0012),'e0ac45',(X,.8690,.1790))
        elif k==1: T.add('brass',at(plate(crescent(r,30),.0036,.0011),(X,.8690,.1790),(0,0,180 if i<2 else 0)),'d6a040')
        else: T.add('brass',plate(star(.0095,5,.45),.0030,.0009),'d6a040',(X,.8690,.1790))
    T.add('brass',loop([(.180+x*.168,.8690+y*.036,.1802) for x,y in dense([(-1,-1),(1,-1),(1,1),(-1,1)],.06)],.0014,160,8),'b98434')
    T.add('brass',at(lathe([(0,0),(.0150,0),(.0170,.0030),(.0120,.0060),(.0075,.0090),(.0065,.022),(0,.0225)],24,30),(.3785,.8690,-.050),stand((1,0,0))),'cf983a'); T.add('brass',cord([(.397,.869,-.050),(.4060,.8685,-.050),(.4105,.8600,-.044),(.4120,.8340,-.018),(.4130,.8210,-.006),(.4200,.8170,-.003),(.4300,.8170,-.003)],.0044,40,12),'d6a040')
    T.add('ivory',at(lathe([(0,0),(.0062,0),(.0090,.006),(.0098,.018),(.0080,.030),(0,.033)],24,26),(.4270,.8170,-.003),stand((1,0,0))),'d9c9a0')
    # platter: felt on brass
    T.add('brass',lathe([(0,.9390),(.146,.9390),(.1500,.9400),(.1512,.9425),(.1500,.9460),(.1450,.9478),(0,.9478)],0,110),'c99538',(.180,0,0),g=.2); T.add('plum',lathe([(0,.9470),(.1430,.9470),(.1440,.9486),(.1420,.9500),(0,.9502)],0,90),'7a4468',(.180,0,0),g=.3,sc=200)
    for i in range(48): a=i/48*TAU; T.add('brass',ball(.0018,seg=8,rings=6),'f0cc70',(.180+math.sin(a)*.1512,.9425,math.cos(a)*.1512))
    T.add('brass',lathe([(0,.9380),(.0205,.9380),(.0215,.9410),(.0170,.9440),(.0135,.9480),(.0125,.9780),(.0140,.9810),(.0125,.9840),(0,.9850)],40,36),'cf983a',(.350,0,-.130)); T.add('brass',lathe([(0,.940),(.0075,.940),(.0080,.944),(.0048,.947),(.0048,.972),(0,.973)],20,20),'b98434',(.368,0,.045)); T.add('brass',sweep([(.368+math.cos(t)*.0085,.9790-math.sin(t)*.0060,.045) for t in np.linspace(0,PI,20)],lambda t:circ(.0022,8),0,(0,0,1)),'b98434')
    place(S,'Visual/Part','record_cabinet',['Visual/Part%d'%i for i in range(2,10)]+['Visual/Sleeve%s'%(i if i>1 else '') for i in range(1,12)]+['Visual/Book','Visual/Book2','Visual/Book3'])
    # the arm, about its pivot: a swan's neck, a weight behind, the head on the record
    A=Shape('record_arm'); z1=.205
    A.add('brass',cord([(0,.002,-.030),(0,.0045,0),(-.0040,.0085,.040),(-.0070,.0110,.080),(.0010,.0100,.125),(.0040,.0060,.165),(0,.0010,.190)],lambda t:.0056-.0014*t,70,16),'dba844')
    A.add('brass',at(lathe([(0,-.013),(.0100,-.0125),(.0128,-.008),(.0128,.008),(.0100,.0125),(0,.013)],24,32),(0,.002,-.034),stand((0,0,1))),'b98434'); A.add('brass',ball(.0098,(1,.8,1),24,16),'e0ac45',(0,.006,0))
    A.add('iron',sweep([(0,.0030,.182),(0,.0000,.200),(0,-.0040,.2230)],lambda t:boxy(.0135+.0060*math.sin(t*2.4),.0115-.0035*t,20,4),18,(0,1,0)),'4a4552'); A.add('brass',plate(star(.0036,5,.45),.0014,.0003),'e0ac45',(0,.0062,.2010),(-78,0,0)); A.add('iron',cord([(0,-.0050,.218),(0,-.0125,.2215)],lambda t:.0016-.0009*t,4,8),'8a8494')
    place(S,'Visual/Arm/Part','record_arm',['Visual/Arm/Part2'])
    D=Shape('record_disc'); pr=[(0,-.0042),(.160,-.0042),(.1645,-.0018),(.1648,.0012),(.1620,.0040)]+[(r,.0040+.00035*(-1)**i) for i,r in enumerate(np.linspace(.158,.062,49))]+[(.058,.0030),(0,.0030)]
    D.add('ink',lathe(pr,0,110),lambda p:flatc(p,'2a2430')*(.85+.55*sm(.35,1.,np.sin(np.hypot(p[:,0],p[:,2])*520))*.6+.35*np.exp(-((np.hypot(p[:,0],p[:,2])-.104)/.0022)**2))[:,None])
    place(S,'Visual/Disc/Part','record_disc')
def table():
    S='props/apothecary_table'; T=Shape('apothecary_table')
    stain=lambda p:np.maximum.reduce([.55*np.exp(-((np.hypot(p[:,0]-x,p[:,2]-z)-r)/.004)**2) for x,z,r in((.86,.10,.052),(.90,-.18,.038))]+[.6*sm(.05,.02,np.hypot(p[:,0]-.93,(p[:,2]-.27)*1.4)+.02*noise3(p*60,2))])
    for i,(z,w) in enumerate(((-.300,.200),(-.101,.197),(.099,.200),(.300,.198))):
        g=grain('6d4430','9a6a44',i+3); f=lambda p,g=g:mix(g(p),flatc(p,'2f1c17'),stain(p)); f.own=0
        T.add('wood',block((2.050,.082,w),.35),(lambda i:lambda p:mix(streak(p,'6d4430','9a6a44',i+3),flatc(p,'2f1c17'),stain(p)))(i),(.004*(-1)**i,.7785,z))
    for s in(-1,1):
        T.add('wood',block((.084,.084,.806),.7),grain('634030','8a5e40',s+8),(s*1.062,.7775,0))
        for z in(-.30,-.10,.10,.30): T.add('wood_dark',at(lathe([(0,.0030),(.0070,.0026),(.0085,0),(0,-.002)],8,18),(s*1.062,.8178,z)),'4c3026',k=(1,.5,1))
    # an apron with waves and stars, and legs turned out of one beam each
    for s in(-1,1):
        L=.905; a=[(-L,0)]+[(x,-.060-.020*math.cos(x/L*PI*5)) for x in np.linspace(-L,L,121)]+[(L,0)]; T.add('wood_dark',plate(a[::-1],.020,.005),grain('4c3026','704a38',s+2),(0,.7420,s*.318-.010))
        for i in range(5): X=(i-2)*L*.4; T.add('brass' if s>0 else 'wood_dark',plate(crescent(.0170,30) if i%2 else star(.0160,8 if i==2 else 5,.5),.0040,.0012),'d6a040' if s>0 else '4c3026',(X-.004*(i%2),.7000,s*.318+(.0085 if s>0 else -.0130)))
        l2=.232; a=[(-l2,0)]+[(x,-.060-.016*math.cos(x/l2*PI*2)) for x in np.linspace(-l2,l2,41)]+[(l2,0)]; T.add('wood_dark',at(plate(a[::-1],.020,.005),(s*.985-.010,.7420,0),(0,90,0)),grain('4c3026','704a38',s+4))
    leg=[(0,.0),(.030,.0),(.040,.005),(.044,.022),(.036,.042),(.028,.055),(.034,.066),(.042,.076),(.034,.086),(.030,.096),(.030,.110),(0,.110)]; up=[(0,.300),(.030,.300),(.034,.310),(.045,.318),(.035,.328),(.029,.342),(.034,.376),(.048,.424),(.054,.462),(.049,.500),(.036,.538),(.029,.560),(.034,.572),(.044,.580),(.034,.590),(.030,.604),(.030,.612),(0,.612)]
    for x in(-1,1):
        for z in(-1,1):
            o=(x*.985,0,z*.302); w=lambda k:grain('4c3026','7a523d',k+x+2*z); T.add('wood_dark',lathe(leg,60,44),w(3),o); T.add('wood_dark',block((.098,.200,.098),.8),w(5),V(*o)+V(0,.208,0)); T.add('wood_dark',lathe(up,110,48,lambda q,g:q*(1+((.05*np.abs(np.cos(g*5))-.03)*sm(.355,.40,q[:,1])*sm(.545,.50,q[:,1]))[:,None]*V(1,0,1))),w(7),o); T.add('wood_dark',block((.100,.142,.100),.8),w(9),V(*o)+V(0,.672,0))
            for y in(.076,.580): T.add('brass',hoop(.0405 if y<.1 else .0425,.0030,48),'b98434',V(*o)+V(0,y,0))
    # the board below, for books and bags
    for i,z in enumerate((-.205,0,.205)): T.add('wood_dark',block((1.960,.046,.202),.5),grain('4c3026','70503c',i+30),(.003*(-1)**i,.2520,z))
    # what the keg lies on: two bearers across two others
    for z in(-.345,.045): T.add('wood_dark',block((.500,.030,.070),1.),grain('4c3026','6d4836',z*9+40),(-.740,.8345,z))
    for x in(-.17,.17): T.add('wood_dark',block((.075,.0245,.480),1.),grain('553628','7a523d',x*9+50),(-.740+x,.8570,-.150))
    place(S,'Visual/Part','apothecary_table',['Visual/Part%d'%i for i in range(2,8)])
def stump():
    S='props/toad'; T=Shape('toad_stump'); R=.238
    def rad(g,y): t=np.clip(y/.34,0,1); root=np.maximum(0,np.cos(g*5+1.1+.6*np.sin(g*2)))**1.6; return R*(1+.05*np.sin(g*2+.5)+.035*np.sin(g*3+2)-.03*t)+.075*root*(1-t)**3.2+.018*(1-t)**4
    g=np.linspace(0,TAU,300,False); rows=[]
    for y in list(np.linspace(.0,.325,60)):
        r=rad(g,y); q=np.stack([np.sin(g)*r,0*g+y,np.cos(g)*r],1); f=noise3(np.stack([np.sin(g)*22,0*g+y*7,np.cos(g)*22],1),3); r=r+.020*(np.abs(f-.5)*2)**.8-.007; rows.append(np.stack([np.sin(g)*r,0*g+y,np.cos(g)*r],1))
    top=rows[-1].copy(); rows+= [top*V(.985,1,.985)+V(0,.0045,0),top*V(.955,1,.955)+V(0,.0060,0),top*V(.93,1,.93)+V(0,.0050,0)]
    p=grid(rows,False,None,None,'rope'); p.axis=V(0,1,0); moss=lambda p:sm(.16,.0,p[:,1])*.9+.8*sm(-.1,-.24,p[:,2])*sm(.05,.3,p[:,1])
    def look(p):
        r=np.hypot(p[:,0],p[:,2]); g=np.arctan2(p[:,0],p[:,2]); d=noise3(np.stack([np.sin(g)*22,p[:,1]*7,np.cos(g)*22],1),3); c=mix(flatc(p,'33241f'),flatc(p,'8a6549'),sm(.0,.55,np.abs(d-.5)*2))*(.75+.45*noise3(p*V(120,24,120),5))[:,None]
        return mix(c,mix(flatc(p,'4f6a34'),flatc(p,'8fa050'),noise3(p*180,4)),moss(p)*sm(.44,.60,noise3(p*13,8)))
    T.add('wood',p,look)
    def rings(p): r=np.hypot(p[:,0]-.02,p[:,2]+.015); n=noise3(p*V(9,1,9),2); g=np.arctan2(p[:,0]-.02,p[:,2]+.015); return mix(flatc(p,'c39a68'),flatc(p,'85582f'),np.maximum(.75*sm(.2,.95,np.sin((r+.012*n)*330)),.9*sm(.985,1.,np.abs(np.cos(g*2.5+.7)))*sm(.02,.09,r)))*(1-.45*sm(.86,1.0,r/R))[:,None]
    n=40; rr=[top*V(.932*k,0,.932*k)+V(0,.3298,0) for k in np.linspace(1,.0,n)]; q=grid(rr,False,None,None,'rope'); q.axis=V(0,1,0); T.add('wood_light',q,rings)
    # small brown mushrooms on its bark and a snail's worth of leaves
    rng=np.random.default_rng(7)
    for a,y,s in((38,.085,1.),(46,.128,.8),(31,.140,.62),(-62,.060,.9),(-70,.10,.7),(-55,.115,.55)):
        t=math.radians(a); r0=float(rad(np.array([t]),y)[0]); d=V(math.sin(t),0,math.cos(t)); T.add('cream',cord([d*(r0-.004)+V(0,y-.010,0),d*(r0+.014*s)+V(0,y-.006*s,0),d*(r0+.022*s)+V(0,y+.014*s,0)],.0040*s,12,10),'d8c39a')
        T.add('clay',at(lathe([(0,.013),(.008,.0120),(.0165,.0065),(.0205,-.0010),(.0190,-.0040),(.0120,-.0020),(0,-.0005)],30,32),d*(r0+.022*s)+V(0,y+.016*s,0),rot(0,a,0)@rot(12,0,0),s),lambda p,y=y:mix(flatc(p,'8a4f2c'),flatc(p,'d79a5c'),noise3(p*V(150,150,150),3)))
    for a,x in((150,.27),(-28,.30),(80,.31)): t=math.radians(a); T.add('leaf_orange' if a!=80 else 'leaf_gold',at(leafy(.055,.034,.35,.12,.03),(math.sin(t)*x,.004,math.cos(t)*x),(-6,a+60,0)),veins('b5662c','e0a050',.034,.055,6))
    place(S,'Visual/Stool','toad_stump')
    # a velvet cushion, buttoned, with a cord and tassels
    C=Shape('toad_cushion'); K=6
    def puff(q,g): r=np.hypot(q[:,0],q[:,2]); e=(1+.028*np.cos(g*4)); u=q[:,1]>0; d=sm(.0,.05,r)*sm(.27,.16,r)*(1-np.abs(np.cos(g*K/2)))**3*.0045+.012*np.exp(-(r/.020)**2); return np.stack([q[:,0]*e,q[:,1]-np.where(u,d,0),q[:,2]*e],1)
    C.add('plum',lathe([(0,-.0315),(.150,-.0325),(.235,-.030),(.268,-.017),(.2755,0),(.268,.017),(.240,.0285),(.180,.0330),(.110,.0338),(0,.0335)],70,140,puff),lambda p:mix(flatc(p,'5c2c52'),flatc(p,'94527f'),sm(-.4,1.,p[:,1]/.03+.6*noise3(p*30,2)-.3))*(.86+.26*noise3(p*210,4))[:,None],(0,0,0))
    C.add('amber',loop([(math.sin(a)*.2760*(1+.028*math.cos(a*4)),0,math.cos(a)*.2760*(1+.028*math.cos(a*4))) for a in np.linspace(0,TAU,64,False)],.0054,260,10),twine('d29a42','8a5a24')); C.add('amber',ball(.0125,(1,.55,1),24,14),'d29a42',(0,.0240,0))
    place(S,'Visual/Cushion','toad_cushion',at=[1,0,0,0,1,0,0,0,1,0,.370,0])
    # the hat it took off, a little crumpled
    H=Shape('toad_hat')
    H.add('plum',shell([(.064,.003),(.110,.0035),(.150,.0062),(.1555,.0045),(.1530,.0015),(.110,-.0030),(.064,-.0035)],40,110,lambda q,g:q+np.stack([0*g,(.011*np.sin(g*3+.4)+.007*np.sin(g*5))*sm(.07,.155,np.hypot(q[:,0],q[:,2])),0*g],1)),cloth('4c2446','7c4270',3))
    def slump(q,g): y=q[:,1]; t=np.clip(y/.27,0,1); w=1+.05*np.sin(g*2+y*70)*sm(.02,.09,y)+.045*np.sin(y*150+np.sin(g)*1.2)*sm(.04,.12,y); return np.stack([q[:,0]*w+.105*sm(.35,1.,t)**1.4,y*(1-.10*t)-.035*sm(.7,1.,t),q[:,2]*w+.030*sm(.4,1.,t)],1)
    H.add('plum',lathe([(0,-.004),(.079,-.004),(.0800,.004),(.0755,.040),(.0650,.090),(.0500,.140),(.0340,.190),(.0190,.235),(.0085,.264),(0,.272)],90,80,slump),cloth('4c2446','7c4270',5)); H.add('amber',lathe([(.0740,.006),(.0818,.008),(.0822,.018),(.0806,.030),(.0730,.031)],20,70),cloth('b5792c','dfa84c',6)); H.add('brass',at(plate(crescent(.0140,26),.0030,.0009),(.004,.019,.0815),(-4,0,0)),'e0ac45')
    place(S,'Visual/Hat/Brim','toad_hat',['Visual/Hat/Cone','Visual/Hat/Band'])
def can():
    S='items/watering_can'; T=Shape('watering_can')
    ham=lambda p:noise3(p*V(95,95,95),3)
    dent=lambda q,g:q*(1+(noise3(np.stack([np.sin(g)*7.5,q[:,1]*92,np.cos(g)*7.5],1),3)-.5)[:,None]*.050*V(1,0,1))
    cu=lambda p:(mix(flatc(p,'a85a34'),flatc(p,'e08e5c'),sm(.25,.75,ham(p)))*(.82+.3*noise3(p*330,5))[:,None])*(1-.0*p[:,:1]); green=lambda p,c:mix(c,flatc(p,'5f9080'),.8*sm(.60,.74,noise3(p*46,9))*sm(.05,.0,np.abs(p[:,1]-.03)))
    T.add('copper',lathe([(0,.001),(.070,.001),(.0785,.004),(.0815,.013),(.0800,.026),(.0815,.050),(.0800,.080),(.0735,.108),(.0640,.128),(.0565,.139),(.0550,.146),(.0585,.1505),(.0580,.1535),(.0545,.1540),(.0510,.1500),(.0500,.1420),(.0540,.130),(.0600,.121),(0,.1190)],110,120,dent),lambda p:mix(green(p,cu(p)),flatc(p,'2a1a18'),.8*sm(.050,.040,np.hypot(p[:,0],p[:,2]))*sm(.115,.118,p[:,1])))
    for y,r,q in((.0265,.0808,.0034),(.1175,.0708,.0024)): T.add('brass',hoop(r,q,90),'d6a040',(0,y,0))
    for i in range(16): a=i/16*TAU; T.add('brass',ball(.0026,seg=12,rings=8),'e6b450',(math.sin(a)*.0834,.0265,math.cos(a)*.0834))
    for i,(a,k) in enumerate(((90,1),(118,0),(62,0),(-90,1),(-118,0),(-62,0))):                 # a moon between two stars on either side
        t=math.radians(a); T.add('brass',at(plate(crescent(.0165,30) if k else star(.0080,5,.45),.0026,.0008),(math.sin(t)*.0806,.072 if k else .078,math.cos(t)*.0806),(0,a,0)),'e0ac45')
    # the spout, braced, and a proper sprinkler
    sp=[(0,.034,-.066),(0,.046,-.094),(0,.074,-.128),(0,.112,-.164),(0,.150,-.198),(0,.176,-.219)]; T.add('copper',cord(sp,lambda t:.0195-.0100*t**.75,50,28),lambda p:cu(p)); T.add('brass',at(hoop(.0205,.0030,40),(0,.0345,-.0700),stand((0,.42,-.9))),'d6a040')
    T.add('brass',cord([(0,.126,-.058),(0,.133,-.090),(0,.128,-.130),(0,.122,-.158)],.0036,30,10),'cf983a'); T.add('brass',at(hoop(.0125,.0026,32),(0,.1165,-.168),stand((0,.72,-.69))),'cf983a')
    R=rot(-42,0,0); rose=at(turnz(lathe([(0,-.022),(.0090,-.022),(.0100,-.014),(.0160,-.004),(.0265,.0045),(.0305,.0075),(.0310,.0100),(.0290,.0122),(.0150,.0160),(0,.0172)],40,60)),(0,0,0),(0,180,0)); T.add('brass',at(rose,(0,.182,-.226),rot(42,0,0)),'d6a040',g=.25)
    for k,n in((0,1),(.0085,6),(.0165,12),(.0238,18)):
        for i in range(n): a=i/n*TAU+k*90; h=float(np.interp(k,[0,.015,.029],[.0170,.0158,.0120])); T.add('ink',at(ball(.0014,(1,1,.5),8,6),V(0,.182,-.226)+rot(42,0,0)@V(math.sin(a)*k,math.cos(a)*k,-h)),'1c1618')
    # the handle: the hand holds it where the old one was
    h=[(0,.0400,.0780),(0,.0480,.0960),(0,.0580,.1150),(0,.0680,.1260),(0,.0840,.1340),(0,.1090,.1390),(0,.1350,.1360),(0,.1500,.1270),(0,.1620,.1150),(0,.1720,.1000),(0,.1735,.0860),(0,.1640,.0690),(0,.1480,.0560)]
    T.add('brass',cord(h,lambda t:.0082+.0024*math.exp(-((t-.42)/.20)**2),80,18),lambda p:flatc(p,'b98434')*(.78+.42*noise3(p*90,4))[:,None]); T.add('leather',cord([h[i] for i in range(4,8)],.01065,30,18),lambda p:mix(flatc(p,'5c3020'),flatc(p,'8f5236'),sm(.2,.9,np.sin(p[:,1]*900+p[:,0]*160))))
    for q in(h[0],h[-1]): T.add('brass',ball(.0118,(1,1,.8),20,14),'d6a040',q)
    place(S,'Can','watering_can',['Hoop','Opening','Spout','Rose','Handle'])
run('fittings',perch,bell,crate,player,table,stump,can)
