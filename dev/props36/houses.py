# How the valley builds (54 in TECHNICAL.md): roofs of single tiles or of thatch, walls of plaster between beams, walls of
# stones, windows, doors, chimneys, and what stands beside a house. Meters; a building looks to +Z and stands on y = 0.
from sdf import *
from carve import *
from plan import *
def dice(seed=0): return np.random.default_rng(abs(int(seed)))
class At:
    # puts shapes down in a corner of the world of its own; sub() is a corner of that corner
    def __init__(s,T,pos,yaw=0,k=1.): s.T=T; s.o=V(*pos); s.R=rot(0,yaw,0); s.k=k
    def __call__(s,m,p,pos=(0,0,0),r=(0,0,0),k=1.,tint=None):
        k=np.array(k if isinstance(k,(tuple,list)) else (k,)*3,float)*s.k; return s.T.put(m,p,s.o+s.R@(V(*pos)*s.k),s.R@rot(*r),tuple(k),tint)
    def sub(s,pos,yaw=0,r=None): q=At(s.T,(0,0,0)); q.o=s.o+s.R@V(*pos)*s.k; q.R=s.R@(rot(0,yaw,0) if r is None else rot(*r)); q.k=s.k; return q
ALBEDO={}
def alb_(m):
    if m not in ALBEDO: t=open(os.path.join(D,'..','..','materials',m+'.tres'),encoding='utf8').read(); c=re.search(r'albedo = Color\(([^)]*)\)',t); ALBEDO[m]=lin(''.join('%02x'%round(float(x)*255) for x in c[1].split(',')[:3]))
    return ALBEDO[m]
def hue(m,h,k=1.): return np.minimum(lin(h)/np.maximum(alb_(m),.01),1.95)*k           # makes a material show this color
def rnd(i): return (math.sin(i*127.1)*43758.5453)%1
def facing(v,n,f,kind,axis=(1,0,0),wear=None):
    # triangles the way Godot wants them, whatever way they were made
    v,n,f=np.asarray(v,float),np.asarray(n,float),np.asarray(f,int); c=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); w=np.einsum('ij,ij->i',c,n[f].sum(1))>0; f=np.where(w[:,None],f[:,::-1],f); return Piece(v,n,f,wear,axis,kind)
def lay_of(f,a,b,up):
    # points of a surface f(a,b) and which way it looks; up: roughly
    e=.02; P=f(a,b); n=np.cross(f(a+e,b)-P,f(a,b+e)-P); n=unit(n); s=np.sign((n*np.asarray(up(P) if callable(up) else up,float)).sum(-1,keepdims=True)); return P,n*np.where(s==0,1,s)
def many(p,places,tints=None):
    # the same small shape in many places: x, y, z, turn, wide, tall. One piece, so that it stays cheap to handle
    Q=np.asarray(places,float); n,k=len(Q),len(p.v); c,s=np.cos(Q[:,3])[:,None],np.sin(Q[:,3])[:,None]; x,y,z=p.v[:,0]*Q[:,4:5],p.v[:,1]*Q[:,5:6],p.v[:,2]*Q[:,4:5]; v=np.stack([Q[:,0:1]+c*x+s*z,Q[:,1:2]+y,Q[:,2:3]-s*x+c*z],-1).reshape(-1,3)
    nx,ny,nz=p.n[:,0]/Q[:,4:5],p.n[:,1]/Q[:,5:6],p.n[:,2]/Q[:,4:5]; nn=unit(np.stack([c*nx+s*nz,ny+0*nx,-s*nx+c*nz],-1).reshape(-1,3)); f=(p.f[None]+np.arange(n)[:,None,None]*k).reshape(-1,3); o=Piece(v,nn,f,np.tile(p.wear,n),p.axis,'skin'); o.who=np.repeat(np.arange(n),k); o.own=np.tile(p.v,(n,1)); return o
def slab(size,r=None):
    # a board with its edges taken off: as few points as a box can do with
    h=np.array(size,float)/2; r=min(h.min()*.45,.03) if r is None else r; v=[]; n=[]
    for ax in range(3):
        u,w=(ax+1)%3,(ax+2)%3
        for s in(-1,1):
            for i,j in((-1,-1),(1,-1),(1,1),(-1,1)): q=np.zeros(3); q[ax]=s*h[ax]; q[u]=i*(h[u]-r); q[w]=j*(h[w]-r); m=np.zeros(3); m[ax]=s; m[u]=i*.22; m[w]=j*.22; v.append(q); n.append(m)
    v=np.array(v); n=unit(np.array(n)); f=[(k,k+1,k+2) for k in range(0,24,4)]+[(k,k+2,k+3) for k in range(0,24,4)]; S=np.sign(v)
    for i in range(24):
        for j in range(i+1,24):
            if i//4==j//4 or i//8==j//8: continue
            d=np.where((S[i]!=S[j]))[0]
            if len(d): continue
            c=3-i//8-j//8; k=[q for q in range(24) if q//4==i//4 and S[q][i//8]==S[i][i//8] and S[q][j//8]==S[i][j//8] and S[q][c]!=S[i][c]][0]; l=[q for q in range(24) if q//4==j//4 and S[q][i//8]==S[i][i//8] and S[q][j//8]==S[i][j//8] and S[q][c]!=S[i][c]][0]
            if S[i][c]>0: f+=[(i,k,l),(i,l,j)]
    for x in(-1,1):
        for y in(-1,1):
            for z in(-1,1): f.append(tuple(np.where((S==(x,y,z)).all(1))[0]))
    p=facing(v,n,f,'box',np.eye(3)[int(np.argmax(h))],wear=np.full(24,.45)); return p
def spun(prof,n,warp=None):
    # turned, with exactly n points around and no more rings than given
    g=np.arange(n)/n*TAU; rows=[]
    for r,y in prof: q=np.stack([np.sin(g)*max(r,1e-5),np.full(n,y),np.cos(g)*max(r,1e-5)],1); rows.append(q[:1] if r<1e-4 else warp(q,g) if warp else q)
    return grid(rows,False,None,V(0,1,0))
