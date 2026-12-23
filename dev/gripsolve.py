# How a hand of the wizard closes around something. Everything in the space of the left hand of the
# model (dev/wizard28/make.py): x along the fingers, y out of the back of the hand, z to the thumb.
import math
def add(a,b): return [p+q for p,q in zip(a,b)]
def sub(a,b): return [p-q for p,q in zip(a,b)]
def rz(v,a): c,s=math.cos(a),math.sin(a); return [c*v[0]-s*v[1],s*v[0]+c*v[1],v[2]]
def ry(v,a): c,s=math.cos(a),math.sin(a); return [c*v[0]+s*v[2],v[1],-s*v[0]+c*v[2]]
def about(v,k,a):
    c,s=math.cos(a),math.sin(a); d=sum(p*q for p,q in zip(v,k)); x=[k[1]*v[2]-k[2]*v[1],k[2]*v[0]-k[0]*v[2],k[0]*v[1]-k[1]*v[0]]
    return [v[i]*c+x[i]*s+k[i]*d*(1-c) for i in range(3)]
THUMB_AXIS=[.56,0,-.83]           # the thumb's last joint bends about this
F=dict(index=([.866,0,.032],[.907,-.003,.040],[.934,-.010,.0445],.0145),middle=([.870,0,-.005],[.913,-.004,-.005],[.941,-.011,-.005],.0150),ring=([.866,0,-.041],[.905,-.004,-.049],[.929,-.010,-.052],.0140))
T=([.812,-.006,.032],[.852,-.011,.066],[.882,-.018,.084],.0130)
def finger(n,a,b):
    "middle of the first bone and the pad of the tip, bent by a and b"
    p,q,e,r=F[n]; k=rz(sub(q,p),-a); return add(p,[c*.5 for c in k]),add(add(p,k),rz(sub(e,q),-a-b)),r,add(p,k)
def thumb(x,y,z):
    p,q,e,r=T; turn=lambda v: ry(rz(v,-x),y); k=turn(sub(q,p)); return add(p,[c*.55 for c in k]),add(add(p,k),turn(about(sub(e,q),THUMB_AXIS,z))),r,add(p,k)
def dist(a,b): return math.sqrt(sum((p-q)**2 for p,q in zip(a,b)))
def least(f,x,step,lo,hi):
    "plain pattern search"
    best=f(x)
    while step>.002:
        moved=False
        for i in range(len(x)):
            for s in (step,-step):
                y=list(x); y[i]=min(max(y[i]+s,lo[i]),hi[i]); v=f(y)
                if v<best-1e-12: best,x,moved=v,y,True
        if not moved: step*=.5
    return x,best
def tries(f,starts,step,lo,hi): return min((least(f,list(s),step,lo,hi) for s in starts),key=lambda q:q[1])
def wrap(r,at=.848,along=.2):
    """around something round of radius r whose axis points from the little finger to the thumb"""
    c=(at,-(.0285+r))
    off=lambda p: math.hypot(p[0]-c[0],p[1]-c[1])
    def f(n):
        def g(v):
            m,e,q,k=finger(n,*v); return (off(e)-r-q)**2*4+min(off(m)-r-.0165,0)**2*4+min(off(k)-r-.0165,0)**2*4+(off(k)-r-.0165)**2+1e-7*(v[0]-v[1])**2
        return tries(g,[(.4,.4),(1,1),(1.4,1.4)],.3,(0,0),(1.7,1.7))
    i,ei=f('index'); m,em=f('middle'); pi=finger('index',*i)[1]
    def g(v):
        a,e,q,k=thumb(*v); return (off(e)-r-q)**2*4+min(off(a)-r-.014,0)**2*4+min(off(k)-r-.015,0)**2*4+min(dist(e,pi)-.030,0)**2*3+(e[2]-.034)**2*along+.25*(e[0]-(c[0]-.92*(r+q)))**2+1e-6*(v[2]-.4)**2
    t,et=tries(g,[(.5,0,.3),(1,-.4,.5),(1.3,.3,.6),(.8,-.8,.3),(1.6,.5,.3),(1.4,.8,.8)],.3,(-.2,-1.1,-.2),(2.1,1.2,1.3))
    return dict(index=i,fingers=m,thumb=t,hold=[c[0],c[1],0.0],error=(ei+em+et)**.5)
def pinch(gap,others=(.38,.42)):
    """something `gap` thick between the pads of thumb and index finger, which meet from front and back as in a
    ring: whatever is held lies across the hand"""
    def g(v):
        i=finger('index',*v[:2]); t=thumb(*v[2:]); d=sub(i[1],t[1])
        return (dist(i[1],t[1])-i[2]-t[2]-gap)**2*4+d[2]**2*1.5+2e-4*((v[0]-.9)**2+(v[1]-.8)**2)+1e-6*sum(q*q for q in v)
    v,e=tries(g,[(.6,.6,.5,.3,.3),(.9,.8,.8,.6,.5),(.4,.9,1.1,.9,.2),(1,.6,1.4,.8,.5)],.3,(0,0,-.2,-1.1,-.3),(1.4,1.6,2.1,1.6,1.3)); i=finger('index',*v[:2]); t=thumb(*v[2:])
    # the pads differ in thickness: the place in between, not between the middles
    k=(t[2]+gap/2)/(i[2]+t[2]+gap); return dict(index=v[:2],fingers=list(others),thumb=v[2:],hold=[p+(q-p)*k for p,q in zip(t[1],i[1])],error=e**.5)
def slab(gap,at=.885,bend=.12):
    "fingers flat behind something flat, the thumb before it"
    i=(bend,bend); y=finger('index',*i)[1][1]-F['index'][3]-gap
    def g(v): a,e,q,k=thumb(*v); return (e[1]-(y-q))**2*4+(e[0]-at)**2*.5+(e[2]-.060)**2*.5+min(y-.013-k[1],0)**2*0
    t,e=tries(g,[(.8,-.3,.2),(1.3,-.3,-.1)],.3,(-.2,-1.1,-.3),(2.1,1.2,1.3)); return dict(index=i,fingers=i,thumb=t,hold=[at-.02,y+gap/2,.04],error=e**.5)
if __name__=='__main__':
    for n,g in dict(thin=wrap(.012),rod=wrap(.017),bowl=wrap(.034),neck=wrap(.030),cup=wrap(.066,.84),joint=pinch(.012),paper=pinch(.001),book=slab(.035)).items():
        print(n,{k:[round(q,3) for q in v] if not isinstance(v,float) else round(v,4) for k,v in g.items()})
