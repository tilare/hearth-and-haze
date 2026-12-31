# The guests of the Squeakeasy, every one of them somebody else: nobody in there may look like anybody else. Body and
# common clothes are in mousekit.py; props/club/club_crowd.gd says who stands where. And what they drink out of.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from mousekit import *
cloth=lambda c,s=0,f=18,a=.35:(lambda p:np.outer(.82+a*noise3(p*f,s),col(c)))
def rings(c,d,n=60,axis=1): return lambda p:np.where((np.sin(p[:,axis]*n)>0)[:,None],col(c),col(d))*(.85+.25*noise3(p*18,3))[:,None]
def dots(c,d,n=30,t=.68): return lambda p:np.where((noise3(p*n,4)>t)[:,None],col(d),col(c))*(.85+.25*noise3(p*18,3))[:,None]
def bod(g,w=1.0): return join(.05,ell((0,.255,-.005),(.150*w+g,.165+g*.6,.140*w+g)),ell((0,.440,0),(.118*w+g,.150+g*.6,.105*w+g)))
def wear(m,g,y0,y1,tint,w=1.0,open_=None,skirt=None,shiny=0,h=.0125,frill=0,part='body'):
    # something that lies over the body from y0 to y1; open_ is half the gap in front, skirt (foot, radius) makes it flare
    q=bod(g,w); q=join(.03,q,cap((0,skirt[0],0),(0,.32,0),skirt[1],.13)) if skirt else q
    def f(p):
        a=np.arctan2(p[:,0],p[:,2]); d=[q(p)-(frill*np.sin(a*11)*sm(.36,y0,p[:,1]) if frill else 0),y0-p[:,1],p[:,1]-y1]
        if open_ is not None: d.append((p[:,2]-.02)-(np.abs(p[:,0])-open_*np.clip((p[:,1]-y0)/.25,.15,1))*4)
        return np.maximum.reduce(d)
    r=(skirt[1]+.05) if skirt else .23*w; m.put(part,skin(f,(-r,y0-.03,-r),(r,y1+.04,r),h),tint=tint if callable(tint) else cloth(tint),shiny=shiny)
def lies(f,y,n=60,up=0,lo=.02,hi=.34):
    # the outline of a shape at one height, so that what goes around it touches it all the way
    a=np.arange(n)/n*TAU; r0,r1=np.full(n,lo),np.full(n,hi)
    for _ in range(24): r=(r0+r1)/2; i=f(np.stack([np.sin(a)*r,np.full(n,y),np.cos(a)*r],1))<0; r0=np.where(i,r,r0); r1=np.where(i,r1,r)
    return np.stack([np.sin(a)*r0,np.full(n,y),np.cos(a)*r0],1)
def outline(g,w=1.0,skirt=None): q=bod(g,w); return join(.03,q,cap((0,skirt[0],0),(0,.32,0),skirt[1],.13)) if skirt else q
def belt(m,g,y,r,c,w=1.0,skirt=None,shiny=0,part='body'): m.put(part,rope(list(lies(outline(g,w,skirt),y)),r,0,True),tint=c if callable(c) else flat(c),shiny=shiny)
def stars(m,g,c,n,y0,y1,w=1.0,skirt=None,r=.020,shiny=0,seed=1,front=None):
    f=outline(g,w,skirt); G=2.39996
    for i in range(n):
        y=y0+(y1-y0)*((i+.5)/n); k=int(((i*G+seed)%TAU)/TAU*60)%60; p=lies(f,y)[k]; a=math.atan2(p[0],p[2]); e=lies(f,y+.02)[k]; tilt=math.degrees(math.atan2(np.hypot(p[0],p[2])-np.hypot(e[0],e[2]),.02)); m.put('body',plate(star(r*(.75+.25*(i%3)),5,.46),.008,.0025),p,(-tilt,math.degrees(a),0),tint=flat(c),shiny=shiny)
def hood(m,c,*more,tint=None,face=(.128,.112,.150),fy=.745):
    f0=join(.03,ell((0,.785,-.030),(.174,.165,.152)),*more); f=lambda p:np.maximum(f0(p),-ell((0,fy,.130),face)(p)); m.put('head',skin(f,(-.26,.55,-.24),(.26,1.10,.24),.0112),tint=tint or cloth(c,3,16))
def cuffs(m,c,y=.245,r=.036,k=.010,shiny=0):
    for s,p in((1,'arm_l'),(-1,'arm_r')): m.put(p,hoop(r,k,24,1.3,10),(s*(SHOULDER[0]+.012),SHOULDER[1]-y,.020),tint=flat(c),shiny=shiny)
def collar(m,c,r=.092,k=.020,y=.560,shiny=0,n=0,a=0): m.put('body',hoop(r,k,44,.9,12),(0,y,.002),(6,0,0),tint=cloth(c,2,40)) if not n else m.put('body',shell([(r-.012,.004),(r+a*.5,.012),(r+a,-.004),(r+a*.5,.004)],0,90,lambda q,g:q*np.stack([1+.06*np.sin(g*n)*(np.hypot(q[:,0],q[:,2])>r)]*3,1)*V(1,0,1)+q*V(0,1,0)+np.outer(np.sin(g*n)*.014*(np.hypot(q[:,0],q[:,2])>r),V(0,1,0))),(0,y,0),tint=flat(c),shiny=shiny)
def buttons(m,ys,c,z=.150,shiny=1,r=.0095,x=0): [m.put('body',ball(r,(1,1,.5),12,8),(x,y,z-(y-.30)*.26),tint=flat(c),shiny=shiny) for y in ys]
def lashes(m,c='140c14'):
    for s in(-1,1): [m.put('head',rope([(s*(.070+.016*k),.817,.128),(s*(.084+.024*k),.842,.137)],.0034),tint=flat(c)) for k in(0,1)]
def specs(m,c,r=.038,k=.0052,lens=None):
    for s in(-1,1):
        m.put('head',hoop(r,k,28,1),(s*.066,.793,.147),(78,s*18,0),tint=flat(c),shiny=1); m.put('head',rope([(s*.104,.800,.130),(s*.150,.805,.060),(s*.156,.800,0)],k,10),tint=flat(c),shiny=1)
        if lens: m.put('head',lathe([(0,.005),(r*.95,.003),(r*.95,-.003),(0,-.003)],0,24),(s*.066,.793,.147),(78,s*18,0),tint=flat(lens),shiny=1)
    m.put('head',rope([(-.028,.798,.160),(0,.805,.165),(.028,.798,.160)],k,8),tint=flat(c),shiny=1)
def top(m,prof,c,at=(0,.880,0),tilt=(4,0,0),seg=48,warp=None,tint=None,shiny=0): m.put('head',lathe(prof,0,seg,warp),at,tilt,tint=tint or cloth(c,4,30),shiny=shiny)
def locks(m,c,P,r=.022,end=.35): [m.put('head',rope(p,lambda t:r*(1-(1-end)*t),14),tint=cloth(c,5,60,.5)) for p in P]

def astronaut():
    m=mouse('mouse_astronaut','b89a80','e8e4de',stout=1.10,trousers='e8e4de',arms=.255,feet='c8c2bc',belly='e6d6c2'); wear(m,.014,.215,.560,'e8e4de',1.10); hood(m,'ece8e2'); m.put('head',hoop(.128,.024,54,.9),(0,.585,-.004),tint=flat('9aa4b4'),shiny=1)
    f=lambda p:np.maximum.reduce([ell((0,.815,-.02),(.186,.172,.170))(p),-ell((0,.815,-.02),(.150,.136,.138))(p),.885-.10*p[:,2]-p[:,1],-p[:,2]+.0]); m.put('head',skin(f,(-.2,.80,-.02),(.2,1.0,.17),.0100),tint=flat('d9a040'),shiny=1)
    m.put('body',stone((.120,.085,.040),3,12,.3,.1),(0,.400,.134),(-12,0,0),tint=flat('b9b4ae')); [m.put('body',ball(.012,(1,1,.6),14,9),(x,.412,.158),tint=flat(c,.8),shiny=2) for x,c in((-.034,'ff6a5a'),(0,'8fff7a'),(.034,'6fc8ff'))]; m.put('body',stone((.21,.25,.095),4,14,.3,.1),(0,.410,-.150),tint=cloth('cfcac4')); cuffs(m,'d8743a',.240); belt(m,.014,.290,.010,'d8743a',1.10)
