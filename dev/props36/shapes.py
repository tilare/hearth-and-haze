# Takes shapes apart into their pieces (boxes, turned things, balls, rings, ropes, sheets) and builds
# each again smooth and rounded, at the same place and size. Used by round.py.
import math, numpy as np
TAU=math.tau
class Piece:
    # v points, n normals, f triangles, wear how exposed each point is (0..1), axis the grain, seed
    def __init__(s,v,n,f,wear=None,axis=None,kind=''):
        s.v=np.asarray(v,float); s.n=np.asarray(n,float); s.f=np.asarray(f,int).reshape(-1,3); s.wear=np.zeros(len(s.v)) if wear is None else np.asarray(wear,float); s.axis=np.array(axis if axis is not None else (1,0,0),float); s.kind=kind
def unit(a): 
    l=np.linalg.norm(a,axis=-1,keepdims=True); return a/np.where(l<1e-12,1,l)
def normals(v,f):
    a=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); n=np.zeros_like(v)
    for k in range(3): np.add.at(n,f[:,k],a)
    return unit(n)
def outward(v,f):
    # triangles seen from outside, as Godot wants them: clockwise
    c=v.mean(0); a=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); return np.einsum('ij,ij->',a,v[f].mean(1)-c)
def weld(v,eps=1e-5):
    k=np.round(v/eps).astype(np.int64); _,first,inv=np.unique(k,axis=0,return_index=True,return_inverse=True); return v[first],inv.reshape(-1)
def split(v,f):
    # pieces in the order they were added: parts that share edges belong together until they are closed
    n=len(v); par=np.arange(n)
    def find(a):
        while par[a]!=a: par[a]=par[par[a]]; a=par[a]
        return a
    for t in f:
        a,b,c=(find(int(x)) for x in t); m=min(a,b,c); par[a]=par[b]=par[c]=m
    root=np.array([find(i) for i in range(n)]); w,inv=weld(v); comps={}; order=[]
    for i,t in enumerate(f):
        r=root[t[0]]
        if r not in comps: comps[r]=[]; order.append(r)
        comps[r].append(i)
    groups=[]; live=[]
    for r in order:
        T=np.array(comps[r]); g=inv[f[T]]; mine=set(g.reshape(-1).tolist()); ed={}
        for t in g:
            for a,b in ((t[0],t[1]),(t[1],t[2]),(t[2],t[0])):
                if a!=b: k=(min(a,b),max(a,b)); ed[k]=ed.get(k,0)+1
        new=dict(T=[T],seen=mine,ed=ed); hit=[q for q in live if len(q['seen']&mine)>1]
        for q in reversed(hit):
            # faces of one box may come in any order, so everything they touch becomes one
            new['T']=q['T']+new['T']; new['seen']=new['seen']|q['seen']
            for k,x in q['ed'].items(): new['ed'][k]=new['ed'].get(k,0)+x
            live=[z for z in live if z is not q]; groups[q['at']]=None
        new['at']=min([q['at'] for q in hit],default=len(groups))
        if hit: groups[new['at']]=new
        else: groups.append(new)
        if not all(x==2 for x in new['ed'].values()): live.append(new); live=live[-40:]
    return [np.concatenate(q['T']) for q in groups if q]
def bez(a,b,c,k): return [a*(1-t)**2+2*b*t*(1-t)+c*t*t for t in np.linspace(0,1,k)]
def ring_segments(r,n,least=0):
    s=10 if r<.004 else 12 if r<.012 else 16 if r<.03 else 24 if r<.09 else 32 if r<.25 else 48 if r<.8 else 72
    return max(s,least,n if n>12 else 0)
def resample(ring,N):
    # through all the points of a ring, and round between them
    n=len(ring); F=np.fft.fft(ring,axis=0); H=np.zeros((N,3),complex); h=(n-1)//2; m=min(h,(N-1)//2)
    H[0]=F[0]
    for k in range(1,m+1): H[k]=F[k]; H[-k]=F[-k]
    if n%2==0 and n//2<=N//2: H[n//2]+=F[n//2]/2; H[-(n//2)]+=F[n//2]/2
    return np.fft.ifft(H,axis=0).real*N/n
