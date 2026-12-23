# The keg with the sleeping moon that pours the beer, its tap, and the buds on the rolling tray.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'dye.py')).read())
WHO=[x for x in os.environ.get('WHO','').split(',') if x]
def leaf_piece(L,W,bend=.25,lobes=0):
    # a leaf along +Z, its top to +Y, with a fold along the middle
    def f(u,v): s=(v-.5)*2; w=W*math.sin(min(u*1.02,1)*math.pi)**.75*(1-.35*u)*(1+(.22*abs(math.sin(u*math.pi*lobes)) if lobes else 0)); return V(s*w,.22*W*abs(s)+bend*L*(.25-(u-.5)**2)-.0*u,u*L)
    return sheet(14,8,f,(0,1,0),True)
def frame(n,t): # rotation: +Y to n, +Z along t
    n=unit(V(*n)); t=V(*t); t=unit(t-n*(t@n)); return np.stack([np.cross(n,t),n,t],1)
def keg():
    T=Hero('keg',group='keg'); C=V(-.74,1.172,-.150); L=.252; S=16
    R=lambda z:.246-.052*(abs(z)/L)**2.0
    def stave(q,g):
        z=q[:,1]; k=1-.013*np.exp(-((((g*S/TAU)%1)-.5)/.085)**2)+.004*np.sin(np.floor(g*S/TAU+.5)*2.3); return np.stack([q[:,0]*k,z,q[:,2]*k],1)
    zs=np.linspace(-L,L,27); prof=[(R(L)-.026,-L+.034),(R(L)-.025,-L+.006),(R(L)-.014,-L-.003)]+[(R(z),z) for z in zs]+[(R(L)-.014,L+.003),(R(L)-.025,L-.006),(R(L)-.026,L-.034)]
    q=grid([stave(np.stack([np.sin(g:=np.arange(240)/240*TAU)*r,np.full(240,y),np.cos(g)*r],1),g) for r,y in prof],False,None,V(0,1,0))
    dark=dye('wood','6a3a24'); mid=dye('wood','8a5232')
    def staves(p): i=np.floor(((np.arctan2(p[:,0],p[:,2])%TAU)*S/TAU)+.5)%S; t=.5+.5*np.sin(i*7.7+1); return mix(dark,mid,t)*(.86+.30*noise3(p*V(30,6,30),3))[:,None]
    T.put('wood',q,C,(90,0,0),tint=staves)
    # the heads: planks, and on the front one the moon, asleep
    for s in(-1,1):
        for i in range(5): x=-.156+.078*i; w=.0760; h=2*math.sqrt(max(.177**2-(abs(x)*.93)**2,.002)); T.put('wood',block((w,h,.022),1.3),C+V(x,0,s*(L-.040)),tint=mid*[.95,1.12,1.0,1.15,.9][i])
    T.put('wood',block((.30,.036,.016),1.4),C+V(0,0,-(L-.024)),tint=dark)
    Z=.219
    face=join(.018,ell((0,0,Z-.022),(.147,.147,.052)),ell((0,0,Z-.004),(.150,.150,.020)),mirror(ell((.070,-.030,Z+.014),(.043,.039,.026))),ell((0,-.112,Z+.004),(.046,.028,.026)))
    face=join(.012,face,mirror(chain([(.027,.080,Z+.026),(.060,.098,Z+.022),(.103,.080,Z+.006)],lambda t:.0060+.0040*math.sin(t*math.pi),12)),chain([(0,.050,Z+.026),(0,.030,Z+.034),(0,.008,Z+.044)],[.010,.0115,.019],8),mirror(ell((.017,.004,Z+.034),(.012,.010,.013))))
    lid=mirror(ell((.060,.040,Z+.020),(.030,.021,.019))); face=join(.004,face,lid)
    ringy=chain([(math.sin(a)*.0265,-.054+math.cos(a)*.0265,Z+.028) for a in np.linspace(0,TAU,25)],.0115); face=join(.010,face,ringy)
    groove=lambda P,r,n=14:mirror(chain(P,r,n))
    face=cut(.003,face,groove([(.032,.036,Z+.034),(.046,.025,Z+.040),(.062,.022,Z+.040),(.078,.026,Z+.036),(.092,.038,Z+.024)],lambda t:.0022+.0020*math.sin(t*math.pi)))
    face=cut(.006,face,groove([(.028,.006,Z+.034),(.044,-.018,Z+.040),(.050,-.048,Z+.038),(.044,-.078,Z+.030)],lambda t:.0040*math.sin(.25+t*2.6)))
    for x,y,r in((-.030,.116,.013),(.050,.118,.009),(.004,.100,.006),(-.112,-.004,.008),(.092,-.086,.010),(-.074,-.100,.007)): face=cut(.006,face,ell((x,y,Z+.058-1.55*(x*x+y*y)),(r,r,.022)))
    tool=lambda p:.0007*np.sin(p[:,0]*210+6*noise3(p*V(18,30,18),2))*(np.hypot(p[:,0],p[:,1])<.144)
    k=skin(push(face,tool),(-.155,-.155,Z-.012),(.155,.155,Z+.082),.0030,flow=lambda v,n:np.tile(V(0,1,0),(len(v),1))); ml=dye('wood_light','d39a5a'); md=dye('wood_light','9c5f34')
    T.put('wood_light',k,C,tint=lambda p:mix(md,ml,sm(.0,.045,p[:,2]-Z+.35*(.147-np.hypot(p[:,0],p[:,1]))*.2)*.8+.2*noise3(p*V(60,9,60),4)))
    for s in(-1,1): # lashes, and a brass ring in which the face sits
        for a,b in(((.040,.0275),(.036,.0165)),((.053,.0205),(.052,.0085)),((.068,.0205),(.071,.0085)),((.082,.0265),(.089,.0160))): T.put('ink',rope([C+V(s*a[0],a[1],Z+.0415),C+V(s*(a[0]*.6+b[0]*.4),(a[1]+b[1])/2-.001,Z+.0425),C+V(s*b[0],b[1],Z+.0395)],lambda t:.0015-.0009*t,6))
    T.put('brass',hoop(.150,.0055,96,1.0,10),C+V(0,0,Z+.0035),(90,0,0),tint=dye('brass','a87f3a'))
    # hoops of old brass with rivets
    for z,w in((-.220,.034),(-.105,.030),(.105,.030),(.220,.034)):
        r=[R(z-w/2),R(z),R(z+w/2)]; T.put('brass',shell([(r[0]-.006,z-w/2),(r[0]+.003,z-w/2),(r[0]+.0070,z-w/2+.004),(r[1]+.0082,z),(r[2]+.0070,z+w/2-.004),(r[2]+.003,z+w/2),(r[2]-.006,z+w/2)],26,96,lambda q,g:q*(1+.0016*np.sin(g*9+z*40)+.0012*np.sin(g*23))[:,None]*V(1,0,1)+q*V(0,1,0)),C,(90,0,0),tint=lambda p:np.outer(.62+.30*noise3(p*22,5),(1,.96,.88)))
        for a in np.arange(12)/12*TAU+.26: T.put('brass',ball(.0072,(1,.62,1),14,8),C+V(math.sin(a)*(r[1]+.0082),math.cos(a)*(r[1]+.0082),z),(0,0,-math.degrees(a)))
    T.put('wood_light',lathe([(0,.030),(.016,.029),(.021,.024),(.0205,.006),(.025,.0),(.025,-.02)],24,24),C+V(0,R(0)-.002,0)); T.put('brass',hoop(.0235,.0032,28),C+V(0,R(0)+.002,0))
    # a hop vine grew over it and nobody minded
    def on(a,z,o=.0): r=R(z)+o; return C+V(math.sin(a)*r,math.cos(a)*r,z)
    vine=[(-1.15,-.17),(-.85,-.13),(-.60,-.155),(-.36,-.06),(-.24,.03),(-.30,.15),(-.52,.205),(-.80,.180),(-.98,.225)]; P=spline([(a,z,0) for a,z in vine],70); pts=[on(a,z,.016+.004*math.sin(i*.7)) for i,(a,z,_) in enumerate(P)]; T.put('leaf',rope(pts,lambda t:.0046-.0022*t),tint=dye('leaf','5a5a2c'))
    rng=np.random.default_rng(3)
    for j,i in enumerate(range(3,70,5)):
        a,z,_=P[i]; n=V(math.sin(a),math.cos(a),0); s=1 if j%2 else -1; d=unit(P[min(i+1,69)]-P[max(i-1,0)]); side=V(math.cos(a),-math.sin(a),0)*s*rng.uniform(.7,1)+V(0,0,rng.uniform(-.5,.7)); M=frame(n+.35*unit(side)*-1,side); g=dye('leaf',['6f9440','567a35','86a84c'][j%3])
        c=on(a,z,.020); K=rng.uniform(.8,1.15)
        for q,(yaw,k) in enumerate(((0,1.0),(42,.74),(-42,.74))): T.put('leaf',leaf_piece(.050*K*k,.017*K*k,.30,3),c,M@rot(0,yaw,0),tint=lambda p,g=g:g*(.80+.45*sm(0,.012,np.abs(p[:,0])))[:,None])
    def hop(c,M,k,seed):
        for i in range(34):
            t=(i+.5)/34; a=i*2.39996; y=-.040*t; r=.0125*math.sin(math.pi*min(1,.22+.80*t))**.8; o=V(math.sin(a)*r,y,math.cos(a)*r); D_=frame(unit(V(math.sin(a),.35,math.cos(a))),(math.sin(a)*.25,-1,math.cos(a)*.25))
            T.put('sage',ball(.0085,(.80,.26,1.0),9,6,lambda v:v*np.stack([1-.55*np.clip(v[:,2]/.0085,0,1),np.ones(len(v)),np.ones(len(v))],1)),c+M@(o*k),M@D_,k,tint=dye('sage',['b7c46a','a3b45a','c9d07c'][i%3])*(1.1-.35*t))
    for a,z,s in((-1.02,.232,1),(-.62,-.165,2),(-1.22,-.175,3),(-.40,.185,4),(-.90,.150,5)): c=on(a,z,.024); T.put('leaf',rope([on(a+.03,z,.016),c+V(0,.004,0),c],.0018,6)); hop(c,rot(0,s*70,[-14,10,-20,24,-8][s-1]),1.0,s)
    # the cradle: two saddles on curled feet
    for z in(-.150,.150):
        a=np.linspace(.98,-.98,26); top=[(math.sin(t)*(R(z)+.004),-math.cos(t)*(R(z)+.004)) for t in a]; low=[(-.236,-.150),(-.246,-.200),(-.232,-.246),(-.246,-.280),(-.232,-.306),(-.190,-.306),(-.164,-.290),(-.120,-.272),(-.060,-.284),(0,-.262),(.060,-.284),(.120,-.272),(.164,-.290),(.190,-.306),(.232,-.306),(.246,-.280),(.232,-.246),(.246,-.200),(.236,-.150)]
        W=spline([(x,y,0) for x,y in low],80)[:,:2]; T.put('wood_dark',plate([tuple(q) for q in W]+top[1:-1],.066,.009)if False else plate(([tuple(q) for q in W]+top[1:-1])[::1],.066,.009),C+V(0,0,z-.033))
        for s in(-1,1):
            T.put('wood_dark',ball(.030,(1,.92,1.25),20,14),C+V(s*.212,-.282,z)); T.put('brass',ball(.0105,(1,1,.6),14,9),C+V(s*.205,-.205,z+.034*(1 if z>0 else -1)))
        T.put('brass',plate(crescent(.022),.006,.0015),C+V(.002,-.262+.004,z+.031*(1 if z>0 else -1)),(0,0 if z>0 else 180,-90))
    for s in(-1,1): T.put('wood_dark',rope([C+V(s*.200,-.262,-.15),C+V(s*.200,-.256,0),C+V(s*.200,-.262,.15)],lambda t:.020+.006*math.sin(t*math.pi),12))
    place('props/apothecary_table','Visual/Keg','keg')
    # tap: a swan's neck in the moon's mouth, with a crescent to turn
    B=Hero('keg_tap',group='kegtap'); b=lambda p,pos=(0,0,0),r=None,t=None:B.put('brass',p,pos,r,tint=t)
    b(lathe([(0,-.010),(.0195,-.010),(.0215,-.004),(.0190,.003),(.0135,.007),(.0120,.012),(.0125,.040),(.0155,.044),(.0155,.050),(.0120,.054),(.0115,.095),(0,.095)],50,36),(0,0,0),(90,0,0)); b(hoop(.0135,.0030,32),(0,0,.074),(90,0,0))
    b(lathe([(0,-.034),(.0110,-.034),(.0165,-.028),(.0185,-.014),(.0185,.004),(.0160,.012),(.0125,.0155),(.0140,.0185),(.0125,.0220),(0,.0220)],40,36),(0,0,.12))
    b(shell([(.0110,-.030),(.0100,-.040),(.0090,-.050),(.0112,-.0585),(.0105,-.0600),(.0078,-.0585),(.0066,-.048),(.0066,-.034)],30,32),(0,0,.12)); b(ball(.0075,(1,1,1.2),14,10),(0,-.006,.1395))
    for q in np.arange(6)/6*TAU: b(ball(.0024,seg=9,rings=6),(math.sin(q)*.0168,math.cos(q)*.0168,.0045))
    place('props/apothecary_table','Visual/Tap/Part','keg_tap',['Visual/Tap/Part2','Visual/Tap/Part3','Visual/Tap/Part4'])
    H=Hero('keg_handle',group='keghandle'); H.put('brass',lathe([(0,-.003),(.0105,-.002),(.0110,.003),(.0065,.008),(.0050,.014),(.0062,.022),(.0085,.027),(.0060,.032),(0,.033)],30,24)); H.put('ivory',plate(crescent(.027),.0115,.0040),(.0,.0530,-.00),(0,0,-90),tint=dye('ivory','e6cf9c')); H.put('brass',ball(.0050,seg=14,rings=10),(0,.0365,0)); 
    place('props/apothecary_table','Visual/Tap/Handle/Part','keg_handle',['Visual/Tap/Handle/Part2'])