# ---- surfaces of many parts
def quilt(f,cells,up,h=.05,gap=.035,seed=0,r=.34,flat=.0):
    # stones with round corners side by side on a surface; cells: a0, a1, b0, b1 each
    C=np.asarray(cells,float); n=len(C); g=dice(seed); mid=np.stack([(C[:,0]+C[:,1])/2,(C[:,2]+C[:,3])/2],1); hf=np.stack([C[:,1]-C[:,0],C[:,3]-C[:,2]],1)/2-gap/2
    q=1-r; O=np.array([(1,q),(q,1),(-q,1),(-1,q),(-1,-q),(-q,-1),(q,-1),(1,-q)],float); hi=h*g.uniform(.65,1.2,(n,1)); inn=np.minimum(hf*.42,h*1.3+.02)
    ab=np.concatenate([mid[:,None]+O*hf[:,None]*g.uniform(.93,1.0,(n,8,1)),mid[:,None]+O*(hf-inn)[:,None],mid[:,None]],1); H=np.concatenate([np.full((n,8),-.03),np.repeat(hi,8,1)*g.uniform(.85,1.1,(n,8)),hi*(1.12-flat)],1)
    P,N=lay_of(f,ab[...,0],ab[...,1],up); v=(P+N*H[...,None]).reshape(-1,3); i=np.arange(8); j=(i+1)%8; F=np.concatenate([np.stack([i,j,j+8],1),np.stack([i,j+8,i+8],1),np.stack([i+8,j+8,np.full(8,16)],1)]); F=(F[None]+np.arange(n)[:,None,None]*17).reshape(-1,3)
    nn=normals(v,F); nn*=np.where((nn*N.reshape(-1,3)).sum(1,keepdims=True)<0,-1,1); p=facing(v,nn,F,'skin',wear=np.tile(np.r_[np.zeros(8),np.full(8,.5),0],n)); p.who=np.repeat(np.arange(n),17); return p
def courses(L,H,w,h,seed=0,holes=()):
    # rows of stones for a wall L long and H high; holes: a0, a1, b0, b1 to leave open
    g=dice(seed); out=[]; m=max(1,round(H/h)); 
    for j in range(m):
        x=-L/2-(w*.5*g.uniform(.4,1) if j%2 else 0); b0,b1=H*j/m,H*(j+1)/m
        while x<L/2-.05:
            e=x+w*g.uniform(.72,1.35); e=L/2 if L/2-e<w*.4 else e; a0,a1=max(x,-L/2),e; x=e
            if a1-a0<.12: continue
            for o in holes:
                if b1>o[2]+.05 and b0<o[3]-.05:
                    if a0>=o[0]-.05 and a1<=o[1]+.05: a1=a0
                    elif a0<o[1] and a1>o[1]: a0=max(a0,o[1])
                    elif a1>o[0] and a0<o[0]: a1=min(a1,o[0])
            if a1-a0>.12: out.append((a0,a1,b0,b1))
    return out
STONES=('a3917a','b3a188','94866f','bfae90','9d9484'); PALE=('d0bd98','dccaa4','c2b092','d6c4a6','b8a88c')
def dress(p,m,hexes,seed=0,moss=0.,k=1.):
    # every stone or tile its own color; moss in soft patches
    g=dice(seed); n=p.who.max()+1; C=np.array([hue(m,h) for h in hexes])[g.integers(0,len(hexes),n)]*g.uniform(.84,1.14,(n,1))*k; c=C[p.who]*(1+.10*(noise3(p.v*3.1+seed,2)-.5))[:,None]
    if hasattr(p,'dim'): c=c*p.dim[:,None]
    if moss: c=mix(c,np.tile(hue(m,'5f6b3a'),(len(c),1)),moss*sm(.50,.70,noise3(p.v*.75+seed*1.7,5)*.7+noise3(p.v*2.9,6)*.3))
    return c
def stonewall(q,L,H,w=.62,h=.36,seed=0,holes=(),hexes=STONES,moss=.25,y=0.,m='stone'):
    # on the plane z = 0 of q, looking to +Z
    p=quilt(lambda a,b:np.stack([a,b,0*a],-1),courses(L,H,w,h,seed,holes),(0,0,1),.055,.05,seed); q(m,p,(0,y,0),tint=dress(p,m,hexes,seed,moss))
def shingles(f,La,rows,up,wide=.34,seed=0,lift=.055,tail=.16):
    # single tiles, row above row: f(a, t), a along the ridge in meters (La long at most), t from ridge 0 to eave 1
    g=dice(seed); A=[]; B=[]; 
    for j in range(rows):
        n=max(2,round(La/wide)); o=(j%2)*.5; e=(np.arange(-1,n+1)+o)/n-.5; e=np.clip(e,-.5,.5)*La; k=np.diff(e)>.04; A.append(np.stack([e[:-1][k],e[1:][k]],1)); B.append(np.full(k.sum(),j))
    A=np.concatenate(A); B=np.concatenate(B).astype(float); n=len(A); u=g.uniform(-.10,.10,n); x=A[:,:1]+(A[:,1:]-A[:,:1])*np.array([[.03,.5,.97]]); t0=np.repeat((B/rows)[:,None],3,1); t1=(B[:,None]+1+np.array([[.02,tail,.02]])+u[:,None])/rows
    a=np.concatenate([x,x,x],1); t=np.concatenate([np.maximum(t0-.15/rows,0),t1,t1],1); lift=lift*g.uniform(.75,1.35,n)[:,None]; H=np.concatenate([np.tile([[.0,.025,.0]],(n,1)),lift+np.array([[0,.03,0]]),np.full((n,3),-.03)],1); P,N=lay_of(f,a,t,up); v=P+N*H[...,None]
    # two rows of points make the face, the third its lower edge, which looks down the slope
    down=unit(v[:,4]-v[:,1])[:,None]; v=np.concatenate([v[:,:6],v[:,3:]],1); side=unit(v[:,2]-v[:,0])[:,None]; nn=np.concatenate([unit(N[:,:6]+side*np.array([-.28,0,.28,-.28,0,.28])[None,:,None]),np.repeat(unit(down+N[:,1:2]*.15),6,1)],1)
    F=np.array([(0,1,4),(0,4,3),(1,2,5),(1,5,4),(6,7,10),(6,10,9),(7,8,11),(7,11,10)]); p=facing(v.reshape(-1,3),nn.reshape(-1,3),(F[None]+np.arange(n)[:,None,None]*12).reshape(-1,3),'skin',wear=np.tile([0,0,0,.35,.45,.35,0,0,0,0,0,0],n)); p.who=np.repeat(np.arange(n),12); p.dim=np.tile([1.]*6+[.42]*6,n); return p
