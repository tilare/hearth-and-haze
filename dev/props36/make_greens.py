# What grows on the balcony and what hangs from the beams: lemon tree, flower boxes, ferns, bundles of herbs, garlic, the bat, fallen leaves.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
rng=np.random.default_rng(86)
def face(d,up=(0,1,0),roll=0.):
    # turns +Z to d and +Y as far up as it goes
    z=unit(V(*d)); x=np.cross(V(*up),z); x=unit(x) if np.linalg.norm(x)>1e-4 else V(1,0,0); y=np.cross(z,x); return np.stack([x,y,z],1)@rot(0,0,roll)
def put_leaf(T,p,d,L,W,h,h2,curl=.6,mat='leaf',nu=4,nv=6,roll=0.,fold=.25,wavy=.04,up=(0,1,0),n=5,dry=0.,shape=None): T.add(mat,leafy(L,W,curl,fold,wavy,nu,nv,shape,0,0,rng.uniform(0,6)),veins(h,h2,W,L,n,int(rng.integers(99)),dry),p,face(d,up,roll))
def vary(h,k=.12): c=col(h)*(1+rng.uniform(-k,k,3)*.5+rng.uniform(-k,k)); c=np.clip(c,0,1); s=np.where(c<=.0031308,c*12.92,1.055*c**(1/2.4)-.055); return '%02x%02x%02x'%tuple(int(x*255) for x in s)
def lemon_tree():
    T=Shape('lemon_tree'); place('room/balcony','LemonTree','lemon_tree',stay=True); O=V(2.45,0,-6.10); n=16
    R=lambda y:.186+.050*(y/.34); st=lambda q,g:q*np.stack([1-.012*sm(.84,1,np.abs(((g*n/TAU)%1)-.5)*2)]*3,1)*V(1,0,1)+q*V(0,1,0)
    T.add('wood',lathe([(0,.012),(.176,.012),(.184,0)]+[(R(y)+.006*math.sin(y/.34*PI),y) for y in np.linspace(.006,.335,20)]+[(.232,.342),(.212,.342),(.206,.300),(0,.300)],0,160,st),lambda p:mix(flatc(p,'6b4630'),flatc(p,'9a6c46'),noise3(p*V(26,5,26)+np.floor(np.arctan2(p[:,0]-O[0],p[:,2]-O[2])*n/TAU)[:,None]*3.1))*(.8+.35*noise3(p*V(160,16,160)))[:,None],O)
    for y in(.070,.272): T.add('iron',lathe([(R(y)+.004,y-.014),(R(y)+.0115,y-.012),(R(y)+.0145,y),(R(y)+.0115,y+.012),(R(y)+.004,y+.014)],0,72),'6a5a58',O,g=.6,sc=40); [T.add('iron',ball(.0060,seg=12,rings=8),'8a7a74',O+V(math.sin(a)*(R(y)+.0135),y,math.cos(a)*(R(y)+.0135))) for a in(2.2,2.34,5.3,5.44)]
    T.add('ink',lathe([(0,.322),(.12,.318),(.206,.306)],10,40,lambda q,g:q+np.stack([0*g,.008*np.sin(q[:,0]*60)*np.sin(q[:,2]*55),0*g],1)),'4a3428',O,g=.6,sc=60)
    for i in range(9): a,r=rng.uniform(0,TAU),rng.uniform(.06,.18); T.add('stone_light',stone((.022,.016,.020),i,4,.8,1),'9a9290',O+V(math.sin(a)*r,.322,math.cos(a)*r))
    trunk=[O+V(0,.30,0),O+V(-.012,.42,.008),O+V(.016,.54,-.006),O+V(.004,.66,.004),O+V(.022,.76,0)]; bark=dict(g=.55,sc=70); T.add('wood_dark',cord(trunk,lambda t:.0230-.0095*t+.008*(1-t)**6,30,14),'6d5040',**bark)
    C=O+V(.026,.935,0); tips=[]
    for i in range(13):
        a=i*2.399; y=1-(i+.5)/13*1.55; r=math.sqrt(max(0,1-y*y)); d=V(math.cos(a)*r,y*.95,math.sin(a)*r); s=V(*spline(trunk,30)[int(20+9*min(1,(y+1)/1.6))]); e=C+d*V(.185,.200,.185)*rng.uniform(.85,1.05); m=(s+e)/2+V(0,.025,0); T.add('wood_dark',cord([s,m,e],lambda t:.0088*(1-t)+.0022,14,8),'6d5040',**bark); tips.append((s,m,e))
    lem=0
    for i,(s,m,e) in enumerate(tips):
        P=spline([s,m,e],24); 
        for j in range(8,24):
            q=P[j]; out=unit(q-C+V(0,.02,0)); 
            for k in range(2 if j<18 else 3):
                sd=unit(np.cross(P[min(j+1,23)]-P[j-1],rng.normal(size=3))); d=unit(sd*.9+out*.75+unit(P[min(j+1,23)]-P[j-1])*.5); L=rng.uniform(.050,.074); c=vary(('4d7a38','5f8f40','3f6a34','76a04a')[int(rng.integers(4))],.10)
                put_leaf(T,q+d*.004,d,L,L*.42,c,vary('a9c46c',.08),rng.uniform(.3,1.1),'leaf',4,6,up=out+V(0,.5,0),n=5)
        if i%2==0 or i in(3,9):
            o=e+unit(e-C)*.012; o[1]-=.052; lem+=1; h='e8b92e' if lem!=4 else 'a9b23c'; T.add('wood_dark',cord([e,(e+o)/2+V(0,.010,0),o+V(0,.030,0)],.0021,8,6),'6d7a40'); R0=rot(rng.uniform(-14,14),0,rng.uniform(-14,14))
            T.add('amber',lathe([(0,-.0465),(.0050,-.0440),(.0085,-.0385),(.0190,-.0290),(.0275,-.0100),(.0275,.0080),(.0200,.0245),(.0080,.0310),(.0040,.0325),(0,.0320)],40,32,lambda q,g:q*(1+.012*np.sin(g*5+q[:,1]*90))[:,None]),lambda p,h=h:mix(flatc(p,h),flatc(p,'f6d85a'),noise3(p*60))*(.86+.24*noise3(p*520))[:,None],o,R0); T.add('leaf',plate(star(.0080,5,.55),.0018,.0006),'6f8f40',o+R0@V(0,.0305,0),R0@rot(-90,0,0))
        elif i%2: 
            for k in range(3): blossom(T,e+rng.normal(size=3)*.014,unit(e-C)+rng.normal(size=3)*.4,.0135,'f4eee6','e8b84c')
