# What the world of water sends up and gets back. Everything hangs from 0 on the line.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
GL='res://materials/bottle_glass.tres'
def odd(n,**o): T=Shape('odd_'+n); place('fishing/models/'+n,'Model','odd_'+n,**o); return T
def weed(T,p,L,yaw=0,q=0,w=.013,lean=.3): T.add('weed_green',leafy(L,w,lean,.12,.35,4,18,lambda v:max(.12,1-v)**.55*(.7+.3*math.sin(v*9)),0,0,q),veins('3f6038','78964a',w,L,3,q),p,rot(0,yaw,0)@rot(80,0,0))
brassy=dict(g=.5,sc=70)
def alarm_clock():
    T=odd('alarm_clock'); c=V(0,-.178,0); T.add('brass',turnz(lathe([(0,-.030),(.050,-.030),(.066,-.026),(.0745,-.014),(.0760,.004),(.0745,.020),(.0775,.0235),(.0775,.0285),(.0735,.0315),(.0690,.0300),(.0680,.0215)],50,72)),'c78f34',c,**brassy); T.add('cream',turnz(lathe([(0,.0232),(.0690,.0228),(.0690,.020)],0,72)),lambda p:mix(flatc(p,'efe3c2'),flatc(p,'cdb98c'),sm(.045,.070,np.hypot(p[:,0],p[:,1]-c[1])+.010*noise3(p*50))),c)
    for i in range(60):
        g=i*TAU/60; b=i%5==0; r0,r1=(.052 if b else .0590),.0630; T.add('ink',cord([(math.sin(g)*r0,math.cos(g)*r0,.0236),(math.sin(g)*r1,math.cos(g)*r1,.0236)],.0014 if b else .0006,3,8),'2a2028',c)
    for a,l,w in((180.5,.034,.0030),(6,.053,.0021)): g=math.radians(a); d=V(math.sin(g),math.cos(g),0); T.add('ink',cord([c+V(0,0,.0262)-d*.010,c+V(0,0,.0262)+d*l*.6,c+V(0,0,.0262)+d*l],lambda t:w*(1-.7*t),10,8),'2a2028')
    T.add('red_cap',cord([c+V(0,0,.0250),c+V(.0004,-.042,.0250)],.0008,3,6),'b03028'); T.add('brass',ball(.0040,(1,1,.6),14,10),'e6b84e',c+V(0,0,.0275))
    for s in(-1,1):
        o=c+V(s*.047,.0745,0); R=rot(0,0,-s*32); T.add('brass',lathe([(0,.030),(.016,.0275),(.026,.018),(.0305,.004),(.0325,.001),(.0310,-.0008),(.0285,.002),(.022,.016),(0,.024)],40,44),'dba53e',o,R,**brassy); T.add('brass',lathe([(0,-.014),(.004,-.014),(.004,.030),(.0062,.0325),(.0045,.0365),(0,.037)],0,18),'c78f34',o,R); T.add('brass',cord([c+V(s*.050,-.056,.0),c+V(s*.066,-.086,.004),c+V(s*.0690,-.100,.005)],lambda t:.0085-.0015*t+.003*(t>.9),12),'c78f34')
    T.add('iron',cord([c+V(0,.070,0),c+V(.004,.098,0)],.0026,5),'5a515a'); T.add('iron',lathe([(0,-.008),(.0085,-.007),(.0095,0),(.0085,.007),(0,.008)],20,20),'5a515a',c+V(.005,.102,0),(0,0,82)); T.add('brass',cord([c+V(-.034,.098,0),c+V(-.030,.132,0),c+V(0,.152,0),c+V(.030,.132,0),c+V(.034,.098,0)],.0040,30),'c78f34')
    for x,s in((-.022,1),(.024,-1)): T.add('brass',turnz(lathe([(0,-.008),(.0035,-.008),(.0035,0)],0,12)),'c78f34',c+V(x,-.010,-.030)); T.add('brass',plate(gearline(.0085,3),.003,.001),'dba53e',c+V(x,-.010,-.041))
    weed(T,(.058,-.115,.018),.150,35,1); weed(T,(-.055,-.135,.024),.110,-10,4)
def gearline(r,n): return [(math.cos(t)*r*(.62+.38*math.cos(n*t)),math.sin(t)*r*(.62+.38*math.cos(n*t))) for t in np.linspace(0,TAU,40)[:-1]]
def bucket():
    T=odd('bucket'); y0,y1=-.295,-.120; r0,r1=.078,.106; n=14; R=lambda y:r0+(r1-r0)*(y-y0)/(y1-y0)
    def staves(q,g): k=np.abs(((g*n/TAU)%1)-.5)*2; out=np.hypot(q[:,0],q[:,2]).max(); d=1-.0035*sm(.86,1,k)/max(out,.01); return np.stack([q[:,0]*d,q[:,1]+.0030*np.sin(np.floor(g*n/TAU)*2.4)*(q[:,1]>y1-.01),q[:,2]*d],1)
    ys=np.linspace(y0+.004,y1-.004,24); T.add('wood',lathe([(0,y0+.012),(r0-.016,y0+.012),(r0-.010,y0)]+[(R(y),y) for y in ys]+[(r1-.002,y1),(r1-.011,y1-.001),(r1-.014,y1-.02),(r1-.016,y1-.045)],0,196,staves),lambda p:mix(flatc(p,'6f4a30'),flatc(p,'a4794e'),noise3(p*V(30,7,30)+np.floor(np.arctan2(p[:,0],p[:,2])*n/TAU)[:,None]*3.7))*(.8+.35*noise3(p*V(240,24,240)))[:,None]*(1-.35*sm(-.20,-.29,p[:,1]))[:,None])
    for y in(-.272,-.215,-.142): T.add('iron',lathe([(R(y)-.002,y-.0085),(R(y)+.0022,y-.0080),(R(y)+.0036,y),(R(y)+.0028,y+.0080),(R(y)-.002,y+.0085)],0,72),'6a5a58',g=.6,sc=60); [T.add('iron',ball(.0028,seg=10,rings=8),'8a7a74',(math.sin(a)*(R(y)+.0036),y,math.cos(a)*(R(y)+.0036))) for a in(.3,.42,3.5,3.62)]
    w=y1-.013; T.put('eye_gloss',lathe([(0,w),(.05,w),(r1-.0135,w+.0008)],24,64,lambda q,g:q+np.stack([0*g,.0013*np.sin(np.hypot(q[:,0]-.02,q[:,2]+.01)*230),0*g],1)),tint=lambda p:np.minimum(lum(mix(flatc(p,'1f4a56'),flatc(p,'4f9096'),noise3(p*30)),'eye_gloss'),1.9))
    for s in(-1,1): T.add('iron',at(plate(disc(.017,24),.0045,.0015),(s*(r1-.0005),-.128,0),(0,90*s,0)),'6a5a58'); T.add('iron',at(ring_z(.0095,.0030,24),(s*(r1+.0055),-.118,0),(0,0,0)),'6a5a58')
    P=[(math.cos(t)*(r1+.0050),-.118+.095*math.sin(t),.004*math.sin(t*2)) for t in np.linspace(0,PI,40)]; T.add('iron',cord(P,.0032,0),'6a5a58'); T.add('wood_light',cord(P[15:25],lambda t:.0060+.0040*math.sin(t*PI)**.5,24,16),'b98a5a',**brassy); weed(T,(.070,-.128,.070),.120,45,2,.016); 
    for a in(.9,1.25,-1.1): T.put('eye_gloss',ball(.0030,(1,1.8,.7),12,10),(math.sin(a)*(R(-.18)+.004),-.18-.02*a,math.cos(a)*(R(-.18)+.004)),(0,math.degrees(a),0),tint=lambda p:np.minimum(lum(flatc(p,'6fb0b4'),'eye_gloss'),1.9))
