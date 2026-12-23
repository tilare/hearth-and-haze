# Floor boards, wall stones, rug, mountains and trees.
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
def walls():
    W=json.load(open(os.path.join(D,'in_walls.json')))
    for key,mat in(('1','stone_dark'),('2','stone_light')):
        T=Hero('wall_stones_'+key,group='walls'); a=np.array(W[key]).reshape(-1,12); rng=np.random.default_rng(int(key))
        for i,m in enumerate(a):
            B=m.reshape(3,4)[:,:3]; o=m.reshape(3,4)[:,3]; s=np.linalg.norm(B,axis=0); R=B/s
            if np.linalg.det(R)<0: R[:,0]=-R[:,0]
            if (R[:,2]*o)[[0,2]].sum()>0: R[:,2]=-R[:,2]; R[:,0]=-R[:,0]
            q=stone((s[0]*.985,s[1]*.97,s[2]*1.15),i+int(key)*500,6,.62,.9,back=False); T.put(mat,q,o,R,tint=np.array([1,1,1])*rng.uniform(.84,1.18))
        place('room/tower_room','WallStones'+key,'wall_stones_'+key)
def rug():
    T=Hero('rug'); rs=[0]+list(np.linspace(.07,1.93,28))+[1.965,1.985,1.995]; hs=[.0]*29+[-.0005,-.003,-.007]; g=np.arange(120)/120*TAU; T.put('plum',grid([V(0,0,0)[None]]+[np.stack([np.sin(g)*r*(1+.0035*np.sin(g*7)),np.full(120,h),np.cos(g)*r*(1+.0035*np.sin(g*7))],1) for r,h in zip(rs[1:],hs[1:])],False,None,V(0,1,0)))
    place('room/tower_room','Decor/Rug','rug',keep=True,stay=True)
def mountains():
    J=json.load(open(os.path.join(D,'in','room__environment.json'))); snow=Hero('mountain_snow',group='mts'); near=Hero('mountains_near',group='mtn'); far=Hero('mountains_far',group='mtf'); names=[]
    for q in J:
        nm=q['path'].split('/')[-1]
        if nm.startswith('Snowcap'): names.append(q['path']); continue
        if not nm.startswith('Mountain'): continue
        names.append(q['path']); v=np.array(q['surfaces'][0]['v']).reshape(-1,3); M=np.array(q['t'],float); v=v@M[:9].reshape(3,3)+M[9:]
        mat=q['surfaces'][0]['mat']; mat=mat[0] if isinstance(mat,list) else mat; lo,hi=v.min(0),v.max(0); c=(lo+hi)/2; h=hi[1]-lo[1]; r=max(hi[0]-lo[0],hi[2]-lo[2])/2; sd=abs(hash_(nm))
        rng=np.random.default_rng(sd); S=72; N=26; th=np.arange(S)/S*TAU; k=rng.integers(3,6); ph=rng.uniform(0,TAU,6); lean=rng.uniform(-.13,.13,2); rows=[]; H=[]
        for i in range(N+1):
            t=(i/N)**1.25; tw=ph[0]+.8*t
            ridge=1-np.abs(np.sin((th+tw+.35*np.sin(th*2+ph[1]))*k/2+ph[2])); fine=1-np.abs(np.sin(th*(k+4)+ph[3]+1.6*np.sin(t*7+ph[4])))
            rad=t*r*(1.02+.30*(ridge-.45)*sm(0,.30,t)+.10*(fine-.5)*sm(.1,.5,t)); prof=(1-t)**1.22*.97+.03*(1-t); carve=(.16*(ridge-.5)+.075*(fine-.5))*np.sin(math.pi*min(t*1.05,1))*1.0+.02*np.sin(th*9+t*31+ph[5])*sm(.05,.2,t)*(1-t)
            y=(prof+carve*(1-t)**.35)*h; P=np.stack([np.sin(th)*rad+lean[0]*r*(1-t),y,np.cos(th)*rad+lean[1]*r*(1-t)],1); rows.append(P.mean(0)[None] if i==0 else P); H.append(np.full(S,.4) if i==0 else fine*.5+ridge*.35)
        p=grid(rows,False,None,V(0,1,0)); 
        if p.n[:,1].sum()<0: p.n=-p.n; p.f=p.f[:,::-1]
        p.v=p.v+V(c[0],lo[1],c[2]); has=h>1e9 or any(abs(np.array(z['c'])[0]-c[0])<r*.3 and abs(np.array(z['c'])[2]-c[2])<r*.3 for z in CAPS)
        yr=(p.v[:,1]-lo[1])/h; val=yr-.60+.26*(np.concatenate(H)-.45)+.05*wave(p.v,.05,sd%9)+.12*(p.n[:,1]-.6); val=val if has else val-9
        up,dn=clip(p.v,p.f,val); dst=far if 'far' in mat else near
        for tr,hero,m in((up,snow,'snow'),(dn,dst,mat)):
            if not tr: continue
            E=np.array([x for t3 in tr for x in t3]); A,B,s=E[:,0].astype(int),E[:,1].astype(int),E[:,2:3]; vv=p.v[A]*(1-s)+p.v[B]*s; nn=unit(p.n[A]*(1-s)+p.n[B]*s); key={}; ix=np.array([key.setdefault((min(a,b),max(a,b),round(float(z if a<=b else 1-z),6)) if a!=b else (a,a,0),len(key)) for a,b,z in zip(A,B,s[:,0])]); u=np.zeros(len(key),int); u[ix]=np.arange(len(ix)); f=ix.reshape(-1,3); f=f[(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2])]
            hh=(vv[u][:,1]-lo[1])/h; sh=np.concatenate(H); sh=(sh[A]*(1-s[:,0])+sh[B]*s[:,0])[u]; tn=(.80+.42*sh+.12*wave(vv[u],.035,sd%7))*(1 if m=='snow' else (.86+.30*hh)); hero.put(m,Piece(vv[u],nn[u],f,None,(0,1,0),'hill'),tint=np.minimum(tn,1.12) if m=='snow' else tn)
    place('room/environment','Landscape/Mountain','mountains_near'); place('room/environment','Landscape/Mountain2','mountains_far'); s=[n for n in names if n.split('/')[-1] not in('Mountain','Mountain2','Snowcap')]; place('room/environment','Landscape/Snowcap','mountain_snow',s)
