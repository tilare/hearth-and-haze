# The armchair: a buttoned wingback in plum velvet on a carved frame. Front +Z, origin on the floor. Its measures are those of
# the chair before it (seat, arms, back that leans 8 degrees), which bodies, seat, lap and the small house rely on.
# After changing a shape: dev/seats58.gd for the wizard on it, and the copies in props/small_home.tscn follow by themselves.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from masonry import *
WAL=('4a2c1f','7d4c30'); DK=('38231a','603b28'); LT=('7a4c30','a87148')
def even(P,n,closed=False):
    P=np.asarray(P,float); P=np.concatenate([P,P[:1]]) if closed else P; d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; return np.stack([np.interp(np.linspace(0,d[-1],n+(1 if closed else 0)),d,P[:,k]) for k in range(3)],1)[:n]
def solid(d2,dz,r): return np.hypot(np.maximum(d2+r,0),np.maximum(dz+r,0))+np.minimum(np.maximum(d2,dz)+r,0)-r
def onto(f,P,lift=0.,d=None,n=14):
    # brings points onto a soft shape, straight along d or by the shortest way, and lifts them off it
    P=np.array(P,float); lift=np.asarray(lift,float)
    if d is not None:
        d=unit(V(*d))
        for _ in range(60): P=P+d*(np.clip(f(P),-.02,.02)*.8)[:,None]
    else:
        for _ in range(n): g=grad(f,P,.002); P=P-(f(P)/np.maximum((g*g).sum(1),.2))[:,None]*g
    m=unit(grad(f,P,.004)); return P+m*(lift[:,None] if lift.ndim else lift),m
def sewn(f,q,o,M,d,lift=.0006):
    # a flat drawing (x, y, height) laid onto a soft shape
    P,m=onto(f,V(*o)+np.column_stack([q.v[:,:2],0*q.v[:,0]])@M.T,0.,d); g=q.n@M.T; z=M@V(0,0,1); q.v=P+m*(q.v[:,2]+lift)[:,None]; q.n=unit(g+(m-z)*np.clip(q.n[:,2:],0,1)); q.axis=M@V(1,0,0); return q
def flat_(P,h,b,step=.012): return tile(P,pillow(h,b),step,(.0012,.0026,.0045),(),(),.0012)
def velvet(h,h2,seed=0,dark=None):
    def f(p):
        c=mix(flatc(p,h),flatc(p,h2),sm(.1,.9,noise3(p*7,seed)*.45+noise3(p*48,seed+1)*.55))*(.88+.24*noise3(p*230,seed+3))[:,None]; return c if dark is None else c*(1-dark(p))[:,None]
    return f
def thread(h,seed=0,s=1300): return lambda p:flatc(p,h)*(.80+.22*np.sin((p[:,0]+p[:,1]*.8+p[:,2])*s)+.14*noise3(p*60,seed))[:,None]
PLUM=('5a2a56','75395f'); GOLD='e2a848'
rope_=lambda T,P,r,closed=False,pitch=.038: [T.add('amber',q,lambda p:mix(flatc(p,'b8792c'),flatc(p,'e8b254'),noise3(p*70,3))) for q in laid(P,r,pitch,closed,5,6)]
def nails(f,P,d,r=.0066):
    for p,m in zip(*onto(f,P,0.,d)): FINE.add('brass',at(ball(r,(1,.62,1),8,4),p,stand(m)),'d6a040')
FINE=Shape('armchair_cords'); FINE.reach=.05       # cords, nails and buttons: thinned less than the rest
# ---- the back, in a frame of its own that leans
BM=rot(-8); BO=V(0,.780,-.380); loc=lambda p:(p-BO)@BM; out_=lambda P:np.asarray(P,float)@BM.T+BO
crown=lambda x:.385+.115*np.cos(np.clip(np.asarray(x,float)/.41,-1,1)*PI*.5)**.8
SX,SY=.115,.125
def puff(x,y):
    a=np.abs(np.sin((x/SX+(y-.02)/SY)*.5*PI)); b=np.abs(np.sin((x/SX-(y-.02)/SY)*.5*PI)); return .72*(np.sqrt(a*b+.022)-.148)/.863+.28*np.maximum(a,b)**.8       # deep at the buttons, folds between them half as deep
