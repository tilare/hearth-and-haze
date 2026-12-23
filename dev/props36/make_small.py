# Boots and socks, the floor cushions at the chessboard, and the notes that music is made of.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
exec(open(os.path.join(D,'dye.py'),encoding='utf8').read())
def lum(c,base): return c/np.maximum(base,.01)
rng=np.random.default_rng(43)
def moved(p,pos=(0,0,0),R=None):
    R=np.eye(3) if R is None else (R if isinstance(R,np.ndarray) else rot(*R)); return Piece(p.v@R.T+V(*pos),p.n@R.T,p.f,p.wear,R@np.asarray(p.axis,float) if np.ndim(p.axis)==1 else p.axis,p.kind)
# ---------------- boots: toes to +Z, soles on the ground
aim=lambda d:(math.degrees(math.acos(d[1])),math.degrees(math.atan2(d[0],d[2])),0)
barn=lambda k:lathe([(k,0),(k*.92,k*.45),(k*.55,k*.80),(k*.35,k*.78),(k*.28,k*.5),(0,k*.45)],0,12)
def boot(T,at,yaw,col,cuff,seed=0,old=False,side=1):
    R=rot(0,yaw,0); at=V(*at); put=lambda m,p,pos=(0,0,0),r=(0,0,0),k=1.,tint=None:T.put(m,p,at+R@V(*pos),R@rot(*r),k,tint)
    slump=.022 if old else .006; top=.285
    leg=[(0,.075,-.022),(.002,.12,-.020),(-.004*side,.17,-.022),(slump*side,.225,-.020-slump*.3),(slump*1.8*side,.31,-.016-slump*.6)]
    out=join(.022,chain(leg,[.047,.046,.051,.056,.061],14),ell((0,.052,-.020),(.045,.045,.054)),cap((0,.062,.010),(.004*side,.050,.085),.043,.040),ell((.005*side,.050,.118),(.049,.037+.004*old,.058)))
    crease=lambda p:.0032*np.sin(p[:,1]*150+np.sin(p[:,0]*60+seed)*1.3+p[:,2]*40)*np.exp(-((p[:,1]-.105)/.030)**2)*sm(.03,.00,np.abs(p[:,2]+.015)-.02)+.0018*(noise3(p*70,seed)-.5)+.0016*np.sin(p[:,1]*70+p[:,0]*50+seed)*sm(.12,.2,p[:,1])
    inn=chain(leg,[.038,.037,.043,.0485,.0535],14); f=cut(.004,push(out,crease),inn); f=cut(.006,f,lambda p:top+.10*p[:,2]-p[:,1]); f=cut(.004,f,lambda p:p[:,1]-.012)
    s=skin(f,(-.09,.0,-.11),(.10,.33,.20),.0031)
    def worn(p):
        c=lin(col)[None]*(.84+.30*noise3(p*26,seed)[:,None]); c=mix(c,lin(col)*1.55,sm(.10,.17,p[:,2])*sm(.05,.09,p[:,1])*.55); c=mix(c,lin(col)*.45,sm(.030,.012,p[:,1])*.7); c=mix(c,lin('1c1210'),sm(.0,-.004,inn(p))*.75)
        if old: c=mix(c,lin('56603c'),sm(.56,.70,noise3(p*22,seed+4))*.75)
        return c
    put('leather',s,tint=lambda p:lum(worn(p),alb('leather')))
    # sole and heel, stitched on; a welt runs around
    def outline(grow): return [(x*(1+grow),z+grow*.12*(1 if z>.04 else -1)) for x,z in spline([(0,-.070),(.030,-.062),(.041,-.030),(.034,.010),(.037,.050),(.052,.100),(.044,.150),(.010,.176),(-.022,.168),(-.044,.130),(-.045,.085),(-.034,.045),(-.032,.010),(-.040,-.030),(-.030,-.062),(0,-.070)],44)[:-1]]
    ol=[(x*side,-z) for x,z in outline(.04)]; put('leather',moved(plate(ol if side<0 else ol,.012,.004),(0,.010,0),(-90,0,0)),tint=lum(lin('3a241a'),alb('leather')))
    he=[(x*side,-z) for x,z in outline(.02) if z<.004]; put('wood_dark',moved(plate(he,.014,.003),(0,-.0005,0),(-90,0,0)),tint=.75)
    w=np.array([(x*side*1.0,.0225,z) for x,z in outline(.015)]); put('rope',rope(np.concatenate([w,w[:1]]),.0021,120),tint=lambda p:(.32 if old else 1.0)*(1+.35*np.sin(np.arange(len(p))//8*2.4)))
    # a cuff turned over, a strap to pull at, a strap with a buckle
    c=V(leg[-1][0]*.92,top-.012,leg[-1][2]+.002); g=lambda q,a:q*np.stack([1+.03*np.sin(a*3+seed),1+0*a,1+.03*np.sin(a*2+seed)],1)+np.stack([0*a,.006*np.sin(a*2+seed)+.09*q[:,2]*.9,0*a],1)
    put('leather',shell([(.0535,.012),(.0575,.020),(.064,.016),(.0690,-.004),(.0715,-.030),(.0690,-.036),(.0660,-.030),(.0620,-.006),(.0545,.004),(.0535,.012)],40,44,g,inward=True),c,tint=lambda p:lum(lin(cuff)[None]*(.85+.35*noise3(p*40,seed)[:,None]),alb('leather')))
    if not old: put('leather',rope([(c[0]-.010,top-.030,c[2]-.071),(c[0]-.010,top+.022,c[2]-.074),(c[0]+.000,top+.040,c[2]-.066),(c[0]+.010,top+.022,c[2]-.074),(c[0]+.010,top-.030,c[2]-.071)],.0052,24),tint=lum(lin(cuff),alb('leather')))
    ring=[(.049*math.sin(a),.092+.026*math.cos(a)*.9,-.012+.050*math.cos(a)) for a in np.linspace(.0,TAU,34)]
    put('leather',rope(ring,.0056),tint=lum(lin(cuff)*.8,alb('leather'))); 
    if not(old and side<0): put('brass',moved(hoop(.0125,.0026,20,1.0,8),(.0525*side,.090,-.010),(0,0,90)),tint=.8 if old else 1.1); put('brass',rope([(.0545*side,.079,-.010),(.0565*side,.101,-.010)],.0018,4))
    if old: # it has been down there for a while
        def lie(a,y,off):                                                  # where weed lies on the boot: at angle a, height y
            d=V(math.sin(a),0,math.cos(a)); q=V(c[0],y,c[2]) if y>.235 else V(np.interp(y,[l[1] for l in leg],[l[0] for l in leg]),y,-.020)
            if y>.235: r=np.interp(y,[.235,.26,.283,.300,.310],[.0720,.0740,.0720,.0640,.0500]); return tuple(q+d*(r+off)+V(0,.09*d[2]*r*.9,0))
            r=.14
            while f(np.array([q+d*r]))[0]>off and r>.0: r-=.001
            return tuple(q+d*r)
        for a,b,m,k,h in((-1.0,-.55,'sage',.0062,.11),(.75,1.15,'leaf',.0056,.135),(2.4,2.1,'sage',.0050,.16)):
            q=[lie(a,.300,.000)]+[lie(a+(b-a)*t+.10*math.sin(t*9+a),.292-(.292-h)*t,.003) for t in np.linspace(0,1,11)]; put(m,rope(q,lambda t,k=k:k*(1-.6*t),40),tint=lambda p:.62+.5*noise3(p*60,seed))
        for x,y,z,k in((.6,.2,.8,.011),(.35,.75,.5,.008),(-.7,.5,.45,.009)):    # barnacles, on the toe and on the leg
            d=V(x,y,z)/np.linalg.norm((x,y,z)); o=V(0,.050,.112); r=.12
            while f(np.array([o+d*r]))[0]>-.0008: r-=.0008
            put('bone',barn(k),o+d*r,aim(d))
        d=V(-1,0,.35)/np.linalg.norm((1,.35)); put('bone',barn(.008),V(*lie(math.atan2(d[0],d[2]),.165,-.0008)),aim(d))
def boots():
    P=Hero('boots'); boot(P,(-1.36,0,-4.98),20,'6b3a24','a9764a',1,side=1); boot(P,(-1.56,0,-4.925),42,'6b3a24','a9764a',2,side=-1); place('room/furnishings','Boots','boots')
    B=Hero('third_boot'); boot(B,(0,-.315,0),0,'6b3a24','a9764a',3); place('fishing/models/third_boot','Model','third_boot')
    L=Hero('left_boot'); boot(L,(0,-.315,0),0,'3d4657','6a6c62',5,True,-1); place('fishing/models/left_boot','Model','left_boot')
# ---------------- socks: hang from the line at 0, toes to +Z
def sock(name,main,trim,s,pattern,seed,scene,node):
    T=Hero(name); k=s
    f=join(.020*k,chain([(0,-.020*k,-.002*k),(0,-.10*k,.0),(.003*k,-.19*k,-.002*k)],[.043*k,.040*k,.041*k],10),ell((.002*k,-.226*k,.002*k),(.046*k,.046*k,.046*k)),chain([(.002*k,-.232*k,.02*k),(.004*k,-.244*k,.075*k),(.000,-.262*k,.122*k)],[.042*k,.038*k,.036*k],8))
    flat=lambda g:(lambda p:g(p*V(1.75,1,1))/1.45)           # an empty sock is flat
    wob=lambda p:.0022*k*np.sin(p[:,1]/k*55+p[:,2]/k*30+seed)+.0045*k*np.sin(p[:,1]/k*21+seed)*np.sign(p[:,0])*sm(.0,.01*k,np.abs(p[:,0]))
    knit=lambda p:.0011*k*np.sin(p[:,2]/k*330)*(.35+.65*np.abs(np.sin(p[:,1]/k*170)))+.0022*k*np.abs(np.sin(p[:,2]/k*150))*sm(-.066*k,-.060*k,p[:,1])
    inn=flat(chain([(0,.03*k,-.002*k),(0,-.10*k,.0)],[.0355*k,.030*k],4)); g=push(flat(f),lambda p:wob(p)+knit(p)); g=cut(.003*k,cut(.002*k,g,inn),lambda p:-.016*k-p[:,1]-0*p[:,0])
    p=skin(g,(-.045*k,-.32*k,-.065*k),(.045*k,.01*k,.18*k),.0029*k)
    def color(v):
        x,y,z=(v/k).T; c=np.tile(lin(main),(len(v),1)); t=lin(trim)
        if pattern=='bands': 
            for b in(-.095,-.125,-.155): c=mix(c,t,sm(.0085,.0065,np.abs(y-b)))
        if pattern=='zigzag': q=np.abs(((z*28)%1)-.5)*.034; c=mix(c,t,sm(.0068,.0050,np.abs(((y+q+.02)%.052)-.026))*sm(-.21,-.20,y))
        if pattern=='dots': u=(y*26)%1-.5; w=((z*26+.5*(np.floor(y*26)%2))%1)-.5; c=mix(c,t,sm(.27,.20,np.hypot(u,w))*sm(-.068,-.072,y))
        foot=z-(-.245-y)*-.3; c=mix(c,t,np.maximum(sm(.108,.114,z),sm(.052,.046,np.hypot(z+.040,y+.262)))); c=mix(c,t,sm(-.066,-.060,y))
        return c*(.86+.24*noise3(v*90/k,seed))[:,None]*(1-.16*(np.sin(z*330)<-.3))[:,None]
    T.put('blanket',p,tint=lambda v:lum(color(v),alb('blanket')))
    # a clothespin, which has the line between its legs
    for a in(-1,1): T.put('wood_light',stone((.0075,.056,.012),7+a,4,.4,.4),(a*.0056,.006,0),(0,0,a*-4))
    T.put('iron',hoop(.0052,.0014,14,1.0,6),(0,.012,.0),(90,0,0)); place(scene,node,name,stay=True)
def socks():
    b='room/balcony'; sock('sock_red','8f3230','e6d6b4',1.12,'bands',1,b,'Sock1/Model'); sock('sock_green','4c6e42','d79a3c',1.12,'zigzag',2,b,'Sock2/Model'); sock('sock_small','9a80b4','5a3568',.68,'dots',3,b,'Sock3/Model'); sock('sock_spare','9a80b4','5a3568',.68,'dots',3,'fishing/models/spare_sock','Model')
# ---------------- floor cushions, tufted, with a cord around
def cushion(name,node,r,h,mat,trim,seed):
    T=Hero(name); n=12
    def tuft(q,g):
        rr=np.hypot(q[:,0],q[:,2])/r; up=q[:,1]>h*.5; fold=np.abs(np.cos(g*n/2+seed))**.7; k=1+.018*np.sin(g*3+seed)+.012*np.sin(g*5); y=q[:,1]*(1+.05*np.sin(g*2+seed)); y=np.where(up,y-.020*(1-fold)*np.exp(-((rr-.42)/.34)**2)-.006*(1-fold)*sm(.6,.9,rr),y); return np.stack([q[:,0]*k,y,q[:,2]*k],1)
    prof=[(0,.012),(r*.55,.006),(r*.86,.016),(r*.985,h*.36),(r*1.0,h*.50),(r*.965,h*.68),(r*.82,h*.90),(r*.58,h*1.0),(r*.32,h*.96),(r*.13,h*.84),(r*.05,h*.74),(0,h*.72)]
    T.put(mat,lathe(prof,44,96,tuft),tint=lambda p:(.80+.30*noise3(p*18,seed))*(1-.30*sm(.07,.02,np.hypot(p[:,0],p[:,2])))*(1+.07*np.sin(np.arctan2(p[:,0],p[:,2])*48)))
    a=np.linspace(0,TAU,97); c=np.array([((r*1.004)*(1+.018*math.sin(g*3+seed)+.012*math.sin(g*5))*math.sin(g),h*.50*(1+.05*math.sin(g*2+seed)),(r*1.004)*(1+.018*math.sin(g*3+seed)+.012*math.sin(g*5))*math.cos(g)) for g in a]); T.put(trim,rope(c,lambda t:.0085+.0016*math.sin(t*TAU*48)))
    T.put(trim,lathe([(0,.012),(.017,.010),(.022,.003),(.018,-.004),(0,-.004)],16,24),(0,h*.745,0))
    for i in range(4):
        g=math.radians(45+90*i+seed*7); d=V(math.sin(g),0,math.cos(g)); q=d*(r*1.02); T.put(trim,ball(.013,(1,1,1),12,8),q+V(0,h*.44,0)); 
        for j in range(5): e=d*(.030+.012*math.sin(j*2.1))+V(-d[2],0,d[0])*(j-2)*.012; T.put(trim,rope([q+V(0,h*.42,0),q+e*.6+V(0,h*.20,0),q+e+V(0,.006,0)],lambda t:.0045-.0012*t,7),tint=.9+.05*j)
    place('props/chessboard','Visual/'+node,name,stay=True)
def cushions(): cushion('cushion_lilac','CushionA',.285,.135,'lilac','amber',1); cushion('cushion_amber','CushionB',.275,.130,'amber','plum',4)
# ---------------- notes: about .16 high, the middle at 0. trips/music_notes.gd colors them
def notes():
    head=lambda x,y:ell((x,y,0),(.036,.026,.021),(0,0,24)); W=dict(tint=1.0)
    def make(name,f,lo,hi): T=Hero(name,seen=False); T.put('cream',skin(f,lo,hi,.0042),tint=lambda p:1+.0*p[:,0])
    stem=lambda x,y0,y1,r=.0062:cap((x,y0,0),(x,y1,0),r)
    make('note_quarter',join(.006,head(-.012,-.062),stem(.018,-.055,.085)),(-.07,-.11,-.04),(.05,.11,.04))
    flag=lambda x,y:chain([(x,y,0),(x+.012,y-.026,0),(x+.040,y-.050,0),(x+.036,y-.092,0)],[.0115,.0110,.0080,.0042],14)
    make('note_eighth',join(.006,head(-.022,-.062),stem(.008,-.055,.088),flag(.008,.082)),(-.08,-.11,-.04),(.08,.12,.04))
    make('note_pair',join(.006,head(-.062,-.068),head(.040,-.052),stem(-.032,-.06,.072),stem(.070,-.044,.088),chain([(-.032,.070,0),(.070,.086,0)],.0125,2)),(-.12,-.12,-.04),(.10,.12,.04))
    make('note_clef',join(.004,chain([(.004,-.010,0),(-.012,-.020,0),(-.016,-.044,0),(.006,-.058,0),(.032,-.040,0),(.030,-.008,0),(.002,.006,0),(-.030,-.014,0),(-.034,-.050,0),(-.004,-.078,0)],.0070,48),chain([(-.030,-.014,0),(-.012,.030,0),(.018,.066,0),(.018,.100,0),(.004,.104,0),(-.008,.070,0),(.004,.0,0),(.014,-.080,0),(.010,-.112,0),(-.008,-.116,0)],.0070,48),ell((-.012,-.108,0),(.012,.011,.010))),(-.06,-.15,-.03),(.06,.13,.03))
for f in(boots,socks,cushions,notes): 
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('small')
