# The high shelf, as seen from the train: books with bands, gilding and titles, some of them lived in, and the
# things between them. Six pieces of 1.40, each in its own space: top of the board 0, along the wall +X, into the
# room +Z. The rails begin at z .20, so nothing here comes further than .14. Titles go to out/shelf_labels.json,
# from where dev/shelf53.py takes them. The books on the mantel are here too.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
from sdf import *
exec(open(os.path.join(HERE,'dye.py')).read())
GLOW='res://room/shelf_window.tres'; GLASS='res://props/curiosities/clear_glass.tres'
def borrow(f,*names):
    s=open(os.path.join(HERE,f),encoding='utf8').read(); o=''
    for n in names: a=s.index('\ndef '+n+'('); m=re.search(r'\n(?=[^\s#])',s[a+1:]); o+=s[a:a+1+m.start()]+'\n'
    return o
exec(borrow('make_stock.py','lay','scroll','wax')); exec(borrow('make_train.py','mouse'))
LABELS=[]; FOLK=[]; SEG=0; P='cream'
def col(h,k=1.0,m=P): return dye(m,h)*k
def flat(h,k=1.0): c=col(h,k); return lambda p:np.tile(c,(len(p),1))
def grain(h,s=60,k=.30,seed=0): c=col(h); return lambda p:np.outer(1-k/2+k*noise3(p*s,seed),c)
def long(h,k=.34,seed=0,ax=0): c=col(h); s=[70,70,70]; s[ax]=7; return lambda p:np.outer(1-k/2+k*noise3(p*V(*s),seed),c)
class At:
    # puts shapes into a Hero through a transform
    def __init__(s,T,p,R=None,k=1.0): s.T,s.p,s.R,s.k=T,V(*p),np.eye(3) if R is None else R,k
    def put(s,m,q,pos=(0,0,0),r=None,tint=None,k=1.0,T=None):
        R=np.eye(3) if r is None else (r if isinstance(r,np.ndarray) else rot(*r)); (T or s.T).put(m,q,s.p+s.R@(V(*pos)*s.k),s.R@R,k*s.k,tint)
    def to(s,pos): return s.p+s.R@(V(*pos)*s.k)
def label(A,text,pos,size,down=True,color='e8c46a',wide=None):
    R=A.R@(rot(0,0,-90) if down else np.eye(3)); LABELS.append(dict(seg=SEG,text=text,pos=list(A.to(pos)),R=R.tolist(),size=float(size*A.k),color=color,wide=float((wide or 9)*A.k)))
GILT='brass'
def folk(mesh,pos,yaw,size=.105,mood='sits'): FOLK.append(dict(seg=SEG,mesh='folk_'+mesh,pos=[float(q) for q in pos],yaw=yaw,size=size,mood=mood))
def book(T,x,w,h,d,c,title=None,style=0,lean=0,zf=.105,y=0,R=None,at=None,pages='f0e4c6',two=None):
    # stands with its spine to +Z; lean: degrees to the left, resting on its lower left corner
    if R is None: R=rot(0,0,lean); p=V(x,y,zf); p[1]+=w/2*math.sin(math.radians(abs(lean)))
    else: p=V(*at)
    A=At(T,p,R); b=min(.40*w,.0125); s=int(abs(x)*977+h*3331)%97; th=min(.0042,w*.14); hue=grain(c,55,.34,s); two=two or c
    for q in(-1,1): A.put(P,block((th,h,d),1.1),(q*(w/2-th/2),h/2,-d/2),tint=hue)
    A.put(P,block((w-2*th+.0006,h-.0085,d-.0045),.5),(0,h/2,-d/2+.0005),tint=lambda p:np.outer(.80+.20*(np.sin(p[:,0]*2300+s)>-.3)+.06*noise3(p*90,s),col(pages)))
    def sp(u,v): t=(u*2-1)*math.pi/2; return V(math.sin(t)*w/2,v*h,math.copysign(abs(math.cos(t))**.8,1)*b)
    A.put(P,sheet(16,26,sp),tint=lambda p:hue(p)*(1-.16*sm(.75,1.,np.abs(p[:,0])/(w/2)))[:,None])
    arc=lambda y0,o,n=14,e=.96:[V(math.sin(t)*(w/2+o*.6),y0,abs(math.cos(t))**.8*b+o) for t in np.linspace(-math.pi/2*e,math.pi/2*e,n)]
    for y0 in(.0012,h-.0012): A.put(P,rope(arc(y0,-.0012),.0021),tint=flat(two,1.12))
    ys={0:(.12,.30,.70,.88),1:(.08,.92),2:(.16,.38,.60,.82),3:(.10,.22,.78,.90),4:(.06,.94)}[style%5]
    for f in ys:
        if style%5 in(0,2): A.put(P,rope(arc(h*f,.0004),.0026),tint=flat(c,1.18)); [A.put(GILT,rope(arc(h*f+g*.0052,.0002),.00065)) for g in(-1,1)]
        else: A.put(GILT,rope(arc(h*f,.0002),.0011)); A.put(GILT,rope(arc(h*f+(.0042 if f<.5 else -.0042),.0002),.0005))
    lo,hi={0:(.33,.67),1:(.20,.80),2:(.18,.58),3:(.25,.75),4:(.16,.84)}[style%5]
    if title:
        if style%5 in(0,3): A.put(P,sheet(14,3,lambda u,v:(lambda t:V(math.sin(t)*(w/2+.0004),h*(lo+(hi-lo)*v),abs(math.cos(t))**.8*b+.0006))((u*2-1)*math.pi/2*.80)),tint=flat('2a2028' if s%2 else '4a2030'))
        L=h*(hi-lo)*.92; label(A,title,(0,h*(lo+hi)/2,b+.0016),min(w*.62,L/max(len(title)*.43,1)),wide=L)
    orn=[star(.42*w,5,.45),crescent(.36*w),star(.40*w,4,.35),disc(.26*w,20),star(.40*w,8,.6)][s%5]; r=min(1,.013/(.4*w))
    for f in((ys[-1]+ys[-2])/2,) if style%5 in(0,2,3) else (.13,.87): A.put(GILT,plate([(a*r,e*r) for a,e in orn],.0011,.0003),(0,h*f,b-.0002))
    if style%5==1:
        for q in(-1,1):
            for f in(.0,1.): A.put(GILT,block((th+.0014,.016,.016),1),(q*(w/2-th/2),.008 if f==0 else h-.008,-.006))
    if s%4==0: A.put(P,rope([(w*.1,h-.006,-d*.4),(w*.12,h+.004,-d*.2),(w*.10,h-.004,b+.003),(w*.16,h-.030,b+.006),(w*.08,h-.055,b+.005)],.0013,18),tint=flat('b83a34' if c!='b83a34' else 'd8a03a'))
    return A,b
def window(A,x,y,z,w,h,lamp,frame='4a2c1c',arch=True,shut=None):
    o=[(-w/2,0),(w/2,0)]+([(math.cos(t)*w/2,h-w/2+math.sin(t)*w/2) for t in np.linspace(0,math.pi,14)] if arch else [(w/2,h),(-w/2,h)])
    A.put(GLOW,plate(o,.0014,.0002),(x,y,z),tint=1.0,T=lamp); f=[V(x+a,y+b,z+.0014) for a,b in o]; A.put(P,rope(f,.0020,closed=True),tint=flat(frame)); A.put(P,rope([(x,y,z+.0018),(x,y+h,z+.0018)],.0010),tint=flat(frame)); A.put(P,rope([(x-w/2,y+h*.48,z+.0018),(x+w/2,y+h*.48,z+.0018)],.0010),tint=flat(frame)); A.put(P,block((w+.010,.0036,.0070),1),(x,y-.0012,z+.002),tint=flat(frame,1.2))
    if shut:
        for q in(-1,1): A.put(P,block((w*.48,h*.92,.0026),.8),(x+q*(w*.76),y+h*.47,z+.0012),tint=lambda p,h=h:np.outer(.78+.3*(np.floor(p[:,1]*520)%2),col(shut)))
