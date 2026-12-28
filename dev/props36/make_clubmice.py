# Everybody at the Squeakeasy. One mouse is about 1 high (their nodes make them small), looks along +Z and stands with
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

def raver():
    m=mouse('mouse_raver','a08470','d8468c',arms=0); necklace(m,('ff6fb0','ffd24a','6fe0ff','8fff7a')); wrists(m,('6fe0ff','ffd24a','ff6fb0'))
    for s in(-1,1):
        m.put('head',chain_([(s*.075,.890,-.045),(s*.150,.955,-.060),(s*.205,.900,-.070)],.026),tint=flat('6fe0ff',.55)); m.put('head',hoop(.020,.009,20,1.2),(s*.105,.918,-.050),(0,0,s*50),tint=flat('ffd24a'),shiny=2)
    for k,(x,z) in enumerate(((-.05,.103),(0,.115),(.05,.103))): m.put('body',plate(star(.022,5,.45),.008,.002),(x,.42-.03*(k%2),z-.002),(-8,x*400,0),tint=flat('ffe27a',.8),shiny=2)
def chain_(P,r): return rope(P,lambda t:r*(1-.45*t),12)
def bucket():
    m=mouse('mouse_bucket','6f645e','e0a83a',trousers='3a5a78',belly='b9ab9c',feet='e8dcc4')
    m.put('head',shell([(.100,.105),(.122,.040),(.128,.015),(.190,-.030),(.196,-.036),(.188,-.040),(.128,.004),(.114,.036),(.094,.098)],0,48,lambda q,g:q*np.stack([1+.02*np.sin(g*3+1),1+0*g,1+.02*np.sin(g*3+1)],1)),(0,.880,.002),(4,0,0),tint=lambda p:np.where(((np.abs(np.sin(np.arctan2(p[:,0],p[:,2])*4)))<.5)[:,None],col('e8dcc0'),col('4d7a52'))); m.put('head',lathe([(0,.108),(.080,.106),(.100,.098),(.096,.092),(0,.092)],0,40),(0,.880,.002),(4,0,0),tint=flat('4d7a52'))
    for y in(.30,.38,.46): m.put('body',hoop(.139-(y-.30)*.16,.0085,48,1.3,10),(0,y,0),tint=flat('b0402e'))
    wrists(m,('8fff7a',))
def cool():
    m=mouse('mouse_cool','4a4248',None,belly='8d7f7c',trousers='2a2430',ear=.95,feet='e8e0d8'); shades(m)
    vest=lambda p,d:d
    q=join(.05,ell((0,.255,-.005),(.157,.150,.147)),ell((0,.440,.0),(.126,.155,.113))); f=lambda p:np.maximum.reduce([q(p),.245-p[:,1],p[:,1]-.545,.012+.055*(p[:,2]>.0)*(1-np.clip((np.abs(p[:,0])-.02)/.03,0,1))*1.0]) if False else np.maximum.reduce([q(p),.245-p[:,1],p[:,1]-.545,(p[:,2]-.02)-(np.abs(p[:,0])-.045)*2.2])
    m.put('body',skin(f,(-.22,.2,-.2),(.22,.6,.2),.0125),tint=lambda p:np.outer(.8+.4*noise3(p*22,3),col('7a2f3c'))); necklace(m,('e8b84a',),.560,.100,1,.011,22); m.put('body',plate(crescent(.030),.010,.003),(0,.485,.112),(-8,0,20),tint=flat('f0c85a'),shiny=1)
    for i in range(6): m.put('head',lathe([(0,.075-.006*abs(i-2)),(.012,.030),(.020,0),(0,-.004)],0,14),(0,.880-.020*abs(i-2)**1.5*.55,.060-i*.034),(18-i*17,0,0),tint=flat('6fe06a'))
def sequins():
    m=mouse('mouse_sequins','cdb49c',None,belly='efe0cc'); q=join(.05,ell((0,.255,-.005),(.158,.170,.148)),ell((0,.440,.0),(.126,.158,.113))); f=lambda p:np.maximum.reduce([join(.03,q,cap((0,.12,0),(0,.30,0),.215,.140))(p),.105-p[:,1],p[:,1]-.500-.03*np.cos(p[:,0]*18)])
    m.put('body',skin(f,(-.27,.07,-.27),(.27,.58,.27),.0125),tint=lambda p:np.outer(.55+1.2*(noise3(p*70,2)>.62)+.2*noise3(p*9),col('7a5fd0')),shiny=1); m.put('body',hoop(.208,.014,60,1.0,10),(0,.112,0),tint=flat('d8c6ff',.7),shiny=1)
    for s in(-1,1): m.put('head',ball(.045,(1.25,.80,.42),18,11),(s*.052,.915,.055),(0,s*-15,s*26),tint=flat('ff5fae',.9))
    m.put('head',ball(.019,(1,1,.8),14,9),(0,.905,.070),tint=flat('ffd0e6')); necklace(m,('f4ead8',),.583,.098,1,.0100,24)
    for s in(-1,1): [m.put('head',rope([(s*(.070+.016*k),.817,.128),(s*(.080+.022*k),.838,.136)],.0032),tint=flat('140c14')) for k in(0,1)]
