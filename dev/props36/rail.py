# The way of the train: six stretches, of which 0, 2 and 4 are in the room and the others below the floor.
# Meters, in the space of the room. Read by make_train.py (rails, ledges, tunnels) and by dev/train52.py (the scene).
import math, numpy as np
WALL=5.453; IN=5.69                 # the wall's face at the middle of a side; how far out the train runs inside it
SHELF_Y,MANTEL_Y=2.9205,1.580       # what the ledges are level with
BED=.017                            # from there to the top of the rails
SHELF_R=5.045; MANTEL_X=4.450
A2=lambda a:math.radians(a)
def polar(a,r): return np.array([math.sin(A2(a))*r,-math.cos(A2(a))*r])
def side(a,s,d):                    # a place before the flat side of the wall that looks along a: s along it (clockwise), d into the room
    a=A2(a); n=np.array([math.sin(a),-math.cos(a)]); t=np.array([math.cos(a),math.sin(a)]); return n*(WALL-d)+t*s
def angle(p): return math.degrees(math.atan2(p[0],-p[1]))%360
def fillet(P,r,least=20):
    # rounds the corners of a line
    P=[np.array(p,float) for p in P]; o=[P[0]]
    for a,b,c in zip(P,P[1:],P[2:]):
        u=(a-b)/np.linalg.norm(a-b); w=(c-b)/np.linalg.norm(c-b); g=math.acos(np.clip(u@w,-1,1))
        if math.degrees(math.pi-g)<least: o.append(b); continue
        t=r/math.tan(g/2); m=(u+w)/np.linalg.norm(u+w); k=b+m*r/math.sin(g/2); p,q=b+u*t-k,b+w*t-k; h=math.atan2(p[0]*q[1]-p[1]*q[0],p@q)
        for i in range(25): x=h*i/24; o.append(k+np.array([p[0]*math.cos(x)-p[1]*math.sin(x),p[0]*math.sin(x)+p[1]*math.cos(x)]))
    return np.array(o+[P[-1]])
def even(P,step=.01):
    d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; keep=np.r_[True,np.diff(d)>1e-9]; P,d=P[keep],d[keep]; n=int(round(d[-1]/step)); x=np.linspace(0,d[-1],n+1); return np.stack([np.interp(x,d,P[:,i]) for i in range(P.shape[1])],1)
def smooth(P,s=3):
    k=np.exp(-.5*(np.arange(-3*s,3*s+1)/s)**2); k/=k.sum(); Q=np.concatenate([2*P[:1]-P[3*s:0:-1],P,2*P[-1:]-P[-2:-3*s-2:-1]]); return np.stack([np.convolve(Q[:,i],k,'valid') for i in range(P.shape[1])],1)
MOUTHS=[(277.5,-.345),(277.5,.345),(202.5,.50),(307.5,-.50),None,None]
def arc(a,b,n=12): return [polar(a+(b-a)*i/n,IN) for i in range(n+1)]
def build():
    W=[]
    # out of the skirting board, past the small house, and back in
    a,b=side(277.5,-.345,WALL-IN),side(277.5,.345,WALL-IN); A,B=angle(a),angle(b)
    W.append((fillet(arc(A-12,A-3.2)+[a,side(277.5,-.345,.47),side(277.5,.345,.47),b]+arc(B+3.2,B+12),.22),BED))
    # along the high shelf
    a,b=side(202.5,.50,WALL-IN),side(307.5,-.50,WALL-IN); A,B=angle(a),angle(b); c,d=side(202.5,.50,WALL-SHELF_R*.997),side(307.5,-.50,WALL-SHELF_R*.997)
    ring=[polar(x,SHELF_R) for x in np.linspace(angle(c)+7,angle(d)-7,60)]
    W.append((fillet(arc(A-12,A-3.2)+[a,c]+ring+[d,b]+arc(B-3.2,B-12),.25),SHELF_Y+BED))
    # under the eyes of the previous tenant
    z=1.19; n=(math.sin(A2(82.5)),-math.cos(A2(82.5))); X=lambda r:(r-abs(n[1])*z)/n[0]; a=np.array([X(IN),-z]); b=np.array([X(IN),z]); A,B=angle(a),angle(b)
    W.append((fillet(arc(A-12,A-3.2)+[a,(MANTEL_X,-z),(MANTEL_X,z),b]+arc(B+3.2,B+12),.24),MANTEL_Y+BED))
    room=[]
    for P,y in W: P=smooth(even(P)); P=even(P); room.append(np.column_stack([P[:,0],np.full(len(P),y),P[:,1]]))
    under=[]
    for i,(z,bend) in enumerate([(-2.3,.22),(0,-.18),(2.3,.20)]):
        x=np.linspace(-3.3,3.3,500); P=np.column_stack([x,z+bend*np.sin(x*1.9)*np.exp(-(x/2.4)**4)]); P=even(P); y=-1.45+BED+.05*np.sin(P[:,0]*1.3+i); under.append(np.column_stack([P[:,0],y,P[:,1]]))
    return [room[0],under[0],room[1],under[1],room[2],under[2]]
WAY=build()
def mouths():
    # where each stretch in the room leaves the wall and goes back into it: place, direction into the room, index
    o=[]
    for k in(0,2,4):
        P=WAY[k]; r=np.array([max(np.array([p[0],p[2]])@np.array([math.sin(A2(7.5+15*i)),-math.cos(A2(7.5+15*i))]) for i in range(24)) for p in P]); out=np.nonzero(r<WALL)[0]
        for i,s in((out[0],1),(out[-1],-1)):
            a=7.5+15*math.floor(angle((P[i][0],P[i][2]))/15); o.append((k,int(i),P[i],a))
    return o
if __name__=='__main__':
    for k,P in enumerate(WAY):
        d=np.diff(P,axis=0); h=np.unwrap(np.arctan2(d[:,0],d[:,2])); print(k,'length %.2f'%np.linalg.norm(d,axis=1).sum(),'tightest radius %.3f'%(1/np.abs(np.diff(h)/.01).max()),'most r %.2f'%np.hypot(P[:,0],P[:,2]).max())
    for m in mouths(): print(m[0],m[1],np.round(m[2],3),m[3])
