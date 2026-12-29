# What the raven brings, and the two shelves it stands on. Every trinket stands on 0 and faces +Z, about 11 cm high at most.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
GLASS='res://props/curiosities/clear_glass.tres'
def trinket(n,**o): T=Shape('trinket_'+n); on('trinkets/scenes/'+n,'Model','trinket_'+n,**o); return T
def crown():
    T=trinket('crown'); r=.0385; n=5
    H=lambda g:.021+.030*np.abs(np.cos(g*n/2))**2.6                                 # five points, high between low curves
    def bend(q,g): y=q[:,1]; h=H(g); rr=1+.20*(y*h/.05)**2; s=1+.02*np.sin(g*2+.6); return np.stack([q[:,0]*rr*s*1.03,y*h+.004+.0012*np.sin(g*3),q[:,2]*rr/s],1)
    band=[(r,.0),(r+.0006,.2),(r+.0006,.45),(r+.0004,.75),(r,.97),(r-.0010,1.0),(r-.0020,.97),(r-.0024,.7),(r-.0024,.3),(r-.0022,0),(r,.0)]
    T.add('brass',shell(band,40,200,bend),'d9a238',g=.35,sc=60)
    for y,q in((.0055,.0030),(.0165,.0015)): T.add('brass',hoop(r+.0010,q,72),'e8b84a',(0,y,0),k=(1.03,1,1))
    for i in range(40): g=i*TAU/40; T.add('brass',ball(.0012,seg=8,rings=6),'f0c860',(math.sin(g)*(r+.0022)*1.03,.0205-.0042,math.cos(g)*(r+.0022)))
    for i in range(n):
        g=i*TAU/n; d=V(math.sin(g)*1.03,0,math.cos(g)); y=float(H(np.array([g]))[0]); rr=(r)*(1+.20*(y/.05)**2); tip=d*rr+V(0,y+.0052,0); T.add('brass',ball(.0036,seg=16,rings=10),'efc24e',tip)
        # a stone in a setting on every point, a smaller one between
        for a,h,q,c in((0,.0255,.0052,'c8262c'),(TAU/n/2,.0110,.0034,'2f8f8a' if i%2 else '6a3fa0')):
            e=V(math.sin(g+a)*1.03,0,math.cos(g+a)); R=aim(e); o=e*(r+.0008+.004*(h>.02)*.4)+V(0,h,0); T.add('brass',turnz(lathe([(0,-.001),(q*1.05,-.001),(q*1.28,.0010),(q*1.18,.0024),(q*.9,.0022),(0,.002)],0,24)),'f0c65a',o,R)
            T.put('eye_gloss',ball(q,(1,1.12 if q>.004 else 1,.62),24,14),o+e*.0022,R,1.,lambda p,c=c,q=q:np.minimum(mix(np.tile(col(c)*.75,(len(p),1)),np.tile(col(c)*1.7,(len(p),1)),sm(-.4,1.1,(p[:,0]*.5-p[:,1])/q)),1.9))
    # a velvet cap, puffed out between the seams
    T.add('blanket',lathe([(r-.003,.006),(r-.004,.014),(r-.008,.023),(.018,.029),(.006,.0275),(0,.027)],24,80,lambda q,g:q*V(1.03,1,1)+np.stack([0*g,-.0035*np.abs(np.cos(g*n/2))**.5*0-.0022*(1-np.abs(np.sin(g*n)))**2*sm(.034,.02,np.hypot(q[:,0],q[:,2])),0*g],1)),'6d2338',g=.4,sc=50); T.add('brass',ball(.0030,(1,.8,1),14,8),'f0c65a',(0,.0285,0))
def key():
    T=trinket('key')
    B=.012; T.add('wood_dark',lathe([(0,0),(.024,0),(.0255,.003),(.0235,.006),(.0190,.0085),(.0125,.0105),(.0110,.0115),(0,.012)],36,48),'5b3524',g=.4); T.add('brass',hoop(.0243,.0008,48),'d8a03c',(0,.0045,0))
    prof=[(0,B-.002),(.0036,B-.002),(.0036,B+.034),(.0052,B+.0355),(.0052,B+.0375),(.0040,.0505),(.0062,.0525),(.0066,.0545),(.0050,.0565),(.0044,.0585),(.0062,.0605),(.0030,.0635),(0,.064)]
    T.add('brass',lathe(prof,0,28),'c78f34',g=.5,sc=90)
    # the bit, cut like a little tower
    bit=[(.002,.0),(.0190,.0),(.0190,.0048),(.0145,.0048),(.0145,.0078),(.0190,.0078),(.0190,.0150),(.0160,.0150),(.0160,.0180),(.0190,.0180),(.0190,.0225),(.002,.0225)]; T.add('brass',plate(bit,.0052,.0008),'cf983a',(0,B+.006,-.0026),g=.5,sc=90)
    # the bow is a moon that holds a star
    m=.0265; T.add('brass',plate(crescent(m,44,.78,.40),.0072,.0016),'d9a43f',(-.0040,.0635+m*.92,-.0036),(0,0,48),g=.4,sc=70)
    T.add('brass',plate(star(.0098,5,.46),.0060,.0014),'f0c65a',(.0055,.0635+m*1.22,-.0030),(0,0,10)); T.add('brass',cord([(-.0025,.0635+m*.18,0),(.0035,.0635+m*.90,0)],.0015,4),'d9a43f')
    for a in(150,185,220,255): g=math.radians(a); T.add('copper',ball(.0017,(1,1,.6),12,8),'8a4a28',(-.004+math.cos(g)*m*.80,.0635+m*.92+math.sin(g)*m*.80,.0038))
