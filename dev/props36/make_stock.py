# What used to be stock models, and the hearth, the horn and the chandelier.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from hero import *
def lay(p,R=None,at=(0,0,0)):
    R=np.eye(3) if R is None else R; return Piece(p.v@R.T+V(*at),p.n@R.T,p.f,p.wear,R@p.axis,p.kind)
# ---------------- tankard. Inside, lip and handle are measured by the beer and by the grip: keep them
def mug():
    T=Hero('mug')
    def stave(q,g): k=1-.014*np.exp(-((((g*14/TAU)%1)-.5)/.10)**2)+.003*np.sin(np.floor(g*14/TAU)*2.7); return np.stack([q[:,0]*k,q[:,1]+.0008*np.sin(np.floor(g*14/TAU)*4.1+1)*sm(.12,.15,q[:,1]),q[:,2]*k],1)
    T.put('wood',shell([(0,.0006),(.050,.0006),(.0610,.0010),(.0640,.0040),(.0645,.012),(.0632,.050),(.0622,.100),(.0628,.140),(.0632,.1500),(.0615,.1560),(.0565,.1580),(.0515,.1560),(.0498,.1500),(.0495,.1200),(.0492,.0700),(.0490,.0520)],64,168,stave),tint=lambda p:(1+.30*np.sin(np.floor((np.arctan2(p[:,0],p[:,2])%TAU)*14/TAU)*5.3)*.5)*(1-.30*sm(.09,.05,p[:,1])*(np.hypot(p[:,0],p[:,2])<.055)))
    T.put('wood',lathe([(0,.0500),(.0500,.0498),(.0500,.046),(0,.046)],0,40),tint=.70)
    for a,b,r in((.0040,.0275,.0655),(.0835,.1150,.0645)):
        T.put('brass',shell([(r-.004,a),(r+.0005,a+.0004),(r+.0024,a+.0028),(r+.0018,a+.006),(r+.0018,b-.006),(r+.0024,b-.0028),(r+.0005,b-.0004),(r-.004,b)],24,64))
        for i in range(10): g=i*TAU/10+.3; T.put('brass',ball(.0030,(1,1,.55),10,6),(math.sin(g)*(r+.0018),(a+b)/2,math.cos(g)*(r+.0018)),(0,math.degrees(g),0))
    P=spline([(.0560,.0365,-.0016),(.0700,.0400,-.0016),(.0860,.0500,-.0016),(.0950,.0650,-.0016),(.0985,.0880,-.0016),(.0995,.1120,-.0016),(.0975,.1310,-.0016),(.0885,.1420,-.0016),(.0720,.1450,-.0016),(.0560,.1440,-.0016)],44)
    q=tube(P,[.0090+.0012*abs(2*i/44-1)**4 for i in range(45)],False,14); q.v=(q.v-V(0,0,-.0016))*V(1,1,1.16)+V(0,0,-.0016); T.put('wood_dark',q); T.put('brass',ball(.0070,(1.1,.8,1.1),16,10),(.0945,.1435,-.0016))
    place('items/tankard','Mug','mug'); place('visions/scenes/tankard_parade','Hopping/Tankard/Mug','mug')
    for i in range(2,20): place('visions/scenes/tankard_parade','Hopping/Tankard%d/Mug'%i,'mug')
def bottle(T,at,prof,mat,cork=True,label=None,seg=40,k=1.0,cap='wood_light'):
    r1,y1=prof[-1]; T.put(mat,lathe([(r*k,y*k) for r,y in prof],56,seg),at)
    T.put(mat,hoop(r1*k+.0010,.0030*k+.0008,28),V(*at)+V(0,(y1-.006)*k,0))
    if cork: T.put(cap,lathe([(0,y1+.018),(r1*.80,y1+.0175),(r1*.92,y1+.014),(r1*.78,y1-.004),(0,y1-.004)],0,20),at,None,(k,k,k))
    if label:
        m,y,h,w,r=label; T.put(m,sheet(12,3,lambda u,v:V(math.sin((u-.5)*w/r)*r*k,(y+h*v)*k,math.cos((u-.5)*w/r)*r*k)),at); 
        for i in range(3): T.put('ink',rope([V(*at)+V(math.sin(a)*(r+.0006)*k,(y+h*(.70-.2*i))*k,math.cos(a)*(r+.0006)*k) for a in np.linspace(-.30,.30-(i==2)*.2,8)*w/r],.0007))
