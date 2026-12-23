# Sculpting: soft bodies fused from simple shapes, turned into one skin. For whatever is alive, or was.
# A shape is a function of points (n,3) that says how far away its skin is (below 0: inside).
from hero import *
def ell(c,r,R=None):
    c=V(*c); r=V(*r) if isinstance(r,(tuple,list)) else V(r,r,r); M=None if R is None else rot(*R)
    def f(p):
        q=p-c; q=q@M if M is not None else q; a=np.linalg.norm(q/r,axis=1); b=np.linalg.norm(q/(r*r),axis=1); return a*(a-1)/np.maximum(b,1e-9)
    return f
def cap(a,b,ra,rb=None):
    a,b=V(*a),V(*b); rb=ra if rb is None else rb; d=b-a; L=d@d
    def f(p): t=np.clip((p-a)@d/L,0,1); return np.linalg.norm(p-a-t[:,None]*d,axis=1)-(ra+(rb-ra)*t)
    return f
def chain(P,r,n=0,k=.0):
    # a bent limb: capsules along a curve, r a number, a list or a function of 0 to 1
    P=spline(P,n) if n else np.array(P,float); m=len(P); R=[r(i/(m-1)) for i in range(m)] if callable(r) else ([r]*m if np.isscalar(r) else list(np.interp(np.linspace(0,1,m),np.linspace(0,1,len(r)),r)))
    S=[cap(P[i],P[i+1],R[i],R[i+1]) for i in range(m-1)]
    def f(p):
        d=S[0](p)
        for s in S[1:]: d=np.minimum(d,s(p))
        return d
    return f
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def join(k,*S):
    def f(p):
        d=S[0](p)
        for s in S[1:]: d=smin(d,s(p),k)
        return d
    return f
def cut(k,a,b): return lambda p:-smin(-a(p),b(p),k)
def both(k,a,b): return lambda p:-smin(-a(p),-b(p),k)
def push(f,g): return lambda p:f(p)-g(p)          # g > 0 lifts the skin
def mirror(f):                                     # one side described at +X does for both
    def g(p): q=p.copy(); q[:,0]=np.abs(q[:,0]); return f(q)
    return g
def grad(f,p,e): return np.stack([f(p+d)-f(p-d) for d in np.eye(3)*e],1)/(2*e)
def skin(f,lo,hi,h,snap=2,flow=None):
    # surface nets. h: distance of points. flow(p,n): direction in which fur or grain lies
    lo,hi=V(*lo),V(*hi); N=np.ceil((hi-lo)/h).astype(int)+1; ax=[lo[i]+np.arange(N[i])*h for i in range(3)]; D_=np.zeros(N)
    for i in range(N[0]): Y,Z=np.meshgrid(ax[1],ax[2],indexing='ij'); D_[i]=f(np.column_stack([np.full(Y.size,ax[0][i]),Y.ravel(),Z.ravel()])).reshape(N[1],N[2])
    S=D_<0; c=np.zeros(N-1,int); C=[(a,b,d) for a in(0,1) for b in(0,1) for d in(0,1)]; at=lambda A,o:A[o[0]:N[0]-1+o[0],o[1]:N[1]-1+o[1],o[2]:N[2]-1+o[2]]
    for o in C: c+=at(S,o)
    mix=(c>0)&(c<8); ids=np.full(N-1,-1); ids[mix]=np.arange(mix.sum()); base=np.argwhere(mix); tot=np.zeros((len(base),3)); cnt=np.zeros(len(base))
    for a in C:
        for k in range(3):
            if a[k]: continue
            b=list(a); b[k]=1; da=at(D_,a)[mix]; db=at(D_,b)[mix]; x=(da<0)!=(db<0); t=np.where(x,da/np.where(x,da-db,1),0); p=np.tile(np.array(a,float),(len(base),1)); p[:,k]+=t; tot[x]+=p[x]; cnt[x]+=1
    v=lo+(base+tot/cnt[:,None])*h; F=[]
    for k in range(3):
        u,w=(k+1)%3,(k+2)%3; e=[slice(None)]*3; g=[slice(None)]*3; e[k]=slice(0,-1); g[k]=slice(1,None); s0=S[tuple(e)]; s1=S[tuple(g)]; X=np.argwhere(s0!=s1); X=X[(X[:,u]>0)&(X[:,w]>0)&(X[:,u]<N[u]-1)&(X[:,w]<N[w]-1)]; ins=s0[tuple(X.T)]
        def cell(du,dw): q=X.copy(); q[:,u]-=du; q[:,w]-=dw; return ids[tuple(q.T)]
        Q=np.stack([cell(1,1),cell(0,1),cell(0,0),cell(1,0)],1); Q=np.where(ins[:,None],Q,Q[:,::-1]); F.append(Q)
    Q=np.concatenate(F); Q=Q[(Q>=0).all(1)]
    for i in range(snap): g=grad(f,v,h*.35); l=np.maximum((g*g).sum(1),.15); v=v-np.clip(f(v)/l,-h*.5,h*.5)[:,None]*g
    n=unit(grad(f,v,h*.45)); q=v[Q]; dd=np.linalg.norm(q[:,0]-q[:,2],axis=1)<np.linalg.norm(q[:,1]-q[:,3],axis=1)
    T=np.concatenate([np.where(dd[:,None],Q[:,[0,1,2]],Q[:,[0,1,3]]),np.where(dd[:,None],Q[:,[0,2,3]],Q[:,[1,2,3]])])
    c=np.einsum('ij,ij->i',np.cross(v[T[:,1]]-v[T[:,0]],v[T[:,2]]-v[T[:,0]]),n[T].sum(1)); T=np.where(c[:,None]>0,T[:,::-1],T) # clockwise from outside
    p=Piece(v,n,T,None,(0,0,1),'skin')
    if flow is not None: d=flow(v,n); d=d-n*np.einsum('ij,ij->i',d,n)[:,None]; p.lay=unit(d)
    return p
def lin(h): c=hexc(h); return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def mix(a,b,t): t=np.asarray(t,float); t=t[:,None] if t.ndim==1 else t; return a*(1-t)+b*t
def noise3(p,seed=0):
    # smooth value noise, 0 to 1
    p=np.asarray(p,float)+seed*17.31; i=np.floor(p).astype(np.int64); f=p-i; f=f*f*(3-2*f); o=0
    for a in(0,1):
        for b in(0,1):
            for c in(0,1):
                q=(i[...,0]+a)*374761393+(i[...,1]+b)*668265263+(i[...,2]+c)*2147483647%(2**31); q=(q^(q>>13))*1274126177; q=(q^(q>>16))&0xffff; w=(f[...,0] if a else 1-f[...,0])*(f[...,1] if b else 1-f[...,1])*(f[...,2] if c else 1-f[...,2]); o=o+w*q/65535.
    return o