def marble():
    # weather in a ball of glass, and somebody under an umbrella
    T=trinket('marble'); R=.0385; Y=.0465
    T.add('wood_dark',lathe([(.0165,.0055),(.0240,.0050),(.0272,.0085),(.0268,.0130),(.0232,.0150),(.0205,.0122),(.0165,.0055)],30,56),'5d3727',g=.4); T.add('brass',hoop(.0262,.0011,56),'d9a43f',(0,.0140,0))
    for i in range(3): g=i*TAU/3+.52; T.add('brass',ball(.0056,(1,.85,1),18,12),'c99236',(math.sin(g)*.0215,.0046,math.cos(g)*.0215))
    T.put(GLASS,ball(R,seg=64,rings=40),(0,Y,0))
    dome=lambda p:np.linalg.norm(p-V(0,Y,0),axis=1)-(R-.0024)
    hill=both(.0010,dome,lambda p:p[:,1]-(Y-.0165+.0030*np.sin(p[:,0]*110+1)+.0022*np.sin(p[:,2]*130))); T.add('leaf',skin(hill,(-.04,.005,-.04),(.04,.042,.04),.0012),lambda p:mix(flatc(p,'567f45'),flatc(p,'8a9a4c'),noise3(p*260))*(.75+.5*noise3(p*900,3))[:,None])
    cl=join(.004,ell((-.010,Y+.017,-.002),(.0125,.0085,.0105)),ell((.006,Y+.020,.000),(.0135,.0100,.0115)),ell((.018,Y+.0145,.001),(.0090,.0065,.0080)),ell((-.020,Y+.013,.001),(.0080,.0055,.0070)),ell((.000,Y+.014,.009),(.0100,.0060,.0070)))
    T.add('snow',skin(push(cl,lambda p:.0014*(noise3(p*330)-.4)),(-.036,Y-.002,-.02),(.036,Y+.038,.024),.0011),lambda p:mix(flatc(p,'6f7698'),flatc(p,'dfe2f2'),sm(Y+.008,Y+.024,p[:,1])))
    rng=np.random.default_rng(5)
    for i in range(34): x,z=rng.uniform(-.023,.024),rng.uniform(-.013,.016); y=rng.uniform(Y-.011,Y+.008); T.add('moonlight',cord([(x,y,z),(x-.0007,y-.0034,z)],.00028,2,6),'9fc4ee')
    # the somebody: coat, red hat, crossed arms, a black umbrella too small to help
    o=V(.004,Y-.0148,.010); T.add('amber',lathe([(0,-.001),(.0036,-.001),(.0030,.0045),(.0018,.0078),(0,.0082)],14,20),'d8a52c',o); T.add('skin',ball(.0021,seg=14,rings=10),'e0a57c',o+V(0,.0098,0)); T.add('red_cap',lathe([(.0029,.0106),(.0021,.0112),(.0010,.0140),(0,.0156)],8,16),'a83028',o)
    T.add('wood_dark',cord([o+V(.0034,.004,.001),o+V(.0034,.0185,.001)],.0003,3,6),'3a2620'); T.add('ink',lathe([(0,.0200),(.0030,.0190),(.0066,.0162),(.0068,.0158),(0,.0172)],0,24,lambda q,g:q+np.stack([0*g,.0006*np.cos(g*8)*sm(.003,.0066,np.hypot(q[:,0],q[:,2])),0*g],1)),'2b2433',o+V(.0034,0,.001))