def grid(rows,closed_rows=False,wear=None,axis=None,kind='turned'):
    # rows of the same number of points, each a closed ring; the first and the last may be a single point
    N=max(len(r) for r in rows); R=len(rows); v=np.concatenate([np.repeat(r,N,0) if len(r)==1 else r for r in rows]); f=[]
    for i in range(R if closed_rows else R-1):
        j=(i+1)%R; a=np.arange(N); b=(a+1)%N; A=i*N+a; B=i*N+b; C=j*N+a; D=j*N+b
        if len(rows[i])>1: f.append(np.stack([A,B,C],1))
        if len(rows[j])>1: f.append(np.stack([B,D,C],1))
        if len(rows[i])==1: f.append(np.stack([A,D,C],1)) if len(rows[j])>1 and False else None
    f=[x for x in f if x is not None]; f=np.concatenate(f); w,inv=weld(v,1e-7); g=inv[f]; ok=(g[:,0]!=g[:,1])&(g[:,1]!=g[:,2])&(g[:,0]!=g[:,2]); f=f[ok]; g=g[ok]
    if outward(w,g)>0: f=f[:,::-1]; g=g[:,::-1]
    n=normals(w,g[:,::-1])[inv]; we=None if wear is None else np.repeat(np.asarray(wear,float),N)
    return Piece(v,n,f,we,axis,kind)
def rows_of(W,T):
    # from a point with many neighbors, ring by ring, to the other end; None if it is not built that way
    nb=[set() for _ in range(len(W))]
    for t in T:
        for a,b in ((0,1),(1,2),(2,0)): nb[t[a]].add(int(t[b])); nb[t[b]].add(int(t[a]))
    around={}
    for t in T:
        for k in range(3): around.setdefault(int(t[k]),{})[int(t[(k+1)%3])]=int(t[(k+2)%3])
    val=np.array([len(x) for x in nb]); total=len(W); tried=0
    for pole in np.argsort(-val):
        pole=int(pole); n=int(val[pole])
        # one or two ends, and full rings between them
        if n<4 or (total-2)%n and (total-1)%n: continue
        if n==4 and np.linalg.norm(W[list(nb[pole])]-W[pole],axis=1).max()>.03: continue
        tried+=1
        if tried>50: break
        m=around[pole]; 
        if len(m)!=n: continue
        ring=[next(iter(m))]
        while len(ring)<n and m.get(ring[-1]) is not None and m[ring[-1]]!=ring[0]: ring.append(m[ring[-1]])
        if len(ring)!=n: continue
        rows=[[pole],ring]; used={pole}|set(ring); good=True
        while len(used)<len(W):
            last=rows[-1]; nxt=set().union(*[nb[a] for a in last])-used
            if not nxt: good=False; break
            if len(nxt)==1: rows.append(list(nxt)); used|=nxt; break
            if len(nxt)!=n: good=False; break
            # start next to the first, go the same way around
            c=[a for a in nb[last[0]] if a in nxt]; a=min(c,key=lambda q:np.linalg.norm(W[q]-W[last[0]])) if c else None
            if a is None: good=False; break
            path=[a]; 
            opts=[b for b in nb[a] if b in nxt]
            if len(opts)<2: good=False; break
            b=min(opts,key=lambda q:np.linalg.norm(W[q]-W[last[1]]-(W[a]-W[last[0]])))
            while b is not None and len(path)<n:
                path.append(b); o=[q for q in nb[b] if q in nxt and q not in path]; b=o[0] if o else None
            if len(path)!=n: good=False; break
            rows.append(path); used|=set(path)
        if good and len(used)==len(W): return [W[r] for r in rows]
    return None
