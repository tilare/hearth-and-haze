# The body all villagers share, and what they wear and carry. One of them is about 1 high (their nodes make them large), looks along +Z and stands with the arms hanging. The fourth
# number of the paint says which part a point belongs to and what it is made of, for village/villager.gdshader, which moves them: change PARTS and the joints there and here.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
M='res://village/villager.tres'; PARTS=dict(body=0,head=1,arm_l=2,arm_r=3,leg_l=4,leg_r=5,skirt=6,tool=7)
NECK=.655; SHOULDER=.150,.600; HIP=.062,.300; ANKLE=.040; HAND=.300
col=lambda h,k=1.0:lin(h)*k*1.35
def cloth(c,s=0,f=16,a=.34): return lambda p:np.outer(.84+a*noise3(p*f,s),col(c))
def bands(c,d,n=70,axis=1): return lambda p:np.where((np.sin(p[:,axis]*n)>0)[:,None],col(c),col(d))*(.86+.25*noise3(p*16,3))[:,None]
class Folk:
    def __init__(s,n): s.T=Hero(n); s.T.reach=.05
    def put(s,part,p,pos=(0,0,0),r=None,k=1.0,tint=None,shiny=0):
        # shiny: 0 cloth and skin, 1 polished, 2 a light
        p.extra=np.full(len(p.v),(PARTS[part]*3+shiny+.5)/24*.88); t=tint if tint is None or callable(tint) or not isinstance(tint,str) else cloth(tint); return s.T.put(M,p,pos,r,k,t)