def cabbage():
    T=odd('cabbage'); C=V(0,-.150,0); T.add('cream',ball(.082,(1,.98,1),48,32,lambda q:q*(1+.03*np.sin(q[:,:1]*60+q[:,1:2]*40))),'a9c47a',C); rng=np.random.default_rng(3)
    for ring,(n,R,top,roll,wd,a,b) in enumerate(((4,.088,.80,.010,1.25,'8fb060','dbe6b0'),(5,.097,.68,.016,1.15,'6f9a4c','d3e0a4'),(6,.108,.52,.034,1.10,'557f3e','c2d592'))):
        for i in range(n):
            az=(i+ring*.45)/n*TAU+rng.uniform(-.1,.1); ph=rng.uniform(0,6); tp=top*rng.uniform(.92,1.06)
            def f(u,v,az=az,ph=ph,R=R,tp=tp,roll=roll,wd=wd):
                x=u*2-1; w=wd*math.sin(PI*(.22+.50*v))**.7; g=az+x*w; pol=PI*(1-.02-v*tp*(1-.26*x*x*sm(.3,1,v))); o=sm(.55,1.,v)+.8*sm(.70,1.,abs(x))*sm(.2,.6,v); r=R+roll*o**1.5+.0065*math.sin(x*13+ph+v*5)*sm(.4,1,max(v,abs(x)))-.004*math.exp(-(x/.07)**2)*(1-v); s=math.sin(pol); return (math.sin(g)*s*r,C[1]+math.cos(pol)*r-.010*o,math.cos(g)*s*r)
            nu,nv=26,26; P=sheet(nu,nv,f,(0,0,1),True); uv=np.array([(i_/nu*2-1,j/nv) for i_ in range(nu+1) for j in range(nv+1)]); uv=np.concatenate([uv,uv]); x,v=np.abs(uv[:,0]),uv[:,1]; m=np.maximum(sm(.10,.03,x*(.5+v)),.8*sm(.26,.08,np.abs(((v*6-x*2.2)%1)-.5)*2)*sm(1.1,.3,x)); co=mix(np.tile(col(a),(len(uv),1)),np.tile(col(b),(len(uv),1)),np.maximum(m,sm(.35,.0,v)*.8))
            cc=co; T.put('cream',P,tint=(lambda cc:lambda p:np.minimum(lum(cc*(.85+.3*noise3(p*90))[:,None],'cream'),1.95))(cc))
    T.add('cream',lathe([(0,-.285),(.017,-.284),(.0225,-.278),(.0215,-.262),(.027,-.240)],20,30),'d9d8a8',g=.4); T.add('cream',cord([(0,-.075,0),(.004,-.04,.002),(0,0,0)],.0018,8),'c6a36c')
    # a snail has come along, small and unmoved
    o=V(.052,-.092,.070); T.add('clay',ball(.0070,(1,1,.75),20,14),'c98a52',o,(0,40,0)); T.add('clay',cord([o+V(-.010,-.006,.004),o+V(.004,-.0065,.004),o+V(.013,-.003,.001)],lambda t:.0030*(.4+math.sin(t*PI)*.7),10),'d9b088')
def candle():
    T=odd('candle'); T.add('brass',lathe([(0,-.236),(.040,-.238),(.060,-.232),(.0665,-.218),(.0675,-.214),(.0650,-.2125),(.0600,-.221),(.040,-.2285),(.021,-.2280),(.0205,-.205),(.0235,-.198),(.0220,-.194),(.0180,-.196),(0,-.200)],70,64),'c78f34',**brassy); T.add('brass',sweep([(.062,-.216,0),(.080,-.200,0),(.094,-.212,0),(.086,-.230,0),(.066,-.228,0)],lambda t:boxy(.010,.0045,16),26),'d9a43f',**brassy)
    f=join(.004,lambda p:np.maximum(np.hypot(p[:,0]-.003*np.sin(p[:,1]*40),p[:,2])-.0165-.0010*np.sin(p[:,1]*90),np.abs(p[:,1]+.155)-.052)-.001,ell((0,-.106,0),(.0155,.0075,.0155)),*[chain([(math.sin(a)*.0145,-.106,math.cos(a)*.0145),(math.sin(a)*.0185,-.118,math.cos(a)*.0185),(math.sin(a)*.0195,y,math.cos(a)*.0195)],[.0030,.0036,.0050],14) for a,y in((.2,-.150),(1.1,-.134),(2.2,-.176),(3.3,-.142),(4.2,-.160),(5.3,-.188))],lambda p:np.maximum(np.hypot(p[:,0],p[:,2])-.0235-.004*np.sin(np.arctan2(p[:,0],p[:,2])*3),np.abs(p[:,1]+.199)-.003)); f=cut(.003,f,ell((.001,-.096,0),(.0110,.0060,.0110)))
    T.add('wax',skin(f,(-.032,-.215,-.032),(.032,-.09,.032),.0012),lambda p:mix(flatc(p,'cfae74'),flatc(p,'fbeccb'),sm(-.19,-.108,p[:,1]))); T.add('ink',cord([(0,-.104,0),(.0008,-.094,0),(0,-.087,.0008)],.0011,5,8),'2a2028')
    P=[(math.cos(t)*.0665,-.215+.215*math.sin(t)**.9,0) for t in np.linspace(.0,PI,40)] ; 
    for s in(-1,1): T.add('rope',cord([(s*.064,-.214,0),(s*.052,-.120,0),(s*.020,-.030,0),(0,-.002,0)],.0016,30,8),'b5915c'); T.add('rope',hoop(.0040,.0020,16),'b5915c',(s*.0645,-.214,0),(90,0,0))
def cartwheel():
    T=odd('cartwheel'); C=V(0,-.205,0); n=5; seg=140; wood=lambda k:(lambda p:mix(flatc(p,'6a4a34'),flatc(p,'a27a52'),noise3((p-C)*V(24,24,80)+k))*(.8+.35*noise3(p*V(120,120,300)))[:,None])
    for i in range(n):
        a0,a1=(i+.012)/n*TAU,(i+.988)/n*TAU; T.add('wood',sweep([C+V(math.cos(a)*.176,math.sin(a)*.176,.002*math.sin(i*2)) for a in np.linspace(a0,a1,34)],lambda t:boxy(.030,.032,20)[:, ::1],0,(0,0,1)),wood(i*3))
    T.add('iron',sweep([C+V(math.cos(a)*.1945,math.sin(a)*.1945,0) for a in np.arange(120)/120*TAU],lambda t:boxy(.0060,.034,16),0,(0,0,1),False,True),lambda p:mix(flatc(p,'5a5058'),flatc(p,'8f5034'),sm(.45,.7,noise3(p*34)))); 
    for i in range(10):
        a=(i+.5)/10*TAU; d=V(math.cos(a),math.sin(a),0)
        if i==7: T.add('wood',sweep([C+d*.030,C+d*.075],lambda t:boxy(.017*(1-.45*t),.020*(1-.4*t),18),8,(0,0,1)),wood(i)); continue
        T.add('wood',sweep([C+d*.028,C+d*.060,C+d*.110,C+d*.166],lambda t:boxy(.017-.006*t+.003*(t>.9),.021-.008*t,18),20,(0,0,1)),wood(i))
    T.add('wood_dark',turnz(lathe([(0,.052),(.015,.052),(.022,.048),(.026,.030),(.038,.016),(.042,0),(.038,-.016),(.026,-.030),(.022,-.048),(.015,-.052),(0,-.052)],50,44)),'5b3b2a',C,**brassy); T.add('ink',turnz(lathe([(0,.0528),(.0105,.0526),(.0105,.050)],0,24)),'17131c',C)
    for z in(-.034,.034): T.add('iron',ring_z(.0265,.0034,44,1.4),'6a5a58',C+V(0,0,z))
    for a,L in((-.6,.12),(-1.3,.15),(-2.0,.10)): weed(T,C+V(math.cos(a)*.165,math.sin(a)*.150,.016),L*.6,0,a,.014)
    T.add('rope',cord([(-.010,-.018,0),(-.012,-.040,.018),(0,-.046,.0),(.012,-.040,-.018),(.010,-.018,0),(0,0,0)],.0026,30),'b5915c')
