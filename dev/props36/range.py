# The mountains around the valley, one piece of land all the way round (54 in TECHNICAL.md). Only numpy.
#   range.py          shapes them, writes out_slim/range.* and range_tops.bin for dev/land112.gd (-- range); called by dev/land.sh
#   PEAKS             where each one stands: compass angle, meters from the tower, height above the valley, radius, arms
# What nobody can see from the tower, the backs of all of them, is left out.
import os,sys,json,math
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,D); import terrain as G; from sectors import slice_of
O=os.path.join(D,'out_slim'); STEP=2.4; N=1100; HALF=STEP*N/2           # HALF also in room/land.gdshaderinc and room/land_shadow.gd (RANGE_HALF)
INNER=440.; OUTER=1290.; EYE=74.; sm=G.sm
# The first is the Mountain, right behind the village. It has a letter to its name ("I am the one on the left").
PEAKS=[(-8,800,372,280,5),(-16,850,205,165,4),(1.5,850,248,200,4),(2,640,118,115,3),(-13.5,655,104,110,4),
 (9,760,206,185,4),(17,900,270,230,5),(12,600,92,110,3),(26,800,214,170,4),(24,650,120,110,3),(33,960,262,220,5),(44,820,232,190,4),(47,650,140,125,4),(56,900,262,230,5),(58,660,118,125,3),(67,760,196,180,4),(76,930,276,240,5),(79,650,126,120,4),(86,800,172,150,4),(93,1080,250,230,4),(103,800,190,170,4),(107,640,118,125,3),(114,930,270,240,5),(122,700,170,165,4),
 (134,860,256,230,5),(144,690,152,150,4),(155,900,246,220,4),(166,720,176,165,4),(177,930,282,240,5),(188,700,150,150,3),(199,860,232,215,4),(210,690,160,150,4),(221,900,270,235,5),(233,720,178,165,4),(244,900,252,225,4),(255,700,158,155,4),
 (266,880,262,230,5),(276,700,150,145,3),(285,860,238,205,4),(295,690,140,135,4),(303,900,250,215,5),(313,720,164,150,3),(322,900,150,170,4),(329,700,74,115,3),(334,930,112,150,4),(341,690,70,105,4)]
rng=np.random.default_rng(41)
PEAKS=[p if i<5 or p[0]>318 else (p[0]+rng.uniform(-2,2),p[1]*rng.uniform(.96,1.06),p[2]*rng.uniform(.76,1.22),p[3]*rng.uniform(.9,1.25),p[4]) for i,p in enumerate(PEAKS)]
for i in range(30): PEAKS.append((i*12+rng.uniform(-3,3),rng.uniform(1100,1180),rng.uniform(215,300)*(.55 if 318<(i*12)%360<345 else 1),rng.uniform(200,250),4))
FALLS=[(334.,-476.),]                                                                # where the river comes down, see falls()
def blur(a,s):
    r=int(s*3+1); k=np.exp(-(np.arange(-r,r+1)/s)**2/2); k/=k.sum(); f=lambda v:np.convolve(np.pad(v,r,'edge'),k,'valid'); return np.apply_along_axis(f,1,np.apply_along_axis(f,0,a))