def bottles():
    T=Hero('small_bottles'); bottle(T,(-.080,0,.002),[(0,0),(.022,.0005),(.026,.004),(.0265,.030),(.0262,.056),(.021,.070),(.0115,.078),(.0095,.090),(.0098,.098)],'teal_glow' if False else 'sage',label=('cream',.016,.030,.034,.0270))
    bottle(T,(-.004,0,-.002),[(0,0),(.018,.0005),(.0265,.010),(.0285,.026),(.024,.042),(.0125,.056),(.0082,.070),(.0080,.112),(.0092,.122)],'plum'); T.put('rope',hoop(.0092,.0022,20),(-.004,.066,-.002))
    bottle(T,(.074,0,.004),[(0,0),(.024,.0005),(.0280,.005),(.0280,.020),(.0265,.040),(.0280,.060),(.0225,.072),(.0135,.080),(.0135,.088)],'amber',label=('cream',.020,.026,.030,.0278))
    place('props/apothecary_table','Visual/SmallBottles1','small_bottles',stay=True)
    T=Hero('wine_bottle'); bottle(T,(0,0,0),[(0,.004),(.030,.003),(.046,0),(.0540,.006),(.0555,.040),(.0550,.150),(.0535,.185),(.0440,.215),(.0270,.236),(.0185,.255),(.0165,.300),(.0168,.342)],'pine',label=('cream',.060,.085,.095,.0562)); T.put('red_cap',lathe([(0,.366),(.0155,.3655),(.0185,.360),(.0205,.335),(.0200,.312),(.0212,.300),(.0190,.300)],22,28,lambda q,g:np.stack([q[:,0],q[:,1]-.010*sm(.32,.30,q[:,1])*(1+np.sin(g*4)),q[:,2]],1)))
    T.put('amber',plate(star(.016,6,.5),.0012,.0004),(0,.152,.0555)); place('props/apothecary_table','Visual/Bottle1','wine_bottle',stay=True)
    T=Hero('potion_flask'); bottle(T,(0,0,0),[(0,.003),(.036,.002),(.055,.014),(.0630,.045),(.0620,.075),(.0500,.110),(.0300,.138),(.0170,.156),(.0150,.180),(.0155,.215),(.0190,.224)],'lilac',seg=48); T.put('brass',hoop(.0172,.0034,26),(0,.160,0)); T.put('brass',plate(crescent(.020),.0024,.0007),(.004,.062,.0625),(4,0,-25))
    for i in range(5): a=i*TAU/5+.63; T.put('brass',plate(star(.0065,4,.36),.0016,.0004),(math.sin(a)*.0580,.030,math.cos(a)*.0580),(14,math.degrees(a),0)) if False else None
    place('props/apothecary_table','Visual/Potion2','potion_flask',stay=True)
def book(T,mat,w,h,d,at,R=None,stamp=None,seed=0,trim='amber'):
    # lying flat: w along X with the spine at -X, h high, d along Z
    R=np.eye(3) if R is None else R; at=V(*at); c=.0045+h*.05
    def q(m,p,o,r=None,tint=None): T.put(m,p,at+R@V(*o),R@(rot(*r) if r is not None else np.eye(3)),tint=tint)
    q('cream',block((w-.018,h-2*c+.002,d-.022),.6),(.000,h/2,0),tint=lambda p:np.outer(1-.13*(np.sin(p[:,1]*2600+seed)>.2),(1,.97,.88)))
    for y in(c/2,h-c/2): q(mat,block((w-.006,c,d),1.2),(.006,y,0))
    s=[( -w/2+.010-.016*math.sin(a)**.8 if math.sin(a)>0 else -w/2+.010, h/2-math.cos(a)*(h/2)) for a in np.linspace(0,math.pi,16)]; rows=[np.array([(x,y,z) for x,y in s]+[(-w/2+.012,h-c*.5,z),(-w/2+.012,c*.5,z)]) for z in(-d/2,-d/2+.0015,d/2-.0015,d/2)]; rows=[rows[0].mean(0)[None]]+rows+[rows[-1].mean(0)[None]]; p=soft(*(lambda g:(g.v,g.f))(grid(rows,False,None,V(0,0,1))),40); p.axis=V(0,0,1); q(mat,p,(0,0,0))
    for z in(-.30,-.10,.10,.30): q(trim if abs(z)>.2 else mat,rope([(-w/2+.0100-.0165*math.sin(a)**.8,h/2-math.cos(a)*(h/2+.0004),z*d) for a in np.linspace(.25,math.pi-.25,12)],.0022),(0,0,0))
    if stamp: q(trim,plate(stamp,.0012,.0004),(.004,h-.0002,0),(-90,seed*40,0))
