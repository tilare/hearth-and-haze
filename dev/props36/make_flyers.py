# Whoever crosses the valley: the dragon and the witch. Seen from afar, but also through the telescope.
# They fly along -Z. What lies beyond |x| = 1.25 is wing and beaten by climate/flyer.gdshader. Colors are all painted.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
S='res://climate/flyers/'; SKIN,WING,GLOW=S+'dragon.tres',S+'dragon_wing.tres',S+'dragon_glow.tres'; WITCH,CLOTH,LAMP=S+'witch.tres',S+'witch_cloth.tres',S+'witch_glow.tres'
def col(h,k=1.0): return lin(h)*2*k                 # the paint of these materials is their whole color
def flat(h,k=1.0): c=col(h,k); return lambda p:np.tile(c,(len(p),1))
def tinted(piece,c): piece.tint=c; return piece
def sheet2(P,Q,nu,nv,col_,thick=.05):
    # a cloth between two curves, P(u) and Q(u), with an upper and a lower side. col_(u,v)
    A=np.array([[P(u/nu,v/nv) for v in range(nv+1)] for u in range(nu+1)],float); C=np.array([[col_(u/nu,v/nv) for v in range(nv+1)] for u in range(nu+1)],float)
    v=A.reshape(-1,3); I=np.arange(len(v)).reshape(nu+1,nv+1); q=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); t=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); n=normals(v,t)
    if n[:,1].sum()<0: n=-n; t=t[:,::-1]
    h=n*thick*.5; p=Piece(np.concatenate([v+h,v-h]),np.concatenate([n,-n]),np.concatenate([t[:,::-1],t+len(v)]),None,(0,0,1),'skin'); c=C.reshape(-1,3); return p,np.concatenate([c,c*.86])