TILES=[('clay',('a5573d','96503b','b2654a','8d4a3c')),('clay',('8a5148','7a4a48','96604f','6f4448')),('stone',('6c6478','7a7084','5e5a70','857a88')),('clay',('b0714a','a0653f','bd8258','8f5a3e')),('clay',('7f4f5c','8c5a64','6f4756','985f60'))]
THATCH=('c8a662','b8985c','d2b06a')
def gable(q,kind,L,W,y0,y1,look=0,seed=0,over=.45,flare=.35,sag=.10,hip=0.,moss=.35,z=0.,x=0.):
    # a roof along X. kind 0: tiles, 1: thatch. hip: how far its ends lean back at the top
    q=q.sub((x,0,z)); h=y1-y0; half=W/2+over; full=L/2+over; vh=min(.55,hip/max(h,.1)) if hip else 0; g=dice(seed)
    drop=lambda t:h*(np.abs(t)**(1+flare)*.30+np.abs(t)*.70)*(half/(W/2))**.9
    def end(t): return full-hip*np.clip(1-t/vh,0,1) if hip else full+0*t
    def ys(a,t): return y1-drop(t)-sag*np.cos(np.clip(a/full,-1,1)*math.pi/2)*(1-.5*t)
    thick=.13 if kind==0 else .34; La=2*full; slope=math.hypot(half,h); m='field_wheat' if kind else TILES[look][0]
    for s in(-1,1):
        f=lambda a,t,s=s:np.stack([a/full*end(t),ys(a/full*end(t),t),s*half*t],-1)
        under=lambda a,t,s=s:f(a,t)-np.array([0,thick*1.3,0]); g0=lambda u,v:under(np.array((u-.5)*La),np.array(v)); q('wood',sheet(6,5,g0,(0,-1,0),True),tint=hue('wood','4c382e'))
        if kind==0:
            p=shingles(f,La,max(4,round(slope/.40)),(0,1,s*.5),.36,seed+s); q(m,p,tint=dress(p,m,TILES[look][1],seed,moss)); rake='5a4234'
            q('wood',rope([f(np.array(a),np.array(1.))-np.array([0,.12,s*.05]) for a in np.linspace(-full,full,9)],.085),tint=hue('wood',rake))
        else:
            nu,nv=int(La/.17),int(slope/.22); A,Tt=np.meshgrid(np.linspace(-full,full,nu+1),np.linspace(0,1,nv+1),indexing='ij'); P,N=lay_of(f,A,Tt*.999,(0,1,s*.5)); w=(noise3(np.stack([A*2.2,Tt*2,0*A+seed],-1).reshape(-1,3),3).reshape(A.shape)-.5)*.10+(noise3(np.stack([A*7,Tt*1.5,0*A+seed],-1).reshape(-1,3),4).reshape(A.shape)-.5)*.07
            P=P+N*(.12+w)[...,None]; I=np.arange(A.size).reshape(A.shape); F=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); F=np.concatenate([F[:,[0,1,2]],F[:,[0,2,3]]]); vv=P.reshape(-1,3); nn=normals(vv,F); nn*=np.where((nn*N.reshape(-1,3)).sum(1,keepdims=True)<0,-1,1)
            def straw(p,dark=1.):
                c=mix(np.tile(hue('field_wheat',THATCH[look%3]),(len(p),1)),np.tile(hue('field_wheat','7c6b52'),(len(p),1)),sm(.35,.75,noise3(p*V(.7,.7,.7)+seed,5))); c=c*(.70+.62*noise3(p*V(8.5,1.1,1.1)+seed,3))[:,None]*dark; return mix(c,np.tile(hue('field_wheat','5f6b3a'),(len(p),1)),.55*sm(.56,.74,noise3(p*.6+seed*2.1,6)))
            q(m,facing(vv,nn,F,'skin'),tint=straw); q(m,rope([f(np.array(a),np.array(1.))-np.array([0,.06,s*.10]) for a in np.linspace(-full,full,24)],lambda t:.20+.02*math.sin(t*47)),tint=lambda p:straw(p,.82))
            # a cap over the ridge with a scalloped hem, pinned down
            re_=end(np.array(0.)); cap=lambda a,t:np.stack([a,ys(a,t*(.24+.05*np.abs(np.sin(a*2.4)))),s*half*t*(.24+.05*np.abs(np.sin(a*2.4)))],-1); A,Tt=np.meshgrid(np.linspace(-re_-.03,re_+.03,int(re_*10)),np.linspace(0,1,5),indexing='ij'); P,N=lay_of(cap,A,Tt,(0,1,s*.5)); P=P+N*(.24-.07*Tt[...,None]**4); I=np.arange(A.size).reshape(A.shape); F=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); F=np.concatenate([F[:,[0,1,2]],F[:,[0,2,3]]]); q(m,facing(P.reshape(-1,3),N.reshape(-1,3),F,'skin'),tint=lambda p:straw(p,1.12))
            for t in(.10,.19): q('wood',rope([cap(np.array(a),np.array(t/.26))+np.array([0,.25,s*.10]) for a in np.linspace(-re_,re_,14)],.028),tint=hue('wood','6b533c'))
        for e in(-1,1):
            # boards or thick straw along the gables
            pts=[f(np.array(e*full*1.),np.array(t))-np.array([0,thick*.4,0]) for t in np.linspace(vh,1,7)]
            q('wood' if kind==0 else m,rope(pts,.10 if kind==0 else .21),tint=hue('wood','6a4c38') if kind==0 else (lambda p:straw(p,.85)))
    if hip:
        for e in(-1,1):
            f=lambda a,t,e=e:np.stack([e*(full-hip*(1-t)),ys(e*(full-hip*(1-t)),t*vh),a/full*half*vh*np.maximum(t,.02)],-1)
            if kind==0: p=shingles(f,La,max(2,round(math.hypot(hip,drop(vh))/.40)),(e*.7,1,0),La/max(3,round(2*half*vh/.5)),seed+7); q(m,p,tint=dress(p,m,TILES[look][1],seed,moss))
            else: q(m,sheet(14,6,lambda u,v,f=f,e=e:f(np.array((u-.5)*La),np.array(v))+np.array([e*.14,.14,0]),(e*.7,1,0)),tint=straw); q(m,rope([f(np.array(a),np.array(1.)) for a in np.linspace(-full,full,10)],.19),tint=lambda p:straw(p,.85))
            for s in(-1,1): q(m,rope([f(np.array(s*full),np.array(t))+np.array([0,.05,0]) for t in np.linspace(0,1,6)],.085 if kind==0 else .20),tint=hue(m,TILES[look][1][1]) if kind==0 else (lambda p:straw(p,.95)))
    if kind==0:
        re_=float(end(np.array(0.))); n=max(3,int(2*re_/.42)); pts=np.linspace(-re_,re_,n+1)
        for i in range(n): a=(pts[i]+pts[i+1])/2; q(m,sheet(2,6,lambda u,v,a=a:V((u-.5)*(2*re_/n+.05),(.135+.03*u)*math.sin(v*math.pi)-.02,(.17+.03*u)*math.cos(v*math.pi)),(0,1,0)),(a,float(ys(np.array(a),np.array(0.))),0),tint=hue(m,TILES[look][1][i%4],.80+.3*rnd(i+seed)))
    return lambda a,t:float(ys(np.array(float(a)),np.array(float(t))))
