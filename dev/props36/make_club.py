# The Squeakeasy, the club of the mice: the dark passage (placed twice, in the house and at the club, so that nobody
# notices being moved from one to the other), the hall and everything in it. Whoever dances there is in make_clubmice.py.
# Where everything is and how large: club_plan.py.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); exec(open(os.path.join(HERE,'make_house.py'),encoding='utf8').read().split('STONES=')[0].replace('__file__','os.path.join(HERE,"x")'))
rng=np.random.default_rng(74); C='res://props/club/%s.tres'
DARK=C%'club_passage'; CURTAIN=C%'club_curtain'; LIT=C%'club_glow'; FLOOR=C%'club_floor'; TILES=C%'club_tiles'; CONE=C%'club_cone'; BEAM=C%'club_beam'; WAX=C%'club_wax'
BRICK=('6d5f6e','5d5262','7a6a74','534a5c','675a63')
from club_plan import *
exec(open(os.path.join(HERE,'budkit.py'),encoding='utf8').read())
class At:
    def __init__(s,T,o,yaw=0,pitch=0,roll=0): s.T=T; s.o=V(*o); s.R=rot(pitch,yaw,roll)
    def put(s,m,p,pos=(0,0,0),r=None,k=1.0,tint=None):
        R=np.eye(3) if r is None else (rot(*r) if not isinstance(r,np.ndarray) else r); return s.T.put(m,p,s.R@V(*pos)+s.o,s.R@R,k,tint)
def drape(a,b,y0,y1,out,fold=.0045,wide=.016,seed=0):
    # heavy cloth from a to b (x,z), hanging in folds
    a,b=V(a[0],0,a[1]),V(b[0],0,b[1]); L=np.linalg.norm(b-a); n=max(int(L/wide*9),8); o=V(out[0],0,out[1])
    def f(u,v): q=u*L/wide*TAU; return a+(b-a)*u+V(0,y0+(y1-y0)*v,0)+o*(math.sin(q+seed)*fold*(1-.45*v)+math.sin(q*.37+seed*2)*fold*.5)
    return sheet(n,8,f,(out[0],0,out[1]),True)

def passage():
    # its own middle at the origin; x +-.05, z +-.20, .20 high; mouths on the +X side at z +-.155, .085 wide and .175 high
    T=Hero('club_passage'); T.reach=.05; vel=lambda s,h='5a2c5e':(lambda p:np.outer(.72+.5*noise3(p*V(60,16,60),s),col(h)))
    T.put(DARK,drape((-.050,.205),(-.050,-.205),0,.202,(1,0)),tint=vel(1))
    for a,b,y0 in((.205,.1975,0),(.1125,-.1125,0),(-.1975,-.205,0),(.1975,.1125,.175),(-.1125,-.1975,.175)): T.put(DARK,drape((.050,a),(.050,b),y0,.202,(-1,0),seed=a*70),tint=vel(2))
    for s in(-1,1): T.put(DARK,drape((-.052,s*.200),(.052,s*.200),0,.202,(0,-s),seed=s),tint=vel(3))
    T.put(DARK,sheet(6,20,lambda u,v:V(-.054+.108*u,.200-.006*math.sin(v*14)**2,-.207+.414*v),(0,-1,0),True),tint=vel(4,'3a2040')); T.put(DARK,sheet(8,30,lambda u,v:V(-.054+.130*u,.0010*math.sin(v*50)*math.sin(u*7),-.207+.414*v),(0,1,0),True),tint=vel(5,'6e2238'))
    for s in(-1,1):
        for e in(-1,1): z=s*.155+e*.0445; T.put(DARK,stone((.030,.180,.010),int(z*900)+300,6,.8,.4),(.061,.088,z),tint=vel(6,'4a2030'))
        T.put(DARK,stone((.030,.014,.099),int(s*7)+40,6,.8,.4),(.061,.181,s*.155),tint=vel(7,'4a2030'))
    # little lights along the foot, to find the way by
    B=Hero('club_passage_lights',seen=False)
    for i in range(13): B.put(LIT,ball(.0017,(1,1,1),10,6),(-.0425,.006,.18-i*.03),tint=flat('ff9ad0' if i<5 else '9a7cff' if i<9 else '6fe0ff',.5))
    # strips of velvet across both mouths. They give way to whoever comes through: the shader needs their middle, z +-.155
    K=Hero('club_curtain')
    for s in(-1,1):
        for i in range(9): z=s*.155-.0400+i*.0100; K.put(CURTAIN,sheet(6,14,lambda u,v,z=z,i=i:V(.0605+(.0028 if i%2 else -.0022)+.0016*math.cos((u-.5)*3),.002+.174*v,z+(u-.5)*.0135),(1,0,0),True),tint=lambda p,i=i:np.outer((.75+.4*noise3(p*V(90,20,90),i))*(.8+.2*(i%2)),col('8a2f56')))
DARKW='3a2430'; OAK='6b4425'; GILT='b98a3c'
def to(a,b):
    # turns +Y along the way from a to b
    u=unit(V(*b)-V(*a)); s=np.cross(u,V(0,0,1) if abs(u[2])<.9 else V(1,0,0)); s/=np.linalg.norm(s); return np.stack([s,u,np.cross(s,u)],1)
