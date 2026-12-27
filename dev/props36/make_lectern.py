# The self-turning book on its lectern: carved by somebody, and then the wood went on growing. Its pages are drawn by
# chronicle/chronicle_page.gdshader; stack() there repeats h() here. Scene: dev/lectern70.py
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
grain=lambda s,k=1.0:(lambda p:k*(.84+.28*noise3(p*V(9,30,9),s)+.08*np.sin(p[:,0]*140+4*noise3(p*8,s))))
TILT=22; R=rot(TILT,0,0); TOP=V(0,1.03,0)
def on(p): return TOP+R@V(*p)                     # a place on the desk: x, height above it, z toward the reader
def h(x): return .014+.044*sm(0,.045,x)*(1-.42*sm(.05,.215,x))          # how high the pages stand at x from the spine
def book(T):
    put=lambda m,s,p=(0,0,0),r=np.eye(3),tint=None:T.put(m,s,on(p),R@r,tint=tint)
    line=lambda p:.86+.24*np.sin(p[:,1]*1300+3*noise3(p*V(25,4,25),2))
    for s in(-1,1):
        put('plum',stone((.236,.011,.336),3+s,8,.6,.15),(s*.119,.0085,0),rot(0,0,-s*1.0),tint=grain(5+s))
        put('cream',sheet(44,16,lambda u,v:V(s*(.2125+.003*math.sin(u*math.pi)),.013+h(.212)*u,(v-.5)*.304),(s,0,0)),tint=line)
        for z in(-1,1):
            put('cream',sheet(44,40,lambda u,v,z=z:V(s*.2125*v,.013+h(.2125*v)*u,z*.152),(0,0,z)),tint=line)
            put('brass',plate([(-s*x,z*y) for x,y in((0,0),(.038,0),(.036,.006),(.006,.036),(0,.038))],.0065,.002),(s*.2385,.011,z*.1695),rot(-90,0,0),tint=1.1)
    put('plum',rope([(0,.004,-.168),(0,.004,.168)],.008,6),tint=.9)
    put('amber',sheet(12,3,lambda u,v:V(.012+.012*(v-.5)+.006*math.sin(u*4),.030-.055*u**1.2,.153+.050*math.sin(min(u*1.5,1)*math.pi/2)),(0,.3,1),True))
def lantern(T,p,k=1.0):
    p=V(*p); q=lambda m,s,o=0,**a:T.put(m,s,p+V(0,o*k,0),None,k,**a)
    q('brass',rope([(0,0,0),(0,-.030,0)],.0011)); q('brass',lathe([(0,-.030),(.006,-.031),(.021,-.042),(.022,-.046),(0,-.046)],0,24)); q('brass',lathe([(0,-.088),(.019,-.088),(.022,-.084),(.020,-.080),(0,-.080)],0,24)); q('window_light',lathe([(0,-.081),(.012,-.079),(.0165,-.063),(.012,-.047),(0,-.046)],20,24))
    for i in range(4): a=TAU*(i+.5)/4; q('brass',rope([(math.sin(a)*.018,-.045,math.cos(a)*.018),(math.sin(a)*.0195,-.063,math.cos(a)*.0195),(math.sin(a)*.018,-.082,math.cos(a)*.018)],.0014))
def bark(s=1,k=1.0): return lambda p:k*(.66+.62*noise3(p*V(70,9,70),s))*(.92+.2*noise3(p*14,s+3))
def desk(T):
    # the slanted top: boards in a frame, a ledge, moon and stars on the front
    put=lambda m,s,p=(0,0,0),r=np.eye(3),tint=None:T.put(m,s,on(p),R@r,tint=tint)
    put('wood',stone((.56,.026,.40),11,9,.7,.2),(0,-.013,0),tint=grain(1)); put('wood_dark',stone((.60,.030,.44),12,9,.9,.15),(0,-.036,0),tint=grain(2,1.1))
    put('wood_dark',stone((.58,.040,.026),13,9,.8,.2),(0,.016,.200),tint=grain(3,1.15)); 
    for x in(-1,1): put('brass',ball(.012,(1,.8,1),18,10),(x*.285,.034,.200))
    # an apron carved with the phases of the moon, upright below the front edge
    a=[(-.235,.030)]+[(-.235+.47*t,-.052-.030*math.sin(t*math.pi)-.012*abs(math.sin(t*math.pi*3))) for t in np.linspace(0,1,46)]+[(.235,.030)]
    T.put('wood_dark',plate(a,.024,.005),(0,.925,.160),tint=grain(4,1.1)); z=.184; y=.888
    T.put('brass',plate(disc(.024),.006,.002),(0,y,z)); T.put('brass',plate(crescent(.021),.006,.0015),(-.068,y+.004,z),(0,0,180)); T.put('brass',plate(crescent(.021),.006,.0015),(.068,y+.004,z))
    for s in(-1,1): T.put('brass',plate(star(.014,5,.45),.005,.001),(s*.120,y+.004,z)); T.put('brass',plate(star(.009,4,.4),.004,.001),(s*.164,y+.004,z))
