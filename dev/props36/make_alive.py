# The living, and the skull: cat, toad, raven, skull. Each body is one skin (sdf.py), with fur, feathers or hide.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
WHO=[x for x in os.environ.get('WHO','').split(',') if x]
def want(n): return not WHO or n in WHO
FUR=V(1,.6038,.3419)                    # what materials/fur.tres multiplies by
def rnd(i,s=0): x=np.sin(np.asarray(i,float)*127.1+s*311.7)*43758.5453; return x-np.floor(x)
def tufts(u,s,seed=0):
    # locks of hair lying over each other like shingles. u: which lock, s: how far along; both in locks
    o=0
    for k in(0,.5):
        c=np.floor(u+k); x=u+k-c-.5; t=s+k+rnd(c,seed)*.9; r=np.floor(t); t=t-r; w=.5*np.sqrt(np.clip(1-t**2.2,0,1))+.02; h=(.25+.75*t)*np.clip(1-(x/w)**2,0,1); o=np.maximum(o,h*(.75+.25*rnd(c*7+r,seed+3)))
    return o
def comb(p,flow,fine=62.,long=9.,seed=0):
    # soft clumps of fur along flow, -.5 to .5; the parts of flow count separately, as in the shader
    w=unit(flow)**4; w=w/w.sum(1)[:,None]; o=0
    for k in range(3): s=np.full(3,fine); s[k]=long; o=o+w[:,k]*noise3(p*s,seed+k*3)
    return (1-np.abs(o-.5)*2)**1.5-.6
def onto(f,P,off=0.,it=8):
    P=np.array(P,float)
    for i in range(it): g=grad(f,P,.001); s=(f(P)-off)/np.maximum((g*g).sum(1),.25); P=P-np.clip(s,-.04,.04)[:,None]*unit(g)*np.minimum(np.linalg.norm(g,axis=1),1)[:,None]
    return P