def snail():
    T=trinket('snail',at=[.5,0,.866,0,1,0,-.866,0,.5,0,0,0])
    f=join(.0055,chain([(0,.0065,-.054),(0,.0085,-.030),(0,.0105,.0),(0,.0125,.028),(0,.0230,.044),(0,.0390,.051)],[.0022,.0085,.0118,.0112,.0098,.0094],26),ell((0,.0050,-.004),(.0165,.0050,.046)),ell((0,.0440,.0560),(.0098,.0090,.0108)))
    f=push(f,lambda p:.0008*np.sin(p[:,2]*620+np.abs(p[:,0])*300)*sm(.030,.010,p[:,1])); f=join(.0025,f,mirror(chain([(.0042,.050,.0590),(.0085,.0600,.0640),(.0098,.0700,.0660)],[.0023,.0017,.0019],10)),mirror(chain([(.0046,.0385,.0630),(.0066,.0362,.0670)],[.0019,.0014],6)))
    f=cut(.0010,f,lambda p:p[:,1]); f=cut(.0012,f,ell((0,.0395,.0672),(.0052,.0011,.0030)))
    T.add('clay',skin(f,(-.022,-.004,-.062),(.022,.076,.078),.00115),lambda p:mix(mix(flatc(p,'b0713f'),flatc(p,'d9a673'),sm(.012,.002,p[:,1])),flatc(p,'7d4526'),sm(.55,.72,noise3(p*V(210,210,120),2))*sm(.008,.020,p[:,1]))*(.85+.3*noise3(p*400))[:,None])
    for s in(-1,1): T.put('eye_gloss',ball(.0042,seg=20,rings=14),(s*.0100,.0725,.0665),None,1.,lambda p:np.where((p[:,2:]>.0024)&(np.abs(p[:,:1])<.0030)&(p[:,1:2]<.0022),V(.05,.04,.05),V(1.7,1.6,1.35))); T.add('clay',ball(.0047,(1,.62,1),18,10),'b0713f',(s*.0100,.0748,.0660),(-14,0,s*8))
    # the shell: a coil of brass that rises to both sides, riveted, with wheels at work in the middle
    C=V(0,.0445,-.010); P=[];Rr=[]; N=150
    for i in range(N): t=i/(N-1); a=-.9-t*2.107*TAU; r=.0045+.0225*t**1.25; P.append(C+V(0,math.sin(a)*r,math.cos(a)*r)); Rr.append(.0042+.0078*t**1.15)
    T.add('brass',sweep(P,lambda t:circ(np.interp(t,np.linspace(0,1,N),Rr),24)*V(1.12,1.0) if False else circ(float(np.interp(t,np.linspace(0,1,N),Rr)),24)*np.array([1.18,1.0]),0,(1,0,0)),lambda p:flatc(p,'d09a3c')*(.72+.5*noise3(p*150,3))[:,None]*(1-.35*(np.sin(np.arctan2(p[:,1]-C[1],p[:,2]-C[2])*26)>.93))[:,None])
    for s in(-1,1):
        T.add('iron',turnz(lathe([(0,0),(.0110,0),(.0120,.0012),(.0110,.0024),(0,.0024)],0,36)),'3b3440',C+V(s*.0080,0,0),(0,90*s,0))
        for y,z,q,n,c,d in((.0022,.0030,.0074,12,'e6b84e',.0112),(-.0052,-.0046,.0048,9,'b3683a',.0122),(.0062,-.0058,.0036,8,'d8d8e2',.0116)): T.add('brass' if c!='d8d8e2' else 'silver',plate(gear(q,n),.0018,.0004),c,C+V(s*d,y,z),(0,90*s,0)); T.add('brass',ball(q*.26,(1,1,1),12,8),'f0cc6a',C+V(s*(d+.0018),y,z))
    # its key, wound to the end
    T.add('brass',cord([C+V(0,.020,-.026),C+V(0,.027,-.037)],.0019,6),'c08a30')
    for s in(-1,1): T.add('brass',loop([C+V(s*x,.0275+y*.55,-.0385-y*.75) for x,y in((.0008,0),(.0062,-.0052),(.0125,-.0010),(.0110,.0062),(.0045,.0060))],.0016,40),'e0ac45')
