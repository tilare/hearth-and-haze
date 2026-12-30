# The standing mirror, the hammock with its stand, and the cords along the seams of the armchair.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
W=('6d4430','9a6a44'); DK=('4c3026','7a523d'); LT=('8d6440','c1915f'); TOP=('74492f','a5734a')
def sp(x,e): x=np.asarray(x,float); return np.sign(x)*np.abs(x)**e
def even(P,n,closed=False):
    # n points at equal distances along a line of many
    P=np.asarray(P,float); P=np.concatenate([P,P[:1]]) if closed else P; d=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]); return np.stack([np.interp(np.linspace(0,d[-1],n+(1 if closed else 0)),d,P[:,k]) for k in range(3)],1)[:n]
def ring_(P,r,k=10): return sweep(P,lambda t:circ(r,k),0,None,False,True)
def flip(p,o=0.): return Piece(p.v-p.n*o,-p.n,p.f[:,::-1],None,p.axis,p.kind)
def velvet(h,h2,seed=0): return lambda p:mix(flatc(p,h),flatc(p,h2),sm(.25,.8,noise3(p*22,seed)))*(.90+.2*noise3(p*240,seed+3))[:,None]
def leafplate(L): return [(L*t,L*.27*math.sin(t*PI)**.8) for t in np.linspace(1,0,11)]+[(L*t,-L*.27*math.sin(t*PI)**.8) for t in np.linspace(0,1,11)[1:-1]]
def climb(T,Q,put,L,n,flipper=1,h='e6b452'):
    # leaves along a line: put(u,v) brings a flat drawing onto the thing
    for i in range(n):
        j=int(4+(len(Q)-9)*i/(n-1)); p=Q[j]; d=unit(np.append(Q[j+2]-Q[j-2],0)); a=math.degrees(math.atan2(d[1],d[0]))+(46 if i%2 else -46)*flipper; o,M=put(*p); T.add('brass',at(plate(leafplate(L*(1.1-.35*i/n)),.0030,.0011),o,M@rot(0,0,a)),h)
