# The railway of the high shelf: engine, coaches, wagon and freight, rails, ledges, the book with a tunnel through it,
# the station at the small house, and what lies under the floor. The way itself is in rail.py.
# Cars are made ten times too large (so that they get enough points) and shrunk at the end; they face +Z, rails at 0.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
import rail
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'dye.py')).read())
TUNNEL='res://props/railway/tunnel.tres'; GLOW='res://props/railway/lamp_glow.tres'; WATER='res://props/railway/grotto_water.tres'
BIG=[]
def Car(n): h=Hero(n); BIG.append(h); return h
def wide(h,k): return lambda p:p
def grainy(h,mat,s=(3,3,60),k=.3,seed=0): c=dye(mat,h); return lambda p:np.outer(1-k/2+k*noise3(p*V(*s),seed),c)
def orient(v,f,out):
    n=normals(v,f)
    if np.einsum('ij,ij->',n,out)<0: n=-n
    c=np.einsum('ij,ij->i',np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]),n[f].sum(1)); return n,np.where(c[:,None]>0,f[:,::-1],f)
def sweep(P,prof,closed=True,inward=False,ends=False,rings=None):
    # an outline (x to the side, y up) along a way; prof may be a function of the share of the way
    P=np.asarray(P,float); d=np.gradient(P,axis=0); d[:,1]=0; d=unit(d); s=np.stack([d[:,2],0*d[:,0],-d[:,0]],1); rows=[]; mid=[]; m=len(P)
    if rings is not None: rows=list(rings); mid=[np.tile(r.mean(0),(len(r),1)) for r in rows]
    for i in range(m if rings is None else 0): q=np.asarray(prof(i/(m-1),i) if callable(prof) else prof,float); rows.append(P[i]+s[i]*q[:,:1]+V(0,1,0)*q[:,1:]); c=q.mean(0); mid.append(np.tile(P[i]+s[i]*c[0]+V(0,c[1],0),(len(q),1)))
    k=len(rows[0]); v=np.concatenate(rows); mid=np.concatenate(mid); I=np.arange(m*k).reshape(m,k); J=np.roll(I,-1,1) if closed else I[:,1:]; I_=I if closed else I[:,:-1]
    q=np.stack([I_[:-1],J[:-1],J[1:],I_[1:]],-1).reshape(-1,4); f=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]])
    if ends:
        for e in(I[0],I[-1]): f=np.concatenate([f,np.array([[e[0],e[j],e[j+1]] for j in range(1,k-1)])])
    n,f=orient(v,f,(mid-v) if inward else (v-mid)); p=Piece(v,n,f,None,(1,0,0),'soft'); p.wear=np.zeros(len(v)); return p
def ring2(P,n): P=np.array(P); return P
def at_of(P,i): d=P[min(i+1,len(P)-1)]-P[max(i-1,0)]; d[1]=0; d=d/np.linalg.norm(d); return P[i],d,np.array([d[2],0,-d[0]])
def frame(d): return np.stack([np.array([d[2],0,-d[0]]),V(0,1,0),d],1)

# ------------------------------------------------ cars
def starwheel():
    T=Car('train_wheel'); T.put('brass',hoop(.150,.030,40,1.5,10),(0,0,0),(0,0,90)); T.put('wood_dark',lathe([(0,-.022),(.128,-.022),(.135,0),(.128,.022),(0,.022)],0,36),(0,0,0),(0,0,90),tint=.8)
    for s in(-1,1): T.put('brass',plate(star(.118,5,.46),.012,.004),(s*.022-(.012 if s<0 else 0),0,0),(0,90,0)); T.put('brass',ball(.034,(.6,1,1),16,8),(s*.036,0,0))
def underframe(T,L,col='wood_dark'):
    T.put(col,block((.62,.11,L-.10),.9),(0,.245,0)); 
    for s in(-1,1):
        T.put('iron',rope([(0,.235,s*(L/2-.08)),(0,.225,s*(L/2+.02)),(0,.255,s*(L/2+.075)),(0,.295,s*(L/2+.045))],.020,12)); T.put('iron',block((.62,.08,.05),.9),(0,.235,s*(L/2-.045)))
        for x in(-.20,.20): T.put('brass',lathe([(0,0),(.022,0),(.022,.05),(.048,.055),(.050,.075),(0,.082)],0,20),(x,.235,s*(L/2-.03)),(90*s,0,0))
def engine():
    T=Car('train_engine'); underframe(T,1.80,'plum_dark')
    # the boiler is a kettle that went to sea
    R=[(0,-.30),(.27,-.30),(.30,-.27),(.315,-.10),(.325,.15),(.315,.45),(.300,.62),(.270,.66),(0,.66)]
    T.put('plum',lathe(R,0,56),(0,.62,.12),(90,0,0),tint=lambda p:np.outer(.85+.35*noise3(p*4,2),(1.12,.95,1.05)))
    for z,r in((-.12,.322),(.18,.331),(.48,.319)): T.put('brass',hoop(r,.016,56,1.6,10),(0,.62,.12+z),(90,0,0))
    # its face: a moon that has heard about timetables
    f=join(.05,ell((0,0,0),(.285,.285,.10)),ell((0,-.02,.095),(.042,.060,.055)),ell((-.145,-.055,.055),(.070,.055,.045)),ell((.145,-.055,.055),(.070,.055,.045)),ell((0,-.205,.050),(.075,.045,.040)),chain([(-.185,.115,.055),(-.115,.150,.075),(-.050,.120,.080)],.020,8),chain([(.185,.115,.055),(.115,.150,.075),(.050,.120,.080)],.020,8))
    f=cut(.012,f,chain([(-.110,-.095,.090),(-.060,-.128,.105),(0,-.138,.108),(.060,-.128,.105),(.110,-.095,.090)],.014,10))
    T.put('brass',skin(f,(-.32,-.32,-.12),(.32,.32,.18),.013),(0,.62,.80),tint=lambda p:1.12+.0*p[:,0])
    for s in(-1,1): T.put('ink',ball(.026,(1,1.25,.6),16,10),(s*.098,.662,.893)); T.put('star_white',ball(.008,(1,1,.6),10,6),(s*.098+.008,.676,.910))
    T.put('copper',hoop(.292,.026,56,1.3,10),(0,.62,.785),(90,0,0))
    # chimney with a crown, dome, whistle
    T.put('copper',lathe([(0,.0),(.115,.0),(.100,.05),(.078,.12),(.076,.30),(.090,.38),(.128,.45),(.150,.47),(.150,.505),(.128,.515),(.095,.50),(.085,.44),(0,.42)],0,40),(0,.90,.56)); T.put('brass',hoop(.080,.014,36,1.4),(0,1.08,.56))
    for i in range(7): a=i*TAU/7; T.put('brass',ball(.018,(1,1.4,1),12,8),(math.sin(a)*.140,1.42,.56+math.cos(a)*.140))
    T.put('brass',lathe([(0,0),(.115,0),(.120,.02),(.095,.04),(.098,.11),(.070,.165),(.020,.185),(.018,.205),(0,.215)],0,36),(0,.915,.24)); T.put('brass',lathe([(0,0),(.018,0),(.018,.07),(.034,.075),(.034,.135),(.012,.150),(0,.155)],0,20),(.10,.925,.02))
    # lantern before the chimney: its light is a mesh of its own
    T.put('brass',lathe([(0,0),(.060,0),(.066,.015),(.052,.022),(0,.022)],0,28),(0,.938,.735)); T.put('brass',lathe([(.062,0),(.058,.03),(.020,.055),(.012,.075),(0,.08)],0,28),(0,1.055,.735))
    for i in range(4): a=i*TAU/4+.785; T.put('brass',rope([(math.sin(a)*.052,.955,.735+math.cos(a)*.052),(math.sin(a)*.052,1.06,.735+math.cos(a)*.052)],.007))
    # a moustache in place of a cowcatcher
    for s in(-1,1): T.put('brass',rope([(0,.21,.93),(s*.12,.165,.97),(s*.24,.155,.95),(s*.33,.20,.90),(s*.345,.27,.88),(s*.30,.30,.90),(s*.275,.265,.91)],lambda t:.036*(1-t*.62)+.006,40))
    # the cab, open above: whoever rides behind wants to see something
    T.put('wood',block((.84,.05,.62),.9),(0,.315,-.56),tint=grainy('8a5a35','wood'))
    o=[(-.30,.0),(.28,.0),(.28,.40),(.20,.47),(.10,.40),(-.02,.31),(-.14,.30),(-.24,.40),(-.30,.44)]; o=[tuple(q) for q in spline(o+[o[0]],64)[:-1]]
    for s in(-1,1): T.put('plum',plate(o,.045,.012),(s*.40-.0225,.33,-.54),(0,-90,0) if s<0 else (0,-90,0),tint=lambda p:np.outer(1+.2*noise3(p*5,3),(1.15,.95,1.05))); T.put('brass',plate(crescent(.085),.012,.004),(s*.426-(.012 if s<0 else 0),.50,-.50),(0,90,0))
    T.put('plum_dark',block((.78,.46,.05),.8),(0,.56,-.215)); T.put('brass',lathe([(0,0),(.050,0),(.050,.016),(0,.016)],0,28),(-.13,.70,-.243),(-90,0,0)); T.put('brass',lathe([(0,0),(.036,0),(.036,.016),(0,.016)],0,28),(.13,.73,-.243),(-90,0,0)); T.put('ember',plate(disc(.065),.008,.002),(0,.47,-.250),(0,180,0))
    T.put('wood_dark',block((.34,.12,.20),1),(0,.40,-.68)); T.put('red_cap',block((.34,.06,.21),1.6),(0,.475,-.68)); T.put('brass',rope([(.22,.33,-.36),(.24,.50,-.40),(.23,.60,-.43)],.012,8)); T.put('red_cap',ball(.030,(1,1,1),16,10),(.23,.61,-.435))
    L=Car('train_lamp'); L.put(GLOW,ball(.040,(1,1.2,1),20,12),(0,1.005,.735))
    # wood for the fire, stacked behind the seat
    for i,(x,y) in enumerate([(-.2,.37),(-.07,.37),(.06,.37),(.19,.37),(-.13,.46),(0,.46),(.13,.46)]): T.put('wood_light' if i%2 else 'wood',lathe([(0,-.29),(.055,-.29),(.058,0),(.054,.29),(0,.29)],0,14,lambda q,g,i=i:q*(1+.06*np.sin(g*3+i))[:,None]*V(1,0,1)+q*V(0,1,0)),(x,y,-.835),(0,0,90) if False else (90,0,90),k=(1,.42,1)) if False else T.put('wood_light' if i%2 else 'wood',ball(.052,(1,1,.55),14,8),(x,y,-.835))
