# The pipe and what belongs to it, Prism Tabs, Toad Venom, the pondering orb, kettle and teacup.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'dye.py')).read()); exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'budkit.py'),encoding='utf8').read())
# the four pipeweeds as buds, in the color of their smoke: Old Tidewater, Widow's Plum, Emberleaf, Mossback
WEEDS=[[dict(deep='123c40',body='2f8a86',tip='7fd0c4',low='2f6a86',hair='ffb45a',frost='eefcff',mix=.35),dict(deep='173a34',body='3f9a78',tip='98d6b4',low='2c5f78',hair='f2923a',frost='eefcff',mix=.3)],
       [dict(deep='32184e',body='7a3f96',tip='b684cc',low='41305e',hair='f08a2c',frost='f2e6ff',mix=.3),dict(deep='2a1740',body='5f3f8e',tip='a082c8',low='47603a',hair='ffa04a',frost='f2e6ff',mix=.25)],
       [dict(deep='5a2412',body='c05a1a',tip='ee9a3c',low='8a3a22',hair='ffd06a',frost='fff4dc',mix=.3),dict(deep='4a2a14',body='b06a1e',tip='e8b04a',low='9a4424',hair='e85a24',frost='fff4dc',mix=.35)],
       [dict(deep='24401c',body='6a9a3c',tip='bcd878',low='3f6a2c',hair='f2782a',frost='fbffe8',mix=.2),dict(deep='2c461e',body='87a848',tip='d0dc8a',low='4a7030',hair='e8902c',frost='fbffe8',mix=.25)]]
# ---------------- the long pipe. Mouth at zero, bowl at -.53; radius and place of the bowl belong to the grip
def pipe():
    T=Hero('long_pipe'); C=[(0,0,.004),(0,-.001,-.03),(0,-.003,-.09),(0,-.008,-.17),(0,-.018,-.26),(0,-.034,-.35),(0,-.057,-.44),(0,-.080,-.500),(0,-.088,-.522)]
    P=spline(C,46); cut=5
    T.put('ink',rope(P[:cut+2],lambda t:.0066-.0012*math.sin(t*math.pi)*.8))
    T.put('brass',hoop(.0062,.0021,20),P[cut+2],(90+4,0,0)); T.put('brass',hoop(.0062,.0014,20),P[cut+3],(90+4,0,0))
    body=P[cut+2:]
    def bark(p): return 1+.10*wave(p,60)[...,None]*np.ones(3)
    T.put('wood_light',rope(body,lambda t:.0058+.0052*t**2.2+.0010*math.exp(-((t-.33)/.02)**2)+.0010*math.exp(-((t-.66)/.02)**2)),tint=bark)
    for i in (28,): T.put('brass',hoop(.0082,.0016,20),P[i],(76,0,0))
    # the bowl: an egg with leaves carved around its foot, leaning a little
    # a piece of its own, because the mirror shortens the stem
    T=Hero('pipe_bowl',(0,-.051,-.528),group='long_pipe'); B=(0,0,0); R=(-8,0,0)
    def carve(q,g):
        y=q[:,1]; r=np.hypot(q[:,0],q[:,2]); h=(y+.046)/.09; w=sm(.02,.2,h)*(1-sm(.55,.70,h)); k=np.abs(((g*7/TAU+0*h)%1)-.5)*2; leaf=np.clip(1-np.abs(k)/np.maximum(.95*np.sqrt(np.clip(1-h/.66,0,1)),.05),0,1); d=1+w*(.055*np.sqrt(leaf)-.020)
        return np.stack([q[:,0]*d,y,q[:,2]*d],1)
    prof=[(0,-.049),(.008,-.0485),(.016,-.045),(.0225,-.036),(.0275,-.024),(.0308,-.008),(.0322,.010),(.0322,.026),(.0312,.038)]
    def shade(p): h=(p[:,1]+.046)/.09; r=np.hypot(p[:,0],p[:,2]); return (1+.16*wave(p,45))*(1.0-.25*sm(.62,.0,h))
    T.put('leather',lathe(prof,26,70,carve),B,R,tint=lambda p:np.outer(shade(p),(1.15,1.0,.9)))
    T.put('brass',shell([(.0300,.034),(.0335,.0335),(.0350,.038),(.0348,.0455),(.0325,.0490),(.0288,.0480),(.0272,.0440),(.0270,.036),(.0300,.034)],24,40),B,R)
    T.put('brass',hoop(.0325,.0016,40),(B[0],B[1]+.0305,B[2]-.004),R)
    T.put('soot',shell([(.0275,.047),(.0268,.040),(.0255,.030),(.0,.030)],0,30,None,True),B,R)
    # shreds of weed around the ember
    rng=np.random.default_rng(4)
    for i in range(26):
        a=rng.uniform(0,TAU); r=.024*math.sqrt(rng.uniform(.1,1)); c=V(math.cos(a)*r,.0395+.002*rng.uniform(-1,1),math.sin(a)*r); d=V(*rng.normal(0,1,3))*V(1,.35,1); d=unit(d)*.006
        T.put('leather',rope([c-d,c+V(0,.002,0),c+d],.0011,4),B,R,tint=rng.uniform(.6,1.1))
    # a small stem below the bowl, as churchwardens have
    T.put('leather',lathe([(0,-.0145),(.004,-.013),(.0062,-.008),(.0085,.004)],10,16),(0,-.042,.006),(-8,0,0),tint=(1.05,.95,.85))
    E=Hero('pipe_ember',(0,-.0105,-.5336),group='long_pipe'); q=lathe([(0,.0020),(.008,.0018),(.016,.0010),(.022,-.0002),(.0262,-.0030),(.0262,-.006),(0,-.006)],26,48,lambda q,g:np.stack([q[:,0],q[:,1]+.0016*wave(q,420)*(q[:,1]>-.004),q[:,2]],1)); E.put('leather',q,(0,0,0),(-8,0,0),tint=lambda p:.55+.75*sm(-.2,.9,wave(p,300,2)))
    place('items/long_pipe','Ember','pipe_ember',keep=True,at=(0,-.0105,-.5336))
    place('items/long_pipe','Stem','long_pipe',['Stem%d'%i for i in range(2,10)]+['Rim','Inside']); place('items/long_pipe','Bowl','pipe_bowl',at=(0,-.051,-.528))
