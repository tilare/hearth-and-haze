# The small house in the skirting board, inside and out, and the hat and cloak that hang on the mirror.
# The house: origin at the wall, X along it, Z into the room; its room reaches .30 into the wall (HouseCut in
# room/tower_room.tscn). Whoever lives there is WizardFigure, .205 high with the hat on, so the door is .225.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
from sdf import *
exec(open(os.path.join(HERE,'dye.py')).read())
GLOW='res://room/shelf_window.tres'; P='cream'; rng=np.random.default_rng(62)
def col(h,k=1.0,m=P): return dye(m,h)*k
def flat(h,k=1.0): c=col(h,k); return lambda p:np.tile(c,(len(p),1))
def grain(h,s=60,k=.30,seed=0): c=col(h); return lambda p:np.outer(1-k/2+k*noise3(p*s,seed),c)
def long(h,ax=0,k=.36,seed=0): c=col(h); s=[150,150,150]; s[ax]=12; return lambda p:np.outer(1-k/2+k*noise3(p*V(*s),seed),c)
def soft_(x0,x1,y0,y1,z0,z1,seed,b=.35,n=5,rough=.35): return stone((x1-x0,y1-y0,z1-z0),seed,n,b,rough),((x0+x1)/2,(y0+y1)/2,(z0+z1)/2)
def beam(T,a,b,w,d,h='4d2f1e',seed=0,bow=0,n=7,m=P):
    # a hewn timber from a to b, w wide in the plane, d deep, a little crooked
    a,b=V(*a),V(*b); L=np.linalg.norm(b-a); u=(b-a)/L; f=V(0,0,1) if abs(u[2])<.9 else V(1,0,0); s=np.cross(u,f); s/=np.linalg.norm(s); f=np.cross(s,u)
    q=stone((w,L,d),seed,n,.40,.45); q.v[:,0]+=bow*(1-(q.v[:,1]/(L/2))**2)+w*.06*np.sin(q.v[:,1]*70+seed); R=np.stack([s,u,f],1); T.put(m,q,(a+b)/2,R,tint=long(h,1,.42,seed))
def sweep(C,R,seg=40,fold=None,flatten=1.0,up=(0,0,1)):
    # a soft tube along points C with radii R; fold(t,g) multiplies the radius
    C=np.array(C,float); n=len(C); d=unit(np.gradient(C,axis=0)); s=np.cross(d[0],V(*up)); s/=np.linalg.norm(s); g=np.arange(seg)/seg*TAU; rows=[C[:1]]; F=[]
    for i in range(n):
        s=s-d[i]*(s@d[i]); s/=np.linalg.norm(s); k=np.cross(s,d[i]); F.append((s.copy(),k.copy())); r=R[i]*(fold(i/(n-1),g) if fold else 1); rows.append(C[i]+np.outer(np.sin(g)*r,s)+np.outer(np.cos(g)*r*flatten,k))
    rows.append(C[-1:]); return grid(rows,False,None,V(0,1,0)),F
def patch(T,m,shape,at,out,size,tint=None,turn=0):
    # a flat ornament on a surface that looks along out
    z=unit(V(*out)); x=np.cross(V(0,1,0),z); x=V(1,0,0) if np.linalg.norm(x)<.05 else x/np.linalg.norm(x); y=np.cross(z,x); T.put(m,plate([(a*size,b*size) for a,b in shape],size*.10,size*.03),V(*at),np.stack([x,y,z],1)@rot(0,0,turn),tint=tint)