def scroll(T,L,r,at,yaw,mat='cream',tie='red_cap'):
    R=rot(0,yaw,0); at=V(*at)
    def f(u,v): a=v*TAU*3.1; k=r*(1-.50*v); return V((u-.5)*L+.006*math.sin(v*9)*(1 if u>.5 else -1)*(u in(0,1)),math.sin(a)*k,math.cos(a)*k)
    p=sheet(8,90,f,(0,1,0),True); T.put(mat,p,at,R,tint=lambda p:np.outer((1-.30*sm(.72,.45,np.hypot(p[:,1],p[:,2])/r))*(1+.08*wave(p,60)),(1,.95,.82)))
    T.put(tie,hoop(r+.0012,.0034,30,1.0),at,R@rot(0,0,90)); T.put(tie,rope([(0,r*.8,r*.72),(.012,r*.2,r*1.18),(.016,-r*.75,r*1.32)],lambda t:.0035-.001*t,10),at,R); T.put(tie,rope([(0,r*.8,r*.72),(-.012,r*.3,r*1.2),(-.022,-r*.65,r*1.25)],lambda t:.0035-.001*t,10),at,R); T.put(tie,ball(.0068,(1.2,1,.8),12,8),at+R@V(0,r*.80,r*.74),R)
def papers():
    T=Hero('book_stack')
    for i,(m,w,h,d,y,a,st) in enumerate([('leather',.262,.046,.205,.0012,4,None),('plum',.274,.060,.215,.0478,-5,None),('slate',.258,.061,.205,.1080,7,None),('red_cap',.268,.046,.218,.1695,-3,star(.036,8,.5))]): book(T,m,w,h,d,(-.003,y,.006),rot(0,a+(180 if i%2 else 0),0),st,i)
    place('props/apothecary_table','Visual/BookStack1','book_stack',stay=True)
    T=Hero('scroll_1'); scroll(T,.236,.0285,(0,.0300,.004),0); place('props/apothecary_table','Visual/Scroll1','scroll_1',stay=True)
    T=Hero('scroll_2'); scroll(T,.226,.0285,(.004,.0005,.006),0,'cream','teal_glow' if False else 'leaf'); place('room/tower_room','Decor/Scroll2','scroll_2',stay=True)
    up=lambda lean:rot(0,0,lean)@np.array([[0,1.,0],[0,0,1],[1,0,0]])  # standing: spine to +Z, thickness along X
    # book() lies with the spine at -X, thickness Y, height Z. Standing: X -> -Z, Y -> X, Z -> Y
    S=np.array([[0,1.,0],[0,0,1.],[-1.,0,0]]); S=S if np.linalg.det(S)>0 else np.array([[0,-1.,0],[0,0,1.],[-1.,0,0]])
    def row(name,L,zc,seed,scene,node,xc):
        T=Hero(name); rng=np.random.default_rng(seed); x=-L/2; cols=['plum','leather','slate','amber','leaf','red_cap','plum_dark','lilac']; last=-1; i=0
        while True:
            t=rng.uniform(.030,.062); h=rng.uniform(.225,.292); w=rng.uniform(.165,.215)
            if x+t>L/2-.030: break
            j=int(rng.integers(len(cols))); j=(j+1)%len(cols) if j==last else j; last=j; T_at=V(xc+x+(t if S[0,1]<0 else 0),h/2+.0005,zc+.105-w/2); book(T,cols[j],w,t-.0015,h,T_at,S,None,i,'amber' if j!=3 else 'plum_dark'); x+=t; i+=1
        # the last one leans
        h=.262; w=.19; a=10 if name!='books_long' else 9; R=rot(0,0,a)@S; t=.034; book(T,cols[(last+3)%8],w,t,h,(xc+x+.001+(t+math.sin(math.radians(a))*h*.5)+.002,h/2*math.cos(math.radians(a))+t*math.sin(math.radians(a))+.001,zc+.105-w/2),R,None,9,'brass') if x<L/2-.02 else None
        place(scene,node,name,stay=True)
    row('books_short',.270,-.008,3,'props/fireplace','Visual/Books',-.028); row('books_long',1.00,-.034,11,'room/tower_room','Decor/BookGroupMedium1',-.012)
    T=Hero('pouch')
    def sag(q,g):
        y=q[:,1]; t=np.clip(y/.12,0,1); k=1+.055*np.sin(g*9+2*np.sin(g*2))*sm(.35,.95,t)*1.6+.05*np.sin(g*2+.6)*(1-t); return np.stack([q[:,0]*k*1.22+.012*t,y+.010*np.sin(g*3)*sm(.1,.15,y),q[:,2]*k*.80+.004],1)
    T.put('leather',lathe([(0,.001),(.050,.001),(.078,.012),(.088,.036),(.080,.066),(.056,.090),(.030,.104),(.0225,.1105),(.0270,.119),(.040,.132),(.046,.140),(.036,.136),(.020,.122),(0,.116)],46,72,sag),tint=lambda p:1+.16*wave(p,34)-.25*sm(.09,.108,p[:,1])*(p[:,1]<.114)); T.put('rope',hoop(.0290,.0042,30),(.0108,.1100,.004),(4,0,3),(1.0,1,.80)); T.put('rope',rope([(.018,.110,.026),(.030,.095,.047),(.036,.060,.072),(.044,.040,.078)],.0028,14)); T.put('rope',rope([(.014,.110,.027),(.012,.092,.050),(.008,.066,.072)],.0028,12)); T.put('brass',ball(.0060,seg=12,rings=8),(.0445,.037,.0785)); T.put('brass',ball(.0060,seg=12,rings=8),(.0075,.062,.0735))
    for i in range(3): T.put('brass',lathe([(0,.0030),(.0125,.0030),(.0140,.0022),(.0140,.0008),(.0125,0),(0,0)],0,24),(.088+.016*(i%2),.0004+.003*(i==2),.050-.018*i),(0,0,0))
    place('props/apothecary_table','Visual/PouchLarge','pouch',stay=True)