# ---------------- five buds of three kinds: dense spears of pointed calyxes, frosted, with curling orange hairs
KINDS=[dict(deep='3a2258',body='6f47a0',tip='a07ac8',low='3f5a34',hair='f08a2c',frost='efe6ff',mix=.18), # purple
       dict(deep='2f5224',body='7fb040',tip='c4dc78',low='4c7a30',hair='f2782a',frost='fbffe8',mix=.22),  # lime
       dict(deep='1f3d3a',body='4a9070',tip='9fd0a8',low='4a3a78',hair='ffab4a',frost='eefcff',mix=.45)]  # blue green, purple below
def nugs():
    T=Hero('tray_buds',group='nugs'); W=alb('cream'); col=lambda h:np.minimum(lin(h)*1.35/W,1.9)
    def bud(c,M,r,LL,kind,seed):
        q=np.random.default_rng(seed); K=KINDS[kind]; N=int(150*(LL/.055)); D1,B1,T1,L1=[col(K[k]) for k in('deep','body','tip','low')]; FR=col(K['frost'])
        prof=lambda t:r*(math.sin(math.pi*min(1,.16+t*.86))**.70)*(1-.28*t)*(1+.10*math.sin(t*19+seed)); at=lambda v:c+M@V(*v)
        T.put('cream',lathe([(0,0)]+[(prof(t)*.62,LL*t) for t in np.linspace(.03,.94,12)]+[(0,LL*.97)],24,16),c,M,tint=D1*.8); T.put('cream',rope([at((0,-.0075,0)),at((.0004,-.002,0)),at((0,.004,0))],.0019,4),tint=col('8a9a5a'))
        def put(p,o,R_,tint): T.put('cream',p,at(o),M@R_,tint=tint)
        frost=[]
        for i in range(N): # calyxes: a drop with a point, each overlapping the one above
            t=((i+.5)/N); a=i*2.39996+q.uniform(-.22,.22); w=prof(t); y=LL*(.02+.93*t); up=.75+1.6*t+q.uniform(-.15,.25); d=unit(V(math.sin(a),up,math.cos(a))); s=r*(.58-.16*t)*q.uniform(.82,1.2); o=V(math.sin(a)*w*.74,y,math.cos(a)*w*.74)
            base=mix(B1[None],D1[None],q.uniform(0,.35))[0]; base=mix(base[None],L1[None],K['mix']*(1 if q.uniform()<.4 else 0))[0]*q.uniform(.86,1.16); n=unit(V(math.sin(a),.2,math.cos(a))); R_=frame(n,d)
            p=lathe([(0,-.10*s),(.30*s,.02*s),(.37*s,.25*s),(.28*s,.58*s),(.12*s,.88*s),(.0,1.12*s)],14,9); p.v=p.v[:,[0,2,1]]*V(1,.72,1)+V(0,1,0)*(.10*(p.v[:,1:2]/s)**2*s); p.n=unit(p.n[:,[0,2,1]]); p.f=p.f[:,::-1]
            put(p,o,R_,lambda v,base=base,s=s:mix(mix(np.tile(D1,(len(v),1)),np.tile(base,(len(v),1)),sm(-.1,.45,v[:,2]/s)),np.tile(T1,(len(v),1)),.75*sm(.45,1.05,v[:,2]/s))+FR*(.30*sm(.35,.9,noise3(v*2600+i,2)))[:,None])
            for k in range(8): # trichomes, like frost: a short stalk's head on the skin of it
                z=q.uniform(.2,1.0)*s; g=q.uniform(-1.2,1.2); rr=.34*s*(1-.75*max(0,z/s-.3)); frost.append(at(o+R_@V(math.sin(g)*rr,math.cos(g)*rr*.72+.10*(z/s)**2*s+.00022,z)))
            if q.uniform()<.30: # hairs that curl
                e=o+R_@V(0,.25*s,.9*s); h=q.uniform(.55,1.05)*r*.36; cu=(V(*q.uniform(-1,1,3))-.4*n)*h*.9; out_=unit(d+.6*n); T.put('cream',rope([at(e-out_*h*.15),at(e+out_*h*.35),at(e+out_*h*.75+cu*.5),at(e+out_*h*.80+cu*1.2)],lambda t,h=h:.00046*(1-.55*t),7),tint=col(K['hair'])*q.uniform(.75,1.15))
        for i in range(9): # sugar leaves between them
            t=q.uniform(.05,.72); a=i*2.4+q.uniform(-.3,.3); w=prof(t); d=unit(V(math.sin(a),.9+t,math.cos(a))); n=unit(V(math.sin(a),-.1,math.cos(a))); l=leaf_piece(r*q.uniform(.85,1.2),r*.15,.22,4); put(l,V(math.sin(a)*w*.62,LL*t,math.cos(a)*w*.62),frame(n,d),lambda v,l_=r:mix(np.tile(L1*.75,(len(v),1)),np.tile(T1,(len(v),1)),.6*sm(.3,1,v[:,2]/l_)))
        for f in frost: T.put('eye_gloss',ball(.00026*q.uniform(.7,1.5),seg=5,rings=3),f,tint=FR/ FR.max())
    F=.0122
    for x,z,yaw,tilt,r,LL,kind,sd in((-.120,-.078,62,80,.0195,.064,0,1),(-.076,-.046,-28,78,.0182,.058,1,2),(-.128,-.022,118,82,.0168,.052,1,3),(-.066,-.082,200,80,.0140,.044,2,5),(-.100,-.052,30,34,.0150,.047,0,8)):
        M=rot(0,yaw,0)@rot(tilt,0,0); lift=r*.82 if tilt>50 else r*1.55; c=V(x,F+lift,z)-M@V(0,LL*.45,0); bud(c,M,r,LL,kind,sd)
    # what fell off
    rnd=np.random.default_rng(5)
    for i in range(60):
        a=rnd.uniform(0,TAU); r=.060*math.sqrt(rnd.uniform()); x=-.080+math.cos(a)*r; z=.008+math.sin(a)*r*.7; s=rnd.uniform(.0008,.0022); K=KINDS[i%3]; T.put('cream',ball(s,(1,.55,1.5),7,5),(x,F+s*.35,z),(0,rnd.uniform(0,360),0),tint=col(K['body'])*rnd.uniform(.8,1.3))
    place('props/apothecary_table','Visual/TrayBuds','tray_buds',stay=True)
for f in(keg,nugs):
    if not WHO or f.__name__ in WHO: f()
finish('brew')