STONES=('9a8f92','857b84','a89c98','78707c','b0a49c')
def outside():
    T=Hero('house_outside',group='house'); pl=lambda s:grain('d8c39a',38,.26,s)
    for i,(x0,x1,y0,y1) in enumerate([(-.178,-.110,.0,.268),(.030,.178,.0,.268),(-.115,.036,.228,.268)]): q,c=soft_(x0,x1,y0,y1,.112,.142,i+1,.22,8,.25); T.put(P,q,c,tint=pl(i))
    for s in(-1,1): q,c=soft_(s*.172-.008,s*.172+.008,0,.268,-.002,.125,s+5,.25,7,.25); T.put(P,q,c,tint=pl(4+s))
    T.put(P,plate([(-.176,0),(.176,0),(.012,.146),(-.012,.146)],.026,.003),(0,.262,.112),tint=pl(9))
    # stones along the foot and up the corners
    x=-.176; k=0
    while x<.172:
        w=rng.uniform(.026,.040); 
        if not(-.120<x+w/2<.040): T.put(P,stone((w*.96,rng.uniform(.024,.034),.018),k+20,5,.7,.9),(x+w/2,.013,.143),tint=grain(STONES[k%5],90,.4,k))
        x+=w; k+=1
    for s in(-1,1):
        for i in range(3): T.put(P,stone((.018,rng.uniform(.024,.032),.036),k+i+60,5,.7,.9),(s*.179,.013,.020+i*.038),tint=grain(STONES[(k+i)%5],90,.4,i))
    # timbers
    for s in(-1,1): beam(T,(s*.171,.026,.139),(s*.171,.272,.139),.017,.017,seed=s+3); beam(T,(s*.178,.262,.0),(s*.178,.262,.135),.014,.015,seed=s+9)
    beam(T,(-.116,.004,.142),(-.116,.236,.142),.015,.020,seed=11,bow=-.0015); beam(T,(.036,.004,.142),(.036,.236,.142),.015,.020,seed=12,bow=.0015)
    beam(T,(-.128,.236,.144),(.048,.234,.144),.017,.024,seed=13,bow=.004); beam(T,(-.184,.268,.140),(.184,.268,.140),.018,.022,seed=14,bow=.002,n=9)
    beam(T,(-.166,.115,.140),(-.120,.115,.140),.012,.014,seed=15); beam(T,(-.165,.120,.140),(-.123,.225,.140),.011,.012,seed=16,bow=.003); beam(T,(.045,.060,.140),(.166,.058,.140),.012,.014,seed=17); beam(T,(.160,.066,.139),(.168,.066,.139),.004,.004,seed=18)
    beam(T,(.0,.275,.137),(.0,.405,.137),.013,.013,seed=19); [beam(T,(s*.030,.276,.137),(s*.098,.328,.137),.011,.012,seed=20+s,bow=-.003*s) for s in(-1,1)]
    # roof: rows of shingles over a ridge that has given up a little
    E=V(.208,.256); top=.424; an=math.degrees(math.atan2(top-E[1],E[0])); L=math.hypot(E[0],top-E[1]); sag=lambda z:-.009*math.sin((z+.01)/.205*math.pi)
    for s in(-1,1):
        u=V(-s*math.cos(math.radians(an)),math.sin(math.radians(an)),0); o=V(s*math.sin(math.radians(an)),math.cos(math.radians(an)),0); R=np.stack([V(0,0,1)*-s,u,o],1)
        for z,h in((.006,'3c2417'),(.176,'4d2f1e')): beam(T,V(s*(E[0]-.004),E[1]-.010,z),V(s*.002,top-.012+sag(z),z),.016,.013,h,seed=30+s,bow=.002*s)
        T.put(P,block((.186,L,.006),1),V(s*E[0]/2,(E[1]+top)/2-.004,.091)+o*-.002,R,tint=flat('2e1c14'))
        N=8
        for r in range(N):
            a=(r+.5)/N*L; z=-.006+(r%2)*-.012
            while z<.196:
                w=rng.uniform(.019,.027); zz=min(z+w/2,.190); q=stone((w*.95,L/N*1.62,.0062),int(rng.integers(900)),5,.75,.8); q.v[:,1]-=.0025*np.cos(q.v[:,0]/w*3)*(q.v[:,1]<0)
                T.put(P,q,V(s*E[0],E[1],zz)+u*a+o*(.0048+.0012*rng.random())+V(0,sag(zz)*(a/L),0),R@rot(5.5,0,rng.uniform(-4,4)),tint=grain(('5b2f5a','6b3a66','4c284e','744470','553060')[int(rng.integers(5))],80,.34,r)); z+=w
    for i in range(8): z=-.002+i*.0265; T.put(P,ridge(),(0,top+.004+sag(z),z),tint=grain('6d3c68',70,.3,i))
    # chimney of field stones, leaning
    for r in range(6):
        for i in range(4):
            a=i*90+(r%2)*45; y=.352+r*.0195; T.put(P,stone((.024,.0215,.022),r*4+i+200,4,.75,.8),(.108+math.sin(math.radians(a))*.0135+r*.0012,y,.070+math.cos(math.radians(a))*.0135),(0,a,0),tint=grain(STONES[(r+i*2)%5],100,.4,r+i))
    T.put(P,stone((.056,.010,.054),240,5,.6,.6),(.115,.470,.070),tint=grain('8a7f86',90,.3)); T.put('clay',shell([(.012,0),(.013,.018),(.016,.026),(.0185,.027),(.018,.032),(.014,.032),(.011,.024),(.010,0)],24,28),(.115,.474,.070),(0,0,-3)); T.put(P,lathe([(0,.010),(.0105,.010)],0,16),(.115,.474,.070),tint=flat('17100f'))
    # the window: frame, sill, shutters, a box of flowers
    x,y=.106,.150
    for a,b in(((-.034,-.034),(-.034,.034)),((.034,-.034),(.034,.034)),((-.036,.034),(.036,.034)),((-.036,-.034),(.036,-.034))): beam(T,(x+a[0],y+a[1],.1475),(x+b[0],y+b[1],.1475),.008,.012,'5a3722',seed=int(abs(a[0]+b[1])*900),n=5)
    T.put(P,rope([(x,y-.032,.1515),(x,y+.032,.1515)],.0019),tint=flat('5a3722')); T.put(P,rope([(x-.032,y+.002,.1515),(x+.032,y+.002,.1515)],.0019),tint=flat('5a3722'))
    for s in(-1,1):
        q=stone((.026,.070,.005),s+70,6,.6,.3); T.put(P,q,(x+s*.0535,y,.1470),(0,s*-9,s*1.2),tint=lambda p:np.outer((.80+.30*(np.abs(np.sin(p[:,1]*330))>.30))*(.9+.2*noise3(p*120)),col('4a7f86'))); patch(T,'amber',crescent(1),(x+s*.0535,y+.014,.1500),(0,0,1),.0065,turn=0 if s<0 else 180)
    T.put(P,stone((.082,.018,.020),77,6,.5,.4),(x,.104,.158),tint=long('7a4a2c',0)); T.put(P,ball(.5,(.072,.012,.015),16,8),(x,.112,.158),tint=flat('3a251a'))
    for i in range(26):
        a=rng.uniform(-.036,.036); z=rng.uniform(.151,.167); h=rng.uniform(.010,.022); lean=(z-.156)*.9; T.put('leaf',rope([(x+a*.9,.112,z),(x+a,.112+h*.6,z+lean*.5),(x+a*1.05,.112+h,z+lean)],.0009,6),tint=.8)
        if i%2: T.put('leaf',ball(.0050,(1,.35,.55),10,6),(x+a*1.05,.112+h*.55,z+.002),(rng.uniform(-40,40),rng.uniform(0,360),30),tint=rng.uniform(.75,1.2))
        if i%3!=1:
            c=('e58fb0','f0c24a','d8503e','c9a5ea')[i%4]; f=V(x+a*1.05,.112+h,z+lean+.001)
            for k in range(5): b=k*72+i*20; T.put(P,ball(.0027,(1,.45,1),8,5),f+V(math.sin(math.radians(b))*.0030,math.cos(math.radians(b))*.0030,.0004),(90,0,0),tint=flat(c))
            T.put(P,ball(.0019,(1,1,1),8,6),f+V(0,0,.0012),tint=flat('f6e08a' if c!='f0c24a' else '8a4a22'))
    # ivy up the left corner, around the timber
    for j,(x0,sw) in enumerate(((-.166,.010),(-.150,-.008))):
        w=spline([(x0,.02,.151),(x0+sw,.08,.151),(x0-sw*.4,.14,.152),(x0+sw*.9,.20,.152),(x0+sw*2,.245,.156)],40); T.put(P,rope(w,lambda t:.0018-.0010*t),tint=flat('4d3a24'))
        for i in range(3,40,2): T.put('leaf',ball(.0068*rng.uniform(.7,1.15),(1,.28,.85),10,6),w[i]+V(rng.uniform(-.008,.008),rng.uniform(-.003,.004),.0030),(rng.uniform(55,100),rng.uniform(-30,30),rng.uniform(-40,40)),tint=np.array([rng.uniform(.65,1.15)]*3)*V(1,1.05,.85))
    # step, mat, a lamp on a hook, mushrooms, a milk can
    T.put(P,stone((.150,.012,.048),90,8,.6,.6),(-.040,.005,.176),tint=grain('8d838a',70,.3)); T.put(P,stone((.078,.0035,.028),91,6,.8,.4),(-.040,.0122,.178),tint=lambda p:np.outer(.75+.35*(np.sin(p[:,0]*420)>0),col('8a5a36')))
    T.put('iron',rope([(-.128,.196,.150),(-.128,.206,.164),(-.128,.202,.176),(-.128,.194,.177)],.0014,14),tint=1.5); T.put('iron',lathe([(0,.014),(.004,.012),(.0085,.006),(.0075,.004),(0,.004)],0,16),(-.128,.182,.177),tint=1.5); T.put('iron',lathe([(0,0),(.0065,0),(.0075,.002),(0,.003)],0,16),(-.128,.163,.177),tint=1.5); T.put(GLOW,ball(.0062,(1,1.35,1),14,10),(-.128,.1755,.177))
    for i in range(4): a=i*90+45; T.put('iron',rope([(-.128+math.sin(math.radians(a))*.0068,.165,.177+math.cos(math.radians(a))*.0068),(-.128+math.sin(math.radians(a))*.0078,.187,.177+math.cos(math.radians(a))*.0078)],.0007),tint=1.5)
    for x,z,h,c in((.158,.158,.030,'b6403c'),(.146,.166,.019,'c65a4a'),(.169,.163,.014,'b6403c')):
        T.put(P,rope([(x,0,z),(x+.001,h*.5,z),(x-.001,h,z)],lambda t,h=h:h*(.17-.05*t),10),tint=flat('eadcc0')); q=lathe([(0,h*.42),(h*.24,h*.36),(h*.44,h*.12),(h*.46,0),(h*.36,-h*.02),(0,h*.05)],26,24); T.put(P,q,(x-.001,h*.92,z),(6,0,-5),tint=lambda p,c=c,h=h:mix(np.tile(col('f2e2c8'),(len(p),1)),col(c),sm(-h*.01,h*.05,p[:,1]))*np.where((noise3(p/h*7,3)>.66)&(p[:,1]>h*.1),2.0,1)[:,None])
    T.put('copper',lathe([(0,0),(.0095,0),(.0100,.003),(.0100,.016),(.0060,.022),(.0060,.026),(.0078,.028),(.0070,.031),(0,.032)],36,24),(.052,.002,.164))
    place('props/small_door','Visual/House','house_outside')
    # panes: the window and a round one under the roof. Their glow is set by the script
    G=Hero('house_panes',group='panes',seen=False); G.put(GLOW,block((.066,.066,.004),1),(.106,.150,.1475)); G.put(GLOW,lathe([(0,.003),(.014,.003),(.015,0),(0,0)],0,28),(.034,.352,.1375),(90,0,0)); place('props/small_door','Visual/SmallWindow','house_panes',keep=True)
    for a in(0,): T.put(P,hoop(.0165,.0030,32,1.3),(.034,.352,.1400),(90,0,0),tint=flat('5a3722')); T.put(P,rope([(.034,.337,.1425),(.034,.367,.1425)],.0011),tint=flat('5a3722')); T.put(P,rope([(.019,.352,.1425),(.049,.352,.1425)],.0011),tint=flat('5a3722'))
    # the door: four planks, straps with curls, a moon to knock with. Origin at the hinge
    D_=Hero('house_door',group='door')
    for i in range(4): D_.put(P,stone((.0335,.222-.002*(i%2),.0105),i+100,7,.45,.35),(.0185+i*.0335,.111,0),tint=long(('8a5230','7b4628','935a36','804a2b')[i],1,.40,i))
    for y in(.045,.176):
        for z,s in((.0068,1),(-.0068,-1)): D_.put('iron',rope([(.002,y,z),(.05,y+.001,z),(.088,y,z),(.103,y+.005,z),(.106,y+.014,z),(.098,y+.016,z),(.096,y+.010,z)],lambda t:.0034-.0016*t,26),tint=1.5)
        for x in(.012,.040,.070): D_.put('iron',ball(.0030,(1,1,.7),10,6),(x,y,.0098),tint=2.0)
        D_.put('iron',lathe([(0,-.010),(.0042,-.010),(.0042,.010),(0,.010)],0,14),(-.001,y,.003),tint=1.4)
    D_.put('brass',ball(.0068,(1,1,1),18,12),(.121,.106,.0165)); D_.put('brass',lathe([(0,0),(.0085,0),(.0075,.003),(.003,.005),(.0028,.010)],0,20),(.121,.106,.0050),(90,0,0)); D_.put('brass',ball(.0060,(1,1,1),14,10),(.121,.106,-.0130))
    patch(D_,'brass',crescent(1),(.0685,.130,.0060),(0,0,1),.0135,turn=20); D_.put('brass',ball(.0036,(1,1,1),12,8),(.0685,.146,.0080)); D_.put(P,hoop(.0145,.0020,26,1.2),(.0685,.205-.004,.0055),(90,0,0),tint=flat('4d2f1e')); D_.put(P,lathe([(0,.001),(.0135,.001)],0,20),(.0685,.201,.0054),(90,0,0),tint=flat('f0b860'))
    place('props/small_door','Visual/Door/Leaf','house_door')
