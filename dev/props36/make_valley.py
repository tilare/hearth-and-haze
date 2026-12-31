# The valley: village, farms, mill, ruin, bridge, balloon, birds, and the land behind the tower.
# Meters, heights above the valley floor. What is far away is still made of boards and stones: there is a telescope.
# Where everything stands is in plan.py, how houses are built in houses.py.
import sys,os,re; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from houses import *
from round import pieces
import terrain as G
WHO=[x for x in os.environ.get('WHO','').split(',') if x]
def drape(T,but=()):
    # everything was built on level ground at 0 and now goes down onto the land; `but` stays at its height
    for ps in T.parts.values():
        for q in ps:
            if id(q) in but: continue
            x,z=q.v[:,0],q.v[:,2]; gx,gz=G.slope(x,z); q.v=q.v+np.stack([0*x,G.height(x,z),0*x],1); q.n=unit(np.stack([q.n[:,0]-gx*q.n[:,1],q.n[:,1],q.n[:,2]-gz*q.n[:,1]],1))
def ids(T): return {id(q) for ps in T.parts.values() for q in ps}
def clear_of(x,z,more=2.): return G.road(np.array([x]),np.array([z]))[0]>more+1.5 and G.shore(np.array([x]),np.array([z]))[0]>more and not G.in_field(np.array([x]),np.array([z]),1.)[0]
dye=hue; rnd_=rnd
def gy(x,z,o=(0.,0.)): return float(G.height(np.array([x+o[0]],float),np.array([z+o[1]],float))[0])
def fence(T,P,seed=0,mat='wood_light'):
    rng=dice(abs(seed)); P=np.array(P,float); 
    for a,b in zip(P[:-1],P[1:]):
        L=np.linalg.norm(b-a); n=max(2,int(L/2.2)); 
        for i in range(n): c=a+(b-a)*i/n; T.put(mat,rope([c,c+V(rng.uniform(-.05,.05),1.15+rng.uniform(-.1,.1),rng.uniform(-.05,.05))],lambda t:.10-.02*t),tint=rng.uniform(.75,1.1))
        for y in(.45,.88): T.put(mat,rope([a+(b-a)*t+V(0,y+.05*math.sin(t*9+y*7),0) for t in np.linspace(0,1,max(3,n))],.06),tint=.9)
def village():
    T=Hero('village_houses',(-45,-55,-190)); T.reach=.9; O=VILLAGE[:2]; Y=lambda x,z:gy(x,z,O)-VILLAGE[2]
    for i,(x,z,a,w,d,fl,rf,look,by) in enumerate(HOUSES):
        house(T,(x,Y(x,z),z),a,w,d,fl,rf,look,i+1)
        q=lambda u,v,yaw=0:(lambda c:At(T,(c[0],Y(*c),c[1]),a+yaw))(spot((x,z),a,u,v)); s=1 if i%2 else -1
        if by=='bench': bench(q(w*.24,d/2+.75),0,0,0,1.7,0,True); barrel(q(-w/2-.1,d/2+.6),0,0,0,.9,i)
        elif by=='barrel': [barrel(q(s*(w/2+.65),t),0,0,0,k,i) for t,k in((.6,1.),(1.5,.85))]; crate(q(s*(w/2+.75),-.5),0,0,0,(.8,.5,.6),i,('amber','c98a3a',.09))
        elif by=='garden': garden(T,None,(x,z),a,s*(w/2+2.9),-.2,4.6,5.0,i,Y)
        elif by=='logs': logs(q(s*(w/2+.75),-.3,90),0,0,0,2.6,5,0,i); bench(q(w*.24,d/2+.75),0,0,0,1.6)
        elif by=='hives': hives(q(s*(w/2+1.6),.4),0,0,0,i); garden(T,None,(x,z),a,-s*(w/2+2.7),0,4.2,4.4,i,Y)
        elif by=='wash': b=spot((x,z),a,s*(w/2+.9),-2.6); c=spot((x,z),a,s*(w/2+1.3),3.2); washing(T,b,c,i,Y)
        if i in(3,9,16): b=spot((x,z),a,-s*(w/2+1.0),-2.4); c=spot((x,z),a,-s*(w/2+1.4),2.8); washing(T,b,c,i+40,Y)
    square(T,Y); tavern(T,Y); bakery(T,Y); smithy(T,Y); church(T,Y)
    v='Landscape/Village/House'; place('room/environment',v,'village_houses',[],at=(0,0,0))
def square(T,Y):
    # cobbles in rings around the well, stalls, lamps, lights on a cord, and a bench around the linden
    g=dice(3); cx,cz,R=SQUARE; w=.62; L=[]
    for k in range(1,int(R/w)+1):
        r=k*w; n=max(5,round(TAU*r/.74)); C=[]
        for i in range(n):
            a=(i+.5*(k%2))/n*TAU; x,z=cx+math.sin(a)*r,cz+math.cos(a)*r; gone=r>R-1.4 and g.uniform()<(r-R+1.4)/2.2
            if not gone and math.hypot(x-LINDEN[0],z-LINDEN[1])>1.5 and math.hypot(x-WELL[0],z-WELL[1])>1.1: C.append(((a-math.pi/n)*r,(a+math.pi/n)*r,r-w/2,r+w/2))
        def f(A,B,r=r): X,Z=cx+np.sin(A/r)*B,cz+np.cos(A/r)*B; return np.stack([X,(G.height((X+O_[0]).ravel(),(Z+O_[1]).ravel())).reshape(X.shape)-VILLAGE[2]+.03,Z],-1)
        if C: p=quilt(f,C,(0,1,0),.06,.05,k); T.put('stone',p,tint=dress(p,'stone',('b3a48c','a3957f','c2b296','988c80','cdbd9e'),k,.10))
    x,z=WELL; q=At(T,(x,Y(x,z),z),12)
    for r in range(3):
        for i in range(11): a=(i+.5*(r%2))/11*TAU; q('stone',stone((.56,.31,.34),i+r*20,3,.5),(math.sin(a)*.92,.15+r*.30,math.cos(a)*.92),(0,math.degrees(a),0),tint=hue('stone',PALE[(i+r)%5],.9+.2*rnd(i)))
    q('stone_light',hoop(.95,.16,28,.55,6),(0,.95,0)); q('orb_sea' if 'orb_sea' in MAT else 'slate',lathe([(0,.55),(.80,.55)],0,18)); [beam(q,(.17,2.5,.17),(s*.98,1.25,0),seed=4) for s in(-1,1)]; gable(q,0,2.5,1.7,2.4,3.35,3,5,.25,.25,.04,0,.3); q('wood',rope([(-1.0,1.95,0),(1.0,1.95,0)],.10)); q('rope',rope([(.1,1.95,.1),(.1,1.35,.1)],.022)); q('wood',lathe([(0,0),(.15,0),(.19,.32),(.16,.32),(.13,.06),(0,.06)],0,10),(.1,1.02,.1)); q('iron',rope([(1.1,1.95,0),(1.28,1.95,0),(1.28,1.6,0),(1.42,1.6,0)],.03))
    for i,(x,z,a,k) in enumerate(STALLS): stall(At(T,(x,Y(x,z),z),a),k,i)
    x,z=LINDEN; q=At(T,(x,Y(x,z),z))
    for i in range(6): a=i*60; e=q.sub((0,0,0),a); beam(e,(1.62,.10,.42),(0,.48,1.18),h='94704e',seed=i); beam(e,(.13,.46,.34),(.62,.23,1.18),h='7a5a40',seed=i+3)
    for i,(x,z) in enumerate(LAMPS): lamppost(T_at(T),x,Y(x,z),z,i)
    # a cord of small lights from lamp to lamp
    for a,b in(((-10.4,2.2),(-3.4,-9.0)),((-3.4,-9.0),(7.4,-6.6))):
        A,B=V(a[0],Y(*a)+2.75,a[1]),V(b[0],Y(*b)+2.75,b[1]); at=lambda t:A+(B-A)*t-V(0,.75*math.sin(t*math.pi),0); T.put('rope',rope([at(t) for t in np.linspace(0,1,16)],.02)); n=int(np.linalg.norm(B-A)/1.15)
        for i in range(1,n): p=ball(.10,(1,1.2,1),7,5); p.extra=.80; T.put('village_window',p,at(i/n)-V(0,.14,0))
    cart(At(T,(8.6,Y(8.6,5.8),5.8),-120),0,0,0,'barrels',0,3); cart(At(T,(-10.5,Y(-10.5,19.8),19.8),80),0,0,0,'hay',0,8)
