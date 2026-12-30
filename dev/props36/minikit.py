# Tiny buildings, trees and creatures, for the world in the jar and the little land under its dome: one look for both.
# A Site is a place with a size of its own; shapes are described in its units, colors are '#hex' or functions of the
# points of the shape. All paint, no materials of the game: the shaders of the two draw the color as it is.
from kit86 import *
def dy(h,k=1.): return np.minimum(lin(h)*2*k,1.97)
def fl(h,k=1.): c=dy(h,k); return lambda p:np.tile(c,(len(p),1))
def gr(h,h2,s=6.,seed=0,k=.25,squash=(1,1,1)):
    a,b=lin(h)*2,lin(h2)*2
    return lambda p:np.minimum(mix(np.tile(a,(len(p),1)),np.tile(b,(len(p),1)),sm(.25,.75,noise3(p*V(*squash)*s,seed)))*(1-k/2+k*noise3(p*s*3.1,seed+5))[:,None],1.97)
class Site:
    def __init__(s,H,mat,pos=(0,0,0),R=None,k=1.,lights=None,lmat=None): s.H=H; s.mat=mat; s.pos=V(*pos); s.R=np.eye(3) if R is None else (R if isinstance(R,np.ndarray) else rot(*R)); s.k=k; s.L=lights; s.lmat=lmat
    def add(s,shape,c,pos=(0,0,0),r=None,k=1.,H=None,mat=None):
        R=np.eye(3) if r is None else (r if isinstance(r,np.ndarray) else rot(*r)); q=at(shape,pos,R,k); t=c if not isinstance(c,str) else gr(c,c)
        t=t(shape.v)
        for w in('extra','lay'):
            if getattr(shape,w,None) is not None: setattr(q,w,shape.extra if w=='extra' else shape.lay@R.T)
        return (H or s.H).put(mat or s.mat,q,s.pos,s.R,s.k,tint=t)
    def light(s,shape,pos=(0,0,0),r=None,k=1.):      # a lit window: its paint glows by itself where the shader knows about that
        shape.extra=np.zeros(len(shape.v)); return s.add(shape,fl('ffc96a'),pos,r,k,s.L,s.lmat)
    def at(s,pos,r=None,k=1.): R=np.eye(3) if r is None else (r if isinstance(r,np.ndarray) else rot(*r)); return Site(s.H,s.mat,s.pos+s.R@(V(*pos)*s.k),s.R@R,s.k*k,s.L,s.lmat)
def post(a,b,w,q=8): return sweep([a,(np.array(a,float)+np.array(b,float))/2,b],lambda t:boxy(w,w,q,5.),0)
WOOD_,WOOD2='6b432a','8f6240'
def window(S,pos,yaw,w=.20,h=.24,shut=None,box=False):
    q=S.at(pos,(0,yaw,0)); q.light(block((w,h,.02),.6),(0,0,.012))
    for a,b in(((-w/2,-h/2),(-w/2,h/2)),((w/2,-h/2),(w/2,h/2)),((-w/2,h/2),(w/2,h/2)),((-w/2-.03,-h/2),(w/2+.03,-h/2))): q.add(post((*a,.02),(*b,.02),.038,8),gr(WOOD_,WOOD2,9))
    q.add(post((0,-h/2,.024),(0,h/2,.024),.018,6),WOOD_); q.add(post((-w/2,0,.024),(w/2,0,.024),.018,6),WOOD_)
    if shut:
        for s in(-1,1): q.add(block((w*.52,h*1.06,.022),1.),gr(shut,shut,9,1,.5,(1,.2,1)),(s*(w*.5+w*.30),0,.022)); [q.add(block((w*.44,.018,.010),1.),fl(shut,1.35),(s*(w*.5+w*.30),y*h*.3,.036)) for y in(-1,1)]
    if box:
        q.add(block((w*1.25,.055,.075),1.),gr(WOOD_,WOOD2,9),(0,-h/2-.045,.055)); rng=np.random.default_rng(int(abs(pos[0])*999)+3)
        for i in range(9): q.add(ball(.021,(1,1,1),8,6),fl(('c8473f','e8b04a','d88ab0','6f9a4a','5f8a42')[i%5]),(-w*.55+i*w*.137,-h/2-.004+rng.uniform(-.006,.012),.055+rng.uniform(-.018,.022)))