def mirror():
    T=Shape('mirror_frame'); T.reach=.10; X=.4300; Y=1.110; H=1.740; f=.0360
    # planks behind the glass
    for i in range(6): T.add('wood_dark',block((.1500,H+.10,.030),.6),grain('3f2821','5e3f30',i+2),((i-2.5)*.1480,Y,-.0360))
    for y in(.42,1.10,1.80): T.add('wood_dark',block((.860,.070,.018),.9),grain(*DK,y*9),(0,y,-.0560))
    prof=[(-.0375,-.036),(.0375,-.036),(.0375,.018),(.0345,.0265),(.0280,.0275),(.0250,.0310),(.0215,.0350),(.0120,.0360),(-.0120,.0360),(-.0215,.0350),(-.0250,.0310),(-.0280,.0275),(-.0345,.0265),(-.0375,.018)]
    sec=[]; P=[V(a,b,0) for a,b in prof]
    for i in range(len(P)):
        a,b=P[i],P[(i+1)%len(P)]; n=max(1,int(np.linalg.norm(b-a)/.012)); sec+=[(a+(b-a)*(j/n))[:2] for j in range(n)]
    sec=np.array(sec); g=sweep([(0,y,0) for y in np.linspace(.110,2.036,40)],lambda t:sec*V(1,-1)[None],0,(0,0,-1))
    for s in(-1,1):
        c=grain(*W,s+11); T.add('wood',at(g,(s*X,0,0)),c)
        # a shoulder, and the knob the hat hangs on
        T.add('wood_dark',lathe([(0,2.030),(.036,2.030),(.041,2.036),(.041,2.044),(.031,2.052),(.024,2.060),(0,2.062)],30,36),grain(*DK,s+13),(s*X,0,0)); T.add('brass',ball(.0370,(1,1,1),36,22),'cf983a',(s*X,2.0880,0)); T.add('brass',lathe([(0,.034),(.010,.036),(.0075,.041),(.0062,.046),(0,.049)],20,20),'e0ac45',(s*X,2.0880,0)); T.add('brass',hoop(.0375,.0024,48),'b98434',(s*X,2.0880,0))
        # brass ivy climbs both posts
        Q=np.array([(s*(.0125*math.sin(t*PI*6)),.300+1.360*t) for t in np.linspace(0,1,150)]); z=f; T.add('brass',cord([(s*X+a,b,z) for a,b in Q],lambda t:.0024*(1.1-.6*t),190,8),'d6a040'); climb(T,Q,lambda u,v,s=s:(V(s*X+u,v,z-.0002),np.eye(3)),.0300,34,s)
        T.add('brass',plate(star(.0165,8,.52),.0040,.0013),'dba844',(s*X,1.7050,f)); T.add('brass',plate(crescent(.0175,30),.0040,.0013),'dba844',(s*X,.2560,f),(0,0,0 if s>0 else 180)); T.add('brass',plate(star(.0105,5,.45),.0034,.0011),'dba844',(s*X,1.7600,f)); 
        # a foot that curls up at both ends, braces that swing into the post
        F=[(z_,y_) for z_,y_ in((-.214,.110),(-.238,.096),(-.246,.070),(-.232,.046),(-.195,.036),(-.130,.050),(-.065,.074),(0,.082),(.065,.074),(.130,.050),(.195,.036),(.238,.046),(.256,.072),(.248,.100),(.222,.113),(.204,.098),(.212,.082))]
        T.add('wood_dark',sweep([(s*X,b,a) for a,b in F],lambda t:boxy(.080-.012*float(sm(.80,1,t)),.058-.032*float(sm(.62,1,t))-.026*float(sm(.18,0,t))+.022*math.sin(t*PI)**3,24,3.6),110,(1,0,0)) if False else sweep([(s*X,b,a) for a,b in F],lambda t:boxy(.056-.030*float(sm(.60,1,t))-.026*float(sm(.20,0,t))+.020*math.sin(t*PI)**4,.080-.010*float(sm(.80,1,t)),24,3.6),110,(1,0,0)),grain(*DK,s+17))
        for z_ in(-.165,.165): T.add('wood_dark',lathe([(0,0),(.026,0),(.031,.006),(.030,.014),(.022,.022),(0,.024)],24,28),grain(*DK,s+19),(s*X,0,z_))
        for k in(-1,1): T.add('brass',at(lathe([(0,.0055),(.0080,.0046),(.0115,.0010),(.0115,-.002),(0,-.002)],16,24),(s*X+k*.0395,.0950,.2110),(0,0,-90*k)),'dba844')
        for q,y1 in((1,.455),(-1,.700)): T.add('wood_dark',sweep([(s*X,.092,q*.182),(s*X,.120,q*.150),(s*X,.190,q*.112),(s*X,.190+(y1-.190)*.55,q*.072),(s*X,y1,q*.026)],lambda t:boxy(.036-.012*math.sin(t*PI),.040,20,3.4),44,(1,0,0)),grain(*DK,s+q+23))
    # rails, with the moon going through its phases above and waves below
    gx=lambda y,w,c:T.add('wood',at(sweep([(x,0,0) for x in np.linspace(-w,w,30)],lambda t:sec[:,[1,0]]*V(1,1.12)[None],0,(0,1,0)),(0,y,0)),c)
    gx(2.0170,.3930,grain(*W,31)); gx(.2030,.3930,grain(*W,32))
    for i in range(9):
        x=(i-4)*.0760; r=.0150; p=abs(i-4)
        if p==0: T.add('brass',plate(disc(.0185,40),.0044,.0014),'e6b452',(x,2.0170,f)); T.add('brass',loop([(x+math.cos(t)*.0245,2.0170+math.sin(t)*.0245,f+.0006) for t in np.arange(30)/30*TAU],.0013,70,7),'c08a34')
        elif p==1: T.add('brass',plate([(math.cos(t)*r if (math.cos(t)>0)==(i>4) or True else 0,math.sin(t)*r) for t in np.linspace(0,TAU,40,False)] if False else [(math.cos(t)*r*(1 if i<4 else -1)*(1 if math.cos(t)>0 else .45),math.sin(t)*r) for t in (np.linspace(0,TAU,44,False) if i<4 else np.linspace(TAU,0,44,False))],.0040,.0013),'dba844',(x,2.0170,f))
        elif p==2: T.add('brass',plate([(math.cos(t)*r*(1 if i<4 else -1),math.sin(t)*r) for t in (np.linspace(-PI/2,PI/2,24) if i<4 else np.linspace(PI/2,-PI/2,24))],.0040,.0013),'dba844',(x+(-.005 if i<4 else .005),2.0170,f))
        elif p==3: T.add('brass',plate(crescent(r,28),.0040,.0013),'d6a040',(x,2.0170,f),(0,0,180 if i<4 else 0))
        else: T.add('brass',plate(star(.0095,5,.45),.0034,.0011),'d6a040',(x,2.0170,f))
    a=[(-.393,0)]+[(x,-.026-.020*math.cos(x/.393*PI*3)) for x in np.linspace(-.393,.393,121)]+[(.393,0)]; T.add('wood_dark',plate(a[::-1],.024,.007),grain(*DK,35),(0,.1700,-.006)); [T.add('brass',plate(star(.0110,5,.45),.0034,.0011),'d6a040',(x,.1420,.0180)) for x in(-.262,0,.262)]
    for i in range(7): x=(i-3)*.095; T.add('brass',cord([(x+.036*k,.2030+.0085*math.cos(k*PI),f+.0004) for k in np.linspace(-1,1,17)],.0019,26,7),'d6a040'); T.add('brass',ball(.0030,(1,1,.7),10,7),'e6b452',(x,.2035-.004,f))
    # brass all around the glass, with a fine row of beads
    c=[(-.4005,Y-.8705),(.4005,Y-.8705),(.4005,Y+.8705),(-.4005,Y+.8705)]; T.add('brass',loop([(x,y,.0230) for x,y in [tuple(q[:2]) for q in dense([V(a_,b_,0) for a_,b_ in c],.02)]],.0068,520,12),'cf983a')
    for q in dense([V(x*.9905,Y+(y-Y)*.9958,.0265) for x,y in c],.0190): T.add('brass',ball(.0032,(1,1,.8),9,6),'e6b452',q)
    # the bar that holds the feet apart
    T.add('wood_dark',at(lathe([(0,-.392),(.017,-.392),(.017,-.330),(.024,-.322),(.014,-.310),(.013,-.250),(.018,-.150),(.0215,-.060),(.0150,-.030),(.0260,-.012),(.0280,0),(.0260,.012),(.0150,.030),(.0215,.060),(.018,.150),(.013,.250),(.014,.310),(.024,.322),(.017,.330),(.017,.392),(0,.392)],150,32),(0,.0900,0),(0,0,90)),grain(*DK,37)); T.add('brass',at(hoop(.0282,.0026,40),(0,.0900,0),(0,0,90)),'d6a040')
    # the crest: a carved cloud, and a moon that is looking the other way
    top=lambda x:.040+.150*np.exp(-(x/.086)**2)+.034*np.exp(-((np.abs(x)-.150)/.030)**2)-.05*sm(.175,.205,np.abs(x)); w=.200
    def f_(p):
        x=p[:,0]; d2=np.maximum.reduce([(p[:,1]-top(x))*.72,-.012-p[:,1],np.abs(x)-w]); dz=np.abs(p[:,2])-.0165; r=.0100; d=np.hypot(np.maximum(d2+r,0),np.maximum(dz+r,0))+np.minimum(np.maximum(d2,dz)+r,0)-r; g_=.0034*np.exp(-(np.abs(d2+.0170)/.0032)**2)*(p[:,2]>0); return d+g_
    T.add('wood',at(skin(f_,(-w-.01,-.03,-.03),(w+.01,.21,.03),.0036),(0,2.0560,0)),grain(*TOP,41)); C=V(.004,2.1450,.0165)
    T.add('brass',plate(crescent(.0480,54,.80,.40),.0085,.0030),'dba844',C,(0,0,186)); e=lambda P,r=.0014,m='ink',h='3a2616':T.add(m,cord([C+V(a_,b_,.0088) for a_,b_ in P],r,14,7),h)
    e([(.0270,.0110),(.0310,.0085),(.0355,.0100)]); e([(.0265,-.0165),(.0300,-.0185),(.0335,-.0175)]); T.add('brass',ball(.0050,(1.1,.8,.7),16,10),'dba844',C+V(.0145,-.0035,.0050))
    for x,y,r,k in((-.028,.004,.0130,5),(-.044,.030,.0070,4),(-.036,-.028,.0080,5),(-.140,-.062,.0120,5),(.140,-.062,.0120,5),(-.098,-.050,.0070,4),(.098,-.050,.0070,4)): T.add('brass',plate(star(r,k,.45),.0040,.0013),'e6b452',C+V(x,y,-.0010))
    T.add('brass',lathe([(0,-.006),(.012,-.006),(.014,0),(.008,.006),(.0065,.012),(.0120,.022),(.0125,.029),(.0070,.037),(.0020,.050),(0,.052)],44,28),'cf983a',(0,2.2440,0))
    place('props/mirror','Visual/Frame','mirror_frame')