def blossom(T,p,d,r,h,mid,n=5,cup=.35,mat='cream'):
    R=face(d); shape=lambda v:math.sin(PI*min(1,v*.92+.06))**.6
    for i in range(n): T.add(mat,at(leafy(r,r*(5.2/n if n<8 else .42),-cup,.10,.05,3,4,shape),(0,0,0),rot(-90,0,0)@rot(0,360*i/n,0)),h,p,R,g=.25,sc=300)
    T.add('amber',ball(r*.26,(1,1,.6),10,8),mid,p+R@V(0,0,r*.12),R)
def planter(angle,name,node,seed):
    global rng; rng=np.random.default_rng(seed); T=Shape(name); place('room/balcony',node,name); a=math.radians(angle); out=V(math.sin(a),0,-math.cos(a)); M=np.stack([np.cross(V(0,1,0),out),V(0,1,0),out],1); O=V(0,.84,-5.9)+out*3.42
    A=lambda m,p,h,q=(0,0,0),r=None,**k:T.add(m,p,h,O+M@V(*q),M@(np.eye(3) if r is None else r if isinstance(r,np.ndarray) else rot(*r)),**k); W=.78
    wo=lambda k:(lambda p:mix(flatc(p,'6f4a30'),flatc(p,'9c6e46'),noise3((p-O)@M*V(8,60,60)+k))*(.8+.36*noise3((p-O)@M*V(20,240,240)))[:,None])
    for y,k in((-.066,1),(.000,2),(.066,3)):
        for s in(-1,1): A('wood',block((W,.062,.022),1.),wo(k*s),(0,y,s*(.099+.012*(y+.066))))
        for s in(-1,1): A('wood',block((.022,.062,.178),1.),wo(k+s*7),(s*(W/2-.012),y,0))
    for s in(-1,1): 
        A('wood_dark',block((W+.040,.022,.034),1.),'5b3b2a',(0,.104,s*.106)); A('wood_dark',block((.036,.022,.20),1.),'5b3b2a',(s*(W/2),.104,0))
        for x in(-.355,.355): A('wood_dark',block((.034,.200,.014),1.),'5b3b2a',(x,-.002,s*.113)); [A('iron',ball(.0060,(1,1,.6),10,8),'8a7a74',(x,y,s*.121)) for y in(-.07,.06)]
    A('wood_dark',block((W,.018,.19),1.),'4c3026',(0,-.098,0)); A('ink',sheet(30,8,lambda u,v:((u-.5)*.74,.080+.008*math.sin(u*40)*math.sin(v*9+u*20),(v-.5)*.176),(0,1,0)),'4a3428',g=.6,sc=60)
    for x in(-.28,.28): A('iron',sweep([(x,-.060,-.122),(x,.120,-.126),(x,.225,-.150),(x,.243,-.240),(x,.232,-.380),(x,.190,-.398)],lambda t:boxy(.026,.0085,14),40,(1,0,0)),'5a4b50',g=.5,sc=60); A('iron',sweep([(x,-.060,-.118),(x,-.112,-.060),(x,-.118,.040),(x,-.100,.112),(x,-.060,.124)],lambda t:boxy(.022,.0065,14),30,(1,0,0)),'5a4b50',g=.5,sc=60)
    P=lambda x,y,z:O+M@V(x,y,z); D=lambda x,y,z:M@V(x,y,z)
    # lavender in the middle and at one end, geraniums, daisies, and ivy that hangs over
    spots=[(-.30,'lav'),(-.20,'ger'),(-.09,'dai'),(.03,'lav'),(.14,'ger'),(.25,'dai'),(.33,'lav')]; 
    if seed%2: spots=[(-x,k) for x,k in spots]
    for x0,kind in spots:
        if kind=='lav':
            for i in range(15):
                b=(x0+rng.normal()*.022,.082,rng.normal()*.030); l=V(rng.normal()*.30,1,rng.normal()*.30); h=rng.uniform(.110,.165); e=V(*b)+unit(l)*h; T.add('sage',cord([P(*b),P(*(V(*b)+unit(l)*h*.5+V(0,.006,0))),P(*e)],.0014,6,5),'7f9a5c'); c=vary('8a6cc0',.12)
                for j in range(6): q=e-unit(l)*(.034-.0068*j); T.add('lavender',ball(.0050*(1-.09*j),(1,1.05,1),8,6,lambda q_,j=j:q_*(1+.22*np.cos(np.arctan2(q_[:,:1],q_[:,2:])*4+j))),c,P(*q),M@rot(0,40*j,0))
            for i in range(22): d=V(rng.normal()*.6,rng.uniform(.5,1.2),rng.normal()*.6); put_leaf(T,P(x0+rng.normal()*.024,.080,rng.normal()*.034),M@d,rng.uniform(.05,.085),.0075,vary('7f9a6c'),'b9c79a',.4,'sage',2,5,n=2)
        elif kind=='ger':
            for i in range(20):
                a=rng.uniform(0,TAU); r=rng.uniform(.02,.062); b=V(x0+math.cos(a)*r*.4,.082,math.sin(a)*r*.6); e=V(x0+math.cos(a)*r,.105+rng.uniform(0,.055),math.sin(a)*r*1.25); T.add('leaf',cord([P(*b),P(*e)],.0014,4,5),'6f8f48'); round_leaf(T,P(*e),M@V(math.cos(a)*.5,1,math.sin(a)*.6),rng.uniform(.021,.030))
            for i in range(4):
                e=V(x0+rng.normal()*.036,rng.uniform(.178,.218),rng.normal()*.040); T.add('leaf',cord([P(x0,.085,0),P(*((V(x0,.085,0)+e)/2+V(.004,.01,0))),P(*e)],.0017,8,5),'6f8f48'); c=('c8383a','d8607a')[(seed+i)%2]
                for j in range(11): d=unit(rng.normal(size=3)+V(0,.55,0)); blossom(T,P(*(e+d*V(.019,.014,.019))),M@d,.0105,vary(c,.10),'f0d060',5,.25,'red_cap' if c[0]=='c' else 'fungus_none' if False else 'cream')
        else:
            for i in range(24): d=V(rng.normal()*.8,rng.uniform(.4,1),rng.normal()*.8); put_leaf(T,P(x0+rng.normal()*.024,.082,rng.normal()*.034),M@d,rng.uniform(.045,.070),.014,vary('5f8a40'),'a4c070',.7,'leaf',3,5,n=4)
            for i in range(7): e=V(x0+rng.normal()*.040,rng.uniform(.140,.190),rng.normal()*.045); T.add('leaf',cord([P(x0+(e[0]-x0)*.3,.085,e[2]*.3),P(*e)],.0013,5,5),'7a9a50'); blossom(T,P(*e),M@V(rng.normal()*.35,1,.35+rng.normal()*.35),.0165,'f6f0e2','e8ac34',12,.10)
    for k,(x,L) in enumerate(((-.25,.30),(-.21,.20),(.18,.36),(.22,.24),(.02,.16))):
        Q=spline([(x,.085,.07),(x+.004,.118,.118),(x+.010,.080,.148),(x-.014,-.04-L*.1,.146),(x+.016,-.02-L*.55,.143),(x,.02-L,.140)],40); T.add('leaf',cord([P(*q) for q in Q],lambda t:.0022*(1-.6*t),0,6),'5f7a40')
        for j in range(5,40,2): s=1 if j%4==1 else -1; ivy_leaf(T,P(*(Q[j]+V(s*.006,0,.005))),M@V(s*.8,-.55,.35),M@V(0,.25,1),.030*(1-.35*j/40))
