# Floor boards, wall stones, rug and trees. The mountains are in range.py.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from hero import *
def floor():
    T=Hero('floor_boards',group='floor'); rng=np.random.default_rng(12); w=.232; n=int(5.56/w)
    for i in range(-n-1,n+2):
        x=i*w; e=min(abs(x)+w/2,5.5); a=math.sqrt(max(5.56**2-(e-.06)**2,0.0)); 
        if a<.25: continue
        z=-a+0; cuts=[-a]; z=-a+rng.uniform(.5,1.9)
        while z<a-.45: cuts.append(z); z+=rng.uniform(1.3,2.5)
        cuts.append(a)
        if e<1.35: cuts[0]=-5.352          # in the doorway they end straight, at the sill (make_sill.py)
        for k in range(len(cuts)-1):
            L=cuts[k+1]-cuts[k]-.005; c=(cuts[k]+cuts[k+1])/2; h=.030; b=.0045; hw=w/2-.0022; lift=rng.uniform(-.0006,.0008); m=max(2,int(L/.30)); cup=rng.uniform(-.0004,.0008)
            # a board seen from above: rounded edges, very slightly uneven
            xs=[-hw,-hw,-hw+b*.3,-hw+b,-hw*.5,0,hw*.5,hw-b,hw-b*.3,hw,hw]; ys=[-h,-b,-b*.3,0,cup*.6,cup,cup*.6,0,-b*.3,-b,-h]; rows=[]
            for q in [0,b/L]+list(np.linspace(.02,.98,m+1))+[1-b/L,1]:
                d=-b if q in(0,1) else 0.0; wob=.0007*math.sin(q*L*2.3+i); rows.append(np.array([(x+u,.0032+lift+y+d+wob*(y>-.001),c+(q-.5)*L) for u,y in zip(xs,ys)]))
            R=[rows[0]*V(1,0,1)+V(0,-h,0)]+rows+[rows[-1]*V(1,0,1)+V(0,-h,0)]; p=grid(R,False,False if False else None,V(0,0,1)) if False else None
            v=np.concatenate(R); nu=len(R); nv=len(xs); I=np.arange(nu*nv).reshape(nu,nv); q=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); f=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); N=normals(v,f)
            if N[:,1].sum()<0: N=-N; f=f[:,::-1]
            f=f[:,::-1]; wear=np.zeros(len(v)); 
            T.put('floor_wood',Piece(v,N,f,wear,(0,0,1),'board'),tint=np.array([1.02,1.0,.98])*rng.uniform(.80,1.18))
            for zz in(cuts[k]+.05,cuts[k+1]-.055):
                for u in(-.072,.072):
                    if (x+u)**2+zz*zz<5.35**2: T.put('iron',lathe([(0,.0012),(.0042,.0009),(.0055,-.0010)],0,8),(x+u+rng.uniform(-.004,.004),.0030+lift+cup*.6,zz))
    T.put('ink',lathe([(0,-.014),(5.56,-.014),(5.56,-.018),(0,-.018)],0,48))
    place('room/tower_room','Structure/Seam','floor_boards',['Structure/Seam%d'%i for i in range(2,22)])
def rug():
    T=Hero('rug'); rs=[0]+list(np.linspace(.07,1.93,28))+[1.965,1.985,1.995]; hs=[.0]*29+[-.0005,-.003,-.007]; g=np.arange(120)/120*TAU; T.put('plum',grid([V(0,0,0)[None]]+[np.stack([np.sin(g)*r*(1+.0035*np.sin(g*7)),np.full(120,h),np.cos(g)*r*(1+.0035*np.sin(g*7))],1) for r,h in zip(rs[1:],hs[1:])],False,None,V(0,1,0)))
    place('room/tower_room','Decor/Rug','rug',keep=True,stay=True)
def trees():
    # put on thousands of places by a MultiMesh, so only few points. A pine fills a unit cone around zero
    for name,mat,sd in(('pine_a','pine',1),('pine_b','pine_light',5)):
        T=Hero(name,group=name); S=13
        for i,(y0,y1,r) in enumerate([(-.46,.06,1.0),(-.20,.28,.76),(.06,.50,.50)]):
            g=np.arange(S)/S*TAU+i*.35+sd; k=1+.13*np.cos(g*3+i+sd); rows=[V(0,y1,0)[None]]+[np.stack([np.sin(g)*r*a*k,np.full(S,y0+(y1-y0)*b)+(.030*np.sin(g*4+sd) if a==1 else 0),np.cos(g)*r*a*k],1) for a,b in((.42,.52),(1.0,.0))]; p=grid(rows,False,None,V(0,1,0)); 
            if p.n[:,1].sum()<0: p.n=-p.n; p.f=p.f[:,::-1]
            T.put(mat,p,tint=lambda p,y0=y0,y1=y1:.66+.62*sm(y1,y0,p[:,1])*np.hypot(p[:,0],p[:,2])/r+.15)
    for name,mat,sd in(('tree_a','tree_green',2),('tree_b','tree_gold',4),('tree_c','tree_rust',7)):
        T=Hero(name,group=name); L=TREE[name]
        T.put('wood_dark',rope([(0,0,0),(.01,.2,.0),(0,.45,0)],lambda t:.070-.03*t,3))
        rng=np.random.default_rng(sd)
        for c,r in(((0,.62,0),.34),((.20,.50,.08),.24),((-.18,.52,.10),.25),((.02,.50,-.20),.24)): T.put(mat,ball(r,(1,.92,1),10,7),(c[0]*L[0],c[1]*L[1],c[2]*L[0]),None,(L[0],L[1],L[0]),tint=lambda p:.78+.40*sm(-.3,.3,p[:,1]))
TREE=dict(tree_a=(1,1),tree_b=(1,1),tree_c=(1,1))
for f in [x for x in (floor,rug,trees) if not os.environ.get("WHO") or x.__name__ in os.environ["WHO"].split(",")]: f()
finish('room')