def pirate():
    m=mouse('mouse_pirate','7a5a44','ece0cc',arms=.23,trousers='3a2a34',feet='241a1c',look=None); wear(m,.012,.235,.535,'5a2430',1.0,.030); [m.put('body',rope([(-.045,y+.006,.150-(y-.30)*.22),(0,y,.158-(y-.30)*.22),(.045,y+.006,.150-(y-.30)*.22)],.0055,8),tint=flat('c89a3a')) for y in(.32,.365,.41,.455)]; belt(m,.006,.262,.017,'c89a3a'); m.put('body',stone((.050,.042,.016),5,8,.3,.1),(0,.262,.166),tint=flat('f0d070'),shiny=1)
    f=lambda p:np.maximum(ell((0,.765,-.004),(.163,.150,.152))(p),.835-.10*p[:,2]-p[:,1]); m.put('head',skin(f,(-.2,.80,-.18),(.2,.94,.18),.0110),tint=cloth('b0283a')); [m.put('head',ball(.0125,(1,.45,1),12,7),(math.sin(a)*math.sin(b)*.162,.765+math.cos(b)*.149,math.cos(a)*math.sin(b)*.151),(math.degrees(b)*math.cos(a),0,-math.degrees(b)*math.sin(a)),tint=flat('f0e4d0')) for a,b in((0,.35),(1.1,.62),(-1.0,.60),(.35,.85),(2.4,.7),(-2.4,.75),(-.45,.9),(3.6,.3))]; locks(m,'b0283a',[[(-.13,.850,-.08),(-.19,.82,-.12),(-.21,.75,-.13)],[(-.13,.850,-.08),(-.16,.79,-.14),(-.165,.71,-.15)]],.024,.6)
    m.put('head',lathe([(0,.012),(.034,.010),(.042,0),(0,-.006)],0,26),(.068,.793,.161),(74,20,0),(1,1,1.1),tint=flat('120c10')); m.put('head',rope([(.100,.810,.122),(.150,.850,.02),(.10,.885,-.09)],.0055,14),tint=flat('120c10')); m.put('head',rope([(.034,.812,.152),(-.04,.850,.140),(-.10,.868,.10)],.0055,14),tint=flat('120c10')); m.put('head',hoop(.024,.0055,24,1),(-.195,.842,-.03),(90,0,0),tint=flat('f0c85a'),shiny=1)
def bee():
    m=mouse('mouse_bee','d8b070','1c1618',stout=1.08,arms=.25,feet='1c1618',belly='f0dcb0'); wear(m,.026,.150,.540,'f2b632',1.08); [belt(m,.022,y,.021,'1f181a',1.08) for y in(.200,.285,.370,.455)]
    for s in(-1,1): m.put('body',plate([(math.cos(a)*.085+.075,math.sin(a)*.055) for a in np.arange(26)/26*TAU],.008,.003),(s*.03,.500,-.140),(0,0 if s>0 else 180,s*32 if s>0 else 32),tint=flat('dcecf4')); m.put('body',plate([(math.cos(a)*.060+.055,math.sin(a)*.040) for a in np.arange(24)/24*TAU],.008,.003),(s*.03,.430,-.140),(0,0 if s>0 else 180,-14),tint=flat('c4dcec')); m.put('head',rope([(s*.035,.885,.02),(s*.06,.975,.035),(s*.105,1.02,.065)],.0070,14),tint=flat('1c1618')); m.put('head',ball(.022,(1,1,1),16,10),(s*.108,1.026,.068),tint=flat('ffc83a',.9),shiny=2)
    m.put('head',rope([(-.115,.880,-.02),(0,.905,.0),(.115,.880,-.02)],.0085,18),tint=flat('1c1618'))
def disco():
    m=mouse('mouse_disco','6a4a38','8a2a4a',arms=0,trousers='f0e8da',feet='f4ece0',belly='c8a488'); suit(m,'f0e8da',w=1.05,open_=.085)
    for s,p in((1,'arm_l'),(-1,'arm_r')):
        x,y=SHOULDER; f=lambda q,s=s:np.maximum(chain([(s*x*.84,y,0),(s*(x+.012),y-.13,.006),(s*(x+.012),y-.230,.018)],[.056,.044,.040],10)(q),y-.226-q[:,1]); m.put(p,skin(f,(min(s*.03,s*.27),y-.28,-.09),(max(s*.03,s*.27),y+.08,.11),.0105),tint=cloth('f0e8da'))
        m.put('body',plate([(0,0),(.075,.030),(.085,.075),(.018,.050)],.009,.003),(0,.520,.090),(-22,0 if s>0 else 180,0),tint=flat('b83a62'))
    m.put('head',skin(join(.05,ell((0,.905,-.035),(.185,.135,.165)),*[ell((math.sin(a)*.12,.92+.05*math.cos(a*2),math.cos(a)*.09-.05),.075) for a in np.arange(7)/7*TAU]),(-.24,.74,-.25),(.24,1.08,.16),.0125),tint=lambda p:np.outer(.55+.9*noise3(p*75,3),col('2a1a14'))); necklace(m,('f0c85a',),.530,.098,1,.0095,24); m.put('body',lathe([(0,.006),(.026,.004),(.030,0),(0,-.004)],0,28),(0,.448,.128),(80,0,0),tint=flat('f8d468'),shiny=1); specs(m,'f0c85a',.036,.0045,'8a4a1a')
def punk():
    m=mouse('mouse_punk','d8ccc4','1c181e',arms=0,belly='f0e6de',feet='221a20',ear=.95); wear(m,.016,.300,.545,'201a22',1.0,.040); wear(m,.012,.120,.300,lambda p:np.where((np.sin(np.arctan2(p[:,0],p[:,2])*12)>.55)[:,None],col('f0e0c8'),np.where((np.sin(p[:,1]*110)>.5)[:,None],col('241820'),col('b02838'))),1.0,None,(.12,.175),frill=.010,h=.0085)
    for i,(x,z,a) in enumerate(((0,.075,20),(-.05,.05,10),(.05,.05,10),(0,.01,-8),(-.065,-.02,-20),(.065,-.02,-20),(0,-.06,-40),(-.04,-.09,-60),(.04,-.09,-60))): m.put('head',lathe([(0,.165),(.010,.110),(.024,.040),(.030,0),(0,-.01)],0,14),(x,.870,z),(a,0,-x*420),tint=flat(('ff5fae','d83a8a')[i%2]))
    for s,p in((1,'arm_l'),(-1,'arm_r')): [m.put(p,lathe([(0,.016),(.0065,0),(0,-.004)],0,10),(s*(SHOULDER[0]+.012)+math.sin(a)*.036,SHOULDER[1]-.215,.018+math.cos(a)*.036),(90,math.degrees(a),0),tint=flat('c8d0dc'),shiny=1) for a in np.arange(7)/7*TAU]; m.put(p,hoop(.034,.013,24,1.2),(s*(SHOULDER[0]+.012),SHOULDER[1]-.215,.018),tint=flat('1a1418'))
    m.put('body',hoop(.082,.014,36,1.2),(0,.570,.004),tint=flat('1a1418')); [m.put('body',lathe([(0,.016),(.0065,0),(0,-.004)],0,10),(math.sin(a)*.092,.570,math.cos(a)*.092),(90,math.degrees(a),0),tint=flat('c8d0dc'),shiny=1) for a in np.linspace(-1.5,1.5,8)]; m.put('head',hoop(.016,.0042,20,1),(.030,.708,.214),(90,0,0),tint=flat('d8dce4'),shiny=1); lashes(m)
def grandpa():
    m=mouse('mouse_grandpa','c4bcb4','d8c8a8',stout=1.12,arms=.25,trousers='6a5642',feet='4a3020',belly='ece4dc'); wear(m,.012,.235,.540,lambda p:np.outer(.8+.4*(np.sin(p[:,1]*190)>0),col('7a8a4e')),1.12,.045); buttons(m,(.270,.315),'e0b060',.172); 
    f=lambda p:np.maximum.reduce([ell((0,.905,.015),(.158,.052,.165))(p),.888-p[:,1]]); m.put('head',skin(f,(-.2,.86,-.18),(.2,.98,.2),.0110),tint=lambda p:np.where((np.sin(p[:,0]*170)*np.sin(p[:,2]*170)>.1)[:,None],col('6a5a48'),col('8a7a62'))); m.put('head',shell([(.10,.004),(.165,-.002),(.180,-.010),(.165,-.012),(.10,-.004)],0,40,lambda q,g:q*np.stack([1+0*g,1+0*g,np.where(np.cos(g)>0,1.0,.2)],1)),(0,.893,.040),(10,0,0),tint=cloth('5a4c3c'))
    for s in(-1,1): m.put('head',rope([(0,.706,.214),(s*.050,.690,.212),(s*.100,.662,.186)],lambda t:.024*(1-t*.75),18),tint=lambda p:np.outer(.85+.3*np.sin(p[:,0]*260),col('f0ece6'))); m.put('head',rope([(s*.045,.836,.142),(s*.080,.846,.130),(s*.112,.830,.112)],.0115,12),tint=flat('f0ece6'))
    specs(m,'8a6a3a',.034); bow(m,.556,.098,'7a2a3a')
def painter():
    m=mouse('mouse_painter','a89078','f0ead8',arms=.24,trousers='2a3248',feet='6a4a30'); wear(m,.007,.235,.555,'f2ecdc'); [belt(m,.004,y,.0085,'2a3a6a') for y in(.255,.295,.335,.375,.415,.455,.495)]; 
    for s,p in((1,'arm_l'),(-1,'arm_r')): [m.put(p,hoop(.043-.004*i,.0065,26,1.2,8),(s*(SHOULDER[0]+.008),SHOULDER[1]-.055-i*.045,.004),tint=flat('2a3a6a')) for i in range(4)]
    f=join(.02,lambda p:ell((.035,.925,-.012),(.178,.042,.165),(0,0,-10))(p),cap((.05,.95,-.01),(.055,.985,-.01),.010)); m.put('head',skin(f,(-.2,.86,-.22),(.25,1.02,.2),.0112),tint=cloth('a8283a',2,24)); m.put('body',hoop(.092,.026,44,.8),(0,.568,.002),(8,0,0),tint=rings('e0a83a','c8702a',60)); m.put('body',rope([(.05,.545,.095),(.075,.47,.130),(.065,.40,.145)],.021,14),tint=rings('e0a83a','c8702a',60)); m.put('head',rope([(-.030,.704,.214),(0,.700,.226),(.030,.704,.214)],.0060,10),tint=flat('241810'))
    for i,(c,x,y) in enumerate((('3f8ad8',-.06,.33),('e05a3a',.04,.29),('6ab04a',-.02,.40))): m.put('body',ball(.017,(1,.8,.35),14,9),(x,y,.148-(y-.3)*.24),(0,x*300,0),tint=flat(c))
