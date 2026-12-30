# Wisecaps: a crop of wavy caps on dark earth, under a glass bell on a foot of wood and brass, chosen by the user out of
# three. The glass and the cap that is eaten are meshes of their own (trips/wise_dose.gd). The same caps stand all over
# the room during the trip: make_grove.py takes them from here.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
rng=np.random.default_rng(12)
def vary(h,k=.1): c=col(h)*(1+rng.uniform(-k,k)+rng.uniform(-k,k,3)*.4); c=np.clip(c,0,1); s=np.where(c<=.0031308,c*12.92,1.055*c**(1/2.4)-.055); return '%02x%02x%02x'%tuple(int(x*255) for x in s)
def facing(rows,f):
    # rings joined to a surface that looks to where f(points) says
    p=grid(rows,False,None,V(0,1,0))
    if np.einsum('ij,ij->',p.n,f(p.v))<0: p.n=-p.n; p.f=p.f[:,::-1]
    return p
FORM=dict(
 plump=dict(out=[(0,1.05),(.09,1.03),(.20,.965),(.42,.875),(.68,.68),(.88,.40),(.985,.13),(1.0,.0),(.975,-.075),(.92,-.085)],under=[(.92,-.085),(.86,.02),(.62,.20),(.36,.28),(.13,.30)],k=.74),
 bell=dict(out=[(0,1.06),(.035,1.045),(.075,.97),(.13,.86),(.27,.72),(.50,.50),(.74,.25),(.92,.03),(1.0,-.09),(.985,-.135),(.93,-.13)],under=[(.93,-.13),(.84,-.02),(.60,.20),(.34,.36),(.12,.42)],k=1.38),
 wavy=dict(out=[(0,.98),(.12,.975),(.30,.90),(.50,.74),(.70,.52),(.86,.34),(.96,.27),(1.0,.22),(.985,.165),(.94,.16)],under=[(.94,.16),(.80,.20),(.58,.32),(.34,.42),(.13,.45)],k=.62))
SKIN=dict(plump=('6e2c10','b9601a','e09a3a'),bell=('55290f','a5642a','d9a95a'),wavy=('6a270c','b8561a','e8a648'))
def cap_(T,form,R,at_,M,seed,wave_=0.,blue=0.,gills=34):
    F=FORM[form]; h=R*F['k']; g=np.arange(96)/96*TAU; lobes=(3,5,8)
    def bend(r,y,g):
        # r and y as shares; the edge is never quite round, and curls up and down if it is wavy
        e=sm(.25,1.,r); rr=r*(1+.022*np.sin(g*3+seed)*e+.012*np.sin(g*7+seed*2)*e+wave_*.11*np.sin(g*lobes[1]+seed)*e*e); yy=y+.03*np.sin(g*4+seed)*e+wave_*(.24*np.sin(g*lobes[1]+seed+.9)+.13*np.sin(g*lobes[0]+seed*2))*e*e
        return np.stack([np.sin(g)*rr*R,yy*h,np.cos(g)*rr*R],1)
    P=spline(F['out'],40); rows=[bend(np.full(1,0.),np.full(1,P[0][1]),np.zeros(1))]+[bend(np.full(96,r),np.full(96,y),g) for r,y in P[1:]]
    a,b,c=(col(x) for x in SKIN[form])
    def skin_(p):
        r=np.hypot(p[:,0],p[:,2])/R; an=np.arctan2(p[:,0],p[:,2]); n=noise3(p*(1.6/R)+seed,seed); w=r+.16*(n-.5)
        C=mix(np.tile(a,(len(p),1)),np.tile(b,(len(p),1)),sm(.05,.46,w)); C=mix(C,np.tile(c,(len(p),1)),sm(.55,1.0,w)*.9)
        C=C*(1-.34*sm(.45,.95,r)*(.5+.5*np.sin(an*gills+3*n)))[:,None]                                 # the gills shine through at the edge
        C=C*(.88+.24*noise3(p*(9/R),seed+4))[:,None]
        if blue: C=mix(C,np.tile(col('2f8f8c'),(len(p),1)),blue*sm(.90,1.0,r+.10*(n-.5)))
        return C
    skin_.own=1; T.add('wet_cap',facing(rows,lambda v:v-V(0,-.4*h,0)),skin_,at_,M)
    # gills: real folds, since painted ones are smeared
    m=gills*6; g=np.arange(m)/m*TAU; Q=spline(F['under'],12); rows=[]
    for i,(r,y) in enumerate(Q): t=i/12; q=bend(np.full(m,r),np.full(m,y),g); q[:,1]-=h*.075*math.sin(PI*min(1,t*1.15+.02))*(.5+.5*np.cos(g*gills)); rows.append(q)
    top=max(y for _,y in F['under'])*h
    def deep(p): an=np.arctan2(p[:,0],p[:,2]); return mix(flatc(p,'2f1c22'),flatc(p,'a07a66'),.25+.6*(.5+.5*np.cos(an*gills)))*(.85+.3*noise3(p*(5/R),seed))[:,None]
    deep.own=1; T.add('ivory',facing(rows,lambda v:np.tile(V(0,-1,0),(len(v),1))),deep,at_,M); return h