def mouse(T,cap,coat,pose='drive',seed=0):
    # sits at the origin, looks along +Z; one is .62 high
    H=dye('fur','9a8471') if 'fur' in MAT else 1; g=lin('8f7a68')/np.maximum(alb('fur'),.01); W=lin('d9b8a4')/np.maximum(alb('fur'),.01)
    body=join(.06,ell((0,.17,-.02),(.155,.185,.150)),ell((0,.31,0),(.105,.110,.100))); head=join(.045,ell((0,.455,.035),(.105,.098,.108)),ell((0,.430,.130),(.050,.045,.070)),ell((0,.432,.185),(.022,.020,.022)))
    arms=[chain([(s*.105,.315,.02),(s*.150,.250,.10),(s*(.10 if pose=='drive' else .13),.255 if pose=='drive' else .20,.205 if pose=='drive' else .15)],[.042,.036,.030],8) for s in(-1,1)]; feet=[ell((s*.085,.030,.115),(.045,.032,.085)) for s in(-1,1)]
    if pose=='wave': arms[1]=chain([(.105,.325,.0),(.185,.400,.04),(.215,.520,.05)],[.042,.034,.030],8)
    f=join(.022,join(.03,body,head),*arms,*feet); c=lin(coat)/np.maximum(alb('fur'),.01)
    def tint(p):
        k=.85+.3*noise3(p*24,seed); o=np.outer(k,g); b=(p[:,1]<.345+.02*np.sin(p[:,0]*30))&(p[:,1]>.055); o[b]=np.outer(k,c)[b]; belly=(p[:,2]>.105)&(np.abs(p[:,0])<.012)&b; o[belly]*=.6; nose=p[:,2]>.196; o[nose]=lin('d07a78')/np.maximum(alb('fur'),.01); hand=(p[:,2]>.19)&(p[:,1]<.30)&(np.abs(p[:,0])>.06); o[hand]=W; return o
    T.put('fur',skin(f,(-.28,-.02,-.22),(.28,.62,.24),.0115),tint=tint)
    for s in(-1,1):
        T.put('fur',lathe([(0,-.010),(.055,-.010),(.066,0),(.058,.012),(.040,.004),(0,.0)],0,28),(s*.092,.548,-.005),(78,s*18,0),tint=lambda p:np.where((np.linalg.norm(p-V(s*.092,.548,.0),axis=1)<.045)[:,None],lin('d79a92')/np.maximum(alb('fur'),.01),g)); T.put('ink',ball(.0145,(1,1.15,.8),14,9),(s*.052,.478,.121)); T.put('star_white',ball(.0045,(1,1,1),8,6),(s*.052+.004,.485,.133))
        for k in(-1,0,1): T.put('ivory',rope([(s*.030,.432+k*.006,.168),(s*.085,.440+k*.022,.165),(s*.130,.436+k*.036,.150)],lambda t:.0024*(1-t*.7),6))
    T.put('fur',rope([(0,.06,-.13),(.05,.03,-.22),(.16,.03,-.24),(.23,.045,-.17),(.24,.07,-.10)],lambda t:.018*(1-t*.75),24),tint=W)
    if cap=='driver':
        T.put('orb_sea',lathe([(0,.088),(.050,.086),(.086,.066),(.092,.038),(.080,.020),(.080,0),(0,0)],0,36,lambda q,g:q+V(0,0,-.10)*q[:,1:2]),(0,.535,.022),(8,0,0)); T.put('orb_sea',plate([(math.sin(t)*.080,-.055+math.cos(t)*.075) for t in np.linspace(-1.45,1.45,20)],.010,.003),(0,.552,.075),(-78,0,0),tint=.8) if False else T.put('ink',ball(.075,(1,.10,.62),24,8),(0,.548,.095)); T.put('brass',plate(star(.018,5,.45),.006,.0015),(0,.585,.103))
    elif cap=='straw': T.put('wood_light',lathe([(0,.075),(.048,.074),(.062,.055),(.064,.012),(.135,.004),(.140,-.002),(.130,-.006),(0,-.004)],0,40),(0,.548,.018),(-6,0,8)); T.put('red_cap',hoop(.065,.009,36,1.5),(0,.566,.018),(-6,0,8))
    elif cap=='night': T.put('lilac',rope([(0,.535,.02),(0,.600,.0),(.03,.655,-.05),(.09,.640,-.10),(.12,.575,-.12)],lambda t:.080*(1-t)**.8+.012,24)); T.put('star_white',ball(.022,(1,1,1),14,9),(.125,.560,-.122))
def driver(): T=Car('train_driver'); mouse(T,'driver','3e5a78')
def coach(name,mat,trim,hue=(1,1,1)):
    T=Car(name); underframe(T,1.44); T.put('wood',block((.90,.05,1.30),.9),(0,.315,0),tint=grainy('9a6a40','wood'))
    top=lambda z:.60+.17*abs(z/.65)**2.2+.05*math.exp(-(z/.12)**2); zs=np.linspace(-.66,.66,45); o=[(z,.30) for z in zs[::4]]+[(z,top(z)) for z in zs[::-1]]
    for s in(-1,1):
        T.put(mat,plate(o,.045,.012),(s*.45-.0225,0,0),(0,-90,0),tint=lambda p:np.outer(.9+.25*noise3(p*V(3,14,3),4),hue)); T.put(trim,rope([(s*.45,top(z)+.004,z*1.0) for z in zs],.022)); T.put(trim,rope([(s*.476,.36,z) for z in np.linspace(-.60,.60,14)],.010))
        for z,k in((-.38,0),(0,1),(.38,0)): T.put(trim,plate(star(.075,5,.45) if k else crescent(.058),.012,.004),(s*.476-(.012 if s<0 else 0),.50,-z),(0,90,0))
    for s in(-1,1):
        e=[(-.43,.30),(.43,.30),(.43,.76),(.30,.83),(.14,.90),(0,.93),(-.14,.90),(-.30,.83),(-.43,.76)]
        if s>0: e=[(x,min(y,.62+.3*(y-.62)) if y>.62 else y) for x,y in e]
        T.put(mat,plate(e,.045,.012),(0,0,s*.655-.0225),tint=hue); 
        for x in(-.45,.45): T.put(trim,lathe([(0,0),(.030,0),(.030,.50),(.040,.51),(.022,.53),(.036,.565),(.022,.60),(0,.605)],0,20),(x,.29,s*.655))
    for z in(-.40,.20):
        T.put('wood_dark',block((.80,.13,.26),.8),(0,.385,z)); T.put('plum',block((.80,.085,.30),1.8),(0,.475,z+.005),tint=lambda p:1.1+.2*noise3(p*12,5)); back=[(-.40,.40),(.40,.40),(.40,.70),(.24,.77),(0,.80),(-.24,.77),(-.40,.70)]
        if z>0: T.put('wood',plate([(x,y) for x,y in back],.040,.012),(0,0,z-.17),tint=grainy('8a5a35','wood'))
        for x in(-.2,0,.2): T.put('brass',ball(.012,(1,.5,1),10,6),(x,.516,z+.005))
        T.put('plum',block((.72,.22,.05),1.8),(0,.63,z-.112 if z>0 else -.605),tint=1.1)