def unicorn():
    m=mouse('mouse_unicorn','c8a890','c8a8e8',stout=1.08,arms=.25,trousers='c8a8e8',feet='f0a8d0',belly='f4e8f4'); wear(m,.014,.150,.560,lambda p:np.where(((np.hypot(p[:,0]/.75,(p[:,1]-.33)/1.2)<.105)&(p[:,2]>0))[:,None],col('f6ecf6'),col('c4a2e6'))*(.85+.25*noise3(p*18,3))[:,None],1.08); hood(m,'c4a2e6',mirror(ell((.105,.955,-.02),(.032,.070,.022),(0,0,-20))))
    m.put('head',lathe([(0,.150),(.010,.110),(.020,.050),(.027,0),(0,-.01)],24,30,lambda q,g:q*np.stack([1+.13*np.sin(g*2+q[:,1]*130)]*3,1)*V(1,0,1)+q*V(0,1,0)),(0,.935,.060),(26,0,0),tint=flat('ffe08a',.8),shiny=2)
    for i,c in enumerate(('ff7ab0','ffb05a','ffe27a','7ae0a0','6ac0ff','a88aff')): a=i*.36; m.put('head',ball(.040,(1,.9,.8),16,10),(.012*(-1)**i,.780+math.cos(a*.9)*.185,-.030-math.sin(a)*.150),(0,0,i*30),tint=cloth(c,i,60,.5))
def cowboy():
    m=mouse('mouse_cowboy','c09468','9a4a3a',arms=.24,trousers='3f5678',feet='6a3e24'); wear(m,.013,.240,.540,'8a5a34',1.0,.045); [m.put('body',rope([(math.sin(a)*.166,.262,math.cos(a)*.158),(math.sin(a)*.178,.215,math.cos(a)*.170)],.0070,6),tint=flat('9c6a40')) for a in np.linspace(.5,5.78,24)]
    w=lambda q,g:q+np.outer(np.abs(np.sin(g))**2*.055*sm(.11,.20,np.hypot(q[:,0],q[:,2])),V(0,1,0)); m.put('head',shell([(.108,.015),(.150,.004),(.205,.004),(.232,.012),(.205,-.006),(.150,-.008),(.104,.000)],0,60,w),(0,.888,.002),(5,0,0),tint=cloth('b98a54',3,26)); m.put('head',lathe([(0,.098),(.045,.100),(.078,.112),(.094,.095),(.108,.010),(.108,-.01),(0,-.01)],22,48,lambda q,g:q*np.stack([1-.16*np.exp(-((np.cos(g)-1)/.12)**2)*(q[:,1]>.05)*1.0,1+0*g,1-.10*np.exp(-((np.cos(g)-1)/.12)**2)*(q[:,1]>.05)],1)),(0,.888,.002),(5,0,0),tint=cloth('b98a54',3,26)); m.put('head',hoop(.108,.010,44,1.3),(0,.908,.0),(5,0,0),tint=flat('5a2a1c'))
    f=lambda p:np.maximum(join(.02,ell((0,.560,.02),(.112,.036,.106)),ell((0,.500,.108),(.070,.075,.022),(-14,0,0)))(p),0*p[:,0]-1); m.put('body',skin(f,(-.14,.40,-.12),(.14,.62,.16),.0075),tint=dots('c83a34','f4e8d4',40,.66)); m.put('body',plate(star(.030,5,.5),.008,.0025),(-.078,.425,.112),(-10,-26,0),tint=flat('f0cc6a'),shiny=1); m.put('head',rope([(-.028,.698,.212),(-.095,.690,.235)],.0045,6),tint=flat('d8c070'))
def ballerina():
    m=mouse('mouse_ballerina','e8dcd4','f0a0b8',arms=.02,feet='f0a0b8',belly='f8f0ea',ear=1.05); wear(m,.007,.215,.480,'ee98b4'); 
    for i,(r,y,c) in enumerate(((.235,.262,'f8c0d0'),(.262,.248,'f4aec4'),(.245,.232,'fad0dc'))): m.put('body',shell([(.128,.010),(r*.7,.022),(r,.0),(r*.7,.010),(.128,-.004)],0,110,lambda q,g,i=i:q+np.outer(np.sin(g*22+i)*.012*sm(.13,.24,np.hypot(q[:,0],q[:,2])),V(0,1,0))),(0,y,0),tint=flat(c))
    m.put('head',ball(.048,(1,.95,1),22,14),(0,.950,-.040),tint=cloth('d8c4b4',2,70)); m.put('head',hoop(.044,.011,30,1),(0,.918,-.036),tint=flat('f0a0b8')); m.put('body',rope([(-.075,.545,.070),(-.082,.46,.092)],.008),tint=flat('f4b8c8')); m.put('body',rope([(.075,.545,.070),(.082,.46,.092)],.008),tint=flat('f4b8c8')); lashes(m); [m.put('head',ball(.024,(1,1,.4),14,9),(s*.098,.728,.140),(0,s*34,0),tint=flat('f0a0a8')) for s in(-1,1)]
    for s,p in((1,'leg_l'),(-1,'leg_r')): [m.put(p,hoop(.046,.006,24,1.2),(s*.090,y,0),(18*(-1)**i,0,0),tint=flat('f4b8c8')) for i,y in enumerate((.075,.105))]
def bathrobe():
    m=mouse('mouse_bathrobe','9a8a7e','8ac0c8',stout=1.10,arms=.255,feet='f0b8c8',belly='dccfc4'); wear(m,.022,.075,.555,lambda p:np.outer(.75+.5*noise3(p*85,3),col('86bcc6')),1.10,.028,(.08,.190)); belt(m,.020,.300,.014,'d8eef0',1.10,(.08,.190)); [m.put('body',rope([(.02,.300,.196),(.02+s*.03,.24,.208),(.02+s*.035,.18,.214)],.011,10),tint=flat('d8eef0')) for s in(-1,1)]; cuffs(m,'d8eef0',.232,.040,.014); collar(m,'d8eef0',.088,.024,.556)
    f=join(.03,ell((0,.905,-.010),(.150,.075,.145)),chain([(-.10,.93,.05),(-.02,1.005,.02),(.09,.985,-.05),(.10,.93,-.10)],[.045,.062,.055,.030],14)); m.put('head',skin(f,(-.2,.83,-.2),(.2,1.10,.2),.0115),tint=lambda p:np.outer(.72+.35*(np.sin((p[:,0]*1.0+p[:,1]*1.4)*110)>0)+.2*noise3(p*85,3),col('e8eef0')))
    for s in(-1,1): m.put('head',lathe([(0,.010),(.032,.008),(.036,0),(0,-.006)],0,24),(s*.071,.793,.142),(74,s*20,0),tint=lambda p:np.where((np.hypot(p[:,0],p[:,2])<.012)[:,None],col('d8ecb0'),col('7ab85a')))
def knight():
    m=mouse('mouse_knight','8a7462',None,trousers='6a6e7c',arms=0,feet='9aa0ae',belly='c8b098'); wear(m,.014,.250,.545,lambda p:np.outer(.75+.6*noise3(p*60,3),col('a8aebc')),1.0,shiny=1); m.put('body',plate(crescent(.050),.010,.003),(0,.410,.128),(-10,0,0),tint=flat('b8483a')); 
    for i in range(9): a=i/9*TAU; m.put('body',plate([(-.034,.05),(.034,.05),(.036,-.02),(0,-.055),(-.036,-.02)],.007,.0025),(math.sin(a)*.160,.225,math.cos(a)*.152),(-14,math.degrees(a),0),tint=flat(('8a2a34','c8b060')[i%2]))
    for s,p in((1,'arm_l'),(-1,'arm_r')):
        x,y=SHOULDER; m.put(p,ball(.062,(1,.72,1),24,14),(s*(x+.004),y+.004,0),(0,0,s*-24),tint=flat('b4bac8'),shiny=1); [m.put(p,hoop(.041-.003*i,.012,26,1.2),(s*(x+.012),y-.10-.035*i,.006+.004*i),tint=flat(('a4aab8','8a90a0')[i%2]),shiny=1) for i in range(5)]
    f=lambda p:np.maximum.reduce([ell((0,.795,-.018),(.176,.160,.158))(p),-ell((0,.795,-.018),(.148,.130,.132))(p),-ell((0,.740,.130),(.130,.090,.16))(p),.690-p[:,1]]); m.put('head',skin(f,(-.2,.66,-.2),(.2,.98,.17),.0098),tint=lambda p:np.outer(.85+.25*noise3(p*50,3),col('b0b6c4')),shiny=1); m.put('head',rope([(0,.86,.138),(0,.955,.02),(0,.90,-.13),(0,.80,-.176)],.011,20),tint=flat('d8b050'),shiny=1)
    locks(m,'b8283c',[[(0,.950,-.02),(.012*k,1.05,-.05-.01*k),(.03*k,1.02,-.16),(.045*k,.92,-.21)] for k in(-1,0,1)],.026,.4)
