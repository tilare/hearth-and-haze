# What the orb shows: landscapes, rooms and things that exist nowhere else. The scenes are written by dev/visions87.py.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
import make_valley as VA
def land(r,f,n=90,m=140,hole=0.):
    # round ground whose height is f(x,z)
    rs=np.concatenate([[.001],np.linspace(.03,1,n)**1.6*r]); g=np.arange(m)/m*TAU; rows=[np.stack([np.sin(g)*q,f(np.sin(g)*q,-np.cos(g)*q),-np.cos(g)*q],1) for q in rs]; v=np.array(rows); I=np.arange(v.shape[0]*m).reshape(-1,m); J=np.roll(I,-1,1)
    q=np.stack([I[:-1],J[:-1],J[1:],I[1:]],-1).reshape(-1,4); t=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); from hero import normals; u=v.reshape(-1,3); N=normals(u,t)
    if N[:,1].mean()<0: N=-N
    a,b,c=(u[t[:,i]] for i in range(3)); 
    if np.cross(b-a,c-a)[:,1].mean()>0: t=t[:,::-1]
    return Piece(u,N,t,None,V(1,0,0),'block')
def boards(T,x0,x1,z0,z1,w=.16,h='6d4430',h2='b07a50',seed=0,y=0,L=1.3,m='wood'):
    rng=np.random.default_rng(seed); x=x0; i=0
    while x<x1:
        z=z0-rng.uniform(0,L)
        while z<z1:
            l=L*rng.uniform(.8,1.3); a,b=max(z,z0),min(z+l,z1)
            if b-a>.05: k=rng.uniform(.82,1.12); T.add(m,block((w-.006,.03,b-a-.006),.7),(lambda s,k:lambda p:streak(p+V(s,0,s*2),h,h2,s%7,2)*k)(i,k),(x+w/2,y-.015-rng.uniform(0,.003),(a+b)/2)); i+=1
            z+=l
        x+=w
def wall(T,x0,x1,y0,y1,z,c='5a3350',c2='7e4a70',lo=.0,seed=0,stars=True):
    # plaster or paper above, wooden panels below up to lo
    T.add('cream',block((x1-x0,y1-y0,.06),.5),lambda p:mix(flatc(p,c),flatc(p,c2),noise3(p*V(2.2,2.2,2.2),seed+2))*(.92+.14*noise3(p*V(40,40,40),3))[:,None]*(1-.22*np.exp(-(p[:,1]-y0)/.4))[:,None],((x0+x1)/2,(y0+y1)/2,z-.03))
    if stars:
        i=0
        for y in np.arange(max(y0,lo)+.22,y1-.05,.30):
            for x in np.arange(x0+.2+(i%2)*.16,x1-.1,.32): T.add('cream',plate(star(.018,5,.42) if (i+int(x*9))%3 else crescent(.022,18),.004,.001),lambda p:flatc(p,c2,1.6),(x,y,z))
            i+=1
    if lo:
        n=max(1,round((x1-x0)/.62)); w=(x1-x0)/n
        T.add('wood_dark',block((x1-x0,lo,.03),.5),lambda p:streak(p,'3c241e','6a4232',3,0),((x0+x1)/2,y0+lo/2,z+.010))
        for i in range(n): T.add('wood_dark',block((w-.13,lo-.24,.035),.9),lambda p:streak(p,'4c3026','85593f',5,1),(x0+(i+.5)*w,y0+lo/2+.02,z+.022)); T.add('wood_dark',block((.060,lo-.08,.045),.9),lambda p:streak(p,'4c3026','7a4f39',6,1),(x0+i*w,y0+lo/2,z+.022))
        for y,h,d in((lo,.055,.085),(lo-.045,.03,.06),(.05,.11,.075)): T.add('wood_dark',block((x1-x0,h,d),1.),lambda p:streak(p,'4c3026','8a5b40',8,0),((x0+x1)/2,y0+y,z+.022))
def candle(T,p,h=.16,r=.024,holder=True):
    p=V(*p)
    if holder: T.add('brass',lathe([(0,.0),(.050,.0),(.056,.005),(.050,.011),(.030,.014),(.028,.030),(.031,.034),(0,.034)],24,36),'c98f36',p); T.add('brass',at(cord([(.045,.010,0),(.075,.014,0),(.080,.034,0),(.056,.040,0)],.0045,18,8),p),'c98f36')
    T.add('wax',at(lathe([(0,.030),(r*1.1,.030),(r*1.08,.05),(r,h*.6),(r*.98,h-.004),(r*.7,h),(0,h-.006)],40,32,lambda q,a:q*V(1,1,1)+np.stack([0*a,-.018*np.maximum(np.sin(a*3+1),0)*sm(h-.01,h,q[:,1])*(np.hypot(q[:,0],q[:,2])>r*.8),0*a],1)),p),lambda q:mix(flatc(q,'d8b070'),flatc(q,'f8e6bc'),sm(p[1]+h*.4,p[1]+h,q[:,1]))); T.add('ink',at(cord([(0,h-.01,0),(.001,h+.012,0)],.002,4,6),p),'241c1c')
def letter(T,p,yaw,w=.24,d=.15,seal='a8352f',lift=0,lines=False,pitch=0,k=0):
    f=lambda u,v:V((u-.5)*w,.0016+.008*lift*math.sin(u*PI)+.004*math.sin(u*5+k)*v,(v-.5)*d); L=lambda q,o=(0,0,0),r=(0,0,0):at(at(q,o,r),p,rot(pitch,yaw,0))
    T.add('cream',L(sheet(14,10,f,(0,1,0))),lambda q:mix(flatc(q,'e0c898'),flatc(q,'f6e8cc'),noise3(q*V(20,20,20),k)))
    if lines:
        for i in range(6): T.add('ink',L(cord([(x,.0036+.008*lift*math.sin((x/w+.5)*PI)+.0006*0,-d*.32+i*d*.115+.0022*math.sin(x*260+i)) for x in np.linspace(-w*.40,w*(.40 if i%3<2 else .1),40)],.0010,0,5)),'3a2a3a')
    else:
        for s in(-1,1): T.add('cream',L(cord([(s*w*.49,.0030,-d*.48),(0,.0042+.008*lift,d*.06)],.0009,10,5)),'b89a68')
        T.add('red_cap',L(lathe([(0,.0),(.017,.0),(.019,.003),(.016,.006),(.011,.0045),(0,.0045)],14,24,lambda q,a:q*(1+.07*np.sin(a*5+k))[:,None]),(0,.004+.008*lift,d*.06)),seal)
def spectacles(T,o,R,r=.030,gap=.038,arms=.10):
    for s in(-1,1): T.add('brass',at(ring_z(r,.0028,40),V(*o)+R@V(s*gap,0,0),R),'e6b54e'); T.add('brass',at(cord([(s*(gap+r),.004,0),(s*(gap+r+.006),.004,-arms*.5),(s*(gap+r+.002),-.012,-arms)],.0020,14,6),o,R),'d6a040')
    T.add('brass',at(cord([(-(gap-r),.006,0),(0,.013,.003),(gap-r,.006,0)],.0024,12,6),o,R),'e6b54e')