def soldier():
    T=trinket('soldier'); wear=lambda c,seed:(lambda p:mix(c(p),flatc(p,'b9b6bd'),sm(.76,.80,noise3(p*230,seed))*.85))
    # he sits on his drum
    T.add('red_cap',lathe([(0,.002),(.0245,.002),(.0252,.018),(.0245,.034),(0,.034)],0,56),'a8322c',(0,0,-.012),g=.35)
    for y in(.0035,.0325): T.add('brass',hoop(.0252,.0026,56),'d9a43f',(0,y,-.012))
    T.add('cream',lathe([(0,.0360),(.0225,.0356),(.0238,.0340)],0,48),'eadfc2',(0,0,-.012))
    for i in range(12): a,b=i*TAU/12,(i+.5)*TAU/12; T.add('cream',cord([(math.sin(a)*.0262,.031,math.cos(a)*.0262-.012),(math.sin(b)*.0266,.005,math.cos(b)*.0266-.012),(math.sin(a+TAU/12)*.0262,.031,math.cos(a+TAU/12)*.0262-.012)],.0007,10,8),'efe6cf')
    Z=-.010; k=lambda x:sm(.0006,.0,np.abs(x))
    legs=join(.004,mirror(chain([(.0065,.0405,Z),(.0105,.0415,.012),(.0110,.0385,.0195),(.0108,.0230,.0215),(.0106,.0105,.0215)],[.0078,.0070,.0063,.0052,.0049],24)),ell((0,.0420,Z),(.0130,.0080,.0095)))
    T.add('slate',skin(legs,(-.024,.002,-.026),(.024,.056,.034),.0011),wear(lambda p:mix(flatc(p,'39456e'),flatc(p,'e2b24a'),k(np.abs(p[:,0])-.0172+.35*np.clip(.034-p[:,1],0,1)*0)*(p[:,1]<.036)*0),3))
    bo=mirror(join(.0035,chain([(.0106,.0165,.0215),(.0106,.0060,.0215)],[.0062,.0056],5),ell((.0112,.0040,.0275),(.0058,.0044,.0108)))); T.add('ink',skin(cut(.0006,bo,lambda p:p[:,1]-.0003),(-.022,-.002,.012),(.022,.026,.042),.0010),'25202b',g=.6,sc=90)
    # coat: chest out, tails behind, arms bent with the hands on his knees
    coat=join(.005,ell((0,.0560,Z),(.0128,.0135,.0098)),ell((0,.0660,Z+.0005),(.0142,.0082,.0092)),ell((0,.0455,Z-.0015),(.0132,.0075,.0105))); arm=mirror(chain([(.0135,.0690,Z),(.0210,.0575,Z+.001),(.0165,.0480,.0100)],[.0056,.0050,.0043],16)); coat=join(.002,coat,arm,chain([(0,.0445,-.020),(0,.0375,-.0385)],[.0072,.0052],6))
    def red(p):
        c=flatc(p,'b3322b')*(.85+.3*noise3(p*200))[:,None]; f=sm(Z+.004,Z+.0065,p[:,2]); x=np.abs(p[:,0]); body=(x<.0125)*(p[:,1]>.047)
        c=mix(c,flatc(p,'f0ead6'),body*f*sm(.0011,.0007,np.abs(np.abs(p[:,0]-(p[:,1]-.058)*.62*0)-0*x-np.abs(p[:,1]-.058)*.75-.0010))); c=mix(c,flatc(p,'e3b045'),(p[:,1]<.0495)*(p[:,1]>.0470)*(x<.016)*(p[:,2]<.0022)*1.); c=mix(c,flatc(p,'e9e2cf'),(x>.0145)*(p[:,1]<.0515)*(p[:,2]>.0045)*(p[:,2]<.0085)*1.); return c
    T.add('red_cap',skin(coat,(-.030,.030,-.048),(.030,.080,.020),.00095),wear(red,8))
    for i in range(4): T.add('brass',ball(.0011,seg=10,rings=8),'f2cc60',(0,.0520+.0050*i,Z+.0101-.0009*abs(i-1.2)))
    for s in(-1,1):
        T.add('skin',ball(.0046,(1,.72,1.15),16,10),'dfa67c',(s*.0152,.0476,.0128)); T.add('brass',lathe([(0,.0030),(.0048,.0020),(.0064,.0),(.0060,-.0010),(0,-.0006)],14,24),'e8b84c',(s*.0142,.0732,Z),(0,0,-s*22))
        for j in range(7): g=j/6*PI-PI/2; T.add('brass',cord([(s*(.0142+.0055*math.cos(g)),.0722-.0022*math.cos(g),Z+math.sin(g)*.0055),(s*(.0148+.0064*math.cos(g)),.0672-.0024*math.cos(g),Z+math.sin(g)*.0062)],.0007,3,8),'d29a35')
    # a tired face
    H=V(0,.0855,Z+.0015); face=join(.0022,ell(H,(.0108,.0116,.0108)),ell(H+V(0,-.0012,.0112),(.0027,.0030,.0033)),mirror(ell(H+V(.0060,-.0040,.0072),(.0036,.0032,.0032))),mirror(ell(H+V(.0108,-.0004,-.0010),(.0018,.0034,.0026))),cap((0,.071,Z),(0,.079,Z),.0062,.0062))
    T.add('skin',skin(face,(-.016,.068,-.024),(.016,.1,.012),.0008),lambda p:mix(flatc(p,'e2ab82'),flatc(p,'d0654c'),np.exp(-((np.abs(p[:,0])-.0066)**2+(p[:,1]-H[1]+.0040)**2)/.0000095)*sm(0,.006,p[:,2]-Z)*.75+.55*np.exp(-(p[:,0]**2+(p[:,1]-H[1]+.0012)**2)/.000007)*sm(.008,.012,p[:,2]-H[2]))*(1-.0*p[:,:1]))
    for s in(-1,1):
        T.add('ink',ball(.0014,(1,1.1,.6),12,8),'1c1620',H+V(s*.0040,.0022,.0098),(0,s*20,0)); T.add('skin',ball(.0021,(1.05,.55,.62),14,8),'cf9169',H+V(s*.0041,.0036,.0095),(12,s*20,-s*10)); T.add('wood_dark',cord([H+V(s*.0020,.0064,.0100),H+V(s*.0044,.0066,.0094),H+V(s*.0070,.0050,.0076)],lambda t:.0008*(1-.5*t),8,8),'4a2c1c')
        T.add('wood_dark',cord([H+V(s*.0004,-.0040,.0122),H+V(s*.0042,-.0052,.0112),H+V(s*.0084,-.0046,.0088),H+V(s*.0112,-.0012,.0070)],lambda t:.0017*(1-.75*t)+.0002,14,10),'5a3420')
    T.add('ink',lathe([(.0102,.0895),(.0112,.0905),(.0110,.0945),(.0116,.1060),(.0128,.1170),(.0124,.1184),(0,.1190)],28,48),'262030',(0,0,Z+.0015),(-4,0,0),g=.5,sc=70); vz=Z+.0100
    T.add('ink',at(lathe([(0,0),(.0104,-.0002),(.0110,-.0008),(.0100,-.0012),(0,-.0006)],0,36),(0,.0921,Z+.0062),(16,0,0),(1.02,1,.85)),'1c1822'); T.add('brass',hoop(.0111,.0008,40),'e0ac45',(0,.0935,Z+.0012)); T.add('brass',plate(star(.0050,8,.62),.0012,.0003),'f0c65a',(0,.1040,Z+.0132),(6,0,0))
    T.add('red_cap',skin(push(chain([(0,.1165,Z+.0095),(0,.1235,Z+.0105),(.0004,.1315,Z+.0085)],[.0016,.0034,.0024],8),lambda p:.0007*np.sin(p[:,1]*1900+p[:,0]*900)),(-.007,.11,-.01),(.007,.138,.012),.0008),'d8453a')