def leanto(q,L,D_,y0,y1,look=0,seed=0,over=.25):
    # one slope only: high at z = 0, low at z = D
    f=lambda a,t:np.stack([a,y1-(y1-y0)*t*(1+over/D_)-.05*np.cos(a/L*math.pi)*(1-t*.5),(D_+over)*t],-1); La=L+2*over; m=TILES[look][0]; p=shingles(f,La,max(3,round(math.hypot(D_,y1-y0)/.40)),(0,1,.5),.36,seed); q(m,p,tint=dress(p,m,TILES[look][1],seed,.3)); q('wood',sheet(4,3,lambda u,v:f(np.array((u-.5)*La),np.array(v))-np.array([0,.12,0]),(0,-1,0)),tint=hue('wood','4c382e'))
    for e in(-1,1): q('wood',rope([f(np.array(e*La/2),np.array(t))-np.array([0,.05,0]) for t in(0,.5,1)],.08),tint=hue('wood','6a4c38'))
# ---- walls and what is in them
PLASTER=('efdcb2','e6c998','e2d3ba','e9b996','ebe0c2'); BEAM=('6d4a36','5b4030','7a5a44','664535','6f5646'); PAINT=('5f7a6c','8b4a3f','56688a','a07c3c','7a5a78')
def beam(q,size,pos,r=(0,0,0),h='6d4a36',seed=0): q('wood',stone(size,seed%97,2,.34,.35),pos,r,tint=hue('wood',h,.88+.24*rnd(seed+size[0])))
def plaster(q,size,pos,h,seed=0): sy=size[1]; q('cream',block(size,1.),pos,tint=lambda p:hue('cream',h)*(.86+.24*noise3(p*1.1+seed,1)-.16*sm(-sy*.22,-sy*.5,p[:,1])*noise3(p*2.7,2))[:,None])
def glass(q,size,pos,who,r=(0,0,0)): p=slab(size); p.extra=np.clip(who,0,1)*.85; q('village_window',p,pos,r)
def window(q,x,y,w,h,who=.5,shut=None,flowers=0,frame='7a5a44',seed=0):
    # on the wall z = 0 of q; its middle at x, y
    glass(q,(w,h,.05),(x,y,.0),who)
    for s in(-1,1): beam(q,(.11,h+.18,.15),(x+s*(w/2+.03),y,.05),h=frame,seed=seed)
    beam(q,(w+.40,.13,.24),(x,y-h/2-.05,.09),h=frame,seed=seed+1); beam(q,(w+.30,.13,.18),(x,y+h/2+.05,.06),h=frame,seed=seed+2)
    q('wood_light',slab((.055,h,.08)),(x,y,.04)); [q('wood_light',slab((w,.04,.07)),(x,y+h*t,.04)) for t in((-.17,.17) if h>.85 else (0,))]
    if shut:
        for s in(-1,1):
            for i in range(3): q('wood',slab((w*.165,h+.06,.05)),(x+s*(w/2+.15+w*.27+(i-1)*w*.17),y,.05),(0,0,0),tint=hue('wood',shut,.86+.2*rnd(seed+i*3+s)))
            [q('wood',slab((w*.50,.08,.04)),(x+s*(w/2+.15+w*.27),y+t*h*.32,.09),tint=hue('wood',shut,.72)) for t in(-1,1)]
    if flowers:
        g=dice(seed); q('wood',stone((w+.35,.20,.24),seed,2,.3,.3),(x,y-h/2-.18,.26),tint=hue('wood','7a5640')); n=int((w+.3)/.13); c=('red_cap','amber','lavender','cream')
        for i in range(n): X=x-(w+.2)/2+(w+.2)*(i+.5)/n; q('field_green',ball(.11,(1,.8,1),6,4),(X,y-h/2-.05+g.uniform(0,.05),.27+g.uniform(-.05,.08)),tint=g.uniform(.8,1.2)); q(c[(flowers+i%2)%4],ball(.075,seg=6,rings=4),(X+g.uniform(-.04,.04),y-h/2+.06+g.uniform(0,.07),.31+g.uniform(-.06,.08)))
def door(q,x,y,w=1.15,h=2.2,color='5f7a6c',frame='6d4a36',seed=0,lamp=True,step=True):
    arch=[(-w/2,0),(w/2,0)]+[(w/2*math.cos(a),h-w*.32+w*.32*math.sin(a)) for a in np.linspace(0,math.pi,11)]
    q('wood',plate(arch,.05,.01),(x,y,.01),tint=hue('wood',color,.55))
    for i in range(5): X=-w/2+w*(i+.5)/5; H=h-w*.32+w*.32*math.sqrt(max(0,1-(X/(w/2))**2)); q('wood',slab((w/5*.93,H-.05,.09)),(x+X,y+H/2,.05),tint=hue('wood',color,.85+.25*rnd(i+seed)))
    for t in(.42,1.62): q('iron',slab((w*.72,.08,.04)),(x-w*.12,y+t,.11))
    q('brass',ball(.055,seg=8,rings=5),(x+w*.33,y+1.05,.14))
    for s in(-1,1): beam(q,(.20,h-.30,.24),(x+s*(w/2+.09),y+(h-.30)/2,.07),h=frame,seed=seed+s)
    q('wood',rope([(x+math.cos(a)*(w/2+.09),y+h-w*.32+.0+math.sin(a)*(w*.32+.10),.08) for a in np.linspace(0,math.pi,9)],.125),tint=hue('wood',frame))
    if step: q('stone_light',stone((w+.75,.26,.95),seed+3,4,.4),(x,y-.24,.55)); q('stone',stone((w+1.1,.24,.7),seed+5,4,.4),(x,y-.44,.95))
    if lamp: lantern(q,(x+w/2+.45,y+h-.10,.30),.13,True)
def lantern(q,p,r=.14,arm=False):
    x,y,z=p; g=ball(r*.78,(1,1.25,1),8,6); g.extra=.85; q('village_window',g,p); q('iron',lathe([(r*1.15,r*1.0),(r*.7,r*1.35),(.02,r*2.0)],0,8),p); q('iron',lathe([(0,-r*1.35),(r*.8,-r*1.25),(r*.85,-r*.95),(0,-r*.9)],0,8),p)
    for i in range(4): a=(i+.5)*math.pi/2; q('iron',rope([(x+math.sin(a)*r*.85,y-r,z+math.cos(a)*r*.85),(x+math.sin(a)*r*.95,y+r,z+math.cos(a)*r*.95)],.018))
    if arm: q('iron',rope([(x,y+.02,0),(x,y+.40,.12),(x,y+.42,z),(x,y+r*1.8,z)],.03))
