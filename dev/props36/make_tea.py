# Four tea jars, each for its own leaf: glass in which the leaf shows, a glazed foot and lid, a label. And the tea itself.
# The foot stands at 0, the mouth is at .134, where the lid (a node of its own, origin at the mouth) sits.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from hero import *
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'dye.py')).read())
MOUTH=.134
SHAPES=[ # outside of the glass from the foot up: radius, height
 [(.040,.010),(.052,.016),(.0610,.036),(.0635,.060),(.0590,.084),(.0480,.102),(.0385,.113),(.0365,.121),(.0390,.128)],
 [(.044,.010),(.054,.014),(.0570,.026),(.0565,.060),(.0575,.088),(.0540,.102),(.0445,.112),(.0390,.118),(.0400,.128)],
 [(.036,.010),(.044,.018),(.0500,.036),(.0575,.066),(.0600,.086),(.0560,.102),(.0440,.114),(.0380,.120),(.0395,.128)],
 [(.046,.010),(.057,.015),(.0605,.028),(.0560,.050),(.0520,.066),(.0535,.086),(.0520,.103),(.0430,.113),(.0390,.119),(.0400,.128)]]
GLAZE=[('lavender','8d78bd'),('clay','b0512c'),('lavender','35579f'),('leaf','6f8f35')]
def turn(d): # a rotation that brings +Y to d
    d=unit(V(*d)); a=V(0,0,1) if abs(d[2])<.9 else V(1,0,0); x=unit(np.cross(d,a)); return np.stack([x,d,np.cross(x,d)],1)