def sailor():
    m=mouse('mouse_sailor','d0b090','f4f0e8',arms=.25,trousers='f4f0e8',feet='1c2440',belly='f0e0cc',stout=1.04); wear(m,.008,.240,.550,'f2eee6',1.04); f=lambda p:np.maximum.reduce([ell((0,.535,0),(.150,.060,.135))(p),-ell((0,.62,.0),(.085,.10,.080))(p),-(p[:,2]+.02)*0-1]); m.put('body',skin(f,(-.18,.44,-.18),(.18,.62,.18),.0105),tint=lambda p:np.where((np.abs(np.hypot(p[:,0],p[:,2]*1.1)-.128)<.006)[:,None],col('f4f0e8'),col('24386a'))); bow(m,.500,.128,'b8283c',1.1)
    m.put('head',lathe([(0,.062),(.110,.066),(.150,.052),(.140,.030),(.112,.018),(.112,-.012),(0,-.012)],26,50),(0,.892,-.004),(-6,0,0),tint=cloth('f4f0e8',3)); m.put('head',hoop(.113,.013,48,1.4),(0,.894,-.004),(-6,0,0),tint=flat('24386a')); m.put('head',ball(.020,(1,1,1),16,10),(0,.962,.0),tint=flat('b8283c')); locks(m,'24386a',[[(s*.02,.885,-.110),(s*.04,.83,-.165),(s*.055,.755,-.18)] for s in(-1,1)],.011,.9); cuffs(m,'24386a',.238,.034,.009)
def hippie():
    c=['e05a8a','f0a83a','f0e05a','6ac07a','5a8ae0','a06ad0']; tie=lambda p:np.array([col(k) for k in c])[(np.hypot(p[:,0]+.02,p[:,1]-.40)*42+np.arctan2(p[:,1]-.40,p[:,0]+.02)*1.0).astype(int)%6]*(.8+.35*noise3(p*26,3))[:,None]
    m=mouse('mouse_hippie','a88058','e05a8a',arms=.13,trousers='4a648a',belly='dcc4a4'); wear(m,.010,.225,.550,tie); L=[]
    for s in(-1,1):
        for k in range(5): z=.075-k*.045; L.append([(s*.02,.898,z*.7),(s*.120,.868,z),(s*(.178+.004*k),.77,z),(s*(.172+.006*k),.64+.02*(k%2),z-.01)])
    L+=[[(x,.885,-.085),(x*1.5,.82,-.160),(x*1.6,.70,-.165),(x*1.5,.58+.02*(i%2),-.150)] for i,x in enumerate((-.09,-.045,0,.045,.09))]; locks(m,'6a4424',L,.030,.45); m.put('head',hoop(.158,.0095,56,1.6),(0,.848,-.008),(-6,0,0),tint=rings('e0a83a','7a3a5a',150,0)); specs(m,'d8a84a',.036,.0045,'d86a9a')
    for s,p in((1,'leg_l'),(-1,'leg_r')): m.put(p,lathe([(0,.09),(.050,.09),(.062,.050),(.082,.018),(0,.018)],14,28),(s*.090,0,.004),tint=cloth('4a648a',5,30))
    m.put('body',hoop(.036,.0055,32,1),(0,.425,.118),(80,0,0),tint=flat('f0c85a'),shiny=1); [m.put('body',rope([(0,.425,.120),(math.sin(a)*.036,.425+math.cos(a)*.036,.120-math.cos(a)*.007)],.0045,3),tint=flat('f0c85a'),shiny=1) for a in(0,math.pi,2.3,-2.3)]; necklace(m,('8a5a34',),.555,.098,0,.0085,26)
def aerobics():
    m=mouse('mouse_aerobics','c8b8ac','3fd0c0',arms=0,trousers='f04a9a',belly='f0e4da'); wear(m,.007,.190,.530,lambda p:np.where((np.sin((p[:,1]+np.abs(p[:,0])*.9)*66)>0)[:,None],col('38c8ba'),col('f6e84a'))*(.88+.2*noise3(p*18))[:,None],h=.0085); m.put('head',hoop(.158,.017,56,1.4),(0,.850,-.004),(-8,0,0),tint=lambda p:np.outer(.7+.5*noise3(p*90,3),col('f6e84a')))
    for s,p in((1,'leg_l'),(-1,'leg_r')): [m.put(p,hoop(.044+.004*(i%2),.012,28,.9),(s*.088,.062+i*.018,.0),tint=flat(('f6e84a','f07ab8')[i%2])) for i in range(4)]
    for s,p in((1,'arm_l'),(-1,'arm_r')): m.put(p,hoop(.034,.015,26,1.4),(s*(SHOULDER[0]+.012),SHOULDER[1]-.225,.018),tint=lambda p:np.outer(.7+.5*noise3(p*90,3),col('f04a9a')))
    m.put('head',rope([(.02,.900,-.05),(.075,.985,-.07),(.135,1.0,-.10),(.170,.93,-.12)],lambda t:.036*(1+math.sin(t*3.1)*.35-t*.5),18),tint=cloth('e0b060',4,70,.6)); m.put('head',hoop(.030,.013,24,1),(.040,.925,-.055),(0,0,-40),tint=flat('f04a9a')); lashes(m)
def fan():
    # came as the large one from downstairs, whose robe they have only ever seen from below
    m=mouse('mouse_fan','b0a090','4a2f6a',arms=.255,stout=1.02); wear(m,.016,.030,.555,'4a2f6a',1.02,None,(.035,.190),frill=.008); belt(m,.016,.300,.012,'d8a84a',1.02,(.035,.190)); stars(m,.014,'f0cc6a',26,.08,.27,1.02,(.035,.190),.026); stars(m,.014,'f0cc6a',10,.34,.50,1.02,(.035,.190),.020,seed=2); cuffs(m,'d8a84a',.240,.040,.011)
    m.put('head',shell([(.112,.006),(.165,.0),(.205,-.012),(.165,-.012),(.108,-.006)],0,60,lambda q,g:q+np.outer(np.sin(g*3)*.012*sm(.11,.2,np.hypot(q[:,0],q[:,2])),V(0,1,0))),(0,.890,-.004),(4,0,0),tint=cloth('4a2f6a')); m.put('head',rope([(0,.880,-.004),(0,.965,-.006),(.012,1.050,-.020),(.050,1.115,-.050),(.105,1.120,-.075)],lambda t:.112*(1-t)**.85+.010,30),tint=cloth('4a2f6a')); [m.put('head',plate(star(.020,5,.46),.010,.003),(math.sin(a)*r,y,math.cos(a)*r-.010),(-14,math.degrees(a),0),tint=flat('f0cc6a')) for a,r,y in((.9,.092,.965),(-.8,.088,.975),(2.4,.094,.965),(-2.3,.090,.97),(.2,.070,1.015),(1.9,.064,1.03),(-1.6,.060,1.03))]; m.put('head',hoop(.110,.012,48,1.5),(0,.905,-.004),(4,0,0),tint=flat('d8a84a')); m.put('head',plate(star(.030,5,.5),.008,.002),(0,.912,.112),(-8,0,0),tint=flat('ffe08a',.8),shiny=2)
    # a beard of cotton wool, on a string
    f=join(.03,ell((0,.655,.150),(.080,.055,.050)),ell((0,.580,.160),(.062,.075,.040)),ell((0,.505,.158),(.034,.055,.028)),mirror(ell((.085,.700,.110),(.035,.045,.040)))); m.put('head',skin(f,(-.15,.42,.05),(.15,.77,.23),.0098),tint=lambda p:np.outer(.78+.35*noise3(p*70,3),col('f4f0ea'))); [m.put('head',rope([(s*.095,.725,.110),(s*.150,.790,.02),(s*.150,.85,-.04)],.0028,12),tint=flat('241810')) for s in(-1,1)]
def swimmer():
    m=mouse('mouse_swimmer','bca48c',None,trousers='d84a3a',feet='2fa0a8',belly='ecdcc8',stout=1.06); r=lambda p:np.where((np.sin(np.arctan2(p[:,0],p[:,2])*5)>0)[:,None],col('e8483c'),col('f6f0e4'))*(.9+.15*noise3(p*18))[:,None]; m.put('body',hoop(.198,.050,64,.85,18),(0,.300,.0),tint=r,shiny=1); m.put('body',rope([(0,.310,.225),(0,.385,.262),(0,.440,.250),(0,.455,.285)],lambda t:.034-.010*math.sin(t*3)*(t<.8),18),tint=flat('f6d84a'),shiny=1); m.put('body',ball(.036,(1,1,1.05),20,12),(0,.460,.270),tint=flat('f6d84a'),shiny=1); m.put('body',lathe([(0,.030),(.010,.016),(.014,0),(0,-.004)],0,14),(0,.452,.300),(90,0,0),tint=flat('f08a2a'),shiny=1); [m.put('body',ball(.0060,(1,1,1),10,7),(s*.017,.472,.298),tint=flat('120c10'),shiny=1) for s in(-1,1)]
    f=lambda p:np.maximum(ell((0,.768,-.010),(.164,.150,.156))(p),.830-.25*p[:,2]-p[:,1]); m.put('head',skin(f,(-.2,.78,-.2),(.2,.94,.18),.0110),tint=lambda p:np.where((np.abs(p[:,0])<.022)[:,None],col('f6f0e4'),col('2f7ac0'))); 
    for s in(-1,1): m.put('head',hoop(.036,.012,28,1.2),(s*.062,.846,.128),(58,s*20,0),tint=flat('f0a02a'),shiny=1); m.put('head',lathe([(0,.006),(.034,.004),(.034,-.004),(0,-.004)],0,24),(s*.062,.846,.128),(58,s*20,0),tint=flat('6ac8d8'),shiny=1)
    m.put('head',rope([(.060,.690,.200),(.135,.695,.175),(.185,.76,.10),(.190,.90,.05),(.185,1.03,.03)],.0135,26),tint=lambda p:np.where((p[:,1]>.965)[:,None],col('f08a2a'),col('30b0b8')),shiny=1)