def pebble():
    T=trinket('stone'); E=V(0,.0452,0)
    base=lambda p:ell(E,(.0610,.0450,.0405))(p)-.0042*(noise3(p*34,3)-.5)-.0016*(noise3(p*90,7)-.5)-.0040*np.sin(p[:,0]*28+1)*np.sin(p[:,1]*30)
    brow=mirror(chain([(.0050,.0585,.0385),(.0170,.0640,.0365),(.0310,.0610,.0290)],[.0050,.0058,.0030],10)); nose=join(.004,chain([(0,.0590,.0385),(.0005,.0480,.0435),(.0010,.0400,.0470)],[.0040,.0052,.0078],8),mirror(ell((.0072,.0385,.0425),(.0042,.0038,.0040)))); f=join(.0065,base,brow,nose,ell((.001,.0170,.0330),(.0150,.0075,.0085)),mirror(ell((.0250,.0370,.0310),(.0110,.0090,.0070))))
    f=cut(.0022,f,mirror(ell((.0185,.0540,.0405),(.0098,.0040,.0062),(0,0,-9)))); f=join(.0010,f,mirror(ell((.0180,.0522,.0330),(.0082,.0042,.0045)))); f=cut(.0016,f,mirror(chain([(.0100,.0528,.0405),(.0185,.0542,.0396),(.0265,.0512,.0365)],.0011,10)))
    f=cut(.0018,f,(lambda p:np.maximum(chain([(-.0200,.0215,.036),(-.0070,.0262,.036),(.0080,.0258,.036),(.0200,.0195,.036)],[.0008,.0019,.0018,.0008],16)(p*V(1,1,0)+V(0,0,.036)),.0365-.0011*0-p[:,2]))); f=cut(.0014,f,lambda p:p[:,1]-.0004)
    def c(p):
        q=noise3(p*24,1); a=mix(flatc(p,'8d8792'),flatc(p,'b3a9a6'),sm(.3,.7,q)); a=a*(.82+.36*noise3(p*420,2))[:,None]; band=np.exp(-((p[:,1]-.074-.22*p[:,0]-.004*noise3(p*60))/.0021)**2); a=mix(a,flatc(p,'e2ddda'),band*.8); return mix(a,flatc(p,'6f8248'),sm(.60,.75,noise3(p*46,9))*sm(.030,.008,p[:,1]+p[:,2]*.25)*.9)
    T.add('stone_light',skin(f,(-.07,-.003,-.05),(.07,.098,.058),.00135),c)