def wax(T,at,r,h,seed,mat='wax',plate_=False):
    rng=np.random.default_rng(seed); d=rng.uniform(.25,.8,7); a=rng.uniform(0,TAU,7)
    def run(q,g):
        y=q[:,1]; k=np.zeros(len(q))
        for L,b in zip(d,a): e=np.abs((g-b+math.pi)%TAU-math.pi); lo=h*(1-L); k+=np.exp(-(e/.20)**2)*(y>lo-.0001)*(.11+.12*np.exp(-((y-lo)/(r*.45))**2))*(y<h*1.01)
        return np.stack([q[:,0]*(1+k),y,q[:,2]*(1+k)],1)
    T.put(mat,lathe([(0,0),(r*.98,0),(r*1.02,h*.04),(r,h*.25),(r*.985,h*.5),(r*.97,h*.75),(r*.97,h*.93),(r*.92,h*.985),(r*.78,h),(r*.60,h*.985),(r*.34,h*.962),(0,h*.957)],30,40,run),at,tint=lambda p:np.outer(1+.10*sm(h*.5,h,p[:,1]),(1,.99,.95)))
    T.put('ink',rope([(0,h*.95,0),(.0010,h+r*.12,0),(-.0008,h+r*.42,0)],r*.055,6),at)
def dish(T,at,k=1.0,m='brass'):
    T.put(m,shell([(0,.0),(.030,.0),(.040,.002),(.0460,.0085),(.0470,.0100),(.0455,.0105),(.0390,.0050),(.028,.0035),(0,.0035)],26,48),at,None,k)