def lamppost(q,x,y,z,seed=0): q('stone',stone((.55,.35,.55),seed,3,.4),(x,y+.08,z)); q('iron',lathe([(.10,0),(.065,.5),(.05,2.5),(.09,2.55),(.09,2.66),(.0,2.7)],0,8),(x,y+.1,z)); lantern(q,(x,y+3.02,z),.20)
def facade(q,L,y0,y1,holes,look,seed=0,braces=True,mid=True):
    # beams over a plaster wall on z = 0. holes: (middle, half width) that posts and braces keep clear of
    h=BEAM[look]; n=max(2,round(L/1.45)); H=y1-y0; beam(q,(L+.20,.24,.20),(0,y0+.10,.04),h=h,seed=seed); beam(q,(L+.24,.24,.22),(0,y1-.08,.05),h=h,seed=seed+1); X=[-L/2+.08]+[-L/2+L*i/n for i in range(1,n)]+[L/2-.08]; keep=[]
    for i,x in enumerate(X):
        for a,b in holes:
            if abs(x-a)<b+.14: x=a+(b+.17)*(1 if x>=a else -1)
        if abs(x)<=L/2: keep.append(x); beam(q,(.20,H-.1,.17),(x,(y0+y1)/2,.035),(0,0,2*(rnd(seed+i)-.5)),h,seed+i)
    keep=sorted(keep)
    for i,(a,b) in enumerate(zip(keep[:-1],keep[1:])):
        w=b-a-.2; c=(a+b)/2
        if w<.35 or any(abs(c-o[0])<o[1]+w/2-.1 for o in holes): continue
        if mid: beam(q,(w+.06,.17,.14),(c,y0+H*(.46+.05*rnd(i)),.03),h=h,seed=seed+i*3)
        if braces and (i+seed)%2==0:
            s=1 if c<0 else -1; lo,hi=y0+.2,y0+H*.44; q('wood',rope([(c-s*w/2,lo,.04),(c-s*w*.05,lo+(hi-lo)*.55,.05),(c+s*w/2,hi,.04)],.075,5),tint=hue('wood',h)); lo,hi=y0+H*.52,y1-.2; q('wood',rope([(c+s*w/2,lo,.04),(c+s*w*.05,lo+(hi-lo)*.55,.05),(c-s*w/2,hi,.04)],.075,5),tint=hue('wood',h))
def gablewall(q,W,h,look,seed,who,color=None):
    # the triangle under a roof, on z = 0 of q, with a small window
    q('cream',plate([(-W/2,0),(W/2,0),(0,h)],.12,.02),(0,0,-.10),tint=lambda p:hue('cream',color or PLASTER[look])*(.86+.24*noise3(p*1.3+seed,1))[:,None]); b=BEAM[look]
    beam(q,(W*.50,.18,.15),(0,h*.48,.03),h=b,seed=seed)
    for s in(-1,1): beam(q,(.17,h*.46,.14),(s*W*.22,h*.24,.03),h=b,seed=seed+s)
    beam(q,(.16,h*.40,.14),(0,h*.70,.03),h=b,seed=seed+4); window(q,0,h*.25,.62,.62,who,frame=b,seed=seed)
def chimney(q,x,y0,H,z,w=.82,seed=0,pots=1):
    n=max(2,int((H-y0)/.34))
    for i in range(n):
        y=H-.18-(H-y0)/n*i; s=.05*(i%2)
        q('stone',stone((w+s,(H-y0)/n+.02,w*.94+.05-s),seed*7+i,3,.42,.9),(x,y,z),(0,3*(rnd(i+seed)-.5),0),tint=hue('stone',STONES[(i*3+seed)%5],.84+.2*rnd(i*2+seed)))
    q('stone_light',stone((w+.24,.18,w+.20),seed+3,3,.5,.6),(x,H+.02,z)); q('clay',lathe([(.20,0),(.24,.02),(.20,.30),(.23,.36),(.17,.36),(.15,.05)],0,14),(x,H+.08,z))
def plinth(q,w,d,seed,y=.5):
    q('stone_dark',slab((w-.05,2.6,d-.05)),(0,y-1.31,0)); 
    for a,L,o in((0,w+.16,d/2+.04),(180,w+.16,d/2+.04),(90,d+.16,w/2+.04),(270,d+.16,w/2+.04)): stonewall(q.sub(rot(0,a,0)@V(0,y-1.3,o),a),L,1.3,.72,.42,seed+a)