def turned(rows,bevel=1.0,axis=None):
    n=len(rows[1]); size=max(np.linalg.norm(r-r.mean(0),axis=1).max() for r in rows if len(r)>1); N=ring_segments(size,n)
    R=[r if len(r)==1 else resample(r,N) for r in rows]; R=[np.repeat(r,N,0) if len(r)==1 else r for r in R]; k=len(R)
    # how sharply the outline bends at each ring
    ang=[0]*k
    for i in range(1,k-1):
        a=unit(R[i]-R[i-1]); b=unit(R[i+1]-R[i]); ang[i]=math.degrees(math.acos(np.clip(np.mean(np.einsum('ij,ij->i',a,b)),-1,1)))
    seg=[np.linalg.norm(R[i+1]-R[i],axis=1).mean() for i in range(k-1)]; many=k>5; out=[];wear=[]
    for i in range(k):
        sharp=ang[i]>(58 if many else 38)
        if i in(0,k-1): out.append(R[i][:1] if np.ptp(R[i],axis=0).max()<1e-9 else R[i]); wear.append(0)
        elif sharp:
            b=min(seg[i-1]*(.5 if len(rows[i-1])==1 else .42),seg[i]*(.5 if len(rows[i+1])==1 else .42),max(.0009,.16*size,)*bevel,.022*bevel)
            for q,w in zip(bez(R[i]+unit(R[i-1]-R[i])*b,R[i],R[i]+unit(R[i+1]-R[i])*b,4 if size>.012 else 3),(0,1,1,0)): out.append(q); wear.append(w)
        else: out.append(R[i]); wear.append(0)
        if i<k-1 and seg[i]>.004 and many:
            # a round outline stays round between the rings
            s0=ang[i]>58; s1=ang[i+1]>58; bend=max(0 if s0 else ang[i],0 if s1 else ang[i+1])
            if bend>9:
                p0=R[i-1] if i and not s0 else 2*R[i]-R[i+1]; p3=R[i+2] if i+2<k and not s1 else 2*R[i+1]-R[i]
                # past a pole the outline goes on to the other side
                if i==0 and not s1: p0=R[1]*0+2*R[0]-np.roll(R[1],N//2,0)*0-R[1] if False else np.roll(R[1],N//2,0)
                if i+2>=k and len(rows[-1])==1: p3=np.roll(R[k-2],N//2,0)
                m=1 if bend<26 else 2 if bend<45 else 3
                for t in np.linspace(0,1,m+2)[1:-1]:
                    q=.5*((2*R[i])+(R[i+1]-p0)*t+(2*p0-5*R[i]+4*R[i+1]-p3)*t*t+(3*R[i]-p0-3*R[i+1]+p3)*t**3)
                    if not s0 and not s1 or True: out.append(q); wear.append(0)
    c0=rows[0].mean(0); c1=rows[-1].mean(0); 
    if axis is None:
        l=np.linalg.norm(c1-c0); axis=unit(c1-c0) if l>size*.9 else unit(rows[1][0]-rows[1].mean(0))
    return grid(out,False,wear,axis)
def rod_of(rows):
    # a straight rod: both ends and radii
    if len(rows)!=4 or len(rows[0])!=1 or len(rows[3])!=1: return None
    a,b=rows[0][0],rows[3][0]; ra=np.linalg.norm(rows[1]-rows[1].mean(0),axis=1); rb=np.linalg.norm(rows[2]-rows[2].mean(0),axis=1)
    if ra.max()-ra.min()>.02*ra.max()+1e-6: return None
    return a,b,ra.mean(),rb.mean(),len(rows[1])
def tube(pts,rad,closed=False,n=5):
    # a smooth rope through points, round at both ends
    P=np.array(pts,float); r=np.array(rad,float); m=len(P); out=[];rr=[]
    if closed: Q=np.concatenate([P[-1:],P,P[:2]]); q=np.concatenate([r[-1:],r,r[:2]]); K=m
    else: Q=np.concatenate([2*P[:1]-P[1:2],P,2*P[-1:]-P[-2:-1]]); q=np.concatenate([r[:1],r,r[-1:]]); K=m-1
    for i in range(K):
        a,b,c,d=Q[i:i+4]; bend=max(math.acos(float(np.clip(np.dot(unit(b-a),unit(c-b)),-1,1))),math.acos(float(np.clip(np.dot(unit(c-b),unit(d-c)),-1,1)))); s=1 if bend<.06 else 2 if bend<.25 else 3 if bend<.6 else 4
        for t in np.arange(s)/s: out.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3)); rr.append(q[i+1]*(1-t)+q[i+2]*t)
    if not closed: out.append(P[-1]); rr.append(r[-1])
    out=np.array(out); L=len(out); N=ring_segments(max(rr),n); N=max(6,min(N,14 if max(rr)<.03 else N)); up=None; rows=[]
    if max(rr)<.0035: N=6
    for i in range(L):
        t=unit((out[(i+1)%L]-out[i-1]) if closed else out[min(i+1,L-1)]-out[max(i-1,0)])
        if up is None: up=np.array((0,1,0.)) if abs(t[1])<.9 else np.array((1,0,0.))
        x=unit(np.cross(t,up)); up=unit(np.cross(x,t)); g=np.arange(N)/N*TAU; rows.append(out[i]+(np.cos(g)[:,None]*x+np.sin(g)[:,None]*up)*rr[i])
        if i==0 and not closed: first=[out[0]-t*rr[0]*.55]; e0=[out[0]-t*rr[0]*.35+(rows[0]-out[0])*.72]
        if i==L-1 and not closed: last=[out[-1]+t*rr[-1]*.55]; e1=[out[-1]+t*rr[-1]*.35+(rows[-1]-out[-1])*.72]
    if not closed: rows=[np.array(first)]+e0+rows+e1+[np.array(last)]
    # the grain follows the whole
    return grid(rows,closed,None,unit(out[-1]-out[0]) if not closed else (1,0,0),'rope')
