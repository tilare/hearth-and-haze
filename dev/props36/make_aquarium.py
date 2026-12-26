# The bed of the aquarium: sand with ripples, pebbles, shells, and the sunken tower. Origin at the middle of the globe.
# fishing/fish.gd knows where the tower stands (TOWER) and how high the sand may come (FLOOR); the globe is .4925 inside
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
from sdf import *
exec(open(os.path.join(HERE,'dye.py')).read())
P='cream'; rng=np.random.default_rng(63); INSIDE=.4885
def col(h): return dye(P,h)
def grain(h,s=70,k=.3,seed=0): c=col(h); return lambda p:np.outer(1-k/2+k*noise3(p*s,seed),c)
TX,TZ=-.13,-.10
def height(x,z):
    # soft dunes, small ripples along them, a hollow washed out around the tower and a drift behind it
    x,z=np.asarray(x,float),np.asarray(z,float); y=-.306+.012*np.sin(x*9+1.2+z*3)+.009*np.sin(z*11-x*4+.6)
    way=x*.80+z*.60+.018*np.sin(x*14-z*17)+.010*np.sin(z*31+x*9); y=y+.0026*np.abs(np.sin(way*74))**.8*(.55+.45*np.sin(x*8-z*6))
    d=np.hypot(x-TX,z-TZ); y=y-.010*np.exp(-((d-.078)/.022)**2)+.012*np.exp(-((x-TX-.09)**2+(z-TZ-.07)**2)/.0040); return np.clip(y,-.332,-.280)
def outward_up(q): return float(q.n[:,1].mean())
def bed():
    T=Hero('aquarium_bed',group='aquarium'); N,M=180,64; g=np.arange(N)/N*TAU; s,c=np.sin(g),np.cos(g); rim=np.full(N,.385)
    for _ in range(12): rim=np.sqrt(INSIDE**2-height(s*rim,c*rim)**2)
    top=[np.array([[0,height(0,0),0]])]+[np.stack([s*rim*t,height(s*rim*t,c*rim*t),c*rim*t],1) for t in np.linspace(1/M,1,M)]; low=[]
    for t in(.88,.70,.48,.25): r=rim*t; low.append(np.stack([s*r,-np.sqrt(INSIDE**2-r*r),c*r],1))
    under=np.stack([s*rim,height(s*rim,c*rim),c*rim],1); q=grid(top,False,None,V(0,1,0)); base=grid([under]+low+[np.array([[0,-INSIDE,0]])],False,None,V(0,1,0))   # two sheets, or the edge is shaded dark and ragged
    sand,dark,pale=col('d3b27c'),col('a88452'),col('ead3a2')
    def tint(p):
        d=height(p[:,0],p[:,2]); e=.006; hollow=(height(p[:,0]+e,p[:,2])+height(p[:,0]-e,p[:,2])+height(p[:,0],p[:,2]+e)+height(p[:,0],p[:,2]-e))/4-d
        k=np.clip(hollow/.0016,-1,1); return (np.tile(sand,(len(p),1))*(1-np.abs(k))[:,None]+np.maximum(k,0)[:,None]*dark+np.maximum(-k,0)[:,None]*pale)*(.90+.20*noise3(p*160,2)*1+.10*noise3(p*12,5))[:,None]
    if outward_up(q)<0: q=Piece(q.v,-q.n,q.f[:,::-1],q.wear,q.axis,q.kind)
    T.put(P,q,(0,0,0),tint=tint); T.put(P,base,(0,0,0),tint=lambda p:np.tile(sand*.92,(len(p),1)))
    hues=('8d9aa0','a99a90','6f7c86','c2ad8c','8a7698','b98a58','5f7f7c')
    put=lambda x,z,r,h,k:T.put(P,stone((r*2,r*1.35,r*1.7),k,7,.9,.7),(x,float(height(x,z))+r*.28,z),(rng.uniform(-12,12),rng.uniform(0,360),rng.uniform(-12,12)),tint=grain(h,120,.4,k))
    n=0
    for x,z,big in((.20,.13,.034),(-.02,.24,.026),(.10,-.23,.030),(-.27,-.02,.024),(.30,-.06,.022)):
        put(x,z,big,hues[n%7],n+1); n+=1
        for _ in range(5): a=rng.uniform(0,TAU); d=big+rng.uniform(.010,.034); put(x+math.sin(a)*d,z+math.cos(a)*d,rng.uniform(.006,.013),hues[int(rng.integers(7))],n+1); n+=1
    for _ in range(14): a=rng.uniform(0,TAU); d=.33*math.sqrt(rng.random()); x,z=math.sin(a)*d,math.cos(a)*d; (put(x,z,rng.uniform(.004,.008),hues[int(rng.integers(7))],n+1) if math.hypot(x-TX,z-TZ)>.09 else None); n+=1
    # a scallop, a snail shell, a starfish
    def fan(u,v): a=(u-.5)*2.3; r=.030*v**.8*(1+.05*np.cos((u-.5)*46)*v); return V(math.sin(a)*r,.010*math.sin(v*2.3)+.0016*math.cos((u-.5)*46)*v,math.cos(a)*r)
    x,z=.06,.17; T.put(P,sheet(72,18,fan,(0,1,0),True),(x,float(height(x,z))+.003,z),(-14,40,6),tint=lambda p:np.stack([mix(col('f0d9c4'),col('d98a72'),sm(.4,1,abs(math.sin(r*230)))) for r in np.hypot(p[:,0],p[:,2])]))
    x,z=.20,-.02; w=[]; 
    for t in np.linspace(0,1,70): a=t*TAU*2.6; r=.016*(1-t)**.9; w.append((math.sin(a)*r,.006+.030*t,math.cos(a)*r))
    T.put(P,rope(w,lambda t:.0105*(1-t)**.9+.0012,90),(x,float(height(x,z))+.004,z),(62,-30,0),tint=lambda p:mix(np.tile(col('e2c9a0'),(len(p),1)),col('a8683f'),sm(.45,.8,noise3(p*150,4))))
    x,z=-.05,.30; y=float(height(x,z))+.0045
    for i in range(5): a=i*TAU/5+.3; T.put(P,rope([(0,.0015,0),(math.sin(a)*.013,.0012,math.cos(a)*.013),(math.sin(a+.12)*.026,-.0015,math.cos(a+.12)*.026)],lambda t:.0066*(1-t)**.7+.0018,14),(x,y,z),tint=grain('d9743f',260,.5,i))
    T.put(P,ball(.0072,(1,.7,1),16,10),(x,y+.001,z),tint=grain('e08a50',260,.5,9))
    tower(T); place('props/aquarium','Visual/Water/Bed','aquarium_bed')