def shroom(T,foot,tip,R,form,seed,wave_=0.,blue=0.,thick=.20,wiggle=.0,skirt=False,bruise=1.,cup=None):
    # foot and tip: where the stem leaves the ground and where the cap sits
    foot,tip=V(*foot),V(*tip); L=np.linalg.norm(tip-foot); d=unit(tip-foot); s=unit(np.cross(d,V(math.sin(seed),0,math.cos(seed)))); F=FORM[form]; r=R*thick
    P=spline([foot-V(0,.006,0),foot+V(0,L*.16,0)+s*L*.05,foot+(tip-foot)*.42+s*L*(.09+wiggle),foot+(tip-foot)*.75-s*L*wiggle*.8,tip],36); e=unit(P[-1]-P[-4]); M=stand(e); inn=R*F['k']*(F['under'][-1][1]+.10)
    P=np.vstack([P,P[-1]+e*inn]); rad=lambda t:r*(1.62-.72*float(sm(0,.24,t))+.10*float(sm(.7,1,t)))*(1+.05*math.sin(t*23+seed))
    def flesh(p):
        t=np.clip(((p-foot)@d)/L,0,1); n=noise3(p*V(420,60,420),seed); C=mix(flatc(p,'f3e6cb'),flatc(p,'c9a877'),.55*sm(.35,.8,n)+.35*sm(.22,.0,t)); b=noise3(p*(1.1/max(r*3,.004)),seed+9)
        return mix(C,flatc(p,'2f9a94'),bruise*.85*sm(.52,.70,b)*sm(.75,.10,t))
    T.add('ivory',cord(P,rad,0,16),flesh); X=P[np.linspace(3,16,6).astype(int)]
    if skirt:
        K=P[25]; Ms=stand(unit(P[27]-P[23])); g=np.arange(48)/48*TAU; rows=[np.stack([np.sin(g)*q,y+.0006*np.sin(g*9+seed)*max(0,q/r-1),np.cos(g)*q],1) for q,y in((r*.80,.0030),(r*1.02,.0026),(r*1.30,.0006),(r*1.52,-.0030),(r*1.62,-.0066),(r*1.56,-.0070),(r*1.42,-.0034),(r*1.18,-.0006),(r*.90,.0008),(r*.80,.0008))]; T.add('ivory',facing(rows,lambda v:v*V(1,0,1)),lambda p:mix(flatc(p,'f0dfc0'),flatc(p,'8a6458'),.5*noise3(p*500,seed)),K,Ms)
    if bruise and R>.017:
        # where it was touched it glows a little
        for k in range(2):
            a=.7*k+rng.uniform(-.6,.6); Y=P[4+k*5:10+k*5]; T.add('teal_glow',cord([q+V(math.sin(a)*(rad((4+k*5+i)/36)*.93),0,math.cos(a)*(rad((4+k*5+i)/36)*.93)) for i,q in enumerate(Y)],lambda t:.0012*math.sin(PI*min(1,t+.04)),12,8))
    cap_(T,form,R,P[36]-e*R*F['k']*0,M,seed,wave_,blue,34 if R>.015 else 20)
def moss(T,spots,h=(.0035,.0085),mat='leaf',r=.0011,flat=.5):
    # tufts of small blades; spots gives a place and which way is up
    ps={}
    for p,u in spots:
        d=unit(V(*u)+rng.normal(size=3)*flat); L=rng.uniform(*h); k=int(rng.integers(5)); q=V(*p); ps.setdefault(k,[]).append(cord([q-d*.001,q+d*L*.55+V(0,.0003,0),q+d*L-V(0,L*.12,0)],lambda t:r*(1-.86*t),0,4))
    for k,v in ps.items(): T.add(mat,merged(v),('4d6a2c','64813a','7f9a48','56733a','98ab58')[k],g=.5,sc=90)
def fern(T,p,d,L,bend_=.7,n=11,h='5d8a3c'):
    p,d=V(*p),unit(V(*d)); side=unit(np.cross(d,V(0,1,0))+1e-6); Q=[p+d*L*t+V(0,-bend_*L*t*t*.55,0) for t in np.linspace(0,1,14)]; T.add('leaf',cord(Q,lambda t:.0011*(1-.75*t),0,5),'7a7a38')
    for i in range(1,n+1):
        t=i/(n+1)*.97; j=t*13; q=Q[int(j)]+(Q[min(int(j)+1,13)]-Q[int(j)])*(j%1); f=unit(Q[min(int(j)+1,13)]-Q[int(j)]); l=L*.36*math.sin(PI*min(1,.20+t*.80))**.8
        for s in(-1,1): z=unit(side*s+f*.45); u=np.cross(z,f)*-s; y=unit(np.cross(z,unit(np.cross(V(0,1,0),z)))); x=np.cross(y,z); T.add('leaf',leafy(l,l*.36,.5,.25,.05,3,6),veins(vary(h),'b3c878',l*.36,l,4,i),q,np.stack([x,y,z],1))