def shingles(hx,L,rows,h,h2,seed=0,sag=.0,over=.0,cols=12,step=.026,thick=.05):
    # one slope: from the ridge (v 0) down along +Z, facing +Y; rows lap over each other
    def f(u,v):
        t=v*rows; i=min(int(t),rows-1); w=t-i; x=(u-.5)*2*hx*(1+over*v); y=thick/2+step*w-.0-sag*math.sin(u*PI)*(1-v)**1.2; return V(x+.012*math.sin(i*2.3+seed),y,v*L)
    vs=[]; 
    for i in range(rows):
        for w in(.02,.55,.995): vs.append((i+w)/rows)
    nu=cols*3; p=[[f(a/nu,v) for v in [0]+vs+[1.]] for a in range(nu+1)]; q=sheet(nu,len(vs)+1,lambda u,v:p[int(round(u*nu))][int(round(v*(len(vs)+1)))],(0,1,0))
    a,b=lin(h)*2,lin(h2)*2
    def c(p):
        z=np.clip(p[:,2]/L,0,.9999)*rows; i=np.floor(z); w=z-i; x=p[:,0]/(2*hx)*cols+.5*(i%2)+.21*np.sin(i*3.1); j=np.floor(x); e=np.abs(x-j-.5)*2
        n=np.modf(np.abs(np.sin(i*12.99+j*78.23+seed)*4375.8))[0]; r=mix(np.tile(a,(len(p),1)),np.tile(b,(len(p),1)),n); return np.minimum(r*(.62+.50*w)[:,None]*(1-.45*sm(.80,1.,e))[:,None],1.97)
    q.look=c; return q