def house(T,pos,yaw,w,d,floors=1,roofed=0,look=0,seed=0,who=None,hip=None,sign=None):
    # an ordinary home. Its chimney stands where plan.chimney_of says, its door where door_of says
    q=At(T,pos,yaw); who=rnd(seed*3.7+.4)*.8 if who is None else who; g=dice(seed+500); eave,top=ridge_of(w,d,floors); wc=PLASTER[look]; pc=PAINT[(look*2+seed)%5]; y=.5; y1=y+2.65; stony=floors>1 and seed%2==0; plinth(q,w,d,seed)
    dx=-w*.2; wins=[w*.10,w*.34]; hole=[(dx,.72)]+[(x,.55) for x in wins]
    if stony:
        q('stone_dark',slab((w-.12,2.65,d-.12)),(0,y+1.32,0))
        for a,L,o in((0,w,d/2-.03),(180,w,d/2-.03),(90,d,w/2-.03),(270,d,w/2-.03)): stonewall(q.sub(rot(0,a,0)@V(0,y,o),a),L,2.65,.66,.38,seed+a+1,[(dx-.75,dx+.75,-.1,2.35)]+[(x-.6,x+.6,1.0,2.2) for x in wins] if a==0 else [(-.55,.55,1.0,2.2)],PALE,.12)
    else:
        plaster(q,(w-.04,2.65,d-.04),(0,y+1.325,0),wc,seed); facade(q.sub((0,0,d/2)),w,y,y1,hole,look,seed)
        for a,o in((90,w/2),(270,w/2)): facade(q.sub(rot(0,a,0)@V(0,0,o),a),d,y,y1,[(0,.55)],look,seed+a)
        facade(q.sub((0,0,-d/2),180),w,y,y1,[(-w*.2,.55),(w*.22,.55)],look,seed+9)
    F=q.sub((0,0,d/2+.03)); door(F,dx,y,color=pc,seed=seed,frame=BEAM[look]); [window(F,x,y+1.58,.84,1.0,who,PAINT[(look*2+seed+2)%5],1+(seed+i)%3 if (seed+i)%4 else 0,BEAM[look],seed+i*7) for i,x in enumerate(wins)]
    for a,o in((90,w/2+.03),(270,w/2+.03)): window(q.sub(rot(0,a,0)@V(0,0,o),a),0,y+1.58,.80,.95,who+.06,PAINT[(look*2+seed+2)%5],0,BEAM[look],seed+a)
    B=q.sub((0,0,-d/2-.03),180); [window(B,x,y+1.58,.8,.95,who-.06,None,0,BEAM[look],seed) for x in(-w*.2,w*.22)]
    W,D2=w,d
    if floors>1:
        # the upper floor leans out over the lower one, on the ends of its beams
        W,D2=w+.30,d+.60; plaster(q,(W-.04,eave-y1,D2-.04),(0,(eave+y1)/2,0),wc,seed+1); n=int(w/.85)
        for s in(-1,1):
            for i in range(n): beam(q,(.17,.20,.55),(-w/2+w*(i+.5)/n,y1-.09,s*(d/2+.10)),h=BEAM[look],seed=i)
        facade(q.sub((0,0,D2/2)),W,y1,eave,[(x,.55) for x in(-w*.30,0.,w*.30)],look,seed+2); [window(q.sub((0,0,D2/2+.03)),x,y1+1.25,.78,.95,who+.10*(i-1),PAINT[(look*2+seed+2)%5] if i!=1 else None,1+(seed+i)%3 if i!=1 else 0,BEAM[look],seed+i) for i,x in enumerate((-w*.30,0.,w*.30))]
        for a,o in((90,W/2),(270,W/2)): facade(q.sub(rot(0,a,0)@V(0,0,o),a),D2,y1,eave,[(0,.5)],look,seed+a+3); window(q.sub(rot(0,a,0)@V(0,0,o+.03),a),0,y1+1.25,.74,.9,who-.08,None,0,BEAM[look],seed+a)
        facade(q.sub((0,0,-D2/2),180),W,y1,eave,[(0,.5)],look,seed+5); window(q.sub((0,0,-D2/2-.03),180),0,y1+1.25,.74,.9,who,None,0,BEAM[look],seed)
    hip=(.0 if seed%3 else 1.3)+(1.0 if roofed else 0) if hip is None else hip
    ys=gable(q,roofed,W,D2,eave,top+.10,look,seed,.50,.35,.10+.06*rnd(seed),hip)
    for a,o in((90,W/2-.02),(270,W/2-.02)): gablewall(q.sub(rot(0,a,0)@V(0,eave-.05,o),a),D2,(top-eave)*.93,look,seed+a,who+.15)
    # a gable or a dormer in the front of the roof
    if seed%3==1 or (floors>1 and seed%3==0): dormer(q,-w*.02 if floors>1 else w*.22,eave,top,D2,look,roofed,seed,who+.2,1.9 if roofed==0 else 1.7)
    cx,H,cz=chimney_of(w,d,floors); chimney(q,cx,eave+.3,H,cz,.82,seed); green(q,w,d,eave,seed)
    return q
def green(q,w,d,eave,seed):
    # shrubs with flowers at the foot of the walls, ivy or roses climbing up a few of them
    g=dice(seed+77); L=[]; F=[]
    def bush(x,z,r):
        for _ in range(4): a=g.uniform(0,6.3); L.append((x+.45*r*math.sin(a),.10+.30*r*g.uniform(.4,1.4),z+.45*r*math.cos(a),a,r*g.uniform(.6,.85),r*g.uniform(.6,.85)))
        for _ in range(9): a=g.uniform(0,6.3); F.append((x+.85*r*math.sin(a),.18+r*g.uniform(.4,1.05),z+.85*r*math.cos(a),a,1,1))
    for x in(w*.06,w*.22,w*.40,-w*.44): g.uniform()<.7 and bush(x,d/2+.50,g.uniform(.42,.62))
    for s in(-1,1): [g.uniform()<.45 and bush(s*(w/2+.50),z,g.uniform(.45,.75)) for z in(-d*.3,d*.3)]
    if seed%4==2:
        s=1 if seed%8<4 else -1
        for _ in range(110): t=g.uniform(0,1); y=.3+t*(eave-.5); z=d*.34+g.normal(0,.22+.30*(1-t)*t*2)-t*.6; abs(z)<d/2 and (abs(z)>.75 or y>2.9) and L.append((s*(w/2+.12),y,z,g.uniform(0,6.3),.34,g.uniform(.28,.42)))
        F.extend((s*(w/2+.36),a[1]+.05,a[2]+g.uniform(-.2,.2),0,.9,.9) for a in L[::5] if abs(a[0])==w/2+.12)
    if L: p=many(leafy_(1.,seed,8,5),L); t=g.uniform(.72,1.18,len(L)); q('field_green',p,tint=np.outer(t[p.who]*(.52+.60*sm(-.6,.8,p.own[:,1])),hue('field_green',('6f8f48','64874e','7d964a')[seed%3])))
    if F: m=('red_cap','lavender','cream','amber')[seed%4]; q(m,many(ball(.085,seg=6,rings=4),F),tint=hue(m,('c9505a','9a78b8','f0e4cc','e0a848')[seed%4]))
def dormer(q,x,eave,top,d,look,roofed,seed,who,g=1.9):
    z=d/2-.75; y=eave+.35; plaster(q,(g,1.5,1.6),(x,y+.35,z-.8),PLASTER[look],seed); e=q.sub((x,0,z+.02)); window(e,0,y+.42,.78,.86,who,None,1+seed%3,BEAM[look],seed); [beam(e,(.17,1.4,.16),(s*(g/2-.05),y+.35,.02),h=BEAM[look],seed=seed+s) for s in(-1,1)]; beam(e,(g+.1,.18,.17),(0,y+1.06,.03),h=BEAM[look],seed=seed)
    q('cream',plate([(-g/2,0),(g/2,0),(0,.95)],.12,.02),(x,y+1.08,z-.08),tint=hue('cream',PLASTER[look],.95)); r=q.sub((x,0,z-.95),90); gable(r,roofed,2.1,g,y+1.02,y+1.02+g*.56,look,seed+11,.28,.3,.03,0,.3)
# ---- what stands around
def barrel(q,x,y,z,k=1.,seed=0):
    q('wood',lathe([(0,0),(.30,0),(.37,.22),(.40,.45),(.37,.68),(.30,.90),(.26,.90),(.25,.84),(0,.84)],0,12),(x,y,z),(0,seed*40,0),k,tint=lambda p:hue('wood','86613f')*(.80+.35*noise3(p*V(5,.4,5)+seed,2))[:,None]); [q('iron',hoop(r*1.005,.022,14,1.4,5),(x,y+h*k,z),k=k) for r,h in((.355,.18),(.355,.72))]
