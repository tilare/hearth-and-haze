# The forest of Wisecaps: mushrooms of three forms in three kinds each, ferns, leaves for the beams, the odd cap beside
# the small house, and the great tree of light. A mushroom is one meter high here; dev/fungi39.py knows their outlines.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from make_wisecaps import *
import make_wisecaps as W
M='grove'
# honey as the Wisecaps, violet as blewits, and pale ones that glow
KIND=dict(honey=dict(plump=('6e2c10','b9601a','e09a3a'),bell=('55290f','a5642a','d9a95a'),wavy=('6a270c','b8561a','e8a648')),
 violet=dict(plump=('3a2148','74508c','b797bd'),bell=('352046','6d4a86','b08fb8'),wavy=('40234a','825a92','c4a3bf')),
 pale=dict(plump=('8fa79a','cfd8bf','f0ead2'),bell=('7d9a94','bfd0bd','ece6cf'),wavy=('86a196','c8d4bc','f2ecd6')))
OUT=dict(a=('plump',.335,.755,.215),b=('bell',.250,.70,.215),c=('wavy',.375,.775,.17))
def one(form,kind,seed):
    f,R,top,thick=OUT[form]; W.SKIN[f]=KIND[kind][f]; T=Shape('grove_%s_%s'%(form,kind),group='grove'); T.reach=.2; lean=dict(a=.02,b=-.04,c=.03)[form]
    shroom(T,(0,0,0),(lean*1.2,top,lean*.6),R,f,seed,1. if form=='c' else .25,.0,thick,.04 if form!='c' else .07,form!='b',0.)
    # small ones at its foot
    for i in range(2 if form!='b' else 3):
        a=seed*2.1+i*2.3; r=.13+.03*i; h=.17+.10*((seed*7+i*3)%5)/5; shroom(T,(math.sin(a)*r,0,math.cos(a)*r),(math.sin(a)*r*1.55,h,math.cos(a)*r*1.55),.055+.02*((i+seed)%2),f,seed+i+3,.2,0.,.24,.03,False,0.)
    whole(T)
def whole(T):
    # everything in one material: it has a shader of its own, and each stands ninety times
    ps=[]
    for m,q in T.parts.items():
        for p in q:
            # the paint was mixed for another color below it
            t=getattr(p,'tint',None); p.tint=np.clip((np.ones((len(p.v),3)) if t is None else t)*alb(m)/alb(M),0,1.97); ps.append(p)
    T.parts={M:ps}
def ferns(k,seed,n,L,up):
    T=Shape('grove_fern_%d'%k,group='grove'); T.reach=.25; r=np.random.default_rng(seed)
    for i in range(n):
        a=(i+r.uniform(-.25,.25))/n*TAU; inner=i%2; e=up+(.55 if inner else 0)+r.uniform(-.1,.1); d=unit(V(math.sin(a),e,math.cos(a))); frond(T,V(math.sin(a)*.03,0,math.cos(a)*.03),d,L*r.uniform(.82,1.0)*(.82 if inner else 1),1.15,('4f7d34','639243','3f6d3a','7aa04a')[i%4],seed+i)
    # two that are still curled up
    for i in range(3):
        a=r.uniform(0,TAU); h=r.uniform(.24,.36); s=V(math.sin(a),0,math.cos(a)); P=[s*.03+V(0,h*t,0)+s*.05*t*t for t in np.linspace(0,1,8)]; c=P[-1]+s*.045
        P+=[c+(-s*math.cos(q)+V(0,math.sin(q),0))*.045*(1-q/11.5) for q in np.linspace(.3,9.4,34)]; T.add('leaf',cord(P,lambda t:.0125*(1-.55*t),0,8),lambda p:mix(flatc(p,'6f7f38'),flatc(p,'a9b85a'),noise3(p*30,4)))
    whole(T)