def door(A,x,z,w,h,c,lamp=None):
    o=[(-w/2,0),(w/2,0)]+[(math.cos(t)*w/2,h-w/2+math.sin(t)*w/2) for t in np.linspace(0,math.pi,16)]
    A.put(P,plate(o,.0030,.0008),(x,.0045,z),tint=lambda p:np.outer(.80+.35*noise3(p*V(260,18,1),3)-.35*(np.abs(np.sin(p[:,0]*math.pi*4/w))<.14),col(c)))
    A.put(P,rope([V(x+a*1.10,.0045+b*1.03,z+.002) for a,b in o[1:]+[o[0]]],.0034),tint=long('8a5c38',ax=1)); A.put(GILT,ball(.0024,(1,1,1),12,8),(x+w*.30,.0045+h*.42,z+.0046))
    for f in(.22,.72): A.put('iron',rope([(x-w*.46,.0045+h*f,z+.0034),(x+w*.10,.0045+h*f,z+.0036)],lambda t:.0015*(1-.5*t),6))
    A.put('stone_light',stone((w*1.7,.0060,.022),int(w*9999)%50,5,.5,.8),(x,.0030,z+.010)); 
    if lamp is not None:
        q=x+w*.92; A.put('iron',rope([(q,h*.98,z),(q,h*1.05,z+.007),(q,h*1.02,z+.013),(q,h*.95,z+.013)],.0010,10)); A.put(GLOW,ball(.0046,(1,1.2,1),14,10),(q,h*.86,z+.013),tint=1.0,T=lamp); A.put('iron',lathe([(0,.009),(.0058,.0056),(.0060,.0046),(0,.0046)],0,14),(q,h*.86,z+.013)); A.put('iron',lathe([(0,-.0046),(.0044,-.0046),(.0036,-.0062),(0,-.0062)],0,14),(q,h*.86,z+.013))
def chimney(A,x,y,z,k=1.0):
    A.put('stone',stone((.020*k,.040*k,.020*k),int(x*1e4)%40,5,.45,.8),(x,y+.018*k,z)); A.put(P,lathe([(0,0),(.0072,0),(.0084,.004),(.0068,.014),(.0080,.016),(.0062,.0165),(0,.010)],0,18),(x,y+.036*k,z),k=k,tint=flat('b5633c'))
def ladder(T,a,b,w=.028,n=9):
    a,b=V(*a),V(*b); d=unit(b-a); s=unit(np.cross(d,V(0,0,1)) if abs(d[2])<.9 else V(1,0,0))
    for q in(-1,1): T.put(P,rope([a+s*q*w/2,(a+b)/2+s*q*w*.47,b+s*q*w*.42],.0019,8),tint=long('8a5a34',ax=1))
    for i in range(n): m=a+(b-a)*((i+.6)/n); T.put(P,rope([m-s*w*.56,m+s*w*.56],.0014),tint=flat('b07c48',.9+.2*(i%2)))
def board(T):
    for z,w,s in((-.098,.100,1),(.003,.098,2),(.103,.098,3)): T.put(P,block((1.398,.044,w),.5),(0,-.022,z),tint=long(['8a5836','7e5030','905e3a'][s-1],.42,s*7+SEG))
    for x in(-.52,.52):
        o=[(0,0),(.26,0),(.26,-.022),(.236,-.034),(.20,-.040),(.165,-.056),(.150,-.080),(.128,-.100),(.100,-.108),(.082,-.126),(.074,-.156),(.052,-.180),(.040,-.215),(.044,-.250),(.028,-.285),(.010,-.292),(0,-.286)]
        T.put(P,plate(o[::-1],.040,.006),(x-.020,-.044,-.146),(0,-90,0),tint=long('5a3622',.4,3,1)); T.put(GILT,plate(crescent(.020),.004,.001),(x+.0205,-.092,-.085),(0,90,0)); T.put(GILT,plate(crescent(.020),.004,.001),(x-.0205,-.092,-.085),(0,-90,0)); T.put(P,ball(.017,(1,1,1),18,12),(x,-.058,.106),tint=flat('6e4428'))
def jar(T,G,x,z,r,h,name=None,cork=True):
    T.put('wood_light',lathe([(0,h+.021),(r*.52,h+.020),(r*.60,h+.014),(r*.54,h-.008),(0,h-.008)],0,26),(x,0,z)) if cork else None
    n=[(r*.90,.0008),(r*.98,.004),(r,.012),(r,h*.70),(r*.93,h*.80),(r*.66,h*.90),(r*.62,h*.95),(r*.70,h),(r*.64,h+.001),(r*.55,h*.95),(r*.58,h*.90),(r*.86,h*.78),(r*.94,h*.69),(r*.94,.014),(r*.88,.0055),(0.0001,.0050),(0.0001,.0008)]
    G.put(GLASS,shell(n,0,44),(x,0,z)); T.put('rope',hoop(r*.665,.0022,30),(x,h*.925,z))
    if name:
        T.put(P,sheet(12,4,lambda u,v:V(math.sin((u-.5)*1.5)*(r+.0010),h*.20+h*.30*v,math.cos((u-.5)*1.5)*(r+.0010))),(x,0,z),tint=lambda p:np.outer(.86+.16*noise3(p*200,2),col('efe2c2'))); label(At(T,(x,0,z)),name,(0,h*.35,r+.0024),min(h*.15,r*1.25/(len(name)*.43)),False,'4a3020',r*1.4)
def pot(T,x,z,r,h,c='b5633c',band='efe2c2'):
    T.put(P,shell([(0,.0008),(r*.66,.0008),(r*.72,.004),(r*.80,h*.40),(r*.93,h*.76),(r*.96,h*.78),(r*1.07,h*.79),(r*1.10,h*.83),(r*1.08,h*.97),(r*1.03,h),(r*.95,h*.98),(r*.90,h*.80),(0,h*.80)],0,54,lambda q,g:q*np.stack([1+.012*np.sin(g*2+x*9),1+0*g,1+.012*np.cos(g*3)],1)),(x,0,z),
        tint=lambda p:mix(np.outer(.80+.32*noise3(p*50,5),col(c)),np.outer(.9+.15*noise3(p*140,1),col(band)),(np.abs(p[:,1]-h*.50-h*.075*(np.abs((np.arctan2(p[:,0],p[:,2])*16/TAU)%2-1)*2-1))<h*.030)*(np.hypot(p[:,0],p[:,2])>r*.6)*.85))
    T.put(P,lathe([(0,h*.90),(r*.5,h*.905),(r*.93,h*.87),(r*.93,h*.80)],14,34,lambda q,g:q+np.stack([0*g,.003*np.sin(g*5)*np.hypot(q[:,0],q[:,2])/r,0*g],1)),(x,0,z),tint=grain('4a3022',160,.6))
def pebbles(T,x,z,r,y,seed,n=9,cs=('8f8794','a89f98','6e6878')):
    g=np.random.default_rng(seed)
    for i in range(n): a=g.uniform(0,TAU); q=r*math.sqrt(g.random()); k=g.uniform(.003,.0062); T.put(P,ball(k,(1.2,.7,1),12,8),(x+math.sin(a)*q,y+k*.3,z+math.cos(a)*q),tint=flat(cs[i%len(cs)]))
def moss(T,x,z,r,y,seed,n=8):
    g=np.random.default_rng(seed)
    for i in range(n): a=g.uniform(0,TAU); q=r*math.sqrt(g.random()); k=g.uniform(.007,.013); T.put(P,ball(k,(1.2,.55,1.1),16,9,lambda p,i=i:p*(1+.10*np.sin(p[:,:1]*900+i)*np.cos(p[:,2:]*800))),(x+math.sin(a)*q,y,z+math.cos(a)*q),tint=lambda p,i=i:np.outer(.7+.7*noise3(p*400,i),col('7f9a3e' if i%2 else '5f7f3c')))
