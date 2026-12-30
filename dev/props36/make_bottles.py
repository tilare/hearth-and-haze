# The bottles on the apothecary table: three small ones, a bottle of wine, a round flask. Real glass, with something in it.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
S='props/apothecary_table'
def glass(T,mat,at_,prof,t=.0016,seg=56,warp=None,n=46):
    # prof: from the middle of the foot up to the lip, which turns a little way in. One wall is enough: more of them only turn milky
    P=spline(prof,n); r,y=P[-1]; T.put(mat,shell([tuple(q) for q in P if q[0]>.001]+[(r-t,y-t*.2),(r-t*1.3,y-t*2),(r-t*1.3,y-t*5)],0,seg,warp),at_); return P
def inside(P,top,t=.0024):
    # what fills it: the outline a little further in, cut level at the top
    d=np.gradient(P,axis=0); N=unit(np.stack([d[:,1],-d[:,0]],1)); I=P-N*t; I=I[(I[:,0]>.001)&(I[:,1]<top)]; I[:,1]=np.maximum(I[:,1],P[:,1].min()+t); return [(0,I[0,1])]+[tuple(q) for q in I]+[(I[-1,0],top),(I[-1,0]*.93,top-.0005),(0,top-.0006)]
def r_at(P,y): q=P[np.argsort(P[:,1])]; return float(np.interp(y,q[:,1],q[:,0]))
def cork(T,at_,r,y,h=.014,sink=.010):
    T.add('wood_light',lathe([(0,y-sink),(r*.86,y-sink),(r*.95,y),(r*1.05,y+h*.55),(r*1.02,y+h*.92),(r*.90,y+h),(0,y+h)],0,32,lambda q,g:q*(1+.02*np.sin(g*5+q[:,1]*300))[:,None]*V(1,0,1)+q*V(0,1,0)),lambda p:mix(flatc(p,'c99a66'),flatc(p,'7a5030'),sm(.60,.74,noise3(p*420,3)))*(.85+.3*noise3(p*160,5))[:,None],at_)
def label(T,at_,P,y0,h,w,yaw=0.,old='efe0bf',edge='a8824e',seed=0,slant=0.):
    # paper that follows the glass; returns where a point of it is
    o=V(*at_); R=rot(0,yaw,0)
    def pt(x,y,off=.0006): yy=y0+y+x*slant; r=r_at(P,yy)+off; a=x/r; return o+R@V(math.sin(a)*r,yy,math.cos(a)*r)
    def f(u,v): e=.0006*math.sin(v*31+seed)+.0004*math.sin(v*77); x=(u-.5)*(w+e*2*(1 if u in(0.,1.) else 0)); y=h*v+.0005*math.sin(u*37+seed)*(1 if v in(0.,1.) else 0); return pt(x,y)
    q=sheet(26,16,f,R@V(0,0,1)); uv=np.array([(i/26,j/16) for j in range(17) for i in range(27)]) if len(q.v)==27*17 else None
    def look(p):
        L=(p-o)@R; x=np.arctan2(L[:,0],L[:,2])*np.hypot(L[:,0],L[:,2]); y=L[:,1]-y0-x*slant; d=np.minimum(np.minimum(w/2-np.abs(x),y),h-y); return mix(flatc(p,old),flatc(p,edge),.75*sm(.0045,.0,d)+.35*sm(.55,.8,noise3(p*150,seed)))
    T.add('cream',q,look); return pt
def line(T,pt,P,r=.00045,h='4a2f3c',mat='wood_dark'): T.add(mat,cord([pt(x,y,.0009) for x,y in P],r,max(8,len(P)*3),6),h)
def onto(T,pt,shape,x,y,mat,h,off=.0007,k=1.):
    a,b,c=pt(x,y,off),pt(x+.0005,y,off),pt(x,y+.0005,off); X=unit(b-a); Y=unit(c-a); Z=np.cross(X,Y); T.add(mat,shape,h,a,np.stack([X,np.cross(Z,X),Z],1),k)
def frame(T,pt,w,h,m=.0025):
    a,b=w/2-m,h-m; line(T,pt,[(-a+i*2*a/8,m) for i in range(9)]); line(T,pt,[(-a+i*2*a/8,b) for i in range(9)]); [line(T,pt,[(s*a,m+(b-m)*i/6) for i in range(7)]) for s in(-1,1)]
def script(T,pt,x0,x1,y,seed=0):
    g=np.random.default_rng(seed); n=int((x1-x0)/.0014); line(T,pt,[(x0+(x1-x0)*i/n,y+(.0008*(-1)**i)*g.uniform(.4,1.5)) for i in range(n+1)],.00038)