def frond(T,p,d,L,bend,h,seed,n=19):
    p,d=V(*p),unit(V(*d)); side=unit(np.cross(d,V(0,1,0))); Q=np.array([p+d*L*t+V(0,-bend*L*t*t*.5,0) for t in np.linspace(0,1,24)]); ps=[]; a,b=col(h),col('b8c86a')
    T.add('leaf',cord(Q,lambda t:.0085*(1-.8*t)+.001,0,6),'75803a')
    for i in range(1,n+1):
        t=.10+i/(n+1)*.88; j=t*23; k=min(int(j),22); q=Q[k]+(Q[k+1]-Q[k])*(j%1); f=unit(Q[k+1]-Q[k]); l=L*.215*math.sin(PI*min(1,.16+t*.86))**.75+.012
        for s in(-1,1):
            z=unit(side*s+f*.42+V(0,-.10,0)); y=unit(np.cross(z,unit(np.cross(V(0,1,0),z)))); x=np.cross(y,z)
            T.add('leaf',leafy(l,.019+l*.05,.6,.22,.04,3,7,lambda t:math.sin(PI*min(max(t,0),1)**.5)**.7),veins('%02x%02x%02x'%tuple(int(min(255,int(h[c:c+2],16)*(.86+.28*((seed*3+i)%7)/7))) for c in(0,2,4)),'b3c878',.019+l*.05,l,4,i),q,np.stack([x,y,z],1))
def sprays():
    # what grows along a beam: from the middle of its upper edge down on both sides. The beam runs along Z, 1 m of it.
    for k in range(2):
        r=np.random.default_rng(70+k); T=Shape('grove_vine_%d'%k,group='grove'); T.reach=.12
        for s in(-1,1):
            for v in range(3):
                z=-.42+.40*v+r.uniform(-.08,.08); L=r.uniform(.26,.62); P=spline([(s*.02,.0,z),(s*.10,.022,z+.05),(s*.135,-.05,z+.07),(s*(.13+r.uniform(0,.03)),-L*.5,z+r.uniform(-.05,.12)),(s*.125,-L,z+r.uniform(-.05,.12))],30); T.add('leaf',cord(P,lambda t:.0050*(1-.7*t)+.0006,0,6),'6b5a34')
                for i in range(2,30,2):
                    g=r.uniform(0,TAU); o=V(s*(.35+.65*abs(math.sin(g))),r.uniform(-.75,.1),math.cos(g)); l=r.uniform(.045,.085)*(1-.35*i/30); T.add('leaf',leafy(l,l*.82,.7,.18,.05,5,8,lambda t:math.sin(PI*min(max(t,0),1)**.55)**.8),veins(('5b8a3a','74a045','487a3c','9aa648')[int(r.integers(4))],'c0cc7c',l*.82,l,4,i),P[i],aim(o,r.uniform(-30,30)))
        whole(T)
def odd():
    # not like the others: striped, with a hat brim, and leaning as if it had heard something
    T=Shape('odd_cap',group='grove'); T.reach=.03; h=.078
    P=spline([(0,-.004,0),(.004,.020,.002),(-.003,.044,.004),(.003,.062,.001),(.006,h,0)],40)
    def stem(p): y=p[:,1]; return mix(flatc(p,'f4ead2'),flatc(p,'3f8f98'),sm(.35,.6,np.sin(y*560+np.arctan2(p[:,0],p[:,2]))*.5+.5))*(.9+.2*noise3(p*260,3))[:,None]
    T.add('ivory',cord(P,lambda t:.0088-.0046*float(sm(0,.55,t))+.0012*float(sm(.8,1,t)),0,16),stem)
    e=unit(P[-1]-P[-5]); C=lathe([(0,.0300),(.0050,.0290),(.0110,.0245),(.0165,.0165),(.0215,.0085),(.0290,.0030),(.0345,.0040),(.0352,.0022),(.0330,.0000),(.0230,-.0010),(.0120,.0010),(0,.0040)],60,72,lambda q,g:q+np.stack([0*g,.0022*np.sin(g*3+.6)*np.clip(np.hypot(q[:,0],q[:,2])/.0345,0,1)**3,0*g],1))
    def cap(p):
        a=np.arctan2(p[:,0],p[:,2]); r=np.hypot(p[:,0],p[:,2]); s=.5+.5*np.sin(a*7+p[:,1]*150); c=mix(flatc(p,'7a2f6e'),flatc(p,'e6b24a'),sm(.62,.80,s)); u=(p[:,1]<.0016)&(r<.0325)
        c=c*(.84+.3*noise3(p*170,5))[:,None]; c[u]=(flatc(p,'f0dcae')*(.60+.4*(.5+.5*np.cos(a*40)))[:,None])[u]; return c
    cap.own=1; T.add('wet_cap',C,cap,P[-1]-e*.003,stand(unit(e+V(.10,0,.16))))
    for x,z,H in((.021,.010,.026),(-.017,.014,.019)): shroom(T,(x,0,z),(x*1.25,H,z*1.25),.0068,'plump',4,.2,0.,.24,0,False,0.)
    r=np.random.default_rng(3); S=[]
    for i in range(150): a,q=r.uniform(0,TAU),.034*math.sqrt(r.uniform(0,1)); S.append(((math.sin(a)*q,.0006,math.cos(a)*q),(0,1,0)))
    moss(T,S)