def wagon():
    T=Car('train_wagon'); underframe(T,1.24)
    for i in range(7): T.put('wood_light' if i%2 else 'wood',block((.115,.055,1.10),.9),(-.36+i*.12,.32,0),tint=grainy(('9c7146','7f5735','8d6440')[i%3],'wood_light' if i%2 else 'wood'))
    for s in(-1,1):
        for z in(-.50,0,.50): T.put('wood_dark',lathe([(0,0),(.028,0),(.028,.21),(.040,.23),(.026,.26),(0,.265)],0,18),(s*.40,.32,z))
        T.put('rope',rope([(s*.40,.50-.035*math.sin(abs((z+.5)%.5)/.5*math.pi),z) for z in np.linspace(-.50,.50,33)],.014))
    for s in(-1,1): T.put('rope',rope([(x,.50-.045*math.cos(x/.40*math.pi/2),s*.50) for x in np.linspace(-.40,.40,15)],.014))
def freight():
    T=Car('cargo_button')
    def button(T,at,r,col,mat='ivory',R=None,tilt=None):
        p=lathe([(0,.030),(r*.62,.030),(r*.72,.046),(r*.90,.058),(r,.040),(r*.98,.012),(r*.80,0),(0,0)],0,48); T.put(mat,p,at,R,tint=dye(mat,col)); 
        q=T.parts[mat][-1]
        for i in range(4): a=i*TAU/4+.785; o=V(math.sin(a)*r*.26,.0312,math.cos(a)*r*.26); M=np.eye(3) if R is None else rot(*R); T.put('ink',lathe([(0,.0),(r*.095,.0),(r*.095,.004),(0,.005)],0,16),tuple(M@o+V(*at)),R)
    button(T,(0,.355,0),.36,'b8763a'); button(T,(.03,.415,.02),.30,'7a3f6a',R=(3,20,-3)); button(T,(-.02,.485,-.01),.25,'cfc3a4',R=(-4,50,2)); button(T,(.10,.60,.33),.19,'4d7f8a',R=(62,10,0))
    T=Car('cargo_crumb'); f=join(.10,ell((0,.52,0),(.34,.20,.30)),ell((.18,.60,.12),(.17,.16,.15)),ell((-.20,.57,-.10),(.18,.18,.17)),ell((-.05,.70,.05),(.15,.10,.14))); f2=lambda p:f(p)+.030*(noise3(p*13,3)-.5)+.022*(noise3(p*31,5)-.3); T.put('wood_light',skin(f2,(-.45,.25,-.42),(.45,.88,.42),.016),tint=lambda p:mix(lin('e8c98e'),lin('a8683a'),sm(.55,.75,noise3(p*7,9))*.8+.2*(p[:,1]>.72))/np.maximum(alb('wood_light'),.01))
    for s in(-1,1): T.put('rope',rope([(-.44,.36,s*.15),(-.30,.72,s*.13),(0,.80,s*.12),(.28,.74,s*.14),(.44,.36,s*.15)],.012,24))
    T=Car('cargo_marble'); T.put('wood_dark',hoop(.21,.045,40),(0,.385,0)); m=ball(.30,(1,1,1),56,32); T.put('orb_sea',m,(0,.655,0),(20,0,30),tint=lambda p:mix(lin('2f6f7a'),lin('e8a94a'),sm(.50,.60,noise3((p+V(0,0,0))*5+np.sin(p[:,1:2]*9)*1.2,4)))/np.maximum(alb('orb_sea'),.01))
    T=Car('cargo_letter'); env=block((.74,.055,.50),1.2); T.put('paper',env,(0,.385,0),(0,4,0),tint=1.05); 
    for s in(-1,1): T.put('paper',rope([(s*.355,.415,-.235),(0,.418,.03)],.006),(0,0,0),(0,4,0),tint=.62)
    T.put('red_cap',lathe([(0,0),(.075,0),(.085,.010),(.070,.022),(.045,.016),(0,.016)],0,28,lambda q,g:q*(1+.07*np.sin(g*5))[:,None]*V(1,0,1)+q*V(0,1,0)),(0,.413,.03)); T.put('brass',plate(crescent(.030),.006,.002),(0,.436,.03),(-90,0,0)); T.put('lilac',block((.60,.045,.40),1.2),(.03,.44,-.30),(28,12,0)) if False else None
    T.put('rope',rope([(-.40,.36,.0),(-.38,.425,0),(0,.424,0),(.38,.425,0),(.40,.36,0)],.011,20))
    T=Car('cargo_thimble'); T.put('brass',shell([(.24,.0),(.215,.18),(.185,.34),(.165,.345),(.155,.335),(.190,.16),(.205,.02)],0,48,lambda q,g:q*(1-.018*np.clip(np.sin(g*22)*np.sin(q[:,1:2].ravel()*70),0,1))[:,None]*V(1,0,1)+q*V(0,1,0)),(0,.70,0),(180,0,0)); T.put('soot',lathe([(0,0),(.200,0),(.19,.02),(0,.03)],0,32),(0,.66,0)); T.put('brass',lathe([(0,0),(.165,0),(.165,.01),(0,.01)],0,32),(0,.355,0))
    for i in range(9): a=i*TAU/9; T.put('leaf' if i%2 else 'sage',ball(.085,(.42,.14,1),16,8),(math.sin(a)*.10,.74+.02*(i%3),math.cos(a)*.10),(-28-10*(i%3),math.degrees(a),0))
    T.put('leaf',rope([(0,.68,0),(.02,.85,.01),(-.01,1.0,.02)],.016,12))
    for i in range(6): a=i*TAU/6; T.put('lilac',ball(.075,(.62,.22,1),16,9),(-.01+math.sin(a)*.068,1.03,.02+math.cos(a)*.068),(-24,math.degrees(a),0))
    T.put('amber',ball(.040,(1,.7,1),16,10),(-.01,1.045,.02))
    # somebody with a suitcase, in no hurry
    T=Car('cargo_snail'); foot=join(.05,chain([(0,.40,-.36),(0,.395,-.10),(0,.405,.16),(0,.50,.30),(0,.66,.36)],[.035,.085,.095,.080,.075],16),ell((0,.69,.375),(.085,.080,.095)),chain([(-.045,.74,.38),(-.075,.86,.41),(-.09,.93,.43)],[.018,.014,.013],6),chain([(.045,.74,.38),(.075,.86,.41),(.09,.93,.43)],[.018,.014,.013],6))
    T.put('hide' if 'hide' in MAT else 'toad',skin(foot,(-.18,.28,-.44),(.18,1.0,.52),.013),tint=lambda p:np.outer(.85+.35*noise3(p*18,6),lin('b99a72')/np.maximum(alb('hide' if 'hide' in MAT else 'toad'),.01)))
    P=[]; R=[]
    for i in range(96): t=i/95; a=t*TAU*2.6; r=.245*(1-t)**.85+.012; P.append((.02+.10*t*(1 if True else 0),.655+math.cos(a+2.4)*r,-.10+math.sin(a+2.4)*r)); R.append(.125*(1-t)**.8+.022)
    for s in(1,-1): T.put('red_cap',tube([(s*x-.02*s,y,z) for x,y,z in P],R,False,8),tint=lambda p:np.outer(.8+.5*noise3(p*V(6,22,22),7),(1.05,.95,.8)))
    for s in(-1,1): T.put('ink',ball(.017,(1,1,1),12,8),(s*.092,.940,.435))
    T.put('leather',block((.10,.17,.26),1.5),(.29,.435,.10),(0,8,0),tint=1.2); T.put('brass',hoop(.035,.008,20),(.29,.535,.10),(0,8,90)); T.put('orb_sea',lathe([(0,.10),(.050,.095),(.062,.07),(.062,.01),(.115,0),(.115,-.012),(0,-.010)],0,32),(0,.765,.365),(-10,0,6))

