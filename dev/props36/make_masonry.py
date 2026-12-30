# The stone of balcony and terrace: paving, railings with their piers, and what carries both.
# Walls, tower and arch are in make_tower.py and make_room.py. The bodies one bumps into are in room/balcony.tscn.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from masonry import *
rng=np.random.default_rng(139)
C=V(0,0,-5.9); R=3.1; T_=V(-4.730,0,-7.123); RT=2.15     # middles and radii of both railings; also in room/balcony.tscn and dev/terrace39.py
MOON=(-.30,7.12); MR=.74                                   # the picture in the paving, x and -z
B='room/balcony'
def polar(a,r,y=0.): a=math.radians(a); return V(math.sin(a)*r,y,-math.cos(a)*r)
def bend(p,mid,r,a,y):
    # a stone made along X is laid along an arc; +Z looks outward
    q=p.v; g=math.radians(a)+q[:,0]/r; rr=r+q[:,2]; v=np.stack([mid[0]+np.sin(g)*rr,y+q[:,1],mid[2]-np.cos(g)*rr],1); c,s=np.cos(g),np.sin(g)
    turn=lambda d:np.stack([d[:,0]*c+d[:,2]*s,d[:,1],d[:,0]*s-d[:,2]*c],1); return Piece(v,turn(p.n),p.f[:,::-1],p.wear,unit(turn(np.tile(np.asarray(p.axis,float),(len(q),1))).mean(0)[None])[0],p.kind)
# ---- railings
def moulded(top,base=False):
    # section of the handrail: a round back, a groove, a narrower foot; or of the course below, the other way around
    s=boxy(.215,.125,44,5.) if not base else boxy(.200,.130,40,5.); x,y=s.T; h=.0625
    if not base: k=1-.17*sm(-.012,-.040,y)-.05*np.exp(-((y+.008)/.006)**2); y=y+.006*(1-(x/.1075)**2)*(y>0)
    else: k=1-.16*sm(.015,.045,y)-.05*np.exp(-((y-.012)/.006)**2)
    return np.stack([x*k,y],1)
def rail(T,mid,r,a0,a1,top,big,moss):
    L=math.radians(a1-a0)*r; n=max(1,round(L/big)); d=(a1-a0)/n
    for base in(False,True):
        for i in range(n):
            b0,b1=a0+i*d,a0+(i+1)*d; e=math.degrees(.0045/r); seed=i*7+int(r*10)+50*base; S=moulded(top,base); y=.055 if base else top-.0625; j=V(rng.uniform(-.003,.003),rng.uniform(-.002,.002)); m=max(8,int(L/n/.045)); ts=[0,.004,.012,.024]+[.024+.952*k/m for k in range(1,m)]+[.976,.988,.996,1]
            def sec(t,ts=ts,S=S,seed=seed,j=j):
                q=ts[int(round(t*(len(ts)-1)))]; e=min(q,1-q)*L/n; w=1-.13*(1-min(e/.016,1))**2; o=noise3(np.column_stack([S*16,np.full(len(S),q*L/n*11+seed)]),3)-.5; edge=sm(.045,.075,np.abs(S[:,0]))*sm(.02,.05,np.abs(S[:,1])); return S*w*(1+.035*o-.10*edge*sm(.1,.35,o))[:,None]+j
            T.add('stone',sweep([mid+polar(b0+e+(b1-b0-2*e)*q,r,y) for q in ts],sec,0,(0,1,0)),rock(seed,1.05 if not base else .90,moss))
    k=max(2,round(L/.255)); h=top-.180
    for i in range(k):
        a=a0+(i+.5)*(a1-a0)/k; s=rng.uniform(.97,1.04); q=mid+polar(a,r); tw=rot(0,-a+rng.uniform(-2.5,2.5),0); seed=i*3+int(r*31); c=rock(seed,rng.uniform(.92,1.06),.0)
        y0=.112; y1=top-.118; H=y1-y0
        T.add('stone',at(hewn((.128,.050,.128),seed,6,.40,.5),q+V(0,y0+.020,0),tw),c); T.add('stone',at(hewn((.120,.040,.120),seed+1,6,.40,.5),q+V(0,y1-.014,0),tw),c)
        # a vase on two rings, with a slim neck and leaves cut around its belly
        P=[(.0,.0),(.052,.0),(.060,.012),(.052,.026),(.040,.034),(.044,.044),(.036,.060),(.046,H*.19),(.066*s,H*.31),(.0685*s,H*.38),(.060*s,H*.50),(.045,H*.66),(.035,H*.78),(.0335,H*.83),(.045,H*.862),(.0435,H*.880),(.036,H*.900),(.046,H*.945),(.055,H*.975),(.052,H),(0,H)]
        def leaves(p,g,H=H,s=s):
            y=p[0,1]; e=sm(H*.10,H*.20,y)*sm(H*.52,H*.40,y); w=np.abs(np.cos(g*4)); m=1-e*(.085*(1-w)**2.2)+e*.02; return p*np.stack([m,1+0*g,m],1)
        T.add('stone',at(lathe(P,64,32,leaves),q+V(0,y0+.040,0),(rng.uniform(-.6,.6),rng.uniform(0,360),rng.uniform(-.6,.6)),(1,(H-.052)/H,1)),c)