def doorknob():
    T=odd('doorknob'); C=V(0,-.092,0); warm=lambda p:mix(flatc(p,'b07c2c'),flatc(p,'f0c868'),sm(.02,.06,p[:,2])); o=[(.052*math.sin(t)*(1+.05*math.cos(8*t)),.062*math.cos(t)*(1+.05*math.cos(8*t))-.012) for t in np.linspace(0,TAU,90)[:-1]]
    T.add('brass',plate(o,.010,.003),'b98434',C+V(0,0,-.046),**brassy); T.add('brass',loop([(x*.86,(y+.012)*.86-.012,-.0355) for x,y in o[::3]],.0017,120,8),'e0ac45',C); T.add('brass',turnz(lathe([(0,-.036),(.030,-.036),(.031,-.031),(.021,-.027),(.0165,-.018),(.0150,-.004),(.0185,.008),(.030,.015),(.0425,.028),(.0460,.044),(.0425,.060),(.0290,.073),(.0130,.0775),(0,.078)],80,64)),warm,C); 
    for q in(.0225,.0335): T.add('brass',ring_z(q,.0012,56),'e8bc5a',C+V(0,0,.0755 if q<.03 else .0705))
    T.add('brass',plate(crescent(.0110,24),.0030,.0008),'f6d47a',C+V(0,0,.0765)); T.add('iron',at(block((.0135,.0135,.105),1.),C+V(0,0,-.098)),'5a515a',**brassy)
    # there is light behind the keyhole
    k=[(.0052*math.sin(t),.0052*math.cos(t)) for t in np.linspace(-2.6,2.6,24)]; k=k+[(.0040,-.0150),(-.0040,-.0150)]; T.put('window_light',plate(k[::-1],.0012,.0002),C+V(0,-.0545,-.0363),tint=1.2); T.add('ink',plate([(x*1.35,(y+.004)*1.22-.004) for x,y in k][::-1],.0008,.0002),'17131c',C+V(0,-.0545,-.0364))
    for x,y in((.036,.020),(-.036,.020),(.030,-.052),(-.030,-.052)): T.add('iron',ball(.0032,(1,1,.6),12,8),'8a7a5a',C+V(x,y,-.0360))
    T.add('iron',ring_z(.0095,.0022,24),'5a515a',C+V(0,.060,-.041)); T.add('rope',cord([C+V(0,.062,-.041),C+V(0,.075,-.02),V(0,0,0)],.0015,10,8),'b5915c')
def homework():
    T=odd('homework'); T.add('iron',cord([(0,0,0),(.004,-.014,0),(-.004,-.030,.003),(.002,-.040,.006)],.0014,14,8),'5a515a'); L,W=.300,.215
    for k,(rz,dz,sd) in enumerate(((6,-.012,1),(-3,0,2))):
        def f(u,v,sd=sd): x=(u-.5)*W; y=-.022-v*L; return (x+.004*math.sin(v*7+sd),y,.010*math.sin(u*3+2)*(.3+v)+.030*sm(.72,1,v)*sm(.45,1,u)**1.4*(sd==2)+.004*math.sin(v*11+u*3)-.010*v*(sd==1))
        nu,nv=60,84; P=sheet(nu,nv,f,(0,0,1),True); uv=np.array([(i/nu,j/nv) for i in range(nu+1) for j in range(nv+1)]); u,v=uv[:,0],uv[:,1]; base=mix(np.tile(col('f1e4bf'),(len(uv),1)),np.tile(col('cdb482'),(len(uv),1)),sm(.45,.8,noise3(np.stack([u*5,v*6,0*u+sd],1)))*.8)
        if k: d=noise3(np.stack([u*6,v*7,0*u],1),4)*.30+noise3(np.stack([u*22,v*25,0*u],1),7)*.12; dark=sm(.52,.60,v+d-.02)*sm(.0,.07,u)*sm(1.,.93,u)*sm(1.0,.96,v); base=mix(base,np.tile(col('1c1624'),(len(uv),1)),dark)
        c2=np.concatenate([base,base]); T.put('cream',P,(0,0,dz),(0,0,rz),tint=(lambda c2:lambda p:np.minimum(lum(c2,'cream'),1.95))(c2))
        if k:
            R=rot(0,0,rz); wr=lambda x0,x1,v,wob=.0022,r=.0009:T.add('ink',cord([R@(V(*f(u,v+wob/L*math.sin(u*95+v*60)*(.6+.4*math.sin(u*37))))+V(0,0,.0009)) for u in np.linspace(x0,x1,70)],r,0,6),'2a2338')
            wr(.12,.66,.085,.0040,.0013); wr(.10,.90,.175); wr(.10,.86,.225); wr(.10,.62,.275); 
            for x,y,s in((.36,.640,1.),(.52,.655,1.),(.22,.845,.6),(.29,.850,.6),(.74,.76,.7),(.81,.75,.7)): T.put('window_light',ball(.0050*s,(1,.72,.35),14,10),R@(V(*f(x,y))+V(0,0,.0012)),(0,0,-8),tint=1.1)
            g=[(.80+.075*math.cos(t),.095+.055*math.sin(t)) for t in np.linspace(.3,TAU+.7,40)]; T.add('red_cap',cord([R@(V(*f(u,v))+V(0,0,.0012)) for u,v in g],.0011,0,6),'c23b2a')
            for S in([(.76,.072),(.80,.068),(.83,.085),(.80,.098),(.798,.110)],[(.797,.122),(.799,.125)]): T.add('red_cap',cord([R@(V(*f(u,v))+V(0,0,.0012)) for u,v in S],.0014,12,6),'c23b2a')
def horseshoe():
    T=odd('horseshoe'); C=V(0,-.122,0); sh=lambda t:(-.082*math.sin(t)*(1-.16*sm(1.9,2.75,abs(t))),.094*math.cos(t)-.006); ts=np.linspace(-2.62,2.62,120); P=[C+V(*sh(t),0) for t in ts]
    def sec(t): a=(t-.5)*2; w=.036-.010*abs(a)**1.5; return boxy(w,.0135,28,3.6)+np.where(np.abs(boxy(w,.0135,28,3.6)[:,:1])<.2*w,1,0)*np.where(boxy(w,.0135,28,3.6)[:,1:]>0,1,0)*np.array([[0,-.0038*min(1,8*(1-abs(a)))]])
    rust=lambda p:mix(mix(flatc(p,'5c5660'),flatc(p,'86808a'),noise3(p*V(50,50,90))),flatc(p,'9a5432'),sm(.46,.68,noise3(p*38,5)))*(.8+.4*noise3(p*260))[:,None]; T.add('iron',sweep(P,sec,0,(0,0,1)),rust)
    for s in(-1,1): e=C+V(*sh(s*2.60),0); T.add('iron',block((.026,.015,.026),1.),rust,e+V(0,.0005,-.007),(0,0,s*28))
    T.add('iron',at(plate([(-.013,0),(.013,0),(.008,.020),(0,.026),(-.008,.020)],.0045,.0015),C+V(0,.098,-.006),(0,0,0)),rust)
    for i,t in enumerate((-1.95,-1.5,-1.05,-.6,.6,1.05,1.5,1.95)): q=C+V(*sh(t),.0036); T.add('ink',at(block((.0062,.0088,.0024),1.),q,(0,0,-math.degrees(t)*.95)),'1c1620')
    q=C+V(*sh(1.05),.004); T.add('iron',cord([q+V(0,0,-.012),q+V(0,0,.012),q+V(.006,-.004,.022),q+V(.014,-.012,.024)],lambda t:.0030*(1-.6*t),14,8),'8a6a58'); T.add('iron',ball(.0052,(1,1,.5),12,8),'8a6a58',q+V(0,0,-.012)); T.add('rope',cord([C+V(-.004,.080,.010),C+V(.0,.108,.013),(0,0,0)],.0017,12,8),'b5915c'); T.add('rope',cord([C+V(.004,.080,-.010),C+V(0,.108,-.012),(0,0,0)],.0017,12,8),'b5915c'); weed(T,C+V(-.082,-.030,.008),.09,0,3,.012)