def slab(q,x0,x1,y0,y1,z0,z1,h=OAK,seed=0,ax=0,n=8,b=.35,rough=.25,k=.36): q.put(P,stone((x1-x0,y1-y0,z1-z0),seed,n,b,rough),((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),tint=long(h,ax,k,seed))
def spool(q,x,y,z,r,h,c,seg=28,wood='caa06a'):
    q.put(P,lathe([(0,0),(r*.95,0),(r,h*.05),(r*.96,h*.13),(r*.52,h*.20),(r*.50,h*.80),(r*.96,h*.87),(r,h*.95),(r*.95,h),(0,h)],0,seg),(x,y,z),tint=grain(wood,60,.3))
    q.put(P,lathe([(r*.50,h*.17)]+[(r*(.70+.13*math.sin(i/10*math.pi)+(.035 if i%2 else 0)),h*(.20+.06*i)) for i in range(11)]+[(r*.50,h*.83)],0,seg),(x,y,z),tint=flat(c))
def pencil(q,a,b,r,c,rubber=True,tip=False):
    # six soft edges, a brass collar and a rubber at b, sharpened at a if wanted
    L=np.linalg.norm(V(*b)-V(*a)); R=to(a,b); six=lambda q,g:q*np.stack([1-.05*(1-np.abs(np.cos(g*3)))]*3,1)*V(1,0,1)+q*V(0,1,0); t=.0 if not tip else r*4; e=L-(r*3.6 if rubber else 0)
    q.put(P,lathe([(0 if not tip else r*.9,t),(r,t),(r,t+(e-t)*.33),(r,t+(e-t)*.66),(r,e),(0,e)],0,36,six),a,R,tint=grain(c,40,.22,3))
    if tip: q.put(P,lathe([(0,0),(r*.22,r*.9),(r*.98,r*4)],0,30),a,R,tint=lambda p:mix(np.tile(col('d9b27a'),(len(p),1)),col('241a22'),(p[:,1]<r*1.1)*1.))
    if rubber: q.put('brass',lathe([(r*1.02,e)]+[(r*(1.10 if i%2 else 1.0),e+r*(.2+.24*i)) for i in range(7)]+[(r*.9,e+r*1.8),(0,e+r*1.8)],0,32),a,R); q.put(P,lathe([(0,e+r*1.7),(r*.95,e+r*1.7),(r*.95,e+r*3.0),(r*.7,L),(0,L)],0,28),a,R,tint=grain('d07a86',60,.25))
def tuft(size,nx,nz,seed=0,deep=.32,h='8a2f56',k=.30):
    # a cushion with buttons pulled into its top; returns shape, paint, and where the buttons are
    p=stone(size,seed,20,.95,.25); B=[((i+.5)/nx*size[0]-size[0]/2,(j+.5)/nz*size[2]-size[2]/2) for i in range(nx) for j in range(nz)]; s=min(size[0]/nx,size[2]/nz)*.36; top=np.clip(p.v[:,1]/(size[1]/2),0,1); d=np.zeros(len(p.v))
    for x,z in B: d=np.maximum(d,np.exp(-((p.v[:,0]-x)**2+(p.v[:,2]-z)**2)/(s*s)))
    p.v[:,1]+=top*size[1]*(.14-deep*d); p.n=normals(p.v,p.f[:,::-1]); c=col(h); return p,(lambda q:np.outer((1-k/2+k*noise3(q*60,seed))*(1-.38*d),c)),[(x,size[1]*(.5+.14-deep)+.0008,z) for x,z in B]
def cushion(q,at,size,nx,nz,h,seed=0,r=None,deep=.32,button='brass'):
    p,t,B=tuft(size,nx,nz,seed,deep,h); R=np.eye(3) if r is None else rot(*r); q.put(P,p,at,R,tint=t); [q.put(button,ball(.0021,(1,.6,1),10,6),V(*at)+R@V(*b),R) for b in B]
def picture(q,w,h,t=.010,c=GILT,bg='e8dcc0',seed=0):
    # a frame with something in it, facing +Z
    q.put(P,plate([(-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2)],.0030,.0005),(0,0,0),tint=grain(bg,90,.22,seed))
    for s in(-1,1): q.put(P,stone((w+2*t,t*1.25,t*1.3),seed+s,6,.7,.35),(0,s*(h/2+t*.3),.003),tint=grain(c,70,.35,seed)); q.put(P,stone((t*1.25,h+2*t,t*1.3),seed+s+5,6,.7,.35),(s*(w/2+t*.3),0,.003),tint=grain(c,70,.35,seed))
def mousehead(q,r,at,c,eye='1c1420',m=P,h=.0012):
    x,y,z=at; q.put(m,plate(disc(r,30,.95),h,.0003),at,tint=flat(c)); [q.put(m,plate(disc(r*.56,24),h,.0003),(x+s*r*.80,y+r*.86,z-.0002),tint=flat(c)) for s in(-1,1)]
    if eye: [q.put(P,plate(disc(r*.12,12),h*.6,.0002),(x+s*r*.34,y+r*.12,z+h),tint=flat(eye)) for s in(-1,1)]; q.put(P,plate(disc(r*.15,12),h*.6,.0002),(x,y-r*.30,z+h),tint=flat('c8646c'))
def root(T,pts,r,seed=0,kids=3):
    g=np.random.default_rng(seed); pts=[V(*p) for p in pts]; T.put(P,rope(pts,lambda t:r*(1-.80*t),34),tint=lambda p:np.outer(.7+.5*noise3(p*V(180,60,180),seed),col('7a5a40'))); C=spline(pts,20)
    for i in range(kids): a=C[int(g.integers(5,16))]; d=g.uniform(-1,1,3)*V(.09,.06,.09)-V(0,.05,0); T.put(P,rope([a,a+d*.5+g.uniform(-1,1,3)*.012,a+d],lambda t:r*.45*(1-.8*t),16),tint=grain('7a5a40',120,.4,seed+i))

def hall():
    T=Hero('club_hall',group='hall'); T.reach=.10; k=0; g_=np.random.default_rng(83)
    # foundation stones all around, bedded in mortar. gaps: s0,s1,y0,y1 along the wall; bare: the same, but only without stones
    def wall(a,b,out,gaps=(),bare=(),thin=None):
        nonlocal k
        a,b=V(a[0],0,a[1]),V(b[0],0,b[1]); L=np.linalg.norm(b-a); u=(b-a)/L; n=V(out[0],0,out[1]); flip=np.cross(u,V(0,1,0))@n<0; R=np.stack([-u if flip else u,V(0,1,0),n],1)
        # the mortar goes on behind the next wall, below the floor and above the ceiling, or light comes in along the corners
        S=sorted({-.02,L+.02,*[q for g in gaps for q in g[:2]]}); Y=sorted({-.03,H+.02,*[q for g in gaps for q in g[2:]]})
        for s0,s1 in zip(S,S[1:]):
            for y0,y1 in zip(Y,Y[1:]):
                if any(g[0]-1e-6<=s0 and s1<=g[1]+1e-6 and g[2]-1e-6<=y0 and y1<=g[3]+1e-6 for g in gaps): continue
                m,q=max(int((s1-s0)/.03),1),max(int((y1-y0)/.03),1); T.put(P,sheet(m,q,lambda i,j:a+u*(s0+(s1-s0)*i)+V(0,y0+(y1-y0)*j,0)-n*(.0085+.0035*math.sin(i*41+j*17+s0*9)*math.sin(j*33+s0)),(out[0],0,out[1])),tint=lambda p:np.outer(.55+.5*noise3(p*70,3),col('4a3f4c')))
                e=.0015; T.put(P,sheet(1,1,lambda i,j:a+u*(s0-e+(s1-s0+2*e)*i)+V(0,y0-e+(y1-y0+2*e)*j,0)-n*.0135,(out[0],0,out[1])),tint=flat('241b26'))   # a flat one behind it, for thinning leaves slits where pieces of mortar meet
        # Every row is cut at the edges of whatever is in its way, and what is left of it, also above and below, is divided
        # into stones without a remainder: so no hole is ever left between them
        y=-.01
        for r,h in enumerate((.165,.140,.155,.135,.150,.145,.175)):
            holes=(*gaps,*bare); E=sorted({-.02,L+.02,*[min(max(q,-.02),L+.02) for g in holes for q in g[:2] if g[2]<y+h-.012 and g[3]>y+.012]}); segs=[]
            for p,q in zip(E,E[1:]):
                if q-p<1e-6: continue
                free=[(y,y+h)]
                for g in holes:
                    if g[0]<(p+q)/2<g[1]: free=[f for a0,b0 in free for f in((a0,min(b0,g[2])),(max(a0,g[3]),b0)) if f[1]-f[0]>.014]
                if segs and segs[-1][2]==free: segs[-1][1]=q
                else: segs.append([p,q,free])
            for p0,q0,free in segs:
                for lo,hi in free:
                    w=g_.uniform(.7,1.3,max(round((q0-p0)/.185),1)); w[0]*=.6+.5*(r%2); c=p0+np.concatenate([[0],np.cumsum(w)])/w.sum()*(q0-p0)
                    for p,q in zip(c,c[1:]):
                        k+=1; t=thin and lo<.21 and q>thin[0] and p<thin[1]; deep,back=(.018,.005) if t else (.075,.036-.009*g_.random()); hh=hi-lo-.007
                        if q-p>.16 and hh>.10 and g_.random()<.22 and not t:   # two flat ones in place of a tall one
                            for o in(0,1): T.put(P,stone((q-p-.007,hh/2-.004,deep),k+900+o,7,.42,.7),a+u*(p+q)/2+V(0,lo+(hi-lo)*(.25+.5*o),0)-n*back,R,tint=grain(BRICK[(k+o)%5],34,.46,k))
                        else: T.put(P,stone((q-p-.006,hh,deep),k+900,8,.42,.35 if t or hh<.05 else .8),a+u*(p+q)/2+V(0,(lo+hi)/2,0)-n*back,R,tint=grain(BRICK[k%5],34,.46,k))
            y+=h
    low=GY-GT; wall((-X,-Z),(X,-Z),(0,1),bare=((X-.96,X+.96,0,.95),)); wall((X,-Z),(X,Z),(-1,0),bare=((Z-BL+.010,Z+BL-.010,0,.475),)); wall((X,Z),(-X,Z),(0,-1),bare=((X-GE,2*X,0,low),))
    wall((-X,Z),(-X,-Z),(1,0),gaps=((Z-DOOR-.046,Z-DOOR+.046,0,.180),(Z-JZ-.150,Z-JZ+.150,.0,.405),*[(Z-d-.048,Z-d+.048,0,.190) for d in WD]),bare=((Z-DOOR+.06,Z+.153,0,low),(Z-DOOR-.060,Z-DOOR+.060,0,.215)),thin=(Z-PASS-.24,Z-PASS+.24))
    # the way out: thin, for the passage lies right behind
    T.put(P,stone((.018,.040,.122),71,7,.5,.4),(-X+.005,.198,DOOR),tint=long('5a3520',2)); [T.put(P,stone((.018,.186,.017),72+s,7,.5,.4),(-X+.005,.090,DOOR+s*.053),tint=long('5a3520',1)) for s in(-1,1)]; T.put(P,sheet(4,6,lambda u,v:V(-X-.012+.032*u,.0014,DOOR-.045+.09*v),(0,1,0),True),tint=flat('6e2238'))
    # boards of old wainscot between the doors in the west, wallpaper in the south, both under the gallery
    y0=0; z=-.155
    for i in range(27):
        z0=-.155+i*.0400; z1=z0+.0385
        if z1>DOOR-.062: break
        if any(z1>d-.050 and z0<d+.050 for d in WD): slab(T,-X-.002,-X+.010,.200,low,max(z0,-9),z1,('4a3a44','534150','443440')[i%3],600+i,1,7,.30,.3); continue
        slab(T,-X-.002,-X+.010,0,low,z0,z1,('4a3a44','534150','443440')[i%3],600+i,1,7,.30,.3)
    for a,b in((-.155,WD[0]-.060),(WD[0]+.060,WD[1]-.060),(WD[1]+.060,DOOR-.062)): slab(T,-X+.008,-X+.020,.008,.034,a,b,OAK,630,2); slab(T,-X+.006,-X+.018,.205,.219,a,b,OAK,631,2)
    T.put(P,sheet(80,10,lambda u,v:V(-X+(GE+X)*u,.150+(low-.150)*v,Z-.004+.0012*math.sin(u*90)),(0,0,-1),True),tint=lambda p:np.outer(.86+.2*noise3(p*50,2)-.10*(np.sin(p[:,0]*105)>.75),col('51284a')))
    for i in range(34):
        for j in range(4):
            x,y=-X+.05+i*.0705+(j%2)*.035,.180+j*.060
            if x<GE-.03 and y<low-.02: T.put('brass',plate(crescent(.0085) if (i+j)%2 else star(.0075,5,.45),.0010,.0003),(x,y,Z-.0052),(0,180,(i*37)%50-25))
    for i in range(48):
        x=-X+i*.050
        if x+.049<GE+.02: slab(T,x,x+.0485,0,.150,Z-.012,Z+.004,('5b3426','633a2a','522e22')[i%3],660+i,1,7,.30,.3)
    slab(T,-X,GE,.146,.160,Z-.018,Z+.002,OAK,700,0,14); slab(T,-X,GE,.0,.022,Z-.020,Z,OAK,701,0,14)
    # below the boards: dust and darkness, not the great nothing
    T.put(P,sheet(8,8,lambda u,v:V(-X-.018+(2*X+.060)*u,-.0165,-Z-.030+(2*Z+.060)*v),(0,1,0),True),tint=grain('1d1319',60,.4))
    # floor: old boards, waxed by many small feet, with nails at their ends
    for i in range(17):
        z=-Z+.080+i*.1600; x=-X-.002-rng.uniform(0,.3)
        while x<X:
            w=rng.uniform(.55,1.0); a,b=max(x,-X-.002),min(x+w,X+.02); x+=w
            if b-a<.05: continue
            c=long(('4a3040','533546','3f2937','5a3b44')[(i+int(x*3))%4],0,.46,i)
            def board(p,q,z0=z-.07875,z1=z+.07875,nails=True):
                if q-p<.02: return
                T.put(P,stone((q-p-.003,.024,z1-z0),i*7+int(x*10)+400,10,.30,min(.20,(z1-z0)*2)),((p+q)/2,-.0125,(z0+z1)/2),tint=c)
                for e in(p+.018,q-.018): [T.put('iron',ball(.0034,(1,.30,1),10,6),(e,.0000,z+t*.050),tint=1.6) for t in(-1,1) if nails]
            # none under the dance floor, whose buttons are deeper in the middle
            fx,fz=FX*PITCH/2+.022,FZ*PITCH/2+.022
            if abs(z)-.079>=fz: board(a,b); continue
            board(a,min(b,-fx)); board(max(a,fx),b); p,q=max(a,-fx),min(b,fx)
            if abs(z)+.079>fz+.012: board(p,q,*((fz,z+.07875) if z>0 else (z-.07875,-fz)),False)
    # a runner from the door to the dance floor, and rugs of patches in the lounge
    run=lambda x0,x1,z0,z1,c,e,s:(T.put(P,sheet(40,10,lambda u,v:V(x0+(x1-x0)*u,.0016+.0010*math.sin(u*40+s)*math.sin(v*9),z0+(z1-z0)*v),(0,1,0),True),tint=lambda p:mix(np.outer(.8+.4*noise3(p*V(200,1,200),s),col(c)),col(e),((np.minimum(p[:,0]-x0,x1-p[:,0])<.012)|(np.minimum(p[:,2]-z0,z1-p[:,2])<.012))*.9)),[T.put(P,rope([(x,.002,z),(x+d*.006,.0016,z+.001),(x+d*.013,.0012,z+.002*math.sin(z*300))],.0009),tint=flat(e)) for x,d in((x0,-1),(x1,1)) for z in np.arange(z0+.004,z1,.0075)])
    run(-X+.03,-.86,DOOR-.055,DOOR+.055,'6e2238','d9a23c',1)
    for x,c in zip(SOFAS,('2c5a5e','6a2f56')): run(x-.23,x+.23,.930,1.150,c,'d9b27a',x*9)
    # overhead: the undersides of the floorboards of the tower, joists, and nails that came through
    T.put(P,sheet(2,2,lambda u,v:V(-X-.030+(2*X+.060)*u,H+.012,-Z-.030+(2*Z+.060)*v),(0,-1,0),True),tint=flat('241812'))   # darkness between them
    for i in range(11): T.put(P,stone((2*X+.1,.03,.250),i+500,12,.25,.3),(0,H+.013,-Z+.09+i*.2520),tint=long(('5b3d2c','4f3426','654636')[i%3],0,.45,i))
    JO=(-1.25,-.75,-.25,.25,.75,1.25)
    for i,x in enumerate(JO): beam(T,(x,H-.027,-Z-.03),(x,H-.027,Z+.03),.075,.062,'4a2f22',seed=540+i,bow=.004,n=14)
    for i in range(46):
        x,z=rng.uniform(-1.5,1.5),rng.uniform(-1.2,1.2); h=rng.uniform(.018,.05)
        if min(abs(x-q) for q in JO)>.05: T.put('iron',rope([(x,H+.004,z),(x+rng.uniform(-.006,.006),H-h,z+rng.uniform(-.006,.006))],lambda t:.0034*(1-t*.75)),tint=1.4)
    # roots that have come through, pipes, cables
    for i,q in enumerate((((-X,.98,-.10),(-X+.02,.84,-.16),(-X+.016,.70,-.10),(-X+.026,.60,-.20)),((-X,.95,-.95),(-X+.03,.80,-1.02),(-X+.02,.62,-.96),(-X+.05,.50,-1.05),(-X+.03,.36,-1.02)),((X,.97,.90),(X-.03,.80,.84),(X-.02,.62,.92),(X-.05,.48,.86),(X-.03,.30,.90)),((X-.30,1.02,Z),(X-.26,.88,Z-.03),(X-.34,.72,Z-.02),(X-.28,.60,Z-.04)),((-1.0,1.03,Z),(-.94,.92,Z-.03),(-1.02,.82,Z-.02),(-.97,.70,Z-.04)),((X,.98,-.95),(X-.02,.86,-.90),(X-.03,.74,-.98)),((-.5,H,.5),(-.46,.97,.52),(-.50,.90,.47)),((1.0,H,.30),(1.04,.96,.34),(.98,.88,.31)))): root(T,q,.013-.0006*i,i+3,4)
    y=.955; T.put('copper',rope([(X-.05,-.02,Z-.05),(X-.05,y-.10,Z-.05),(X-.07,y-.02,Z-.05),(X-.14,y,Z-.05),(0,y,Z-.05),(-X+.14,y,Z-.05),(-X+.06,y,Z-.12),(-X+.05,y,0),(-X+.05,y,-Z+.16),(-X+.05,y+.06,-Z+.07),(-X+.05,H+.05,-Z+.06)],.019,120)); [T.put('brass',hoop(.020,.006,28,1.6,10),(x,y,Z-.05),(0,0,90)) for x in(-1.0,.0,1.0)]; [T.put('brass',hoop(.020,.006,28,1.6,10),(-X+.05,y,z),(90,0,0)) for z in(.5,-.5)]
    V_=At(T,(X-.05,.34,Z-.075)); V_.put('red_cap',hoop(.020,.0042,30,1),(0,0,-.012),(90,0,0)); [V_.put('red_cap',rope([(0,0,-.012),(math.sin(a)*.020,math.cos(a)*.020,-.012)],.0024)) for a in np.arange(5)*TAU/5]; V_.put('brass',lathe([(0,0),(.006,0),(.006,.030),(0,.030)],0,18),(0,0,.018),(-90,0,0))
    # around the dance floor: rulers, because somebody insisted it be exact
    fx,fz=FX*PITCH/2,FZ*PITCH/2
    for (x,z,L,t) in((0,-fz-.026,2*fx,0),(0,fz+.026,2*fx,0),(-fx-.026,0,2*fz+.104,90),(fx+.026,0,2*fz+.104,90)):
        q=At(T,(x,.0012,z),t); q.put(P,block((L,.012,.050),1.6),(0,0,0),tint=long('c99b4c',0,.34)); 
        for i in range(int(L/.0125)): q.put(P,block((.0011,.0006,.020 if i%8==0 else .0125 if i%4==0 else .008),.6),(-L/2+.006+i*.0125,.0062,-.024+(.020 if i%8==0 else .0125 if i%4==0 else .008)/2),tint=flat('2a1a14'))
    for sx in(-1,1):
        for sz in(-1,1): T.put('brass',lathe([(0,.0125),(.010,.0125),(.018,.011),(.022,.006),(.0215,0),(0,0)],0,36),(sx*(fx+.026),0,sz*(fz+.026))); T.put('ink',block((.018,.0008,.0024),.6),(sx*(fx+.026),.0127,sz*(fz+.026)),(0,sx*31+sz*10,0))
    # pictures on the walls: the family, the cheese, the moon
    def hang(x,y,z,yaw,w,h,bg,what,s):
        q=At(T,(x,y,z),yaw,0,(s*7)%5-2); picture(q,w,h,.011,(GILT,'5a3520','8a6a3a')[s%3],bg,s)
        if what=='mouse': mousehead(q,h*.24,(0,-h*.06,.0032),('a08a78','6f645e','cdb49c')[s%3]); q.put(P,plate([(-w*.30,-h*.48),(w*.30,-h*.48),(w*.16,-h*.27),(-w*.16,-h*.27)],.0010,.0003),(0,0,.0030),tint=flat(('24505a','8e2f44','4d6b45')[s%3]))
        if what=='cheese': q.put(P,plate([(-w*.34,-h*.25),(w*.34,-h*.25),(w*.34,h*.02),(-w*.34,h*.22)],.0016,.0004),(0,0,.0032),tint=flat('f0b43c')); [q.put(P,plate(disc(h*r,18),.0008,.0002),(w*a,h*b,.0049),tint=flat('b87a22')) for a,b,r in((-.18,-.05,.06),(.05,-.12,.045),(.22,-.10,.03))]
        if what=='moon': q.put('brass',plate(crescent(h*.27),.0014,.0003),(0,0,.0032)); [q.put('brass',plate(star(h*.05,5,.45),.0010,.0002),(w*a,h*b,.0032)) for a,b in((.28,.22),(-.30,.10),(.24,-.24))]
        if what=='tail': q.put(P,rope([(-w*.36,-h*.2,.004),(-w*.1,h*.15,.004),(w*.12,-h*.15,.004),(w*.36,h*.22,.004)],lambda t:h*.05*(1-.75*t),30),tint=flat('c88a84'))
    for s,q in enumerate(((-X+.010,.66,-.52,90,.12,.15,'d8c8a8','mouse'),(-X+.010,.68,.02,90,.17,.12,'24505a','cheese'),(-X+.010,.64,.55,90,.11,.14,'c8b48a','mouse'),(-X+.010,.72,.80,90,.09,.09,'2a2444','moon'),(-1.25,.68,Z-.010,180,.18,.13,'2a2444','moon'),(-.55,.67,Z-.010,180,.12,.15,'b8a88a','mouse'),(-.20,.70,Z-.010,180,.19,.10,'d8c8a8','tail'),(.07,.66,Z-.010,180,.13,.16,'a8b49a','mouse'),(1.15,.62,Z-.010,180,.14,.11,'8e3247','cheese'),(-.785,.29,Z-.010,180,.075,.095,'d8c8a8','mouse'),(-.08,.30,Z-.010,180,.10,.075,'24505a','cheese'),(.60,.29,Z-.010,180,.075,.095,'b8a88a','mouse'))): hang(*q,s)
    # posters, whose words are in the scene: beside the way in, by the washroom, and in the east
    for j,(x,y,z,yaw,w,h,c) in enumerate(((-X+.012,.300,.72,90,.115,.155,'e2c27a'),(-X+.012,.300,.265,90,.110,.150,'c8746a'),(X-.016,.47,-.80,-90,.13,.17,'7ab0a8'),(X-.016,.35,.76,-90,.13,.17,'d8a0b8'))): q=At(T,(x,y,z),yaw,0,(-3,2,2,-2)[j]); q.put(P,sheet(10,12,lambda u,v:V((u-.5)*w,(v-.5)*h,.0016+.006*max(0,.18-v)*max(0,u-.6)*9),(0,0,1),True),tint=grain(c,120,.2,j)); [q.put('red_cap' if j%2 else 'brass',ball(.0036,(1,1,.6),12,8),(a*(w/2-.007),h/2-.007,.004)) for a in(-1,1)]
    # crates and acorns wherever nobody dances
    def crate(x,y,z,yaw,s,c,i):
        q=At(T,(x,y,z),yaw); q.put(P,stone((s*.90,s*.86,s*.90),i,6,.3,.2),(0,s*.47,0),tint=flat('2a1c1a'))
        for a in range(4):
            R=rot(0,a*90,0)
            for b in range(3): q.put(P,stone((s,s*.27,s*.07),i+a*3+b,6,.4,.4),R@V(0,s*(.16+.31*b),s*.46),R,tint=long(c,0,.4,i+b))
            q.put(P,stone((s*.13,s,s*.10),i+a+30,6,.4,.3),R@V(-s*.45,s*.5,s*.47),R,tint=long(c,1,.4,i))
        for b in range(4): q.put(P,stone((s,s*.06,s*.24),i+b+40,6,.4,.3),(0,s*.98,s*(-.375+.25*b)),tint=long(c,0,.4,b))
    crate(X-.11,0,-.76,8,.15,'8a6238',800); crate(X-.12,.150,-.77,-14,.11,'7a5430',840); crate(X-.09,0,.74,-6,.125,'94683c',870)
    for i,(x,y,z,a,b) in enumerate(((X-.24,.024,-.70,80,20),(X-.21,.024,-.62,95,130),(X-.10,.285,-.79,85,60),(X-.20,.024,.80,90,200),(X-.09,.150,.73,80,300))):
        R=rot(0,b,0)@rot(0,0,a); T.put(P,lathe([(0,-.032),(.007,-.031),(.018,-.022),(.0235,-.006),(.024,.008),(.021,.018),(0,.018)],0,32),(x,y,z),R,tint=grain('b07a3c',90,.4,i)); T.put(P,lathe([(0,.034),(.003,.034),(.004,.028),(.016,.026),(.026,.018),(.027,.010),(.025,.007),(0,.009)],0,32,lambda q,g:q*(1+.05*np.sin(g*12+q[:,1:2].ravel()*500))[:,None]),(x,y,z),R,tint=grain('6b4425',110,.45,i))

def gallery():
    T=Hero('club_gallery',group='gallery'); T.reach=.06; top=GY; u=GY-GT
    # boards, their ends to the hall
    n=int((GS-GN)/.0440)
    for i in range(n): z=GN+i*(GS-GN)/n; slab(T,-X,GW+.012,top-.011,top,z+.0008,z+(GS-GN)/n-.0008,('6a4a34','745239','5e412e')[i%3],i+20,0,9,.3,.25)
    n=int((GE+X)/.0440)
    for i in range(n): x=-X+i*(GE+X)/n; slab(T,x+.0008,x+(GE+X)/n-.0008,top-.011,top,GS-.012,Z,('6a4a34','745239','5e412e')[i%3],i+80,2,9,.3,.25)
    for i in range(7): z=GN+.05+i*.262; slab(T,-X,GW-.01,u,top-.010,z-.010,z+.010,'4a2f22',i+140,0)
    for i in range(9): x=-X+.12+i*.275; slab(T,x-.010,x+.010,u,top-.010,GS+.01,Z,'4a2f22',i+150,2)
    for x0,x1,z0,z1 in((-X,GW,GN,Z),(GW,GE,GS,Z)): T.put(P,sheet(4,4,lambda u,v:V(x0+(x1-x0)*u,top-.0065,z0+.002+(z1-z0-.002)*v),(0,1,0),True),tint=grain('1d1319',60,.4))   # nor does one see through this floor
    # its edge: a carved board with tacks, and the border of a very old tablecloth
    def edge(a,b,out,s):
        a,b=V(a[0],0,a[1]),V(b[0],0,b[1]); L=np.linalg.norm(b-a); w=unit(b-a); o=V(out[0],0,out[1]); yaw=math.degrees(math.atan2(o[0],o[2])); q=At(T,(a+b)/2+V(0,u+.012,0)+o*.004,yaw); q.put(P,stone((L+.012,.038,.014),s+170,16,.4,.25),tint=long('5a3520',0,.4,s)); q.put(P,rope([(-L/2,.017,.007),(L/2,.017,.007)],.0034),tint=flat(GILT)); q.put(P,rope([(-L/2,-.016,.007),(L/2,-.016,.007)],.0026),tint=flat(GILT))
        for i in range(int(L/.052)): x=-L/2+.026+i*.052; q.put('brass',plate(star(.0085,5,.45) if i%2 else crescent(.0085),.0014,.0004),(x,0,.0070)) 
        m=max(int(L/.034),1)
        f=lambda i,j:V((i-.5)*L,-.016-.030*j*(.45+.55*abs(math.sin(i*m*math.pi)))**.8,.0035+.0016*math.sin(i*m*TAU)); q.put(P,sheet(m*10,4,f,(0,0,1),True),tint=lambda p:np.outer(.95-.45*((np.abs(np.sin(p[:,0]/L*m*math.pi))>.93)&(p[:,1]<-.026)&(p[:,1]>-.036)),col('e6d8bc')))
    edge((GW,GN),(GW,GS),(1,0),1); edge((GW,GS),(GE,GS),(0,-1),2); edge((-X,GN),(GW,GN),(0,-1),3); edge((GE,GS),(GE,SZ0),(1,0),4); edge((GE,SZ1),(GE,Z),(1,0),5)
    # what holds it up: pencils on cotton reels
    PC=('c8942e','8e3247','2f6f78','5f7a3c','c8942e','6a3a72','8e3247')
    for i,(x,z) in enumerate(COLUMNS):
        x-=.012*(x<=GW+.01); z+=.012*(z>=GS-.01); spool(T,x,0,z,.030,.046,('8e2f44','24505a','d9a23c','6a3a72')[i%4]); pencil(T,(x,.044,z),(x,u-.022,z),.0135,PC[i],False); T.put('brass',lathe([(0,0),(.0165,0),(.0180,.004),(.0165,.009),(0,.009)],0,36),(x,.046,z)); T.put(P,lathe([(0,0),(.0150,0),(.0175,.006),(.026,.018),(.028,.024),(0,.024)],0,36),(x,u-.024,z),tint=grain(OAK,60,.35,i))
    # railing: matches, pins between them, and more pencils to lean on
    def rail(a,b,c):
        a,b=V(a[0],top,a[1]),V(b[0],top,b[1]); L=np.linalg.norm(b-a); m=max(round(L/.150),1)
        for i in range(m+1):
            p=a+(b-a)*i/m; T.put(P,stone((.0125,.083,.0125),i+190,6,.4,.25),p+V(0,.0415,0),tint=long('c79a62',1,.35,i)); T.put('red_cap',ball(.0112,(1,1.2,1),18,11),p+V(0,.090,0))
        for i in range(m*4):
            if i%4: p=a+(b-a)*i/(m*4); T.put('iron',rope([p,p+V(0,.071,0)],.0017),tint=2.2); T.put('brass',ball(.0036,(1,1,1),10,7),p+V(0,.040,0))
        k=max(round(L/.45),1)
        for i in range(k): pencil(T,a+(b-a)*(i+.012)/k+V(0,.072,0),a+(b-a)*(i+.988)/k+V(0,.072,0),.0066,c[i%len(c)])
        T.put('iron',rope([a+V(0,.010,0),b+V(0,.010,0)],.0022),tint=2.0)
    e=.016; rail((GW-e,GN+e),(GW-e,GS+e),PC); rail((GW-e,GS+e),(GE-e,GS+e),PC[::-1]); rail((-X+.01,GN+e),(GW-e,GN+e),PC); rail((GE-e,GS+e),(GE-e,SZ0-.008),PC[2:]); rail((GE-e,SZ1+.008),(GE-e,Z-.012),PC[3:])
    # stairs: what a tailor leaves behind, one reel higher each time
    n=11; th=['8e2f44','24505a','d9a23c','6a3a72','4d6b45','b8563a','d8cfc0']
    for i in range(n):
        x1=SX1-(SX1-SX0)*i/n; x0=SX1-(SX1-SX0)*(i+1)/n; y=GY*(i+1)/(n+1)+GY/(n+1)*.0; w=(SX1-SX0)/n
        slab(T,x0-.006,x1,y-.010,y,SZ0,SZ1,('8a6238','94693c','7e5832')[i%3],i+220,2,8,.4,.25); T.put(P,sheet(4,16,lambda a,b:V(x0+(x1-x0+.003)*a,y+.0012+.0006*math.sin(b*50),SZ0+.055+(SZ1-SZ0-.11)*b),(0,1,0),True),tint=lambda p:mix(np.outer(.8+.4*noise3(p*200,i),col('7a2438')),col('d9a23c'),(np.minimum(p[:,2]-SZ0-.055,SZ1-.055-p[:,2])<.008)*.9)); T.put('brass',rope([(x0+.001,y+.0025,SZ0+.050),(x0+.001,y+.0025,SZ1-.050)],.0014))
        T.put(P,block((.005,GY/(n+1)+.002,SZ1-SZ0-.02),1),(x1-.006,y-.010-GY/(n+1)/2,(SZ0+SZ1)/2),tint=long('4a2f22',2))
        for z in(SZ0+.030,SZ1-.030):
            h=y-.010; m=max(round(h/.036),1)
            for j in range(m): spool(T,(x0+x1)/2-.002,h*j/m,z,w*.47,h/m,th[(i*3+j*2+(z>1.1))%7],18)
    for z in(SZ0+.008,SZ1-.008):
        P_=[]
        for i in range(0,n,2): x=SX1-(SX1-SX0)*(i+.5)/n; y=GY*(i+1)/(n+1); T.put('iron',rope([(x,y-.004,z),(x,y+.074,z)],.0022),tint=2.2); T.put(P,ball(.0068,(1,1,1),16,10),(x,y+.078,z),tint=flat(('d8506a','ffd24a','4fb0c8')[i//2%3])); P_.append((x,y+.071-.002*(i%4),z))
        P_.append((SX0-.012,GY+.070,z)); T.put(P,rope([V(*a)*(1-t)+V(*b)*t-V(0,.006*math.sin(t*math.pi),0) for a,b in zip(P_,P_[1:]) for t in np.linspace(0,1,9)],.0036),tint=lambda p:np.outer(.7+.5*(np.sin(p[:,0]*900+p[:,1]*700)>0),col('c8a05a')))
    # up there: teacups to sit in, tables of cork, and the lamps' plain stands
    for j,(x,z) in enumerate(CUPS):
        q=At(T,(x,top,z),90); R,Hc=.128,.115; c=('e6dcc8','c8d8d4')[j]; band=('3f6f96','b8506a')[j]; hh=lambda g:np.where(np.cos(g)>.10,.018+.004*np.sin(g*23)+.007*np.sin(g*9+j),Hc)
        g=np.arange(220)/220*TAU; high=.018+(Hc-.018)*sm(.50,-.12,np.cos(g)+.075*np.abs(np.sin(g*6))); prof=lambda r,w:np.stack([np.sin(g)*r,w,np.cos(g)*r],1); rows=[]
        for t in(0,.12,.3,.55,.8,1.): rows.append(prof(R*(.62+.38*t**.55),.010+(high-.010)*t))
        rows+=[prof(R+.0004,high+.0014),prof(R-.0012,high+.0030),prof(R-.0038,high+.0036),prof(R-.0063,high+.0030),prof(R-.0079,high+.0014)]
        for t in(1.,.8,.55,.3,.12,0): rows.append(prof(R*(.62+.38*t**.55)-.0075,.016+(np.maximum(high,.020)-.016)*t))
        cup=grid(rows,False,None,V(0,1,0)); d=(cup.n[:220*4,[0,2]]*cup.v[:220*4,[0,2]]).sum()
        if d<0: cup.n=-cup.n; cup.f=cup.f[:,::-1]
        q.put(P,cup,tint=lambda p:mix(np.outer(.94+.10*noise3(p*40,j),col(c)),col(band),((np.abs(p[:,1]-.092)<.0045)|(np.abs(p[:,1]-.080)<.0013)|((np.abs(p[:,1]-.052)<.012)&(np.sin(np.arctan2(p[:,0],p[:,2])*9)*np.cos((p[:,1]-.052)*200)>.55)))*.9))
        q.put(P,lathe([(0,0),(.075,0),(.078,.004),(.074,.012),(0,.012)],0,48),tint=flat(c,.95)); q.put(P,rope([(0,.095,-R+.003),(0,.100,-R-.030),(0,.070,-R-.044),(0,.040,-R-.026),(0,.034,-R*.90)],.0075,30),tint=flat(c))
        q.put(P,lathe([(0,.012),(R*.92,.012),(R*.95,.022),(R*.90,.0300),(0,.0300)],0,48),tint=grain(OAK,60,.3)); 
        for s in(-1,1): cushion(q,(s*.046,.0405,-.004),(.082,.020,.118),2,3,('7a3a5a','2f5f66')[j],j*4+s+2)
        q.put(P,tubeback(R-.015,.063,.017),tint=grain(('7a3a5a','2f5f66')[j],60,.32,j)); [q.put('brass',ball(.0021,(1,1,1),8,5),(math.sin(a)*(R-.0315),.066,-math.cos(a)*(R-.0315))) for a in np.linspace(-1.15,1.15,8)]
    for j,(x,z) in enumerate(BEANS): bean(At(T,(x,top,z),180),j)
    # against the wall up there: a shelf of thimbles somebody won, plants in caps, a globe that is a marble
    q=At(T,(.42,top,Z-.045),180); slab(q,-.15,.15,.0,.012,-.03,.03,OAK,300,0); slab(q,-.15,.15,.078,.088,-.028,.028,OAK,301,0); slab(q,-.15,.15,.160,.170,-.028,.028,OAK,302,0); [slab(q,s*.15-.006,s*.15+.006,0,.185,-.030,.030,'4a2f22',303+s,1) for s in(-1,1)]; slab(q,-.15,.15,.0,.17,-.032,-.024,'4a2f22',306,0)
    for i in range(6): x=-.12+i*.048; q.put('brass' if i%2 else 'iron',lathe([(0,0),(.013,0),(.0140,.003),(.0105,.024),(.008,.029),(0,.030)],0,28,lambda w,g:w*np.stack([1-.03*(np.sin(g*18)*np.sin(w[:,1]*900)>.3)]*3,1)),(x,.088,0),tint=1 if i%2 else 2.3); 
    for i in range(11): h_=.045+.018*((i*7)%4)/3; q.put(P,stone((.0165,h_,.042),310+i,6,.35,.25),(-.128+i*.0185,.012+h_/2,0),(0,0,0),tint=grain(('8e2f44','24505a','d9a23c','4d6b45','6a3a72')[i%5],60,.3,i)); q.put('brass',block((.0168,.0016,.030),.6),(-.128+i*.0185,.012+h_*.8,.0075))
    q.put('orb_sea',ball(.024,(1,1,1),30,18),(.105,.112,0))
    for x,z in((-X+.06,GN+.08),(-X+.07,Z-.08),(.72,Z-.06)): plant(At(T,(x,top,z)),int(z*50))

def tubeback(r,y,t):
    a=np.linspace(-1.42,1.42,40); return rope([(math.sin(b)*r,y+.004*math.sin(b*14)*0,-math.cos(b)*r) for b in a],lambda s:t*(.55+.45*min(1,6*min(s,1-s))**.5))
def table(q,s):
    # a cork, and on it a cap with a flame in a bead
    q.put(P,lathe([(0,0),(.027,0),(.030,.004),(.0255,.012),(.0240,.034),(.0275,.044),(.0310,.050),(.0300,.055),(0,.055)],0,44),tint=lambda p:np.outer(.80+.4*noise3(p*160,s)-.35*(noise3(p*300,s+2)>.66),col('b98a58')))
    # a shirt stud as a dish, for the candle
    q.put('brass',shell([(0,0),(.0118,0),(.0140,.0012),(.0152,.0034),(.0145,.0036),(.0130,.0020),(.0110,.0012),(0,.0012)],0,40),(0,.055,0))
def candle(T,i):
    # a stub of a birthday candle: a stripe wound around it, wax that ran down and set in a puddle, a black wick
    x,y,z,r,h=CANDLES[i]; q=At(T,(x,y,z),i*70); a,b=(('ecd9b8','c02f4c'),('ecd9b8','1f7f98'),('ecd9b8','d07a14'),('ecd9b8','7a3fb0'),('ecd9b8','2f8a4a'),('ecd9b8','c02f4c'),('ecd9b8','1f7f98'),('ecd9b8','d07a14'))[i]
    g=np.random.default_rng(i+700); runs=[(g.uniform(.25,.95),c+g.uniform(-.4,.4)) for c in np.arange(5)*TAU/5]
    def run(p,w):
        t=np.clip(p[:,1]/h,0,1); k=np.zeros(len(p))
        for L,c in runs: e=np.abs((w-c+math.pi)%TAU-math.pi); k+=np.exp(-(e/.24)**2)*sm(1-L-.06,1-L+.02,t)*(.10+.16*np.exp(-((t-(1-L))/.09)**2))
        # turned with its height, so that its edges run along the stripe and keep it clean
        o=p*np.stack([1+k,np.ones(len(p)),1+k],1); t=-p[:,1]/r*1.3; return np.stack([o[:,0]*np.cos(t)+o[:,2]*np.sin(t),o[:,1],o[:,2]*np.cos(t)-o[:,0]*np.sin(t)],1)
    def paint(p):
        w=np.arctan2(p[:,0],p[:,2]); s=np.sin(w*2+p[:,1]/r*2.6); o=mix(np.tile(col(a),(len(p),1)),col(b),sm(.05,.35,s)); hot=sm(h*.55,h,p[:,1])[:,None]; return o*(.80+.30*hot)*(1+hot*V(.06,-.02,-.12))
    q.put(WAX,lathe([(0,0),(r,0)]+[(r*(1+.02*math.sin(j*.45+i)),h*j/22) for j in range(1,22)]+[(r*.97,h*.985),(r*.84,h),(r*.62,h*.975),(r*.30,h*.945),(0,h*.94)],0,44,run),tint=paint)
    q.put(WAX,lathe([(0,.0011),(r*1.25,.0011),(r*1.85,.0008),(r*2.05,.0003),(r*2.0,-.0002),(0,-.0002)],0,44,lambda p,w:p*np.stack([1+.14*np.sin(w*3+i)+.07*np.sin(w*5+i*2)]*3,1)*V(1,0,1)+p*V(0,1,0)),tint=flat(a,.50))
    q.put('ink',rope([(0,h*.92,0),(.0002,h+.0008,0),(-.0002,h+.0022,0)],.00032,8))
def candles():
    # finer than what stands around them, since one sits right before them
    T=Hero('club_candles',group='candles'); T.reach=.03
    for i,(x,y,z,r,h) in enumerate(CANDLES):
        if i<5: table(At(T,(x,y-.0572,z)),i+20)
        candle(T,i)
def bean(q,j):
    # a kidney bean, hollowed out and lined
    c=('8e3247','3f5a34')[j%2]; out=join(.030,ell((0,.040,.004),(.070,.040,.066)),ell((0,.078,-.043),(.064,.052,.030))); f=cut(.010,out,join(.02,ell((0,.108,.020),(.050,.062,.058)),ell((0,.095,.070),(.044,.050,.05)))); q.put(P,skin(f,(-.09,-.01,-.09),(.09,.15,.09),.0042),tint=lambda p:np.outer((.78+.4*noise3(p*V(30,30,30),j))*(1-.35*(np.abs(p[:,1]-.040+.1*p[:,2])<.0016)),col(c)))
    cushion(q,(0,.0465,.012),(.078,.015,.080),2,2,('d9b27a','c87a6a')[j%2],j+3); q.put(P,ball(.010,(1.6,.9,.4),18,10),(0,.095,-.0735),tint=flat('f0e4c6')); [q.put(P,lathe([(0,0),(.0055,0),(.0040,.016),(0,.016)],0,16),(s*.040,0,z),tint=grain(OAK,60,.3)) for s in(-1,1) for z in(-.040,.040)]
def plant(q,s):
    g=np.random.default_rng(s+90); q.put('brass',shell([(.022,0),(.024,.002),(.030,.034),(.032,.036),(.031,.038),(.028,.034),(.022,.004)],0,36)); q.put(P,lathe([(0,.030),(.028,.029)],0,24),tint=grain('3a2a22',200,.5))
    for i in range(9):
        a=i*2.4; l=g.uniform(.05,.10); d=V(math.sin(a),0,math.cos(a)); h=g.uniform(.05,.11); f=lambda u,v,d=d,l=l,h=h:V(0,.030,0)+d*l*u+V(0,h*math.sin(u*2.2)*.9,0)+np.cross(d,V(0,1,0))*(v-.5)*.034*math.sin(min(u*1.15,1)*math.pi)**.7; q.put(P,sheet(12,4,f,(0,1,0),True),tint=lambda p,i=i:np.outer(.75+.4*noise3(p*60,i),col(('4d7a45','5f8a4a','3f6a4a')[i%3])))

def stage():
    # three great books, spines to the crowd, and on them a cigar box for the DJ
    T=Hero('club_stage',group='stage'); T.reach=.08; d=SF+Z
    for i,(h,c,w,o) in enumerate(((.036,'5e2234',2*SW,0),(.028,'24505a',2*SW-.05,.014),(.026,'6b4a1e',2*SW-.09,.024))):
        y=(0,.036,.064)[i]; zc=(SF-o-Z)/2; D_=d-o; T.put(P,stone((w-.014,h-.012,D_-.014),80+i,10,.2,.05),(0,y+h/2,zc-.004),tint=lambda p:np.outer(.8+.3*(np.sin(p[:,1]*2600)>0)*(np.abs(p[:,2])<D_*.48),col('e8d9b4')))
        for s in(-1,1): T.put(P,block((w,.0060,D_),1.4),(0,y+h/2+s*(h/2-.003),zc),tint=grain(c,40,.40,i))
        z1=zc+D_/2-.004; T.put(P,rope([(-w/2,y+h/2,z1),(w/2,y+h/2,z1)],h/2),tint=grain(c,40,.40,i))
        for x in(-w*.40,-w*.22,w*.22,w*.40): [T.put('brass',rope([(x+dx,y+.003,z1+h/2-.012),(x+dx,y+h/2,z1+h/2-.0004),(x+dx,y+h-.003,z1+h/2-.012)],.0020,12)) for dx in(0,.012)]
        for x in(-w*.31,0,w*.31): T.put('brass',plate(crescent(h*.24) if i%2 else star(h*.26,5,.45),.0016,.0004),(x,y+h/2,z1+h/2-.0010))
    # boards on top, so that nobody slips on the gilding
    for i in range(20): x=-.72+i*.0758; slab(T,x-.037,x+.037,.084,.0905,-Z+.02,SF-.050,('5a3b44','4a3040','533546')[i%3],i+100,2,8,.3,.2)
    # the box: carved, with a border of moons
    y0,y1=STAGE,RISER; T.put(P,stone((2*RW,y1-y0,RF-RB),130,16,.22,.10),(0,(y0+y1)/2,(RF+RB)/2),tint=long('7a3f28',0,.38,3)); T.put(P,block((2*RW+.012,.008,RF-RB+.012),2),(0,y1-.004,(RF+RB)/2),tint=long('5a3520',0,.35)); T.put(P,block((2*RW+.010,.008,RF-RB+.010),2),(0,y0+.005,(RF+RB)/2),tint=long('5a3520',0,.35))
    for i in range(15): x=-RW+.05+i*(2*RW-.1)/14; T.put('brass',plate((crescent if i%2 else (lambda r:star(r,5,.45)))(.0125),.0016,.0004),(x,(y0+y1)/2,RF-.0008))
    for s in(-1,1): T.put('brass',plate([(-.016,-.024),(.016,-.024),(.010,.024),(-.010,.024)],.002,.0006),(s*(RW-.012),(y0+y1)/2,RF-.0005))
    # steps to both: small books in front, a dictionary beside the box, coins for the DJ to be seen from
    for sx in(-1,1):
        for i,(w,h,c) in enumerate(((.190,.030,'8e2f44'),(.190,.030,'3f6a5a'),)):
            z0=SF+.018+(1-i)*.050; T.put(P,stone((w,h-.004,.052 if i==0 else .062),140+i+sx,8,.35,.12),(sx*.60,.0+(i+.5)*h,z0+.026),tint=grain(c,50,.4,i)); T.put(P,rope([(sx*.60-w/2,(i+.5)*h,z0+.050),(sx*.60+w/2,(i+.5)*h,z0+.050)],h/2-.001),tint=grain(c,50,.4,i)); [T.put('brass',rope([(sx*.60+x,(i+.5)*h-.012,z0+.0590),(sx*.60+x,(i+.5)*h,z0+.0655),(sx*.60+x,(i+.5)*h+.012,z0+.0590)],.0014,8)) for x in(-.06,-.05,.05,.06)]
            if i==1: T.put(P,stone((w-.01,h-.004,.050),150+sx,8,.35,.12),(sx*.60,.015,z0+.026),tint=flat('4a3a34'))
        T.put(P,stone((.060,.030,.150),160+sx,8,.35,.12),(sx*(RW+.030),STAGE+.015,-1.155),tint=grain('24505a',50,.4,2)); [T.put('brass',block((.0606,.0302,.0026),.8),(sx*(RW+.030),STAGE+.015,-1.155+z)) for z in(-.05,.05)]
    # what he stands on: a cotton box with a lid, then the coins
    T.put(P,stone((.128,.036,.104),170,16,.25,.16),(DJ[0],RISER+.018,DJ[2]),tint=grain('8e2f44',60,.4,1)); T.put(P,stone((.134,.011,.110),171,16,.3,.12),(DJ[0],RISER+.0345,DJ[2]),tint=grain(GILT,70,.35,2))
    for i in range(3): T.put('brass',lathe([(0,0),(.044,0),(.0455,.002),(.0455,.0062),(.044,.0082),(.038,.0072),(0,.0072)],0,72,lambda q,g:q*np.stack([1+.006*np.sin(g*60)]*3,1)*V(1,0,1)+q*V(0,1,0)),(DJ[0]+.002*i,DJ[1]-.0249+i*.0083,DJ[2]-.002*i),tint=(1.0,.85,1.1)[i])
    # bottle caps along the edge, a bulb in each
    F=Hero('club_footlights',group='stage',seen=False)
    for i in range(12):
        x=-.70+i*1.40/11
        if abs(abs(x)-.60)<.10: continue
        q=At(T,(x,STAGE,SF-.040),0,-38); q.put('red_cap' if i%2 else 'orb_sea',shell([(.010,-.004),(.016,-.003),(.0205,.008),(.0215,.011),(.0200,.011),(.0150,0),(.010,-.0015)],0,63,lambda w,g:w*np.stack([1+.05*np.sin(g*21)*sm(.014,.020,np.hypot(w[:,0],w[:,2]))]*3,1)*V(1,0,1)+w*V(0,1,0)),(0,.012,0),(0,0,0)); At(F,(x,STAGE,SF-.040),0,-38).put(C%'club_bulbs',ball(.0085,(1,1.1,1),18,11),(0,.017,0),tint=flat('ffc27a',.55))
    # around it all: the frame of a painting that was too large to steal and was stolen
    ow,oh,iw,ih=1.000,.955,.850,.865; zf=SF-.022
    for s in(-1,1):
        T.put(P,stone((.150,oh,.062),170+s,18,.40,.12),(s*(ow+iw)/2,oh/2,zf),tint=grain(GILT,40,.42,s+3)); T.put(P,rope([(s*(iw+.020),.02,zf+.030),(s*(iw+.020),ih,zf+.030)],.0100),tint=grain('d8ac58',70,.35,2)); T.put(P,rope([(s*(ow-.018),.02,zf+.026),(s*(ow-.018),oh-.03,zf+.026)],.0125),tint=grain('a87a30',70,.35,2))
        for i in range(17): y=.055+i*.047; T.put('brass',ball(.0088,(1,1,.7),14,9),(s*(iw+.020),y,zf+.040))
        for i in range(8): # leaves climbing up
            y=.07+i*.100; [T.put(P,sheet(8,4,lambda u,v,t=t:V(s*(iw+.075)+t*(.030*u),y+.055*u-.02*u*u+(v-.5)*.024*math.sin(u*math.pi)*t*1.0+(v-.5)*.018*math.sin(u*math.pi),zf+.031+.010*math.sin(u*2.4)),(0,0,1),True),tint=grain('e0b45c',90,.3,i)) for t in(-1,1)]
        T.put(P,rope([(s*(iw+.075)+.004*math.sin(i*1.1),.04+i*.045,zf+.033) for i in range(20)],.0045),tint=flat('c8983e'))
    T.put(P,stone((2*ow,oh-ih,.062),180,24,.40,.12),(0,(oh+ih)/2,zf),tint=grain(GILT,40,.42,9)); T.put(P,rope([(-iw-.02,ih+.016,zf+.030),(iw+.02,ih+.016,zf+.030)],.0095),tint=grain('d8ac58',70,.35,2)); [T.put('brass',ball(.0080,(1,1,.7),14,9),(-iw+i*.0586,ih+.016,zf+.040)) for i in range(30) if abs(-iw+i*.0586)>.36]
    for s in(-1,1): T.put(P,lathe([(0,.030),(.020,.028),(.034,.020),(.056,.017),(.066,.008),(.068,-.01)],0,48,lambda w,g:w*np.stack([1+.09*np.cos(g*8)]*3,1)*V(1,0,1)+w*V(0,1,0)),(s*(ow+iw)/2,(oh+ih)/2-.018,zf+.022),(90,0,0),tint=grain('d8ac58',50,.4,1)); T.put('brass',ball(.014,(1,1,.7),20,12),(s*(ow+iw)/2,(oh+ih)/2-.018,zf+.052))
    # the sign: a board with bulbs around it; its letters are in the scene
    q=At(T,(0,.905,SF+.030)); q.put(P,stone((.66,.105,.030),190,18,.6,.10),tint=grain('3a1830',50,.35)); G=Hero('club_marquee',group='stage',seen=False); g=At(G,(0,.905,SF+.030))
    E=[(x,s*.0420) for s in(-1,1) for x in np.linspace(-.300,.300,17)]+[(s*.316,y) for s in(-1,1) for y in(-.021,0,.021)]; [(q.put('brass',lathe([(0,0),(.0075,0),(.0066,.004),(0,.004)],0,18),(x,y,.0140),(90,0,0)),g.put(C%'club_bulbs',ball(.0060,(1,1,1),14,9),(x,y,.0215),tint=flat('ffc86a',.62))) for x,y in E]
    # velvet: two that are drawn aside, one across the top, a dark one behind
    vel=lambda s,h='7a1f38':(lambda p:np.outer(.62+.62*noise3(p*V(60,10,60),s),col(h)))
    K=Hero('club_drapes',group='stage'); K.reach=.05
    for s in(-1,1):
        n=130; f=lambda u,v:V(s*(iw+.01-(.030+.150*(v**1.5 if v>.42 else .42**1.5*(.55+.45*abs(v-.42)/.42)))*u),STAGE*.0+.012+(ih-.0)*v,zf-.048+(.012+.010*v)*math.sin(u*TAU*8+s)*(.6+.4*v)+.006*math.sin(u*19)); K.put(P,sheet(n,26,f,(0,0,1),True),tint=vel(3+s)); K.put(P,rope([(s*(iw+.01),.385,zf-.030),(s*(iw-.045),.360,zf-.020),(s*(iw-.09),.372,zf-.040)],.0058,18),tint=flat('d9a23c')); K.put(P,lathe([(0,0),(.006,-.002),(.010,-.012),(.007,-.020),(.0105,-.050),(0,-.050)],0,20),(s*(iw-.045),.356,zf-.014),tint=grain('d9a23c',V(400,20,400),.5))
        K.put(P,drape((s*(iw+.03),zf-.05),(s*(iw+.03),-Z+.01),STAGE,.93,(-s,0),.010,.034,s),tint=vel(5,'3a1428'))
    m=7; f=lambda u,v:V((u-.5)*2*(iw+.01),ih+.004-(.055+.050*abs(math.sin(u*m*math.pi))**.8)*v,zf-.030+.010*math.sin(u*TAU*m*3)*(.4+.6*v)+.012*v*math.sin(u*m*math.pi)**2); K.put(P,sheet(240,10,f,(0,0,1),True),tint=vel(8,'8a2440')); K.put(P,rope([f(i/240,1.0)+V(0,0,.002) for i in range(241)],.0034),tint=flat('d9a23c'))
    K.put(P,drape((-iw-.03,-Z+.006),(iw+.03,-Z+.006),0,.94,(0,1),.004,.05,2),tint=vel(6,'221422'))

def booth():
    T=Hero('club_booth',group='booth'); Y=RISER; z0=BZ; q=At(T,(0,Y,z0))
    # his desk was a musical box. It still has opinions
    q.put(P,stone((.448,.078,.108),101,16,.30,.08),(0,.043,0),tint=long('6a3322',0,.42,2)); q.put(P,block((.462,.007,.122),2),(0,.0845,0),tint=long('4a2218',0,.35)); q.put(P,block((.460,.008,.120),2),(0,.0085,0),tint=long('4a2218',0,.35))
    for sx in(-1,1):
        for sz in(-1,1): q.put('brass',ball(.0085,(1,.8,1),18,11),(sx*.215,.0045,sz*.046)); q.put('brass',rope([(sx*.2245,.012,sz*.0545),(sx*.2245,.082,sz*.0545)],.0042)); 
        q.put('brass',hoop(.012,.0024,28,1),(sx*.2275,.048,0),(0,0,90)); 
    for y in(.0165,.0745): q.put('brass',rope([(-.205,y,.0560),(.205,y,.0560)],.0020))
    for x in(-.205,.205): q.put('brass',rope([(x,.0165,.0560),(x,.0745,.0560)],.0020))
    G=Hero('club_booth_glow',group='booth',seen=False); g=At(G,(0,Y,z0)); B=C%'club_bulbs'; g.put(B,plate([(math.cos(a)*.0215,math.sin(a)*.0215) for a in np.arange(40)/40*TAU],.0016,.0005),(0,.0455,.0540),tint=flat('ffb45a',.50)); [g.put(B,plate([(-.0022,.026),(.0022,.026),(.0008,.026+l),(-.0008,.026+l)],.0014,.0004),(0,.0455,.0538),(0,0,i*15),tint=flat(('ff6f9a','ffb45a')[i%2],.46)) for i in range(24) for l in((.016,.030)[abs(math.sin(math.radians(i*15)))>.8 or i%2==0] if False else min((.0285-.026*0)/max(abs(math.cos(math.radians(i*15))),.16)-.0,.095)-.026,) if l>.003]
    for s in(-1,1): g.put(B,plate(crescent(.0170),.0016,.0004),(s*.155,.0455,.0540),(0,0,0 if s<0 else 180),tint=flat('8fd8ff',.5)); [g.put(B,plate(star(.0062,5,.45),.0016,.0004),(s*(.186-.0*i),.0455+(i-1)*.019,.0540),tint=flat('ffe6a0',.5)) for i in range(3)]
    q.put('brass',plate(star(.0165,5,.45),.0018,.0005),(0,.0425,.0558))
    # what lies on it: the mixer, made of a harmonica, knobs from pins, faders from matches
    z=z0-.005; T.put(P,block((.110,.012,.078),1.6),(0,Y+.0945,z),tint=grain('241d2c',60,.3)); T.put('iron',block((.105,.005,.073),1.2),(0,Y+.1015,z),tint=2.0)
    for i in range(5):
        for j in range(3): x=-.040+i*.020; T.put('brass' if j%2 else 'ink',lathe([(0,.0062),(.0030,.0062),(.0038,.0048),(.0042,0),(0,0)],0,20,lambda w,g:w*np.stack([1+.05*np.sin(g*8)]*3,1)*V(1,0,1)+w*V(0,1,0)),(x,Y+.1038,z-.026+j*.0135)); T.put('star_white',block((.0008,.0006,.0030),.5),(x,Y+.1101,z-.0275+j*.0135))
    for i in range(3): T.put(P,block((.0024,.0010,.024),1),(-.028+i*.028,Y+.1040,z+.0215),tint=flat('0c0a10')); T.put('red_cap',block((.0095,.0050,.0055),1.6),(-.028+i*.028,Y+.1062,z+.0215+(-.006,.005,-.002)[i]))
    for i in range(10): g2=At(G,(-.014+(i%2)*.028,Y+.1043,z+.030-(i//2)*.0046)); g2.put(B,ball(.0014,(1.3,.6,1),8,5),tint=flat(('6fe06a','6fe06a','ffd24a','ffb03a','ff5f5f')[i//2],.55))
    for s in(-1,1):
        q=At(T,(s*.143,Y+.0880,z+.003)); q.put(P,block((.112,.0125,.102),2.2),(0,.0065,0),tint=grain('2b2530',60,.3)); q.put('iron',block((.106,.0016,.096),1),(0,.0132,0),tint=1.7); q.put('brass',lathe([(0,0),(.0068,0),(.0060,.005),(.0042,.013),(0,.014)],0,22),(.043,.0135,-.038)); q.put('brass',rope([(.043,.0255,-.038),(.041,.0262,-.012),(.028,.0235,.0085)],.0016,18)); q.put('brass',ball(.0040,(1,1,1.4),14,9),(.0435,.0250,-.046)); q.put('ink',block((.0072,.0046,.0125),1.5),(.0262,.0225,.0125),(0,38,0))
        q.put('red_cap',lathe([(0,.0040),(.0045,.0040),(.0052,.0030),(.0052,0),(0,0)],0,20),(-.043,.0138,.038)); [q.put('ink',block((.0085,.0024,.0060),1.4),(-.027+i*.011,.0146,.0425)) for i in range(3)]; q.put(P,block((.0022,.0010,.036),1),(.047,.0140,.022),tint=flat('0c0a10')); q.put('brass',block((.0075,.0040,.0048),1.4),(.047,.0158,.018))
    # a glass of something, a pair of spare ears on a hook, records in a tin, cables that go nowhere
    T.put('iron',shell([(.0095,0),(.0108,.002),(.0092,.018),(.0086,.0200),(.0080,.019),(.0088,.002)],0,28),(-.214,Y+.088,z+.036),tint=2.4)
    q=At(T,(-.36,Y,-1.00),18); q.put('orb_sea',shell([(.045,0),(.048,.002),(.048,.040),(.050,.042),(.047,.043),(.045,.040),(.045,.003)],0,48,lambda w,g:np.stack([np.clip(np.sin(g)*1.35,-1,1)*np.hypot(w[:,0],w[:,2]),w[:,1],np.clip(np.cos(g)*1.25,-1,1)*np.hypot(w[:,0],w[:,2])*.95],1))); 
    for i in range(9): q.put(P,lathe([(0,.0016),(.036,.0016),(.038,.0008),(.036,0),(0,0)],0,44),(0,.041+.0015*(i%3),-.034+i*.0082),(90-8+i*2,0,0),tint=lambda p,i=i:np.outer(np.where(np.hypot(p[:,0],p[:,2])<.012,1.,.5+.6*(np.sin(np.hypot(p[:,0],p[:,2])*2600)>.2)),col('1d1822'))+np.outer((np.hypot(p[:,0],p[:,2])<.012)*1.,col(('b8413a','3f8f96','d9a23c')[i%3])))
    for i,pts in enumerate((((-.10,.090,z0-.052),(-.13,.05,z0-.075),(-.20,.006,z0-.080),(-.30,.004,z0-.10),(-.42,.004,z0-.16)),((.05,.090,z0-.052),(.07,.04,z0-.080),(.16,.005,z0-.095),(.22,.004,z0-.16),(.30,.004,z0-.20)),((0,.092,z0-.052),(.02,.045,z0-.078),(-.06,.005,z0-.10),(-.16,.004,z0-.19)))): T.put(P,rope([(x,Y+y,w) for x,y,w in pts],.0030,40),tint=flat(('17131c','3a1822','1c2a30')[i]))
    K=Hero('club_deck'); K.put(P,lathe([(0,.0040),(.026,.0040),(.029,.0052),(.0385,.0062),(.0415,.0045),(.0410,.0010),(.036,0),(0,0)],0,64),tint=lambda p:np.outer(.7+.7*(np.sin(np.hypot(p[:,0],p[:,2])*2600)>.2)*(np.hypot(p[:,0],p[:,2])>.030),col('1d1822')))
    K.put('red_cap',lathe([(0,.0050),(.0130,.0050),(.0135,.0040)],0,36)); [K.put('ink',lathe([(0,.0056),(.0026,.0054),(.0030,.0045)],0,14),(math.sin(i*TAU/4+.785)*.0062,0,math.cos(i*TAU/4+.785)*.0062)) for i in range(4)]; K.put('star_white',block((.0020,.0010,.010),1),(0,.0060,.0215))
    # the wall behind: sequins. Their number is also in club_tiles.gdshader
    W=Hero('club_tiles',seen=False); 
    for i in range(COLS):
        for j in range(ROWS): W.put(TILES,block((.0455,.0455,.010),2.0),((i-(COLS-1)/2)*.050,(j-(ROWS-1)/2)*.050,0),tint=1)
    F=Hero('club_tiles_frame'); a,b=COLS*.025+.022,ROWS*.025+.022
    for s in(-1,1): F.put(P,stone((2*a+.05,.030,.034),120+s,14,.4,.3),(0,s*b,.002),tint=long(DARKW,0)); F.put(P,stone((.030,2*b+.03,.034),124+s,12,.4,.3),(s*a,0,.002),tint=long(DARKW,1))
    F.put(P,block((2*a,2*b,.010),1),(0,0,-.012),tint=flat('0c0a12')); [F.put('brass',ball(.0055,(1,1,.6),12,8),(s*(a),(k)*.13,.020)) for s in(-1,1) for k in(-2,-1,0,1,2)]

def screen():
    # the small screen beside the DJ: what was the lid of a tin of mints, on a cotton reel. Its picture (.156 x .068) is a node of its own
    # origin on the stage, front +Z, leaning back by 14 degrees about (0,.1150,0)
    T=Hero('club_screen',group='booth'); q=At(T,(0,.1150,0),0,-14); w,h=.0850,.0410
    q.put(P,block((2*w,2*h,.0080),2.4),(0,0,0),tint=grain('24505a',60,.34,3)); q.put(P,block((.1600,.0720,.0020),.8),(0,0,.0050),tint=flat('0c0a12'))
    for s in(-1,1): q.put('brass',rope([(s*w,-h+.004,.0045),(s*w,h-.004,.0045)],.0024,12)); q.put('brass',rope([(-w+.004,s*h,.0045),(w-.004,s*h,.0045)],.0024,24)); [q.put('brass',ball(.0040,(1,1,.8),16,10),(s*w,k*h,.0045)) for k in(-1,1)]
    q.put(P,plate([(a*.024,b*.024) for a,b in crescent(1)],.0016,.0004),(.010,0,-.0046),(0,180,0),tint=flat('f0dcae')); [q.put(P,plate(star(.0065-.0012*i,5,.45),.0016,.0004),(-.030-.014*i,.008-.012*(i%2),-.0046),(0,180,0),tint=flat('f0dcae')) for i in range(3)]
    spool(T,0,0,0,.0310,.060,'8e2f44',44); T.put('brass',rope([(0,.058,0),(0,.072,-.004),(0,.090,-.0075)],lambda t:.0060-.0020*t,20))

def speakers():
    # one stack: a tin of tomatoes for the bass, a cigar box with two cones, a thimble for the tops. Every one of them is a mesh of its own, for they jump.
    # All look along +Z with their feet at 0; the cones are apart, with their middles at the origin
    S=Hero('club_speaker_low',group='speakers'); S.reach=.05; R=.118; c=(0,R+.022,-.02); q=At(S,c,0,90); tin=[(0,-.120),(R*.96,-.120),(R,-.116),(R*.97,-.110)]
    for i in range(13): tin+=[(R*(.945 if i%2 else .975),-.102+i*.0152)]
    q.put('iron',lathe(tin+[(R*.97,.088),(R*1.02,.094),(R*1.01,.100),(R*.93,.1000),(R*.90,.094),(R*.895,.075),(0,.070)],0,80),tint=2.3); q.put(P,shell([(R*.986,-.072),(R*.992,-.072),(R*.992,.052),(R*.986,.052)],0,80),tint=lambda p:tomato(p,R))
    for i in range(12): a=i/12*TAU; q.put('brass',ball(.0042,(1,.7,1),12,7),(math.sin(a)*R*.965,.1015,math.cos(a)*R*.965))
    for s in(-1,1): S.put(P,stone((.032,.040,.20),130+s,8,.6,.3),(s*.078,.018,-.02),tint=long('5a3520',2)); S.put('iron',rope([(s*R*.98,.10,-.10),(s*R*1.10,.13,-.06),(s*R*1.10,.13,.02),(s*R*.98,.10,.05)],.0045,24),tint=1.6)
    M_=Hero('club_speaker_mid',group='speakers'); M_.reach=.05; M_.put(P,stone((.232,.130,.140),133,18,.28,.10),(0,.068,0),tint=long('6e3a26',0,.42,2)); M_.put(P,block((.206,.106,.006),1.6),(0,.068,.0690),tint=grain('1f1822',70,.3)); [M_.put('brass',plate([(0,0),(.026,0),(.022,.008),(.008,.022),(0,.026)],.0030,.0010),(s*-.113,.068+t*-.0620,.0690),(0,0 if s*t>0 else 180,0 if t>0 else 180) if s*t>0 else (0,180 if t>0 else 0,0 if t>0 else 180)) for s in() for t in()]
    for sx in(-1,1):
        for sy in(-1,1): M_.put('brass',ball(.0085,(1,1,1),18,11),(sx*.110,.068+sy*.059,.066)); M_.put(P,lathe([(0,0),(.012,0),(.011,.006),(0,.006)],0,18),(sx*.09,-.0,sy*.05),tint=flat('17131c'))
        M_.put('brass',hoop(.0465,.0035,48,1),(sx*.0510,.068,.0725),(90,0,0)); M_.put('brass',hoop(.017,.0030,26,1),(sx*.1175,.072,0),(0,0,90))
    T=Hero('club_speaker_top',group='speakers'); T.reach=.05; spool(T,0,0,0,.052,.052,'24505a',44); f=lambda q,g:q*np.stack([1-.014*(np.sin(g*30)*np.sin(q[:,1]*300)>.4)]*3,1)
    T.put('brass',shell([(.036,-.060),(.040,-.059),(.050,-.012),(.062,.036),(.072,.062),(.0755,.066),(.073,.0695),(.066,.065),(.056,.036),(.044,-.010),(.035,-.053)],0,64,f),(0,.135,.01),(90,0,0)); T.put('brass',lathe([(0,-.060),(.038,-.060),(.036,-.055),(0,-.055)],0,44),(0,.135,.01),(90,0,0)); [T.put('iron',rope([(s*.045,.050,0),(s*.078,.090,.005),(s*.076,.135,.010),(s*.062,.137,.010)],.0045,18),tint=1.6) for s in(-1,1)]
    G=Hero('club_cone',group='speakers',seen=False); G.put(CONE,lathe([(1.0,.000),(.955,.055),(.90,.075),(.84,.045),(.81,.0),(.62,-.13),(.40,-.24),(.36,-.25),(.345,-.21),(.27,-.12),(.14,-.075),(0,-.065)],0,72),(0,0,0),(90,0,0),0.1,tint=lambda p:np.outer((.8+.4*noise3(p*16,3))*np.where(np.hypot(p[:,0],p[:,2])>.80,.55,1.)*np.where(np.hypot(p[:,0],p[:,2])<.35,1.9,1.),col('6e5a70')))
    # what jumps on top: buttons, a die, a dried pea
    J=Hero('club_jumper_0',group='speakers'); J.put(P,lathe([(0,.0016),(.007,.0016),(.0105,.0032),(.0120,.0022),(.0118,0),(0,0)],0,36),tint=flat('3f8f96')); [J.put('ink',lathe([(0,.0020),(.0014,.0020),(.0016,.0016)],0,10),(math.sin(a)*.0035,0,math.cos(a)*.0035)) for a in np.arange(4)*TAU/4]
    J=Hero('club_jumper_1',group='speakers'); J.put(P,block((.018,.018,.018),3.4),(0,.009,0),tint=flat('ece0c4')); [J.put(P,lathe([(0,.0006),(.0020,.0006),(.0024,0)],0,12),(x,.0180,z),tint=flat('241a22')) for x in(-.0045,.0045) for z in(-.0045,.0045)]; J.put(P,lathe([(0,.0006),(.0026,.0006),(.0030,0)],0,12),(0,.009,.0088),(90,0,0),tint=flat('b8283c'))
    J=Hero('club_jumper_2',group='speakers'); J.put(P,ball(.0095,(1,.96,1.03),24,14,lambda w:w*(1+.05*noise3(w*300,2))[:,None]),(0,.0090,0),tint=grain('7a9a4a',200,.4))
def tomato(p,R):
    a=np.arctan2(p[:,0],p[:,2]); o=np.tile(col('a8322c'),(len(p),1)); o[np.abs(p[:,1]+.010)<.040]=col('efdcb0'); 
    for c in(-1.57,1.57,0,3.14): d=np.hypot(np.angle(np.exp(1j*(a-c)))*R,(p[:,1]+.010)*1.05); o[d<.028]=col('c8402e'); o[(d<.028)&(np.abs(np.angle(np.exp(1j*(a-c))))*R<.012)&(p[:,1]>.006)]=col('5a7a3c')
    return o*(.86+.28*noise3(p*60,2))[:,None]

LIQUOR=C%'club_liquor'; BULB=C%'club_bulbs'
def cap_(q,at,r,m='red_cap',k=1.0,up=1):
    # a crown cap, its teeth down (or up)
    w=lambda p,g:p*np.stack([1+.05*np.sin(g*21)*sm(r*.80,r*.98,np.hypot(p[:,0],p[:,2]))]*3,1)*V(1,0,1)+p*V(0,1,0); p=[(0,r*.30),(r*.80,r*.285),(r*.92,r*.21),(r,0),(r*.93,.02*r),(r*.80,r*.16),(0,r*.20)]
    q.put(m,lathe([(a,b*up) for a,b in(p if up>0 else p[::-1])],0,84,w),at,tint=k)
def front(p): p.f=p.f[p.n[p.f][:,:,0].mean(1)<.86]; return p          # what faces the wall behind the bar is never seen; any more and the outline is notched from the side
def bottle(q,at,w,h,c,kind,s=0):
    prof={0:[(0,0),(w,.0),(w,h*.55),(w*.35,h*.72),(w*.32,h*.95),(w*.42,h*.96),(w*.42,h),(0,h)],1:[(0,0),(w*.7,.001),(w,h*.30),(w*.75,h*.58),(w*.28,h*.70),(w*.30,h*.94),(0,h*.95)],2:[(0,0),(w*.9,0),(w,h*.08),(w*.85,h*.45),(w*.95,h*.62),(w*.3,h*.72),(w*.3,h*.93),(0,h*.94)],3:[(0,0),(w*.8,0),(w,h*.12),(w,h*.62),(w*.5,h*.72),(w*.36,h*.90),(0,h*.91)]}[kind]
    G=lathe(prof,0,40); q.put(LIQUOR,front(G),at,tint=lambda p:np.outer(np.where(p[:,1]<h*.57,1.0,.42),col(c))); q.put('wood_light',front(lathe([(0,0),(w*.27,0),(w*.33,h*.10),(0,h*.11)],0,16)),V(*at)+V(0,h*.94,0))
    # a paper label, around the glass as it is and not as it was drawn: lathe() lets a belly swell between two rings, and it came through in shards; its stripes are strips of their own
    if kind not in(0,3): return
    y,e=G.v[:,1],np.hypot(G.v[:,0],G.v[:,2]); R=lambda t:float(max(e[np.abs(y-t)<h*.035].max(initial=0),np.interp(t,*zip(*sorted((float(u),float(e[np.abs(y-u)<1e-5].max())) for u in np.unique(np.round(y,5)))))))+.00035
    def ring(a,b,o,m,t): n=8 if b-a>.1 else 2; Y=[h*(a+(b-a)*i/n) for i in range(n+1)]; q.put(m,front(lathe([(R(Y[0])+o-.0006,Y[0])]+[(R(u)+o,u) for u in Y]+[(R(Y[-1])+o-.0006,Y[-1])],0,40)),at,tint=t)
    ink=('8e2f44','24505a','5a3520')[s%3]; ring(.16,.44,0,P,lambda p:np.outer(.90+.18*noise3(p*260,s),col('efe0bc')))
    for a,b in((.185,.210),(.390,.415)): ring(a,b,.00018,P,flat(ink))
    for i in range(6):
        a=i*TAU/6+s
        if math.sin(a)>.75: continue
        q.put('brass' if s%2 else P,plate((star(h*.062,5,.46),crescent(h*.058),star(h*.062,8,.5))[s%3],.0004,.0001),V(*at)+V(math.sin(a)*(R(h*.3)-.0001),h*.300,math.cos(a)*(R(h*.3)-.0001)),(0,math.degrees(a),0),tint=1.0 if s%2 else flat(ink))

raw=lambda h,k=1.0:(lambda p:np.tile(lin(h)*2*k,(len(p),1)))     # for materials whose whole color is the paint
def keg(T,x,z):
    # an acorn that takes its job seriously: upright on four twigs, its cap for a lid. The tap (props/mouse_club.tscn) sits at y .1315 on the side of the guests
    q=At(T,(x,.1003,z)); nut=[(0,.0105),(.0045,.0112),(.0090,.0150),(.0205,.0190),(.0330,.0265),(.0395,.0370),(.0425,.0500),(.0425,.0620),(.0395,.0720),(0,.0720)]
    def wood(p): a=np.arctan2(p[:,0],p[:,2]); t=np.clip((p[:,1]-.010)/.06,0,1); return mix(np.outer((.70+.42*noise3(np.stack([a*7,p[:,1]*16,a*0],1),4))*(1-.16*(np.sin(a*26+noise3(p*40,2)*3)>.72)),col('b9782f')),col('6e3f1c'),(sm(.25,0,t)*.7+sm(.85,1,t)*.5))
    q.put(P,lathe(nut,40,72),tint=wood)
    for y,r in((.0330,.0384),(.0640,.0424)): q.put('brass',lathe([(r-.002,y-.0024),(r+.0010,y-.0022),(r+.0014,y),(r+.0010,y+.0022),(r-.002,y+.0024)],0,72)); [q.put('brass',ball(.0012,(1,1,1),8,6),(math.sin(a)*(r+.0014),y,math.cos(a)*(r+.0014))) for a in np.arange(18)*TAU/18]
    # the cap: scales in rows, each lying on the one below, and a stalk with a leaf
    dome=[(.0405,.0690),(.0478,.0700),(.0490,.0745),(.0455,.0835),(.0350,.0925),(.0190,.0980),(0,.0995)]; q.put(P,lathe([(0,.0690)]+dome,0,64),tint=grain('5a371c',90,.4)); D_=spline(dome[1:],60); L=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(D_,axis=0),axis=1))])
    for i in range(9):
        l=.0035+i*.0061; r,y=np.interp(l,L,D_[:,0]),np.interp(l,L,D_[:,1]); r2,y2=np.interp(l+.002,L,D_[:,0]),np.interp(l+.002,L,D_[:,1]); m=max(int(r*TAU/.0092),5); tilt=math.degrees(math.atan2(r-r2,y2-y))
        for j in range(m): a=(j+.5*(i%2))/m*TAU; q.put(P,ball(.0060,(.80,1.0,.30),10,6),(math.sin(a)*(r+.0002),y,math.cos(a)*(r+.0002)),rot(0,math.degrees(a),0)@rot(-tilt-9,0,0),tint=lambda p,k=.78+.4*((i*7+j*5)%6)/5:np.outer(k*(1.12-.45*sm(-.002,.006,p[:,1])),col('8a5a2c')))
    q.put(P,rope([(0,.0970,0),(.0006,.1040,0),(.0030,.1105,.0010),(.0075,.1150,.0015)],lambda t:.0040-.0012*t+.0012*sm(.8,1,t),16),tint=long('6b4425',1,.4))
    leaf=lambda u,v:V(.0050+.0290*u,.1120+.0085*math.sin(u*2.6)-.0050*u,.0010+(v-.5)*.0170*math.sin(min(u*1.06,1)*math.pi)**.6*(1+.34*math.sin(u*20))+.006*u)+V(0,-.0020*abs(v-.5)*2,0); q.put(P,sheet(44,8,leaf,(0,1,0),True),tint=lambda p:np.outer(.8+.4*noise3(p*260,3),col('7d8f3e')))
    # what it stands in: a ring on four bent twigs with brass feet, all of them on the counter: one straight back would stand behind it
    q.put(P,hoop(.0352,.0028,60,1,12),(0,.0245,0),tint=long('6b4425',1,.4,3))
    for k,a in enumerate(math.radians(g) for g in(30,150,210,330)): c=lambda r,y:(math.sin(a)*r,y,math.cos(a)*r); q.put(P,rope([c(.0345,.0290),c(.0385,.0225),c(.0365,.0110),c(.0420,.0030)],lambda t:.0036-.0006*t,18),tint=long('7a4e2a',1,.4,k)); q.put('brass',ball(.0040,(1,.75,1),16,10),c(.0420,.0028)); q.put(P,rope([c(.0365,.0125),c(.018,.0085),(0,.0075,0)],.0020,10),tint=long('7a4e2a',0,.4,k))
    # a plate with what is in it, above the tap, and a button to catch the drops
    n=At(T,(x-.0424,.1003+.0540,z),-90); n.put('brass',plate(disc(.0088,30,.62),.0016,.0005)); n.put(P,plate(disc(.0074,30,.58),.0010,.0003),(0,0,.0012),tint=flat('3a2430')); n.put('brass',plate(crescent(.0036),.0008,.0002),(0,0,.0021))
def weed(T,N,x,z):
    # a jar of pipeweed: buds with little leaves and orange threads behind glass, a cork, a string and a label
    q=At(T,(x,.1000,z),-90)
    N.put('bottle_glass',shell([(.0150,.0004),(.0182,.0020),(.0190,.0050),(.0190,.0240),(.0172,.0290),(.0136,.0315),(.0134,.0345),(.0150,.0352),(.0150,.0368),(.0126,.0368),(.0120,.0350),(.0120,.0318),(.0158,.0284),(.0174,.0238),(.0174,.0055),(.0166,.0034),(.0140,.0022)],0,56),(x,.1000,z))
    jarful(Smaller(Hero('club_weed',group='bar'),(x,.1014,z),.0171/.0615,rot(0,-90,0)),.0615,.094,KINDS[:2],12,.25,.0190,.054,6,2,5)
    q.put(P,lathe([(0,.0320),(.0116,.0320),(.0122,.0370),(.0142,.0385),(.0146,.0440),(.0130,.0462),(0,.0466)],0,40),tint=lambda p:np.outer(.82+.35*noise3(p*400,s_)-.30*(noise3(p*700,3)>.70),col('c39a62')))
    q.put(P,hoop(.0144,.0011,48,1.2,8),(0,.0330,0),tint=lambda p:np.outer(.7+.5*(np.sin(np.arctan2(p[:,0],p[:,2])*60)>0),col('d8c49a'))); [q.put(P,rope([(0,.0330,.0150),(s*.0050,.0355,.0172),(s*.0068,.0325,.0180),(s*.0012,.0318,.0170)],.0007,14),tint=flat('d8c49a')) for s in(-1,1)]
    lab=lambda u,v:V(math.sin((u-.5)*1.15)*.0195,.0085+.0130*v,math.cos((u-.5)*1.15)*.0195); q.put(P,sheet(18,6,lab,(0,0,1),True),tint=lambda p:mix(np.outer(.92+.14*noise3(p*400,2),col('efe0bc')),col('6a2f56'),((np.abs(p[:,1]-.0150)>.0052)&(np.abs(p[:,1]-.0150)<.0060))*1.))
    for k in range(5): b=(k-2)*38; q.put(P,plate([(0,0),(.0009,.0022),(0,.0044-.0005*abs(k-2)),(-.0009,.0022)],.0003,.0001),(0,.0130,.0196),(0,0,b),tint=flat('4d6b45'))
s_=5
def piperest(T):
    # made for the pipe that lies on it (PipeHome in ../club74.py): a dish lined with felt for the bowl, a fork of brass for the stem
    A,B=V(1.2800,.1003,.3170),V(1.2872,.1003,.3500); yaw=math.degrees(math.atan2(*(B-A)[[0,2]])); q=At(T,(A+B)/2,yaw); h=.0169
    q.put(P,lathe([(0,0),(.0118,0),(.0126,.0008),(.0122,.0022),(.0108,.0028),(.0104,.0040),(0,.0042)],0,56,lambda p,g:p*V(1,1,2.35)),tint=long('5a2f22',2,.45)); q.put('brass',lathe([(.0121,.0021),(.0113,.0033),(.0106,.0030)],0,56,lambda p,g:p*V(1,1,2.35)))
    q.put(P,lathe([(0,.0038),(.0046,.0038),(.0034,.0052),(.0026,.0070),(.0040,.0086),(.0030,.0100),(.0044,.0112),(0,.0114)],0,36),(0,0,-h),tint=long('6a3a28',1,.4)); q.put('brass',shell([(0,.0108),(.0044,.0110),(.0066,.0130),(.0072,.0158),(.0064,.0159),(.0056,.0136),(.0036,.0124),(0,.0121)],0,44),(0,0,-h)); q.put(P,shell([(0,.0122),(.0036,.0125),(.0055,.0137),(.0063,.0157),(.0050,.0152),(.0030,.0139),(0,.0135)],0,40),(0,0,-h),tint=grain('6a2f56',600,.35))
    q.put('brass',lathe([(0,.0038),(.0034,.0038),(.0026,.0050),(.0013,.0062),(.0013,.0136),(.0021,.0146),(.0013,.0156),(0,.0158)],0,28),(0,0,h)); [q.put('brass',rope([(0,.0152,h),(s*.0024,.0160,h),(s*.0034,.0182,h),(s*.0030,.0212,h),(s*.0040,.0226,h)],lambda t:.0010-.0002*t,16)) for s in(-1,1)]; [q.put('brass',ball(.0011,(1,1,1),10,7),(s*.0041,.0229,h)) for s in(-1,1)]
    q.put('brass',plate(crescent(.0040),.0010,.0003),(0,.0040,.002),(-90,0,0))
def tray():
    # what the mice roll on: a lacquered tray. Origin on the counter, +X toward whoever rolls. In front a rest of brass for eight that
    # are done (SLOTS in ../club74.py), behind it a mat, what is on it, and the tools
    T=Hero('club_tray',group='tray'); T.reach=.02; A,B,R=.0395,.0600,.0100; k=np.random.default_rng(90)
    def around(d,y,n=14):
        o=[]
        for cx,cz,a0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
            for i in range(n): a=math.radians(a0+90*i/(n-1)); r=R-d; o.append((cx*(A-R)+math.cos(a)*r,y,cz*(B-R)+math.sin(a)*r))
        return o
    flat2=lambda d:[(x,-z) for x,_,z in around(d,0)][::-1]; up=(-90,0,0)
    T.put(P,plate(flat2(.0006),.0034,.0010),(0,.0024,0),up,tint=long('6a3524',2,.45)); T.put(P,plate(flat2(.0052),.0008,.0002),(0,.0044,0),up,tint=lambda p:np.outer(.80+.35*noise3(p*V(90,90,90),3),col('3d2150')))
    T.put(P,rope(around(.0026,.0052),.0030,0,True),tint=long('7c4128',2,.40)); T.put('brass',rope(around(.0026,.0080),.0008,0,True)); T.put('brass',rope(around(.0072,.0050),.00035,0,True))
    for sx in(-1,1):
        for sz in(-1,1): c=V(sx*(A-R),0,sz*(B-R)); T.put('brass',rope([(c[0]+sx*math.cos(a)*(R-.0024),.0053,c[2]+sz*math.sin(a)*(R-.0024)) for a in np.linspace(.15,math.pi/2-.15,10)],.0034)); T.put('brass',ball(.0030,(1,.8,1),16,10),(sx*(A-.008),.0009,sz*(B-.008)))
    for s in(-1,1): T.put('brass',rope([(-.013,.0052,s*(B-.001)),(-.011,.0066,s*(B+.0045)),(0,.0074,s*(B+.0066)),(.011,.0066,s*(B+.0045)),(.013,.0052,s*(B-.001))],lambda t:.0011+.0006*math.sin(t*math.pi),24)); [T.put('brass',ball(.0020,(1,1,1),14,9),(x,.0052,s*(B-.0002))) for x in(-.013,.013)]
    # the rest: two rails with a dip for each
    for x,y in((-.0305,.0066),(-.0190,.0072)):
        T.put('brass',rope([(x,y+.0011*math.cos((z/.0066+.5)*TAU+math.pi)*-1 if abs(z)<.0264 else y+.0011,z) for z in np.linspace(-.0285,.0285,150)],.00095)); [T.put('brass',lathe([(0,.0044),(.0024,.0044),(.0013,.0052),(.0010,y),(0,y)],0,20),(x,0,z)) for z in(-.0285,.0285)]; [T.put('brass',ball(.0016,(1,1,1),14,9),(x,y+.0008,z)) for z in(-.0285,.0285)]
    # moon and stars let into the lacquer
    for z in(.0425,): T.put('brass',plate(crescent(.0058),.0005,.00015),(-.0245,.0049,z),(-90,0,90)); [T.put('brass',plate(star(.0016,4,.36),.0005,.0001),(-.0245+a,.0049,z+b),up) for a,b in((.007,.004),(-.006,-.005),(.004,-.0065))]
    # at the other end the cap of a bottle for what is left over (ASHES in props/club/club_roller.gd)
    q=At(T,(-.0245,.0046,-.0425)); q.put('orb_sea',shell([(0,.0004),(.0068,.0004),(.0078,.0012),(.0088,.0050),(.0093,.0052),(.0088,.0058),(.0080,.0054),(.0070,.0018),(0,.0016)],0,84,lambda p,g:p*np.stack([1+.045*np.sin(g*21)*sm(.0010,.0040,p[:,1])]*3,1)*V(1,0,1)+p*V(0,1,0))); q.put(P,lathe([(0,.0030),(.0045,.0026),(.0070,.0018),(0,.0014)],0,30,lambda p,g:p*np.stack([1+.10*np.sin(g*5+1)]*3,1)*V(1,0,1)+p*V(0,1,0)),tint=grain('8a8688',900,.8,4))
    for a,x in((25,-.0022),(140,.0024)): q.put(P,lathe([(0,-.0030),(.00075,-.0030),(.00085,.0010),(.00095,.0030),(0,.0034)],0,14),(x,.0034,.0006*(1 if x>0 else -1)),rot(0,a,0)@rot(74,0,0),tint=lambda p:mix(np.tile(col('e8d6b4'),(len(p),1)),col('2a2422'),(p[:,1]>.0014)*1.))
    # a matchbox for whoever works here to stand on
    T.put(P,stone((.044,.0600,.058),932,9,.25,.08),(.066,-.0703,0),tint=grain('c79a62',60,.3)); T.put(P,block((.0445,.040,.0400),.6),(.066,-.0703,0),tint=grain('9c2f4a',80,.3))
    # the mat, stitched along its edge
    q=At(T,(.0165,.0047,0)); q.put(P,plate([(math.copysign(.0150,a)*1-math.copysign(.002,a)*(abs(b)>1),math.copysign(.0200,b)-math.copysign(.002,b)*(abs(b)<1.0001 and 0)) for a,b in((1,1),(-1,1),(-1,-1),(1,-1))],.0010,.0004),(0,.0004,0),up,tint=grain('2f5a4c',160,.35,2))
    for i in range(44):
        t=i/44*4; e=int(t); f=(t-e)*2-1; x,z=((.0134,f*.0184),(-f*.0134,.0184),(-.0134,-f*.0184),(f*.0134,-.0184))[e]; q.put('brass',ball(.00036,(1,.6,2.0) if e%2==0 else (2.0,.6,1),8,5),(x,.0011,z))
    # ground, in a heap, and a leaf with the next one begun
    for i in range(230):
        a=k.uniform(0,TAU); r=.0068*math.sqrt(k.uniform()); y=.0060+.0034*(1-(r/.0068)**1.3)*k.uniform(.35,1); K=KINDS[i%2]; s=k.uniform(.00045,.00095); T.put('cream',ball(s,(1,.6,1.6),6,4),(.0125+math.cos(a)*r,y,.0085+math.sin(a)*r*.9),(k.uniform(-40,40),k.uniform(0,360),0),tint=bud_col(K[('body','tip','deep','low')[int(k.integers(4))]])*k.uniform(.8,1.25))
    [T.put('cream',ball(.0006,(1,.6,1.6),6,4),(.0125+x,.0062,.0085+z),tint=bud_col('7fb040')) for x,z in((-.009,.004),(-.008,-.006),(.009,.006),(.010,-.003),(-.0105,-.001),(.002,-.010),(.006,.0102))]
    pap=lambda p:np.tile(col('f4ecd8'),(len(p),1)); T.put(P,sheet(16,12,lambda u,v:V((v-.5)*.0088,.0062+.0024*abs((v-.5)*2)**2,(u-.5)*.0165),(0,1,0),True),(.0205,0,-.0090),(0,12,0),tint=pap)
    for i in range(46): z=k.uniform(-.0068,.0068); T.put('cream',ball(k.uniform(.0004,.0008),(1,.7,1.6),6,4),(.0205+k.uniform(-.0011,.0011)+z*.21,.0067+k.uniform(0,.0007),-.0090+z),(0,k.uniform(0,360),0),tint=bud_col(KINDS[i%2]['body'])*k.uniform(.8,1.25))
    # the grinder, its lid beside it; papers in their booklet; filters in a thimble; buds waiting
    kn=lambda q_,g:q_*np.stack([1+.035*np.sin(g*30)*((q_[:,1]>.0010)&(q_[:,1]<.0050))]*3,1)*V(1,0,1)+q_*V(0,1,0)
    G=At(T,(.0205,.0046,.0415)); G.put('brass',shell([(0,.0004),(.0086,.0004),(.0092,.0010),(.0092,.0050),(.0086,.0056),(.0080,.0052),(.0078,.0030),(0,.0028)],0,90,kn)); 
    for i in range(60): a=k.uniform(0,TAU); r=.0070*math.sqrt(k.uniform()); G.put('cream',ball(k.uniform(.0005,.0010),(1,.7,1.5),6,4),(math.cos(a)*r,.0033+k.uniform(0,.0010),math.sin(a)*r),(0,k.uniform(0,360),0),tint=bud_col(KINDS[i%2]['body'])*k.uniform(.75,1.2))
    for i in range(10): a=i/10*TAU; G.put('brass',lathe([(0,.0025),(.0007,.0025),(.0004,.0052),(0,.0058)],0,8),(math.cos(a)*.0052,0,math.sin(a)*.0052))
    L=At(T,(.0050,.0052,.0445),0,0,0); L.put('brass',lathe([(0,0),(.0088,0),(.0093,.0008),(.0093,.0040),(.0086,.0050),(.0070,.0052),(.0066,.0049),(0,.0049)],0,90,kn),tint=1); L.put('brass',plate(crescent(.0040),.0007,.0002),(0,.0053,0),up)
    W=At(T,(.0215,.0048,-.0420),12); W.put(P,stone((.0090,.0022,.0200),931,7,.4,.1),(0,.0011,0),tint=grain('8e3247',200,.3)); W.put('brass',plate(star(.0026,8,.5),.0004,.0001),(0,.0024,.004),up); [W.put(P,sheet(10,6,lambda u,v,i=i:V((v-.5)*.0080+.0008*i,.0024+.0003*i+(.0026+.001*i)*sm(.3,1,v),(u-.5)*.0186),(0,1,0),True),tint=pap) for i in range(3)]
    H_=At(T,(.0045,.0046,-.0460)); H_.put('brass',shell([(0,.0004),(.0044,.0004),(.0054,.0072),(.0058,.0076),(.0055,.0080),(.0049,.0074),(.0040,.0012),(0,.0010)],0,44,lambda q_,g:q_*np.stack([1-.03*(np.sin(g*18)*np.sin(q_[:,1]*3600)>.4)]*3,1)*V(1,0,1)+q_*V(0,1,0))); [H_.put(P,lathe([(0,0),(.0010,0),(.0010,.0088),(0,.0088)],0,12),(math.cos(i*2.4)*.0024,.0014+.0006*(i%3),math.sin(i*2.4)*.0024),(8*math.cos(i),0,8*math.sin(i*1.7)),tint=grain('d8b888',300,.3,i)) for i in range(7)]
    for x,z,yaw,r,L_,kd,sd in((.0060,.0250,70,.0040,.0135,0,31),(.0140,.0275,-25,.0036,.0115,1,32),(.0075,-.0275,20,.0040,.0130,1,33)):
        M=rot(0,yaw,0)@rot(84,0,0); K_=r/.0170; bud(Smaller(T,(x,.0050+r*.80,z),K_,M),V(0,-L_/K_*.45,0),np.eye(3),.0170,L_/K_,kd,sd,.45,frosty=2)
    # one that is done, for the rest: along X, the mouth end at -X
    J=Hero('club_joint',group='joint'); J.put(P,lathe([(0,-.0072),(.00072,-.0072),(.00078,-.0040),(.00082,-.0030),(.00112,.0050),(.00098,.0060),(.00045,.0067),(.00060,.0073),(.00025,.0079),(0,.0080)],0,20,lambda q_,g:q_*np.stack([1+.05*np.sin(g*2+q_[:,1]*2200)]*3,1)*V(1,0,1)+q_*V(0,1,0)),(0,0,0),(0,0,-90),tint=lambda p:mix(np.tile(col('f4ecd8'),(len(p),1)),col('c99a5a'),(p[:,1]<-.0040)*.9)); J.put('brass',hoop(.00086,.00016,20,1),(-.0039,0,0),(0,0,90))
def bar():
    T=Hero('club_bar',group='bar'); T.reach=.06; x0=.985+BAR; G=Hero('club_bar_glow',group='bar',seen=False)
    # the counter: eight dominoes, on a front of matches with boiled sweets between them, lit from behind
    PIPS={0:[],1:[(0,0)],2:[(-1,-1),(1,1)],3:[(-1,-1),(0,0),(1,1)],4:[(-1,-1),(1,1),(-1,1),(1,-1)],5:[(-1,-1),(1,1),(-1,1),(1,-1),(0,0)],6:[(-1,-1),(1,1),(-1,1),(1,-1),(-1,0),(1,0)]}
    for i,(a,b) in enumerate(((1,4),(4,4),(4,2),(2,5),(5,1),(1,6),(6,3),(3,3))):
        z=-.532+i*.152; T.put(P,stone((.106,.0135,.150),140+i,9,.5,.08),(x0,.0935,z),tint=lambda p:np.outer(.88+.22*noise3(p*40),col('ece0c4'))); T.put(P,block((.092,.0011,.0020),1),(x0,.1003,z),tint=flat('241a22'))
        for n,s in((a,-1),(b,1)):
            for u,w in PIPS[n]: T.put(P,lathe([(0,.0005),(.0052,.0007),(.0060,0)],0,16),(x0+u*.025,.1000,z+s*.037+w*.020),tint=flat('241a22'))
    xf=x0-.036; T.put(P,stone((.020,.012,1.212),420,18,.5,.15),(xf+.002,.0065,0),tint=long('5a3520',2)); T.put(P,stone((.020,.010,1.212),421,18,.5,.15),(xf+.002,.0815,0),tint=long('5a3520',2)); T.put(P,block((.010,.080,1.20),1),(xf+.014,.044,0),tint=flat('2a1620'))
    T.put('brass',rope([(xf-.010,.0855,-.604),(xf-.010,.0855,.604)],.0026))
    for i in range(9):
        z=-.600+i*.150
        for d in(-.0075,0,.0075): T.put(P,stone((.0085,.066,.0082),i+160+int(d*1e4),4,.4,.25),(xf,.0445,z+d),tint=long('c79a62',1,.35,i)); T.put('red_cap',ball(.0068,(1,1.15,1),14,9),(xf,.0785,z+d))
        T.put('brass',hoop(.0098,.0020,24,1),(xf,.044,z),(0,0,0),(.62,1,1.45))
        if i==8: break
        zc=z+.075; T.put('brass',rope([(xf,.0165,zc-.046),(xf,.054,zc-.046),(xf,.0700,zc-.024),(xf,.0750,zc),(xf,.0700,zc+.024),(xf,.054,zc+.046),(xf,.0165,zc+.046),(xf,.0165,zc-.046)],.0022,54))
        g=At(G,(xf+.0030,0,zc),-90); hue=('ffae4a','ff6f9a')[i%2]; g.put(BULB,plate([(-.044,.018),(.044,.018),(.044,.052),(.030,.066),(0,.0735),(-.030,.066),(-.044,.052)],.003,.001),tint=lambda p:np.outer(.30+.34*sm(.074,.02,p[:,1])+.10*noise3(p*160,3),col(hue)))
        q=At(T,(xf-.0012,.043,zc),-90); q.put('brass',plate((crescent(.0150),star(.0165,5,.45))[i%2],.0022,.0006)); [q.put('brass',plate(star(.0050,5,.45),.0018,.0005),(s*.030,-.012,0)) for s in(-1,1)]
    T.put('brass',rope([(x0-.066,.020,-.600),(x0-.066,.020,.600)],.0042)); [(T.put('brass',rope([(x0-.066,.020,z),(x0-.052,.012,z),(x0-.046,.0,z)],.0032,10)),T.put('brass',ball(.0062,(1,1,1),16,10),(x0-.066,.020,z))) for z in(-.600,-.30,0,.30,.600)]
    for s in(-1,1): T.put(P,stone((.098,.088,.014),430+s,9,.4,.2),(x0+.002,.044,s*.604),tint=long('6a3322',1)); T.put('brass',plate(crescent(.022),.003,.001),(x0+.002,.046,s*.611-(.003 if s<0 else 0)),tint=1)
    BT=Hero('club_bottles',group='bar'); BT.reach=.03
    # the back bar: three arches with a mirror of chocolate foil, shelves with a light under every bottle
    bx=X-.052; 
    T.put(P,stone((.100,.100,1.200),440,20,.25,.10),(bx,.050,0),tint=long('5a2f22',2,.42)); T.put(P,block((.112,.010,1.216),2),(bx-.002,.104,0),tint=long('8a5a34',2,.4))
    for i in range(8): z=-.525+i*.150; q=At(T,(bx-.0505,.050,z),-90); q.put(P,stone((.130,.074,.008),450+i,7,.5,.2),tint=long('6e3a28',0,.4,i)); q.put('brass',ball(.0050,(1,1,1),14,9),(0,.008,.007)); q.put('brass',hoop(.0055,.0013,18,1),(0,.001,.007),(90,0,0))
    A=[(-.400,.176),(0,.200),(.400,.176)]
    for j,(zc,w) in enumerate(A):
        h=.400 if j==1 else .360; ar=[(math.cos(t)*w*.92,h-.070+math.sin(t)*.070) for t in np.linspace(0,math.pi,24)]; o=[(-w*.92,.112),(w*.92,.112)]+ar
        T.put('painted_silver' if False else 'iron',plate(o,.002,.0004),(X-.012,0,zc),(0,-90,0),tint=lambda p:np.outer(3.0+1.5*noise3(p*70,j)+.8*(noise3(p*V(260,200,260),j+4)>.63),(1.0,.95,.90)))
        T.put(P,rope([(X-.020,y,zc-x) for x,y in [(-w*.96,.110)]+[(a*1.04,b+.004) for a,b in ar[::-1]]+[(w*.96,.110)]],.0095),tint=long('6a3322',1,.4,j)); T.put('brass',rope([(X-.030,y,zc-x) for x,y in [(-w*.93,.110)]+ar[::-1]+[(w*.93,.110)]],.0026))
        T.put('brass',plate((star(.020,5,.45),crescent(.026),star(.020,5,.45))[j],.004,.001),(X-.028,h+.010,zc),(0,-90,0))
        for k,y in enumerate((.196,.282)):
            ww=w*.90; T.put(P,block((.066,.0065,2*ww),2),(X-.047,y,zc),tint=long('7a4a2c',2,.4,k)); G.put(LIT,rope([(X-.070,y-.0050,zc-ww+.012),(X-.070,y-.0050,zc+ww-.012)],.0016),tint=flat('ffb86a',.62)); T.put('brass',rope([(X-.0805,y+.010,zc-ww),(X-.0805,y+.010,zc+ww)],.0012))
        for k,(y,hm) in enumerate(((.109,.078),(.1995,.074),(.2855,.066))):
            z=zc-w*.86
            while z<zc+w*.80:
                r=rng.uniform(.0115,.0190); 
                if z+2*r>zc+w*.88: break
                t=abs((z+r-zc)/(w*.92)); room=(h-.070+.070*math.sqrt(max(1-t*t,0)))-y-.012; hh=min(rng.uniform(.70,1.0)*hm,room if k==2 else 9)
                if hh>.028: bottle(BT,(X-.047+rng.uniform(-.010,.006),y,z+r),r,hh,('c8413a','3f9fa6','e9a23c','6fae5c','9f7fe0','e07aac','e8dcc0')[int(rng.integers(7))],int(rng.integers(4)),int(rng.integers(3)))
                z+=2*r+rng.uniform(.003,.012)
    for z,w in((-.590,.022),(-.206,.026),(.206,.026),(.590,.022)): T.put(P,stone((.056,.400,w),470+int(z*50),16,.5,.15),(X-.030,.300,z),tint=long('5a2f22',1,.42)); T.put('brass',ball(.0085,(1,1,1),18,11),(X-.030,.505,z)); [T.put('brass',plate(star(.0085,5,.45),.002,.0006),(X-.0580,y,z),(0,-90,0)) for y in(.17,.33)]
    T.put(P,stone((.070,.026,1.216),480,20,.6,.10),(X-.036,.492,0),tint=long('6a3322',2,.42)); [T.put('brass',ball(.0048,(.7,1,1),12,8),(X-.072,.492,-.57+i*.060)) for i in range(20)]
    # overhead a rack with thimbles upside down, hung from the joists, and an awning of old wallpaper
    for z in(-.40,.40): T.put('iron',rope([(x0+.012,.430,z),(x0+.012,H,z)],.0016),tint=2.2)
    for d in(-.030,.030): T.put('brass',rope([(x0+.012+d,.310,-.520),(x0+.012+d,.310,.520)],.0026))
    for z in(-.40,.40): T.put('brass',rope([(x0-.018,.310,z),(x0-.012,.350,z),(x0+.012,.430,z),(x0+.036,.350,z),(x0+.042,.310,z)],.0020,24))
    for i in range(17):
        if i%6==5: continue
        z=-.480+i*.060; f=lambda q,g:q*np.stack([1-.03*(np.sin(g*20)*np.sin(q[:,1]*1100)>.3)]*3,1); T.put('brass' if i%3 else 'iron',shell([(.0105,-.002),(.0130,-.004),(.0165,-.034),(.0172,-.0365),(.0158,-.036),(.0120,-.006),(.0100,-.0035)],0,40,f),(x0+.012,.3110,z),tint=1 if i%3 else 2.6); T.put('brass' if i%3 else 'iron',lathe([(0,.001),(.0085,0),(.0122,-.004),(.0110,-.006),(0,-.004)],0,30),(x0+.012,.3110,z),tint=1 if i%3 else 2.6)
    n=160; aw=lambda u,v:V(X-.006-.235*v,.640-.090*v-.012*math.sin(v*math.pi),-.630+1.26*u)+V(0,-.0035*abs(math.sin(u*21*math.pi)),0); st=lambda p:mix(np.outer(.85+.3*noise3(p*50,3),col('efe0bc')),np.outer(.85+.3*noise3(p*50,4),col('9c2f4a')),(np.sin((p[:,2]+.63)/1.26*21*math.pi)>0)*1.); T.put(P,sheet(n,10,aw,(0,1,0),True),tint=st)
    T.put(P,sheet(n*2,5,lambda u,v:aw(u,1.0)+V(-.002,-(.022+.018*abs(math.sin(u*21*math.pi))**.7)*v,0),(-1,0,0),True),tint=st); T.put(P,rope([aw(i/80,1.0) for i in range(81)],.0030),tint=flat('d9a23c')); [T.put('iron',rope([(X-.01,.52,s*.61),(X-.12,.545,s*.61),aw(.5+s*.484,1.0)],.0028,14),tint=2) for s in(-1,1)]
    keg(T,x0+.0235,.075)
    # stools: caps on cotton reels, a ring of brass for the feet
    for i,z in enumerate(STOOLS): stool(At(T,(STX,0,z),i*31),i)
    N=Hero('club_bar_glass',group='bar'); weed(T,N,x0-.002,.398); piperest(T)
    # for buttons only; olives on pins; napkins under a pebble; a small slate for whatever is on
    N.put('bottle_glass',shell([(.0165,0),(.0190,.003),(.0195,.030),(.0170,.036),(.0175,.040),(.0165,.0402),(.0160,.036),(.0182,.029),(.0178,.004),(.0160,.0016)],0,36),(x0+.010,.1000,-.340)); 
    for i in range(15): T.put(('red_cap','brass','orb_sea','lilac','star_white')[i%5],lathe([(0,.0010),(.0040,.0010),(.0058,.0020),(.0064,.0010),(.0060,-.0004),(0,-.0004)],0,24),(x0+.010+math.sin(i*2.4)*.0085,.1030+(i//3)*.0042,-.340+math.cos(i*2.4)*.0085),(rng.uniform(-24,24),0,rng.uniform(-24,24)))
    q=At(T,(x0+.004,.1000,.520),20); cap_(q,(0,.0055,0),.017,'orb_sea',1,-1)
    for i in range(6): a=i*1.05; q.put(P,ball(.0048,(1,1.15,1),14,9),(math.sin(a)*.0080,.0085+.0015*(i%2),math.cos(a)*.0080),tint=grain('7a8a3c',300,.3,i)); q.put('red_cap',ball(.0017,(1,1,1),8,6),(math.sin(a)*.0080,.0135+.0015*(i%2),math.cos(a)*.0080))
    q=At(T,(x0-.020,.1000,-.500),-14); [q.put(P,block((.030,.0011,.030),.8),(.0004*math.sin(i*3),.0010+i*.0012,.0004*math.cos(i*5)),(0,i*2.0,0),tint=grain('efe6d2',120,.2,i)) for i in range(8)]; q.put(P,ball(.0085,(1.2,.6,1),18,11),(0,.0148,0),tint=grain('6a6a76',200,.4))
    q=At(T,(x0+.020,.1000,-.440),-70,-12); q.put(P,stone((.054,.066,.004),495,7,.3,.2),(0,.036,0),tint=long('8a6238',1)); q.put(P,block((.046,.058,.0030),.8),(0,.036,.0012),tint=grain('22282c',160,.35))
def stool(q,i):
    q.put(P,lathe([(0,0),(.0230,0),(.0245,.002),(.0240,.006),(.0120,.0105),(.0105,.014),(.0105,.040),(.0125,.044),(.0220,.0475),(.0225,.050),(0,.050)],0,40),tint=grain('caa06a',60,.3,i)); q.put(P,lathe([(.0105,.014)]+[(.0150+(.0012 if k%2 else 0),.0155+k*.0021) for k in range(11)]+[(.0105,.040)],0,30),tint=flat(('8e2f44','24505a','d9a23c','6a3a72','4d6b45')[i%5]))
    q.put('brass',hoop(.0250,.0017,44,1),(0,.0195,0)); [q.put('brass',rope([(math.sin(a)*.010,.0195,math.cos(a)*.010),(math.sin(a)*.025,.0195,math.cos(a)*.025)],.0013)) for a in np.arange(4)*TAU/4]
    cap_(q,(0,.0490,0),.0275,'red_cap' if i%2 else 'orb_sea',1,1); q.put(P,lathe([(0,.0125),(.012,.0118),(.021,.0098),(.0245,.0055),(.0235,.001),(0,0)],0,40,lambda w,g:w*np.stack([1+.012*np.cos(g*8)]*3,1)*V(1,0,1)+w*V(0,1,0)),(0,.0560,0),tint=lambda p:np.outer((.8+.4*noise3(p*70,i))*(1-.35*np.exp(-(np.hypot(p[:,0],p[:,2])/.003)**2)),col('7a2440'))); q.put('brass',ball(.0020,(1,.6,1),12,7),(0,.0683,0)); q.put(P,hoop(.0238,.0014,44,1),(0,.0578,0),tint=flat('d9a23c'))

def tin(q,L,W,h):
    # a sardine tin, open; around the origin, front +Z
    r=.034; n=96
    def ring(k,y,o=0.0):
        P_=[]; 
        for t in np.arange(n)/n*TAU: P_.append(V(math.copysign(1,math.cos(t))*(L/2-r)+math.cos(t)*(r+k),y,math.copysign(1,math.sin(t))*(W/2-r)+math.sin(t)*(r+k)))
        return np.array(P_)
    rows=[(-.006,.0045),(-.001,.0060),(0,.0100),(0,h*.36),(-.0022,h*.42),(-.0022,h*.56),(0,h*.62),(0,h*.86),(.0035,h*.90),(.0048,h*.96),(.0035,h*1.02),(-.001,h*1.03),(-.0040,h*.98),(-.0050,h*.55)]
    p=grid([ring(k,y) for k,y in rows],False,None,V(0,1,0)); d=(p.n[:n*4,[0,2]]*p.v[:n*4,[0,2]]).sum()
    if d<0: p.n=-p.n; p.f=p.f[:,::-1]
    q.put('iron',p,tint=lambda w:np.outer(2.5+.5*noise3(w*60,3),(1,1,1.02))); q.put(P,block((L-.02,.004,W-.02),1),(0,.006,0),tint=flat('1a141c'))
def sofa(q,c,trim,j):
    L,W,h=.352,.112,.0285; tin(q,L,W,h)
    for s in(-1,1): [q.put('brass',lathe([(0,0),(.0050,0),(.0066,.003),(.0058,.0070),(0,.0075)],0,20),(s*(L/2-.026),0,z*(W/2-.024))) for z in(-1,1)]
    # the label, half worn off: waves and three fish
    for i in range(5): x=-.104+i*.052; q.put('brass' if i%2 else 'orb_sea',plate([(math.cos(a)*.0135,math.sin(a)*.0058) for a in np.arange(20)/20*TAU],.0014,.0005),(x,.0148,W/2-.0024)); q.put('brass' if i%2 else 'orb_sea',plate([(0,0),(-.0085,.0062),(-.0085,-.0062)],.0014,.0005),(x-.0115,.0148,W/2-.0024))
    for s in(-1,1): cushion(q,(s*.0720,.0335,.0035),(.140,.0170,.096),4,3,c,j*7+s,None,.30)
    # arms: bolsters with rosettes
    for s in(-1,1):
        q.put(P,rope([(s*.1580,.0520,-.044),(s*.1580,.0520,.044)],.0150),tint=grain(c,60,.34,j+s)); q.put(P,lathe([(0,.006),(.004,.0055),(.0125,.002),(.0150,-.003),(0,-.003)],0,40,lambda w,g:w*np.stack([1+.05*np.cos(g*12)]*3,1)*V(1,0,1)+w*V(0,1,0)),(s*.1580,.0520,.0445),(90,0,0),tint=grain(c,90,.4,j)); q.put('brass',ball(.0034,(1,1,.8),14,9),(s*.1580,.0520,.0505)); q.put(P,rope([(s*(.158+math.sin(a)*.0150),.0520+math.cos(a)*.0150,.0440) for a in np.linspace(0,TAU,30)],.0013),tint=flat(trim)); q.put(P,stone((.024,.022,.084),j*9+s+80,8,.6,.2),(s*.1580,.0390,0),tint=grain(c,60,.34,j))
    # the lid: up behind and rolled over, with the key still in it, and velvet buttoned onto it
    lid=spline([(0,.026,-.0530),(0,.056,-.0590),(0,.086,-.0665),(0,.108,-.0720),(0,.1185,-.0700),(0,.1215,-.0620),(0,.1150,-.0555),(0,.1085,-.0590),(0,.1100,-.0650)],48); q.put('iron',sheet(30,48,lambda u,v:V((u-.5)*(L-.030),0,0)+lid[int(round(v*48))],(0,0,1),True),tint=lambda p:np.outer(2.4+.5*(np.abs(np.sin(p[:,0]*70))>.96),(1,1,1)))
    p,t,B=tuft((.312,.0180,.066),7,2,j+40,.34,c); R=rot(90-11,0,0); q.put(P,p,(0,.0715,-.0535),R,tint=t); [q.put('brass',ball(.0020,(1,.6,1),10,6),V(0,.0715,-.0535)+R@V(*b),R) for b in B]
    q.put('brass',rope([(L/2-.022,.1140,-.0635),(L/2+.010,.1140,-.0635)],.0030)); q.put('brass',hoop(.0100,.0026,26,1),(L/2+.019,.1140,-.0635),(90,0,0))
    # two pillows somebody embroidered
    for s,k in((-1,'d9b27a'),(1,'3f6a72')): q.put(P,stone((.036,.036,.0130),j*5+s+60,10,1.0,.3),(s*.1290,.0665,-.0270),rot(-24,s*-16,s*9),tint=grain(k,70,.34,j)); q.put('brass',plate(star(.0085,5,.45) if s<0 else crescent(.0085),.0010,.0003),V(s*.1290,.0665,-.0270)+rot(-24,s*-16,s*9)@V(0,0,.0064),rot(-24,s*-16,s*9))
    # fringe below the tin
    q.put(P,sheet(140,2,lambda u,v:V((u-.5)*(L-.05),.0088-.0076*v*(.75+.25*math.sin(u*400)),W/2-.0005),(0,0,1),True),tint=lambda p:np.outer(.6+.6*(np.sin(p[:,0]*1900)>0),col(trim)))

def cheese(T):
    # a wedge of cheese that is also a lamp, on a slice of a branch; somebody could not wait. Its point looks along -Z of its own
    Q=((CHEESE[0],0,CHEESE[1]),-28); q=At(T,*Q); c0=.0155; h=.082; R0=.158; a=math.radians(21.5); z0=-.083; sx=lambda k,*d:k*np.log(sum(np.exp(np.clip(x/k,-60,60)) for x in d))
    bark=lambda p,g:p*np.stack([1+.018*np.sin(g*5+1)+.010*np.sin(g*17)+.006*np.sin(g*41)]*3,1)*V(1,0,1)+p*V(0,1,0)
    q.put(P,lathe([(0,0),(.094,0),(.1000,.0030),(.1005,.0090),(.0965,.0130),(0,.0135)],0,130,bark),tint=lambda p:np.outer(.60+.6*noise3(p*V(160,30,160),3),col('5a3a28'))); q.put(P,lathe([(0,.0128),(.0925,.0128),(.0935,.0142),(.0915,.0154),(0,.0154)],0,130,bark),tint=lambda p:np.outer((.86+.22*noise3(p*60,2))*(1-.20*(np.sin(np.hypot(p[:,0]-.006,p[:,2]+.004)*620+3*noise3(p*30,5))>.55)),col('d0a468')))
    side=lambda p:np.abs(p[:,0])*math.cos(a)-(p[:,2]-z0)*math.sin(a); far=lambda p:np.hypot(p[:,0],p[:,2]-z0); flat_=lambda p,e=0:np.abs(p[:,1]-c0-h/2)-h/2-e
    body=lambda p:sx(.0022,side(p),far(p)-R0,flat_(p)); f=body; on=lambda s,r,y:(s*math.sin(a)*r,c0+y,z0+math.cos(a)*r)
    H_=[(on(1,.128,.050),.0150),(on(1,.092,.028),.0105),(on(1,.076,.062),.0085),(on(1,.112,.012),.0070),(on(1,.148,.022),.0080),(on(1,.052,.030),.0060),(on(-1,.120,.034),.0160),(on(-1,.084,.056),.0100),(on(-1,.070,.020),.0075),(on(-1,.146,.064),.0085),(on(-1,.100,.010),.0060),((.012,c0+h,.030),.0130),((-.020,c0+h,.048),.0085),((.004,c0+h,-.012),.0070),((.030,c0+h,.058),.0065)]
    for c,r in H_: f=cut(.0022,f,ell(c,r))
    for c,r in(((.006,c0+h+.002,z0+.012),.0150),((-.007,c0+h-.012,z0+.004),.0115),((.004,c0+h-.028,z0-.003),.0105)): f=cut(.0012,f,ell(c,r))     # small teeth
    K=Hero('club_cheese',group='lounge',seen=False); At(K,*Q).put(C%'club_cheese',skin(f,(-.068,.010,-.092),(.068,.106,.082),.0024),tint=lambda p:np.outer(.90+.18*noise3(p*50,3)-.40*sm(.0030,.0120,-body(p)),lin('eda32c')*2))
    # the rind, waxed red, with a stamp that means nothing
    q.put(P,skin(lambda p:sx(.0016,side(p)-.0006,R0-.0005-far(p),far(p)-R0-.0062,flat_(p,.0010)),(-.072,.010,.040),(.072,.104,.088),.0022),tint=grain('a83a2c',90,.30)); [q.put('brass',plate(star(r_,5,.45),.0012,.0004),(math.sin(b)*(R0+.0056),c0+h*.5,z0+math.cos(b)*(R0+.0056)),(0,math.degrees(b),0)) for b,r_ in((-.20,.0085),(0,.0125),(.20,.0085))]
    # a flag, so that it belongs to somebody, and what fell off
    q.put(P,rope([(-.008,c0+h-.012,.014),(-.010,c0+h+.056,.012)],.0014),tint=long('d9b27a',1)); q.put(P,sheet(16,6,lambda u,v:V(-.010+.034*u,c0+h+.054-.022*v+(v-.5)*-.006*u,.012+.0030*math.sin(u*6)),(0,0,1),True),tint=lambda p:mix(np.outer(.85+.3*noise3(p*200,1),col('2f6f78')),col('efe0bc'),(np.abs(p[:,1]-c0-h-.043)<.0030)*1.)); q.put('brass',ball(.0024,(1,1,1),12,8),(-.010,c0+h+.057,.012))
    for i,(x,z,s) in enumerate(((.030,-.068,.0050),(-.024,-.076,.0036),(.042,-.052,.0030),(.018,-.086,.0026),(-.046,-.050,.0034))): q.put(P,stone((s*1.5,s,s*1.2),i+40,5,.5,.8),(x,.0152+s*.45,z),(0,i*50,0),tint=grain('e8a83a',300,.3,i))
def lounge():
    T=Hero('club_lounge',group='lounge'); T.reach=.05
    for j,(x,c,t) in enumerate(zip(SOFAS,('8a2f56','2f6f78'),('d9a23c','e0b060'))): sofa(At(T,(x,0,SZ),180),c,t,j)
    # a chessboard nobody finishes on a third table, a drink forgotten on each
    for j,x in enumerate(SOFAS): T.put('iron' if j else 'brass',shell([(.0060,0),(.0070,.001),(.0084,.0125),(.0078,.0128),(.0062,.0020),(.0052,.0015)],0,24),(x+.002,.055,1.030),tint=2.4 if j else 1)
    # lamps under the gallery: thimbles with fringes, on cords
    G=Hero('club_lamp_glow',group='lounge',seen=False)
    for x,z,y,c in((SOFAS[0]+.02,1.090,.285,'8a2f56'),(SOFAS[1]+.02,1.090,.285,'2f6f78'),(CLOAK[0],1.120,.300,'b8763a'),(-1.36,.60,.300,'6a3a72')):
        T.put('ink',rope([(x,GY-GT,z),(x,y+.036,z)],.0011)); T.put('brass',lathe([(0,.040),(.0050,.039),(.0070,.032),(.0110,.029),(0,.029)],0,24),(x,y,z)); T.put(P,shell([(.0110,.031),(.0230,.024),(.0370,.004),(.0385,.0),(.0372,.0),(.0350,.005),(.0218,.0225),(.0105,.0290)],0,48,lambda w,g:w*np.stack([1+.022*np.cos(g*12)]*3,1)*V(1,0,1)+w*V(0,1,0)),(x,y,z),tint=grain(c,80,.4)); T.put(P,sheet(150,2,lambda u,v,x=x,y=y,z=z:V(x+math.sin(u*TAU)*.0378,y-.011*v*(.7+.3*math.sin(u*330)),z+math.cos(u*TAU)*.0378),(0,0,1),True),tint=lambda p:np.outer(.6+.6*(np.sin(np.arctan2(p[:,0]-x,p[:,2]-z)*70)>0),col('e0b060'))); G.put(LIT,ball(.0098,(1,1.15,1),18,11),(x,y+.010,z),tint=flat('ffc88a',.62))
    cheese(T)
    # the cloakroom: a counter made of a pencil case, coats on pins, numbers on threads, a bell nobody dares to ring
    cx,cz=CLOAK; q=At(T,(cx,0,cz)); q.put(P,stone((.330,.078,.050),700,12,.35,.12),(0,.042,0),tint=long('4a2a3a',0,.42)); q.put(P,block((.350,.010,.072),2.4),(0,.086,-.004),tint=long('8a5a34',0,.42)); 
    for i in range(5): q.put(P,stone((.054,.056,.007),702+i,7,.5,.2),(-.124+i*.062,.043,-.0255),tint=long('6a3a4e',1,.4,i)); q.put('brass',plate(crescent(.0105) if i%2 else star(.0110,5,.45),.0018,.0005),(-.124+i*.062,.043,-.0300),(0,180,0))
    q.put('brass',lathe([(0,.0135),(.0020,.0135),(.0022,.0115),(.0085,.0095),(.0125,.0040),(.0130,.0015),(0,.0015)],0,34),(.100,.0910,-.008)); q.put(P,lathe([(0,.0020),(.0140,.0020),(.0145,0),(0,0)],0,34),(.100,.0910,-.008),tint=grain('3a2430'))
    q.put(P,block((.052,.003,.036),1),(-.030,.0925,-.004),(0,8,0),tint=grain('efe0bc',90,.2)); q.put(P,rope([(-.012,.0945,-.014),(.008,.0975,.006),(.020,.112,.020)],lambda t:.0009+.0026*math.sin(t*math.pi)**2,14),tint=flat('d8c8e0'))
    # board with pins and coats behind it, by the wall
    wz=Z-.012; q=At(T,(cx,0,wz),180); q.put(P,stone((.470,.026,.012),715,14,.5,.2),(0,.220,.004),tint=long('5a3520',0)); 
    for i,(c,l,w) in enumerate((('8e2f44',.115,.052),('24505a',.128,.056),('c8942e',.092,.046),('4d6b45',.124,.056),('6a3a72',.104,.050),('b8a88a',.120,.054),('3a3040',.132,.058))):
        x=-.198+i*.066; q.put('brass',rope([(x,.222,.008),(x,.219,.022),(x,.224,.027)],.0016,10)); q.put('brass',ball(.0030,(1,1,1),12,8),(x,.2245,.0275))
        coat=lambda u,v,x=x,l=l,w=w,i=i:V(x+(u-.5)*w*(.42+.58*min(v*3.2,1)**.7),.2205-.006*abs(u-.5)*4-l*v,.0145+.0075*math.sin(u*TAU*2.5+i)*(.35+v)+.0050*math.cos((u-.5)*3)); q.put(P,sheet(44,16,coat,(0,0,1),True),tint=lambda p,c=c,x=x,i=i:np.outer((.72+.5*noise3(p*V(70,14,70),i))*(1-.5*(np.abs(p[:,0]-x)<.0010)),col(c))); [q.put('brass',ball(.0016,(1,1,.6),10,6),(x+.004,.2205-l*(.30+.17*k),.0275)) for k in range(4)]
        q.put(P,plate([(-.006,-.008),(.006,-.008),(.006,.006),(0,.010),(-.006,.006)],.0008,.0002),(x-.012,.196,.0290),(0,0,8-i*3),tint=flat('efe0bc'))
    for i,(x,c) in enumerate(((-.16,'8a5a34'),(-.10,'3a3040'),(.02,'8e2f44'),(.13,'24505a'))): h=At(q.T,q.o+q.R@V(x,.245,.010),180+i*9); q.T.put(P,shell([(0,.026),(.012,.0255),(.0155,.022),(.0165,.006),(.0290,.001),(.0300,-.0008),(.0280,-.0010),(.0150,.0035),(.0140,.020),(0,.0235)],0,40),h.o+V(0,-.0045+.010,0),h.R,tint=grain(c,80,.36,i))
    q.put(P,stone((.300,.010,.046),720,10,.4,.2),(-.03,.243,.020),tint=long('5a3520',0,.4,3))
    for i in range(3): T.put(P,lathe([(0,0),(.013,0),(.0140,.002),(.0130,.046),(.0140,.0480),(0,.048)],0,26),(cx-.200,0,cz-.005+i*.0001),tint=grain('24505a')) if i==0 else T.put(P,rope([(cx-.200+.006*i-.009,.02,cz-.004),(cx-.196+.010*i-.014,.085,cz+.004*i-.006),(cx-.196+.010*i-.010,.095,cz+.004*i),(cx-.196+.010*i-.004,.086,cz+.004*i+.004)],.0019,18),tint=flat(('','8a5a34','c8942e')[i]))

def jar():
    # a jar somebody buried and forgot: lying on its side in the earth beyond the wall, its mouth in the hall
    T=Hero('club_jar',group='jar'); T.reach=.06; L=JX1-JX2; ax=lambda x,y,z:V(x,JA+y,JZ+z)
    prof=[(JN,JX0+.012),(JN,JX0-.075),(JN+.006,JX0-.085),(JR*.80,JX1+.055),(JR*.95,JX1+.010),(JR,JX1-.050),(JR,JX2+.090),(JR*.965,JX2+.045),(JR*.86,JX2+.014),(JR*.70,JX2+.002),(0,JX2)]
    N=Hero('club_jar_glass',group='jar'); n=72
    # rings about the X axis; drawn from inside only, for nobody ever sees it from outside
    rows=[np.stack([np.full(n,x),JA+np.cos(np.arange(n)/n*TAU)*max(r,1e-4),JZ+np.sin(np.arange(n)/n*TAU)*max(r,1e-4)],1) for r,x in spline([(r,x) for r,x in prof],64)]; p=grid(rows,False,None,V(1,0,0)); d=((p.v-V(0,JA,JZ))[:,1:]*p.n[:,1:]).sum()
    if d>0: p.n=-p.n; p.f=p.f[:,::-1]
    N.put('bottle_glass',p)
    for r,x in((JN+.002,JX0-.018),(JN+.002,JX0-.040),(JN+.002,JX0-.062)): T.put('bottle_glass',hoop(r,.0030,72,1),ax(x,0,0),(0,0,90))
    T.put('brass',hoop(JN+.006,.0085,80,1.4,14),ax(JX0+.012,0,0),(0,0,90)); T.put(P,hoop(JN+.010,.0048,72,1.2),ax(JX0-.004,0,0),(0,0,90),tint=grain('8e2f44',90,.3))
    # mortar between the ring and the stones
    edge=lambda a:max(JN,min(.156/max(abs(math.sin(a)),1e-3),(.162 if math.cos(a)>0 else JA)/max(abs(math.cos(a)),1e-3)))
    T.put(P,sheet(5,96,lambda u,v:V(-X-.004,JA+math.cos(v*TAU)*(JN-.004+(edge(v*TAU)+.012-JN)*u),JZ+math.sin(v*TAU)*(JN-.004+(edge(v*TAU)+.012-JN)*u)),(1,0,0),True),tint=lambda p:np.outer(.55+.5*noise3(p*70,3),col('4a3f4c')))
    # and behind that a bell around jar and earth, or one looks past the glass into nothing
    bell=np.array([(-X-.006,JN+.004),(-1.650,.250),(-1.700,.470),(-2.300,.480),(-2.640,.001)]); at=lambda u,v:(lambda x,r:V(x,JA+math.cos(v*TAU)*r,JZ+math.sin(v*TAU)*r))(np.interp(u*4,range(5),bell[:,0]),np.interp(u*4,range(5),bell[:,1]))
    T.put(P,sheet(20,72,at,(-1,0,0),True),tint=lambda p:np.outer(.7+.7*noise3(p*40,3),col('4a3830')))
    # the lid leans on the wall beside it
    q=At(T,(-X+.052,.150,JZ+.305),90,-9); q.put('red_cap',lathe([(0,.010),(.120,.010),(.132,.012),(.138,.008),(.139,-.012),(.134,-.014),(.131,.0),(0,.002)],0,110,lambda w,g:w*np.stack([1+.010*np.sin(g*55)*sm(.130,.137,np.hypot(w[:,0],w[:,2]))]*3,1)*V(1,0,1)+w*V(0,1,0)),(0,0,0),(90,0,0)); q.put(P,plate(disc(.092,48),.0012,.0004),(0,0,.0100),tint=flat('efe0bc')); q.put(P,plate(crescent(.040),.0012,.0004),(0,.012,.0112),tint=flat('a87a34')); [q.put('brass',plate(star(.0085,5,.45),.0012,.0003),(math.cos(a)*.076,math.sin(a)*.076,.0112)) for a in np.arange(12)*TAU/12]
    # earth around it, with everything one finds in earth
    m,k=40,34; E=lambda u,v:V(JX0-.090-(JX0-JX2+.090-.09)*u-.16*math.sin(u*math.pi*.5)**8,JA,JZ)+V(0,math.cos(v*TAU),math.sin(v*TAU))*((.190+.200*math.sin(min(u*4.5,1)*math.pi/2)-.24*max(u-.80,0)**1.0*5*.30)*(1+.07*math.sin(v*TAU*3+u*9)+.05*math.sin(v*TAU*7-u*14)))
    R_=[[E(i/m,j/k) for j in range(k)] for i in range(m+1)]; R_.append([V(JX2-.115,JA,JZ)+V(0,math.cos(j/k*TAU),math.sin(j/k*TAU))*1e-4 for j in range(k)]); e=grid([np.array(r) for r in R_],False,None,V(1,0,0)); d=((e.v-V(0,JA,JZ))[:,1:]*e.n[:,1:]).sum()
    if d>0: e.n=-e.n; e.f=e.f[:,::-1]
    D=Hero('club_jar_earth',group='jar'); D.reach=.08; D.put(P,e,tint=lambda p:np.outer(.55+.8*noise3(p*26,3)*noise3(p*90,5)+.2*noise3(p*200,1),col('5a4234')))
    g=np.random.default_rng(5)
    for i in range(46):
        u,v=g.uniform(.12,.93),g.uniform(0,1); a=E(u,v); c=V(a[0],JA,JZ); o=unit(a-c); s=g.uniform(.008,.024)
        if i%5<3: D.put(P,ball(s,(1.2,.8,1),16,10,lambda w,i=i:w*(1+.10*noise3(w*120,i))[:,None]),a-o*s*.4,rot(i*40,i*70,0),tint=grain(('8a8290','6d6472','9a8a78')[i%3],70,.4,i))
        elif i%5==3: D.put('brass' if i%2 else 'red_cap',lathe([(0,.0016),(.007,.0016),(.0105,.0032),(.0120,.0022),(.0118,0),(0,0)],0,30),a-o*.003,to((0,0,0),-o))
        else: D.put('ivory' if i%2 else 'bone',rope([a-o*.004,a-o*.010+V(.012,.004,.006),a-o*.004+V(.026,.002,.010)],.0034,10))
    for i in range(12):
        v=g.uniform(0,1); u=g.uniform(.15,.7); pts=[E(min(u+t*.28,.96),v+.16*math.sin(t*3+i)*t)-unit(E(min(u+t*.28,.96),v+.16*math.sin(t*3+i)*t)-V(E(min(u+t*.28,.96),v)[0],JA,JZ))*.004 for t in np.linspace(0,1,7)]; D.put(P,rope(pts,lambda t:.0085*(1-.75*t),26),tint=grain('9a7a5a',110,.4,i))
    F=Hero('club_jar_glow',group='jar',seen=False)
    for i,(u,v) in enumerate(((.42,.18),(.46,.20),(.44,.155),(.70,.86),(.73,.84),(.60,.70),(.63,.725),(.30,.80),(.86,.10))):
        a=E(u,v); o=unit(a-V(a[0],JA,JZ)); s=g.uniform(.010,.020); up=unit(-o*.6+V(0,1,0)); D.put(P,rope([a,a+up*s*1.3],s*.16),tint=flat('d8d0c0')); F.put(LIT,lathe([(0,s*.75),(s*.45,s*.62),(s*.85,s*.25),(s*.95,0),(s*.6,.0),(0,s*.05)],0,26),a+up*s*1.2,to((0,0,0),up),tint=flat(('4fe0c8','9a7cff','4fe0c8')[i%3],.40))
    # its floor: rounds of cork on moss, and boards that follow the curve
    half=lambda x,y=JF:math.sqrt(max((JR-.012)**2-(JA-y)**2,0)) if x<JX1+.02 else math.sqrt(max((JN-.004)**2-(JA-y)**2,1e-6))
    n=19
    for i in range(n):
        x1=JX0+.010-i*.0430; x0=x1-.0415; xm=(x0+x1)/2; t=np.clip((JX1+.075-xm)/.10,0,1); hw=half(9)*(1-t)+half(-9)*t; e=np.clip((xm-(JX2+.01))/.05,0,1)**.5; hw*=e
        if hw>.03: slab(T,x0,x1,JF-.012,JF,JZ-hw,JZ+hw,('6a4a34','745239','5e412e')[i%3],i+720,2,9,.3,.25)
    # steps up to it, books again: whoever built all this had read them
    for i,(x0,x1,h,c) in enumerate(((-1.500,-1.420,.030,'8e2f44'),(-1.545,-1.465,.060,'24505a'),(-1.590,-1.510,.090,'c8942e'))): z0,z1=JZ-.105,JZ+.105; T.put(P,stone((x1-x0-.006,.022,z1-z0-.008),760+i,8,.3,.1),((x0+x1)/2-.002,h-.015,JZ),tint=flat('e0d2b0')); [T.put(P,block((x1-x0,.0050,z1-z0),1.4),((x0+x1)/2,h-.015+s*.0125,JZ),tint=grain(c,50,.4,i)) for s in(-1,1)]; T.put(P,rope([(x1-.002,h-.015,z0),(x1-.002,h-.015,z1)],.0148),tint=grain(c,50,.4,i)); [T.put('brass',rope([(x1-.006,h-.003,z),(x1+.0125,h-.015,z),(x1-.006,h-.027,z)],.0014,12)) for z in(JZ-.06,JZ-.05,JZ+.05,JZ+.06)]
    T.put(P,stone((.05,.026,.206),770,8,.3,.1),(-1.575,.102,JZ),tint=long('6a4a34',2))
    # inside: a rug, cushions, a low table with a flame, books, a garland of paper stars
    rr=.205; T.put(P,lathe([(0,.0028),(rr-.004,.0024),(rr,.0008),(rr-.002,0)],0,96,lambda w,g:w*np.stack([1+.012*np.sin(g*48)*sm(rr*.93,rr,np.hypot(w[:,0],w[:,2]))]*3,1)*V(1,0,1)+w*V(0,1,0)),(-2.12,JF,JZ),tint=lambda p:rug(p-V(-2.12,0,JZ),rr))
    for j,(x,z,yaw) in enumerate(CUSHIONS):
        q=At(T,(x,JF+.002,z),yaw); c=('8a2f56','2f6f78','b8763a')[j]; cushion(q,(0,.0125,0),(.108,.0200,.108),2,2,c,j+50,None,.30); q.put(P,rope([(math.copysign(.044,math.cos(a))+math.cos(a)*.010,.0120,math.copysign(.044,math.sin(a))+math.sin(a)*.010) for a in np.arange(41)/40*TAU+.01],.0016),tint=flat('e0b060')); [q.put(P,lathe([(0,.004),(.0028,.003),(.0020,-.001),(.0040,-.010),(0,-.010)],0,14),(sx*.056,.010,sz*.056),tint=flat('e0b060')) for sx in(-1,1) for sz in(-1,1)]
    q=At(T,(-2.10,JF,JZ)); cap_(q,(0,.0200,0),.036,'orb_sea',1,1); q.put(P,lathe([(0,0),(.018,0),(.019,.003),(.012,.010),(.013,.022),(0,.022)],0,30),tint=grain(OAK)); 
    for i,(a,b,c) in enumerate(((0,.009,'8e2f44'),(14,.008,'c8942e'),(-9,.010,'24505a'),(6,.007,'4d6b45'))): h=sum((.009,.008,.010,.007)[:i]); T.put(P,stone((.044,b-.001,.032),780+i,7,.35,.1),(-1.900,JF+h+b/2,JZ-.200),(0,a+20,0),tint=grain(c,60,.36,i))
    plant(At(T,(-2.325,JF,JZ-.125)),4); plant(At(T,(-1.930,JF,JZ+.205)),7)
    for k in range(3):
        a,b=[(( -1.83,.225,-.13),(-2.33,.165,.15)),((-1.83,.225,.13),(-2.33,.165,-.15)),((-1.86,.250,.02),(-2.34,.205,.02))][k]; pts=[ax(*a)*(1-t)+ax(*b)*t-V(0,.045*math.sin(t*math.pi),0) for t in np.linspace(0,1,21)]; T.put('ink',rope(pts,.0008))
        for i in range(2,20,3): p=pts[i]; T.put('ink',rope([p,p-V(0,.012,0)],.0005)); F.put(BULB,plate(star(.0100,5,.45),.0022,.0007),p-V(0,.0215,.0011),(0,i*37,0),tint=flat(('ffd88a','ffb0c8','a8d8ff')[(i+k)%3],.46))
def rug(p,rr):
    r=np.hypot(p[:,0],p[:,2])/rr; a=np.arctan2(p[:,0],p[:,2]); o=np.tile(col('3a2050'),(len(p),1)); o[r>.90]=col('d9a23c'); o[(r>.62)&(r<.70)]=col('c8942e'); o[(r>.72)&(r<.88)&(np.cos(a*18)>.35)]=col('8a2f56'); s=.44+.13*np.abs(np.mod(a*8/TAU,1)-.5)*2; o[r<s]=col('2f6f78'); o[r<.24]=col('d9a23c'); m=(np.hypot(p[:,0]-.012,p[:,2])/rr<.20); o[m]=col('3a2050'); return o*(.80+.4*noise3(p*V(170,1,170),3))[:,None]

def basins(T,zn):
    # a washstand: two shells for basins, one of them full, taps bent from hairpins, chocolate foil for a mirror, and a towel on its rail
    q=At(T,(-1.880,0,zn+.034)); G=Hero('club_washroom_glow',group='washroom',seen=False); GL='painted_glaze'; zc,zb=.0135,-.0235
    q.put(P,block((.304,.0100,.0790),2.6),(0,.0690,.0085),tint=lambda p:np.outer(.90+.16*noise3(p*24,2)-.16*(np.abs(noise3(p*V(30,30,46),7)-.5)<.030),col('e4dccb'))); q.put(P,stone((.284,.0150,.0660),815,16,.35,.08),(0,.0570,.0070),tint=long('6a3f28',0,.42)); q.put('brass',rope([(-.140,.0510,.0410),(.140,.0510,.0410)],.0012))
    for sx in(-1,1):
        for z in(-.0190,.0330): q.put(P,lathe([(0,0),(.0042,0),(.0056,.0040),(.0036,.0080),(.0050,.0180),(.0066,.0290),(.0046,.0380),(.0068,.0430),(.0068,.0520),(0,.0520)],36,28),(sx*.1330,0,z),tint=long('6a3f28',1,.4,2)); q.put('brass',lathe([(0,0),(.0052,0),(.0056,.0020),(.0044,.0044),(0,.0044)],0,26),(sx*.1330,0,z))
    for j,x in enumerate((-.075,.075)):
        # a scallop: ribs that grow toward the rim
        rib=lambda p,g:p*np.stack([1+.055*np.cos(g*14)*sm(.010,.031,np.hypot(p[:,0],p[:,2])),1+0*g,1+.055*np.cos(g*14)*sm(.010,.031,np.hypot(p[:,0],p[:,2]))],1)+np.outer(.0011*np.cos(g*14)*sm(.020,.031,np.hypot(p[:,0],p[:,2])),V(0,1,0))
        def shell_(p): r=np.hypot(p[:,0],p[:,2]); return mix(mix(np.tile(lin('f3e2d4')*2,(len(p),1)),lin('d98f86')*2,(.5+.5*np.sin(r*620))*sm(.012,.026,r)*.55),lin('fff4ea')*2,sm(.0285,.0315,r)*.8)*(.93+.12*noise3(p*90,j))[:,None]
        q.put(GL,shell([(.0060,.0735),(.0120,.0740),(.0205,.0790),(.0275,.0880),(.0305,.0950),(.0300,.0962),(.0285,.0954),(.0255,.0890),(.0190,.0815),(.0110,.0768),(.0001,.0762)],0,140,rib),(x,0,zc),tint=shell_)
        q.put('brass',lathe([(0,.0774),(.0030,.0774),(.0040,.0780),(.0046,.0772),(.0046,.0755)],0,26),(x,0,zc)); [q.put('ink',lathe([(0,.0783),(.0007,.0783),(.0008,.0776)],0,10),(x+math.sin(b)*.0018,0,zc+math.cos(b)*.0018)) for b in np.arange(5)*TAU/5]
        if j: q.put(GL,lathe([(0,.0884),(.0120,.0884),(.0236,.0884),(.0262,.0884),(.0240,.0862),(0,.0800)],0,90,lambda p,g:p*np.stack([1+.045*np.cos(g*14)*sm(.010,.024,np.hypot(p[:,0],p[:,2]))]*3,1)*V(1,0,1)+p*V(0,1,0)),(x,0,zc),tint=raw('8cc4c8'))
        # the tap: everything ends well below the frame of the mirror
        q.put('brass',lathe([(0,.0738),(.0066,.0738),(.0070,.0750),(.0048,.0768),(.0034,.0800),(0,.0800)],0,30),(x,0,zb)); q.put('brass',rope([(x,.0780,zb),(x,.0960,zb),(x,.1040,zb+.0040),(x,.1072,zb+.0110),(x,.1040,zb+.0180),(x,.0992,zb+.0200)],lambda t:.0027-.0005*t+.0009*sm(.9,1,t),34)); q.put('brass',hoop(.0030,.0010,22,1,8),(x,.0900,zb))
        for k in(-1,1):
            h=At(T,q.o+V(x+k*.0165,0,zb)); h.put('brass',lathe([(0,.0738),(.0046,.0738),(.0048,.0748),(.0026,.0764),(.0020,.0840),(.0030,.0852),(.0030,.0872),(0,.0876)],0,24)); [h.put('brass',rope([(-math.cos(b)*.0066,.0862,-math.sin(b)*.0066),(math.cos(b)*.0066,.0862,math.sin(b)*.0066)],.0011)) for b in(.5,.5+math.pi/2)]; [h.put('brass',ball(.0017,(1,1,1),10,7),(math.cos(b)*.0068,.0862,math.sin(b)*.0068)) for b in(.5+np.arange(4)*TAU/4)]; h.put(GL,ball(.0023,(1,.6,1),14,8),(0,.0878,0),tint=raw('b83a34' if k<0 else '3a68b0'))
        q.put('copper',rope([(x,.0600,zc),(x,.0360,zc),(x,.0240,zc-.0040),(x,.0215,zc-.0110),(x,.0260,zc-.0180),(x,.0350,zc-.0210),(x,.0390,zc-.0290),(x,.0390,-.0330)],.0036,40)); q.put('brass',hoop(.0040,.0014,24,1,8),(x,.0400,zc)); q.put('brass',hoop(.0052,.0014,24,1,8),(x,.0390,-.0290),(90,0,0))
    # soap in the lid of a tube
    q.put(GL,shell([(0,.0742),(.0085,.0742),(.0112,.0772),(.0104,.0774),(.0080,.0752),(0,.0750)],0,40,lambda p,g:p*V(1.3,1,.9)),(0,0,.0150),tint=raw('8fb8b4')); q.put(P,block((.0170,.0072,.0110),2.8),(.0004,.0790,.0150),(0,12,0),tint=flat('e8a8b8'))
    # the mirror, high enough for the taps
    my=.2030; q.put(P,stone((.292,.124,.0040),825,26,.2,.9),(0,my,-.026),tint=lambda p:mix(np.tile(col('7f97a4'),(len(p),1)),col('e6eef0'),np.clip(.35+.55*np.sin(p[:,0]*26+p[:,1]*34)**6+.25*noise3(p*V(14,40,1),2)-.4*noise3(p*V(70,70,1),3)**2,0,1)))
    for s in(-1,1): q.put(P,stone((.316,.013,.013),826+s,12,.6,.3),(0,my+s*.064,-.022),tint=grain(GILT,70,.35,s)); q.put(P,stone((.013,.138,.013),830+s,9,.6,.3),(s*.151,my,-.022),tint=grain(GILT,70,.35,s)); q.put('brass',ball(.0078,(1,1,.7),16,10),(s*.151,my+.064,-.0155)); q.put('brass',ball(.0078,(1,1,.7),16,10),(s*.151,my-.064,-.0155))
    for i in range(6): At(G,q.o).put(BULB,ball(.0062,(1,1,1),16,10),(-.125+i*.050,my+.079,-.018),tint=flat('ffd8a0',.62)); q.put('brass',lathe([(0,0),(.0055,0),(.0050,.006),(0,.006)],0,18),(-.125+i*.050,my+.079,-.028),(90,0,0))
    # the towel hangs over a rail in front, from nothing but the rail
    ry,rz=.0470,.0560; q.put('brass',rope([(-.0360,ry,rz),(.0360,ry,rz)],.0014)); [(q.put('brass',rope([(s*.0340,ry,rz),(s*.0340,ry+.0040,.0470),(s*.0340,ry+.0060,.0390)],.0014,10)),q.put('brass',ball(.0024,(1,1,1),12,8),(s*.0370,ry,rz))) for s in(-1,1)]
    def cloth(u,v):
        t=v*.0620-.0230; w=(.0022*math.sin(u*13+.6)+.0009*math.sin(u*29))*min(abs(t)/.02,1)
        if abs(t)<.0033: b=t/.0021; return V((u-.5)*.0440,ry+.0021*math.cos(b),rz+.0021*math.sin(b))
        return V((u-.5)*.0440*(1+.06*abs(t)/.03),ry-(abs(t)-.0033),rz+math.copysign(.0022,t)+(w+.0014 if t>0 else .2*w))
    stripe=lambda p:mix(np.outer(.90+.14*noise3(p*300,2),col('efe6d8')),col('8e2f44'),((np.abs(p[:,1]-.0190)<.0016)|(np.abs(p[:,1]-.0238)<.0007))*1.); q.put(P,sheet(40,48,cloth,(0,0,1),True),tint=stripe); [q.put(P,rope([cloth(u,1.),cloth(u,1.)-V(.0004*math.sin(u*90),.0036,0)],.00055),tint=flat('efe6d8')) for u in np.linspace(.03,.97,16)]
    return G
def washroom():
    T=Hero('club_washroom',group='washroom'); T.reach=.05; xw,xe,zn,zs=W0,W1,WN,WS; TL=('dfe6e2','cfdcd8','e8e4d8','bcd2d2')
    T.put(P,sheet(4,4,lambda u,v:V(xw-.008+(xe-xw+.040)*u,-.0082,zn-.008+(zs-zn+.016)*v),(0,1,0),True),tint=flat('4a4050')); [T.put(P,stone((.0090,.0300,.1280),int(d*90)+13,7,.4,.2),(xe-.0010,.2090,d),tint=long('7a4a2c',2)) for d in WD]
    # sugar cubes on the floor, broken china on the walls
    for i in range(13):
        for j in range(16): x,z=xw+.0215+i*.0432,zn+.0212+j*.0426; T.put(P,block((.0418,.010,.0412),2.2),(x,-.0050,z),tint=grain('b8c4c4' if (i+j)%2 else '5a4a66',70,.26,i+j*13))
    for d in WD: T.put(P,sheet(1,1,lambda u,v,d=d:V(-X-.125+.150*u,-.0092,d-.068+.136*v),(0,1,0),True),tint=flat('2a1d18'))
    for d in WD: T.put(P,stone((.112,.008,.094),int(d*90),7,.3,.2),(-X-.052,-.0036,d),tint=long(OAK,2)); [T.put(P,stone((.110,.196,.010),int(d*90)+s,7,.3,.2),(-X-.052,.098,d+s*.0525),tint=long('5a3520',1)) for s in(-1,1)]; T.put(P,stone((.110,.010,.112),int(d*90)+7,7,.3,.2),(-X-.052,.194,d),tint=long('5a3520',2)); [T.put(P,stone((.012,.206,.014),int(d*90)+s*3,7,.4,.2),(-X+.012,.100,d+s*.0560),tint=long('7a4a2c',1)) for s in(-1,1)]; T.put(P,stone((.012,.016,.128),int(d*90)+9,7,.4,.2),(-X+.012,.206,d),tint=long('7a4a2c',2))
    def tiles(a,b,out,gaps=()):
        a,b=V(a[0],0,a[1]),V(b[0],0,b[1]); L=np.linalg.norm(b-a); u=(b-a)/L; o=V(out[0],0,out[1]); n=round(L/.0435); w=L/n; yaw=math.degrees(math.atan2(o[0],o[2]))
        T.put(P,sheet(4,4,lambda i,j:a+u*(-.006+(L+.012)*i)+V(0,-.012+(WH+.020)*j,0)-o*.004,(out[0],0,out[1]),True),tint=flat('6a6070')) if not gaps else [T.put(P,sheet(2,2,lambda i,j,q=q:a+u*(q[0]+(q[1]-q[0])*i)+V(0,q[2]+(q[3]-q[2])*j,0)-o*.004,(out[0],0,out[1]),True),tint=flat('6a6070')) for q in gaps[1]]
        for r in range(5):
            for i in range(n):
                s=(i+.5)*w
                if gaps and any(g[0]-.018<s<g[1]+.018 and (r+.5)*.0435<g[2]+.012 for g in gaps[0]): continue
                c=TL[int(rng.integers(4))]; T.put(P,block((w-.0022,.0412,.0070),2.0),a+u*s+V(0,.0215+r*.0435,0),(rng.uniform(-1.4,1.4),yaw,rng.uniform(-1,1)),tint=lambda p,c=c,k=r*31+i:np.outer(.90+.16*noise3(p*50,k),col(c)) if k%7 else mix(np.outer(.90+.16*noise3(p*50,k),col(c)),col('4a78a0'),(noise3(p*120,k)>.60)*.8))
        T.put(P,sheet(30,6,lambda i,j:a+u*(-.005+(L+.010)*i)+V(0,.2175+(WH+.008-.2175)*j,0)-o*(.003+.001*math.sin(i*30)),(out[0],0,out[1]),True),tint=lambda p:np.outer(.8+.4*noise3(p*30,2),col('4f6a6e'))); T.put(P,rope([a+u*.004+V(0,.2195,0),b-u*.004+V(0,.2195,0)],.0048),tint=flat('24505a'))
    tiles((xw,zn),(xe,zn),(0,1)); tiles((xe,zs),(xw,zs),(0,-1)); tiles((xw,zs),(xw,zn),(1,0)); G2=[(d-WN-.056,d-WN+.056,.200) for d in WD]; S=sorted([0,WS-WN]+[v for g in G2 for v in g[:2]]); tiles((xe,zn),(xe,zs),(-1,0),(G2,[(a-.006*(a==0),b+.006*(b==WS-WN),-.012,.22) for a,b in zip(S[::2],S[1::2])]+[(d-WN-.060,d-WN+.060,.196,.222) for d in WD]))
    T.put(P,sheet(10,12,lambda u,v:V(xw-.008+(xe-xw+.016)*u,WH,zn-.008+(zs-zn+.016)*v),(0,-1,0),True),tint=grain('4a3a44',20,.3)); [beam(T,(x,WH-.012,zn),(x,WH-.012,zs),.030,.024,'4a2f22',seed=800+i,n=10) for i,x in enumerate((-2.12,-1.98,-1.84))]
    T.put('copper',rope([(xw+.02,WH-.045,zn),(xw+.02,WH-.045,zs-.10),(xw+.03,WH-.050,zs-.02),(xw+.10,WH-.045,zs-.015),(xe,WH-.045,zs-.015)],.0085,50))
    G=basins(T,zn)
    # three stalls: playing cards for walls and doors
    sx0,sx1=xw+.004,-2.055; suit={'h':[(math.sin(t)**3*1.0,(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))/16) for t in np.arange(30)/30*TAU],'d':[(0,1.15),(.75,0),(0,-1.15),(-.75,0)]}
    def card(q,w,h,s,num,seed): q.put(P,block((w,h,.0042),1.6),(0,h/2,0),tint=grain('ece2cc',60,.16,seed)); [q.put('red_cap',plate([(a*.0095*k,b*.0095*k) for a,b in suit[s]],.0010,.0002),(x*w,h*y,.0021),(0,0,0)) for x,y,k in(((0,.5,1.9),(-.37,.90,.62),(.37,.10,.62)) if num==1 else ((-.20,.72,1),(.20,.72,1),(0,.50,1),(-.20,.28,1),(.20,.28,1),(-.37,.90,.62),(.37,.10,.62)))]
    cw=.196; Z3=[zs-.018-cw*(k+.5) for k in range(3)]     # middles of the stalls, from the south
    for k in range(4):
        z=zs-.018-cw*k
        if k<3 or z-.01>zn: q=At(T,(( sx0+sx1)/2,.022,z),0); card(q,sx1-sx0,.205,'d',5,k); card(At(T,((sx0+sx1)/2,.022,z-.0001),180),sx1-sx0,.205,'d',5,k); T.put(P,stone((.013,.262,.013),840+k,8,.5,.2),(sx1+.002,.131,z),tint=long(OAK,1)); T.put('brass',ball(.0085,(1,1,1),16,10),(sx1+.002,.267,z))
    T.put(P,rope([(sx1+.002,.252,zs-.004),(sx1+.002,.252,zs-.018-cw*3)],.0055),tint=long(OAK,2))
    for k,zc in enumerate(Z3):
        yaw=90 if k==1 else 90-38 if k==0 else 90-16; q=At(T,(sx1+.004,.030,zc+.080),yaw); card(At(q.T,q.o+q.R@V(.080,0,0),yaw),.158,.196,'h',1,k+9); q.put('brass',ball(.0055,(1,1,1),16,10),(.146,.085,.006)); q.put('brass',block((.010,.016,.003),1),(.146,.085,.003))
        # what one sits on in there: a bottle top with a porcelain lid, a cistern from a matchbox, a chain with a bead
        q=At(T,(sx0+.052,0,zc),90); q.put(P,lathe([(0,0),(.020,0),(.022,.004),(.015,.014),(.018,.026),(.029,.036),(.030,.040),(0,.040)],0,40),tint=flat('e8e6dc')); q.put(P,hoop(.0215,.0060,40,.7),(0,.0425,.002),tint=long('7a4a2c',0)); q.put('ink',lathe([(0,.041),(.018,.041)],0,30)); q.put(P,lathe([(0,.003),(.026,.0025),(.028,0),(0,-.001)],0,40),(0,.071,-.026),(-80,0,0),tint=long('8a5a34',0)); q.put(P,stone((.062,.036,.026),850+k,8,.4,.15),(0,.196,-.034),tint=grain('24505a',60,.3)); q.put('copper',rope([(0,.178,-.036),(0,.040,-.036)],.0036)); q.put('brass',rope([(.022,.190,-.022),(.024,.150,-.016),(.022,.128,-.018)],.0009,12)); q.put('red_cap',ball(.0048,(1,1.3,1),14,9),(.022,.124,-.018))
        # paper, on a rod of brass that is screwed to the card
        q.put('brass',plate(disc(.0062,24),.0020,.0006),(-.0962,.082,-.0135),(0,90,0)); q.put('brass',plate(disc(.0062,24),.0020,.0006),(-.0962,.082,.0155),(0,90,0)); q.put('brass',rope([(-.0950,.082,-.0135),(-.0830,.082,-.0135),(-.0800,.0800,-.0135),(-.0800,.0770,-.0130),(-.0800,.0760,-.0100),(-.0800,.0760,.0120),(-.0800,.0770,.0150),(-.0800,.0800,.0155),(-.0830,.082,.0155),(-.0950,.082,.0155)],.0013,44))
        q.put(P,shell([(.0034,-.0100),(.0110,-.0100),(.0114,-.0094),(.0114,.0114),(.0110,.0120),(.0034,.0120)],0,44,inward=False),(-.0800,.0724,0),(90,0,0),tint=lambda p:mix(np.outer(1-.10*(np.sin(np.hypot(p[:,0],p[:,2])*5200)>.2),col('f0ece0')),col('b98a58'),(np.hypot(p[:,0],p[:,2])<.0040)*1.))
        q.put(P,sheet(8,14,lambda u,v:V(-.0686+.0016*math.sin(v*3.0),.0724-(.030+.0016*math.sin(u*31))*v,-.0098+.0216*u),(1,0,0),True),tint=flat('f0ece0'))
    # somebody's feet and tail, below the locked door
    for s in(-1,1): T.put(P,ball(.0082,(1.9,.55,1),18,10),(sx1-.052,.0052,Z3[1]+s*.014),tint=flat('d99a94')); T.put(P,rope([(sx1-.066,.006,Z3[1]+s*.013),(sx1-.070,.040,Z3[1]+s*.013)],.0066),tint=grain('8a7260',120,.4))
    T.put(P,rope([(sx1-.10,.030,Z3[1]-.02),(sx1-.055,.008,Z3[1]-.045),(sx1-.015,.0045,Z3[1]-.030),(sx1+.018,.0045,Z3[1]-.050),(sx1+.030,.0050,Z3[1]-.030)],lambda t:.0052*(1-.7*t),30),tint=flat('d99a94'))
    T.put('red_cap',block((.003,.0100,.018),1),(sx1+.0075,.140,Z3[1]-.052)); T.put('red_cap',lathe([(0,.003),(.012,.0025),(.0135,0),(0,0)],0,40),(-1.79,.0010,.300),tint=.6)
    # a lamp from a drop of honey, a bucket with a brush, a towel basket
    T.put('ink',rope([(-1.90,WH,.30),(-1.90,.300,.30)],.0010)); T.put('brass',lathe([(0,.012),(.006,.011),(.012,.002),(0,.002)],0,26),(-1.90,.294,.30)); G.put(LIT,lathe([(0,.0),(.011,-.001),(.019,-.014),(.017,-.027),(.008,-.036),(0,-.038)],20,30),(-1.90,.296,.30),tint=flat('ffd8a0',.58))
    q=At(T,(xe-.045,0,zs-.050)); q.put('iron',shell([(.018,0),(.020,.001),(.026,.040),(.0275,.042),(.0255,.042),(.0185,.003)],0,40),tint=2.4); q.put(P,lathe([(0,.030),(.0245,.030)],0,36),tint=flat('7ab0b8')); q.put(P,rope([(-.004,.020,-.002),(.020,.165,-.018)],.0032),tint=long('c79a62',1))
    # the doors: ice-lolly sticks, with a moon cut from tin. Origin at the hinge, the leaf along +Z
    D=Hero('club_door',group='washroom')
    for i in range(5): D.put(P,stone((.0080,.182,.0180),860+i,8,.6,.15),(0,.0945,.0112+i*.0186),tint=long(('d2ac74','c49c64','dab884')[i%3],1,.34,i))
    for y in(.040,.150): D.put(P,stone((.0060,.0165,.086),870,8,.5,.2),(.0060,y,.048),tint=long('8a5a34',2)); D.put(P,stone((.0060,.0165,.086),871,8,.5,.2),(-.0060,y,.048),tint=long('8a5a34',2)); D.put('brass',rope([(0,y-.012,0),(0,y+.012,0)],.0036))
    D.put('brass',plate(crescent(.0150),.0024,.0007),(.0040,.112,.048),(0,90,0)); [D.put('brass',ball(.0052,(1,1,1),16,10),(s*.011,.088,.086)) for s in(-1,1)]

def lights():
    # rigs: two knitting needles hung from the joists
    T=Hero('club_rigs',group='rigs'); y=RIGY
    for z in RIGS:
        T.put('iron',rope([(-1.02,y,z),(1.02,y,z)],.0085),tint=2.6); T.put('red_cap',ball(.020,(1,1,1),24,14),(-1.03,y,z)); T.put('iron',lathe([(0,.045),(.0085,0),(0,-.001)],0,18),(1.02,y,z),(0,0,-90),tint=2.6)
        for x in(-.92,-.31,.31,.92): T.put('rope',rope([(x,H-.05,z),(x+.004,y,z)],.0028)); T.put('rope',hoop(.011,.0030,24,1.2),(x,y,z),(0,0,90))
        for x in(-.78,-.15,.47): T.put('ink',rope([(x+t*.28,y-.012-.030*math.sin(t*math.pi),z+.004) for t in np.linspace(0,1,12)],.0018))
    T.put('iron',rope([(0,H,BALL[2]),(0,BALL[1]+.13,BALL[2])],.0024),tint=2)
    A=Hero('club_yoke',group='rigs'); A.put('iron',rope([(-.026,-.040,0),(-.027,-.010,0),(-.012,.002,0),(.012,.002,0),(.027,-.010,0),(.026,-.040,0)],.0022,24),tint=1.8); A.put('iron',lathe([(0,.012),(.006,.011),(.0075,.004),(.006,-.001),(0,-.002)],0,18),tint=1.8)
    B=Hero('club_head',group='rigs'); B.put('iron',shell([(.0130,.026),(.0165,.022),(.0205,-.012),(.0225,-.024),(.0215,-.026),(.0190,-.012),(.0150,.018),(.0120,.022)],0,40,lambda q,g:q*np.stack([1-.018*(np.sin(g*22)*np.sin(q[:,1]*900)>.3)]*3,1)),tint=2.4); B.put('iron',lathe([(0,.028),(.012,.0265),(.013,.024),(0,.023)],0,30),tint=2.4); B.put(LIT,lathe([(0,-.0185),(.0195,-.0185),(.0198,-.0175)],0,30),tint=flat('ffffff',.6)); B.put('brass',lathe([(0,-.029),(.0036,-.029),(.0036,.029),(0,.029)],0,14),(0,0,0),(0,0,90))
    # its beam, from the lamp at 0 along -Y; thin air, all of it in the shader
    L=Hero('club_beam',group='rigs',seen=False); rows=[np.stack([np.sin(np.arange(32)/32*TAU)*r,np.full(32,-y),np.cos(np.arange(32)/32*TAU)*r],1) for y,r in((0,.018),(.24,.048),(.55,.086),(.96,.140))]; L.put(BEAM,grid(rows,False,None,V(0,1,0)))
    # the ball: a glass bauble somebody covered in mirrors, one evening at a time
    M=Hero('club_ball',group='rigs'); R=.106; M.put('ink',ball(R-.0005,(1,1,1),48,28)); M.put('brass',lathe([(0,.130),(.014,.128),(.016,.108),(.022,.100),(0,.096)],0,32)); M.put('brass',hoop(.010,.0022,22,1),(0,.137,0),(90,0,0))
    for i in range(19):
        b=(i+.5)/19*math.pi; n=max(int(round(TAU*math.sin(b)/.165)),4)
        for j in range(n): a=(j+.5*(i%2))/n*TAU; d=V(math.sin(b)*math.sin(a),math.cos(b),math.sin(b)*math.cos(a)); e=unit(np.cross(V(0,1,0),d)); M.put(C%'club_mirror',block((.0164,.0164,.0036),1.4),d*R,np.stack([e,np.cross(d,e),d],1)@rot(rng.uniform(-4,4),rng.uniform(-4,4),0),tint=1)
    # strings of bulbs along the walls and across, and what hangs between them: lanterns of tissue paper, cocktail umbrellas, flags of ribbon
    W=Hero('club_strings',group='strings'); G=Hero('club_bulbs',group='strings',seen=False); hue=('ff5f8a','ffb03a','6fe06a','4fd0ff','b07cff'); k=0
    def string(a,b,sag=.055,step=.42,bulbs=True):
        nonlocal k
        a,b=V(*a),V(*b); n=max(int(np.linalg.norm(b-a)/step),1)
        for i in range(n):
            p,q=a+(b-a)*i/n,a+(b-a)*(i+1)/n; pts=[p+(q-p)*t-V(0,sag*math.sin(t*math.pi),0) for t in np.linspace(0,1,17)]; W.put(P,rope(pts,.0017),tint=flat('1a1620')); W.put('iron',ball(.0050,(1,1,1),12,8),p,tint=1.6)
            for t in(2,5,8,11,14): k+=1; c=pts[t]; W.put(P,lathe([(0,.004),(.0034,.003),(.0036,-.003),(0,-.004)],0,14),c-V(0,.004,0),tint=flat('1a1620')); G.put(BULB,ball(.0085,(1,1.3,1),16,10),c-V(0,.0175,0),tint=flat(hue[k%5],.62))
        return a,b
    x,z=X-.035,Z-.035; string((-x,.86,z),(x,.86,z)); string((x,.80,z),(x,.80,.66)); string((x,.80,-.66),(x,.80,-z)); string((-x,.80,z),(-x,.80,-z)); string((GW-.016,GY+.056,GN+.03),(GW-.016,GY+.056,GS+.016),.014,.30); string((GW-.016,GY+.056,GS+.016),(GE-.03,GY+.056,GS+.016),.014,.30)
    for s in(-1,1): string((s*x,.86,z),(s*.20,.985,.06),.09,9); string((s*x,.90,-.55),(s*.20,.985,-.02),.09,9)
    for i,(x,y,z,r,c) in enumerate(((-.62,.80,.02,.052,'ff8a5a'),(.60,.82,-.10,.060,'c87aff'),(-.98,.74,.42,.046,'ffc85a'),(.98,.76,.34,.050,'5ac8e8'),(-.30,.84,.72,.050,'ff6f9a'),(.42,.80,.66,.042,'ffc85a'),(-1.34,.80,.62,.044,'c87aff'),(.92,.80,-.42,.040,'ff8a5a'))):
        W.put('ink',rope([(x,H,z),(x,y+r*.92,z)],.0010)); [W.put(P,hoop(r*.34,.0030,30,1),(x,y+s*r*.90,z),tint=flat('2a1620')) for s in(-1,1)]; G.put(BULB,lathe([(r*.32,-r*.90)]+[(r*math.cos(b)*(1+(.035 if j%2 else -.02)),r*math.sin(b)*.92) for j,b in enumerate(np.linspace(-1.2,1.2,17))]+[(r*.32,r*.90)],0,40),(x,y,z),tint=flat(c,.30)); W.put(P,lathe([(0,0),(.0030,-.002),(.0050,-.010),(.0036,-.013),(.0052,-.034),(0,-.034)],0,16),(x,y-r*.90,z),tint=flat('d9a23c'))
    for i,(x,y,z,c) in enumerate(((-.36,.90,-.16,'d8506a'),(.34,.92,.24,'3fa0a8'),(.80,.90,.02,'e0a83a'),(-.86,.90,-.16,'7a5fd0'),(-.72,.88,.40,'5fa060'),(.16,.90,.52,'d8506a'))):
        q=At(W,(x,y,z),i*50,14*math.sin(i*2.1),12*math.cos(i*1.7)); W.put('ink',rope([(x,H,z),(x,y,z)],.0010)); q.put(P,rope([(0,0,0),(0,-.115,0)],.0018),tint=long('d8b27a',1)); q.put(P,shell([(.002,-.004),(.036,-.020),(.070,-.040),(.0705,-.0418),(.036,-.0225),(.002,-.0065)],0,64,lambda w,g:w*np.stack([1+0*g,1+.10*np.abs(np.sin(g*4)),1+0*g],1)),tint=lambda p,c=c:mix(np.outer(.86+.25*noise3(p*60,3),col(c)),col('f0e2c4'),((np.hypot(p[:,0],p[:,2])>.050)&(np.hypot(p[:,0],p[:,2])<.056)|(np.cos(np.arctan2(p[:,0],p[:,2])*8)>.985))*.9)); q.put('red_cap',ball(.0045,(1,1,1),14,9),(0,-.002,0))
    # signs of glowing glass: over the bar a mouse with a mug, over the way out an arrow, over the doors a drop
    N=Hero('club_neon',group='strings',seen=False); c=lambda h,k=.62:flat(h,k); q=At(N,(X-.014,.750,.02),-90); circ=lambda x,y,r,a=0,b=TAU,n=30:[(x+math.cos(t)*r,y+math.sin(t)*r,.006) for t in np.linspace(a,b,n)]
    q.put(LIT,rope(circ(-.10,0,.046),.0030),tint=c('ff5fae')); [q.put(LIT,rope(circ(-.10+s*.044,.050,.027),.0030),tint=c('ff5fae')) for s in(-1,1)]; [q.put(LIT,ball(.0044),(-.10+s*.017,.010,.006),tint=c('ffe0f0')) for s in(-1,1)]; [q.put(LIT,rope([(-.10+s*.012,-.012+k*.007,.006),(-.10+s*.050,-.014+k*.016,.006)],.0013),tint=c('ffe0f0')) for s in(-1,1) for k in(-1,0,1)]
    q.put(LIT,rope([(.045,.045,.006),(.050,-.045,.006),(.100,-.045,.006),(.105,.045,.006),(.045,.045,.006)],.0030,60),tint=c('ffb03a')); q.put(LIT,rope([(.105,.028,.006),(.132,.024,.006),(.132,-.024,.006),(.103,-.028,.006)],.0030,24),tint=c('ffb03a')); q.put(LIT,rope([(.040,.050,.006),(.052,.064,.006),(.066,.056,.006),(.080,.070,.006),(.094,.058,.006),(.110,.052,.006)],.0034,30),tint=c('fff0d0'))
    e=At(N,(-X+.014,.236,DOOR),90); e.put(LIT,rope([(-.030,0,.004),(.024,0,.004)],.0024),tint=c('6fe06a')); e.put(LIT,rope([(.010,.014,.004),(.028,0,.004),(.010,-.014,.004)],.0024),tint=c('6fe06a'))
    for d in WD: At(N,(-X+.014,.240,d),90).put(LIT,rope([(math.sin(t)*.0125*(1-math.cos(t))*.62,.018*math.cos(t),.004) for t in np.linspace(0,TAU,30)],.0020),tint=c('5ac8ff'))
    # the dance floor: coat buttons lit from below. Their number is also in club_floor.gdshader
    D_=Hero('club_floor',group='strings',seen=False)
    for i in range(FX):
        for j in range(FZ):
            o=V((i-(FX-1)/2)*PITCH,-.0075,(j-(FZ-1)/2)*PITCH); D_.put(FLOOR,lathe([(0,.0060),(.024,.0060),(.029,.0085),(.050,.0095),(.0560,.0070),(.0570,0),(0,0)],0,40),o,tint=1); [D_.put('ink',lathe([(0,.0064),(.0044,.0064),(.0050,.0058)],0,14),o+V(math.sin(a)*.0125,0,math.cos(a)*.0125)) for a in(np.arange(4)*TAU/4+.785)]
    D_.put(P,block((FX*PITCH+.05,.002,FZ*PITCH+.05),1),(0,-.0090,0),tint=flat('0c0a12'))
for f in(passage,hall,gallery,stage,booth,screen,speakers,bar,tray,lounge,candles,jar,washroom,lights):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('club')
