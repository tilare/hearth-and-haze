# The balcony's own furniture: rocking chair (moon), the chair beside it (sun), and the braided rug below both.
# Both chairs face +Z with their origin on the floor; the rocking one rolls on runners cut from a circle of 1.15 m
# (props/rocking_chair.gd). After changing a shape: test `seats`, then dev/seats58.gd for the wizard on it.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
rng=np.random.default_rng(90)
OAKS=('55341f','8a5a36'); PALE=('8a5c38','bd8a58'); DARK=('3f281d','6a432c')
def bar(T,P,sec,c,m='wood',n=40,up=None,seed=1): return T.add(m,sweep(P,sec,n,up),grain(*c,seed))
def post(T,P,r,c,seed=0,m='wood',k=20,n=110,knots=((.18,.55),(.23,.25),(.77,.25),(.82,.55)),vase=.45,at_=.42):
    # turned on a lathe: rings, a vase in the middle, slim ends; P may bend
    def R(t):
        q=.74+.10*sm(0,.06,t)*sm(1,.94,t)+vase*.55*math.exp(-((t-at_)/.15)**2)+vase*.22*math.exp(-((t-(1-at_*.62))/.10)**2)
        for a,b in knots: q+=b*math.exp(-((t-a)/.013)**2)
        return r*q
    return T.add(m,sweep(P,lambda t:circ(float(R(t)),k),n),grain(*c,seed))
def velvet(h,h2,seed=0): return lambda p:mix(flatc(p,h),flatc(p,h2),sm(.25,.8,noise3(p*22,seed)))*(.90+.2*noise3(p*240,seed+3))[:,None]
def squircle(g,q=5.): c,s=np.abs(np.cos(g)),np.abs(np.sin(g)); return (c**q+s**q)**(-1/q)
def crest(T,y,z,tilt,w,sun):
    # the rail at the top: one carved board, bent around the back, with a moon cut through it or a sun set into it
    zc=lambda x:-.050*(1-(x/w)**2); top=lambda x:.058+.050*np.cos(np.clip(x/w,-1,1)*PI/2)**1.4+.016*np.exp(-((np.abs(x)-w*.90)/.030)**2); low=lambda x:-.046+.020*np.cos(np.clip(x/w,-1,1)*PI*1.5)
    if sun: # a cloud's outline: three soft humps, and ears that curl down
        e=lambda x:np.clip(1-(np.abs(x)/w)**5,0,1)**.5; top=lambda x:-.004+(.030+.072*np.exp(-(x/.075)**2)+.026*np.exp(-((np.abs(x)-.125)/.040)**2))*e(x); low=lambda x:-.004-(.030+.012*np.cos(np.clip(x/w,-1,1)*PI*2))*e(x)
    def f(p):
        x=p[:,0]; d2=np.maximum.reduce([p[:,1]-top(x),low(x)-p[:,1],np.abs(x)-w]); dz=np.abs(p[:,2]-zc(x))-.0155; r=.0095; d=np.hypot(np.maximum(d2+r,0),np.maximum(dz+r,0))+np.minimum(np.maximum(d2,dz)+r,0)-r
        # a groove that follows the edge
        e=np.abs(d2+.0185); g=np.where(p[:,2]>zc(x),.0030*np.exp(-(e/.0036)**2),0); d=d+g
        if not sun: a=np.hypot(x,p[:,1]-.028)-.040; b=np.hypot(x-.017,p[:,1]-.036)-.034; m=np.maximum(a,-b); d=-smin(-d,m,.006)
        return d
    g=skin(f,(-w-.012,-.085,-.085),(w+.012,.135,.035),.0042); T.add('wood',at(g,(0,y,z),(tilt,0,0)),grain(*OAKS,3+sun)); M=rot(tilt)
    P=lambda x,yy,o=.0160:V(0,y,z)+M@V(x,yy,zc(x)+o)
    turn=lambda x:rot(tilt)@rot(0,-math.degrees(math.atan(.100*x/w**2)),0)
    if sun:
        T.add('brass',at(plate(star(.044,12,.66),.0050,.0018),P(0,.028,.0140),turn(0)),'cf9436'); T.add('brass',at(lathe([(0,.0125),(.012,.0115),(.0215,.0065),(.0235,.002),(0,0)],26,36),P(0,.028,.0165),turn(0)@rot(90)),'e6b452')
    for s in(-1,1):
        T.add('brass',at(plate(star(.0135,5,.46),.0036,.0012),P(s*w*.40,.030),turn(s*w*.40)),'dba844'); T.add('brass',at(plate(star(.0085,5,.46),.0032,.0010),P(s*w*.62,.014),turn(s*w*.62)),'dba844')
        # two leaves carved below the ears
        for k,(a,b) in enumerate(((.80,34),(.74,-8))): T.add('wood_light',at(leafy(.044,.019,.35,.22,0,5,8),P(s*w*(a-.03),.022-.022*k,.0150),turn(s*w*a)@rot(0,0,-s*(90+b))@rot(-90)),grain(*PALE,9+k))
    return P