def round_leaf(T,p,d,r):
    # a geranium leaf: scalloped, with a darker ring
    h=vary('5f8c42',.1); f=lambda u,v:((lambda g,q:(math.sin(g)*q,.10*q*math.sin(g*7)+.28*q*q/r,math.cos(g)*q))((u-.5)*5.7,r*v*(1+.07*abs(math.cos(u*5.7*3.5/1))))); c=lambda q:mix(mix(flatc(q,h),flatc(q,'3f5f30'),np.exp(-((np.hypot(q[:,0],q[:,2])/r-.62)/.13)**2)),flatc(q,'a9c878'),sm(.93,1.,np.cos(np.arctan2(q[:,0],q[:,2])*7))*.5); c.own=1; R=stand(d)@rot(0,rng.uniform(0,360),0); T.add('leaf',sheet(21,4,f,(0,1,0),True),c,p,R)
IVY=[(0,0),(.30,-.10),(.52,.02),(.42,.22),(.62,.46),(.34,.50),(.22,.74),(0,1.08)]
def ivy_leaf(T,p,d,up,L):
    O=np.array(IVY); t=np.linspace(0,1,15); xs=np.interp(t,np.linspace(0,1,8),O[:,0]); ys=np.interp(t,np.linspace(0,1,8),O[:,1]); f=lambda u,v:(lambda x,y,s:(x*s*L*.9,-.18*L*(y*s)**2-.10*L*x*s*x*s+.05*L*abs(x*s),(y*s+.12*(1-s))*L))((xs if u>=.5 else -xs)[int(round(abs(u*2-1)*14))] if True else 0,ys[int(round(abs(u*2-1)*14))],v)
    # u goes once around the outline, v from the middle to the edge
    c=lambda q,h=vary('55803a',.12):mix(flatc(q,h),flatc(q,'b4cc86'),np.maximum(sm(.05,.015,np.abs(q[:,0]/L)),.7*sm(.045,.01,np.abs(np.abs(q[:,0])/L-.9*np.clip(q[:,2]/L-.08,0,1)*.9)))*.6); c.own=1; T.add('leaf',sheet(28,3,f,(0,1,0),True),c,p,face(d,up))