def back(p):
    q=loc(p); x,y,z=q.T; w=.372+.030*np.sin(np.clip((y+.40)/.85,0,1)*PI*.9); e=np.maximum.reduce([(y-crown(x))*.86,-.47-y,np.abs(x)-w]); m=sm(0,.075,-e)*sm(-.36,-.20,y)
    front=.040+.044*puff(x,y)*m+.012*sm(0,.05,-e)*(1-m)+.0016*(noise3(q*V(30,30,0),4)-.5); rear=-.060-.012*sm(0,.20,-e)-.0020*(noise3(q*V(14,14,0),6)-.5); mid=(front+rear)/2; return solid(e,np.abs(z-mid)-(front-rear)/2,.030)*.78
def back_dark(p): q=loc(p); return .34*(1-puff(q[:,0],q[:,1]))**2*(q[:,2]>.01)
# ---- a wing (that of +X): forward beside the head, down into the arm
WP=spline([(-.10,.58),(-.045,.70),(-.020,.80),(-.012,.90),(-.022,1.00),(-.055,1.09),(-.110,1.16),(-.185,1.205),(-.270,1.224),(-.36,1.226),(-.472,1.205)],70); WR=np.concatenate([WP,[(-.452,1.0),(-.43,.80),(-.41,.58)]])
wc=lambda z:.402+.050*np.clip((z+.42)/.42,0,1.1)**2
def wing(p):
    x,y,z=p.T; e=depth(WR,np.column_stack([z,y])); t=.024+.015*sm(0,.10,e)+.010*np.exp(-((e-.026)/.024)**2)+.0022*(noise3(p*V(5,15,15),9)-.5); return solid(-e,np.abs(x-wc(z))-t,.022)*.85
# ---- an arm: a padded side with a roll on it, gathered in front
def roll(z): u=np.clip((z+.36)/.785,0,1); return .452+.022*u*u,.655+.012*u,.098+.010*u-.006*np.sin(u*PI)
def arm(p):
    x,y,z=p.T; cx,cy,r=roll(z); a=np.arctan2(y-cy,x-cx); g=np.exp(-np.maximum(.412-z,0)/.050); d=np.hypot(x-cx,(y-cy)/.97)-r-.0034*g*np.abs(np.sin(a*11))**.6-.0045*(noise3(p*V(9,9,11),5)-.5)*(1-g)
    a1=solid(d,np.abs(z-.006)-.406,.016); s=solid(np.maximum(np.abs(x-.4500)-.0555-.007*np.sin(np.clip((y-.2)/.4,0,1)*PI),np.abs(y-.425)-.235),np.abs(z+.002)-.396,.026)-.003*(noise3(p*V(12,12,12),7)-.5); return smin(a1,s,.022)*.85
def band(p):
    x,y,z=p.T; return solid(np.maximum(np.abs(x)-.42,np.abs(y-.290)-.095),np.abs(z)-.392-.012*np.cos(np.clip(x/.42,-1,1)*PI/2)-.006*np.sin(np.clip((y-.2)/.18,0,1)*PI),.020)
both_=lambda f:(lambda p:f(np.column_stack([np.abs(p[:,0]),p[:,1:]])))
# ---- the frame
def carved(w,top,low,t=.017,bow=0.,groove=True):
    # a board with an outline, its edges rounded, a groove that follows them; bow bends it forward
    def f(p):
        x=p[:,0]; z=p[:,2]-bow*(1-(x/w)**2); d2=np.maximum.reduce([(p[:,1]-top(x))*.85,(low(x)-p[:,1])*.85,np.abs(x)-w]); d=solid(d2,np.abs(z)-t,.0095); return d+.0032*np.exp(-(np.abs(d2+.0165)/.0036)**2)*(z>0) if groove else d
    return f