def cactus(T,x,y,z,r,h,ribs=9,c='5f8f5a',flower='d8608a',bow=(0,0)):
    pr=[(0,0),(r*.80,0),(r*.98,h*.18),(r,h*.50),(r*.88,h*.80),(r*.52,h*.96),(0,h)]
    def w(q,g): t=q[:,1]/h; return np.stack([q[:,0]*(1+.13*np.cos(g*ribs)),q[:,1],q[:,2]*(1+.13*np.cos(g*ribs))],1)+np.stack([bow[0]*t**2,0*t,bow[1]*t**2],1)
    T.put(P,lathe(pr,26,ribs*7,w),(x,y,z),tint=lambda p:np.outer(.62+.55*(np.cos(np.arctan2(p[:,0]-bow[0]*(p[:,1]/h)**2,p[:,2]-bow[1]*(p[:,1]/h)**2)*ribs)*.5+.5),col(c)))
    S=spline(pr,40)
    for i in range(ribs):
        g=i*TAU/ribs
        for k in range(2,int(h/.011)):
            j=min(int(k*.011/h*40),38); q=int(np.argmin(np.abs(S[:,1]-k*.011))); R=S[q,0]*1.13; t=S[q,1]/h; c0=V(x+math.sin(g)*R+bow[0]*t*t,y+S[q,1],z+math.cos(g)*R+bow[1]*t*t)
            for a in(-.7,0,.7): T.put('ivory',rope([c0,c0+V(math.sin(g+a),.35,math.cos(g+a))*.0055],lambda u:.00055*(1-.8*u),3))
    if flower:
        for i in range(7): a=i*TAU/7; T.put(P,ball(.0055,(.55,.35,1.25),12,8),(x+bow[0]+math.sin(a)*.0055,y+h+.0025,z+bow[1]+math.cos(a)*.0055),rot(0,math.degrees(a),0)@rot(-32,0,0),tint=flat(flower))
        T.put(P,ball(.0032,(1,.8,1),12,8),(x+bow[0],y+h+.004,z+bow[1]),tint=flat('e8c04a'))
def rosette(T,x,y,z,r,c='7fae98',tip='c87a8a'):
    k=0
    for n,q,up in((8,1.0,14),(7,.74,34),(5,.48,54),(3,.24,72)):
        for i in range(n):
            k+=1; a=i*360/n+k*7; R=rot(0,a,0)@rot(-up,0,0); T.put(P,ball(r*.36,(.62,.26,1.30),18,10,lambda p:np.stack([p[:,0]*(1-.5*np.clip(p[:,2]/(r*.47),0,1)**2),p[:,1]+.25*p[:,2]**2/r,p[:,2]],1)),V(x,y+r*.10*(1-q)*3,z)+R@V(0,0,r*.55*q),R,tint=lambda p,L=r*.45:mix(np.outer(.8+.3*np.clip(p[:,1]/L,0,1)+.1,col(c)),col(tip),sm(.55,1.0,p[:,2]/L)*.8))
def leans(edge,w,h,lean): # where a book stands that leans to the left against one that ends at edge
    a=math.radians(lean); return edge+.0022+w/2*math.cos(a)+h*math.sin(a)
def lying(T,x,y,z,w,h,d,c,yaw,title=None,style=0): # a book on its side, spine to +Z
    R=rot(0,yaw,0)@rot(0,0,90); A,b=book(T,x,w,h,d,c,None,style,R=R,at=V(x,y+w/2,z)+rot(0,yaw,0)@V(h/2,0,0))
    if title: B=At(T,V(x,y+w/2,z),rot(0,yaw,0)); label(B,title,(0,0,b+.0016),min(w*.6,h*.5/(len(title)*.43)),False,wide=h*.5)
    return y+w
def fill(T,x0,x1,seed,titles,cols,zf=.105,tall=(.205,.285)):
    # a row between two places; the titles are used up one after another
    g=np.random.default_rng(seed); x=x0; i=0; n=len(titles); ws=g.uniform(.024,.050,n); ws=ws*(x1-x0-.0012*n)/ws.sum(); tops=[]
    for i,(t,w) in enumerate(zip(titles,ws)): h=g.uniform(*tall); book(T,x+w/2,w,h,g.uniform(.150,.195),cols[i%len(cols)],t,int(g.integers(5)),zf=zf+g.uniform(-.010,.006),two=cols[(i+3)%len(cols)]); x+=w+.0012; tops.append((x-w-.0012,x,h))
    return tops
C1=['6a3f6e','2f5a5c','a8483c','c08a3c','3f5a3a','5a3626','37486e','8a5a80','7a2f38','4a6e62']
def seg(q):
    global SEG; SEG=q; T=Hero('shelf_%d'%q,group='s%d'%q); L=Hero('shelf_lights_%d'%q,group='sl%d'%q,seen=False); G=Hero('shelf_glass_%d'%q,group='sg%d'%q,seen=False); board(T); return T,L,G
def house(T,L,x,w,h,c,roof,name=None,zf=.075,dcol='3f6e62',d=.18):
    # a book that somebody moved into
    A,b=book(T,x,w,h,d,c,None,4,zf=zf); door(A,-w*.16,b*.93,w*.34,h*.30,dcol,L); window(A,w*.26,h*.14,b*.80,w*.20,h*.15,L,shut=None); window(A,-w*.20,h*.52,b*.93,w*.20,h*.15,L,shut=roof); window(A,w*.22,h*.54,b*.90,w*.18,h*.13,L)
    A.put(P,block((w*.24,.010,.011),1),(w*.26,h*.125-.004,b*.8+.008),tint=long('8a5a34'))
    for i in range(6): A.put(P,ball(.0045,(1,.9,1),10,7),(w*.26+(i-2.5)*w*.038,h*.125+.004,b*.8+.009),tint=flat(['c84f5a','e8c04a','7f9a3e'][i%3]))
    for s in(-1,1): A.put(P,block((w*.68,.0060,d*1.02),.8),(s*w*.27,h+w*.20,-d*.47),(0,0,-s*38),tint=lambda p:np.outer(.72+.38*(np.floor(p[:,0]*150)%2)+.2*noise3(p*200,4),col(roof)))
    A.put(P,plate([(-w*.50,0),(w*.50,0),(0,w*.40)],.0040,.0008),(0,h,b*.10),tint=long(c,.4,2)); A.put(P,rope([(0,h+w*.425,b*.3+.004),(0,h+w*.425,-d)],.0042),tint=flat(roof,.8)); window(A,0,h+w*.07,b*.10+.004,w*.15,w*.17,L); chimney(A,w*.27,h+w*.18,-d*.45)
    if name: A.put(P,block((w*.94,h*.085,.0044),1),(0,h*.415,b+.004),tint=long('6e4428')); A.put(GILT,rope([(-w*.44,h*.455,b+.0066),(w*.44,h*.455,b+.0066)],.0008)); label(A,name,(0,h*.413,b+.0076),min(h*.062,w*.86/(len(name)*.43)),False,wide=w*.9)
    return A,b