def tree():
    # The great tree: trunk of twisted strands, limbs that part again and again, and its leaves as small cards of light.
    # The paint tells the shader when each place appears: red how late, green how bright, blue a number of its own.
    T=Shape('great_tree',group='grove',seen=False); L=Shape('great_tree_leaves',group='grove',seen=False); r=np.random.default_rng(5); tips=[]
    def line(P,rad,t0,t1,n,k):
        Q=spline(P,n); q=cord(Q,rad,0,k); u=np.clip(((q.v[:,None]-Q[None,::2])**2).sum(2).argmin(1)*2/len(Q),0,1); c=np.stack([t0+(t1-t0)*u,np.full(len(u),.5)+.4*noise3(q.v*V(9,1.5,9),3)*1.,np.full(len(u),r.uniform(0,1))],1); T.put(M,q,tint=np.clip(c*2.,0,2.)); return Q
    # strands from the roots through the trunk into a limb each
    for i in range(11):
        a=i/11*TAU+r.uniform(-.12,.12); w=r.uniform(.8,1.15); R0=1.95*w; c=lambda q,y,tw:(math.sin(a+tw)*q,y,math.cos(a+tw)*q); up=r.uniform(3.0,3.6); far=r.uniform(1.7,2.9)
        P=[c(R0,.012,-.55),c(1.25*w,.03,-.30),c(.68,.13,-.10),c(.36,.55,.10),c(.25,1.25,.45),c(.27,1.95,.85),c(.62,2.6,1.05),c(far*.62,up-.25,1.15),c(far,up+.12,1.25)]
        Q=line(P,lambda t:.012+.085*float(sm(0,.22,t))*(1-.86*float(sm(.40,1,t))),0.,.62,90,9)
        for b in range(4):
            j=int(58+b*8+r.integers(4)); s=Q[min(j,89)]; d=unit(Q[min(j+3,89)]-Q[max(j-3,0)]); d=unit(d+r.normal(size=3)*.75*V(1,.55,1)+.5*unit(s*V(1,0,1))); l=r.uniform(.6,1.05); e=s+d*l; m=(s+e)/2+r.normal(size=3)*.09; e[1]=min(e[1],3.98)
            q2=line([s,m,e],lambda t:.017*(1-.75*t)+.002,.50+.04*b,.80,18,6); tips+=[q2[10],q2[14],q2[-1]]
            for _ in range(2):
                s2=q2[int(r.integers(7,16))]; d2=unit(d+r.normal(size=3)*.9*V(1,.6,1)); e2=s2+d2*r.uniform(.25,.5); e2[1]=min(e2[1],4.10); q3=line([s2,(s2+e2)/2+r.normal(size=3)*.04,e2],lambda t:.0065*(1-.7*t)+.0012,.70,.90,10,5); tips+=[q3[5],q3[-1]]
        tips+=[Q[-1],Q[-8]]
    # leaves around the tips
    n=0; vs=[];ns=[];fs=[];cs=[]
    for t in tips:
        for _ in range(int(r.integers(9,15))):
            p=t+r.normal(size=3)*V(.21,.13,.21); 
            if p[1]>4.22 or math.hypot(p[0],p[2])>3.7: continue
            Rm=rot(*r.uniform(-180,180,3)); l=r.uniform(.045,.085); q=leafy(l,l*.62,.5,.2,0.,2,4); vs.append(q.v@Rm.T+p); ns.append(q.n@Rm.T); fs.append(q.f+n); n+=len(q.v); cs.append(np.tile((r.uniform(.72,1.0),r.uniform(.3,1.0),r.uniform(0,1)),(len(q.v),1)))
    q=Piece(np.concatenate(vs),np.concatenate(ns),np.concatenate(fs),None,V(0,1,0),'skin'); L.put(M,q,tint=np.concatenate(cs)*2.); print('LEAVES',len(vs),'TIPS',len(tips))
def go():
    for i,(f,k) in enumerate((f,k) for f in 'abc' for k in KIND): one(f,k,i*1.7+1.3)
    ferns(1,21,8,.90,1.25); ferns(2,22,6,.96,1.9); sprays(); odd(); tree()
if __name__=='__main__': run('grove',go)