def frame():
    T=Shape('armchair_frame'); T.reach=.09
    T.add('plum',skin(back,(-.44,.28,-.60),(.44,1.32,-.18),.0036),velvet(*PLUM,1,back_dark))
    for s in(-1,1):
        T.add('plum',at(skin(wing,(.33,.55,-.51),(.51,1.26,.02),.0055),k=(s,1,1)),velvet(*PLUM,2+s)); T.add('plum',at(skin(arm,(.32,.17,-.42),(.61,.79,.44),.0055),k=(s,1,1)),velvet(*PLUM,5+s))
    T.add('plum',skin(band,(-.45,.18,-.43),(.45,.40,.44),.0080),velvet('4c2350','653156',8))
    # buttons of brass, each with a dot in the middle
    for i in range(-4,5):
        for j in range(-3,5):
            x,y=i*SX,j*SY+.02
            if (i+j)%2==0 and abs(x)<.32 and y>-.20 and y<float(crown(x))-.055: q,m=onto(back,out_([(x,y,.09)]),0.,BM@V(0,0,-1)); FINE.add('brass',at(lathe([(0,.0078),(.0030,.0074),(.0045,.0056),(.0098,.0046),(.0128,.0010),(.0128,-.002),(0,-.002)],0,28),q[0],BM@rot(90)),'d6a040')
    # the crest: a carved rail over the back that rises to a moon
    h=lambda x:.020+.062*np.exp(-(x/.070)**2)+.020*np.exp(-((np.abs(x)-.135)/.040)**2)+.012*np.exp(-((np.abs(x)-.345)/.035)**2)
    def cr(p):
        x,y,z=p.T; t=crown(x); d2=np.maximum.reduce([(y-t-h(x))*.84,(t-.016-y)*.84,np.abs(x)-.398]); d=solid(d2,np.abs(z+.012)-.040-.006*np.exp(-(x/.09)**2),.012); return d+.0036*np.exp(-(np.abs(d2+.0125)/.0034)**2)*(np.abs(z+.012)>.02)
    T.add('wood',at(skin(cr,(-.41,.34,-.075),(.41,.61,.055),.0042),BO,BM),grain(*WAL,11))
    for f_ in(1,-1):
        z=.0345 if f_>0 else -.0585; M=BM if f_>0 else BM@rot(0,180,0); P=lambda x,y,o=0.:out_([(x,y,z+f_*o)])[0]
        T.add('brass',at(plate(crescent(.0300,50,.80,.40),.0085,.0030),P(0,.5250),M@rot(0,0,-22)),'dba844'); T.add('brass',at(plate(star(.0105,5,.46),.0070,.0022),P(.010*f_,.5290),M),'e6b452')
        for s in(-1,1):
            T.add('brass',at(plate(star(.0110,5,.46),.0075,.0020),P(s*.135,float(crown(.135))+.0085,-.0045),M@rot(0,0,-s*10)),'dba844')
            for k,(x,r,L) in enumerate(((.052,62,.050),(.066,34,.044),(.190,80,.052),(.236,112,.046),(.290,98,.046))): T.add('wood_light',at(leafy(L,.021,.10,.26,0,6,10),P(s*x,float(crown(x))+(.013 if x<.1 else .004),-.0025),M@rot(0,0,-s*r*f_)@rot(-90)),grain(*LT,20+k))
    # rails below, scalloped, with a moon between stars in front
    low=lambda x:.134-.036*np.exp(-(x/.075)**2)-.012*np.exp(-((np.abs(x)-.215)/.045)**2)+.004*np.cos(x*30); T.add('wood',at(skin(carved(.425,lambda x:.214+0*x,low,.018,.014),(-.44,.08,-.035),(.44,.23,.045),.0042),(0,0,.394)),grain(*WAL,31))
    side=lambda x:.146-.018*np.cos(x/.40*PI*3)**2*np.exp(-(x/.33)**6); g=skin(carved(.394,lambda x:.214+0*x,side,.017),(-.42,.10,-.03),(.42,.23,.03),.0046); [T.add('wood',at(g,(s*.483,0,-.004),(0,90*s,0)),grain(*WAL,33+s)) for s in(-1,1)]
    g=skin(carved(.499,lambda x:.214+0*x,lambda x:.150-.014*np.cos(x/.499*PI*2.5)**2,.017),(-.52,.11,-.03),(.52,.23,.03),.0050); T.add('wood',at(g,(0,0,-.413),(0,180,0)),grain(*WAL,36))
    fz=lambda x:.394+.014*(1-(x/.425)**2)+.0165
    T.add('brass',at(plate(crescent(.0235,40),.0052,.0018),(0,.1580,fz(0)),(0,0,-20)),'dba844')
    for s in(-1,1):
        for x,y,r in((.060,.176,.0110),(.215,.168,.0150),(.300,.180,.0085)): T.add('brass',at(plate(star(r,5,.46),.0044,.0014),(s*x,y,fz(x))),'dba844')
        for k,(x,a) in enumerate(((.105,78),(.150,100))): T.add('wood_light',at(leafy(.044,.018,.25,.26,0,6,9),(s*x,.170,fz(x)-.001),rot(0,0,-s*a)@rot(-90)),grain(*LT,40+k))
        # in front a leg like a paw that stretches, behind one that leans back
        L=chain([(.425,.196,.366),(.452,.160,.396),(.446,.118,.394),(.428,.074,.376),(.426,.046,.376),(.434,.030,.390)],[.044,.047,.036,.0265,.026,.031],30); K=join(.012,L,ell((.4350,.026,.396),(.034,.022,.038))); k=lambda p,K=K:np.maximum(K(p),.020-p[:,1])*.9
        T.add('wood_dark',at(skin(k,(.36,.01,.30),(.52,.26,.46),.0038),k=(s,1,1)),grain(*DK,50+s)); T.add('brass',lathe([(0,0),(.028,0),(.035,.004),(.0375,.012),(.0355,.021),(.031,.0235),(0,.0235)],0,40),'cf983a',(s*.4350,0,.396))
        # leaves cut into the knee
        for q,(a,L_,W_) in enumerate(((-26,.052,.0105),(26,.052,.0105),(0,.074,.0135))):
            lf=soften(np.array(dense([(t*L_,math.sin(t*PI)**.8*W_) for t in np.linspace(0,1,14)]+[(t*L_,-math.sin(t*PI)**.8*W_) for t in np.linspace(1,0,14)[1:-1]],.004)),1); d=V(.62,0,.78); m=sewn(k,tile(lf,lambda v,d_,l,W_=W_:.0042*np.sqrt(np.maximum(1-(1-np.clip(d_/.006,0,1))**2,0))-.0022*np.exp(-(v[:,1]/.0016)**2),.008,(.0012,.0028,.0048),(),(),.002),V(.474,.196,.424),rot(0,38.5,0)@rot(0,0,-90+a),-d); T.add('wood_light',at(m,k=(s,1,1)),grain(*LT,60+q+s))
        T.add('wood_dark',sweep([(s*.385,.200,-.355),(s*.392,.130,-.385),(s*.400,.070,-.420),(s*.4070,.038,-.4465)],lambda t:boxy(.066-.026*t,.066-.026*t,24,4.),24),grain(*DK,54+s)); T.add('brass',sweep([(s*.4065,.044,-.4400),(s*.4085,.036,-.4470),(s*.4140,.010,-.4690),(s*.4150,.0,-.4740)],lambda t:boxy(.049-.006*t,.049-.006*t,24,4.),10),'cf983a')
        # the front of the arm: a post that turns into a scroll around the roll, with pleated cloth and a star in its eye
        C=V(.474,.667); Q=[(.468,.196),(.468,.270),(.462,.350),(.446,.430),(.420,.505),(.386,.580)]; r=lambda a:.1010*(1-.0010*a)-.0114*max(a-2.6,0)
        Q+=[tuple(C+V(-math.cos(a),math.sin(a))*r(a)) for a in np.linspace(.12,8.4,60)]; w=lambda t:.060-.030*float(sm(0,.30,t))-.014*float(sm(.45,1,t))
        def sec(t):
            b=boxy(w(t),.036-.010*float(sm(.5,1,t)),36,4.2); u=np.abs(b[:,0])/w(t); b[:,1]-=(b[:,1]>0)*(.0038*np.exp(-((u-.27)/.060)**2)); return b
        T.add('wood',at(sweep([(a,b,.4270) for a,b in Q],sec,190,(0,0,1)),k=(s,1,1)),grain(*WAL,70+s))
        pl=lambda p,g:p*np.stack([1+0*g,1+0*g,1+0*g],1)+np.stack([0*g,.0030*np.abs(np.sin(g*13))**.7*sm(.012,.06,np.hypot(p[:,0],p[:,2])),0*g],1); T.add('plum',at(lathe([(0,.006),(.030,.006),(.060,.0075),(.086,.005),(.100,-.004),(.100,-.012),(0,-.012)],50,104,pl),(s*.474,.667,.4180),rot(90)),velvet('4c2350','653156',12))
        T.add('brass',at(lathe([(0,.0120),(.012,.0115),(.0185,.0090),(.0215,.0050),(.0250,.0060),(.0275,.0030),(.0275,-.006),(0,-.006)],0,48),(s*.474,.667,.4320),rot(90)),'cf983a'); T.add('brass',at(plate(star(.0150,8,.55),.0045,.0016),(s*.474,.667,.4425)),'edc060')
        for x,y,r in((.466,.245,.0110),(.463,.300,.0080),(.455,.348,.0060)): T.add('brass',at(plate(star(r,5,.46),.0040,.0013),(s*x,y,.4440)),'dba844')
    # nails where the velvet ends
    [nails(both_(arm),[(s*.545,.2270,z) for z in np.linspace(-.375,.365,27)],(-s,0,0)) for s in(-1,1)]
    nails(band,[(x,.2270,.46) for x in np.linspace(-.375,.375,27)],(0,0,-1)); 
    # the outside of the back: a night sky in gold thread, in a frame of nails
    bk=BM@V(0,0,1); B=BM@rot(0,180,0); G=lambda x,y:out_([(x,y,-.12)])[0]
    edge=[(x,float(crown(x))-.040) for x in np.linspace(-.325,.325,25)]; nails(back,[G(*q) for q in edge]+[G(s*.345,y) for s in(-1,1) for y in np.linspace(.415,-.47,31)],bk)
    P=soften(np.array(dense(crescent(.118,80,.82,.40),.006)),2); m=flat_(P,.0065,.012,.014); T.add('amber',sewn(back,m,G(0,.115),B@rot(0,0,-24),bk),thread('e6b253',2))
    S=[(-.020,.150,.030),(.185,.270,.020),(-.200,.255,.024),(-.105,.330,.013),(.080,.345,.017),(.235,.090,.014),(-.235,.060,.013),(.170,-.085,.024),(-.160,-.095,.017),(.010,-.130,.013),(.255,-.205,.012),(-.255,-.215,.018)]
    for i,(x,y,r_) in enumerate(S): T.add('cream' if i%3 else 'amber',sewn(back,flat_(np.array(dense(star(r_,8 if i in(0,2,7) else 5,.42),.004)),.0042,.005,.010),G(-x,y),B@rot(0,0,i*17),bk),thread('ecdcae' if i%3 else 'e6b253',i))
    for a,b in((2,3),(3,4),(4,1),(1,5),(6,8),(8,9),(9,7),(7,10),(8,11)):
        a,b=S[a],S[b]; u=unit(V(b[0]-a[0],b[1]-a[1])); p0,p1=V(a[0],a[1])+u*a[2]*1.35,V(b[0],b[1])-u*b[2]*1.35; L=np.linalg.norm(p1-p0); n=max(2,int(L/.024))
        for j in range(n): q=[G(-(p0+(p1-p0)*(j+t)/n)[0],(p0+(p1-p0)*(j+t)/n)[1]) for t in np.linspace(.16,.84,5)]; T.add('cream',cord(onto(back,q,.0008,bk)[0],.0014,0,6),'cdbb8e')
    # and a vine with stars along the front, under the cushion
    y=lambda x:.2860+.0150*math.sin(x*PI/.105); f0=(0,0,-1); T.add('amber',cord(onto(band,[(x,y(x),.47) for x in np.linspace(-.335,.335,170)],.0010,f0)[0],.0023,0,8),thread(GOLD,3))
    lf=soften(np.array(dense([(L_*.030,W_*.0072) for L_,W_ in [(t,math.sin(t*PI)**.8) for t in np.linspace(0,1,12)]]+[(t*.030,-math.sin(t*PI)**.8*.0072) for t in np.linspace(1,0,12)[1:-1]],.003)),1)
    for i in range(-6,7):
        x=i*.0525
        if i%2: T.add('cream',sewn(band,flat_(np.array(dense(star(.0115,5,.44),.0035)),.0036,.004,.01),(x,.2860-.0175*math.copysign(1,math.sin(x*PI/.105)),.47),np.eye(3)@rot(0,0,i*20),f0),thread('ecdcae',i))
        for k in(-1,1):
            u=x+.0262; a=math.degrees(math.atan(.0150*PI/.105*math.cos(u*PI/.105)))+48*k
            if abs(u)<.33: T.add('sage',sewn(band,flat_(lf,.0034,.004,.01),(u,y(u),.47),rot(0,0,a),f0),thread('8f9c62',i+k))
    place('props/armchair','Visual/Frame','armchair_frame')
