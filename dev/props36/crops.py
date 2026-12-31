# The crops of the valley (54 in TECHNICAL.md). Only numpy. Called by dev/crops.sh: plants made as the trees are (trees.py), then sown in rows.
#   Their soil, fences and scarecrows belong to the farms (field() in make_valley.py).
# Every plant stands on 0 and is as tall as it grows, in meters. Three versions: for the telescope, from the balcony, far away.
# Paint of the mesh: red how light, green what it is (0 wood, .5 ear, flower or fruit, 1 leaf), blue how much it trembles.
import os,sys,re,math,json
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,D); import terrain as G, trees
from trees import Tree,V,unit,sm,ICO,stem,TAU
O=os.path.join(D,'out_slim'); WOOD,BLOOM,LEAF=0.,.5,1.; UP=V(0,1,0)
def blades(T,lod,A,B,w,sag=0.,kind=LEAF,light=(.5,1.),tip=.1,face=None,belly=.55,fold=0.):
    # leaves, petals and stalks from A to B, widest at `belly`, hanging by `sag`
    A,B=np.atleast_2d(A).astype(float),np.atleast_2d(B).astype(float); n=max(len(A),len(B)); A,B=np.broadcast_to(A,(n,3)),np.broadcast_to(B,(n,3)); w=np.broadcast_to(w,n)[:,None]; d=B-A; sag=np.broadcast_to(sag,n)[:,None]
    up=np.tile(UP,(n,1)) if face is None else np.broadcast_to(face,(n,3)); s=np.cross(d,up); flat=np.linalg.norm(s,axis=1)<1e-4; s[flat]=V(1,0,0); s=unit(s); m=unit(np.cross(s,d)); M=A+d*belly+UP*sag
    v=np.stack([A-s*w*.18,A+s*w*.18,M-s*w*.5+m*w*fold,M,M+s*w*.5+m*w*fold,B],1).reshape(-1,3); l=np.broadcast_to(np.asarray(light,float),(n,2)) if np.ndim(light)<2 else light; lo,hi=l[:,0],l[:,1]; mid=(lo+hi)/2
    c=np.stack([np.stack([lo,lo,mid,mid*.88,mid,hi],1).ravel(),np.full(n*6,kind),np.tile(V(0,0,.6,.6,.6,1)*tip,n)],1); i=np.arange(n)[:,None,None]*6; f=(np.array([(0,1,3),(0,3,2),(1,4,3),(2,3,5),(3,4,5)])[None]+i).reshape(-1,3)
    T.add(lod,v,np.repeat(unit(m+UP*(1.1 if kind==BLOOM else .35)),6,0),c,f)
def spindles(T,lod,A,B,r,seg,kind,light,tip=.1,belly=.4):
    # ears and spikes: round, pointed at both ends
    A,B=np.atleast_2d(A),np.atleast_2d(B); n=len(A); d=unit(B-A); s=unit(np.cross(d,V(.3,.1,.95))); t=np.cross(d,s); g=np.arange(seg)/seg*TAU; o=s[:,None]*np.cos(g)[None,:,None]+t[:,None]*np.sin(g)[None,:,None]; r=np.broadcast_to(r,n)
    v=np.concatenate([A[:,None],(A+(B-A)*belly)[:,None]+o*r[:,None,None],B[:,None]],1); m=np.concatenate([-d[:,None],o+UP*.35,d[:,None]],1); k=np.arange(seg); f=np.concatenate([np.stack([0*k,1+(k+1)%seg,1+k],1),np.stack([1+k,1+(k+1)%seg,0*k+seg+1],1)]); L=np.broadcast_to(light,n)
    c=np.stack([(L[:,None]*np.concatenate([[.7],.85+.15*np.sin(g),[1.12]])[None]).ravel(),np.full(n*(seg+2),kind),np.full(n*(seg+2),tip)],1); T.add(lod,v.reshape(-1,3),m.reshape(-1,3),c,(f[None]+np.arange(n)[:,None,None]*(seg+2)).reshape(-1,3))