# ---------------------------------------------------------------- the cat
def cat():
    O=lin('d67b2a'); O2=lin('ecab63'); ST=lin('8f3f12'); CR=lin('f6e8cd'); DK=lin('b9601f'); PK=lin('d98a7c')
    def fur_noise(p): return noise3(p*V(70,70,30))-.5
    # -- the body
    core=ell((0,.150,-.045),(.200,.160,.262)); chest=ell((0,.120,.125),(.128,.112,.125)); neck=cap((0,.150,.10),(0,.170,.215),.108,.078)
    hau=mirror(join(.03,ell((.128,.098,-.125),(.096,.100,.140),(0,-10,0)),chain([(.170,.030,-.06),(.186,.026,.0),(.190,.025,.062)],[.034,.029,.026])))
    sho=mirror(ell((.093,.118,.100),(.062,.090,.090)))
    low=join(.05,ell((0,.066,-.03),(.180,.078,.250)),ell((0,.062,.130),(.118,.066,.120)))
    calm=join(.045,core,low,chest,neck,hau,sho)
    def body_uv(p): a=np.arctan2(p[:,0],p[:,1]-.10); return a*11,-p[:,2]*15+np.abs(a)*1.2
    def bf(p):
        d=calm(p)-.0034*comb(p,bflow(p,None))*sm(.012,.06,p[:,1])
        ch=sm(.10,.19,p[:,2])*sm(.135,.06,np.abs(p[:,0])+.4*np.abs(p[:,1]-.12)); d=d-.010*ch*tufts(p[:,0]*34,-p[:,1]*14,5)
        return np.maximum(d,.002-p[:,1])
    def bflow(p,n): s=np.sign(p[:,0])*sm(.02,.12,np.abs(p[:,0])); fr=sm(.10,.20,p[:,2])[:,None]; return mix(np.stack([s*.25,-.35*np.abs(s),-np.ones(len(p))],1),np.tile(V(0,-1,.1),(len(p),1)),fr)
    b=skin(bf,(-.26,-.006,-.34),(.26,.35,.30),.0042,flow=bflow)
    def bpaint(p):
        n=fur_noise(p); a=np.abs(np.arctan2(p[:,0],p[:,1]-.10)); c=mix(O,O2,sm(.6,2.2,a+n*.5)*.85); c=mix(c,DK,sm(.45,.0,a+n*.3)*.45)
        # stripes run down the flanks from a dark line on the back
        w=p[:,2]*33+1.1*np.sin(a*2.3+p[:,2]*9)+n*.9+np.sign(p[:,0])*.35; k=np.abs((w/TAU*1.55)%1-.5)*2; th=.62+.30*sm(.9,2.0,a); st=sm(th,th+.16,k)*sm(2.05,1.5,a+n*.6)*sm(.15,.07,p[:,2]); st=np.maximum(st,sm(.13,.05,a+n*.12)*sm(.16,.05,p[:,2]))
        c=mix(c,ST,st*.82); wh=np.maximum(sm(.105,.165,p[:,2]+n*.03-np.abs(p[:,0])*.55-np.maximum(p[:,1]-.12,0)*.9),sm(.022,.008,p[:,1]+n*.012)); wh=np.maximum(wh,sm(.012,.035,p[:,2]+n*.015)*sm(.13,.16,np.abs(p[:,0]))*sm(.07,.05,p[:,1])); c=mix(c,CR,wh)
        return c/FUR
    T=Hero('cat_body',group='cat_all'); T.put('fur',b,tint=bpaint)
    # -- the head, in its own space
    H=(0,.165,.25)
    base=join(.030,ell((0,.014,-.010),(.098,.086,.088)),mirror(ell((.054,-.020,.018),(.056,.050,.056))),ell((0,-.018,.062),(.040,.032,.040)),ell((0,.040,.045),(.050,.040,.036)))
    muz=join(.010,mirror(ell((.0195,-.034,.088),(.0245,.0195,.0225))),ell((0,-.0525,.080),(.027,.0135,.017)),ell((0,-.016,.086),(.013,.012,.020)))
    calmh=join(.014,base,muz); eye_at=V(.043,.016,.075)
    # the flesh around each eye, and a hole for the ball; the lid (cat_lid) stands out of it. The same places are in props/cat.tscn
    EYE_C=V(.0453,.018,.0783); EYE_R=np.array([[.9396926,0,.3420201],[0,1,0],[-.3420201,0,.9396926]])   # columns: the axes of the right eye
    def at_eye(f): return lambda p: f((p-EYE_C)@EYE_R)
    calmh=join(.010,calmh,mirror(at_eye(ell((0,.001,-.002),(.0300,.0285,.0112)))),mirror(at_eye(ell((0,-.010,-.001),(.0270,.0180,.0125)))))
    calmh=cut(.002,calmh,mirror(at_eye(ell((0,0,0),(.0188,.0172,.0150)))))
    crease=mirror(chain([(0,-.026,.1115),(0,-.040,.112),(.006,-.0465,.1115),(.017,-.0495,.106),(.030,-.046,.096)],.0011)); calmh=cut(.003,calmh,crease)
    ruff=join(.03,mirror(ell((.070,-.034,-.012),(.044,.048,.036),(0,0,20))),ell((0,-.02,-.060),(.088,.078,.050)))
    whole=join(.028,calmh,ruff)
    # ears: a cone pressed flat, hollow in front
    def ear(p):
        q=(p-V(.060,.070,-.012))@rot(-8,24,-17); y=q[:,1]; w=.0425*np.clip(1-(y/.071),0,1)**.72+.0025; d1=np.sqrt((q[:,0])**2+(q[:,2]*1.75)**2)-w; d1=np.maximum(d1*.62,np.maximum(y-.071,-.02-y)); d2=(np.sqrt((q[:,0]*1.03)**2+((q[:,2]-.0135)*1.45)**2)-w*.90)*.62; return -smin(-d1,np.maximum(d2,.012-y),.003) if False else np.maximum(d1,-np.maximum(d2,.008-y))
    ears=mirror(ear)
    def hf(p):
        r=np.hypot(p[:,0],p[:,1]); a=np.arctan2(p[:,0],-p[:,1]); far=sm(.050,-.015,p[:,2]); side=sm(.050,.085,np.abs(p[:,0]))*sm(.03,-.02,p[:,1])
        return whole(p)-.0022*comb(p,hflow(p,None),80,12)*sm(.085,.05,p[:,2])-.011*side*far**.5*tufts(p[:,1]*40+np.abs(p[:,0])*12,np.abs(p[:,0])*20-p[:,2]*9,6)*sm(-.10,-.07,p[:,1])*sm(-.080,-.005,p[:,2])
    def hflow(p,n): return np.stack([p[:,0]*1.0,(p[:,1]+.02)*.8,-.05-.4*np.clip(.08-p[:,2],0,.2)],1)
    def hpaint(p,ear_=False):
        n=fur_noise(p*1.3); x=np.abs(p[:,0]); y=p[:,1]; z=p[:,2]; c=mix(O,O2,sm(.02,-.05,y+n*.02)*.9); c=mix(c,DK,sm(.07,.10,y)*.4)
        # the M on the forehead, lines from the eyes to the cheeks
        def line(P,w): return sm(1.25,.6,chain(P,0.0)(np.stack([x,y,z*0],1))/w+n*.7)
        top=sm(-.03,.02,z); m=line([(.0,.050,0),(.012,.066,0),(.014,.10,0)],.0050); m=np.maximum(m,line([(.024,.048,0),(.030,.062,0),(.030,.10,0)],.0055)); m=np.maximum(m,line([(.048,.045,0),(.053,.062,0),(.060,.082,0)],.005)); m=np.maximum(m*top,sm(.45,.75,np.abs(((x*28+.2)%1)-.5)*2)*sm(.02,-.02,z)*sm(.02,.05,y)*.9)
        ck=np.maximum(line([(.070,.012,0),(.086,.002,0),(.112,-.008,0)],.0052),line([(.066,-.014,0),(.084,-.028,0),(.110,-.036,0)],.0052))*sm(-.055,-.02,z)
        c=mix(c,ST,np.maximum(m,ck)*.82)
        wh=np.maximum(sm(1.12,.90,np.linalg.norm((p-V(0,-.045,.085))/V(.050,.034,.05),axis=1)+n*.25),sm(-.052,-.070,y+n*.02)); wh=np.maximum(wh,sm(.0105,.005,x+n*.004+np.clip(y-.02,0,1)*.25)*sm(.02,.05,z)*sm(.045,.02,y)); c=mix(c,CR,wh)
        # light rims and dark lines around the eyes
        e=np.linalg.norm((np.stack([x,y,z],1)-(eye_at+V(.001,0,.010)))/V(.0190,.0170,.03),axis=1); c=mix(c,CR,sm(1.55,1.30,e+n*.2)*.5*sm(.03,.01,y))
        cr=np.abs(crease(p)); c=mix(c,lin('5b2a22'),sm(.0030,.0006,cr)*.85)
        # rows of whisker roots
        for i in range(3):
            for j in range(3): q=V(.020+.0085*j,-.028-.0065*i-.001*j,.106-.0045*j); c=mix(c,lin('9c6a4a'),sm(.0019,.0009,np.linalg.norm(np.stack([x,y,z],1)-q,axis=1))*.8)
        q=(np.stack([x,y,z],1)-EYE_C)@EYE_R; c=mix(c,lin('241009'),sm(1.09,1.04,np.linalg.norm(q/V(.0188,.0172,.0150),axis=1)))   # inside of the socket
        return c/FUR
    h=skin(hf,(-.135,-.125,-.125),(.135,.125,.13),.0026,flow=hflow); T=Hero('cat_head',H,group='cat_all'); T.put('fur',h,tint=hpaint)
    for k,(nm,s) in enumerate((('cat_ear_l',-1),('cat_ear_r',1))):
        e=skin(lambda p:ear(p*V(s,1,1)),(-.13 if s<0 else .015,.045,-.075),(-.015 if s<0 else .13,.165,.045),.0021,flow=lambda p,n:np.stack([p[:,0]*.3,np.ones(len(p)),p[:,2]*0],1))
        def ep(p,s=s): 
            q=(p*V(s,1,1)-V(.060,.070,-.012))@rot(-8,24,-17); ins=sm(.004,.014,q[:,1])*sm(-.002,.004,q[:,2]*1.0+.004-(np.abs(q[:,0])*.25))*sm(1.0,.80,np.abs(q[:,0])/(.0425*np.clip(1-q[:,1]/.071,0,1)**.72+.002)); c=mix(mix(O,DK,.4),ST,sm(.045,.075,q[:,1])*.8); return mix(c,mix(PK,CR,.35),ins)/FUR
        E=Hero(nm,H,group='cat_ear%d'%k,seen=True); E.put('fur',e,tint=ep); R=rot(-8,24,-17)
        for i in range(9): # long pale hair out of the ear
            u=(i/8-.5)*.046; A=V(.060,.070,-.012)+R@V(u,.004,.0125); B=A+R@V(-u*.35+.004*math.sin(i*2.3),.024+.012*math.sin(i*1.9+1),.0035); E.put('fur',rope([A*V(s,1,1),(A+B)/2*V(s,1,1)+V(0,0,.0025),B*V(s,1,1)],lambda t:.0024*(1-t)**.7+.0002,6),tint=CR/FUR)
    # nose: a small rounded heart
    nose=join(.004,mirror(ell((.0052,-.0165,.1055),(.0062,.0046,.0056))),ell((0,-.0215,.1070),(.0038,.0048,.0046)),ell((0,-.0150,.1040),(.0085,.0036,.0050))); nose=cut(.002,nose,mirror(ell((.0070,-.0195,.1110),(.0022,.0015,.003),(0,0,-25))))
    N=Hero('cat_nose',H,group='cat_nose'); N.put('hide',skin(nose,(-.017,-.032,.09),(.017,-.006,.118),.0009),tint=lambda p:mix(PK,lin('7a3f38'),sm(.110,.1125,p[:,2])*sm(.004,.007,np.abs(p[:,0]))*.5)*1.25)
    W=Hero('cat_whiskers',H,group='cat_w',seen=False)
    for s in(-1,1):
        for i in range(3):
            for j in range(2):
                a=V(.024+.010*j,-.028-.0065*i,.107-.007*j); L=.105-.018*j-.006*i; d=V(1,.30-.24*i,-.10-.42*j); d=unit(d); e=a+d*L; m=(a+e)/2+V(0,.010,.004); W.put('ivory',rope([a*V(s,1,1),m*V(s,1,1),(e+V(0,-.010,-.006))*V(s,1,1)],lambda t:.00085*(1-t)+.00018,10),tint=1.05)
        for i in range(2): a=V(.040+.006*i,.040,.070); W.put('ivory',rope([a*V(s,1,1),(a+V(.014,.024,.010))*V(s,1,1),(a+V(.034,.040,.004))*V(s,1,1)],lambda t:.0007*(1-t)+.00015,8),tint=1.05)
    # eyes: a ball with a painted iris; the slit is a piece of its own, it widens
    def iris(p):
        r=np.hypot(p[:,0],p[:,1])/.0178; a=np.arctan2(p[:,0],p[:,1]); c=mix(lin('b7d24a'),lin('f2b13a'),sm(.30,.70,r+.08*np.sin(a*17))); c=mix(c,lin('8a4a12'),sm(.72,.93,r)); return mix(c,lin('120a08'),sm(.90,.99,r))
    Y=Hero('cat_iris',group='cat_iris',seen=False); Y.put('eye_gloss',ball(.0190,(1,1,1.05),40,28),tint=iris)
    Z=Hero('cat_slit',group='cat_slit',seen=False); Z.put('ink',ball(.0138,(1,1,1),24,14))
    G=Hero('cat_glint',group='cat_glint',seen=False); G.put('cream',ball(.0026,(1,1,.5),14,8),tint=1.9)
    # one lid for each eye, a shell just around the ball. materials/eyelid.gdshader cuts the opening into it
    S=Hero('cat_lid',group='cat_lid',seen=False); S.put('fur',skin(ell((0,0,0),(.0222,.0212,.0165)),(-.024,-.023,-.019),(.024,.023,.019),.0016,flow=lambda p,n:np.tile(V(0,1,0),(len(p),1))),tint=lambda p:(hpaint(EYE_C+p@EYE_R.T)+hpaint(EYE_C+(p*V(-1,1,1))@EYE_R.T))*.5)
    # -- paws
    def paw(at,yaw,leg):
        R=rot(0,yaw,0); s=join(.012,ell((0,.026,.010),(.0350,.0270,.044)),*[ell((x,.0185,z),(.0118,.0165,.0190)) for x,z in((-.0245,.036),(-.0085,.0465),(.0085,.0465),(.0245,.036))]); g=[cap((x,.036,.040),(x*1.25,.006,.066),.0014) for x in(-.0165,0,.0165)]
        def f(p):
            q=(p-V(*at))@R; d=s(q)
            for c in g: d=-smin(-d,c(q),.004)
            d=smin(d,leg(p),.030); return np.maximum(d-.0016*(tufts(q[:,0]*70,q[:,2]*24,4)-.3)*sm(.03,-.01,q[:,2]),.0015-p[:,1])
        return f
    def ppaint(at,yaw): return lambda p:mix(O2,CR,sm(-.045,-.015,((p-V(*at))@rot(0,yaw,0))[:,2]+fur_noise(p)*.03))/FUR
    down=lambda p,n:np.stack([p[:,0]*0,-.4+0*p[:,0],np.ones(len(p))],1)
    a=(-.070,0,.243); f=paw(a,14,cap((-.092,.060,.13),(-.076,.034,.215),.050,.034)); T=Hero('cat_paw_l',group='cat_paws'); T.put('fur',skin(f,(-.15,-.004,.07),(-.02,.12,.325),.0034,flow=down),tint=ppaint(a,14))
    a=(.072,0,.245); f=paw(a,-12,cap((.094,.060,.13),(.078,.034,.215),.050,.034)); T=Hero('cat_paw_r',(.072,.034,.245),group='cat_paws'); q=skin(f,(.02,-.004,.07),(.15,.12,.325),.0034,flow=down); q.tint_=ppaint(a,-12)(q.v); t=q.tint_; q.v=q.v-V(.072,.034,.245); T.put('fur',q,tint=lambda p:t)
    # -- the tail lies around it
    C=np.array([(-.03,.045,.045),(.05,.028,-.030),(.135,.004,-.045),(.215,-.002,.010),(.258,-.004,.105),(.265,-.004,.215),(.245,-.005,.320),(.200,-.006,.410),(.145,-.004,.462)]); P=spline(C,60); rr=lambda t:(.036+.006*math.sin(t*math.pi))*(1-max(0,t-.90)/.10*.62)
    tl=chain(P,rr); cum=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]
    def along(p): d=((p[:,None]-P[None])**2).sum(2); i=d.argmin(1); return cum[i]/cum[-1],i
    tan=unit(np.gradient(P,axis=0))
    def tf(p):
        s,i=along(p); q=p-P[i]; side=np.cross(tan[i],V(0,1,0)); a=np.arctan2(np.einsum('ij,ij->i',q,side),q[:,1]); return np.maximum(tl(p)-.0065*(tufts(a*1.6,s*9,8)-.3)*sm(.03,.2,s),-.0435-p[:,1])
    def tp(p): s,i=along(p); n=fur_noise(p+V(.04,.045,-.27)); c=mix(O,O2,sm(.005,-.03,p[:,1])*.7); k=np.abs((s*9.5+n*.10)%1-.5)*2; c=mix(c,ST,sm(.52,.70,k)*sm(.10,.2,s)*.85); return mix(c,ST,sm(.90,.95,s+n*.04)*.85)/FUR
    T=Hero('cat_tail',(.04,.045,-.27),group='cat_tail',seen=True); T.put('fur',skin(tf,(-.09,-.046,-.11),(.33,.10,.53),.0038,flow=lambda p,n:tan[along(p)[1]]),tint=tp)
    s='props/cat'
    place(s,'Visual/Torso/Body','cat_body',['Visual/Torso/Bib','Visual/Torso/Stripes']); place(s,'Visual/Head/Skull','cat_head',['Visual/Head/Muzzle','Visual/Head/Brow','Visual/Head/InnerEar','Visual/Head/InnerEar2']+['Visual/Head/Whisker%d'%i for i in range(2,7)]); place(s,'Visual/Head/Whisker','cat_whiskers'); place(s,'Visual/Head/Nose','cat_nose'); place(s,'Visual/Head/Ear','cat_ear_l'); place(s,'Visual/Head/Ear2','cat_ear_r'); 
    for e in('Left','Right'): q='Visual/Head/OpenEyes/%sEye'%e; place(s,q+'/Iris','cat_iris',stay=True); place(s,q+'/%sPupil/Slit'%e,'cat_slit',stay=True); place(s,q+'/Glint','cat_glint',stay=True); place(s,q+'/Lid','cat_lid',keep=True)
    place(s,'Visual/TuckedPaw','cat_paw_l',['Visual/TuckedLeg']); place(s,'Visual/Paw/Toes','cat_paw_r',['Visual/Paw/Leg']); place(s,'Visual/Tail/Fur','cat_tail',['Visual/Tail/Rings'])
