# Fits the wizard's real skinned hand (handmesh.py) to the real shape of a thing: the pads have to touch, nothing may
# sink in by more than the flesh gives, and thumb and index finger press from opposite sides. Prints the grips as
# numbers for dev/arms29.py. Run: bash np.sh gripmesh.py [names]   (needs numpy; about ten seconds per grip)
import sys,math,time
import numpy as np
from handmesh import Hand,rot
H=Hand(); SIZE=.85; GIVE=.0016   # meters of flesh, at the size of the player's own hands
S=np.array([[0,1,0],[0,0,1],[-1,0,0]],float)       # left hand of the model -> space of WizardArm (right hand)
N0=None
def normals(V):
    f=H.F; n=np.cross(V[f[:,1]]-V[f[:,0]],V[f[:,2]]-V[f[:,0]]); o=np.zeros_like(V); [np.add.at(o,f[:,i],n) for i in range(3)]; return o/np.maximum(np.linalg.norm(o,axis=1,keepdims=True),1e-9)
N0=normals(H.V)
if (N0[:,1]*np.sign(H.V[:,1])).mean()<0: N0=-N0
PADS=[(H.part==p)&(N0[:,1]<-.25)&(H.V[:,0]>.895) for p in (0,1)]+[(H.part==2)&(H.V[:,0]*.56+H.V[:,2]*.83>.54)&(N0[:,1]<.55)]+[(H.part==3)&(N0[:,1]<-.3)&(H.V[:,0]>.80)]+[(H.part==4)&(N0[:,1]<-.25)&(H.V[:,0]>.89)]
def rv(r): a=np.linalg.norm(r); return rot(r,a) if a>1e-9 else np.eye(3)
def box(p,c,h,R=np.eye(3),round_=0.0):
    q=np.abs((p-c)@R)-np.array(h)+round_; return np.linalg.norm(np.maximum(q,0),axis=1)+np.minimum(q.max(1),0)-round_
def cone(p,a,b,ra,rb):
    a,b=np.array(a,float),np.array(b,float); d=b-a; t=np.clip((p-a)@d/(d@d),0,1); return np.linalg.norm(p-a-t[:,None]*d,axis=1)-(ra+(rb-ra)*t)
# x: index 2, fingers 2, thumb 3, hold 3, turn 3 (away from the starting basis)
LO=np.array([-.1,-.1,-.1,-.1,-.3,-1.1,-.3]); HI=np.array([1.65,1.7,1.65,1.7,2.0,1.3,1.4])
def place(x,B,at):
    V=H.pose(x[0:2],x[2:4],x[4:7]); R=B@rv(x[10:13]); return (V-x[7:10])@S.T@R.T*SIZE+at