def cottage(S,roof=('8a3f34','b5604a'),wall='ead9b4',seed=0,shut='4f7a78',high=.62,thatch=False,ivy=True):
    # one unit wide, the door looks to +Z
    rng=np.random.default_rng(seed+5); D_=.74; k=high
    S.add(stone((1.06,.16,.82),seed,7,.5,.5),gr('8a8290','aaa2ac',9,seed),(0,.05,0)); w=block((1.,k,D_),2.4); w.v=w.v+np.stack([.012*np.sin(w.v[:,1]*6+seed),0*w.v[:,0],.010*np.sin(w.v[:,0]*5+seed)],1); S.add(w,gr(wall,wall,5,seed,.30),(0,k/2+.08,0)); y1=k+.08; pitch=43; rise=(D_/2+.02)*math.tan(math.radians(pitch))
    S.add(plate([(-D_/2,0),(D_/2,0),(0,rise-.02)],.96,.01),gr(wall,wall,5,seed+1,.30),(-.48,y1-.01,0),(0,90,0))
    beam=gr('5a3822','7e5534',8,seed)
    for sx in(-1,1):
        for sz in(-1,1): S.add(post((sx*.485,.08,sz*(D_/2-.012)),(sx*.485,y1,sz*(D_/2-.012)),.062),beam)
        S.add(post((sx*.492,y1,-D_/2),(sx*.492,y1,D_/2),.055),beam); S.add(post((sx*.495,y1,-D_/2+.02),(sx*.495,y1+rise-.03,0),.048),beam); S.add(post((sx*.495,y1,D_/2-.02),(sx*.495,y1+rise-.03,0),.048),beam); S.add(post((sx*.495,y1,0),(sx*.495,y1+rise-.05,0),.042),beam)
        S.light(ball(.052,(.25,1,1),14,10),(sx*.500,y1+rise*.42,.07)) if sx>0 else None
    for sz in(-1,1): S.add(post((-.5,y1-.01,sz*(D_/2)),(.5,y1-.01,sz*(D_/2)),.056),beam); S.add(post((-.48,.11,sz*(D_/2-.004)),(.48,.11,sz*(D_/2-.004)),.045),beam)
    for a,b in(((-.44,.14),(-.30,y1-.04)),((.45,.14),(.34,y1-.04))): S.add(post((*a,D_/2+.002),(*b,D_/2+.002),.040),beam)
    L=(D_/2+.13)/math.cos(math.radians(pitch))
    for s in(-1,1):
        q=shingles(.60,L,7 if not thatch else 4,roof[0],roof[1],seed,.035,.02,12 if not thatch else 30,.030 if not thatch else .045); S.add(q,q.look,(0,y1+rise+.012,0),rot(0,0 if s>0 else 180,0)@rot(pitch,0,0))
        S.add(at(block((1.17,.030,L-.01),1.),(0,-.006,L/2)),beam,(0,y1+rise-.004,0),rot(0,0 if s>0 else 180,0)@rot(pitch,0,0))
        S.add(post((s*.585,y1+rise+.005,0),(s*.585,y1+rise-L*math.sin(math.radians(pitch)),L*math.cos(math.radians(pitch))),.045),beam); S.add(post((s*.585,y1+rise+.005,0),(s*.585,y1+rise-L*math.sin(math.radians(pitch)),-L*math.cos(math.radians(pitch))),.045),beam)
    S.add(cord([(-.62,y1+rise+.055,0),(-.2,y1+rise+.030,0),(.2,y1+rise+.026,0),(.62,y1+rise+.058,0)],.040,24,10),gr(roof[0],roof[0],12,seed))
    # chimney, door, windows
    c=S.at((.30,y1+rise*.52,-.12)); 
    for i in range(5): c.add(stone((.17-.004*i,.095,.16),seed*7+i,5,.5,.7),gr('8a7f86','aa9c9c',14,i),(.004*math.sin(i*3),.045+.088*i,0),(0,i*7,0))
    c.add(block((.215,.040,.205),1.6),gr('756c78','8f8690',9),(0,.50,0)); c.add(lathe([(0,0),(.050,0),(.044,.09),(.054,.10),(.050,.115),(.030,.112),(0,.05)],0,14),gr('a8583c','c27a52',9),(0,.52,0))
    d=S.at((.16,.08,D_/2)); a=[(-.095,0),(.095,0),(.095,.27)]+[(.095*math.cos(g),.27+.095*math.sin(g)) for g in np.linspace(.3,PI-.3,9)]+[(-.095,.27)]; d.add(plate(a,.022,.004),gr('5f3a24','85572f',16,seed,.5,(3,.3,1))); d.add(cord([(-.112,0,.02),(-.112,.27,.02)]+[(.112*math.cos(PI-g),.27+.112*math.sin(g),.02) for g in np.linspace(.4,PI-.4,8)]+[(.112,.27,.02),(.112,0,.02)],.022,40,8),gr('8f8690','aaa2ac',14)); d.add(ball(.013,(1,1,1),8,6),'d9a94a',(.055,.17,.03)); d.add(stone((.32,.055,.16),seed+3,5,.6,.6),gr('9a9099','b8aeb2',12),(0,-.055,.085))
    window(S,(-.24,.45,D_/2),0,.21,.21,shut,True); window(S,(-.5,.44,.02),-90,.19,.21,shut,False); window(S,(.0,.46,-D_/2),180,.19,.21,shut,False)
    if ivy:
        for i in range(34): t=rng.uniform(0,1); y=.10+t*.62; S.add(ball(rng.uniform(.030,.052),(1,1,.6),8,6),gr('4f7a38','7a9a48',30,i),(.42+rng.uniform(-.10,.09)*(1-t*.5),y,D_/2+.02+rng.uniform(0,.02)))
