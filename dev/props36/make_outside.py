# What grows on the tower outside: ivy up the wall, and boxes with flowers under both windows.
# Places on the wall as in make_tower.py: x in meters clockwise from north, y up, z out of the wall.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
_t=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'make_greens.py'),encoding='utf8').read(); exec(_t[:_t.rindex('\nrun(')])
S='room/tower_outside'; WALL=6.10
def out(p):
    # a place on the wall, and how it lies there
    a=p[0]/WALL; r=WALL+p[2]; return V(math.sin(a)*r,p[1],-math.cos(a)*r)
def frame_at(x): a=x/WALL; o=V(math.sin(a),0,-math.cos(a)); return np.stack([V(-math.cos(a),0,-math.sin(a)),V(0,1,0),o],1)      # its columns: along the wall (against x, or leaves would be mirrored), up, out
LOBES=[(0,.10),(.16,-.06),(.40,-.10),(.52,.05),(.40,.24),(.60,.50),(.33,.52),(.16,.80),(0,1.08)]
def ivy_leaf2(T,p,M,L,h,h2,mat,fine):
    # five lobes with pale veins, a little bowed; its foot at 0, its tip along +Y of M, its face to +Z
    O=np.array(LOBES); O=np.concatenate([O,(O[1:-1]*V(-1,1,0)[:2])[::-1]]); n=len(O); c=V(0,.22); rows=(1.,.50) if fine else (1.,); v=[];g=[]; k=rng.uniform(.10,.30); wa=rng.uniform(0,6)
    for q in rows:
        for i,o in enumerate(O): x,y=c+(o-c)*q; v.append((x*.92,y,.10-k*(x*x*1.4+max(0,y-.3)**2)-.035*math.cos(i*PI)*q+.03*math.sin(wa+i*2.1)*q)); tip=i in(0,3,5,8,11,13); g.append(.15+.55*tip*(q<1)+.18*(q==1.)*tip)
    v.append((c[0],c[1],.115)); g.append(.85); m=len(rows); f=[]
    for j in range(m-1):
        for i in range(n): a,b=j*n+i,j*n+(i+1)%n; f+=[(a,b,b+n),(a,b+n,a+n)]
    f+=[((m-1)*n+i,(m-1)*n+(i+1)%n,m*n) for i in range(n)]; v=np.array(v)*L; f=np.array(f); w=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])[:,2]; f=np.where((w>0)[:,None],f[:,::-1],f); nn=normals(v,f); nn=nn*np.where(nn[:,2:]<0,-1,1)
    q=Piece(v,nn,f,None,V(0,1,0),'sheet'); s=T.put(mat,q,p,M); s.tint=np.minimum(lum(mix(flatc(v,h),flatc(v,h2),np.array(g))*(.86+.28*noise3(v*40+p[0]*9,2))[:,None],mat),1.97)