def thimble():
    T=trinket('thimble'); R=lambda y:np.interp(y,[0,.004,.040,.052],[.0268,.0262,.0212,.0196])
    # it stands open side up, full to the brim, in a saucer of its own rim
    def dim(q,g):
        y=q[:,1].mean(); out=np.hypot(q[:,0],q[:,2]).mean()
        if not(.011<y<.0405) or q[:,3 if False else 0].max()<0: return q
        row=(y-.011)/.0036; i=math.floor(row); h=max(0,1-((row-i-.5)*2)**2); n=34; d=np.clip(np.cos((g*n+i%2*PI)),-.2,1); d=(d+.2)/1.2; k=1-.0013*h*d**1.5/out*(1 if out>R(y)-.0009 else 0); return q*np.stack([k,np.ones_like(k),k],1)
    r=lambda y:float(np.interp(y,[0,.046],[.0195,.0262])); ys=np.linspace(.0045,.0425,130); prof=[(0,0),(.0150,.0),(.0185,.0012),(.0196,.0040)]+[(r(y),y) for y in ys]+[(.0262,.0438),(.0276,.0452),(.0279,.0470),(.0268,.0484),(.0246,.0482),(.0240,.0460),(.0222,.0300),(0,.0290)]
    R=r; T.add('silver',lathe(prof,0,272,dim),lambda p:mix(flatc(p,'c9c8d6'),flatc(p,'77728a'),sm(.0,.0010,np.interp(p[:,1],[0,.046],[.0195,.0262])-np.hypot(p[:,0],p[:,2]))*(p[:,1]>.008)*(p[:,1]<.042)*.75)); T.add('silver',hoop(.0256,.0007,72),'e6e4ef',(0,.0425,0)); 
    for i in range(16): g=i*TAU/16; T.add('silver',plate(crescent(.0024,10,.8,.42) if i%2 else star(.0021,5,.45),.0007,.0002),'eceaf4',(math.sin(g)*.0274,.0465,math.cos(g)*.0274),(0,math.degrees(g),0))
    T.put('moonlight',lathe([(.0243,.0452),(.0240,.0462),(.0180,.0474),(.0080,.0482),(0,.0484)],20,64,lambda q,g:q+np.stack([0*g,.0005*np.sin(np.hypot(q[:,0],q[:,2])*900+g*2)*sm(.0243,.02,np.hypot(q[:,0],q[:,2])),0*g],1)),tint=lambda p:mix(flatc(p,'aab8ff')*1.6,flatc(p,'ffffff')*1.9,sm(.022,.004,np.hypot(p[:,0],p[:,2]-.004)))/alb('moonlight')*.9)
    T.put('moonlight',skin(join(.0022,cap((.0165,.0468,.0165),(.0196,.0478,.0196),.0016,.0019),cap((.0200,.0470,.0200),(.0188,.0350,.0188),.0016,.0014),ell((.0186,.0325,.0186),(.0022,.0034,.0022))),(.010,.024,.010),(.026,.054,.026),.0007),tint=1.2)
    for x,y,z,q in((-.012,.056,.004,.0010),(.006,.062,-.006,.0013),(.001,.070,.006,.0008)): T.put('moonlight',ball(q,seg=10,rings=8),(x,y,z),tint=1.5)
def tooth():
    T=trinket('tooth')
    # on the smallest of cushions
    def tuft(q,g): y=q[:,1]; rr=np.hypot(q[:,0],q[:,2])/.034; sq=(np.abs(np.cos(g))**5+np.abs(np.sin(g))**5)**(-1/5)*.90; return np.stack([q[:,0]*sq,y-.0050*np.exp(-(rr/.30)**2)*(y>.008),q[:,2]*sq],1)
    pr=[(0,.0008),(.020,.0006),(.0290,.0020),(.0335,.0065),(.0318,.0115),(.0230,.0158),(.0110,.0168),(0,.0168)]; T.add('blanket',lathe(pr,34,96,tuft),'7d2f4c',g=.35,sc=60)
    a=np.linspace(0,TAU,97)[:-1]; T.add('amber',sweep([(math.sin(g)*.0340*(abs(math.cos(g))**5+abs(math.sin(g))**5)**(-1/5)*.90,.0066,math.cos(g)*.0340*(abs(math.cos(g))**5+abs(math.sin(g))**5)**(-1/5)*.90) for g in a],lambda t:circ(.0013+.0004*math.sin(t*TAU*60),8),0,None,False,True),'d8a340')
    for sx in(-1,1):
        for sz in(-1,1): q=V(sx*.0318,.0066,sz*.0318); T.add('amber',ball(.0030,seg=14,rings=10),'e2b04c',q); [T.add('amber',cord([q,q+V(sx*(.004+.002*math.sin(j*2)),-.003,sz*(.004+.002*math.cos(j*2.4))),q+V(sx*(.006+.003*math.sin(j*2)),-.0058,sz*(.006+.003*math.cos(j*2.4)))],.0007,5,8),'d8a340') for j in range(5)]
    # a fang with its root, scorched at the tip
    ax=[(-.0075,.0200,0),(-.0080,.0330,0),(-.0040,.0480,0),(.0050,.0630,0),(.0175,.0745,0)]; f=join(.004,lambda p:chain(ax,[.0130,.0142,.0110,.0064,.0010],24)(p*V(1,1,1.12))/1.05,mirror(lambda p:ell((-0.0,0,0),(.0001,)*3)(p)+9)); f=join(.003,f,chain([(-.0150,.0215,.003),(-.0180,.0150,.004)],[.0065,.0038],5),chain([(.0010,.0205,-.003),(.0040,.0150,-.004)],[.0060,.0035],5)); f=push(f,lambda p:-.0006*np.abs(np.sin(np.arctan2(p[:,2],p[:,0]+.007)*7))*sm(.040,.028,p[:,1]))
    crack=chain([(.0000,.0610,.0070),(-.0010,.0520,.0095),(.0015,.0450,.0120),(-.0030,.0380,.0140)],.0003,16); f=cut(.0006,f,crack)
    def c(p): a=mix(flatc(p,'f3ead0'),flatc(p,'c9a06a'),sm(.036,.024,p[:,1]+.004*noise3(p*200))); a=a*(.88+.22*noise3(p*V(500,60,500)))[:,None]; return mix(a,flatc(p,'2a1c1a'),sm(.058,.072,p[:,1]+.010*(noise3(p*170,4)-.5))*.88)
    T.add('bone',skin(f,(-.028,.010,-.02),(.024,.080,.02),.0009),c)