def tufts(q,spots,deep=.017,wide=.030):
    # buttons pull the top down, and folds run from one to the next
    d=0*q[:,0]
    for a in spots: d+=deep*np.exp(-((q[:,0]-a[0])**2+(q[:,2]-a[1])**2)/wide**2)
    for i,a in enumerate(spots):
        for b in spots[i+1:]:
            u=np.array(b)-np.array(a); L=np.linalg.norm(u)
            if L>.20: continue
            t=np.clip(((q[:,0]-a[0])*u[0]+(q[:,2]-a[1])*u[1])/L**2,0,1); e=np.hypot(q[:,0]-a[0]-t*u[0],q[:,2]-a[1]-t*u[1]); d+=deep*.32*np.exp(-(e/.011)**2)
    return d
def tassel(T,p,c,h=.045,d=(0,-1,0)):
    p=V(*p); d=unit(V(*d)); T.add('amber',ball(.0085,(1,1,1),14,10),'d8a040',p); X=stand(d)
    for i in range(9): a=i*TAU/9; o=X@V(math.cos(a),0,math.sin(a)); T.add('amber',cord([p+d*.005+o*.003,p+d*h*.4+o*.0065,p+d*h+o*(.0085+.002*(i%3))],lambda t:.0022*(1-.3*t),6,6),c)
    T.add('amber',cord([p+d*.013+X@V(math.cos(a)*.0072,0,math.sin(a)*.0072) for a in np.linspace(0,TAU,13)],.0016,0,6),'8a5a22')