def diva():
    m=mouse('mouse_diva','f0ece8','a81c3c',arms=0,belly='ffffff',stout=1.10,ear=.95); wear(m,.012,.030,.500,lambda p:np.outer(.6+1.0*(noise3(p*80,2)>.6)+.2*noise3(p*9),col('b01c40')),1.10,None,(.035,.170),shiny=1)
    f=join(.03,chain([(-.20,.42,.10),(-.165,.52,.05),(-.08,.575,-.06),(.08,.575,-.06),(.165,.52,.05),(.19,.40,.11),(.20,.29,.12)],[.034,.044,.046,.046,.044,.040,.030],30)); m.put('body',skin(push(f,lambda p:.014*noise3(p*60,3)),(-.27,.22,-.14),(.27,.66,.19),.0105),tint=lambda p:np.outer(.6+.7*noise3(p*60,3),col('f4c8d8')))
    m.put('head',skin(join(.03,ell((0,.905,-.005),(.150,.072,.142)),ell((0,.955,-.02),(.095,.060,.09))),(-.2,.83,-.2),(.2,1.04,.2),.0115),tint=lambda p:np.outer(.75+.35*(np.sin((p[:,0]+p[:,1]*2)*90)>0),col('8a2a6a'))); m.put('head',ball(.026,(1,1.2,.7),18,12),(0,.930,.138),tint=flat('6fe0ff',.6),shiny=2); m.put('head',hoop(.030,.0055,26,1),(0,.930,.136),(84,0,0),tint=flat('f0c85a'),shiny=1); m.put('head',rope([(0,.955,.125),(-.01,1.05,.11),(-.05,1.13,.06),(-.10,1.13,.02)],lambda t:.010+.020*math.sin(t*3.1),20),tint=cloth('f4c8d8',2,80,.6)); lashes(m); necklace(m,('f4ead8',),.572,.098,1,.0110,20)
    [m.put('head',ball(.013,(1,1.5,1),12,8),(s*.172,.800,-.02),tint=flat('f0c85a'),shiny=1) for s in(-1,1)]; m.put('head',rope([(-.022,.697,.212),(0,.691,.222),(.022,.697,.212)],.0080,10),tint=flat('c01c38'),shiny=1)
def rocker():
    m=mouse('mouse_rocker','5e5048','18161a',arms=.12,trousers='2e3a52',feet='18161a',belly='a08c7c'); wear(m,.008,.220,.550,'1a181c'); m.put('body',plate([(.012,.075),(-.042,-.008),(-.006,-.004),(-.022,-.078),(.044,.016),(.008,.012)],.010,.003),(0,.415,.128),(-11,0,0),tint=flat('f0d060')); m.put('body',plate(disc(.078),.004,.001),(0,.415,.121),(-11,0,0),tint=flat('b02a38')); L=[]
    for s in(-1,1):
        for k in range(4): z=.085-k*.050; L.append([(s*.012,.898,z*.6),(s*.105,.880,z),(s*.170,.79,z+.01),(s*.165,.66,z),(s*.150,.52+.03*(k%2),z-.01)])
    L+=[[(x,.890,-.080),(x*1.5,.83,-.160),(x*1.7,.70,-.170),(x*1.6,.50+.03*(i%2),-.150)] for i,x in enumerate((-.09,-.045,0,.045,.09))]; locks(m,'2a1410',L,.031,.30); m.put('head',rope([(-.05,.905,.075),(.02,.880,.125),(.055,.830,.160)],lambda t:.026*(1-t*.6),12),tint=cloth('2a1410',5,60,.5)); wrists(m,()); 
    for s,p in((1,'arm_l'),(-1,'arm_r')): m.put(p,hoop(.034,.014,24,1.5),(s*(SHOULDER[0]+.012),SHOULDER[1]-.220,.018),tint=flat('6a4a30'))
    m.put('body',rope([(.10,.245,.125),(.155,.20,.10),(.165,.22,.02),(.150,.25,-.04)],.0060,20),tint=flat('c8ccd8'),shiny=1)
def shark():
    m=mouse('mouse_shark','b09880','6a8298',stout=1.08,arms=.25,trousers='6a8298',feet='6a8298',belly='e8e4dc'); g=lambda p:np.where(((np.abs(p[:,0])<.085)&(p[:,2]>0)&(p[:,1]<.56))[:,None],col('eceae4'),col('66809a'))*(.85+.25*noise3(p*18,3))[:,None]; wear(m,.014,.150,.560,g,1.08); hood(m,'66809a',ell((0,.870,.055),(.135,.075,.135)),face=(.122,.086,.150),fy=.728); m.put('body',plate([(0,.09),(-.10,.02),(-.115,-.05),(-.02,-.075),(.0,-.04)],.026,.010),(0,.400,-.150),(0,90,0),tint=cloth('5a728a')) 
    [m.put('head',lathe([(0,-.030),(.012,-.004),(.013,.004),(0,.004)],0,10),(math.sin(a)*.128,.838-.012*abs(a),.030+math.cos(a)*.118),tint=flat('fbf8f0'),shiny=1) for a in np.linspace(-1.25,1.25,9)]; [m.put('head',ball(.019,(1,1.1,.7),16,10),(s*.112,.905,.095),(0,s*50,0),tint=flat('0c0a10'),shiny=1) for s in(-1,1)]
def detective():
    m=mouse('mouse_detective','8a7058','c4a878',stout=1.05,arms=.255,feet='4a3024',belly='d8c0a4'); wear(m,.018,.090,.555,'bea070',1.05,.020,(.10,.178)); belt(m,.016,.310,.013,'8a6a40',1.05,(.10,.178)); m.put('body',stone((.046,.042,.018),6,8,.3,.1),(.0,.310,.186),tint=flat('5a3a20')); [m.put('body',ball(.0095,(1,1,.5),12,8),(s*.050,y,.158-(y-.36)*.25),tint=flat('5a3a20'),shiny=1) for s in(-1,1) for y in(.375,.435)]; [m.put('body',plate([(0,0),(.070,.015),(.095,.090),(.030,.075)],.011,.004),(0,.490,.098),(-24,0 if s>0 else 180,0),tint=cloth('ae9060')) for s in(-1,1)]; collar(m,'ae9060',.090,.022,.575)
    w=lambda q,g:q+np.outer((np.cos(g)*-.020+.008*np.abs(np.sin(g)))*sm(.11,.2,np.hypot(q[:,0],q[:,2])),V(0,1,0)); m.put('head',shell([(.108,.010),(.150,.0),(.196,-.002),(.150,-.010),(.104,-.004)],0,60,w),(0,.885,.0),(6,0,0),tint=cloth('5a4a3e')); m.put('head',lathe([(0,.080),(.050,.082),(.088,.094),(.104,.070),(.110,.0),(0,-.004)],24,48),(0,.885,0),(6,0,0),tint=cloth('5a4a3e')); m.put('head',hoop(.110,.012,48,1.7),(0,.903,0),(6,0,0),tint=flat('241a1a')); m.put('head',rope([(.020,.694,.214),(.050,.682,.250),(.056,.690,.262)],.0085,10),tint=flat('5a2f1c')); m.put('head',lathe([(0,0),(.016,.002),(.019,.018),(.017,.026),(.012,.024),(0,.022)],0,20),(.057,.688,.265),tint=flat('6a3820'))
def flapper():
    m=mouse('mouse_flapper','b89c84','2f8a7a',arms=0,belly='ecdccc'); wear(m,.010,.215,.505,lambda p:np.outer(.6+1.0*(np.sin(p[:,0]*150)*np.sin(p[:,1]*150)>.45),col('2f8f80')),shiny=1); [m.put('body',rope([(math.sin(a)*.158,y,math.cos(a)*.150),(math.sin(a)*(.176+.004*(i%2)),y-.040,math.cos(a)*.168),(math.sin(a)*.178,y-.078,math.cos(a)*.170)],.0068,8),tint=flat(('3fae9a','f0cc7a')[i%4==0])) for y in(.235,.300) for i,a in enumerate(np.arange(36)/36*TAU)]
    f=lambda p:np.maximum(ell((0,.775,-.022),(.176,.156,.160))(p),-ell((0,.715,.115),(.140,.130,.15))(p)); m.put('head',skin(f,(-.22,.60,-.22),(.22,.96,.18),.0112),tint=lambda p:np.outer(.7+.4*np.abs(np.sin(np.arctan2(p[:,0],p[:,2])*16)),col('1a1216'))); m.put('head',hoop(.163,.011,56,1.6),(0,.858,-.006),(-6,0,0),tint=flat('f0cc7a'),shiny=1); m.put('head',rope([(.135,.86,.085),(.165,.97,.075),(.150,1.09,.03),(.10,1.13,-.01)],lambda t:.008+.022*math.sin(t*3.0),22),tint=cloth('f4ecdc',2,90,.6)); m.put('head',ball(.017,(1,1.2,.8),14,9),(.133,.862,.095),tint=flat('ff5f7a',.7),shiny=2); lashes(m); necklace(m,('f4ead8',),.520,.110,1,.0088,30)