# ------------------------------------------------ 0: books, a globe with land on it, a bath in a teacup
T,L,G=seg(0)
row0=fill(T,-.655,-.30,21,['Soup: A Memoir','Fog, Collected','Gravity I: Down','Gravity II: Still Down','Sitting, Advanced','Toads-in-Law','Beards of the North','Lids','Knots & Regrets'],C1)
book(T,leans(-.30,.034,min(.245,row0[-1][2]),7),.034,.245,.17,'c08a3c','Naps of the Great Wizards',0,lean=7)
c=V(-.06,.196,.0)
def land(d): return sm(-.02,.05,noise3(d*2.1+3.3,4)*.62+noise3(d*4.7,9)*.30+noise3(d*11,2)*.12-.535)
def earth(p): d=unit(p); l=land(d); s=noise3(d*9,7); ice=sm(.80,.86,np.abs(d[:,1])+.05*s); o=mix(np.outer(.75+.4*noise3(d*5,3),col('2f5f8a')),np.outer(.75+.5*s,mix(col('6f8f4a')[None],col('c9a35a')[None],np.array([.35]))[0]),l); o=mix(o,col('8f7a5a')*.9,(l>.9)*(s>.62)*.8); o=mix(o,col('f4efe4'),ice); grid_=np.minimum(np.abs((np.arctan2(d[:,0],d[:,2])*12/TAU)%1-.5),1)<.012; return o*np.where(grid_,.82,1.)[:,None]
R=rot(0,30,0)@rot(0,0,23); g=ball(.100,(1,1,1),150,90,lambda p:p*(1+.022*land(unit(p))+.012*(noise3(unit(p)*9,7)>.62)*land(unit(p)))[:,None]); T.put(P,g,c,R,tint=earth)
T.put('brass',hoop(.1125,.0036,80,1.9),c,rot(0,30,0)@rot(90,0,0)); 
for s in(-1,1): T.put('brass',lathe([(0,0),(.006,0),(.007,.004),(.004,.009),(.0055,.014),(0,.018)],0,18),c+R@V(0,s*.103,0),R@rot(0,0,0 if s>0 else 180))
for i in range(24): a=math.radians(i*15); q=rot(0,30,0)@V(math.cos(a)*.1165,math.sin(a)*.1165,0); T.put('ink',ball(.0011,(1,1,1),6,5),c+q)
T.put('wood_dark',lathe([(0,0),(.062,0),(.068,.005),(.064,.013),(.050,.018),(.030,.024),(.016,.034),(.013,.048),(.018,.056),(.012,.064),(.009,.072),(0,.076)],50,54),(c[0],0,c[2])); T.put('brass',hoop(.064,.0024,54),(c[0],.0125,c[2])); T.put('brass',rope([(c[0],.066,0),(c[0]+.012,.075,.006),c+rot(0,30,0)@V(math.cos(-1.35)*.115,math.sin(-1.35)*.115,0)],.0052,10))
L.put(GLOW,ball(.0016,(1,1,1),8,6),c+R@(unit(V(.35,.42,.84))*.1035),tint=1.0) # somebody is home
y=lying(T,.235,0,.105,.040,.235,.17,'3f5a3a',2,'Moss, and How to Wait',0); y=lying(T,.24,y+.0008,.100,.034,.215,.165,'7a2f38',-5,'Cheese for Beginners',1); y=lying(T,.232,y+.0008,.102,.028,.205,.16,'c08a3c',4,'Bees: Their Opinions',3); CUP=(.232,y,.028)
T.put(P,shell([(0,.002),(.030,.002),(.052,.007),(.068,.013),(.069,.016),(.050,.0115),(.026,.0075),(0,.0075)],0,54),CUP,tint=lambda p:mix(np.tile(col('f2ead8'),(len(p),1)),col('4f6f9a'),((np.abs(np.hypot(p[:,0],p[:,2])-.060)<.0028)*(np.sin(np.arctan2(p[:,0],p[:,2])*22)>-.4))*.9))
prof=[(0,.009),(.024,.009),(.028,.012),(.030,.014),(.045,.030),(.052,.052),(.0545,.074),(.0555,.0775),(.0525,.078),(.0505,.074),(.048,.052),(.041,.031),(.026,.018),(0,.016)]
def china(p): g=np.arctan2(p[:,0],p[:,2]); r=np.hypot(p[:,0],p[:,2]); v=np.abs(p[:,1]-.048-.006*np.sin(g*6))<.0016; f=np.hypot((g*6/TAU%1-.5)*.050,p[:,1]-.050); o=np.outer(.93+.1*noise3(p*60,2),col('f2ead8')); o=mix(o,col('5f8a5a'),v*(r>.03)*.9); o=mix(o,col('b84f6a'),((f<.0068)&(p[:,1]>.02)&(r>.035))*.95); return mix(o,col('d8a03a'),((f<.0024)&(r>.035))*1.0)
T.put(P,shell(spline(prof,130),0,260),CUP,tint=china); T.put('brass',hoop(.0545,.0010,60),V(*CUP)+V(0,.0775,0)); T.put(P,rope([(.049,.064,0),(.068,.070,0),(.080,.056,0),(.070,.036,0),(.044,.030,0)],lambda t:.0042+.001*abs(2*t-1),26),CUP,(0,-28,0),tint=flat('f2ead8'))
T.put('orb_sea',lathe([(0,.0655),(.047,.0655),(.0495,.064)],0,40),CUP,tint=1.9); g=np.random.default_rng(5)
for i in range(34): a=g.uniform(0,TAU); r=.018+.029*math.sqrt(g.random()); k=g.uniform(.0035,.0085); T.put(P,ball(k,(1,.9,1),12,8),V(*CUP)+V(math.sin(a)*r,.0665+k*.4,math.cos(a)*r),tint=flat('fbf8f2',1.05))
T.put(P,rope([(.03,.079,.045),(.052,.0805,.026),(.0572,.060,.030),(.0585,.040,.0305)],.0045,16),CUP,tint=lambda p:mix(np.tile(col('d8e4ea'),(len(p),1)),col('4f7f9a'),(np.sin(p[:,1]*420)>.3)*.8)) # its towel
folk('host',V(*CUP)+V(-.004,.040,-.006),-14,.105,'bathes')
ladder(T,(.340,0,.118),(.292,y+.075,.060),.026,14)
house(T,L,.432,.132,.215,'6a3f6e','a8483c','Upper Shelf Inn',dcol='c08a3c'); book(T,.522,.036,.262,.18,'37486e','Mice I Have Owed',2); book(T,.561,.030,.225,.17,'a8483c','Timetables (Fiction)',0,zf=.098); book(T,.600,.040,.275,.18,'2f5a5c','Where Is My Other Sock',3); book(T,.637,.030,.240,.17,'c08a3c','Doors, Shut',1)

# ------------------------------------------------ 1: a garden in a pot, books, fireflies, the high street
T,L,G=seg(1)
pot(T,-.53,.02,.098,.108); cactus(T,-.575,.092,.030,.021,.125,9,bow=(.004,.0)); cactus(T,-.545,.092,-.035,.026,.165,11,'4f7f62','e8b04a',(-.012,0)); cactus(T,-.602,.092,-.012,.013,.055,8,'7f9a5a',None); rosette(T,-.500,.098,.046,.040); rosette(T,-.462,.098,.005,.032,'a8b87a','d88a5a'); rosette(T,-.545,.097,.078,.022,'8f9ab8','6a4a8a'); moss(T,-.53,.02,.070,.097,3,11); pebbles(T,-.53,.03,.080,.096,4,14)
A=At(T,(-.53,0,.02)); door(A,.0,.0700,.026,.044,'7a2f38',L); window(A,-.040,.022,.0640,.013,.017,L); window(A,.040,.022,.0640,.013,.017,L)
for i,(x,z) in enumerate([(-.475,.072),(-.462,.056),(-.488,.084)]): T.put(P,rope([(x,.090,z),(x+.001,.112,z)],.0016),tint=flat('b07c48')) # a fence for the smallest garden
fill(T,-.405,.025,31,['Weather I Caused','Smoke Without Mirrors','Ponds of Distinction','Hats & What Is Under Them','A Short History of Later','Potions I Regret','The Candle That Knew','Owls, Mostly','Index of Things Mislaid','Porridge & Destiny'],C1[3:]+C1[:3],zf=.10)
jar(T,G,.105,.045,.058,.135,'dusk, fresh'); moss(T,.105,.045,.034,.012,9,8); T.put(P,rope([(.10,.010,.045),(.108,.050,.040),(.095,.085,.050),(.112,.105,.047)],lambda t:.0032*(1-.6*t),16),tint=flat('6a4a30')); T.put(P,rope([(.106,.052,.040),(.130,.070,.052),(.134,.088,.056)],lambda t:.0020*(1-.6*t),10),tint=flat('6a4a30')); g=np.random.default_rng(8)
for i in range(11): a=g.uniform(0,TAU); r=.040*math.sqrt(g.random()); L.put(GLOW,ball(.0030,(1,1,1),10,8),(.105+math.sin(a)*r,g.uniform(.026,.105),.045+math.cos(a)*r),tint=1.0)
house(T,L,.262,.150,.255,'2f5a5c','c08a3c','Cheese & Loan',dcol='a8483c'); house(T,L,.425,.140,.205,'a8483c','4a6e62','Post, Eventually',dcol='37486e'); house(T,L,.585,.150,.235,'c08a3c','6a3f6e','Hats (Small)',dcol='3f5a3a')
for i in range(3): # wheels of cheese before the shop
    T.put(P,lathe([(0,0),(.012,0),(.0135,.002),(.0135,.007),(.012,.009),(0,.009)],0,26),(.315,.0005+.0092*i,.108),(0,i*40,0),tint=lambda p,i=i:np.outer(.9+.2*noise3(p*500,i),col(['e0a840','d88a3a','ecd08a'][i])))