def planters(): planter(-36.35,'planter_a','Planter',7); planter(22.3,'planter_b','Planter2',8)
def ferns():
    global rng
    for node,name,seed in(('Cover/HangingFern/Model','fern_a',3),('Cover/HangingFern2/Model','fern_b',12)):
        rng=np.random.default_rng(seed); T=Shape(name); place('room/balcony',node,name)
        T.add('brass',ring_z(.012,.0030,20),'c78f34',(0,-.010,0))
        for j in range(3): g=j*TAU/3+.3; T.add('rope',cord([(0,-.020,0),(math.cos(g)*.065,-.170,math.sin(g)*.065),(math.cos(g)*.124,-.332,math.sin(g)*.124)],.0036,14,8),'b5915c'); T.add('rope',ball(.0085,seg=12,rings=8),'b5915c',(math.cos(g)*.126,-.336,math.sin(g)*.126))
        T.add('clay',lathe([(0,-.466),(.060,-.468),(.074,-.462),(.082,-.440),(.104,-.380),(.117,-.350),(.127,-.346),(.130,-.334),(.124,-.326),(.112,-.330),(.104,-.350),(0,-.350)],50,64,lambda q,g:q*(1+.006*np.sin(g*3+q[:,1]*40))[:,None]*V(1,0,1)+q*V(0,1,0)),lambda p:mix(mix(flatc(p,'a85a38'),flatc(p,'c98056'),noise3(p*V(18,90,18),2)),flatc(p,'e0cdb0'),sm(.62,.8,noise3(p*24,5))*.45)); T.add('brass',hoop(.0895,.0022,56),'d9b88a',(0,-.418,0)) if False else None
        for i in range(12): a=i*TAU/12; T.add('cream',at(plate(crescent(.0080,14) if i%2 else star(.0072,5,.45),.0022,.0007),(math.sin(a)*.0935,-.400,math.cos(a)*.0935),rot(0,math.degrees(a),0)@rot(18,0,0)),'e8d8b8')
        T.add('ink',lathe([(0,-.336),(.06,-.337),(.112,-.344)],8,32),'4a3428',g=.6,sc=60)
        # moss, then arching fronds with paired leaflets, young ones still rolled up
        for i in range(16): a,r=rng.uniform(0,TAU),rng.uniform(.02,.105); T.add('leaf',ball(rng.uniform(.012,.020),(1,.6,1),12,8),vary('6f8a3f'),(math.cos(a)*r,-.340,math.sin(a)*r),g=.6,sc=200)
        for i in range(19):
            a=i*2.399+rng.uniform(-.2,.2); k=i/18; L=.200+.045*rng.random(); up=.150-.095*k; o=V(math.cos(a),0,math.sin(a)); b=V(0,-.338,0)+o*.030; e=V(0,-.338,0)+o*min(L*(.70+.45*k),.232)+V(0,up*.75-.165*k-.030,0); m=b+o*L*.36+V(0,up,0); m2=(m+e)/2+o*.026+V(0,.030-.004*k,0); P=spline([b,m,m2,e],34); h=vary(('4d7f3a','5f9444','76a84e')[i%3],.10); T.add('leaf',cord(P,lambda t:.0024*(1-.75*t),0,6),'6d7f40'); TT=unit(np.gradient(P,axis=0))
            for j in range(4,34):
                t=j/33; l=.052*math.sin(PI*min(1,(t*.93+.10)))**.75*(1 if t<.98 else .5); 
                for s in(-1,1):
                    side=unit(np.cross(TT[j],V(0,1,0)))*s; n_=np.cross(side,TT[j])*s; d=unit(side+TT[j]*.55+V(0,-.18,0)); c=veins(h,'b3cf7c',l*.30,l,3,j)
                    T.add('leaf',leafy(l,max(l*.27,.004),.55,.2,0,2,3,lambda v:max(.15,1-v)**.6),c,P[j],face(d,V(0,1,0)))
        for i in range(3): a=i*2.1+.5; o=V(math.cos(a),0,math.sin(a)); Q=[V(0,-.340,0)+o*.02,V(0,-.290,0)+o*.03,V(0,-.245,0)+o*.036]+[V(0,-.245,0)+o*(.048-math.cos(t)*.012*(1-t/9))+V(0,math.sin(t)*.012*(1-t/9),0) for t in np.linspace(.3,8,16)]; T.add('leaf',cord(Q,lambda t:.0040*(1-.6*t),50,8),'9aba5c')