def cords():
    T=FINE
    # along the front of the wings, over the top, and down into the arms
    P=[(wc(a)+.012,b,a) for a,b in WP[8:-6]+V(0,.004)]+[(wc(a)+.010,b,a) for a,b in spline([(-.445,1.222),(-.470,1.212),(-.483,1.190),(-.478,1.12),(-.462,1.0),(-.440,.83),(-.428,.74)],40)]; q=even(onto(wing,P,.0030)[0],260)
    # around the back where it meets its frame, and below the rolls of the arms
    under=onto(arm,[(.60,.565,z) for z in np.linspace(-.375,.400,60)],.0030,(-1,0,0))[0]; hem=[(.505,.2130,z) for z in np.linspace(-.40,.39,30)]
    for s in(-1,1): rope_(T,q*V(s,1,1),.0068); rope_(T,under*V(s,1,1),.0060)
    rope_(T,onto(band,[(x,.3215,.47) for x in np.linspace(-.41,.41,60)],.0020,(0,0,-1))[0],.0055)
    place('props/armchair','Visual/Cords','armchair_cords')
# ---- the seat cushion, in its own node, so that it keeps a dent
CX,CZ=.3725,.3900
def plan(x,z,q=7.): return ((np.abs(x)/CX)**q+(np.abs(z-.02)/CZ)**q+1e-12)**(1/q)
def seat(p):
    x,y,z=p.T; k=plan(x,z); e=(k-1)*.36; a=np.arctan2(z-.02,x); r=np.clip(k,0,1.2); h=.058+.0300*np.maximum(1-r**2.6,0)-.0060*np.exp(-((x/.17)**2+((z+.02)/.17)**2))+.0042*np.sin(a*9+2*noise3(p*5,3))*sm(.45,.95,r)*(1-sm(.95,1.1,r))+.0020*(noise3(p*V(16,0,16),4)-.5); e=e+.0045*np.exp(-((y-.082)/.030)**2); return solid(e,np.abs(y-.082)-h,.024)*.85