def crate(q,x,y,z,s,seed=0,fill=None):
    # an open box of slats, maybe with fruit
    w,h,d=s; c=hue('wood','a5825a')
    for a,L,o in((0,w,d/2),(180,w,d/2),(90,d,w/2),(270,d,w/2)):
        e=q.sub(V(x,y,z)+rot(0,a,0)@V(0,0,o),a); [e('wood',slab((L,h*.42,.04)),(0,h*(.25+.5*j),0),tint=c*(.85+.3*rnd(seed+j+a))) for j in(0,1)]
    q('wood',slab((w,.04,d)),(x,y+.05,z),tint=c*.7)
    if fill:
        m,hx,r=fill; g=dice(seed); n=int(w*d/(r*r*3.1)); u=ball(1.,(1,.92,1),7,5); P=[(x+g.uniform(-.5,.5)*(w-r*1.6),y+h*.82+g.uniform(0,r*.7),z+g.uniform(-.5,.5)*(d-r*1.6),g.uniform(0,6),r*g.uniform(.85,1.1),r) for _ in range(n)]; p=many(u,P); t=g.uniform(.8,1.2,n); q(m,p,tint=np.outer(t[p.who],hue(m,hx)))
def bench(q,x,z,yaw=0,L=1.7,y=0.,back=False):
    e=q.sub((x,y,z),yaw); beam(e,(L,.10,.42),(0,.50,0),h='8c6a4a',seed=int(L*9)); [beam(e,(.12,.48,.36),(s*L*.38,.24,0),h='7a5a40',seed=int(s+4)) for s in(-1,1)]
    if back: beam(e,(L,.16,.07),(0,.95,-.24),(-8,0,0),h='8c6a4a',seed=3); [beam(e,(.09,.7,.07),(s*L*.4,.75,-.21),(-8,0,0),h='7a5a40',seed=int(s+7)) for s in(-1,1)]
def table(q,x,z,yaw=0,L=1.9,y=0.): e=q.sub((x,y,z),yaw); [beam(e,(L,.09,.27),(0,.82,(i-1)*.28),h='94704e',seed=i+3) for i in range(3)]; [beam(e,(.10,.80,.60),(s*L*.36,.40,0),h='7a5a40',seed=int(s+9)) for s in(-1,1)]; bench(q,*spot((x,z),yaw,0,.85),yaw,L,y); bench(q,*spot((x,z),yaw,0,-.85),yaw,L,y)
def logs(q,x,z,yaw=0,L=2.4,rows=4,y=0.,seed=0):
    e=q.sub((x,y,z),yaw); g=dice(seed)
    for j in range(rows):
        for i in range(int(L/.26)-j%2): X=-L/2+.16+i*.26+(j%2)*.13; e('wood',spun([(0,-.45),(.12,-.45),(.13,-.41),(.13,.41),(.12,.45),(0,.45)],8),(X,.13+j*.225,0),(90,0,0),tint=hue('wood',('8a6846','a07c54','74563e')[int(g.integers(3))],g.uniform(.85,1.15)))
    for s in(-1,1): beam(e,(.10,rows*.25+.15,.8),(s*(L/2+.06),rows*.12,0),h='6a4c38',seed=int(s+5))