# ---------------------------------------------------------------- the toad
HIDE=V(.6038,.6038,.3185)               # what materials/hide.tres multiplies by
def toad():
    G1=lin('6f7a37'); G2=lin('4a5226'); G3=lin('93924a'); BE=lin('d9cf9a'); BR=lin('6b4a26'); D=lin('2b2c14')
    rng=np.random.default_rng(5)
    def warts(S,N,near=1.0):
        # little domes scattered over the back; S their places, N their sizes
        S=np.array(S); N=np.array(N)
        def f(p):
            o=np.zeros(len(p))
            for q,r in zip(S,N): d=np.linalg.norm(p-q,axis=1)/r; o=np.maximum(o,np.clip(1-d*d,0,1)**1.5*r*.55)
            return o
        return f
    def skinpaint(p,off,belly,w=None):
        q=p+off; q=q+(np.stack([noise3(q*30,31),noise3(q*30,32),noise3(q*30,33)],1)-.5)*.045; n=noise3(q*32,2)*.6+noise3(q*75,3)*.4; c=mix(G1,G3,sm(.45,.75,noise3(q*14,7))*.7); sp=sm(.56,.64,noise3(q*V(24,24,20),11)); ed=sm(.50,.56,noise3(q*V(24,24,20),11))*(1-sp); c=mix(c,G3*1.15,ed*.5); c=mix(c,G2,sp*.85); c=mix(c,BE*(.85+.3*n)[:,None],belly)
        bs=sm(.62,.70,noise3(q*46,21))*belly*.55; c=mix(c,G1,bs)
        if w is not None: k=sm(.0012,.005,w); c=mix(c,BR*1.25,k*.75*(1-belly))
        return c/HIDE
    B=(0,.395,0)
    # sitting like somebody who has been sitting for years
    trunk=join(.05,ell((0,.140,-.035),(.205,.150,.190)),ell((0,.105,.045),(.180,.112,.135)),ell((0,.215,.005),(.140,.105,.130)))
    thigh=mirror(ell((.182,.078,-.030),(.088,.076,.142),(0,-20,-12)))
    shin=mirror(chain([(.215,.070,.060),(.232,.040,.010),(.222,.020,.070),(.216,.012,.110)],[.045,.032,.022,.016],10))
    foot=mirror(join(.010,*[chain([(.212,.014,.105),(.212+dx*.5,.017,.15),(.212+dx,.010,z)],[.013,.0085,.0075],6) for dx,z in((-.052,.178),(-.014,.205),(.028,.205),(.062,.178))],*[ell((.212+dx,.010,z),(.0115,.0095,.0125)) for dx,z in((-.052,.180),(-.014,.207),(.028,.207),(.062,.180))]))
    arm=mirror(chain([(.140,.165,.090),(.178,.120,.150),(.150,.055,.172),(.128,.020,.196)],[.050,.036,.027,.021],14)); hand=mirror(join(.009,*[chain([(.126,.016,.198),(.126+dx*.5,.018,.198+(z-.198)*.5),(.126+dx,.010,z)],[.014,.0085,.0075],6) for dx,z in((-.046,.220),(-.016,.245),(.018,.245),(.046,.218))],*[ell((.126+dx,.010,z),(.0110,.0092,.0120)) for dx,z in((-.046,.222),(-.016,.247),(.018,.247),(.046,.220))]))
    calm=join(.020,join(.035,trunk,thigh,arm),shin,hand,foot)
    S=[];N=[]
    while len(S)<95:
        a=rng.uniform(-1.7,1.7); z=rng.uniform(-.21,.10); q=onto(calm,[(math.sin(a)*.3,.15+math.cos(a)*.3,z)],0,14)[0]
        if q[1]>.09 and all(np.linalg.norm(q-s)>.016 for s in S): S.append(q); N.append(rng.uniform(.0055,.0135)*(1.25 if q[1]>.2 else .9))
    W=warts(S,N); folds=lambda p:.0035*np.sin(p[:,1]*150+6*np.abs(p[:,0])+2*noise3(p*20))*sm(.05,.09,p[:,2])*sm(.19,.12,p[:,1])*sm(.15,.10,np.abs(p[:,0]))
    f=lambda p:np.maximum(calm(p)-W(p)-folds(p)-.0016*(noise3(p*70)-.5),-.004-p[:,1])
    def belly(p): return sm(.03,.10,p[:,2]+.012*(noise3(p*40)-.5))*sm(.150,.105,np.abs(p[:,0]))*sm(.24,.20,p[:,1])*sm(-.01,.04,p[:,1])
    T=Hero('toad_body',B,group='toad'); T.put('hide',skin(f,(-.31,-.006,-.25),(.31,.35,.25),.0046),tint=lambda p:skinpaint(p,V(*B),belly(p),W(p)))
    # the head: wide, flat, patient
    H=(0,.625,.06); eye=V(.098,.093,.060)
    top=join(.04,ell((0,.024,.008),(.158,.082,.128)),ell((0,.018,.085),(.108,.058,.066)),ell((0,.03,-.05),(.140,.085,.085)))
    chin=ell((0,-.030,.020),(.150,.052,.128))
    sockets=mirror(ell(eye+V(0,-.010,-.008),(.056,.052,.055))); glands=mirror(ell((.112,.050,-.062),(.034,.026,.052),(20,14,-22)))
    hc=join(.022,join(.018,top,chin),sockets,glands)
    def mouth_y(p): a=np.arctan2(p[:,0],p[:,2]+.03); return -.0045+.010*(1-np.cos(a*1.15))-.006*np.exp(-(a/.22)**2)+.012*sm(1.0,1.35,np.abs(a))
    lips=lambda p:.0050*np.exp(-((p[:,1]-mouth_y(p)-.0085)/.0060)**2)*sm(-.04,.02,p[:,2])+.0048*np.exp(-((p[:,1]-mouth_y(p)+.0085)/.0060)**2)*sm(-.04,.02,p[:,2])-.0085*np.exp(-((p[:,1]-mouth_y(p))/.0024)**2)*sm(-.05,.0,p[:,2])
    brow=mirror(chain([(.052,.098,.082),(.084,.133,.062),(.125,.130,.040),(.146,.098,.030)],.0055,14))
    hc2=join(.012,hc,brow); hc3=cut(.008,hc2,mirror(ell(eye+V(.004,.002,.018),(.0415,.0400,.0400))))
    nost=mirror(ell((.022,.032,.146),(.0045,.0032,.009),(0,20,20))); hc3=cut(.004,hc3,nost)
    S=[];N=[]
    while len(S)<44:
        x=rng.uniform(-.15,.15); z=rng.uniform(-.13,.11); q=onto(hc,[(x,.2,z)],0,14)[0]
        if all(np.linalg.norm(q-s)>.014 for s in S) and np.linalg.norm(np.abs(q*V(1,0,0))+q*V(0,1,1)-eye)>.055: S.append(q); N.append(rng.uniform(.0045,.0095))
    WH=warts(S,N); hf=lambda p:hc3(p)-WH(p)-lips(p)-.0014*(noise3(p*80,3)-.5)
    def hb(p): return sm(.004,-.012,p[:,1]-mouth_y(p)+.006*(noise3(p*45)-.5))
    def ht(p): c=skinpaint(p,V(*H),hb(p),WH(p))*HIDE; m=np.exp(-((p[:,1]-mouth_y(p))/.0026)**2)*sm(-.05,.0,p[:,2]); c=mix(c,D,m*.9); q=p.copy(); q[:,0]=np.abs(q[:,0]); e=np.linalg.norm((q-eye-V(.003,.001,.012))/V(.043,.042,.05),axis=1); c=mix(c,D,sm(1.14,1.0,e)*.85); c=mix(c,G3*1.3,sm(1.30,1.18,e)*sm(1.08,1.16,e)*.6); return mix(c,D,sm(.004,-.001,nost(p))*.9)/HIDE
    T=Hero('toad_head',H,group='toad'); T.put('hide',skin(hf,(-.185,-.10,-.16),(.185,.165,.175),.0036),tint=ht)
    # throat, a soft bag
    t=ell((0,-.012,.020),(.102,.074,.080)); T=Hero('toad_throat',(H[0],H[1]-.052,H[2]+.07),group='toad_t',seen=False); T.put('hide',skin(lambda p:t(p)-.0028*np.sin(p[:,1]*170+2.5*noise3(p*18))*sm(.0,.05,p[:,2]),(-.125,-.10,-.08),(.125,.08,.12),.0042),tint=lambda p:mix(BE,G1,sm(.60,.68,noise3(p*46,21))*.4)/HIDE)
    # the line that opens: a dark gap the size of a sigh
    P=np.array([(.146*math.sin(a),0,-.03+.196*math.cos(a)) for a in np.linspace(-1.0,1.0,41)]); P[:,1]=mouth_y(P); Q=onto(hf,P,-.0025,10); Q[:,1]=mouth_y(Q)+.004
    M=Hero('toad_mouth',group='toad_m',seen=False); M.put('ink',rope(Q,lambda t:.0022*math.sin(.12+t*2.9)+.0003))
    def iris(p):
        r=np.hypot(p[:,0]*.92,p[:,1])/.037; a=np.arctan2(p[:,0],p[:,1]); v=noise3(np.stack([np.sin(a)*9,np.cos(a)*9,r*2.5],1),4); c=mix(lin('f0a62c'),lin('c5531a'),sm(.35,1.0,r)); c=mix(c,lin('5a210c'),sm(.52,.70,v)*.65*sm(.2,.5,r)); return mix(c,lin('1a0c06'),sm(.90,1.02,r))
    E=Hero('toad_eye',group='toad_e',seen=False); E.put('eye_gloss',ball(.0405,(1,1,1),40,28),tint=iris)
    P=Hero('toad_pupil',group='toad_p',seen=False); P.put('ink',ball(.0185,(1,1,1),30,18)); g=Hero('toad_glint',group='toad_g',seen=False); g.put('cream',ball(.0045,(1,1,.6),14,8),tint=1.9)
    # lids: half a ball of skin with a thick rim
    L=Hero('toad_lid',group='toad_l',seen=False); l=lambda p:join(.004,lambda q:np.maximum(np.maximum(np.linalg.norm(q,axis=1)-.0462,.0422-np.linalg.norm(q,axis=1)),-q[:,1]),lambda q:np.hypot(np.hypot(q[:,0],q[:,2])-.0442,q[:,1]-.001)-.0030)(p); L.put('hide',skin(l,(-.052,-.006,-.052),(.052,.052,.052),.0026),tint=lambda p:mix(skinpaint(p,V(.1,.7,.1),0*p[:,0])*HIDE,G3*1.2,sm(.008,.002,p[:,1])*.6)/HIDE)
    s='props/toad'; h='Visual/Head/'; place(s,'Visual/Torso/Body','toad_body',['Visual/Torso/Belly','Visual/Torso/Warts']); place(s,h+'Skull','toad_head',[h+'Chin',h+'Nostril',h+'Nostril2']); place(s,h+'Sac/Throat','toad_throat'); place(s,h+'Lip/Line','toad_mouth')
    for k in('','2'): place(s,h+'Eye'+k,'toad_eye',stay=True); place(s,h+'Pupil'+k,'toad_pupil',stay=True); place(s,h+'Glint'+k,'toad_glint',stay=True)
    place(s,h+'LeftLid/Skin','toad_lid'); place(s,h+'RightLid/Skin','toad_lid')