def turned(T,lod,P,seg,kind,light,ribs=0,rib=0.,c=(0,0,0),tip=0.,ragged=0.,seed=0,R=None):
    # turned on a wheel: P of (radius, height)
    P=np.array(P,float); g=np.arange(seg)/seg*TAU; k=1-rib*np.abs(np.cos(g*ribs/2)) if ribs else np.ones(seg); j=np.random.default_rng(seed).uniform(1-ragged,1+ragged,(len(P),seg)); r=P[:,0,None]*k*j; v=np.stack([np.sin(g)*r,np.repeat(P[:,1,None],seg,1),np.cos(g)*r],-1); e=np.gradient(P,axis=0); m=np.stack([np.sin(g)*-e[:,1,None]*-1,np.repeat(-e[:,0,None],seg,1),np.cos(g)*e[:,1,None]],-1)
    I=np.arange(len(P)*seg).reshape(len(P),seg); q=np.roll(I,-1,1); f=np.concatenate([np.stack([I[:-1],q[:-1],I[1:]],-1).reshape(-1,3),np.stack([q[:-1],q[1:],I[1:]],-1).reshape(-1,3)]); L=np.interp(np.arange(len(P)),np.arange(len(light)),light) if len(light)==len(P) else np.linspace(light[0],light[-1],len(P))
    v,m=v.reshape(-1,3),m.reshape(-1,3); shade=(L[:,None]*(.72+.28*k/k.max())).ravel()
    if R is not None: v,m=v@R.T,m@R.T
    T.add(lod,v+V(*c),m,np.stack([shade,np.full(len(v),kind),np.full(len(v),tip)],1),f)
def around(n,g,jit=.3): return (np.arange(n)+g.uniform(-jit,jit,n))/n*TAU
def ring(a,r,y): return np.stack([np.sin(a)*r,np.broadcast_to(y,np.shape(a)),np.cos(a)*r],1)
def model(name,mat,edges): T=Tree(name,mat); T.edges=edges; return T
def ridge(T,lod,L,W,H,n,kind,lo,hi,g):
    # the closed mass of a row of stalks, so that one does not look through to the soil
    x=np.linspace(-L/2,L/2,n+1); P=((-.5,0),(-.42,.55),(-.10,1.),(.22,.92),(.45,.5),(.5,0)); v=np.array([[(a,h*H*(1+(g.uniform(-.12,.12) if 0<i<n else 0)),z*W) for z,h in P] for i,a in enumerate(x)]).reshape(-1,3); m=np.tile(np.array([(0,.3,-1),(0,.7,-.8),(0,1,-.2),(0,1,.3),(0,.7,.8),(0,.3,1)]),(n+1,1)); I=np.arange(len(v)).reshape(n+1,6); f=np.concatenate([np.stack([I[:-1,:-1],I[:-1,1:],I[1:,:-1]],-1).reshape(-1,3),np.stack([I[1:,:-1],I[:-1,1:],I[1:,1:]],-1).reshape(-1,3)]); l=np.tile([lo,(lo+hi)/2,hi,hi,(lo+hi)/2,lo],n+1); T.add(lod,v,m,np.stack([l*g.uniform(.9,1.1,len(l)),np.full(len(l),kind),np.tile([0,.04,.08,.08,.04,0],n+1)],1),f)