def knob(T,p,r=.016,m='brass'):
    T.put(m,lathe([(0,.026),(.010,.0245),(.0155,.017),(.0145,.009),(.007,.004),(.0065,0),(.012,-.001),(.0135,-.004)],22,24),p,(90,0,0),r/.0155)
def panel_door(T,cx,cy,z,w,h,mat='wood',inlay='wood_light',top=True):
    # a frame of rails and stiles around a sunken field, with an arch on top
    f=.045; d=.026
    for s in(-1,1): T.put(mat,block((f,h,d)),(cx+s*(w-f)/2,cy,z))
    T.put(mat,block((w-2*f+.004,f,d*.92)),(cx,cy-(h-f)/2,z)); T.put(mat,block((w-2*f+.004,f,d*.92)),(cx,cy+(h-f)/2,z))
    if top:
        a=(w-2*f)/2; xy=[(-a,0),(-a,-.055)]+[(-a+2*a*i/14,-.055+.043*math.sin(i/14*math.pi)) for i in range(1,14)]+[(a,-.055),(a,0)]; T.put(mat,plate([(x,y) for x,y in xy],d*.8,.004),(cx,cy+h/2-f+.002,z-d*.42))
    T.put(inlay,block((w-2*f+.01,h-2*f+.01,.010),.5),(cx,cy,z-.006))