def sign(T,o,face,kind,seed,s=.082):
    # a round field cut into a stone, with a moon or a star left standing in it
    E=np.array(circle(s,44)); L=np.array(crescent(s*.62,40) if kind=='moon' else star(s*.70,8,.52)); L=soften(np.array(dense(L,.006)),2); L=L-((L.max(0)+L.min(0))/2 if kind=='moon' else 0)
    def top(v,d,l): rim=.0060*np.sqrt(np.maximum(1-(np.clip(d/.0065,0,1)*2-1)**2,0))*(d<.0065); return rim-.0035*sm(.0065,.012,d)+.0095*np.sqrt(np.maximum(1-(1-np.clip(l/.010,0,1))**2,0))
    q=tile(E,top,.010,(.0012,.0032,.0052,.0065,.009,.012),[L],(.0025,.005,.009),.004,seed); c=rock(seed,1.,0,3); T.add('stone',at(q,o,aim(face)),lambda p:c(p)*(.62+.55*sm(-.002,.006,q.l)+.40*(q.d<.0065))[:,None])
def pier(T,o,a,h,ball_=False,kind='moon',seed=0,moss=.5):
    w=.25; W=rot(0,-a,0); y=.10; n=3
    T.add('stone',at(hewn((.315,.125,.315),seed,10,.34,.7),o+V(0,.052,0),W),rock(seed,.92,moss*.6)); ys=[.112,.405,.700,h-.095]
    for i,(b,t) in enumerate(zip(ys,ys[1:])): T.add('stone',at(hewn((w-.006*(i%2),t-b-.006,w-.006*((i+1)%2)),seed+i+1,11,.24,.6),o+V(0,(b+t)/2,0),W),rock(seed+i+1,1.))
    T.add('stone',at(hewn((.275,.035,.275),seed+7,9,.45,.4),o+V(0,h-.082,0),W),rock(seed+5,.95)); T.add('stone',at(hewn((.318,.075,.318),seed+8,11,.42,.6),o+V(0,h-.032,0),W),rock(seed+6,1.08,moss))
    sign(T,o+V(0,.552,0)-polar(a,1)*(w/2-.0035),-polar(a,1),kind,seed+9)
    if ball_: T.add('stone',at(lathe([(0,0),(.075,0),(.083,.010),(.075,.024),(.052,.032),(.046,.044),(.060,.056),(.085,.080),(.096,.115),(.090,.150),(.066,.182),(.030,.197),(0,.199)],60,40),o+V(0,h+.004,0)),rock(seed+7,1.08,moss))
def railings():
    M=Shape('balcony_rail',group='rail'); g=math.degrees(.140/R)
    for a0,a1,big in((-101,-95.7,.5),(-57.71+g,57.71-g,.80),(57.71+g,97.4-g,.72),(97.4+g-.4,101,.5)): 
        if a1-a0>2.2: rail(M,C,R,a0,a1,1.06,big,.15)
    pier(M,C+polar(-93.2,R),-93.2,1.06,True,'star',11,.5); pier(M,C+polar(-57.71,R),-57.71,1.055,False,'moon',31,.2); pier(M,C+polar(57.71,R),57.71,1.055,False,'moon',51,.2); pier(M,C+polar(97.4,R),97.4,1.055,False,'star',71,.2)
    S=Shape('terrace_rail',group='rail'); e=math.degrees(math.atan2((C-T_)[0],-(C-T_)[2])); rail(S,T_,RT,e+29.5,e+330.5,.80,.80,.55)
    place(B,'Railing','balcony_rail'); place(B,'TerraceRailing','terrace_rail')
# ---- paving
def mortar(T,mid,f,r,seed):
    # what is between the stones: dark, sandy, and here and there green
    def g(u,v): a=u*TAU; q=r*math.sqrt(v); return V(mid[0]+math.sin(a)*q,0,mid[2]-math.cos(a)*q)
    p=sheet(150,60,g,(0,1,0)); k=f(np.stack([p.v[:,0],-p.v[:,2]],1)); p.f=p.f[(k[p.f]<.03).all(1)]; m=noise3(p.v*2.6+seed,21); p.v[:,1]=-.0135+.007*sm(.52,.75,m)*noise3(p.v*60,6); use=np.unique(p.f)
    T.add('stone',p,lambda q:mix(mix(flatc(q,'4b4550'),flatc(q,'6a6168'),noise3(q*30,2)),mix(flatc(q,MOSS[0]),flatc(q,MOSS[1]),noise3(q*70,3)),.85*sm(.50,.68,m)))