def candles():
    T=Hero('candle_tall'); dish(T,(0,.002,0)); T.put('brass',shell([(.0190,.004),(.0235,.005),(.0240,.012),(.0225,.022),(.0245,.026),(.0205,.026)],16,32)); T.put('brass',rope([(.043,.010,0),(.060,.018,0),(.062,.034,0),(.046,.036,0),(.040,.020,0)],.0028,16)); wax(T,(0,.006,0),.0195,.236,1); place('props/fireplace','Visual/Candle2','candle_tall',stay=True)
    T=Hero('candle_short'); dish(T,(0,.002,0)); T.put('brass',shell([(.0230,.004),(.0275,.005),(.0280,.012),(.0265,.018),(.0285,.022),(.0245,.022)],16,32)); T.put('brass',rope([(.043,.010,0),(.060,.018,0),(.062,.034,0),(.046,.036,0),(.040,.020,0)],.0028,16)); wax(T,(0,.006,0),.0235,.115,5); place('props/fireplace','Visual/Candle1','candle_short',stay=True)
def chandelier():
    T=Hero('chandelier',group='chan'); r=.512; Y=-1.115
    def link(c,R,k=1.0,m='iron'):
        P=[(math.cos(a)*.017,math.sin(a)*.017+(.030 if math.sin(a)>0 else -.030),0) for a in np.arange(20)/20*TAU]; T.put(m,rope(P,.0062,0,True),c,R,k)
    for i in range(9): link((0,-.030-.070*i+.0,0),rot(0,90*(i%2),0),1.05)
    T.put('iron',lathe([(0,0),(.012,-.002),(.034,-.014),(.050,-.028),(.046,-.044),(.024,-.058),(.014,-.078),(.020,-.092),(.012,-.108),(0,-.114)],36,32),(0,-.585,0)); T.put('brass',hoop(.0505,.0050,36),(0,-.6165,0))
    for k in range(4):
        d=rot(0,90*k,0); a=V(.050,-.625,0); b=V(r,Y+.030,0); n=8; u=(b-a)/n; ang=math.degrees(math.atan2(u[1],u[0]))
        for i in range(n): link(d@(a+u*(i+.5)),d@rot(0,0,ang-90)@rot(0,90*(i%2),0),.96)
        T.put('iron',hoop(.018,.0062,20),d@(b+V(0,-.006,0)),d@rot(90,0,0))
    # a wheel of bent wood, with iron bands and eight brass arms
    T.put('wood',shell([(r-.024,Y-.030),(r+.018,Y-.030),(r+.026,Y-.022),(r+.027,Y+.014),(r+.020,Y+.022),(r-.020,Y+.022),(r-.027,Y+.014),(r-.027,Y-.022),(r-.024,Y-.030)],0,120) if False else tube([(math.sin(a)*r,Y-.004,math.cos(a)*r) for a in np.arange(120)/120*TAU],[.031]*120,True,14)); 
    q=T.parts['wood'][-1]; q.axis=V(1,0,0)
    ys=[-.910,-.910,-.945,-.971,-.910,-.910,-.945,-.971]  # under the flames, counted from +X toward +Z
    order={0:-.910,45:-.971,90:-.945,135:-.910,180:-.910,225:-.971,270:-.945,315:-.910}
    for deg,top in order.items():
        a=math.radians(deg); d=V(math.cos(a),0,math.sin(a)); R=rot(0,-deg,0); T.put('iron',tube([d*r+R@V(0,math.sin(b)*.0335,0)+d*math.cos(b)*.0335+V(0,Y-.004,0) for b in np.arange(24)/24*TAU],[.0060]*24,True,8)); 
        p=lambda x,y:d*x+V(0,y,0); T.put('brass',rope([p(r+.028,Y-.010),p(r+.060,Y-.040),p(r+.082,Y-.018),p(r+.070,Y+.012)],lambda t:.0085-.0015*t,16)); c=p(.580,Y+.012)
        T.put('brass',lathe([(0,-.012),(.012,-.008),(.030,.004),(.040,.018),(.041,.024),(.034,.022),(.022,.012),(0,.010)],24,32),c); T.put('brass',ball(.0105,seg=12,rings=8),p(r+.062,Y-.052)); h=top-(c[1]+.012)-.008; wax(T,c+V(0,.012,0),.0165,h,deg+1)
        # moons and stars between the arms
        b=a+math.pi/8; e=V(math.cos(b),0,math.sin(b)); T.put('brass',plate(star(.022,8,.45) if deg%90 else crescent(.022),.004,.001),e*(r+.0295)+V(0,Y-.004,0),(0,90-math.degrees(b),0)) 
    # spokes and what hangs in the middle
    for k in range(2): T.put('wood_dark',rope([rot(0,45+90*k,0)@V(x,Y-.004-.0,0) for x in(-r,0,r)],.016,10))
    T.put('brass',lathe([(0,.030),(.018,.026),(.034,.008),(.034,-.012),(.018,-.030),(.010,-.052),(.022,-.074),(.022,-.092),(.008,-.112),(0,-.138)],44,32),(0,Y-.004,0))
    place('room/tower_room','Decor/Chandelier','chandelier',stay=True)