def dragon():
    T=Hero('dragon_body'); T.reach=.9
    RED,DEEP,BELLY,HORN=lin('b8402e')*2,lin('5e1f33')*2,lin('eaa552')*2,lin('f0dcb0')*2
    # spine: z, height, radius
    L=np.array([(-8.3,2.10,.50),(-7.4,1.95,.50),(-6.2,1.45,.56),(-5.0,.86,.72),(-3.6,.34,1.02),(-2.2,.06,1.26),(-.6,-.04,1.36),(1.2,.02,1.22),(2.8,.16,.92),(4.6,.28,.64),(6.8,.30,.42),(9.2,.20,.27),(11.6,.05,.15),(13.0,-.02,.10)])
    zz=L[:,0]
    def at(z): return np.interp(z,zz,L[:,1]),np.interp(z,zz,L[:,2])
    P=spline(np.column_stack([np.zeros(len(L)),L[:,1],L[:,0]]),52); R=spline(np.column_stack([L[:,2],L[:,2]*0,L[:,2]*0]),52)[:,0]
    def tube_(p):
        # an uneven tube along z, a little narrower than high
        z=np.clip(p[:,2],zz[0],zz[-1]); y=np.interp(z,P[:,2],P[:,1]); r=np.interp(z,P[:,2],R); a=np.sqrt((p[:,0]/.90)**2+(p[:,1]-y)**2+((p[:,2]-z))**2); return (a-r)*.86
    breast=ell((0,-.16,-2.5),(.98,1.10,1.7)); hip=mirror(ell((.62,-.18,2.3),(.60,.80,1.15))); shoulder=mirror(ell((.80,.52,-2.3),(.50,.52,.95)))
    base=join(.45,tube_,breast,hip,shoulder)
    def skinlike(p):
        # scales in rows over back and sides, broad plates below
        z=np.clip(p[:,2],zz[0],zz[-1]); y=np.interp(z,P[:,2],P[:,1]); r=np.interp(z,P[:,2],R); a=np.arctan2(p[:,0],p[:,1]-y); size=.17+.20*np.clip(r,0,1.3); u=a*r/size; v=p[:,2]/(size*1.05); row=np.floor(v); u=u+.5*(row%2); fu=u-np.floor(u)-.5; fv=v-row
        dome=np.clip(1-(fu*1.9)**2-((fv-.42)*1.55)**2,0,1); below=sm(2.05,2.45,np.abs(a)); pl=p[:,2]/(.30+.16*np.clip(r,0,1.3)); f=pl-np.floor(pl); plate_=np.clip(f/.8,0,1)*np.clip((1-f)/.14,0,1); return a,r,dome,below,plate_
    def scaled(p): a,r,d,b,q=skinlike(p); return (d*.050*(1-b)+q*.075*b)*np.clip(r*1.6,.2,1)
    body=push(base,scaled)
    def paint_body(p):
        a,r,d,b,q=skinlike(p); up=sm(.9,-.1,np.abs(a)); c=mix(np.tile(RED,(len(p),1)),DEEP,up*.75); c=c*(.66+.55*d)[:,None]*(.86+.28*noise3(p*.9,2))[:,None]; c=mix(c,np.tile(BELLY,(len(p),1))*(.62+.5*q)[:,None],b); return mix(c,DEEP*.9,sm(8,13,p[:,2])*.7)
    T.put(SKIN,skin(body,(-1.75,-1.75,-8.6),(1.75,2.9,13.2),.088),tint=paint_body)
    # head: a broad snout, heavy brows, cheeks; the mouth is a little open, for it breathes out now and then
    H=join(.16,ell((0,2.36,-8.85),(.66,.58,.80)),ell((0,2.16,-9.75),(.50,.33,.80)),ell((0,2.23,-10.35),(.40,.27,.32)),mirror(ell((.17,2.42,-10.38),(.16,.12,.18))),mirror(ell((.42,2.12,-8.95),(.32,.34,.50))))
    H=join(.07,H,mirror(chain([(.20,2.74,-9.52),(.44,2.80,-9.22),(.60,2.66,-8.80)],[.09,.13,.07],8)))
    H=cut(.05,H,mirror(ell((.47,2.52,-9.30),(.20,.20,.24)))); H=cut(.03,H,mirror(ell((.17,2.46,-10.62),(.055,.07,.12)))); H=cut(.05,H,ell((0,1.83,-10.0),(.62,.13,1.25)))
    jaw=join(.14,ell((0,1.86,-8.95),(.50,.28,.62)),cap((0,1.72,-9.2),(0,1.56,-10.05),.31,.24)); jaw=cut(.04,jaw,ell((0,1.86,-10.1),(.24,.16,.80)))
    head=join(.06,H,jaw)
    def hs(p): u=p*5.2; return .016*(np.sin(u[:,0]*1.0+np.sin(u[:,2]))*np.sin(u[:,2]*1.1)+1)*sm(-9.9,-8.9,p[:,2])
    def paint_head(p):
        c=mix(np.tile(RED,(len(p),1)),DEEP,sm(2.45,2.95,p[:,1])*.75); c=mix(c,BELLY*.9,sm(1.88,1.62,p[:,1])); c=mix(c,lin('7a2030')*2,sm(.34,.10,np.abs(p[:,0]))*sm(1.62,1.72,p[:,1])*sm(1.98,1.88,p[:,1])*sm(-8.7,-9.1,p[:,2])); c=mix(c,DEEP*.35,sm(.13,.05,np.hypot(np.abs(p[:,0])-.17,p[:,1]-2.46))*sm(-10.4,-10.5,p[:,2])); return c*(.86+.3*noise3(p*2.2,5))[:,None]
    T.put(SKIN,skin(push(head,hs),(-.95,1.15,-11.0),(.95,3.1,-8.0),.040),tint=paint_head)
    for s in(-1,1):
        T.put(GLOW,ball(.185,(1,1,1),24,16),(s*.43,2.52,-9.27),tint=lambda p,s=s:mix(np.tile(lin('f7c53a')*2,(len(p),1)),lin('1a0c06')*2,sm(.062,.040,np.abs(p[:,2]+.075)+.10*np.abs(p[:,1]))*(p[:,0]*s>0)))
        lid=join(.02,ell((s*.44,2.56,-9.27),.215)); lid=cut(.02,lid,ell((s*.62,2.46,-9.32),(.26,.17,.24))); T.put(SKIN,skin(lid,(min(s*.2,s*.7),2.3,-9.55),(max(s*.2,s*.7),2.82,-9.0),.026),tint=flat('8a2c2e',1.0))
        rings=lambda t:(.17*(1-t)**.75+.012)*(1+.10*math.sin(t*46)*(1-t)); hornc=lambda p:mix(np.tile(HORN,(len(p),1)),lin('6b3a34')*2,sm(.5,-.6,np.linalg.norm(p-V(s*.3,2.8,-8.6),axis=1)-.35)*.8)
        T.put(SKIN,rope([(s*.30,2.72,-8.62),(s*.52,3.12,-8.10),(s*.74,3.24,-7.42),(s*.78,3.52,-6.88)],rings,26),tint=hornc)
        T.put(SKIN,rope([(s*.52,2.34,-8.40),(s*.90,2.42,-7.95),(s*1.08,2.62,-7.55)],lambda t:.11*(1-t)**.8+.01,12),tint=flat('f0dcb0')); T.put(SKIN,rope([(s*.46,1.98,-8.45),(s*.76,1.92,-8.08),(s*.88,1.98,-7.76)],lambda t:.085*(1-t)**.8+.01,10),tint=flat('f0dcb0'))
        for z,k in((-10.45,1.0),(-10.12,.7),(-9.78,.55)): T.put(SKIN,rope([(s*(.25+.05*(z+10.45)),1.97,z),(s*(.27+.05*(z+10.45)),1.80,z-.02),(s*(.25+.05*(z+10.45)),1.80-.14*k,z+.03)],lambda t:.055*k*(1-t)**.7+.006,6),tint=flat('fff2d6'))
        for z,k in((-10.18,.8),(-9.9,.55)): T.put(SKIN,rope([(s*.19,1.66,z),(s*.21,1.84,z),(s*.20,1.90+.07*k,z+.02)],lambda t:.045*k*(1-t)**.7+.006,6),tint=flat('fff2d6'))
    # a crest from the nape to the tail, tallest between the wings
    zs=np.concatenate([np.arange(-7.9,3,.74),np.arange(3.2,11.4,.62)])
    for i,z in enumerate(zs):
        y=np.interp(z,P[:,2],P[:,1]); r=np.interp(z,P[:,2],R); h=(.34+r*.42)*(1 if i%2 else .86); w=.34+.12*r
        f=join(.03,cap((0,y+r*.86,z-w*.2),(0,y+r+h*.45,z+w*.45),.13+.06*r,.085),cap((0,y+r+h*.42,z+w*.42),(0,y+r+h,z+w*1.25),.088,.022)); g=lambda p,f=f:f(p*V(1.35,1,1)); T.put(SKIN,skin(g,(-.30,y+r*.6,z-w*.9),(.30,y+r+h+.08,z+w*1.6),.045,1),tint=lambda p,y=y+r,h=h:mix(np.tile(lin('7a2a3a')*2,(len(p),1)),HORN,sm(-.05,h,p[:,1]-y)))
    # the end of the tail: a leaf
    sp=join(.05,ell((0,-.02,13.5),(.72,.085,.62)),cap((0,0,12.7),(0,-.02,14.7),.13,.03)); T.put(SKIN,skin(sp,(-.9,-.25,12.4),(.9,.25,14.9),.045,1),tint=lambda p:mix(np.tile(lin('8a3a4a')*2,(len(p),1)),lin('e08a4a')*2,sm(.1,.7,np.abs(p[:,0]))))
    # legs, folded under it
    for s in(-1,1):
        m=mirror; hind=join(.12,ell((s*.72,-.62,2.35),(.42,.66,.86)),chain([(s*.80,-.95,2.75),(s*.80,-1.36,3.40),(s*.72,-1.28,4.10)],[.36,.24,.17],10),ell((s*.72,-1.28,4.40),(.23,.14,.36)))
        fore=join(.10,chain([(s*.80,-.50,-2.75),(s*.88,-1.10,-2.30),(s*.74,-1.42,-2.85)],[.34,.21,.15],10),ell((s*.72,-1.46,-3.05),(.20,.13,.28)))
        bump=lambda p:.022*np.clip(np.sin(p[:,1]*13+np.sin(p[:,2]*9)*.6)*np.sin(p[:,2]*12),0,1)
        for f,lo,hi,z0,y0 in((hind,(-.9,-1.75,1.2),(.9,.35,5.0),4.68,-1.30),(fore,(-.9,-1.75,-3.6),(.9,.1,-1.9),-3.28,-1.48)):
            lo_=V(s*.72+(-.62),lo[1],lo[2]); hi_=V(s*.72+.62,hi[1],hi[2]); T.put(SKIN,skin(push(f,bump),lo_,hi_,.055),tint=lambda p:mix(np.tile(RED*.95,(len(p),1)),DEEP,sm(-.9,-1.5,p[:,1])*.7)*(.85+.3*noise3(p*1.6,8))[:,None])
            d=1 if z0>0 else -1
            for k in(-1,0,1): x=s*.72+k*.14; T.put(SKIN,rope([(x,y0+.02,z0-d*.10),(x*1.0+k*.03,y0+.03,z0+d*.14),(x+k*.05,y0-.12,z0+d*.27)],lambda t:.075*(1-t)**.6+.008,8),tint=flat('f0dcb0'))
    # wings: an arm, a thumb, four fingers, and skin that hangs between them in bays
    for s in(-1,1):
        w=lambda x,y,z:V(s*x,y,z)
        hinge,elbow,wrist=w(.85,.72,-2.35),w(3.9,1.42,-3.75),w(7.1,1.28,-3.15); arm=join(.10,chain([hinge,w(2.4,1.16,-3.2),elbow],[.40,.30,.25],10),chain([elbow,w(5.5,1.44,-3.6),wrist],[.25,.20,.20],10),ell(tuple(elbow),.29),ell(tuple(wrist),.25),chain([w(1.2,.62,-1.9),w(2.6,1.02,-2.6)],[.34,.20],4))
        T.put(SKIN,skin(push(arm,lambda p:.02*np.clip(np.sin(p[:,0]*8)*np.sin(p[:,2]*9),0,1)),(min(s*.7,s*7.5),.1,-4.3),(max(s*.7,s*7.5),2.0,-1.3),.060),tint=lambda p:mix(np.tile(RED,(len(p),1)),DEEP,sm(.9,1.6,p[:,1])*.6)*(.85+.3*noise3(p*1.5,9))[:,None])
        T.put(SKIN,rope([wrist,w(7.35,1.52,-3.70),w(7.75,1.40,-4.15)],lambda t:.13*(1-t)**.7+.012,10),tint=flat('f0dcb0'))
        F=[spline(q,24) for q in([wrist,w(10.2,1.28,-2.55),w(12.6,.80,-1.35),w(14.0,.25,.15)],[wrist,w(9.6,1.15,-1.0),w(11.3,.65,1.5),w(12.0,.05,3.9)],[wrist,w(8.4,1.05,.0),w(9.1,.55,2.9),w(9.0,-.05,5.7)],[elbow,w(5.2,1.12,-.6),w(5.7,.60,2.6),w(5.3,.0,5.5)],[w(1.0,.60,-1.6),w(1.35,.42,.6),w(1.45,.22,2.7),w(1.25,.05,4.4)])]
        for k in range(4): T.put(SKIN,rope(F[k],lambda t:.155*(1-t)**.85+.022+.03*math.exp(-((t-.42)/.06)**2)),tint=lambda p:mix(np.tile(DEEP*1.2,(len(p),1)),HORN,sm(3.0,5.5,p[:,2])*.6))
        for k in range(4):
            A,B=F[k],F[k+1]; ia=lambda C,t:np.array([np.interp(t*24,np.arange(25),C[:,j]) for j in range(3)])
            def pt(u,v,A=A,B=B): t=v*(1-.20*math.sin(math.pi*u)); q=ia(A,t)*(1-u)+ia(B,t)*u; q[1]-=(.55*math.sin(math.pi*u)*math.sin(math.pi*min(v*.62+.05,1))); return q
            def cc(u,v,A=A,B=B):
                q=pt(u,v); e=min(u,1-u)*2; vein=1-.22*max(0,1-abs(((u*5+.5*math.sin(v*7+k))%1)-.5)*7)*v*min(1,e*3); a=lin('4a1c4e')*2; b=lin('c4503e')*2; c_=lin('f0a050')*2; m=float(sm(.10,.72,v)); z=float(sm(.80,1.0,v)); return ((a*(1-m)+b*m)*(1-z*.75)+c_*z*.75)*vein*(.78+.30*min(1,e*1.6))*(.9+.2*float(noise3(q[None]*.8,4)[0]))
            q,c=sheet2(pt,None,20,26,cc,.05); T.put(WING,q); T.parts[WING][-1].tint=c
    place('climate/passers_by','Dragon/DragonBody','dragon_body')