def cushion():
    T=Shape('armchair_cushion'); T.reach=.06; T.add('plum',skin(seat,(-.40,-.02,-.40),(.40,.19,.44),.0050),velvet('5e2c5a','7a3d66',14))
    place('props/armchair','Visual/Cushion/Model','armchair_cushion')
    C=Shape('cushion_cords'); C.reach=.04; g=np.linspace(0,TAU,1400)[:-1]; c,s=np.cos(g),np.sin(g); k=(np.abs(c)**7+np.abs(s)**7)**(-1/7)
    for y in(.0340,.1300): rope_(C,even(onto(seat,np.column_stack([c*k*CX,np.full(len(g),y),s*k*CZ+.02]),.0026)[0],420,True),.0066,True)
    place('props/armchair','Visual/Cushion/Cords','cushion_cords')
# ---- a pillow with a star, and a knitted throw over one arm
def comforts():
    T=Shape('armchair_comforts'); T.reach=.07; O=V(.165,.655,-.140); M=rot(-22,8,11)@rot(90); R=.150
    fold=lambda g:1/np.maximum(np.abs(np.cos(g)),np.abs(np.sin(g)))**.74; prof=[(0,-.054),(.07,-.052),(.118,-.038),(.147,-.013),(R,0),(.147,.013),(.118,.040),(.07,.057),(0,.061)]
    def pil(q,g): k=fold(g); r=np.hypot(q[:,0],q[:,2]); o=np.stack([q[:,0]*k,q[:,1],q[:,2]*k],1); o[:,1]*=1-.13*np.sin(g*5+1)**2*sm(.07,.16,r); return o
    def put_(q): q.v=q.v@M.T+O; q.n=unit(q.n@M.T); q.axis=M@np.asarray(q.axis,float); return q
    T.add('amber',put_(lathe(prof,80,150,pil)),velvet('bd7c2c','d1933c',21))
    def H(a,b): g=np.arctan2(a,b); r=np.hypot(a,b)/fold(g); return np.interp(r,[0,.07,.118,.147],[.061,.057,.040,.013])*(1-.13*np.sin(g*5+1)**2*sm(.07,.16,r))
    def laid_(P,x,z,h,m,t,a=0,b=.006):
        q=flat_(turned_(P,a,(x,-z)),h,b,.010); v,n=q.v.copy(),q.n.copy(); q.v=np.stack([v[:,0],H(v[:,0],-v[:,1])+v[:,2]+.0010,-v[:,1]],1); q.n=np.stack([n[:,0],n[:,2],-n[:,1]],1); T.add(m,put_(q),t)
    laid_(np.array(dense(star(.066,8,.50),.006)),0,0,.0050,'plum_dark',thread('4a2850',1)); laid_(np.array(dense(star(.047,8,.50),.005)),0,0,.0095,'cream',thread('efe0b4',2)); 
    for x,z in((-.085,-.080),(.085,-.080),(-.085,.080),(.085,.080)): laid_(np.array(dense(star(.0135,5,.45),.004)),x,z,.0036,'cream',thread('efe0b4',3),x*300,.004)
    g=np.linspace(0,TAU,240)[:-1]; [T.add('cream',q,'e2d2a4') for q in laid([O+M@V(math.sin(a)*R*1.012*k,0,math.cos(a)*R*1.012*k) for a,k in zip(g,fold(g))],.0058,.030,True,5,6)]
    for sx in(-1,1):
        for sz in(-1,1):
            q=R*2**.24; p=O+M@V(sx*q*.735,0,sz*q*.735)*1.0; d=unit(M@V(sx,0,sz)*.8+V(0,-.5,.25)); X=stand(d); T.add('cream',ball(.0095,(1,1,1),16,10),'e6d6a8',p+d*.004)
            for i in range(10): a=i*TAU/10; o=X@V(math.cos(a),0,math.sin(a)); T.add('cream',cord([p+d*.008+o*.004,p+d*.022+o*.0085,p+d*.050+o*(.0100+.002*(i%3))],lambda t:.0026*(1-.3*t),7,6),'d8c692' if i%2 else 'e6d6a8')
    # the throw: up the inside, over the roll, down the outside; every stripe a strip of its own
    def path(t):
        c=V(-.461,.660); r=.1135
        if t<.15: return c+V(r,-.085*(1-t/.15))
        if t<.50: a=(t-.15)/.35*PI; return c+V(math.cos(a)*r,math.sin(a)*r)
        u=(t-.50)/.50; return c+V(-r+.010*math.sin(u*2.6),-u*.345)
    def thr(u,t,o):
        p=path(t); d=path(min(t+.004,1))-path(max(t-.004,0)); n=unit(V(d[1],-d[0])); n=-n if n@(p-V(-.461,.60))<0 else n; w=u*2-1; hang=float(sm(.52,1,t)); rib=.0030*abs(math.sin(u*PI*17))**.7+.0014*math.sin(t*190+(PI if int(u*17)%2 else 0)); wave_=(.004+.013*hang)*(.5+.5*math.sin(w*8.2+1.0+t*1.5)); e=min(u,1-u)
        k=.0035+wave_+(o+rib)*float(sm(-.01,.03,e)); q=p+n*k; return V(q[0],q[1],.095+w*(.172-.012*hang)+.014*math.sin(t*3.2))
    bands=[(0,.10,'blanket','51304a','74475f'),(.10,.15,'cream','cdbb90','e2d3aa'),(.15,.27,'amber','b87628','d99a42'),(.27,.32,'cream','cdbb90','e2d3aa'),(.32,.55,'blanket','51304a','74475f'),(.55,.60,'cream','cdbb90','e2d3aa'),(.60,.72,'amber','b87628','d99a42'),(.72,.77,'cream','cdbb90','e2d3aa'),(.77,1,'blanket','51304a','74475f')]
    for i,(a,b,m,h,h2) in enumerate(bands):
        q=sheet(136,max(5,int((b-a)*150)),lambda u,v:thr(u,a+(b-a)*v,.0060),(0,1,0)); mid=q.v.mean(0)-V(-.461,.60,.095); q.n,q.f=(q.n,q.f) if (q.n*(q.v-V(-.461,.58,0))*V(1,1,0)).sum()>0 else (-q.n,q.f[:,::-1]); T.add(m,q,cloth(h,h2,i+80)); T.add(m,Piece(q.v-q.n*.0052,-q.n,q.f[:,::-1],None,q.axis,q.kind),cloth(h,h2,i+90))
    for i in range(21):
        p=thr(.02+.96*i/20,1.,.002); T.add('cream',ball(.0066,(1,1,1),12,8),'e0d0a4',p); [T.add('cream',cord([p,p+V(.001,-.022,j*.004),p+V(.002*((i+j)%3),-.046-.005*(i%2),j*.0055+.002*(i%3-1))],lambda t:.0030-.0008*t,7,6),'d6c698') for j in(-1,1)]
    place('props/armchair','Visual/Comforts','armchair_comforts')
def little():
    # all of it in one coarse mesh, for whoever lives behind the even smaller door (ChairFrame in props/small_home.tscn), where it is as large as a thumbnail
    T=Shape('armchair_little'); T.reach=.09
    for h in Hero.all[:-1]:
        o=V(0,.34,.05) if h.name in('armchair_cushion','cushion_cords') else V(0,0,0)
        for m,ps in h.parts.items():
            if (h is FINE and m=='brass') or (h.name=='armchair_comforts' and m=='cream'): continue        # nails and fringes
            T.parts.setdefault(m,[]).extend(moved(p,o) for p in ps)
def moved(p,o): import copy; q=copy.copy(p); q.v=p.v+o; return q
run('armchair',frame,cords,cushion,comforts,little)