def gentleman():
    m=mouse('mouse_gentleman','7e746c','f0ece2',arms=0,trousers='3a3440',feet='141018',belly='c8beb4'); suit(m,'54306a',w=1.04,open_=.055); bow(m,.552,.092,'e0b85a')
    for s,p in((1,'arm_l'),(-1,'arm_r')): x,y=SHOULDER; f=lambda q,s=s:np.maximum(chain([(s*x*.84,y,0),(s*(x+.012),y-.13,.006),(s*(x+.012),y-.232,.018)],[.054,.043,.036],10)(q),y-.228-q[:,1]); m.put(p,skin(f,(min(s*.03,s*.27),y-.28,-.09),(max(s*.03,s*.27),y+.08,.11),.0105),tint=cloth('54306a')); m.put(p,hoop(.031,.009,24,1.4),(s*(x+.012),y-.233,.019),tint=flat('f0ece2'))
    [m.put('body',rope([(s*.045,.26,-.130),(s*.060,.16,-.175),(s*.050,.085,-.190)],lambda t:.048*(1-t*.55),14),tint=cloth('54306a')) for s in(-1,1)]; m.put('head',lathe([(0,.185),(.100,.185),(.106,.178),(.092,.090),(.090,.012),(.150,.006),(.160,.016),(.166,.012),(.150,-.004),(0,-.004)],0,52),(-.018,.892,.0),(4,0,8),tint=cloth('241a2c',2,50)); m.put('head',hoop(.092,.010,48,2.0),(-.022,.922,.002),(4,0,8),tint=flat('e0b85a')); m.put('head',hoop(.036,.0055,30,1),(.066,.793,.147),(78,18,0),tint=flat('f0c85a'),shiny=1); m.put('head',rope([(.098,.775,.138),(.130,.68,.110),(.09,.56,.10)],.0022,18),tint=flat('f0c85a'),shiny=1)
    [m.put('head',rope([(0,.704,.216),(s*.045,.700,.212),(s*.085,.722,.195),(s*.092,.745,.185)],lambda t:.010*(1-t*.6),16),tint=flat('4a3f38')) for s in(-1,1)]
def cheesehead():
    # understood that there would be a match
    m=mouse('mouse_cheesehead','a4845e','3a7a44',stout=1.18,arms=.18,trousers='4a4a58',feet='f0ece2'); wear(m,.008,.225,.550,'3a7a44',1.18); [m.put('body',plate([(-.013,-.055),(.013,-.055),(.013,.055),(-.022,.040),(-.022,.028),(-.013,.030)],.012,.003),(x,.345,.162),(-9,x*300,0),tint=flat('f4ecd8')) for x in(.010,.062)]; m.put('body',hoop(.096,.028,48,.9),(0,.566,.002),(6,0,0),tint=lambda p:np.where((np.sin(np.arctan2(p[:,0],p[:,2])*8)>0)[:,None],col('f4ecd8'),col('c83a34'))); [m.put('body',rope([(x,.545,.10),(x*1.3,.46,.140),(x*1.4,y,.168)],.024,16),tint=rings('f4ecd8','c83a34',80)) for x,y in((-.045,.36),(-.080,.40))]
    f0=lambda p:np.maximum.reduce([np.abs(p[:,1])-.062,p[:,2]-.115,np.abs(p[:,0])*.80-(p[:,2]+.155)*.60])-.012; holes=[(-.05,.02,.12,.030),(.055,-.02,.125,.024),(.02,.07,.02,.032),(-.09,.01,.04,.026),(.085,.015,.05,.028),(-.03,.07,.075,.020),(.02,-.03,.13,.014)]
    def f(p): d=f0(p); 
    def f(p):
        d=f0(p)
        for x,y,z,r in holes: d=np.maximum(d,-(np.linalg.norm(p-V(x,y,z),axis=1)-r))
        return d
    m.put('head',skin(f,(-.24,-.09,-.19),(.24,.09,.15),.0105),(0,.945,.0),(-6,0,0),1.0,tint=lambda p:np.outer(.85+.25*noise3(p*24),col('f4b838')))
def strawberry():
    m=mouse('mouse_strawberry','d4b89c',None,trousers='3f7a3c',feet='3f7a3c',arms=0,belly='f4e4d0'); f=join(.06,ell((0,.395,0),(.212,.170,.200)),ell((0,.240,0),(.135,.130,.128))); m.put('body',skin(f,(-.25,.09,-.24),(.25,.60,.24),.0130),tint=cloth('d42c38',3,12,.25)); G=2.39996
    for i in range(46):
        y=.15+i/46*.36; r=.212*math.sqrt(max(1-((y-.395)/.175)**2,0)) if y>.395 else .135+(.212-.135)*sm(.17,.37,y); a=i*G; m.put('body',ball(.0085,(.75,1.25,.6),10,7),(math.sin(a)*r,y,math.cos(a)*r*.945),(0,math.degrees(a),0),tint=flat('f8dc8a'))
    [m.put('body',plate([(-.028,0),(.028,0),(.034,.06),(0,.13),(-.034,.06)],.012,.005),(math.sin(a)*.075,.560,math.cos(a)*.075),(112,math.degrees(a),0),tint=cloth('4a9a3e',3,40)) for a in np.arange(8)/8*TAU]
    f=lambda p:np.maximum(ell((0,.768,-.010),(.163,.152,.155))(p),.850-.1*p[:,2]-p[:,1]); m.put('head',skin(f,(-.2,.80,-.2),(.2,.95,.18),.0110),tint=cloth('4a9a3e',3,40)); [m.put('head',plate([(-.022,0),(.022,0),(.026,.045),(0,.095),(-.026,.045)],.010,.004),(math.sin(a)*.125,.868,math.cos(a)*.115),(105,math.degrees(a),0),tint=cloth('3f8a36',3,40)) for a in np.arange(9)/9*TAU]; m.put('head',rope([(0,.90,0),(.005,.98,-.01),(.04,1.03,-.02)],lambda t:.020*(1-t*.3),12),tint=flat('5a8a3a')); lashes(m)
def ghost():
    # nobody has seen who is under there. Everybody says hello to somebody else
    W='f0eef2'; m=mouse('mouse_ghost',W,W,arms=.30,feet='b89a86',ear=.92,belly=W); wear(m,.024,.035,.580,lambda p:np.outer(.72+.35*noise3(np.stack([np.arctan2(p[:,0],p[:,2])*7,p[:,1]*3,0*p[:,0]],1),3),col(W)),1.0,None,(.04,.200),frill=.020)
    f=join(.04,ell((0,.762,.005),(.178,.166,.168)),ell((0,.715,.130),(.095,.082,.100)),ell((0,.640,0),(.150,.08,.135)),mirror(ell((.125,.905,-.03),(.080,.085,.035)))); m.put('head',skin(f,(-.25,.55,-.21),(.25,1.03,.26),.0115),tint=lambda p:np.outer(.78+.26*noise3(p*V(26,7,26),3),col(W)))
    for s,p in((1,'arm_l'),(-1,'arm_r')): x,y=SHOULDER; f=lambda q,s=s:np.maximum(chain([(s*x*.80,y,0),(s*(x+.012),y-.13,.006),(s*(x+.016),y-.300,.024)],[.060,.058,.070],10)(q),y-.315-q[:,1]); m.put(p,skin(f,(min(s*.02,s*.29),y-.36,-.12),(max(s*.02,s*.29),y+.09,.14),.0110),tint=cloth(W,3,12,.25))
    for s in(-1,1): m.put('head',ball(.034,(1,1.25,.35),20,12),(s*.068,.790,.152),(-12,s*22,0),tint=flat('0c0a12')); m.put('head',ball(.0085,(1,1,.7),10,7),(s*.068+.010,.806,.166),tint=flat('ffffff'),shiny=2)
def robot():
    B='b98a58'; m=mouse('mouse_robot','8c8078',None,trousers='a8aeb8',arms=0,feet='a8aeb8',belly='cfc4bc'); k=lambda p:np.outer((.85+.2*noise3(p*14))*(1-.12*(np.sin(p[:,0]*420)>.6)),col(B)); m.put('body',stone((.340,.330,.300),7,16,.16,.12),(0,.400,0),tint=k); m.put('body',stone((.230,.180,.020),8,10,.2,.05),(0,.420,.150),tint=flat('c8ced8'),shiny=1)
    [m.put('body',lathe([(0,.012),(.020,.012),(.023,.004),(.023,0),(0,0)],0,24),(x,.455,.161),(90,0,0),tint=flat(c,.8),shiny=2) for x,c in((-.065,'ff6a5a'),(-.012,'ffd24a'))]; m.put('body',lathe([(0,.008),(.034,.008),(.038,.0),(0,0)],0,30),(.062,.440,.161),(90,0,0),tint=flat('f4ecd8')); m.put('body',rope([(.062,.440,.171),(.078,.462,.171)],.0035,5),tint=flat('c8382a')); [m.put('body',block((.150-.03*i,.010,.008),2),(-.02,.385-.018*i,.161),tint=flat('5a6270')) for i in range(3)]
    for s,p in((1,'arm_l'),(-1,'arm_r')): x,y=SHOULDER; [m.put(p,hoop(.041-.0015*i,.0125,28,.9),(s*(x+.022),y-.02-.025*i,.002+.0022*i),tint=flat(('c4cad4','9aa2b0')[i%2]),shiny=1) for i in range(9)]
    m.put('head',lathe([(0,.180),(.010,.178),(.014,.100),(.040,.075),(.128,.0),(.132,-.008),(.120,-.004),(0,.05)],0,48),(0,.880,.0),(4,0,0),tint=flat('b4bcc8'),shiny=1); m.put('head',ball(.021,(1,1,1),16,10),(0,1.066,.013),tint=flat('6fe0ff',.8),shiny=2); [m.put('head',lathe([(0,.030),(.020,.026),(.024,.0),(0,0)],0,20),(s*.150,.775,-.01),(0,0,s*-90),tint=flat('9aa2b0'),shiny=1) for s in(-1,1)]