def wax(T,at_,P,y0,y1,h,seed=0,n=9,drop=.012):
    # dipped into wax, which ran down
    g0=np.random.default_rng(seed); L=g0.uniform(.15,1.,n)*drop; k=lambda g:np.interp((g/TAU*n)%n,np.arange(n+1),np.append(L,L[0])); w=lambda g:.5+.5*np.cos(((g/TAU*n)%1-.0)*TAU)
    top=r_at(P,y1-.001); ys=np.linspace(0,1,16); prof=[(0,y1+.0105),(top*.80,y1+.0105),(top*1.02,y1+.0085),(top*1.10,y1+.002)]+[(r_at(P,y1-(y1-y0)*t)+.0016,y1-(y1-y0)*t) for t in ys]+[(r_at(P,y0)-.0002,y0-.0006)]
    def warp(q,g):
        t=np.clip((y1-q[:,1])/(y1-y0),0,1); d=k(g)*w(g)**1.5*t**2; y=q[:,1]-d; f=q[:,1]<y1; r=np.hypot(q[:,0],q[:,2]); rr=np.array([r_at(P,v) for v in y])+(.0016+.0010*w(g)*t)*(t<.999)+(-.0002)*(t>=.999); rr=np.where(f,rr,r); return np.stack([np.sin(g)*rr,y,np.cos(g)*rr],1)
    T.add('red_cap',lathe(prof,0,72,warp),lambda p:flatc(p,h)*(.82+.36*noise3(p*V(130,60,130),seed))[:,None],at_)
def small():
    T=Shape('small_bottles'); place(S,'Visual/SmallBottles1','small_bottles',stay=True)
    # sands from three places one should not go to, in layers
    o=(-.080,0,.002); P=glass(T,'glass_sage',o,[(0,.0022),(.014,.0016),(.0225,.0002),(.0262,.004),(.0268,.020),(.0268,.046),(.0262,.056),(.0215,.066),(.0128,.0735),(.0100,.080),(.0098,.092),(.0128,.0945),(.0132,.0985),(.0108,.1005)])
    ys=[.0036,.016,.024,.035,.0465]; C=['c0503a','f2c054','4a93a6','f0e2c0']
    for i in range(4):
        r=r_at(P,.03)-.0024; a,b=ys[i],ys[i+1]; w=lambda q,g,i=i,a=a,b=b:q+np.stack([0*g,np.where(q[:,1]>(a+b)/2,.0014*np.sin(g*3+i*2),.0014*np.sin(g*3+(i-1)*2)*(i>0))*np.hypot(q[:,0],q[:,2])/r,0*g],1)
        T.add('sand',lathe([(0,a),(min(r,r_at(P,a+.001)-.0022),a),(r,min(a+.002,b)),(r,b),(0,b+(.003 if i==3 else 0))],0,48,w),lambda p,c=C[i]:flatc(p,c)*(.70+.6*noise3(p*900,i))[:,None],o)
    cork(T,o,.0092,.1000); T.add('rope',loop([V(*o)+V(math.sin(a)*.0112,.082+.0006*math.sin(a*2),math.cos(a)*.0112) for a in np.linspace(0,TAU,17)[:-1]],.0011,48,8),twine('c9a56c','8a6638')) ; T.add('rope',cord([V(*o)+V(*q) for q in((.004,.082,.0108),(.010,.076,.018),(.012,.066,.0265),(.011,.060,.0285))],.0008,16,6),'b08a54')
    T.add('cream',at(plate([(-.0075,0),(-.0075,-.017),(.0075,-.017),(.0075,0),(.0040,.0042),(-.0040,.0042)],.0011,.0003),(0,0,0)),lambda p:mix(flatc(p,'ecdcb8'),flatc(p,'b9925c'),.8*sm(.45,.8,noise3(p*200))),V(*o)+V(.0110,.0565,.0293),rot(-4,14,6)); T.add('wood_dark',at(plate(crescent(.0040,24),.0004,.0001),(0,0,0)),'5a3446',V(*o)+V(.0112,.0470,.0304),rot(-4,14,30))
    # something plum-colored that rises in bubbles
    o=(-.004,0,-.002); P=glass(T,'bottle_glass',o,[(0,.0022),(.010,.0016),(.0195,.0003),(.0262,.007),(.0288,.020),(.0278,.032),(.0215,.044),(.0120,.055),(.0085,.066),(.0080,.090),(.0080,.110),(.0112,.1125),(.0118,.1165),(.0094,.1190)])
    T.add('liquid',lathe(inside(P,.0760),0,56),lambda p:mix(flatc(p,'b02a78'),flatc(p,'ff80b8'),sm(.02,.070,p[:,1]))*(.9+.2*noise3(p*90))[:,None],o); g=np.random.default_rng(3)
    for i in range(16): a=g.uniform(0,TAU); y=g.uniform(.008,.060); r=r_at(P,y)-.0021; T.add('lilac',ball(g.uniform(.0007,.0018),seg=10,rings=8),'e8b4e4',V(*o)+V(math.sin(a)*r,y,math.cos(a)*r))
    wax(T,o,P,.1050,.1185,'7d2f38',4,7,.016); T.add('brass',hoop(.0102,.0017,32),'d6a040',V(*o)+V(0,.0645,0)); T.add('brass',at(plate(crescent(.0085,30),.0018,.0005),(0,0,0)),'ecc060',V(*o)+V(-.001,.052,.0166),rot(-34,0,-20)); T.add('brass',cord([V(*o)+V(0,.0645,.0102),V(*o)+V(-.0004,.0600,.0132)],.0006,6,6),'d6a040')
    # tincture in a fluted bottle with a ground stopper
    o=(.074,0,.004); flute=lambda q,g:q*(1-.030*np.abs(np.sin(g*9))*sm(.004,.010,q[:,1])*sm(.066,.058,q[:,1]))[:,None]*V(1,0,1)+q*V(0,1,0); P=glass(T,'glass_amber',o,[(0,.0026),(.016,.0020),(.0245,.0003),(.0280,.005),(.0282,.030),(.0280,.056),(.0245,.064),(.0150,.0705),(.0128,.0760),(.0150,.0785),(.0152,.0815),(.0122,.0835)],.0018,108,flute)
    T.add('liquid',lathe(inside(P,.0470,.0034),0,56),lambda p:mix(flatc(p,'8a3c10'),flatc(p,'d98a2c'),sm(.01,.046,p[:,1])),o)
    T.add('glass_amber',lathe([(0,.0740),(.0085,.0740),(.0100,.0815),(.0118,.0850),(.0075,.0875),(.0070,.0895),(.0125,.0950),(.0135,.1010),(.0100,.1075),(0,.1100)],40,40),None,o)
    pt=label(T,o,P,.018,.030,.036,8,seed=2); frame(T,pt,.036,.030); onto(T,pt,plate(star(.0062,6,.42),.0006,.0002),0,.0200,'brass','c9862c'); script(T,pt,-.011,.011,.0095,1); script(T,pt,-.007,.008,.0060,2)