# ---------------------------------------------------------------- the skull
IV=V(.8879,.7874,.6038)
def skull():
    H=(0,.112,0); BO=lin('dccba0'); LT=lin('efe4c4'); DK=lin('6a4a2a'); BL=lin('1c130f'); TO=lin('e8d9b0')
    # a real one, a little friendlier than that: braincase, brow, cheekbones, a small jaw
    case=join(.03,ell((0,.112,-.022),(.089,.076,.103)),ell((0,.114,.020),(.078,.066,.074)),ell((0,.090,-.060),(.078,.066,.068)))
    temple=mirror(ell((.104,.078,.030),(.022,.040,.042),(0,-12,0)))
    face=join(.018,ell((0,.050,.052),(.051,.046,.046)),ell((0,.022,.062),(.041,.026,.037)),mirror(ell((.056,.045,.062),(.024,.017,.024),(0,-30,0))))
    brow=mirror(chain([(.007,.088,.096),(.034,.1010,.094),(.062,.0950,.078),(.074,.074,.064)],[.008,.0095,.0085,.0080],14))
    arch=mirror(chain([(.066,.048,.062),(.088,.049,.036),(.093,.052,.006),(.086,.056,-.018)],[.0105,.0068,.0062,.0085],14)); mast=mirror(ell((.058,.030,-.030),(.013,.024,.017)))
    bone=join(.014,cut(.022,join(.022,case,face),temple),brow); bone=join(.007,bone,arch,mast)
    orb=mirror(join(.012,ell((.0385,.071,.088),(.0265,.0225,.036),(0,14,-8)),ell((.044,.064,.098),(.0205,.0195,.032),(0,14,-14))))
    nose=join(.004,mirror(chain([(.0030,.054,.098),(.0100,.037,.098),(.0085,.030,.096)],[.0042,.0095,.0070],8)))
    bone=cut(.0065,bone,orb); bone=cut(.0035,bone,nose); bone=join(.004,bone,cap((0,.050,.080),(0,.026,.090),.0014,.0011)); bone=cut(.010,bone,mirror(ell((.050,.020,.052),(.013,.020,.026)))); bone=cut(.012,bone,ell((0,-.004,-.02),(.040,.018,.055)))
    nb=join(.005,cap((0,.086,.092),(0,.060,.1035),.0085,.0068)); bone=join(.007,bone,cut(.003,nb,nose))
    # sutures and one old crack
    def seam(P,w=.0009,d=.0016): c=chain(onto(bone,P,0,10),.0); return lambda p:d*np.exp(-(c(p)/w)**2)
    zig=lambda A,B,n,a,k=0:[tuple(V(*A)*(1-t)+V(*B)*t+V(math.sin(i*2.3+k)*a*(i%2*2-1),0,math.cos(i*1.7+k)*a*.6)) for i,t in enumerate(np.linspace(0,1,n))]
    sm1=seam(zig((-.085,.12,.012),(0,.21,.020),22,.0022)+zig((0,.21,.020),(.085,.12,.012),22,.0022,1)); sm2=seam(zig((0,.205,.016),(0,.150,-.13),30,.0024,2)); ck=seam([(.022,.112,.100),(.026,.128,.092),(.021,.139,.084),(.030,.152,.072),(.027,.162,.060),(.036,.170,.046)],.0010,.0030); ck2=seam([(.021,.139,.084),(.012,.147,.080),(.010,.156,.074)],.0008,.0022); seams=lambda p:np.maximum(np.maximum(sm1(p),sm2(p)),np.maximum(ck(p),ck2(p)))
    f=lambda p:bone(p)+seams(p)-.0009*(noise3(p*90)-.5)-.0012*(noise3(p*34,5)-.5)
    def tint(p,low=0):
        n=noise3(p*30,3); c=mix(BO,LT,sm(.10,.19,p[:,1]+(n-.5)*.06)*.8); c=mix(c,DK,sm(.60,.85,noise3(p*V(26,20,26),9))*.28); c=mix(c,DK,sm(.055,.0,p[:,1]+(n-.5)*.03)*.38); c=mix(c,DK*.5,np.clip(seams(p)/.0016,0,1)*.85); dk=np.maximum(sm(.0045,.0015,np.abs(orb(p)))*sm(.095,.070,p[:,2])*sm(.03,.04,p[:,1]),sm(.004,.001,np.abs(nose(p)))*sm(.0975,.0895,p[:,2])); return mix(c,BL,dk*.985)/IV
    T=Hero('skull_bone',H,group='skull'); T.put('ivory',skin(f,(-.11,-.03,-.14),(.11,.21,.14),.0026),tint=tint)
    def tooth(T,x,y,z,yaw,w,h,down,root=.4):
        # a crown that widens to its edge, a neck, a little off its place
        s=join(.0015,ell((0,-h*.32,0),(w*.50,h*.42,w*.40)),ell((0,h*.10,-.0004),(w*.38,h*.52,w*.34))); s2=both(.0012,s,lambda p:-(p[:,1]+h*.60)); R=rot(-5 if down else 5,yaw,(math.sin(x*900)*3)); q=skin(s2,(-w,-h,-w),(w,h,w),.0009,1)
        if not down: q=Piece(q.v*V(1,-1,1),q.n*V(1,-1,1),q.f[:,::-1],None,q.axis,'skin')
        T.put('ivory',q,(x,y,z),R,tint=lambda p,k=1 if down else -1:mix(TO,DK*1.6,sm(-.1*h,h*.55,p[:,1]*k)*.75)/IV*(.93+.12*rnd(x*77)))
    for i in range(10):
        a=(i-4.5)*.225; w=[.0104,.0090,.0092,.0098,.0098][int(abs(i-4.5)-.5)]; tooth(T,math.sin(a)*.0420,.0015-.0010*abs(i-4.5)*.3,.0655+math.cos(a)*.0345,math.degrees(a),w,.0165-.0007*abs(i-4.5),True)
    J=(0,.134,-.012); E=V(0,-.022,.012) # jaw space
    body=join(.010,chain([(-.052,-.026,.028),(-.040,-.046,.066),(-.021,-.053,.092),(0,-.054,.099),(.021,-.053,.092),(.040,-.046,.066),(.052,-.026,.028)],[.0100,.0112,.0118,.0122,.0118,.0112,.0100],30),mirror(chain([(.052,-.028,.030),(.057,-.012,.008),(.062,.014,.004)],[.0105,.0085,.0058],10)),ell((0,-.056,.103),(.0165,.0115,.0095)),chain([(math.sin(a)*.036,-.036,.064+math.cos(a)*.033) for a in np.linspace(-1.1,1.1,12)],.0072),mirror(ell((.056,-.018,.016),(.0055,.014,.014))))
    jf=lambda p:body(p)-.0010*(noise3(p*60,6)-.5); T=Hero('skull_jaw',J,group='skull'); T.put('ivory',skin(jf,(-.085,-.08,-.03),(.085,.03,.125),.0027),tint=lambda p:tint(p-E+V(0,0,0)+V(0,.01,0)))
    for i in range(10):
        a=(i-4.5)*.215; tooth(T,math.sin(a)*.0355,-.0235-.0002*abs(i-4.5),.0665+math.cos(a)*.0325,math.degrees(a),[.0074,.0076,.0086,.0088,.0090][int(abs(i-4.5)-.5)],.0135,False)
    # the candle has been burning on it for years
    W=Hero('skull_wax',H,group='skull'); top=join(.004,cap((.012,.180,-.020),(.0135,.226,-.020),.0235,.0205),ell((.012,.190,-.020),(.040,.010,.036)))
    drips=[chain(onto(bone,[(.012+math.sin(a)*r,.24,-.02+math.cos(a)*r) if r<.055 else (.012+math.sin(a)*r,.24-(r-.055)*1.2,-.02+math.cos(a)*r) for r in np.linspace(.018,L,9)],.0015,12),lambda t,k=k:.0052+k*.0006-.0014*t+.0034*math.exp(-((t-1)/.10)**2)) for k,(a,L) in enumerate(((.5,.062),(1.5,.078),(2.4,.050),(3.5,.082),(4.6,.055),(5.5,.068)))]
    side=[chain([(.0125+math.sin(a)*.0215,y0,-.02+math.cos(a)*.0215),(.012+math.sin(a)*.0235,.190,-.02+math.cos(a)*.0235)],[.0042,.0050]) for a,y0 in((.2,.216),(1.3,.208),(2.9,.222),(4.2,.212),(5.2,.220))]
    wx=join(.006,top,*drips,*side); wx=cut(.004,wx,ell((.0135,.2430,-.020),(.0145,.0125,.0145))); W.put('wax',skin(lambda p:wx(p),(-.10,.08,-.13),(.12,.24,.09),.0026),tint=lambda p:.9+.35*sm(.19,.225,p[:,1])); W.put('ink',rope([(.0135,.222,-.020),(.0140,.232,-.0195),(.0155,.240,-.0190)],.0014,6))
    s='props/skull'; h='Visual/Head/'; place(s,h+'Cranium','skull_bone',[h+'Sockets']+[h+'Tooth'+k for k in('','2','3','4','5','6','7')]); place(s,h+'Jaw/Mandible','skull_jaw',[h+'Jaw/Tooth'+k for k in('','2','3','4','5','6')]); place(s,h+'Candle','skull_wax',[h+'Wick',h+'Drips'])
