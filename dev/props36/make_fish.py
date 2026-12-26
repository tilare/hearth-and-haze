# Everybody who may live in the aquarium. Natural bodies, not cartoons: a hint of character in the set of an eye or a jaw, no more.
# The nose points along -Z, up is +Y, meters as on the hook; fishing/catches/*.tres says how much smaller they swim.
# COLOR.a: in the skin .5 plain, below it shines, above it is wet; in the fins how dense a place is (fishing/fish.gdshader, fin.gdshader).
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
import fish_looks
from sdf import *
exec(open(os.path.join(HERE,'dye.py')).read())
WHO=os.environ.get('WHO','').split(',') if os.environ.get('WHO') else None
def c(h): return dye('fish_ordinary',h)
def blend(a,b,t): return mix(np.atleast_2d(a),np.atleast_2d(b),t)
def curve(P,n=200):
    P=np.array(P,float); return spline(P,n)
class Body:
    # knots: z, top, bottom, half the width. n: 2 is an ellipse, more is fuller
    def __init__(s,K,n=2.1): Q=curve(K,400); o=np.argsort(Q[:,0]); s.Q=Q[o]; s.n=n; s.z0,s.z1=s.Q[0,0],s.Q[-1,0]
    def at(s,z): return [np.interp(z,s.Q[:,0],s.Q[:,i]) for i in(1,2,3)]
    def top(s,z): return s.at(z)[0]
    def bot(s,z): return s.at(z)[1]
    def side(s,z,y): t,b,w=s.at(z); k=np.clip(np.abs(y-(t+b)/2)/((t-b)/2),0,1); return w*(1-k**s.n)**(1/s.n)
    def level(s,p): t,b,w=s.at(p[:,2]); return (p[:,1]-(t+b)/2)/np.maximum((t-b)/2,1e-4)
    def f(s,p):
        z=np.clip(p[:,2],s.z0,s.z1); t,b,w=s.at(z); h=np.maximum((t-b)/2,.002); w=np.maximum(w,.002); q=((np.abs(p[:,0])/w)**s.n+(np.abs(p[:,1]-(t+b)/2)/h)**s.n+1e-12)**(1/s.n); r=(q-1)*np.minimum(w,h); d=np.abs(p[:,2]-z); return np.where(d>0,np.hypot(np.maximum(r,0),d),r)
def ring(o,R,r):
    o=V(*o)
    def f(p): q=p-o; return np.hypot(np.hypot(q[:,1],q[:,2])-R,q[:,0])-r
    return mirror(f)
def gauss(d,s): return np.exp(-(d/s)**2)
def gill(z,y,R,s=.0022,deep=.0024,tall=1.25):
    # the edge of the gill cover: raised before it, a crease behind it
    def g(p): d=np.hypot((p[:,1]-y)/tall,p[:,2]-z)-R; on=sm(z,z+R*.35,p[:,2])*sm(1.05,.70,np.abs(p[:,1]-y)/(R*tall)); return on*(gauss(d+s*1.1,s*1.6)*deep*.55-gauss(d-s*.4,s)*deep)
    return g
def eye(T,m_,B,z,y,r,iris='c99a3a',out=.42,ahead=.12,pupil=.46,ring_='2a1c14',white='e9e2d2'):
    # placed on both sides; the pupil looks a little ahead
    m=m_.replace('fish_','eye_'); x=float(B.side(z,y))-r*(1-out); q=ball(r,(1,1,1),36,28)
    def tint(p): a=np.arccos(np.clip(p[:,1]/r,-1,1)); g=.75+.5*noise3(np.column_stack([np.arctan2(p[:,0],p[:,2])*6,a*2,a*0]),3); C=np.tile(c('07060a'),(len(p),1)); C=blend(C,c(iris)*g[:,None],sm(pupil-.03,pupil+.03,a)); C=blend(C,c(ring_),sm(.80,.92,a)); return blend(C,c(white),sm(1.02,1.12,a))
    q.extra=np.full(len(q.v),.85)
    for s in(1,-1): T.put(m,q,(s*x,y,z),rot(0,s*ahead*57.3,0)@rot(0,0,-s*90),tint=tint)
    return x
def socket(f,x,y,z,r,lid=.0022,brow=0.):
    # a rim of skin around the eye; brow lowers it a little at the front (1) or the back (-1)
    f=cut(.0025,f,mirror(ell((x,y,z),r*1.02))); f=join(.0035,f,ring((x+r*.12,y,z),r*1.04,lid))
    if brow: f=join(.004,f,mirror(chain([(x+r*.42,y+r*(.92-.30*max(brow,0)),z-r*.85),(x+r*.62,y+r*1.02,z),(x+r*.38,y+r*(.92+.30*min(brow,0)),z+r*.9)],[lid*.9,lid*1.3,lid*.8],6)))
    return f
def mouth(f,z0,z1,y0,y1,w,gape=.0013,lips=.0016,s=.0030):
    # a line from the tip of the snout (z0,y0) back to the corner (z1,y1), with lips on both sides of it
    def line(p): t=np.clip((p[:,2]-z0)/(z1-z0),0,1); return y0+(y1-y0)*t**1.6,sm(z1+.004,z1-.004,p[:,2])
    def g(p): l,on=line(p); d=np.abs(p[:,1]-l); return on*(gauss(d-s,s*.8)*lips-gauss(d,s*.42+gape*.4)*(lips*1.5+gape*2))
    return push(f,g)
def fin(root,tip,rays,color,dense=(.80,.36),bow=(0,0),ripple=.003,scallop=.07,nv=12,to=None,ray=.30,fold=1.5,per=6,cutout=None):
    # a sheet from the root to the tip line, both given as z,y; rays run along it, the skin between them is thinner and shorter
    nu=max(int(rays*per),12); R,E=curve(root,nu),curve(tip,nu); bow=np.array(bow,float)
    def f(u,v):
        i=int(round(u*nu)); s=abs(math.sin(math.pi*u*rays))**.8; k=v*(1-scallop*s*v); q=R[i]+(E[i]-R[i])*k+bow*4*k*(1-k); x=ripple*math.sin(u*TAU*fold+v*2)*v**1.4+.0007*math.cos(TAU*u*rays)*(1-v*.5); p=(x,q[1],q[0]); return to(p) if to else p
    q=sheet(nu,nv,f,(1,0,0)); U,W=[a.ravel() for a in np.meshgrid(np.arange(nu+1)/nu,np.arange(nv+1)/nv,indexing='ij')]; r=np.abs(np.cos(math.pi*U*rays))**6
    C=color(U,W,r) if callable(color) else np.tile(c(color),(len(U),1)); q.tint_=C*(1-ray*r*(1-.5*W))[:,None]; q.extra=np.clip(dense[0]+(dense[1]-dense[0])*W+.30*r*(1-W*.55),.12,.85)
    if cutout is not None: q.extra=np.where(cutout(U,W),.1,q.extra)
    return q