def paling(T,P,seed=0,h=.85,m='wood',color='a08a6c',gate=None,ground=None):
    # a garden fence of short pales. P: x, z
    g=dice(seed); u=spun([(.050,0),(.045,.86),(0,1.0)],5); L=[]; ground=ground or (lambda x,z:0.)
    for (ax,az),(bx,bz) in zip(P[:-1],P[1:]):
        n=max(2,int(math.hypot(bx-ax,bz-az)/.27)); t=(np.arange(n)+.5)/n; L+=[(ax+(bx-ax)*s,ground(ax+(bx-ax)*s,az+(bz-az)*s)-.05,az+(bz-az)*s,g.uniform(0,6),1.,h*g.uniform(.88,1.12)) for s in t]
        for y in(.28,.62): T.put(m,rope([(ax+(bx-ax)*s,ground(ax+(bx-ax)*s,az+(bz-az)*s)+y*h/.85,az+(bz-az)*s) for s in np.linspace(0,1,max(3,n//5))],.032),tint=hue(m,color,.85))
    p=many(u,L); t=g.uniform(.78,1.15,len(L)); T.put(m,p,tint=np.outer(t[p.who],hue(m,color)))
def leafy_(r=1.,seed=0,seg=8,rings=5): return ball(r,(1,.85,1),seg,rings,lambda v:v*(1+.16*np.sin(np.arctan2(v[:,0],v[:,2])*5+seed))[:,None])
def beds(q,x,z,yaw,w,d,seed=0,y=0.):
    # a kitchen garden: beds with rows of this and that
    e=q.sub((x,y,z),yaw); g=dice(seed); n=max(2,int(d/1.15))
    for i in range(n):
        Z=-d/2+d*(i+.5)/n; e('field_soil',stone((w,.34,.80),seed+i,3,.45,.7),(0,.06,Z),tint=hue('field_soil','5a4334')); k=(i+seed)%5; X=np.arange(-w/2+.3,w/2-.2,.42 if k!=2 else .6); c=len(X)
        if k==0: p=many(leafy_(.21),[(a,.30,Z,g.uniform(0,6),g.uniform(.8,1.2),1) for a in X]); e('field_green',p,tint=np.outer(g.uniform(.8,1.2,c)[p.who]*(.65+.5*sm(-.1,.2,p.own[:,1])),hue('field_green','86a066')))
        elif k==1: p=many(spun([(0,0),(.05,0),(.17,.35),(.10,.55),(0,.62)],6),[(a,.2,Z,0,1,g.uniform(.8,1.2)) for a in X]); e('field_green',p,tint=g.uniform(.8,1.05)); f=many(ball(.085,seg=6,rings=4),[(a+g.uniform(-.1,.1),.2+g.uniform(.42,.66),Z+g.uniform(-.1,.1),0,1,1) for a in np.repeat(X,2)]); e(('red_cap','lavender','amber')[seed%3],f)
        elif k==2:
            for a in X: [e('wood',rope([(a+.20*math.sin(j*2.09),.15,Z+.20*math.cos(j*2.09)),(a,1.55,Z)],.022)) for j in range(3)]
            p=many(leafy_(.20,2),[(a+g.uniform(-.09,.09),.35+.32*j,Z+g.uniform(-.09,.09),g.uniform(0,6),1.15-.22*j,1.1) for a in X for j in range(4)]); e('field_green',p,tint=hue('field_green','6f9150'))
        elif k==3: p=many(ball(.20,(1,.78,1),8,5),[(a+g.uniform(-.1,.1),.33,Z+g.uniform(-.15,.15),0,g.uniform(.7,1.4),g.uniform(.8,1.2)) for a in X[::2]]); e('clay',p,tint=hue('clay','c47a34')); p=many(leafy_(.17,1),[(a+.2,.27,Z,1,1,.6) for a in X]); e('field_green',p,tint=.8)
        else: p=many(spun([(0,0),(.03,0),(.15,.22),(.02,.42),(0,.42)],5),[(a,.2,Z+g.uniform(-.15,.15),0,1,g.uniform(.7,1.2)) for a in np.repeat(X,2)]); e('field_green',p,tint=hue('field_green','93ad5c'))
def garden(T,q0,o,yaw,x,z,w,d,seed,ground):
    # fenced, beside a house at o with this yaw; x, z its middle as the house sees it
    c=spot(o,yaw,x,z); q=At(T,(c[0],ground(*c),c[1]),yaw); beds(q,-w*.0,0,0,w-1.2,d-1.2,seed); P=[spot(c,yaw,a,b) for a,b in((.6,d/2),(w/2,d/2),(w/2,-d/2),(-w/2,-d/2),(-w/2,d/2),(-.5,d/2))]; paling(T,P,seed,.85,color=('b0a083','8f7a5e','a3947e')[seed%3],ground=ground)
CLOTH=('d9cfba','b86a5a','6f86a8','d2b06a','8f9c78','c9a0a8')
def washing(T,a,b,seed,ground):
    # a line between two posts with sheets, shirts and stockings
    g=dice(seed); A=V(a[0],ground(*a),a[1]); B=V(b[0],ground(*b),b[1]); L=np.linalg.norm(B-A); d=(B-A)/L; n=unit(np.cross(d,V(0,1,0))); at=lambda t:A+(B-A)*t+V(0,2.15-.28*math.sin(t*math.pi),0)
    for p in(A,B): T.put('wood',rope([p-V(0,.2,0),p+V(0,2.3,0)],.06),tint=hue('wood','8a6a4c'))
    T.put('rope',rope([at(t) for t in np.linspace(0,1,14)],.014)); s=.45
    while s<L-.7:
        w,h=(1.25,1.15) if g.uniform()<.4 else (.62,.75) if g.uniform()<.7 else (.22,.6); w=min(w,L-s-.3); c=CLOTH[int(g.integers(6))]; ph=g.uniform(0,6)
        T.put('cream',sheet(7,6,lambda u,v,s=s,w=w,h=h,ph=ph:at((s+u*w)/L)+V(0,-h*v,0)+n*(.13*v*math.sin(u*5+ph)+.10*v*math.sin(ph)),tuple(n),True),tint=hue('cream',c)); s+=w+g.uniform(.12,.35)
def hives(q,x,z,yaw,seed=0,y=0.,n=3):
    e=q.sub((x,y,z),yaw); beam(e,(n*.85,.10,.55),(0,.48,0),h='8c6a4a',seed=1); [beam(e,(.12,.46,.4),(s*n*.33,.23,0),h='7a5a40',seed=2) for s in(-1,1)]
    for i in range(n): X=(i-(n-1)/2)*.8; e('field_wheat',lathe([(.27,0),(.30,.12),(.29,.27),(.24,.42),(.14,.54),(0,.58)],22,14,lambda v,g:v*np.stack([1+.05*np.abs(np.sin(v[:,1]*42)),np.ones(len(v)),1+.05*np.abs(np.sin(v[:,1]*42))],1)),(X,.53,0),tint=hue('field_wheat','c09a56')); e('wood_dark',ball(.05,(1,.7,.5),6,4),(X,.62,.29))
def wheel(q,p,r=.55,spokes=8,yaw=0):
    e=q.sub(p,yaw); e('wood',hoop(r,.06,18,1.,6),(0,0,0),(0,0,90),tint=hue('wood','70513a')); e('iron',hoop(r+.055,.02,18,2.2,5),(0,0,0),(0,0,90)); e('wood',lathe([(0,-.13),(.09,-.13),(.11,0),(.09,.13),(0,.13)],0,8),(0,0,0),(0,0,90)); [e('wood',rope([(0,0,0),(0,r*math.sin(a),r*math.cos(a))],.032),tint=hue('wood','8a6846')) for a in np.arange(spokes)/spokes*TAU]
def cart(q,x,z,yaw,load='hay',y=0.,seed=0):
    # two wheels, shafts resting on the ground
    e=q.sub((x,y,z),yaw); t=e.sub((0,.78,0),r=(13,0,0))
    for i in range(5): beam(t,(.27,.08,2.5),((i-2)*.28,0,0),h='94704e',seed=i+seed)
    for s in(-1,1): [beam(t,(.06,.20,2.5),(s*.74,.17+.24*j,0),(0,0,-s*6),h='86633f',seed=j+seed) for j in(0,1)]; [beam(t,(.09,.62,.09),(s*.78,.22,c),h='6a4c38',seed=2) for c in(-1.1,0,1.1)]; t('wood',rope([(s*.60,-.06,1.1),(s*.55,-.10,2.9)],.055),tint=hue('wood','7a5a40')); wheel(e,(s*.92,.62,-.05),.56)
    if load=='hay':
        g=dice(seed); t('field_wheat',ball(1.,(.80,.62,1.28),14,8,lambda v:v*(1+.08*np.sin(v[:,:1]*9)*np.cos(v[:,2:]*7))),(0,.42,0),tint=lambda p:hue('field_wheat','c6a65a')*(.72+.5*noise3(p*V(4,9,4),seed))[:,None])
    elif load: [barrel(t,(-.38,.38)[i%2],.05,(-.75,0,.7)[i//2],.85,i) for i in range(5)] if load=='barrels' else [t('cream',ball(.34,(1,.62,1.35),10,6),((-.35,.35)[i%2],.22+.36*(i>3),(-.7,.1,.0)[min(i//2,2)]),(0,i*20,0),tint=hue('cream','c2ad86')) for i in range(6)]
def sacks(q,x,z,seed=0,n=3,y=0.):
    for i in range(n): q('cream',lathe([(0,0),(.28,.02),(.33,.25),(.26,.56),(.10,.66),(.14,.76),(0,.74)],10,10),(x+.5*i+.1*rnd(i),y,z+.25*(i%2)),(0,i*50,6*(rnd(i+seed)-.5)),tint=hue('cream',('c2ad86','b39c78','cbb794')[i%3]))