def rocking():
    T=Shape('rocking_chair'); T.reach=.10; R=1.15
    for s in(-1,1):
        # a runner: a thick bow that curls up into a scroll in front, and ends in a small lift behind
        h=.022; g0,g1=math.radians(-25.5),math.radians(23.5); P=[(s*.268,R-math.cos(g)*(R-h),math.sin(g)*(R-h)) for g in np.linspace(g0,g1,46)]
        a=g1; p=V(*P[-1]); F=[]; turned_=0.
        while turned_<TAU*1.02: k=1/np.interp(turned_,[0,.6,2.6,TAU],[.30,.060,.036,.0155]); a+=k*.0050; turned_+=k*.0050; p=p+V(0,math.sin(a),math.cos(a))*.0050; F.append(tuple(p))
        a=g0; p=V(*P[0]); B=[]; turned_=0.
        while turned_<1.15: k=1/np.interp(turned_,[0,1.1],[.25,.045]); a-=k*.0050; turned_+=k*.0050; p=p-V(0,math.sin(a),math.cos(a))*.0050; B.append(tuple(p))
        Q=B[::-1]+P+F; n0=len(B)/len(Q); n1=(len(B)+len(P))/len(Q)
        bar(T,Q,lambda t:boxy(.038-.012*float(sm(n1,1,t)),.044*(1-.55*float(sm(n1-.05,1,t)))*(.35+.65*float(sm(0,n0+.05,t))),20,3.2),DARK,'wood_dark',0,(0,1,.01),5+s) if False else T.add('wood_dark',ribbon(Q,s,n0,n1),grain(*DARK,5+s))
        T.add('brass',at(lathe([(0,.0050),(.0070,.0044),(.0100,.0010),(.0100,-.002),(0,-.002)],14,20),V(*F[-1])*V(0,1,1)+V(s*(.268+.0135),0,0),(0,0,-90*s)),'dba844')
        # legs, and the posts of the back, which lean and bend outward
        post(T,[(s*.266,.046,.208),(s*.262,.36,.222),(s*.274,.690,.246)],.0205,OAKS,11+s)
        post(T,[(s*.264,.046,-.205),(s*.256,.38,-.222),(s*.247,.72,-.288),(s*.238,1.02,-.372),(s*.232,1.262,-.442)],.0220,OAKS,14+s,knots=((.12,.45),(.15,.2),(.34,.5),(.365,.2),(.66,.4),(.685,.2)),vase=.34,at_=.50)
        T.add('wood_dark',at(lathe([(0,.050),(.008,.0475),(.0150,.038),(.0205,.024),(.0190,.010),(.0100,.002),(.0175,-.004),(.0185,-.010),(.012,-.016),(0,-.016)],50,28),(s*.2315,1.272,-.445),(-14,0,0)),grain(*DARK,18+s))
        # rungs at the sides
        for y,z0,z1,r in((.205,.214,-.212,.0125),(.300,.219,-.219,.0105)): post(T,[(s*.262,y,z0),(s*.260,y+.004,z1)],r,OAKS,int(20+s+y*50),vase=.75,at_=.5,knots=((.30,.35),(.70,.35)),k=16,n=60)
        # an arm to hold on to: narrow at the back, broad where the hand lies, rolled over in front
        A=[(s*.247,.716,-.300),(s*.262,.694,-.20),(s*.284,.681,-.05),(s*.292,.682,.10),(s*.289,.690,.215),(s*.286,.692,.268),(s*.285,.684,.300),(s*.285,.665,.316),(s*.285,.644,.312),(s*.285,.632,.296),(s*.285,.637,.281)]
        bar(T,A,lambda t:boxy(.034+.040*float(sm(.10,.55,t))-.012*float(sm(.80,1,t)),.026-.006*float(sm(.70,1,t)),22,3.4),PALE,'wood_light',70,(0,1,0) if False else None,31+s); [T.add('brass',at(lathe([(0,.0040),(.0060,.0034),(.0085,.0008),(.0085,-.002),(0,-.002)],12,18),(s*.285+k*s*.031,.6470,.2985),(0,0,-90*s*k)),'dba844') for k in(-1,1)]
    for y,z,r in((.200,.214,.0145),(.300,-.219,.0125)): post(T,[(-.258,y,z),(.258,y,z)],r,OAKS,int(y*90),vase=.8,at_=.5,knots=((.26,.45),(.29,.2),(.71,.2),(.74,.45)),k=18,n=90)
    # the seat: a board with a rolled front edge, on an apron with a scalloped edge and a star
    T.add('wood',at(stone((.535,.040,.490),7,12,.80,.25),(0,.398,.004),(-5,0,0)),grain(*OAKS,40))
    ap=[(-.236,.030),(.236,.030),(.236,-.028)]+[(x,-.028-.022*(1-abs(((x+.236)/.118)%1*2-1)**2.2)*(1.0)) for x in np.linspace(.232,-.232,90)]+[(-.236,-.028)]
    T.add('wood_dark',at(plate(ap,.016,.004),(0,.372,.226)),grain(*DARK,41)); T.add('brass',at(plate(star(.0155,5,.46),.0040,.0012),(0,.374,.241)),'dba844'); [T.add('brass',at(plate(crescent(.0125),.0036,.0010),(s*.118,.372,.241),(0,0,0 if s<0 else 180)),'dba844') for s in(-1,1)]
    # the back: a rail below, slats that follow the spine, a broad one in the middle with the phases of the moon
    crest(T,1.135,-.408,-15.5,.243,False)
    bar(T,[(-.248,.560,-.250),(-.12,.566,-.283),(0,.568,-.292),(.12,.566,-.283),(.248,.560,-.250)],lambda t:boxy(.024,.050+.012*math.sin(t*PI),20,3.4),OAKS,'wood',30,(0,1,.25),44)
    for i,x in enumerate((-.176,-.112,0,.112,.176)):
        dz=-.040*(1-(x/.243)**2); mid=i==2; Q=[(x*.98,.575,-.250+dz),(x*.98,.72,-.262+dz*1.1),(x*.97,.90,-.318+dz*1.15),(x*.96,1.108,-.396+dz)]
        w=(lambda t:.052+.036*math.sin(PI*min(max(t*1.10-.05,0),1))**1.4) if mid else (lambda t:.020+.017*math.sin(PI*t)**1.2)
        T.add('wood_light',sweep(Q,lambda t:boxy(w(t),.0125,22,3.2),44,(0,0,1)),grain(*PALE,50+i))
        if mid:
            C=spline(Q,60)
            for t,kind in((.27,0),(.50,1),(.73,2)):
                j=int(t*60); d=unit(C[j+1]-C[j-1]); n=unit(np.cross(V(1,0,0),d)); n=n if n[2]>0 else -n; M=np.stack([V(1,0,0),d,np.cross(V(1,0,0),d)],1); M=M if (M@V(0,0,1))[2]>0 else M@rot(0,180,0); o=C[j]+M@V(0,0,.0055)
                T.add('brass',at(plate(disc(.0185,40) if kind==1 else crescent(.0185,28),.0032,.0010),o,M@rot(0,0,0 if kind<2 else 180)),'dba844')
    # a cushion of plum velvet, buttoned, with an amber cord around it
    W,Dp=.246,.232; spots=[(0,0),(-.100,-.088),(.100,-.088),(-.100,.092),(.100,.092)]
    def seat(q,g): k=squircle(g,4.6)[:,None]; o=q*np.where([True,False,True],k*np.array([1,1,Dp/W]),1); up=(q[:,1]>.030)*sm(0,.012,q[:,1]-.030); o[:,1]-=tufts(o,spots)*up; o[:,1]+=.004*np.sin(g*4+1)*sm(.12,.24,np.hypot(q[:,0],q[:,2]))*(q[:,1]>.02); return o
    C0=V(0,.417,.004); T.add('plum',at(lathe([(0,.0),(.17,.0),(.222,.007),(.243,.026),(.244,.040),(.226,.064),(.190,.080),(.13,.088),(.07,.090),(0,.090)],56,110,seat),C0,(-5,0,0)),velvet('4a2a58','7a4d86',3))
    g=np.linspace(0,TAU,110)[:-1]; k=squircle(g,4.6); L=[V(*C0)+rot(-5)@V(math.sin(a)*W*q*1.0,.033,math.cos(a)*Dp*q) for a,q in zip(g,k)]; T.add('amber',loop(L,.0060,330,10),twine('e0a848','8a5a22'))
    for x,z in spots: T.add('amber',at(lathe([(0,.0070),(.008,.0060),(.0125,.0015),(.0115,-.003),(0,-.003)],14,20),V(*C0)+rot(-5)@V(x,.0760,z)),'d8a040')
    # a pillow in the small of the back, a moon and stars embroidered on it
    def pil(q,g): k=1/np.maximum(np.abs(np.cos(g)),np.abs(np.sin(g)))**.74; o=np.stack([q[:,0]*k*1.12,q[:,1],q[:,2]*k*.92],1); o[:,1]*=1-.12*np.sin(g*5+1)**2*sm(.08,.17,np.hypot(q[:,0],q[:,2])); return o
    look=velvet('8a78b4','b4a2d4',6)
    c0,r0=V(.010,.690,-.232),(77,0,4); T.add('lilac',at(lathe([(0,-.050),(.07,-.049),(.120,-.036),(.150,-.012),(.1535,.0),(.150,.012),(.120,.038),(.07,.053),(0,.056)],70,150,pil),(0,0,0)),look); T.parts['lilac'][-1]=moved_(T.parts['lilac'][-1],c0,rot(*r0))
    # stitched on: a moon and stars that follow the roundness of the pillow
    def laid(shape,x,z,turn=0):
        q=at(shape,(x,z,0),(0,0,turn)); v,n=q.v.copy(),q.n.copy(); X,Z=v[:,0],-v[:,1]; H=lambda a,b:(lambda k,r:np.interp(r/k,[0,.07,.120,.150],[.056,.053,.038,.012]))(1/np.maximum(np.maximum(np.abs(a/1.12),np.abs(b/.92))/np.maximum(np.hypot(a/1.12,b/.92),1e-6),.6)**.74,np.hypot(a/1.12,b/.92))
        q.v=np.stack([X,H(X,Z)+v[:,2]+.0004,Z],1); q.n=np.stack([n[:,0],n[:,2],-n[:,1]],1); q.axis=V(1,0,0); T.add('amber',moved_(q,c0,rot(*r0)),lambda p:flatc(p,'f0cf7e')*(.86+.16*np.sin((p[:,0]+p[:,1])*1500))[:,None])
    laid(plate(crescent(.052,40),.0045,.0018),-.006,.002,18)
    for x_,z_,r_ in((.052,.040,.015),(.070,-.030,.011),(-.088,.052,.010),(-.084,-.050,.012),(.030,.000,.010)): laid(plate(star(r_,5,.46),.0040,.0014),x_,z_,x_*400)
    g=np.linspace(0,TAU,121)[:-1]; k=1/np.maximum(np.abs(np.cos(g)),np.abs(np.sin(g)))**.74; T.add('cream',loop([c0+rot(*r0)@V(math.sin(a)*.1545*q*1.12,0,math.cos(a)*.1545*q*.92) for a,q in zip(g,k)],.0050,360,8),twine('efe0c0','a88c60'))
    for sx in(-1,1):
        for sz in(-1,1): q=.1545*2**.37/2**.5; tassel(T,c0+rot(*r0)@V(sx*q*1.16,0,sz*q*.96),'c8912f',.034,(sx*.5,-.8 if sz>0 else -.35,.25))
    blanket(T)
    place('props/rocking_chair','Visual/Rocker/Model','rocking_chair')