def wine():
    T=Shape('wine_bottle'); place(S,'Visual/Bottle1','wine_bottle',stay=True); o=(0,0,0)
    P=glass(T,'glass_green',o,[(0,.016),(.018,.012),(.034,.0035),(.0460,.0002),(.0535,.0055),(.0555,.030),(.0555,.100),(.0550,.165),(.0530,.190),(.0440,.214),(.0290,.236),(.0195,.256),(.0168,.290),(.0162,.326),(.0200,.3290),(.0206,.3370),(.0188,.3420)],.0024,72,None,70)
    T.add('liquid',lathe(inside(P,.1580,.0036),0,64),lambda p:mix(flatc(p,'5a1428'),flatc(p,'a02c48'),sm(.02,.158,p[:,1])),o); wax(T,o,P,.3080,.3415,'8f2f34',8,11,.040)
    T.add('red_cap',lathe([(0,0),(.0105,0),(.0118,.0010),(.0112,.0030),(.0085,.0034),(.0080,.0026),(0,.0026)],0,36,lambda q,g:q*(1+.05*np.sin(g*3+1))[:,None]*V(1,0,1)+q*V(0,1,0)),'8f2f34',(.016,.2000,.0484),rot(66,18,0)); T.add('red_cap',at(plate(star(.0062,5,.45),.0010,.0003),(0,0,0)),'b04a48',V(.0166,.2010,.0508),rot(-24,18,0))
    # the label: a moon over the hills where the grapes grow, and a line about the year
    pt=label(T,o,P,.050,.098,.108,0,seed=5); frame(T,pt,.108,.098,.0040); frame(T,pt,.108,.098,.0058)
    hill=lambda h,a,f,c,off,q:T.add('leaf' if q else 'plum',sheet(36,4,lambda u,v:pt((u-.5)*.0920,.0300+v*(h+a*math.sin(u*f)),off),(0,0,1)),c)
    hill(.024,.0070,6.0,'6a5a86',.00085,0); hill(.014,.0050,9.0,'5c7a48',.00105,1)
    for i in range(9): x=-.038+i*.0095; line(T,pt,[(x,.0335),(x+.0010,.0370),(x-.0006,.0405)],.0005,'3c5230','leaf'); [onto(T,pt,ball(.0011,(1,1,.5),8,6),x+dx,.0392+dy,'plum','6a2a5a',.0012) for dx,dy in((-.0014,0),(.0014,.0004),(0,-.0016))]
    onto(T,pt,plate(crescent(.0125,36),.0008,.0002),.004,.0740,'brass','d69a36',.0008); [onto(T,pt,plate(star(.0030,5,.45),.0007,.0002),x,y,'brass','d69a36',.0008) for x,y in((-.030,.078),(-.018,.069),(.030,.080),(.036,.066))]
    line(T,pt,[(x,.0282) for x in np.linspace(-.044,.044,12)],.0006); script(T,pt,-.036,.036,.0205,7); script(T,pt,-.022,.022,.0125,9)