wall_=lambda q:6.095-np.hypot(q[:,0],q[:,1])                 # below 0 outside the tower
ring_=lambda c,r:(lambda q:np.hypot(q[:,0]-c[0],q[:,1]-c[1])-r)
def all_(*F): return lambda q:np.max([f(q) for f in F],0)
def pave(T,P,cuts,seed,k=1.,moss=.25,y=0.,lines=(),step=.055):
    for f in cuts:
        P=trim(P,f) if P is not None else None
    if P is None: return
    P=paver(P,.013,seed)
    if P is None or depth(P,P+inner(P)*.018).max()<.012: return
    r=np.random.default_rng(seed); tilt=r.uniform(-.0012,.0012,2)/.3; c=P.mean(0); f=worn(r.uniform(.009,.013),.0026,seed); q=lay(tile(P,lambda v,d,l:np.minimum(f(v,d,l)+(v-c)@tilt,.0010),step,seed=seed),y-.0012+r.uniform(-.0012,.0008)); col_=rock(seed,k,0)
    def look(p):
        c=col_(p)*(1-.30*np.exp(-(q.d/.007)**2))[:,None]*(1+.10*np.exp(-((q.d-.017)/.008)**2))[:,None]
        m=moss*sm(.050,.0,q.d+.05*(1-noise3(p*13,31)))*sm(.44,.60,noise3(p*2.6,21)); return mix(c,mix(flatc(p,MOSS[0]),flatc(p,MOSS[1]),noise3(p*60,23)),np.clip(m*1.6,0,.85))
    T.add('stone',q,look)
def picture(T):
    # the moon among a few stars, set into the paving flush with it: pale stone in blue slate, a ring of light ones around
    n=20
    for i in range(n): pave(T,np.array([(MOON[0]+math.sin(g)*r,MOON[1]+math.cos(g)*r) for r,gs in((MR,np.radians(np.linspace(i*360/n,(i+1)*360/n,9))),(MR-.125,np.radians(np.linspace((i+1)*360/n,i*360/n,9)))) for g in gs]),(),700+i,1.16 if i%2 else 1.0,.10)
    r=MR-.125; o=np.array(MOON); L=[turned_(soften(np.array(dense(crescent(.345,70,.83,.40),.02)),2),28,(-.075,-.035))]
    for x,y,s,k,a in((.265,.215,.098,8,8),(.335,-.085,.060,5,20),(.150,-.030,.044,5,50),(.055,.395,.052,5,0),(.215,-.330,.072,8,30),(-.375,.340,.040,5,10)): L.append(turned_(soften(np.array(dense(star(s,k,.50),.008)),1),a,(x,y)))
    P=paver(np.array(circle(r,90)),.013,3); f=worn(.011,.0016,3)
    def top(v,d,l): return f(v,d,l)-.0030*np.exp(-(l/.0034)**2)
    q=tile(P,top,.022,(.002,.005,.009,.015,.024),L,(.0022,.0045,.009),.03,5); xy=q.v[:,:2].copy(); l=q.l; d=q.d; p3=np.column_stack([xy,0*l])
    craters=sum(sm(1.,.75,np.hypot(xy[:,0]-x,xy[:,1]-y)/s)*.5-sm(.30,.0,np.abs(np.hypot(xy[:,0]-x,xy[:,1]-y)/s-1.))*.30 for x,y,s in((-.335,-.10,.036),(-.30,.10,.024),(-.255,-.235,.028),(-.345,.02,.015),(-.16,-.315,.020),(-.20,.215,.016)))
    slate=lambda p:mix(flatc(p,'4b4b60'),flatc(p,'6c6c84'),sm(.2,.8,noise3(p3*5,2)))*(.84+.32*noise3(p3*V(16,40,1),4))[:,None]; pale=lambda p:mix(flatc(p,'a89f9c'),flatc(p,'cfc5b6'),sm(.2,.8,noise3(p3*6,6)))*(.88+.24*noise3(p3*34,7))[:,None]*(1-.42*np.clip(craters,-.4,1))[:,None]
    q.v[:,:2]+=o; q=lay(q,-.0015); T.add('stone',q,lambda p:mix(slate(p),pale(p),sm(-.0008,.0008,l))*(1-.50*np.exp(-(l/.0030)**2))[:,None]*(1-.35*np.exp(-(d/.007)**2))[:,None])