T.put(P,lathe([(0,0),(.0095,0),(.0105,.002),(.0105,.026),(.0120,.028),(.0100,.034),(0,.037)],0,24),(.480,0,.108),tint=flat('b83a34')); T.put('ink',block((.011,.0022,.002),.6),(.480,.0225,.1185)); T.put('brass',hoop(.0108,.0008,24),(.480,.0275,.108)) # the letter box
folk('keeper',(.375,0,.122),-25,.105,'stands'); folk('post',(.440,0,.120),20,.100,'stands')
for x in(.343,.507): # street lamps
    T.put('iron',lathe([(0,0),(.0065,0),(.0055,.004),(.0022,.008),(.0017,.070),(.0030,.073),(0,.074)],0,16),(x,0,.112)); L.put(GLOW,ball(.0062,(1,1.15,1),16,12),(x,.080,.112),tint=1.0); T.put('iron',lathe([(0,.012),(.0030,.0085),(.0088,.0050),(.0084,.0040),(0,.0045)],0,18),(x,.0825,.112))

# ------------------------------------------------ 2: behind the book with the hole, a cabinet of small drawers, a pond in a jar
T,L,G=seg(2)
fill(T,-.655,-.49,41,['Holes, an Overview','Trains That Were Me','Dust','(Missing)'],C1[6:]+C1[:6])
A=At(T,(.095,0,-.012)); W,H,DD=.235,.215,.170
A.put(P,block((W,.016,DD),1),(0,.008,0),tint=long('5a3622')); A.put(P,block((W+.016,.014,DD+.014),1.1),(0,H+.004,.002),tint=long('6e4428'));
for s in(-1,1): A.put(P,block((.012,H,DD-.004),.8),(s*(W/2-.006),H/2,0),tint=long('6e4428',.4,3,1))
A.put(P,block((W-.01,H-.01,.010),.6),(0,H/2,-DD/2+.006),tint=long('5a3622'))
for i in range(4):
    for k in range(3):
        out=.046 if (i,k)==(1,0) else .010 if (i,k) in((2,2),(0,1)) else 0; x,y,w,h=(i-1.5)*.0555,.018+k*.0635,.052,.060; z=DD/2-.004+out; A.put(P,block((w,h,.007),1),(x,y+h/2,z),tint=long(['a8703e','9a6438','b27a46'][(i*2+k)%3],.4,i*7+k)); A.put(P,block((w*.72,h*.64,.003),.8),(x,y+h/2,z+.0035),tint=long('8a5830',.4,i+k)); A.put('brass',ball(.0042,(1,1,1),14,10),(x,y+h*.34,z+.0088)); A.put(P,block((.026,.013,.0012),.5),(x,y+h*.64,z+.0054),tint=flat('efe2c2')); A.put('brass',rope([(x-.014,y+h*.51,z+.0055),(x+.014,y+h*.51,z+.0055),(x+.014,y+h*.77,z+.0055),(x-.014,y+h*.77,z+.0055)],.0008,closed=True))
        label(A,['Teeth','Socks (l)','Ideas','Naps','Dust','Sparks','Ok','Not ok','Bread','Bees','?','More ?'][i*3+k],(x,y+h*.63,z+.0068),.0088 if i*3+k not in(1,7) else .0066,False,'4a3020',.03)
        if out:
            for s in(-1,1): A.put(P,block((.003,h*.72,out),.5),(x+s*w*.44,y+h*.40,z-out/2-.002),tint=long('9a6a40',ax=2))
x=-.5*.0555; folk('nap',(.095+x,.040,-.012+DD/2+.020),0,.092,'sleeps'); A.put(P,block((.045,.016,.040),1.3),(x,.018+.010,DD/2+.018),tint=flat('efe2d0')); 
A.put(P,lathe([(0,0),(.018,0),(.020,.003),(.020,.018),(.014,.022),(.008,.024),(.0085,.029),(.0065,.029),(0,.026)],0,28),(-.075,H+.011,.02),tint=grain('37486e')); A.put('ivory',rope([(-.075,H+.034,.02),(-.062,H+.075,.014),(-.040,H+.112,.004)],lambda t:.0012,12)); A.put(P,sheet(14,6,lambda u,v:V(-.066+.030*u+(v-.5)*.016*math.sin(u*math.pi)**.6,H+.062+.052*u-(v-.5)*.012,.016-.012*u),(0,0,1),True),tint=flat('f2ead8'))
for i in range(5): A.put(P,sheet(8,6,lambda u,v,i=i:V((u-.5)*.070,H+.0125+.0016*i+.001*math.sin(u*5+i),(v-.5)*.090),(0,1,0),True),(.035,0,.005),(0,[8,-5,3,12,-9][i],0),tint=flat('efe2c2',.9+.04*(i%3)))
A.put(P,stone((.022,.014,.018),4,5,.6),(.03,H+.028,.0),tint=flat('8f8794'))
y=lying(T,.385,0,.100,.044,.245,.175,'5a3626',-3,'Everything, Abridged',2); y=lying(T,.39,y+.0008,.103,.036,.225,.165,'4a6e62',6,'Some of the Rest',0); lying(T,.385,y+.0008,.098,.026,.185,.15,'8a5a80',-4,'Errata',4)
B=At(T,(.372,y+.027,.030)); B.put('wood_dark',lathe([(0,0),(.034,0),(.037,.004),(.033,.010),(0,.010)],0,36)); B.put(P,lathe([(0,.010),(.022,.012),(.026,.018),(.018,.030),(0,.034)],20,28),tint=grain('7f9a3e',200,.6)) # a tree under a dome
B.put(P,rope([(0,.028,0),(.004,.046,.001),(-.003,.062,0),(.003,.076,0)],lambda t:.0042*(1-.6*t),16),tint=flat('6a4a30')); gg=np.random.default_rng(3)
for i in range(15): a=gg.uniform(0,TAU); r=.017*math.sqrt(gg.random()); B.put(P,ball(.0092,(1,.75,1),14,9),(math.sin(a)*r,.080+.012*gg.uniform(-.6,1),math.cos(a)*r),tint=lambda p,i=i:np.outer(.8+30*np.clip(p[:,1],-.005,.02),col(['d88a9a','e8b0b8','c86a80'][i%3])))
G.put(GLASS,shell([(.0315,.010),(.0320,.060),(.0290,.090),(.0180,.110),(.0002,.1165),(.0002,.1150),(.0174,.1086),(.0278,.0890),(.0306,.060),(.0301,.010)],0,46),B.p); B.put('brass',ball(.0038,(1,1.1,1),14,10),(0,.1195,0))
jar(T,G,.590,.035,.070,.150,'pond, one')
pebbles(T,.590,.035,.052,.008,6,26); T.put(P,skin(join(.004,ell((0,0,0),(.017,.0105,.0072)),ell((-.020,.0,0),(.0075,.0105,.0018))),(-.03,-.014,-.010),(.02,.014,.010),.0011),(.597,.066,.045),(0,-24,6),tint=lambda p:mix(np.outer(.8+.4*noise3(p*300,3),col('e0793a')),col('f6e6c8'),sm(-.001,-.008,p[:,1])))
for s in(-1,1): T.put('ink',ball(.0013,(1,1,1),8,6),V(.597,.066,.045)+rot(0,-24,6)@V(.0125,.0022,s*.0052))
for i in range(6): a=i*1.15; x,z=.590+math.sin(a)*.036,.035+math.cos(a)*.036; T.put(P,sheet(3,16,lambda u,v,i=i:V(x+(u-.5)*.007*(1-v*.7)+.007*math.sin(v*5+i),.010+(.06+.03*(i%3)/2)*v,z+.004*math.cos(v*4+i)),(0,0,1),True),tint=lambda p:np.outer(.6+4*p[:,1],col('5f8f4a')))

