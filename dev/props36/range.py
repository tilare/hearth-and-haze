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
PEAKS=[(-8,800,372,280,5),(-16,850,205,165,4),(1.5,850,248,200,4),(-4,640,128,120,3),(-13.5,655,104,110,4),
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
def folds(x,z,gx,gz,size,seed):
    # gullies that run straight down the slope (gx,gz): waves across it, from the points of a grid nearby
    px,pz=x/size,z/size; ix,iz=np.floor(px),np.floor(pz); h=np.zeros_like(x); dx=np.zeros_like(x); dz=np.zeros_like(x); W=np.zeros_like(x)+1e-6; f=math.tau*.95
    for i in range(-1,3):
        for j in range(-1,3):
            cx,cz=ix+i,iz+j; ox=cx+.8*(G._hash(cx,cz,seed)-.5); oz=cz+.8*(G._hash(cx,cz,seed+1)-.5); vx,vz=px-ox,pz-oz; w=np.exp(-2.0*(vx*vx+vz*vz)); p=f*(vx*-gz+vz*gx)
            h+=w*np.cos(p); s=-w*np.sin(p)*f/size; dx+=s*-gz; dz+=s*gx; W+=w
    return h/W,dx/W,dz/W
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
    away=G.shore(X,Z); up=np.hypot(X-FALLS[0][0],Z-FALLS[0][1]); src=(X>250)&(Z<-300)                      # the way of the river stays open
    k=sm(INNER,INNER+120,R+noise2(X,Z,90,36)*26); _,at_,_=G.near(X,Z,G._R,150.); i0=G.near(np.array([FALLS[0][0]]),np.array([FALLS[0][1]]),G._R)[1][0]; behind=sm(4,40,(i0-at_)*6.); open_=np.where(src,sm(6,80-46*behind,away),sm(14,120,away)*(1-0)+(1-sm(14,120,away))*sm(620,700,R)); B=B*k*open_
    gx=np.gradient(B,STEP,axis=1); gz=np.gradient(B,STEP,axis=0); H=B.copy(); cut=np.zeros_like(B); rough=sm(8,70,B); amp=20.; size=118.
    for o in range(5):
        l=np.hypot(gx,gz); s=l/(l+.12); nx,nz=gx/np.maximum(l,1e-5)*s,gz/np.maximum(l,1e-5)*s; a,b,c=folds(X,Z,nx,nz,size,50+o*5); m=amp*rough*(.35+.65*s); H+=a*m; gx+=b*m*.9; gz+=c*m*.9; cut+=a*m/17.; amp*=.54; size*=.52
    H=np.maximum(H-6*rough,0)+(noise2(X,Z,34,37)*3+(.42-np.abs(noise2(wx,wz,72,38)))*24+(.42-np.abs(noise2(wx,wz,31,39)))*11+(.42-np.abs(noise2(wx,wz,14,40)))*4*sm(60,130,H))*rough
    ground=G.height(X,Z); lift=sm(0,14,H); T=np.where(H>.01,ground*(1-.5*sm(20,90,H))+H,ground)-1.6*(1-lift)
    T,cliff=falls(X,Z,T,away)
    T=blur(T,.75); return X,Z,R,T,ground,cut,cliff
# The river comes out of a high valley and falls into this one: a step across its way, the lower part of which is open
LIP=50.
def falls(X,Z,T,away):
    fx,fz=FALLS[0]; d=np.array([fx-300,fz+430]); 
    at=G.near(X,Z,G._R,150.); i0=int(G.near(np.array([fx]),np.array([fz]),G._R)[1][0]); past=(i0-at[1])*6.0      # meters upstream of the step
    side=at[0]; w=sm(78,26,side); rim=noise2(X,Z,22,61)*5+np.maximum(side-10,0)*.20*np.sin(side*.09+1.4)*.9
    step=sm(-1.5,9.5,past+rim)*.60+sm(9,17,past+rim)*.40; crag=(.45-np.abs(noise2(X,Z,19,63)))*17+(.45-np.abs(noise2(X,Z,8,64)))*6; bed=LIP+(sm(6,34,side)*24+sm(14,70,side)*22+crag*sm(6,20,side))+past.clip(0)*.16-3.2*(1-sm(3.0,8.0,side)); wall=G.WATER-2.5+(bed-G.WATER+2.5)*step+crag*.45*sm(9,24,side)*step*(1-step)*4
    inside=w*sm(-26,6,past+rim)*(side<90); inside=np.where(past>-40,inside,0); shore=np.where(past<8,1.,0)
    low=T; T=np.where(inside>0,np.maximum(low*(1-inside)+wall*inside,np.where(side>16,low,-9)),T); return T,inside*sm(85,35,side)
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
    crest=np.clip(.5+bil(near,x,z)*.085+bil(wide,x,z)*.022,0,1).ravel(); gully=np.clip(.5-bil(cut,x,z)*.42,0,1).ravel(); stone=np.clip(bil(cliff,x,z),0,1).ravel()
    F=up(v,F); q=v[F].mean(1); S=np.array([slice_of(a,b) for a,b in zip(q[:,0],q[:,2])]); head=[]; out=[]
    for s in range(8):
        use,t=np.unique(F[S==s],return_inverse=True); head.append(['valley_range_s%d'%s,'res://materials/valley_range.tres',len(use),t.size]); out+=[v[use].astype('f4').tobytes(),n[use].astype('f4').tobytes(),np.stack([crest[use],gully[use],stone[use],np.full(len(use),.5)],1).astype('f4').tobytes(),np.stack([x.ravel()[use],z.ravel()[use]],1).astype('f4').tobytes(),t.astype('u4').tobytes()]
    # the falls: a ribbon down the middle of the step, and a sheet of spray before its foot, seen from the tower. UV is across and
    # meters along; blue of the paint is 1 for the spray. Both move with the piece of land they belong to (second UV).
    i0=G.near(np.array([FALLS[0][0]]),np.array([FALLS[0][1]]),G._R)[1][0]; past=np.linspace(-9,44,90); k=np.arange(len(G._R)); at=i0-past/6; cx,cz=np.interp(at,k,G._R[:,0]),np.interp(at,k,G._R[:,1]); dx,dz=np.gradient(cx),np.gradient(cz); l=np.hypot(dx,dz); sx,sz=-dz/l,dx/l
    cy=np.maximum(bil(T,cx,cz)+.7,G.WATER+.25); along=np.concatenate([[0],np.cumsum(np.hypot(np.hypot(np.diff(cx),np.diff(cz)),np.diff(cy)))]); wide=5.2+2.6*(1-sm(G.WATER+8,LIP*.75,cy))+.7*np.sin(along*.13); U=np.linspace(-1,1,13); V=[];uv=[];C=[]
    for a in range(len(past)):
        for u in U: x1,z1=cx[a]+sx[a]*u*wide[a],cz[a]+sz[a]*u*wide[a]; V.append((x1,max(cy[a],float(bil(T,x1,z1))+.35)+.5*(1-u*u),z1)); uv.append((u*.5+.5,along[-1]-along[a])); C.append((cy[a]/LIP,0,0,.5))
    m=len(U); Q=[(a*m+b,a*m+b+1,a*m+m+b+1,a*m+m+b) for a in range(len(past)-1) for b in range(m-1)]; foot=np.array([cx[14],cz[14]]); toward=-foot/np.hypot(*foot); right=np.array([-toward[1],toward[0]]); n0=len(V)
    for h in range(9):
        for u in np.linspace(-1,1,13): p=foot+toward*(4+3*(1-u*u))+right*u*27; V.append((p[0],-1+h/8*27,p[1])); uv.append((u*.5+.5,h/8)); C.append((0,0,1,.5))
    Q+=[(n0+h*13+b,n0+h*13+b+1,n0+h*13+14+b,n0+h*13+13+b) for h in range(8) for b in range(12)]; Q=np.array(Q); f=np.concatenate([Q[:,[0,1,2]],Q[:,[0,2,3]]]); V=np.array(V)
    head.append(['valley_falls','res://materials/valley_falls.tres',len(V),f.size]); out+=[V.astype('f4').tobytes(),np.tile(np.array([toward[0],0,toward[1]],'f4'),(len(V),1)).tobytes(),np.array(C,'f4').tobytes(),np.tile(np.array(FALLS[0],'f4'),(len(V),1)).tobytes(),f.astype('u4').tobytes(),np.array(uv,'f4').tobytes()]; print('FALLS from',V[:n0,1].max().round(1),'foot',foot.round(1))
    json.dump(head,open(os.path.join(O,'range.json'),'w')); open(os.path.join(O,'range.bin'),'wb').write(b''.join(out)); print('RANGE',len(F),'triangles')
    T.astype('f4').tofile(os.path.join(O,'range_heights.bin')); u=(np.arange(1024)+.5)/1024*2*HALF-HALF; xx,zz=np.meshgrid(u,u); np.stack([bil(T,xx,zz),bil(ground,xx,zz)],-1).astype('f2').tofile(os.path.join(O,'range_tops.bin'))
    # how the skyline looks from the tower
    for k in range(0,360,10): m=(np.degrees(TH[:,0])>=k)&(np.degrees(TH[:,0])<k+10); print('%d:%.1f'%(k,np.degrees(ang[m].max())),end='  ')
    print('\nMAIN PEAK',Y.max().round(1),'at',v[Y.argmax()].round(1))
if __name__=='__main__': main()
