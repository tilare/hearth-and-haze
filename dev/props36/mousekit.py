# The body all mice of the Squeakeasy share, and what more than one of them wears. One mouse is about 1 high (their nodes make them small), looks along +Z and stands with
# its arms hanging. The fourth number of the paint says which part a point belongs to and what it is made of, for
# props/club/club_mouse.gdshader, which does all the dancing: change PARTS and the joints there and here.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
M='res://props/club/club_mouse.tres'; PARTS=dict(body=0,head=1,arm_l=2,arm_r=3,leg_l=4,leg_r=5,tail=6,still=7)
NECK=V(0,.600,0); SHOULDER=.150,.545; HIP=.078,.200
col=lambda h,k=1.0:lin(h)*2*k
def flat(h,k=1.0): c=col(h,k); return lambda p:np.tile(c,(len(p),1))
class Mouse:
    def __init__(s,n): s.T=Hero(n); s.T.reach=.07
    def put(s,part,p,pos=(0,0,0),r=None,k=1.0,tint=None,shiny=0):
        # shiny: 0 fur and cloth, 1 polished, 2 glowing
        p.extra=np.full(len(p.v),(PARTS[part]*3+shiny+.5)/24*.88); return s.T.put(M,p,pos,r,k,tint)
TAIL=[(0,.150,-.110),(.02,.085,-.200),(.07,.050,-.290),(.15,.060,-.350),(.22,.105,-.340),(.25,.150,-.300)]
# Around the feet, for whoever stands with their back to a wall: the shader swings only what is behind z -.11
CURLED=[(0,.140,-.100),(.09,.075,-.112),(.165,.030,-.070),(.185,.020,.030),(.150,.020,.125),(.060,.020,.170),(-.030,.020,.165)]
def mouse(name,fur,shirt=None,look=None,stout=1.0,trousers=None,belly='d9c4b0',arms=None,ear=1.0,feet=None,tail=TAIL):
    m=Mouse(name); F=col(fur); FL=col(fur,1.25); S=col(shirt) if shirt else None; skin_=col('d99a94')
    hair=lambda p,s=0:(.80+.40*noise3(p*V(38,20,38),s))[:,None]
    # the body: a pear
    w=stout; body=join(.05,ell((0,.255,-.005),(.150*w,.165,.140*w)),ell((0,.440,.0),(.118*w,.150,.105*w)),ell((0,.555,-.005),(.075,.075,.070)))
    if look: base=body; body=lambda p:look(p,base(p))
    def tb(p):
        o=F*hair(p,1); f=(p[:,2]>.045)&(np.abs(p[:,0])<.085*w); o[f]=(col(belly)*hair(p,2))[f]
        if S is not None: c=p[:,1]>.215+.010*np.sin(p[:,0]*40); o[c]=(S*(.85+.3*noise3(p*V(14,14,14),5))[:,None])[c]
        if trousers: c=p[:,1]<=.245; o[c]=(col(trousers)*(.85+.3*noise3(p*14,6))[:,None])[c]
        return o
    m.put('body',skin(body,(-.24,.05,-.22),(.24,.66,.22),.0125),tint=tb)
    # head: cheeks, a snout, and a mouth that has always just heard something
    head=join(.045,ell((0,.755,.010),(.152,.140,.140)),ell((0,.715,.130),(.075,.062,.085)),ell((0,.722,.205),(.030,.026,.026)),mirror(ell((.075,.700,.085),(.062,.050,.055))))
    head=cut(.010,head,chain([(-.045,.690,.178),(0,.678,.200),(.045,.690,.178)],.008,8))
    def th(p): o=F*hair(p,3); f=(p[:,1]<.728)&(p[:,2]>.10); o[f]=(col(belly)*hair(p,4))[f]; o[(p[:,2]>.214)]=col('c8646c'); return o
    m.put('head',skin(head,(-.19,.58,-.17),(.19,.92,.26),.0105),tint=th)
    for s in(-1,1):
        e=lathe([(0,-.013),(.078,-.013),(.097,-.004),(.099,.006),(.088,.014),(.070,.006),(0,-.002)],0,34,lambda q,g:q+V(0,1,0)*(-.9*q[:,:1]**2-1.2*q[:,2:]**2)); m.put('head',e,(s*.125,.905,-.030),(82,s*20,0),ear,tint=lambda p:np.where((np.hypot(p[:,0],p[:,2])<.070)[:,None]&(p[:,1:2]>-.008),col('d79a92')*(.8+.3*noise3(p*30))[:,None],F))
        m.put('head',ball(.0275,(1,1.18,.75),18,12),(s*.070,.792,.120),(0,s*22,0),tint=flat('0a0709'),shiny=1); m.put('head',ball(.0080,(1,1,.7),10,7),(s*.070+.008,.806,.139),tint=flat('ffffff'),shiny=2)
        for k in(-1,0,1): m.put('head',rope([(s*.045,.716+k*.010,.180),(s*.120,.728+k*.030,.176),(s*.185,.722+k*.052,.150)],lambda t:.0032*(1-t*.7),7),tint=flat('efe4d4'))
        # arms, hanging, with mittens for hands
        x,y=SHOULDER; a=join(.018,chain([(s*x*.86,y,0),(s*(x+.012),y-.13,.006),(s*(x+.012),y-.255,.022)],[.047,.038,.030],10),ell((s*(x+.012),y-.285,.030),(.034,.040,.032)),chain([(s*(x-.010),y-.270,.045),(s*(x-.022),y-.292,.062)],[.015,.012],4)); sl=arms if arms is not None else (.12 if shirt else None)
        def ta(p,y=y): o=F*hair(p,7); h=p[:,1]<y-.250; o[h]=skin_; 
        def ta(p,y=y,sl=sl):
            o=F*hair(p,7); o[p[:,1]<y-.250]=skin_
            if sl: c=p[:,1]>y-sl; o[c]=(S*(.85+.3*noise3(p*14,5))[:,None])[c]
            return o
        m.put('arm_l' if s>0 else 'arm_r',skin(a,(min(s*.05,s*.26),y-.35,-.09),(max(s*.05,s*.26),y+.07,.12),.0095),tint=ta)
        # legs with large feet
        hx,hy=HIP; l=join(.020,chain([(s*hx,hy+.03,0),(s*(hx+.010),.10,.004),(s*(hx+.012),.050,-.004)],[.062,.050,.036],8),ell((s*(hx+.018),.030,.040),(.040,.030,.078)))
        def tl(p): 
            o=F*hair(p,8); o[p[:,1]<.062]=col(feet) if feet else skin_
            if trousers: c=p[:,1]>.085; o[c]=(col(trousers)*(.85+.3*noise3(p*14,6))[:,None])[c]
            return o
        m.put('leg_l' if s>0 else 'leg_r',skin(l,(min(s*.0,s*.19),-.006,-.09),(max(s*.0,s*.19),.30,.14),.0100),tint=tl)
    m.put('tail',rope(tail,lambda t:.022*(1-t*.78),34),tint=lambda p:skin_*(.8+.3*(np.sin(p[:,0]*160+p[:,2]*90)>0))[:,None])
    return m