def tower(T):
    # like the one it stands in, but it went down first
    R=rot(4,20,-7); O=V(TX,-.352,TZ); st=lambda m,q,p=(0,0,0),r=(0,0,0),tint=None:T.put(m,q,O+R@V(*p),R@(rot(*r) if isinstance(r,tuple) else r),tint=tint); W=('8c8a94','7a7884','9d968f','6d7480','a39ea6')
    rad=lambda y:np.interp(y,[0,.05,.27],[.064,.058,.051]); st(P,lathe([(0,0),(.058,0),(.052,.05),(.045,.272),(0,.272)],0,36),(0,0,0),tint=grain('4c4a55',80,.3))
    n=11; h=.0205
    for k in range(13):
        y=(k+.5)*h; r=rad(y)
        for i in range(n):
            a=(i+(k%2)*.5)/n*360; m=(a+180)%360-180
            if abs(m)<16 and .175<y<.232 or abs(m-10)<17 and y<.075: continue
            q=stone((TAU*r/n*.94,h*.93,.0125),k*n+i,5,.6,.7); st(P,q,(math.sin(math.radians(a))*(r-.0035),y,math.cos(math.radians(a))*(r-.0035)),(0,a,0),tint=lambda p,c=W[int(rng.integers(5))],k=k:mix(np.tile(col(c),(len(p),1)),col('5d8a5a'),np.clip(1.05-k*.12+.5*(noise3(p*90,k)-.5),0,.75))*(.85+.3*noise3(p*160,k))[:,None])
    for y,r in((.170,.0585),(.268,.0570)): st(P,hoop(r,.0062,44,1.0),(0,y,0),tint=grain('b3a99c',110,.35))
    # the window still has a light on. Nobody knows
    a=0; st(P,plate([(-.0105,-.018),(.0105,-.018),(.0105,.008)]+[(math.cos(t)*.0105,.008+math.sin(t)*.0105) for t in np.linspace(0,math.pi,12)][1:-1]+[(-.0105,.008)],.004,.001),(0,.202,.0500),tint=.4); st('window_light',plate([(-.0088,-.016),(.0088,-.016),(.0088,.008)]+[(math.cos(t)*.0088,.008+math.sin(t)*.0088) for t in np.linspace(0,math.pi,12)][1:-1]+[(-.0088,.008)],.003,.001),(0,.202,.0525))
    st(P,rope([(-.0125,.184,.054),(-.0125,.210,.054),(-.0085,.2205,.0535),(0,.2245,.053),(.0085,.2205,.0535),(.0125,.210,.054),(.0125,.184,.054)],.0030,30),tint=grain('b3a99c',110,.3)); st(P,rope([(0,.184,.0555),(0,.223,.0545)],.0013),tint=.35)
    b=math.radians(10); d=V(math.sin(b),0,math.cos(b)); o=d*.0575; st(P,plate([(-.015,.0),(.015,.0),(.015,.046)]+[(math.cos(t)*.015,.046+math.sin(t)*.015) for t in np.linspace(0,math.pi,14)][1:-1]+[(-.015,.046)],.005,.0012),(o[0],0,o[2]),(0,10,0),tint=grain('5a3a28',140,.5)); st('brass',ball(.0024),(o[0]+.009,.036,o[2]+.004))
    # the roof: rings of shingles, some gone
    st(P,lathe([(0,.118),(.004,.113),(.040,.050),(.072,.002),(.066,-.003),(0,0)],0,40),(0,.272,0),tint=grain('3d2540',90,.3))
    for k in range(8):
        y=.004+k*.0140; r=float(np.interp(y,[0,.050,.118],[.076,.043,.004])); m=max(6,int(TAU*r/.0165))
        for i in range(m):
            if rng.random()<.06 and k<6: continue
            a=(i+(k%2)*.5)/m*360; q=stone((TAU*r/m*.96,.0215,.0050),k*31+i,5,.75,.7); st(P,q,(math.sin(math.radians(a))*(r-.002),.272+y+.006,math.cos(math.radians(a))*(r-.002)),rot(0,a,0)@rot(-32,0,0),tint=grain(('6b3a72','7a4580','5a3164')[int(rng.integers(3))],110,.4,i))
    st('brass',ball(.0062,(1,1.1,1),16,12),(0,.394,0)); st('brass',rope([(0,.386,0),(0,.412,0)],.0014)); st('brass',plate(crescent(.0085),.0022,.0006),(0,.418,0))
bed(); finish('aquarium')