def cloche():
    T=Shape('wisecaps'); T.reach=.05; b=old('c4933f','8a6230'); wo=lambda p:streak(p,'5a3526','8a5638',6,0,.7)
    T.add('brass',lathe([(0,.0003),(.0765,.0003),(.0795,.0022),(.0800,.0050),(.0775,.0078),(.0735,.0098),(.0725,.0140),(0,.0140)],40,96),b)
    T.add('wood_dark',lathe([(0,.0130),(.074,.0130),(.0825,.0150),(.0855,.0195),(.0830,.0240),(.0790,.0262),(.0785,.0290),(0,.0290)],50,96),wo); T.add('brass',lathe([(.0700,.0280),(.0798,.0280),(.0812,.0305),(.0800,.0330),(.0775,.0335),(.0760,.0310),(.0755,.0285)],24,96),b)
    for i in range(12): a=(i+.5)/12*TAU; T.add('brass',plate(star(.0042,5,.45),.0016,.0005),b,(math.sin(a)*.0846,.0195,math.cos(a)*.0846),rot(0,math.degrees(a),0))
    lie=lambda x,z:.0300+.0180*(1-(x*x+z*z)/.074**2)+.0040*(float(noise3(np.array([[x*70,3,z*70]]),4)[0])-.5)
    m=26; w=110; pt=lambda q,a:(lambda x,z:(x,lie(x,z)+.0026*(float(noise3(np.array([[x*230,1,z*230]]),6)[0])-.5),z))(math.sin(a)*q,math.cos(a)*q); rows=[np.array([pt(0,0)])]+[np.array([pt(.0745*i/m,j/w*TAU) for j in range(w)]) for i in range(1,m+1)]
    T.add('cream',facing(rows,lambda v:np.tile(V(0,1,0),(len(v),1))),lambda p:mix(mix(flatc(p,'2c1b14'),flatc(p,'5c3d2a'),noise3(p*150,3)),flatc(p,'e8dcc4'),.45*sm(.80,.88,noise3(p*330,8))))
    for i in range(20): a,q=rng.uniform(0,TAU),rng.uniform(.02,.070); x,z=math.sin(a)*q,math.cos(a)*q; T.add('wood_light',block((rng.uniform(.006,.014),.0022,.0045),1.),vary('b98a56'),(x,lie(x,z)+.0008,z),(rng.uniform(-14,14),rng.uniform(0,180),rng.uniform(-14,14)))
    for x,z,H,l,r,sd,wv in((-.012,-.010,.104,(-.006,-.004),.0410,1.3,1.),(.026,.010,.070,(.008,.006),.0275,2.6,1.),(-.032,.018,.054,(-.006,.008),.0245,4.1,1.),(.042,-.020,.046,(.006,-.004),.0160,6.6,.6),(-.012,.030,.020,(-.004,.006),.0085,7.7,.2),(.026,.040,.017,(.004,.006),.0072,8.4,.2),(-.050,-.012,.026,(-.006,0),.0098,9.1,.3)): y=lie(x,z); shroom(T,(x,y,z),(x+l[0],y+H,z+l[1]),r,'wavy',sd,wv,.75,.17 if r>.02 else .24,.02)
    O=Shape('wisecap_one'); O.reach=.05; y=lie(.006,.036); shroom(O,(0,0,0),(.003,.034,.010),.0165,'wavy',5.2,.6,.75,.24,.02); print('ONE AT',.006,y,.036)
    S=[]
    while len(S)<650:
        a,q=rng.uniform(0,TAU),rng.uniform(.050,.0735); x,z=math.sin(a)*q,math.cos(a)*q
        if noise3(np.array([[math.sin(a)*2.5,q*40,math.cos(a)*2.5]]),3)[0]>.5: S.append(((x,lie(x,z),z),(0,1,0)))
    moss(T,S)
    G=Shape('wisecaps_bell'); G.reach=.05; P=spline([(.0776,.0300),(.0778,.060),(.0778,.115),(.0755,.150),(.0650,.178),(.0450,.196),(.0220,.2045),(.0040,.2060)],60); G.put('bottle_glass',shell([tuple(q) for q in P],0,84)); G.add('bottle_glass',hoop(.0776,.0021,84,1.,10),None,(0,.0318,0))
    G.add('brass',lathe([(0,.2045),(.0140,.2050),(.0150,.2072),(.0085,.2095),(.0055,.2130),(.0075,.2165),(.0055,.2195),(0,.2200)],24,40),b); G.add('brass',plate(crescent(.0140,40,.74,.40),.0052,.0017),b,(-.0005,.2335,-.0026),(0,0,-38))
def old(h,h2): return lambda p:mix(flatc(p,h2),flatc(p,h),sm(.25,.65,noise3(p*90,3)))*(.88+.24*noise3(p*400,5))[:,None]
if __name__=='__main__': run('wisecaps',cloche)