def kite():
    T=odd('kite'); X=.130; top,mid,bot=-.012,-.118,-.352; bow=lambda x,y:-.022*(abs(x)/X)**1.8
    def f(u,v):
        y=top+(bot-top)*v; w=X*((y-top)/(mid-top) if y>mid else (y-bot)/(mid-bot)); x=(u*2-1)*max(w-.004*abs(math.sin(v*PI*2.4))*0,0)-0; k=(1-(u*2-1)**2)**.5 if abs(u*2-1)<1 else 0; return (x,y,bow(x,y)+.013*abs(math.sin(math.pi*min(1,abs(x)/max(w,.004))))*sm(0,.03,w)+.0015*math.sin(y*160+x*50))
    nu,nv=48,80; P=sheet(nu,nv,f,(0,0,1),True); v=P.v; n=noise3(v*60,3); up=v[:,1]>mid+.10*0; rt=v[:,0]>0; q=np.where((up^rt)[:,None],col('b3382f'),col('e8c777')); q=q*(.8+.4*n)[:,None]; s=np.minimum(np.abs(v[:,0]),np.abs(v[:,1]-mid)); q=mix(q,np.tile(col('f3e6c4'),(len(v),1)),sm(.0062,.0048,s)*.0+.0); T.put('cream',P,tint=lambda p:np.minimum(lum(q,'cream'),1.95))
    # a moon sewn on, a patch, spars and hem
    T.add('cream',at(plate(crescent(.034,36),.0015,.0005),(-.004,-.196,.0135),(-3,0,-20)),'3f4a78'); T.add('cream',at(plate([(-.018,-.015),(.017,-.017),(.019,.015),(-.016,.017)],.0014,.0005),(.048,-.090,.0128),(0,8,12)),'5f8a80')
    for a in np.linspace(0,TAU,13)[:-1]: x,y=.048+.0175*max(-1,min(1,1.4*math.cos(a))),-.090+.0160*max(-1,min(1,1.4*math.sin(a))); T.add('cream',cord([(x-.002*math.cos(a),y-.002*math.sin(a),.0148),(x+.0035*math.cos(a),y+.0035*math.sin(a),.0140)],.0005,2,6),'f3e6c4')
    T.add('wood_light',cord([(0,top+.006,-.006),(0,mid,-.0075),(0,bot-.006,-.006)],.0036,20),'b98a5a',**brassy); T.add('wood_light',cord([(x,mid,bow(x,0)-.0035) for x in np.linspace(-X-.004,X+.004,24)],.0034,0),'b98a5a',**brassy); T.add('rope',hoop(.0075,.0030,20,1.6),'c6a36c',(0,mid,-.0060),(90,0,45))
    e=lambda a,b:[(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t) for t in np.linspace(0,1,20)]
    for a,b in(((0,top),(X,mid)),((X,mid),(0,bot)),((0,bot),(-X,mid)),((-X,mid),(0,top))): T.add('rope',cord([(x,y,bow(x,y)) for x,y in e(a,b)],.0022,0,8),'e3cf9f')
    tail=lambda t:V(.022*math.sin(t*8.5)*t**.6,bot-.215*t,.012*math.sin(t*6+1)); T.add('rope',cord([tail(t) for t in np.linspace(0,1,50)],.0013,0,8),'e3cf9f')
    for i,h in enumerate(('b3382f','e8c777','3f4a78','5f8a80')):
        o=tail(.20+.25*i); 
        for s in(-1,1): T.add('cream',at(sheet(8,8,lambda u,v,s=s:(s*(.002+v*.024),(u-.5)*(.006+.022*v**.8),.0035*math.sin(u*PI*2)*v),(0,0,1),True),o,(10*i,20*i,-12+18*(i%2))),h)
        T.add('cream',ball(.0042,seg=12,rings=8),h,o)
def ladle():
    T=odd('ladle'); C=V(0,-.340,.062); T.add('copper',shell([(0,-.046),(.020,-.044),(.036,-.032),(.0450,-.012),(.0470,.004),(.0490,.0062),(.0475,.0082),(.0440,.0060),(.0425,-.010),(.034,-.028),(.018,-.040),(0,-.042)],60,56),'a8602f',C,**brassy); T.add('copper',hoop(.0480,.0022,56),'d08a50',C+V(0,.0068,0))
    T.add('iron',sweep([C+V(0,-.012,-.040),C+V(0,.010,-.052),V(0,-.250,.006),V(0,-.130,.0),V(0,-.040,-.002),V(0,-.012,.004),V(0,-.006,.018),V(0,-.016,.026),V(0,-.026,.022)],lambda t:boxy(.013-.004*math.sin(t*PI)+.002*(t>.6),.0055,18),80,(1,0,0)),'6f6670',**brassy); [T.add('copper',ball(.0036,(1,1,.6),12,8),'d08a50',C+V(0,-.004-.012*i,-.0465+.003*i)) for i in range(2)]
    T.put('eye_gloss',lathe([(0,.0006),(.030,.0),(.0435,-.0004)],16,48,lambda q,g:q+np.stack([0*g,.0008*np.sin(q[:,0]*140)*np.sin(q[:,2]*120),0*g],1)),C,tint=lambda p:np.minimum(lum(mix(flatc(p,'b0561c'),flatc(p,'d88a34'),noise3(p*60)),'eye_gloss'),1.9))
    for x,z,a in((-.016,.008,20),(.014,-.012,70),(.010,.020,-30)): T.add('amber',lathe([(0,-.002),(.0070,-.002),(.0082,0),(.0070,.002),(0,.002)],14,22),'e07a26',C+V(x,.0022,z),(8,a,6)); T.add('amber',lathe([(0,.0021),(.0028,.0021),(.0030,.0015)],0,12),'f0a848',C+V(x,.0024,z),(8,a,6))
    for x,z in((-.004,-.018),(.026,.004),(-.024,-.010),(-.008,.028)): T.add('leaf',ball(.0044,seg=14,rings=10),'7fa24a',C+V(x,.0022,z))
    for i in range(5): T.add('leaf',leafy(.010,.007,.3,.1),veins('4f7a34','8fb060',.007,.010,3,i),C+V(-.002+.002*i,.0030,.004),(0,i*72,0))
