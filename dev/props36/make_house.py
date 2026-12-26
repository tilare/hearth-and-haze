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

def inside():
    # only drawn while the door is open. The room: x +-.158, y .006 to .252, z -.292 to .115
    T=Hero('house_inside',group='inside'); wall=lambda s:grain('d9a866',34,.24,s)
    q,c=soft_(-.170,.170,0,.262,-.308,-.292,1,.2,9,.15); T.put(P,q,c,tint=wall(1))
    for s in(-1,1): q,c=soft_(s*.166-.007,s*.166+.007,0,.262,-.30,.115,s+3,.2,9,.15); T.put(P,q,c,tint=wall(3+s))
    q,c=soft_(-.170,.170,.250,.262,-.30,.125,6,.2,9,.1); T.put(P,q,c,tint=grain('8a5a36',40,.3))
    for i in range(12): x=-.154+i*.028; T.put(P,stone((.0274,.007,.430),i+300,6,.45,.3),(x,.0035,-.085),tint=long(('7a4c2e','8a5836','6e4429')[i%3],2,.4,i))
    for i,z in enumerate((-.235,-.135,-.035,.060)): beam(T,(-.162,.244,z),(.162,.244,z),.016,.018,seed=310+i,bow=0)
    # wainscot, with a rail
    for i in range(15): x=-.147+i*.021; T.put(P,stone((.0202,.074,.006),i+320,5,.5,.3),(x,.042,-.289),tint=long('6b3a5e',1,.3,i)) if x>-.03 or x<-.14 else None
    T.put(P,block((.19,.006,.009),1.3),(.062,.081,-.287),tint=long('4d2f1e',0))
    for s in(-1,1):
        for i in range(18): T.put(P,stone((.006,.074,.0215),i+340,5,.5,.3),(s*.158,.042,-.280+i*.022),tint=long('6b3a5e',1,.3,i))
        T.put(P,block((.009,.006,.395),1.3),(s*.156,.081,-.092),tint=long('4d2f1e',2))
    # hearth in the back corner
    hx=-.060
    for r in range(5):
        for s in(-1,1): T.put(P,stone((.026,.0215,.040),r*2+s+360,5,.7,.8),(hx+s*.040,.018+r*.0205,-.272),tint=grain(STONES[(r+s)%5],90,.4,r))
    for i in range(7): a=math.radians(-66+i*22); T.put(P,stone((.0185,.024,.040),i+380,5,.6,.7),(hx+math.sin(a)*.040,.098+math.cos(a)*.022,-.270),(0,0,-math.degrees(a)*.8),tint=grain(STONES[i%5],90,.4,i))
    q,c=soft_(hx-.030,hx+.030,.004,.100,-.292,-.284,395,.2,5,.2); T.put(P,q,c,tint=flat('1c1412')); T.put(P,stone((.118,.010,.062),396,7,.6,.5),(hx,.009,-.252),tint=grain('8a7f86',80,.3))
    for i,(a,y) in enumerate(((14,.0195),(-18,.0195),(4,.0275))): T.put(P,lathe([(0,-.020),(.0045,-.020),(.0050,0),(.0045,.020),(0,.020)],0,12),(hx+(i-1)*.004,y,-.268),(0,a,90),tint=grain('5a3826',120,.5,i))
    T.put('ember',ball(.018,(1,.28,.6),18,8),(hx,.0165,-.268))
    T.put(P,stone((.136,.010,.052),397,7,.5,.4),(hx,.130,-.268),tint=long('5a3520',0)); q,c=soft_(hx-.045,hx+.045,.134,.252,-.292,-.262,398,.25,7,.4); T.put(P,q,c,tint=grain('c79a62',36,.3))
    # on the mantel: a clock, a candle, a thimble; above it the portrait of the upstairs neighbor, as they know them
    T.put(P,stone((.022,.024,.012),399,6,.8,.2),(hx-.044,.147,-.262),tint=long('7a4a2c',1)); T.put(P,lathe([(0,.002),(.0075,.002),(.008,0),(0,0)],0,20),(hx-.044,.148,-.2560),(90,0,0),tint=flat('f0e4c6')); T.put('ink',rope([(hx-.044,.148,-.2532),(hx-.044,.1535,-.2532)],.0006)); T.put('ink',rope([(hx-.044,.148,-.2532),(hx-.040,.148,-.2532)],.0006))
    T.put('wax',lathe([(0,0),(.0032,0),(.0030,.014),(0,.014)],0,12),(hx+.050,.136,-.258)); T.put(GLOW,ball(.0020,(1,1.9,1),10,8),(hx+.050,.154,-.258)); T.put('brass',lathe([(0,0),(.0080,0),(.0082,.002),(0,.002)],0,18),(hx+.050,.135,-.258))
    T.put('iron',shell([(.0060,0),(.0066,.001),(.0056,.012),(.0050,.0135),(.0050,.012),(.0058,.001)],0,18),(hx+.026,.135,-.256),tint=2.2)
    fr=[(-.033,-.026),(.033,-.026),(.033,.026),(-.033,.026)]; o=V(hx,.190,-.2590)
    for a,b in zip(fr,fr[1:]+fr[:1]): T.put('brass',rope([o+V(a[0],a[1],.001),o+V(b[0],b[1],.001)],.0032))
    T.put(P,plate(fr,.0016,.0003),o,tint=lambda p:mix(np.tile(col('5a6f78'),(len(p),1)),col('7a4c2e'),(p[:,1]<-.010)*1.))
    for s in(-1,1): T.put(P,ball(.5,(.013,.034,.004),16,10),o+V(s*.011,.006,.0018),tint=flat('6b3d22')); T.put(P,ball(.5,(.020,.012,.005),16,8),o+V(s*.014,-.012,.0022),tint=flat('7d4a2b')); T.put(P,ball(.5,(.015,.005,.005),12,6),o+V(s*.011,.022,.0020),tint=flat('6a3a96'))
    # stairs up into the wall, and under them the door of somebody even smaller
    for i in range(8):
        x=.012+i*.0185; y=.018+i*.0205; T.put(P,stone((.0225,.006,.058),i+400,5,.6,.4),(x,y,-.262),tint=long('8a5836',2,.4,i)); q,c=soft_(x-.0092,x+.0092,.004,y-.001,-.240,-.234,i+410,.3,5,.2); T.put(P,q,c,tint=long('6b3a5e',1,.3,i))
        if i%2==0: T.put(P,rope([(x,y+.002,-.236),(x,y+.048,-.236)],.0022),tint=flat('4d2f1e'))
    T.put(P,rope([(.004,.066,-.236),(.07,.140,-.236),(.150,.226,-.236)],.0036,20),tint=flat('5a3520')); T.put('brass',ball(.0052,(1,1,1),14,10),(.004,.070,-.236))
    dx=.105; dz=-.2325; ol=[(-.0125,0),(.0125,0)]+[(math.cos(t)*.0125,.030+math.sin(t)*.0125) for t in np.linspace(0,math.pi,14)]
    T.put(P,plate(ol,.003,.0008),(dx,.008,dz),tint=long('b6403c',1,.3)); T.put(P,rope([(dx-.0145,.007,dz+.001),(dx-.0145,.038,dz+.001),(dx-.0100,.0490,dz+.001),(dx,.0528,dz+.001),(dx+.0100,.0490,dz+.001),(dx+.0145,.038,dz+.001),(dx+.0145,.007,dz+.001)],.0022,30),tint=flat('4d2f1e')); T.put('brass',ball(.0015),(dx+.008,.026,dz+.004)); T.put(GLOW,lathe([(0,.0012),(.0034,.0012),(.0034,0),(0,0)],0,16),(dx,.040,dz+.0028),(90,0,0)); T.put(P,block((.024,.0016,.010),1.2),(dx,.0082,dz+.008),tint=flat('c9a55c'))
    # rug, chair and a table that was a spool of thread
    T.put(P,lathe([(0,.0018),(.060,.0018),(.0630,.0006),(.0625,0),(0,0)],0,48),(-.040,.0070,-.020),tint=flat('6a3a72'))
    for i,h in enumerate(('9a3a4c','e0c07a','3f6f78','e0c07a')):
        a,b=i*.0126+(.0 if i else 0),(i+1)*.0126-.0003; T.put(P,lathe([(a,.0021),(a+.0006,.0025),(b-.0006,.0025),(b,.0021)],0,48),(-.040,.0070,-.020),tint=grain(h,300,.35,i))
    A=V(-.120,.007,-.150); R=rot(0,48,0); st=lambda m,q,p,r=(0,0,0),tint=None:T.put(m,q,A+R@V(*p),R@rot(*r),tint=tint); vel=grain('8e3247',60,.3)
    st(P,stone((.058,.020,.050),430,7,.95,.4),(0,.024,0),tint=vel); st(P,stone((.060,.070,.018),431,8,.95,.4),(0,.052,-.022),(-9,0,0),tint=vel); [st(P,stone((.014,.034,.052),432+s,7,.95,.4),(s*.031,.034,.002),tint=vel) for s in(-1,1)]; st(P,stone((.044,.012,.040),434,7,.95,.4),(0,.038,.004),tint=grain('d59a4a',60,.3))
    for sx in(-1,1):
        for sz in(-1,1): st(P,lathe([(0,0),(.0030,0),(.0042,.012),(0,.014)],0,12),(sx*.024,.001,sz*.018),tint=flat('4d2f1e'))
    q=sheet(20,60,lambda u,v:V((u-.5)*.040,.0,(v-.5)*.070)+V(0,.0015*math.sin(u*19)+.001*math.sin(v*23),0),(0,1,0),True); q.v=np.stack([q.v[:,0],np.interp(q.v[:,2],[-.035,-.010,.010,.035],[.026,.004,.0035,-.018])+q.v[:,1],np.interp(q.v[:,2],[-.035,-.010,.010,.035],[-.0135,-.0100,.0130,.0190])],1); st(P,q,(.026*0+.031,.0495,.002),tint=lambda p:np.stack([col(('d8c39a','4a7f86','d8c39a','b6403c')[int((x+9)*140)%4]) for x in p[:,2]+p[:,1]*.6]))
    B=V(.004,.007,-.196); T.put(P,lathe([(0,0),(.021,0),(.0215,.004),(.012,.008),(.011,.012),(.011,.032),(.012,.036),(.0215,.040),(.021,.044),(0,.044)],0,32),B,tint=grain('caa06a',80,.3)); T.put('red_cap',lathe([(0,.011),(.0145,.012),(.0155,.022),(.0145,.032),(0,.033)],22,30,lambda q,g:q*np.stack([1+.012*np.sin(q[:,1]*3200),1+0*g,1+.012*np.sin(q[:,1]*3200)],1)),B)
    T.put('ivory',shell([(.0045,0),(.0062,.004),(.0068,.0095),(.0062,.0095),(.0055,.004),(.0040,.0012)],0,20),B+V(-.008,.044,.006)); T.put(P,lathe([(0,.0072),(.0058,.0072)],0,16),B+V(-.008,.044,.006),tint=flat('8a4a1e')); T.put('ivory',hoop(.0030,.0008,14),B+V(-.0155,.049,.006),(90,0,0)); T.put('ivory',lathe([(0,.0008),(.010,.0012),(.0125,.0024),(.0120,.0012),(.009,0),(0,0)],0,26),B+V(.009,.044,-.004)); T.put(P,stone((.012,.008,.010),440,6,.9,.9),B+V(.009,.0495,-.004),tint=grain('b9783c',200,.5))
    # a bed made of a matchbox, along the right wall
    M=V(.112,.007,-.080); T.put(P,stone((.070,.024,.128),450,8,.35,.2),M+V(0,.018,0),tint=lambda p:mix(np.tile(col('c9a55c'),(len(p),1)),col('3f5f8a'),(np.abs(p[:,0])>.030)*.9)); T.put(P,stone((.060,.018,.116),451,8,.95,.3),M+V(0,.034,0),tint=flat('f0e4c6'))
    q=stone((.066,.020,.086),452,12,.95,.6); q.v[:,1]+=.0012*np.sin(q.v[:,0]*210)*np.sin(q.v[:,2]*190); T.put(P,q,M+V(0,.039,.014),tint=lambda p:np.stack([col(('b6403c','e0c07a','4a7f86','8f6fb0','d59a4a')[(int((a+1)*62)*3+int((b+1)*62)*2)%5]) for a,b in p[:,[0,2]]])*(.85+.3*noise3(p*160))[:,None]); T.put(P,stone((.046,.014,.026),453,8,.98,.5),M+V(0,.047,-.042),tint=flat('f6ecd6'))
    T.put(P,plate([(-.036,0),(.036,0),(.036,.036),(.020,.046),(0,.050),(-.020,.046),(-.036,.036)],.005,.0012),M+V(0,.008,-.070),tint=long('6b3a22',1)); patch(T,'brass',crescent(1),M+V(0,.044,-.0650),(0,0,1),.0080)
    # shelf of books on the left wall, a stamp as a picture, what hangs from the beams
    for k,y in enumerate((.112,.152)):
        T.put(P,block((.020,.004,.090),1.2),(-.149,y,-.030),tint=long('5a3520',2)); z=-.070
        while z<.008:
            w=rng.uniform(.0052,.0088); h=rng.uniform(.021,.029); T.put(P,stone((.015,h,w*.96),int(rng.integers(900)),4,.35,.2),(-.149,y+.002+h/2,z+w/2),tint=lambda p,c=('8e3247','3f5f8a','c9973f','4d6b45','6a3a72')[int(rng.integers(5))],h=h:np.outer(np.where(np.abs(np.abs(p[:,1])-h*.33)<.0011,1.7,1.),col(c))); z+=w
    T.put(P,ball(.0062,(1,1.1,1),14,10),(-.147,.1205,.011),tint=flat('5f8a4a'))
    for i in range(7): a=i*51; T.put('leaf',ball(.006,(.45,.25,1.2),10,6),(-.147+math.sin(math.radians(a))*.005,.128,.011+math.cos(math.radians(a))*.005),(-35,a,0),tint=1.1)
    sx,sy=.058,.150; w,h=.020,.025; ed=[]
    for a,b in(((-w,-h),(w,-h)),((w,-h),(w,h)),((w,h),(-w,h)),((-w,h),(-w,-h))):
        n=12 if a[1]==b[1] else 15
        for i in range(n): t=(i+.0)/n; k=1-.045*(i%2); ed.append(((a[0]+(b[0]-a[0])*t)*k,(a[1]+(b[1]-a[1])*t)*k))
    T.put(P,plate(ed,.0012,.0003),(sx,sy,-.2915),(0,0,-3),tint=flat('f4ead2')); T.put(P,plate([(-.0155,-.0205),(.0155,-.0205),(.0155,.0205),(-.0155,.0205)],.0010,.0002),(sx,sy,-.2908),(0,0,-3),tint=lambda p:mix(np.tile(col('a8485a'),(len(p),1)),col('d9808a'),sm(-.02,.02,p[:,1]))); patch(T,P,[(-.35,-1),(.35,-1),(.35,.45),(.55,.45),(.0,1.15),(-.55,.45),(-.35,.45)],(sx,sy-.002,-.2898),(0,0,1),.0125,tint=flat('f4dfc0'),turn=-3)
    lz=-.080; T.put('iron',rope([(-.030,.242,lz),(-.030,.214,lz)],.0009)); T.put('brass',lathe([(0,.012),(.004,.011),(.012,.003),(.0125,0),(.010,.001),(0,.006)],0,22),(-.030,.203,lz)); T.put(GLOW,ball(.0068,(1,1.1,1),16,12),(-.030,.200,lz))
    for i,(x,z,c) in enumerate([(-.120,-.034,'e8d8b0'),(-.112,-.034,'e8d8b0'),(.030,-.034,'b6403c'),(.038,-.034,'b6403c'),(.046,-.034,'c65a2a'),(.090,-.136,'5e8c57'),(.100,-.136,'8f78b5')]):
        T.put('rope',rope([(x,.238,z),(x,.222,z)],.0006)); T.put(P,ball(.0055,(1,1.25,1),12,8),(x,.216,z),tint=flat(c)) if i<5 else [T.put('leaf' if i==5 else 'lavender',rope([(x,.224,z),(x+rng.uniform(-.008,.008),.204,z+rng.uniform(-.006,.006))],lambda t:.0010+.0016*t,5)) for _ in range(9)]
    # an umbrella in a thimble by the door, slippers on the mat
    T.put('iron',shell([(.0110,0),(.0122,.002),(.0105,.024),(.0098,.0265),(.0090,.025),(.0100,.002)],0,24,lambda q,g:q*np.stack([1+.02*np.sin(g*24)*(q[:,1]>.006),1+0*g,1+.02*np.sin(g*24)*(q[:,1]>.006)],1)),(.050,.007,.070),tint=2.3); T.put(P,rope([(.050,.012,.070),(.056,.060,.072),(.058,.082,.073)],lambda t:.0030+.0035*math.sin(t*math.pi)**.6*(t<.8),24),tint=flat('6a3a96')); T.put(P,rope([(.058,.082,.073),(.0595,.096,.0735),(.064,.099,.0745),(.067,.094,.075)],.0014,12),tint=flat('5a3520'))
    place('props/small_door','Visual/Inside','house_inside')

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
for f in(outside,inside,hang):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('house')