def shades(m,c='0c0a12'):
    for s in(-1,1): m.put('head',lathe([(0,.010),(.034,.009),(.041,0),(.036,-.008),(0,-.008)],0,26),(s*.066,.795,.142),(72,s*20,0),(1.12,1,.85),tint=flat(c),shiny=1); m.put('head',rope([(s*.105,.800,.128),(s*.150,.805,.060),(s*.158,.800,-.010)],.0065,12),tint=flat(c),shiny=1)
    m.put('head',rope([(-.030,.800,.158),(0,.806,.164),(.030,.800,.158)],.0065,8),tint=flat(c),shiny=1)
def necklace(m,cols,y=.585,r=.104,glow=2,b=.0125,n=18):
    for i in range(n): a=i/n*TAU; m.put('body',ball(b,(1,1,1),10,7),(math.sin(a)*r,y-.045*max(math.cos(a),0)-.0,math.cos(a)*r*.98+.006),tint=flat(cols[i%len(cols)],.9),shiny=glow)
def band(m,part,y,r,c,x=0,z=0,shiny=0,h=.010): m.put(part,hoop(r,h,34,1.5,10),(x,y,z),tint=flat(c),shiny=shiny)
def wrists(m,cols):
    for s,p in((1,'arm_l'),(-1,'arm_r')):
        for i,c in enumerate(cols): m.put(p,hoop(.037,.0085,24,1.1,10),(s*(SHOULDER[0]+.012),SHOULDER[1]-.215-i*.018,.018+i*.002),tint=flat(c,.9),shiny=2)

def chain_(P,r): return rope(P,lambda t:r*(1-.45*t),12)
def bow(m,y=.560,z=.088,c='b8283c',k=1.0):
    for s in(-1,1): m.put('body',ball(.032*k,(1.2,.85,.5),16,10),(s*.034*k,y,z),(0,0,s*10),tint=flat(c))
    m.put('body',ball(.014*k,(1,1,.8),12,8),(0,y,z+.010),tint=flat(c,1.3))
def suit(m,c,y0=.215,open_=.030,w=1.0):
    q=join(.05,ell((0,.255,-.005),(.158*w,.168,.148*w)),ell((0,.440,.0),(.127*w,.158,.114*w))); f=lambda p:np.maximum.reduce([q(p),y0-p[:,1],p[:,1]-.565,(p[:,2]-.02)-(np.abs(p[:,0])-open_*np.clip((p[:,1]-.30)/.22,0,1)-.004)*6]); m.put('body',skin(f,(-.27,.15,-.25),(.27,.61,.25),.0125),tint=lambda p:np.outer(.8+.35*noise3(p*18,3),col(c)))
    for s in(-1,1): m.put('body',plate([(0,0),(.040,.030),(.030,.095),(.006,.130),(-.004,.06)] if s>0 else [(0,0),(-.040,.030),(-.030,.095),(-.006,.130),(.004,.06)],.008,.002),(s*.012,.405,.108*w),(-14,0,0),tint=flat(c,1.7)); 
    for y in(.300,.355): m.put('body',ball(.0095,(1,1,.5),12,8),(.0,y,.146*w-(y-.300)*.24),tint=flat('e0b85a'),shiny=1)