def tie(T,drop,r=.016):
    T.add('rope',ring_z(.020,.0040,24),'b5915c',(0,-.012,0)); T.add('rope',cord([(0,-.030,0),(.002,-drop*.6,.001),(0,-drop+.01,0)],lambda t:.0042+.0008*math.sin(t*90),40,8),'b5915c',g=.5,sc=200)
    for i in range(5): T.add('rope',at(hoop(r+.0010*math.sin(i*2),.0032,26),(0,-drop+.012-.0060*i,0),rot(5*math.sin(i*3),0,6*math.cos(i*2))),'c19c64',g=.5,sc=200)
    for s in(-1,1): T.add('rope',cord([(s*.004,-drop,r),(s*.024,-drop+.012,r+.010),(s*.030,-drop-.006,r+.008),(s*.006,-drop-.003,r+.003)],.0020,16,6),'c19c64'); T.add('rope',cord([(s*.004,-drop,r),(s*.016,-drop-.030,r+.010),(s*.013,-drop-.050,r+.008)],.0020,10,6),'c19c64')
def bunch_stems(T,drop,n,spread,L,h,r=.0018,up=.045,mat='sage'):
    # stems go through the knot: a little above it, all of the plant below
    o=[]
    for i in range(n):
        a=i*2.399; q=math.sqrt((i+.5)/n); d=V(math.cos(a),0,math.sin(a)); l=L*rng.uniform(.84,1.0); P=[V(0,-drop+up*rng.uniform(.7,1.2),0)+d*q*.024,V(0,-drop,0)+d*q*.012,V(0,-drop-l*.45,0)+d*q*spread*.55,V(0,-drop-l,0)+d*q*spread]; T.add(mat,cord(P,r,14,6),vary(h)); o.append(spline(P,24))
    return o