def ridge():
    # a bent tile that lies over the ridge
    def f(u,v): a=(u-.5)*2.0; return V(math.sin(a)*.0205,math.cos(a)*.0125-.0105,(v-.5)*.031)
    q=sheet(12,2,f,(0,1,0),True); return q

class At:
    # puts things into a place of their own: origin o, turned by yaw
    def __init__(s,T,o,yaw=0): s.T=T; s.o=V(*o); s.R=rot(0,yaw,0)
    def put(s,m,p,pos=(0,0,0),r=None,k=1.0,tint=None):
        R=np.eye(3) if r is None else (rot(*r) if not isinstance(r,np.ndarray) else r); return s.T.put(m,p,s.R@V(*pos)+s.o,s.R@R,k,tint)
# the measures of the house, repeated in dev/house74.py: half widths, where it widens behind the plaster, its back,
# the upper floor and its ceiling, the stairs from foot to top
SLIM,WIDE,PLASTER,BACK,UP,TOP=.158,.225,-.030,-.565,.262,.500; FOOT,HEAD=-.190,.155; STAIR_Z=-.510; LOW=.007; HOLE=-.105
def inside():
    # The ground floor, only drawn while the door is open. In front of the plaster it is x +-.158 and up to z .115,
    # behind it x +-.225 and back to z -.565
    T=Hero('house_inside',group='inside'); wall=lambda s:grain('d9a866',34,.24,s); mid=lambda x0,x1,y0,y1,z0,z1,s,t,b=.2,n=9:T.put(P,*soft_(x0,x1,y0,y1,z0,z1,s,b,n,.15),tint=t)
    mid(-.236,.236,0,.262,-.581,BACK,1,wall(1))
    for s in(-1,1):
        x=sorted((s*SLIM,s*.172)); mid(*x,0,.262,PLASTER,.115,s+3,wall(3+s)); x=sorted((s*WIDE,s*.239)); mid(*x,0,.262,-.575,PLASTER,s+5,wall(5+s)); x=sorted((s*(SLIM+.002),s*.236)); mid(*x,0,.262,PLASTER,PLASTER+.012,s+7,wall(7+s),.2,6)
    mid(-.170,.170,.250,.262,PLASTER-.004,.125,6,grain('8a5a36',40,.3))
    for i in range(16): x=-.2100+i*.028; front=abs(x)<.150; z0,z1=(-.565,.128) if front else (-.565,PLASTER); T.put(P,stone((.0274,.007,z1-z0),i+300,6,.45,.3),(x,.0035,(z0+z1)/2),tint=long(('7a4c2e','8a5836','6e4429')[i%3],2,.4,i))
    for i,z in enumerate((-.425,-.330,-.235,-.140)): beam(T,(-.229,.243,z),(.229,.243,z),.016,.018,seed=310+i,bow=0)
    for i,z in enumerate((-.035,.050)): beam(T,(-.162,.243,z),(.162,.243,z),.016,.018,seed=316+i,bow=0)
    # wainscot, with a rail
    def panel(a,b,nx,s,skip=lambda t:False):
        a,b=V(*a),V(*b); L=np.linalg.norm(b-a); n=int(L/.0212); u=(b-a)/L; R=np.stack([u,V(0,1,0),np.cross(u,V(0,1,0))],1)
        for i in range(n):
            c=a+u*(i+.5)*L/n
            if not skip(c): T.put(P,stone((L/n*.96,.074,.006),i+s,5,.5,.3),c+V(0,.042,0),R,tint=long('6b3a5e',1,.3,i))
        T.put(P,block((L,.006,.009),1.3),(a+b)/2+V(0,.081,0),R,tint=long('4d2f1e',0))
    for s in(-1,1): panel((s*(SLIM-.002),0,PLASTER+.002),(s*(SLIM-.002),0,.112),0,320+s); panel((s*(WIDE-.002),0,-.460 if s<0 else -.462),(s*(WIDE-.002),0,PLASTER),0,340+s,lambda c,s=s:s>0 and -.31<c[2]<-.17); panel((s*(SLIM+.004),0,PLASTER-.003),(s*(WIDE-.004),0,PLASTER-.003),0,360+s)
    # hearth in the right wall, warming the whole back room
    H_=At(T,(WIDE+.001,0,-.240),-90); hx=0
    for r in range(5):
        for s in(-1,1): H_.put(P,stone((.026,.0215,.040),r*2+s+360,5,.7,.8),(s*.040,.018+r*.0205,.020),tint=grain(STONES[(r+s)%5],90,.4,r))
    for i in range(7): a=math.radians(-66+i*22); H_.put(P,stone((.0185,.024,.040),i+380,5,.6,.7),(math.sin(a)*.040,.098+math.cos(a)*.022,.022),(0,0,-math.degrees(a)*.8),tint=grain(STONES[i%5],90,.4,i))
    q,c=soft_(-.030,.030,.004,.100,.000,.008,395,.2,5,.2); H_.put(P,q,c,tint=flat('1c1412')); H_.put(P,stone((.118,.010,.062),396,7,.6,.5),(0,.009,.040),tint=grain('8a7f86',80,.3))
    for i,(a,y) in enumerate(((14,.0195),(-18,.0195),(4,.0275))): H_.put(P,lathe([(0,-.020),(.0045,-.020),(.0050,0),(.0045,.020),(0,.020)],0,12),((i-1)*.004,y,.024),(0,a,90),tint=grain('5a3826',120,.5,i))
    H_.put('ember',ball(.018,(1,.28,.6),18,8),(0,.0165,.024)); H_.put(P,stone((.136,.010,.052),397,7,.5,.4),(0,.130,.024),tint=long('5a3520',0)); q,c=soft_(-.045,.045,.134,.252,.000,.030,398,.25,7,.4); H_.put(P,q,c,tint=grain('c79a62',36,.3))
    # on the mantel: a clock, a candle, a thimble; above it the portrait of the upstairs neighbor, as they know them
    H_.put(P,stone((.022,.024,.012),399,6,.8,.2),(-.044,.147,.030),tint=long('7a4a2c',1)); H_.put(P,lathe([(0,.002),(.0075,.002),(.008,0),(0,0)],0,20),(-.044,.148,.0360),(90,0,0),tint=flat('f0e4c6')); H_.put('ink',rope([(-.044,.148,.0388),(-.044,.1535,.0388)],.0006)); H_.put('ink',rope([(-.044,.148,.0388),(-.040,.148,.0388)],.0006))
    H_.put('wax',lathe([(0,0),(.0032,0),(.0030,.014),(0,.014)],0,12),(.050,.136,.034)); H_.put(GLOW,ball(.0020,(1,1.9,1),10,8),(.050,.154,.034)); H_.put('brass',lathe([(0,0),(.0080,0),(.0082,.002),(0,.002)],0,18),(.050,.135,.034))
    H_.put('iron',shell([(.0060,0),(.0066,.001),(.0056,.012),(.0050,.0135),(.0050,.012),(.0058,.001)],0,18),(.026,.135,.036),tint=2.2)
    fr=[(-.033,-.026),(.033,-.026),(.033,.026),(-.033,.026)]; o=V(0,.190,.0330)
    for a,b in zip(fr,fr[1:]+fr[:1]): H_.put('brass',rope([o+V(a[0],a[1],.001),o+V(b[0],b[1],.001)],.0032))
    H_.put(P,plate(fr,.0016,.0003),o,tint=lambda p:mix(np.tile(col('5a6f78'),(len(p),1)),col('7a4c2e'),(p[:,1]<-.010)*1.))
    for s in(-1,1): H_.put(P,ball(.5,(.013,.034,.004),16,10),o+V(s*.011,.006,.0018),tint=flat('6b3d22')); H_.put(P,ball(.5,(.020,.012,.005),16,8),o+V(s*.014,-.012,.0022),tint=flat('7d4a2b')); H_.put(P,ball(.5,(.015,.005,.005),12,6),o+V(s*.011,.022,.0020),tint=flat('6a3a96'))
    # stairs all along the back wall, worn in the middle by an unreasonable number of feet
    N=13; run=(HEAD-FOOT)/N; rise=(UP-LOW)/N
    for i in range(N):
        x=FOOT+(i+.5)*run; y=LOW+(i+1)*rise-.003; q=stone((run*1.16,.006,.094),i+400,6,.6,.35); q.v[:,1]-=.0011*np.exp(-(q.v[:,2]/.022)**2)*(q.v[:,1]>0); T.put(P,q,(x,y-.0012*(i<N-1),STAIR_Z-.003),tint=long('8a5836',2,.4,i)); T.put(P,stone((.004,rise,.092),i+600,4,.4,.3),(x-run/2+.003,y-rise/2,STAIR_Z-.003),tint=long('6e4429',2,.3,i))
        q,c=soft_(x-run/2,x+run/2,.004,y-.002,-.4630,-.4570,i+410,.3,6,.2); T.put(P,q,c,tint=long('6b3a5e',1,.3,i))
    for i in range(0,N+1,2): x=FOOT+i*run; y=LOW+i*rise; T.put(P,rope([(x,y,-.4600),(x,y+.058,-.4600)],lambda t:.0024+.0010*math.sin(t*math.pi*3)**2,14),tint=flat('4d2f1e')) if y+.058<.25 or x>HOLE else None
    T.put(P,rope([(FOOT-.004,LOW+.058,-.460),(0,LOW+.058+(0-FOOT)*rise/run,-.460),(HEAD-.02,UP+.040,-.460)],.0038,20),tint=flat('5a3520')); T.put('brass',ball(.0056,(1,1,1),14,10),(FOOT-.004,LOW+.063,-.460))
    # under them the door of somebody even smaller
    dx=.055; dz=-.4565; ol=[(-.0125,0),(.0125,0)]+[(math.cos(t)*.0125,.030+math.sin(t)*.0125) for t in np.linspace(0,math.pi,14)]
    T.put(P,plate(ol,.003,.0008),(dx,.008,dz),tint=long('b6403c',1,.3)); T.put(P,rope([(dx-.0145,.007,dz+.001),(dx-.0145,.038,dz+.001),(dx-.0100,.0490,dz+.001),(dx,.0528,dz+.001),(dx+.0100,.0490,dz+.001),(dx+.0145,.038,dz+.001),(dx+.0145,.007,dz+.001)],.0022,30),tint=flat('4d2f1e')); T.put('brass',ball(.0015),(dx+.008,.026,dz+.004)); T.put(GLOW,lathe([(0,.0012),(.0034,.0012),(.0034,0),(0,0)],0,16),(dx,.040,dz+.0028),(90,0,0)); T.put(P,block((.024,.0016,.010),1.2),(dx,.0082,dz+.010),tint=flat('c9a55c'))
    # rug, armchair by the fire, a table that was a spool of thread
    T.put(P,lathe([(0,.0018),(.060,.0018),(.0630,.0006),(.0625,0),(0,0)],0,48),(-.030,.0070,-.260),tint=flat('6a3a72'))
    for i,h in enumerate(('9a3a4c','e0c07a','3f6f78','e0c07a')):
        a,b=i*.0126+(.0 if i else 0),(i+1)*.0126-.0003; T.put(P,lathe([(a,.0021),(a+.0006,.0025),(b-.0006,.0025),(b,.0021)],0,48),(-.030,.0070,-.260),tint=grain(h,300,.35,i))
    A=V(.105,.007,-.350); R=rot(0,38,0); st=lambda m,q,p,r=(0,0,0),tint=None:T.put(m,q,A+R@V(*p),R@rot(*r),tint=tint); vel=grain('8e3247',60,.3)
    st(P,stone((.058,.020,.050),430,7,.95,.4),(0,.024,0),tint=vel); st(P,stone((.060,.070,.018),431,8,.95,.4),(0,.052,-.022),(-9,0,0),tint=vel); [st(P,stone((.014,.034,.052),432+s,7,.95,.4),(s*.031,.034,.002),tint=vel) for s in(-1,1)]; st(P,stone((.044,.012,.040),434,7,.95,.4),(0,.038,.004),tint=grain('d59a4a',60,.3))
    for sx in(-1,1):
        for sz in(-1,1): st(P,lathe([(0,0),(.0030,0),(.0042,.012),(0,.014)],0,12),(sx*.024,.001,sz*.018),tint=flat('4d2f1e'))
    B=V(.118,.007,.050); T.put(P,lathe([(0,0),(.021,0),(.0215,.004),(.012,.008),(.011,.012),(.011,.032),(.012,.036),(.0215,.040),(.021,.044),(0,.044)],0,32),B,tint=grain('caa06a',80,.3)); T.put('red_cap',lathe([(0,.011),(.0145,.012),(.0155,.022),(.0145,.032),(0,.033)],22,30,lambda q,g:q*np.stack([1+.012*np.sin(q[:,1]*3200),1+0*g,1+.012*np.sin(q[:,1]*3200)],1)),B)
    T.put('ivory',shell([(.0045,0),(.0062,.004),(.0068,.0095),(.0062,.0095),(.0055,.004),(.0040,.0012)],0,20),B+V(-.008,.044,.006)); T.put(P,lathe([(0,.0072),(.0058,.0072)],0,16),B+V(-.008,.044,.006),tint=flat('8a4a1e')); T.put('ivory',hoop(.0030,.0008,14),B+V(-.0155,.049,.006),(90,0,0)); T.put('ivory',lathe([(0,.0008),(.010,.0012),(.0125,.0024),(.0120,.0012),(.009,0),(0,0)],0,26),B+V(.009,.044,-.004)); T.put(P,stone((.012,.008,.010),440,6,.9,.9),B+V(.009,.0495,-.004),tint=grain('b9783c',200,.5))
    # a bed made of a matchbox, along the left wall, with a pillow for each ear against the noise
    M=V(-.184,.007,-.115); T.put(P,stone((.070,.024,.128),450,8,.35,.2),M+V(0,.018,0),tint=lambda p:mix(np.tile(col('c9a55c'),(len(p),1)),col('3f5f8a'),(np.abs(p[:,0])>.030)*.9)); T.put(P,stone((.060,.018,.116),451,8,.95,.3),M+V(0,.034,0),tint=flat('f0e4c6'))
    q=stone((.066,.020,.086),452,12,.95,.6); q.v[:,1]+=.0012*np.sin(q.v[:,0]*210)*np.sin(q.v[:,2]*190); T.put(P,q,M+V(0,.039,.014),tint=lambda p:np.stack([col(('b6403c','e0c07a','4a7f86','8f6fb0','d59a4a')[(int((a+1)*62)*3+int((b+1)*62)*2)%5]) for a,b in p[:,[0,2]]])*(.85+.3*noise3(p*160))[:,None])
    for s in(-1,1): T.put(P,stone((.027,.013,.026),453+s,8,.98,.5),M+V(s*.0155,.048,-.042),(0,s*9,s*7),tint=flat('f6ecd6'))
    T.put(P,plate([(-.036,0),(.036,0),(.036,.036),(.020,.046),(0,.050),(-.020,.046),(-.036,.036)],.005,.0012),M+V(0,.008,-.070),tint=long('6b3a22',1)); patch(T,'brass',crescent(1),M+V(0,.044,-.0650),(0,0,1),.0080)
    # the broom that is used on the ceiling, and where it has been used
    T.put(P,rope([(-.212,.010,-.215),(-.214,.150,-.221)],.0024),tint=flat('8a5a36')); T.put('wood_light',lathe([(0,.026),(.0055,.026),(.0068,.018),(.0110,0),(0,.002)],0,18,lambda q,g:q*np.stack([1+.08*np.sin(g*9),1+0*g,.45+.03*np.sin(g*9)],1)),(-.2145,.148,-.221),(0,0,2),tint=.9)
    for i,(x,z) in enumerate(((-.150,-.270),(-.128,-.290),(-.142,-.296),(-.110,-.268))): T.put(P,lathe([(0,0),(.0040+.001*(i%2),.0004),(.0030,.0016),(0,.0010)],0,14),(x,.2505,z),(180,0,0),tint=flat('5a3a24'))
    # shelf of books on the left wall by the door, a stamp as a picture, what hangs from the beams
    for k,y in enumerate((.112,.152)):
        T.put(P,block((.020,.004,.090),1.2),(-.149,y,.030),tint=long('5a3520',2)); z=-.010
        while z<.068:
            w=rng.uniform(.0052,.0088); h=rng.uniform(.021,.029); T.put(P,stone((.015,h,w*.96),int(rng.integers(900)),4,.35,.2),(-.149,y+.002+h/2,z+w/2),tint=lambda p,c=('8e3247','3f5f8a','c9973f','4d6b45','6a3a72')[int(rng.integers(5))],h=h:np.outer(np.where(np.abs(np.abs(p[:,1])-h*.33)<.0011,1.7,1.),col(c))); z+=w
    S_=At(T,(WIDE-.0005,.168,-.110),-90); sx,sy=0,0; w,h=.020,.025; ed=[]
    for a,b in(((-w,-h),(w,-h)),((w,-h),(w,h)),((w,h),(-w,h)),((-w,h),(-w,-h))):
        n=12 if a[1]==b[1] else 15
        for i in range(n): t=(i+.0)/n; k=1-.045*(i%2); ed.append(((a[0]+(b[0]-a[0])*t)*k,(a[1]+(b[1]-a[1])*t)*k))
    S_.put(P,plate(ed,.0012,.0003),(0,0,.0004),(0,0,-3),tint=flat('f4ead2')); S_.put(P,plate([(-.0155,-.0205),(.0155,-.0205),(.0155,.0205),(-.0155,.0205)],.0010,.0002),(0,0,.0011),(0,0,-3),tint=lambda p:mix(np.tile(col('a8485a'),(len(p),1)),col('d9808a'),sm(-.02,.02,p[:,1]))); S_.put(P,plate([(a*.0125,b*.0125) for a,b in((-.35,-1),(.35,-1),(.35,.45),(.55,.45),(.0,1.15),(-.55,.45),(-.35,.45))],.0012,.0004),(0,-.002,.0021),(0,0,-3),tint=flat('f4dfc0'))
    lx,lz=-.030,-.235; T.put('iron',rope([(lx,.242,lz),(lx,.214,lz)],.0009)); T.put('brass',lathe([(0,.012),(.004,.011),(.012,.003),(.0125,0),(.010,.001),(0,.006)],0,22),(lx,.203,lz)); T.put(GLOW,ball(.0068,(1,1.1,1),16,12),(lx,.200,lz))
    for i,(x,z,c) in enumerate([(-.120,-.140,'e8d8b0'),(-.112,-.140,'e8d8b0'),(.110,-.140,'b6403c'),(.118,-.140,'b6403c'),(.126,-.140,'c65a2a'),(.170,-.425,'5e8c57'),(.180,-.425,'8f78b5')]):
        T.put('rope',rope([(x,.238,z),(x,.222,z)],.0006)); T.put(P,ball(.0055,(1,1.25,1),12,8),(x,.216,z),tint=flat(c)) if i<5 else [T.put('leaf' if i==5 else 'lavender',rope([(x,.224,z),(x+rng.uniform(-.008,.008),.204,z+rng.uniform(-.006,.006))],lambda t:.0010+.0016*t,5)) for _ in range(9)]
    # an umbrella in a thimble by the door
    T.put('iron',shell([(.0110,0),(.0122,.002),(.0105,.024),(.0098,.0265),(.0090,.025),(.0100,.002)],0,24,lambda q,g:q*np.stack([1+.02*np.sin(g*24)*(q[:,1]>.006),1+0*g,1+.02*np.sin(g*24)*(q[:,1]>.006)],1)),(-.140,.007,.090),tint=2.3); T.put(P,rope([(-.140,.012,.090),(-.137,.060,.091),(-.136,.082,.092)],lambda t:.0030+.0035*math.sin(t*math.pi)**.6*(t<.8),24),tint=flat('6a3a96')); T.put(P,rope([(-.136,.082,.092),(-.1355,.096,.0925),(-.131,.099,.093),(-.128,.094,.093)],.0014,12),tint=flat('5a3520'))
    # a sign at the foot of the stairs, painted by somebody who has given up
    T.put(P,stone((.052,.030,.004),470,7,.5,.5),(-.180,.128,BACK+.0015),(0,0,3),tint=long('c9a06a',0)); T.put(P,plate([(-.6,-.22),(.2,-.22),(.2,-.55),(1.0,0),(.2,.55),(.2,.22),(-.6,.22)][::1],.12,.03),(-.176,.119,BACK+.0036),(0,0,3+38),.0125,tint=flat('b6403c'))
    place('props/small_door','Visual/Inside','house_inside')

