# Snow lying in cushions on railings, sills and balcony roof, icicles, places where rain splashes, and ferns of frost. bash dev/tops.sh
import numpy as np,json,os
D=os.path.dirname(os.path.abspath(__file__)); O=os.path.join(D,'out_slim'); rng=np.random.default_rng(118); heads=[]
def noise(x,z,s,seed=0):
    x,z=np.asarray(x)/s,np.asarray(z)/s; i,j=np.floor(x),np.floor(z); f,g=x-i,z-j; f=f*f*(3-2*f); g=g*g*(3-2*g); h=lambda a,b:np.modf(np.abs(np.sin(a*127.1+b*311.7+seed*17.3)*43758.5453))[0]
    return (h(i,j)*(1-f)+h(i+1,j)*f)*(1-g)+(h(i,j+1)*(1-f)+h(i+1,j+1)*f)*g
def top(name,cell,low,high,keep=lambda x,z:x==x):
    # the highest stone over every point of a grid
    T=np.fromfile(os.path.join(O,'tops_%s.bin'%name),'<f4').reshape(-1,3,3); up=np.abs(np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0])[:,1])>1e-9; c=T.mean(1); T=T[up&(c[:,1]>low)&(c[:,1]<high)&keep(c[:,0],c[:,2])]
    o=T[:,:,(0,2)].reshape(-1,2).min(0)-cell*4; n=np.ceil((T[:,:,(0,2)].reshape(-1,2).max(0)-o)/cell).astype(int)+5; H=np.full(n,-9.)
    for t in T:
        p=(t[:,(0,2)]-o)/cell; a=np.maximum(np.ceil(p.min(0)-1e-6).astype(int),0); b=np.floor(p.max(0)+1e-6).astype(int)
        if (b<a).any(): continue
        X,Z=np.meshgrid(np.arange(a[0],b[0]+1),np.arange(a[1],b[1]+1),indexing='ij'); e,f=p[1]-p[0],p[2]-p[0]; d=e[0]*f[1]-e[1]*f[0]
        u=((X-p[0,0])*f[1]-(Z-p[0,1])*f[0])/d; v=((Z-p[0,1])*e[0]-(X-p[0,0])*e[1])/d; ok=(u>-1e-4)&(v>-1e-4)&(u+v<1.0001); y=t[0,1]+u*(t[1,1]-t[0,1])+v*(t[2,1]-t[0,1])
        S=H[a[0]:b[0]+1,a[1]:b[1]+1]; S[ok]=np.maximum(S[ok],y[ok])
    return H,o