# ---------------- the hearth
def hearth():
    T=Hero('hearth',group='hearth'); rng=np.random.default_rng(5); mats=['stone','stone_dark','stone','stone_light']; sd=0
    ys=[(0,.335),(.345,.683),(.693,1.030),(1.040,1.375)]
    for sx in(-1,1):
        for k,(a,b) in enumerate(ys):
            W=.53 if k%2 else .49; D=.92 if k%2 else .87; x0=sx*1.0-W/2; cut=[.62,.40,.55,.45][k]*(1 if sx>0 else .9); parts=[(0,cut),(cut,1)] if k!=2 else [(0,1)]
            for i,(u,w) in enumerate(parts): sd+=1; T.put(mats[(k+i+(sx>0))%4 if k<4 else 0],stone(((w-u)*W-.008,b-a-.006,D),sd,9,.34),(x0+(u+w)/2*W,(a+b)/2,-.45+(.005 if k%2 else 0)),tint=rng.uniform(.85,1.15))
        T.put('soot',block((.36,1.36,.74),.2),(sx*1.0,.69,-.455))      # well inside the stones, whose faces are uneven
    # the inside: bricks black with soot
    for r in range(6):
        for c in range(-1,6):
            # from cheek to cheek and not into them
            w=.27; x=-.765+c*w+(w/2 if r%2 else 0); L=min(x+w,.765)-max(x,-.765); x=max(x,-.765)
            if L>.06: sd+=1; T.put('soot',stone((L-.012,.215,.10),sd,4,.45),(x+L/2,.19+r*.222,-.845),tint=1.5+.6*rng.uniform(-1,1))
    T.put('ink',block((1.6,1.4,.06),.2),(0,.70,-.90))
    # hearthstones underfoot, level on top
    for i,(x,w) in enumerate([(-.80,.80),(0,.78),(.80,.80)]): sd+=1; q=stone((w-.012,.070,.52),sd,9,.55,.45); q.v[:,1]=np.minimum(q.v[:,1],.0335); T.put('stone_light',q,(x,.0262,.24),tint=[.95,1.06,.98][i])
    T.put('stone_dark',block((1.5,.08,.75),.8),(0,.04,-.45))
    # a mantel from one old beam, on two carved stones
    def beam(q): return q
    q=rounded(V(0,0,0),[V(1,0,0),V(0,1,0),V(0,0,1)],[2.70,.165,1.02],1.4); T.put('wood_dark',q,(0,1.4975,-.42),tint=lambda p:1+.12*wave(p,3)); T.put('wood',block((2.56,.040,.975),1.3),(0,1.400,-.425)); 
    for i in range(9): x=-1.12+.28*i; T.put('wood_light',plate(star(.030,8,.45) if i%2==0 else crescent(.027),.006,.0014),(x,1.492,.0895))
    for s in(-1,1): T.put('stone_light',lathe([(0,.0),(.050,.004),(.078,.05),(.070,.11),(.090,.16),(0,.16)],0,8) if False else stone((.30,.150,.16),70+s,9,.6),(s*1.0,1.315,.035))
    # chimney breast: plaster between hewn corner stones, a cornice, and the narrower flue
    T.put('stone',block((2.04,1.22,.70),.6),(0,2.18,-.505),tint=lambda p:1+.10*wave(p,2.6))
    for s in(-1,1):
        for k in range(5): sd+=1; h=.232; w=.30 if k%2 else .20; T.put(mats[(k*2+(s>0))%4],stone((w,h-.008,.30),sd,8,.36),(s*(1.055-w/2),1.70+k*.238,-.265),tint=rng.uniform(.88,1.12))
    x=-1.10
    for w in(.42,.52,.36,.50,.40): sd+=1; T.put('stone_light',stone((w-.008,.125,.84),sd,8,.42,.7),(x+w/2,2.835,-.49)); x+=w
    T.put('stone_dark',block((1.66,1.62,.60),.8),(0,3.66,-.54),tint=lambda p:1+.12*wave(p,2.2))
    for s in(-1,1):
        for k in range(6): sd+=1; w=.27 if k%2 else .18; T.put(mats[(k+(s>0))%4],stone((w,.232,.25),sd,7,.36),(s*(.865-w/2),3.02+k*.24,-.345),tint=rng.uniform(.85,1.1))
    # firewood on iron dogs
    def log(c,L,r,yaw,pitch,seed):
        R=rot(0,yaw,0)@rot(0,0,pitch)@rot(0,0,90); knots=np.random.default_rng(seed)
        def bark(q,g): n=wave(np.stack([q[:,0]*30,q[:,1]*6,q[:,2]*30],1),1,seed); k=1+.05*n+.045*np.sin(g*11+3*np.sin(q[:,1]*9+seed)); return np.stack([q[:,0]*k+.012*np.sin(q[:,1]*5+seed),q[:,1],q[:,2]*k],1)
        T.put('wood_dark',lathe([(r*.86,-L/2),(r,-L/2+.012)]+[(r*(1+.04*math.sin(i*1.7+seed)),-L/2+.012+(L-.024)*i/18) for i in range(1,18)]+[(r,L/2-.012),(r*.86,L/2)],0,44,bark),c,R,tint=lambda p:np.outer(1-.25*np.exp(-(p[:,1]/(L*.22))**2)+.25*wave(p,40),(1.05,1,.95)))
        for s in(-1,1): T.put('wood_light',lathe([(0,.0035),(r*.18,.0040),(r*.22,.0028),(r*.42,.0040),(r*.46,.0028),(r*.64,.0040),(r*.68,.0028),(r*.84,.0036),(r*.88,0)],0,36),V(*c)+R@V(.012*math.sin(s*L/2*5+seed),s*L/2,0),R@(np.eye(3) if s>0 else rot(180,0,0)),tint=lambda p:np.outer(1-.35*(np.sin(np.hypot(p[:,0],p[:,2])/r*22)>.3),(1,.95,.85)))
        T.put('wood_dark',lathe([(0,.03),(.016,.028),(.020,.0),(.022,-.02)],0,14),V(*c)+R@V(r*.85,L*.18,r*.3),R@rot(60,0,-70)) 
    log((-.119,.165,-.330),.84,.078,8,0,1); log((.14,.165,-.510),.82,.078,-13,0,2); log((.004,.305,-.431),.76,.078,28,3,3)
    for s in(-1,1): x=s*.36; T.put('iron',rope([(x,.098,-.70),(x,.105,-.40),(x,.100,-.150),(x,.150,-.120)],.013,14)); T.put('iron',rope([(x-.07,.082,-.115),(x-.03,.115,-.118),(x,.135,-.120),(x+.03,.115,-.118),(x+.07,.082,-.115)],.012,16)); T.put('iron',rope([(x,.12,-.12),(x,.33,-.118)],.012)); T.put('brass',lathe([(0,0),(.016,.004),(.012,.016),(.028,.036),(.030,.052),(.018,.072),(.007,.086),(0,.092)],28,24),(x,.325,-.118)); T.put('iron',hoop(.0135,.005,18),(x,.225,-.119))
    place('props/fireplace','Visual/Part','hearth',['Visual/Part%d'%i for i in range(2,18)])