def moved_(q,c,M): q.v=q.v@M.T+c; q.n=unit(q.n@M.T); q.axis=M@np.asarray(q.axis,float); return q
def ribbon(Q,s,n0,n1):
    # a bow of wood in the plane x = const, higher than broad; its section turns with it
    Q=np.array(Q); m=len(Q); T_=unit(np.gradient(Q,axis=0)); rows=[]
    for i in range(m):
        t=i/(m-1); X=V(1,0,0); U=unit(np.cross(T_[i],X)); w=.040-.012*float(sm(n1,1,t)); h=.044*(1-.50*float(sm(n1-.02,1,t)))*(.42+.58*float(sm(0,n0+.06,t))); o=boxy(w,h,22,3.4); rows.append(Q[i]+o[:,:1]*X+o[:,1:]*U)
    rows=[Q[0][None],Q[0]+(rows[0]-Q[0])*.7]+rows+[Q[-1]+(rows[-1]-Q[-1])*.7,Q[-1][None]]; p=grid(rows,False,None,None,'rope'); p.axis=V(0,0,1); return p
def blanket(T):
    # knitted, a cable in every stripe, thrown over the left arm (seen by whoever sits: the right one)
    x0,ytop=-.286,.7010; C_=('8e3a4a','ead9b4','66805e','d49a3c','8e3a4a','ead9b4','66805e'); L0,L1=-.225,.150; r=.043; S1,S2=.255,.150
    def base(u,v,o):
        # v runs from the hem outside over the arm to the hem inside
        a=v*(S1+math.pi*r+S2); 
        if a<S1: q=V(x0-r-.006*math.sin((S1-a)*9),ytop-r*.55-(S1-a),0); n=V(-1,0,0)
        elif a<S1+math.pi*r: g=(a-S1)/r; q=V(x0-math.cos(g)*r,ytop-r*.55+math.sin(g)*r*.62,0); n=V(-math.cos(g),math.sin(g),0)
        else: q=V(x0+r+.004*math.sin((a-S1)*9),ytop-r*.55-(a-S1-math.pi*r),0); n=V(1,0,0)
        z=L0+(L1-L0)*u; hang=sm(.55,0,v) if a<S1 else sm(.70,1,v)*.7; q[1]+=max(0,-.08-z)*.09; q[2]=z+.010*math.sin(v*7)*hang+.012*(u-.5)*float(hang); fold=.0075*math.sin(u*17+v*2.4)*float(hang); k=(u*7)%1-.5; ph=v*62
        knit=.0036*math.exp(-((k-.16*math.sin(ph))/.11)**2)+.0036*math.exp(-((k+.16*math.sin(ph))/.11)**2)+.0012*abs(math.sin(u*7*PI*6))*(1 if abs(k)>.30 else .3)
        return q+n*(o+fold+(knit if o>.002 else 0))
    for o,up in((.0068,1),(.0006,-1)):
        s_=sheet(112,150,lambda u,v,o=o:base(u,v,o),(0,up,0)); U=np.repeat(np.linspace(0,1,113),151); W=np.tile(np.linspace(0,1,151),113); i=np.minimum((U*7).astype(int),6); k=(U*7)%1-.5; ph=W*62
        # the sign of its normals: the sheet closes over the top, so each half has to look outward by itself
        e=np.array([base(a,b,o+.004)-base(a,b,o-.004) for a,b in zip(U[::7],W[::7])]); 
        if (np.einsum('ij,ij->i',s_.n[::7],e).sum()<0)==(up>0): s_.n=-s_.n; s_.f=s_.f[:,::-1]
        deep=np.minimum(np.abs(k-.16*np.sin(ph)),np.abs(k+.16*np.sin(ph))); c=np.array([col(h) for h in C_])[i]*(1.12-.42*sm(.05,.16,deep)*sm(.36,.24,np.abs(k))-.30*(np.abs(k)>.465))[:,None]*(.92+.16*np.sin(W*330)*np.sin(U*150))[:,None]
        q=T.put('blanket',s_); q.tint=np.minimum(c/np.maximum(alb('blanket'),.01),1.97)
    for i in range(30):
        u=(i+.5)/30; h=C_[min(int(u*7),6)]
        for v,l in((0.,.040),(1.,.034)): p=base(u,v,.0035); T.add('blanket',cord([p+V(0,.006,0),p+V(0,-l*.45,.002*math.sin(i)),p+V(.003*math.sin(i*2.1),-l,.004*math.sin(i*1.7))],lambda t:.0034-.0012*t+.0016*math.exp(-((t-.18)/.07)**2),10,7),h)
