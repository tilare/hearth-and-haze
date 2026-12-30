# Walls are made in eighths, so that only what is in view is drawn, and what is far away more simply.
# The stonework inside the tower: whole walls of plaster with a painted border, on a foot of stone, the arch to the
# balcony with its passage, the stones around the second window, and the hearth. Kept with care: soft edges, no cracks.
# In the frame of room/tower_room.tscn. The wall that is bumped into stays the CSG Shell there, with 24 flat sides;
# the plaster lies over it and makes it round. Openings here (HOLES, THIN, FREE) repeat the cuts in the Shell: change both.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from masonry import *
R=5.43; FLAT=5.5*math.cos(math.radians(7.5)); LOW,HIGH=-.02,4.22; ROUND=TAU*R
def way(a): return math.radians(a)*R                      # degrees clockwise from north to meters along the wall
def near_way(x,c): return (x-way(c)+ROUND/2)%ROUND-ROUND/2
def flat(x): a=np.degrees(x/R); return FLAT/np.cos(np.radians((a%15)-7.5))
# where the plaster ends: middle in degrees, half width, from, to, round top
HOLES=[(0,1.36,-9,2.2,True),(315,.80,.40,2.86,False),(45,.80,1.0,2.86,False),(187.5,.665,.0,1.84,True)]+[(a,.108,y,y+.166,True) for a,y in((273.83,.017),(281.17,.017),(207.8,2.9375),(302.2,2.9375),(77.21,1.597),(102.79,1.597))]+[(277.5,.19,-9,.272,False),(90,.80,-9,1.40,False)]
# where it stays thin, because something lies flat against the wall there: middle, half width, from, to
THIN=[(0,1.70,-9,9)]+[(a,.17,y-.1,y+.36) for a,y in((273.83,.017),(281.17,.017),(207.8,2.9375),(302.2,2.9375),(77.21,1.597),(102.79,1.597))]+[(277.5,.42,-9,.75)]
# The foot of the wall: neat rows of stone and a rounded ledge, closed off where something else stands: middle, half width in meters
FREE=[(0,1.535),(90,1.18),(187.5,.84),(277.5,.585),(315,.84)]; ROWS=(-.02,.205,.418); LEDGE=.482; FOOT=.034; OUT=.066
# The painted border under the ring beam: from, to, moons all the way around (eight phases, four times)
BAND=(3.800,4.064); MOONS=32
def box(x,y,c,w,a,b,top=False):
    # how far outside an opening a point is, negative inside
    u=np.abs(near_way(x,c)); d=np.maximum(u-w,np.maximum(a-y,y-b)); d=np.where((u>w)&((y<a)|(y>b)),np.hypot(np.maximum(u-w,0),np.maximum(np.maximum(a-y,y-b),0)),d)
    return np.where(y>b,np.hypot(u,y-b)-w,np.maximum(u-w,a-y)) if top else d
def closed(x,y): return np.min([box(x,y,*h) for h in HOLES],0)
def thin(x,y): return np.min([box(x,y,*h) for h in THIN],0)
def rim(x,y):
    # the lower edge of the plaster, behind the ledge: negative where the stones of the foot stand
    return np.maximum(y-(LEDGE-.03),np.max([w-np.abs(near_way(x,c)) for c,w in FREE],0))
def face(x,y):
    # how far from the middle of the tower the plaster is
    a=x/R; o=np.stack([np.sin(a)*R,y,-np.cos(a)*R],1); w=sm(.0,.42,thin(x,y)); r=R+.007*(noise3(o*1.6,1)-.5)+.0045*(noise3(o*5.5,2)-.5)
    return (flat(x)-.0035)*(1-w)+r*w
def onto(p,x0,y0):
    # a stone from flat (x along the wall, y up, z into the room) to its place on the wall
    x=x0+p.v[:,0]; y=y0+p.v[:,1]; r=face(x,y)-p.v[:,2]; a=x/R; s,c=np.sin(a),np.cos(a); turn=lambda n:np.stack([n[:,0]*c-n[:,2]*s,n[:,1],n[:,0]*s+n[:,2]*c],1); m=math.radians(x0/R*57.29578)
    return Piece(np.stack([s*r,y,-c*r],1),turn(p.n),p.f,p.wear,V(math.cos(m),0,math.sin(m)),p.kind)