# ------------------------------------------------ 3: a longship, maps, books
T,L,G=seg(3)
O=V(-.42,.034,.010); n=.165
def hull(u,v):
    u=u*2-1; a=v*2-1; t=abs(a); s=1 if a>=0 else -1; b=.047*(1-abs(u)**2.7)+.0015; rim=.052+.058*abs(u)**4; keel=.004+.046*abs(u)**5; st=(t*6)%1; return V(u*n,keel+(rim-keel)*t**1.5,s*(b*math.sin(t*math.pi/2)**.75+.0020*(1-st)*(t>.05)))
def strakes(p,q=1.0): return np.outer(.72+.45*noise3(p*V(14,260,40),6),col('9a6238'))*q
T.put(P,sheet(64,49,hull,(0,-1,0),True),O,tint=strakes); 
for s in(-1,1): T.put(P,rope([hull((i/40),.0 if s<0 else 1.) for i in range(41)],.0027),O,tint=flat('6a4028'))
def post(s): return [(s*.130,.012,0),(s*.158,.040,0),(s*.176,.085,0),(s*.186,.125,0),(s*.176,.152,0),(s*.158,.150,0)]
T.put(P,rope([(-.13,.008,0),(0,.002,0),(.13,.008,0)],.0036,16),O,tint=flat('6a4028')); T.put(P,rope(post(1),lambda t:.0058-.002*t,26),O,tint=flat('6a4028')); T.put(P,rope([(-.130,.012,0),(-.158,.040,0),(-.176,.085,0),(-.184,.118,0),(-.170,.134,0),(-.158,.122,0),(-.166,.112,0)],lambda t:.0058-.0032*t,30),O,tint=flat('6a4028'))
hd=join(.004,ell((.160,.152,0),(.015,.0085,.0075)),ell((.145,.148,0),(.012,.0045,.0052)),ell((.143,.1555,0),(.0105,.0036,.0056)),ell((.171,.163,.005),(.0085,.0026,.0024),(0,0,35)),ell((.171,.163,-.005),(.0085,.0026,.0024),(0,0,35)))
T.put(P,skin(hd,(.120,.13,-.02),(.19,.18,.02),.0010),O,tint=grain('8a5434',200)); [T.put('brass',ball(.0019,(1,1,1),10,8),O+V(.157,.1575,s*.0066)) for s in(-1,1)]
for i in range(7):
    u=.20+.10*i; q=hull(u,1.); c=['b83a34','efe2c2','37486e','c08a3c'][i%4]; c2=['efe2c2','b83a34','c08a3c','37486e'][i%4]
    for s in(-1,1): T.put(P,lathe([(0,.0055),(.004,.0046),(.0046,.0030),(.0125,.0018),(.0138,.0006),(.0125,-.0006),(0,-.0006)],0,28),O+V(q[0],q[1]-.004,s*(q[2]+.0032)),(90*s,0,0),tint=lambda p,c=c,c2=c2,i=i:np.where((((np.arctan2(p[:,0],p[:,2])*(2 if i%2 else 3)/math.pi+p[:,1]*0)%1)<.5)[:,None],col(c),col(c2))); T.put('brass',ball(.0030,(1,.7,1),12,8),O+V(q[0],q[1]-.004,s*(q[2]+.0078)),(90,0,0))
for i in range(5): x=-.09+.045*i; w=.040*(1-abs(x/n)**2.7); T.put(P,block((.009,.0024,2*w),.8),O+V(x,.030,0),tint=long('b07c48',ax=2))
T.put(P,rope([(0,.006,0),(0,.150,0),(0,.292,0)],lambda t:.0044*(1-.45*t),16),O,tint=long('6a4028',ax=1)); T.put(P,rope([(-.012,.262,-.082),(.0,.268,0),(-.012,.262,.082)],.0026,14),O,(0,-62,0),tint=flat('6a4028'))
def sail(u,v): b=.030*math.sin(max(v,.02)*math.pi*.80+.12)*math.sin(u*math.pi)**.6; return V(-.010-.004+b*1.15+.0016*math.sin(v*26)*0,.262-.004*0-.168*v+.006*abs(u*2-1)*(1-v),(u*2-1)*(.078+.006*v))
T.put(P,sheet(96,26,sail,(1,0,0),True),O,(0,-62,0),tint=lambda p:mix(np.outer(.86+.2*noise3(p*70,3),col('f0e4c8')),np.outer(.9+.2*noise3(p*70,5),col('b04038')),(np.floor(p[:,2]/.0265+20)%2==0)*1.0))
for a,b in(((0,.285,0),(.172,.112,0)),((0,.285,0),(-.172,.110,0)),((0,.275,0),(-.03,.055,.046)),((0,.275,0),(-.03,.055,-.046)),((0,.275,0),(.03,.055,.046)),((0,.275,0),(.03,.055,-.046))): T.put('rope',rope([a,b],.0007),O)
T.put(P,sheet(12,4,lambda u,v:V(-.004-.045*u,.292-.012*v*(1-u*.6),.006*math.sin(u*6)),(0,0,1),True),O,(0,20,0),tint=flat('d8a03a')); T.put(P,rope([(-.135,.075,.030),(-.150,.040,.040),(-.158,.004,.046)],lambda t:.0022+.003*(t>.6),10),O,tint=flat('9a6a40'))
for x in(-.075,.075): T.put(P,plate([(-.050,-.034),(.050,-.034),(.046,.016),(.030,-.002),(0,-.012),(-.030,-.002),(-.046,.016)],.012,.002),O+V(x-.006,.0,0),(0,90,0),tint=long('5a3622'))
folk('straw',O+V(.030,.029,0),8,.100,'sails'); T.put(P,block((.23,.007,.03),1),(O[0],.0036,O[2]),tint=long('5a3622')); T.put('brass',block((.075,.011,.002),.6),(O[0],.010,.0635)); T.put(P,block((.09,.018,.006),1),(O[0],.010,.060),tint=long('5a3622')); label(At(T,(O[0],.010,.0)),'the Reasonable Voyage',(0,0,.0656),.0066,False,'2a2028',.072)
for i,(y0,z0,a) in enumerate([(.0225,-.095,2),(.0225,-.048,-3),(.0615,-.072,1)]): scroll(T,.150,.0215,(-.135,y0,z0),a,'cream',['red_cap','leaf','amber'][i])
def chart(p):
    x,z=p[:,0]-.045,p[:,2]-.045; d=noise3(np.column_stack([x*13,0*x,z*13]),12)+.8*np.clip(-x*3,-.3,.3); o=np.outer(.88+.16*noise3(p*50,3),col('ecd9ac')); o=mix(o,col('8fb0b0'),sm(.50,.46,d)*.75); o=mix(o,col('6a4a30'),(np.abs(d-.50)<.016)*.9); o=mix(o,col('6a4a30'),((np.abs(z+.01-.02*np.sin(x*40))<.0011)&(x>-.04)&(np.sin(x*420)>0))*.9); e=np.minimum(np.abs(x-.052-(z+.018)),np.abs(x-.052+(z+.018))); return mix(o,col('b83a34'),((e<.0016)&(np.abs(x-.052)<.0075))*1.0)