def pine(S,seed=0,c=('2f5a40','5a8a58')):
    # one unit high
    rng=np.random.default_rng(seed); S.add(cord([(0,-.05,0),(.01,.2,0),(0,.5,0)],lambda t:.045*(1-.5*t),6,8),gr('5a3a26','75502f',12)); n=5
    for i in range(n):
        t=i/(n-1); r=.30*(1-.70*t); y=.15+.62*t*1.0; h=.30-.07*t; ph=rng.uniform(0,6)
        def w(q,g,r=r,ph=ph): l=np.hypot(q[:,0],q[:,2])/r; z=1+.13*np.sin(g*8+ph)*sm(.4,1,l); return np.stack([q[:,0]*z,q[:,1]-.045*sm(.5,1,l)*(1+.7*np.sin(g*8+ph)),q[:,2]*z],1)
        S.add(lathe([(0,0),(r*.86,0),(r,.018),(r*.62,h*.34),(r*.28,h*.72),(.004,h),(0,h)],0,20,w),lambda p,r=r,h=h:mix(dy(c[0],.75)[None],dy(c[1],1.1)[None],sm(-.05,h*.8,p[:,1]+.25*(np.hypot(p[:,0],p[:,2])-r*.5))),(rng.uniform(-.012,.012),y,rng.uniform(-.012,.012)),(rng.uniform(-3,3),0,rng.uniform(-3,3)))
def broad(S,seed=0,c=('4f7a35','93b052')):
    # a round tree with boughs, one unit high
    rng=np.random.default_rng(seed); S.add(cord([(0,-.05,0),(.02,.2,.01),(-.01,.55,0)],lambda t:.055*(1-.4*t)+.02*(1-t)**6,10,9),gr('5a3a26','7a5636',12))
    for a in(.4,2.5,4.4): S.add(cord([(0,.33,0),(math.sin(a)*.12,.47,math.cos(a)*.12),(math.sin(a)*.18,.58,math.cos(a)*.18)],lambda t:.028*(1-.5*t),6,7),gr('5a3a26','7a5636',12))
    P=[(0,.76,0,.21)]+[(math.sin(a)*.19,.60+.07*math.sin(a*2.7+seed),math.cos(a)*.19,rng.uniform(.145,.18)) for a in np.arange(6)/6*TAU+rng.uniform(0,1)]; f=join(.05,*[ell(q[:3],(q[3],q[3]*.88,q[3])) for q in P]); b=push(f,lambda p:.030*(noise3(p*15,seed)-.5)+.013*(noise3(p*36,seed+2)-.5))
    S.add(skin(b,(-.45,.36,-.45),(.45,1.06,.45),.030),lambda p:np.minimum(mix(dy(c[0],.75)[None],dy(c[1],1.15)[None],np.clip(.05+1.25*(p[:,1]-.46)/.5+.7*(noise3(p*24,seed+4)-.5),0,1)),1.97))