# ---------------- cabinet, cradle and jars
def stand():
    T=Hero('pipe_cabinet',group='stand')
    # top with a molded edge, body, plinth, four round feet
    T.put('wood',block((.86,.034,.42),1.3),(0,.983,0)); T.put('wood',block((.82,.022,.385),1.4),(0,.957,0)); T.put('wood_dark',block((.79,.020,.360),1.4),(0,.938,0))
    T.put('wood_dark',block((.74,.80,.030)),(0,.525,-.150)); 
    for s in(-1,1): T.put('wood_dark',block((.030,.80,.32)),(s*.355,.525,0)); T.put('wood_dark',block((.046,.80,.046),1.5),(s*.352,.525,.148))
    T.put('wood_dark',block((.70,.80,.02)),(0,.525,.128)); T.put('wood_dark',block((.72,.045,.05),1.2),(0,.905,.140)); T.put('wood',block((.79,.075,.355),1.5),(0,.110,0)); T.put('wood_dark',block((.028,.72,.03),1.5),(0,.52,.150))
    for x in(-.33,.33):
        for z in(-.115,.125): T.put('wood_dark',lathe([(0,0),(.022,.001),(.034,.012),(.038,.030),(.032,.050),(.024,.062),(.030,.078),(0,.078)],20,24),(x,0,z))
    # a drawer front with a carved wave, then the doors
    for s in(-1,1):
        panel_door(T,s*.178,.52,.163,.31,.70)
        q=.52; T.put('brass',plate(crescent(.038) if s<0 else star(.036,8,.42),.003,.0008),(s*.178+(.006 if s<0 else 0),q+.06,.160),(0,0,-20 if s<0 else 0)); 
        for i in range(3): T.put('brass',plate(star(.009,4,.36),.0025,.0005),(s*.178+(i-1)*.034,q-.055-.018*(1-abs(i-1)),.160))
        knob(T,(s*.048,.52,.177),.0135); T.put('brass',lathe([(0,.0025),(.016,.0022),(.019,0)],0,24),(s*.048,.52,.174),(90,0,0))
        for y in(.27,.77): T.put('brass',rope([(s*.336,y-.022,.170),(s*.336,y+.022,.170)],.0055)); T.put('brass',ball(.0075,seg=14,rings=8),(s*.336,y+.026,.170)); T.put('brass',ball(.0075,seg=14,rings=8),(s*.336,y-.026,.170))
    # the cradle: turned posts, each with a brass hand to rest the pipe in
    T.put('wood_light',block((.62,.018,.060),1.4),(0,1.007,.12))
    for x in(-.27,.27):
        T.put('wood_light',lathe([(0,1.010),(.021,1.010),(.023,1.020),(.017,1.032),(.010,1.045),(.0085,1.09),(.012,1.13),(.0165,1.165),(.0165,1.185),(.011,1.215),(.0085,1.26),(.0090,1.32),(.0125,1.345),(.0125,1.356),(.008,1.366),(0,1.368)],54,24),(x,0,.12))
        T.put('brass',hoop(.0125,.0028,24),(x,1.200,.12)); T.put('brass',hoop(.0110,.0026,24),(x,1.350,.12))
        T.put('brass',rope([(x,1.350,.120),(x,1.364,.118),(x,1.372,.124),(x,1.3795,.133),(x,1.3805,.143),(x,1.385,.154),(x,1.398,.160),(x,1.408,.158),(x,1.411,.151)],lambda t:.0052-.0022*t,26)); T.put('brass',ball(.0052,seg=12,rings=8),(x,1.411,.150))
    T.put('brass',rope([(-.27,1.20,.12),(-.14,1.168,.122),(0,1.158,.123),(.14,1.168,.122),(.27,1.20,.12)],.0042,30)); T.put('brass',plate(crescent(.020),.003,.0008),(.003,1.132,.121),(0,0,-90)); T.put('brass',rope([(0,1.156,.123),(0,1.149,.123)],.0016))
    place('props/pipe_stand','Visual/Part','pipe_cabinet',['Visual/Part%d'%i for i in range(2,13)])
    # jars: a shoulder, a lip, a cork with a waxed top and a string with a tag
    names=['Jar','Jar2','Jar3','Jar4']; rng=np.random.default_rng(9)
    G=Hero('pipe_jar_glass',group='jarglass'); o=[(.0,1.001),(.050,1.001),(.060,1.004),(.0655,1.014),(.0665,1.06),(.0660,1.115),(.0600,1.142),(.0490,1.156),(.0455,1.164),(.0460,1.171),(.0500,1.174),(.0515,1.179),(.0490,1.184),(.0450,1.183)]
    G.put('bottle_glass',shell(o,60,48))
    for i,nm in enumerate(names):
        W=Hero('pipe_weed_%d'%(i+1),group='jar%d'%i); jarful(Smaller(W,(0,1.0075,0),1),.0592,.099,WEEDS[i],i+3)
        place('props/pipe_stand','Visual/Jars/%s/Weed'%nm,'pipe_weed_%d'%(i+1))
        K=Hero('pipe_cork_%d'%(i+1),group='cork%d'%i)
        def cork(q,g): return q*(1+.018*wave(q,170,i))[:,None]*V(1,0,1)+q*V(0,1,0)
        K.put('wood_light',lathe([(0,1.160),(.040,1.160),(.0425,1.165),(.0455,1.186),(.0480,1.200),(.0470,1.210),(.041,1.2145),(0,1.2155)],24,40,cork),tint=lambda p:np.outer(.95+.3*wave(p,200,i)-.3*(wave(p,330,i+4)>.55),(1.15,1.0,.86)))
        wax=['red_cap','plum','amber','leaf'][i]
        # wax run over the top, in drops of different length
        def drip(q,g): y=q[:,1]; l=sm(1.2105,1.199,y)*(.007*(1+np.sin(g*5+i))+.004*np.sin(g*3+i*2)); return np.stack([q[:,0],y-np.maximum(l,0),q[:,2]],1)
        K.put(wax,lathe([(0,1.2185),(.030,1.2182),(.044,1.2160),(.0498,1.210),(.0505,1.2035),(.0500,1.199),(.0465,1.1985)],16,48,drip)); K.put('brass',plate(star(.012,[5,6,8,4][i],.45),.0025,.0006),(0,1.2175,0),(-90,0,0))
        K.put('rope',hoop(.0478,.0021,36),(0,1.1665,0)); K.put('rope',hoop(.0480,.0021,36),(0,1.1702,0))
        # label, bent around the glass, with a sign for each weed
        w=.62; L=lambda u,v,r=.0682:V(math.sin((u-.5)*w)*r,1.045+.052*v+.0016*math.sin(u*9+i),math.cos((u-.5)*w)*r)
        K.put('cream',sheet(12,4,lambda u,v:L(u,v)),tint=lambda p:np.outer(1-.18*np.clip(np.abs(p[:,1]-1.071)/.026,0,1)**4+.05*wave(p,120),(1,.97,.88)))
        sign=[lambda:[plate(disc(.0035),.0008,.0002)],lambda:[],lambda:[],lambda:[]]
        def pt(x,y,r=.0688): return V(math.sin(x/r)*r,1.071+y,math.cos(x/r)*r)
        if i==0:
            for k in range(3): K.put('ink',rope([pt(-.013+.026*t,-.008+k*.008+.0028*math.sin(t*12.5)) for t in np.linspace(0,1,14)],.0008))
        if i==1: K.put('ink',rope([pt(math.sin(a)*.011*(1-.25*math.cos(a*3)),math.cos(a)*.011*(1-.25*math.cos(a*3))) for a in np.arange(24)/24*TAU],.0008,0,True)); K.put('ink',rope([pt(0,-.012),pt(.001,-.004),pt(0,.004)],.0008,6))
        if i==2: K.put('ink',rope([pt(math.sin(a)*.0085*(1-math.cos(a))**.6*1.0,.009-.0115*(1-math.cos(a))) for a in np.arange(24)/24*TAU],.0009,0,True))
        if i==3: K.put('ink',rope([pt(-.012+.024*t,-.006+.013*math.sin(t*math.pi)) for t in np.linspace(0,1,12)],.0008)); K.put('ink',rope([pt(-.013,-.006),pt(0,-.0068),pt(.013,-.006)],.0008,6)); K.put('ink',rope([pt(-.003,-.006),pt(-.0035,-.012),pt(.0035,-.012),pt(.003,-.006)],.0008,6))
        place('props/pipe_stand','Visual/Jars/%s/Cork'%nm,'pipe_cork_%d'%(i+1),['Visual/Jars/%s/Label'%nm]); place('props/pipe_stand','Visual/Jars/%s/Glass'%nm,'pipe_jar_glass')