def upstairs():
    # The landing and the way to it: x +-.225, z -.565 to -.030, y .262 to .500; the stairs come up along the back
    T=Hero('house_upstairs',group='upstairs'); mid=lambda x0,x1,y0,y1,z0,z1,s,t,b=.2,n=9:T.put(P,*soft_(x0,x1,y0,y1,z0,z1,s,b,n,.15),tint=t); pl=lambda s:grain('4b3f63',30,.34,s)
    mid(-.236,.236,UP-.01,TOP,-.581,BACK,1,pl(1)); mid(WIDE,.239,UP-.01,TOP,-.575,PLASTER,2,pl(2)); mid(-.236,.236,UP-.01,TOP,PLASTER,PLASTER+.012,3,pl(3)); mid(-.239,-WIDE,.250,TOP,-.575,-.455,4,pl(4))
    # what the passage lies behind: a wall with its mouth left open (z -.1375 to -.0525), and the bend at the back
    mid(-.1225,-.112,UP,TOP,-.358,-.139,5,pl(5)); mid(-.1225,-.112,UP,TOP,-.0510,-.030,6,pl(6),.2,5); mid(-.1225,-.112,UP+.178,TOP,-.141,-.049,7,pl(7),.2,6); mid(-.112,-.050,UP,TOP,-.372,-.358,8,pl(8),.2,6); mid(-.064,-.050,UP,TOP,-.462,-.360,9,pl(9),.2,6); mid(-.236,-.050,UP,TOP,-.464,-.4575,10,pl(10),.2,8)
    mid(-.236,.236,TOP,TOP+.010,-.578,PLASTER+.01,11,grain('2c2030',40,.3))
    # boards, which are the ceiling of the room below as well, with a hole for the stairs
    for i in range(17):
        z=-.0420-i*.0312; z0=z-.0152
        for x0,x1,low in(((-.232,-.119,.004),(-.119,.232,0)) if z0>-.462 else ((-.232,-.119,.004),(-.119,HOLE,0),(HEAD,.232,0))): T.put(P,stone((x1-x0,.012-low,.0305),i+500,8,.35,.25),((x0+x1)/2,UP-.006-low/2,z), # lower under the passage, whose carpet is thin
tint=long(('5d3a26','6b442b','54331f')[i%3],0,.45,i))
    for x in(HOLE-.004,HEAD+.004): beam(T,(x,UP-.008,-.462),(x,UP-.008,-.565),.010,.018,seed=int(x*900)+300)
    beam(T,(HOLE-.006,UP-.008,-.4580),(HEAD+.006,UP-.008,-.4580),.012,.018,seed=77)
    for i in range(8): x=-.044+i*.0262; T.put(P,rope([(x,UP,-.458),(x,UP+.066,-.458)],lambda t:.0024+.0011*math.sin(t*math.pi*3)**2,14),tint=flat('3a2418')) if x<HEAD-.005 else None
    T.put(P,rope([(-.050,UP+.068,-.458),(HEAD-.008,UP+.068,-.458)],.0040),tint=flat('4d2f1e')); T.put('brass',ball(.0060),(HEAD-.006,UP+.071,-.458))
    for i,z in enumerate((-.400,-.290,-.180,-.070)): beam(T,(-.110,TOP-.007,z),(.229,TOP-.007,z),.015,.016,'33201a',seed=520+i,bow=0)
    # a carpet that has seen more shoes than the rest of the tower, from the stairs to the door
    way=spline([(.190,-.500),(.170,-.380),(.110,-.230),(.020,-.110),(-.108,-.095)],50); d=np.gradient(way,axis=0); d/=np.linalg.norm(d,axis=1)[:,None]; w=.034
    q=sheet(50,14,lambda u,v:(lambda p,e:V(p[0]-e[1]*(v-.5)*2*w,UP+.0012+.0006*math.sin(u*60),p[1]+e[0]*(v-.5)*2*w))(way[int(round(u*50))],d[int(round(u*50))]),(0,1,0),True); T.put(P,q,tint=lambda p:np.outer(.75+.4*noise3(p*190,2),col('8e2f44')))
    for s in(-1,1): T.put(P,rope([V(p[0]-e[1]*s*w,UP+.0016,p[1]+e[0]*s*w) for p,e in zip(way,d)],.0017),tint=flat('c9973f'))
    # the door frame: padded velvet with brass studs, and light creeping out below
    for s in(-1,1): z=-.095+s*.0515; T.put(P,stone((.010,.182,.016),530+s,8,.95,.3),(-.1085,UP+.091,z),tint=grain('6a2340',60,.3)); [T.put('brass',ball(.0022,(.6,1,1),10,6),(-.1030,UP+.014+k*.022,z)) for k in range(8)]
    T.put(P,stone((.010,.016,.119),533,8,.95,.3),(-.1085,UP+.185,-.095),tint=grain('6a2340',60,.3)); [T.put('brass',ball(.0022,(.6,1,1),10,6),(-.1030,UP+.185,-.095+k*.0165)) for k in range(-3,4)]
    # two posts, whose rope is a thing of its own
    for z in(-.046,-.1500): T.put('brass',lathe([(0,0),(.0125,0),(.0130,.0015),(.0090,.0040),(.0030,.0060),(.0026,.058),(.0045,.0600),(.0050,.0640),(.0036,.0670),(0,.0690)],0,26),(-.078,UP,z))
    # a row of hooks with what nobody needs in there, on the right wall
    T.put(P,stone((.007,.020,.190),540,8,.5,.4),(WIDE-.003,UP+.150,-.200),tint=long('6b442b',2)); hues=('b6403c','4a7f86','d59a4a','5e8c57','8f6fb0')
    for i in range(5):
        z=-.120-i*.040; T.put('brass',rope([(WIDE-.007,UP+.152,z),(WIDE-.014,UP+.150,z),(WIDE-.018,UP+.156,z)],.0014,10))
        if i in(0,2,3): T.put(P,sheet(16,24,lambda u,v,z=z:V(WIDE-.0125-.0035*math.sin(u*9+v*2)-.003*math.sin(v*3.1),UP+.154-v*(.062+.010*math.sin(i*2)),z+(u-.5)*(.012+.014*v)),(-1,0,0),True),tint=lambda p,c=hues[i]:np.outer(1.0-.35*(np.sin(p[:,1]*520)>.55),col(c)))
        elif i==1: T.put(P,lathe([(0,.013),(.0070,.012),(.0085,.004),(.0088,0),(.0160,-.001),(.0165,-.0025),(.0085,-.002),(0,-.001)],0,28),(WIDE-.020,UP+.158,z),(12,0,14),tint=grain('3a3340',80,.3))
        else: T.put(P,rope([(WIDE-.016,UP+.156,z),(WIDE-.018,UP+.120,z+.003),(WIDE-.016,UP+.096,z)],lambda t:.0024+.0042*math.sin(t*math.pi)**.7,24),tint=flat('2f5f4a'))
    # below it a bench out of a domino, for whoever is waiting for somebody
    T.put(P,stone((.034,.009,.150),550,9,.6,.12),(WIDE-.021,UP+.040,-.200),tint=flat('1c1820')); T.put(P,block((.030,.0012,.0014),1),(WIDE-.021,UP+.0450,-.200),tint=flat('e8dcc0'))
    for x,z in((-.008,-.022),(.008,-.022),(0,-.036),(-.008,-.050),(.008,-.050),(-.008,.022),(.008,.050),(0,.036)): T.put(P,lathe([(0,.0004),(.0030,.0006),(.0036,0)],0,14),(WIDE-.021+x,UP+.0447,-.200+z),tint=flat('e8dcc0'))
    for z in(-.255,-.145): T.put(P,lathe([(0,0),(.0125,0),(.0125,.004),(.0075,.008),(.0075,.028),(.0125,.032),(.0125,.036),(0,.036)],0,24),(WIDE-.021,UP,z),tint=grain('caa06a',80,.3))
    # posters, half of them torn: a disc and a lightning bolt, a crescent of cheese, a cat crossed out
    def poster(at,yaw,turn,ground,parts,w=.030,h=.042):
        Q=At(T,at,yaw); e=[(-w,-h),(w,-h),(w,h*.86),(w*.8,h),(-w,h)]; Q.put(P,plate(e,.0008,.0002),(0,0,0),(0,0,turn),tint=lambda p:np.outer(.8+.35*noise3(p*150,3),col(ground)))
        for i,(sh,x,y,k,c,t) in enumerate(parts): Q.put(P,plate([(a*k,b*k) for a,b in sh],.0008,.0002),rot(0,0,turn)@V(x,y,.0006+i*.0004),(0,0,turn+t),tint=flat(c))
        for x in(-w*.9,w*.9): Q.put('brass',ball(.0014,(1,1,.6),8,5),rot(0,0,turn)@V(x,h*.82,.0014))
    bolt=[(-.2,-1),(.5,.15),(.05,.12),(.35,1),(-.5,-.1),(-.02,-.08)]; ear=lambda s:[(s*.75+a*.55,.75+b*.55) for a,b in disc(1,18)]; bar=[(-1.2,-.16),(1.2,-.16),(1.2,.16),(-1.2,.16)]
    poster((-.1118,UP+.112,-.310),90,4,'d8c9a0',[(disc(1,30),0,.006,.022,'1c1820',0),(disc(1,20),0,.006,.008,'c23a6a',0),(bolt,.010,-.020,.016,'e0a030',-12)])
    poster((-.010,UP+.120,PLASTER-.0005),180,-3,'2f6f78',[(disc(1,30),0,.004,.017,'f0dfb0',0),(ear(-1),0,.004,.017,'f0dfb0',0),(ear(1),0,.004,.017,'f0dfb0',0),(disc(1,14),-.006,.007,.0026,'1c1820',0),(disc(1,14),.006,.007,.0026,'1c1820',0)],.034,.046)
    poster((.078,UP+.108,PLASTER-.0005),180,5,'c9813f',[(disc(1,26),0,.002,.018,'5a2f1a',0),([(-1,.3),(-.2,.75),(-.75,1.55)],0,.002,.018,'5a2f1a',0),([(1,.3),(.2,.75),(.75,1.55)],0,.002,.018,'5a2f1a',0),(bar,0,.004,.026,'c22a2a',45)])
    # a lamp made of a bead, low light; crates of things for the club; cables on their way through the wall
    T.put('iron',rope([(.110,TOP-.002,-.250),(.110,TOP-.052,-.250)],.0010)); T.put('iron',lathe([(0,.016),(.004,.015),(.016,.002),(.0165,0),(.014,.0012),(0,.008)],0,24),(.110,TOP-.066,-.250),tint=1.6); T.put(GLOW,ball(.0065,(1,1.1,1),16,12),(.110,TOP-.069,-.250))
    for i,(x,y,z,r) in enumerate(((.196,0,-.062,8),(.190,.0375,-.064,-12),(.155,0,-.058,-5))): C=At(T,(x,UP+y,z),r); [C.put(P,stone((.036,.0098,.034),560+i*5+k,5,.4,.4),(0,.0055+k*.0118,0),tint=long(('8a5a36','7a4c2e')[k%2],0,.4,k)) for k in range(3)]; [C.put(P,stone((.0045,.037,.004),570+i+k,4,.5,.3),((k%2)*.028-.014,.0185,.018),tint=long('5d3a26',1)) for k in(0,1)]
    for k,(y,c) in enumerate(((.026,'1c1820'),(.021,'5a1f2a'),(.017,'1c1820'))): T.put(P,rope([(.150,UP+.006,PLASTER-.004),(.090,UP+y*.4,PLASTER-.004),(.0,UP+y,PLASTER-.005),(-.090,UP+y+.003*k,PLASTER-.005),(-.1100,UP+y,PLASTER-.012)],.0019,40),tint=flat(c))
    place('props/small_door','Visual/Upstairs','house_upstairs')