def jar(i):
    rng=np.random.default_rng(50+i); O=spline([(r,y,0) for r,y in SHAPES[i]],40); R=lambda y:np.interp(y,O[:,1],O[:,0]); G,gh=GLAZE[i]; gl=dye(G,gh); T=Hero('tea_jar_%d'%(i+1),group='teajar%d'%i)
    lobes=[0,0,6,0][i]; W=lambda q,g:q*np.stack([1+.022*np.cos(g*lobes)*(lobes>0)]*1+[np.ones(len(q))]+[1+.022*np.cos(g*lobes)*(lobes>0)],1) if lobes else q
    T.put('bottle_glass',shell([(0,.0100)]+[(r,y) for r,y,_ in O]+[(.0418,.1310),(.0410,.1338),(.0375,.1338),(.0355,.1290)],0,56,W))
    # glazed foot, thicker where the glaze ran
    r0=SHAPES[i][1][0]; T.put(G,lathe([(0,.0005),(r0-.006,.0),(r0+.001,.002),(r0+.0035,.0065),(r0+.002,.0115),(r0-.001,.0160),(r0-.004,.0165),(r0-.006,.0125),(0,.0125)],30,56,lambda q,g:np.stack([q[:,0],q[:,1]+sm(.011,.016,q[:,1])*(.0022*np.sin(g*5+i)+.0014*np.sin(g*9+i*2)),q[:,2]],1)),tint=lambda p:np.outer(.92+.35*sm(.002,.012,p[:,1])+.18*wave(p,110,i),gl)); T.put('brass',hoop(r0+.0034,.0011,56),(0,.0066,0))
    # the leaf: a heap inside, and pieces of it lying against the glass
    top=[.098,.094,.100,.096][i]; core=['sage','clay','lavender','leaf'][i]; cc=[dye('sage','8f8560'),dye('clay','5a2a18'),dye('lavender','22305c'),dye('leaf','4a6424')][i]
    T.put(core,lathe([(0,.0135)]+[(max(R(y)-.0112,.001),y) for y in np.linspace(.0145,top-.012,14)]+[(R(top)*.62,top-.006),(R(top)*.3,top-.003),(0,top-.002)],34,40,lambda q,g:q*(1+.03*wave(q,130,i))[:,None]*V(1,0,1)+q*V(0,1,0)),tint=lambda p:np.outer(.8+.5*wave(p,190,i),cc))
    P=[]; n=[120,95,105,120][i]
    for k in range(int(n*2.6)):
        a=k*2.39996+rng.uniform(-.2,.2)
        if k<n*2.0: y=.017+(top-.020)*((k+rng.uniform(0,1))/(n*2.0)); r=R(y)-.0066; dr=(R(y+.002)-R(y-.002))/.004; nn=unit(V(math.sin(a),-dr,math.cos(a)))
        else: r=(R(top)-.007)*math.sqrt(rng.uniform(0,1)); y=top+.0035*(1-(r/R(top))**2)+rng.uniform(0,.002); nn=unit(V(math.sin(a)*.25,1,math.cos(a)*.25))
        P.append((V(math.sin(a)*r,y,math.cos(a)*r),nn))
    for k,(c,nn) in enumerate(P):
        M=turn(nn)@rot(rng.uniform(-24,24),rng.uniform(0,360),rng.uniform(-24,24)); at=lambda m,p,o=(0,0,0),t=None,M=M,c=c:T.put(m,p,c+M@V(*o),M,tint=t)
        if i==0: # small daisies, and buds of lavender
            if k%3!=2:
                s=rng.uniform(.0060,.0082); q=plate(star(s,9,.55),.0010,.0003); w=q.v.copy(); 
                M=turn(nn)@rot(-90,0,0)@rot(rng.uniform(-22,22),rng.uniform(-22,22),rng.uniform(0,360)); T.put('cream',q,c,M,tint=rng.uniform(.92,1.12)*V(1,.99,.98)); T.put('leaf_gold',ball(s*.36,(1,1,.65),9,6),c+M@V(0,0,.0009),M)
            else: at('lavender',ball(.0030,(1,1.7,1),9,7),t=rng.uniform(.8,1.3))
        elif i==1: # gnarled roots
            L=rng.uniform(.007,.012); w=rng.uniform(-.004,.004,3); at('clay' if k%4 else 'red_cap',rope([(-L,0,w[0]),(-L*.3,.0010,w[1]),(L*.4,.0004,w[2]),(L,.0,-w[0])],lambda t,k=k:.0021*(1-.65*t)*(1+.25*math.sin(t*19+k)),9),t=np.outer(1,dye('clay',['c9602e','a5451f','dd8a45'][k%3])) if k%4 else rng.uniform(.9,1.3))
            if k%5==0: at('ember' if k%10==0 else 'leaf_orange',ball(.0013,seg=7,rings=5),(L*.4,.0012,w[2]))
        elif i==2: # stars that stayed folded open
            s=rng.uniform(.0062,.0090); M=turn(nn)@rot(-90,0,0)@rot(rng.uniform(-20,20),rng.uniform(-20,20),rng.uniform(0,360)); T.put('lavender',plate(star(s,5,.46),.0014,.0005),c,M,tint=dye('lavender',['4f78cf','6b93e0','3f5cb4','8f86dc'][k%4])*rng.uniform(.85,1.1)); T.put('teal_glow' if k%4==0 else 'cream',ball(.0013,seg=8,rings=5),c+M@V(0,0,.0011),M)
        else: # leaves that dried in the shape of a lightning bolt
            s=rng.uniform(.8,1.15); z=[(-.0085,.0),(-.0028,.0034),(-.0014,-.0014),(.0040,.0022),(.0052,-.0022),(.0100,-.0006)]; col=['a7bf3c','7f9f35','d2cf55','5f8a3a'][k%4]
            at('leaf',rope([(x*s,.0004*math.sin(x*900),y*s) for x,y in z],lambda t:.0019*math.sin(min(1,.25+t)*math.pi*.72)**.8+.0003,0),t=dye('leaf',col)*rng.uniform(.9,1.15))
    # cord round the neck, and a label bent around the belly
    for y in(.1195,.1222): T.put('rope',hoop(R(y)+.0012,.0014,44),(0,y,0))
    a0=.5; T.put('rope',rope([(math.sin(a0)*(R(.12)+.002),.1195,math.cos(a0)*(R(.12)+.002)),(math.sin(a0+.1)*(R(.105)+.004),.106,math.cos(a0+.1)*(R(.105)+.004)),(math.sin(a0+.05)*(R(.09)+.004),.091,math.cos(a0+.05)*(R(.09)+.004))],.0009,10))
    T.put('rope',ball(.0026,(1,1.3,1),10,7),(math.sin(a0+.05)*(R(.09)+.004),.0905,math.cos(a0+.05)*(R(.09)+.004)))
    cy=.054; H=.0165; w=.0205
    def L(x,y,o=.0016): r=R(cy+y)*(1.022 if lobes else 1)+o; return V(math.sin(x/r)*r,cy+y,math.cos(x/r)*r)
    def oval(u,v): a=u*TAU; return L(math.sin(a)*w*v,math.cos(a)*H*v)
    T.put('cream',sheet(48,7,oval,(0,0,1)),tint=lambda p:np.outer(1.0-.25*sm(.75,1.0,np.hypot(p[:,0]/w,(p[:,1]-cy)/H))+.05*wave(p,150,i),(1,.97,.88))); T.put('brass',rope([L(math.sin(a)*w,math.cos(a)*H,.0018) for a in np.linspace(0,TAU,49)],.0009))
    k=GLAZE[i]; ink=lambda pts,r=.0011,m=k[0]:T.put(m,rope([L(x,y,.0024) for x,y in pts],r),tint=gl*.9); circ=lambda x,y,r,n=20:[(x+math.sin(a)*r,y+math.cos(a)*r) for a in np.linspace(0,TAU,n)]
    if i==0: ink([(math.sin(a)*.0085,math.cos(a)*.0085) for a in np.linspace(.5,5.2,22)],lambda t:.0004+.0016*math.sin(t*math.pi)); [ink(circ(.0025+.0030*math.sin(a),.0005+.0030*math.cos(a),.0011,8),.0006) for a in np.arange(5)/5*TAU]
    if i==1: ink([(0,.0095),(.0005,.002),(0,-.003)],lambda t:.0017); [ink([(0,-.001),(s*.004,-.005),(s*.0085,-.0065),(s*.0105,-.0105)],lambda t:.0013-.0010*t) for s in(-1,1)]; ink([(0,-.003),(.001,-.008),(-.001,-.0125)],lambda t:.0013-.001*t); [ink([(0,.005),(s*.004,.0085),(s*.008,.009)],lambda t:.0012-.0006*t) for s in(-1,1)]
    if i==2: ink([((.0105 if j%2==0 else .0046)*math.sin(j/10*TAU),(.0105 if j%2==0 else .0046)*math.cos(j/10*TAU)) for j in range(11)],.0010); ink(circ(0,0,.0014,10),.0009)
    if i==3: ink([(.0030,.0115),(-.0045,.0005),(.0015,.0005),(-.0030,-.0115)],lambda t:.0016-.0006*t); ink([(.0050,.0115),(.0005,.0035),(.0062,.0035),(-.0030,-.0115)],lambda t:.0013-.0007*t)
    place('props/kitchen','Visual/Tins/Tin%d/Model'%(i+1),'tea_jar_%d'%(i+1))
    # lid: glazed, domed, with a cork below and a sign on top
    C=Hero('tea_lid_%d'%(i+1),group='tealid%d'%i); C.put('wood_light',lathe([(0,-.012),(.0325,-.012),(.0345,-.010),(.0352,.0),(0,.0)],14,36),tint=lambda p:.85+.35*wave(p,240,i))
    pr=[[(.0445,.0004),(.0470,.0020),(.0468,.0050),(.043,.0082),(.034,.0130),(.021,.0165),(.010,.0178),(.0068,.0200),(.0060,.0225),(0,.0225)],[(.0450,.0004),(.0475,.0025),(.0470,.0075),(.0440,.0100),(.030,.0118),(.018,.0132),(.0085,.0160),(.0065,.0195),(0,.0198)],[(.0440,.0004),(.0468,.0022),(.0455,.0052),(.036,.0090),(.024,.0160),(.013,.0225),(.0065,.0262),(.0055,.0282),(0,.0282)],[(.0450,.0004),(.0478,.0022),(.0474,.0056),(.041,.0078),(.036,.0125),(.0345,.0155),(.024,.0178),(.010,.0190),(.0064,.0215),(0,.0215)]][i]
    C.put(G,lathe([(0,.0002),(.040,.0002)]+pr,46,56,(lambda q,g:q*np.stack([1+.03*np.cos(g*6)]*1+[np.ones(len(q))]+[1+.03*np.cos(g*6)],1)) if i==2 else None),tint=lambda p:np.outer(.95+.30*sm(.004,.018,p[:,1])+.16*wave(p,120,i+3),gl)); C.put('brass',hoop(.0462,.0010,52),(0,.0062 if i in(0,3) else .0068 if i==2 else .0088,0))
    y=pr[-1][1]
    if i==0: C.put('brass',plate(crescent(.0125),.0048,.0014),(.001,y+.0105,0),(0,0,-25)); C.put('brass',ball(.0034,seg=12,rings=8),(0,y+.0005,0))
    if i==1: C.put('brass',lathe([(0,0),(.0045,.0005),(.0092,.0050),(.0098,.0095),(.0066,.0150),(.0028,.0205),(.0003,.0250)],20,24,lambda q,g:q+np.outer(sm(.008,.025,q[:,1])*.0032,V(1,0,.2))),(0,y-.0008,0),tint=dye('brass','d9803a')); 
    if i==2: C.put('brass',plate(star(.0130,5,.47),.0052,.0016),(0,y+.0110,0)); C.put('brass',ball(.0032,seg=12,rings=8),(0,y,0))
    if i==3: C.put('brass',plate([(.0045,.0245),(-.0075,.0095),(-.0008,.0095),(-.0045,-.002),(.0080,.0135),(.0015,.0135)][::-1],.0048,.0013),(0,y+.0005,0)); C.put('brass',ball(.0036,seg=12,rings=8),(0,y,0))
    if i==0: [C.put('cream',ball(.0016,(1,.6,1),8,5),(math.sin(a)*.0385,.0108,math.cos(a)*.0385)) for a in np.arange(12)/12*TAU]
    if i==1: [C.put('cream',ball(.0017,(1,1.3,.6),8,5),(math.sin(a)*.0474,.0050,math.cos(a)*.0474),(0,math.degrees(a),0)) for a in np.arange(14)/14*TAU]
    if i==2: [C.put('cream',plate(star(.0030,5,.45),.0010,.0002),(math.sin(a)*.0335,.0112,math.cos(a)*.0335),turn(unit(V(math.sin(a)*.55,1,math.cos(a)*.55)))@rot(-90,0,0)) for a in (np.arange(6)+.5)/6*TAU]
    if i==3: [C.put('leaf_gold',ball(.0016,(1,1.5,.6),8,5),(math.sin(a)*.0362,.0112,math.cos(a)*.0362),(0,math.degrees(a),24)) for a in np.arange(12)/12*TAU]
    place('props/kitchen','Visual/Tins/Tin%d/Cap/Model'%(i+1),'tea_lid_%d'%(i+1))
for i in range(4): jar(i)
# the top of the tea: a flat disc; items/tea.gdshader bends it into the cup
S=Hero('tea_top',group='teatop'); S.put('cream',sheet(72,16,lambda u,v:V(math.sin(u*TAU)*.0475*v,0,math.cos(u*TAU)*.0475*v),(0,1,0)))
finish('tea')