def lime(p):
    # old limewash: warm, brushed on, yellowed a little under the roof and near the floor
    a=noise3(p*1.3,11); b=noise3(p*V(6,2.2,6),12); c=noise3(p*24,13); q=mix(flatc(p,'8d7f7c'),flatc(p,'a8988c'),sm(.25,.75,a*.6+b*.4))*(.96+.08*c)[:,None]; return q*(1-.16*sm(.55,.15,p[:,1])-.14*sm(3.5,4.2,p[:,1]))[:,None]
def plaster():
    S=[Shape('wall_plaster_%d'%i) for i in range(8)]; n=1512; m=190; parts=24; X=np.arange(n)*ROUND/n; Y=np.linspace(LOW,HIGH,m); x,y=[q.ravel() for q in np.meshgrid(X,Y,indexing='ij')]; cell=ROUND/n
    # points near an edge move onto it, so that edges are drawn cleanly
    def snap(f,x,y,most):
        e=1e-3
        for _ in range(2):
            d=f(x,y); g=np.stack([(f(x+e,y)-f(x-e,y))/(2*e),(f(x,y+e)-f(x,y-e))/(2*e)],1); k=np.abs(d)<most; s=(d/np.maximum((g*g).sum(1),.2))*k; free=(y>LOW+1e-4)&(y<HIGH-1e-4); x=x-g[:,0]*s; y=np.where(free,y-g[:,1]*s,y)
        return x,y
    x,y=snap(rim,x,y,cell*.48); x,y=snap(closed,x,y,cell*.55); d=rim(x,y); h=closed(x,y); f=face(x,y); bed=np.minimum(f+.020,flat(x)-.0015); t=sm(0,-.016,d)
    r=f+.004*np.exp(-np.maximum(d,0)/.010)*(d>=0); r=np.where(d<0,(f+.004)*(1-t)+bed*t,r)
    g=np.clip(h/.022,0,1); r=r+(np.maximum(flat(x)+.012-r,.0))*(1-np.sqrt(np.maximum(1-(1-g)**2,0))); keep=h>-1e-3
    p=np.stack([np.sin(x/R)*r,y,-np.cos(x/R)*r],1); mort=mix(flatc(p,'5f5660'),flatc(p,'7b7078'),noise3(p*30,15)); c=lime(p); c=mix(c,flatc(p,'b6a698'),.55*np.exp(-((d-.004)/.012)**2)*(d>-.004)); c=mix(c,mort,sm(-.004,-.014,d)); I=np.arange(n*m).reshape(n,m); J=np.roll(I,-1,0)
    for k in range(parts):
        s=slice(k*n//parts,(k+1)*n//parts); a,b,c_,e=I[s,:-1],J[s,:-1],J[s,1:],I[s,1:]; f_=np.concatenate([np.stack([a,b,c_],-1).reshape(-1,3),np.stack([a,c_,e],-1).reshape(-1,3)]); hh=h[f_]; f_=f_[keep[f_].all(1)&(hh.max(1)>1e-3)]
        use,ix=np.unique(f_,return_inverse=True); ix=ix.reshape(-1,3); v=p[use]; w=np.cross(v[ix[:,1]]-v[ix[:,0]],v[ix[:,2]]-v[ix[:,0]]); q=v[ix].mean(1); ix=np.where(((w*q)[:,[0,2]].sum(1)>0)[:,None],ix[:,::-1],ix); w=np.cross(v[ix[:,1]]-v[ix[:,0]],v[ix[:,2]]-v[ix[:,0]]); N=np.zeros_like(v)
        for i in range(3): np.add.at(N,ix[:,i],w)
        P=Piece(v,unit(N),ix[:,::-1],np.zeros(len(v)),(0,1,0),'skin'); S[k//3].reach=.05; z=S[k//3].put('plaster',P); z.tint=np.minimum(lum(c[use],'plaster'),1.97)
    border(S)
    for i in range(8): place('room/tower_room','Plaster/P%d'%(i+1),'wall_plaster_%d'%i)
def border(S):
    # a border painted on the plaster, in plain colors that take their light from the room: each color a flat piece of its
    # own, a hair in front of the last, since painted edges would be smeared when the walls are thinned out
    lo,hi=BAND; mid=(lo+hi)/2; pitch=ROUND/MOONS; worn_=lambda h,k=.16:(lambda p:flatc(p,h)*(1-k/2+k*noise3(p*9,31))[:,None]*(.94+.12*noise3(p*40,32))[:,None])
    def put(P,x,y,layer,h,step=.06): S[int((x%ROUND)/ROUND*8+1e-6)%8].add('plaster',onto(tile(np.array(P,float),lambda v,d,l:0*d+.0030+.0014*layer,step,(),drop=.0012),x,y),worn_(h))
    flat_=lambda a,b,c,d:dense([(a,c),(b,c),(b,d),(a,d)],.07)
    for i in range(8):
        w=ROUND/8; put(flat_(0,w,lo,hi),i*w,0,0,'6d5a7a',.07)
        for y,t,h in((lo,.007,'a07c45'),(lo+.024,.0035,'c89e56'),(hi-.024,.0035,'c89e56'),(hi,.007,'a07c45')): put(flat_(0,w,y-t,y+t),i*w,0,1,h)
    def leaf(q,g,L,W): t=np.linspace(0,1,9); u=np.sin(PI*t**.8)*W/2; a=np.concatenate([np.stack([t*L,u],1),np.stack([t*L,-u],1)[-2:0:-1]]); return turned_(a,g,q)
    r=.066
    for i in range(MOONS):
        x=i*pitch; put(circle(r+.007,36),x,mid,1,'c89e56'); put(circle(r,36),x,mid,2,'3b3152'); p=(i%8)/8; g=np.linspace(PI/2,-PI/2,19); c=math.cos(TAU*p); side=1 if p<=.5 else -1
        if i%8: put(np.concatenate([np.stack([np.cos(g)*side,np.sin(g)],1),np.stack([np.cos(g)*side*c,np.sin(g)],1)[::-1][1:-1]])*(r-.004),x,mid,3,'ecdcab')
        # a vine from moon to moon, once above the middle and once below, with a star in each bend
        t=np.linspace(0,1,41); a,b=r+.050,pitch-r-.050; X=a+(b-a)*t; Y=.050*np.sin(TAU*t); T=unit(np.stack([np.gradient(X),np.gradient(Y)],1)); N=np.stack([-T[:,1],T[:,0]],1); C=np.stack([X,Y],1); w=(.0012+.0032*np.sin(PI*t)**.6)[:,None]
        put(np.concatenate([C+N*w,(C-N*w)[::-1]]),x,mid,1,'a9b48c',.1)
        for k,j in enumerate(range(3,39,4)):
            s=1 if k%2 else -1; g=math.degrees(math.atan2(T[j,1],T[j,0]))
            if (Y[j]>0)==(s<0) and abs(Y[j])>.035: L=.034       # small ones where the star stands
            else: L=.052
            put(leaf(C[j],g+s*48,L,L*.42),x,mid,2,('b4bf94','95a682')[k%2],.1)
        for e,g in((0,180),(40,0)): put(leaf(C[e]-(.004,0) if e==0 else C[e],g,.034,.015),x,mid,2,'b4bf94',.1)
        for u,s in((.25,-1),(.75,1)): put(star(.027,5,.45),x+a+(b-a)*u,mid+s*.047,2,'ecdcab')
def patches():
    # the foot of the wall, all the way around: two rows of fitted stones, joints never above each other, under a ledge
    rng=np.random.default_rng(303); H=[Shape('wall_stones_%d'%i) for i in range(8)]; k=0
    for h in H: h.reach=.06
    def lay_(p,x0,y0,seed,s,m):
        q=p.v; x=x0+q[:,0]; a=x/R; r=R-q[:,2]; sn,c=np.sin(a),np.cos(a); n=p.n; g=x0/R
        H[int((x0%ROUND)/ROUND*8)%8].add(m,Piece(np.stack([sn*r,y0+q[:,1],-c*r],1),np.stack([n[:,0]*c-n[:,2]*sn,n[:,1],n[:,0]*sn+n[:,2]*c],1),p.f,p.wear,V(math.cos(g),0,math.sin(g)),p.kind),rock(seed,s))
    for (a,wa),(b,wb) in zip(FREE,FREE[1:]+FREE[:1]):
        x0=way(a)+wa; L=(way(b)-wb-x0)%ROUND
        for row,(y0,y1,size) in enumerate(((ROWS[0],ROWS[1],.47),(ROWS[1],ROWS[2],.40),(ROWS[2],LEDGE,.74))):
            n=max(2,round(L/size)); w=1+rng.uniform(-.20,.20,n)*(.5 if row==2 else 1)
            if row==1: w[0]*=.55
            e=np.concatenate([[0],np.cumsum(w)/w.sum()*L])
            for u,v in zip(e[:-1],e[1:]):
                k+=1; W=v-u; c=x0+(u+v)/2; h=y1-y0; s=rng.uniform(.90,1.10)
                if row<2: d=.11; p=hewn((W-.009,h-.009,d),k,9,.24,.35,back=False); p.v[:,2]+=FOOT-d/2+rng.uniform(-.002,.002); m=['stone','stone','stone_light','stone_dark'][int(rng.integers(4))]; s*=.90 if m=='stone_dark' else 1.
                else: d=.13; p=hewn((W-.006,h,d),k,11,.80,.25,back=False); p.v[:,2]+=OUT-d/2; m='stone_light'; s*=.97
                lay_(p,c,(y0+y1)/2,k,s,m)
    print('STONES',k)
    for i in range(8): place('room/tower_room','WallStones/S%d'%(i+1),'wall_stones_%d'%i)
def bent(p,R0,a0):
    # from flat to its place in the arch: x becomes the angle, y the way outward
    r=R0+p.v[:,1]; a=p.v[:,0]/R0+math.radians(a0); s,c=np.sin(a),np.cos(a); f=lambda v:np.stack([v[:,0]*c+v[:,1]*s,-v[:,0]*s+v[:,1]*c,v[:,2]],1); A=math.radians(a0)
    return Piece(np.stack([s*r,c*r+2.2,p.v[:,2]],1),f(p.n),p.f,p.wear,V(math.cos(A),-math.sin(A),0),p.kind)
def arch():
    # the runes of the ward lie on these stones (props/arch_ward.tscn): pitch and front stay as they are
    T=Shape('arch_stones'); T.reach=.08; A=1.2; J=.012; F=-5.232; rng=np.random.default_rng(12); k=900
    mat=lambda:['stone','stone_light','stone','stone_dark'][int(rng.integers(4))]
    def put(p,seed,s=1.): m=mat(); T.add(m,p,rock(seed,s*rng.uniform(.9,1.14)*(.9 if m=='stone_dark' else 1)))
    for s in(-1,1):
        for i in range(6):
            k+=1; w=(.40,.31)[i%2]; put(at(hewn((w,.36-J,.31),k,11,.26,.7,back=False),V(s*(A+w/2),.18+.36*i,F-.155)),k,1-.10*(i==0))
        # the stone the ring stands on: its top looks to the middle of the arch
        k+=1; p=hewn((.37,.30,.33),k,12,.26,.6,back=False); x=p.v[:,0]+A+.185; t=(p.v[:,1]+.15)/.30; lo=2.16+J/2; hi=2.2+x*math.tan(math.radians(11.25))-J/2/math.cos(math.radians(11.25)); p.v=np.stack([s*x,lo+(hi-lo)*t,p.v[:,2]+F-.165+.006],1); p.n=p.n*V(s,1,1); 
        if s<0: p.f=p.f[:,::-1]
        put(p,k,1.06)
    for i in range(7):
        k+=1; a=-67.5+22.5*i; key=i==3; h=.46 if key else (.36,.41)[i%2]; r=A+h/2; w=math.radians(22.5)*r-J*1.05; put(bent(at(hewn((w,h,.31+.03*key),k,12,.26,.7,back=False),V(0,0,F-.018-.155-.015*key)),r,a),k,1.08 if key else 1.)
    # the passage: longer stones between the arch inside and the one outside
    for s in(-1,1):
        y=-.01
        for h in(.20,.36,.36,.36,.36,.36,.21):
            k+=1; p=hewn((.13,h-J,.345),k,9,.30,.7); put(at(p,V(s*(A+.065+.001),y+h/2,-5.703)),k,.92); y+=h
    n=9
    for i in range(n):
        k+=1; a=-90+180*(i+.5)/n; h=.13; r=A+h/2+.001; put(bent(at(hewn((math.pi*r/n-J,h,.345),k,10,.30,.7),V(0,0,-5.703)),r,a),k,.92)
    # mortar behind the joints
    P=[]
    for z in(-5.27,-5.62,-5.96): P.append(np.array([V(-A-.022,-.02,z),V(-A-.022,1.1,z)]+[V(math.sin(g)*(A+.022),2.2+math.cos(g)*(A+.022),z) for g in np.linspace(-PI/2,PI/2,33)]+[V(A+.022,1.1,z),V(A+.022,-.02,z)]))
    v=np.concatenate(P); m=len(P[0]); f=[]
    for j in range(2):
        for i in range(m-1): a,b=j*m+i,(j+1)*m+i; f+=[(a,b,b+1),(a,b+1,a+1)]
    f=np.array(f); N=np.zeros_like(v); c=np.array([0,1.4,0]); w=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); q=(c-v[f].mean(1))*V(1,1,0); f=np.where(((w*q).sum(1)<0)[:,None],f[:,::-1],f); w=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
    for i in range(3): np.add.at(N,f[:,i],w)
    T.add('stone',Piece(v,unit(N),f[:,::-1],np.zeros(len(v)),(0,0,1),'sheet'),lambda p:flatc(p,'5a515c'))
    place('room/tower_room','Structure/ArchStone','arch_stones',['Structure/ArchStone%d'%i for i in range(2,22)])
def window():
    # around the window behind the hammock: long and short stones by turns, a lintel of five. In the frame of that side of the wall
    T=Shape('window_stones'); T.reach=.08; rng=np.random.default_rng(8); k=700; W=.745; M=rot(0,-45,0)
    def put(p,seed,s=1.):
        m=['stone','stone_light','stone'][int(rng.integers(3))]; D=np.sqrt(R*R-p.v[:,0]**2); q=Piece((p.v-V(0,0,1)*D[:,None])@M.T,p.n@M.T,p.f,p.wear,M@V(1,0,0),p.kind); T.add(m,q,rock(seed,s*rng.uniform(.92,1.12)))
    for s in(-1,1):
        for i in range(6): k+=1; w=(.27,.20)[i%2]; h=1.70/6; put(at(hewn((w,h-.012,.20),k,9,.28,.7,back=False),V(s*(W+w/2),1.10+h*(i+.5),-.072)),k)
    for i in range(5):
        k+=1; w=2*(W+.22)/5; key=i==2; h=.27+.05*key; p=hewn((w-.012,h,.21+.02*key),k,10,.28,.7,back=False); p.v[:,0]+=(p.v[:,1]+h/2)*(i-2)*.13; put(at(p,V((i-2)*w,2.795+h/2,-.075+.008*key)),k,1.05)
    place('room/tower_room','WindowStones','window_stones')
def limed(size):
    # a plastered block, fine enough to be painted and a little uneven
    q=block(size,.6); a=np.array(size)/2; n=lambda x:max(2,int(x/.07)); V_=[]; F=[]; k=0
    X,Y=np.meshgrid(np.linspace(-a[0]+.03,a[0]-.03,n(size[0])),np.linspace(-a[1]+.03,a[1]-.03,n(size[1])),indexing='ij'); v=np.stack([X.ravel(),Y.ravel(),np.full(X.size,a[2])+.004+.010*(noise3(np.stack([X.ravel(),Y.ravel(),0*X.ravel()],1)*5,2)-.5)],1); I=np.arange(X.size).reshape(X.shape); e=np.minimum(a[0]-np.abs(v[:,0]),a[1]-np.abs(v[:,1])); v[:,2]-=.02*sm(.06,.03,e)
    f=np.concatenate([np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:]],-1).reshape(-1,3),np.stack([I[:-1,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,3)]); return merged([q,Piece(v,np.tile((0,0,1.),(len(v),1)),f[:,::-1],np.zeros(len(v)),(1,0,0),'skin')])