T.put(P,sheet(110,80,lambda u,v:(lambda a:V(.045+(u-.5)*.215,.0016+.020*max(0,abs(u-.5)*2-.90)/.10*max(0,abs(u-.5)*2-.9)*8+.0008*math.sin(u*9+v*7),.045+(v-.5)*.150))(0),(0,1,0),True),tint=chart)
T.put('brass',lathe([(0,0),(.011,0),(.0125,.0014),(.0125,.0040),(.011,.0054),(0,.0050)],0,28),(-.030,.0024,.100)); T.put(P,stone((.022,.013,.017),9,5,.6),(.118,.0085,-.008),tint=flat('6e6878')) # a button and a pebble hold it down
M=V(.085,.012,.085); T.put('brass',hoop(.0225,.0024,44),M,(6,0,0)); G.put(GLASS,ball(.0215,(1,.14,1),36,14),M,(6,0,0)); T.put(P,rope([M+V(.016,.001,.016),M+V(.030,-.003,.028),M+V(.052,-.006,.044)],lambda t:.0030+.0022*t,12),tint=long('6a3f2a'))
fill(T,.185,.655,51,['Sails, a Love Story','The Sea: Against','Maps of Here','Tides & Excuses','Rope','The Wizard\'s Knees','Islands That Left','Fish I Forgave','Harbours, Ranked','Anchors for Pleasure','Wet Again'],C1[1:]+C1[:1])

# ------------------------------------------------ 4: candles, books that argue, a cauldron with a cook
T,L,G=seg(4)
for x,z,r,h,s in((-.58,.03,.0195,.10,3),(-.50,-.02,.0215,.16,8)): wax(T,(x,.004,z),r,h,s); T.put('brass',shell([(0,.0004),(.034,.0004),(.041,.004),(.043,.010),(.040,.010),(.032,.0045),(0,.0045)],0,40),(x,0,z)); T.put('brass',rope([(x+.040,.006,z),(x+.056,.012,z),(x+.054,.026,z),(x+.040,.022,z),(x+.036,.010,z)],.0022,16))
top=fill(T,-.435,.045,61,['Do Not Read This','I Told You','Volume Nine of Eight','Silence (Audiobook)','Frogs, Then Princes','Cake: The Trilogy','Spells for the Tired','The Other Half of','Moonlight, Bottled','How to Leave a Room','Ink','Hum'],C1[5:]+C1[:5])
q=max(top[2:-2],key=lambda t:t[2]); q0,q1=(q[0]+q[1])/2,q[2]; ladder(T,(q0+.004,0,.150),(q0+.030,q1+.012,.112),.026,15); folk('reader',(q0-.004,q1,.055),6,.105,'reads')
K=V(.285,.128,.0); hs=np.random.default_rng(2).normal(size=(60,3)); hs=hs/np.linalg.norm(hs,axis=1)[:,None]
def beaten(q,g): d=unit(q-V(0,0,0)); m=np.max(d@hs.T,1); return q*(1-.030*sm(.93,1.0,m))[:,None]
T.put('iron',shell(spline([(0,-.112),(.055,-.106),(.100,-.070),(.121,-.010),(.112,.046),(.094,.072),(.092,.080),(.103,.088),(.108,.094),(.103,.100),(.092,.097),(.084,.084),(.086,.070),(.100,.044),(.108,-.010),(.090,-.064),(.050,-.096),(0,-.100)],90),0,120,beaten),K,tint=lambda p:.9+.5*noise3(p*60,2))
T.put('iron',hoop(.117,.0036,70),K+V(0,.024,0))
for i in range(12): a=i*TAU/12; T.put('iron',ball(.0044,(1,1,.7),10,7),K+V(math.sin(a)*.120,.024,math.cos(a)*.120),(0,math.degrees(a),0))
for i in range(3): a=i*TAU/3+.5; T.put('iron',rope([K+V(math.sin(a)*.070,-.080,math.cos(a)*.070),K+V(math.sin(a)*.090,-.106,math.cos(a)*.090),K+V(math.sin(a)*.094,-.126,math.cos(a)*.094)],lambda t:.013-.004*t+.004*(t>.85),10))
for s in(-1,1): T.put('iron',hoop(.017,.0032,26),K+V(s*.121,.050,0),(90,0,0)); T.put('iron',ball(.0072,(1,1,1),12,8),K+V(s*.112,.064,0))
soup=lambda p:mix(np.outer(.8+.5*noise3(p*45,4),col('a8c05a')),col('e8e08a'),sm(.52,.7,noise3(p*38,8))*.7)
T.put(P,sheet(60,14,lambda u,v:V(math.sin(u*TAU)*.094*v,.070+.0022*math.sin(v*30-u*TAU),math.cos(u*TAU)*.094*v),(0,1,0)),K,tint=soup); g=np.random.default_rng(12)
for i in range(16): a=g.uniform(0,TAU); r=.080*math.sqrt(g.random()); k=g.uniform(.004,.013); T.put(P,ball(k,(1,.75,1),18,10),K+V(math.sin(a)*r,.0695,math.cos(a)*r),tint=flat('d0dc7a',1.1))
for i,(a,c) in enumerate([(1.,'e0793a'),(2.6,'b83a34'),(4.4,'f2ead8')]): T.put(P,ball(.012,(1.3,.6,.9),16,10),K+V(math.sin(a)*.052,.073,math.cos(a)*.052),(10,i*50,14),tint=flat(c))
T.put(P,rope([K+V(.030,.050,0),K+V(-.040,.103,.001),K+V(-.108,.150,.002)],lambda t:.0050-.0014*t,12),tint=long('9a6a40',ax=0))
# the cook's stand is higher than the pot and stands beside it; its legs clear belly and handle
T.put(P,block((.062,.005,.068),.9),(.146,.2365,0),tint=long('8a5a34')); folk('cook',(.146,.239,0),90,.110,'stirs')
for x in(.122,.153):
    for z in(-.028,.028): T.put(P,rope([(x-.002,0,z*1.10),(x,.2345,z)],.0022),tint=long('8a5a34',ax=1))
for z in(-.029,.029): T.put(P,rope([(.121,.060,z*1.02),(.152,.150,z)],.0014),tint=flat('7a4e2e'))
ladder(T,(.132,0,.122),(.138,.243,.0385),.026,14)
book(T,.445,.040,.255,.18,'7a2f38','Stews of the Damned',0); book(T,.488,.036,.228,.17,'c08a3c','Spoons, A to C',3); book(T,.532,.044,.272,.18,'3f5a3a','More Soup: A Sequel',2,lean=0); house(T,L,.625,.120,.200,'37486e','7a2f38','Salt',dcol='4a6e62')