def garden():
    T=Shape('garden_chair'); T.reach=.10; Y=.415
    # a saddle of one piece of wood, hollowed for whoever it was made for
    def f(p):
        x,y,z=p[:,0],p[:,1],p[:,2]; a=np.arctan2(x,z); r=np.hypot(x/1.045,z/.96); R_=.236*(1+.075*np.abs(np.cos(a))**3*(z>0)+.02*np.cos(4*a)); d2=r-R_; hollow=.013*(np.exp(-((np.abs(x)-.082)/.070)**2-((z+.012)/.135)**2))+.004*np.exp(-(r/.16)**2); top=y-(.019-hollow); low=-.019-y+.010*sm(.17,.24,r); dy=np.maximum(top,low); q=.0125; return np.hypot(np.maximum(d2+q,0),np.maximum(dy+q,0))+np.minimum(np.maximum(d2,dy)+q,0)-q+.0022*np.exp(-((d2+.022)/.0032)**2)*(y>0)
    T.add('wood',at(skin(f,(-.275,-.04,-.26),(.275,.04,.275),.0058),(0,Y,0)),grain(*OAKS,60))
    feet=[(x*.222,.004,z*.222-.01) for x,z in((-1,1),(1,1),(-1,-1),(1,-1))]; tops=[(x*.148,Y-.012,z*.143) for x,z in((-1,1),(1,1),(-1,-1),(1,-1))]
    for i,(a,b) in enumerate(zip(feet,tops)): post(T,[b,a],.0270,DARK,61+i,'wood_dark',vase=.55,at_=.36,knots=((.60,.45),(.63,.2),(.90,.35)))
    on=lambda i,y:V(*feet[i])+(V(*tops[i])-V(*feet[i]))*((y-.004)/(Y-.016))
    for s in(0,1): post(T,[on(s,.170),on(s+2,.170)],.0125,DARK,70+s,'wood_dark',vase=.8,at_=.5,knots=((.30,.4),(.70,.4)),k=16,n=60)
    a,b=(on(0,.170)+on(2,.170))/2,(on(1,.170)+on(3,.170))/2; post(T,[a,b],.0135,DARK,73,'wood_dark',vase=.8,at_=.5,knots=((.24,.45),(.27,.2),(.73,.2),(.76,.45)),k=16,n=80)
    # the bow for the arms: one bent rod, around the back and out to two hands with scrolls
    A=[(.262,.676,.226),(.284,.684,.196),(.300,.690,.120),(.299,.694,.02),(.276,.700,-.090),(.210,.706,-.182),(.110,.709,-.231),(0,.710,-.246)]; A=A+[(-x,y,z) for x,y,z in A[-2::-1]]
    wide=lambda t:.029+.030*float(sm(.24,.07,t)+sm(.76,.93,t)); T.add('wood_light',sweep(A,lambda t:boxy(.024 if False else wide(t),.0235,22,3.2),130,(0,1,0)),grain(*PALE,75))
    for s in(-1,1):
        q=[(s*.262,.676,.222),(s*.258,.668,.244),(s*.256,.650,.252),(s*.256,.635,.243),(s*.257,.632,.229),(s*.258,.641,.222)]; T.add('wood_light',sweep(q,lambda t:boxy(.056-.012*t,.0225-.007*t,22,3.2),26,None),grain(*PALE,76+s)); [T.add('brass',at(lathe([(0,.0040),(.0052,.0034),(.0076,.0008),(.0076,-.002),(0,-.002)],12,18),(s*.257+k*.0225,.6440,.2385),(0,0,-90*k)),'dba844') for k in(-1,1)]
        post(T,[(s*.214,Y+.010,.100),(s*.291,.684,.128)],.0165,OAKS,80+s,vase=.6,at_=.45)
        for i,(x0,z0,x1,z1) in enumerate(((.226,.005,.296,.022),(.214,-.085,.279,-.078))): post(T,[(s*x0,Y+.010,z0),(s*x1,.688,z1)],.0098,OAKS,int(83+i+s*3),vase=.6,at_=.42,knots=(),k=14,n=40)
    # the back: tall spindles through the bow up to the rail, a pierced board in the middle
    crest(T,.905,-.300,-12.5,.212,True)
    for i,x in enumerate((-.168,-.118,-.070,.070,.118,.168)):
        dz=-.046*(1-(x/.212)**2); post(T,[(x*.94,Y+.010,-.150-.060*math.cos(x*8)),(x*1.0,.700,-.212+dz*.72),(x*1.0,.875,-.288+dz)],.0098,OAKS,90+i,vase=.55,at_=.36,knots=((.545,.35),(.575,.35)),k=14,n=70)
    def splat(p):
        x,y,z=p[:,0],p[:,1],p[:,2]; t=np.clip(y/.45,0,1); w=.024+.020*np.sin(np.clip(t*1.22-.16,0,1)*PI)**1.3+.010*sm(.12,0,t)+.006*sm(.88,1,t); zc=-.205-.060*t-.062*t*t; d2=np.maximum(np.abs(x)-w,np.maximum(-y,y-.470)); dz=np.abs(z-zc)-.0068; r=.004; d=np.hypot(np.maximum(d2+r,0),np.maximum(dz+r,0))+np.minimum(np.maximum(d2,dz)+r,0)-r
        h=np.hypot(x,(y-.120)*.62)-.0125; k=np.hypot(x,(y-.350)*.62)-.0100; return np.maximum(d,-np.minimum(h,k))
    T.add('wood_light',at(skin(splat,(-.056,-.006,-.345),(.056,.476,-.185),.0040),(0,Y+.010,0)),grain(*PALE,99))
    t=.235/.45; T.add('brass',at(plate(star(.0215,8,.60),.0036,.0012),(0,Y+.245,-.205-.060*t-.062*t*t+.0062),(-15,0,0)),'dba844'); T.add('brass',at(lathe([(0,.0050),(.0070,.0042),(.0100,.0010),(0,0)],14,22),(0,Y+.245,-.205-.060*t-.062*t*t+.0080),(75,0,0)),'e6b452')
    # a round cushion: twelve rays around a button
    def ray(q,g):
        r=np.hypot(q[:,0],q[:,2]); o=q*V(1.04,1,.96); up=q[:,1]>.030; o[:,1]-=up*(.0085*np.abs(np.cos(g*6))**9*np.exp(-((r-.105)/.062)**2)+.017*np.exp(-(r/.026)**2)); return o*np.stack([1+.016*np.abs(np.sin(g*6))*sm(.13,.19,r),1+0*g,1+.016*np.abs(np.sin(g*6))*sm(.13,.19,r)],1)
    look=lambda p:mix(velvet('b5722a','d99a42',5)(p),flatc(p,'f0cc7c'),.55*sm(.90,.99,np.abs(np.cos(np.arctan2(p[:,0]/1.04,p[:,2]/.96)*6)))*sm(.03,.06,np.hypot(p[:,0],p[:,2]))*sm(.19,.15,np.hypot(p[:,0],p[:,2]))); look.own=1
    T.add('amber',at(lathe([(0,.0),(.13,.0),(.178,.006),(.194,.025),(.193,.037),(.176,.054),(.135,.066),(.080,.069),(.030,.069),(0,.069)],56,168,ray),(0,Y+.016,.004)),look); g=np.arange(90)/90*TAU; T.add('plum',loop([(math.sin(a)*.1955*1.04*(1+.016*abs(math.sin(a*6))),Y+.047,.004+math.cos(a)*.1955*.96*(1+.016*abs(math.sin(a*6)))) for a in g],.0056,300,10),twine('8a4f9a','4a2a58')); T.add('plum',at(lathe([(0,.0085),(.010,.0072),(.0155,.0015),(.014,-.003),(0,-.003)],14,24),(0,Y+.069,.004)),'6a3f7c')
    for s in(-1,1): 
        K=V(s*.150,Y+.044,-.128); T.add('plum',cord([K,K+V(s*.012,.010,-.028),K+V(s*.004,.022,-.052),K+V(-s*.014,.012,-.040),K+V(0,.004,-.016)],.0036,30,8),'6a3f7c'); T.add('plum',cord([K+V(0,.004,-.024),K+V(s*.018,-.012,-.030),K+V(s*.022,-.034,-.022)],lambda t:.0036-.001*t,12,8),'6a3f7c')
    place('props/garden_chair','Visual/Chair','garden_chair')