def granny():
    m=mouse('mouse_granny','b6aca6','5f7a68',stout=1.06,belly='e4dcd4',feet='6a4a3a'); q=join(.05,ell((0,.255,-.005),(.176,.185,.166)),ell((0,.440,.0),(.133,.160,.118))); f=lambda p:np.maximum.reduce([join(.03,q,cap((0,.10,0),(0,.30,0),.200,.150))(p),.070-p[:,1],p[:,1]-.330]); m.put('body',skin(f,(-.25,.04,-.25),(.25,.36,.25),.0125),tint=lambda p:np.where((noise3(p*34,4)>.66)[:,None],col('e8dcc0'),col('5a3a5e')))
    m.put('body',lathe([(.070,.0),(.130,-.030),(.185,-.105),(.205,-.165),(.197,-.170),(.170,-.100),(.118,-.028),(.066,-.004)],0,50,lambda q,g:q*np.stack([1+.035*np.sin(g*9),1+0*g,.88+.035*np.sin(g*9)],1)),(0,.590,0),tint=lambda p:np.outer(.8+.35*(np.sin(np.arctan2(p[:,0],p[:,2])*22)*np.sin(p[:,1]*150)>0),col('b0506a'))); m.put('body',ball(.018,(1,1,.5),14,9),(0,.548,.105),tint=flat('f0c85a'),shiny=1)
    for s in(-1,1): m.put('head',hoop(.040,.0055,26,1),(s*.066,.790,.148),(78,s*18,0),tint=flat('e0b85a'),shiny=1)
    m.put('head',rope([(-.026,.795,.160),(0,.802,.165),(.026,.795,.160)],.005),tint=flat('e0b85a'),shiny=1); m.put('head',ball(.066,(1,.86,1),24,14),(0,.930,-.055),tint=lambda p:np.outer(.8+.4*np.abs(np.sin(p[:,1]*160+p[:,0]*50)),col('e8e2dc'))); m.put('head',rope([(-.110,.950,-.060),(.110,.930,-.050)],.0050),tint=flat('6fe0ff'),shiny=2)
def frog():
    m=mouse('mouse_frog','8a7260','4f9a4a',trousers='4f9a4a',arms=.250,belly='9fd07a',feet='4f9a4a'); h=join(.03,ell((0,.785,-.030),(.172,.165,.150)),mirror(ell((.085,.945,.030),(.052,.050,.050)))); f=lambda p:np.maximum(h(p),-ell((0,.745,.130),(.128,.110,.150))(p)) 
    m.put('head',skin(f,(-.22,.55,-.22),(.22,1.03,.16),.0110),tint=lambda p:np.outer(.82+.35*noise3(p*16,3),col('4f9a4a')))
    for s in(-1,1): m.put('head',ball(.034,(1,1,.6),18,11),(s*.086,.955,.060),tint=flat('f4f0dc'),shiny=1); m.put('head',ball(.015,(1.4,1,.6),12,8),(s*.086,.955,.080),tint=flat('120c10'),shiny=1)
    necklace(m,('ff6fb0','8fff7a'),.575,.106); 
def bow(m,y=.560,z=.088,c='b8283c',k=1.0):
    for s in(-1,1): m.put('body',ball(.032*k,(1.2,.85,.5),16,10),(s*.034*k,y,z),(0,0,s*10),tint=flat(c))
    m.put('body',ball(.014*k,(1,1,.8),12,8),(0,y,z+.010),tint=flat(c,1.3))
def suit(m,c,y0=.215,open_=.030,w=1.0):
    q=join(.05,ell((0,.255,-.005),(.158*w,.168,.148*w)),ell((0,.440,.0),(.127*w,.158,.114*w))); f=lambda p:np.maximum.reduce([q(p),y0-p[:,1],p[:,1]-.565,(p[:,2]-.02)-(np.abs(p[:,0])-open_*np.clip((p[:,1]-.30)/.22,0,1)-.004)*6]); m.put('body',skin(f,(-.27,.15,-.25),(.27,.61,.25),.0125),tint=lambda p:np.outer(.8+.35*noise3(p*18,3),col(c)))
    for s in(-1,1): m.put('body',plate([(0,0),(.040,.030),(.030,.095),(.006,.130),(-.004,.06)] if s>0 else [(0,0),(-.040,.030),(-.030,.095),(-.006,.130),(.004,.06)],.008,.002),(s*.012,.405,.108*w),(-14,0,0),tint=flat(c,1.7)); 
    for y in(.300,.355): m.put('body',ball(.0095,(1,1,.5),12,8),(.0,y,.146*w-(y-.300)*.24),tint=flat('e0b85a'),shiny=1)