def solve(name,sdf,B,at,x0,cost=None,want=(1,1,1,1,1),pull=(.0004,.02,.02),seconds=9,seed=1):
    x0=np.array(x0,float); B=np.array(B,float); at=np.array(at,float); rng=np.random.default_rng(seed)
    def f(x,full=False):
        P=place(x,B,at); d=sdf(P); sink=np.minimum(d+GIVE,0); e=(sink**2).sum()*60*1e2/100
        t=[]
        for q,w in zip(PADS,want):
            near=np.sort(d[q]); k=max(len(near)//4,3); g=np.maximum(near[:k],0).mean(); t.append((near[0],g)); e+=w*(g**2*12+max(near[0],0)**2*20)
        e+=pull[0]*(((x[:7]-x0[:7])*[1,1,1,1,.7,.7,.7])**2).sum()*.05+pull[1]*((x[7:10]-x0[7:10])**2).sum()+pull[2]*1e-2*(x[10:13]**2).sum()
        lim=np.maximum(LO-x[:7],0)+np.maximum(x[:7]-HI,0); e+=(lim**2).sum()
        if cost: e+=cost(x,P,d)
        return (e,P,d,t) if full else e
    # (1+1) steps along random directions, each kind of variable with its own size, from a few starts
    scale=np.array([.25]*7+[.008]*3+[.18]*3); best=None; stop=time.time()+seconds; runs=4
    for r in range(runs):
        x=x0+(rng.normal(size=13)*scale*.8 if r else 0); v=f(x); s=1.0; end=time.time()+seconds/runs
        while time.time()<end and s>2e-4:
            y=x+rng.normal(size=13)*scale*s*(rng.random(13)<.4); w=f(y)
            if w<v: x,v,s=y,w,min(s*1.35,1.5)
            else: s*=.982
        if best is None or v<best[1]: best=(x,v)
    x=best[0]; e,P,d,t=f(x,True); R=B@rv(x[10:13])
    print(f'{name}: cost {e:.6f}, deepest {d.min()*1000:.1f} mm, gaps in mm: '+' '.join(f'{n} {a[0]*1000:.1f}' for n,a in zip(['index','middle','thumb','palm','little'],t)))
    return x,R,P,d
def line(name,x,R,at):
    q=lambda v:'('+','.join('%.4f'%k for k in v)+')'
    print(f" '{name}':dict(at={q(at)},basis=[{q(R[:,0])},{q(R[:,1])},{q(R[:,2])}],index={q(x[0:2])},fingers={q(x[2:4])},thumb={q(x[4:7])},hold={q(x[7:10])}),")
def nearest(P,d,part):
    i=np.where(PADS[part])[0]; j=i[np.argsort(d[i])[:6]]; return P[j].mean(0)
# ---- the things
TIPS=[(H.part==p)&(H.V[:,0]>.918-(.006 if p==4 else 0)) for p in (0,1,4)]
def tankard(seed=1,turned=.35):
    # wall of the mug, and the handle: an upright bar and two arms (measured from Mug.gltf at 0.9)
    def sdf(p):
        a=math.atan2(.011,.09); up=box(p,[.0995,.100,-.0015],[.0088,.052,.0105],rot([0,0,1],-a),.002); top=box(p,[.083,.1475,-.0015],[.022,.0075,.0105],np.eye(3),.002); low=box(p,[.076,.0475,-.0015],[.017,.0075,.0105],rot([0,0,1],.35),.002)
        wall=np.maximum(np.hypot(p[:,0],p[:,2])-.0635,np.abs(p[:,1]-.08)-.081); return np.minimum(np.minimum(up,wall),np.minimum(top,low))
    at=[.099,.096,-.0015]
    def cost(x,P,d):   # the tips hook behind the bar, the thumb lies over the top of the handle
        t=nearest(P,d,2); e=1.5*max(.150-t[1],0)**2
        for q in TIPS: c=P[q].mean(0); e+=1.2*max(-.004-c[2],0)**2+.6*max(c[0]-.084,0)**2
        return e
    x,R,P,d=solve('Tankard',sdf,rot([0,1,0],turned),at,[1.3,1.2,1.3,1.2,.4,-.3,.8,.850,-.036,.0,0,0,0],cost=cost,want=(1,1,.6,.3,1),seed=seed)
    print('   tips:',*[(P[q].mean(0)*1000).round(0) for q in TIPS]); return x,R,at,P,d,sdf
def basis(back,thumb):
    x=np.array(back,float); x/=np.linalg.norm(x); z=np.cross(x,thumb); z/=np.linalg.norm(z); return np.stack([x,np.cross(z,x),z],1)
def stick(name,a,b,ra,rb,grip_z,way,x0,want,extra=None,seed=1,stay=.02):
    """a round stick along Z of the thing, its business end at -Z. `way` is where that end points in the hand: along
    the fingers, out of the back, toward the thumb"""
    sdf=lambda p: cone(p,a,b,ra,rb); at=[0,0,grip_z]; w=np.array(way,float); w/=np.linalg.norm(w); wa=S@w   # in arm space, must become -Z
    z=-wa; x=np.array([1,0,0])-z*z[0]; x/=np.linalg.norm(x); M=np.stack([x,np.cross(z,x),z],1); B=M.T   # rows: arm axes expressed so that B@wa=-Z
    def cost(q,P,d):
        i,t=nearest(P,d,0),nearest(P,d,2); u=i[:2]/max(np.linalg.norm(i[:2]),1e-6); v=t[:2]/max(np.linalg.norm(t[:2]),1e-6)
        e=.0006*(1+u@v)+.6*max(abs(i[2]-t[2])-.006,0)**2   # opposite each other, at the same place along the stick
        return e+(extra(q,P,d,i,t) if extra else 0)
    x,R,P,d=solve(name,sdf,B,at,x0,cost=cost,want=want,seed=seed,pull=(.0004,.02,stay)); i,t=nearest(P,d,0),nearest(P,d,2)
    w=S.T@R.T@np.array([0,0,-1.]); print('   points in the hand (fingers, back, thumb):',w.round(2)); print('   index at %s thumb at %s mm, opposite %.2f'%((i*1000).round(1),(t*1000).round(1),(i[:2]@t[:2])/np.linalg.norm(i[:2])/np.linalg.norm(t[:2]))); return x,R,at,P,d,sdf
def rolled(R,thumb):
    "the same grip turned around the stick until the thumb points this way, seen along it"
    a=math.atan2(thumb[1],thumb[0])-math.atan2(R[1,1],R[0,1]); return rot([0,0,1],a)@R
def wand(seed=1,way=(.86,-.12,.45)):
    # like a baton: along the hand, its end in the palm, between the pads of thumb and index finger
    def extra(q,P,d,i,t): return 0
    x,R,at,P,d,sdf=stick('wand',[0,0,.075],[0,0,-.10],.0125,.009,-.035,way,[.5,.7,.9,1.1,1.2,.3,.5,.905,-.055,.045,0,0,0],(1,.5,1,.3,.2),seed=seed,stay=6)
    return x,rolled(R,(-.55,.84)),at,P,d,sdf
def joint(seed=1):
    return stick('Joint',[0,0,0],[0,0,-.12],.0062,.0112,-.031,[.10,-.45,-.88],[.8,.8,.55,.5,.8,.4,.5,.868,-.055,.045,0,0,0],(1,0,1,0,0),seed=seed,stay=.3)
HANDLE=[(0.0, 0.142, 0.045), (0.0, 0.1487, 0.0528), (-0.0, 0.1552, 0.0598), (0.0, 0.164, 0.0698), (0.0, 0.1728, 0.0827), (0.0, 0.1758, 0.0964), (-0.0, 0.1672, 0.1117), (0.0, 0.1498, 0.1275), (-0.0, 0.13, 0.138), (0.0, 0.1094, 0.14), (-0.0, 0.0881, 0.1361), (0.0, 0.0714, 0.1289), (0.0, 0.0603, 0.1184), (0.0, 0.0526, 0.106), (-0.0, 0.0474, 0.0955), (0.0, 0.044, 0.088), (0.0, 0.0417, 0.0831)]
def can(seed=1):
    # the bent handle of the watering can as it really is, and the belly the fingers must stay off
    C=np.array(HANDLE,float)
    def sdf(p):
        d=np.min([cone(p,C[i],C[i+1],.0108,.0108) for i in range(len(C)-1)],0); r=np.hypot(p[:,0],p[:,2]); return np.minimum(d,np.maximum(r-np.interp(p[:,1],[0.0, 0.002, 0.004, 0.008, 0.014, 0.024, 0.04, 0.064, 0.089, 0.108, 0.124, 0.135, 0.143, 0.147, 0.15],[0.0, 0.03, 0.045, 0.057, 0.069, 0.078, 0.083, 0.083, 0.079, 0.071, 0.058, 0.045, 0.033, 0.022, 0.0]),p[:,1]-.142)*.8)
    at=[0,.112,.143]
    def cost(x,P,d):   # the thumb lies on top, along the handle; index finger well below the bend
        t=nearest(P,d,2); i=nearest(P,d,0); tips=sum(max(P[q].mean(0)[2]-.128,0)**2 for q in TIPS); return 1.2*tips+.8*max(i[1]-.150,0)**2+2.0*max(t[1]-.176,0)**2
    x,R,P,d=solve('WateringCan',sdf,basis([1,0,.25],[0,1,-.05]),at,[1.2,1.2,1.2,1.2,.6,-.2,.7,.850,-.040,.0,0,0,0],cost=cost,want=(1,1,.8,.5,1),seed=seed)
    print('   tips:',*[(P[q].mean(0)*1000).round(0) for q in TIPS]); w=S.T@R.T@np.array([0,0,-1.]); print('   back of the hand',R[:,0].round(2),'fingers',(-R[:,2]).round(2)); return x,R,at,P,d,sdf
# profile of the teacup (make_four.py) and its handle  (towards +X). Filled in, so that nothing gets inside
def cup_shape():
    H=[(.0525,.0225),(.0650,.0205),(.0790,.0290),(.0860,.0440),(.0855,.0600),(.0770,.0750),(.0640,.0830),(.0530,.0825)]; C=np.array([(r,y,0) for r,y in H])
    def sdf(p):
        r=np.hypot(p[:,0],p[:,2]); body=np.maximum(r-np.interp(p[:,1],[0,.004,.0085,.012,.019,.028,.050,.0735,.09,.099],[.0385,.0405,.0390,.0445,.0505,.0535,.0565,.0572,.0560,.0530]),np.abs(p[:,1]-.0495)-.0495)
        return np.minimum(body,np.min([cone(p,C[i],C[i+1],.0084,.0084) for i in range(len(C)-1)],0))
    return sdf
def teacup(seed=1):
    # index finger through the handle, which points to the hand
    sdf=cup_shape(); at=[.086,.052,0]
    def cost(x,P,d):
        e=0
        for k,q in enumerate(TIPS[:2]): c=P[q].mean(0); e+=1.2*max(-.004-c[2],0)**2+.6*max(c[0]-.076,0)**2
        return e
    x,R,P,d=solve('Teacup',sdf,rot([0,1,0],.35),at,[1.3,1.2,1.3,1.2,.4,-.3,.8,.850,-.036,.0,0,0,0],cost=cost,want=(1,1,.6,.0,.0),seed=seed); return x,R,at,P,d,sdf
if __name__=='__main__':
    for n in sys.argv[1:] or ['tankard','joint','wand']:
        n,_,k=n.partition(':'); x,R,at,P,d,sdf=globals()[n](int(k or 1)); line(n,x,R,at)