# ------------------------------------------------ the way
def rails(name,P,i0,i1,bed,every=.036):
    T=Hero(name); Q=P[i0:i1+1:1]; prof=[(-.0022,-.007),(.0022,-.007),(.0014,-.0045),(.0026,-.0012),(.0014,0),(-.0014,0),(-.0026,-.0012),(-.0014,-.0045)]
    for s in(-1,1):
        d=np.gradient(Q,axis=0); d[:,1]=0; d=unit(d); T.put('iron',sweep(Q+np.stack([d[:,2],0*d[:,0],-d[:,0]],1)*s*.024,prof,ends=True),tint=1.5)
    n=int(len(Q)*.01/every); rng=np.random.default_rng(len(Q))
    for k in range(n+1):
        i=min(int(k*every/.01),len(Q)-1); p,d,s=at_of(Q,i); a=math.degrees(math.atan2(d[0],d[2]))+rng.uniform(-3,3); T.put('wood_dark' if k%3 else 'wood',block((.078*rng.uniform(.94,1.06),.0085,.0135*rng.uniform(.9,1.15)),1.1),(p[0],p[1]-.0112,p[2]),(0,a,0),tint=rng.uniform(.8,1.25))
    if bed:
        j=0
        for k in range(int(len(Q)*.01*bed)):
            i=rng.integers(0,len(Q)); p,d,s=at_of(Q,i); x=rng.uniform(-.058,.058); r=rng.uniform(.0035,.0075); T.put(['stone','stone_dark','stone_light'][k%3],ball(r,(1.2,.75,1),9,6,lambda v,k=k:v*(1+.12*np.sin(v[:,:1]*700+k))),(p[0]+s[0]*x,p[1]-rail.BED+r*.35,p[2]+s[2]*x),(0,rng.uniform(0,360),0),tint=rng.uniform(.75,1.15))
W=rail.WAY; M=rail.mouths()
ARCH=lambda w,h,n=9:[(w,-.022),(w,h-w)]+[(w*math.cos(t),h-w+w*math.sin(t)) for t in np.linspace(0,math.pi,n*2)[1:-1]]+[(-w,h-w),(-w,-.022)]
def stone_tint(p): return .55+.5*noise3(p*V(26,34,26),3)+.25*noise3(p*90,5)
def tracks():
    for k,n in((0,'station'),(2,'shelf'),(4,'mantel')):
        a=[m[1] for m in M if m[0]==k]; rails('rail_'+n,W[k],max(a[0]-126,0),min(a[1]+126,len(W[k])-1),110 if k==0 else 0)
    for i,k in enumerate((1,3,5)): rails('rail_under_%d'%i,W[k],0,len(W[k])-1,70)
    # the pipes in the wall behind every hole
    T=Hero('rail_stubs')
    for m,(k,i,p,a) in enumerate(M):
        P=W[k]; Q=P[i::-2][:65] if m%2==0 else P[i::2][:65]; d=np.gradient(Q,axis=0); d[:,1]=0; d=unit(d); c=np.array(ARCH(.096,.262)); R=[q+np.array([e[2],0,-e[0]])*c[:,:1]+V(0,1,0)*c[:,1:] for q,e in zip(Q,d)]
        # it begins flush in its arch, square to the wall, and only then bends with the rails: where it began square to them, the woods showed beside it
        n=V(math.sin(math.radians(a)),0,-math.cos(math.radians(a))); t=V(math.cos(math.radians(a)),0,math.sin(math.radians(a))); t=t*(1 if (R[0][0]-R[0][-1])@t>0 else -1); deep=lambda r:(r@n-rail.WALL).min()
        b=next(j for j in range(len(R)) if min(map(deep,R[j:j+8]))>.02); q=V(0,p[1],0)+t*(p@t)+n*(rail.WALL-.004); R=[q+t*c[:,:1]+V(0,1,0)*c[:,1:]]+R[b:]; print('STUB',m,'bends from ring',b)
        T.put(TUNNEL,sweep(np.array([r.mean(0) for r in R]),None,True,True,rings=R),tint=stone_tint)
def portals():
    # an arch of small stones around each hole, in the space of a mouth: wall at z 0, the way out along +Z, the rail at 0
    for v in(0,1,2):
        T=Hero('rail_portal_%d'%v); rng=np.random.default_rng(v+4); w,h=.092,.250; n=0
        for s in(-1,1):
            y=-.017
            for hh in rng.permutation([.052,.060,.066]): n+=1; T.put(['stone_light','stone','stone_dark'][n%3],stone((.034*rng.uniform(.9,1.15),hh-.003,.034),v*20+n,5,.5,.8),(s*(w+.017),y+hh/2,.006),tint=rng.uniform(.9,1.15)); y+=hh
        for i in range(7):
            n+=1; t=math.pi*(i+.5)/7; r=w+.018; T.put(['stone_light','stone','stone_dark'][n%3],stone((.0445 if i!=3 else .046,.036 if i!=3 else .046,.036 if i!=3 else .042),v*20+n+40,5,.5,.7),(math.cos(t)*r,h-w+math.sin(t)*r,.006),(0,0,math.degrees(t)-90),tint=rng.uniform(.9,1.15))
        T.put('brass',plate(crescent(.0125),.004,.0012),(0,h+.0185,.0265))
def corbel(T,p,out,mat,k=1.0,tint=1.0):
    # a carved bracket: against what is behind it, carrying what is above. out: the way it reaches
    o=[(0,0),(.150,0),(.150,-.014),(.118,-.026),(.088,-.052),(.060,-.078),(.052,-.110),(.034,-.142),(.018,-.150),(0,-.146)]; o=[(x*k,y*k) for x,y in o]; a=math.degrees(math.atan2(out[0],out[2])); T.put(mat,plate(o[::-1],.024*k,.005),tuple(V(*p)-frame(np.array(out,float))[:,0]*0+frame(np.array(out,float))@V(-.012*k,0,0)),(0,a-90,0),tint=tint)
def ledges():
    # ---- a second board before the high shelf
    T=Hero('rail_ledge_shelf'); y=rail.SHELF_Y; rng=np.random.default_rng(8); a0,a1=205.0,304.6; w=rail.WALL
    face=lambda a:w/math.cos(math.radians(((a-7.5+7.5)%15)-7.5))
    def back(a): return 5.153/math.cos(math.radians((a%15)-7.5)) if 210<=a<=300 else face(a)-.004
    def front(a): return rail.SHELF_R-.112+ (.0 if 210<a<300 else 0)
    N=11; cuts=np.linspace(a0,a1,N+1)
    for i in range(N):
        A=np.linspace(cuts[i]+.03,cuts[i+1]-.03,20); up=y-.0002; lo=y-.030; rows=[]
        for a in A:
            b,f=back(a),front(a); r=.007; prof=[(b,up),(f+r,up),(f+r*.3,up-r*.3),(f,up-r),(f,lo+r),(f+r*.3,lo+r*.3),(f+r,lo),(b,lo)]; q=rail.polar(a,1); rows.append(np.array([[q[0]*R,Y,q[1]*R] for R,Y in prof]))
        v=np.concatenate(rows); k=8; I=np.arange(20*k).reshape(20,k); J=np.roll(I,-1,1); q=np.stack([I[:-1],J[:-1],J[1:],I[1:]],-1).reshape(-1,4); f=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]+[np.array([[e[0],e[j],e[j+1]] for j in range(1,k-1)]) for e in(I[0],I[-1])]); mid=v.mean(0); n,f=orient(v,f,v-v.reshape(20,k,3).mean(1).repeat(k,0)); p=soft(v,f,40); p.wear=np.zeros(len(p.v)); p.kind='soft'; m=rail.polar((cuts[i]+cuts[i+1])/2+90,1); p.axis=V(m[0],0,m[1]); c=rng.uniform(.86,1.14); T.put('wood',p,tint=lambda p,c=c,i=i:c*(.86+.28*noise3(p*V(9,60,9),i)))
        for e in(0,1): a=cuts[i]+(cuts[i+1]-cuts[i])*(.12+.76*e); q=rail.polar(a,1); T.put('brass',ball(.0065,(1,.5,1),14,8),(q[0]*(front(a)+.018),y+.0005,q[1]*(front(a)+.018)))
    T.put('wood_dark',rope([(rail.polar(a,front(a)+.004)[0],y-.036,rail.polar(a,front(a)+.004)[1]) for a in np.linspace(a0+.2,a1-.2,90)],.0085))
    for a in np.arange(213.2,299,8.55): q=rail.polar(a,5.148); d=-rail.polar(a,1); corbel(T,(q[0],y-.044,q[1]),(d[0],0,d[1]),'wood_dark',1.18)
    for a in(206.6,303.0): q=rail.polar(a,face(a)-.004); d=-rail.polar(a,1); corbel(T,(q[0],y-.030,q[1]),(d[0],0,d[1]),'wood_dark',2.3)
    # new trailing plants, below the edge where they are in nobody's way
    for a,L in((231.5,.62),(232.6,.40),(230.6,.80),(297.6,.52),(296.8,.30)):
        q=rail.polar(a,front(a)+.010); p=V(q[0],y-.036,q[1]); P=[p]; 
        for k in range(int(L/.05)): P.append(P[-1]+V(rng.uniform(-.018,.018),-.05,rng.uniform(-.018,.018)))
        T.put('leaf',rope([tuple(x) for x in P],lambda t:.0045*(1-t*.6)))
        for x in P[1:]:
            for s in range(2): T.put(['leaf','sage'][int(rng.integers(2))],ball(.024*rng.uniform(.7,1.1),(1,.16,.78),14,7,lambda v:v+V(0,-6,0)*(v[:,2:]**2)),tuple(x+V(*rng.uniform(-.018,.018,3))),(rng.uniform(-50,50),rng.uniform(0,360),rng.uniform(-50,50)),tint=rng.uniform(.8,1.2))
    # ---- and one before the mantel
    T=Hero('rail_ledge_mantel'); y=rail.MANTEL_Y; x0,x1=rail.MANTEL_X-.078,4.545
    for i in range(3): z=(-.905+.905*i); T.put('wood',block((x1-x0,.026,.898),.8),((x0+x1)/2,y-.0130+.0004,z),tint=lambda p,i=i:(.9,1.06,.96)[i]*(.86+.28*noise3(p*V(60,60,7),i+20)))
    T.put('wood_dark',rope([(x0+.004,y-.032,z) for z in np.linspace(-1.33,1.33,40)],.0080))
    for z in np.linspace(-1.26,1.26,10): corbel(T,(4.512,y-.026,z),(-1,0,0),'wood_dark',.80)
    for i in range(3):
        for s in(-1,1): T.put('brass',ball(.0060,(1,.5,1),14,8),(x0+.018,y+.0008,-.905+.905*i+s*.41))