def river_robe():
    T=odd('river_robe'); H=-.585
    def body(q,g):
        y=float(q[:,1].mean()); t=np.clip((y-H)/(-.045-H),0,1); fo=(1-t)**.8; a=1+.13*fo*np.sin(g*9+np.sin(y*9)*.8)*np.sin(g*2+1)**2+.050*fo*np.sin(g*17+y*8); wx=1.; wz=.52+.10*(1-t); return np.stack([q[:,0]*a*wx,q[:,1]+.012*fo*np.sin(g*3+1),q[:,2]*a*wz],1)
    prof=[(.150,H),(.152,H+.010),(.140,-.500),(.122,-.390),(.102,-.280),(.092,-.200),(.094,-.140),(.098,-.100),(.080,-.068),(.052,-.050),(.040,-.040),(.036,-.044),(.040,-.060),(.075,-.100),(.080,-.200),(.110,-.390),(.138,H+.012),(.146,H+.002)]
    def cl(p):
        c=mix(flatc(p,'2f3a5e'),flatc(p,'53608c'),sm(.25,.75,noise3(p*V(26,8,26),2)))*(.82+.34*noise3(p*240))[:,None]; w=sm(-.36,-.58,p[:,1]); c=mix(c,c*.55,w*.8); hem=sm(.0028,.0016,np.abs(p[:,1]-H-.028-.012*np.sin(np.arctan2(p[:,0],p[:,2])*3+1)))+sm(.0016,.0008,np.abs(p[:,1]-H-.040-.012*np.sin(np.arctan2(p[:,0],p[:,2])*3+1))); return mix(c,flatc(p,'d3a955'),np.clip(hem,0,1))
    T.add('slate',shell(prof,120,160,body),cl)
    arms={-1:[(-.070,-.086,0),(-.120,-.130,.004),(-.168,-.215,.010),(-.196,-.310,.012)],1:[(.070,-.086,0),(.122,-.128,.004),(.172,-.200,.012),(.206,-.285,.022)]}
    for s,P in arms.items():
        Q=spline(P,40); r=lambda t:.031+.030*t**1.6; 
        def sec(t,s=s): g=np.arange(40)/40*TAU; k=1+.07*np.sin(g*6+t*14)*math.sin(t*PI)**.5+.05*t*np.sin(g*4+1); return np.stack([np.cos(g)*r(t)*.70*k,np.sin(g)*r(t)*k],1)
        T.add('slate',sweep(Q,sec,0,(0,0,1),False),cl); T.add('slate',sweep(Q[::-1],lambda t:sec(1-t)*.93,0,(0,0,1),False),'262c48'); e=Q[-1]; d=unit(Q[-1]-Q[-3]); X=unit(np.cross(d,V(0,0,1))); U=np.cross(X,d); T.add('amber',sweep([e+X*a[0]*.97+U*a[1]*.97 for a in sec(1.)],lambda t:circ(.0036,8),0,None,False,True),'d3a955')
    T.add('slate',sweep([(math.sin(g)*.046,-.043-.012*max(0,math.cos(g)),math.cos(g)*.030) for g in np.arange(48)/48*TAU],lambda t:boxy(.010,.020,14),0,(0,1,0),False,True),'3d4a74')
    for y,sd in((-.110,1),(-.165,-1),(-.225,1)): T.add('amber',plate(star(.0095,5,.45) if sd>0 else crescent(.0100,24),.0020,.0006),'d9ae58',(.0,y,.0555-.0*y))
    # a cord around the middle, and a loop to hang from
    T.add('amber',sweep([(math.sin(g)*.0965,-.262-.010*math.cos(g),math.cos(g)*.0590) for g in np.arange(60)/60*TAU],lambda t:circ(.0055+.0012*math.sin(t*TAU*46),8),0,None,False,True),'c39444')
    for x in(-.012,.010): T.add('amber',cord([(x*.3,-.272,.060),(x,-.310,.069),(x*1.6,-.370,.074)],.0044,14,8),'c39444'); T.add('amber',lathe([(0,.012),(.006,.010),(.0068,.002),(.0095,-.022),(0,-.021)],14,16),'d9ae58',(x*1.6,-.380,.074))
    T.add('rope',cord([(-.012,-.052,-.028),(-.006,-.016,-.012),(0,0,0),(.006,-.016,-.012),(.012,-.052,-.028)],.0020,20,8),'b5915c')
    # the eel, who lives here
    e=V(*arms[1][-1]); f=chain([e+V(-.020,.045,-.010),e+V(.0,-.002,0),e+V(.012,-.036,.010),e+V(.036,-.058,.026),e+V(.060,-.052,.040)],[.017,.0165,.0160,.0165,.0105],40); f=cut(.0016,f,chain([e+V(.050,-.0600,.0425),e+V(.064,-.0560,.0480)],.0013,8)); T.add('hide',skin(f,tuple(e+V(-.05,-.09,-.04)),tuple(e+V(.09,.07,.07)),.0018),lambda p:mix(flatc(p,'d9cf8a'),flatc(p,'4a5a4a'),sm(-.012,.004,p[:,1]-np.interp(p[:,0]-e[0],[0,.012,.036,.06],[e[1],e[1]-.036,e[1]-.058,e[1]-.052])))*(.8+.4*noise3(p*150))[:,None])
    for s,o in((1,(.040,-.046,.041)),(-1,(.052,-.0425,.0255))): T.put('eye_gloss',ball(.0044,seg=16,rings=12),e+V(*o),tint=lambda p:np.where(np.hypot(p[:,0]-.002,p[:,1]-.0005)[:,None]<.0026,V(.04,.04,.04),V(1.6,1.3,.35)))
def sewing_box():
    T=odd('sewing_box'); B=V(0,-.232,0); wo=lambda p:mix(flatc(p,'7a5236'),flatc(p,'a87b50'),noise3(p*V(14,70,70),2))*(.84+.3*noise3(p*V(50,260,260)))[:,None]
    for s in(-1,1): T.add('wood',block((.200,.070,.010),1.),wo,B+V(0,.043,s*.060)); T.add('wood',block((.010,.070,.118),1.),wo,B+V(s*.096,.043,0))
    T.add('wood_dark',block((.210,.010,.140),1.),'5b3b2a',B+V(0,.005,0)); T.add('blanket',block((.186,.012,.112),1.),'8a3f5c',B+V(0,.052,0),g=.4,sc=50)
    for x in(-.050,0,.050): T.add('brass',plate(star(.011,8,.5) if x==0 else crescent(.010,24),.0022,.0007),'d9a43f',B+V(x,.043,.0645))
    for x in(-1,1):
        for z in(-1,1): T.add('wood_dark',ball(.0095,(1,.8,1),16,10),'4c3026',B+V(x*.088,-.002,z*.056))
    # the lid, open, quilted inside, with a pocket for scissors
    R=rot(-70,0,0); o=B+V(0,.082,-.064); L=lambda m,p,h,q=(0,0,0),r=None,**k:T.add(m,p,h,o+R@V(*q),R@(np.eye(3) if r is None else rot(*r)),**k); L('wood',block((.210,.012,.130),1.),wo,(0,0,.066)); L('blanket',sheet(40,26,lambda u,v:((u-.5)*.186,-.0062-.0065*abs(math.sin(u*PI*5+v*PI*3)*math.sin(u*PI*5-v*PI*3))**.5*math.sin(PI*u)**.2*math.sin(PI*v)**.2,.010+v*.112),(0,-1,0)),'a85a78')
    for s in(-1,1): T.add('brass',cord([B+V(s*.070,.078,-.066),o+V(s*.070,.004,.002)],.0040,4),'c78f34'); T.add('rope',cord([B+V(s*.090,.075,.020),B+V(s*.094,.090,-.020),o+R@V(s*.092,.006,.080)],.0012,14,6),'c9b48a')
    # spools, a cushion with pins, and the pattern in its hoop: a row of fish, unfinished
    for i,(x,z,h) in enumerate(((-.070,-.028,'e07a26'),(-.040,-.034,'3f7f80'),(-.072,.010,'e8d8b0'))): 
        T.add('wood_light',lathe([(0,0),(.0125,0),(.0130,.003),(.0085,.006),(.0080,.026),(.0130,.029),(.0125,.032),(0,.032)],0,26),'c79c6a',B+V(x,.058,z)); T.add('rope',lathe([(.0080,.006)]+[(.0118+.0007*(j%2),.0065+.0195*j/16) for j in range(17)]+[(.0080,.026)],0,28),h,B+V(x,.058,z))
    T.add('red_cap',ball(.021,(1,.72,1),32,20,lambda q:q*(1-.05*np.abs(np.cos(np.arctan2(q[:,:1],q[:,2:])*4))**8)),'b3382f',B+V(-.030,.068,.026)); rng=np.random.default_rng(2)
    for i in range(7): a,b=rng.uniform(0,TAU),rng.uniform(.3,1.1); d=V(math.sin(a)*math.sin(b),math.cos(b),math.cos(a)*math.sin(b)); q=B+V(-.030,.068,.026); T.add('silver',cord([q+d*.012,q+d*.030],.0005,2,6),'d8d8e2'); T.add('cream',ball(.0020,seg=10,rings=8),('f0e6cf','e8b84c','5f8fb0')[i%3],q+d*.030)
    q=B+V(.045,.082,.004); K=rot(52,-8,0); T.add('wood_light',at(hoop(.043,.0036,60,1.5),q,K),'c79c6a',**brassy); T.add('cream',at(lathe([(0,0),(.042,0),(.0425,-.002)],0,48),q,K),'f3e9cf',g=.35,sc=300)
    fishy=lambda n:[(.0100*math.cos(t)+(-.0045 if math.cos(t)<-.86 else 0),.0046*math.sin(t)*(1.5 if math.cos(t)<-.80 else 1)) for t in np.linspace(0,TAU,n)[:-1]]
    for i,(x,z) in enumerate(((-.024,-.014),(.0,-.016),(.024,-.013),(-.026,.004),(-.002,.004))): T.add('amber',at(cord([(x+a,.0012,z+b) for a,b in fishy(26)][:26 if i<4 else 12],.0010,40,6),q,K),'e07a26')
    e=q+K@V(-.002+.008,.0012,.004+.004); T.add('amber',cord([e,q+K@V(.014,.006,.014),q+K@V(.024,.012,.018)],.0008,12,6),'e07a26'); T.add('silver',cord([q+K@V(.024,.012,.018),q+K@V(.032,.030,.010)],lambda t:.0010*(1-.7*t),6,8),'e6e4ef')
    for s in(-1,1): T.add('rope',cord([B+V(s*.098,.066,0),B+V(s*.085,.150,-.02),B+V(s*.025,.215,-.006),(0,0,0)],.0020,26,8),'b5915c')