GREENS=('2f5a30','3b6a36','4a7a3a','35633a','5a8a40')
def climb(T,x0,y0,h,wide,seed,lo,hi,fine):
    global rng; rng=np.random.default_rng(seed); stems=[]
    def grow(x,y,up,lean,r,depth):
        P=[]; ph=rng.uniform(0,6); top=min(y+up,y0+h)
        while y<top: P.append((x,y,.112+.012*math.sin(y*6+ph))); y+=.055; x=float(np.clip(x+lean*.055+.020*math.sin(y*4.2+ph)+rng.normal()*.006,lo,hi))
        if len(P)<6: return
        stems.append((P,r,depth))
        if depth<2:
            for i in range(6,len(P)-6):
                if rng.random()<(.13 if depth==0 else .06): grow(P[i][0],P[i][1],rng.uniform(.35,1.1)*(1-.4*depth),lean+rng.choice([-1,1])*rng.uniform(.35,.95)*(wide/.5),r*.62,depth+1)
    for i in range(4 if fine else 5): grow(float(np.clip(x0+rng.uniform(-.22,.22),lo,hi)),y0,h*rng.uniform(.65,1.),(i-1.5)*wide*.16,.015,0)
    for P,r,depth in stems:
        n=len(P); Q=[out(p) for p in P]; T.add('wood_dark',cord(Q,lambda t:max(.0018,r*(1-.85*t)),n,7 if fine else 5),lambda p:mix(flatc(p,'5a4234'),flatc(p,'86684e'),noise3(p*V(90,22,90),3)))
        if fine and depth==0:
            for i in range(2,n-4,2): s=rng.choice([-1,1]); q=P[i]; T.add('wood_dark',cord([out(q),out((q[0]+s*.018,q[1]+.006,.092)),out((q[0]+s*.030,q[1]+.002,.070))],.0013,4,4),'6d5240')
        for i in range(1,n):
            t=i/(n-1); x,y,z=P[i]; k=2 if fine or depth else 1
            for j in range(k+(t>.3)):
                s=1 if (i+j)%2 else -1; young=t>.86; L=(rng.uniform(.060,.105)*(1-.45*t) if fine else rng.uniform(.095,.150)*(1-.38*t))*(.62 if young else 1.); d=rng.uniform(.015,.085)*(1-.4*t); px=float(np.clip(x+s*d,lo-.05,hi+.05)); p=(px,y+rng.uniform(-.03,.03),z+rng.uniform(.018,.060)); M=frame_at(px)@rot(rng.uniform(-6,34),rng.uniform(-24,24),180-s*rng.uniform(8,62)+rng.normal()*14)
                h1=vary(GREENS[int(rng.integers(5))],.12); mat='leaf'; h2='b9cc8c'
                if young: h1,h2=vary('86ab4c',.10),'dbe2a0'
                elif rng.random()<.018: h1,h2,mat=vary('a5532e',.12),'e0a860','leaf_orange'
                if fine: T.add('leaf',cord([out(P[i]),out((px,p[1]+.010,p[2]-.008)),out(p)],.0011,2,3),'8a7a4a')
                ivy_leaf2(T,out(p),M,L,h1,h2,mat,fine)
    # a few shoots have let go of the wall
    for i in range(3 if fine else 4):
        P,r,_=stems[int(rng.integers(len(stems)))]; a=P[int(len(P)*rng.uniform(.6,.95))]; l=rng.uniform(.22,.42); s=rng.choice([-1,1]); C=[a,(a[0]+s*.05,a[1]+.03,a[2]+.10),(a[0]+s*.08,a[1]-l*.45,a[2]+.135),(a[0]+s*.06,a[1]-l,a[2]+.12)]; Q=spline(C,18); T.add('leaf',cord([out(q) for q in Q],lambda t:.0032*(1-.7*t),0,5),'6d7f40')
        for j in range(3,18): sg=1 if j%2 else -1; q=Q[j]; ivy_leaf2(T,out((q[0]+sg*.016,q[1],q[2]+.012)),frame_at(q[0])@rot(rng.uniform(0,25),rng.uniform(-25,25),180-sg*rng.uniform(25,65)),(.060 if fine else .085)*(1-.5*j/18),vary('6f9a44',.12),'cfdc98','leaf',fine)
def ivy():
    # between arch and shutters it is looked at from close by, the rest from the terrace at best
    T=Shape('ivy_out'); place(S,'Far/Ivy','ivy_out',stay=True)
    climb(T,-2.38,-.02,2.85,.34,4,-3.02,-1.72,True); climb(T,2.02,-.02,1.75,.24,6,1.70,2.60,True)
    climb(T,-7.05,-.55,4.0,.55,3,-8.4,-6.52,False); climb(T,6.95,-.55,3.8,.50,5,6.52,8.3,False); climb(T,14.5,-.55,3.9,.7,7,13.0,16.0,False); climb(T,-13.0,-.55,3.2,.7,8,-14.4,-11.6,False)
def boxes():
    a=[(-.60,'lav'),(-.49,'ger'),(-.37,'dai'),(-.26,'lav'),(-.14,'ger'),(-.02,'lav'),(.09,'dai'),(.21,'ger'),(.32,'lav'),(.43,'dai'),(.53,'ger'),(.61,'lav')]; b=[(-x,k) for x,k in a][::-1]
    # the western one is shorter and off the middle, because the railing of the terrace comes close to the wall there
    c=[(-.43,'lav'),(-.33,'ger'),(-.22,'dai'),(-.11,'lav'),(0,'ger'),(.11,'dai'),(.21,'lav'),(.31,'ger'),(.42,'lav')]
    planter(-45,'window_box_a','Box1',21,S,V(0,.835,6.43),1.00,c,((-.38,.34),(-.28,.22),(-.05,.30),(.15,.18),(.27,.40),(.38,.26)),.25)
    planter(45,'window_box_b','Box2',22,S,V(0,.835,6.45),1.40,b,((-.58,.20),(-.40,.36),(-.20,.18),(.05,.32),(.30,.20),(.46,.38),(.57,.24)))
run('outside',ivy,boxes)