def scaled(p,k): q=Piece(p.v*k,p.n,p.f,p.wear,p.axis,p.kind); q.keep=p; return q
# ---- the village below the cat
def great():
    T=Shape('vis_great_land'); f=lambda x,z:.10*np.sin(x*.9+1)*np.cos(z*.7)+.05*np.sin(x*2.3+z*1.7)-.10+1.6*sm(-5,-14,z)*(.6+.4*np.sin(x*.5+1))+.5*sm(6,12,np.abs(x))-.12*np.exp(-((x-.2)/3.0)**2-((z+1.2)/1.5)**2)
    way=spline([(-6,0,3.9),(-3.2,0,2.6),(-.9,0,2.75),(1.3,0,2.35),(3.4,0,2.8),(6.5,0,1.8)],80)
    def ground(p):
        x,z=p[:,0],p[:,2]; n=noise3(p*V(1.1,1.1,1.1),3); c=mix(flatc(p,'5f8a4a'),flatc(p,'a8c468'),sm(.25,.8,n)); c=c*(.86+.28*noise3(p*V(16,16,16),5))[:,None]; c=mix(c,flatc(p,'d8b84a'),.55*sm(.60,.75,noise3(p*V(.55,.55,.55),9))*sm(-3.4,-4.6,z)); d=np.min(np.hypot(x[:,None]-way[None,:,0],z[:,None]-way[None,:,2]),1) if len(p)<40000 else 9; return mix(c,flatc(p,'d0a878'),sm(.24,.14,d+.05*np.sin(x*9)))
    T.add('sage',land(15,f,120,170),ground); rng=np.random.default_rng(5); y=lambda x,z:float(f(np.array(x),np.array(z)))
    HOMES=[(-3.35,1.75,25,.155,0),(-2.25,1.45,-10,.14,1),(-1.45,3.55,172,.125,2),(-.45,1.70,8,.145,3),(.62,1.50,-14,.155,4),(1.75,1.40,12,.14,5),(2.75,1.75,-20,.16,6),(2.45,3.35,192,.12,7),(3.95,1.65,-32,.14,8),(-4.6,2.0,30,.15,9)]; mouths=[]
    for x,z,a,k,s in HOMES:
        H=Shape('x'); Hero.all.remove(H); VA.house(H,(0,0,0),0,4.0,s); U=np.concatenate([p.v for ps in H.parts.values() for p in ps]); t=U[U[:,1]>U[:,1].max()-.12].mean(0)*k; mouths.append([round(float(q),3) for q in rot(0,a,0)@t+V(x,y(x,z)-.03,z)])
        for m,ps in H.parts.items():
            for p in ps: q=at(scaled(p,k),(x,y(x,z)-.03,z),(0,a,0)); [setattr(q,o,getattr(p,o)) for o in('tint','extra') if hasattr(p,o)]; T.parts.setdefault(m,[]).append(q)
    for i in range(34):
        x,z=rng.uniform(-9,9),rng.uniform(-9,-3.6); VA.cloudtree(T,(x,y(x,z)-.03,z),rng.uniform(.7,1.3),['tree_green','tree_gold','tree_green','tree_rust'][i%4],i)
    for x,z,h in((-4.0,3.3,.62),(-2.8,3.5,.5),(.15,3.55,.55),(1.15,3.3,.42),(3.4,3.5,.6),(4.6,2.9,.7),(-1.35,1.55,.5),(1.18,1.05,.52)): VA.cloudtree(T,(x,y(x,z)-.02,z),h,'tree_green',int(x*10)+60)
    # what the hill is fed with: a cart of fish, on its way
    c=V(.35,y(.35,2.55),2.55)
    for s in(-1,1):
        for u in(-.10,.10): T.add('wood_dark',at(ring_z(.060,.012,24),c+V(u,.06,s*.075)),'5a3a2a'); 
    T.add('wood',block((.34,.05,.13),.8),grain('6d4430','b07a50',3),c+V(0,.11,0))
    for i in range(9): T.add('silver',at(ball(1,(.060,.016,.024),14,10),c+V(-.10+.05*(i%5),.155+.022*(i//5),-.02+.04*((i*7)%3-1)),(0,i*47,12)),'9ab8c8')
    import json; json.dump(mouths,open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'vision_pots.json'),'w'))
# ---- the hill of ash
def ash():
    T=Shape('vis_ash_hill'); f=lambda x,z:-.075*(x*x+z*z)**.93+.035*np.sin(x*3.1+1)*np.cos(z*2.7)+.05*np.sin(x*1.3+z*.8)-.05+1.9*sm(5,11,np.hypot(x,z))*(.7+.5*np.sin(np.arctan2(x,z)*5))+1.5*0
    T.add('cream',land(16,f,130,170),lambda p:mix(flatc(p,'5a5868'),flatc(p,'c0bcc8'),sm(.25,.75,noise3(p*V(2.2,5,2.2),3)))*(.80+.36*noise3(p*V(30,30,30),4))[:,None]*(1-.5*np.exp(-(((p[:,0]+1.0)**2+(p[:,2]-.35)**2)/.30)))[:,None]); y=lambda x,z:float(f(np.array(x),np.array(z)))
    # what is left of a fire
    o=V(-1.0,y(-1.0,.35),.35); char=lambda p:mix(flatc(p,'1a1518'),flatc(p,'5a5058'),sm(.45,.75,noise3(p*V(24,24,24),6)))
    for i,(a,l,h,t) in enumerate(((20,.62,.06,4),(-48,.50,.07,-6),(84,.44,.15,14),(140,.36,.05,0))):
        d=V(math.cos(math.radians(a)),math.tan(math.radians(t)),math.sin(math.radians(a))); T.add('stone_dark',cord([o+V(0,h,0)-d*l*.5,o+V(0,h+.012,0),o+V(0,h,0)+d*l*.5],lambda u,i=i:.052-.012*u+.006*math.sin(u*21+i),22,18),char)
        for j in range(5): e=o+V(0,h,0)+d*l*(-.35+.17*j); T.add('ember',ball(1,(.022,.012,.015),10,8),None,e+V(.02*math.sin(j*3+i),.042,.03*math.cos(j*5+i)),(0,j*50,0))
    for i in range(26): a=i*2.4; r=.16+.05*i**.55; T.add('ember' if i%3==0 else 'stone_dark',stone((.035,.022,.030),i,2),None if i%3==0 else char,(o[0]+math.sin(a)*r,y(o[0]+math.sin(a)*r,o[2]+math.cos(a)*r)+.008,o[2]+math.cos(a)*r))
    for i in range(9): a=i/9*TAU; T.add('stone',stone((.15,.11,.13),i+7,3),None,(o[0]+math.sin(a)*.46,y(o[0]+math.sin(a)*.46,o[2]+math.cos(a)*.46)+.03,o[2]+math.cos(a)*.46),(0,i*40,0))
    # trees that remember it
    for i,(x,z,h) in enumerate(((-3.6,-3.4,2.6),(2.9,-4.2,3.0),(4.6,-1.6,2.1),(-5.4,-.8,2.4),(.9,-6.5,2.8))):
        b=V(x,y(x,z)-.1,z); rng=np.random.default_rng(i+3); t=[b,b+V(.1,h*.35,.05),b+V(-.08,h*.7,-.04),b+V(.12,h,.1)]; T.add('stone_dark',cord(t,lambda u,h=h:.13*(1-u)**.8*h/2.6+.018,30,12),char)
        for j in range(7): u=.35+.09*j; s=spline(t,50)[int(u*49)]; g=rng.uniform(0,TAU); l=h*.42*(1.15-u); T.add('stone_dark',cord([s,s+V(math.sin(g)*l*.5,l*.35,math.cos(g)*l*.5),s+V(math.sin(g+.4)*l,l*.95,math.cos(g+.4)*l)],lambda q,h=h:.040*(1-q)+.006,16,8),char)
# ---- somewhere large, for somebody small
def giants():
    T=Shape('vis_giant_floor'); boards(T,-3.6,3.6,-1.2,3.2,.82,'4a3028','8a5b40',4,0,6.)
    for x,z,s in((-1.95,1.25,1.),): # a spool of thread
        T.add('wood_light',at(lathe([(0,0),(.46,0),(.50,.05),(.47,.12),(.30,.17),(.30,.98),(.47,1.03),(.50,1.10),(.46,1.15),(.12,1.15),(.12,1.0),(0,1.0)],60,60),(x,0,z)),grain('9a6638','d0985c',3))
        T.add('plum',at(sweep([V(math.cos(a)*(.375+.022*math.sin(a*.21)),.20+.73*(.5-.5*math.cos(a/62*PI*3)),math.sin(a)*(.375+.022*math.sin(a*.21))) for a in np.linspace(0,62*TAU/6.28,900)],lambda t:circ(.030,7),0,(0,1,0)),(x,0,z)),cloth('5a2a58','a060a0',2)); T.add('plum',cord([(x+.40,.55,z+.05),(x+.62,.12,z+.4),(x+.9,.03,z+.7),(x+1.3,.03,z+.55),(x+1.75,.03,z+.95)],.028,50,8),cloth('5a2a58','a060a0',2))
    # a coat button and a thimble
    for (x,z),c in(((-.95,2.35),'c98f36'),): T.add('brass',at(lathe([(0,.02),(.03,.02),(.30,.03),(.36,.055),(.42,.085),(.45,.05),(.42,0),(0,0)],40,64),(x,0,z)),c); [T.add('ink',ball(1,(.05,.012,.05),16,8),'120c10',(x+a*.09,.034,z+b*.09)) for a in(-1,1) for b in(-1,1)]
    T.add('silver',at(lathe([(.36,0),(.375,.03),(.35,.07),(.345,.30),(.31,.56),(.24,.70),(.12,.76),(0,.775)],60,60,lambda q,a:q*(1+.012*np.sin(a*26)*np.sin(q[:,1]*60)*sm(.10,.16,q[:,1]))[:,None]*V(1,0,1)+q*V(0,1,0)),(1.35,0,-.35)),'b8b4c0'); 
    tome(T,2.6,.46,1.8,(-2.6,0,-.35),62,'slate',seed=3)
# ---- a lecture
def lecture():
    T=Shape('vis_lecture'); boards(T,-3.4,3.4,-1.7,4.0,.19,'4c3026','8a5b40',5); wall(T,-3.4,3.4,0,3.6,-1.65,'4a2a48','6a3e62',.95,3,False)
    for x in(-2.35,2.35):
        T.add('wood_dark',block((.16,3.6,.10),.8),lambda p:streak(p,'4c3026','85593f',5,1),(x,1.8,-1.60)); T.add('brass',at(cord([(0,0,0),(0,.02,.14),(0,.10,.18)],.012,14,8),(x,1.95,-1.55)),'c98f36'); T.add('brass',lathe([(0,0),(.05,.01),(.055,.03),(0,.03)],12,24),'c98f36',(x,2.05,-1.37)); candle(T,(x,2.05,-1.37),.20,.03,False)
    # the blackboard and what is on it: the anatomy of a fly, how far a tongue goes, and an apple for whoever knows
    c=V(0,1.98,-1.55); T.add('slate',block((2.72,1.22,.03),.5),lambda p:mix(flatc(p,'1e3a34'),flatc(p,'3a5e52'),noise3(p*V(3,3,3),2)*.8)*(.9+.25*sm(.55,.75,noise3(p*V(2.2,9,2.2),8)))[:,None],c)
    for s in(-1,1): T.add('wood',block((2.90,.10,.085),1.),grain('7a4a30','b8804f',s+2),c+V(0,s*.645,.01)); T.add('wood',block((.10,1.36,.085),1.),grain('7a4a30','b8804f',s+5),c+V(s*1.40,0,.012))
    T.add('wood',block((2.4,.035,.13),1.),grain('7a4a30','b8804f',9),c+V(0,-.70,.06)); [T.add('cream',at(lathe([(0,-.035),(.010,-.034),(.010,.034),(0,.035)],8,12),c+V(x,-.672,.075),(0,20*i,90)),h) for i,(x,h) in enumerate(((-.5,'fff4e0'),(-.38,'f0c060'),(.6,'fff4e0')))]; T.add('wood_light',block((.16,.05,.06),1.),'c89058',c+V(.85,-.66,.075))
    z=.019; ck=lambda P,r=.0065,h='f4ecdc',n=30:T.add('cream',cord([c+V(x,y,z) for x,y in P],r,n,6),h); arc=lambda x,y,r,a=0,b=TAU,e=1.,n=26:[(x+math.cos(t)*r,y+math.sin(t)*r*e) for t in np.linspace(a,b,n)]
    ck(arc(-.80,.05,.13,e=1.5),n=0); ck(arc(-.80,.31,.075),n=0); ck(arc(-.835,.33,.026),.005,'f0c060',0); ck(arc(-.765,.33,.026),.005,'f0c060',0)
    for s in(-1,1): ck(arc(-.80+s*.24,.14,.17,e=.45),h='a8d8d0',n=0); [ck([(-.80+s*.12,.05-.09*k),(-.80+s*.24,.02-.10*k),(-.80+s*.28,-.08-.10*k)],.005) for k in range(3)]
    ck([(-.50,.42),(-.28,.42)],.004); ck([(-.50,.30),(-.34,.30)],.004); ck([(-.74,.36),(-.52,.42)],.0035); ck([(-.60,.16),(-.50,.30)],.0035)
    ck([(.02,-.22),(.02,.45)],.005); ck([(.02,-.22),(.72,-.22)],.005); ck([(.02+.0,-.20),(.18,-.16),(.34,.02),(.48,.32),(.60,.40),(.70,.12)],.009,'f0a0a0',50); ck(arc(.70,.12,.022),.005,'f0c060',0); [ck([(.12+.12*i,-.235),(.12+.12*i,-.205)],.004,n=3) for i in range(5)]
    ck([(.95,.42),(1.05,.30),(.92,.30),(1.06,.42)],.006,n=30); ck([(1.12,.38),(1.20,.38)],.005,n=3); ck([(1.12,.34),(1.20,.34)],.005,n=3); ck(arc(1.27,.36,.045,-.6,2.2),.006,n=0); ck([(1.27,.30),(1.27,.285)],.007,n=3)
    ck(arc(1.05,-.05,.17,-.25,TAU-.75,.55),.006,'a8d8a0',0); ck([(1.05,-.05),(1.21,-.075)],.005,'a8d8a0'); ck([(1.05,-.05),(1.17,-.12)],.005,'a8d8a0'); ck([(-1.18,-.42),(-.40,-.44)],.006,n=12); ck([(-1.1,-.50),(-.62,-.51)],.004,n=12)
    # lectern
    q=V(0,0,.62); T.add('wood',block((.92,.05,.52),1.),grain('7a4a30','b8804f',3),q+V(0,.80,0),(10,0,0)); T.add('wood_dark',block((.80,.76,.40),.7),grain('4c3026','85593f',4),q+V(0,.39,0)); 
    for x in(-.24,.24): T.add('wood',block((.36,.52,.03),1.),grain('6d4430','a06c48',x),q+V(x,.41,.195))
    for y in(.055,.73): T.add('wood',block((.88,.075,.46),1.),grain('7a4a30','b8804f',y),q+V(0,y,0))
    T.add('brass',at(plate(crescent(.10,40),.02,.006),q+V(-.012,.41,.212)),'e0ac45'); T.add('brass',plate(star(.036,5,.45),.016,.005),'f0c55c',q+V(.052,.42,.212)); tome(T,.34,.045,.24,(-.2,.845,.56),8,'red',seed=2); letter(T,(.16,.832,.62),-8,.30,.24,lines=True,pitch=10,k=3); candle(T,(.38,.80,.70),.17,.024)
    # benches
    for z,y in((1.52,.20),(2.35,.24)): T.add('wood_dark',block((4.6,.05,.42),1.),lambda p:streak(p,'4c3026','85593f',5,0),(0,y,z)); [T.add('wood_dark',block((.07,y,.36),1.),grain('3c241e','6a4232',x),(x,y/2,z)) for x in(-2.1,-.7,.7,2.1)]
    M=Shape('vis_mortarboard'); M.add('ink',lathe([(0,.0),(.120,.0),(.126,.02),(.118,.065),(0,.075)],24,44),lambda p:flatc(p,'3a3054')*(.9+.4*noise3(p*V(60,60,60),2))[:,None]); M.add('ink',block((.34,.014,.34),1.),lambda p:flatc(p,'4a3e6a')*(.9+.4*noise3(p*V(60,60,60),2))[:,None],(0,.080,0),(4,45,0)); M.add('amber',cord([(0,.09,0),(.09,.092,.06),(.165,.082,.11),(.172,.02,.115),(.170,-.03,.113)],.0052,30,8),'e8b050'); M.add('amber',lathe([(0,.0),(.010,-.004),(.018,-.045),(.012,-.047),(0,-.040)],14,18,lambda q,a:q*(1+.14*np.sin(a*8))[:,None]*V(1,0,1)+q*V(0,1,0)),'e8b050',(.170,-.03,.113)); M.add('amber',ball(.013),'f0c55c',(0,.092,0)); spectacles(M,(0,-.105,.205),rot(0,0,0),.052,.072,.14)
# ---- the raven's office
def office():
    T=Shape('vis_office'); boards(T,-.75,.75,-1.9,1.9,.25,'6d4430','b8804f',3,0,2.3)
    for m,ps in T.parts.items():
        for p in ps: p.v=(rot(0,90,0)@p.v.T).T; p.n=(rot(0,90,0)@p.n.T).T; p.axis=V(1,0,0)
    T.add('wood',cord([(-1.95,-.02,.76),(1.95,-.02,.76)],.030,2,16),lambda p:streak(p,'5a3a2a','a06c48',3,0)); T.add('brass',cord([(-1.95,-.066,.762),(1.95,-.066,.762)],.008,2,8),'c98f36')
    # pigeonholes, with everybody's letters in them
    rng=np.random.default_rng(8); W,H=.40,.30; T.add('wood_dark',block((3.7,2.2,.04),.5),lambda p:streak(p,'2e1c1a','4c3026',5,0),(0,1.02,-1.30)); g=lambda k:grain('5a3a2a','96644a',k)
    for i in range(10): T.add('wood',block((.035,2.2,.40),1.),g(i),(-1.8+i*W,1.02,-1.10))
    for j in range(8): T.add('wood',block((3.68,.035,.42),1.),lambda p:streak(p,'5a3a2a','a06c48',4,0),(0,-.07+j*H,-1.09))
    for i in range(9):
        for j in range(7):
            x,y=-1.8+(i+.5)*W,-.05+j*H; n=int(rng.integers(0,5))
            for k in range(n): T.add('cream',block((.30,.010,.26),.8),['f0dcb4','e0c090','d8b0a0','c8c0d0','f4e8d0'][int(rng.integers(5))],(x+rng.uniform(-.02,.02),y+.012+.0125*k,-1.06+rng.uniform(-.03,.05)),(0,rng.uniform(-9,9),0)); 
            if (i*3+j)%5==0: T.add('cream',at(cord([(-.13,0,0),(.13,0,0)],.028,3,16),(x,y+.055+.012*n,-1.0),(0,80+i*9,0)),'e8d0a0'); T.add('red_cap',at(hoop(.030,.004,20),(x,y+.055+.012*n,-1.0),(0,0,90)),'a8352f')
            T.add('brass',plate([(-.045,-.010),(.045,-.010),(.045,.010),(-.045,.010)],.004,.001),'d6a040',(x,y-.018,-.878))
    # on the desk
    letter(T,(.40,.004,.32),-14,.42,.32,lines=True,k=2); T.add('red_cap',cord([(.27,.010,.24),(.36,.011,.255),(.42,.010,.235),(.50,.010,.25)],.0030,16,6),'c03028'); T.add('red_cap',cord([(.34,.010,.36),(.45,.010,.33)],.0030,8,6),'c03028'); T.add('red_cap',cord([(.34,.010,.33),(.45,.010,.37)],.0030,8,6),'c03028')
    for k in range(8): letter(T,(-.78+.012*math.sin(k*3),.006+.010*k,.18+.01*math.cos(k*5)),20+9*math.sin(k*2.3),.36,.24,seal=['a8352f','5a3a7a','3a6a5a'][k%3],k=k)
    for k,(x,z,a) in enumerate(((-.42,.52,35),(-.98,.55,-20),(1.12,.50,18))): letter(T,(x,.004,z),a,.32,.21,seal=['5a3a7a','a8352f','3a6a5a'][k],lift=.6,k=k+20)
    o=V(1.02,0,.02); T.add('wood_dark',at(block((.40,.035,.30),1.),o+V(0,.018,0)),g(3)); [T.add('wood_dark',at(block(s_,1.),o+V(*p_)),g(4+k)) for k,(s_,p_) in enumerate((((.40,.11,.022),(0,.07,.14)),((.40,.11,.022),(0,.07,-.14)),((.022,.11,.30),(.19,.07,0)),((.022,.11,.30),(-.19,.07,0))))]; letter(T,o+V(.0,.085,-.01),6,.31,.21,seal='c03028',pitch=14,k=9); T.add('cream',plate([(-.12,-.030),(.12,-.030),(.12,.030),(-.12,.030)],.006,.002),'f0dcb4',o+V(0,.07,.151))
    o=V(.80,0,.30); T.add('slate',at(lathe([(0,0),(.055,0),(.066,.010),(.068,.045),(.050,.068),(.028,.076),(.030,.090),(.024,.092),(.020,.080),(0,.078)],40,40),o),'5a7a9a'); T.add('feather',at(sweep([V(.0,.06,0),V(.03,.20,.0),V(.085,.36,-.01),V(.17,.48,-.02)],lambda t:boxy(max(.004,.075*math.sin(min(1,max(0,t-.22)/.78)**.8*PI)**.6),.005,18,2.4),40,(0,0,1)),o),lambda p:flatc(p,'8a5a8a')*(.7+.6*noise3(p*V(30,220,30),3))[:,None]) 
    candle(T,(-.50,0,-.22),.30,.036); candle(T,(1.40,0,-.30),.21,.036); T.add('red_cap',cord([(-.20,.014,.58),(.02,.014,.50)],.013,4,12),'a8352f'); T.add('brass',at(lathe([(0,0),(.026,0),(.028,.016),(.014,.028),(.012,.075),(.022,.090),(.022,.110),(0,.118)],30,28),(.16,0,.55)),'d6a040')
    G=Shape('vis_spectacles'); spectacles(G,(0,0,0),rot(0,0,0),.026,.030,.075)
# ---- a parlor in which furniture dances, and one with just a chair
def parlor():
    T=Shape('vis_parlor'); boards(T,-4.6,4.6,-3.1,4.4,.21,'5a3a2a','a06c48',6); wall(T,-4.6,4.6,0,3.8,-3.0,'5a2c50','84487a',.90,5)
    for x in(-2.5,2.5):
        T.add('wood_dark',block((1.30,1.75,.05),.6),grain('3c241e','6a4232',2),(x,2.0,-2.97)); T.add('slate',block((1.06,1.50,.02),.5),lambda p:mix(flatc(p,'1c2350'),flatc(p,'5a5aa8'),sm(1.3,2.8,p[:,1])),(x,2.0,-2.94))
        for i in range(9): T.add('moonlight',at(plate(star(.026 if i%3 else .040,5,.42),.004,.001),(x-.44+.11*i,1.55+.95*((i*37)%10)/10,-2.925)),None)
        for a,b in(((.05,1.56,.05),(x,2.0,-2.90)),((1.10,.05,.05),(x,2.05,-2.90))): T.add('wood_dark',block(a,1.),grain('4c3026','85593f',3),b)
        for s in(-1,1): T.add('plum',at(sweep([(x+s*(.70+.10*math.exp(-((v-.62)/.16)**2)),3.05-2.35*v,-2.84) for v in np.linspace(0,1,26)],lambda t:np.array([[math.cos(a)*(.30-.15*math.exp(-((t-.62)/.13)**2))*(1+.10*math.sin(a*9)),math.sin(a)*.045*(1+.45*math.sin(a*9))] for a in np.linspace(0,TAU,60,False)]),0,(0,0,1)),(0,0,0)),cloth('6a2f62','a85a98',4)); T.add('amber',at(ball(1,(.17,.035,.065),24,12),(x+s*.80,1.59,-2.84)),'e0a040')
        T.add('brass',cord([(x-1.15,3.08,-2.84),(x+1.15,3.08,-2.84)],.022,2,12),'c98f36'); [T.add('brass',ball(.045),'d6a040',(x+s*1.17,3.08,-2.84)) for s in(-1,1)]
    T.add('brass',plate(crescent(.17,40),.02,.006),'d6a040',(-.02,2.35,-2.97)); T.add('brass',plate(star(.07,5,.45),.02,.006),'f0c55c',(.09,2.37,-2.97))
# ---- doors
def frame(T,w,h,round_,c,c2,t=.09,d=.16):
    y1=h-w/2 if round_ else h; P=[(-w/2,0),(-w/2,y1)]+([(math.cos(a)*w/2,y1+math.sin(a)*w/2) for a in np.linspace(PI,0,17)[1:-1]] if round_ else [])+[(w/2,y1),(w/2,0)]
    if round_: T.add('wood_light',sweep([(x+(t/2 if x>0 else -t/2)*(1 if y<=y1 else abs(x)/(w/2)),y+(t/2*(y-y1)/(w/2) if y>y1 else 0),0) for x,y in P],lambda q:boxy(d,t,18,3.2)[:,::-1],0,(0,0,1)),grain(c,c2,3))
    else:
        for s in(-1,1): T.add('wood_light',block((t,h+.02,d),1.),grain(c,c2,s+3),(s*(w/2+t/2),h/2,0))
        T.add('wood_light',block((w+t*2.6,t*1.1,d*1.15),1.),grain(c,c2,6),(0,h+t/2,0))
    T.add('stone',stone((w+t*3,.10,d*2.2),int(w*90),5,.3,.25),None,(0,.0,0))
def knob(T,x,y,z=.055,k=1.): T.add('brass',at(lathe([(0,0),(.034,0),(.036,.005),(.018,.010),(.014,.030),(.030,.042),(.036,.056),(.028,.070),(0,.074)],24,26),(x,y,z),stand((0,0,1))) if k==1 else at(ring_z(.050,.009,30),(x,y-.04,z+.02)),'e0ac45'); T.add('ink',ball(1,(.008,.012,.004),10,8),'120c10',(x,y-.09,z-.004))
def doors():
    z=.03; pl=lambda T,w,h,rd,m,c,c2,n=5,sd=0:[T.add(m,plate(dense([(a+.003,0),(b-.003,0)]+[(x,(h-w/2+math.sqrt(max((w/2)**2-x*x,0))) if rd else h) for x in np.linspace(b-.003,a+.003,9)],.05),.055,.008),(lambda i:lambda p:streak(p,c,c2,i+sd,1))(i),(0,.02,-z)) for i,(a,b) in enumerate(zip(np.linspace(-w/2,w/2,n+1)[:-1],np.linspace(-w/2,w/2,n+1)[1:]))]
    T=Shape('vis_door_1'); frame(T,.92,2.0,True,'c8b08a','f0dcb8'); pl(T,.92,1.98,True,'wood','3a6a5a','6aa088',5,1)         # green, with a moon to look through
    for y in(.38,1.30): T.add('iron',plate(dense([(-.44,-.032),(.18,-.022),(.27,0),(.18,.022),(-.44,.032)],.03),.012,.004),'3a3440',(0,y,.026)); [T.add('iron',ball(.013),'5a5464',(-.36+.16*i,y,.040)) for i in range(4)]
    T.add('window_light',plate(crescent(.11,36),.006,.001),None,(-.02,1.66,.024)); T.add('brass',loop([(x-.02,y+1.66,.030) for x,y in crescent(.118,36)],.009,90,8),'d6a040'); knob(T,.33,.92)
    T=Shape('vis_door_2'); frame(T,.86,1.98,False,'e0c8a0','f8e8cc'); T.add('red_cap',block((.86,1.96,.05),.6),lambda p:flatc(p,'9a3040')*(.8+.4*noise3(p*V(9,2,9),3))[:,None],(0,1.0,0))      # red, with panels
    for x in(-.19,.19):
        for y,h in((.42,.56),(1.02,.44)): T.add('red_cap',block((.29,h,.03),1.),lambda p:flatc(p,'c04a54')*(.8+.4*noise3(p*V(30,4,30),5))[:,None],(x,y,.026))
    T.add('window_light',plate([(math.cos(a)*.33,math.sin(a)*.33) for a in np.linspace(0,PI,24)],.008,.001),None,(0,1.42,.022)); T.add('brass',loop([(math.cos(a)*.34,1.42+math.sin(a)*.34,.03) for a in np.linspace(0,PI,24)],.012,90,8),'d6a040'); [T.add('brass',cord([(0,1.42,.032),(math.cos(a)*.33,1.42+math.sin(a)*.33,.032)],.007,3,8),'d6a040') for a in(.6,1.2,1.94,2.54)]; knob(T,.35,.96)
    T=Shape('vis_door_3'); R_=.88; T.add('wood_light',at(ring_z(R_+.05,.075,90),(0,R_+.02,0)),lambda p:streak(p,'c8a878','f0dcb8',4,2)); T.add('stone',stone((1.2,.12,.40),3,5,.3,.25),None,(0,.0,0))       # round, yellow, for somebody comfortable
    [T.add('amber',plate(dense([(a+.004,-math.sqrt(max(R_**2-a*a,.0009))+.0)]+[(x,-math.sqrt(max(R_**2-x*x,.0))) for x in np.linspace(a+.004,b-.004,8)]+[(x,math.sqrt(max(R_**2-x*x,0))) for x in np.linspace(b-.004,a+.004,8)],.06),.05,.007),(lambda i:lambda p:streak(p,'c08a2c','f0c060',i,1))(i),(0,R_+.02,-.02)) for i,(a,b) in enumerate(zip(np.linspace(-R_,R_,8)[:-1],np.linspace(-R_,R_,8)[1:]))]
    T.add('brass',at(lathe([(0,0),(.09,0),(.10,.012),(.05,.022),(.04,.05),(.07,.07),(.075,.09),(.05,.11),(0,.115)],24,36),(0,R_+.02,.03),stand((0,0,1))),'e0ac45'); [T.add('iron',cord([(-R_*.90,y,.036),(-.45,y+.02,.040),(-.30,y+.12*s,.040),(-.40,y+.16*s,.040)],lambda t:.020-.010*t,24,8),'3a3440') for y,s in((.52,-1),(1.30,1))]
    T=Shape('vis_door_4'); frame(T,.80,2.15,False,'5a3a58','8a5a86',.10); T.add('plum',block((.80,2.13,.05),.6),lambda p:flatc(p,'4a2a66')*(.8+.5*noise3(p*V(14,3,14),3))[:,None],(0,1.085,0))       # purple, of stars, and it is ajar in there
    [T.add('brass',plate(star(.030 if i%3 else .060,5,.42),.010,.003),'f0c55c',(-.27+.09*((i*5)%7),.35+.135*i,.024)) for i in range(12)]; T.add('brass',loop([(x,y,.028) for x,y in dense([(-.34,.10),(.34,.10),(.34,2.05),(-.34,2.05)],.05)],.009,200,8),'d6a040'); knob(T,.30,1.0)
    T=Shape('vis_door_5'); frame(T,.62,1.25,True,'b89a78','e8d0a8',.07); pl(T,.62,1.23,True,'wood','2f6a80','70b0c0',4,5); T.add('window_light',plate(disc(.10,30),.006,.001),None,(0,.92,.026)); T.add('brass',at(ring_z(.105,.011,40),(0,.92,.03)),'d6a040'); T.add('brass',cord([(-.10,.92,.032),(.10,.92,.032)],.006,2,8),'d6a040'); T.add('brass',cord([(0,.82,.032),(0,1.02,.032)],.006,2,8),'d6a040'); knob(T,.21,.56)
    T=Shape('vis_door_field'); f=lambda x,z:.10*np.sin(x*.8)*np.cos(z*.6+1)+.05*np.sin(x*2+z)-.06+1.2*sm(-12,-26,z)
    T.add('sage',land(30,f,120,170),lambda p:mix(flatc(p,'5a8868'),flatc(p,'a0c088'),sm(.25,.8,noise3(p*V(.7,.7,.7),3)))*(.84+.32*noise3(p*V(9,9,9),5))[:,None]); rng=np.random.default_rng(3); y=lambda x,z:float(f(np.array(x),np.array(z)))
    for i in range(150):
        x,z=rng.uniform(-6,6),rng.uniform(-8,3.6); h=rng.uniform(.10,.24); b=V(x,y(x,z)-.01,z)
        for k in range(4): g=k*1.6+i; T.add('leaf',cord([b,b+V(math.sin(g)*.03,h*.6,math.cos(g)*.03),b+V(math.sin(g)*.09,h,math.cos(g)*.09)],lambda t:.009*(1-t)+.0012,5,5),['5a8a4a','7aa85a'][k%2])
        if i%3==0: T.add('cream',at(plate(star(.040,6,.55),.010,.004),b+V(0,h*1.15,0),(-60+rng.uniform(-20,20),i*40,0)),['f4e4f4','f0b0c0','f4d070'][i//3%3]); T.add('amber',ball(.013,seg=10,rings=8),'e8b050',b+V(0,h*1.15+.012,0)); T.add('leaf',cord([b,b+V(0,h*1.15,0)],.005,4,6),'5a8a4a')
    for i,(x,z) in enumerate(((-7,-9),(6.5,-11),(9,-6),(-10,-14),(2,-16),(-3,-18))): VA.cloudtree(T,(x,y(x,z)-.05,z),2.6,['tree_gold','tree_rust','tree_green'][i%3],i)
# ---- the snow globe, on somebody's shelf
def globe():
    T=Shape('vis_globe_base'); T.add('wood',lathe([(0,-.02),(.74,-.02),(.80,.0),(.81,.05),(.76,.09),(.70,.115),(.695,.21),(.74,.245),(.76,.275),(.73,.305),(.64,.315),(0,.315)],80,110),lambda p:streak(p,'5a3426','a8683f',3,1)) 
    T.add('brass',hoop(.755,.014,100),'d6a040',(0,.278,0)); T.add('brass',hoop(.808,.012,100),'c98f36',(0,.045,0))
    for i in range(20): a=i/20*TAU; T.add('brass',at(plate(star(.030,5,.45) if i%2 else crescent(.032,24),.010,.003),(math.sin(a)*.700,.163,math.cos(a)*.700),(0,math.degrees(a),0)),'e6b54e') if abs(a-0)>.35 and abs(a-TAU)>.35 else None
    T.add('brass',at(plate(dense([(-.19,-.045),(.19,-.045),(.21,0),(.19,.045),(-.19,.045),(-.21,0)],.02),.014,.005),(0,.163,.698)),'d6a040')
    f=lambda x,z:.36+.050*np.exp(-(x*x+z*z)/.05)+.016*np.sin(x*11+1)*np.cos(z*9)-.05*sm(.45,.62,np.hypot(x,z)); T.add('snow',land(.615,f,40,90),lambda p:mix(flatc(p,'b8c4e0'),flatc(p,'fbfaff'),sm(.30,.41,p[:,1]))); y=lambda x,z:float(f(np.array(x),np.array(z))); rng=np.random.default_rng(4)
    for i in range(15):
        a=i*2.39+.4; r=.27+.24*((i*7)%10)/10; x,z=math.sin(a)*r,math.cos(a)*r
        if z>.2 and abs(x)<.13: continue
        h=.13+.09*((i*3)%5)/5; b=V(x,y(x,z)-.006,z); T.add('wood_dark',cord([b,b+V(0,h*.35,0)],.007,3,8),'5a3a2a')
        for k in range(4): u=k/4; T.add('pine_light',at(lathe([(0,.0),(h*.30*(1-u*.72),.0),(h*.31*(1-u*.72),h*.03),(h*.15*(1-u*.8),h*.20),(0,h*.36)],12,20,lambda q,g,k=k:q*(1+.13*np.sin(g*7+k))[:,None]*V(1,0,1)+q*V(0,1,0)),b+V(0,h*(.20+.19*k),0)),lambda p,b=b,h=h,u=u:mix(flatc(p,'2f5a4a'),flatc(p,'eef2ff'),.9*sm(h*(.27+.76*u*.25*4*.25),h*(.40+.76*u),p[:,1]-b[1])))
    F=Shape('vis_tower_foot')      # in the measures of the tower, whose floor is at 0
    for j in range(7):
        r=6.12+.17*j; n=26
        for i in range(n): a=(i+.5*(j%2))/n*TAU; F.add('stone',at(block((TAU*r/n*.97,.74,.5),1.6),(math.sin(a)*(r-.2),-.55-.76*j,math.cos(a)*(r-.2)),(0,math.degrees(a),0)),lambda p,i=i,j=j:np.tile(col('8a8078')*(.75+.45*((i*7+j*5)%9)/9),(len(p),1)))
    F.add('wood',plate([(-.75,0),(.75,0)]+[(math.cos(a)*.75,1.5+math.sin(a)*.75) for a in np.linspace(0,PI,14)],.3,.05),grain('6d4430','b07a50',2),(0,-4.7,6.85)); F.add('stone',loop([(-.95,-4.7,7.0),(.95,-4.7,7.0)]+[(math.cos(a)*.95,-3.2+math.sin(a)*.95,7.0-.12*math.sin(a)) for a in np.linspace(0,PI,10)],.20,60,8),'b0a498')
    # what else is on the shelf
    S=Shape('vis_shelf'); boards(S,-.9,.9,-3.4,3.4,.36,'5a3a2a','a06c48',4,0,9.)
    for m,ps in S.parts.items():
        for p in ps: p.v=(rot(0,90,0)@p.v.T).T; p.n=(rot(0,90,0)@p.n.T).T; p.axis=V(1,0,0)
    for i in range(11): S.add('wood_dark',block((.60,3.6,.05),.8),(lambda i:lambda p:streak(p,'2e1c1a','5a3a30',i,1))(i),(-3.0+i*.605,1.6,-.95))
    x=1.12
    for i,(w,h,c) in enumerate(((.16,1.05,'8a2f2c'),(.21,1.22,'4f6a44'),(.13,.98,'b5792c'),(.19,1.16,'4a5a7a'),(.24,1.30,'6a3560'),(.15,1.02,'7a3f2a'),(.20,1.12,'3a6a6a'))):
        lean=0 if i<6 else 0; o=V(x+w/2,0,-.42); S.add('plum' if c=='6a3560' else 'leather',at(sweep([(0,q,0) for q in np.linspace(.012,h,20)],lambda t:np.array([[w/2*math.cos(a),(.030*abs(math.sin(a)) if math.sin(a)>0 else -.012)+.36] for a in np.linspace(0,TAU,28,False)]),0,(0,0,1)),o),(lambda c,i:lambda p:flatc(p,c)*(.72+.5*noise3(p*V(14,14,14),i))[:,None])(c,i))
        for s in(-1,1): S.add('plum' if c=='6a3560' else 'leather',block((.022,h,.74),1.),(lambda c:lambda p:flatc(p,c)*.85)(c),o+V(s*(w/2-.011),h/2,0))
        S.add('cream',block((w-.04,h-.05,.68),.6),lambda p:mix(flatc(p,'e6d3a8'),flatc(p,'a88a5a'),noise3(p*V(90,3,3),2)),o+V(0,h/2,-.01))
        for q in(.12,.2,.78,.86): S.add('brass',at(cord([(math.cos(a)*(w/2+.002),h*q,.362+.032*math.sin(a)) for a in np.linspace(0,PI,14)],.007,0,6),o),'d6a040')
        S.add('brass',at(plate(star(w*.22,5,.45) if i%2 else crescent(w*.24,24),.006,.002),o+V(0,h*.52,.392)),'e6b54e'); x+=w+.006
    x=-1.35; S.add('slate',at(lathe([(0,0),(.20,0),(.26,.04),(.29,.20),(.27,.40),(.17,.56),(.10,.64),(.10,.78),(.13,.82),(.11,.84),(.08,.80),(0,.78)],60,60),(x,0,-.30)),lambda p:mix(flatc(p,'2f4a5a'),flatc(p,'7aa0a8'),noise3(p*V(6,6,6),4))); S.add('wood_light',lathe([(0,0),(.075,0),(.09,.14),(0,.15)],12,30),'c89058',(x,.80,-.30)); candle(S,(-1.98,0,.05),.62,.075,False)
    S.add('brass',at(lathe([(0,0),(.17,0),(.19,.02),(.17,.045),(.09,.05),(0,.05)],20,40),(-1.98,0,.05)),'c98f36')
# ---- high above the clouds
def jellies():
    for i,(h,c1,c2) in enumerate(((1.,'5fd8d0','d8fff8'),(1.35,'8a78e8','e8deff'),(.75,'e090c8','ffe8f4'))):
        T=Shape(f'vis_jelly_{i}'); n=16
        def bell(q,a,h=h): y=q[:,1]; e=sm(.10,-.06,y); return np.stack([q[:,0]*(1+.05*np.cos(a*n)*e),y+.022*np.cos(a*n)*e,q[:,2]*(1+.05*np.cos(a*n)*e)],1)
        out=[(0,.30*h),(.09,.292*h),(.18,.255*h),(.25,.185*h),(.29,.09*h),(.30,.0),(.285,-.05)]; T.add('cream',lathe(out[::-1],60,96,bell),lambda p,c1=c1,c2=c2:mix(flatc(p,c1),flatc(p,c2),np.clip(.75*np.abs(np.cos(np.arctan2(p[:,0],p[:,2])*n/2))**14+.5*sm(.0,-.05,p[:,1]),0,1)))
        inn=[(0,.20*h),(.08,.19*h),(.15,.14*h),(.18,.05*h),(.14,.0)]; T.add('amber',lathe(inn[::-1],30,40),lambda p,c2=c2:mix(flatc(p,'f0b060'),flatc(p,c2),.4))
        for k in range(4): a=k/4*TAU+.4; T.add('amber',at(ring_z(.045,.012,24),(math.sin(a)*.09,.13*h,math.cos(a)*.09),(80,math.degrees(a),0)),'ffd090')
        for k in range(18): a=k/18*TAU; l=(.65+.5*((k*7)%5)/5)*h; T.add('cream',cord([(math.sin(a)*.275,-.04,math.cos(a)*.275)]+[(math.sin(a+.25*math.sin(u*4+k))*(.27-.07*u),-.04-l*u,math.cos(a+.25*math.sin(u*4+k))*(.27-.07*u)) for u in np.linspace(.12,1,9)],lambda t:.0065*(1-t)+.0014,40,6),lambda p,c1=c1,c2=c2:mix(flatc(p,c2),flatc(p,c1),sm(0,-.8,p[:,1])))
        for k in range(5):      # frills in the middle
            a=k/5*TAU; l=(.75+.1*k)*h; T.add('cream',sweep([(math.sin(a)*.07+.05*math.sin(u*5+k),.06-l*u,math.cos(a)*.07+.05*math.cos(u*4+k)) for u in np.linspace(0,1,36)],lambda t,k=k:np.array([[(.055*(1-t)**.6+.006)*(1 if q<.5 else -1)*(1+.0)*abs(math.cos(q*TAU)),.004*math.sin(q*TAU)+.018*(1-t)*math.sin(t*46+k)*math.cos(q*TAU)] for q in np.linspace(0,1,14,False)]),0,(0,0,1)),lambda p,c2=c2,c1=c1:mix(flatc(p,c2),flatc(p,c1),noise3(p*V(18,18,18),2)))
    T=Shape('vis_cloud_sea'); f=lambda x,z:.34*np.abs(np.sin(x*.85+.6*np.sin(z*.7)))+.26*np.abs(np.sin(z*1.05+x*.35+1))+.14*np.abs(np.sin(x*2.1+z*1.7))+.07*np.abs(np.sin(x*4.3-z*3.1+1))+.5*sm(-6,-16,z)*np.abs(np.sin(x*.33+1)); T.add('snow',land(26,f,170,230),lambda p:mix(flatc(p,'3f6a90'),flatc(p,'d0f0f0'),sm(.10,.75,p[:,1]+.25*noise3(p*V(2,2,2),3)))*(.9+.2*noise3(p*V(7,7,7),4))[:,None])
    for i,(x,z,s) in enumerate(((-5.2,-9,1.3),(4.6,-10,1.7),(9.5,-12,1.4))): T.add('mountain_far',lathe([(1.5*s,0),(1.1*s,.5*s),(.62*s,1.15*s),(.26*s,1.75*s),(.08*s,2.1*s),(0,2.15*s)],50,44,lambda q,a,i=i:q*(1+.16*np.sin(a*5+i+q[:,1]*2)+.09*np.sin(a*11+i))[:,None]*V(1,0,1)+q*V(0,1,0)),lambda p,s=s:mix(flatc(p,'3a5a7a'),flatc(p,'e8f4ff'),sm(1.25*s,1.45*s,p[:,1]+.22*noise3(p*V(3,1,3),4))),(x,.0,z))
    T.add('moonlight',ball(1.,seg=48,rings=30),None,(6.5,6.2,-22)) 
# ---- mugs on the march
def parade():
    T=Shape('vis_mug_foam'); 
    def fluff(q,a): return q*(1+.09*np.sin(a*5+1)*np.sin(q[:,1]*90)+.05*np.sin(a*11))[:,None]
    T.add('snow',at(lathe([(0,-.010),(.050,-.010),(.0560,.004),(.0600,.016),(.0520,.030),(.032,.040),(.012,.044),(0,.045)],40,48,fluff),(0,.135,0)),lambda p:mix(flatc(p,'e8c888'),flatc(p,'fffaf0'),sm(.13,.165,p[:,1]))); rng=np.random.default_rng(2)
    for i in range(16): a=i*2.4; r=.012*i**.5+.006; T.add('snow',ball(rng.uniform(.006,.013),seg=12,rings=8),'fffaf0',(math.sin(a)*r,.172-r*.22,math.cos(a)*r))
    for a,l in((.4,.05),(2.2,.034),(4.1,.062)): T.add('snow',cord([(math.sin(a)*.054,.150,math.cos(a)*.054),(math.sin(a)*.066,.140,math.cos(a)*.066),(math.sin(a)*.069,.135-l,math.cos(a)*.069)],lambda t:.009+.003*t,14,10),'fff4e0')
    B=Shape('vis_bar'); boards(B,-3.,3.,-6.5,2.6,.42,'7a4a30','c89058',5,0,3.2); rng=np.random.default_rng(6)
    for i in range(16): x,z=rng.uniform(-1.7,1.7),rng.uniform(-3,1.8); B.add('beer',ball(1,(rng.uniform(.02,.06),.003,rng.uniform(.02,.05)),18,8),None,(x,.001,z))
    F=Shape('vis_banner'); F.add('wood_light',cord([(0,0,0),(.003,.30,0),(0,.62,0)],.0085,6,12),grain('8a5a34','c89058',3)); F.add('brass',ball(.017),'f0c55c',(0,.63,0)); F.add('red_cap',sheet(26,14,lambda u,v:V(.30*u*(1-.22*(1-abs(2*v-1))*(u>.8)*(u-.8)*5),.60-.21*v-.02*math.sin(u*4),.022*math.sin(u*9)*u),(0,0,1),True),cloth('9a2f34','d05a50',3)); F.add('brass',at(plate(star(.040,5,.45),.004,.001),(.12,.485,.024)),'f0c55c'); F.add('brass',at(plate(star(.040,5,.45),.004,.001),(.12,.485,-.012),(0,180,0)),'f0c55c')
    D=Shape('vis_keg_wall'); wall(D,-14,14,-1.5,6,-6.6,'7a4a30','b0744a',.0,4)
run('visions',great,ash,giants,lecture,office,parlor,doors,globe,jellies,parade)