def sunflower():
    m=mouse('mouse_sunflower','e0c090','5a8a3c',arms=.25,trousers='5a8a3c',feet='7a5230',belly='f4e8c8'); wear(m,.010,.150,.550,'568a3a'); [m.put('body',plate([(0,-.018),(.09,-.045),(.165,-.012),(.10,.030),(0,.018)],.010,.004),(s*.06,y,.108),(0,-28 if s>0 else 208,16),tint=cloth('6aa648',3,40)) for s,y in((1,.40),(-1,.33))]
    for k,(n,r,c,z) in enumerate(((15,.165,'f4b62a',-.020),(15,.150,'fad04a',.000))): [m.put('head',plate([(-.026,0),(.026,0),(.034,.055),(0,.120),(-.034,.055)],.010,.004),(math.sin(a)*r,.775+math.cos(a)*r*.94,z),(0 if k else -8,0,-math.degrees(a)),tint=lambda p,c=c:np.outer(.75+.3*sm(0,.07,p[:,1]),col(c))) for a in (np.arange(n)+k*.5)/n*TAU]
    m.put('head',hoop(.158,.022,56,1.0),(0,.775,-.008),(90,0,0),tint=lambda p:np.outer(.6+.8*noise3(p*90,3),col('7a4a22')))
def gardener():
    m=mouse('mouse_gardener','9c8468','c86a4a',stout=1.08,arms=.17,trousers='4a6a94',feet='3a6a4a',belly='dccab0'); wear(m,.010,.150,.330,'4a6a94',1.08); m.put('body',plate([(-.075,-.07),(.075,-.07),(.062,.075),(-.062,.075)],.012,.005),(0,.395,.130),(-10,0,0),tint=cloth('4a6a94',3,40)); m.put('body',plate([(-.034,-.028),(.034,-.028),(.034,.024),(-.034,.024)],.010,.004),(0,.390,.141),(-10,0,0),tint=cloth('3f5a80',3,40)); [m.put('body',rope([(s*.055,.462,.118),(s*.082,.545,.060),(s*.070,.560,-.03),(s*.030,.45,-.115),(0,.32,-.155)],.0125,20),tint=cloth('4a6a94',3,40)) for s in(-1,1)]; [m.put('body',ball(.012,(1,1,.5),14,9),(s*.055,.460,.130),tint=flat('f0c85a'),shiny=1) for s in(-1,1)]
    m.put('body',rope([(.010,.42,.150),(.012,.49,.150)],.0045,6),tint=flat('4a8a3a')); [m.put('body',ball(.014,(1,1,.5),12,8),(.012+math.sin(a)*.016,.497+math.cos(a)*.016,.150),tint=flat('f8f4ea')) for a in np.arange(5)/5*TAU]; m.put('body',ball(.010,(1,1,.8),12,8),(.012,.497,.156),tint=flat('f0b82a'))
    w=lambda q,g:q+np.outer((.014*np.sin(g*4+1)-.018)*sm(.12,.24,np.hypot(q[:,0],q[:,2])),V(0,1,0)); st=lambda p:np.outer(.72+.4*(np.sin(np.hypot(p[:,0],p[:,2])*420+p[:,1]*420)>0),col('dcb862')); m.put('head',shell([(.108,.010),(.17,.006),(.236,-.004),(.170,-.006),(.104,-.004)],0,70,w),(0,.888,-.006),(-5,0,0),tint=st); m.put('head',lathe([(0,.082),(.060,.078),(.100,.050),(.108,.0),(0,-.004)],22,48),(0,.888,-.006),(-5,0,0),tint=st); m.put('head',hoop(.108,.010,46,1.6),(0,.906,-.006),(-5,0,0),tint=flat('c83a34'))
def sleeper():
    # asleep on the loudest thing in the house
    m=mouse('mouse_sleeper','a89484','7aa0c8',stout=1.10,arms=.255,trousers='7aa0c8',belly='e4d6c8',tail=CURLED,feet='f0ece4'); wear(m,.012,.200,.555,'7aa0c8',1.10); stars(m,.010,'f6e6a8',22,.23,.50,1.10,None,.021); buttons(m,(.30,.36,.42),'f4f0e4',.168); collar(m,'e8eef4',.088,.017,.562)
    f=lambda p:np.maximum.reduce([ell((0,.785,.012),(.162,.130,.150))(p),np.abs(p[:,1]-.795)-.040,-p[:,2]+.02]); m.put('head',skin(f,(-.19,.73,-.01),(.19,.86,.19),.0095),tint=cloth('5a3a7a',2,40)); [m.put('head',rope([(s*.045,.786,.163),(s*.070,.776,.158),(s*.097,.787,.140)],.0048,12),tint=flat('f6e6a8')) for s in(-1,1)]; m.put('head',hoop(.156,.008,50,1.6),(0,.795,.004),tint=flat('3a2450'))
    [m.put('head',lathe([(.0,-.036),(.022,-.036),(.024,-.030),(.022,.030),(.024,.036),(0,.036)],0,22),(x,.905-.02*abs(x)/.06,z),(0,0,90),tint=flat(c)) for x,z,c in((-.05,.045,'f0a0b8'),(.05,.045,'a0d8e0'),(0,-.01,'f0a0b8'),(-.055,-.065,'a0d8e0'),(.055,-.065,'f0a0b8'))]

# What they carry around: part of the right hand, but always upright, see HELD in the shader. The hand is at the origin
def cup(name,f): m=Mouse(name); m.T.reach=.05; f(lambda p,at=(0,0,0),r=None,c='ffffff',s=0,k=1.0:m.put('still',p,at,r,tint=c if callable(c) else flat(c,k),shiny=s))
def acorn(q):
    q(shell([(.0,-.045),(.030,-.036),(.050,.0),(.052,.018),(.046,.018),(.043,.0),(.0,-.030)],0,36),c=cloth('9a6a38',2,60)); q(lathe([(0,.014),(.045,.014),(.046,.008),(0,.004)],0,30),c='ff8ab0',s=2,k=.55); q(rope([(-.012,.0,.0),(.018,.075,.010),(.045,.090,.014)],.0055,12),c='f4ecd8'); q(lathe([(0,.022),(.034,.004),(.036,0),(0,.014)],0,10),(-.030,.050,0),(0,0,24),'6fe0ff'); q(rope([(-.022,.0,0),(-.032,.055,0)],.003,4),c='c8a060')
