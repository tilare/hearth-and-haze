"""The whole CC0 hand of Godot XR Tools (artist_hand.npz), stylized into an old wizard's: nothing cut, nothing smoothed away. Own frame as before (fingers -Z, thumb +Y, palm -X)"""
import numpy as np, math, os
D=np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)),'artist_hand.npz')); names=list(D['names']); par=D['par']; I={n:i for i,n in enumerate(names)}; FN=['Index','Middle','Ring','Little','Thumb']
def ss(a,b,x): t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
def normals(V,F):
    n=np.zeros_like(V); c=np.cross(V[F[:,2]]-V[F[:,0]],V[F[:,3]]-V[F[:,1]]); [np.add.at(n,F[:,k],c) for k in range(4)]; return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
STYLES=dict(
 gentle=dict(long=1.08,thick=1.06,knob=.10,waist=.04,taper=.06,tendon=.0008,mcp=.0012,nail=1.25,palm=1.0),
 wizard=dict(long=1.24,thick=1.10,knob=.23,waist=.07,taper=.18,tendon=.0026,mcp=.0036,nail=1.55,palm=.96),
 chunky=dict(long=1.0,thick=1.26,knob=.13,waist=.04,taper=.02,tendon=.0007,mcp=.0016,nail=1.15,palm=1.08))