def shelf():
    # two boards on carved brackets, a rail behind, a rack for letters
    T=Shape('trinket_shelf'); S='props/trinket_shelf'; on_=[ 'Visual/'+n for n in('Bracket','Bracket2','Board2','Bracket3','Bracket4','CupInside','Rack','Rack2','Rack3','RackBase','Cup','Box')]; place(S,'Visual/Board','trinket_shelf',on_)
    prof=[(0,.0),(.236,.0),(.250,.006),(.256,.018),(.252,.030),(.258,.038),(.256,.047),(.248,.050),(0,.050)]
    for y0 in(-.025,.455):
        # the board: an edge with a round, a groove and a lip, seen from the side; ends a little worn
        q=[(z,y) for z,y in prof]; T.add('wood',at(plate([(-z,y) for z,y in q],1.300,.003),(-.65,y0,0),(0,90,0)),lambda p:mix(flatc(p,'7a5236'),flatc(p,'94653f'),noise3(p*V(4,60,46),int(y0*9)))*(.82+.34*noise3(p*V(9,200,190),3))[:,None])
        T.add('wood_dark',block((1.24,.020,.012),1.),'4c3026',(0,y0+.060,.010)); 
        for i in range(-3,4): T.add('brass',turnz(lathe([(0,.0036),(.0038,.0028),(.0052,0),(0,-.001)],10,18)),'d29b3c',(i*.180,y0+.0145,.2535))
        a=[(-.50,.0)]+[(x,-.030*(.30+.70*abs(math.cos(x/.50*PI*1.5)))-.010*math.exp(-(x/.05)**2)) for x in np.linspace(-.50,.50,81)]+[(.50,.0)]; T.add('wood_dark',plate([(x,y+y0+.002) for x,y in a][::-1],.016,.004),'56362a',(0,0,.205),g=.4); T.add('brass',plate(crescent(.0125,24),.004,.001),'e0ac45',(-.003,y0-.018,.2205))
        for s in(-1,1):
            o=[(0,.002),(.195,.002),(.205,-.006),(.198,-.018),(.180,-.022),(.160,-.020),(.142,-.030),(.128,-.050),(.108,-.062),(.090,-.060),(.080,-.068),(.074,-.088),(.056,-.108),(.040,-.112),(.034,-.122),(.036,-.136),(.028,-.146),(.012,-.146),(0,-.140)]; o=[(x,y) for x,y in spline(o[2:-1],70)[:,:2]] if False else o
            T.add('wood_dark',at(plate([(-z,y) for z,y in o],.034,.005),(s*.55-.017,y0+.001,0),(0,90,0)),'56362a',g=.4); 
            for d in(-1,1): T.add('wood_dark',sweep([(s*.55+d*.0165,y0-.034+math.sin(t)*(.004+.0030*t),.060+math.cos(t)*(.004+.0030*t)) for t in np.linspace(0,8.2,44)],lambda t:circ(.0034,10),0),'6f4835')
    # the rack: a base and three leaves with a cut-out moon, held by turned posts
    T.add('wood_dark',block((.226,.014,.196),1.),'4c3026',(.5,.032,.130),g=.4)
    for z,h in((.045,.150),(.135,.090),(.215,.090)):
        o=[(-.105,0),(.105,0),(.105,h*.72)]+[(.105*math.cos(t),h*.72+h*.28*(math.sin(t)**1.4 if math.sin(t)>0 else 0)+.004*math.cos(t*6)*math.sin(t)) for t in np.linspace(.10,PI-.10,30)]+[(-.105,h*.72)]; T.add('wood_dark',plate(o,.009,.0028),lambda p:mix(flatc(p,'5c3b2c'),flatc(p,'714a35'),noise3(p*V(90,5,90),int(z*99)))*(.85+.3*noise3(p*V(300,30,300)))[:,None],(.5,.027,z-.0045))
        if z>.2: T.add('brass',plate(crescent(.020,30),.003,.0008),'e0ac45',(.496,.068,z+.0040)); [T.add('brass',plate(star(.0062,5,.45),.003,.0006),'e0ac45',(.5+x,.068+y,z+.0040)) for x,y in((-.055,-.004),(.055,-.004),(.082,.006),(-.082,.006))]
    # a mug that has lost its handle's twin, for buttons
    c=(-.48,.025,.130)
    T.add('clay',shell([(0,.0),(.044,.0),(.050,.004),(.056,.030),(.062,.075),(.0655,.100),(.0665,.112),(.0640,.1165),(.0605,.1130),(.0590,.100),(.0585,.0985),(0,.0980)],60,72,lambda q,g:q*np.stack([1+.012*np.sin(g*2),np.ones_like(g),1+.012*np.cos(g*3)],1)),lambda p:mix(mix(flatc(p,'a85f3a'),flatc(p,'c07a4c'),noise3(p*V(20,160,20))),flatc(p,'3f7f80'),sm(.066,.070,p[:,1]+.010*np.sin(np.arctan2(p[:,0],p[:,2])*5)+.005*np.sin(np.arctan2(p[:,0],p[:,2])*11+1))),c,own=True); T.add('clay',sweep([(-.060,.088,0),(-.088,.092,0),(-.097,.066,0),(-.082,.036,0),(-.054,.030,0)],lambda t:boxy(.017,.011,20,2.6),24),'a85f3a',c,(0,-35,0))
    # a brass casket with a moon on the lid
    b=(.060,.505,.130); B=lambda m,p,h,pos=(0,0,0),r=None,**o:T.add(m,p,h,V(*b)+rot(0,20,0)@V(*pos),rot(0,20,0)@(np.eye(3) if r is None else rot(*r)),**o)
    B('brass',block((.098,.072,.070),1.),'b98434',(0,.046,0),g=.45,sc=60); B('brass',at(sweep([(-.049,0,0),(.049,0,0)],lambda t:np.stack([np.cos(np.linspace(0,PI,22))*.0355,np.sin(np.linspace(0,PI,22))*.030],1)[::-1],8,(0,1,0)),(0,.0825,0)),'c8933c',g=.45,sc=60); 
    for y in(.012,.080): B('brass',block((.104,.007,.076),1.),'e0ac45',(0,y,0))
    for x in(-.034,.034): B('copper',sweep([(x,.0830+.0312*math.sin(t),-.0368*math.cos(t)) for t in np.linspace(0,PI,20)],lambda t:boxy(.009,.003,16),0,None),'8f5230')
    for x in(-1,1):
        for z in(-1,1): B('brass',ball(.009,(1,.85,1),16,10),'d9a43f',(x*.042,.008,z*.028))
    B('brass',turnz(lathe([(0,.004),(.010,.0036),(.012,0),(0,-.001)],10,28)),'f0c65a',(0,.076,.0352)); B('ink',plate(disc(.0024,14),.001,.0002),'17131c',(0,.078,.0394)); B('ink',plate([(-.0010,-.007),(.0010,-.007),(.0008,0),(-.0008,0)],.001,.0002),'17131c',(0,.078,.0394)); B('brass',plate(crescent(.010,24),.0022,.0006),'f6d47a',(0,.044,.0345)); [B('brass',plate(star(.0042,5,.45),.0018,.0004),'f6d47a',(x,.044+y,.0347)) for x,y in((-.030,.006),(.030,.006),(-.022,-.012),(.022,-.012))]
def button():
    # every one of the ten keeps its color
    T=Shape('trinket_button'); r=.0155; f=both(.0010,lambda p:np.hypot(p[:,0],p[:,2])-r,lambda p:np.abs(p[:,1])-.0024); f=cut(.0014,f,lambda p:np.maximum(np.hypot(p[:,0],p[:,2])-.0112,.0008-p[:,1]))
    for a,b in((1,1),(1,-1),(-1,1),(-1,-1)): f=cut(.0006,f,(lambda a,b:lambda p:np.hypot(p[:,0]-a*.0036,p[:,2]-b*.0036)-.0016)(a,b))
    T.put('cream',skin(f,(-.018,-.005,-.018),(.018,.005,.018),.00055),tint=lambda p:(.86+.3*noise3(p*V(260,60,260),2))[:,None]*np.ones(3))
    for i in range(1,11): place('props/trinket_shelf','Visual/Buttons/Button'+(str(i) if i>1 else ''),'trinket_button',stay=True,keep=True)
run('trinkets',crown,key,marble,snail,soldier,pebble,thimble,tooth,shelf,button)