def wheat():
    for s in(0,1):
        g=np.random.default_rng(40+s); T=model('wheat_%d'%s,'wheat',(.034,.20)); n=40; x=(np.arange(n)+g.uniform(0,1,n))/n-.5; z=g.uniform(-.27,.27,n); h=g.uniform(.80,1.0,n); a=np.stack([x,0*x+.35,z*.8],1); b=np.stack([x+g.normal(.05,.05,n),h,z+g.normal(-.02,.05,n)],1); e=b+np.stack([g.normal(.075,.03,n),g.uniform(.10,.17,n),g.normal(-.02,.03,n)],1)
        ridge(T,0,1.06,.60,.68,5,LEAF,.42,.66,g); blades(T,0,a,b,.020,0,LEAF,(.45,.95),.10,V(0,0,1)); spindles(T,0,b,e,g.uniform(.026,.036,n),4,BLOOM,g.uniform(.80,1.10,n),.12)
        blades(T,0,np.repeat(b,2,0)+(np.repeat(e-b,2,0))*.5,np.repeat(e,2,0)+np.stack([g.normal(.03,.05,2*n),g.uniform(.05,.12,2*n),g.normal(0,.05,2*n)],1),.009,0,BLOOM,(.9,1.2),.14,V(0,0,1)); k=g.integers(0,n,16); q=g.uniform(0,TAU,16); blades(T,0,a[k]+UP*g.uniform(0,.3,16)[:,None],a[k]+UP*.42+ring(q,.20,0.),.026,.12,LEAF,(.40,.85),.12)
        ridge(T,1,1.06,.60,.78,3,LEAF,.46,.80,g); k=np.arange(0,n,3); spindles(T,1,b[k]-UP*.12,e[k]+UP*.03,.062,3,BLOOM,g.uniform(.85,1.08,len(k)),.10); ridge(T,2,1.06,.60,.96,1,BLOOM,.45,.92,g)
def stubble():
    g=np.random.default_rng(50); T=model('stubble','wheat',(.03,.14)); n=22; a=np.stack([(np.arange(n)+g.uniform(0,1,n))/n-.5,0*g.uniform(size=n),g.uniform(-.06,.06,n)],1); b=a+np.stack([g.normal(0,.04,n),g.uniform(.14,.25,n),g.normal(0,.04,n)],1); blades(T,0,a,b,.030,0,LEAF,(.40,1.0),.02,V(0,0,1),.8); blades(T,1,a[::3],b[::3],.13,0,LEAF,(.42,.98),.02,V(0,0,1),.8); blades(T,2,[(-.5,.03,0)],[(.5,.10,0)],.16,.06,LEAF,(.6,.85),0)
    # sheaves leaning on each other, ears up
    T=model('shock','wheat',(.03,.13)); g=np.random.default_rng(51)
    for k in range(6):
        t=k/6*TAU; o=V(math.sin(t),0,math.cos(t)); foot=o*.42; top=o*.10+UP*1.0; ax=unit(top-foot); s=unit(np.cross(ax,o)); u=np.cross(s,ax)
        for lod,m in((0,26),(1,7)):
            q=around(m,g); r=np.sqrt(g.uniform(.25,1,m)); d=(s*np.cos(q)[:,None]+u*np.sin(q)[:,None])*r[:,None]; w=.034 if lod==0 else .10; waist=foot+ax*.62+d*.085; blades(T,lod,foot+d*.17,waist,w,0,LEAF,(.52,.92),.01,o,.5); e=foot+ax*1.0+d*.23+UP*g.uniform(-.05,.07,m)[:,None]; blades(T,lod,waist,e,w,0,LEAF,(.55,.95),.02,o,.6); spindles(T,lod,e-ax*.05,e+unit(d*.8+ax)*.17,.034 if lod==0 else .07,3,BLOOM,g.uniform(.8,1.1,m),.05)
        for lod,seg in((0,8),(1,5)): stem(T,lod,[foot+ax*.02,foot+ax*.6,foot+ax*.95],[.15,.075,.15],seg,(.35,.6),LEAF)
        stem(T,0,[foot+ax*.585,foot+ax*.60,foot+ax*.635,foot+ax*.65],[.07,.098,.098,.07],8,(.5,.5),WOOD)
    turned(T,2,[(.62,0),(.36,.62),(.42,1.0),(0,1.2)],7,LEAF,(.4,.7,.95,1.),ragged=.14)