def floors():
    c=(C[0],-C[2]); F=Shape('balcony_floor',group='floor'); F.reach=.03; out=ring_(c,3.235);
    away=lambda q:MR-np.hypot(q[:,0]-MOON[0],q[:,1]-MOON[1]); mortar(F,C,all_(ring_(c,3.25),lambda q:5.57-q[:,1]),3.25,0)
    # the step in the doorway, then rings that open out from it
    for i,(x0,x1) in enumerate(((-1.22,-.42),(-.42,.40),(.40,1.22))): pave(F,np.array([(x0,5.598),(x1,5.598),(x1,6.150),(x0,6.150)]),(),600+i,1.12,.0)
    s=0
    for r0,r1,n in((.0,.56,3),(.56,1.06,7),(1.06,1.60,11),(1.60,2.14,15),(2.14,2.69,19),(2.69,3.235,24)):
        off=rng.uniform(0,1); span=208; w=span/n
        for i in range(-1,n+1): a0,a1=-104+(i+off)*w,-104+(i+1+off)*w; s+=1; pave(F,arc_(C,max(r0,.02),r1,a0,a1),(lambda q:np.maximum(wall_(q),np.where(np.abs(q[:,0])<1.23,6.150-q[:,1],-9)),out,away),s,1.,.35 if r1>2.2 else .12)
    picture(F); place(B,'BalconyFloorStones','balcony_floor')
    G=Shape('terrace_floor',group='floor'); G.reach=.03; t=(T_[0],-T_[2]); near=lambda q:3.243-np.hypot(q[:,0]-c[0],q[:,1]-c[1]); mortar(G,T_,all_(ring_(t,2.30),near),2.30,9)
    for r0,r1,n in((.0,.42,3),(.42,.86,8),(.86,1.30,13),(1.30,1.79,17),(1.79,2.285,22)):
        off=rng.uniform(0,40); w=360/n
        for i in range(n): s+=1; pave(G,arc_(T_,max(r0,.02),r1,off+i*w,off+(i+1)*w),(near,wall_,ring_(t,2.285)),s,1.,.75)
    place(B,'TerraceFloor','terrace_floor')
# ---- what carries them
def rings(T,mid,rows_,skip,moss):
    s=0
    for r,y,h,n,cut_ in rows_:
        for i in range(n):
            a=(i+(.5 if s%2 else 0))*360/n; q=mid+polar(a,r-.18)
            if skip(q): continue
            seed=i*3+s*41; w=TAU*(r-.18)/n
            if cut_ and i%2: T.add('stone',bend(hewn((w-.012,h*.60,.30),seed,6,.45,.6),mid,r-.21,a,y+h*.19),rock(seed,.86,moss*.5)); continue
            T.add('stone',bend(hewn((w-.010,h,.36),seed,7,.40 if not cut_ else .62,.8),mid,r-.18,a,y),rock(seed,1.,moss))
        s+=1
def undersides():
    U=Shape('balcony_under',group='under'); rings(U,C,((3.44,-.165,.25,40,0),(3.16,-.46,.33,44,1),(2.72,-.80,.34,28,0),(2.24,-1.15,.36,22,0),(1.70,-1.52,.38,16,0),(1.12,-1.90,.38,10,0),(.62,-2.24,.32,6,0)),lambda q:math.hypot(q[0],q[2])<5.98 or math.hypot(*(q-T_)[[0,2]])<2.05,.55)
    U.add('stone_dark',at(lathe([(0,-2.34),(.40,-2.30),(1.0,-1.98),(1.55,-1.60),(2.08,-1.24),(2.50,-.88),(2.80,-.54),(3.0,-.26),(3.2,-.12),(0,-.12)],0,40),C),'554d5c')
    U.add('stone',at(lathe([(.42,.0),(.46,-.06),(.36,-.16),(.30,-.22),(.36,-.32),(.26,-.48),(.09,-.60),(0,-.62)][::-1],44,36),C+V(0,-2.36,-.30)),rock(5,1.08,.4))
    W=Shape('terrace_under',group='under'); rings(W,T_,((2.32,-.165,.25,30,0),(2.06,-.44,.31,32,1),(1.64,-.76,.34,18,0),(1.14,-1.10,.36,12,0),(.64,-1.42,.32,7,0)),lambda q:False,.7)
    W.add('stone_dark',at(lathe([(0,-1.56),(.5,-1.55),(1.0,-1.24),(1.45,-.9),(1.78,-.58),(1.95,-.28),(2.1,-.10),(0,-.10)],0,36),T_),'554d5c')
    place(B,'BalconyUnder','balcony_under'); place(B,'TerraceUnder','terrace_under')
run('masonry',railings,floors,undersides)