K=.86          # how large it is before WizardOwnArm.size
def build(style='wizard'):
    o=STYLES[style]; V,W,F=D['V'].copy(),D['W'],D['F']; nail=np.zeros(len(V),bool); nail[F[D['nail']>=0].ravel()]=True; S_=np.full((len(V),5),9.); C_=np.zeros((len(V),5)); L_=np.zeros((len(V),5)); JJ=np.zeros((5,3)); H=D['heads'].copy(); T=D['tails'].copy(); N=normals(V,F); paint=np.ones((len(V),3)); move=np.zeros_like(V)
    for fi,f in enumerate(FN):
        ch=[I[f'{f}_{k}_R'] for k in (('Proximal','Distal','Tip') if f=='Thumb' else ('Proximal','Intermediate','Distal','Tip'))]; w=W[:,ch].sum(1); A=np.array([H[i] for i in ch]+[T[ch[-1]]]); on=w>.01; P=V[on]
        seg=np.diff(A,axis=0); L=np.linalg.norm(seg,axis=1); S=np.concatenate([[0],np.cumsum(L)]); best=np.full(len(P),9.); s=np.zeros(len(P)); C=np.zeros_like(P)
        for k in range(len(L)):
            t=np.clip(((P-A[k])@seg[k])/L[k]**2,0,1); c=A[k]+t[:,None]*seg[k]; d=np.linalg.norm(P-c,axis=1); m=d<best; best[m]=d[m]; s[m]=S[k]+t[m]*L[k]; C[m]=c[m]
        J=S[1:3] if f!='Thumb' else S[1:2]; end=S[-1]; g=np.full(len(P),o['thick'])
        for j,q in zip(J,(1.,.75)): g+=o['knob']*q*np.exp(-((s-j)/.0085)**2)
        mid=np.ones(len(P)); 
        for j in J: mid*=1-np.exp(-((s-j)/.010)**2)
        g-=o['waist']*mid; g-=o['taper']*ss(J[-1],end,s); long=o['long'] if f!='Thumb' else 1+(o['long']-1)*.6
        # knuckles stand out on the back, not in the palm
        back=np.clip(N[on]@np.array([1,0,0]),0,1) if f!='Thumb' else .5; g=1+(g-1)*(1.0 if f=='Thumb' else (.75+.25*back)); ax=np.zeros_like(P); A2=A.copy()
        for k in range(len(L)): A2[k+1]=A2[k]+seg[k]*long
        for k in range(len(L)): m=(s>=S[k])&(s<=S[k+1]+1e-9); t=(s[m]-S[k])/L[k]; ax[m]=(A2[k]+t[:,None]*seg[k]*long)
        # for the skin (skin.py): how far along the digit, how far to its back and its side
        nv=np.unique(F[D['nail']==fi]); d=unit(seg[-1]); up=N[nv].mean(0); up=unit(up-d*(up@d)); r=(P-C)/np.maximum(best,1e-6)[:,None]; S_[on,fi]=np.where(w[on]>.3,s*long,9.); C_[on,fi]=r@up; L_[on,fi]=(P-C)@np.cross(d,up); JJ[fi]=[*(J*long),*([0]*(2-len(J))),end*long]
        q=np.zeros_like(V); q[on]=(ax+(P-C)*g[:,None]-P); blend=ss(0,.9,w); move+=q*blend[:,None]
        for k,i in enumerate(ch): H[i]=A2[k]; T[i]=A2[k+1]
        # warm joints and tips, as painted
        r=np.zeros(len(P)); 
        for j in J: r+=np.exp(-((s-j)/.007)**2)*.8
        r+=ss(end-.022,end-.004,s); r=np.clip(r,0,1)*w[on]; paint[on]*=1-r[:,None]*np.array([.00,.13,.15])
        if o['nail']>1:
            n=on&nail; 
            if n.any():
                root=V[n].mean(0); d=unit(seg[-1]); u=(V[n]-root)@d; lo,hi=u.min(),u.max(); k=ss(0,1,(u-lo)/(hi-lo)); move[n]+=d*(k*(o['nail']-1)*.0068)[:,None]
    # tendons and the row of knuckles on the back of the hand
    for f in FN[:4]:
        a,b=D['heads'][I[f+'_Metacarpal_R']],D['heads'][I[f+'_Proximal_R']]; t=np.clip((V-a)@(b-a)/((b-a)@(b-a)),0,1.1); c=a+t[:,None]*(b-a); dz=np.abs((V-c)[:,2]); up=ss(.25,.7,N[:,0]); rid=np.exp(-(dz/.0034)**2)*ss(.25,.6,t)*(1-.5*ss(.8,1.05,t))*up; gap=np.exp(-((dz-.0105)/.0045)**2)*ss(.35,.7,t)*(1-ss(.9,1.1,t))*up
        kn=np.exp(-(((V-b-np.array([0,.004,0]))[:,1:]**2).sum(1))/.0078**2)*up; move+=N*(o['tendon']*rid-o['tendon']*.55*gap+o['mcp']*kn)[:,None]; paint*=1-(kn*.9)[:,None]*np.array([0,.11,.13]); paint*=1-(gap*.10*o['tendon']/.0019)[:,None]
    V=V+move; pal=ss(.10,.03,V[:,1])*ss(-.03,.02,V[:,1]); V[:,2]*=1+(o['palm']-1)*pal
    paint=np.clip(paint,.3,1.3)
    M=lambda P: np.stack([P[:,0],P[:,2],-P[:,1]],1); h=dict(V=M(V),W=W,F=F,H=M(H),T=M(T),paint=paint,nail=nail,nf=D['nail'],UV=D['UV'],S=S_,C=C_,L=L_,J=JJ); h.update(V=h['V']*K,H=h['H']*K,T=h['T']*K); return h
def unit(a): return a/np.linalg.norm(a)
Q=np.array([[1,0,0],[0,0,1],[0,-1,0]],float); POSE={k[5:]:np.einsum('ij,bjk,lk->bil',Q,D[k],Q) for k in D.files if k.startswith('pose_')}
def pose(h,R):
    G=np.zeros((len(names),4,4)); H=h['H']
    for i in range(len(names)): m=np.eye(4); r=R[i] if i else np.eye(3); m[:3,:3]=r; m[:3,3]=H[i]-r@H[i]; G[i]=G[par[i]]@m if par[i]>=0 else m
    A=np.einsum('vb,bij->vij',h['W'],G); return np.einsum('vij,vj->vi',A[:,:3,:3],h['V'])+A[:,:3,3]