def lavender():
    for s in(0,1):
        g=np.random.default_rng(60+s); T=model('lavender_%d'%s,'lavender',(.034,.17)); n=64; q=np.arange(n)*2.39996+g.uniform(-.2,.2,n); r=np.sqrt((np.arange(n)+.5)/n); b=ring(q,.17*r+.02,.10); L=g.uniform(.86,1.08,n); m=ring(q,.36*r,.56*L-.20*r**2); e=ring(q,.36*r+.04+.05*r,.56*L-.20*r**2+.19*L)
        turned(T,0,[(.30,-.03),(.40,.12),(.35,.27),(.20,.37),(0,.40)],10,LEAF,(.25,.45,.55,.6,.6),ragged=.12,seed=s); q2=around(26,g); blades(T,0,ring(q2,.20,.12),ring(q2,g.uniform(.42,.52,26),g.uniform(.10,.30,26)),.030,.08,LEAF,(.45,.95),.06)
        blades(T,0,b,m,.012,0,LEAF,(.5,.9),.08,V(0,0,1)); spindles(T,0,m-(e-m)*.1,e,.030*L,4,BLOOM,g.uniform(.72,1.12,n)*(.80+.2*(1-r)),.12,.35)
        turned(T,1,[(.36,-.03),(.42,.13),(.36,.30)],7,LEAF,(.3,.5,.55),ragged=.10,seed=s); turned(T,1,[(.36,.24),(.36,.40),(.18,.52),(0,.55)],7,BLOOM,(.45,.65,.75,.8),ragged=.12,seed=s+3); k=np.arange(0,n,4); spindles(T,1,m[k]-UP*.10,e[k]+UP*.02,.066,3,BLOOM,g.uniform(.75,1.1,len(k)),.10)
        turned(T,2,[(.44,0),(.44,.36),(.22,.62),(0,.68)],6,BLOOM,(.35,.65,.9,1.),ragged=.10,seed=s)