# ---------------- the horn of the record player, open like a flower
def horn():
    T=Hero('horn',group='horn'); P=spline([(-.04,.935,-.130),(-.04,1.02,-.135),(-.04,1.14,-.150),(-.04,1.26,-.165),(-.04,1.36,-.145),(-.04,1.43,-.085),(-.04,1.470,-.005),(-.04,1.493,.090),(-.04,1.507,.180),(-.04,1.513,.225)],54); n=len(P); seg=96; g=np.arange(seg)/seg*TAU; X=V(1,0,0)
    def rad(t): return .0135+.012*sm(.0,.45,t)+.050*max(0,(t-.42)/.58)**1.6+.150*max(0,(t-.62)/.38)**3.2
    def rows(off):
        R=[]
        for i in range(n):
            t=i/(n-1); d=unit(P[min(i+1,n-1)]-P[max(i-1,0)]); U=np.cross(d,X); U=U/np.linalg.norm(U); w=sm(.55,1,t); pet=np.abs(np.cos(g*4)); r=rad(t)*(1+w*(.10*pet-.03))+off; back=w**2*(.030*(1-pet)); R.append(P[i]+np.outer(np.cos(g)*r,U)+np.outer(np.sin(g)*r,X)-np.outer(back*1.0,d)*-1*-1)
        return R
    def orient(p,out):
        i=np.repeat(np.arange(n),seg); s=np.einsum('ij,ij->',p.n[:len(i)],p.v[:len(i)]-P[i]); 
        if (s>0)!=out: p.n=-p.n; p.f=p.f[:,::-1]
        return p
    A=rows(0); T.put('brass',orient(grid(A,False,None,V(0,1,0)),True),tint=lambda p:1+.06*wave(p,24)); T.put('plum',orient(grid(rows(-.0022),False,None,V(0,0,1)),False),tint=lambda p:np.outer(.35+1.0*sm(.02,.21,p[:,2])+.12*np.cos(8*np.arctan2(p[:,0]+.04,p[:,1]-1.51))*sm(.10,.2,p[:,2]),(1.05,1,1.05)))
    T.put('brass',rope([V(*q) for q in (A[-1]-V(0,0,.0010))],.0042,0,True))
    T.put('brass',lathe([(0,.0),(.034,.0),(.036,.008),(.026,.014),(.019,.030),(.022,.040),(.0165,.052)],22,30),(-.04,.798 if False else .905,-.130)); T.put('brass',hoop(.0205,.0045,26),P[int(n*.30)]); T.put('brass',hoop(.0240,.0045,26),P[int(n*.46)],(45,0,0))
    place('props/record_player','Visual/Horn/HornBell','horn',['Visual/Horn/HornNeck','Visual/Horn/HornMouth'],at=(.04,-.94,.12))