def straw_hat():
    T=odd('straw_hat'); C=V(0,-.138,0)
    def straw(p):
        q=p-C; r=np.hypot(q[:,0],q[:,2]); g=np.arctan2(q[:,0],q[:,2]); s=np.where(q[:,1]>.014,q[:,1]*1.0,r); ro=np.floor(s*150); w=np.sin(g*60+ro*PI)*.5+.5; c=mix(flatc(p,'b98a3a'),flatc(p,'ecce86'),w*.75+.25*noise3(p*120)); return c*(.72+.28*np.abs(np.sin(s*150*PI)))[:,None]
    def bend(q,g): r=np.hypot(q[:,0],q[:,2]); o=sm(.075,.155,r); t=q[:,1]; rid=.0011*np.sin((np.where(t>.014,t,r))*150*TAU); return np.stack([q[:,0]*(1+.05*np.cos(g*2)*(1-o)+.012*o*np.sin(g*23)),t+o*(.014*np.sin(g*2+.6)+.006*np.sin(g*5))+rid,q[:,2]*(1+.012*o*np.sin(g*23+1))],1)
    T.add('leaf_gold',shell([(.156,0),(.130,.003),(.100,.004),(.080,.008),(.073,.020),(.070,.050),(.062,.078),(.040,.092),(.014,.089),(.010,.085),(.038,.087),(.058,.074),(.066,.048),(.069,.018),(.080,.0035),(.100,-.0005),(.130,-.0015),(.156,-.0025)],150,120,bend),straw,C); T.add('leaf_gold',lathe([(0,.0885),(.013,.0885),(.013,.085)],0,30),straw,C)
    T.add('red_cap',lathe([(.0745,.010),(.0765,.013),(.0750,.030),(.0730,.034),(.0715,.030)],20,80,lambda q,g:q*np.stack([1+.05*np.cos(g*2),np.ones_like(g),np.ones_like(g)],1)),'a8322c',C,g=.35,sc=60)
    for a in(-24,20): T.add('red_cap',at(leafy(.080,.022,.75,.15,.25,6,16,lambda v:.75+.25*v),C+V(-.070,.022,-.020),rot(0,-120+a,0)),'a8322c')
    for i in range(18): a=i*2.4; T.add('leaf_gold',cord([C+V(math.sin(a)*.150,.003+.014*math.sin(a*2+.6),math.cos(a)*.150),C+V(math.sin(a+.05)*.170,.001+.016*math.sin(a*2+.6)-.006*(i%3),math.cos(a+.05)*.170)],.0008,3,6),'e3c070')
    for x,z in((.028,.022),(.036,.018),(.031,.028)): T.add('cream',ball(.0050,(1,.6,1),14,10),'f4ecd8',C+V(.070*.9+x*.2,.024+.2*z,z*1.2)) if False else None
    T.add('rope',cord([C+V(0,.088,0),(0,0,0)],.0018,4,8),'b5915c')
def teapot():
    T=odd('teapot'); C=V(0,-.172,0); fl=lambda q,g:q*np.stack([1+.018*np.abs(np.cos(g*8))*sm(.06,.1,np.hypot(q[:,0],q[:,2])),np.ones_like(g),1+.018*np.abs(np.cos(g*8))*sm(.06,.1,np.hypot(q[:,0],q[:,2]))],1)
    def gl(p): q=p-C; c=mix(flatc(p,'6a5a9a'),flatc(p,'9c8cc4'),sm(-.06,.07,q[:,1]+.02*noise3(p*30))); return mix(c,flatc(p,'e8dcc0'),sm(.0035,.0022,np.abs(q[:,1]-.044-.004*np.sin(np.arctan2(q[:,0],q[:,2])*10)))*(np.hypot(q[:,0],q[:,2])>.05))*(.9+.2*noise3(p*90))[:,None]
    T.add('lilac',lathe([(0,-.096),(.046,-.096),(.056,-.100),(.060,-.094),(.055,-.086),(.080,-.066),(.103,-.030),(.109,.004),(.100,.040),(.076,.066),(.056,.074),(.056,.080),(.050,.081),(0,.080)],110,112,fl),gl,C); T.add('lilac',lathe([(.0,.076),(.058,.077),(.060,.081),(.050,.090),(.028,.099),(.010,.102),(0,.102)],50,56),gl,C); T.add('amber',lathe([(0,.100),(.006,.101),(.0055,.106),(.0125,.113),(.0120,.122),(0,.128)],24,28),'d9a43f',C); T.add('amber',hoop(.0595,.0024,64),'d9a43f',C+V(0,.0800,0)); T.add('amber',hoop(.0590,.0026,64),'d9a43f',C+V(0,-.0945,0))
    T.add('lilac',sweep([C+V(.080,-.030,0),C+V(.120,-.022,0),C+V(.142,.018,0),C+V(.158,.052,0),C+V(.186,.070,0)],lambda t:circ(.027-.0165*t**.7,28)*np.array([1.,1.]),40,(0,0,1)),gl); T.add('amber',at(hoop(.0108,.0024,28),C+V(.187,.0705,0),stand((.030,.020,0))),'d9a43f'); T.put('ink',at(lathe([(0,0),(.0095,0)],0,20),C+V(.1885,.0715,0),stand((.030,.020,0))),tint=.6)
    T.add('lilac',sweep([C+V(-.090,.044,0),C+V(-.130,.066,0),C+V(-.166,.044,0),C+V(-.165,-.006,0),C+V(-.130,-.042,0),C+V(-.094,-.036,0)],lambda t:boxy(.021-.004*math.sin(t*PI),.013,20,2.4),50,(0,0,1)),gl)
    for a in(0,180): 
        R=rot(0,a,0); T.add('amber',at(plate(crescent(.030,40),.0040,.0014),C+R@V(-.004,.0,.1072),R@rot(4,0,-15)),'e8bc5a'); [T.add('amber',at(plate(star(q,5,.45),.0036,.0012),C+R@V(x,y,.1070-.0*q-(abs(x)*.42)),R@rot(0,x*620,0)),'e8bc5a') for x,y,q in((.034,.020,.009),(.040,-.022,.007),(-.044,.014,.007))]
    T.add('rope',cord([C+V(-.150,.060,0),V(-.08,-.040,0),(0,0,0)],.0018,16,8),'b5915c'); T.add('rope',cord([C+V(.150,.040,0),V(.085,-.040,0),(0,0,0)],.0018,16,8),'b5915c')
def tiny_rod():
    T=odd('tiny_rod'); P=[(-.095,-.335,0),(-.040,-.215,0),(.010,-.105,0),(.050,-.028,0),(.084,.0,0)]; T.add('wood_light',cord(P,lambda t:.0046*(1-.78*t),50,12),'b98a5a',**brassy); q=spline(P,50)
    T.add('wood_dark',cord([(-.1035,-.3535,0),(-.092,-.328,0),(-.078,-.298,0)],lambda t:.0075+.0016*math.sin(t*9),20,16),'6a4030',**brassy); T.add('brass',ball(.0085,(1,.8,1),18,12),'d9a43f',(-.105,-.357,0)); 
    for i in(14,24,34,43): T.add('red_cap',at(hoop(.0044*(1-.013*i),.0011,16,2),q[i],stand(q[i+1]-q[i])),'a8322c'); T.add('brass',at(ring_z(.0032,.0007,14),q[i]+V(.0045,-.0035,0)),'d9a43f')
    o=V(-.066,-.292,0); T.add('brass',at(turnz(lathe([(0,-.007),(.0140,-.007),(.0150,-.0055),(.0085,-.004),(.0085,.004),(.0150,.0055),(.0140,.007),(0,.007)],0,36)),o),'d9a43f',**brassy); T.add('cream',at(turnz(lathe([(.0085,-.004),(.0118,-.003),(.0118,.003),(.0085,.004)],0,30)),o),'efe6cf'); T.add('brass',cord([o+V(0,0,.008),o+V(.008,.006,.0085)],.0012,3,8),'d9a43f'); T.add('wood_dark',ball(.0028,(1,1,1.4),12,8),'5b3b2a',o+V(.008,.006,.0115))
    L=[q[43]+V(.0045,-.0035,0),(.0830,-.060,0),(.0860,-.200,0),(.0835,-.400,0)]; T.add('cream',cord([(.084,0,0)]+L,.0005,30,6),'efe6cf'); T.add('red_cap',lathe([(0,.010),(.0052,.006),(.0066,0)],10,18),'c23b2a',(.0852,-.150,0)); T.add('cream',lathe([(.0066,0),(.0050,-.006),(0,-.010)],10,18),'f4ecd8',(.0852,-.150,0)); T.add('iron',cord([(.0835,-.398,0),(.0835,-.412,0),(.0790,-.418,0),(.0755,-.411,0)],.0007,14,6),'6f6670')
    # its owner's lunch, tied to it
    T.add('blanket',skin(join(.003,ell((-.045,-.268,.014),(.014,.012,.012)),mirror_at(chain([(-.045,-.256,.014),(-.036,-.246,.016)],[.0040,.0016],6),-.045)),(-.065,-.285,-.004),(-.025,-.238,.032),.0011),lambda p:mix(flatc(p,'a8322c'),flatc(p,'f0e6cf'),((np.sin(p[:,0]*620)*np.sin(p[:,1]*620))>.35)*1.)); T.add('rope',cord([(-.045,-.252,.014),(-.054,-.246,.004)],.0007,3,6),'b5915c')