BOOK=244.5
def book():
    # On Boring, volume two: covers across the way, a hole from cover to cover. +Z is the way, the spine is at -X
    T=Hero('rail_book'); L,H=.40,.375; X0,X1=-.112,.112; w,h=.086,.243; y0=-rail.BED
    hole=ARCH(w,h,16)[::-1]; hole=[(x,max(y,y0)) for x,y in hole]
    def pierced(out,z0,z1,mat,tint,bevel=.0):
        # a plate with the hole in it: the ring between two outlines, both sides and both edges
        n=160; 
        def even(P): P=np.array(P+[P[0]],float); d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; x=np.linspace(0,d[-1],n+1)[:-1]; return np.stack([np.interp(x,d,P[:,i]) for i in(0,1)],1)
        rays=[]; o=np.array(out,float); I=[]; O=[]; c=np.array([0,.10])
        for t in np.linspace(-math.pi/2+.0001,1.5*math.pi-.0001,n):
            d=np.array([math.cos(t),math.sin(t)])
            def hit(P):
                P=np.array(P); best=None
                for a,b in zip(P,np.roll(P,-1,0)):
                    e=b-a; D=d[0]*-e[1]+d[1]*e[0]
                    if abs(D)<1e-12: continue
                    q=a-c; s=(q[0]*-e[1]+q[1]*e[0])/D; u=(d[0]*q[1]-d[1]*q[0])/D
                    if s>0 and -1e-6<=u<=1+1e-6: best=s if best is None else min(best,s)
                return c+d*best
            I.append(hit(hole)); O.append(hit(out))
        I=np.array(I);O=np.array(O); b=min(.006,(z1-z0)*.4) if bevel else .0004; rows=[np.column_stack([I,np.full(n,z0)]),np.column_stack([O+(c-O)*.02*bool(bevel),np.full(n,z0)]),np.column_stack([O,np.full(n,z0+b)]),np.column_stack([O,np.full(n,z1-b)]),np.column_stack([O+(c-O)*.02*bool(bevel),np.full(n,z1)]),np.column_stack([I,np.full(n,z1)])]
        v=np.concatenate(rows); k=n; R=len(rows); G=np.arange(R*k).reshape(R,k); f=[]
        for i in range(R): a,b_=G[i],G[(i+1)%R]; f+=[np.stack([a,np.roll(a,-1),np.roll(b_,-1)],1),np.stack([a,np.roll(b_,-1),b_],1)]
        f=np.concatenate(f); ring=np.stack([(I[:,0]+O[:,0])/2,(I[:,1]+O[:,1])/2,np.full(n,(z0+z1)/2)],1); n_,f=orient(v,f,v-np.tile(ring,(R,1))); p=soft(v,f,50); p.wear=np.zeros(len(p.v)); p.axis=V(0,1,0); T.put(mat,p,tint=tint)
    cov=[(X0-.012,y0),(X1+.012,y0),(X1+.012,H-.012),(X1,H),(X0,H),(X0-.012,H-.012)]; pag=[(X0+.004,y0+.001),(X1-.006,y0+.001),(X1-.006,H-.016),(X0+.004,H-.016)]
    pt=lambda p:np.outer(.98+.18*(noise3(np.column_stack([p[:,0]*3,p[:,1]*3,p[:,2]*260]),2)-.5),(1,.95,.82))
    red=lambda p:np.outer(.85+.35*noise3(p*30,4),(1.0,.92,.9))
    pierced(cov,L/2-.022,L/2,'red_cap',red,1); pierced(cov,-L/2,-L/2+.022,'red_cap',red,1)
    m=6
    for i in range(m): z0=-L/2+.022+(L-.044)*i/m; pierced(pag,z0+.0006,z0+(L-.044)/m-.0006,'paper',pt,0)
    # the spine toward the room, round, with raised bands
    rows=[]; Y=np.linspace(y0,H,30); g=np.linspace(-1,1,17); v=np.array([[X0-.012-.030*math.cos(t*math.pi/2)**.8*(1),yy,t*L/2] for yy in Y for t in g]); G=np.arange(len(v)).reshape(30,17); q=np.stack([G[:-1,:-1],G[1:,:-1],G[1:,1:],G[:-1,1:]],-1).reshape(-1,4); f=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); n,f=orient(v,f,np.tile(V(-1,0,0),(len(v),1))); p=Piece(v,n,f,None,(0,1,0),'soft'); p.wear=np.zeros(len(v)); T.put('red_cap',p,tint=red); v2=v.copy(); v2=v2[[*G[-1]]]; T.put('red_cap',block((.030,.006,L-.02),.8),(X0-.012,H-.003,0),tint=.9)
    for yy in(.045,.115,.262,.330): T.put('brass',rope([(X0-.0135-.030*math.cos(t*math.pi/2)**.8,yy,t*L/2*.985) for t in np.linspace(-1,1,21)],.0055))
    T.put('brass',plate(crescent(.030),.004,.001),(X0-.0425,.300,0),(0,-90,0))
    for s in(-1,1): T.put('brass',plate(star(.012,5,.45),.003,.001),(X0-.036,.300,s*.075),(0,-90 +s*-14,0))
    # a brass rim, where the drilling began
    for s in(-1,1): T.put('brass',rope([(x,max(y,y0+.002),s*(L/2+.001)) for x,y in ARCH(w,h,16)],.0050))
    T.put('lilac',rope([(.03,H-.01,-.05),(.032,H+.02,-.052),(.035,H+.012,-.075),(.034,H-.03,-.215),(.036,.27,-.222),(.050,.23,-.224)],lambda t:.0065,30),k=(1,1,1))