def witch():
    K=3.0; T=Hero('witch_body'); T.reach=.35; C=Hero('witch_cloth'); C.reach=.35
    def put(m,p,pos=(0,0,0),r=None,tint=None,to=T):
        q=to.put(m,p,V(*pos)*K,r,K,tint); return q
    sk=lambda f,lo,hi,h,t,m=WITCH,to=T: put(m,skin(f,lo,hi,h),tint=t,to=to)
    SKINC,PLUM,DARK=lin('d99a72')*2,lin('5a2f78')*2,lin('2a1a3c')*2
    # the broom, not straight
    bw=lambda p:mix(np.tile(lin('8a5a34')*2,(len(p),1)),lin('5a3420')*2,noise3(p*V(30,30,5),3))
    put(WITCH,rope([(0,.055,-1.62),(.010,.030,-1.25),(-.012,.018,-.6),(.010,.022,.0),(.0,.0,.72)],lambda t:.034+.004*math.sin(t*23)+(.012 if t<.02 else 0),40),tint=bw)
    put(WITCH,ball(.046,(1,1,.9),18,12),(0,.057,-1.63),tint=bw)
    tuft=lathe([(0,0),(.055,.0),(.085,.10),(.135,.34),(.120,.62),(.05,.80),(0,.82)],20,26,lambda q,g:q*np.stack([1+.09*np.sin(g*9+q[:,1]*4),np.ones(len(g)),1+.09*np.sin(g*9+q[:,1]*4)],1)); put(WITCH,tuft,(0,0,.70),(90,0,0),tint=lambda p:mix(np.tile(lin('b8843e')*2,(len(p),1)),lin('6e4420')*2,.5+.5*np.sin(np.arctan2(p[:,0],p[:,2])*22+p[:,1]*5)))
    rng=np.random.default_rng(4)
    for i in range(64):
        g=i*2.39996; r=.45+.55*math.sqrt((i%16+.5)/16); a=V(math.cos(g),math.sin(g)*.92,0); L=rng.uniform(.62,.90); put(WITCH,rope([a*.045*r+V(0,0,.72),a*.120*r+V(0,0,.72+L*.42),a*(.135+.05*rng.random())*r+V(.02*rng.normal(),.02*rng.normal()-.015,.72+L)],lambda t:.0135*(1-t)**.5+.003,7),tint=flat(['c8944a','a06c30','d8ac5c','8a5626'][i%4],rng.uniform(.8,1.15)))
    for z,h in((.735,'b03a3a'),(.80,'d8a040'),(.865,'b03a3a')): put(WITCH,hoop(.068+.25*(z-.72),.020,28),(0,0,z),(90,0,0),tint=flat(h))
    # the dress: bent over the broom, knees drawn up on both sides
    torso=join(.07,ell((0,.17,.17),(.20,.19,.22)),ell((0,.36,.07),(.160,.20,.145),(20,0,0)),ell((0,.54,-.04),(.150,.115,.115))); leg=mirror(chain([(.10,.13,.08),(.19,.02,-.20),(.185,-.16,-.12)],[.125,.105,.080],10))
    folds=lambda p:.010*np.sin(np.arctan2(p[:,0],p[:,2]-.1)*13+p[:,1]*6)*sm(.42,.15,p[:,1])+.006*np.sin(p[:,1]*52+np.sin(p[:,0]*18)*1.4)*sm(.0,-.2,p[:,2])
    pl=lambda p:mix(np.tile(PLUM,(len(p),1)),DARK*1.3,.5+.5*np.clip(folds(p)*-90,-1,1))*(.9+.2*noise3(p*6,1))[:,None]
    sk(push(join(.05,torso,leg),folds),(-.36,-.30,-.40),(.36,.72,.48),.0125,pl)
    put(WITCH,hoop(.158,.022,36),(0,.30,.09),(20,0,0),tint=flat('c8923c')); put(WITCH,block((.07,.06,.02),.01),(0,.285,-.075),(20,0,0),tint=flat('f0c860'))
    # striped stockings, boots that turn up
    for s in(-1,1):
        st=lambda p:np.where((np.floor((p[:,1]+p[:,2]*.6)*22)%2>0)[:,None],np.tile(lin('e08a3c')*2,(len(p),1)),np.tile(lin('3a2350')*2,(len(p),1)))
        put(WITCH,rope([(s*.185,-.14,-.13),(s*.175,-.26,-.02),(s*.165,-.36,.10)],lambda t:.058-.012*t,14),tint=st)
        boot=join(.03,cap((s*.166,-.33,.075),(s*.16,-.43,.17),.062,.060),ell((s*.158,-.475,.13),(.056,.050,.085),(-25,0,0)),chain([(s*.156,-.47,.09),(s*.150,-.505,-.01),(s*.148,-.50,-.085),(s*.148,-.45,-.105)],[.052,.040,.024,.011],12)); sk(boot,(min(s*.05,s*.27),-.60,-.16),(max(s*.05,s*.27),-.26,.28),.0085,flat('4a2a22')); put(WITCH,hoop(.066,.012,24),(s*.164,-.355,.10),(-42,0,0),tint=flat('d8a040'))
        # sleeves and hands
        slv=lambda f:f; arm=join(.03,chain([(s*.135,.565,-.055),(s*.215,.41,-.20),(s*.125,.235,-.40)],[.076,.082,.098],12)); arm=cut(.012,arm,ell((s*.105,.185,-.47),(.090,.085,.085))); sk(push(arm,lambda p:.007*np.sin(p[:,1]*60+p[:,2]*22)),(min(s*.01,s*.34),.10,-.54),(max(s*.01,s*.34),.68,.06),.0095,lambda p:mix(np.tile(PLUM,(len(p),1)),lin('d8a040')*2,sm(.105,.085,np.linalg.norm(p-V(s*.105,.190,-.465),axis=1)-.02))*(.86+.25*noise3(p*7,2))[:,None])
        hand=join(.012,cap((s*.110,.195,-.455),(s*.060,.095,-.520),.036,.040),*[chain([(s*.055,.082+.0,-.560+.027*k),(s*.012,.082,-.565+.027*k),(-s*.026,.052,-.560+.027*k),(-s*.020,.010,-.558+.027*k)],[.0165,.0155,.015,.012],8) for k in range(4)]); sk(hand,(-.12,-.03,-.62),(.12,.25,-.40),.0062,flat('d99a72'))
    # face: she looks where she is going, and it amuses her
    F=V(0,.785,-.155); e=lambda c,r,R=None:ell(tuple(V(*c)+F),r,R)
    face=join(.028,e((0,0,0),(.128,.135,.128)),e((0,-.060,-.035),(.098,.075,.090)),mirror(e((.062,-.030,-.085),(.040,.034,.034))),chain([tuple(F+V(0,.018,-.115)),tuple(F+V(0,-.004,-.185)),tuple(F+V(.004,-.045,-.215))],[.026,.034,.022],8),chain([tuple(F+V(0,-.110,-.070)),tuple(F+V(0,-.140,-.130))],[.045,.024],5)); face=join(.012,face,mirror(chain([tuple(F+V(.020,.052,-.120)),tuple(F+V(.055,.066,-.112)),tuple(F+V(.090,.050,-.085))],.013,8)))
    face=cut(.010,face,mirror(e((.048,.022,-.122),(.029,.027,.030)))); face=cut(.006,face,chain([tuple(F+V(x,-.083+3.6*x*x,-.128+2.2*x*x)) for x in(-.062,-.03,0,.03,.062)],.0085,12)); face=join(.008,face,e((.034,-.030,-.203),.0085),mirror(cap(tuple(F+V(.122,-.005,.005)),tuple(F+V(.170,.035,.03)),.026,.010)))
    def fc(p): q=p-F; c=np.tile(SKINC,(len(p),1)); c=mix(c,lin('d0604a')*2,np.exp(-((np.abs(q[:,0])-.066)**2+(q[:,1]+.034)**2)/.0011)*.55*(q[:,2]<0)); c=mix(c,lin('cc5a48')*2,sm(-.175,-.215,q[:,2])*.6); return mix(c,lin('5a2028')*2,np.exp(-((q[:,1]+.083-3.6*q[:,0]**2)/.007)**2)*(np.abs(q[:,0])<.066)*(q[:,2]<-.09)*.8)
    sk(face,tuple(F+V(-.20,-.19,-.26)),tuple(F+V(.20,.17,.16)),.0070,fc)
    for s in(-1,1): put(LAMP,ball(.027,(1,1,1),20,14),F+V(s*.047,.021,-.103),tint=lambda p:mix(np.tile(lin('fff2d0')*1.1,(len(p),1)),mix(np.tile(lin('4e9a4a')*1.2,(len(p),1)),lin('0a0a08')*2,sm(.0085,.006,np.hypot(p[:,0],p[:,1]))),sm(.0165,.014,np.hypot(p[:,0],p[:,1]))*(p[:,2]<0)))
    # the hat: wide, dented, older than she is
    hat=shell([(.0,.02),(.12,.020),(.24,.006),(.335,-.012),(.350,-.004),(.335,.006),(.24,.026),(.150,.046),(.135,.10),(.112,.20),(.085,.30),(.052,.40),(.022,.49),(.004,.52),(.0,.52)],44,44,lambda q,g:np.stack([q[:,0]+.16*sm(.18,.52,q[:,1])**1.4,q[:,1]-.10*sm(.30,.52,q[:,1])+.030*np.sin(g*2+.6)*sm(.16,.34,np.hypot(q[:,0],q[:,2]))+.007*np.sin(q[:,1]*60)*sm(.06,.12,q[:,1]),q[:,2]+.20*sm(.15,.52,q[:,1])**1.3],1))
    put(WITCH,hat,F+V(0,.082,.010),(-12,0,0),tint=lambda p:mix(np.tile(lin('33204e')*2,(len(p),1)),lin('1c1230')*2,noise3(p*V(9,16,9),6)))
    put(WITCH,shell([(.146,.045),(.152,.050),(.140,.100),(.134,.100),(.136,.050)],0,40),F+V(0,.082,.012),(-12,0,0),tint=flat('d07a2c')); put(WITCH,plate(star(.040,5,.48),.012,.003),F+V(0,.150,-.150),(-12,180,0),tint=flat('f4d060'))
    # behind the saddle: a cat, upright, ears back, enjoying itself
    N=lin('24222e')*2; ct=join(.03,ell((0,.125,.50),(.088,.105,.105)),ell((0,.215,.455),(.066,.080,.066)),ell((0,.315,.425),(.076,.066,.070)),mirror(chain([(.046,.20,.41),(.050,.10,.375),(.040,.040,.36)],[.030,.024,.026],8)),mirror(ell((.075,.075,.51),(.045,.065,.072)))); ct=join(.010,ct,mirror(cap((.040,.360,.43),(.066,.425,.455),.026,.005)),ell((0,.292,.362),(.030,.022,.020)))
    sk(ct,(-.14,-.01,.30),(.14,.45,.63),.0070,lambda p:mix(np.tile(N,(len(p),1)),lin('5a5464')*2,noise3(p*V(70,24,40),2)**3))
    for s in(-1,1): put(LAMP,ball(.0185,(1,1,.7),16,12),(s*.031,.326,.366),tint=lambda p:mix(np.tile(lin('f0d040')*1.5,(len(p),1)),lin('0a0a08')*2,sm(.0060,.0035,np.abs(p[:,0]))*(p[:,2]<0)))
    put(WITCH,ball(.0075,(1.2,.8,.8),10,8),(0,.300,.341),tint=flat('d88080'))
    # a satchel, and a lantern on its hook
    put(WITCH,block((.055,.15,.19),.035),(.235,.03,.20),(0,0,-8),tint=flat('8a5230')); put(WITCH,block((.022,.09,.20),.02),(.262,.075,.20),(0,0,-12),tint=flat('6e3e24')); put(WITCH,rope([(.23,.10,.14),(.20,.38,.08),(.02,.60,-.02),(-.15,.52,.05)],.011,18),tint=flat('6e3e24'))
    Y=V(0,-.17,-1.60); put(WITCH,rope([(0,.04,-1.58),(0,-.005,-1.615),(0,-.040,-1.60)],.008,10),tint=flat('3c3840')); put(WITCH,hoop(.024,.006,18),Y+V(0,.115,0),(90,0,0),tint=flat('c8923c'))
    put(WITCH,lathe([(0,.10),(.020,.098),(.034,.082),(.078,.062),(.084,.054),(.076,.048),(0,.048)],0,28),Y,tint=flat('c8923c')); put(WITCH,lathe([(0,-.10),(.066,-.10),(.080,-.090),(.078,-.076),(.058,-.070),(0,-.070)],0,28),Y,tint=flat('c8923c'))
    for i in range(4): g=i*TAU/4+.4; put(WITCH,rope([(math.cos(g)*.062,.052,math.sin(g)*.062),(math.cos(g)*.074,-.01,math.sin(g)*.074),(math.cos(g)*.062,-.074,math.sin(g)*.062)],.0062,8),Y,tint=flat('a87430'))
    put(LAMP,lathe([(0,-.072),(.048,-.068),(.060,-.02),(.052,.030),(.030,.050),(0,.052)],14,26),Y,tint=flat('ffb050',1.0)); T.parts[LAMP][-1].tint=np.tile(lin('ffd070')*2,(len(T.parts[LAMP][-1].v),1))
    # what the wind has: cape, hair, scarf and the cat's tail
    def cape(u,v): x=(u-.5)*2; w=.155+.30*v**.8; return V(math.sin(x*1.15)*w*1.05,.655-.20*v+.035*math.sin(x*7+v*3)*v-(1-math.cos(x*1.15))*(.24*(1-v*.55)),.030+1.25*v+.05*math.sin(x*5)*v-.09*(1-abs(x))*(v>.98))
    def capec(u,v): x=(u-.5)*2; edge=max(float(sm(.93,.97,v)),float(sm(.94,.985,abs(x)))); c=lin('8c2f3e')*2*(.80+.25*math.sin(x*7+v*3)); return c*(1-edge)+lin('d8a040')*2*edge
    q,c=sheet2(cape,None,30,26,capec,.016); q=C.put(CLOTH,q,(0,0,0),None,K); q.tint=c
    put(CLOTH,hoop(.125,.034,30,1.3),(0,.655,-.055),(14,0,0),to=C,tint=lambda p:np.where((np.floor(np.arctan2(p[:,0],p[:,2])*3.8)%2>0)[:,None],np.tile(lin('e0a040')*2,(len(p),1)),np.tile(lin('3c7a78')*2,(len(p),1))))
    for s,l in((1,.62),(.5,.80)):
        P=[(.10*s,.64,.03),(.13*s,.66,.20),(.10*s,.60,.42),(.14*s,.64,.10+l)]; put(CLOTH,rope(P,lambda t:.034+.010*t,24),to=C,tint=lambda p:np.where((np.floor(p[:,2]*15)%2>0)[:,None],np.tile(lin('e0a040')*2,(len(p),1)),np.tile(lin('3c7a78')*2,(len(p),1))))
    for i in range(30):
        x=(i-14.5)/14.5; l=.40+.22*rnd2(i); y=.80-.12*abs(x)-.10*(i%3)/2; put(CLOTH,rope([(x*.112,y+.02,-.09+.05*(1-abs(x))),(x*.150,y-.03,.04),(x*(.17+.05*rnd2(i+50)),y-.09-.05*rnd2(i+9),l*.55),(x*(.15+.12*rnd2(i+20)),y-.10+.05*math.sin(i*1.7),l)],lambda t:.034*(1-t)**.75+.004,16),to=C,tint=flat(['d8743a','b8542a','e8924a'][i%3]))
    put(CLOTH,rope([(0,.07,.58),(.02,.05,.78),(-.03,.10,1.02),(.03,.22,1.22),(-.01,.30,1.34)],lambda t:.026+.010*t-.030*max(0,t-.9)*8,26),to=C,tint=flat('24222e'))
    place('climate/passers_by','Witch/WitchBody','witch_body'); place('climate/passers_by','Witch/WitchCloth','witch_cloth')
def rnd2(i): x=math.sin(i*127.1)*43758.5453; return x-math.floor(x)
WHO=[x for x in os.environ.get('WHO','').split(',') if x]
for n in('dragon','witch'):
    if not WHO or n in WHO: globals()[n]()
finish('flyers')