def hash_(s): return sum((i+1)*ord(c)*31 for i,c in enumerate(s))
CAPS=[]
def caps():
    for q in json.load(open(os.path.join(D,'in','room__environment.json'))):
        if q['path'].split('/')[-1].startswith('Snowcap'):
            v=np.array(q['surfaces'][0]['v']).reshape(-1,3); M=np.array(q['t'],float); v=v@M[:9].reshape(3,3)+M[9:]; CAPS.append(dict(c=(v.min(0)+v.max(0))/2))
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
def hill():
    # the village keeps its level ground, the rim rolls off, and the slopes are uneven
    T=Hero('village_hill',(-45,-62.5,-190)); P=[(0,7.5),(10,7.5),(20,7.5),(27,7.48),(30,7.15),(32.5,6.2),(35.5,4.2),(39,.8),(43,-3.2),(48,-6.3),(54,-7.9)]
    def w(q,g): r=np.hypot(q[:,0],q[:,2]); k=1+sm(28,40,r)*(.05*np.sin(g*3+1)+.035*np.sin(g*7+2)); return np.stack([q[:,0]*k,q[:,1]+sm(30,38,r)*.5*np.sin(g*5),q[:,2]*k],1)
    T.put('valley',lathe(P[::-1],40,72,w),tint=lambda p:1+.10*wave(p,.16)+.06*wave(p,.5)); place('room/environment','Landscape/Village/Hill','village_hill',stay=True)
def sea():
    # the sea of the ghost ship. It repeats after 8 m, which is how far it drifts before it starts over: two sheets of swell in two blues
    T=Hero('orb_waves')
    for m,dy,ph in(('orb_sea',0,0.),('mountain',-.045,1.7)):
        f=lambda u,v:(lambda x,z:V(x+.05*math.sin(z*3+ph),.035*(z-1.6)+dy-.03+.085*math.sin(x*TAU/1.6+ph+.7*math.sin(z*1.7))*(.6+.4*math.sin(z*2.3+ph))+.055*math.sin(z*3.4+x*TAU/4+ph)+.018*math.sin(x*TAU*9/8+z*5),z))(-9+18*u,-3.2+6.2*v); T.put(m,sheet(150,56,f,(0,1,0)),tint=lambda p:.80+3.0*np.clip(p[:,1]-.035*(p[:,2]-1.6)+.09,0,.2))
    place('visions/scenes/storm_ship','Drifting/Wave','orb_waves',['Drifting/Wave%d'%i for i in range(2,55)])
caps()
for f in [x for x in (floor,walls,rug,mountains,trees,hill,sea) if not os.environ.get("WHO") or x.__name__ in os.environ["WHO"].split(",")]: f()
finish('room')