def shift(A,i,j,fill): B=np.full_like(A,fill); n,m=A.shape; B[max(i,0):n+min(i,0),max(j,0):m+min(j,0)]=A[max(-i,0):n+min(-i,0),max(-j,0):m+min(-j,0)]; return B
def write(n,P,N,C,I): heads.append([n,len(P),I.size]); open(os.path.join(O,n+'.bin'),'wb').write(P.astype('<f4').tobytes()+N.astype('<f4').tobytes()+C.astype('<f4').tobytes()+I.astype('<i4').tobytes()); print(n,len(P),I.size//3)
def cushion(name,parts,cell):
    # along a rail or sill: `way(t)` gives a place and the direction across it, `across` how far to look. Its edges are measured on the
    # stone and then smoothed, or the snow would end in teeth.
    A=[]; k=0
    for H,o,way,ts,across,steep,th,m in parts:
        U=np.arange(across[0],across[1]+1e-9,cell*.5); P=np.array([way(t)[0] for t in ts]); Q=np.array([way(t)[1] for t in ts]); X=P[:,None,0]+Q[:,None,0]*U; Z=P[:,None,1]+Q[:,None,1]*U
        i=np.clip(np.round((X-o[0])/cell).astype(int),0,H.shape[0]-1); j=np.clip(np.round((Z-o[1])/cell).astype(int),0,H.shape[1]-1); Y=H[i,j]; crest=Y.max(1); there=crest>-8
        ok=(Y>crest[:,None]-steep)&(Y>-8); e0=np.where(there,U[np.argmax(ok,1)],0.); e1=np.where(there,U[len(U)-1-np.argmax(ok[:,::-1],1)],0.); there&=(e1-e0)>.05
        # one piece after another; a step up or a jump sideways begins a new one
        cut=[0]+[n for n in range(1,len(ts)) if there[n]!=there[n-1] or (there[n] and (abs(crest[n]-crest[n-1])>.03 or abs(e0[n]-e0[n-1])>.07 or abs(e1[n]-e1[n-1])>.07))]+[len(ts)]
        for c0,c1 in zip(cut[:-1],cut[1:]):
            if not there[c0] or c1-c0<4: continue
            f=lambda v,w=5:np.convolve(np.pad(v,w,mode='edge'),np.ones(2*w+1)/(2*w+1),'valid'); a0,a1=f(e0[c0:c1])-.004,f(e1[c0:c1])+.004; n=c1-c0; run=np.r_[0,np.cumsum(np.hypot(*np.diff(P[c0:c1]+Q[c0:c1]*((e0+e1)[c0:c1,None]/2),axis=0).T))]; end=np.minimum(run,run[-1]-run); cap=np.sqrt(1-(1-np.clip(end/.07,0,1))**2)
            u=np.linspace(0,1,m); R=a0[:,None]+(a1-a0)[:,None]*u; x=P[c0:c1,None,0]+Q[c0:c1,None,0]*R; z=P[c0:c1,None,1]+Q[c0:c1,None,1]*R
            base=np.array([np.interp(R[q],U[ok[c0+q]],Y[c0+q][ok[c0+q]]) for q in range(n)]); base=np.stack([f(base[:,q],4) for q in range(m)],1); wide=np.clip((a1-a0)[:,None]/.16,.3,1); edge=np.minimum(u,1-u)*(a1-a0)[:,None]; round_=np.minimum((a1-a0)[:,None]*.5,.10)
            h=np.sqrt(np.clip(1-(1-np.clip(edge/round_,0,1))**2.2,0,1))*th*wide*cap[:,None]*(.66+.50*noise(x,z,.42)+.24*noise(x,z,.13,3)); y=base+h; h[:,0]=h[:,-1]=0; y[:,0]=base[:,0]-.010; y[:,-1]=base[:,-1]-.010; h[0]=h[-1]=0
            p=np.stack([x,y,z],-1); g=np.gradient(p,axis=0); w=np.gradient(p,axis=1); N=np.cross(g,w); N*=np.sign(N[...,1:2]+1e-9); N/=np.maximum(np.linalg.norm(N,axis=-1,keepdims=True),1e-9); q=np.stack([x,y-h,z],-1)
            v=(np.arange(n-1)[:,None]*m+np.arange(m-1)).reshape(-1)+k; I=np.concatenate([np.stack([v,v+1,v+m],-1),np.stack([v+1,v+m+1,v+m],-1)]); pp=p.reshape(-1,3); t=I[0]-k; 
            if np.cross(pp[t[1]]-pp[t[0]],pp[t[2]]-pp[t[0]])[1]>0: I=I[:,(0,2,1)]
            A.append((q.reshape(-1,3),N.reshape(-1,3),np.stack([h,noise(x,z,.3,7),0*h,0*h+1],-1).reshape(-1,4),I)); k+=n*m
    write(name,*(np.concatenate([a[i] for a in A]) for i in range(4)))
def ring(cx,cz): return lambda t:((cx+np.sin(t)*0,cz),(np.sin(t),-np.cos(t)))
def window(deg,r):
    a=np.radians(deg); out=(np.sin(a),-np.cos(a)); return lambda t:((out[0]*r+np.cos(a)*t,out[1]*r+np.sin(a)*t),out)
def turned(H,o,cell): X,Z=np.meshgrid(o[0]+np.arange(H.shape[0])*cell,o[1]+np.arange(H.shape[1])*cell,indexing='ij'); return X,Z
c=.02; rail,o1=top('rail',c,.85,2.0); ter,o2=top('terrace',c,.62,2.0); fr,o3=top('frames',c,.5,4.,lambda x,z:np.hypot(x,z)>6.0)
print('tops',[ (a[a>-8].min(),a[a>-8].max(),(a>-8).sum()) for a in(rail,ter,fr)])
X_,Z_=np.meshgrid(o3[0]+np.arange(fr.shape[0])*c,o3[1]+np.arange(fr.shape[1])*c,indexing='ij'); sill=(fr>.98)&(fr<1.145)&(np.hypot(X_,Z_)>np.where(X_<0,6.10,6.02)) # outside of the glass; print(np.histogram(fr[fr>-8],bins=20))
R=np.radians; sl=np.where(sill,fr,-9.)
cushion('snow_rails',[(np.where(rail>.93,rail,-9.),o1,ring(0,-5.9),R(np.arange(-64,108,.42)),(2.85,3.35),.030,.055,13),(np.where(ter>.70,ter,-9.),o2,ring(-4.73,-7.123),R(np.arange(-180,180,.6)),(1.95,2.36),.030,.055,13)]+[(sl,o3,window(d,0),np.arange(-1.1,1.1,.022),(6.0,6.6),.05,.05,11) for d in(-45,45)],c)
co,o4=top('cover',.05,2.3,5.); X,Z=turned(co,o4,.05); cushion('snow_roof',[(np.where(np.hypot(X,Z)>6.08,co,-9.),o4,ring(0,-5.9),R(np.arange(-96,96,.9)),(.2,3.6),9.,.10,34)],.05)
# where drops burst
P=[]
for H,o,M,n in((rail,o1,rail>.93,500),(ter,o2,ter>.70,650),(fr,o3,sill,160)): i,j=np.nonzero(M&(H>-8)); w=rng.integers(0,len(i),n); P.append(np.stack([o[0]+(i[w]+rng.uniform(-.5,.5,n))*c,H[i[w],j[w]]+.004,o[1]+(j[w]+rng.uniform(-.5,.5,n))*c],-1))
q=np.stack([rng.uniform(-6.9,-2.5,9000),np.full(9000,.006),rng.uniform(-9.3,-4.9,9000)],-1); r=np.hypot(q[:,0]+4.73,q[:,2]+7.123); q=q[(r>1.32)&(r<2.0)&(np.hypot(q[:,0],q[:,2])>6.3)&(np.hypot(q[:,0],q[:,2]+5.9)>3.5)]; P.append(q[:1400]); P=np.concatenate(P); P=P[rng.permutation(len(P))][:2048]; P.astype('<f4').tofile(os.path.join(O,'splash.bin')); print('splashes',len(P))
# icicles along the edge of the balcony roof
V_,N_,C_,I_=[],[],[],[]; k=0; a=-1.36
E=np.full(720,99.); T=np.fromfile(os.path.join(O,'tops_cover.bin'),'<f4').reshape(-1,3); rr=np.hypot(T[:,0],T[:,2]+5.9); 
def edge(a):
    d=np.abs((np.arctan2(T[:,0],-(T[:,2]+5.9))-a+np.pi)%(2*np.pi)-np.pi)<.02; m=d&(rr>rr[d].max()-.06); return rr[d].max()-.035,T[m][:,1].min()+.02
while a<1.4:
    r,y=edge(a); L=(.05+.30*rng.uniform()**2.2)*(.6+.8*float(noise(a*3.4,1.,1.,5))); w=.0065+.030*L; n=9; m=9; phase=rng.uniform(0,6); lean=rng.normal(0,.03,2)
    for i in range(m+1):
        t=i/m; R=w*((1-t)**.75)*(1+.16*np.sin(t*15+phase))+.0008*(t<1); 
        for j in range(n): b=j/n*2*np.pi; V_.append((np.sin(a)*r+np.cos(b)*R+lean[0]*t*L,y-t*L,-5.9-np.cos(a)*r+np.sin(b)*R+lean[1]*t*L)); N_.append((np.cos(b)*.97,-.24,np.sin(b)*.97)); C_.append((t*L,rng.uniform()*0+phase/6,t,1))
    for i in range(m):
        for j in range(n): q=k+i*n+j; s=k+i*n+(j+1)%n; I_+= [(q,s,q+n),(s,s+n,q+n)]
    k+=(m+1)*n; a+=rng.uniform(.012,.07)*(1+1.4*(rng.uniform()>.85))
write('icicles',np.array(V_),np.array(N_),np.array(C_),np.array(I_))
# ferns of frost: red when a place freezes, green how high the ice is, blue the thin film between
W,Hh=768,870; S=W/1.5; when=np.full((Hh,W),1.,'f4'); ice=np.zeros((Hh,W),'f4'); bar=.382; panes=[(x0,x1,y0,y1) for x0,x1 in((0,.75),(.75,1.5)) for y0,y1 in((0,1.7*bar),(1.7*bar,1.7))]
def stroke(p,q,w,t0,t1,high,box):
    a,b=np.array(p)*S,np.array(q)*S; w*=S; x0=int(max(min(a[0],b[0])-w-1,box[0]*S)); x1=int(min(max(a[0],b[0])+w+2,box[1]*S)); y0=int(max(min(a[1],b[1])-w-1,box[2]*S)); y1=int(min(max(a[1],b[1])+w+2,box[3]*S))
    if x1<=x0 or y1<=y0: return
    X,Y=np.meshgrid(np.arange(x0,x1),np.arange(y0,y1)); d=b-a; u=np.clip(((X-a[0])*d[0]+(Y-a[1])*d[1])/max(d@d,1e-6),0,1); s=np.clip(1-np.hypot(X-a[0]-u*d[0],Y-a[1]-u*d[1])/w,0,1); v=ice[y0:y1,x0:x1]; g=when[y0:y1,x0:x1]; m=s>.08; g[m]=np.minimum(g[m],(t0+(t1-t0)*u)[m]); np.maximum(v,s**.6*high,out=v)
def fern(p,a,L,t,box,depth=0,bend=0.):
    n=max(3,int(L/(.016 if depth==0 else .0075 if depth==1 else .006))); step=L/n; p=np.array(p,float); dt=.62*step
    for i in range(n):
        q=p+step*np.array([np.cos(a),np.sin(a)]); f=i/n; stroke(p,q,(.0044,.0030,.0021)[depth]*(1-.6*f),t,t+dt,(1,.85,.66)[depth],box); t+=dt; a+=bend/n+rng.normal(0,.03 if depth==0 else .02)
        if depth<2 and i>0:
            l=L*(.40 if depth==0 else .30)*np.sin(np.pi*min(1,.18+.82*(1-f)))**.8*rng.uniform(.75,1.15)
            for s in(-1,1): 
                if l>.006: fern(q,a+s*rng.uniform(.80,1.0),l,t,box,depth+1,-s*.45)
        p=q
for x0,x1,y0,y1 in panes:
    w,h=x1-x0,y1-y0
    for i in range(15):
        side=rng.choice(4,p=(.42,.12,.23,.23)); u=rng.uniform(.03,.97); p,a=(((x0+u*w,y1),-np.pi/2),((x0+u*w,y0),np.pi/2),((x0,y0+(1-u*u)*h),0),((x1,y0+(1-u*u)*h),np.pi))[side]
        if side==0: a+=(u-.5)*-.5
        fern(p,a+rng.normal(0,.35),rng.uniform(.16,.50)*(1 if side!=1 else .5),.03+.30*rng.uniform()**1.5,(x0,x1,y0,y1),0,rng.normal(0,.9))
Y,X=np.meshgrid(np.arange(Hh)/S,np.arange(W)/S,indexing='ij'); rim=np.min([np.abs(X-.0),np.abs(X-.75),np.abs(X-1.5),Y,np.abs(Y-1.7*bar),1.7-Y],0); film=np.clip(rim*1.9+.22*noise(X,Y,.09)+.1*noise(X,Y,.03,4),0,1)
np.stack([(np.clip(when,0,1)*255).astype('u1'),(ice*255).astype('u1'),(film*255).astype('u1')],-1).tofile(os.path.join(O,'frost.bin')); print('frost',(when<1).mean())
json.dump(heads,open(os.path.join(O,'snow.json'),'w'))
