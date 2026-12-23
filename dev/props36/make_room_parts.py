# One mountain, as in make_room.py: ridges, a snow line. near takes the rock, snow the snow.
from hero import *
def peak(near,snow,mat,cx,cz,r,h,sd,has=True):
    rng=np.random.default_rng(sd); S=72; N=26; th=np.arange(S)/S*TAU; k=rng.integers(3,6); ph=rng.uniform(0,TAU,6); lean=rng.uniform(-.13,.13,2); rows=[]; H=[]
    for i in range(N+1):
        t=(i/N)**1.25; tw=ph[0]+.8*t
        ridge=1-np.abs(np.sin((th+tw+.35*np.sin(th*2+ph[1]))*k/2+ph[2])); fine=1-np.abs(np.sin(th*(k+4)+ph[3]+1.6*np.sin(t*7+ph[4])))
        rad=t*r*(1.02+.30*(ridge-.45)*sm(0,.30,t)+.10*(fine-.5)*sm(.1,.5,t)); prof=(1-t)**1.22*.97+.03*(1-t); carve=(.16*(ridge-.5)+.075*(fine-.5))*np.sin(math.pi*min(t*1.05,1))*1.0+.02*np.sin(th*9+t*31+ph[5])*sm(.05,.2,t)*(1-t)
        y=(prof+carve*(1-t)**.35)*h; P=np.stack([np.sin(th)*rad+lean[0]*r*(1-t),y,np.cos(th)*rad+lean[1]*r*(1-t)],1); rows.append(P.mean(0)[None] if i==0 else P); H.append(np.full(S,.4) if i==0 else fine*.5+ridge*.35)
    p=grid(rows,False,None,V(0,1,0)); 
    if p.n[:,1].sum()<0: p.n=-p.n; p.f=p.f[:,::-1]
    p.v=p.v+V(cx,-4,cz); lo=V(0,-4,0)
    yr=(p.v[:,1]-lo[1])/h; val=yr-.60+.26*(np.concatenate(H)-.45)+.05*wave(p.v,.05,sd%9)+.12*(p.n[:,1]-.6); val=val if has else val-9
    up,dn=clip(p.v,p.f,val); dst=near
    for tr,hero,m in((up,snow,'snow'),(dn,dst,mat)):
        if not tr: continue
        E=np.array([x for t3 in tr for x in t3]); A,B,s=E[:,0].astype(int),E[:,1].astype(int),E[:,2:3]; vv=p.v[A]*(1-s)+p.v[B]*s; nn=unit(p.n[A]*(1-s)+p.n[B]*s); key={}; ix=np.array([key.setdefault((min(a,b),max(a,b),round(float(z if a<=b else 1-z),6)) if a!=b else (a,a,0),len(key)) for a,b,z in zip(A,B,s[:,0])]); u=np.zeros(len(key),int); u[ix]=np.arange(len(ix)); f=ix.reshape(-1,3); f=f[(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2])]
        hh=(vv[u][:,1]-lo[1])/h; sh=np.concatenate(H); sh=(sh[A]*(1-s[:,0])+sh[B]*s[:,0])[u]; tn=(.80+.42*sh+.12*wave(vv[u],.035,sd%7))*(1 if m=='snow' else (.86+.30*hh)); hero.put(m,Piece(vv[u],nn[u],f,None,(0,1,0),'hill'),tint=np.minimum(tn,1.12) if m=='snow' else tn)