def side_fin(at,yaw,pitch,roll,s):
    # a fin at the side: drawn as if on the back (root along z, up is outward), then laid out to one side
    M=rot(pitch,yaw,0)@rot(0,0,-roll); o=V(*at)
    def to(p): q=M@V(*p)+o; return (q[0]*s,q[1],q[2])
    return to
def put(T,m,q): T.put(m,q,tint=q.tint_)
def two(h1,h2,k=(0,1)): return lambda U,W,r:blend(c(h1),c(h2),sm(k[0],k[1],W))
def plates(p,seed=3):
    # how far a point is from the seam between two plates (0 on it), in units of their size
    c0=np.floor(p); a=np.full(len(p),9.); b=np.full(len(p),9.)
    for i in range(27):
        q=c0+V(i%3-1,i//3%3-1,i//9-1); h=np.stack([np.modf(np.abs(np.sin(q@V(127.1+k*57,311.7-k*31,74.7+k*91)+seed)*43758.5453))[0] for k in range(3)],1); d=np.linalg.norm(q+.15+.7*h-p,axis=1); b=np.where(d<a,a,np.minimum(b,d)); a=np.minimum(a,d)
    return b-a
def spots(p,s,seed,lo,hi): return sm(lo,hi,noise3(p/s,seed))
def done(T,node,nose,scene=None): place('fishing/models/%s'%node,'Model',T.name,at=None,stay=True); NOSES[node]=nose
NOSES={}

def ordinary():
    T=Hero('ordinary_fish_model'); S,F='fish_ordinary','fin_ordinary'
    B=Body([(-.125,.004,-.006,.004),(-.112,.016,-.018,.014),(-.085,.034,-.034,.026),(-.045,.052,-.050,.035),(.005,.057,-.055,.036),(.055,.042,-.043,.026),(.100,.022,-.024,.013),(.130,.015,-.017,.007),(.142,.017,-.019,.004)])
    f=push(B.f,gill(-.082,-.002,.030)); f=mouth(f,-.128,-.106,-.006,-.012,.02); x=float(B.side(-.090,.012))-.0078*.58; f=socket(f,x,.012,-.090,.0078,.0016)
    def tint(p): k=B.level(p); n=noise3(p*60,2); C=blend(c('e9dfc6'),c('b3a878'),sm(-.75,-.1,k)); C=blend(C,c('6d7448'),sm(.05,.75,k+.18*(n-.5))); C=blend(C,c('474d33'),sm(.75,1.,k)); C=blend(C,c('c98f5e'),.35*sm(-.085,-.120,p[:,2])*sm(.3,-.6,k)); return C*(.92+.16*noise3(p*220,5))[:,None]
    T.put(S,skin(f,(-.045,-.066,-.135),(.045,.066,.150),.0021,4),tint=tint); eye(T,S,B,-.090,.012,.0078,'e0c070',.46,pupil=.40)          # wide open: it did not see this coming
    q=two('7d7a4c','b0683c',(0,.8)); put(T,F,fin([(-.030,.050),(.010,.053),(.052,.038)],[(-.012,.088),(.030,.084),(.072,.050)],11,q,bow=(-.006,.004)))
    put(T,F,fin([(.134,-.015),(.140,0),(.134,.013)],[(.205,-.058),(.176,-.018),(.170,0),(.176,.016),(.205,.056)],16,q,scallop=.04)); put(T,F,fin([(.050,-.040),(.092,-.024)],[(.072,-.070),(.104,-.040)],7,two('b0683c','c4502e'),bow=(0,-.003)))
    for s in(1,-1):
        put(T,F,fin([(-.006,0),(.006,0)],[(.026,.036),(.040,.012)],8,two('b0683c','c98a4e'),(.7,.3),to=side_fin((.028,-.022,-.052),12,0,62,s),per=5,nv=8)); put(T,F,fin([(-.008,0),(.008,0)],[(.012,.030),(.030,.018)],6,two('b0683c','c4502e'),to=side_fin((.010,-.048,.012),0,0,158,s),per=5,nv=8))
    done(T,'ordinary_fish',.128)
def goldfish():
    T=Hero('goldfish_model'); S,F='fish_gold','fin_gold'
    B=Body([(-.090,.004,-.008,.005),(-.078,.018,-.022,.019),(-.055,.036,-.038,.033),(-.020,.056,-.054,.044),(.020,.052,-.056,.043),(.052,.032,-.036,.026),(.076,.018,-.018,.012),(.086,.015,-.014,.006)],2.2)
    f=push(B.f,gill(-.052,-.004,.024)); f=mouth(f,-.094,-.080,-.008,-.012,.02,s=.0028); x=float(B.side(-.060,.010))-.0090*.45; f=socket(f,x,.010,-.060,.0090,.0018)
    def tint(p): k=B.level(p); n=spots(p,.045,7,.52,.64); C=blend(c('ffd98a'),c('f08a26'),sm(-.7,.0,k)); C=blend(C,c('d65f1c'),sm(.3,1.,k)); C=blend(C,c('fdf0dc'),.9*n*sm(.8,-.2,k)); return C*(.94+.12*noise3(p*200,5))[:,None]
    T.put(S,skin(f,(-.055,-.066,-.102),(.055,.066,.094),.0020,4),tint=tint); eye(T,S,B,-.060,.010,.0090,'e8b04a',.55,ahead=.0,pupil=.40)          # both eyes look nowhere in particular
    q=two('ef8a2a','ffd9a0'); put(T,F,fin([(-.030,.050),(.004,.053),(.044,.036)],[(-.008,.112),(.044,.108),(.088,.062)],13,q,(.75,.22),bow=(-.010,.006),ripple=.007,nv=16))
    # a veil in four sheets
    for s in(1,-1):
        put(T,F,fin([(.076,.000),(.080,.012)],[(.196,-.010),(.206,.042),(.166,.084)],15,q,(.80,.16),bow=(.012,.016),ripple=.013,scallop=.12,nv=22,fold=2.,to=lambda p,s=s:(p[0]+s*(.003+.26*max(p[2]-.076,0)),p[1],p[2])))
        put(T,F,fin([(.080,-.012),(.076,.000)],[(.170,-.092),(.214,-.060),(.200,-.012)],15,q,(.80,.16),bow=(.010,-.012),ripple=.013,scallop=.12,nv=22,fold=2.,to=lambda p,s=s:(p[0]+s*(.003+.20*max(p[2]-.076,0)),p[1],p[2])))
        put(T,F,fin([(-.007,0),(.007,0)],[(.034,.046),(.054,.012)],8,q,(.7,.2),to=side_fin((.036,-.020,-.034),14,0,64,s),per=5,nv=10,ripple=.004)); put(T,F,fin([(-.007,0),(.009,0)],[(.024,.042),(.048,.022)],7,q,(.7,.2),to=side_fin((.012,-.050,.004),0,0,156,s),per=5,nv=10,ripple=.004))
        put(T,F,fin([(.034,-.044),(.058,-.028)],[(.074,-.078),(.090,-.050)],7,q,(.7,.2),nv=10,to=lambda p,s=s:(p[0]+s*.006,p[1],p[2])))
    done(T,'goldfish',.094)
def minnow():
    T=Hero('puddle_minnow_model'); S,F='fish_minnow','fin_minnow'
    B=Body([(-.066,.003,-.007,.003),(-.058,.008,-.013,.007),(-.042,.013,-.018,.010),(-.015,.018,-.020,.012),(.015,.016,-.018,.010),(.045,.009,-.010,.006),(.060,.006,-.007,.003),(.066,.007,-.008,.002)])
    f=join(.004,push(B.f,gill(-.044,-.002,.013,.0011,.0012)),chain([(0,-.0075,-.050),(0,-.0060,-.066),(0,-.0035,-.0705)],[.0058,.0042,.0026],6))          # the chin arrives first
    f=mouth(f,-.071,-.056,-.0005,-.0075,.010,.0006,.0006,.0013); x=float(B.side(-.050,.003))-.0040*.5; f=socket(f,x,.003,-.050,.0040,.0008,.7)
    def tint(p): k=B.level(p); b=gauss(k-.12,.20); C=blend(c('eef0ea'),c('9fb8bc'),sm(-.3,.05,k)); C=blend(C,c('4f6f78'),sm(.3,.8,k)); C=blend(C,c('2f6fae'),b*sm(-.052,-.03,p[:,2])); return C*(.93+.14*noise3(p*350,5))[:,None]
    T.put(S,skin(f,(-.018,-.026,-.076),(.018,.024,.070),.00115,4),tint=tint); eye(T,S,B,-.050,.003,.0040,'d8d2a0',.5,pupil=.42)
    q=two('7f9aa0','c9d6d0'); put(T,F,fin([(-.002,.015),(.018,.014)],[(.010,.034),(.026,.022)],7,q,(.7,.3),nv=8,ripple=.001)); put(T,F,fin([(.062,-.007),(.065,0),(.062,.006)],[(.094,-.022),(.082,-.006),(.080,0),(.082,.006),(.094,.021)],12,q,(.7,.3),nv=8,ripple=.001,scallop=.03)); put(T,F,fin([(.020,-.016),(.038,-.011)],[(.030,-.030),(.042,-.018)],6,q,(.7,.3),nv=8,ripple=.001))
    for s in(1,-1): put(T,F,fin([(-.003,0),(.003,0)],[(.012,.013),(.018,.004)],6,q,(.6,.25),to=side_fin((.009,-.008,-.030),12,0,60,s),per=4,nv=6,ripple=.001)); put(T,F,fin([(-.003,0),(.003,0)],[(.006,.012),(.012,.007)],5,q,(.6,.25),to=side_fin((.004,-.018,-.002),0,0,158,s),per=4,nv=6,ripple=.001))
    done(T,'puddle_minnow',.0725)
def moonfish():
    T=Hero('moonfish_model'); S,F='fish_moon','fin_moon'
    B=Body([(-.150,-.002,-.018,.007),(-.138,.030,-.044,.022),(-.105,.080,-.084,.038),(-.055,.122,-.120,.046),(.000,.134,-.132,.046),(.055,.122,-.120,.038),(.095,.098,-.098,.024),(.116,.080,-.080,.012),(.122,.076,-.076,.006)],2.15)
    pits=[(-.020,.070,.026),(.048,.028,.032),(.010,-.060,.022),(.066,-.050,.018),(-.050,-.030,.013),(.030,.092,.014),(-.062,.066,.012),(.078,.072,.012),(-.010,.010,.011),(.036,-.094,.013),(-.040,-.082,.015)]
    def craters(p):
        o=0
        for i,(z,y,r) in enumerate(pits):
            d=np.hypot(p[:,2]-z,p[:,1]-y)/r; w=sm(.004,.012,np.abs(p[:,0])); o=o+w*r*(-.13*sm(1.05,.45,d)+.050*gauss(d-1.10,.24))
        return o
    f=push(push(B.f,craters),gill(-.098,-.012,.030,.0026,.0024)); f=mouth(f,-.156,-.134,-.012,-.026,.02,.0012,.0022,.0036); x=float(B.side(-.112,.022))-.0105*.55; f=socket(f,x,.022,-.112,.0105,.0024,1.)
    def tint(p):
        n=noise3(p*22,3); C=blend(c('cfd3dc'),c('f4efe0'),sm(.3,.7,n)); C=blend(C,c('b3b8c8'),.8*sm(.50,.64,noise3(p*V(1,13,13),12))); d=np.min([np.hypot(p[:,2]-z,p[:,1]-y)/r for z,y,r in pits],0); C=blend(C,c('a2a8bb'),.75*sm(1.0,.6,d)); r=np.hypot(p[:,1]/.134,p[:,2]/.14); C=blend(C,c('8b93b0'),.55*sm(.72,1.0,r)); return C*(.93+.14*noise3(p*130,5))[:,None]
    q=skin(f,(-.058,-.145,-.163),(.058,.147,.130),.0030,4); d=np.min([np.hypot(q.v[:,2]-z,q.v[:,1]-y)/r for z,y,r in pits],0); r=np.hypot(q.v[:,1]/.134,q.v[:,2]/.14); q.extra=.5-.34*sm(1.,.35,r)*(.55+.45*sm(.7,1.05,d)); T.put(S,q,tint=tint); eye(T,S,B,-.112,.022,.0105,'b9bfd6',.38,pupil=.44)
    g=two('b9bfd0','e9e6da'); put(T,F,fin([(.040,.118),(.066,.112),(.094,.092)],[(.092,.226),(.112,.222),(.122,.170)],10,g,(.85,.45),bow=(-.008,0),ripple=.005,nv=16)); put(T,F,fin([(.094,-.090),(.066,-.110),(.040,-.116)],[(.122,-.168),(.112,-.220),(.092,-.224)],10,g,(.85,.45),bow=(-.008,0),ripple=.005,nv=16))
    put(T,F,fin([(.114,-.074),(.121,0),(.114,.074)],[(.140,-.086),(.158,-.040),(.162,0),(.158,.040),(.140,.086)],15,g,(.85,.5),scallop=.20,ripple=.004,nv=8))
    for s in(1,-1): put(T,F,fin([(-.012,0),(.012,0)],[(.004,.030),(.026,.040),(.044,.022)],9,g,(.75,.3),to=side_fin((.044,-.014,-.052),12,0,58,s),per=5,nv=8))
    done(T,'moonfish',.157)
def koi():
    T=Hero('ember_koi_model'); S,F='fish_koi','fin_koi'
    B=Body([(-.172,.002,-.010,.007),(-.160,.014,-.022,.020),(-.130,.030,-.034,.034),(-.080,.044,-.046,.043),(-.020,.049,-.050,.044),(.050,.041,-.042,.034),(.110,.025,-.027,.019),(.155,.016,-.018,.009),(.172,.018,-.020,.005)],2.3)
    f=push(B.f,gill(-.120,-.004,.030)); f=mouth(f,-.176,-.156,-.010,-.017,.03,.0012,.0020,.0034); x=float(B.side(-.138,.008))-.0072*.55; f=socket(f,x,.008,-.138,.0072,.0017)
    f=join(.003,f,mirror(chain([(.015,-.014,-.160),(.022,-.022,-.166),(.025,-.033,-.160)],[.0022,.0016,.0008],6)))          # barbels
    def cracks(p):
        # where cooled skin has split: narrow lines between plates, most of them along the sides
        q=p*V(46,46,34)+.45*np.stack([noise3(p*70,i) for i in(1,2,3)],1); k=B.level(p); return sm(.13,.02,plates(q))*sm(.34,.56,noise3(p*20,6))*sm(-.150,-.095,p[:,2])*sm(1.05,.55,np.abs(k-.05))
    def tint(p): k=B.level(p); n=noise3(p*26,8); C=blend(c('5a2f24'),c('35272b'),sm(-.8,-.1,k+.3*(n-.5))); C=blend(C,c('211b24'),sm(.2,.9,k)); C=blend(C,c('b8502a'),.75*spots(p,.05,13,.56,.66)*sm(-.2,.5,k)); C=blend(C,c('c9663a'),.6*sm(-.145,-.172,p[:,2])); C=blend(C,c('ff8a30'),cracks(p)); return C*(.92+.16*noise3(p*170,5))[:,None]
    q=skin(f,(-.054,-.060,-.182),(.054,.058,.180),.0018,4); q.extra=.5-.40*cracks(q.v); T.put(S,q,tint=tint); eye(T,S,B,-.138,.008,.0072,'ffb648',.45,pupil=.42)
    fire=lambda U,W,r:blend(blend(c('3a2226'),c('d8481c'),sm(.05,.50,W)),c('ffc45a'),sm(.50,1.,W)); fl=dict(ripple=.006,nv=18,scallop=.30,ray=.15)
    put(T,F,fin([(-.045,.045),(.000,.047),(.060,.036)],[(-.012,.092),(.048,.094),(.100,.058)],10,fire,(.85,.30),bow=(-.006,.004),**fl)); put(T,F,fin([(.166,-.018),(.172,0),(.166,.016)],[(.262,-.074),(.232,-.026),(.218,0),(.232,.024),(.262,.072)],13,fire,(.85,.28),**{**fl,'nv':22})); put(T,F,fin([(.070,-.036),(.112,-.024)],[(.112,-.076),(.142,-.046)],6,fire,(.85,.30),**fl))
    for s in(1,-1): put(T,F,fin([(-.008,0),(.008,0)],[(.026,.052),(.052,.044),(.060,.012)],8,fire,(.85,.30),to=side_fin((.035,-.026,-.086),12,0,66,s),**fl)); put(T,F,fin([(-.008,0),(.008,0)],[(.022,.036),(.042,.018)],6,fire,(.85,.30),to=side_fin((.014,-.046,.004),0,0,156,s),**fl))
    done(T,'ember_koi',.177)
def char():
    T=Hero('frost_char_model'); S,F='fish_frost','fin_frost'
    B=Body([(-.150,.004,-.007,.006),(-.136,.016,-.018,.015),(-.105,.028,-.029,.024),(-.055,.037,-.037,.029),(.000,.038,-.038,.028),(.060,.028,-.029,.019),(.105,.017,-.018,.011),(.135,.012,-.013,.006),(.146,.014,-.015,.004)])
    # a chip is missing from the back, just as it says
    chip=ell((.004,.040,.034),(.013,.0085,.011),(0,30,24))
    f=push(B.f,gill(-.100,-.002,.024)); f=mouth(f,-.153,-.116,-.004,-.013,.02,.0010,.0014,.0028); x=float(B.side(-.120,.008))-.0068*.55; f=socket(f,x,.008,-.120,.0068,.0015); f=cut(.0006,f,chip)
    def fern(p):
        # frost flowers, as on a window
        a=np.abs((p[:,2]*42+np.abs(p[:,1])*30)%1-.5)*2; b=np.abs((p[:,2]*150-np.abs(p[:,1]-.004)*120)%1-.5)*2; return np.maximum(sm(.16,.02,a),.55*sm(.25,.05,b)*sm(.75,.2,a))*sm(-.095,-.05,p[:,2])
    def tint(p): k=B.level(p); C=blend(c('f2f8f8'),c('b4dbe6'),sm(-.8,-.1,k)); C=blend(C,c('6fa9c4'),sm(.0,.9,k)); C=blend(C,c('f4fbff'),.65*fern(p)); C=blend(C,c('f6fcff'),.8*spots(p,.0095,6,.70,.78)*sm(-.3,.1,k)); C=blend(C,c('dff6ff'),sm(.0015,-.0005,np.abs(chip(p))-.0012)); return C
    q=skin(f,(-.036,-.050,-.160),(.036,.050,.155),.0020,4); q.extra=.5-.25*fern(q.v); T.put(S,q,tint=tint); eye(T,S,B,-.120,.008,.0068,'9cc4d8',.45,pupil=.40,ring_='28465a',white='dfeef4')
    ice=two('7fb4cc','eefaff'); k=dict(ripple=.0015,scallop=.24,ray=-.25)
    put(T,F,fin([(-.030,.034),(.000,.036),(.022,.033)],[(-.022,.078),(.022,.072),(.046,.044)],9,ice,(.85,.40),cutout=lambda U,W:(W>.62+.9*np.abs(U-.66))&(np.abs(U-.66)<.2),nv=20,**k)); put(T,F,fin([(.078,.022),(.092,.018)],[(.100,.036),(.110,.026)],4,ice,(.85,.5),nv=6,**k)); put(T,F,fin([(.140,-.013),(.145,0),(.140,.012)],[(.208,-.050),(.182,-.016),(.178,0),(.182,.016),(.208,.050)],14,ice,(.85,.36),nv=14,**k)); put(T,F,fin([(.050,-.028),(.080,-.021)],[(.076,-.058),(.094,-.034)],7,ice,(.85,.40),nv=10,**k))
    for s in(1,-1): put(T,F,fin([(-.006,0),(.006,0)],[(.024,.034),(.036,.010)],7,ice,(.8,.36),to=side_fin((.022,-.020,-.074),12,0,60,s),nv=10,**k)); put(T,F,fin([(-.006,0),(.006,0)],[(.014,.028),(.030,.014)],6,ice,(.8,.36),to=side_fin((.008,-.035,.006),0,0,156,s),nv=8,**k))
    done(T,'frost_char',.154)
def eel():
    T=Hero('storm_eel_model'); S,F='fish_eel','fin_eel'
    B=Body([(-.290,.004,-.006,.005),(-.278,.012,-.013,.011),(-.250,.019,-.019,.016),(-.205,.021,-.022,.017),(-.100,.021,-.022,.0165),(.050,.018,-.019,.014),(.180,.012,-.013,.009),(.270,.006,-.007,.004),(.300,.003,-.003,.0015)])
    f=push(B.f,gill(-.236,-.004,.013,.0014,.0016)); f=mouth(f,-.293,-.262,-.001,-.007,.02,.0008,.0012,.0022); x=float(B.side(-.268,.0055))-.0048*.5; f=socket(f,x,.0055,-.268,.0048,.0013,.8)
    f=join(.002,f,mirror(chain([(.004,.006,-.286),(.006,.011,-.293)],[.0018,.0012])))          # nostrils like little horns
    def line(p): # a row of lights along the side, that breaks up toward the tail
        y=.0015+.0012*np.sin(p[:,2]*60); b=gauss(p[:,1]-y,.0017); s=.35+.65*sm(.35,.65,np.sin(p[:,2]*TAU/.022)*.5+.5); return b*s*sm(-.250,-.225,p[:,2])*sm(.300,.20,p[:,2])
    def tint(p): k=B.level(p); n=noise3(p*40,3); C=blend(c('8c94a8'),c('33405f'),sm(-.9,-.25,k+.3*(n-.5))); C=blend(C,c('1a2138'),sm(-.1,.7,k)); C=blend(C,c('4b5b86'),.6*spots(p*V(1,1,.45),.012,5,.62,.74)); C=blend(C,c('bfe6ff'),line(p)); return C
    q=skin(f,(-.026,-.030,-.300),(.026,.028,.306),.0019,4); q.extra=.5-.40*line(q.v); T.put(S,q,tint=tint); eye(T,S,B,-.268,.0055,.0048,'e6d27a',.5,pupil=.38)
    g=two('27304c','6f86c0'); z=np.linspace(-.170,.285,9); z2=np.linspace(-.050,.285,8); h=lambda a:.030*math.sin(min(a*3.2,1)*math.pi/2)*(1-.45*a)
    put(T,F,fin([(q,float(B.top(q))-.003) for q in z],[(q+.012,float(B.top(q))+h((q+.170)/.455)) for q in z],46,g,(.80,.34),ripple=.0025,fold=5,nv=7,per=5,scallop=.10)); put(T,F,fin([(q,float(B.bot(q))+.003) for q in z2],[(q+.012,float(B.bot(q))-.7*h((q+.050)/.335)) for q in z2],34,g,(.80,.34),ripple=.0025,fold=4,nv=6,per=5,scallop=.10)); put(T,F,fin([(.284,-.004),(.298,0),(.284,.004)],[(.300,-.022),(.330,0),(.300,.022)],9,g,(.8,.34),nv=7))
    for s in(1,-1): put(T,F,fin([(-.005,0),(.005,0)],[(.010,.022),(.026,.014)],7,g,(.75,.3),to=side_fin((.015,-.006,-.216),14,0,64,s),per=5,nv=7,ripple=.0015))
    done(T,'storm_eel',.295)
def ray():
    T=Hero('mist_ray_model'); S,F='fish_ray','fin_ray'; W,A,Z=.205,.125,.135          # half the span, how far ahead and behind the middle
    def edge(x):          # front and back outline of the wings at |x|
        a=np.clip(np.abs(x)/W,0,1); return .030-A*(1-a**1.55)*(.72+.28*np.cos(a*math.pi*.5)),.030+Z*.70*(1-a**2.2)*(1-.25*np.sin(a*math.pi))
    def thick(p): b,e=edge(p[:,0]); m=(b+e)/2; h=np.maximum((e-b)/2,.0015); r=np.clip(1-((p[:,2]-m)/h)**2,-1,1); a=np.abs(p[:,0])/W; return (.0030+.0145*np.exp(-(a/.34)**2)+.0055*(1-a))*np.sign(r)*np.sqrt(np.abs(r))-.0012
    wing=lambda p:(np.abs(p[:,1]+.030*(np.abs(p[:,0])/W)**2-.003)-thick(p))*.62
    f=join(.022,wing,ell((0,.004,-.012),(.030,.018,.076))); f=join(.010,f,mirror(ell((.024,.017,-.050),(.011,.010,.016)))); f=join(.012,f,chain([(0,.004,.080),(0,.004,.125),(0,.003,.180)],[.010,.0055,.0026],8))
    f=push(f,lambda p:-.0012*sum(gauss(p[:,2]+.030-i*.011,.0016) for i in range(5))*gauss(np.abs(p[:,0])-.030,.012)*(p[:,1]<0)-.0022*gauss(np.hypot(np.abs(p[:,0])-.027,p[:,2]+.026),.005)*(p[:,1]>0)); smile=lambda p:np.abs(p[:,2]+.070-.9*p[:,0]**2/.02)-.0011; f=cut(.001,f,lambda p:np.maximum(np.maximum(smile(p),np.abs(p[:,0])-.020),p[:,1]+.004))
    x,y,z,r=.0290,.0205,-.056,.0058; f=join(.0025,cut(.002,f,mirror(ell((x,y,z),r*1.02))),mirror(chain([(x+.001,y+.0052,z-.006),(x+.003,y+.0062,z),(x+.001,y+.0052,z+.006)],[.0014,.0022,.0014],5)))          # half shut
    def tint(p): a=np.abs(p[:,0])/W; up=sm(-.004,.006,p[:,1]+.030*a*a); n=noise3(p*24,3); C=blend(c('eef1f2'),c('8fa3b4'),up); C=blend(C,c('6f8499'),up*sm(.35,.7,n)*.7); C=blend(C,c('eaf2f6'),up*.85*spots(p,.017,8,.66,.74)); return blend(C,c('d5e0e8'),sm(.55,1.,a)*.7)
    T.put(S,skin(f,(-.215,-.045,-.110),(.215,.040,.190),.0032,4),tint=tint)
    q=ball(r,(1,1,1),28,20); q.extra=np.full(len(q.v),.85); d=lambda p:blend(blend(c('08080c'),c('c9d2d8'),sm(.40,.46,np.arccos(np.clip(p[:,1]/r,-1,1)))),c('38434f'),sm(.80,.95,np.arccos(np.clip(p[:,1]/r,-1,1))))
    for s in(1,-1): T.put('eye_ray',q,(s*x,y,z),rot(0,s*14,0)@rot(0,0,-s*72),tint=d)
    # the hem of the wings is already weather
    m=two('b4c4d0','f4f8fa'); low=lambda x:-.030*(abs(x)/W)**2+.003
    for s in(1,-1):
        xs=np.linspace(.030,W*.97,9); a=[(q,float(edge(q)[1])-.010) for q in xs]; b=[(q+.026+.030*q/W,float(edge(q)[1])+.052+.016*math.sin(q*60)) for q in xs]; put(T,F,fin(a,b,20,m,(.70,.12),ripple=.006,scallop=.25,nv=14,per=4,to=lambda p,s=s:(s*p[2],low(p[2])+p[0],p[1])))
        a=[(q,float(edge(q)[0])+.008) for q in xs]; b=[(q+.020+.020*q/W,float(edge(q)[0])-.016-.012*math.sin(q*48)) for q in xs]; put(T,F,fin(a,b,18,m,(.70,.12),ripple=.004,scallop=.2,nv=8,per=4,to=lambda p,s=s:(s*p[2],low(p[2])+p[0],p[1])))
    put(T,F,fin([(.110,.008),(.130,.007)],[(.134,.026),(.146,.014)],5,m,(.8,.2),nv=6)); tail=curve([(0,.003,.176),(.004,.002,.240),(-.003,.004,.310),(.002,.002,.370)],40); T.put(S,rope(tail,lambda t:.0026*(1-t)+.0006),tint=lambda p:blend(c('8fa3b4'),c('f4f8fa'),sm(.2,.37,p[:,2])))
    done(T,'mist_ray',.108)
def sprat():
    T=Hero('star_sprat_model'); S,F='fish_star','fin_star'
    B=Body([(-.084,.002,-.005,.003),(-.074,.009,-.012,.008),(-.052,.016,-.019,.012),(-.015,.020,-.023,.013),(.025,.016,-.018,.010),(.060,.008,-.010,.005),(.076,.005,-.006,.003),(.082,.006,-.007,.002)])
    f=push(B.f,gill(-.056,-.002,.014,.0012,.0014)); f=mouth(f,-.087,-.068,-.0015,-.0075,.012,.0007,.0008,.0016); x=float(B.side(-.062,.004))-.0050*.5; f=socket(f,x,.004,-.062,.0050,.0010)
    rng=np.random.default_rng(5); st=[(z,rng.uniform(-.55,.85),rng.choice([.0009,.0012,.0018],p=[.5,.35,.15])*.62) for z in rng.uniform(-.045,.068,40)]
    def stars(p):
        k=B.level(p); t,b,w=B.at(p[:,2]); o=0
        for z,l,r in st: d=np.hypot(p[:,2]-z,(k-l)*(t-b)/2); o=np.maximum(o,gauss(d,r)+.20*gauss(d,r*2.2))
        return np.clip(o,0,1)
    def tint(p): k=B.level(p); n=noise3(p*55,3); C=blend(c('c9cfe2'),c('4a4f94'),sm(-.75,-.25,k)); C=blend(C,c('232a5e'),sm(-.1,.4,k+.3*(n-.5))); C=blend(C,c('141736'),sm(.4,1.,k)); C=blend(C,c('6a4a92'),.55*spots(p,.028,9,.5,.7)*sm(-.3,.2,k)); return blend(C,c('fff4d6'),stars(p))
    q=skin(f,(-.019,-.030,-.092),(.019,.027,.088),.00095,4); q.extra=.5-.40*stars(q.v); T.put(S,q,tint=tint); eye(T,S,B,-.062,.004,.0050,'d9dcf2',.5,pupil=.44)
    g=two('2c3270','8f8fd8'); put(T,F,fin([(-.012,.017),(.016,.016)],[(.006,.042),(.030,.026)],8,g,(.75,.3),nv=9,ripple=.0012)); put(T,F,fin([(.016,-.017),(.044,-.012)],[(.034,-.036),(.054,-.020)],7,g,(.75,.3),nv=9,ripple=.0012))
    comet=lambda U,W,r:blend(blend(c('3a3f86'),c('b9b4ee'),sm(.0,.35,W)),c('fff6dc'),sm(.35,1.,W)); put(T,F,fin([(.078,-.006),(.081,0),(.078,.005)],[(.190,-.040),(.232,-.014),(.246,0),(.232,.014),(.190,.038)],15,comet,(.85,.13),nv=26,ripple=.006,scallop=.30))
    for s in(1,-1): put(T,F,fin([(-.004,0),(.004,0)],[(.016,.020),(.026,.006)],7,g,(.7,.25),to=side_fin((.011,-.009,-.040),12,0,60,s),per=4,nv=7,ripple=.001)); put(T,F,fin([(-.003,0),(.003,0)],[(.008,.014),(.016,.008)],5,g,(.7,.25),to=side_fin((.004,-.021,-.004),0,0,158,s),per=4,nv=6,ripple=.001))
    done(T,'star_sprat',.0875)
def impossible():
    T=Hero('impossible_fish_model'); S,F='fish_odd','fin_odd'; N,M=240,42; R=.080
    # a bar that runs around three corners and turns by a third on the way, so that every side becomes the next one
    a=np.arange(N)/N*TAU; r=R*(1-.20*np.cos(3*a)); C_=np.stack([.030*np.sin(3*a+.4),r*np.sin(a),-r*np.cos(a)],1)          # corners at the back, and above and below ahead
    d=unit(np.roll(C_,-1,0)-np.roll(C_,1,0)); out=unit(C_-d*np.einsum('ij,ij->i',C_,d)[:,None]); bi=np.cross(d,out); h=np.arange(M)/M*TAU; prof=1/np.power(np.abs(np.cos(((h+math.pi/3)%(TAU/3))-math.pi/3)),.42); w=.0185*(1+.16*np.cos(3*a))
    rows=[]; col=[]
    for i in range(N):
        t=h+a[i]/3; rows.append(C_[i]+w[i]*prof[:,None]*(np.cos(t)[:,None]*out[i]+np.sin(t)[:,None]*bi[i]))
    v=np.concatenate(rows); I=np.arange(N*M).reshape(N,M); tw=round(M/3); f=[]
    for i in range(N):
        nx=(i+1)%N; A=I[i]; Bn=I[nx] if nx else np.roll(I[0],-tw); a0,a1=A,np.roll(A,-1); b0,b1=Bn,np.roll(Bn,-1); f+=[np.stack([a0,b0,a1],1),np.stack([a1,b0,b1],1)]
    f=np.concatenate(f); n=normals(v,f); cc=np.repeat(C_,M,0)
    if np.einsum('ij,ij->',n,v-cc)<0: n=-n; f=f[:,::-1]
    q=Piece(v,n,f[:,::-1],None,(1,0,0),'skin'); three=[c('3f8f8a'),c('c98a3a'),c('7a5596')]; H=np.tile(h,N); AA=np.repeat(a,M); side=((H+math.pi/3)//(TAU/3)).astype(int)%3; u=AA/TAU; K=np.array(three); base=K[side]; q0=np.abs(((H+math.pi/3)%(TAU/3))-math.pi/3)/(math.pi/3)
    # each side changes to the color of the next where the bar closes in itself
    base=blend(base,K[(side+2)%3],sm(.72,.98,u)*1.0); base=base*(1.10-.30*q0[:,None]**6)*(.86+.28*noise3(v*60,3))[:,None]; T.put(S,q,tint=base)
    def look(at,dirn,r):
        y=unit(V(*dirn)); x=unit(np.cross(y,V(.3,.2,1))); z=np.cross(x,y); G=np.stack([x,y,z],1); e=ball(r,(1,1,1),30,22); e.extra=np.full(len(e.v),.85); an=lambda p:np.arccos(np.clip(p[:,1]/r,-1,1)); T.put('eye_odd',e,at,G,tint=lambda p:blend(blend(blend(c('08070c'),c('e0b25a'),sm(.42,.48,an(p))),c('2a1c2c'),sm(.84,.94,an(p))),c('efe6da'),sm(1.02,1.12,an(p)))); T.put(S,hoop(r*1.0,.0022,36),V(*at)+y*r*.22,G,tint=c('57406a'))
    for i,s,k in((10,1,1),(80,-1,1),(80,1,0),(150,1,1),(150,-1,0)):
        if not k: continue
        o=C_[i]; b=V(s,0,0); b=unit(b-d[i]*(b@d[i])); look(o+b*w[i]*.92+out[i]*.004,b+V(0,0,-.25),.0088)
    g=lambda h1,h2:two(h1,h2); i=N//2; o=C_[i]; put(T,F,fin([(o[2]+.010,-.016),(o[2]+.022,0),(o[2]+.010,.016)],[(o[2]+.100,-.062),(o[2]+.070,-.016),(o[2]+.066,0),(o[2]+.070,.016),(o[2]+.100,.062)],14,g('7a5596','e3b46a'),(.85,.35),nv=14,ripple=.004,to=lambda p,o=o:(p[0]+o[0],p[1]+o[1],p[2])))
    for i,sg in((44,1),(196,-1)): o=C_[i]; put(T,F,fin([(o[2]-.020,o[1]+sg*.018),(o[2]+.024,o[1]+sg*.016)],[(o[2]+.008,o[1]+sg*.060),(o[2]+.052,o[1]+sg*.040)],9,g('3f8f8a','cfe0c0') if sg>0 else g('c98a3a','f0dcb0'),(.85,.35),nv=10,ripple=.003,to=lambda p,o=o:(p[0]+o[0],p[1],p[2])))
    done(T,'impossible_fish',float(-v[:,2].min()))
def puffer():
    T=Hero('pufferfish_model'); S,F='fish_puffer','fin_puffer'
    B=Body([(-.090,.006,-.010,.008),(-.080,.017,-.020,.020),(-.055,.034,-.032,.037),(-.015,.042,-.042,.043),(.025,.034,-.037,.034),(.058,.020,-.021,.017),(.080,.012,-.012,.008),(.090,.011,-.011,.005)],2.5)
    f=push(B.f,gill(-.030,-.002,.012,.0018,.0016,1.5)); f=mouth(f,-.094,-.084,-.002,-.004,.014,.0010,.0026,.0030); x=float(B.side(-.052,.017))-.0105*.42; f=socket(f,x,.017,-.052,.0105,.0020)
    def tint(p): k=B.level(p); n=noise3(p*70,3); C=blend(c('f6efdf'),c('dcb866'),sm(-.45,.05,k+.2*(n-.5))); C=blend(C,c('a98238'),sm(.4,1.,k)); C=blend(C,c('4a3522'),.92*spots(p,.0125,11,.60,.68)*sm(-.05,.3,k)); return blend(C,c('efe3cc'),sm(-.086,-.093,p[:,2]))
    T.put(S,skin(f,(-.052,-.050,-.102),(.052,.052,.095),.0020,4),tint=tint); eye(T,S,B,-.052,.017,.0105,'6fae9c',.60,pupil=.36)
    # spines: they reach out only when it swells (fish.gdshaderinc), alpha says how far up a spine a point is
    mid=V(0,-.004,-.006); n=150
    for i in range(n):
        y=1-(i+.5)/n*2; a=i*2.399963; q=V(math.sqrt(1-y*y)*math.cos(a),y,math.sqrt(1-y*y)*math.sin(a)); t=np.linspace(0,.09,120); P=mid+q*t[:,None]; s=f(P); j=int(np.argmax(s>0)); o=P[j]
        if abs(o[2]+.006)>.050 or math.hypot(abs(o[0])-x,o[1]-.017,o[2]+.052)<.018: continue
        g=grid([np.array([o+q*(-.003+l)+r*(math.cos(b)*unit(np.cross(q,V(.2,.3,1)))+math.sin(b)*unit(np.cross(q,np.cross(q,V(.2,.3,1))))) for b in np.arange(6)*TAU/6]) for l,r in((0,.0017),(.004,.0013),(.009,.0007))]+[np.array([o+q*.010])],False,None,q); g.extra=.5-.4*np.clip((((g.v-o)@q)+.003)/.013,0,1); T.put(S,g,tint=c('f3e6c4') if y>-.2 else c('fffaf0'))
    g=two('c79c4a','efdca6'); put(T,F,fin([(.036,.026),(.056,.020)],[(.056,.050),(.074,.034)],7,g,(.8,.35),nv=9)); put(T,F,fin([(.040,-.026),(.058,-.020)],[(.058,-.046),(.074,-.032)],7,g,(.8,.35),nv=9)); put(T,F,fin([(.086,-.010),(.090,0),(.086,.010)],[(.128,-.024),(.136,0),(.128,.024)],11,g,(.8,.35),nv=10))
    for s in(1,-1): put(T,F,fin([(-.012,0),(.012,0)],[(-.004,.028),(.016,.034),(.030,.022)],10,g,(.75,.3),to=side_fin((.036,-.006,-.012),10,0,74,s),per=4,nv=8))
    done(T,'pufferfish',.096)
def crab():
    # the cup it lives in: from the tower's own set, and the tower would like it back
    T=Hero('hermit_crab_cup'); k=.60; G=rot(-107.5,0,0)@rot(0,-62,0); at=V(0,.0497,.046); st=lambda m,q,p=(0,0,0),r=np.eye(3),tint=None:T.put(m,q,at+G@V(*p),G@r,tint=tint); z=lambda P:[(a*k,b*k) for a,b in P]
    st('cream',shell(z([(.0,.0035),(.028,.0035),(.0345,.0005),(.0385,.0005),(.0400,.0040),(.0385,.0085),(.0440,.0120),(.0500,.0190),(.0525,.028)]),30,56),tint=lambda p:np.outer(1+.10*wave(p,150),(1,.97,.9)))
    def run(q,g): y=q[:,1]; return np.stack([q[:,0],y+sm(.020,.013,y)*(.0033*np.sin(g*4)+.0021*np.sin(g*7+1)),q[:,2]],1)
    # a chip out of the rim, and algae where nobody has washed up for years
    def chip(q,g): d=np.minimum(np.abs(g-3.9),TAU-np.abs(g-3.9)); return q-np.outer(sm(.050,.0585,q[:,1])*.0042*sm(.30,.10,d)*(1+.3*np.sin(g*31)),V(0,1,0))
    moss=lambda p:sm(.52,.70,noise3(p*75,4))
    st('slate',shell(z([(.0522,.0235),(.0537,.0250),(.0548,.0330),(.0560,.0500),(.0558,.0700),(.0552,.0880),(.0552,.0935),(.0530,.0975)]),34,80,lambda q,g:chip(run(q,g),g)),tint=lambda p:mix(np.outer(1.15+.22*wave(p,150),(.95,1.02,1.12)),np.tile(dye('slate','5f8a55'),(len(p),1)),.75*moss(p)))
    st('cream',shell(z([(.0532,.0973),(.0510,.0990),(.0484,.0972),(.0470,.0900),(.0465,.0600),(.0460,.0300),(.0420,.0190),(.0300,.0145),(0,.0140)]),40,80,chip,True),tint=lambda p:np.outer(1-.35*sm(.045,.012,p[:,1]),(1,.97,.9)))
    st('amber',shell(z([(.0552,.0705),(.0562,.0712),(.0567,.0735),(.0562,.0760),(.0552,.0766)]),12,56))
    for i in range(9): a=.5+i*TAU/9; st('amber',plate(star(.0028,4,.36),.0008,.0002),(math.sin(a)*.0333,.0333,math.cos(a)*.0333),rot(0,math.degrees(a),0))
    st('slate',rope([(a*k,b*k,0) for a,b in((.0480,.0170),(.0660,.0110),(.0860,.0125),(.0985,.0250),(.1015,.0500),(.0985,.0760),(.0860,.0895),(.0670,.0915),(.0520,.0885))],lambda t:.0041+.0016*abs(2*t-1)**3,40),tint=(1.05,1.12,1.22))
    place('fishing/models/hermit_crab','Model','hermit_crab_cup',stay=True)
    T=Hero('hermit_crab'); S='fish_crab'; c=lambda h:dye(S,h)
    body=join(.004,ell((0,.018,-.020),(.0150,.0115,.0170)),ell((0,.020,-.006),(.0135,.012,.018)),ell((0,.0165,-.0335),(.0085,.0070,.0065)))
    limbs=[]
    for i,(z0,z1,z2) in enumerate(((-.026,-.034,-.040),(-.018,-.021,-.020),(-.011,-.008,-.001))): limbs.append(mirror(chain([(.011,.015,z0),(.022,.0225,(z0+z1)/2),(.0315,.0240,z1),(.0385,.0125,(z1*.4+z2*.6)),(.0425,.0010,z2)],[.0036,.0034,.0030,.0021,.0008],22)))
    def claw(s,big):
        w=V(s*(.0185 if s>0 else .0165),.0125,-.0480); arm=chain([(s*.009,.014,-.031),(s*.019,.0170,-.036),tuple(w)],[.0036,.0042*big,.0040*big],10); palm=ell(tuple(w+V(-s*.0012,.0005,-.0065)*big),(.0062*big,.0068*big,.0095*big),(0,s*14,0)); up=chain([tuple(w+V(-s*.001,.0040,-.011)*big),tuple(w+V(-s*.003,.0062,-.018)*big),tuple(w+V(-s*.0050,.0014,-.0235)*big)],[.0034*big,.0028*big,.0008],8); lo=chain([tuple(w+V(-s*.001,-.0030,-.011)*big),tuple(w+V(-s*.002,-.0052,-.018)*big),tuple(w+V(-s*.0045,-.0012,-.0232)*big)],[.0032*big,.0024*big,.0007],8); return join(.0016,arm,palm,up,lo)
    stalk=mirror(chain([(.0045,.0215,-.0340),(.0062,.0290,-.0385),(.0070,.0345,-.0405)],[.0022,.0015,.0017],6)); feel=mirror(chain([(.0030,.0190,-.0385),(.0085,.0270,-.0520),(.0180,.0300,-.0660),(.0270,.0250,-.0760)],[.0011,.0008,.0006,.0004],16))
    f=join(.0022,body,*limbs,claw(1,1.18),claw(-1,.80),stalk)
    f=push(f,lambda p:.00035*sm(.55,.75,noise3(p*900,2))-.0006*gauss(np.hypot(p[:,1]-.018,(p[:,2]+.012)*.9)-.010,.0007)*(np.abs(p[:,0])<.02))
    def tint(p):
        n=noise3(p*230,3); a=np.abs(p[:,0]); C=blend(c('f0c39a'),c('cf5f38'),sm(.004,.017,p[:,1]+.006*(n-.5))); C=blend(C,c('9c3a2a'),.75*sm(.48,.68,noise3(p*120,8))*sm(.012,.022,p[:,1])); C=blend(C,c('f4dcc0'),.8*sm(.70,.80,noise3(p*430,5)))
        leg=sm(.018,.022,a)*sm(-.042,-.038,p[:,2]); C=blend(C,c('6d4a86'),.8*leg*sm(.35,.75,np.sin(np.hypot(a,p[:,1])*620))); C=blend(C,c('3c2a3a'),leg*sm(.0385,.0415,a)); return blend(C,c('4a2a34'),sm(-.0655,-.0705,p[:,2])*(p[:,1]<.024))
    T.put(S,skin(f,(-.050,-.002,-.090),(.050,.040,.020),.00072,3),tint=tint); T.put(S,skin(feel,(-.032,.012,-.082),(.032,.036,-.030),.00045,2),tint=c('b8482e'))
    q=ball(.0030,(1,1.15,1),24,16); q.extra=np.full(len(q.v),.9)
    for s in(1,-1): T.put(S,q,(s*.0071,.0362,-.0411),tint=c('0d0b10'))
    place('fishing/models/hermit_crab','Model/Crab','hermit_crab',stay=True); NOSES['hermit_crab']=0
for q in(ordinary,goldfish,minnow,moonfish,koi,char,eel,ray,sprat,impossible,puffer,crab):
    if not WHO or q.__name__ in WHO: q()
finish('fish'); json.dump(NOSES,open(os.path.join(D,'out','noses.json'),'w'))