# ---------------- Prism Tabs: an open tin with a sheet of tabs, and a real prism
def tabs():
    T=Hero('prism_tin',(.5,.82,.2)); a,b=.072,.0585
    def rr(d,h,n=40,r=.016):
        A,B,q=a-d,b-d,max(r-d,.002); o=[]
        for k,(cx,cz) in enumerate(((A-q,B-q),(A-q,-(B-q)),(-(A-q),-(B-q)),(-(A-q),B-q))):
            for i in range(10): g=math.pi/2-k*math.pi/2-i/9*math.pi/2 if False else (k*math.pi/2+i/9*math.pi/2); o.append((cx+math.sin(g+0)*q if False else cx+math.cos(-g+math.pi/2)*q,h,cz+math.sin(-g+math.pi/2)*q))
        return np.array(o)
    def tub(p):
        R=[rr(d,h) for d,h in p]
        for e in(0,-1):
            if p[e][0]==.035: c=R[e].mean(0)[None]; R=[c]+R if e==0 else R+[c]
        return grid(R,False,None,V(1,0,0))
    T.put('lilac',tub([(.035,.0008),(.006,.0008),(.002,.002),(0,.005),(0,.022),(.0004,.0262),(.0022,.0265),(.0030,.024),(.0032,.0075),(.02,.0070),(.035,.0070)]),tint=lambda p:np.outer(1+.06*wave(p,60),(.98,.95,1.05)))
    T.put('brass',tub([(.0002,.0205),(-.0018,.0212),(-.0022,.0232),(-.0016,.0255),(.0012,.0275),(.0034,.0268),(.0036,.0240),(.0002,.0205)]))
    for s in(-1,1):
        for k in range(4): T.put('brass',plate(star(.0042,4,.36),.0012,.0003),(-.045+k*.03,.012,s*.0580),(0,0 if s>0 else 180,0))
    # the paper, and the tabs on it: five by four, one corner already gone
    T.put('cream',block((.130,.004,.104),.3),(0,.0092,0)); col=['amber','teal_glow','lilac','red_cap']; X,Z=5,4; sx,sz=.0248,.0245
    # one tab; eighteen nodes in the scene show it, and each that is taken disappears (trips/tab_dose.gd)
    B=Hero('prism_tab',group='prismtab')
    for m in range(4): B.put(col[m],block((.0102,.0050,.0102),1.0),(-.0053 if m%2==0 else .0053,0,-.0053 if m<2 else .0053))
    for q in(0,90): B.put('cream',block((.0205,.0036,.0014),.6),(0,-.0004,0),(0,q,0))
    # a printed place for each, so an empty one shows
    for i in range(X):
        for k in range(Z):
            for q in(0,90): T.put('lavender',block((.0215,.0006,.0006),.4),(-.0496+i*sx,.01122,-.0368+k*sz-.0) if q else (-.0496+i*sx,.01122,-.0368+k*sz),(0,q,0),tint=.8)
    # the lid leans open at the back
    L=rot(-68,0,0); H=V(0,.0262,-.0590); q=lambda p,m,t=None:T.put(m,Piece(p.v-V(0,.0262,-.0590),p.n,p.f,p.wear,p.axis),H,L,tint=t)
    q(tub([(.035,.0385),(.008,.0385),(.003,.0375),(0,.0345),(-.0004,.0290),(.0016,.0275),(.0030,.0290),(.0034,.0340),(.007,.0355),(.035,.0355)]),'lilac'); q(tub([(-.0004,.0275),(-.0022,.0282),(-.0022,.0305),(-.0006,.0318),(.0014,.0310),(.0014,.0282),(-.0004,.0275)]),'brass')
    # inside the lid: a prism that splits the light
    def lid(p,x,z,m,yaw=0): 
        r=rot(90,0,0); w=Piece(p.v@rot(0,0,yaw).T@r.T+V(x,.0354,z),p.n@rot(0,0,yaw).T@r.T,p.f,p.wear,p.axis); q(w,m)
    tri_=[(0,.024),(-.0235,-.0165),(.0235,-.0165)]; inn=[(0,.0165),(-.0170,-.0125),(.0170,-.0125)]
    for A,B in((0,1),(1,2),(2,0)):
        P0,P1=tri_[A],tri_[B]; q(rope([(P0[0],.0350,-P0[1]*-1*-1+0),(P1[0],.0350,-P1[1])],.0017),'brass')
    q(rope([(-.060,.0350,.014),(-.013,.0350,-.002)],.0013),'moonlight')
    for j,m in enumerate(['red_cap','amber','leaf_gold','teal_glow','lavender']): q(rope([(.011,.0350,-.004+j*.0014),(.060,.0350,-.022+j*.0085)],.0015),m)
    for s in(-1,1): T.put('brass',rope([(s*.034-.009,.0262,-.0605),(s*.034+.009,.0262,-.0605)],.0032))
    # the prism itself, lying before the tin. Its edges stay crisp: that is what it is for
    G=Hero('prism',(.5,.82,.2),group='prism'); r=.0125; pr=[(math.sin(k*TAU/3)*r,math.cos(k*TAU/3)*r) for k in range(3)]; p=plate(pr,.050,.0007); G.put('prism_glass',p,(-.050,.0063,.078),(0,62,0))
    place('props/apothecary_table','Visual/TabTin','prism_tin',at=(.5,.82,.2)); place('props/apothecary_table','Visual/Part18','prism',at=(.5,.82,.2))