half=lambda x:.365+.055*np.cos(x*PI*.5)
def cloth_at(x,z): w=half(x); return V(x,-.80+.44*abs(x)**2+.13*z*z*(1-.45*x*x)+.006*math.sin(x*17+z*5)*(1-x*x),z*w*(1-.06*z*z))
def normal_at(x,z): a=cloth_at(x+.01,z)-cloth_at(x-.01,z); b=cloth_at(x,z+.02)-cloth_at(x,z-.02); n=unit(np.cross(b,a)); return n if n[1]>0 else -n
def rope_paint(h,h2,k=700): return lambda p:mix(flatc(p,h2),flatc(p,h),sm(-.8,.4,np.sin((p[:,0]*.9+p[:,1]*.7+p[:,2])*k)))
def hammock():
    T=Shape('hammock_stand'); T.reach=.10
    def arc(t): x=t*2-1; return V(x*1.36+.05*float(sp(x,6 if x>=0 else 6))*1.,.135+1.27*abs(x)**2.6,0)
    P=even([arc(t) for t in np.linspace(0,1,600)],150)
    # one bow, bent out of three layers
    for k,(o,h,c) in enumerate(((-.0315,.030,DK),(0,.034,TOP),(.0315,.030,DK))):
        d=unit(np.gradient(P,axis=0)); n=np.stack([-d[:,1],d[:,0],0*d[:,0]],1); q=np.linspace(-1,1,len(P)); thin=1-.34*np.abs(q)**3; T.add('wood_dark' if k!=1 else 'wood',sweep(P+n*(o*thin)[:,None],lambda t,h=h:boxy(.102*(1-.30*abs(t*2-1)**3),(h+.002)*(1-.34*abs(t*2-1)**3),30,5.),0,(0,0,1)) if False else sweep(P+n*(o*thin)[:,None],lambda t,h=h:boxy((h+.002)*(1-.34*abs(t*2-1)**3),.102*(1-.30*abs(t*2-1)**3),30,5.),0,(0,0,1)),grain(*c,k+3))
    for s in(-1,1):
        for z in(-1,1): T.add('brass',cord([p+V(0,0,z*(.0508*(1-.30*abs(u)**3))) for p,u in zip(P[6:-6],np.linspace(-1,1,len(P))[6:-6])],.0022,0,7),'c08a34') if s>0 else None
        # crosswise feet with a wave on top, buns below, a star over the bolt
        Z=np.linspace(-.500,.500,60); top=lambda z:.104-.050*sm(.10,.46,np.abs(z))+.012*np.exp(-((np.abs(z)-.455)/.030)**2)
        def ft(p,s=s): z=p[:,2]; d2=np.maximum.reduce([p[:,1]-top(z),.030+.022*np.cos(np.clip(z/.40,-1,1)*PI/2)**2-p[:,1],np.abs(z)-.505]); dx=np.abs(p[:,0])-.052; r=.013; d=np.hypot(np.maximum(d2+r,0),np.maximum(dx+r,0))+np.minimum(np.maximum(d2,dx)+r,0)-r; return d+.0030*np.exp(-(np.abs(d2+.0150)/.0032)**2)
        T.add('wood_dark',at(skin(ft,(-.062,.02,-.515),(.062,.125,.515),.0050),(s*.62,0,0)),grain(*DK,s+9))
        for z in(-.445,.445): T.add('wood_dark',lathe([(0,0),(.034,0),(.043,.007),(.045,.018),(.036,.030),(.028,.036),(0,.038)],30,36),grain(*DK,s+12),(s*.62,0,z)); T.add('brass',hoop(.0445,.0026,44),'b98434',(s*.62,.0170,z))
        for z in(-1,1): T.add('brass',at(plate(crescent(.0230,34),.0044,.0014),(s*.62+0,.0800,z*.260) if False else (s*(.62+.0518),.0700,z*.270),(0,90*s,0)),'d6a040'); T.add('brass',at(plate(star(.0130,5,.45),.0038,.0012),(s*(.62+.0518),.0740,z*.180),(0,90*s,0)),'d6a040')
        # cheeks that hold the bow to the foot
        yb=float(np.interp(.62,P[:,0],P[:,1]))
        for z in(-1,1):
            a=[(-.105,0),(.105,0),(.098,.028),(.070,.052),(.052,.090),(.044,.150),(0,.176),(-.044,.150),(-.052,.090),(-.070,.052),(-.098,.028)]; T.add('wood',at(plate(a,.020,.006),(s*.62,.088,z*.0640-.010)),grain(*W,s+z+15)); T.add('brass',at(plate(star(.0240,8,.55),.0050,.0016),(s*.62,.1900,z*.0735),(0,0 if z>0 else 180,0)),'dba844'); T.add('brass',at(lathe([(0,.0075),(.0060,.0066),(.0095,.0020),(.0095,0),(0,0)],16,20),(s*.62,.1900,z*.0775),(90*z,0,0)),'e6b452')
        # brass bands, a scroll at the end, and the eye the ring hangs in
        for x in(.88,1.14): j=int(np.argmin(np.abs(P[:,0]-s*x))); d=unit(P[j+1]-P[j-1]); q=1-.32*abs(x/1.41)**3; T.add('brass',sweep([P[j]-d*.013,P[j]-d*.011,P[j]+d*.011,P[j]+d*.013],lambda t:boxy(.100*q+.004*math.sin(t*PI)**.4,.1035*q+.004*math.sin(t*PI)**.4,40,5.),12,(0,0,1)),'c08a34'); [T.add('brass',ball(.0050,(1,1,1),12,8),'e6b452',P[j]+V(0,0,z*.0535*q)) for z in(-1,1)]
        e=P[-1] if s>0 else P[0]; d=unit(e-(P[-3] if s>0 else P[2])); L=[e-d*.02,e+d*.020,e+d*.045+V(s*.010,0,0),e+d*.060+V(s*.036,0,0),e+d*.045+V(s*.060,0,0),e+d*.020+V(s*.062,0,0),e+d*.012+V(s*.044,0,0),e+d*.026+V(s*.034,0,0)]; T.add('wood_dark',sweep(L,lambda t:boxy(.058*(1-.72*t),.0700-.012*t,24,4.),54,(0,0,1)),grain(*DK,s+20)); [T.add('brass',at(lathe([(0,.0050),(.0070,.0042),(.0100,.0010),(.0100,-.002),(0,-.002)],14,22),V(*L[-1])+V(0,0,z*.0290),(90*z,0,0)),'dba844') for z in(-1,1)]
        j=int(np.argmin(np.abs(P[:,1]-1.350)+9*(P[:,0]*s<0))); x=abs(P[j][0])-.0370; T.add('brass',at(lathe([(0,0),(.024,0),(.0255,.003),(.018,.006),(0,.007)],0,30),(s*x,1.350,0),stand((-s,0,0))),'c08a34'); T.add('brass',cord([(s*(x+.004),1.350,.0110),(s*(x-.012),1.350,.0125),(s*(1.3160),1.350,.0085),(s*(1.3120),1.350,0),(s*(1.3160),1.350,-.0085),(s*(x-.012),1.350,-.0125),(s*(x+.004),1.350,-.0110)],.0048,40,10),'d6a040')
    place('props/hammock','Visual/Stand','hammock_stand')
    # everything below hangs from the hooks and swings with them
    S=Shape('hammock_sling'); S.reach=.10; cr=rope_paint('dccba0','a08a5c')
    for s in(-1,1):
        S.add('brass',at(hoop(.0275,.0052,44),(s*1.31,0,0),(90,0,0)),'d6a040'); hk=V(s*1.31,0,0); K=hk+V(-s*.052,-.012,0)
        S.add('wood',at(lathe([(0,-.420),(.0165,-.420),(.0185,-.405),(.0165,-.392),(.0225,-.380),(.0165,-.368),(.0180,-.250),(.0225,-.100),(.0180,-.050),(.0265,-.030),(.0240,0),(.0265,.030),(.0180,.050),(.0225,.100),(.0180,.250),(.0165,.368),(.0225,.380),(.0165,.392),(.0185,.405),(.0165,.420),(0,.420)],140,30),(s*1.015,-.350,0),(90,0,0)),grain(*W,s+3))
        for z in(-1,1): S.add('wood_dark',at(lathe([(0,-.012),(.016,-.012),(.024,-.004),(.029,.012),(.026,.028),(.014,.038),(.008,.043),(0,.044)],40,30),(s*1.015,-.350,z*.420),stand((0,0,z))),grain(*DK,s+z+6)); S.add('brass',at(hoop(.0180,.0030,30),(s*1.015,-.350,z*.408),(90,0,0)),'d6a040')
        # nine cords from the ring to the bar and on to the cloth, bound where they part
        for i in range(9):
            z=(i/4-1)*.340; b=V(s*1.015,-.3300,z); a=hk+V(-s*.031,-.004,z*.012); m=K+V(-s*.020,-.010,z*.075); S.add('cream',cord([a,K+V(0,0,z*.040),m,m+(b-m)*.5+V(0,-.012,0),b],.0050,40,9),cr); S.add('cream',at(hoop(.0215,.0056,26,1.,9),V(s*1.015,-.350,z),(90,0,0)),cr)
            e=cloth_at(s*.978,z/.385); S.add('cream',cord([b+V(-s*.012,-.036,0),(b+e)/2+V(0,-.012,0),e+V(0,.002,0)],.0050,14,9),cr); S.add('cream',ball(.0092,(1.2,1,1),16,10),'cdbb8e',e+V(-s*.006,.004,0))
        for k in range(7): S.add('rope',at(hoop(.0158+.0010*math.sin(k/6*PI),.0042,26,1.,9),K+V(-s*(-.014+k*.0062),.0012-.0034*k,0),stand((s,.48,0))),'9a7040')
        # a carved batten the end of the cloth is laced to
        S.add('wood_light',cord([cloth_at(s*.995,z)+V(0,-.001,0) for z in np.linspace(-1.02,1.02,24)],lambda t:.0125-.004*abs(t*2-1)**6,60,14),grain(*LT,s+9))
    # cloth, woven in stripes: every stripe is a strip of its own, or thinning would smear them
    B=[('plum','6a3a78','8a5296',.0,.060),('amber','c98a34','dba048',.060,.076),('cream','cdbb90','e2d3aa',.076,.086),('lilac','7d6fae','9a8cc6',.086,.186),('cream','cdbb90','e2d3aa',.186,.196),('plum','5a3068','7a4488',.196,.262),('amber','c98a34','dba048',.262,.272)]; per=.272
    st=[]
    for s in(-1,1):
        o=0
        while o<1:
            for m,h,h2,a,b in B:
                if o+a<.990: st.append((s*(o+a),s*min(o+b,.990),m,h,h2))
            o+=per
    for i,(a,b,m,h,h2) in enumerate(st):
        a,b=min(a,b),max(a,b); k=max(2,int((b-a)/.013)); q=sheet(k,54,lambda u,v:cloth_at(a-.0010+(b-a+.0020)*u,v*2-1),(0,1,0)); w=.0068+(.0006 if m in('amber','cream') else 0); S.add(m,Piece(q.v+q.n*w,q.n,q.f,None,V(0,0,1),q.kind),cloth(h,h2,i)); S.add(m,flip(q,.0082),cloth(h,h2,i+50))
    # moons and stars sewn onto the broad stripes
    for s in(-1,1):
        for o,kind in((.136,0),(.408,1)):
            for i in range(9):
                z=(i-4)*.205+(.10 if kind else 0)
                if abs(z)>.93 or (s<0 and o>.40): continue
                x=s*o; n=normal_at(x,z); q=cloth_at(x,z)+n*.0070; tx=unit(np.cross(V(0,0,1),n)); ty=np.cross(n,tx); M=np.stack([tx,ty,n],1)@rot(0,0,90*s+(i*23 if (i+kind)%2 else 0)); S.add('cream',at(plate(crescent(.0215,30) if (i+kind)%2==0 else star(.0190,5,.46),.0022,.0009),q,M),'e6d8b0')
    for s in(-1,1):
        S.add('cream',cord([cloth_at(x,s)+V(0,0,s*.003) for x in np.linspace(-.992,.992,90)],.0105,220,12),cr)
        # knotted fringe: threads from neighboring knots meet, cross, and end in tassels
        n=30; top=[cloth_at((i/(n-1)*2-1)*.945,s)+V(0,-.004,s*.004) for i in range(n)]
        for i in range(n-1):
            x=((i+.5)/(n-1)*2-1)*.945; m=cloth_at(x,s)+V(0,-.052,s*.011); [S.add('cream',cord([a,(a+m)/2+V(0,-.004,s*.004),m],.0032,8,7),'cdbb8e') for a in(top[i],top[i+1])]; S.add('cream',ball(.0082,(1,1.15,1),14,9),'e0d0a4',m)
            if i<n-2:
                m2=cloth_at(((i+1.5)/(n-1)*2-1)*.945,s)+V(0,-.052,s*.011); k=(m+m2)/2+V(0,-.040,s*.004); [S.add('cream',cord([a,(a+k)/2+V(0,-.003,s*.002),k],.0030,8,7),'cdbb8e') for a in(m,m2)]; S.add('amber',ball(.0076,(1,1.1,1),14,9),'d8a040',k)
                for j in range(4): a=j*PI/2+i; S.add('cream',cord([k,k+V(math.cos(a)*.0045,-.022,math.sin(a)*.0045),k+V(math.cos(a)*.0075,-.050-.004*((i*7+j)%3),math.sin(a)*.0075)],lambda t:.0030-.0010*t,7,6),'d6c698')
    # a pillow of velvet with a cord and tassels
    M=rot(0,0,32); O=V(.770,-.425,0)
    def pil(u,v,s):
        a=u*TAU; r=v; c,s_=math.cos(a),math.sin(a); q=(abs(c)**4.4+abs(s_)**4.4)**(-1/4.4); q*=1+.035*abs(math.sin(2*a))**4; x,z=c*q*r*.166,s_*q*r*.272; h=.074*(1-r**2.6)**.62; h-=.018*math.exp(-((x/.040)**2+(z/.045)**2)); h+=.0035*math.sin(a*9)*sm(.55,.95,r)*(1-r)*4; return O+M@V(x,s*h,z)
    for s in(-1,1): S.add('plum',sheet(110,30,lambda u,v,s=s:pil(u,max(v,.001),s),M@V(0,s,0)),velvet('5a2e6c','83509a',4))
    S.add('amber',ring_(even([pil(u,1,1) for u in np.linspace(0,1,700)[:-1]],150,True),.0068),rope_paint('e0a844','9a6a22',620)); S.add('brass',at(lathe([(0,.010),(.009,.0085),(.0135,.002),(.012,-.003),(0,-.003)],16,26),O+M@V(0,.0540,0),M),'d6a040')
    for u in(.125,.375,.625,.875):
        p=pil(u,1.0,1); d=unit((p-O)*V(1,1,1)+V(0,-.10,0)); S.add('amber',ball(.0110,(1,1,1),16,10),'d8a040',p); X=stand(d)
        for j in range(12): a=j*TAU/12; o=X@V(math.cos(a),0,math.sin(a)); S.add('amber',cord([p+d*.006+o*.004,p+d*.022+o*.0085,p+d*.052+o*(.0105+.002*(j%3))],lambda t:.0026*(1-.3*t),8,6),'c98a34' if j%2 else 'dba048')
    # a knitted throw over the foot, in broad ribs
    def thr(u,v,o):
        x=-.840+.340*v+.012*math.sin(u*9); z=(u*2-1)*1.32; rib=.0034*abs(math.sin(v*PI*22))+.0016*math.sin(u*150+(1.57 if int(v*22)%2 else 0)); c=cloth_at(x,max(-1,min(1,z))); g=sm(.94,1.06,abs(z)); n=unit(V(0,1-g,math.copysign(g,z))+V(1e-4,0,0))
        if abs(z)>1: c=c+V(0,-(abs(z)-1)*.42,math.copysign(.020+.010*math.sin(x*30),z))
        e=min(v,1-v); return c+n*(.0125+(o+rib+.005*math.sin(x*36+u*8)*(1-g))*float(sm(0,.05,e)))
    bands=[(0,.13,'blanket','46567a','62749a'),(.13,.19,'cream','cdbb90','e2d3aa'),(.19,.29,'amber','c07f30','d99a42'),(.29,.35,'cream','cdbb90','e2d3aa'),(.35,.65,'blanket','46567a','62749a'),(.65,.71,'cream','cdbb90','e2d3aa'),(.71,.81,'amber','c07f30','d99a42'),(.81,.87,'cream','cdbb90','e2d3aa'),(.87,1,'blanket','46567a','62749a')]
    for i,(a,b,m,h,h2) in enumerate(bands): q=sheet(150,max(4,int((b-a)*110)),lambda u,v:thr(u,a+(b-a)*v,.0065),(0,1,0)); S.add(m,q,cloth(h,h2,i+80)); S.add(m,flip(q,.0060),cloth(h,h2,i+90))
    for u in(0,1):
        for i in range(17): p=thr(u,.03+.94*i/16,.002); S.add('cream',ball(.0066,(1,1,1),12,8),'e0d0a4',p); [S.add('cream',cord([p,p+V(j*.004,-.022,0),p+V(j*.0055+.002*(i%3-1),-.046-.004*(i%2),0)],lambda t:.0030-.0008*t,7,6),'cdbb8e') for j in(-1,1)]
    place('props/hammock','Visual/Sling/Model','hammock_sling')