# ---------------- the glowing keepsake on the trinket shelf: a broken geode
def geode():
    T=Hero('geode'); q=stone((.098,.086,.088),41,14,.95,1.1); v=q.v; inside=v[:,2]>.016; k=np.where(inside,np.clip((v[:,2]-.016)/.028,0,1),0); r=np.hypot(v[:,0],v[:,1]); v[:,2]=np.where(inside,.016-(.030*(1-sm(.0,.042,r))),v[:,2]); q.n=normals(v,q.f[:,::-1]); T.put('stone_dark',q,(.24,.070,.145),(-14,-18,0)); rng=np.random.default_rng(3)
    for i in range(15):
        a=i*2.4; r=.027*math.sqrt(i/15); h=rng.uniform(.016,.030)*(1.25-r*18); w=rng.uniform(.0045,.0070); p=lathe([(w*.9,0),(w,.2*h),(w*.92,.62*h),(w*.35,.95*h),(0,h)],0,6); o=rot(-14,-18,0); T.put('teal_glow' if i%3 else 'lilac',p,V(.24,.070,.145)+o@V(math.sin(a)*r,math.cos(a)*r,-.012+r*.35),o@rot(90,0,0)@rot(math.cos(a)*-22*r/.027,0,math.sin(a)*22*r/.027),tint=rng.uniform(.7,1.2))
    place('props/trinket_shelf','Visual/Crystal','geode')
for f in(geode,mug,bottles,papers,candles,chandelier,hearth,horn): f()
finish('stock')
