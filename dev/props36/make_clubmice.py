# Who works at the Squeakeasy, and the first six of its guests; the others are in make_clubcast.py. The body is in mousekit.py.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from mousekit import *

def raver():
    m=mouse('mouse_raver','a08470','d8468c',arms=0); necklace(m,('ff6fb0','ffd24a','6fe0ff','8fff7a')); wrists(m,('6fe0ff','ffd24a','ff6fb0'))
    for s in(-1,1):
        m.put('head',chain_([(s*.075,.890,-.045),(s*.150,.955,-.060),(s*.205,.900,-.070)],.026),tint=flat('6fe0ff',.55)); m.put('head',hoop(.020,.009,20,1.2),(s*.105,.918,-.050),(0,0,s*50),tint=flat('ffd24a'),shiny=2)
    for k,(x,z) in enumerate(((-.05,.103),(0,.115),(.05,.103))): m.put('body',plate(star(.022,5,.45),.008,.002),(x,.42-.03*(k%2),z-.002),(-8,x*400,0),tint=flat('ffe27a',.8),shiny=2)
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