def noise2(x,z,size,s): return G.noise(x,z,size,s)*2-1
def erode(H,want,step,times,k,back,seed,talus=1.25):
    # rain: every drop runs to the lowest neighbor, and the more come together the deeper they cut (stream power). `want` pulls the
    # mountain back to its shape, or it would be washed away; what gets too steep crumbles. This is what makes ridges sharp and valleys branch.
    n,m=H.shape; me=np.arange(n*m); r=np.random.default_rng(seed); far=[(j,i,step*math.hypot(i,j)) for j in(-1,0,1) for i in(-1,0,1) if i or j]; still=(want<=.4)
    edge=np.zeros((n,m),bool); edge[[0,-1]]=True; edge[:,[0,-1]]=True; still|=edge; still=still.ravel(); A=None
    for t in range(times):
        best=np.zeros((n,m)); to=me.reshape(n,m).copy(); run=np.full((n,m),step); luck=r.uniform(.72,1.28,(8,n,m))
        for q,(j,i,l) in enumerate(far):
            d=np.zeros((n,m)); c=H[1:-1,1:-1]-H[1+j:n-1+j,1+i:m-1+i]; d[1:-1,1:-1]=c/l*luck[q][1:-1,1:-1]; w=(d>best)&(d>0); best[w]=d[w]; to[w]=(me.reshape(n,m)+j*m+i)[w]; run[w]=l
        to=to.ravel(); to[still]=me[still]; run=run.ravel(); depth=(to!=me).astype(np.int32); p=to.copy()
        while True:
            more=depth[p]
            if not more.any(): break
            depth=depth+more; p=p[p]
        o=np.argsort(depth,kind='stable'); cut=np.searchsorted(depth[o],np.arange(depth.max()+2)); A=np.full(n*m,step*step); h=H.ravel().copy()
        for l in range(depth.max(),0,-1): g=o[cut[l]:cut[l+1]]; np.add.at(A,to[g],A[g])
        F=k*np.minimum(A,60000.)**.46/run
        for l in range(1,depth.max()+1): g=o[cut[l]:cut[l+1]]; h[g]=(h[g]+F[g]*h[to[g]])/(1+F[g])
        H=h.reshape(n,m); H=H+(want-H)*back
        for _ in range(2):
            for ax in(0,1):
                d=np.diff(H,axis=ax); e=np.sign(d)*np.maximum(np.abs(d)-talus*step,0)*.25
                if ax==0: H[:-1]+=e; H[1:]-=e
                else: H[:,:-1]+=e; H[:,1:]-=e
    return H,A.reshape(n,m)
def beds(H,X,Z,thick,much,seed):
    # layers of hard rock that lean a little: walls where they break off, ledges between them
    lean=X*.10-Z*.06+noise2(X,Z,170,seed)*30+noise2(X,Z,46,seed+1)*7; q=(H+lean)/thick; f=q-np.floor(q); g=sm(.52,.94,f)*.86+f*.14; return H+(g-f)*thick*much