# ---------------- Toad Venom: a round flask sitting in the lap of a small brass toad
def venom():
    G=Hero('venom_glass',group='vg'); o=[(0,.0075),(.014,.0078),(.0255,.013),(.0325,.024),(.0340,.036),(.0300,.049),(.0205,.0605),(.0125,.0680),(.0108,.0760),(.0112,.0860),(.0140,.0895),(.0148,.0925),(.0135,.0955),(.0105,.0950)]; G.put('bottle_glass',shell(o,56,40))
    L=Hero('venom_liquid',group='vl'); L.put('venom',lathe([(0,.0095),(.0135,.0098),(.0238,.0145),(.0304,.0245),(.0320,.0355),(.0296,.0445),(.0285,.0455),(0,.0450)],40,36),tint=lambda p:.72+.5*sm(.01,.045,p[:,1])+.12*wave(p,150))
    for i in range(7): a=i*2.4; r=.012+.012*((i*37%10)/10); L.put('venom',ball(.0022+.0008*(i%3),seg=10,rings=6),(math.sin(a)*r,.0458,math.cos(a)*r),tint=1.5)
    F=Hero('venom_fittings',group='vf')
    # feet: three webbed toes each, front and back
    for s in(-1,1):
        for z,yaw,k in((.020,28,1.0),(-.018,140,.85)):
            c=V(s*.024,0,z); d=rot(0,s*yaw,0)
            F.put('brass',ball(.0105,(.85,.62,1.1),18,10),c+V(0,.0060,0),(0,s*yaw,0),k)
            for t in(-1,0,1): e=d@V(t*.0085,0,.0165)*k; F.put('brass',rope([c+V(0,.0055,0),c+e*.6+V(0,.0050,0),c+e+V(0,.0024,0)],lambda u:.0034-.0008*u,8)); F.put('brass',ball(.0034,(1.15,.7,1.15),12,8),c+e+V(0,.0024,0))
    F.put('brass',hoop(.0262,.0030,40),(0,.0128,0)); F.put('brass',hoop(.0128,.0021,30),(0,.0690,0))
    for s in(-1,1): F.put('brass',rope([(s*.0262,.0128,.004),(s*.0365,.026,.012),(s*.0352,.040,.016),(s*.0245,.052,.018)],lambda u:.0030-.0008*u,16)); F.put('brass',ball(.0036,(1.3,1,.8),12,8),(s*.0235,.0528,.0185))
    # the stopper, a mesh of its own: a brass toad's head on a cork, with a glass dipper. Its origin is the mouth of the flask
    S=Hero('venom_stopper',group='vs'); Y=Hero('venom_eyes',group='vy'); O=V(0,-.0830,0); st=lambda m,p,pos=(0,0,0),r=None,k=1.,tint=None,h=S:h.put(m,p,V(*pos)+O,r,k,tint)
    st('wood_light',lathe([(0,.0790),(.0088,.0790),(.0096,.0830),(.0108,.0950),(.0112,.0990),(0,.0995)],0,24)); st('bottle_glass',lathe([(0,.0245),(.0030,.0255),(.0038,.0285),(.0026,.0330),(.0017,.0400),(.0017,.0800)],24,14)); st('brass',lathe([(.0100,.0970),(.0150,.0975),(.0162,.0992),(.0150,.1010),(.0095,.1016)],14,36))
    def head(q): z=q[:,2]; return np.stack([q[:,0]*(1+.10*np.clip(z*60,0,1)),q[:,1]*(1-.18*np.clip(z*60,0,1)),q[:,2]],1)
    st('brass',ball(.0165,(1.12,.68,1.02),36,22,head),(0,.1085,.001),tint=lambda p:np.outer(.90+.30*sm(-.008,.010,p[:,1])+.10*wave(p,260),(1,1,1)))
    for s in(-1,1):
        st('brass',ball(.0068,seg=20,rings=14),(s*.0098,.1165,.0032)); st('amber',ball(.0050,seg=18,rings=12),(s*.0113,.1173,.0060),h=Y); st('ink',ball(.0021,(1.6,.62,.6),12,8),(s*.0129,.1176,.0104),(0,s*22,0))
        st('brass',rope([(s*.0058,.1190,.0082),(s*.0098,.1226,.0072),(s*.0158,.1192,.0060)],.0011,10)) # a heavy lid
        for x,y,z,r in((.0060,.1190,-.0068,.0021),(.0115,.1140,-.0085,.0017),(.0040,.1200,.0015,.0013),(.0020,.1186,-.0100,.0015),(.0146,.1105,-.0050,.0015)): st('brass',ball(r,seg=10,rings=7),(s*x,y,z),tint=1.2)
        st('ink',ball(.0006,seg=6,rings=4),(s*.0022,.1100,.0178))
    st('ink',rope([(-.0158,.1076,.0075),(-.0097,.1048,.0150),(0,.1056,.0178),(.0097,.1048,.0150),(.0158,.1076,.0075)],.0007,18))
    H=Hero('venom_thread',group='vth'); H.put('venom',lathe([(0,0),(1.0,0),(.62,.10),(.42,.30),(.36,.5),(.42,.70),(.62,.90),(1.0,1.0),(0,1.0)],40,14))
    # a tag on a string
    F.put('rope',rope([(.0128,.0690,0),(.0235,.0660,.010),(.0290,.0520,.0205),(.0300,.0440,.0270)],.0009,14)); t=plate([(-.011,-.0075),(.0075,-.0075),(.0125,0),(.0075,.0075),(-.011,.0075)],.0012,.0004); Q=(0,38,-62); F.put('cream',t,(.0312,.0345,.0290),Q,tint=(1,.95,.82)); e=rot(*Q)
    for s in(-1,1): F.put('ink',ball(.0013,seg=8,rings=6),V(.0312,.0345,.0290)+e@V(-.001+s*0.0,s*.0032,.0014))
    F.put('ink',rope([V(.0312,.0345,.0290)+e@V(-.0052,y,.0014) for y in np.linspace(-.0042,.0042,6)],.0006))
    for n,m,rm,k in(('Glass','venom_glass',['Visual/VenomVial/Shoulder'],False),('Venom','venom_liquid',[],False),('Cork','venom_fittings',['Visual/VenomVial/Label'],False),('Stopper','venom_stopper',[],False),('Stopper/Eyes','venom_eyes',[],True),('Thread','venom_thread',[],True)): place('props/apothecary_table','Visual/VenomVial/'+n,m,rm,k,stay=n=='Stopper')
    d=Hero('drop'); d.put('venom',lathe([(0,-.0150),(.0075,-.0132),(.0128,-.0072),(.0138,-.0005),(.0108,.0072),(.0058,.0145),(.0020,.0215),(0,.0265)],30,24))
    place('props/apothecary_table','ToadVenomDose/Morsel/Drop','drop',keep=True); place('props/apothecary_table','StarTinctureDose/Morsel/Drop','drop',keep=True)