def mirror_at(f,x): return lambda p:np.minimum(f(p),f(np.stack([2*x-p[:,0],p[:,1],p[:,2]],1)))
def trousers():
    T=odd('trousers'); Y=-.030
    f=join(.018,ell((0,Y-.030,0),(.076,.050,.042)),*[chain([(s*.036,Y-.050,0),(s*.046,Y-.150,.006),(s*.050,Y-.230,-.002),(s*.055,Y-.292,.004)],[.044,.036,.0325,.0340],30) for s in(-1,1)]); f=both(.003,f,lambda p:np.abs(p[:,2])*.92-.040+.0*p[:,0]); f=push(f,lambda p:-.0042*np.sin(p[:,1]*150+np.abs(p[:,0])*60+np.sin(p[:,2]*60))*sm(Y-.07,Y-.14,p[:,1])*np.abs(np.sin(p[:,1]*17+1))-.0030*np.exp(-((np.abs(p[:,0])-.050)/.006)**2)*(p[:,2]>0)); f=cut(.003,f,lambda p:-(p[:,1]-(Y-.002))); f=cut(.003,f,lambda p:p[:,1]-(Y-.302))
    f=cut(.002,f,lambda p:np.maximum(np.hypot(p[:,0]/.066,p[:,2]/.033)-1,0)*.03+np.maximum(0,(Y-.016)-p[:,1])+np.where((np.hypot(p[:,0]/.066,p[:,2]/.033)<1)&(p[:,1]>Y-.016),-.004,0)); 
    for s in(-1,1): f=cut(.002,f,ell((s*.055,Y-.304,.004),(.026,.014,.026)))
    def c(p):
        x=np.abs(p[:,0]); a=mix(flatc(p,'5c4a70'),flatc(p,'83709a'),sm(.25,.75,noise3(p*V(40,14,40),3)))*(.8+.36*noise3(p*V(420,160,420)))[:,None]; a=mix(a,flatc(p,'c9a45c'),sm(.0016,.0008,np.abs(x-.0700+.0*p[:,1]))*(p[:,1]<Y-.05)*(np.abs(p[:,2])<.012)*0); a=mix(a,a*.6,sm(Y-.24,Y-.30,p[:,1])); return a
    T.add('blanket',skin(f,(-.105,Y-.312,-.055),(.105,Y+.006,.055),.0020),c); T.add('leather',sweep([(math.sin(g)*.0755*(abs(math.sin(g))**.0),Y-.020,math.cos(g)*.0425) for g in np.arange(64)/64*TAU],lambda t:boxy(.0050,.0150,14),0,(0,1,0),False,True),'6a3f28',g=.5,sc=60)
    for a in(.6,-.6,2.4,-2.4): T.add('blanket',at(block((.007,.024,.004),1.),(math.sin(a)*.0785,Y-.020,math.cos(a)*.0450),(0,math.degrees(math.atan2(math.sin(a)*.0425,math.cos(a)*.0755)),0)),'5c4a70')
    T.add('brass',loop([(q[0],q[1]+Y-.020,.0475) for q in dense([(-.011,-.010),(.011,-.010),(.011,.010),(-.011,.010)],.003)],.0022,60,8),'e0ac45'); T.add('brass',cord([(-.010,Y-.020,.0475),(.009,Y-.019,.0490)],.0014,3,8),'e0ac45')
    # a knee that was mended, and a pocket
    o=hit(f,(.048,Y-.165,.2),(0,0,-1)); T.add('sage',at(sheet(10,10,lambda u,v:((u-.5)*.040,(v-.5)*.044,.0030-.55*((u-.5)*.040)**2/.036),(0,0,1),True),o,(0,6,8)),'8a9a6a',g=.4,sc=200)
    for i in range(12): 
        a=i/12*TAU; x,y=max(-1,min(1,1.4*math.cos(a)))*.0195,max(-1,min(1,1.4*math.sin(a)))*.0215; T.add('cream',at(cord([(x*.88,y*.88,.0036-.55*(x*.88)**2/.036),(x*1.10,y*1.10,.0026-.55*(x*1.1)**2/.036)],.0006,2,6),o,(0,6,8)),'e8dcc0')
    for s in(-1,1): T.add('rope',cord([(s*.070,Y-.010,0),(s*.040,-.010,0),(0,0,0)],.0017,12,8),'b5915c')
    weed(T,(-.050,Y-.130,.038),.13,0,3,.012)
def umbrella():
    T=odd('umbrella'); n=8; top=-.045; R=.215; ang=[i*TAU/n for i in range(n)]; br=2
    def rib(i,t):
        a=ang[i%n]; r=R*math.sin(t*1.32)/math.sin(1.32); y=top-.115*(1-math.cos(t*1.32))/(1-math.cos(1.32)); q=V(math.cos(a)*r,y,math.sin(a)*r)
        if i%n==br and t>.52: k=(t-.52)/.48; b=rib(i,.519999) if t>.52 else q; q=b+V(math.cos(a+.25)*.018*k,-.105*k,math.sin(a+.25)*.018*k)
        return q
    for i in range(n):
        def f(u,v,i=i):
            t=v; a,b=rib(i,t),rib(i+1,t); q=a+(b-a)*u; s=math.sin(PI*u); q=q-V(q[0],0,q[2])*.085*s*v**3-V(0,.012*s*v*(1-.6*v)+.006*math.sin(u*9+i)*v*(1 if i in(br,br-1) else .15),0); return tuple(q)
        h=('5c2f55','3f4a68')[i%2]; T.add('plum' if i%2==0 else 'slate',sheet(14,22,f,(0,1,0),True),(lambda h:lambda p:flatc(p,h)*(.72+.5*noise3(p*V(34,34,34),4))[:,None]*(.9+.2*noise3(p*400))[:,None])(h)) if i!=br else T.add('plum',sheet(14,16,lambda u,v,f=f:f(u,v*.70+.03*math.sin(u*23)*v),(0,1,0),True),'5c2f55')
    for i in range(n): T.add('iron',cord([rib(i,t)-V(0,.0026,0) for t in np.linspace(.02,1.03 if i!=br else 1.,26)],.0017,0,8),'6f6670'); T.add('brass',ball(.0036,seg=12,rings=8),'d9a43f',rib(i,1.0)-V(0,.002,0)); a=rib(i,.50 if i!=br else .4); T.add('iron',cord([V(math.cos(ang[i])*.008,-.205,math.sin(ang[i])*.008),a-V(0,.004,0)],.0012,4,6),'6f6670')
    T.add('wood',cord([(0,-.016,0),(0,-.200,0),(0,-.395,0),(.002,-.425,0),(.014,-.452,0),(.034,-.460,0),(.053,-.447,0),(.057,-.424,0)],lambda t:.0052+.0034*sm(.72,.85,t),90,14),'7a4a30',**brassy); T.add('iron',lathe([(.0052,-.215),(.0105,-.212),(.0115,-.205),(.0100,-.197),(.0052,-.195)],14,20),'6f6670'); T.add('brass',lathe([(0,-.004),(.0026,-.008),(.0030,-.030),(.0075,-.036),(.0140,-.0445),(.004,-.046)],18,22),'d9a43f'); T.add('brass',lathe([(.0060,-.392),(.0098,-.390),(.0098,-.380),(.0060,-.378)],0,22),'d9a43f')
    for i in(0,3,5,6): q=rib(i,1.0); T.put('eye_gloss',ball(.0032,(1,1.6,1),12,10),q-V(0,.012,0),tint=lambda p:np.minimum(lum(flatc(p,'6fb0b4'),'eye_gloss'),1.9))
    weed(T,rib(4,.7)+V(0,.004,0),.10,200,2,.014,.9)