def herbs():
    global rng
    H=[('1','lav',.16+.07*0,.32),('2','sage',.23,.50),('3','wheat',.30,.36),('4','chili',.16,.355),('5','bay',.23,.42),('6','lantern',.30,.38),('7','lav',.16,.485),('8','mint',.23,.48),('9','rose',.30,.39)]
    for k,kind,drop,L in H:
        rng=np.random.default_rng(int(k)); T=Shape('herbs_'+k); place('room/furnishings','Hanging/Herbs%s/Model'%k,'herbs_'+k); tie(T,drop,.018 if kind!='chili' else .010)
        if kind=='lav':
            for P in bunch_stems(T,drop,34,.088,L-.03,'8a9a68'):
                for j in range(9): 
                    c=vary('8468b4',.14); i=23-j; q=P[max(i,0)]; T.add('lavender',ball(.0066*(.72+.07*min(j,6)),(1,1.15,1),8,6,lambda z,j=j:z*(1+.24*np.cos(np.arctan2(z[:,:1],z[:,2:])*4+j))),c,q) if j<8 else None
                for j in(6,9): d=unit(V(P[j][0],0,P[j][2])+rng.normal(size=3)*.01)+V(0,-1.1,0); put_leaf(T,P[j],d,.045,.006,vary('8a9a70'),'b9c49a',.3,'sage',2,4,n=2)
        elif kind in('sage','bay','mint'):
            hs={'sage':('8a9a78','a3b08c','75876a'),'bay':('5f7440','728448','4c6238'),'mint':('5d8a45','74a052','4a7540')}[kind]; ln,wd={'sage':(.072,.38),'bay':(.080,.36),'mint':(.056,.62)}[kind]
            for P in bunch_stems(T,drop,15 if kind!='bay' else 13,.075,L-.03,{'sage':'8a8468','bay':'6a5438','mint':'7a5a48'}[kind],.0024):
                for j in range(5+int(rng.integers(2)),24,2):
                    j=min(23,max(5,j+int(rng.integers(-1,2))))
                    a0=j*.8+rng.uniform(0,1); 
                    for s in(0,PI): d=V(math.cos(a0+s),-.75,math.sin(a0+s)); l=ln*rng.uniform(.75,1.1)*(1-.35*(j/24)**3); put_leaf(T,P[j],d,l,l*wd,vary(hs[int(rng.integers(3))]),vary('c4cfa4' if kind!='bay' else 'a9b46c'),rng.uniform(-.7,.8),'sage' if kind=='sage' else 'leaf',4,6,n=6,wavy=.07 if kind!='bay' else .03,fold=.35,dry=.5 if kind!='mint' else .25)
        elif kind=='wheat':
            for m,P in enumerate(bunch_stems(T,drop,26,.066,L-.05,'c9a452',.0017)):
                e=P[-1]; d=unit(P[-1]-P[-4]); X=unit(np.cross(d,V(0,0,1)))
                if m%5==4: T.add('amber',ball(.013,(1,1,1),12,8),'b8702c',e); [blossom(T,e+d*.004,d,.021-.004*q,vary(('d8783a','e8b84c')[m%2]),'8a4a24',11,.2+.5*q) for q in range(2)]; continue
                for j in range(9):
                    for s in(-1,1): q=e+d*(.0072*j-.022); a=X*s; T.add('leaf_gold',ball(.0040,(1,2.0,1),8,6),vary('dcb458',.10),q+a*.0040,stand(d*.9+a*.45)); T.add('leaf_gold',cord([q+a*.005+d*.006,q+a*.012+d*.036],lambda t:.0005*(1-.7*t),3,4),'e8cb7c')
        elif kind=='chili':
            for i in range(44):
                t=i/43; a=i*2.399; y=-drop-.004-t*(L-.095); d=V(math.cos(a),0,math.sin(a)); r=.016+.030*math.sin(PI*min(1,t*.8+.15)); b=V(0,y+.010,0); q=b+d*r; ln=rng.uniform(.046,.070); tip=q+d*.016*rng.uniform(.2,1.3)+V(0,-ln,0); c=vary(('b32a22','c83a26','8e1f1e','d0641f')[int(rng.integers(4)) if i%9 else 3],.08); m=(q+tip)/2+d*.0085
                T.add('leaf',cord([b,q+V(0,.008,0),q],.0014,6,5),'6f7a3c'); T.add('leaf',lathe([(0,.004),(.0046,.002),(.0066,-.003),(.006,-.004)],0,10),'6f7a3c',q); T.add('red_cap',cord([q,q*.55+m*.45+d*.002,m,tip+V(d[2],0,-d[0])*.006],lambda t:.0064*max(.05,(1-t**2.2))**.8,16,10),c,g=.2)
            T.add('rope',cord([(0,-drop,0),(0,-drop-L+.09,0)],.0030,4,8),'b5915c')
        elif kind=='lantern':
            for m,P in enumerate(bunch_stems(T,drop,9,.062,L-.05,'9a7a48',.0022)):
                for j in(9,13,17,21,23): 
                    a=j*2.0+m; d=V(math.cos(a),0,math.sin(a)); o=P[j]+d*.026+V(0,-.014,0); T.add('leaf',cord([P[j],P[j]+d*.018+V(0,.004,0),o+V(0,.016,0)],.0012,6,5),'9a7a48'); s=rng.uniform(.80,1.1); T.add('leaf_orange',lathe([(0,.0175),(.0065,.0165),(.0150,.0070),(.0168,-.0010),(.0120,-.0125),(.0040,-.0215),(0,-.0265)],18,30,lambda q,g:q*(1-.10*np.abs(np.cos(g*3)))[:,None]*V(1,0,1)+q*V(0,1,0)),lambda p,h=vary(('d8622a','e8893a','c24a22')[j%3],.08):flatc(p,h)*(.75+.4*noise3(p*170))[:,None],o,rot(rng.uniform(-25,25),0,rng.uniform(-25,25)),s)
                    if j%2: put_leaf(T,P[j-2],V(math.cos(a+2),-.8,math.sin(a+2)),.048,.026,'8a7a3c','c0a45c',.9,'leaf',3,5,dry=.8)
        elif kind=='rose':
            for m,P in enumerate(bunch_stems(T,drop,14,.078,L-.04,'7a7040',.0022)):
                e=P[-1]; d=unit(P[-1]-P[-4]); R=face(d); c=('a83a58','8a2f4c','c8748a')[m%3]
                for lay in range(4):
                    n=(3,4,5,6)[lay]
                    for i in range(n): a=(i+lay*.4)/n*TAU; w=.013+.0035*lay; T.add('cream',sheet(5,5,lambda u,v,w=w,lay=lay:((lambda g,r,z:(math.sin(g)*r,math.cos(g)*r,z))((u-.5)*2.0,.0035+.0032*lay+.0050*math.sin(v*PI*.62)+.0035*lay*max(0,v-.7),-.006+v*(.024-.0022*lay))),(0,1,0),True),vary(c,.07),e,R@rot(0,0,math.degrees(a)),g=.4,sc=160)
                T.add('leaf',lathe([(0,-.010),(.0065,-.006),(.0085,.002)],8,12),'6f7a40',e,stand(d)); [T.add('leaf',leafy(.017,.006,-.5,.2),'7a8448',e-d*.004,face(d+R@V(math.sin(q)*.9,math.cos(q)*.9,0))) for q in np.arange(5)/5*TAU]
                for j in(8,12,16,19): a=j*2.4+m; put_leaf(T,P[j],V(math.cos(a),-.8,math.sin(a)),.044,.024,vary('6a7a40'),'a4ac68',.7,'leaf',3,5,dry=.6)