def cords():
    # the cords along the seams of the armchair (its body comes from dev/build26.gd): the converter had torn them
    T=Shape('armchair_cords'); c=rope_paint('e0a844','a87428',560); box=lambda w,d,y,z,e,n=2400:[(float(sp(math.cos(a),e))*w/2,y,z+float(sp(math.sin(a),e))*d/2) for a in np.linspace(0,TAU,n,False)]
    T.add('amber',ring_(even(box(.930,.861,.1880,-.010,.16),420,True),.0072,12),c)
    M=rot(-8,0,0); O=V(0,.780,-.380); top=lambda x:.385+.115*math.cos(max(-1,min(1,x))*PI*.5)**.8; w=.375+.035*math.sin(PI*.9)
    T.add('amber',cord(even([O+M@V(x*.985*w,top(x)+.0015,-.0050) for x in np.linspace(-1,1,900)],160),.0078,0,12),c)
    # the buttons of the back, which had sunk into the cloth
    for i in range(-4,5):
        for j in range(-3,5):
            x,y=i*.115,j*.125+.02
            if (i+j)%2==0 and abs(x)<.31 and y>-.16 and y<top(x/.40)-.07: T.add('brass',at(lathe([(0,.0062),(.0062,.0052),(.0108,.0012),(.0112,-.0015),(.009,-.004),(0,-.004)],18,24),O+M@V(x,y,.0535),M@rot(90,0,0)),'d6a040')
    for s in(-1,1):
        def seam(h): z0=-.26+(-.015+.26)*math.sin(max(0,min(1,h*.82+.12))*PI)**.7; back=-.42-.075*(h-.3); on=max(0,min(1,(z0-back)/.42)); return V(s*(.402+.045*on*on),.60+.615*h,z0+.0015)
        T.add('amber',cord(even([seam(h) for h in np.linspace(0,1,600)],110),.0072,0,12),c)
        T.add('amber',at(hoop(.1055,.0076,120,1.,14),(s*.474,.667,.4265),(90,0,0)),c)
    place('props/armchair','Visual/Cords','armchair_cords')
    C=Shape('cushion_cords')
    for y in(.0600,.1040): C.add('amber',ring_(even(box(.7480,.7830,y,.020,.22),400,True),.0074,12),c)
    place('props/armchair','Visual/Cushion/Cords','cushion_cords')
run('rest',mirror,hammock,cords)