def station():
    # in the space of the small house: X along the wall (clockwise is +X... see train52.py), Z into the room
    T=Hero('rail_platform'); rng=np.random.default_rng(3)
    for i in range(11): x=-.165+i*.033; T.put('wood_light' if i%2 else 'wood',block((.0315,.011,.125*rng.uniform(.95,1.03)),1.2),(x,.0055,.327),(0,rng.uniform(-1.5,1.5),0),tint=rng.uniform(.8,1.1))
    T.put('stone_light',block((.365,.010,.012),1.2),(0,.0056,.3965),tint=1.1)
    # street lamp, bench, name board
    x,z=.150,.285; T.put('iron',lathe([(0,0),(.013,0),(.014,.006),(.008,.012),(.0055,.030),(.0045,.150),(.007,.156),(.0045,.162),(.004,.186),(0,.188)],0,24),(x,.010,z),tint=1.6); T.put('iron',lathe([(0,.0),(.012,.0),(.014,.004),(0,.004)],0,24),(x,.196,z),tint=1.6); T.put('iron',lathe([(.016,0),(.013,.006),(.004,.014),(.002,.022),(0,.023)],0,24),(x,.229,z),tint=1.6)
    for i in range(4): a=i*TAU/4+.4; T.put('iron',rope([(x+math.sin(a)*.011,.199,z+math.cos(a)*.011),(x+math.sin(a)*.0135,.230,z+math.cos(a)*.0135)],.0011),tint=1.6)
    G=Hero('rail_lamp',group='rl'); G.put(GLOW,ball(.0085,(1,1.35,1),20,12),(x,.213,z))
    for s in(-1,1): T.put('iron',rope([(.045+s*.030,.011,.296),(.045+s*.030,.040,.294),(.045+s*.030,.075,.282)],.0024,10),tint=1.4); T.put('iron',rope([(.045+s*.030,.011,.318),(.045+s*.030,.039,.318),(.045+s*.030,.041,.294)],.0024,10),tint=1.4)
    for k,(y,zz,r) in enumerate([(.043,.300,0),(.043,.311,0),(.058,.288,72),(.070,.284,72)]): T.put('wood',block((.082,.0032,.0095),1.2),(.045,y,zz),(r,0,0),tint=1.15)
    for s in(-1,1): T.put('wood_dark',lathe([(0,0),(.0045,0),(.0040,.120),(.0062,.124),(.0030,.132),(0,.134)],0,16),(-.120+s*.052,.010,.285))
    T.put('orb_sea',block((.118,.038,.006),1.2),(-.120,.112,.285),tint=.9); T.put('ivory',plate([(sx*.054,sy*.0145) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))],.0012,.0004),(-.120,.112,.2878))
    # small luggage that somebody will miss
    T.put('leather',block((.026,.020,.011),1.4),(-.045,.021,.293),(0,20,0),tint=1.3); T.put('leather',hoop(.0045,.0010,16),(-.045,.032,.293),(0,20,90)); T.put('plum',block((.020,.014,.012),1.6),(-.043,.018,.309),(0,-15,0),tint=1.4)
    # the signal, on its own beside the way
    P=Hero('rail_signal'); P.put('stone',stone((.040,.016,.040),7,6,.5),(0,.007,0)); P.put('wood_dark',lathe([(0,0),(.0085,0),(.0060,.285),(.0095,.290),(.0095,.298),(.004,.306),(.006,.316),(0,.322)],0,24),(0,.012,0)); P.put('iron',rope([(.012,.02,.008),(.022,.075,.008)],.0028),tint=1.5); P.put('red_cap',ball(.0055,(1,1,1),16,10),(.0225,.079,.008))
    for y in(.05,.13,.21): P.put('iron',hoop(.0082,.0014,24,1.5),(0,y,0),tint=1.4)
    A=Hero('rail_signal_arm',group='rsa'); A.put('red_cap',block((.092,.021,.0045),1.2),(.040,0,.0085),tint=1.15); A.put('ivory',block((.014,.0214,.0049),1.0),(.066,0,.0085)); A.put('brass',lathe([(0,0),(.0075,0),(.0065,.004),(0,.005)],0,20),(0,0,.0085),(90,0,0))
    # buttons that arrived, one on the other
    B=Hero('rail_button',group='rb'); r=.017; B.put('ivory',lathe([(0,.0030),(r*.62,.0030),(r*.72,.0044),(r*.92,.0052),(r,.0034),(r*.97,.0010),(r*.8,0),(0,0)],0,40),tint=1.0)
    for i in range(4): a=i*TAU/4+.785; B.put('ink',lathe([(0,0),(r*.10,0),(r*.10,.0004),(0,.0005)],0,12),(math.sin(a)*r*.27,.0030,math.cos(a)*r*.27))
    # small boards for the two halts above
    S=Hero('rail_halt',group='rh')
    for s in(-1,1): S.put('wood_dark',lathe([(0,0),(.0045,0),(.0040,.125),(.0062,.129),(.0030,.137),(0,.139)],0,16),(s*.055,0,0))
    S.put('orb_sea',block((.124,.038,.006),1.2),(0,.105,0),tint=.9); S.put('ivory',plate([(sx*.057,sy*.0145) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))],.0012,.0004),(0,.105,.0028))

# ------------------------------------------------ under the floor
def hall_prof(i,w0=.100,h0=.268):
    wid=(.46,.52,.47)[i]; hei=(.40,.50,.44)[i]
    def f(t,k):
        s=math.exp(-abs((t-.5)/.155)**4.0); w=w0+(wid-w0)*s; h=h0+(hei-h0)*s; o=[]; y0=-.022
        for a in np.linspace(0,1,9)[:-1]: o.append((w,y0+(h*.42-y0)*a))
        for a in np.linspace(0,math.pi,30): o.append((w*math.cos(a),h*.42+(h*.58)*math.sin(a)**(.85)))
        for a in np.linspace(1,0,9)[1:]: o.append((-w,y0+(h*.42-y0)*a))
        for a in np.linspace(-1,1,20)[1:-1]: o.append((w*a,y0))
        o=np.array(o); r=.5*s*(noise3(np.column_stack([o*V(9,9),np.full(len(o),k*.13)]),i)-.5)*.07; c=np.array([0,h*.4]); d=o-c; up=(o[:,1]>y0+.004); o=o+d/np.maximum(np.linalg.norm(d,axis=1),1e-6)[:,None]*(r*up)[:,None]; return o
    return f
def halls():
    for i,k in enumerate((1,3,5)):
        T=Hero('rail_hall_%d'%i); col=[(1.15,.92,.74),(.62,.86,1.0),(1.0,.84,.80)][i]; T.put(TUNNEL,sweep(W[k][::2],hall_prof(i),True,True),tint=lambda p,c=col:np.outer(.50+.45*noise3(p*V(14,20,14),3)+.30*noise3(p*52,5),c))