def hearth():
    # new stone in the old shape: mantel, opening and floor keep their measures
    T=Shape('hearth'); T.reach=.09; st=lambda m,q,at_,k=1.:T.add(m,q,rock(sd,k*rng.uniform(.90,1.12)*(.88 if m=='stone_dark' else 1)),at_); rng=np.random.default_rng(5); mats=['stone','stone_dark','stone','stone_light']; sd=0
    ys=[(0,.335),(.345,.683),(.693,1.030),(1.040,1.375)]
    for sx in(-1,1):
        for k,(a,b) in enumerate(ys):
            W=.53 if k%2 else .49; D=.92 if k%2 else .87; x0=sx*1.0-W/2; cut=[.62,.40,.55,.45][k]*(1 if sx>0 else .9); parts=[(0,cut),(cut,1)] if k!=2 else [(0,1)]
            for i,(u,w) in enumerate(parts): sd+=1; st(mats[(k+i+(sx>0))%4],hewn(((w-u)*W-.011,b-a-.007,D),sd,11,.22,.55),(x0+(u+w)/2*W,(a+b)/2,-.45+(.005 if k%2 else 0)))
        T.put('soot',block((.36,1.36,.74),.2),(sx*1.0,.69,-.455))      # well inside the stones, whose faces are uneven
    # the inside: bricks black with soot
    for r in range(6):
        for c in range(-1,6):
            # from cheek to cheek and not into them
            w=.27; x=-.765+c*w+(w/2 if r%2 else 0); L=min(x+w,.765)-max(x,-.765); x=max(x,-.765)
            if L>.06: sd+=1; T.put('soot',stone((L-.012,.215,.10),sd,4,.45),(x+L/2,.19+r*.222,-.850+.132*abs(x+L/2)),(0,math.copysign(7.5,-x-L/2) if abs(x+L/2)>.05 else 0,0),tint=1.5+.6*rng.uniform(-1,1))
    [T.put('soot',block((.84,1.40,.05),.2),(q*.40,.71,-.837+.132*.40),(0,-7.5*q,0),tint=.8) for q in(-1,1)]     # the wall behind has a corner in the middle
    # hearthstones underfoot, level on top
    for i,(x,w) in enumerate([(-.80,.80),(0,.78),(.80,.80)]): sd+=1; q=hewn((w-.012,.070,.52),sd,14,.45,.4); q.v[:,1]=np.minimum(q.v[:,1],.0335); st('stone_light',q,(x,.0262,.24),.96)
    T.put('stone_dark',block((1.5,.08,.75),.8),(0,.04,-.45))
    # a mantel from one old beam, on two carved stones
    def beam(q): return q
    q=rounded(V(0,0,0),[V(1,0,0),V(0,1,0),V(0,0,1)],[2.70,.165,1.02],1.4); T.put('wood_dark',q,(0,1.4975,-.42),tint=lambda p:1+.12*wave(p,3)); T.put('wood',block((2.56,.040,.975),1.3),(0,1.400,-.425)); 
    for i in range(9): x=-1.12+.28*i; T.put('wood_light',plate(star(.030,8,.45) if i%2==0 else crescent(.027),.006,.0014),(x,1.492,.0895))
    for s in(-1,1): T.put('stone_light',lathe([(0,.0),(.050,.004),(.078,.05),(.070,.11),(.090,.16),(0,.16)],0,8) if False else stone((.30,.150,.16),70+s,9,.6),(s*1.0,1.315,.035),tint=.92)
    # chimney breast: plaster between hewn corner stones, a cornice, and the narrower flue
    T.add('plaster',limed((2.04,1.22,.70)),lime,(0,2.18,-.505))
    for s in(-1,1):
        for k in range(5): sd+=1; h=.232; w=.30 if k%2 else .20; st(mats[(k*2+(s>0))%4],hewn((w,h-.008,.30),sd,10,.26,.6),(s*(1.055-w/2),1.70+k*.238,-.265))
    x=-1.10
    for w in(.42,.52,.36,.50,.40): sd+=1; st('stone_light',hewn((w-.008,.125,.84),sd,10,.34,.6),(x+w/2,2.835,-.49)); x+=w
    T.add('plaster',limed((1.66,1.62,.60)),lime,(0,3.66,-.54))
    for s in(-1,1):
        for k in range(6): sd+=1; w=.27 if k%2 else .18; st(mats[(k+(s>0))%4],hewn((w,.232,.25),sd,9,.26,.6),(s*(.865-w/2),3.02+k*.24,-.345))
    # firewood on iron dogs
    def log(c,L,r,yaw,pitch,seed):
        R=rot(0,yaw,0)@rot(0,0,pitch)@rot(0,0,90); knots=np.random.default_rng(seed)
        def bark(q,g): n=wave(np.stack([q[:,0]*30,q[:,1]*6,q[:,2]*30],1),1,seed); k=1+.05*n+.045*np.sin(g*11+3*np.sin(q[:,1]*9+seed)); return np.stack([q[:,0]*k+.012*np.sin(q[:,1]*5+seed),q[:,1],q[:,2]*k],1)
        T.put('wood_dark',lathe([(r*.86,-L/2),(r,-L/2+.012)]+[(r*(1+.04*math.sin(i*1.7+seed)),-L/2+.012+(L-.024)*i/18) for i in range(1,18)]+[(r,L/2-.012),(r*.86,L/2)],0,44,bark),c,R,tint=lambda p:np.outer(1-.25*np.exp(-(p[:,1]/(L*.22))**2)+.25*wave(p,40),(1.05,1,.95)))
        for s in(-1,1): T.put('wood_light',lathe([(0,.0035),(r*.18,.0040),(r*.22,.0028),(r*.42,.0040),(r*.46,.0028),(r*.64,.0040),(r*.68,.0028),(r*.84,.0036),(r*.88,0)],0,36),V(*c)+R@V(.012*math.sin(s*L/2*5+seed),s*L/2,0),R@(np.eye(3) if s>0 else rot(180,0,0)),tint=lambda p:np.outer(1-.35*(np.sin(np.hypot(p[:,0],p[:,2])/r*22)>.3),(1,.95,.85)))
        T.put('wood_dark',lathe([(0,.03),(.016,.028),(.020,.0),(.022,-.02)],0,14),V(*c)+R@V(r*.85,L*.18,r*.3),R@rot(60,0,-70)) 
    log((-.119,.165,-.330),.84,.078,8,0,1); log((.14,.165,-.510),.82,.078,-13,0,2); log((.004,.305,-.431),.76,.078,28,3,3)
    for s in(-1,1): x=s*.36; T.put('iron',rope([(x,.098,-.70),(x,.105,-.40),(x,.100,-.150),(x,.150,-.120)],.013,14)); T.put('iron',rope([(x-.07,.082,-.115),(x-.03,.115,-.118),(x,.135,-.120),(x+.03,.115,-.118),(x+.07,.082,-.115)],.012,16)); T.put('iron',rope([(x,.12,-.12),(x,.33,-.118)],.012)); T.put('brass',lathe([(0,0),(.016,.004),(.012,.016),(.028,.036),(.030,.052),(.018,.072),(.007,.086),(0,.092)],28,24),(x,.325,-.118)); T.put('iron',hoop(.0135,.005,18),(x,.225,-.119))
    place('props/fireplace','Visual/Part','hearth',['Visual/Part%d'%i for i in range(2,18)])
run('stonework',plaster,patches,arch,window,hearth)