O_=VILLAGE[:2]
def T_at(T): return At(T,(0,0,0))
def stall(q,k,seed):
    # a counter under a striped cloth. k: vegetables, cloth, pots, cheese and fruit
    w,d=2.9,1.7; c=[('b5533f','e2d6bc'),('5b7690','e2d6bc'),('c0913f','e2d6bc'),('6f8a5e','e2d6bc')][k]
    for sx in(-1,1):
        for sz,h in((-1,2.75),(1,2.2)): q('wood',rope([(sx*w/2,0,sz*d/2),(sx*w/2,h,sz*d/2)],.055),tint=hue('wood','86633f'))
    f=lambda u,v:V((u-.5)*(w+.35),2.83-.60*v-.10*math.sin(v*math.pi)-.05*math.sin(u*math.pi)*math.sin(v*math.pi)-(0 if v<.999 else 0),-d/2-.15+(d+.55)*v)
    n=9
    for i in range(n):
        q('cream',sheet(2,7,lambda u,v,i=i:f((i+u)/n,v),(0,1,0),True),tint=hue('cream',c[i%2])); q('cream',sheet(4,2,lambda u,v,i=i:f((i+u)/n,1.)+V(0,-.30*v*(1-.45*(2*u-1)**2),.02+.04*v),(0,0,1),True),tint=hue('cream',c[i%2],.95))
    beam(q,(w-.1,.10,.95),(0,.92,.15),h='9a7652',seed=seed); [beam(q,(w-.15,.17,.05),(0,.20+.22*j,.60),h='86633f',seed=seed+j) for j in range(4)]; [beam(q,(.05,.8,.85),(s*(w/2-.1),.45,.15),h='86633f',seed=seed) for s in(-1,1)]
    if k==0: crate(q,-.95,.97,.15,(.75,.28,.7),1,('red_cap','b0402f',.09)); crate(q,-.1,.97,.15,(.75,.28,.7),2,('field_green','8fae5c',.12)); crate(q,.8,.97,.15,(.8,.28,.7),3,('amber','d09040',.10)); [q('clay',ball(.27,(1,.72,1),12,7,lambda v:v*(1-.12*np.abs(np.cos(np.arctan2(v[:,0],v[:,2])*4)))[:,None]),(-1.1+i*.55,.2,1.05+.2*(i%2)),tint=hue('clay','c8762f')) for i in range(4)]
    elif k==1: [q('cream',lathe([(0,-.42),(.12,-.42),(.13,-.38),(.13,.38),(.12,.42),(0,.42)],0,10),(-1.05+.42*i,1.10+(.2 if i%2 else 0),.1),(90,0,0),tint=hue('cream',CLOTH[(i+1)%6])) for i in range(6)]; q('cream',sheet(6,6,lambda u,v:V(.2+u*.9,.99-.75*max(v-.35,0),.35+.33*min(v/.35,1)+.02*math.sin(u*12)*v),(0,1,.5),True),tint=hue('cream','8b5a72'))
    elif k==2: [q('clay',lathe([(0,0),(.11,0),(.19*a,.14),(.17*a,.28),(.09,.36),(.12,.42),(.09,.41),(0,.3)],14,12),(-1.1+.40*i,.97,.05+.22*(i%2)),tint=hue('clay',h)) for i,(a,h) in enumerate(((1,'a8623f'),(.8,'7f8fa0'),(1.1,'b88a5a'),(.7,'5f7a70'),(1,'8f4f45'),(.9,'c6a878')))]; [q('clay',lathe([(0,0),(.20,0),(.33,.25),(.28,.55),(.17,.68),(.21,.75),(0,.7)],14,12),(-.9+.8*i,0,1.05),tint=hue('clay',('a8623f','9c7a58','7f8fa0')[i])) for i in range(3)]
    else: [q('amber',lathe([(0,0),(.22,0),(.24,.05),(.24,.13),(.22,.17),(0,.17)],0,16),(-1.0+.5*(i%3)+.05*(i//3),.97+.18*(i//3),.1),tint=hue('amber',('d8a94c','e0bf74','b9803a')[i%3])) for i in range(5)]; crate(q,.85,.97,.15,(.8,.28,.7),6,('lavender','6b4a7a',.07))
    lantern(q,(0,2.02,.7),.11)
def tavern(T,Y):
    # the largest house: stone below, beams above, a hipped roof with dormers, a sign with a tankard, tables outside
    x,z,a,w,d=TAVERN; y0=Y(x,z); q=At(T,(x,y0,z),a); look=0; y=.5; y1=3.35; eave,top=ridge_of(w,d,2,2.85,2.5); eave=y1+2.5; plinth(q,w,d,70)
    q('stone_dark',slab((w-.12,2.85,d-.12)),(0,y+1.42,0)); X=(-3.6,-1.9,1.9,3.6)
    for r,L,o,hl in((0,w,d/2-.03,[(-.95,.95,-.1,2.6)]+[(u-.62,u+.62,.85,2.25) for u in X]),(180,w,d/2-.03,[(u-.6,u+.6,.85,2.2) for u in(-3,3)]),(90,d,w/2-.03,[(-.6,.6,.85,2.2)]),(270,d,w/2-.03,[(-.6,.6,.85,2.2)])): stonewall(q.sub(rot(0,r,0)@V(0,y,o),r),L,2.85,.66,.38,71+r,hl,PALE,.15)
    F=q.sub((0,0,d/2+.03)); door(F,0,y,1.5,2.4,'8b4a3f',BEAM[0],7,False); [window(F,u,y+1.55,.92,1.1,.93+.02*i,None,1+i%3,BEAM[0],i) for i,u in enumerate(X)]; lantern(F,(-1.25,y+2.25,.35),.15,True); lantern(F,(1.25,y+2.25,.35),.15,True)
    for r,o in((90,w/2+.03),(270,w/2+.03)): window(q.sub(rot(0,r,0)@V(0,0,o),r),0,y+1.5,.9,1.05,.9,None,0,BEAM[0],r)
    [window(q.sub((0,0,-d/2-.03),180),u,y+1.5,.9,1.05,.9,None,0,BEAM[0],3) for u in(-3,3)]
    W,D2=w+.4,d+.8; plaster(q,(W-.04,2.5,D2-.04),(0,y1+1.25,0),PLASTER[0],5)
    for s in(-1,1): [beam(q,(.20,.24,.7),(-w/2+w*(i+.5)/12,y1-.10,s*(d/2+.12)),h=BEAM[0],seed=i) for i in range(12)]
    U=(-4.0,-2.4,-.8,.8,2.4,4.0); up=q.sub((0,0,D2/2)); facade(up,W,y1,eave,[(u,.55) for u in U],0,3); [window(up.sub((0,0,.03)),u,y1+1.3,.78,1.0,.12+.13*i,PAINT[1] if i%2 else None,1+i%3 if i%2==0 else 0,BEAM[0],i) for i,u in enumerate(U)]
    facade(q.sub((0,0,-D2/2),180),W,y1,eave,[(-2.5,.5),(2.5,.5)],0,4); [window(q.sub((0,0,-D2/2-.03),180),u,y1+1.3,.78,.95,.4,None,0,BEAM[0],2) for u in(-2.5,2.5)]
    for r,o in((90,W/2),(270,W/2)): e=q.sub(rot(0,r,0)@V(0,0,o),r); facade(e,D2,y1,eave,[(-1.6,.5),(1.6,.5)],0,6); [window(e.sub((0,0,.03)),u,y1+1.3,.78,.95,.3+.1*u,None,0,BEAM[0],6) for u in(-1.6,1.6)]; gablewall(q.sub(rot(0,r,0)@V(0,eave-.05,o-.02),r),D2,(top-eave)*.93,0,r,.5)
    gable(q,0,W,D2,eave,top+.35,0,9,.55,.35,.16,1.7); [dormer(q,u,eave,top,D2,0,0,8+int(u),.35+.05*u,1.9) for u in(-2.9,2.9)]
    chimney(q,w*.30,eave+.3,top+1.2,-d*.10,1.0,11); chimney(q,-w*.30,eave+.3,top+1.1,-d*.12,.85,12)
    # the sign
    e=q.sub((w/2-.35,0,d/2+.45)); e('iron',rope([(0,4.0,-.3),(0,4.25,.2),(0,4.2,1.25)],.045)); e('iron',rope([(0,3.5,-.3),(0,3.9,.35),(0,4.2,.8)],.03)); e('wood',plate(disc(.52,20),.09,.02),(-.045,3.55,.85),(0,90,0),tint=hue('wood','5b3f52')); 
    for s,t in((-1,-90),(1,90)): b=e.sub((s*.08+(.0 if s>0 else 0),3.55,.85),t); b('amber',plate([(-.17,-.24),(.13,-.24),(.15,.16),(-.19,.16)],.03,.006)); b('cream',ball(.20,(1,.45,.2),10,6),(-.02,.19,.02)); b('amber',rope([(.13,.08,.02),(.28,.05,.02),(.27,-.13,.02),(.12,-.15,.02)],.025))
    for i,(u,v,t) in enumerate(((-3.4,2.6,6),(3.5,2.7,-8))): c=spot((0,0),0,u,d/2+v-.2); table(q,c[0],c[1],t,1.9); q('clay',lathe([(0,0),(.09,0),(.10,.2),(.08,.2),(.07,.04),(0,.04)],0,10),(c[0]+.3,.88,c[1])); q('clay',lathe([(0,0),(.09,0),(.10,.2),(.08,.2),(.07,.04),(0,.04)],0,10),(c[0]-.4,.88,c[1]+.2))
    [barrel(q,w/2+.75,.0+(.92 if i==3 else 0),-1.2+.85*(i%3)+(.42 if i==3 else 0),1.,i) for i in range(4)]; [barrel(q,-w/2+.5+.8*i,0,d/2+.75,.9,i+5) for i in range(1)]
def bakery(T,Y):
    # a shop window with loaves under an awning, and a big round oven at the side, whose chimney smokes first in the morning
    x,z,a,w,d=BAKERY; house(T,(x,Y(x,z),z),a,w,d,1,0,3,4,1.,1.2); q=At(T,(x,Y(x,z),z),a); F=q.sub((0,0,d/2+.05)); u=w*.22; n=8
    f=lambda s,v:V(u-1.55+3.1*s,3.0-.62*v-.06*math.sin(v*math.pi),1.25*v+.05)
    for i in range(n): F('cream',sheet(2,5,lambda s,v,i=i:f((i+s)/n,v),(0,1,0),True),tint=hue('cream',('c98a4a','e4d8be')[i%2])); F('cream',sheet(4,2,lambda s,v,i=i:f((i+s)/n,1.)+V(0,-.26*v*(1-.45*(2*s-1)**2),.03*v),(0,0,1),True),tint=hue('cream',('c98a4a','e4d8be')[i%2]))
    for s in(-1,1): F('wood',rope([(u+s*1.45,1.95,.02),(u+s*1.45,2.36,1.2)],.035))
    beam(F,(2.9,.10,.75),(u,.98,.62),h='94704e',seed=2); [beam(F,(.10,.95,.10),(u+s*1.3,.48,.9),h='86633f',seed=3) for s in(-1,1)]; g=dice(4)
    for i in range(13): F('clay',ball(.17,(1.45,.75,.85) if i%3 else (1,.8,1),9,6),(u-1.2+.2*i,1.13,.45+.3*(i%2)),(0,g.uniform(-40,40),0),tint=hue('clay',('c48a4c','b57a3e','d09c60')[i%3]))
    e=F.sub((w/2-.3,0,.1)); e('iron',rope([(0,3.15,-.1),(0,3.2,.95)],.035)); k=lambda t:V(0,2.62+.30*math.sin(t),.55+.34*math.cos(t)); e('clay',rope([(0,2.40,.50),(0,2.55,.85),(0,2.85,.80),(0,2.82,.55),(0,2.62,.52),(0,2.82,.50),(0,2.85,.24),(0,2.55,.22),(0,2.40,.56)],.055,40),tint=hue('clay','b0713a')); [e('iron',rope([(0,2.9,s),(0,3.2,s)],.012)) for s in(.3,.75)]
    # the oven outside, a dome of clay with a stone mouth
    o=q.sub((-w/2-1.05,0,-.4),-90); o('stone',lathe([(1.55,-1.0),(1.55,.75),(1.45,.85),(0,.85)],0,20),tint=lambda p:hue('stone','9a8f86')*(.8+.4*noise3(p*2.6,2))[:,None]); o('cream',ball(1.32,(1,.92,1),20,11),(0,.80,0),tint=lambda p:hue('cream','c39a74')*(.82+.34*noise3(p*2.2,4))[:,None]); p=plate([(-.36,0),(.36,0)]+[(.36*math.cos(t),.25+.36*math.sin(t)) for t in np.linspace(0,math.pi,11)],.1,.01); p.extra=.85; o('village_window',p,(0,.95,1.22)); 
    for i in range(9): t=i/8*math.pi; o('stone_light',stone((.24,.26,.34),i,3,.4),(math.cos(t)*.50,1.20+math.sin(t)*.50,1.22),(0,0,math.degrees(t)))
    logs(q,-w/2-.8,2.2,0,1.6,3,0,4); sacks(q,w/2+.5,1.2,2,3)
    [bench(q,w*.1,d/2+2.6,0,1.7)]
def smithy(T,Y):
    # stone walls, and in front an open roof on posts over forge, anvil and trough
    x,z,a,w,d=SMITHY; q=At(T,(x,Y(x,z),z),a); D1=d-2.6; back=q.sub((0,0,-1.3)); plinth(q,w,d,90); eave,top=ridge_of(w,d,1); y=.5; q('stone_dark',slab((w-.12,2.65,D1-.12)),(0,y+1.32,-1.3))
    for r,L,o,hl in((0,w,D1/2-.03,[(-.1,1.5,-.1,2.4)]),(180,w,D1/2-.03,[(-.6,.6,.9,2.1)]),(90,D1,w/2-.03,[(-.55,.55,.9,2.1)]),(270,D1,w/2-.03,[])): stonewall(back.sub(rot(0,r,0)@V(0,y,o),r),L,2.65,.70,.42,91+r,hl,STONES,.2)
    door(back.sub((0,0,D1/2+.02)),.7,y,1.2,2.2,'5b4a44',BEAM[1],5,False,False); window(back.sub((0,0,-D1/2-.03),180),0,y+1.5,.8,.95,.55,None,0,BEAM[1],4); window(back.sub((w/2+.03,0,0),90),0,y+1.5,.8,.95,.5,None,0,BEAM[1],5)
    for u in(-w/2+.15,0,w/2-.15): beam(q,(.26,2.75,.26),(u,y+1.32,d/2-.15),h=BEAM[1],seed=int(u*3)); beam(q,(w+.2,.28,.26),(0,eave-.10,d/2-.15),h=BEAM[1],seed=3) if u==0 else [beam(q,(.8,.14,.14),(u-math.copysign(.35,u),2.75,d/2-.15),(0,0,math.copysign(45,u)),BEAM[1],2)]
    pv=quilt(lambda A,B:np.stack([A,0*A,B],-1),[(m-.45,m+.45,n-.45,n+.45) for m in np.arange(-w/2+.5,w/2,.9) for n in np.arange(d/2-2.4,d/2+.1,.9)],(0,1,0),.05,.05,4); q('stone',pv,(0,y-.03,0),tint=dress(pv,'stone',STONES,4,0.,.85))
    gable(q,0,w,d,eave,top+.1,2,21,.55,.35,.10,0.,.45); [gablewall(q.sub(rot(0,r,0)@V(0,eave-.05,w/2-.04),r),d,(top-eave)*.93,2,r,.6,'a89c8c') for r in(90,270)]
    # the forge with its hood, glowing
    fx,fz=-w/2+1.35,d/2-1.6; e=q.sub((fx,y,fz)); [e('stone',stone((.62,.42,.62),i*3+j*20,3,.4),((i%2-.5)*.62*1.0,.2+.4*j,(i//2-.5)*.62),tint=hue('stone',STONES[(i+j)%5],.8)) for j in range(2) for i in range(4)]; p=ball(.46,(1,.35,1),12,6,lambda v:v*(1+.14*np.sin(v[:,:1]*19)*np.cos(v[:,2:]*17))); p.extra=.85; e('ember' if 'ember' in MAT else 'village_window',p,(0,.86,0)); e('iron',lathe([(.75,1.75),(.70,1.95),(.32,2.6),(.28,3.4),(.24,3.4),(.28,2.6),(.62,1.95)],0,4),(0,0,0),(0,45,0))
    chimney(q,*[v for v in(w*.27,eave+.3,top+1.0,-d*.12)],1.0,31)
    e=q.sub((.5,y,d/2-1.3),20); e('wood',lathe([(0,0),(.27,0),(.25,.5),(0,.5)],0,10),tint=hue('wood','7a5a40')); e('iron',stone((.72,.16,.20),3,3,.4),(0,.76,0)); e('iron',stone((.30,.16,.16),4,3,.4),(0,.60,0)); e('iron',stone((.46,.10,.24),5,3,.4),(0,.52,0)); e('iron',lathe([(.10,0),(.07,.15),(0,.36)],0,8),(.34,.77,0),(0,0,-90)); e('wood',rope([(-.1,.88,-.3),(.15,.88,.2)],.022)); e('iron',stone((.10,.10,.20),6,2,.4),(-.12,.90,-.32),(0,-26,0))
    beam(q,(1.5,.5,.6),(w/2-1.1,y+.25,d/2-.7),h='7a5a40',seed=8); q('orb_sea' if 'orb_sea' in MAT else 'slate',slab((1.3,.04,.42)),(w/2-1.1,y+.50,d/2-.7)); wheel(q,(w/2+.35,.62,.6),.60,8,12); barrel(q,-w/2-.5,0,1.0,1.,2); logs(q,-w/2-.8,-1.4,90,2.0,4,0,6)
    r_=.26; q('iron',rope([(r_*1.0*math.sin(t),2.72+r_*1.15*math.cos(t),d/2+.04) for t in np.linspace(math.radians(215),math.radians(505),12)],.05))
def church(T,Y):
    # a small nave of pale plaster on stones, a stone tower in front of it, and a spire that has been leaning for as long as anybody remembers
    x,z,a,w,d=CHURCH; q=At(T,(x,Y(x,z),z),a); L=d-3.6; n=q.sub((0,0,-1.8)); H=4.4; plinth(n,w,L,120); plinth(q.sub((0,0,d/2-1.7)),3.5,3.5,121); plaster(n,(w-.04,H,L-.04),(0,.5+H/2,0),'d9cdb4',7)
    for s in(-1,1):
        e=n.sub((s*w/2,0,0),90*s); [archwindow(e,u,2.75,.80,2.1,.72) for u in(-2.6,0,2.6)]
        for u in(-L/2+.3,-1.3,1.3,L/2-.4): [e('stone',stone((.62,1.0,.75-.17*j),int(u*7)+j,3,.35),(u,.95+.95*j,.30-.07*j),tint=hue('stone',PALE[(j+int(u))%5])) for j in range(4)]; e('stone_light',stone((.72,.2,.66),4,3,.4),(u,4.40,.14),(28,0,0))
        beam(e,(L,.22,.22),(0,.5+H-.12,.05),h='6f5646',seed=3)
    g=n.sub((0,0,L/2)); gable(n.sub((0,0,0),90),0,L,w,.5+H,.5+H+3.6,2,33,.35,.25,.10,0,.35); [n('cream',plate([(-w/2,0),(w/2,0),(0,3.45)],.2,.02),(0,.45+H,s*(L/2-.10)-.1),tint=hue('cream','d9cdb4')) for s in(-1,1)]; r=n.sub((0,0,-L/2-.02),180); p=plate(disc(.62,18),.06,.01); p.extra=.6; r('village_window',p,(0,5.4,0)); r('stone_light',hoop(.70,.11,24),(0,5.4,.05),(90,0,0)); [r('stone_light',rope([(-.62*math.cos(t),5.4-.62*math.sin(t),.08),(.62*math.cos(t),5.4+.62*math.sin(t),.08)],.035)) for t in(0,1.05,2.1)]
    t=q.sub((0,0,d/2-1.7)); B=3.3; TH=9.6; t('stone_dark',slab((B-.12,TH,B-.12)),(0,.5+TH/2,0))
    for r in(0,90,180,270):
        e=t.sub(rot(0,r,0)@V(0,0,B/2-.03),r); hl=[(-.75,.75,6.9,8.8)]+([(-.95,.95,-.1,2.9),(-.75,.75,4.1,5.6)] if r==0 else [(-.4,.4,3.6,4.7)] if r!=180 else []); stonewall(e.sub((0,.5,0)),B,TH,.62,.40,130+r,hl,PALE,.18); archwindow(e,0,8.2,1.1,1.75,.95,True)
        for h,k in((3.7,.16),(6.8,.14),(.5+TH,.24)): e('stone_light',stone((B+.25,.24,.42),r+int(h),3,.4),(0,h,k*.4))
        if r in(90,270): archwindow(e,0,4.65,.55,1.1,.6)
    e=t.sub((0,0,B/2+.02)); door(e,0,.5,1.7,2.75,'7a4a3f','6f5646',9,True); p=plate(disc(.62,20),.06,.01); p.extra=.80; e('cream',plate(disc(.70,22),.10,.02),(0,5.35,0),tint=hue('cream','e2d8bf')); e('brass',hoop(.72,.07,26),(0,5.35,.09),(90,0,0)); [e('iron',slab((.05,.14 if i%3 else .22,.03)),(.55*math.sin(i*TAU/12),5.35+.55*math.cos(i*TAU/12),.12),(0,0,-i*30)) for i in range(12)]; e('iron',rope([(0,5.35,.14),(.22,5.60,.14)],.035)); e('iron',rope([(0,5.35,.15),(-.08,5.83,.15)],.025))
    R0=B/2*1.32; f=lambda A,t_:(lambda an,r,h:np.stack([np.sin(an)*r+1.15*sm(.55,1.,1-t_)**1.6,h,np.cos(an)*r+.25*sm(.55,1.,1-t_)],-1))(A/R0,R0*(.03+.70*t_+.27*t_**5)*(1+.045*np.abs(np.cos(A/R0*4))),.5+TH+9.0*(1-t_)-.0*t_); p=shingles(f,TAU*R0,24,lambda P:P*V(1,0,1)+V(0,1.5,0),.42,40,.05); t('stone',p,tint=dress(p,'stone',('5f5a74','6d6680','544f68','77708a'),41,.15)); t('wood',sheet(24,8,lambda u,v:f(np.array((u-.5)*TAU*R0),np.array(v))*V(.94,1,.94)-V(0,.12,0),(0,1,0),True),tint=.5)
    top=f(np.array(0.),np.array(0.)); t('brass',ball(.18,seg=12,rings=8),top+V(0,.1,0)); t('brass',rope([top,top+V(.05,1.0,0)],.035)); t('brass',plate(crescent(.36),.07,.02),top+V(.06,1.15,-.03),(0,0,-90))
    # a low wall of field stones around the yard, with a gate
    c=[spot((x,z),a,u,v) for u,v in((1.6,d/2+2.2),(5.0,d/2+1.2),(5.2,-d/2-1.0),(-5.2,-d/2-1.0),(-5.0,d/2+1.2),(-1.6,d/2+2.2))]
    g=dice(9)
    for (ax,az),(bx,bz) in zip(c[:-1],c[1:]):
        m=int(math.hypot(bx-ax,bz-az)/.62)
        for i in range(m):
            for j in range(2):
                s=(i+.5+.25*(j-.5))/m; X,Z=ax+(bx-ax)*s,az+(bz-az)*s; T.put('stone',stone((.66,.40,.46-.08*j),i*3+j,3,.5,1.2),(X,Y(X,Z)+.12+.34*j,Z),(0,math.degrees(math.atan2(-(bz-az),bx-ax)),g.uniform(-4,4)),tint=hue('stone',STONES[(i*2+j)%5],g.uniform(.85,1.12)))
def archwindow(e,x,y,w,h,who,louvres=False):
    o=[(-w/2,-h/2),(w/2,-h/2)]+[(w/2*math.cos(t),h/2-w/2+w*.62*math.sin(t)) for t in np.linspace(0,math.pi,11)]
    if louvres: e('wood_dark',plate(o,.06,.01),(x,y,-.02)); [beam(e,(w-.1,.08,.20),(x,y-h/2+.18+i*.24,.06),(35,0,0),'6f5646',i) for i in range(int((h-.4)/.24))]
    else: p=plate(o,.06,.01); p.extra=who*.85; e('village_window',p,(x,y,-.02)); e('iron',rope([(x,y-h/2,.06),(x,y+h/2,.06)],.025)); [e('iron',rope([(x-w/2,y+k*h,.06),(x+w/2,y+k*h,.06)],.02)) for k in(-.25,0,.2)]
    P=o[2:]; [e('stone_light',stone((.24,.30,.22),i+int(y*9),2,.4),(x+a*1.16,y+b+(.05 if b>h/2-w/2 else 0),.07),(0,0,math.degrees(math.atan2(b-(h/2-w/2),a)))) for i,(a,b) in enumerate(P[::1 if w>.7 else 2])]; [e('stone_light',stone((.20,.42,.22),i,2,.4),(x+s*(w/2+.09),y-h/2+.21+.42*i,.06)) for s in(-1,1) for i in range(int((h-w/2)/.42))]; e('stone_light',stone((w+.45,.18,.32),7,3,.4),(x,y-h/2-.08,.10))
# ---- fields
def bed(q,w,d,m,color,seed,h=.16): q(m,sheet(24,18,lambda u,v:V((u-.5)*(w+1.5)*(1+.03*math.sin(v*9+seed)),h-1.0*max(abs(u-.5)*2,abs(v-.5)*2)**14,(v-.5)*(d+1.5)*(1+.03*math.sin(u*8+seed))),(0,1,0)),tint=lambda p:hue(m,color)*(.76+.42*noise3(p*.7,seed))[:,None])
def rowsof(w,d,gx,gz,g,jit=.08):
    x=np.arange(-w/2+1.1,w/2-1.0,gx); z=np.arange(-d/2+1.0,d/2-.9,gz); X,Z=np.meshgrid(x,z); X,Z=X.ravel(),Z.ravel(); return X+g.normal(0,jit,len(X)),Z+g.normal(0,jit*.6,len(Z))
def tilted(p,by,way,out=.42):
    # leans inward from a ring around the middle
    R=rot(0,math.degrees(way),0)@rot(-by,0,0); return Piece(p.v@R.T+V(math.sin(way),0,math.cos(way))*out,p.n@R.T,p.f,p.wear,R@p.axis,p.kind)
def field(T,x,z,w,d,yaw,kind,seed):
    q=At(T,(x,0,z),yaw); g=dice(seed); n_=lambda X,Z,s=.35:noise3(np.stack([X*s,0*X+seed,Z*s],1),3); soil='5f4636'
    def sow(m,p,P,color,lo=0.,hi=1.,dark=.6,spread=.18): o=many(p,P); t=g.uniform(1-spread,1+spread,len(P)); q(m,o,tint=np.outer(t[o.who]*(dark+(1.12-dark)*sm(lo,hi,o.own[:,1])),hue(m,color)))
    if kind=='wheat':
        bed(q,w,d,'field_wheat','8a7446',seed); L=w-2.0; n=round((d-2)/.62); zs=np.linspace(-d/2+1.1,d/2-1.1,n); track=(round(n*.3),round(n*.3)+2,round(n*.72),round(n*.72)+2); nu=int(L/.36)
        for i,zz in enumerate(zs):
            if i in track: continue
            H=.98+.34*g.uniform(-.5,.5,nu+1)+.22*(n_(np.linspace(-L/2,L/2,nu+1),np.full(nu+1,zz),.18)-.5); off=g.normal(0,.05,nu+1); prof=((0.,-.36),(.62,-.25),(1.,-.02),(.66,.24),(0.,.36))
            q('field_wheat',sheet(nu,4,lambda u,v,zz=zz,H=H,off=off:(lambda k,j:V((u-.5)*L,.12+H[k]*prof[j][0]*min(1,5*u+.3,5*(1-u)+.3),zz+prof[j][1]+off[k]))(round(u*nu),round(v*4)),(0,1,0)),tint=lambda p:mix(np.tile(hue('field_wheat','8c7a42'),(len(p),1)),np.tile(hue('field_wheat','ecbc4e'),(len(p),1)),sm(.25,1.05,p[:,1]))*(.84+.34*noise3(p*V(.5,.3,.5),seed))[:,None])
    elif kind=='stubble':
        bed(q,w,d,'field_wheat','a58c56',seed); X,Z=rowsof(w,d,.62,.80,g,.06); sow('field_wheat',spun([(.12,0),(.20,.24),(0,.27)],5),[(a,.12,b,g.uniform(0,6),1,g.uniform(.7,1.2)) for a,b in zip(X,Z)],'cdb06a',0,.25,.55)
        sheaf=spun([(.24,0),(.15,.48),(.17,.62),(.34,1.0),(.20,1.22),(0,1.25)],9); X,Z=rowsof(w,d,4.4,4.3,g,.35)
        for a,b in zip(X+.8,Z+1.0):
            if abs(a)>w/2-1.3 or abs(b)>d/2-1.3: continue
            for k in range(5): t=k/5*TAU+a; q('field_wheat',sheaf,(a+math.sin(t)*.36,.10,b+math.cos(t)*.36),(-15*math.cos(t),0,15*math.sin(t)),g.uniform(.95,1.15),tint=lambda p:hue('field_wheat','d6b264')*(.68+.44*sm(0,1.2,p[:,1])+.2*(noise3(p*V(9,1,9),k)-.5))[:,None])
    elif kind=='cabbage':
        bed(q,w,d,'field_soil',soil,seed); X,Z=rowsof(w,d,1.02,1.12,g); s=g.uniform(.75,1.15,len(X))*(.75+.5*n_(X,Z)); P=[(a,.22,b,g.uniform(0,6),k,k) for a,b,k in zip(X,Z,s)]; red=np.abs(((Z+d/2)/1.12+.5).astype(int)%7-3)<1
        rosette=spun([(.05,-.12),(.52,.02),(.60,.14),(.42,.10),(.30,.16),(.27,.36),(0,.46)],9,lambda v,a:v*(1+.13*np.sin(a*4.5))[:,None])
        for m,c,k in(('field_green','8fae78',~red),('lavender','7d5a7c',red)):
            R=[p for p,o in zip(P,k) if o]
            if R: sow(m,rosette,R,c,-.05,.40,.52)
    elif kind=='pumpkin':
        bed(q,w,d,'field_soil',soil,seed); X,Z=rowsof(w,d,1.25,1.5,g,.32); sow('field_green',ball(.55,(1,.34,1),7,4,lambda v:v*(1+.2*np.sin(np.arctan2(v[:,0],v[:,2])*5))[:,None]),[(a,.22,b,g.uniform(0,6),g.uniform(.7,1.4),g.uniform(.7,1.3)) for a,b in zip(X,Z)],'6f8a48',-.1,.2,.55)
        k=g.uniform(size=len(X))<.42; r=g.uniform(.32,.68,k.sum()); C=('cf7a2c','d8913c','c4642a','d9b26a'); w_=g.integers(0,4,k.sum()); u=ball(1.,(1,.72,1),14,7,lambda v:v*(1-.13*np.abs(np.cos(np.arctan2(v[:,0],v[:,2])*4)))[:,None])
        for c in range(4): R=[(a+.35,.18+e*.55,b+.3,g.uniform(0,6),e,e) for a,b,e,j in zip(X[k],Z[k],r,w_) if j==c]; R and sow('clay',u,R,C[c],-.8,.4,.62,.1); R and sow('wood',rope([(0,.6,0),(.03,.85,0),(.12,.98,.02)],.07),R,'7a7a4a')
    elif kind=='lavender':
        bed(q,w,d,'field_soil','6b5342',seed); X,Z=rowsof(w,d,.66,1.35,g,.05); P=[(a,.14,b,g.uniform(0,6),g.uniform(.9,1.2),g.uniform(.85,1.2)) for a,b in zip(X,Z)]; sow('field_green',ball(.45,(1,.8,.95),8,4),P,'7f8f6a',-.3,.3,.55); bush=ball(.46,(1,1.05,1),11,6,lambda v:v*(1+.24*np.sin(np.arange(len(v))*2.4+v[:,1]*9))[:,None]); sow('lavender',bush,[(a,y+.26,b,t,k,h) for a,y,b,t,k,h in P],'9b62b0',-.30,.45,.42)
    elif kind=='beans':
        bed(q,w,d,'field_soil',soil,seed); X,Z=rowsof(w,d,1.25,1.7,g,.05); P=[(a,.15,b,g.uniform(0,6),g.uniform(.85,1.15),g.uniform(.85,1.12)) for a,b in zip(X,Z)]; [sow('wood',tilted(spun([(.035,0),(.025,2.2),(0,2.22)],4),12.3,t),P,'9a7a54') for t in(0,2.1,4.2)]
        sow('field_green',spun([(.10,.02),(.44,.25),(.40,.7),(.34,1.1),(.22,1.55),(0,1.9)],8,lambda v,a:v*(1+.20*np.sin(a*3+v[:,1]*6))[:,None]*V(1,0,1)+v*V(0,1,0)),P,'9ab864',0,1.8,.62); sow('red_cap',ball(.075,seg=6,rings=4),[(a+.38*k*math.sin(j*2.1+a),.5+.34*j,b+.38*k*math.cos(j*2.1+a),0,1,1) for a,_,b,_,k,_ in P for j in range(3)],'b8483a')
    elif kind=='sunflower':
        bed(q,w,d,'field_soil',soil,seed); X,Z=rowsof(w,d,1.0,1.25,g,.10); P=[(a,.14,b,math.radians(-yaw)+.55+g.normal(0,.22),g.uniform(.9,1.15),g.uniform(.82,1.12)*(.88+.24*n)) for a,b,n in zip(X,Z,n_(X,Z))]; sow('field_green',spun([(.05,0),(.035,1.95),(0,1.97)],4),P,'7a9450')
        sow('field_green',ball(.40,(1.2,.32,.7),7,4),[(a,y+.75*h,b,t+j*1.7,k,1) for a,y,b,t,k,h in P for j in(0,1)],'6f9048',-.1,.1,.6); R=rot(-68,0,0) if False else rot(62,0,0)
        petals=spun([(0,.0),(.20,.02),(.50,.05),(.22,-.05),(0,-.05)],16,lambda v,a:v*np.stack([1-.24*(np.arange(len(a))%2),np.ones(len(a)),1-.24*(np.arange(len(a))%2)],1)); eye=ball(.21,(1,.40,1),9,4,lambda v:v+V(0,.04,0)); tip=lambda p:Piece(p.v@R.T,p.n@R.T,p.f,p.wear,R@p.axis,p.kind); heads=[(a+.03*math.sin(t),y+2.0*h,b+.03*math.cos(t),t,k,1) for a,y,b,t,k,h in P]
        sow('amber',tip(petals),heads,'e3aa32',-.5,.3,.85,.1); sow('wood',tip(eye),heads,'5a3b26',-.3,.3,.8)
    c=[q.o+q.R@V(*v) for v in((-w/2,0,d/2+1.4),(w/2+1.4,0,d/2+1.4),(w/2+1.4,0,-d/2))]; fence(T,c,seed,'wood')
def stack(T,x,z,r,seed): T.put('field_wheat',lathe([(r*.92,0),(r*1.06,r*.3),(r*1.0,r*.9),(r*.72,r*1.5),(r*.3,r*2.0),(.05,r*2.25)],18,16,lambda q,g:q*(1+.05*np.sin(g*7+q[:,1]*3+seed))[:,None]),(x,0,z),tint=lambda p:hue('field_wheat','c8a65c')*(.70+.55*noise3(p*V(4,.9,4),seed))[:,None]); T.put('wood_dark',rope([(x,r*2.1,z),(x+.05,r*2.6,z)],.07)); T.put('rope',hoop(r*.98,.05,18,1,6),(x,r*.98,z))
# ---- farms
def barn(q,seed,w=10.,d=7.4):
    # boards on a foot of stones, a wide roof, one leaf of the door open on the hay
    e,top=.5+3.5,.5+3.5+d*.62; kind=seed%2; g=dice(seed); wood_=('8a6244','7d4f42','94704c','75604e')[seed%4]; plinth(q,w,d,seed+60); q('wood_dark',slab((w-.3,3.5,d-.3)),(0,.5+1.75,0)) if False else None
    def boards(e_,L,H,o=lambda a:0.,skip=()):
        n=int(L/.42)
        for i in range(n):
            a=-L/2+L*(i+.5)/n; h=H+o(a)
            if any(s[0]<a<s[1] for s in skip):
                y=skip[0][2]
                if h-y>.1: e_('wood',slab((L/n*.95,h-y,.12)),(a,.5+(h+y)/2,0),tint=hue('wood',wood_,.8+.4*rnd(i+seed)))
                continue
            e_('wood',slab((L/n*.95,h,.12)),(a,.5+h/2,0),tint=hue('wood',wood_,.8+.4*rnd(i+seed)))
        for y in(.62,2.2,3.85): [beam(e_,((b-a),.20,.12),((a+b)/2,y,.08),h=BEAM[1],seed=int(a)) for a,b in(((-L/2,skip[0][0]-.1),(skip[0][1]+.1,L/2)) if skip and y<3 else ((-L/2,L/2),))]
        [beam(e_,(.24,3.5,.20),(s*(L/2-.05),2.25,.05),h=BEAM[1],seed=int(s+3)) for s in(-1,1)]
    boards(q.sub((0,0,d/2)),w,3.5,skip=[(-1.45,1.45,3.0)]); boards(q.sub((0,0,-d/2),180),w,3.5)
    for r in(90,270): f=q.sub(rot(0,r,0)@V(0,0,w/2),r); boards(f,d,3.5,lambda a:(top-e)*(1-abs(a)/(d/2))*.93)
    q('wood_dark',slab((w-.4,.1,d-.4)),(0,.52,0)); q('field_wheat',ball(1.6,(1.2,.95,1.),14,8,lambda v:v*(1+.08*np.sin(v[:,:1]*6)*np.cos(v[:,2:]*5))),(.6,.9,0),tint=lambda p:hue('field_wheat','c4a358')*(.7+.5*noise3(p*V(4,6,4),1))[:,None]); q('wood_dark',slab((2.9,3.0,.05)),(0,2.0,-1.9))
    for s,t in((-1,-62),(1,0)):
        h=q.sub((s*1.45,0,d/2+.14),t if s<0 else 0); c=-s*.72
        for i in range(4): h('wood',slab((.34,2.9,.08)),(c+(i-1.5)*.36,2.0,0),tint=hue('wood',('7f5b48','5f7468','8b4a3f','6a5a70')[seed%4],.86+.25*rnd(i+seed)))
        for y in(.95,3.0): h('wood',slab((1.42,.17,.06)),(c,y,.07),tint=hue('wood','c2ab84'))
        h('wood',rope([(c-.62,1.0,.08),(c+.62,2.95,.08)],.07,4),tint=hue('wood','c2ab84'))
    beam(q,(.24,.24,1.9),(0,top-1.2,d/2+.2),h=BEAM[1],seed=2) if False else None
    for r in(90,): f=q.sub(rot(0,r,0)@V(0,0,w/2+.08),r); [f('wood',slab((.30,1.3,.08)),((i-1)*.32,5.2,.04),tint=hue('wood','c2ab84',.9+.1*i)) for i in range(3)]; beam(f,(.20,.20,1.5),(0,6.6,.5),h=BEAM[1],seed=4); f('rope',rope([(0,6.5,1.1),(0,4.6,1.1)],.025)); f('iron',hoop(.10,.022,10),(0,4.5,1.1),(90,0,0))
    gable(q,kind,w,d,e,top,(0,1,3,2)[seed%4],seed+3,.65,.30,.18,1.5 if kind else 0.,.45); lantern(q,(1.95,3.0,d/2+.45),.15,False)
def farm(T,x,z,yaw,seed):
    # house and barn around a yard, and at every farm something of its own
    n=[f[3] for f in FARMS].index(seed); y0=gy(x,z); q=At(T,(x,y0,z),yaw); fx,fz,fa,w,d=FARMHOUSE; h=farmhouse_of((x,z,yaw,seed)); house(T,(h[0],y0,h[1]),h[2],w,d,h[5],1 if h[5]==1 else 0,(1,3,0,2,4,1)[n],seed); barn(q.sub((6.6,0,-5.2),-13),seed)
    I=lambda a,b:gy(*spot((x,z),yaw,a,b)); garden(T,None,(x,z),yaw,-9.6,2.6,5.2,5.4,seed,gy)
    for i,(a,b) in enumerate(((12.6,3.4),(10.6,5.6))[:1+n%2]): c=spot((x,z),yaw,a,b); stack(At(T,(0,y0,0)).T if False else Yard(T,y0),c[0],c[1],1.35-.2*i,seed+i)
    cart(q,.6,4.4,40+n*17,'hay' if n%2==0 else 'sacks',0,seed); logs(q,-1.6,-6.8,0,3.0,5,0,seed); e=q.sub((2.6,0,1.6),20); beam(e,(1.9,.5,.65),(0,.30,0),h='7a5a40',seed=3); e('orb_sea' if 'orb_sea' in MAT else 'slate',slab((1.7,.04,.46)),(0,.55,0)); [barrel(q,-2.2,0,-3.2+.85*i,1.,i) for i in range(2)]
    P=lambda a,b:(lambda c:(c[0],0,c[1]))(spot((x,z),yaw,a,b)); F=[fence_on(T,L,seed+i) for i,L in enumerate(([(-12.6,6.8),(-3,9.2)],[(3.2,9.6),(13.,7.6),(14.4,-1.5)])) for L in[[P(*p) for p in L]]]
    lamppost(q,FARMLAMP[0],0,FARMLAMP[1],seed)
    if n in(1,4): # a house for the hens, on legs, with a ladder
        e=q.sub((9.4,0,4.2) if n==1 else (-3.2,0,6.0),-25); [beam(e,(.13,.8,.13),(a*.8,.4,b*.55),h='6a4c38',seed=2) for a in(-1,1) for b in(-1,1)]; e('wood',slab((1.9,1.1,1.4)),(0,1.3,0),tint=hue('wood','9a6a4c')); [e('wood',slab((.02,1.05,1.42)),(a*.32,1.3,0),tint=.55) for a in(-2,-1,0,1,2)]; gable(e,1,1.9,1.4,1.85,2.55,0,seed,.25,.2,.03); e('wood_dark',plate([(-.2,0),(.2,0),(.2,.4),(0,.52),(-.2,.4)],.05,.01),(.45,.85,.70)); e('wood',slab((.34,.05,1.5)),(.45,.42,1.35),(32,0,0)); [e('wood',slab((.34,.05,.05)),(.45,.12+.13*i,1.85-.21*i)) for i in range(6)]
    if n==2: # doves live in a small round tower
        e=q.sub((1.0,0,8.6)) if False else q.sub((12.2,0,2.6)); cyl=lambda A,B:np.stack([np.sin(A/1.4)*(1.4-.05*B),B,np.cos(A/1.4)*(1.4-.05*B)],-1); p=quilt(cyl,courses(TAU*1.4,4.2,.6,.38,5),lambda P:P*V(1,0,1),.05,.045,5); e('stone_dark',lathe([(1.38,-1),(1.15,4.2),(0,4.2)],0,20)); e('stone',p,tint=dress(p,'stone',PALE,6,.2)); cone(e,1.75,4.1,2.1,1,7); [e('wood_dark',plate([(-.11,0),(.11,0),(.11,.2),(0,.3),(-.11,.2)],.04,.005),V(math.sin(a)*1.17,3.3,math.cos(a)*1.17),(0,math.degrees(a),0)) for a in np.arange(8)/8*TAU]; e('wood_light',hoop(1.32,.07,26),(0,3.2,0)); door(e.sub((0,0,1.40)),0,.05,.85,1.75,'8b4a3f',BEAM[1],2,False,False)
    if n==3: hives(q,-3.0,6.6,160,2,0,4); hives(q,1.2,8.0,175,3,0,3)
    if n==5: # a press for apples under a small roof
        e=q.sub((11.6,0,2.4),-40); [beam(e,(.18,2.6,.18),(a*1.4,1.3,b*1.1),h='6a4c38',seed=1) for a in(-1,1) for b in(-1,1)]; gable(e,0,3.2,2.6,2.6,3.7,1,seed,.35,.25,.05); e('stone',lathe([(1.0,0),(1.0,.5),(.85,.55),(.8,.4),(0,.4)],0,18)); beam(e,(.24,2.3,.24),(0,1.3,-.2),h='7a5a40',seed=2); e('stone',lathe([(0,-.12),(.42,-.12),(.45,0),(.42,.12),(0,.12)],0,16),(.0,.86,.55),(90,0,0)); crate(e,1.9,0,.9,(.9,.5,.7),3,('red_cap','b0402f',.09)); barrel(e,-1.9,0,.6,1.,2)
class Yard:
    # a piece of level ground at some height
    def __init__(s,T,y): s.T=T; s.y=y
    def put(s,m,p,pos=(0,0,0),r=None,k=1.,tint=None): return s.T.put(m,p,V(*pos)+V(0,s.y,0),r,k,tint)
def cone(q,R,y,h,look,seed,moss=.3): f=lambda A,t:np.stack([np.sin(A/R)*R*(.04+.96*t**1.15),y+h*(1-t**.92),np.cos(A/R)*R*(.04+.96*t**1.15)],-1); m=TILES[look][0]; p=shingles(f,TAU*R,max(4,round(math.hypot(R,h)/.38)),lambda P:P*V(1,0,1)-V(0,0,0)+V(0,2,0),.40,seed); q(m,p,tint=dress(p,m,TILES[look][1],seed,moss)); q('wood',lathe([(R*.95,y-.12),(R*.5,y+h*.40),(.02,y+h*.92)],0,18),tint=.55); q('wood',lathe([(0,y-.12),(R*.95,y-.12)],0,18),tint=.5)
def fence_on(T,P,seed): fence(Sloped(T),[(a,0,c) for a,_,c in P],seed,'wood')
class Sloped:
    # what is put here goes down onto the land
    def __init__(s,T): s.T=T
    def put(s,m,p,pos=(0,0,0),r=None,k=1.,tint=None): q=s.T.put(m,p,pos,r,k,tint); x,zz=q.v[:,0],q.v[:,2]; q.v=q.v+np.stack([0*x,G.height(x,zz),0*x],1); return q
def paddock(T,x,z,w,d,yaw,who):
    # a fenced meadow with a trough, a rack of hay and a low shelter
    S=Sloped(T); a=math.radians(yaw); P=lambda u,v:(lambda c:(c[0],0,c[1]))(spot((x,z),yaw,u,v)); fence(S,[P(1.6,d/2),P(w/2,d/2),P(w/2,-d/2),P(-w/2,-d/2),P(-w/2,d/2),P(-1.6,d/2)],int(x)); c=P(-w/2+3.2,-d/2+2.4); q=At(T,(c[0],gy(c[0],c[2]),c[2]),yaw)
    for u in(-2.,0,2.): beam(q,(.17,2.3,.17),(u,1.0,1.2),h='7a5a40',seed=int(u+3)); beam(q,(.17,3.0,.17),(u,1.3,-1.2),h='7a5a40',seed=int(u+5))
    [q('wood',slab((.38,2.6,.08)),(-2.+.41*i,1.2,-1.25),tint=hue('wood','8a6a4c',.8+.4*rnd(i+x))) for i in range(11)]; leanto(q.sub((0,0,-1.45)),4.4,2.9,2.25,3.0,(0,3)[who=='cows'],int(x),.3); c=P(w/2-4,1.); q=At(T,(c[0],gy(c[0],c[2]),c[2]),yaw+30); beam(q,(2.2,.5,.65),(0,.3,0),h='7a5a40',seed=3); q('orb_sea' if 'orb_sea' in MAT else 'slate',slab((2.,.04,.46)),(0,.55,0)); c=P(-1,-3); q=At(T,(c[0],gy(c[0],c[2]),c[2]),yaw-10)
    for s in(-1,1): [q('wood',rope([(u,.45,.10*s),(u+.02,1.25,.52*s)],.028),tint=hue('wood','8a6a4c')) for u in np.linspace(-.9,.9,7)]; [beam(q,(.10,1.2,.10),(s*1.0,.5,.12*t),h='6a4c38',seed=2) for t in(-1,1)]; beam(q,(2.1,.09,.09),(0,1.25,.52*s),h='6a4c38',seed=1)
    q('field_wheat',ball(.55,(1.6,.9,.62),12,7,lambda v:v*(1+.1*np.sin(v[:,:1]*12))),(0,1.1,0),tint=hue('field_wheat','c4a358'))
def curve(P,n): return spline([(P[i],0,P[i+1]) for i in range(0,len(P),2)],n)
def stacks(T,F,rng):
    # beside the wheat, wherever nobody drives
    k=0
    for x,z,w,d,yaw,m in F:
        if m not in('wheat','stubble'): continue
        for u in(-.32,.2):
            c=spot((x,z),yaw,u*w+rng.uniform(-1,1),d/2+3.4+rng.uniform(0,1.2))
            if clear_of(*c,1.5) and min(math.hypot(c[0]-f[0],c[1]-f[1]) for f in FARMS)>13: stack(T,c[0],c[1],rng.uniform(1.15,1.5),k); k+=1
def scarecrow(T,x,z,yaw):
    q=At(T,(x,0,z),yaw); q('wood_dark',rope([(0,0,0),(0,2.6,0)],.07)); q('wood_dark',rope([(-1.0,1.95,0),(1.0,2.0,0)],.055)); q('plum',lathe([(.55,.9),(.42,1.4),(.30,2.0),(.10,2.2)],10,14),(0,0,0)); q('field_wheat',ball(.24,seg=12,rings=8),(0,2.45,0)); q('plum_dark',lathe([(.50,2.58),(.22,2.62),(.16,2.95),(.02,3.45)],14,16),(0,0,0))
    for s in(-1,1): q('plum',rope([(s*.2,1.95,0),(s*.85,1.98,0)],lambda t:.13+.05*t)); q('field_wheat',rope([(s*.85,1.98,0),(s*1.12,1.95,0)],lambda t:.09*(1-t)+.01))
def shoreside(T):
    # boulders and reeds along the water, in groups
    rng=dice(31); n=0; W=G.WATER
    while n<150:
        a=rng.uniform(-.5,2.05); r=rng.uniform(100,330); x,z=math.sin(a)*r,-math.cos(a)*r; s=float(G.shore(np.array([x]),np.array([z]))[0])
        if not -2.2<s<2.0 or math.hypot(x-37,z+183)<19 or math.hypot(x-DOCK[0]-2,z-DOCK[1])<11: continue
        n+=1
        if n%2:
            for i in range(rng.integers(1,5)):
                k=rng.uniform(.7,2.3)*(.55 if i else 1); T.put('stone' if (n+i)%3 else 'stone_light',stone((k*1.3,k*.85,k),n*7+i,4,.62,1.5),(x+rng.uniform(-2,2)*(i>0),k*.16,z+rng.uniform(-2,2)*(i>0)),(rng.uniform(-9,9),rng.uniform(0,360),rng.uniform(-9,9)),tint=rng.uniform(.75,1.05))
        else:
            for i in range(rng.integers(9,20)):
                p=V(x+rng.normal(0,1.3),0,z+rng.normal(0,1.3)); h=rng.uniform(1.3,2.7); l=V(rng.normal(0,.22),h,rng.normal(0,.22)); b=max(0,W-float(G.height(p[:1],p[2:])[0]))*.7
                T.put('field_green',rope([p,p+V(l[0]*.35,(h+b)*.55,l[2]*.35),p+l+V(0,b,0)],lambda t:.085*(1-t)+.02,4),tint=rng.uniform(.75,1.25))
                if i%4==0: T.put('leather',rope([p+l*V(.8,.86,.8)+V(0,b,0),p+l*V(1,1.04,1)+V(0,b,0)],.10),tint=.9)
def bridge(T):
    # three arches of hewn stone, wide enough for a cart, with lamps at both ends and above the piers
    q=At(T,(36.6,0,-183.3)); rng=dice(6); L=19.; deck=lambda x:1.75+2.7*(1-(x/L)**2); A=((-9.6,3.1),(0,4.1),(9.6,3.1)); y0=G.WATER-.5
    def free(x,y,pad=0): return all((x-c)**2+(max(y-y0,0))**2>(r+pad)**2 for c,r in A)
    for i in range(27):
        x=(i-13)/13*L; t=-math.degrees(math.atan(2.7*2*x/L**2)); 
        for z in(-1.6,0,1.6): q('stone_light',stone((1.52,.5,1.66),i*3+int(z*2),4,.3,.8),(x,deck(x)-.1,z),(0,0,t),tint=rng.uniform(.85,1.12))
        for s in(-1,1): q('stone',stone((1.5,.95,.5),i*5+s,4,.35,.8),(x,deck(x)+.5,s*2.45),(0,0,t),tint=rng.uniform(.85,1.12)); q('stone_light',stone((1.6,.22,.72),i*5+s+99,4,.45,.8),(x,deck(x)+1.06,s*2.45),(0,0,t),tint=rng.uniform(.9,1.1))
    for s in(-1,1):
        for j in range(8):
            y=-1.7+j*.72
            for i in range(-19,20):
                x=i*1.02+(.5 if j%2 else 0)
                if abs(x)>L or y+.3>deck(x) or not free(x,y,.55): continue
                q('stone' if (i+j*3)%5 else 'stone_dark',stone((1.0,.70,.7),i*17+j*5+s,4,.35,.9),(x,y,s*2.15),tint=rng.uniform(.80,1.12))
        for c,r in A:
            n=int(r*3.6)
            for i in range(n): a=(i+.5)/n*math.pi; q('stone_light',stone((.78,.86,.85),i+int(c)*9+s,4,.35,.8),(c+math.cos(a)*(r+.32),y0+math.sin(a)*(r+.32),s*2.2),(0,0,math.degrees(a)),tint=rng.uniform(.9,1.12))
        for x in(-4.9,4.9): q('stone_dark',lathe([(1.15,-2.6),(1.05,1.0),(.85,1.5),(.1,1.9)],10,16),(x,0,s*2.6),tint=lambda p:.85+.3*noise3(p*1.4,3)); 
        for x in(-L,-4.9,4.9,L): y=deck(x); q('stone',stone((.95,1.9,.85),int(x)+60,5,.35,.8),(x,y+.75,s*2.5)); q('iron',rope([(x,y+1.6,s*2.5),(x,y+2.35,s*2.5)],.06)); lantern(q,(x,y+2.52,s*2.5),.2)
    # the undersides of the arches
    for c,r in A: q('stone_dark',sheet(18,2,lambda u,v,c=c,r=r:V(c+math.cos(u*math.pi)*r,y0+math.sin(u*math.pi)*r,(v-.5)*4.3),(0,-1,0),True),tint=.9)
def dock(T):
    # a landing stage in the river below the village, a hut for nets, a boat that is tied up
    x,z,a=DOCK; W=G.WATER; q=At(T,(x,W,z),a-90+0); g=dice(5); L=9.5; y=.62       # along +X, over the water
    for i in range(int(L/.36)): beam(q,(.33,.09,2.1+.12*g.uniform(-1,1)),(-.8+.36*i,y,0),(0,g.uniform(-2,2),0),('9a8468','8a745a','a48e70')[i%3],i)
    for u in np.arange(0,L,2.2):
        for s in(-1,1): q('wood',lathe([(.13,-2.6),(.12,y+.55),(.10,y+.62),(0,y+.63)],0,9),(u,0,s*1.05),tint=hue('wood','6f5a46')); q('rope',hoop(.135,.03,12,1.6,5),(u,y+.35,s*1.05))
    for s in(-1,1): beam(q,(L,.16,.16),(L/2-.8,y-.12,s*.85),h='6f5a46',seed=int(s+2))
    e=q.sub((L-1.2,0,-1.9),8); hull=lambda u,v:V((u-.5)*3.9,-.18+.62*abs(v-.5)**1.6*2.2+.22*(2*u-1)**2,.78*math.sin((v-.5)*math.pi)*math.sin(min(max(u,.0),1)*math.pi)**.55); e('wood',sheet(20,10,hull,(0,-1,0),True),tint=hue('wood','5f7468')); [e('wood',rope([hull(u,v) for u in np.linspace(0,1,18)],.05),tint=hue('wood','c2ab84')) for v in(0,1)]; [e('wood',slab((.28,.05,1.2)),(u,.20,0)) for u in(-.7,.6)]; [e('wood',rope([(-.9,.42,s*.7),(1.1,.36,s*.3)],.028)) for s in(-1,1)]; q('rope',rope([(L-1.8,y+.3,-1.05),(L-2.3,.35,-1.4),(L-2.9,.45,-1.9)],.025,10))
    lantern(q,(L-1.2,y+1.95,1.0),.15); q('wood',rope([(L-1.2,y,1.05),(L-1.2,y+2.35,1.05),(L-1.2,y+2.35,.98)],.05)); barrel(q,.4,y+.04,.65,.8,1); crate(q,1.4,y+.04,.6,(.8,.4,.6),2,('silver','b8c4cc',.07)); [q('rope',hoop(.26-.04*i,.035,16,1,6),(2.6,y+.08+.06*i,-.6)) for i in range(3)]
    h=spot((x,z),0,-4.6,-3.2); y0=gy(*h); b=At(T,(h[0],y0,h[1]),35); plinth(b,3.4,2.8,77); n=9
    for r,l,o in((0,3.4,1.4),(180,3.4,1.4),(90,2.8,1.7),(270,2.8,1.7)):
        f=b.sub(rot(0,r,0)@V(0,0,o),r); m=int(l/.36); [f('wood',slab((l/m*.95,2.2+(1.35*(1-abs(-l/2+l*(i+.5)/m)/(l/2)) if r in(90,270) else 0),.10)),(-l/2+l*(i+.5)/m,.5+(2.2+(1.35*(1-abs(-l/2+l*(i+.5)/m)/(l/2)) if r in(90,270) else 0))/2,0),tint=hue('wood','8d7a66',.8+.4*rnd(i+r))) for i in range(m)]
    gable(b,0,3.4,2.8,2.7,4.2,2,9,.4,.25,.06,0,.5); door(b.sub((0,0,1.47)),-.5,.5,1.05,2.0,'56688a',BEAM[1],3,True); window(b.sub((0,0,1.47)),.95,1.85,.6,.7,.6,None,0,BEAM[1],1)
    # nets drying on poles
    P=[spot(h,35,u,3.4) for u in(-2.2,0,2.2)]; [T.put('wood',rope([(p[0],gy(*p),p[1]),(p[0],gy(*p)+2.0,p[1])],.05)) for p in P]
    for a_,b_ in zip(P[:-1],P[1:]):
        f=lambda u,v:V(a_[0]+(b_[0]-a_[0])*u,(gy(*a_)*(1-u)+gy(*b_)*u)+1.95-.25*math.sin(u*math.pi)-1.35*v,a_[1]+(b_[1]-a_[1])*u+.10*math.sin(v*4)); [T.put('rope',rope([f(u,v) for v in np.linspace(0,1,5)],.012)) for u in np.linspace(0,1,9)]; [T.put('rope',rope([f(u,v) for u in np.linspace(0,1,9)],.012 if v else .025)) for v in np.linspace(0,1,6)]
def ruin(T):
    # a round tower that lost its top long ago, a wall with the arch of a window, and one light that is still on
    q=At(T,(RUIN[0],0,RUIN[1])); g=dice(4); R=5.1; y0=12.4; H=lambda a:13.2+17.5*(.62+.38*np.cos(a-2.6))+1.9*np.sin(a*3+1)+1.2*np.sin(a*7)+.8*np.sin(a*13+2); rad=lambda b:R-.5*sm(0,14,b)+.35*sm(3,0,b); win=((-.25,12.2,1.0,2.4),(1.5,7.,.7,1.6),(2.9,16.,.8,1.8),(-1.6,5.,.7,1.6),(4.,10.,.7,1.7))
    for inside in(0,1):
        r0=R-(1.0 if inside else 0); C=[]; h=.62
        for j in range(int(30/h)):
            n=round(TAU*r0/1.05); o=.5*(j%2); w=TAU/n
            for i in range(n):
                a0,a1=(i+o)*w,(i+o+1)*w; m=(a0+a1)/2
                if y0+(j+.7)*h>H(m)+.5*rnd(i*3+j): continue
                if any(abs(((m-c[0]+math.pi)%TAU)-math.pi)*r0<c[2]*.95 and c[1]<(j+.5)*h<c[1]+c[3] for c in win): continue
                C.append((a0*r0,a1*r0,j*h,(j+1)*h))
        f=lambda A,B,r0=r0,i=inside:np.stack([np.sin(A/r0)*(rad(B)-1.0*i),y0+B,np.cos(A/r0)*(rad(B)-1.0*i)],-1); p=quilt(f,C,(lambda P:-P*V(1,0,1)) if inside else (lambda P:P*V(1,0,1)),.09,.06,inside+3); q('stone',p,(-3,0,0),tint=dress(p,'stone',STONES,3,.5)*(.72 if inside else 1)*(1-.25*sm(20,13,p.v[:,1]))[:,None])
        q('stone_dark',sheet(90,1,lambda u,v,r0=r0,i=inside:(lambda a,h_:V(-3+math.sin(a)*(rad(h_)-i+(.09 if i else -.07)),y0+h_*1.,math.cos(a)*(rad(h_)-i+(.09 if i else -.07))))(u*TAU,v*(float(H(u*TAU))-y0-.35)),(0,0,1),True))
    n=46
    for i in range(n): # the broken edge: loose stones as thick as the wall
        a=(i+.5)/n*TAU; h=float(H(a)); k=rad(h-y0)-.5; [q('stone',stone((.78,.62*g.uniform(.6,1.2),1.25),i*3+j,3,.42,1.3),(-3+math.sin(a)*k,h-.25-.55*j,math.cos(a)*k),(g.uniform(-7,7),math.degrees(a)+g.uniform(-9,9),g.uniform(-9,9)),tint=hue('stone',STONES[(i+j)%5],g.uniform(.85,1.15))) for j in(0,1)]
    for c,b,w,h in win:
        k=rad(b)+.02; e=q.sub((-3+math.sin(c)*k,y0+b,math.cos(c)*k),math.degrees(c)); m=9; [e('stone_light',stone((.34,.42,.6),i,3,.4),(math.cos(t)*(w*.80),h-.3+math.sin(t)*w*.85,-.1),(0,0,math.degrees(t))) for i,t in enumerate(np.linspace(0,math.pi,m))]; e('stone_light',stone((w*2.1,.3,.8),4,3,.4),(0,-.1,0))
        if b==12.2: p=plate([(-w*.72,0),(w*.72,0)]+[(w*.72*math.cos(t),h-.55+w*.72*math.sin(t)) for t in np.linspace(0,math.pi,10)],.08,.01); p.extra=.85; e('village_window',p,(0,.05,-.55)); [e('iron',rope([(s,0,-.42),(s,h-.1,-.42)],.03)) for s in(-.25,.25)]
    # what is left of a hall: a wall that steps down, with the tracery of a window
    w=q.sub((1.4,12.6,2.0),0); hh=lambda a:7.6-1.05*np.maximum(a-3.5,0)-.5*np.sin(a*2.3)-.6*np.sin(a*5+1)*.6; C=[]
    for j in range(14):
        for i in range(12):
            a0=-.4+1.0*(i+.5*(j%2)); 
            if (j+.6)*.6<hh(a0+.5) and not(abs(a0+.5-4.2)<1.25 and 1.6<(j+.5)*.6<5.0-.6*abs(a0+.5-4.2)): C.append((a0,a0+1.0,j*.6,(j+1)*.6))
    for s in(1,-1): p=quilt(lambda A,B:np.stack([A,B,0*A],-1),C,(0,0,s),.09,.05,8+s); w('stone',p,(0,0,.45*s),tint=dress(p,'stone',STONES,5,.5))
    for c in C: w('stone_dark',slab((c[1]-c[0]+.02,c[3]-c[2]+.02,.86)),((c[0]+c[1])/2,(c[2]+c[3])/2,0))
    [w('stone_light',stone((.42,.5,1.0),i,3,.4),(4.2+math.cos(t)*1.45,3.6+math.sin(t)*1.7,0),(0,0,math.degrees(t))) for i,t in enumerate(np.linspace(0,math.pi,10))]; w('stone_light',rope([(4.2,1.6,0),(4.2,3.7,0)],.13)); [w('stone_light',rope([(4.2,3.6,0),(4.2+s*.35,4.2,0),(4.2+s*1.15,4.3,0)],.11)) for s in(-1,1)]
    # ivy
    P=[]; 
    for c,top_ in((3.6,13.),(.6,8.),(5.2,9.)):
        for k in range(150): t=g.uniform(0,1)**.8; a=c+g.normal(0,.10+.17*(1-t)); b=t*top_; r=rad(b)+.10; P.append((-3+math.sin(a)*r,y0+.6+b,math.cos(a)*r,g.uniform(0,6),g.uniform(.6,1.3),g.uniform(.6,1.2)))
    P=[p for p in P if p[1]<H(math.atan2(p[0]+3,p[2]))]; p=many(ball(.34,(1,.8,1),7,4,lambda v:v*(1+.2*np.sin(np.arange(len(v))*2.7))[:,None]),P); t=g.uniform(.65,1.2,len(P)); q('field_green',p,tint=np.outer(t[p.who]*(.6+.5*sm(-.2,.25,p.own[:,1])),hue('field_green','56713f')))
    for i in range(16): a,b=g.uniform(-9,14),g.uniform(4.5,10); X,Z=RUIN[0]+a,RUIN[1]+b*(1 if i%4 else -1); T.put('stone',stone((g.uniform(.8,1.9),g.uniform(.6,1.1),g.uniform(.7,1.3)),i+60,4,.5,1.4),(X,gy(X,Z)+.18,Z),(g.uniform(-14,14),g.uniform(0,360),g.uniform(-14,14)),tint=dress_one(i))
def dress_one(i): return hue('stone',STONES[i%5],.85+.3*rnd(i))
def mill(T):
    # a foot of field stones, a white tower, a gallery, a shingled cap like an onion
    q=At(T,(MILL[0],gy(*MILL),MILL[1])); wc='ddd0b2'; R=5.0; f=lambda A,B:np.stack([np.sin(A/R)*(5.47-.178*B),B,np.cos(A/R)*(5.47-.178*B)],-1); p=quilt(f,[c for c in courses(TAU*R,3.6,.80,.45,3) if not(abs((c[0]+c[1])/2)<1.05 and c[2]>1.1)],lambda P:P*V(1,0,1),.07,.05,3); q('stone_dark',lathe([(5.2,-1.6),(5.18,0),(4.75,2.3),(0,2.4)],0,28),(0,0,0)); q('stone',p,(0,-1.2,0),tint=dress(p,'stone',STONES,3,.4))
    q('cream',lathe([(4.75,2.3),(4.3,4.5),(3.75,8),(3.3,11),(3.1,13),(0,13)],30,32),tint=lambda p:hue('cream',wc)*(.82+.32*noise3(p*V(.9,.5,.9),4)-.10*sm(4,2.3,p[:,1]))[:,None]); q('wood_dark',hoop(3.25,.22,32),(0,12.8,0))
    prof=[(3.70,0),(3.72,.55),(3.45,1.7),(2.7,3.1),(1.5,4.2),(.55,4.9),(.14,5.8)]; Q=spline([(r,y,0) for r,y in prof],40)[::-1]; g=lambda A,t:(lambda r,y:np.stack([np.sin(A/3.7)*r,12.7+y,np.cos(A/3.7)*r],-1))(np.interp(t,np.linspace(0,1,len(Q)),Q[:,0]),np.interp(t,np.linspace(0,1,len(Q)),Q[:,1])); p=shingles(g,TAU*3.7,17,lambda P:P*V(1,0,1)+V(0,.4,0),.46,6); q('clay',p,tint=dress(p,'clay',TILES[0][1],6,.12)); q('wood',lathe([(3.55,12.65),(3.3,14.3),(1.4,16.7),(.1,18.3)],24,20),tint=.5); q('brass',ball(.26,seg=12,rings=8),(0,18.7,0)); q('brass',rope([(0,18.7,0),(0,19.7,0)],.04)); q('brass',plate([(0,0),(.9,.12),(.7,.25),(.9,.38),(0,.3)],.04,.008),(0,19.3,0),(0,25,0))
    for i in range(30): a=(i+.5)/30*TAU; e=q.sub((0,0,0),math.degrees(a)); beam(e,(1.02,.11,1.75),(0,4.62,5.02),h=('9a7a58','8a6c4e')[i%2],seed=i)
    q('wood',hoop(5.75,.085,40),(0,5.72,0),tint=hue('wood','b0906a')); q('wood',hoop(5.75,.05,40),(0,5.22,0),tint=hue('wood','b0906a'))
    for i in range(18): a=i/18*TAU; q('wood',rope([(math.sin(a)*5.75,4.6,math.cos(a)*5.75),(math.sin(a)*5.75,5.8,math.cos(a)*5.75)],.075),tint=hue('wood','a08058'))
    for i in range(10): a=(i+.5)/10*TAU; q('wood_dark',rope([(math.sin(a)*4.45,2.9,math.cos(a)*4.45),(math.sin(a)*5.6,4.5,math.cos(a)*5.6)],.13))
    door(q.sub((0,0,5.02)),0,.15,1.5,2.4,'8b4a3f',BEAM[1],4); w=lambda a,y,r,s,who:window(q.sub((math.sin(a)*r,0,math.cos(a)*r),math.degrees(a)),0,y,s,s*1.25,who,None,2 if y<8 else 0,BEAM[1],int(y)); w(0.,7.7,3.86,.95,.85); w(math.pi/2,7.4,3.88,.85,.5); w(-math.pi/2,7.4,3.88,.85,.55); w(0.,10.6,3.42,.72,.3); w(1.0,3.6,4.55,.8,.6); w(-1.1,3.6,4.55,.8,.62); q('wood_dark',rope([(0,13.2,2.0),(0,13.2,4.6)],.34))
    sacks(q,2.5,5.7,1,3); cart(q,-4.6,6.2,115,'sacks',0,5); e=q.sub((4.9,0,4.0),-30); e('stone',lathe([(0,-.17),(.85,-.17),(.9,0),(.85,.17),(.16,.17),(.16,-.1),(0,-.1)],0,20),(0,.86,0),(76,0,0))
def watchtower(T):
    x,z=HILLS[3][:2]; q=At(T,(x,gy(x,z)-.1,z)); R=2.8; f=lambda A,B:np.stack([np.sin(A/R)*(3.0-.045*B+.3*np.exp(-B)),B,np.cos(A/R)*(3.0-.045*B+.3*np.exp(-B))],-1); H=9.4; p=quilt(f,[c for c in courses(TAU*R,H+1,.85,.52,9) if not(abs((c[0]+c[1])/2)<.95 and 1.2<c[2]<3.4)],lambda P:P*V(1,0,1),.07,.055,9); q('stone_dark',lathe([(3.2,-1.4),(2.95,0),(2.55,H),(0,H)],0,24)); q('stone',p,(0,-1,0),tint=dress(p,'stone',STONES,9,.45))
    door(q.sub((0,0,3.0)),0,.4,1.2,2.2,'56688a',BEAM[1],6); [window(q.sub((math.sin(a)*2.84,0,math.cos(a)*2.84),math.degrees(a)),0,h,.55,.9,.2,None,0,BEAM[1],1) for a,h in((1.7,4.6),(3.6,6.),(-1.2,6.6))]
    for i in range(16): a=(i+.5)/16*TAU; q('wood_dark',rope([(math.sin(a)*2.6,H-1.1,math.cos(a)*2.6),(math.sin(a)*3.45,H,math.cos(a)*3.45)],.10))
    q('wood',lathe([(0,H),(3.7,H),(3.72,H+.18),(0,H+.18)],0,28),tint=hue('wood','7a5a40'))
    for i in range(30):
        a=(i+.5)/30*TAU; e=q.sub((math.sin(a)*3.55,0,math.cos(a)*3.55),math.degrees(a)); beam(e,(.70,1.15,.10),(0,H+.72,0),h=('8a6a4c','7a5a40','94704e')[i%3],seed=i)
        if i%5==0: beam(e,(.20,2.6,.20),(0,H+1.4,-.05),h=BEAM[1],seed=i)
    q('wood',hoop(3.58,.09,32),(0,H+1.32,0),tint=hue('wood','6a4c38')); cone(q,4.3,H+2.6,4.0,4,12); q('iron',rope([(0,H+6.3,0),(0,H+8.6,0)],.05)); q('amber',sheet(8,3,lambda u,v:V(u*2.1,(1-u*.55)*(v-.5)*.9+.12*math.sin(u*6),.18*math.sin(u*7)),(0,0,1),True),(.03,H+8.0,0),(0,35,0),tint=hue('amber','b8506a' if False else 'c98a3a')); lantern(q,(0,H+2.35,0),.32); logs(q,-3.9,1.2,80,2.2,4,0,2)
def circle_of_stones(T):
    # nine of them, no two alike; two still carry a third, one has lain down
    x,z=HILLS[1][:2]; g=dice(21); R=9.2
    def menhir(s,seed,k=1.):
        p=stone(s,seed,9,.45,1.6); o=seed*3.1; p.v=p.v*(1+.10*(noise3(p.v*.9+o,3)-.5)*2)[:,None]*np.stack([1-.26*sm(-.2,.5,p.v[:,1]/s[1]),np.ones(len(p.v)),1-.18*sm(-.2,.5,p.v[:,1]/s[1])],1); up=p.v[:,1]/s[1]+.5
        c=np.tile(hue('stone',('b8ac98','a59a8c','c6baa2')[seed%3]),(len(p.v),1))*(.72+.5*noise3(p.v*1.6+o,4))[:,None]; c=mix(c,np.tile(hue('stone','5f6b3a'),(len(c),1)),.85*sm(.45,.68,noise3(p.v*1.1+o,5)+.30*(.5-up))); c=mix(c,np.tile(hue('stone','c9b878'),(len(c),1)),.6*sm(.70,.78,noise3(p.v*3.1+o,7))); return p,c
    for i in range(9):
        a=(i if i!=4 else 3.56)/9*TAU+.2; r=R+g.uniform(-.4,.4); X,Z=x+math.sin(a)*r,z+math.cos(a)*r; h=g.uniform(4.2,6.2); s=(g.uniform(1.9,2.7),h,g.uniform(1.1,1.5))
        if i in(3,4): h=4.6; s=(1.6,h,1.4); r=R
        p,c=menhir(s,i+90)
        if i==7: T.put('stone',p,(X,gy(X,Z)+.45,Z),rot(0,math.degrees(a)+20,0)@rot(84,0,0),tint=c); continue
        T.put('stone',p,(X,gy(X,Z)+h/2-.5,Z),(g.uniform(-5,5),math.degrees(a),g.uniform(-5,5)) if i not in(3,4) else (0,math.degrees(a),0),tint=c)
    a=3.28/9*TAU+.2; r=R*.98; X,Z=x+math.sin(a)*r,z+math.cos(a)*r; p,c=menhir((5.6,1.25,1.75),102); T.put('stone',p,(X,gy(X,Z)+4.55,Z),(0,math.degrees(a),2),tint=c); p,c=menhir((2.6,.9,1.7),103); T.put('stone',p,(x,gy(x,z)+.3,z),(0,30,3),tint=c)
    for i in range(8): X,Z=x+g.uniform(-4,4),z+g.uniform(-4,4); T.put('red_cap' if i%2 else 'cream',ball(.10,(1,.6,1),7,4),(X,gy(X,Z)+.22,Z)); T.put('cream',rope([(X,gy(X,Z),Z),(X,gy(X,Z)+.2,Z)],.03))
def land():
    T=Hero('valley_land'); T.reach=.9
    for i,f in enumerate(FIELDS): field(T,*f,i)
    rng=dice(4); stacks(T,FIELDS,rng); [scarecrow(T,FIELDS[k][0]+2,FIELDS[k][1]+1,a) for k,a in((2,30),(1,10),(7,-20))]; shoreside(T); drape(T)
    bridge(T); [farm(T,*f) for f in FARMS[:2]]; [paddock(T,*p) for p in PADDOCKS if p[1]<0]; ruin(T); mill(T); dock(T); place('room/valley','Land','valley_land')
    S=Hero('mill_sails',group='sails'); q=At(S,(0,0,0)); q('wood_dark',ball(.75,seg=16,rings=10)); q('brass',ball(.34,seg=12,rings=8),(0,0,.62))
    for i in range(4):
        g=i*90+17; w=At(S,(0,0,0)); R=rot(0,0,g)
        def p(m,a,b,c,rad,t=None,R=R): S.put(m,rope([R@V(*a),R@V(*b)],rad),tint=t)
        p('wood_dark',(0,0,0),(0,10.2,0),0,.17)
        for k in range(9): y=2.2+k*.95; p('wood_light',(-.25,y,.05),(2.15,y,.05),0,.055)
        p('wood_light',(2.12,2.1,.05),(2.12,9.9,.05),0,.075); p('wood_light',(1.05,2.1,.05),(1.05,9.9,.05),0,.05)
        S.put('cream',sheet(8,20,lambda u,v,R=R:R@V(.12+1.95*u,2.4+7.3*v-.25*math.sin(u*math.pi),.12+.30*math.sin(u*math.pi)*(.75+.25*math.sin(v*math.pi*4))),R@V(0,0,1),True),tint=lambda p:.86+.24*noise3(p*1.2,i))
    place('room/valley','Mill/Sails','mill_sails')
    B=Hero('valley_boat',group='boat'); q=At(B,(0,.3,0)); hull=lambda u,v:V(1.15*math.sin((v-.5)*math.pi)*math.sin(min(max(u,.0),1)*math.pi)**.55*1.0,-.35+.95*abs(v-.5)**1.6*2.2+.35*(2*u-1)**2,(u-.5)*5.8); q('wood',sheet(22,12,hull,(0,-1,0),True)); 
    for v in(0,1): q('wood_light',rope([hull(u,v) for u in np.linspace(0,1,20)],.075))
    q('wood_dark',rope([(0,-.2,.6),(0,5.4,.5)],.09)); q('cream',sheet(12,14,lambda u,v:V(.55*math.sin(u*math.pi)*math.sin(v*math.pi*.9),.9+4.1*v,.55-(.1+2.4*(1-v))*u),(1,0,0),True)); q('amber',plate([(0,0),(.9,.2),(0,.45)],.03,.005),(0,5.0,.5),(0,90,0)); q('wood',slab((1.6,.1,.4)),(0,.15,-1.4)); place('room/valley','Boat','valley_boat',stay=True)
    C=Hero('valley_none',group='none'); C.put('stone_dark',ball(.05,seg=6,rings=4),(-60,17,-205)); place('room/valley','Chimneys','valley_none')
def balloon():
    B=Hero('balloon',group='balloon'); B.reach=1.0; prof=[(0,9.3),(1.6,9.18),(3.7,8.4),(5.6,6.7),(6.9,4.2),(7.35,1.6),(6.95,-1.2),(5.75,-4.1),(4.0,-6.9),(2.35,-8.9),(1.75,-9.6)]; P=spline([(r,y,0) for r,y in prof],44); n=16; S=10
    for k in range(n):
        rows=[]; mat='balloon_glow' if k%2 else 'balloon_cream'
        for r,y,_ in P:
            r=max(r,.001); a=(k+np.linspace(0,1,S+1))/n*TAU; puff=1+.042*np.sin(np.linspace(0,1,S+1)*math.pi)*sm(.2,2.5,r); rows.append(np.stack([np.sin(a)*r*puff,np.full(S+1,y),np.cos(a)*r*puff],1))
        R=np.array(rows); B.put(mat,sheet(len(R)-1,S,lambda u,v:R[round(u*(len(R)-1)),round(v*S)],(math.sin((k+.5)/n*TAU),0,math.cos((k+.5)/n*TAU))),tint=lambda p:.80+.30*sm(-9,8,p[:,1])+.10*noise3(p*.6,k))
    at=lambda a,y,o=.12:(lambda r:V(math.sin(a)*(r+o),y,math.cos(a)*(r+o)))(np.interp(-y,-P[:,1],P[:,0]))
    for k in range(n): a=k/n*TAU; B.put('amber',rope([at(a,y,.02) for y in P[2:,1]],.055))
    for y0,w in((1.9,.62),(-3.4,.42)): # painted bands of cloth that follow the bulges
        def band(u,v,y0=y0,w=w): f=(u*n)%1; y=y0+(v-.5)*2*w; r=np.interp(-y,-P[:,1],P[:,0])*(1+.042*math.sin(f*math.pi))+.05+.05*math.sin(v*math.pi); return V(math.sin(u*TAU)*r,y,math.cos(u*TAU)*r)
        B.put('plum',sheet(160,5,band,(0,0,1),True)); [B.put('amber',rope([band(u,v) for u in np.linspace(0,1,161)],.085)) for v in(0,1)]
    for k in range(8):
        a=(k+.5)/8*TAU; c=at(a,4.9,.32); nrm=unit(V(math.sin(a),.50,math.cos(a))); R=np.stack([V(math.cos(a),0,-math.sin(a)),np.cross(nrm,V(math.cos(a),0,-math.sin(a))),nrm],1); B.put('amber',plate(crescent(.95) if k%2 else star(1.0,5,.42),.10,.03),c,R)
    B.put('plum',shell([(1.80,-9.5),(1.95,-10.2),(1.88,-10.2),(1.74,-9.5),(1.80,-9.5)],0,48,lambda v,g:v+V(0,1,0)*(.16*np.abs(np.sin(g*8))*sm(-9.9,-10.2,v[:,1]))[:,None])); B.put('amber',hoop(1.80,.07,40),(0,-9.55,0))
    # basket: woven, with a padded rim, sandbags, and somebody's lunch
    def weave(v,g): r=np.hypot(v[:,0],v[:,2]); k=1+.028*np.sin(g*20+np.floor((v[:,1]+20)/.17)*math.pi)*sm(.4,.9,r); c=np.abs(np.sin(g*2))**4*.0; return np.stack([v[:,0]*k,v[:,1],v[:,2]*k],1)
    B.put('leather',lathe([(0,-14.6),(1.0,-14.6),(1.16,-14.5)]+[(1.16+.16*t+.012*(i%2),-14.5+1.75*t) for i,t in enumerate(np.linspace(0,1,24))]+[(1.22,-12.75),(1.05,-14.35),(0,-14.35)],0,60,weave),tint=lambda p:.85+.35*noise3(p*V(7,3,7),1)); B.put('plum',hoop(1.32,.14,48),(0,-12.72,0)); B.put('wood_dark',hoop(1.18,.07,40),(0,-14.5,0))
    for k in range(8): a=k/8*TAU; B.put('rope',rope([(math.sin(a)*1.28,-12.7,math.cos(a)*1.28),(math.sin(a)*1.5,-11.2,math.cos(a)*1.5),(math.sin(a)*1.78,-9.6,math.cos(a)*1.78)],.035,6))
    for k in range(6): a=(k+.5)/6*TAU; B.put('sage',lathe([(0,0),(.17,.03),(.20,.25),(.12,.42),(.06,.46),(.10,.52),(0,.52)],12,12),(math.sin(a)*1.48,-13.75,math.cos(a)*1.48)); B.put('rope',rope([(math.sin(a)*1.46,-13.25,math.cos(a)*1.46),(math.sin(a)*1.36,-12.7,math.cos(a)*1.36)],.025))
    B.put('copper',lathe([(0,0),(.26,.0),(.30,.2),(.20,.42),(.24,.52),(.18,.52),(.14,.2),(0,.2)],14,18),(0,-11.6,0)); [B.put('iron',rope([(s*.25,-11.55,0),(s*1.30,-12.65,0)],.04)) for s in(-1,1)]
    # the traveler, in a cap and a long scarf
    B.put('slate',lathe([(0,-14.2),(.36,-14.1),(.38,-13.2),(.26,-12.6),(.12,-12.45),(0,-12.45)],16,16),(.35,0,.25)); B.put('skin',ball(.24,seg=16,rings=10),(.35,-12.22,.25)); B.put('leather',lathe([(.27,0),(.25,.10),(.16,.22),(0,.26)],10,16),(.35,-12.18,.25)); B.put('red_cap',hoop(.17,.08,16),(.35,-12.46,.25)); B.put('red_cap',rope([(.35,-12.45,.05),(.2,-12.5,-.6),(.35,-12.55,-1.2),(.15,-12.35,-1.9)],.07,12)); B.put('slate',rope([(.60,-12.75,.30),(.90,-12.55,.50),(1.20,-12.55,.55)],.09,6))
    place('room/valley','Balloon/Model','balloon')
def bird():
    # flies toward -Z; the shader lifts whatever is far from the middle. Wings and tail are closed sheets whose hem is
    # cut into feathers: single quills lay too far apart, and most of them were gone after slim.py
    B=Hero('valley_bird'); body=join(.03,ell((0,0,.02),(.075,.07,.26)),ell((0,.03,-.22),(.058,.055,.075)),cap((0,.0,.22),(0,.005,.42),.045,.03)); q=skin(lambda p:body(p),(-.12,-.1,-.36),(.12,.13,.48),.018); G=lin('4a4658')/FE_; W=lin('b9b2b8')/FE_
    B.put('feather',q,tint=lambda p:mix(G,W,sm(.0,-.05,p[:,1]))); B.put('amber',lathe([(0,.10),(.012,.04),(.022,0),(0,0)],10,12),(0,.03,-.285),(-90,0,0))
    def vane(N,root,way,L,deep,shade,under,lift=0.,nv=6):
        # N feathers side by side: root(u), way(u) and length L(u) along the hem, deep(u) how far they part at the tips
        nu=N*6; k=lambda u:abs(2*((u*N)%1)-1) if u<1 else 1.
        def at(u,v): l=L(u)*v; return root(u)+way(u)*l*(1-deep(u)*k(u)**2)+V(0,lift+.010*(1-k(u))*v-.16*l*v,0)
        p=sheet(nu,nv,at,(0,1,0),True); n=len(p.v)//2; p.v=p.v+p.n*.004
        C=np.array([(.80+.30*(1-k(i/nu)))*(1.08 if int(i/6)%2 else .92)*(1-.25*(j/nv)**3) for i in range(nu+1) for j in range(nv+1)])
        top=np.outer(C*shade,G); below=mix(G,W,under)[None]*C[:,None]*np.ones((1,3)); B.put('feather',p,tint=np.concatenate([top,below])); assert n==len(C)
    for s in(-1,1):
        arm=lambda u,s=s:V(s*(.03+.68*u),.018+.02*math.sin(u*math.pi),-.06-.13*math.sin(min(u/.42,1)*math.pi/2)+.19*max((u-.42)/.58,0)**1.5)
        fan=lambda u,s=s:V(s*math.sin(math.radians(3+70*u**1.9)),0,math.cos(math.radians(3+70*u**1.9)))
        vane(13,arm,fan,lambda u:.33+.06*math.sin(u*math.pi)-.02*u,lambda u:.10+.40*float(sm(.50,1,u)),1.,.35)
        vane(10,arm,fan,lambda u:.17-.05*u,lambda u:.22,1.45,.55,.011,3)
        B.put('feather',rope([arm(u) for u in np.linspace(0,1,24)],lambda t:.030-.020*t),tint=G*1.2)
    vane(7,lambda u:V((u-.5)*.05,.006,.33),lambda u:V(math.sin((u-.5)*1.25),0,math.cos((u-.5)*1.25)),lambda u:.33-.05*math.sin(u*math.pi),lambda u:.22,1.05,.3)
FE_=V(.1470,.1470,.2140)
def south():
    # the land behind the tower, which used to be missing: farms, a second wood, hills
    T=Hero('valley_south'); T.reach=.9
    for i,f in enumerate(SOUTH): field(T,*f,i+30)
    rng=dice(12); [scarecrow(T,SOUTH[k][0]+2,SOUTH[k][1]-1,a) for k,a in((1,190),(5,160))]; stacks(T,SOUTH,rng); drape(T)
    [farm(T,*f) for f in FARMS[2:]]; [paddock(T,*p) for p in PADDOCKS if p[1]>0]; circle_of_stones(T); watchtower(T)
if __name__=='__main__':
    for n in('village','land','balloon','bird','south'):
        if not WHO or n in WHO: globals()[n]()
    finish('valley')