ICE=[(-66,-772,118.)]                                                                 # glaciers: where one begins and how low it reaches; another is at the end of the stream
def build():
    g=(np.arange(N)+.5)*STEP-HALF; X,Z=np.meshgrid(g,g); R=np.hypot(X,Z); wx=X+noise2(X,Z,150,31)*30+noise2(X,Z,60,32)*12; wz=Z+noise2(X,Z,150,33)*30+noise2(X,Z,60,34)*12
    B=np.zeros_like(X); K=11.
    for i,(a,d,h,r,arms) in enumerate(PEAKS):
        a=math.radians(a); px,pz=math.sin(a)*d,-math.cos(a)*d; ok=np.hypot(X-px,Z-pz)<r*1.6
        u,v=wx[ok]-px,wz[ok]-pz; q=np.hypot(u,v); t=np.arctan2(u,v); ph=G._hash(np.array(i*3.1),np.array(7.),2)*math.tau
        arm=np.abs(np.cos((t+ph+.35*np.sin(t*2+i)+q*.0016)*arms/2))**1.6; e=q/(r*(.80+.42*(1-arm)))          # ridges reach out like fingers
        c=np.clip(1-np.sqrt(e*e+.0009)+.03,0,1); y=h*(.62*c**1.75+.38*c**1.05)
        B[ok]=np.logaddexp(B[ok]/K,y/K)*K
    # ridges that sag from one to the next, so that they are a range and not a row of cones
    C=[(math.sin(math.radians(a))*d,-math.cos(math.radians(a))*d,h,r) for a,d,h,r,_ in PEAKS]
    for i,p in enumerate(C):
        for j,q in sorted(((j,q) for j,q in enumerate(C) if j!=i),key=lambda o:math.hypot(o[1][0]-p[0],o[1][1]-p[1]))[:3]:
            l=math.hypot(q[0]-p[0],q[1]-p[1])
            if l>330 or (j<i and l<250): continue
            t=np.clip(((wx-p[0])*(q[0]-p[0])+(wz-p[1])*(q[1]-p[1]))/l**2,0,1); e=np.hypot(wx-p[0]-t*(q[0]-p[0]),wz-p[1]-t*(q[1]-p[1])); top=(p[2]*(1-t)+q[2]*t)*(1-.50*np.sin(math.pi*t)**.8)*(1+.10*np.sin(t*l*.045+i)); ok=e<top*1.25
            c=np.clip(1-np.sqrt((e[ok]/(top[ok]*1.25))**2+.0009)+.03,0,1); B[ok]=np.logaddexp(B[ok]/K,top[ok]*(.6*c**1.7+.4*c)/K)*K
    B=np.maximum(B-K*.7,0)
    away=G.shore(X,Z); away=np.minimum(away,G.near(X,Z,LINE[:len(_ext)+3],150.)[0]-13); src=(X>250)&(Z<-300)                      # the way of the river stays open
    k=sm(INNER,INNER+120,R+noise2(X,Z,90,36)*26); _,at_,_=G.near(X,Z,LINE,150.); behind=sm(4,40,np.interp(at_,np.arange(len(LINE)),ALONG)); open_=np.where(src,sm(6,80-46*behind,away),sm(14,120,away)*(1-0)+(1-sm(14,120,away))*sm(620,700,R)); B=B*k*open_
    # first the great valleys on a grid half as fine, then the gullies
    rough=sm(8,70,B); up2=lambda a:np.kron(a,np.ones((2,2))); b2=B.reshape(N//2,2,N//2,2).mean((1,3)); x2,z2=X[::2,::2],Z[::2,::2]; r2=sm(4,50,b2)
    want=b2+((.42-np.abs(noise2(x2,z2,96,38)))*58+(.42-np.abs(noise2(x2,z2,41,39)))*34*(.5+sm(80,240,b2))+noise2(x2,z2,17,40)*8)*r2; H,_=erode(want.copy(),want,STEP*2,60,.034,.018,3,1.6)
    H=blur(up2(H),1.1); H=np.where(B>.3,H,B); want=H+((.42-np.abs(noise2(wx,wz,27,42)))*13+(.42-np.abs(noise2(X,Z,11,43)))*4)*rough*(.55+.6*sm(70,230,H)); H,A=erode(want.copy(),want,STEP,14,.045,.04,4,2.3)
    strong=np.clip(.35+noise2(X,Z,140,45)*.9,.12,1)*sm(45,110,H); H=beds(H,X,Z,31,.80*strong,46); H=beds(H,X,Z,11,.55*np.clip(strong+.2*noise2(X,Z,50,48),0,1),49); H=np.maximum(H-3*rough,0)
    wet=blur(np.log1p(A/(STEP*STEP)),1.2); cut=-np.clip((wet-1.2)/3.4,0,1)*rough
    ground=G.height(X,Z); lift=sm(0,14,H); T=np.where(H>.01,ground*(1-.5*sm(20,90,H))+H,ground)-1.6*(1-lift)
    T,cliff=falls(X,Z,T,away)
    T=blur(T,.42); return X,Z,R,T,ground,cut,cliff
# The river comes out of a high valley and falls into this one: a step across its way, the lower part of which is open
LIP=50.
TOP=[(530,-812),(512,-762),(490,-706)]                                                # beyond the river's own line: where the ice begins, up to a peak
_ext=G.spline(TOP+[G.RIVER[0]],6.)[:-1]; LINE=np.concatenate([_ext,G._R]); LIP_AT=G.near(np.array([FALLS[0][0]]),np.array([FALLS[0][1]]),LINE)[1][0]
_seg=np.concatenate([[0],np.cumsum(np.hypot(*np.diff(LINE,axis=0).T))]); _lip=np.interp(LIP_AT,np.arange(len(LINE)),_seg); ALONG=_lip-_seg       # meters upstream of the edge for every point of it
# how high the water stands so many meters upstream, and half its width: a pool, three cascades with quiet stretches between, the snout of the ice
LEVEL=[(-60,50),(16,50),(50,50.4),(55,57),(63,58),(69,66),(96,69),(103,79),(109,80.5),(119,93),(138,95.5),(143,101),(176,104.5),(ICE_AT:=192,110),(240,146),(300,186),(360,222),(420,250)]
WIDE=[(-60,5),(15,4.6),(24,6.5),(40,7.5),(50,3.0),(58,3.6),(68,2.4),(82,4.2),(96,2.2),(106,2.8),(118,1.9),(130,3.4),(142,1.8),(160,2.6),(192,1.6)]
_d=np.gradient(LINE,axis=0); _d/=np.linalg.norm(_d,axis=1)[:,None]; _o=(np.sin((ALONG-52)*.066)*12+np.sin((ALONG-52)*.151+.6)*5)*sm(52,84,ALONG)*sm(215,175,ALONG); LINE=LINE+_o[:,None]*np.stack([-_d[:,1],_d[:,0]],1)      # it winds
of=lambda L,s:np.interp(s,[p[0] for p in L],[p[1] for p in L])
def falls(X,Z,T,away):
    side,at,_=G.near(X,Z,LINE,150.); past=np.interp(at,np.arange(len(LINE)),ALONG); past=np.where(side<149,past,-999.)
    w=sm(78,26,side); rim=noise2(X,Z,22,61)*5+np.maximum(side-10,0)*.20*np.sin(side*.09+1.4)*.9; e=np.maximum(side-of(WIDE,past),0)
    step=sm(-1.5,9.5,past+rim)*.60+sm(9,17,past+rim)*.40; crag=(.45-np.abs(noise2(X,Z,19,63)))*17+(.45-np.abs(noise2(X,Z,8,64)))*8
    ice=sm(ICE_AT-3,ICE_AT+10,past)*sm(38,24,side+noise2(X,Z,17,65)*5); level=of(LEVEL,past); bank=sm(0,30,e)*22+sm(10,68,e)*26+(crag.clip(0)+3)*sm(.5,12,e); swell=4*(1-(side/34.)**2).clip(0)+noise2(X,Z,26,66)*3
    bed=level+bank*(1-ice)+swell*ice+ice*sm(22,40,side)*9-2.6*(1-sm(-1.,1.6,side-of(WIDE,past)))*(1-ice); wall=G.WATER-2.5+(bed-G.WATER+2.5)*step+crag*.45*sm(9,24,side)*step*(1-step)*4
    inside=w*sm(-26,6,past+rim)*(side<90); inside=np.where(past>-40,inside,0)
    T=np.where(inside>0,np.maximum(T*(1-inside)+wall*inside,np.where(side>16,T*(1-sm(12,45,past)*(1-sm(16,60,side))),-9)),T)
    # the glacier on the Mountain: it fills its valley, bulges, and ends in a steep snout
    for L in ICE:
        soft=blur(T,3.); g=lambda a,x,z:float(bil(a,x,z)); sx,sz=np.gradient(soft,STEP,axis=1),np.gradient(soft,STEP,axis=0); P=[(L[0],L[1])]; way=np.array([0.,1.])
        while g(soft,*P[-1])>L[2] and len(P)<90:                                       # it follows the valley that is there
            v=-np.array([g(sx,*P[-1]),g(sz,*P[-1])]); v/=np.hypot(*v)+1e-6; way=way*.72+v*.28; way/=np.hypot(*way); P.append(tuple(np.array(P[-1])+way*5))
        P=np.array(P); print('ICE',len(P),P[0],P[-1]); d,k,_=G.near(X,Z,P,120.); t=k/(len(P)-1); h=np.array([bil(T,p[0],p[1]) for p in P]); h=np.convolve(np.pad(h,6,'edge'),np.ones(13)/13,'valid'); h=np.minimum.accumulate(h); r=10+9*np.sin(np.clip(t*1.1,0,1)*math.pi)+noise2(X,Z,21,67)*6
        top=np.interp(k,np.arange(len(P)),h)+1+3.5*(1-(d/r)**2)-13*sm(.90,1.,t)+noise2(X,Z,24,68)*2.5; m=sm(r+9,r-3,d)*(d<119); T=T*(1-m)+top*m; ice=np.maximum(ice,m*sm(1.,.95,t)*sm(.16,.42,t))
    global FROZEN; FROZEN=ice
    return T,inside*sm(85,35,side)*sm(60,20,past)
def bil(F,x,z):
    u=np.clip((x+HALF)/STEP-.5,0,N-1.001); v=np.clip((z+HALF)/STEP-.5,0,N-1.001); i,j=u.astype(int),v.astype(int); u,v=u-i,v-j; return (F[j,i]*(1-u)+F[j,i+1]*u)*(1-v)+(F[j+1,i]*(1-u)+F[j+1,i+1]*u)*v
def up(v,T):
    n=np.cross(v[T[:,1]]-v[T[:,0]],v[T[:,2]]-v[T[:,0]])[:,1]; T=T.copy(); T[n>0]=T[n>0][:,::-1]; return T
def main():
    X,Z,R,T,ground,cut,cliff=build(); gx=np.gradient(T,STEP,axis=1); gz=np.gradient(T,STEP,axis=0); near=T-blur(T,5.); wide=T-blur(T,16.)
    A=1720; rs=[INNER]
    while rs[-1]<OUTER: rs.append(rs[-1]+3.0*(rs[-1]/INNER)**.75)
    rs=np.array(rs); th=np.arange(A)/A*math.tau; RR,TH=np.meshgrid(rs,th); x,z=np.sin(TH)*RR,-np.cos(TH)*RR; y=bil(T,x,z); gy=bil(ground,x,z)
    ang=np.arctan2(y-EYE,RR); top=np.maximum.accumulate(ang,1); vis=ang>top-math.radians(1.3)
    for s in(1,2,3): vis=vis|np.roll(vis,s,0)|np.roll(vis,-s,0)
    vis[:,1:]|=vis[:,:-1].copy(); vis[:,:-1]|=vis[:,1:].copy(); vis&=(y>gy-2.2)
    I=np.arange(x.size).reshape(x.shape); a,b=I[:,:-1],I[:,1:]; c,d=np.roll(I,-1,0)[:,:-1],np.roll(I,-1,0)[:,1:]; Y=y.ravel()
    F1=np.stack([a,b,d],-1).reshape(-1,3); F2=np.stack([a,d,c],-1).reshape(-1,3); alt=(np.abs(Y[a]-Y[d])>np.abs(Y[b]-Y[c])).ravel(); F1[alt]=np.stack([a,b,c],-1).reshape(-1,3)[alt]; F2[alt]=np.stack([b,d,c],-1).reshape(-1,3)[alt]
    F=np.concatenate([F1,F2]); F=F[vis.ravel()[F].all(1)]
    v=np.stack([x.ravel(),Y,z.ravel()],1); n=np.stack([-bil(gx,x,z).ravel(),np.ones(x.size),-bil(gz,x,z).ravel()],1); n/=np.linalg.norm(n,axis=1)[:,None]
    crest=np.clip(.5+bil(near,x,z)*.085+bil(wide,x,z)*.022,0,1).ravel(); gully=np.clip(-bil(cut,x,z),0,1).ravel(); stone=np.clip(bil(cliff,x,z),0,1).ravel(); ice=np.clip(bil(FROZEN,x,z),0,1).ravel()*.8
    F=up(v,F); q=v[F].mean(1); S=np.array([slice_of(a,b) for a,b in zip(q[:,0],q[:,2])]); head=[]; out=[]
    for s in range(8):
        use,t=np.unique(F[S==s],return_inverse=True); head.append(['valley_range_s%d'%s,'res://materials/valley_range.tres',len(use),t.size]); out+=[v[use].astype('f4').tobytes(),n[use].astype('f4').tobytes(),np.stack([crest[use],gully[use],stone[use],ice[use]],1).astype('f4').tobytes(),np.stack([x.ravel()[use],z.ravel()[use]],1).astype('f4').tobytes(),t.astype('u4').tobytes()]
    # the water: a ribbon from the ice down to the river, and sheets of spray before the foot, seen from the tower. UV is across and meters
    # below the edge (negative: upstream). Paint: red how high, green how steep, blue 1 for spray, .8 for the rainbow in it.
    def lump(s,c,r,lot):
        # a boulder that joins the mountains of slice s
        a=[];q=[]; n0=head[s][2]
        for i in range(10):
            for j in range(17): t,p=math.pi*i/9,math.tau*j/16; a.append((math.sin(t)*math.cos(p),math.cos(t),math.sin(t)*math.sin(p)))
        a=np.array(a); k=.55+.80*G.noise(a[:,0]*1.2+lot,a[:,2]*1.2+a[:,1]*1.1,1.,71)+.16*G.noise(a[:,0]*3+a[:,1]*2,a[:,2]*3+lot,1.,72); p=c+a*k[:,None]*np.array(r); g=np.zeros_like(p)
        for i in range(9):
            for j in range(16): u=i*17+j; q+=[(u,u+17,u+1),(u+1,u+17,u+18)]
        q=np.array(q); n=np.cross(p[q[:,1]]-p[q[:,0]],p[q[:,2]]-p[q[:,0]]); q[(n*(p[q].mean(1)-c)).sum(1)>0]=q[(n*(p[q].mean(1)-c)).sum(1)>0][:,::-1]; np.add.at(g,q.ravel(),np.repeat(np.cross(p[q[:,2]]-p[q[:,0]],p[q[:,1]]-p[q[:,0]]),3,0)); n=np.where((g*a).sum(1)[:,None]<0,-g,g)+a*1e-3; n/=np.linalg.norm(n,axis=1)[:,None]
        b=s*5; m=len(p); add=[p.astype('f4'),n.astype('f4'),np.tile(np.array([.62,.2,.8,0],'f4'),(m,1)),np.tile(np.array([c[0],c[2]],'f4'),(m,1)),(q+n0).astype('u4')]
        for i in range(5): out[b+i]+=add[i].tobytes()
        head[s][2]+=m; head[s][3]+=q.size
    past=np.concatenate([np.linspace(-10,46,96)[:-1],np.linspace(46,ICE_AT+4,120)]); k=np.arange(len(LINE)); at=np.interp(-past,-ALONG,k); cx,cz=np.interp(at,k,LINE[:,0]),np.interp(at,k,LINE[:,1]); sm3=lambda a:np.convolve(np.pad(a,2,'edge'),np.ones(5)/5,'valid'); cx,cz=sm3(cx),sm3(cz)
    dx,dz=np.gradient(cx),np.gradient(cz); l=np.hypot(dx,dz); sx,sz=-dz/l,dx/l; on=np.maximum(bil(T,cx,cz)+.7,G.WATER+.25); level=of(LEVEL,past)+.1; out_=-np.array(FALLS[0])/np.hypot(*FALLS[0])*3.2; cy=np.where(past>16,level,np.minimum(on,level+.4)); cy=np.maximum.accumulate(np.maximum(cy,G.WATER+.25)); cy=np.convolve(np.pad(cy,5,'edge'),np.ones(11)/11,'valid')
    lean=sm(19,14,past)*sm(-3,3,past); cx=cx+out_[0]*lean; cz=cz+out_[1]*lean       # clear of the wall behind it
    run=np.concatenate([[0],np.cumsum(np.sqrt(np.diff(cx)**2+np.diff(cz)**2+np.diff(cy)**2))]); lip=np.interp(14.,past,run); fallen=lip-run; steep=np.clip(np.gradient(cy)/np.maximum(np.gradient(run),1e-3),0,1); steep=np.convolve(np.pad(steep,2,'edge'),np.ones(5)/5,'valid')
    wide=np.where(past<17,5.2+3.0*(1-sm(G.WATER+8,LIP*.75,cy)),of(WIDE,past)+.7)+.7*np.sin(run*.13); wide=np.convolve(np.pad(wide,3,'edge'),np.ones(7)/7,'valid'); U=np.linspace(-1,1,15); V=[];uv=[];C=[];W2=[]
    for a in range(len(past)):
        for u in U:
            x1,z1=cx[a]+sx[a]*u*wide[a],cz[a]+sz[a]*u*wide[a]; y1=cy[a]+.5*(1-u*u) if past[a]<16 else cy[a]+.35*steep[a]*(1-u*u)
            V.append((x1,y1,z1)); uv.append((u*.5+.5,fallen[a])); C.append((min(cy[a]/LIP,1),steep[a],0,.5)); W2.append((x1,z1) if past[a]>20 else FALLS[0])
    for a,b,r in((-.34,4.,1.7),(.40,20.,1.7),(-.28,33.,2.0)):                            # ROCKS in room/falls.gdshader
        i=int(np.argmin(np.abs(np.array(fallen)-b))); c=np.array([cx[i]+sx[i]*a*wide[i],cy[i]-.2,cz[i]+sz[i]*a*wide[i]]); lump(slice_of(c[0],c[2]),c+np.array([.5,0,-.7])*1.2,(r*1.5,r*.95,r*1.3),b)
    for i,s0 in enumerate((20,23,27,33,41,47,19,57,63,88,99,112)):                       # around the pool and along the stream
        e=-1 if i%2 else 1; j=int(np.searchsorted(past,s0)); w=wide[j]+rng.uniform(-.3,.9); r=rng.uniform(1.1,2.3); c=np.array([cx[j]+sx[j]*e*w,cy[j]-.35,cz[j]+sz[j]*e*w]); lump(slice_of(c[0],c[2]),c,(r*1.7,r*.85,r*1.4),i*3.3)
    m=len(U); Q=[(a*m+b,a*m+b+1,a*m+m+b+1,a*m+m+b) for a in range(len(past)-1) for b in range(m-1)]; i=int(np.searchsorted(past,-1.)); foot=np.array([cx[i],cz[i]]); toward=-foot/np.hypot(*foot); right=np.array([-toward[1],toward[0]])
    def sheet(at,base,half,tall,blue,lot):
        n0=len(V)
        for h in range(9):
            for u in np.linspace(-1,1,13): p=at+toward*(3*(1-u*u))+right*u*half; V.append((p[0],base+h/8*tall,p[1])); uv.append((u*.5+.5,h/8)); C.append((0,lot,blue,.5)); W2.append(FALLS[0])
        Q.extend((n0+h*13+b,n0+h*13+b+1,n0+h*13+14+b,n0+h*13+13+b) for h in range(8) for b in range(12))
    sheet(foot+toward*1.5,-1,15,34,1.,.2); sheet(foot+toward*6-right*7,-1,24,22,1.,.5); sheet(foot+toward*11+right*8,-1,28,17,1.,.8)
    for q in(50,67,101,114): j=int(np.searchsorted(past,q-5)); sheet(np.array([cx[j],cz[j]])+toward*1,cy[j]-1,6,7,1.,q/200)
    sheet(foot+toward*13+right*4,-3,38,40,.8,0.)
    Q=np.array(Q); f=Q[:,[0,1,2,0,2,3]].reshape(-1,3); V=np.array(V)                 # in this order: the spray is drawn over the water
    head.append(['valley_falls','res://materials/valley_falls.tres',len(V),f.size]); out+=[V.astype('f4').tobytes(),np.tile(np.array([toward[0],0,toward[1]],'f4'),(len(V),1)).tobytes(),np.array(C,'f4').tobytes(),np.array(W2,'f4').tobytes(),f.astype('u4').tobytes(),np.array(uv,'f4').tobytes()]; print('FALLS edge at',cy[np.searchsorted(past,16.)].round(1),'foot',foot.round(1),'length',fallen[0].round(1),'to',fallen[-1].round(1))
    # clouds that cling to the high ones: sheets that face the tower, before the flank. Paint: red lot, green how high its peak
    V=[];uv=[];C=[];Q=[]; most=[p for p in PEAKS if p[2]>225 and p[1]<1000]
    for i,(a,d,h,r0,_) in enumerate(most):
        for e in range(2):
            a1=math.radians(a+(rng.uniform(4,8) if e else rng.uniform(-5,1))); d1=d-r0*(.62 if e else .42)-14; w=rng.uniform(95,165); t=w*rng.uniform(.27,.38); y=h*(rng.uniform(.40,.52) if e else rng.uniform(.56,.70)); c=np.array([math.sin(a1)*d1,y,-math.cos(a1)*d1]); right=np.array([math.cos(a1),0,math.sin(a1)]); n0=len(V); lot=rng.uniform()
            for j in(0,1):
                for u in(-1,1): V.append(c+right*u*w+np.array([0,(j*2-1)*t,0])); uv.append((u*.5+.5,j)); C.append((lot,h/400,0,.5))
            Q+=[(n0,n0+1,n0+3),(n0,n0+3,n0+2)]
    V=np.array(V); Q=np.array(Q); toward=-V/np.linalg.norm(V,axis=1)[:,None]
    head.append(['valley_scarves','res://materials/valley_scarves.tres',len(V),Q.size]); out+=[V.astype('f4').tobytes(),toward.astype('f4').tobytes(),np.array(C,'f4').tobytes(),V[:,[0,2]].astype('f4').tobytes(),Q.astype('u4').tobytes(),np.array(uv,'f4').tobytes()]
    json.dump(head,open(os.path.join(O,'range.json'),'w')); open(os.path.join(O,'range.bin'),'wb').write(b''.join(out)); print('RANGE',len(F),'triangles')
    T.astype('f4').tofile(os.path.join(O,'range_heights.bin')); u=(np.arange(1024)+.5)/1024*2*HALF-HALF; xx,zz=np.meshgrid(u,u); np.stack([bil(T,xx,zz),bil(ground,xx,zz)],-1).astype('f2').tofile(os.path.join(O,'range_tops.bin'))
    # how the skyline looks from the tower
    for k in range(0,360,10): m=(np.degrees(TH[:,0])>=k)&(np.degrees(TH[:,0])<k+10); print('%d:%.1f'%(k,np.degrees(ang[m].max())),end='  ')
    print('\nMAIN PEAK',Y.max().round(1),'at',v[Y.argmax()].round(1))
if __name__=='__main__': main()