def thimble(q): q(shell([(0,-.050),(.036,-.050),(.046,.040),(.049,.042),(.047,.046),(.041,.042),(.0,-.040)],0,36),c='c8b070',s=1); q(ball(.042,(1,.45,1),22,12),(0,.040,0),c=cloth('fbf4e2',2,60)); q(hoop(.040,.0045,30,1),(0,-.030,0),c='a88a4a',s=1)
def coupe(q): q(lathe([(0,-.060),(.030,-.060),(.030,-.054),(.006,-.048),(.006,-.010),(.040,.018),(.052,.044),(.0,.034)],0,34),c='dceef0',s=1); q(lathe([(0,.040),(.046,.040),(.044,.034),(0,.030)],0,30),c='8fff9a',s=2,k=.5); q(ball(.013,(1,1,1),14,9),(.030,.052,.010),c='c8283a',s=1)
def roller():
    # rolls for the bar (props/club/club_roller.gd): green eyeshade, a watchmaker's glass, sleeve garters, and one behind the ear for later
    m=mouse('mouse_roller','8c9099','efe6d2',stout=1.06,trousers='3c3446',belly='dcd8d4',arms=.215,feet='6a4428'); wear(m,.012,.225,.520,'46603a',1.06,.062); buttons(m,(.30,.35,.40),'e0b050',.160)
    for s,p in((1,'arm_l'),(-1,'arm_r')): m.put(p,hoop(.0445,.0090,28,1.3,10),(s*(SHOULDER[0]+.010),SHOULDER[1]-.090,.004),tint=flat('b23a4a'))
    cuffs(m,'efe6d2',.215,.036,.0085); bow=[(0,.548,.098)]
    for s in(-1,1): m.put('body',ball(.026,(1.25,.8,.5),16,10),(s*.028,.545,.096),(0,0,s*12),tint=flat('b23a4a'))
    m.put('body',ball(.012,(1,1,.8),12,8),(0,.545,.106),tint=flat('d8606a'))
    # the eyeshade: a band around the head, a brim of green glass
    m.put('head',hoop(.147,.0135,60,2.0,12),(0,.862,-.004),(-7,0,0),tint=flat('2c4a34')); brim=lambda u,v:(lambda a:V(math.sin(a)*(.146+.088*v*math.cos(a*.80)),.872+.016*v-.014*v*v,-.004+math.cos(a)*(.146+.088*v*math.cos(a*.80))))((u-.5)*2.7)
    m.put('head',sheet(40,10,brim,(0,1,0),True),tint=lambda p:np.outer(.75+.5*sm(.12,.23,np.hypot(p[:,0],p[:,2])),col('4fae62')),shiny=1); m.put('head',rope([brim(i/40,1.0) for i in range(41)],.0050),tint=flat('2c4a34'),shiny=1)
    # the glass on a wire, before the left eye
    m.put('head',shell([(.030,-.004),(.034,-.004),(.028,.040),(.031,.044),(.026,.046),(.022,.038),(.026,.0)],0,34),(.067,.792,.134),(78,20,0),tint=flat('d8a84a'),shiny=1); m.put('head',lathe([(0,.040),(.024,.038),(.024,.034),(0,.034)],0,26),(.067,.792,.134),(78,20,0),tint=flat('bfe8e4',.8),shiny=1); m.put('head',rope([(.098,.796,.142),(.146,.815,.075),(.153,.835,.010)],.0045,14),tint=flat('d8a84a'),shiny=1)
    # brows, a white moustache that was waxed this morning, and a tuft under the chin
    m.put('head',rope([(-.100,.822,.122),(-.070,.836,.134),(-.036,.826,.146)],lambda t:.010*(.5+.6*math.sin(t*math.pi)),12),tint=cloth('f4f0ea',3,60))
    for s in(-1,1): m.put('head',rope([(0,.700,.212),(s*.040,.688,.206),(s*.088,.692,.186),(s*.128,.716,.166),(s*.140,.744,.158),(s*.122,.752,.158)],lambda t:.0155*(1-t*.78),22),tint=cloth('f4f0ea',4,60))
    m.put('head',lathe([(0,.012),(.020,.004),(.017,-.022),(.007,-.046),(0,-.052)],14,18),(0,.655,.150),(-16,0,0),tint=cloth('f4f0ea',5,60))
    m.put('head',lathe([(0,-.058),(.0065,-.058),(.0070,-.030),(.0100,.040),(.0060,.050),(.0060,.056),(0,.058)],0,16),(-.158,.842,.020),(72,-8,0),tint=lambda p:np.where((p[:,1]<-.030)[:,None],col('c99a5a'),col('f4ecd8')))
    # the apron, with a leaf on its pocket
    f=lambda p:np.maximum.reduce([join(.05,ell((0,.255,-.005),(.172,.180,.162)),cap((0,.10,0),(0,.26,0),.158,.162))(p),.095-p[:,1],p[:,1]-.285,-p[:,2]+.050]); m.put('body',skin(f,(-.21,.05,-.02),(.21,.32,.21),.0120),tint=cloth('7a4a2c',6,22)); belt(m,.020,.286,.0085,'5a3420',1.06)
    for a in(-64,-32,0,32,64): L=.040 if a==0 else .033 if abs(a)==32 else .022; m.put('body',plate([(0,0),(.0065,L*.45),(0,L),(-.0065,L*.45)],.004,.001),(0,.178,.1665),rot(-2,0,0)@rot(0,0,-a),tint=flat('9fc85a'))
def roll_sheet(q): # half rolled: a gutter of paper with what is in it. The right hand has one end of it
    q(sheet(18,14,lambda u,v:(lambda a:V(.045+(u-.5)*.125,.016-math.cos(a)*.017,.026+math.sin(a)*.017))((v-.42)*4.4),(0,1,0),True),c=cloth('f4ecd8',2,60)); k=np.random.default_rng(5)
    for i in range(46): q(ball(k.uniform(.0040,.0075),(1.4,.8,1),7,5),(.045+k.uniform(-.046,.046),.008+k.uniform(0,.008),.026+k.uniform(-.007,.007)),(0,k.uniform(0,360),0),c=('7fb040','6f47a0','5a8a3a','a07ac8')[i%4])
def roll_joint(q): q(lathe([(0,-.058),(.0062,-.058),(.0070,-.028),(.0098,.036),(.0080,.044),(.0040,.049),(.0050,.055),(0,.060)],0,18),(.045,.012,.030),(0,0,-90),c=lambda p:np.where((p[:,1]<-.029)[:,None],col('c99a5a'),col('f4ecd8')))
def fizzer():
    # mixes at the soda fountain (props/club/club_fizzer.gd): a folded paper hat, a bow tie, a striped apron with a bib, a pencil
    m=mouse('mouse_fizzer','ead6bc','fbf6ec',stout=.96,trousers='2f6f70',belly='fff6ea',arms=.175,feet='a8324e',ear=1.06); berry='b8385a'
    # the stripes are strips laid onto the cloth, since painted ones come out ragged
    full=join(.05,ell((0,.255,-.005),(.160,.180,.152)),cap((0,.10,0),(0,.26,0),.150,.152)); f=lambda p:np.maximum.reduce([full(p),.090-p[:,1],p[:,1]-.300,-p[:,2]+.030]); m.put('body',skin(f,(-.21,.05,-.02),(.21,.34,.21),.0110),tint=cloth('fbf4e8'))
    bib=bod(.014,.96); g=lambda p:np.maximum.reduce([bib(p),.290-p[:,1],p[:,1]-.478,np.abs(p[:,0])-.074,-p[:,2]]); m.put('body',skin(g,(-.12,.26,-.02),(.12,.51,.20),.0105),tint=cloth('fbf4e8'))
    for q_,y0,y1,ks in((full,.100,.292,range(-12,13,3)),(bib,.310,.468,range(-3,4,3))):
        Y_=np.linspace(y0,y1,12); L_=[lies(q_,y) for y in Y_]
        for k in ks: m.put('body',rope([l[k%60] for l in L_],.0078,22),tint=flat(berry))
    both=lambda p:np.minimum(np.maximum(full(p),-p[:,2]+.030),bod(.004,.96)(p)); m.put('body',rope(list(lies(both,.298)),.0105,0,True),tint=flat(berry)); [m.put('body',ball(.030,(1.25,.75,.45),16,10),(s*.034,.300,-.146),(0,0,s*-18),tint=flat(berry)) for s in(-1,1)]; bow(m,.548,.094,'2f8f8a',.95); cuffs(m,'fbf6ec',.176,.0405,.0100)
    # the hat: two sheets of paper that meet in a crease along the top, with a stripe around it
    H_=lambda p:np.maximum.reduce([(np.abs(p[:,0])-(.088-.70*np.clip(p[:,1]-.865,0,1)))*.8,np.hypot(p[:,2]/.150,np.clip(p[:,1]-.865,0,1)/.34)*.150-.150,.862-p[:,1],p[:,1]-(.955+.16*np.abs(p[:,2])*2*.5)]); q=skin(H_,(-.12,.84,-.18),(.12,1.02,.18),.0085); c,s_=math.cos(math.radians(-9)),math.sin(math.radians(-9)); m.put('head',q,(-.050,.028,-.012),(-3,0,-9),tint=lambda p:np.where(((p[:,1]>.880)&(p[:,1]<.902))[:,None],col(berry),col('fdf9f0'))*(.92+.12*noise3(p*30,2))[:,None])
    lashes(m,'2a1a20'); [m.put('head',ball(.026,(1,.72,.35),16,10),(s*.112,.728,.098),(0,s*48,0),tint=flat('f0a09c')) for s in(-1,1)]
    m.put('head',lathe([(0,-.062),(.0075,-.060),(.0082,.040),(.0030,.060),(0,.064)],0,12),(.160,.835,.022),(74,8,0),tint=lambda p:np.where((p[:,1]>.040)[:,None],col('e8c89a'),np.where((p[:,1]<-.046)[:,None],col('d8707a'),col('e0a030'))))
    m.put('body',ball(.020,(1,1,.4),16,10),(.046,.425,.128),(-14,18,0),tint=flat('e2b45c'),shiny=1); m.put('body',plate(star(.012,5,.45),.004,.001),(.048,.427,.134),(-14,18,0),tint=flat(berry))
def soda(q): # plain, from the fountain, for the guests
    q(shell([(0,-.055),(.030,-.055),(.034,-.048),(.046,.048),(.049,.052),(.043,.052),(.031,-.040),(0,-.044)],0,36),c='cfe4e8',s=1); q(lathe([(0,.036),(.042,.036),(.030,-.044),(0,-.044)],0,30),c='ff9ab8',s=2,k=.42); q(ball(.040,(1,.42,1),20,10),(0,.040,0),c=cloth('fff4ea',2,60)); q(rope([(.010,-.010,0),(-.016,.085,.006),(-.036,.104,.010)],.0060,16),c=lambda p:np.where((np.sin(p[:,1]*260)>0)[:,None],col('d8385e'),col('f6eee0')))
cast=(astronaut,pirate,bee,disco,punk,grandpa,painter,unicorn,cowboy,ballerina,bathrobe,knight,sailor,hippie,aerobics,fan,swimmer,diva,rocker,shark,detective,flapper,gentleman,cheesehead,strawberry,ghost,robot,sunflower,gardener,sleeper,roller,fizzer)
want=os.environ.get('WHO','').split(',') if os.environ.get('WHO') else None
for f in cast:
    if not want or f.__name__ in want: f()
for f in(acorn,thimble,coupe,soda,roll_sheet,roll_joint):
    if not want or f.__name__ in want: cup('mousecup_'+f.__name__,f)
finish('clubcast')