# ------------------------------------------------ 5: books, a hat box with tenants, sweets, one more garden
T,L,G=seg(5)
fill(T,-.655,-.185,71,['Clouds, Alphabetical','The Long Goodnight','Stars I Know Personally','Teapots at War','Gloves & Paws','The Polite Volcano','Leftovers','Unicorns: An Apology','Very Small Kings','Tuesday','Goodbye, Spoon'],C1[2:]+C1[:2])
X=V(.005,0,-.004); rr=.128; hh=.165
def stripes(p): g=(np.arctan2(p[:,0],p[:,2])*22/TAU)%1; return mix(np.outer(.86+.25*noise3(p*40,3),col('5a3a6a')),np.outer(.92+.12*noise3(p*40,6),col('ecdcc0')),(g<.42)*1.0)
T.put(P,lathe([(0,.0005),(rr*.97,.0005),(rr,.004),(rr,hh),(0,hh)],0,176,lambda q,g:q*np.stack([1+.010*np.sin(g*2),1+0*g,1+.010*np.sin(g*3+1)],1)),X,tint=stripes)
T.put(P,lathe([(0,hh+.040),(.06,hh+.0395),(rr*.98,hh+.036),(rr*1.06,hh+.030),(rr*1.075,hh+.022),(rr*1.07,hh-.008),(rr*1.045,hh-.010),(rr*1.02,hh)],40,90),X,tint=grain('6a4680',40,.35)); T.put('amber',hoop(rr*1.076,.0034,90,1.6),X+V(0,hh+.004,0)); T.put('amber',hoop(rr*1.070,.0028,90),X+V(0,hh+.024,0))
for a in(0,90): T.put(P,sheet(40,3,lambda u,v,a=a:(lambda s:V(s*rr*1.02,hh+.0405-.0055*abs(s)**4+.0,(v-.5)*.022))(u*2-1),(0,1,0)),X,(0,a+20,0),tint=flat('d8a03a'))
for s in(-1,1): T.put(P,sheet(26,5,lambda u,v,s=s:(lambda t:V(s*(.004+.046*math.sin(t*math.pi)),.004+.030*math.sin(t*math.pi*2)*.8+.020*math.sin(t*math.pi),(v-.5)*.022))(u),(0,0,1),True),X+V(0,hh+.040,0),(0,20,0),tint=grain('d8a03a',90)); T.put(P,sheet(16,4,lambda u,v,s=s:V(s*.055*u,.004+.012*math.sin(u*3.),(v-.5)*.022*(1+.4*u)+.030*u),(0,1,0),True),X+V(0,hh+.0405,0),(0,20,0),tint=flat('c08a30'))
T.put(P,ball(.0095,(1,.8,1.1),16,10),X+V(0,hh+.047,0),tint=flat('d8a03a')); A=At(T,X); door(A,.0,rr-.0022,.046,.076,'3f6e62',L); folk('lady',(-.052,0,.134),14,.105,'stands')
for a in(-34,34): B=At(T,X,rot(0,a,0)); window(B,0,.052,rr-.0010,.026,.034,L,shut='7a2f38'); 
for a in(-17,17): B=At(T,X,rot(0,a,0)); window(B,0,.112,rr-.0010,.020,.024,L)
chimney(At(T,X),-.070,hh+.030,-.03,1.2); T.put(P,block((.012,.012,.018),1),(.075,.040,.120),tint=flat('a8483c')); T.put(P,rope([(.075,0,.120),(.075,.036,.120)],.0020),tint=flat('6a4028'))
label(At(T,X),'no hats',(0,.092,rr+.0024),.0105,False,'e8c46a',.05); T.put(P,block((.054,.0135,.0024),.8),X+V(0,.0920,rr+.0006),tint=long('6e4428'))
jar(T,G,.215,.040,.054,.120,'humbugs'); g=np.random.default_rng(15)
for k in range(5):
    for i in range(7): a=i*TAU/7+k*.5; r=.031 if i<6 else 0; T.put(P,ball(.0140,(1,.80,1),22,14),(.215+math.sin(a)*r,.018+.0155*k,.040+math.cos(a)*r),tuple(g.uniform(0,360,3)),tint=lambda p,c=['b83a34','37486e','3f6e4a'][(i+k)%3]:mix(np.tile(col('f4ead6'),(len(p),1)),col(c),(np.sin(np.arctan2(p[:,0],p[:,2])*5+p[:,1]*150)>.1)*1.0))
book(T,.300,.036,.215,.16,'2f5a5c','Hush',1); book(T,.340,.034,.180,.15,'a8483c','Mould & Glory',0)
pot(T,.485,-.010,.078,.092,'4a6e7a'); moss(T,.485,-.010,.055,.083,13,9); rosette(T,.462,.086,.022,.034,'8fb07a','c86a5a'); g=np.random.default_rng(17)
for i in range(11): # a fern
    a=i*2.4; l=g.uniform(.10,.15); pts=[V(.490,.082,-.020)+V(math.sin(a)*l*t*.85,l*(1.5*t-1.05*t*t),math.cos(a)*l*t*.60) for t in np.linspace(0,1,14)]; T.put(P,rope(pts,lambda t:.0013*(1-.6*t)),tint=flat('5f7f3c'))
    for j in range(2,14):
        d=unit(pts[j]-pts[j-1]); s=unit(np.cross(d,V(0,1,0))); w=.021*math.sin(j/14*math.pi)**.7+.003
        for q in(-1,1): T.put(P,ball(1.,(1,1,1),8,6),pts[j]+s*q*w*.5,np.stack([s*q,np.cross(d,s*q),d],1) if np.linalg.det(np.stack([s*q,np.cross(d,s*q),d],1))>0 else np.stack([s*q,-np.cross(d,s*q),d],1),(w*.52,.0010,.0034),tint=flat('6f9a4a',.8+.035*j))

# ------------------------------------------------ the mantel: four books in the space of the old ones
SEG=9; T=Hero('mantel_books'); k=1/.8; S=np.array([[1.,0,0],[0,1.,0],[0,0,1.]])
for i,(w,h,c,t,s) in enumerate([(.034,.225,'6a3f6e','Sparks I Have Known',0),(.028,.200,'c08a3c','Ash',3),(.040,.236,'2f5a5c','Chimneys & Regrets',2),(.030,.212,'3f5a3a','The Previous Tenant',1)]): x=-.075+[0,.0325,.068,.1045][i]; book(T,x*k,w*k,h*k,.150*k,c,t,s,zf=.075*k)
book(T,leans(.0445*k,.036*k,.205*k,6),.036*k,.205*k,.150*k,'a8483c','Fire, for Guests',0,lean=6,zf=.075*k)

# ------------------------------------------------ who lives here; made large, their nodes shrink them
def who(n,cap,coat,pose,seed): H=Hero('folk_'+n,group='f_'+n,seen=False); mouse(H,cap,coat,pose,seed); return H
who('host',None,'e8d0b8','wave',2); who('keeper',None,'d8a03a','wave',4); who('post','driver','b83a34','drive',6); who('lady','straw','8a5a80','wave',8); who('straw','straw','3f6e62','drive',5); H=who('nap','night','8a5a80','drive',7); H=who('reader',None,'37486e','drive',9)
for s in(-1,1): H.put(P,block((.150,.200,.012),.8),(s*.076,.290,.255),(-28,s*-14,0),tint=flat('7a2f38')); H.put(P,block((.138,.186,.016),.8),(s*.072,.297,.244),(-28,s*-14,0),tint=flat('f0e4c6'))
for s in(-1,1): H.put('brass',hoop(.030,.0045,24),(s*.045,.470,.155),(80,0,0))
H=who('cook',None,'efe2d0','drive',11); H.put(P,lathe([(0,.0),(.075,.0),(.080,.02),(.076,.06),(.105,.09),(.112,.125),(.085,.155),(0,.165)],40,40,lambda q,g:q*np.stack([1+.06*np.sin(g*7)*sm(.05,.1,q[:,1]),1+0*g,1+.06*np.sin(g*7)*sm(.05,.1,q[:,1])],1)),(0,.530,0),(-6,0,5),tint=flat('f8f4ea'))
place('props/fireplace','Visual/Books','mantel_books',stay=True)
Hero.all[:]=[h for h in Hero.all if h.parts]
json.dump(dict(labels=LABELS,folk=FOLK),open(os.path.join(D,'out','shelf_labels.json'),'w')); finish('shelf')