def hang():
    # on the corner of the mirror away from the orb: post up to x .4675, ball at (.43, 2.085)
    T=Hero('hat_and_cloak',group='hang'); X=.43; Y=2.085; C=V(X+.012,Y+.030,.012)
    # --- the hat: brim, crown that has fallen over, band, stars
    hue=lambda h,s=26,k=.30,sd=1:(lambda p:np.outer(1-k/2+k*noise3(p*s,sd),dye('lilac',h)))
    tilt=rot(7,0,-9); wav=lambda q,g:q+np.stack([0*g,(.024*np.sin(2*g+.9)+.010*np.sin(3*g+2))*sm(.08,.215,np.hypot(q[:,0],q[:,2])),0*g],1)
    brim=shell([(.088,.000),(.130,-.003),(.175,-.011),(.208,-.021),(.216,-.019),(.214,-.013),(.176,.000),(.130,.009),(.094,.014)],40,72,wav); T.put('lilac',brim,C,tilt,tint=hue('5b3185'))
    rim=np.array([wav(np.array([[math.sin(a)*.2155,-.0175,math.cos(a)*.2155]]),np.array([a]))[0] for a in np.linspace(0,TAU,73)]); T.put('brass',rope(rim,.0036),C,tilt)
    T.put('plum_dark',lathe([(0,.006),(.092,.006)],0,40),C,tilt,tint=.5)
    pts=spline([(0,.004,0),(.002,.070,.002),(.010,.140,.004),(.030,.205,.010),(.072,.250,.022),(.126,.254,.040),(.170,.222,.056),(.190,.170,.062)],64); rad=np.interp(np.linspace(0,1,65),[0,.10,.30,.46,.60,.74,.88,1],[.104,.098,.080,.064,.050,.035,.019,.005])
    fold=lambda t,g:1+sm(.02,.12,t)*(.030*np.sin(g*3+t*9)+.035*np.sin(t*46+np.sin(g+1)*1.6)*sm(.1,.35,t)*(1-sm(.8,1,t)))
    crown,F=sweep(pts,rad,56,fold,up=(0,0,1)); T.put('lilac',crown,C,tilt,tint=hue('6a3b9a',24,.32,2))
    def on(i,g,off=0): s,k=F[i]; r=rad[i]*fold(i/64,np.array([g]))[0]; n=math.sin(g)*s+math.cos(g)*k; return tilt@(pts[i]+n*(r+off))+C,tilt@n
    band=[]; 
    for lo,hi,m,t in((4,11,'blanket',1.15),):
        q=[np.array([on(i,g,.004)[0] for g in np.arange(56)/56*TAU]) for i in range(lo,hi+1)]; p=grid(q,False,None,V(0,1,0)); T.put(m,p,tint=t)
        for i in(lo,hi): T.put('brass',rope(np.array([on(i,g,.005)[0] for g in np.linspace(0,TAU,57)]),.0026))
    fr=[g for g in np.linspace(0,TAU,73)[:-1]]; look=max(fr,key=lambda g:on(8,g)[1]@V(-.15,0,1)); p,n=on(8,look,.007); 
    for s,r in((1,.020),): patch(T,'brass',[(math.cos(a)*1.0,math.sin(a)*1.0) for a in np.linspace(0,TAU,28)[:-1]],p,n,r); patch(T,'teal_glow',[(math.cos(a),math.sin(a)) for a in np.linspace(0,TAU,24)[:-1]],p+n*.0025,n,r*.55,tint=.8)
    for i,dg,s,w in((17,.35,.016,'s'),(21,-.55,.012,'s'),(26,.10,.019,'m'),(33,-.35,.013,'s'),(18,1.6,.013,'s'),(27,1.35,.011,'s'),(24,-1.7,.014,'s'),(38,.7,.010,'s'),(44,-.1,.009,'s')): p,n=on(i,look+dg,.0012); patch(T,'brass',star(1,5,.45) if w=='s' else crescent(1),p,n,s,turn=i*13)
    e=tilt@pts[-1]+C; T.put('brass',rope([e+V(0,.004,0),e-V(-.001,.020,0),e-V(0,.040,0)],.0010,8)); patch(T,'brass',crescent(1),e-V(0,.054,0),(0,0,1),.0150); T.put('brass',ball(.0052),e)
    # --- the cloak, on a hook at the outer side of the post
    H=V(.480,1.905,.0); T.put('brass',lathe([(0,0),(.014,0),(.013,.004),(.005,.007),(.004,.014)],0,20),(.467,1.930,0),(0,0,-90)); T.put('brass',rope([(.472,1.930,0),(.496,1.926,0),(.505,1.938,0),(.500,1.950,0)],.0042,14)); T.put('brass',ball(.0066),(.500,1.952,0))
    ys=np.linspace(1.905,.330,70); K=len(ys); t=np.linspace(0,1,K); a_=np.interp(t,[0,.03,.10,.30,.65,1],[.022,.034,.046,.054,.060,.070]); b_=np.interp(t,[0,.03,.10,.30,.65,1],[.040,.066,.098,.118,.134,.152]); seg=150; g=np.arange(seg)/seg*TAU; g0=.62
    way=lambda x:(x-g0+math.pi)%TAU-math.pi
    def ring(i):
        T_=t[i]; amp=.05+.17*sm(.0,.35,T_); wob=g*9+.9*np.sin(2*g+1.3)+.6*np.sin(T_*5+g*2)+.5*np.sin(T_*11); fo=1+amp*(np.abs(np.sin(wob/2))**.8-.62)+.035*np.sin(g*17+T_*8)*sm(.1,.5,T_)
        fo=fo-.40*np.exp(-(way(g)/.17)**2)*sm(.03,.14,T_); y=ys[i]+(.020*np.sin(3*g+1)+.010*np.sin(7*g))*sm(.72,1,T_); sway=.006*math.sin(T_*6)
        return np.stack([.4735+a_[i]+np.sin(g)*a_[i]*fo+.010*T_,y,np.cos(g)*b_[i]*fo+sway],1)
    rows=[ring(i) for i in range(K)]; inn=[r.mean(0)+(r-r.mean(0))*V(.90,1,.95) for r in rows[-1:-9:-1]]; full=[rows[0].mean(0)[None]]+rows+inn
    cl=grid(full,False,None,V(0,1,0)); G=np.concatenate([g]*len(full)); I=np.concatenate([np.zeros(seg,int)]+[np.full(seg,min(i,K-1)) for i in range(len(full)-1)]); D2=np.concatenate([np.zeros(seg,int)]+[np.full(seg,0 if i<K else 1) for i in range(len(full)-1)])
    base,lin_,bor=dye('lilac','2c4283'),dye('lilac','9a4a34'),dye('lilac','1c2b5e')
    def tint(p): n=(.84+.32*noise3(p*V(30,8,30),5))[:,None]; c=mix(np.tile(base,(len(p),1)),bor,((t[I]>.925)&(D2==0))*1.); return mix(c,lin_,((np.abs(way(G))<.17)&(t[I]>.05)|(D2>0))*1.)*n
    T.put('lilac',cl,tint=tint)
    pull=lambda i,x,o:(lambda c,q:q+unit(q-c)*o)(rows[i].mean(0)*V(1,0,1)+V(0,1,0)*np.interp(x%TAU,np.r_[g,TAU],np.r_[rows[i][:,1],rows[i][0,1]]),V(*[np.interp(x%TAU,np.r_[g,TAU],np.r_[rows[i][:,k],rows[i][0,k]]) for k in range(3)]))
    for s in(-1,1): T.put('brass',rope(np.array([pull(i,g0+s*.185,.0015) for i in range(4,K)]),.0032))
    for i in(int(K*.925),K-1): T.put('brass',rope(np.array([pull(i,x,.0010) for x in np.linspace(g0+.185,g0+TAU-.185,150)]),.0028))
    for k in range(16):
        x=g0+.38+k*(TAU-.76)/15; i=int(K*.963); p=pull(i,x,.002); e=.03; q=pull(i,x+e,.002)-pull(i,x-e,.002); n=unit(np.cross(V(0,1,0),q)); n=n*np.sign(n@(p-rows[i].mean(0))); patch(T,'brass',star(1,5,.45) if k%3 else crescent(1),p,n,.0125 if k%3 else .0150,turn=k*21)
    for k in range(22):
        x=rng.uniform(g0+.35,g0+TAU-.35); i=int(rng.uniform(.18,.88)*K); p=pull(i,x,.001); q=pull(i,x+.03,.001)-pull(i,x-.03,.001); n=unit(np.cross(V(0,1,0),q)); n=n*np.sign(n@(p-rows[i].mean(0))); patch(T,'brass',star(1,4,.35),p,n,rng.uniform(.006,.010),turn=k*17)
    # the hood, slumped over the hook, and its clasp
    hood=join(.022,ell((.505,1.905,-.004),(.036,.032,.082)),ell((.512,1.868,-.030),(.040,.040,.070)),ell((.508,1.868,.046),(.034,.030,.040))); f=push(hood,lambda p:.0050*np.sin(p[:,1]*115+np.sin(p[:,2]*30)*1.5+p[:,0]*40)+.0035*np.sin(p[:,2]*70+p[:,1]*60)); f=cut(.008,f,ell((.500,1.925,.030),(.018,.030,.040))); h=skin(f,(.455,1.81,-.13),(.57,1.96,.12),.0045); T.put('lilac',h,tint=lambda p:mix(np.tile(base*1.08,(len(p),1)),lin_,sm(.004,-.002,ell((.500,1.925,.030),(.018,.030,.040))(p)))*(.84+.3*noise3(p*40,3))[:,None])
    p=pull(6,g0,.030); patch(T,'brass',crescent(1),p,(math.sin(g0)*.6,0,1),.0200); [T.put('brass',ball(.0075),pull(5,g0+s*.45,.006)) for s in(-1,1)]; T.put('brass',rope([pull(5,g0-.45,.008),p-V(0,.012,0),pull(5,g0+.45,.008)],.0016,16))
    place('props/mirror','Visual/HatAndCloak','hat_and_cloak')
for f in(outside,inside,upstairs,hang):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('house')