# ---------------------------------------------------------------- the raven
FE=V(.1470,.1470,.2140)                 # what materials/feather.tres multiplies by
def quill(T,base,way,up,L,W,tint=1.,curl=.12,point=.55,nu=9,nv=4,sag=0.,thick=.0006,vane=1.,mat='feather'):
    # one feather: from its root along way, lying with its back to up. Two-sided, with a shaft
    way=unit(V(*way)); up=V(*up); up=unit(up-way*(up@way)); side=np.cross(up,way); g=np.linspace(0,1,nu+1); h=np.linspace(-1,1,nv+1); P=[]; C=[]
    for u in g:
        w=W*.5*min(1,(u/.16+.18))*np.sqrt(max(0,1-max(0,(u-point)/(1-point))**2.2)); c=V(*base)+way*(u*L)-up*(curl*L*(u*u))+V(0,-sag*u*u*L,0)
        for v in h: P.append(c+side*(v*w*(vane if v<0 else 2-vane))-up*(.28*w*v*v)+up*thick*(1 if abs(v)<.1 else 0)); C.append((1.35 if abs(v)<.1 else .72+.62*abs(v)**2.2)*(1+.35*sm(.8,1,u)))
    v=np.array(P); I=np.arange(len(v)).reshape(nu+1,nv+1); q=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); f=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); n=normals(v,f)
    if (n@up).sum()<0: n=-n; f2=f
    else: f2=f[:,::-1]
    m=len(v); p=Piece(np.concatenate([v+up*thick*.5,v-up*thick*.5]),np.concatenate([n,-n]),np.concatenate([f2,f2[:,::-1]+m]),None,way,'skin'); lay=np.tile(way,(m*2,1)); barb=np.concatenate([np.repeat(way[None],m,0)+side*np.tile(h,nu+1)[:,None]*.8]*2); p.lay=unit(barb)
    T.put(mat,p,tint=np.outer(np.array(C*2)*tint,V(1,1,1)))