def garlic():
    global rng; rng=np.random.default_rng(4); T=Shape('garlic_braid'); place('room/furnishings','Hanging/Garlic/Model','garlic_braid'); T.add('rope',ring_z(.018,.0040,24),'b5915c',(0,-.014,0))
    for k in range(3): ph=k*TAU/3; T.add('cream',cord([(math.sin(t*38+ph)*(.013-.004*(t<.1)),-.030-t*.62,math.sin(2*(t*38+ph))*.008) for t in np.linspace(0,1,150)],lambda t:.0085-.0010*math.sin(t*50),0,10),'d8c692',g=.45,sc=60,h2='b39a60')
    for i in range(4): T.add('rope',hoop(.0145,.0028,22),'b5915c',(0,-.060-.0050*i,0))
    for j in range(13):
        a=j*2.399; y=-.165-.0435*j; d=V(math.cos(a),0,math.sin(a)); q=V(0,y,0)+d*(.046 if j<12 else .012)-V(0,.012,0); s=rng.uniform(.88,1.10); ax=unit(V(0,.95,0)-d*.80); n=int(rng.integers(6,9)); ph=rng.uniform(0,6)
        T.add('cream',lathe([(0,-.0315),(.010,-.0320),(.022,-.0270),(.0325,-.0110),(.0330,.0030),(.0240,.0190),(.0110,.0320),(.0062,.0440),(.0055,.0600),(0,.0600)],46,60,lambda z,g,n=n:z*(1+.075*np.abs(np.sin(g*n/2))**.7*sm(.004,.022,np.hypot(z[:,0],z[:,2])))[:,None]*V(1,0,1)+z*V(0,1,0)),(lambda ph,s:(lambda f:(setattr(f,'own',1),f)[1])(lambda p:mix(mix(flatc(p,'efe4cf'),flatc(p,'b98aa8'),sm(.45,.8,noise3(np.stack([np.sin(np.arctan2(p[:,0],p[:,2])*3+ph)*3,p[:,1]*8,0*p[:,1]],1),j)+.25*np.abs(np.sin(np.arctan2(p[:,0],p[:,2])*19+ph)))*.55),flatc(p,'c9ac74'),sm(.030,.050,p[:,1]))))(ph,s),q,stand(ax),s); T.add('rope',at(ball(.0085,(1,.5,1),12,8),q-ax*.031*s,stand(ax)),'a8875a',g=.7,sc=300)
        for i in range(7): g=i*.9; X=stand(ax); T.add('rope',cord([q-ax*.032*s,q-ax*.042*s+X@V(math.cos(g)*.006,0,math.sin(g)*.006)],lambda t:.0008*(1-.5*t),3,4),'b99a68')
def bat():
    # asleep, upside down, wrapped in its own wings
    T=Shape('bat_asleep'); place('room/furnishings','Hanging/Bat/Model','bat_asleep',at=[-1,0,0,0,1,0,0,0,-1,0,0,0]); 
    body=join(.018,ell((0,-.165,.012),(.050,.088,.044)),ell((0,-.250,.010),(.040,.036,.036))); head=join(.010,ell((0,-.304,.014),(.0430,.0400,.0390)),ell((0,-.313,.048),(.0215,.0170,.0170)),mirror(ell((.0205,-.310,.036),(.0140,.0130,.0130)))); f=join(.012,body,head,mirror(ell((.020,-.080,.010),(.020,.030,.020))))
    f=cut(.003,f,mirror(ell((.0065,-.3170,.0655),(.0032,.0026,.0050)))); f=cut(.0022,f,chain([(-.017,-.2990,.0600),(0,-.2960,.0640),(.017,-.2990,.0600)],.0013,8)); g=push(f,lambda p:-.0042*(noise3(p*V(300,62,300),6)-.3)*sm(.056,.044,p[:,2]))
    T.add('fur',skin(g,(-.07,-.36,-.05),(.07,-.04,.08),.0017),lambda p:mix(mix(flatc(p,'4a3340'),flatc(p,'7d5a58'),sm(.25,.75,noise3(p*V(120,30,120),2))),flatc(p,'a87f70'),sm(.046,.060,p[:,2])*sm(-.28,-.30,p[:,1])))
    for s in(-1,1):
        # ears hang down, large; eyes shut; a smile the wrong way up
        T.add('fur',at(sheet(12,14,lambda u,v,s=s:((lambda x,w:(x*w,-.075*v,.016*(1-x*x)*(-1)*math.sin(PI*min(1,v+.15))))((u*2-1),.0245*math.sin(PI*(.16+.80*v))**.8)),(0,0,1),True),(s*.0255,-.318,.012),rot(8,-s*24,s*16)),lambda p:mix(flatc(p,'5a3e46'),flatc(p,'c08a88'),sm(.0,.010,.018-np.abs(np.abs(p[:,0])-.036))*.75))
        T.add('ink',cord([(s*.0110,-.3035,.0530),(s*.0185,-.3005,.0515),(s*.0260,-.3045,.0445)],lambda t:.0013*(1-.4*abs(t*2-1)),10,6),'1c1620'); [T.add('ink',cord([(s*(.0125+.0060*i),-.3015-.001*(i==1)*-1,.0530-.0030*i),(s*(.0120+.0075*i),-.2975,.0550-.0030*i)],.0006,2,5),'1c1620') for i in range(3)]
        T.add('cream',at(lathe([(.0018,0),(.0010,.0040),(0,.0060)],0,8),(s*.0075,-.2965,.0632)),'f4ecd8')
        # feet hold the beam
        for i in range(4): x=s*(.012+.0055*i); T.add('ink',cord([(s*.020,-.056,.008),(x,-.022,.012),(x,.000,.013),(x,.008,.004),(x,.004,-.006)],lambda t:.0032*(1-.55*t),16,8),'3a2c34')
        # the wing: skin between long fingers, folded around the front, one edge over the other
        fold=.012 if s>0 else .020
        def wing(u,v,s=s,fold=fold): a=(-.35+u*2.35); w=math.sin(PI*(.10+.80*v))**.55; r=.060*w+.008*(1-u)+fold*u*.55; rib=.0034*abs(math.sin(u*PI*4)); y=-.050-v*(.212+.030*math.sin(u*PI*4+.3)**2*(v>.8)+.030*u*v); return (s*math.cos(a)*r*1.16*(1),y,.012+math.sin(a)*(r-rib)*.98)
        T.add('raven',sheet(56,30,wing,(0,0,1),True),lambda p,s=s:mix(flatc(p,'43303f'),flatc(p,'75505a'),noise3(p*V(60,24,60),4))*(.8+.35*noise3(p*V(200,70,200)))[:,None])
        for i in range(5): u=i/4; T.add('raven',cord([V(*wing(u,v))*V(1.02,1,1.02) for v in np.linspace(0,1,26)],lambda t:.0027*(1-.6*t),0,8),'4a3542')
        q=V(*wing(.02,0)); T.add('raven',ball(.0085,seg=14,rings=10),'33242f',q); T.add('bone',cord([q,q+V(s*.004,.014,.004),q+V(s*.001,.022,.010)],lambda t:.0024*(1-.8*t),8,6),'d8c8b0')