def foot(T):
    # a round stepped foot with a ring of stars
    T.put('wood_dark',lathe([(0,0),(.205,0),(.222,.008),(.224,.026),(.212,.038),(.186,.043),(.184,.052),(.168,.072),(.130,.088),(.092,.098),(0,.100)],54,72),tint=grain(6,1.1)); T.put('brass',hoop(.186,.0045,72),(0,.046,0))
    for i in range(12):
        a=TAU*i/12+.26; d=V(math.sin(a),0,math.cos(a)); T.put('brass',plate(star(.0125 if i%2==0 else .008,5 if i%2==0 else 4,.45),.004,.001),d*.156+V(0,.0785,0),rot(0,math.degrees(a),0)@rot(-62,0,0))
def leaf(T,p,d,up,k,mat='wood_light'):
    # carved, so it has a thickness, and a line down the middle
    d=unit(V(*d)[None])[0]; s=unit(np.cross(V(*up),d)[None])[0]; n=np.cross(d,s); q=ball(1,(.50,.15,1),20,14,lambda q:np.stack([q[:,0]*(1-.55*np.clip(q[:,2],0,1)),q[:,1]+.30*(q[:,2]*.5)**2-.10*np.exp(-(q[:,0]/.10)**2)*(q[:,1]>0),q[:,2]],1))
    T.put(mat,q,V(*p)+d*k*.8,np.column_stack([s,n,d]),k,tint=lambda v:.98+.25*noise3(v*5,3)-.35*np.exp(-(v[:,0]/.07)**2)*(v[:,1]>0))
def bark(s=1,k=1.0): return lambda p:k*(.70+.50*noise3(p*V(70,9,70),s))*(.92+.2*noise3(p*14,s+3))
def lectern():
    T=Hero('lectern'); foot(T); S=[]
    for i in range(7):                             # roots, thick where they rest on the foot, winding into each other
        a=TAU*i/7+.2; turn=3.9+.7*math.sin(i*2.3); far=.172+.022*math.sin(i*1.9); P=[]
        for t in np.linspace(0,1,13):
            r=far*(1-t)**3.0+.030+.012*math.sin(t*11+i*2.1)*float(sm(.08,.2,t))+.060*float(sm(.82,1,t)); b=a+turn*t+.25*math.sin(t*6+i); P.append((math.sin(b)*r,.074+.050*float(sm(0,.14,t))+.80*t**1.12,math.cos(b)*r))
        S.append(chain(P,lambda t,i=i:.010+(.019+.004*math.sin(i*3.1))*float(sm(0,.10,t))-.008*float(sm(.55,1,t)),46))
    B=[]
    for s in(-1,1):                                # arms under the desk, each with a curl
        B.append(chain([(s*.02,.70,0),(s*.075,.78,.01),(s*.15,.85,.012),(s*.205,.955,.0)],[.026,.023,.019,.016],24)); B.append(chain([(s*.15,.85,.012),(s*.215,.840,.03),(s*.240,.880,.04),(s*.214,.900,.045),(s*.204,.880,.047)],[.013,.011,.009,.008,.006],24))
    B.append(chain([(.02,.64,-.02),(.12,.72,-.10),(.28,.86,-.175),(.362,1.04,-.155),(.378,1.19,-.085),(.362,1.262,-.010),(.338,1.258,.040),(.330,1.238,.052)],[.026,.022,.019,.016,.0135,.011,.008,.006],44)); B.append(chain([(.355,1.02,-.16),(.385,1.08,-.19),(.378,1.135,-.205)],[.010,.007,.004],12))
    f=join(.011,chain([(0,.09,0),(0,.5,0),(0,.93,0)],[.060,.036,.056],14),*S,*B); f=push(f,lambda p:.0026*(noise3(p*V(85,12,85),4)-.5)+.004*(noise3(p*18,9)-.5))
    T.put('wood',skin(f,(-.27,.05,-.25),(.42,1.30,.24),.0050,2,lambda v,n:np.tile(V(0,1,0),(len(v),1))),tint=lambda p:bark(3,.92)(p)*.6+.36)
    T.put('brass',hoop(.066,.0060,48,1.5),(0,.625,0)); T.put('brass',plate(crescent(.028),.009,.002),(-.004,.625,.064),(0,0,25))
    for s in(-1,1):
        for p,d,k in(((s*.150,.852,.030),(s*.35,-.75,.45),.030),((s*.215,.845,.045),(s*.95,-.10,.25),.027),((s*.190,.925,.018),(s*-.75,.35,.55),.027),((s*.075,.790,.030),(s*-.2,-.8,.5),.024)): leaf(T,p,d,(0,.4,1),k)
    for p,d,k in(((.378,1.135,-.205),(-.2,1,-.2),.024),((.384,1.085,-.19),(.9,.4,-.2),.022),((.382,1.19,-.085),(.8,.6,.1),.024),((.368,1.25,-.03),(-.1,1,-.3),.024),((.330,1.24,.052),(-.6,.1,.8),.018)): leaf(T,p,d,(0,.3,1),k,'leaf_gold')
    desk(T); lantern(T,(.334,1.240,.050),1.25); book(T)
lectern(); finish('lectern')