def rug():
    # braided from old robes, round and round, with the moon going through its phases along the border
    T=Shape('balcony_rug'); T.reach=.05; A,B=1.02,.67; N,M=132,640; coils=16
    t=np.linspace(0,1,N+1); g=np.arange(M)/M*TAU; tt,gg=np.meshgrid(t,g,indexing='ij'); per=(A*.5+B*.5)
    x,z=np.sin(gg)*A*tt,np.cos(gg)*B*tt; k=(tt*coils)%1; c=np.minimum((tt*coils).astype(int),coils-1); arc=gg*per*tt
    bump=np.abs(np.sin(k*PI))**.55; plait=.5+.5*np.sin(arc*150+c*2.1+np.where(k>.5,1.6,-1.6)); y=.0024+.0050*bump+.0020*plait*bump+.0018*(noise3(np.stack([x*3,z*3,0*x],-1).reshape(-1,3),3).reshape(x.shape)-.5); y=np.where(tt>=1,.0006,y)
    ring=['2c2348','33284f','3a2c5a','33284f','3a2c5a','2f2a56','3f7a7c','d39a3e','d9c494','4a2a58','4a2a58','4a2a58','d9c494','d39a3e','8a3446','5a2a4a']
    P=np.stack([x,y,z],-1).reshape(-1,3); C=np.array([col(h) for h in ring])[c].reshape(-1,3); r_=np.random.default_rng(6); patch=np.array([[r_.uniform(.80,1.22) for _ in range(64)] for _ in range(coils)]); C=C*patch[c,(gg/TAU*(8+c*3)).astype(int)%64].reshape(-1,1)
    def paint(m,h,a=1.): nonlocal C; C=mix(C,np.tile(col(h),(len(C),1)),m.reshape(-1)*a)
    # the moon twelve times around, on the three dark coils of the border
    mid=(9+1.5)/coils; S=np.concatenate([[0],np.cumsum(np.hypot(np.diff(np.sin(np.linspace(0,TAU,2001))*A*mid),np.diff(np.cos(np.linspace(0,TAU,2001))*B*mid)))]); G=np.linspace(0,TAU,2001); n=16
    for i in range(n):
        a=np.interp((i+.5)/n*S[-1],S,G); cx,cz=math.sin(a)*A*mid,math.cos(a)*B*mid; out=unit(V(math.sin(a)/A,0,math.cos(a)/B)); al=V(out[2],0,-out[0]); u=(x-cx)*al[0]+(z-cz)*al[2]; v=(x-cx)*out[0]+(z-cz)*out[2]; R_=.047; ph=(i%8)/8; d=np.hypot(u,v)
        if i%8==0: # new moon: only its rim
            paint(sm(.0065,.0025,np.abs(d-R_*.92)),'d9c494')
        else:
            q=math.cos(ph*TAU); half=np.sqrt(np.maximum(R_**2-v**2,0)); lit=(u>half*q) if ph<.5 else (u<-half*q); paint(sm(R_,R_-.004,d)*lit,'f0dca8' if i%8!=4 else 'f3c860')
        # and a star between one and the next
        a=np.interp(i/n*S[-1],S,G); cx,cz=math.sin(a)*A*mid,math.cos(a)*B*mid; d=np.hypot(x-cx,z-cz); w=np.arctan2(x-cx,z-cz); paint(sm(1,.75,d/(.019*(.60+.40*np.cos(w*5)))),'d39a3e')
    # stars in the middle, large and small, where nobody has put a chair
    q=np.random.default_rng(12)
    for i in range(46):
        a,b=q.uniform(0,TAU),math.sqrt(q.uniform(0,1))*.36; cx,cz=math.sin(a)*A*b,math.cos(a)*B*b; r=q.uniform(.008,.020); d=np.hypot(x-cx,z-cz); w=np.arctan2(x-cx,z-cz)+a; paint(sm(1,.7,d/(r*(.58+.42*np.cos(w*5)))),('e8c070','d9d0e8')[i%3==0])
    C=C*(.52+.58*bump.reshape(-1,1))*(.80+.32*plait.reshape(-1,1)); I=np.arange((N+1)*M).reshape(N+1,M); a,b,c_,d=I[:-1],np.roll(I[:-1],-1,1),np.roll(I[1:],-1,1),I[1:]; F=np.concatenate([np.stack([a,b,c_],-1).reshape(-1,3),np.stack([a,c_,d],-1).reshape(-1,3)]); nn=normals(P,F)
    if nn[:,1].sum()<0: nn=-nn
    f=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]])[:,1]; F=np.where((f>0)[:,None],F[:,::-1],F); p=Piece(P,nn,F,None,(1,0,0),'sheet'); w=T.put('blanket',p); w.tint=np.minimum(C/np.maximum(alb('blanket'),.01),1.97)
    # a short fringe where the last coil was sewn down
    for i in range(150):
        a=np.interp(i/150*S[-1],S,G); o=unit(V(math.sin(a)/A,0,math.cos(a)/B)); e=V(math.sin(a)*A,0,math.cos(a)*B); s=V(o[2],0,-o[0])*rng.uniform(-.012,.012); T.add('cream',cord([e-o*.012+V(0,.0060,0),e+o*.010+V(0,.0055,0),e+o*rng.uniform(.030,.042)+s+V(0,.0022,0)],lambda t:.0036-.0012*t+.0016*math.exp(-((t-.42)/.08)**2),9,6),'d9c494' if i%2 else 'c8b080')
    place('room/balcony','Rug','balcony_rug',at=(1.70,0,-6.90))
run('porch',rocking,garden,rug)