def flask():
    T=Shape('potion_flask'); place(S,'Visual/Potion2','potion_flask',stay=True); o=(0,0,0)
    P=glass(T,'bottle_glass',o,[(0,.0115),(.020,.0105),(.036,.0125),(.0545,.0235),(.0632,.0480),(.0612,.0780),(.0485,.1080),(.0300,.1330),(.0185,.1520),(.0152,.1720),(.0150,.1960),(.0195,.2010),(.0202,.2060),(.0172,.2090)],.0022,72,None,64)
    # night in it, lighter toward the top, with a few stars that never sink
    T.add('potion',lathe(inside(P,.0960,.0032),0,72),lambda p:mix(mix(flatc(p,'4630b4'),flatc(p,'a850d8'),sm(.02,.075,p[:,1]+.016*np.sin(np.arctan2(p[:,0],p[:,2])*2+p[:,1]*60))),flatc(p,'e0a4f0'),sm(.080,.0965,p[:,1])),o); g=np.random.default_rng(12)
    for i in range(34):
        a=g.uniform(0,TAU); y=g.uniform(.022,.090); r=r_at(P,y)-.0030; d=V(math.sin(a),0,math.cos(a)); s=(r_at(P,y+.002)-r_at(P,y-.002))/.004; n=unit(d-V(0,s,0)); T.put('teal_glow' if i%4 else 'window_light',plate(star(g.uniform(.0011,.0030),4 if i%3 else 5,.36),.0005,.0001),V(*o)+d*r+V(0,y,0),aim(n,g.uniform(0,90)))
    # a stand of brass, a collar and a chain with a moon
    T.add('brass',lathe([(.0300,.0120),(.0415,.0125),(.0450,.0160),(.0455,.0205),(.0430,.0190),(.0400,.0145),(.0300,.0130)],0,64),'c98f36',o)
    for i in range(3): a=i*TAU/3+.5; d=V(math.sin(a),0,math.cos(a)); T.add('brass',cord([d*.0420+V(0,.0165,0),d*.0520+V(0,.0135,0),d*.0540+V(0,.0055,0),d*.0500+V(0,.0035,0)],lambda t:.0036+.0008*math.sin(t*PI),16,10),'c98f36'); T.add('brass',ball(.0050,(1,.75,1),16,10),'e0b050',d*.0515+V(0,.0037,0))
    T.add('brass',lathe([(.0168,.1580),(.0195,.1582),(.0202,.1610),(.0182,.1630),(.0180,.1690),(.0194,.1710),(.0190,.1732),(.0156,.1735)],0,56),'d6a040',o); [T.add('brass',ball(.0015,seg=10,rings=8),'f0c862',(math.sin(a)*.0184,.1660,math.cos(a)*.0184)) for a in np.arange(14)/14*TAU]
    ch=spline([(-.0185,.1605,.0060),(-.0200,.1380,.0260),(-.0070,.1040,.0480),(.0040,.0960,.0545),(.0150,.1040,.0470),(.0210,.1380,.0250),(.0185,.1605,.0060)],200); 
    for i in range(0,200,5):
        q=ch[i].copy(); r=np.hypot(q[0],q[2]); m=r_at(P,q[1])+.0014; q[0]*=m/r; q[2]*=m/r; T.add('brass',at(hoop(.0017,.00048,14),(0,0,0)),'dba844',q,stand(unit(V(q[0],0,q[2])+V(0,.4*(-1)**(i//5),0))),(1.,1.,1.45))
    T.add('brass',plate(crescent(.0135,44),.0024,.0008),'f0c55c',(.0020,.0810,.0632),rot(-14,2,-24)); T.add('brass',plate(star(.0042,5,.45),.0018,.0005),'f0c55c',(.0065,.0840,.0632),rot(-14,4,8)); cork(T,o,.0150,.2085,.017,.016); T.add('brass',lathe([(0,.0040),(.0070,.0036),(.0105,.0012),(.0110,-.0004),(0,-.0004)],0,36),'d6a040',(0,.2255,0)); T.add('brass',hoop(.0062,.0013,28),'e6b452',(0,.2350,0),(90,20,0))
run('bottles',small,wine,flask)