def person(name,skin_='e0ac86',hair='6b4a30',shirt='8a9a7a',trousers=None,skirt=None,apron=None,vest=None,stout=1.0,cut_='short',beard=None,hat=None,hatc='c9a45c',boots='4a3628',sleeves=.235,shawl=None,belt='4a3628',head=1.0,nose=1.0,scarf=None,hem=.060,pattern=None):
    m=Folk(name); w=stout; sk=cloth(skin_,2,9,.22); H=cloth(hair,4,30,.6); S=pattern or cloth(shirt,5)
    # the trunk: a soft barrel, wider in the middle the more they eat
    trunk=join(.05,ell((0,.375,.004*w),(.128*w,.115,.108*w)),ell((0,.490,.0),(.124*(w*.6+.4),.125,.090*(w*.6+.4))),cap((-.088,.588,-.004),(.088,.588,-.004),.050),cap((0,.60,0),(0,.68,.004),.046))
    def tb(p):
        o=S(p); a=np.abs(p[:,0])
        if vest: c=(p[:,1]>.36)&(p[:,1]<.60)&((p[:,2]<0)|(a>.034+.10*np.clip(p[:,1]-.42,0,1))); o[c]=cloth(vest,6)(p)[c]
        if trousers: c=p[:,1]<.365; o[c]=cloth(trousers,7)(p)[c]
        if apron: c=(p[:,2]>.02)&(a<.078+.02*(p[:,1]<.42))&(p[:,1]<.555)&(p[:,1]>(.0 if skirt else .372)); o[c]=cloth(apron,8)(p)[c]
        c=p[:,1]>.628; o[c]=sk(p)[c]; return o
    m.put('body',skin(trunk,(-.24,.22,-.22),(.24,.72,.24),.019),tint=tb)
    if belt and not skirt: m.put('body',lathe([(.129*w,-.012),(.137*w,0),(.129*w,.012)],0,22),(0,.372,.004),None,(1,1,.87),tint=belt)
    # a round head with ears and a nose one can see from a tower
    h0=join(.03,ell((0,.800,0),(.118,.135,.116)),ell((0,.735,.020),(.088,.070,.086)),mirror(ell((.118,.785,-.004),(.018,.030,.020)))); k=head
    def th(p): o=sk(p); c=(np.hypot(np.abs(p[:,0])-.062,p[:,1]-.762)<.028)&(p[:,2]>.05); o[c]=(mix(sk(p),col('d0705c')[None],.45))[c]; c=(np.abs(p[:,0])<.034)&(np.abs(p[:,1]-.722+.25*p[:,0]**2*20)<.007)&(p[:,2]>.05); o[c]=col('8a4a40'); return o
    at=lambda p:p
    def on(p,pos=(0,0,0),r=None,q=1.0,tint=None,shiny=0): q=np.array(q if isinstance(q,tuple) else (q,)*3); return m.put('head',p,tuple(V(0,NECK,0)+(V(*pos)-V(0,NECK,0))*k),r,tuple(q*k),tint,shiny)
    P=skin(h0,(-.17,.63,-.15),(.17,.96,.16),.0155); P.tint=None; P.v=P.v; t=th(P.v); P.v=V(0,NECK,0)+(P.v-V(0,NECK,0))*k; m.put('head',P,tint=t)
    on(ball(.026*nose,(.95,1.05,1.1),12,8),(0,.772,.124),tint=lambda p:sk(p)*V(1.06,.86,.80))
    for s in(-1,1): on(ball(.0135,(.9,1.25,.6),8,6),(s*.043,.812,.106),tint=np.array(col('1c1210')),shiny=1); on(rope([(s*.026,.846,.104),(s*.046,.852,.099),(s*.066,.843,.088)],.0065,5),tint=H)
    # hair: a cap with the face left open
    if cut_!='none':
        shape=[ell((0,.815,-.010),(.132,.140,.130))]
        if cut_ in('long','plaits'): shape.append(ell((0,.745,-.055),(.120,.120,.085)))
        if cut_=='bun': shape.append(ell((0,.930,-.075),(.058,.052,.056)))
        if cut_=='wild': shape+=[ell((s*.10,.86,-.02),(.06,.06,.07)) for s in(-1,1)]+[ell((0,.945,.01),(.07,.04,.07))]
        f0=join(.03,*shape); face=ell((0,.775 if cut_!='bald' else .87,.120),(.108 if cut_!='bald' else .2,.095 if cut_!='bald' else .15,.115 if cut_!='bald' else .23)); f=lambda p:np.maximum.reduce([f0(p),-face(p),(.735 if cut_ in('short','bald','bun','wild') else .655)-p[:,1]+.0*p[:,2]-.35*np.clip(-p[:,2]-.02,0,1)])
        G_=skin(f,(-.20,.60,-.20),(.20,1.03,.17),.018); on(G_,tint=lambda p:cloth(hair,4,30,.6)(p))
        if cut_=='plaits':
            for s in(-1,1): on(rope([(s*.105,.76,-.02),(s*.135,.68,.03),(s*.120,.59,.06),(s*.112,.52,.070)],lambda t:.026*(1+.18*math.sin(t*22))*(1-.35*t),16),tint=H); on(ball(.018,(1,1,1),8,6),(s*.112,.51,.070),tint=scarf or 'b0503f')
    if beard:
        kind,c=beard; B=cloth(c,4,30,.5)
        if kind=='full': on(skin(lambda p,b=join(.03,ell((0,.705,.062),(.092,.075,.066)),ell((0,.655,.082),(.055,.075,.042))):np.maximum(b(p),-ell((0,.795,.125),(.068,.062,.06))(p)),(-.13,.56,-.04),(.13,.80,.17),.016),tint=B)
        [on(rope([(0,.748,.128),(s*.030,.744,.122),(s*.066,.728 if kind!='curl' else .752,.098)],lambda t:.015*(1-.6*t),7),tint=B) for s in(-1,1)]
    # arms, with sleeves, and mittens for hands
    for s in(-1,1):
        x,y=SHOULDER; a=join(.014,chain([(s*(x-.012),y,0),(s*(x+.008),y-.10,.0),(s*(x+.006),y-.20,.0),(s*x,y-.27,.0)],[.046,.041,.036,.028],8),ell((s*x,HAND,.004),(.030,.038,.034)),ell((s*(x-.022),HAND+.006,.018),(.013,.020,.014)))
        def ta(p,y=y): o=sk(p); c=p[:,1]>y-sleeves; o[c]=S(p)[c]; return o
        m.put('arm_l' if s>0 else 'arm_r',skin(a,(min(s*.08,s*.23),.24,-.08),(max(s*.08,s*.23),.67,.08),.0145),tint=ta)
        if sleeves<.26: m.put('arm_l' if s>0 else 'arm_r',hoop(.034,.009,12,1.1,6),(s*x,y-sleeves,0),tint=S)
        hx,hy=HIP; l=join(.018,chain([(s*hx,hy+.02,0),(s*hx,.16,0),(s*hx,.07,0)],[.060,.049,.040],7),ell((s*(hx+.004),.034,.026),(.042,.036,.074)))
        def tl(p): o=cloth(trousers or 'd8c8a8',7)(p); c=p[:,1]<.105; o[c]=cloth(boots,8)(p)[c]; return o
        m.put('leg_l' if s>0 else 'leg_r',skin(l,(min(s*-.02,s*.13),-.006,-.08),(max(s*-.02,s*.13),.38,.13),.017),tint=tl)
    if skirt:
        R=.205*(w*.7+.3); n=13; fold=lambda q,g:q*(1+.055*np.sin(g*n)*np.clip((.40-q[:,1])/.3,0,1))[:,None]*V(1,0,1)+q*V(0,1,0)
        def ts(p):
            o=cloth(skirt,9)(p)*(1-.18*(np.sin(np.arctan2(p[:,0],p[:,2])*n)<-.3))[:,None]
            c=p[:,1]<hem+.030; o[c]*=.72
            if apron: c=(p[:,2]>.02)&(np.abs(p[:,0])<.075+.10*(.40-p[:,1]))&(p[:,1]>hem+.055); o[c]=cloth(apron,8)(p)[c]
            return o
        m.put('skirt',lathe([(.112*w,.415),(.134*w,.385),(.150*w,.32),(.168*w,.24),(R*.95,.14),(R,hem),(R*.93,hem+.004),(.10,.20),(0,.24)],22,39,lambda q,g:fold(q,g)*V(1,1,.92)),tint=ts)
    if apron and not skirt: m.put('skirt',sheet(12,9,lambda u,v:V(math.sin((u-.5)*1.9)*(.137*w+.012*v),.378-.205*v-.02*(2*u-1)**2*v,math.cos((u-.5)*1.9)*(.122*w+.016*v)+.004),(0,0,1),True),tint=cloth(apron,8))
    if shawl: q=join(.04,ell((0,.555,-.002),(.158,.085,.112))); m.put('body',skin(lambda p:np.maximum.reduce([q(p),-ell((0,.70,.03),(.075,.10,.075))(p),(.50+.55*np.abs(p[:,0])*0-.10*(p[:,2]<0))-p[:,1]+.0]),(-.2,.36,-.15),(.2,.68,.15),.018),tint=shawl)
    if scarf: m.put('body',hoop(.060,.020,16,1.0,7),(0,.640,.004),(8,0,0),tint=scarf)
    # what is on the head
    if hat=='straw': on(lathe([(.225,.000),(.222,.010),(.128,.022),(.122,.085),(.085,.112),(0,.118)],0,24,lambda q,g:q+V(0,1,0)*(.020*np.sin(g*2+1)*np.clip((np.hypot(q[:,0],q[:,2])-.12)/.1,0,1))[:,None]),(0,.880,-.008),(-6,0,3),tint=lambda p:cloth(hatc,3,40,.5)(p)); on(hoop(.127,.011,22,1.6,6),(0,.908,-.010),(-6,0,3),tint=scarf or '7a3b34')
    elif hat=='cap': on(skin(lambda p,q=ell((0,.905,-.012),(.146,.062,.144)):np.maximum(q(p),.880-p[:,1]),(-.2,.86,-.19),(.2,1.0,.17),.018),tint=hatc); on(ball(.075,(1.25,.18,1),14,6),(0,.888,.100),(14,0,0),tint=hatc)
    elif hat=='felt': on(lathe([(.180,-.004),(.182,.008),(.124,.018),(.112,.110),(.070,.140),(0,.128)],0,22,lambda q,g:q+V(0,1,0)*(.030*np.abs(np.sin(g))*np.clip((np.hypot(q[:,0],q[:,2])-.12)/.06,0,1))[:,None]),(0,.880,-.010),(-5,0,-4),tint=hatc); on(hoop(.121,.009,20,1.6,6),(0,.904,-.012),(-5,0,-4),tint='2e241f')
    elif hat=='hood': f0=join(.03,ell((0,.815,-.018),(.146,.150,.140)),ell((0,.690,-.030),(.105,.055,.09))); on(skin(lambda p:np.maximum(f0(p),-ell((0,.780,.115),(.100,.104,.115))(p)),(-.18,.61,-.2),(.18,1.0,.16),.018),tint=hatc)
    elif hat=='bonnet': on(skin(lambda p,q=ell((0,.830,-.020),(.150,.145,.138)):np.maximum.reduce([q(p),(p[:,2]-.052)+.2*(p[:,1]-.8),.735-p[:,1]]),(-.18,.7,-.2),(.18,1.0,.1),.018),tint=hatc); on(rope([(math.cos(a)*.150,.812+.135*math.sin(a),.052-.03*math.sin(a)) for a in np.linspace(-.6,math.pi+.6,20)],lambda t:.019+.005*math.sin(t*60),0),tint=hatc)
    elif hat=='toque': on(skin(join(.02,cap((0,.90,-.008),(0,.95,-.010),.112,.112),ell((.012,1.030,-.012),(.142,.066,.138))),(-.2,.86,-.2),(.2,1.14,.2),.020),tint=hatc)
    elif hat=='wool': on(skin(lambda p,q=join(.03,ell((0,.860,-.012),(.138,.120,.136)),ell((.02,.990,-.04),(.035,.035,.035))):np.maximum(q(p),.862-p[:,1]-.2*p[:,2]),(-.18,.8,-.19),(.18,1.05,.16),.018),tint=hatc); on(hoop(.134,.016,22,1.4,7),(0,.872,-.010),(8,0,0),tint=lambda p:cloth(hatc,3)(p)*.8)
    elif hat=='veil': on(lathe([(.225,.000),(.222,.010),(.128,.022),(.120,.080),(0,.095)],0,22),(0,.890,0),tint=hatc); on(lathe([(.205,0),(.190,-.12),(.150,-.24)],8,22),(0,.888,0),tint=lambda p:np.where((np.sin(p[:,1]*160)>.2)[:,None],col('5a564c'),col('b8b2a0')))
    return m