def tower(S,seed=0,wall=('8a8096','b0a6b4'),roof=('5a2f78','8a55a8'),lean=.10,rows=9):
    # the wizard's: one unit from the ground to the eaves of the hat, its tip at about 1.9. The door of its balcony looks to +Z
    bw=lambda y:.235-.055*sm(0,.45,y)+.055*sm(.80,.94,y)
    def masonry(p):
        a=np.arctan2(p[:,0],p[:,2]); r=np.floor(p[:,1]*15); t=a/TAU*13+.5*(r%2); j=np.floor(t); e=np.minimum(np.abs(t-j),1-np.abs(t-j))*2; h=np.abs(p[:,1]*15-r-.5)*2; n=np.modf(np.abs(np.sin(r*12.99+j*78.2+seed)*4375.8))[0]
        c=mix(np.tile(dy(wall[0]),(len(p),1)),np.tile(dy(wall[1]),(len(p),1)),n)*(.86+.28*noise3(p*22,3))[:,None]; return np.minimum(c*(1-.42*np.maximum(sm(.16,.05,e),sm(.80,.95,h)))[:,None],1.97)
    ys=np.linspace(0,1.,76); S.add(lathe([(0,-.06),(.27,-.06)]+[(float(bw(y)),y) for y in ys]+[(0,1.)],0,104),masonry)
    for i in range(11): a=i/11*TAU; S.add(stone((.13,.10,.08),i+seed,5,.6,.8),gr(wall[0],wall[1],9,i),(math.sin(a)*.245,.02,math.cos(a)*.245),(0,math.degrees(a),0))
    for i in range(14): a=i/14*TAU; S.add(post((math.sin(a)*.20,.90,math.cos(a)*.20),(math.sin(a)*.30,1.02,math.cos(a)*.30),.028),gr(WOOD_,WOOD2,9))
    # the hat: shingles in rows, a tip that has given in
    H_=.90; R0=.345
    def hat(q,g):
        t=np.clip((q[:,1]-1.)/H_,0,1); return q+np.stack([lean*1.9*sm(.45,1,t)**1.6,-.05*sm(.75,1,t),lean*.35*np.sin(t*4)*t],1)
    prof=[(0,.985),(R0-.02,.985)]
    for i in range(rows):
        for w in(.0,.55,.97): t=(i+w)/rows; r=R0*(1-t)**1.18*(1-.10*math.sin(t*PI))+.016*(1-w)*(1-t)+.008; prof.append((r,1.+H_*t))
    prof+=[(.006,1.+H_),(0,1.+H_+.004)]
    def tiles(p):
        t=np.clip((p[:,1]-1.)/H_,0,.999)*rows; i=np.floor(t); w=t-i; a=np.arctan2(p[:,0]-0*t,p[:,2]); n=np.maximum(22-i*2.2,5).round(); x=a/TAU*n+.5*(i%2); j=np.floor(x); e=np.abs(x-j-.5)*2; m=np.modf(np.abs(np.sin(i*12.9+j*78.2+seed)*4375.8))[0]
        c=mix(np.tile(dy(roof[0]),(len(p),1)),np.tile(dy(roof[1]),(len(p),1)),m); return np.minimum(c*(1.14-.42*w)[:,None]*(1-.40*sm(.78,1.,e))[:,None],1.97)
    S.add(lathe(prof,0,110,hat),tiles); T_=hat(np.array([[0,1.+H_,0]]),np.zeros(1))[0]; S.add(ball(.026,(1,1,1),12,9),'e0b04a',tuple(T_)); S.add(plate(crescent(.042,16),.012,.003),'e6bd62',(T_[0],T_[1]+.055,T_[2]-.006))
    # a dormer that looks out of the roof, a chimney
    d=S.at((0,1.17,.225)); d.add(block((.13,.15,.16),1.),gr(wall[1],wall[1],9),(0,.02,-.03)); window(d,(0,.025,.05),0,.070,.085)
    for s in(-1,1): q=shingles(.105,.125,3,roof[0],roof[1],3,0,0,5,.010,.014); d.add(q,q.look,(0,.155,-.020),rot(0,90*s,0)@rot(42,0,0))
    c=S.at((-.20,1.22,-.08)); [c.add(stone((.085,.062,.085),i+30,5,.5,.8),gr('8a7f86','aa9c9c',14,i),(0,.055*i,0),(0,i*11,0)) for i in range(4)]; c.add(lathe([(0,0),(.034,0),(.030,.05),(.037,.057),(.022,.060),(0,.02)],0,12),gr('a8583c','c27a52',9),(0,.215,0))
    # the balcony: a half round floor on brackets, a railing, a roof, and a door with a lamp behind it
    b=S.at((0,.58,.0)); fl_=lathe([(0,-.045),(.300,-.045),(.335,-.030),(.340,-.004),(.325,.006),(0,.006)],0,48); fl_.v=fl_.v*V(.80,1,.80)+V(0,0,.165); b.add(fl_,gr(wall[0],wall[1],12,4))
    for s in(-.55,0,.55): b.add(cord([(math.sin(s)*.17,-.20,math.cos(s)*.17),(math.sin(s)*.22,-.12,math.cos(s)*.24),(math.sin(s)*.30,-.045,math.cos(s)*.33)],.022,8,8),gr(WOOD_,WOOD2,9))
    rail=[(math.sin(a)*.255,0,.165+math.cos(a)*.255) for a in np.linspace(-1.95,1.95,15)]
    for q in rail: b.add(lathe([(0,0),(.016,0),(.010,.02),(.017,.055),(.010,.09),(.014,.11),(0,.11)],0,8),gr(wall[1],wall[1],9),(q[0],.004,q[2]))
    b.add(cord([(q[0],.120,q[2]) for q in rail],.021,40,8),gr(wall[1],'cfc4c8',9)); b.light(plate([(-.052,0),(.052,0),(.052,.12)]+[(.052*math.cos(g),.12+.052*math.sin(g)) for g in np.linspace(.3,PI-.3,8)]+[(-.052,.12)],.010,.002),(0,.010,.178))
    b.add(cord([(-.062,.0,.188),(-.062,.12,.188)]+[(.062*math.cos(PI-g),.12+.062*math.sin(g),.188) for g in np.linspace(.4,PI-.4,7)]+[(.062,.12,.188),(.062,0,.188)],.014,30,7),gr(wall[1],'cfc4c8',9))
    for a in(-38,38): r=math.radians(a); q=V(math.sin(r)*.24,0,.165+math.cos(r)*.24); b.add(post(q,q+V(0,.27,0),.020),gr(WOOD_,WOOD2,9))
    q=shingles(.24,.30,4,roof[0],roof[1],5,0,.35,9,.012,.016); b.add(q,q.look,(0,.335,.16),(17,0,0)); b.add(block((.52,.014,.27),1.),gr(WOOD_,WOOD2,9),(0,.300,.285),(17,0,0))
    # windows up the wall, ivy, and the terrace with the tub
    for a,y in((78,.40),(-62,.74),(150,.62),(-128,.36),(52,.78)): r=math.radians(a); window(S,(math.sin(r)*(bw(y)-.012),y,math.cos(r)*(bw(y)-.012)),a,.080,.110)
    t=S.at((-.31,.47,.10)); t.add(lathe([(0,-.045),(.150,-.045),(.170,-.030),(.172,0),(0,0)],0,30),gr(wall[0],wall[1],12,6)); t.add(cord([(.08,-.19,-.03),(.02,-.12,0),(-.05,-.045,.02)],.024,8,8),gr(WOOD_,WOOD2,9)); t.add(shell([(.075,0),(.086,.004),(.090,.085),(.082,.090),(.074,.084),(.072,.066),(0.001,.066)],0,24),lambda p:np.minimum(mix(dy('7a4a2c')[None],dy('a8703f')[None],(np.floor(np.arctan2(p[:,0],p[:,2])/TAU*18)%2)),1.97),(-.035,0,0)); t.add(lathe([(0,.068),(.076,.068),(.076,.070),(0,.070)][::-1] if False else [(0,.066),(.077,.066),(.077,.070),(0,.071)],0,20),gr('5fb0b4','a8dcd8',30),(-.035,0,0))
    for i in range(9): a=math.radians(150+i*30); t.add(lathe([(0,0),(.011,0),(.008,.05),(.011,.075),(0,.075)],0,7),gr(wall[1],wall[1],9),(math.sin(a)*.155,0,math.cos(a)*.155))
    rng=np.random.default_rng(seed+9)
    for i in range(120):
        y=rng.beta(1.2,2.)*.95; a=math.radians(112)+.55*math.sin(y*7)*.5+rng.uniform(-.34,.34)*(1-y*.6); r=float(bw(y)); S.add(ball(rng.uniform(.012,.024),(1,1,1),7,5),gr('4a7434','86a34e',40,i),(math.sin(a)*(r+.006),y,math.cos(a)*(r+.006)))