# ---------------- the pondering orb: column, claws, curtains with folds, a scalloped valance
def orb():
    T=Hero('orb_pedestal',group='orb')
    def flute(q,g): y=q[:,1]; w=sm(.20,.25,y)*(1-sm(.70,.75,y)); k=1-w*.050*(.5+.5*np.cos(g*12)); return np.stack([q[:,0]*k,y,q[:,2]*k],1)
    T.put('stone_dark',lathe([(0,0),(.290,0),(.300,.012),(.300,.050),(.286,.066),(.255,.070),(.243,.080),(.243,.098),(.225,.118),(.190,.126),(0,.126)],0,64),bevel if False else (0,0,0))
    T.put('stone',lathe([(0,.115),(.176,.118),(.180,.140),(.160,.158),(.138,.180),(.128,.215),(.121,.30),(.115,.45),(.112,.60),(.116,.70),(.126,.745),(.150,.770),(.158,.790),(0,.795)],60,96,flute),tint=lambda p:1+.10*wave(p,14))
    T.put('brass',hoop(.128,.011,64),(0,.205,0)); T.put('brass',hoop(.122,.010,64),(0,.735,0))
    T.put('stone_dark',lathe([(0,.780),(.155,.782),(.205,.800),(.250,.830),(.272,.858),(.274,.880),(.262,.892),(.240,.890),(.215,.880),(0,.876)],30,64))
    for i in range(12):
        a=i*TAU/12; r=.263; T.put('teal_glow' if i%3==0 else 'brass',plate(star(.012,4,.36) if i%3 else crescent(.013),.003,.0006),(math.sin(a)*r,.846,math.cos(a)*r),(-32 if False else -28,math.degrees(a),0))
    # a cushion with a cord, and four claws that hold the orb
    def quilt(q,g): k=1+.035*np.cos(g*4)*sm(.10,.17,np.hypot(q[:,0],q[:,2])); return np.stack([q[:,0]*k,q[:,1],q[:,2]*k],1)
    T.put('plum',lathe([(0,.880),(.135,.882),(.178,.896),(.190,.916),(.176,.938),(.140,.952),(.095,.948),(0,.935)],36,64,quilt),tint=lambda p:1+.10*wave(p,30)); T.put('amber',hoop(.189,.0070,64,1.0),(0,.916,0))
    for i in range(4):
        a=(i+.5)*TAU/4; d=V(math.sin(a),0,math.cos(a)); q=lambda r,y:d*r+V(0,y,0)
        T.put('brass',rope([q(.205,.892),q(.205,.930),q(.178,.972),q(.160,1.010),q(.163,1.045)],lambda t:.0150-.0080*t,24)); T.put('brass',ball(.017,seg=18,rings=12),q(.205,.896)); T.put('brass',ball(.0125,seg=16,rings=10),q(.176,.976)); T.put('brass',ball(.0100,seg=14,rings=10),q(.160,1.012))
        T.put('ink',rope([q(.163,1.044),q(.1605,1.062),q(.1535,1.078)],lambda t:.0066-.0056*t,8))
    place('props/orb_alcove','Visual/Part','orb_pedestal',['Visual/Part2','Visual/Part3','Visual/Part4'])
    # curtains
    C=Hero('orb_curtains',group='orb'); y0,y1=.05,2.60
    def back(u,v):
        x=(u-.5)*1.80; y=y0+(y1-y0)*v; ph=u*TAU*11; am=.036*(1-.35*v)+.006; k=ph+.45*math.sin(v*3+u*7); return V(x+.010*math.sin(k*2),y+(.012*math.cos(k) if v<.02 else 0),-.400+.10*(2*abs(u-.5))**2*.9+am*math.sin(k))
    N=264; b=sheet(N,22,back,(0,0,1)); 
    # stripes of two colors, sewn together
    strip=((np.arange(len(b.f))%(N*22))//22*22//N+0)%2 if False else (((np.arange(len(b.f))%(N*22))//22)//24)%2
    for m,s in(('plum',0),('plum_dark',1)): C.put(m,Piece(b.v,b.n,b.f[strip==s],None,(0,1,0)),tint=lambda p:np.outer(.92+4.2*(p[:,2]+.400-.09*(np.abs(p[:,0])/.9)**2),(1,1,1.03)))
    C.put('amber',sheet(N,2,lambda u,v:back(u,.003+v*.012)+V(0,0,.0025)))
    for s in(-1,1):
        # side curtains, drawn together by a cord at 1.2 m
        def side(q,g):
            y=q[:,1]; t=(y-.03)/2.6; w=np.exp(-((y-1.2)/.26)**2); a=.125*(1-.52*w)*(1+.10*(1-t)); d=.125*(1-.42*w); f_=1+(.15-.03*w)*np.sin(g*9+1.5*np.sin(y*1.4)+s); return np.stack([s*(.895+.035*w)+np.sin(g)*a*f_,y,-.15+np.cos(g)*d*f_],1)
        C.put('plum',lathe([(.1,y) for y in np.linspace(.03,2.62,30)],0,108,side),tint=lambda p:np.outer(1+.08*wave(p,6),(1.06,1,1.06)))
        C.put('amber',rope([(s*.93+math.sin(a)*.078,1.2+.020*math.cos(a),-.15+math.cos(a)*.088) for a in np.arange(28)/28*TAU],.0105,0,True)); C.put('amber',rope([(s*.93+math.sin(a)*.077,1.178+.020*math.cos(a),-.15+math.cos(a)*.087) for a in np.arange(28)/28*TAU],.0085,0,True))
        c=(s*.90,1.17,-.052); C.put('amber',ball(.021,seg=18,rings=12),c); C.put('amber',lathe([(0,1.165),(.012,1.160),(.019,1.140),(.015,1.122),(.020,1.100),(.027,1.040),(.030,.985),(0,.980)],26,30,lambda q,g:np.stack([q[:,0]*(1+.10*np.sin(g*10)*sm(1.12,1.05,q[:,1]))+c[0],q[:,1],q[:,2]*(1+.10*np.sin(g*10)*sm(1.12,1.05,q[:,1]))+c[2]],1)))
        C.put('brass',hoop(.0175,.0030,20),(c[0],1.121,c[2]))
    place('props/orb_alcove','Visual/Drape','orb_curtains',['Visual/Drape%d'%i for i in range(2,8)]+['Visual/Part5','Visual/Part7'])
    # valance: a carved board, a rod with ends like the orb, cloth in swags with fringe
    H=Hero('orb_valance',group='orb'); H.put('wood_dark',block((2.10,.10,.56),1.2),(0,2.785,-.20)); H.put('wood',block((2.16,.035,.62),1.3),(0,2.845,-.20)); H.put('brass',rope([(-1.09,2.735,.095),(1.09,2.735,.095)],.0135))
    for s in(-1,1): H.put('brass',lathe([(0,0),(.018,.002),(.024,.012),(.016,.024),(.020,.032),(.034,.052),(.034,.072),(.020,.092),(.006,.106),(0,.110)],34,26),(s*1.085,2.735,.095),(0,0,-90*s))
    sw=5
    def swag(u,v):
        k=u*sw; i=min(int(k),sw-1); t=k-i; depth=.21+.17*math.sin(t*math.pi)**.8; x=-1.045+2.09*u; fold=.016*math.sin(v*17+3*math.sin(t*math.pi))*math.sin(t*math.pi); return V(x,2.735-depth*v,.098+.020*math.sin(t*math.pi)+fold+.004*math.sin(v*3))
    b=sheet(140,22,swag,(0,0,1),True); f=b.v[b.f].mean(1); k=np.floor((f[:,0]+1.045)/2.09*sw).astype(int)%2
    for m,s in(('plum_dark',0),('plum',1)): H.put(m,Piece(b.v,b.n,b.f[k==s],None,(0,1,0)),tint=lambda p:np.outer(.92+7*(p[:,2]-.108),(1,1,1)))
    E=[swag(u,1.0)+V(0,0,.001) for u in np.linspace(0,1,101)]; H.put('amber',rope(E,.0075))
    for u in np.linspace(.004,.996,120): e=swag(u,1.0); H.put('amber',rope([e,e+V(.001*math.sin(u*90),-.020,.001),e+V(.002*math.sin(u*70),-.040,0)],.0034))
    for i in range(sw+1): x=-1.045+2.09*i/sw; H.put('amber',ball(.024,(1,1,.7),18,12),(x,2.725,.112)); H.put('brass',plate(star(.017,8,.45),.004,.0010),(x,2.725,.128))
    # the sides of the valance
    for s in(-1,1): H.put('plum_dark',sheet(10,6,lambda u,v:V(s*1.045,2.735-.21*v,.098-.52*u+.0),(s,0,0),True)); H.put('amber',rope([(s*1.045,2.525,.098-.52*t) for t in(0,.5,1)],.0070))
    place('props/orb_alcove','Visual/Part9','orb_valance',['Visual/Part10','Visual/Part6','Visual/Part8'])
# ---------------- kettle, lid, teacup
def kettle():
    T=Hero('kettle',group='kettle')
    def beat(q,g): return q*(1+.004*wave(q,70))[:,None]
    T.put('copper',lathe([(0,.004),(.088,.004),(.098,.007),(.108,.016),(.112,.024),(.110,.031),(.114,.042),(.1185,.066),(.118,.092),(.111,.120),(.097,.145),(.080,.162),(.066,.172),(.063,.179),(0,.179)],60,72,beat),tint=lambda p:np.outer(1+.12*wave(p,22)-.38*sm(.05,.0,p[:,1]),(1,.98,.96)))
    T.put('brass',shell([(.056,.1765),(.0640,.1760),(.0695,.1785),(.0705,.1825),(.0670,.1860),(.0605,.1855),(.0565,.1810),(.056,.1765)],24,48)); T.put('brass',hoop(.1125,.0032,64),(0,.0265,0))
    # a sun beaten into its belly on both sides, leaning with the wall
    for s in(-1,1):
        T.put('brass',plate(star(.026,8,.52),.0024,.0008),(0,.088,s*.1168),(0,0 if s>0 else 180,0)); T.put('copper',ball(.0095,(1,1,.4),18,12),(0,.088,s*.1192))
    # a goose neck: out low, up, and over at the tip
    T.put('copper',rope([(.082,.064,0),(.106,.068,0),(.130,.082,0),(.146,.108,0),(.158,.136,0),(.172,.157,0),(.186,.169,0)],lambda t:.0275-.0145*t+.0045*max(0,1-t*7),36)); T.put('copper',ball(.030,(.55,1.1,1.1),24,14),(.092,.066,0)); T.put('brass',hoop(.0128,.0026,28),(.1845,.1685,0),(0,0,-52)); T.put('soot',lathe([(0,.001),(.0108,.0),(0,-.004)],0,20),(.1858,.1700,0),(0,0,-52))
    T.put('brass',hoop(.0205,.0030,28),(.1420,.0985,0),(0,0,-28))
    # the handle: iron, held by two brass ears, a waxed grip where the hand goes
    P=[(.098,.150,0),(.104,.172,0),(.098,.215,0),(.072,.262,0),(.036,.284,0),(0,.290,0),(-.036,.284,0),(-.072,.262,0),(-.098,.215,0),(-.104,.172,0),(-.098,.150,0)]; T.put('iron',rope(P,.0078,44))
    T.put('wood_dark',rope([(.050,.2795,0),(.026,.2890,0),(0,.2925,0),(-.026,.2890,0),(-.050,.2795,0)],lambda t:.0115+.0055*math.sin(t*math.pi)**.6,16))
    for s in(-1,1): T.put('brass',ball(.0145,(.62,1,1),18,12),(s*.097,.150,0)); T.put('brass',hoop(.0118,.0026,20),(s*.052,.2785,0),(0,0,s*-66 if False else 62*s)); T.put('iron',ball(.0055,(.8,1,1),12,8),(s*.106,.150,0))
    place('props/kitchen','Visual/Kettle/Model','kettle')
    L=Hero('kettle_lid',(0,.182,0),group='kettlelid'); L.put('copper',lathe([(0,-.004),(.050,-.004),(.0600,-.001),(.0632,.002),(.0620,.0055),(.052,.0095),(.036,.0155),(.018,.0190),(0,.0195)],30,48),tint=lambda p:1+.12*wave(p,30)); L.put('brass',hoop(.0560,.0020,40),(0,.0083,0)); L.put('brass',lathe([(0,.040),(.007,.0390),(.0125,.0330),(.0122,.0270),(.007,.0225),(.0055,.0195),(.011,.0175)],24,24))
    place('props/kitchen','Visual/Kettle/KettleLid/Model','kettle_lid')
def cup():
    T=Hero('teacup'); K=lambda q,g:q*np.stack([1+.010*np.sin(g*2+q[:,1]*20),np.ones(len(q)),1+.010*np.sin(g*2+q[:,1]*20)],1)
    # thrown on a wheel: slightly uneven, cream inside and at the foot, dark glaze running down outside
    T.put('cream',shell([(.0,.0035),(.028,.0035),(.0345,.0005),(.0385,.0005),(.0400,.0040),(.0385,.0085),(.0440,.0120),(.0500,.0190),(.0525,.028)],30,56,K),tint=lambda p:np.outer(1+.06*wave(p,90),(1,.97,.9)))
    def run(q,g): y=q[:,1]; d=sm(.034,.022,y)*(.0055*np.sin(g*4)+.0035*np.sin(g*7+1)); return K(np.stack([q[:,0],y+d,q[:,2]],1),g)
    T.put('slate',shell([(.0522,.0235),(.0537,.0250),(.0548,.0330),(.0560,.0500),(.0558,.0700),(.0552,.0880),(.0552,.0935),(.0530,.0975)],34,56,run),tint=lambda p:np.outer(1.05+.35*sm(.065,.098,p[:,1])+.22*wave(p,95),(.95,1.02,1.12)))
    T.put('cream',shell([(.0532,.0973),(.0510,.0990),(.0484,.0972),(.0470,.0900),(.0465,.0600),(.0460,.0300),(.0420,.0190),(.0300,.0145),(0,.0140)],40,56,K,True),tint=lambda p:np.outer(1-.10*sm(.07,.02,p[:,1]),(1,.97,.9)))
    T.put('amber',shell([(.0552,.0705),(.0562,.0712),(.0567,.0735),(.0562,.0760),(.0552,.0766)],12,56,K)); 
    for i in range(9): a=.5+i*TAU/9; T.put('amber',plate(star(.0040,4,.36),.0010,.0003),(math.sin(a)*.0556,.0555,math.cos(a)*.0556),(0,math.degrees(a),0)) if abs(math.sin(a+math.pi/2+math.pi/2)-0)<9 and not math.sin(a)>.86 else None
    # as large as that of a mug, so that three of the wizard's fingers go through with room to spare: the grip is fitted to it
    P=[(.0480,.0170,0),(.0660,.0110,0),(.0860,.0125,0),(.0985,.0250,0),(.1015,.0500,0),(.0985,.0760,0),(.0860,.0895,0),(.0670,.0915,0),(.0520,.0885,0)]; T.put('slate',rope(P,lambda t:.0068+.0026*abs(2*t-1)**3,40),tint=(1.05,1.12,1.22))
    # its place in the scene was for a cup with the handle the other way round
    place('items/teacup','Cup','teacup')
for f in (pipe,stand,tabs,venom,orb,kettle,cup):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('four')