def waders():
    T=odd('waders'); r=lambda s:chain([(s*.046,-.175,.0),(s*.056,-.270,.002),(s*.060,-.360,.0),(s*.062,-.405,.004)],[.056,.0475,.0420,.0410],30)
    f=join(.012,both(.004,ell((0,-.145,0),(.098,.100,.062)),lambda p:p[:,1]+.082),r(1),r(-1),*[ell((s*.066,-.412,.052),(.042,.032,.072)) for s in(-1,1)]); f=push(f,lambda p:-.0038*np.sin(p[:,1]*130+np.sin(p[:,0]*50)*1.2)*np.exp(-((p[:,1]+.335)/.045)**2)-.0022*np.sin(np.arctan2(p[:,2],p[:,0])*7)*sm(-.12,-.2,p[:,1])*sm(-.33,-.26,p[:,1])); f=cut(.003,f,lambda p:p[:,1]+.4285); f=cut(.003,f,lambda p:np.where(p[:,1]>-.100,np.maximum(np.hypot(p[:,0]/.084,p[:,2]/.047)-1,-1)*.04,.02))
    so=both(.003,mirror(join(.02,ell((.066,-.436,.055),(.046,.05,.077)),ell((.064,-.436,-.012),(.040,.05,.040)))),lambda p:np.abs(p[:,1]+.4345)-.0085); so=cut(.0015,so,lambda p:np.where(np.abs(np.sin(p[:,2]*170))<.25,p[:,1]+.4400,.02))
    def g(p): c=mix(flatc(p,'56683c'),flatc(p,'86965a'),sm(.3,.7,noise3(p*V(24,18,24),2)))*(.88+.2*noise3(p*120))[:,None]; return mix(c,flatc(p,'c98a34'),sm(.0024,.0014,np.abs(p[:,1]+.302))*.9)
    T.add('pine_light',skin(f,(-.12,-.446,-.075),(.12,-.070,.135),.0026),g); T.add('ink',skin(so,(-.125,-.446,-.07),(.125,-.42,.142),.0022),'3a3230')
    T.add('pine_light',sweep([(math.sin(a)*.0880,-.0835,math.cos(a)*.0520) for a in np.arange(64)/64*TAU],lambda t:circ(.0046,10),0,None,False,True),'9aa86a'); T.put('eye_gloss',lathe([(0,-.093),(.050,-.093),(1.0*.084,-.092)],20,60,lambda q,a:q*V(1,1,.57)+np.stack([0*a,.0012*np.sin(q[:,0]*120),0*a],1)),tint=lambda p:np.minimum(lum(mix(flatc(p,'2f6470'),flatc(p,'6aa8ac'),noise3(p*40)),'eye_gloss'),1.9))
    o=hit(f,(0,-.150,.2),(0,0,-1)); T.add('pine_light',at(sheet(12,12,lambda u,v:((u-.5)*.072,(v-.5)*.050-.006*math.sin(u*PI)*(v<.5),.0036-2.2*((u-.5)*.072)**2),(0,0,1),True),o),'6f8048'); T.add('pine_light',at(sheet(12,6,lambda u,v:((u-.5)*.076,.012+v*.018-.008*math.sin(u*PI)*(1-v),.0062-2.2*((u-.5)*.076)**2),(0,0,1),True),o),'8a9a5a'); T.add('brass',ball(.0040,(1,1,.6),12,8),'e0ac45',o+V(0,.010,.0070))
    for s in(-1,1):
        T.add('leather',sweep([(s*.050,-.094,.047),(s*.046,-.070,.040),(s*.022,-.018,.010),(0,-.004,0),(-s*.012,-.022,-.018),(-s*.044,-.084,-.044)],lambda t:boxy(.012,.0034,14),40,(0,0,1)),'8a5a36',**brassy); T.add('brass',at(ball(.0062,(1,1,.5),16,10),(s*.050,-.096,.0505)),'e0ac45')
    weed(T,(.070,-.090,.040),.15,30,1,.013,.5)
def wig():
    T=odd('wig'); C=V(0,-.112,0); hue=lambda p:mix(flatc(p,'b8ac94'),flatc(p,'f7f0de'),sm(.25,.7,noise3(p*V(120,120,120),2)))
    cap_=both(.004,ell(C,(.088,.092,.096)),lambda p:-(p[:,1]-(C[1]-.030-.45*np.clip(p[:,2],-.2,.2)*-1.)));
    f=ell(C,(.088,.092,.096)); f=both(.006,f,lambda p:(C[1]-.018)-p[:,1]+np.clip(p[:,2],-.02,.09)*.75); f=cut(.004,f,ell(C-V(0,.012,0),(.078,.082,.086))); f=push(f,lambda p:sm(.90,.97,np.linalg.norm((p-C)/V(.088,.092,.096),axis=1))*(-.0050)*np.abs(np.sin((p[:,2]-p[:,1]*.25)*150+.5*np.sin(p[:,0]*150)))-.0014*np.sin(p[:,0]*330+np.sin(p[:,2]*200)))
    T.add('cream',skin(f,(-.10,-.24,-.11),(.10,-.012,.11),.0020),hue)
    # rows of rolled curls, spiral and all, down both sides, two around the back
    def curl(o,ax,r,w,q):
        R=stand(ax); P=[]; N=70
        for sd in(1,): T.add('cream',at(shell([(r*.35,-w),(r*.95,-w*.98),(r*1.05,-w*.5),(r,0),(r*1.05,w*.5),(r*.95,w*.98),(r*.55,w),(r*.45,w*.7),(r*.35,0)],30,30,lambda z,g:z*(1+.045*np.sin(z[:,1:2]*900+g[:,None]*2))),o,R),hue)
        for e in(-1,1): T.add('cream',at(sweep([(math.cos(t)*r*(.12+.80*t/13),e*w*(1.0-.12*t/13)+0*e,math.sin(t)*r*(.12+.80*t/13)) for t in np.linspace(0,13,60)],lambda t:circ(r*.13,8),0,(0,1,0)),o,R),hue)
    for s in(-1,1):
        for j in range(4):
            for z,k in((.022,0),(-.018,1),(-.056,2)): y=C[1]-.018-.0305*j-.004*k; x=.086-.004*(k==2)*1+.003*math.sin(j*2+k)-(.020 if k==2 else 0); curl(V(s*(x-.002*j*0),y,z-(.004*j)),(.10*s*0,.05,1),.0145,.0165,j)
    for j in range(3):
        for x in(-.034,0,.034): curl(V(x,C[1]-.030-.031*j,-.084-.004*math.cos(x*40)),(1,.05,0),.0145,.0155,j)
    for s in(-1,1): T.add('cream',cord([(s*.016,-.206,-.092),(s*.020,-.228,-.094),(s*.013,-.246,-.090),(s*.008,-.236,-.088)],lambda t:.0072*(1-.6*t),24,12),hue)
    for s in(-1,1): T.add('ink',at(sheet(8,8,lambda u,v:(s*(.002+v*.024),(u-.5)*(.007+.020*v),.004*math.sin(u*TAU)*v),(0,0,1),True),(0,-.206,-.1035)),'2b2433')
    T.add('ink',ball(.0052,(1,1.1,.8),14,10),'2b2433',(0,-.206,-.1040)); T.add('rope',cord([(0,-.022,0),(0,0,0)],.0018,3,8),'b5915c')
run('oddities',alarm_clock,bucket,cabbage,candle,cartwheel,doorknob,homework,horseshoe,kite,ladle,river_robe,sewing_box,straw_hat,teapot,tiny_rod,trousers,umbrella,waders,wig)