def spot(k,s,x,y=0): p,d,q=at_of(W[k],int(round(s/.01))); return p+q*x+V(0,y-rail.BED,0),math.degrees(math.atan2(d[0],d[2]))
class Sub:
    # puts things into a hall: along the way from its middle, to the side, up
    def __init__(s,T,k): s.T=T; s.k=k; s.mid=(len(W[k])-1)*.01/2
    def put(s,mat,p,at,r=(0,0,0),k=1.0,tint=None): q,a=spot(s.k,s.mid+at[2],at[0],at[1]); s.T.put(mat,p,tuple(q),rot(0,a,0)@(r if isinstance(r,np.ndarray) else rot(*r)),k,tint)
    def mice(s,cap,coat,at,yaw,pose='sit',size=.13):
        T2=Hero('tmp'); Hero.all.remove(T2); mouse(T2,cap,coat,pose); q,a=spot(s.k,s.mid+at[2],at[0],at[1])
        for m,ps in T2.parts.items():
            for p in ps: s.T.put(m,p,tuple(q),(0,a+yaw,0),size,getattr(p,'tint',None))
    def rim(s,z): i=int(round((s.mid+z)/.01)); n=len(W[s.k]); o=hall_prof((s.k-1)//2)(i/(n-1),i//2); return o[8:38]+np.array([0,rail.BED])
    def top(s,x,z): o=s.rim(z); j=np.argsort(o[:,0]); return float(np.interp(x,o[j,0],o[j,1]))        # how high the ceiling is there
    def wall(s,side,y,z): i=int(round((s.mid+z)/.01)); n=len(W[s.k]); o=hall_prof((s.k-1)//2)(i/(n-1),i//2); o=o[:23]+np.array([0,rail.BED]) if side>0 else o[23:46]+np.array([0,rail.BED]); j=np.argsort(o[:,1]); return float(np.interp(y,o[j,1],o[j,0]))  # where the wall is at that height
    def lamp(s,G,at): s.put('iron',rope([(0,.0,0),(0,s.top(at[0],at[2])-at[1]+.012,0)],.0012),at); s.put('brass',lathe([(.012,0),(.010,.006),(.002,.012),(0,.012)],0,20),at); s.put('brass',lathe([(0,0),(.010,0),(.010,.003),(0,.003)],0,20),(at[0],at[1]-.030,at[2])); q,a=spot(s.k,s.mid+at[2],at[0],at[1]-.013); G.put(GLOW,ball(.0085,(1,1.3,1),18,12),tuple(q))
def cellar():
    T=Hero('rail_cellar'); G=Hero('rail_cellar_glow',group='cg'); S=Sub(T,1); rng=np.random.default_rng(5)
    def barrel(at,r,yaw=0,lie=False): 
        S.put('wood',lathe([(0,0),(r*.80,0),(r*.86,r*.1),(r,r*1.1),(r*.86,r*2.1),(r*.80,r*2.2),(0,r*2.16)],24,28,lambda q,g:q*(1-.022*(np.abs(np.sin(g*7))<.16))[:,None]*V(1,0,1)+q*V(0,1,0)),at,(90 if lie else 0,yaw,0),tint=rng.uniform(.85,1.2))
        for h in(.35,1.85): S.put('iron',hoop(r*.945,r*.05,28,1.8),(at[0]+(0 if not lie else math.sin(math.radians(yaw))*r*h),at[1]+(r*h if not lie else 0),at[2]+(0 if not lie else math.cos(math.radians(yaw))*r*h)),(90 if lie else 0,yaw,0),tint=1.5)
    for x in(-1,1):
        for y in(.0,.115,.225): S.put('wood_dark',block((.105,.008,.86),1),(x*.375,y+.004 if y else .003,0),tint=rng.uniform(.85,1.1))
        for z in(-.42,0,.42): S.put('wood_dark',block((.012,.30,.012),1),(x*.325,.150,z))
    for z in(-.35,-.24,-.13): barrel((.375,.008,z),.040)
    barrel((.420,.055,.12),.045,-90,True); barrel((.420,.055,.23),.045,-90,True);
    for i in range(5): z=.33+.0*i; S.put('amber',lathe([(0,0),(.040,0),(.044,.004),(.044,.018),(.040,.022),(0,.022)],0,36),((.375),.008+i*.0225,.34+.004*(i%2)),(0,i*40,0),tint=rng.uniform(.85,1.1))
    for i in range(9): h=rng.uniform(.035,.060); m=['clay','stone_light','orb_sea','plum'][i%4]; S.put(m,lathe([(0,0),(.014,0),(.020,h*.35),(.018,h*.7),(.010,h*.82),(.012,h),(0,h)],0,24),(.372+rng.uniform(-.012,.012),.123,-.38+i*.092),tint=1.1); S.put('wood_light',lathe([(0,0),(.009,0),(.010,.008),(0,.009)],0,14),(.372,.123+h,-.38+i*.092)) if i%2 else None
    for i in range(7): S.put(['red_cap','amber','sage'][i%3],lathe([(0,0),(.020,0),(.021,.036),(.018,.040),(0,.040)],0,24),(.375,.233,-.36+i*.12),tint=1.0); S.put('cream',lathe([(0,0),(.022,0),(.023,.006),(.012,.012),(0,.013)],0,24,lambda q,g:q*(1+.05*np.sin(g*9))[:,None]*V(1,0,1)+q*V(0,1,0)),(.375,.273,-.36+i*.12))
    for i in range(6): S.put('rope',ball(.034,(1,1.05,.95),22,14,lambda v,i=i:v*(1+.05*np.sin(v[:,:1]*160+i))),(-.385,.040,-.38+i*.066),tint=rng.uniform(.9,1.15)); S.put('rope',ball(.011,(1,1.4,1),14,8),(-.385,.080,-.38+i*.066))
    for i in range(16): S.put(['red_cap','leaf_gold','sage'][i%3],ball(.017,(1,.9,1),18,12),(-.375+.02*(i%2)-.01,.137+.022*(i//8),-.30+(i%8)*.034),tint=1.1)
    for i in range(3): S.put('cream',ball(.036,(1.5,.62,.8),24,14),(-.375,.140,.10+i*.10),(0,80+i*9,0),tint=lambda p:np.outer(.7+.5*noise3(p*60,3),(1,.72,.42)))
    for z0 in(-.22,.10):
        P=[(-.18+.36*t,.345-.050*math.sin(t*math.pi),z0) for t in np.linspace(0,1,9)]
        for a,b in zip(P,P[1:]): m=(V(*a)+V(*b))/2; S.put('red_cap',ball(.0125,(2.1,1,1),18,10),tuple(m),(0,0,math.degrees(math.atan2(b[1]-a[1],b[0]-a[0]))),tint=(1.05,.8,.75))
    for i in range(5): S.put('sage' if i%2 else 'lavender',ball(.022,(.8,1.8,.8),18,12,lambda v:v*(1+.10*np.sin(v[:,1:2]*300))),(.12*((i%2)*2-1),.335,-.02+i*.075)); S.put('rope',rope([(0,0,0),(0,.05,0)],.0012),(.12*((i%2)*2-1),.368,-.02+i*.075))
    S.mice('night','b06a4a',(-.235,0,.14),110,'wave'); S.lamp(G,(-.21,.300,.02)); S.lamp(G,(.22,.315,-.24)); S.lamp(G,(.20,.310,.32))
def grotto():
    T=Hero('rail_grotto'); G=Hero('rail_grotto_glow',group='gg'); A=Hero('rail_grotto_water',group='gw'); S=Sub(T,3); rng=np.random.default_rng(9); K=W[3]; mid=(len(K)-1)//2; n=62
    # the causeway between two dark lakes
    P=K[mid-n:mid+n+1:2]
    for s in(-1,1):
        rows=[]
        for i,j in enumerate(range(mid-n,mid+n+1,2)): p,d,q=at_of(K,j); t=(i/(len(P)-1)-.5)*2; w=.075+.42*max(1-abs(t)**4,0); rows.append([p+q*s*(.064+(w-.064)*u)+V(0,-rail.BED+.004,0) for u in np.linspace(0,1,14)])
        v=np.array(rows).reshape(-1,3); I=np.arange(len(v)).reshape(len(rows),14); q=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); f=np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]); nn,f=orient(v,f,np.tile(V(0,1,0),(len(v),1))); p=Piece(v,nn,f,None,(1,0,0),'soft'); p.wear=np.zeros(len(v)); A.put(WATER,p,tint=1.0)
        for k in range(64): S.put(['slate','stone_dark','stone'][k%3],ball(rng.uniform(.008,.016),(1.2,.8,1),12,8,lambda v,k=k:v*(1+.13*np.sin(v[:,:1]*300+k))),(s*rng.uniform(.066,.082),.003,-.60+k*.019),(0,rng.uniform(0,360),0),tint=rng.uniform(.7,1.1))
    cols=['fungus_teal','fungus_violet','fungus_rose']
    for i in range(34):
        s=1 if i%2 else -1; x=s*rng.uniform(.13,.42); z=rng.uniform(-.52,.52); h=rng.uniform(.03,.13)*(1.25 if abs(x)>.28 else .7); r=h*rng.uniform(.30,.48); m=cols[i%3]
        S.put('slate',ball(r*1.0,(1.5,.5,1.4),16,8),(x,.002,z),tint=.8); S.put('cream',lathe([(0,0),(r*.24,0),(r*.15,h*.5),(r*.19,h),(0,h)],12,18,lambda q,g:q+V(.12*math.sin(i),0,.1)*(q[:,1:2]**2)/max(h,.01)),(x,.004,z),tint=.9); S.put(m,lathe([(0,r*.55),(r*.45,r*.50),(r*.85,r*.24),(r,0),(r*.92,-r*.05),(r*.4,r*.08),(0,r*.10)],16,28),(x+.12*math.sin(i)*h,.004+h*.96,z+.1*h),(rng.uniform(-12,12),0,rng.uniform(-12,12)))
    for i in range(30):
        s=1 if i%2 else -1; x=s*rng.uniform(.0,.36); z=rng.uniform(-.55,.55); top=.50*math.sqrt(max(1-(x/.50)**2,0))*.98; L=rng.uniform(.05,.16)*(.5 if abs(x)<.12 else 1); S.put(['slate','stone_dark'][i%2],lathe([(0,0),(.020,0),(.013,-L*.4),(.006,-L*.8),(0,-L)][::-1],12,14,lambda q,g,i=i:q*(1+.12*np.sin(q[:,1]*130+i))[:,None]*V(1,0,1)+q*V(0,1,0)),(x,top,z),tint=rng.uniform(.8,1.3))
    for i in range(80):      # glow-worms
        x=rng.uniform(-.38,.38); z=rng.uniform(-.55,.55); top=.50*math.sqrt(max(1-(x/.50)**2,0))*.94; q,a=spot(3,S.mid+z,x,top-rng.uniform(0,.05)); G.put('teal_glow',ball(rng.uniform(.0018,.0034),(1,1.4,1),10,6),tuple(q))
    for i in range(16):
        s=1 if i%2 else -1; x=s*rng.uniform(.33,.42); z=rng.uniform(-.45,.45); h=rng.uniform(.05,.11); p=lathe([(0,0),(.013,0),(.015,h*.7),(0,h)],0,6); S.put('teal_glow' if i%3==0 else 'lavender',p,(x,0,z),(rng.uniform(-22,22),rng.uniform(0,90),rng.uniform(-22,22)))
    # somebody fishing from a boat made of half a walnut
    x,z=.255,.02; S.put('wood',shell([(0.002,-.030),(.022,-.027),(.040,-.012),(.047,.008),(.044,.010),(.036,-.008),(.018,-.021),(0.002,-.024)],0,40,lambda q,g:q*V(1,1,1.55)*(1+.05*np.sin(q[:,1:2]*400+q[:,:1]*200))),(x,.018,z),(0,15,0),tint=lambda p:.7+.7*noise3(p*160,3)); S.mice('straw','5a7a4a',(x,.004,z-.012),-100,'drive',.105); S.put('wood_light',rope([(0,0,0),(-.045,.045,.01),(-.10,.075,.02)],.0013,10),(x-.012,.030,z)); S.put('ivory',rope([(0,0,0),(-.004,-.075,0)],.0005),(x-.112,.105,z+.02)); S.lamp(G,(x+.018,.105,z+.052)) if False else None
def lost():
    T=Hero('rail_lost'); G=Hero('rail_lost_glow',group='lg'); S=Sub(T,5); rng=np.random.default_rng(12); C=['b8763a','7a3f6a','cfc3a4','4d7f8a','8f3b34','5f7a4a','c9a04a','3f4668']
    def button(at,r,R,c):
        S.put('ivory',lathe([(0,r*.16),(r*.62,r*.16),(r*.74,r*.25),(r*.93,r*.29),(r,r*.18),(r*.96,r*.04),(r*.8,0),(0,0)],0,28),at,R,tint=dye('ivory',c))
        for h in(.8,2.4,3.9,5.5): S.put('ink',ball(r*.095,(1,.25,1),8,5),tuple(V(*at)+R@V(math.sin(h)*r*.27,r*.165,math.cos(h)*r*.27)),R)
    # a mountain of buttons. Each falls onto those before it: it lies on the plane through what is under it, and what
    # is under the next one is known from a map of heights, 4 mm a cell
    g=.004; nx,nz=72,120; X,Z=np.meshgrid((np.arange(nx)+.5)*g+.155,(np.arange(nz)+.5)*g-.44,indexing='ij'); H=np.full((nx,nz),-.004)
    for i in range(460):
        a=rng.uniform(0,TAU); d=abs(rng.normal(0,.40)) if i>90 else math.sqrt(rng.random()); r=rng.uniform(.013,.026); x,z=.300+math.sin(a)*min(d,1)*.105,-.20+math.cos(a)*min(d,1)*.19
        for _ in range(12):     # it slides down until it lies
            m=(X-x)**2+(Z-z)**2<(r*.92)**2; A=np.column_stack([X[m]-x,Z[m]-z,np.ones(m.sum())]); (gx,gz,_c),*_=np.linalg.lstsq(A,H[m],rcond=None); k=math.hypot(gx,gz)
            if k<.55: break
            x-=gx/k*.007; z-=gz/k*.007; x=min(max(x,.185),.410); z=min(max(z,-.405),.005)
        if k>.62: gx,gz=gx/k*.62,gz/k*.62
        q=H[m]-gx*(X[m]-x)-gz*(Z[m]-z); y=float(np.quantile(q,.90)); up=unit(V(-gx,1,-gz)); t=unit(np.cross(up,V(math.sin(a*7),0,math.cos(a*7)))); R=np.stack([t,up,np.cross(t,up)],1); H[m]=np.maximum(H[m],y+gx*(X[m]-x)+gz*(Z[m]-z)+r*.24); button((x,y,z),r,R,C[i%8])
    print('BUTTONS',round(float(H.max()),3))
    # socks on a line, never two of a kind
    P=[(-.17,.330,z) for z in(-.42,.45)]; S.put('rope',rope([(0,-.035*math.sin(t*math.pi),-.43+.88*t) for t in np.linspace(0,1,20)],.0018),(-.17,.345,0)); [S.put('rope',rope([(-.17,.345,e),(-.17,(.345+S.top(-.17,e+.01*np.sign(e)))/2,e+.004*np.sign(e)),(-.17,S.top(-.17,e+.01*np.sign(e))+.012,e+.01*np.sign(e))],.0018),(0,0,0)) for e in(-.43,.45)]
    for i in range(6):
        z=-.33+i*.135; y=.345-.035*math.sin((z+.43)/.88*math.pi); c1,c2=C[(i*3)%8],C[(i*3+4)%8]; f=join(.010,chain([(0,0,0),(0,-.045,0),(0,-.082,.004),(0,-.100,.030),(0,-.102,.050)],[.017,.016,.017,.016,.013],16)); g=lambda p,f=f:f(p*V(1.9,1,1))*.6; S.put('cream',skin(g,(-.018,-.125,-.03),(.018,.022,.075),.0036),(-.17,y-.004,z),(0,0,0),tint=lambda p,c1=c1,c2=c2:np.where((np.sin(p[:,1]*330+i)>0)[:,None],lin(c1),lin(c2))/np.maximum(alb('cream'),.01)); S.put('wood_light',block((.006,.020,.006),1),(-.17,y+.004,z))
    # keys, a pencil, spectacles, a coin, a chess piece, a playing card
    w=max(S.wall(-1,y,z) for y in(.235,.285) for z in np.linspace(-.40,.01,9)); S.put('wood',block((.012,.050,.41),1.2),(w+.004,.262,-.195)); S.put('wood_dark',block((.030,.030,.36),1),(w-.012,.262,-.195)); X0=w+.017
    for i in range(7):
        z=-.36+i*.055; S.put('iron',rope([(-.010,.002,0),(.004,0,0),(.009,.001,0),(.011,.006,0)],.0015,10),(X0,.262,z)); q=(X0+.005,.262-.0125,z)
        S.put('brass',hoop(.012,.0028,22),q,(0,0,90)); S.put('brass',rope([(0,-.012,0),(0,-.050,0)],.0026),q); S.put('brass',block((.004,.010,.012),1),(q[0],q[1]-.044,z+.007)); i%3 or S.put('brass',block((.004,.006,.009),1),(q[0],q[1]-.030,z+.006))
    PX=S.wall(-1,.32,.37)+.075; PA=math.degrees(math.asin(.060/.338))
    S.put('amber',lathe([(.0,0),(.0125,0),(.0125,.30),(.004,.335),(0,.338)],0,6),(PX,-.004,.40),(-5,0,PA)); S.put('red_cap',lathe([(0,-.024),(.012,-.022),(.0125,0),(0,0)],0,24),(PX,-.004,.40),(-5,0,PA))
    CX=S.wall(1,.088,.11)-.019
    S.put('brass',lathe([(0,0),(.045,0),(.047,.003),(.045,.007),(0,.007)],0,48),(CX,.0415,.11),(0,0,72)); S.put('brass',plate(crescent(.022),.003,.001),(CX-.0068,.0437,.11),rot(0,0,72)@rot(-90,0,0))
    GX=S.wall(-1,.06,-.02)+.014
    for s in(-1,1): S.put('brass',hoop(.032,.0024,36),(GX,.0285,-.02+s*.040),(0,0,-72))
    S.put('brass',rope([(0,.012,-.010),(0,.018,0),(0,.012,.010)],.0022,8),(GX,.0285,-.02)); S.put('ivory',lathe([(0,0),(.034,0),(.036,.008),(.026,.016),(.016,.030),(.012,.070),(.020,.078),(.012,.084),(.022,.100),(.018,.118),(0,.126)],30,36),(.385,-.004,.36)); S.put('ink',lathe([(0,0),(.030,0),(.032,.007),(.022,.014),(.013,.026),(.010,.058),(.017,.064),(.010,.070),(.016,.082),(0,.094)],30,36),(.32,.028,.41),rot(0,30,0)@rot(99,0,0),tint=1.6)
    KX=S.wall(1,.083,.235)-.014
    S.put('paper',block((.090,.0015,.130),.6),(KX,.0395,.235),(0,0,75),tint=1.1); S.put('red_cap',plate(disc(.018),.001,.0002),(KX-.0016,.0400,.235),rot(0,0,75)@rot(-90,0,0))
    # the office
    S.put('wood',block((.070,.008,.120),1),(-.265,.070,.195)); [S.put('wood_dark',block((.008,.068,.008),1),(-.265+x*.028,.034,.195+z*.052)) for x in(-1,1) for z in(-1,1)]; S.put('paper',block((.032,.006,.045),1),(-.262,.077,.200),(0,8,0)); S.put('plum',block((.026,.010,.036),1),(-.268,.079,.155),(0,-12,0)); S.mice('driver','6a4a7a',(-.345,.028,.195),90,'drive',.125); S.put('wood_dark',block((.050,.030,.050),1),(-.350,.015,.195)); S.lamp(G,(-.225,.300,.22)); S.lamp(G,(.18,.325,-.20)); S.lamp(G,(.24,.300,.28))
for f in(starwheel,engine,driver,lambda:coach('train_coach_red','red_cap','brass'),lambda:coach('train_coach_blue','orb_sea','brass',dye('orb_sea','1f5fa0')),wagon,freight,tracks,portals,ledges,book,station,halls,cellar,grotto,lost):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
for h in BIG:
    for ps in h.parts.values():
        for p in ps: p.v=p.v*.1
finish('train')