def box(W,bevel=1.0):
    # eight corners of a straight box: middle, three directions; None for anything else
    o=W[0]; d=W[1:]-o; l=np.linalg.norm(d,axis=1); best=None
    import itertools
    for a,b,c in itertools.combinations(range(7),3):
        A,B,C=d[a],d[b],d[c]
        if abs(A@B)>1e-3*l[a]*l[b]+1e-9 or abs(A@C)>1e-3*l[a]*l[c]+1e-9 or abs(B@C)>1e-3*l[b]*l[c]+1e-9: continue
        full={tuple(np.round(o+i*A+j*B+k*C,4)) for i in(0,1) for j in(0,1) for k in(0,1)}
        if full=={tuple(x) for x in np.round(W,4)} or all(min(np.abs(np.array(x)-W).max(1))<2e-4 for x in full): best=(A,B,C); break
    if best is None: return None
    A,B,C=best; s=[np.linalg.norm(x) for x in best]; ax=[unit(x) for x in best]; m=o+(A+B+C)/2; return rounded(m,ax,s,bevel)
def rounded(m,ax,s,bevel=1.0):
    lo=min(s); mid=sorted(s)[1]; r=min(lo*.34,mid*.13,.026)*bevel; r=max(r,min(lo*.3,.0012)); fine=mid>.05 and lo>.012
    c=[]
    for x in s:
        h=x/2; q=[-h,-h+r*.30,-h+r] if fine else [-h,-h+r]
        k=int(min(6,(x-2*r)/.22)) if x>.3 else 0
        c.append(np.array(q+[-h+r+(x-2*r)*(i+1)/(k+1) for i in range(k)]+[-a for a in reversed(q)]))
    V=[];N=[];F=[];Wr=[];b=0; M=np.array(ax); h=np.array(s)/2
    for a in range(3):
        u,w=(a+1)%3,(a+2)%3; cu,cw=c[u],c[w]
        for sg in(-1,1):
            g=np.zeros((len(cu),len(cw),3)); g[...,u]=cu[:,None]; g[...,w]=cw[None]; g[...,a]=sg*h[a]; p=g.reshape(-1,3); core=np.clip(p,-(h-r),h-r); d=p-core; k=unit(d); p=core+k*r
            I=np.arange(len(p)).reshape(len(cu),len(cw)); q=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); t=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]])
            nn=np.cross(p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]]); s2=np.einsum('ij,ij->',nn,k[t[:,0]])
            if s2>0: t=t[:,::-1]
            V.append(p);N.append(k);F.append(t+b);Wr.append(1-np.abs(k).max(1));b+=len(p)
    V=np.concatenate(V)@M+m; N=np.concatenate(N)@M; F=np.concatenate(F)
    if np.linalg.det(M)<0: F=F[:,::-1]
    return Piece(V,N,F,np.concatenate(Wr)*2.2,ax[int(np.argmax(s))],'box')
def ring(v,f):
    # a grid that closes both ways, written row by row as Godot does
    n=len(v)
    for s in range(4,65):
        if n%s==0 and n//s>=4 and np.abs(v[0]-v[s-1]).max()<1e-5 and np.abs(v[0]-v[n-s]).max()<1e-5 and np.abs(v[1]-v[n-s+1]).max()<1e-5:
            g=v.reshape(n//s,s,3)[:-1,:-1]; A,B=g.shape[:2]
            if A<3 or B<3: continue
            c=g.mean(1); big=np.linalg.norm(c-c.mean(0),axis=1).max(); small=np.linalg.norm(g[0]-c[0],axis=1).max(); NA=max(ring_segments(big,A),A); NB=max(8 if small<.01 else 12 if small<.05 else 18,B)
            h=np.stack([resample(x,NB) for x in g]); h=np.stack([resample(h[:,j],NA) for j in range(NB)],1); p=grid([x for x in h],True,None,None,'ring')
            # inside and outside of a ring
            cc=h.mean(1); out=(h-cc[:,None]).reshape(-1,3)
            if np.einsum('ij,ij->',p.n,out)<0: p.n=-p.n; p.f=p.f[:,::-1]
            return p
    return None