# ---- what they hold. The right hand is at 0; whatever hangs from it points down, -Y. Both hands: the left one is .18 further to +X
def tool(name): return Folk('folk_'+name)
def rod(m,a,b,r,c,part='tool',s=0): m.put(part,rope([a,b],r*1.45),tint=c,shiny=s)
WOOD='9a7548'; IRON='6a6c72'
def tools():
    m=tool('hoe'); rod(m,(0,.30,0),(0,-.46,0),.011,WOOD); m.put('tool',rope([(0,-.45,0),(0,-.475,.03)],.012,4),tint=IRON); m.put('tool',ball(.05,(1.2,.14,.8),10,6),(0,-.480,.055),(18,0,0),tint=IRON,shiny=1)
    m=tool('scythe'); rod(m,(0,.36,0),(0,-.44,0),.012,WOOD); m.put('tool',rope([(0,-.44,0),(.10,-.455,.05),(.22,-.45,.07),(.34,-.43,.05)],lambda t:.020*(1-t*.8),14),None or (0,0,0),None,(1,.5,1),tint='b8bcc2',shiny=1); rod(m,(0,.17,0),(.05,.20,.03),.010,WOOD)
    m=tool('hammer'); rod(m,(0,.05,0),(0,-.15,0),.010,WOOD); m.put('tool',plate([(-.05,-.028),(.05,-.028),(.05,.028),(-.05,.028)],.05,.01),(0,-.16,-.025),(0,90,0),tint=IRON,shiny=1)
    m=tool('broom'); rod(m,(0,.36,0),(0,-.30,0),.010,WOOD); m.put('tool',lathe([(.016,0),(.030,-.03),(.050,-.12),(.066,-.19),(0,-.18)],8,12,lambda q,g:q*V(1.25,1,.7)),(0,-.28,0),tint=cloth('c49a4c',1,50,.8)); m.put('tool',hoop(.030,.006,10),(0,-.31,0),None,(1.2,1,.8),tint='7a3b34')
    m=tool('shovel'); rod(m,(0,.30,0),(0,-.34,0),.012,WOOD); rod(m,(-.04,.30,0),(.04,.30,0),.011,WOOD); m.put('tool',ball(.075,(.9,1.25,.18),12,8),(0,-.40,.012),(-14,0,0),tint='8a7a60')
    m=tool('axe'); rod(m,(0,.12,0),(0,-.30,0),.011,WOOD); m.put('tool',plate([(-.012,-.03),(.05,-.055),(.075,0),(.05,.05),(-.012,.03)],.022,.006),(.011,-.28,0),(0,-90,0),tint='a8acb2',shiny=1)
    m=tool('fork'); rod(m,(0,.34,0),(0,-.32,0),.011,WOOD); [m.put('tool',rope([(0,-.31,0),(s*.032,-.34,.004),(s*.036,-.40,.016),(s*.034,-.46,.028)],.006,8),tint=IRON) for s in(-1,0,1)]; m.put('tool',ball(.07,(1.2,.8,.9),10,7,lambda v:v*(1+.2*np.sin(v[:,:1]*60))),(0,-.44,.05),tint=cloth('c4a358',1,30,.6))
    m=tool('basket'); basket(m,(.09,-.03,.02)); [m.put('tool',ball(.034,(1.4,.8,.9),8,6),(.09+a,.02,.02+b),(0,c,0),tint='c48a4c') for a,b,c in((-.04,.02,20),(.04,.0,-30),(0,-.04,80),(.0,.04,5))]
    m=tool('washing'); basket(m,(.09,-.03,.02)); [m.put('tool',ball(.045,(1.2,.7,1),9,6),(.09+a,.02,.02+b),tint=c) for a,b,c in((-.035,.01,'e6e0d0'),(.04,.02,'7f94a8'),(0,-.03,'d8c8b0'))]
    m=tool('bucket'); m.put('tool',lathe([(0,-.17),(.048,-.17),(.062,-.075),(.056,-.075),(.044,-.15),(0,-.15)],0,14),tint=WOOD); m.put('tool',lathe([(0,-.095),(.054,-.095)],0,12),tint=np.array(col('4a7a8c')),shiny=1); m.put('tool',rope([(-.058,-.08,0),(-.04,-.02,0),(0,0,0),(.04,-.02,0),(.058,-.08,0)],.005,8),tint=IRON); m.put('tool',hoop(.056,.005,14,1.6,5),(0,-.13,0),tint=IRON)
    m=tool('sack'); m.put('tool',ball(.105,(1.05,1.05,.8),14,9,lambda v:v*(1+.05*np.sin(v[:,:1]*30))),(.09,.02,.03),tint='c9b48a'); m.put('tool',lathe([(.02,0),(.034,.03),(.030,.045),(0,.03)],0,9),(.09,.115,.03),tint='c9b48a')
    m=tool('crate'); m.put('tool',block((.27,.11,.17),.02),(.09,-.02,.03),tint=lambda p:np.outer(.8+.4*(np.sin(p[:,1]*110)>-.4),col('9a7548'))); [m.put('tool',ball(.036,seg=8,rings=6),(.09+.055*i,.045,.03+.03*(i%2)),tint='c8572f') for i in(-2,-1,0,1,2)]
    m=tool('lantern'); m.put('tool',rope([(0,0,0),(0,-.03,0)],.005),tint=IRON); m.put('tool',ball(.030,(1,1.25,1),10,7),(0,-.075,0),tint=np.array(col('ffb45c')),shiny=2); m.put('tool',lathe([(.036,-.045),(.024,-.032),(0,-.018)],0,10),tint=IRON); m.put('tool',lathe([(0,-.12),(.034,-.12),(.036,-.106),(0,-.106)],0,10),tint=IRON)
    m=tool('rod'); m.put('tool',rope([(0,.16,0),(0,-.3,0),(0,-.75,-.02),(0,-1.15,-.07)],lambda t:.017*(1-.70*t)+.002,20),tint='a8864c'); m.put('tool',rope([(0,-1.15,-.07),(0,-1.055,-.58),(0,-.96,-1.10)],.0026,4),tint='d8d4c8'); m.put('tool',ball(.016,seg=8,rings=6),(0,-.955,-1.12),tint='c8402f')
    m=tool('brush'); rod(m,(0,.05,0),(0,-.13,0),.006,WOOD); m.put('tool',ball(.012,(1,1.8,1),8,6),(0,-.145,0),tint='4a6a8c')
    m=tool('tankard'); m.put('tool',lathe([(0,-.045),(.032,-.045),(.035,-.03),(.030,.045),(.026,.045),(.028,-.03),(0,-.03)],0,14),(0,.01,.028),tint='9a7548'); m.put('tool',ball(.030,(1,.5,1),10,6),(0,.055,.028),tint='efe6d2')
    m=tool('knitting'); [m.put('tool',rope([(.04,-.10+.02*s,.0),(.04+s*.02,.10,.02*s)],.004),tint='d8c8a8') for s in(-1,1)]; m.put('tool',sheet(6,8,lambda u,v:V(.0+u*.08,.0,-.0)+V(0,-.02*math.sin(v*3)-.0,.02-.20*v),(0,1,0),True),tint=bands('8c4a5a','c9a060',90,2))
    m=tool('bowl'); m.put('tool',lathe([(0,-.02),(.03,-.02),(.055,.02),(.05,.022),(0,-.005)],0,12),(0,.0,.02),tint='a8623f')
    m=tool('smoker'); m.put('tool',lathe([(0,-.12),(.034,-.12),(.034,-.03),(.012,.0),(0,.0)],0,12),(0,-.0,.01),tint='b0a58c'); m.put('tool',rope([(0,-.02,.02),(0,-.01,.06),(0,-.03,.09)],.013,6),tint=IRON)
def basket(m,at):
    m.put('tool',lathe([(0,-.075),(.075,-.075),(.110,.03),(.103,.034),(.07,-.06),(0,-.058)],0,18,lambda q,g:q*V(1.15,1,.85)),at,tint=lambda p:np.outer(.72+.5*(np.sin(p[:,1]*150)*np.sin(np.arctan2(p[:,0],p[:,2])*16)>0),col('a8804c'))); m.put('tool',hoop(.108,.010,20,1,6),V(*at)+V(0,.030,0),None,(1.15,1,.85),tint='8a6438')