def bouncer():
    # everybody's idea of a wall, including the wall's
    m=mouse('mouse_bouncer','5a4c48','ece6da',stout=1.22,trousers='1c1a24',belly='a08c80',ear=.86,feet='141018',arms=0,tail=CURLED); suit(m,'23202c',w=1.24); bow(m,.545,.105,'14101a'); shades(m)
    for s,p in((1,'arm_l'),(-1,'arm_r')):
        x,y=SHOULDER; f=lambda p,s=s:np.maximum(chain([(s*x*.80,y,0),(s*(x+.012),y-.13,.006),(s*(x+.012),y-.240,.020)],[.064,.050,.041],10)(p),y-.236-p[:,1]); m.put(p,skin(f,(min(s*.02,s*.29),y-.29,-.10),(max(s*.02,s*.29),y+.09,.12),.0105),tint=lambda p:np.outer(.8+.35*noise3(p*18,3),col('23202c'))); m.put(p,hoop(.034,.010,24,1.4),(s*(x+.012),y-.240,.020),tint=flat('ece6da'))
    m.put('head',rope([(.150,.800,-.02),(.168,.760,.010),(.150,.700,.0),(.120,.640,-.03),(.100,.590,-.06)],.0055,26),tint=flat('e8dccb')); m.put('head',ball(.013,(1,1,1),12,8),(.155,.800,-.005),tint=flat('8fff7a',.6),shiny=2); m.put('body',plate([(-.026,-.016),(.026,-.016),(.026,.016),(-.026,.016)],.006,.002),(.088,.430,.108),(-10,28,0),tint=flat('f0dcae'))
def dj():
    m=mouse('mouse_dj','d8cfc4','2f3f7a',belly='f2ebe2',feet='b0402e',trousers='2a2430',arms=.13)
    m.put('head',rope([(math.sin(a)*.168,.775+math.cos(a)*.165,-.020) for a in np.linspace(-1.75,1.75,26)],.0130),tint=flat('b0402e'),shiny=1)
    for s in(-1,1): m.put('head',lathe([(0,.026),(.040,.024),(.054,.010),(.054,-.010),(.040,-.020),(0,-.020)],0,30),(s*.158,.760,-.012),(0,0,-90*s),tint=flat('1c1822'),shiny=1); m.put('head',lathe([(.030,.0),(.034,.004),(.030,.007),(0,.007)],0,26),(s*.180,.760,-.012),(0,0,-90*s),tint=flat('ffb03a',.8),shiny=2)
    m.put('body',plate(crescent(.052),.008,.002),(0,.420,.108),(-8,0,0),tint=flat('ffe9b0',.9)); wrists(m,('ffb03a','ff6fb0'))
def barkeep():
    m=mouse('mouse_barkeep','8f6b4e','ece6da',stout=1.10,trousers='3a2a24',belly='d8bfa4',arms=.20); suit(m,'6a2f3c',w=1.12,open_=.050); bow(m,.552,.096,'24505a')
    for s in(-1,1): m.put('head',rope([(0,.698,.212),(s*.045,.690,.205),(s*.095,.706,.180),(s*.112,.735,.165),(s*.092,.742,.165)],lambda t:.014*(1-t*.75),20),tint=flat('4a2f20'))
    f=lambda p:np.maximum.reduce([join(.05,ell((0,.255,-.005),(.176,.180,.166)),cap((0,.10,0),(0,.26,0),.160,.165))(p),.085-p[:,1],p[:,1]-.290,-p[:,2]+.045]); m.put('body',skin(f,(-.21,.05,-.02),(.21,.32,.21),.0120),tint=lambda p:np.outer(.85+.25*noise3(p*18,3),col('e8dcc0')))
def cloak():
    # keeps the coats, and most of a dream
    m=mouse('mouse_cloak','9a8474','4d6b72',stout=1.04,belly='d8c4b0',trousers='4a3a4e',arms=.24,feet='8e3247'); suit(m,'7a5a3c',w=1.06,open_=.060)
    m.put('head',shell([(.128,-.012),(.134,.0),(.128,.030),(.100,.075),(.062,.118),(.030,.150),(.0,.166),(.0,.160),(.090,.070),(.120,.020)],0,48),(0,.850,-.010),(-6,0,0),tint=lambda p:np.where((np.sin(p[:,1]*150)>0)[:,None],col('3f5a78'),col('e8dcc0'))); m.put('head',rope([(0,1.005,-.030),(.045,1.030,-.060),(.110,.985,-.085),(.140,.900,-.080)],lambda t:.034*(1-t*.62),18),tint=flat('3f5a78')); m.put('head',ball(.026,(1,1,1),16,10),(.143,.880,-.078),tint=flat('f2e8d4')); m.put('head',hoop(.130,.017,48,1.1,12),(0,.850,.0),(-6,0,0),tint=flat('f2e8d4'))
    for s in(-1,1): m.put('head',ball(.0315,(1.05,.70,.78),20,12),(s*.070,.806,.1185),(-14,s*22,0),tint=flat('8a7464')); m.put('head',rope([(s*.045,.797,.150),(s*.070,.790,.149),(s*.095,.797,.138)],.0028,10),tint=flat('3a2a28'))
for f in(raver,bucket,cool,sequins,granny,frog,bouncer,dj,barkeep,cloak):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('clubmice')