def raven():
    K=lin('1c1b24')/FE; hz=lambda p:np.tile(K,(len(p),1)); rng=np.random.default_rng(8); M=V(0,1.478,0)
    dk=float(K.mean())
    body=join(.035,ell((0,.150,-.030),(.066,.074,.120),(-28,0,0)),ell((0,.182,.040),(.054,.062,.060)),cap((0,.205,.050),(0,.255,.078),.050,.040),ell((0,.105,-.110),(.036,.030,.075),(-14,0,0)))
    thigh=mirror(chain([(.034,.115,-.002),(.036,.080,.004),(.034,.050,.004)],[.030,.024,.0095],8)); all_=join(.018,body,thigh)
    T=Hero('raven_body',M,group='raven'); T.put('feather',skin(all_,(-.09,.03,-.21),(.09,.32,.14),.0055,flow=lambda p,n:np.tile(V(0,-.35,-1),(len(p),1))),tint=lambda p:hz(p)*.8)
    def lay_on(T,f,rows,L,W,flow,lift=.004,off=V(0,0,0),t=1.,curl=.05,point=.5):
        # overlapping rows: (middle, radius vector pair, how many, from angle, to angle)
        for c,a,b,n,g0,g1 in rows:
            for i in range(n):
                g=g0+(g1-g0)*(i+rng.uniform(-.18,.18))/(max(n-1,1)); P=onto(f,[V(*c)+V(*a)*math.sin(g)*.14+V(*b)*math.cos(g)*.14],0,16); nn=unit(grad(f,P,.002))[0]; w=V(*flow(P[0])); w=w-nn*(w@nn); w=unit(w+rng.normal(0,.05,3)); quill(T,P[0]+nn*.0008,w+nn*.13,nn,L*rng.uniform(.88,1.12),W*rng.uniform(.9,1.1),dk*t*rng.uniform(.75,1.45),curl,point,6,4)
    X=V(1,0,0); U=V(0,.88,-.47)
    back=[((0,.215-.0155*k,.070-.030*k),X,U,9+(k%2),-1.5,1.5) for k in range(7)][::-1]
    lay_on(T,body,back,.050,.030,lambda p:V(p[0]*.4,-.45,-1))
    chest=[((0,.247-.022*k,.055-.012*k),X,V(0,-.25,1),11+(k%2),-1.8,1.8) for k in range(8)][::-1]
    lay_on(T,body,chest,.044,.027,lambda p:V(p[0]*.6,-1,-.25))
    for s in(-1,1): lay_on(T,thigh,[((s*.034,.108-.013*k,.002),X,V(0,0,1),7,0,TAU*.86) for k in range(4)][::-1],.034,.018,lambda p:V(0,-1,-.15))
    # legs: scales, knuckles, claws around the bar
    F=Hero('raven_legs',M,group='raven'); D=lin('1b1a20')/.06
    for s in(-1,1):
        x=s*.034; F.put('horn',rope(spline([(x,.060,.004),(x,.034,.002),(x,.010,.003)],22),lambda t:.0046+.0006*math.sin(t*66)))
        for dx,z1 in((-.016,.034),(0,.042),(.016,.034),(0,-.030)):
            sg=1 if z1>0 else -1; q=chain([(x,.006,.003),(x+dx*.5,.0085,.003+z1*.45),(x+dx,.0015,.003+z1*.85),(x+dx*1.08,-.010,.003+z1*1.0)],[.0052,.0050,.0044,.0034],14); F.put('horn',skin(lambda p:q(p)-.0007*np.sin(p[:,2]*950),(x-.028,-.018,-.042),(x+.028,.018,.056),.0016,1)); F.put('ink',rope([(x+dx*1.08,-.009,.003+z1),(x+dx*1.12,-.017,.003+z1*1.02),(x+dx*1.12,-.023,.003+z1*.90)],lambda t:.0028*(1-t)+.0003,7))
    # tail: a wedge, the middle feathers longest and on top
    A=Hero('raven_tail',M,group='raven')
    for k in(5,4,3,2,1,0):
        for s in((-1,1) if k else (1,)): quill(A,(s*.0055*k,.092-.0022*k,-.135),(s*.075*k,-.20,-1),(s*.03*k,1,-.1),.185-.011*k,.030,dk*(1.25 if k%2 else .95),.02,.80,10,4)
    # folded wings: small feathers at the shoulder, longer ones below them, long flight feathers crossing over the tail
    G=Hero('raven_folded',M,group='raven'); 
    wing=mirror(join(.02,ell((.058,.178,.012),(.022,.040,.052),(-30,0,8)),ell((.060,.142,-.062),(.017,.042,.090),(-22,0,6))))
    G.put('feather',skin(wing,(-.09,.08,-.17),(.09,.235,.08),.005,flow=lambda p,n:np.tile(V(0,-.4,-1),(len(p),1))),tint=lambda p:hz(p)*.8)
    for s in(-1,1):
        for k in range(9): quill(G,(s*(.071-.0012*k),.128+.0045*k,-.055-.004*k),(-s*(.10+.018*k),-.26-.012*k,-1),(s,.35+.10*k,.0),.155+.0085*k,.024,dk*(1.3 if k%2 else .9),.0,.82,10,4)
        for k in range(8): quill(G,(s*(.076-.0010*k),.120+.010*k,-.020-.002*k),(-s*.04,-.34,-1),(s,.25+.10*k,0),.085,.026,dk*(1.0 if k%2 else 1.4),.02,.7,7,4)
        for r in range(4):
            for k in range(6): P=onto(wing,[(s*.10,.130+.0135*k+.006*(r%2),-.030+.022*r-.004*k)],0,14); nn=unit(grad(wing,P,.002))[0]; quill(G,P[0]+nn*.0012,V(-s*.02,-.40,-1)+nn*.12,nn,.046-.005*r,.024-.0015*r,dk*rng.uniform(.8,1.5),.04,.55,6,4)
    # open wings
    for s,nm in((1,'raven_wing_r'),(-1,'raven_wing_l')):
        Z=Hero(nm,(s*.052,1.478+.185,.02),group='wing'+nm,seen=True); m=V(s,1,1)
        arm=join(.02,chain([(0,0,.0),(.10,.016,.030),(.215,.020,.052),(.33,.012,.034),(.40,.006,.012)],[.026,.0215,.0165,.010,.005],16)); q=skin(lambda p:arm(p*m),(min(0,s*.43)-.03,-.04,-.04),(max(0,s*.43)+.03,.05,.09),.006,flow=lambda p,n:np.tile(V(s*.6,0,-.8),(len(p),1))); Z.put('feather',q,tint=lambda p:hz(p)*.8)
        for k in range(10): # hand
            t=k/9; a=math.radians(78-t*74); b=spline([(.395,.006,.014),(.34,.011,.030),(.225,.018,.045)],9)[k]; quill(Z,b*m,(s*math.sin(a),-.03,-math.cos(a)),(0,1,0),[.150,.185,.210,.222,.222,.212,.198,.186,.176,.168][k],.034,dk*(1.3 if k%2 else .9),-.10*(1-t),.84,11,4,vane=.8 if s>0 else 1.2)
        for k in range(10): x=.215-.0215*k; quill(Z,V(x,.017,.040-.0035*k)*m,(s*.03*(5-k)*.5,-.03,-1),(0,1,0),.160-.0035*k,.036,dk*(.9 if k%2 else 1.3),.02,.80,9,4)
        for r,(L,W,back_) in enumerate(((.088,.030,.012),(.055,.026,.030))):
            for up in(1,-1):
                for k in range(15): x=.37-.0245*k; P=onto(arm,[(max(x,.0),.05*up,back_+.02*min(1,x/.2))],.0,12)[0]; quill(Z,(P+V(0,.0015*up,0))*m,(s*(.35 if x>.22 else .08),-.04*up,-1),(0,up,0),L,W,dk*rng.uniform(.85,1.45)*(1 if up>0 else .8),.03,.6,6,4)
    # head: shaggy at the throat, bristles over a beak that means it
    H=(0,1.478+.262,.085); hb=join(.020,ell((0,.014,.000),(.0355,.0345,.044)),ell((0,.008,.034),(.022,.021,.024)),cap((0,-.004,-.012),(0,-.050,-.026),.034,.043)); cheek=mirror(ell((.017,.012,.030),(.0155,.020,.020))); brow=mirror(chain([(.015,.032,.050),(.0225,.034,.034),(.024,.031,.016)],.0026,8)); hs=cut(.0025,join(.012,hb,cheek,brow),mirror(ell((.0335,.022,.034),(.0060,.0086,.0092))))
    C=Hero('raven_head',H,group='raven',seen=True); C.put('feather',skin(hs,(-.06,-.10,-.08),(.06,.06,.07),.0032,flow=lambda p,n:np.stack([p[:,0]*.5,-.5-0*p[:,0],-1+0*p[:,0]],1)),tint=lambda p:hz(p)*.9)
    lay_on(C,hs,[((0,.012-.013*k,-.002-.004*k),X,V(0,.72,-.69),8+k,-1.75,1.75) for k in range(6)][::-1],.034,.019,lambda p:V(p[0]*1.2,-.55,-1),t=1.05)
    lay_on(C,hs,[((0,-.014-.012*k,-.004*k),X,V(0,0,1),13+(k%2),-1.75,1.75) for k in range(7)][::-1],.044,.0115,lambda p:V(p[0]*1.1,-1,.10),t=1.15,curl=-.10,point=.25)
    for k in range(11): a=(k-5)*.27; quill(C,(math.sin(a)*.0165,.012+math.cos(a)*.0155,.040),(math.sin(a)*.10,.02*math.cos(a),1),(math.sin(a),math.cos(a),.15),.030,.0068,dk*1.3,.05,.3,5,2)
    prof=[(.0,.0165,.0155),(.25,.0160,.0145),(.5,.0135,.0115),(.75,.0100,.0080),(.92,.0060,.0048),(1,.0012,.0010)]
    def beak(up):
        rows=[]; g=np.arange(24)/24*TAU
        for u in np.linspace(0,1,18):
            h=np.interp(u,[a for a,_,_ in prof],[b for _,b,_ in prof]); w=np.interp(u,[a for a,_,_ in prof],[c for _,_,c in prof]); cy=.0135-.016*u**2.4; z=.040+.090*u-.004*u**8; y=np.cos(g)*h*(1 if up else .55); y=np.where(y<0,y*(.32 if up else 1),y*(1 if up else .25))
            if not up: cy=-.0002-.0035*u; z=(.092*u*.90)-.004; w*=.82
            q=np.stack([np.sin(g)*w*np.where(np.cos(g)>0,1-.35*np.cos(g),1),cy+y,np.full(24,z)],1); rows.append(q)
        p=turned([rows[0].mean(0)[None]]+rows+[rows[-1].mean(0)[None]],.3,V(0,0,1)); return p
    B=Hero('raven_beak',H,group='raven'); B.put('horn',beak(True),tint=lambda p:.85+.5*sm(.09,.13,p[:,2])); 
    J=Hero('raven_jaw',(H[0],H[1]+.002,H[2]+.046),group='raven'); J.put('horn',beak(False))
    Y=Hero('raven_eye',group='re',seen=False); Y.put('eye_gloss',ball(.0082,(1,1,1),24,16),tint=lambda p:mix(lin('9a5a20'),lin('2a1408'),sm(.45,.95,np.hypot(p[:,1],p[:,2])/.0082)))
    Pp=Hero('raven_pupil',group='rp',seen=False); Pp.put('eye_gloss',ball(.0048,(1,1,1),18,12),tint=.015); Pp.put('cream',ball(.0013,(1,1,1),10,6),(0,.0036,.0034),tint=1.9)
    L=Hero('raven_lost',group='rl',seen=False); quill(L,(0,0,-.10),(0,.0,1),(0,1,0),.20,.034,dk*1.5,.03,.75,14,6); L.put('ivory',rope([(0,.0008,-.118),(0,.0010,-.05),(0,.0002,.09)],lambda t:.0016*(1-t)+.0003,10))
    s='props/raven_perch'; m='Raven/Model/'; place(s,m+'Body','raven_body',[m+'Hackles']); place(s,m+'Leg','raven_legs',[m+'Leg2']+[m+'Toe'+k for k in('','2','3','4','5','6')]); place(s,m+'TailFeather','raven_tail',[m+'TailFeather%d'%k for k in(2,3,4,5)]); place(s,m+'FoldedWings/Shoulder','raven_folded',[m+'FoldedWings/'+k for k in('Feathers','Shoulder2','Feathers2')]); place(s,m+'LeftWing/Span','raven_wing_l'); place(s,m+'RightWing/Span','raven_wing_r')
    h=m+'Head/'; place(s,h+'Skull','raven_head'); place(s,h+'UpperBeak','raven_beak'); place(s,h+'LowerBeak/Mandible','raven_jaw'); place(s,'Visual/Feather','raven_lost',stay=True)
    for k in('','2'): place(s,h+'Eye'+k,'raven_eye',stay=True); place(s,h+'Pupil'+k,'raven_pupil',stay=True)
if __name__=='__main__':
    for n in('cat','toad','skull','raven'):
        if want(n) and n in globals(): globals()[n]()
    finish('alive')