def leaves():
    # maple, oak, beech and birch, lying curled; their colors come from the nodes
    def lobes(L):
        def r(g): return max(max(l*max(0,1-abs(math.atan2(math.sin(g-a),math.cos(g-a)))*w*.62)**p for a,l,w,p in L),.20)
        return r
    K={'maple':(lobes([(0,1,2.1,.9),(.82,.90,2.4,.9),(-.82,.90,2.4,.9),(1.75,.62,2.3,.9),(-1.75,.62,2.3,.9),(.30,.80,3,1),(-.30,.80,3,1),(.55,.72,3,1),(-.55,.72,3,1),(1.12,.72,3,1),(-1.12,.72,3,1)]),[0,.82,-.82,1.75,-1.75],1.),'oak':(None,None,.62),'beech':(None,None,.62),'birch':(None,None,.80)}
    side={'oak':lambda v:.20+.80*math.sin(PI*v**.80)**.7*(.70+.30*math.cos(v*34)),'beech':lambda v:math.sin(PI*v**.85)**.8*(1+.05*math.cos(v*80)),'birch':lambda v:math.sin(PI*min(1,v**.52))**1.0*(1+.09*math.cos(v*95))}
    for n,(R,ax,wd) in K.items():
        T=Shape('litter_'+n); S=.050; amp={'maple':1.,'oak':1.3,'beech':1.6,'birch':.8}[n]
        lift=lambda x,z:.0035+amp*(.0085*(x/S)**2+.0050*(z/S)**2*(1 if z>0 else .4)+.0022*math.sin(x*120+z*70))
        if R: P=sheet(110,7,lambda u,v:(lambda g:(lambda q:(math.sin(g)*q,lift(math.sin(g)*q,math.cos(g)*q-.010)-.0014*0,math.cos(g)*q-.010))(R(g)*S*1.16*v))((u-.5)*TAU),(0,1,0),True); vein=lambda p:np.max([sm(.0016,.0005,np.abs(p[:,0]*math.cos(a)-(p[:,2]+.010)*math.sin(a)))*((p[:,0]*math.sin(a)+(p[:,2]+.010)*math.cos(a))>0) for a in ax],0)
        else: f=side[n]; P=sheet(12,44,lambda u,v:(lambda x,z:(x,lift(x,z)-.0015*(1-abs(u*2-1)),z))((u*2-1)*f(v)*S*wd*.78,(v-.5)*S*2.1),(0,1,0),True); vein=lambda p:np.maximum(sm(.0014,.0005,np.abs(p[:,0])),.7*sm(.30,.08,np.abs(((p[:,2]/S*3.2-np.abs(p[:,0])/S*2.4)%1)-.5)*2))
        T.put('leaf_orange',P,tint=lambda p,vein=vein:((.66+.55*noise3(p*55,3)+.30*noise3(p*260,4))*(1-.42*sm(.62,.8,noise3(p*80,8))))[:,None]*V(1,1,1)+vein(p)[:,None]*V(.42,.40,.30)); z=-S*1.05 if not R else -.012; T.put('leaf_orange',cord([(0,lift(0,z)+.0005,z+.004),(.002,.0045,z-.014),(.007,.0035,z-.030)],lambda t:.0015-.0004*t,10,6),tint=.7)
    t=open(os.path.join(D,'..','..','climate','weather_effects.tscn'),encoding='utf8').read(); i=0
    for m in re.findall(r'\[node name="((?:Terrace)?Leaf\d*)" type="MeshInstance3D" parent="Litter"',t): place('climate/weather_effects','Litter/'+m,'litter_'+('maple','beech','oak','birch','maple')[i%5],stay=True,keep=True); i+=1
run('greens',lemon_tree,planters,ferns,herbs,garlic,bat,leaves)