def cabbage(name,mat):
    g=np.random.default_rng(70); T=model(name,mat,(.03,.15))
    def leaves(lod,n,r0,r1,y0,y1,w,cup,light,nu,nv):
        # open leaves with a pale rib and a wavy rim
        for a in around(n,g,.16)+g.uniform(0,6):
            o=V(math.sin(a),0,math.cos(a)); s=V(math.cos(a),0,-math.sin(a)); ph=g.uniform(0,6); u=np.linspace(0,1,nu+1); v_=np.linspace(-1,1,nv+1); W=w*np.sin(np.clip(u*.80+.12,0,1)*math.pi)**.6*np.where(u==1,.55,1); v=[];c=[]
            for i,t in enumerate(u):
                for k in v_:
                    wav=.10*w*math.sin(k*4+t*7+ph)*abs(k)*t; v.append(o*(r0+(r1-r0)*t-.10*w*k*k*t)+s*(k*W[i])+UP*(y0+(y1-y0)*(t*(2-t) if y1>y0*2 else t)+cup*k*k*w+wav)); c.append((light*(.45+.45*t+.16*(abs(k)<.2)+.10*abs(k)*t),LEAF,.03*t))
            I=np.arange(len(v)).reshape(nu+1,nv+1); f=np.concatenate([np.stack([I[:-1,:-1],I[1:,:-1],I[:-1,1:]],-1).reshape(-1,3),np.stack([I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,3)]); v=np.array(v); T.add(lod,v,np.tile(unit(UP-o*.35*(y1-y0)/(r1-r0)),(len(v),1)),c,f)
    leaves(0,7,.06,.52,.03,.15,.23,.35,.88,4,4); leaves(0,6,.05,.40,.06,.30,.20,.45,1.02,4,4); leaves(0,5,.04,.25,.08,.38,.17,.60,1.10,4,4)
    for lod,r in((0,1),(1,0)): d,f=ICO[r+1-lod if lod==0 else 1]; T.add(lod,d*V(.19,.17,.19)+UP*.24,d,np.stack([.70+.42*d[:,1]+.10*np.sin(d[:,0]*7+d[:,2]*5),0*d[:,0]+LEAF,0*d[:,0]],1),f)
    leaves(1,6,.05,.52,.03,.17,.25,.35,.90,1,2); leaves(1,5,.05,.34,.07,.36,.19,.5,1.05,1,2); turned(T,2,[(.52,.12),(.24,.16),(.18,.34),(0,.42)],8,LEAF,(.85,.45,.85,1.05),ragged=.12)
def pumpkins():
    def lobed(T,lod,A,B,n,size,g):
        # big leaves on stalks, five points each
        for a,b in zip(A,B):
            if lod==0: blades(T,0,a,b,.022,.03,LEAF,(.4,.6),.02)
            t=g.uniform(0,TAU); m=n*2; q=np.arange(m)/m*TAU+t; r=size*g.uniform(.8,1.2)*np.where(np.arange(m)%2==0,1.,.70); tilt=g.normal(0,.22,2); v=np.stack([np.sin(q)*r,-.10*r+np.sin(q)*r*tilt[0]+np.cos(q)*r*tilt[1],np.cos(q)*r],1); v=np.concatenate([v,[[0,0,0]]])+b; l=np.concatenate([np.where(np.arange(m)%2==0,1.0,.74),[.55]])*g.uniform(.80,1.08); i=np.arange(m); T.add(lod,v,np.tile(unit(V(-tilt[0],1,-tilt[1])),(m+1,1)),np.stack([l,0*l+LEAF,np.r_[np.full(m,.05),.03]],1),np.stack([i,(i+1)%m,0*i+m],1))
    for name,fruit in(('pumpkin_0',((.14,.05,.36),(-.50,-.30,.20))),('pumpkin_1',((-.12,.10,.28),)),('pumpkin_2',())):
        g=np.random.default_rng(80+len(fruit)); T=model(name,'pumpkin',(.035,.17)); n=22; q=np.arange(n)*2.39996; r=.16+.72*np.sqrt((np.arange(n)+.5)/n); B=ring(q,r,g.uniform(.18,.38,n))
        for x,z,s in fruit: near=np.hypot(B[:,0]-x,B[:,2]-z)<s*1.15; B=B[~near]
        lobed(T,0,B*V(.75,.1,.75),B,5,.255,g); lobed(T,1,B[::2]*V(.8,.1,.8),B[::2],4,.37,g); t=np.linspace(0,1,7)
        for a in(.4,2.6,4.4): P=ring(a+t*1.1,.10+.85*t,.05+.03*np.sin(t*9)); stem(T,0,P,np.full(7,.016),4,(.55,.8),LEAF)
        for x,z,s in fruit:
            P=[(s*math.sin(b)*(1.-.10*(b<.25)),s*.76*(1+math.cos(math.pi-b)-.12*(b>2.8))) for b in np.linspace(.06,3.05,9)]; turned(T,0,P,24,BLOOM,(.55,.62,.70,.80,.90,1.0,1.06,1.02,.80),12,.13,(x,-.02,z)); stem(T,0,[(x,s*1.38,z),(x+.01,s*1.55,z),(x+.05,s*1.80,z+.03)],[s*.16,s*.09,s*.11],6,(.9,1.1),WOOD)
            turned(T,1,P[::2],9,BLOOM,(.55,.72,.92,1.05,.85),0,0,(x,-.02,z)); turned(T,2,[(.02,0),(s,s*.75),(.01,s*1.5)],5,BLOOM,(.6,.95,1.),0,0,(x,0,z))
        turned(T,2,[(.92,.06),(.50,.34),(0,.26)],7,LEAF,(.55,.95,.7),ragged=.22,seed=len(fruit))
def beans():
    for s in(0,1):
        g=np.random.default_rng(90+s); T=model('bean_%d'%s,'bean',(.04,.21)); n=120; t=np.sort(g.uniform(.03,1,n)); q=np.arange(n)*2.39996+s; R=lambda t:.46*(1-t)+.07
        for lod in(0,1,2):
            for k in range(3): a=k/3*TAU+s; o=ring(np.array([a]),.46,0.)[0]; c=ring(np.array([a+math.pi]),.10,2.35)[0]; stem(T,lod,[o,(o+c)/2,c],[.026,.024,.020],(6,4,3)[lod],(.55,.95),WOOD)
        turned(T,0,[(.36,.10),(.40,.35),(.26,1.0),(.13,1.7),(0,2.0)],8,LEAF,(.15,.25,.32,.36,.4),ragged=.10,seed=s); y=.12+2.0*t; A=ring(q,R(t)*.8,y); out=R(t)+g.uniform(.03,.12,n); size=.20*(1.1-.40*t)*g.uniform(.8,1.2,n)
        B=ring(q+g.normal(0,.35,n),out+size*.55,y-size*.55); blades(T,0,A,B,size*.95,.02,LEAF,np.stack([g.uniform(.40,.62,n),g.uniform(.80,1.12,n)],1),.05,None,.42,.10)
        k=g.integers(0,n,26); C=ring(q[k]+.2,out[k]+.05,y[k]); blades(T,0,C,C+ring(q[k],.05,.03),.07,.02,BLOOM,(.8,1.15),.05); blades(T,0,C+ring(q[k],.05,.03),C+ring(q[k]+1.,.05,.08),.06,.02,BLOOM,(.9,1.2),.05); k=g.integers(0,n,22); C=ring(q[k]+.5,out[k]+.03,y[k]); spindles(T,0,C,C-UP*.17+ring(q[k],.02,0),.014,3,LEAF,np.full(22,1.15),.05,.5)
        turned(T,1,[(.40,.08),(.47,.40),(.36,.85),(.25,1.35),(.15,1.85),(0,2.15)],8,LEAF,(.35,.55,.62,.70,.80,.9),ragged=.20,seed=s); k=np.arange(0,n,5); blades(T,1,A[k],B[k]+ring(q[k],.05,-.03),size[k]*1.7,.02,LEAF,(.55,1.05),.05,None,.42); k=np.arange(2,n,13); C=ring(q[k],out[k]+.07,y[k]); spindles(T,1,C-UP*.05,C+UP*.05,.05,3,BLOOM,np.full(len(k),1.),.05)
        turned(T,2,[(.44,.05),(.46,.45),(.24,1.35),(0,2.15)],6,LEAF,(.45,.65,.8,.95),ragged=.14,seed=s)
def sunflowers():
    for s in(0,1):
        g=np.random.default_rng(100+s); T=model('sunflower_%d'%s,'sunflower',(.04,.20)); H=1.92; c=V(0,H,.13); up=.42; F=V(0,math.sin(up),math.cos(up)); X=V(1,0,0); Y=np.cross(F,X); at=lambda a,r,f=0.:c+np.outer(np.cos(a)*r,X)+np.outer(np.sin(a)*r,Y)+np.outer(np.broadcast_to(f,np.shape(a)),F)
        for lod,seg in((0,7),(1,4),(2,3)): stem(T,lod,[(0,-.05,0),(.02,.7,-.02),(0,1.45,-.03),(0,H-.05,.0),c-F*.02],[.034,.030,.026,.024,.03],seg,(.45,.85),LEAF)
        # leaves like hearts
        n=8; q=np.arange(n)*2.39996+s; y=np.linspace(.40,1.55,n); z=np.linspace(.44,.27,n); A=ring(q,.03,y); M=ring(q,.14,y+.08); B=ring(q,.14+z,y-.10); blades(T,0,A,M,.03,0,LEAF,(.5,.6),.02); blades(T,0,M,B,z*.86,.07,LEAF,(.55,1.0),.05,None,.34,-.10); k=np.arange(0,n,2); blades(T,1,A[k],B[k],z[k]*1.05,.08,LEAF,(.55,1.0),.05,None,.45); blades(T,2,A[::3],B[::3],z[::3]*1.2,.08,LEAF,(.5,.9),0)
        # the face: two rings of petals around seeds that grow darker toward the middle
        for m,r,w,f,l in((17,.345,.105,-.015,(.72,.98)),(17,.30,.085,.012,(.85,1.14))): q=around(m,g,.18)+f*9; blades(T,0,at(q,.12,f),at(q,r*g.uniform(.92,1.08,m),f+g.uniform(-.035,.045,m)),w,0,BLOOM,l,.04,F,.52,.12)
        q=around(9,g,.1); blades(T,0,at(q,.05,-.05),at(q,.20,-.03),.10,0,LEAF,(.5,.8),.02,-F)
        def disc(lod,seg,P):
            a=np.arange(seg)/seg*TAU; v=np.concatenate([at(a,r,f) for r,f,_ in P]+[(c+F*P[-1][1]*1.05)[None]]); l=np.concatenate([np.full(seg,x)*(1+.16*(np.arange(seg)%2)) for *_,x in P]+[[P[-1][2]*.8]]); I=np.arange(len(P)*seg).reshape(-1,seg); f=[np.stack([I[:-1],np.roll(I,-1,1)[:-1],I[1:]],-1).reshape(-1,3),np.stack([np.roll(I,-1,1)[:-1],np.roll(I,-1,1)[1:],I[1:]],-1).reshape(-1,3),np.stack([I[-1],np.roll(I[-1],-1),np.full(seg,len(v)-1)],1)]; T.add(lod,v,unit(F+(v-c)*2),np.stack([l,0*l+WOOD,0*l],1),np.concatenate(f))
        disc(0,16,[(.155,.0,.55),(.150,.030,1.10),(.110,.048,.95),(.070,.046,.62),(.035,.038,.42)]); disc(1,8,[(.15,.035,.95),(.08,.05,.5)]); disc(2,5,[(.14,.05,.6)])
        for lod,m,r0,r1 in((1,22,.35,.24),(2,8,.38,.27)): a=np.arange(m)/m*TAU; v=np.concatenate([at(a,np.where(np.arange(m)%2==0,r0,r1)),(c-F*.01)[None]]); i=np.arange(m); T.add(lod,v,np.tile(unit(F+UP*1.1),(m+1,1)),np.stack([np.r_[np.where(np.arange(m)%2==0,1.06,.92),.85],np.full(m+1,BLOOM),np.full(m+1,.03)],1),np.stack([i,(i+1)%m,0*i+m],1))
KINDS=['wheat_0','wheat_1','stubble','shock','lavender_0','lavender_1','cabbage','cabbage_red','pumpkin_0','pumpkin_1','pumpkin_2','bean_0','bean_1','sunflower_0','sunflower_1']
def models(): wheat(); stubble(); lavender(); cabbage('cabbage','cabbage'); cabbage('cabbage_red','cabbage_red'); pumpkins(); beans(); sunflowers(); assert [T.name for T in Tree.all]==KINDS
# ---- sown in rows
def workers():
    # where people stand in the rows (folk.py)
    got={}
    for a,i,l in re.findall(r'rows\((FIELDS|SOUTH)\[(\d+)\],(\(\(.*?\)\))',open(os.path.join(D,'folk.py'),encoding='utf8').read()): got.setdefault(int(i)+(10 if a=='SOUTH' else 0),[]).extend(eval(l))
    return got
def sow():
    head=[]; raw=[]; people=workers(); total=0
    for i,(fx,fz,w,d,yaw,kind) in enumerate(G.FIELDS):
        g=np.random.default_rng(200+i); a=math.radians(yaw); C,S=math.cos(a),math.sin(a)
        gx,gz,jx,jz,edge={'wheat':(.98,.60,.04,.03,1.0),'stubble':(.98,.78,.06,.03,1.0),'lavender':(.62,1.30,.04,.05,1.2),'cabbage':(1.0,1.08,.07,.06,1.2),'pumpkin':(1.45,1.6,.20,.20,1.4),'beans':(1.25,1.65,.05,.05,1.3),'sunflower':(.78,1.12,.09,.08,1.2)}[kind]
        nu,nv=int((w-2*edge)/gx),int((d-2*edge)/gz); U,W=np.meshgrid((np.arange(nu+1)-nu/2)*gx,(np.arange(nv+1)-nv/2)*gz); R,_=np.mgrid[:nv+1,:nu+1]; u,v,row=U.ravel()+g.normal(0,jx,U.size),W.ravel()+g.normal(0,jz,U.size),R.ravel(); n=len(u); keep=g.uniform(size=n)<{'wheat':1,'stubble':.97,'lavender':.995,'cabbage':.97,'pumpkin':.95,'beans':.98,'sunflower':.97}[kind]
        patch=G.noise(u+fx,v+fz,7.,300+i); turn=g.uniform(0,TAU,n); h=g.uniform(.90,1.10,n)*(.86+.28*patch); wide=g.uniform(.92,1.08,n); k=np.zeros(n,int)
        if kind=='wheat': k=g.integers(0,2,n); turn=np.where(g.uniform(size=n)<.5,0,math.pi); h=g.uniform(.95,1.05,n)*(.90+.26*patch); wide=np.ones(n); keep&=~np.isin(row,[round(nv*q)+e for q in(.3,.72) for e in(0,3)])       # the tracks of a cart
        elif kind=='stubble': k[:]=2; turn=np.where(g.uniform(size=n)<.5,0,math.pi)
        elif kind=='lavender': k=4+g.integers(0,2,n)
        elif kind=='cabbage': k=np.where(np.abs(row%7-3)<1,7,6); wide=h*g.uniform(.95,1.1,n)
        elif kind=='pumpkin': k=8+g.choice(3,n,p=(.26,.24,.50)); wide=h*g.uniform(.95,1.2,n)
        elif kind=='beans': k=11+g.integers(0,2,n)
        elif kind=='sunflower':
            # others look at the sun. These look at the tower, or it would only ever see their backs
            t=V(-fx,0,-fz); k=13+g.integers(0,2,n); turn=math.atan2(t[0],t[2])-a+g.normal(0,.20,n); h=g.uniform(.90,1.10,n)*(.84+.32*patch)
        for x,y in people.get(i,()): keep&=np.hypot(u-x*w,v-y*d)>(.75 if kind in('beans','sunflower','pumpkin') else .5)
        u,v,turn,h,wide,k,patch=[q[keep] for q in(u,v,turn,h,wide,k,patch)]
        if kind=='stubble':
            m,q=int((w-4)/4.4),int((d-4)/4.2); A,B=np.meshgrid((np.arange(m+1)-m/2)*4.4,(np.arange(q+1)-q/2)*4.2); A,B=A.ravel()+g.normal(0,.3,A.size),B.ravel()+g.normal(0,.3,A.size); far=np.array([np.hypot(u-x,v-y)>.62 for x,y in zip(A,B)]).all(0); ok=np.ones(len(A),bool)
            for x,y in people.get(i,()): ok&=np.hypot(A-x*w,B-y*d)>1.1
            A,B=A[ok],B[ok]; o=len(A); u,v,turn,h,wide,k,patch=[np.concatenate([q[far],e]) for q,e in((u,A),(v,B),(turn,g.uniform(0,TAU,o)),(h,g.uniform(.95,1.12,o)),(wide,g.uniform(.95,1.1,o)),(k,np.full(o,3)),(patch,np.full(o,.5)))]
        # upright, but their feet follow the slope
        X,Z=fx+u*C+v*S,fz-u*S+v*C; turn=turn+a; c,s=np.cos(turn)*wide,np.sin(turn)*wide; hx,hz=G.slope(X,Z); y=G.height(X,Z)+.13; o=0*X
        lot=np.stack([np.clip(.5+(patch-.5)*.9+g.normal(0,.12,len(u)),0,1),o,g.uniform(size=len(u)),np.clip(.5+(patch-.5)*.8+g.normal(0,.16,len(u)),0,1)],1); low=np.isin(k,(0,1,2)).astype(float)
        M=np.stack([c,o,s,X,(c*hx-s*hz)*low,h,(s*hx+c*hz)*low,y,-s,o,c,Z],1); M=np.concatenate([M,lot],1).astype('f4')
        for j in np.unique(k): m=k==j; head.append([int(j),i,0,int(m.sum())]); raw.append(M[m].tobytes()); total+=int(m.sum())
    json.dump(head,open(os.path.join(O,'crops.json'),'w')); open(os.path.join(O,'crops.bin'),'wb').write(b''.join(raw)); print('CROPS',total,'in',len(head),'groups')
if __name__=='__main__': models(); trees.write('crop_models'); sow()
