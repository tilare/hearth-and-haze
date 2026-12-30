# The railing of the balcony with its opening, the open terrace beyond it, the hot tub and all that belongs to it,
# and the mushrooms of the Moon Caps trip.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
rng=np.random.default_rng(39)
C=V(0,0,-5.9); R=3.1; T=V(-4.730,0,-7.123); RT=2.15     # middles and radii of both railings; also in room/balcony.tscn and dev/terrace39.py
def polar(a,r): a=math.radians(a); return V(math.sin(a)*r,0,-math.cos(a)*r)
def bend(p,mid,r,a,y,flat=0):
    # a stone made along X is laid along an arc; +Z looks outward
    q=p.v; g=math.radians(a)+q[:,0]/r; rr=r+q[:,2]; v=np.stack([mid[0]+np.sin(g)*rr,y+q[:,1],mid[2]-np.cos(g)*rr],1)
    def turn(d): return np.stack([d[:,0]*np.cos(g)+d[:,2]*np.sin(g),d[:,1],d[:,0]*np.sin(g)-d[:,2]*np.cos(g)],1)
    # X runs clockwise and Z outward, which mirrors: turn the triangles around
    n=turn(p.n); ax=turn(np.tile(np.asarray(p.axis,float),(len(q),1))) if np.ndim(p.axis)==1 else p.axis
    return Piece(v,n,p.f[:,::-1],p.wear,unit(ax.mean(0)[None])[0],p.kind)
def tone(k=.10,c=(1,.98,.95)): return np.array(c)*(1+rng.uniform(-k,k))
def rail(H,mid,r,a0,a1,top,big):
    L=math.radians(a1-a0)*r; n=max(1,round(L/big)); d=(a1-a0)/n; m=math.degrees(1/r)
    for i in range(n):
        a=a0+(i+.5)*d; l=L/n-.010
        H.put('stone_light',bend(stone((l,.125,.215),i*7+int(r*10),7,.45,.35),mid,r,a,top-.062),tint=tone())
        H.put('stone',bend(stone((l,.13,.19),i*5+3,6,.4,.4),mid,r,a,.055),tint=tone())
    k=max(2,round(L/.255)); h=top-.18
    for i in range(k):
        a=a0+(i+.5)*(a1-a0)/k; s=rng.uniform(.96,1.05); y0=.105
        prof=[(.060,0),(.066,.02),(.058,.045),(.040,.07),(.050,h*.20),(.069*s,h*.36),(.060*s,h*.50),(.041,h*.70),(.036,h*.84),(.052,h*.92),(.062,h*.97),(.060,h)]
        H.put('stone',lathe(prof,22,16),mid+polar(a,r)+V(0,y0,0),(rng.uniform(-1,1),rng.uniform(0,360),rng.uniform(-1,1)),tint=tone(.13))
def newel(H,p,a,h):
    H.put('stone',stone((.27,h,.27),int(a*3)%97,7,.30,.5),p+V(0,h/2-.02,0),(0,-a,0),tint=tone()); H.put('stone_light',stone((.33,.09,.33),5,6,.45,.4),p+V(0,h+.02,0),(0,-a,0),tint=tone())
    H.put('stone_light',ball(.095,(1,.95,1),24,14),p+V(0,h+.145,0),tint=tone())
def pier(H,p,a):
    H.put('stone',stone((.25,1.0,.25),23,8,.30,.4),p+V(0,.47,0),(0,-a,0),tint=tone()); H.put('stone',stone((.31,.12,.31),24,7,.40,.4),p+V(0,.05,0),(0,-a,0),tint=tone()); H.put('stone_light',stone((.31,.105,.31),25,7,.45,.4),p+V(0,1.005,0),(0,-a,0),tint=tone())
def terrace():
    M=Hero('balcony_rail',group='rail'); rail(M,C,R,-101,-94.9,1.06,.5); rail(M,C,R,-56.2,101,1.06,.78)
    for a in(-93.2,): newel(M,C+polar(a,R),a,1.06)
    pier(M,C+polar(-57.71,R),-57.71)      # carries a post of the roof (make_cover.py)
    S=Hero('terrace_rail',group='rail'); e=75.5+.0; e=math.degrees(math.atan2((C-T)[0],-(C-T)[2]))
    rail(S,T,RT,e+29.5,e+360-29.5,.80,.80)
    # paving: rings of flat stones around a middle one, wider joints than the balcony's floor
    F=Hero('terrace_floor',group='floor'); F.put('stone',lathe([(0,.006),(.30,.006),(.335,.002),(.35,-.02)],0,30),T,tint=tone())
    for r0,r1,n in((.36,.80,9),(.81,1.27,14),(1.28,1.74,19),(1.75,2.27,24)):
        off=rng.uniform(0,40)
        for i in range(n):
            a=off+(i+.5)*360/n; rr=(r0+r1)/2; q=T+polar(a,rr); 
            if np.linalg.norm(q-C)<3.18: continue
            F.put('stone',bend(stone((TAU*rr/n-.012,.05,r1-r0-.012),i*3+n,6,.30,.25),T,rr,a,-.021+rng.uniform(-.002,.002)),tint=tone(.13))
    # what carries it: stones in rings that get smaller, and two arms back to the tower
    U=Hero('terrace_under',group='under')
    for r,y,h,n in((2.28,-.17,.24,30),(2.02,-.44,.30,24),(1.62,-.76,.34,18),(1.12,-1.10,.36,12),(.62,-1.42,.32,7)):
        for i in range(n):
            a=(i+(.5 if n%4 else 0))*360/n; U.put('stone',bend(stone((TAU*r/n-.008,h,.34),i+n,5,.35,.5),T,r-.17,a,y),tint=tone(.13))
    U.put('stone_dark',lathe([(0,-1.56),(.5,-1.55),(1.0,-1.24),(1.5,-.9),(1.9,-.58),(2.1,-.28),(2.1,-.06),(0,-.06)],0,30),T)
    for m in('balcony_rail','terrace_rail','terrace_floor','terrace_under'): pass
    place('room/balcony','Railing','balcony_rail'); place('room/balcony','TerraceRailing','terrace_rail'); place('room/balcony','TerraceFloor','terrace_floor'); place('room/balcony','TerraceUnder','terrace_under')
PILLOWS=[(-.65,.76),(-.55,-.83),(.95,.30)]; EDGE=(.45,-.89)     # directions of the seats, also in dev/build39.gd
TOP=.95; RO=1.25
def tub():
    B=Hero('tub_body',group='tub'); n=34; w=TAU*RO/n
    for i in range(n):
        a=i*360/n; s=stone((w-.004,TOP-.03,.062),i,6,.30,.25); s.axis=V(0,1,0); q=s.v; t=(q[:,1]+TOP/2)/TOP; q[:,0]*=.93+.07*t; q[:,2]+=.030*np.sin(t*math.pi)-.05*(1-t)
        B.put('wood' if i%5 else 'wood_dark',s,polar(a,RO-.031)+V(0,(TOP-.03)/2,0),(0,180-a,0),tint=tone(.17,(1.0,.94,.86)))
    for y,r in((.17,1.235),(.50,1.280),(.79,1.262)): 
        B.put('copper',hoop(r,.013,88,2.0,10),(0,y,0))
        for g in(24,28): B.put('copper',ball(.013,(1,1,.7),12,8),polar(g,r+.012)+V(0,y,0),(0,180-g,0))
    # the rim one leans on: thirteen boards, fat and round
    for i in range(16):
        a=i*360/16; B.put('wood',bend(stone((TAU*1.215/16-.006,.052,.175),i+40,7,.55,.3),V(0,0,0),1.215,a,TOP),tint=tone(.13,(1.12,1.04,.95)))
    B.put('wood_dark',lathe([(0,.30),(1.17,.30),(1.19,.28)],0,40)); 
    # inside, where the water does not reach
    p=shell([(1.175,.55),(1.182,.70),(1.185,TOP-.02),(1.19,TOP)],0,56,None,True); B.put('wood_dark',p)
    # three steps, open at the back
    for k,(y,z,l) in enumerate(((.20,1.77,.86),(.42,1.55,.80),(.64,1.38,.74))):
        B.put('wood',stone((l,.055,.27),60+k,7,.5,.35),(0,y,z),tint=tone(.10,(1.08,1.0,.92)))
    for sx in(-1,1):
        B.put('wood_dark',rope([(sx*.36,.02,1.85),(sx*.355,.20,1.77),(sx*.34,.42,1.55),(sx*.325,.64,1.37),(sx*.32,.80,1.30)],lambda t:.034-.006*t,24)); B.put('wood_dark',rope([(sx*.33,.02,1.41),(sx*.325,.35,1.39),(sx*.32,.64,1.37)],.028,10))
    # a handrail to hold on to, with a knob
    B.put('brass',rope([(.47,.02,1.69),(.47,.70,1.65),(.46,1.13,1.52),(.45,1.22,1.37),(.45,1.12,1.22),(.45,.97,1.17)],.019,36)); B.put('brass',ball(.036,(1,1,1),18,12),(.46,1.225,1.38)); B.put('brass',lathe([(.05,0),(.05,.012),(.03,.03),(.021,.05)],10,20),(.47,0,1.69))
    # a fat pillow where one sits in the water, a folded towel where one sits on the edge
    for i,(x,z) in enumerate(PILLOWS):
        a=math.degrees(math.atan2(x,-z)); p=stone((.40,.115,.19),90+i,10,.95,.5); p.v[:,1]*=1-.30*np.abs(p.v[:,0]/.20)**3; p.v[:,1]+=.004*np.sin(p.v[:,0]*30); p.kind='sheet'
        B.put(('plum','blanket','lilac')[i],bend(p,V(0,0,0),1.185,a,TOP+.075),tint=(1.1,1.05,1.1))
        for s in(-1,1): B.put('amber',ball(.020,(1,1,1),14,10),polar(a+s*9.6,1.185)+V(0,TOP+.072,0))
    a=math.degrees(math.atan2(EDGE[0],-EDGE[1]))
    for k,(m,w) in enumerate((('cream',.42),('blanket',.36))): p=stone((w,.032,.25-.03*k),95+k,9,.8,.5); p.v[:,1]+=.003*np.sin(p.v[:,0]*34+k); p.kind='sheet'; B.put(m,bend(p,V(0,0,0),1.205,a,TOP+.040+.030*k))
    place('props/hot_tub','Visual/Tub','tub_body')
    # the stove at its side: round belly, crooked pipe with a hat, two copper pipes to the water
    S=Hero('tub_stove',(-1.57,0,0),group='stove'); belly=[(.0,.13),(.15,.13),(.19,.16),(.215,.24),(.225,.36),(.21,.47),(.17,.555),(.10,.60),(.085,.62),(.08,.66),(0,.66)]
    S.put('iron',lathe(belly,44,40)); S.put('copper',hoop(.222,.011,48,1.6)+0 if False else hoop(.222,.011,48,1.6),(0,.30,0)); S.put('copper',hoop(.190,.010,44,1.6),(0,.515,0))
    for i in range(3): a=60+i*120; S.put('iron',rope([polar(a,.15)+V(0,.17,0),polar(a,.21)+V(0,.11,0),polar(a,.205)+V(0,.05,0),polar(a,.235)+V(0,.012,0)],lambda t:.026-.008*t+.010*(t>.95),14))
    pipe=[(0,.62,0),(0,.95,.0),(.015,1.35,.01),(-.012,1.60,.0),(-.075,1.78,-.01),(-.085,1.96,0),(-.07,2.22,0)]; S.put('iron',rope(pipe,.056,46))
    for k in(.18,.42,.66,.90): q=spline(pipe,100)[int(k*100)]; S.put('copper',hoop(.058,.009,30,1.4),q)
    S.put('copper',lathe([(.0,.115),(.02,.112),(.05,.085),(.10,.045),(.135,.012),(.132,.0),(.10,.006),(0,.02)],26,30),(-.07,2.27,0),(4,0,-5))
    for g in range(3): a=g*120; S.put('iron',rope([V(-.07,2.18,0)+polar(a,.05),V(-.07,2.30,0)+polar(a,.075)],.007,3))
    # its door looks at the steps
    S.put('iron',lathe([(.105,0),(.112,.012),(.100,.026),(.086,.026),(.082,.012)],0,36),(0,.345,.205),(90,0,0)); 
    for x in(-.045,0,.045): S.put('iron',rope([(x,.27,.236),(x,.42,.236)],.0085,4))
    S.put('brass',ball(.016,(1,1,1),14,10),(.118,.345,.222)); S.put('brass',rope([(.10,.345,.226),(.13,.345,.236),(.135,.315,.240)],.0075,10))
    for y in(.30,.50): S.put('copper',rope([(.18,y,0),(.26,y+.02,.01),(.33,y+.03,0),(.40,y+.03,0)],.030,20)); S.put('brass',hoop(.034,.008,20),(.27,y+.021,.008),(0,0,90))
    place('props/hot_tub','Visual/Stove','tub_stove',stay=True)
    E=Hero('tub_ember',group='ember',seen=False); E.put('ember',lathe([(0,.010),(.05,.012),(.084,.004),(.086,-.01)],0,26),(0,.345,.212),(90,0,0),tint=lambda p:np.clip(1+.5*wave(p,60),.4,1.6)); place('props/hot_tub','Visual/Stove/Ember','tub_ember',keep=True)
    # a stool with towels, a robe hook somebody forgot, slippers
    D=Hero('tub_things',group='things'); X=(1.64,0,.62)
    D.put('wood',lathe([(0,.40),(.17,.40),(.185,.415),(.180,.445),(.16,.455),(0,.452)],0,32),X,tint=tone())
    for i in range(3): a=i*120+20; D.put('wood_dark',rope([V(*X)+polar(a,.11)+V(0,.41,0),V(*X)+polar(a,.15)+V(0,.2,0),V(*X)+polar(a,.175)+V(0,.012,0)],lambda t:.022+.004*math.sin(t*3),12))
    for k,(m,y) in enumerate((('cream',.485),('blanket',.545),('lilac',.60))):
        s=stone((.27-.02*k,.060,.21-.01*k),80+k,10,.9,.5); s.v[:,1]+=.004*np.sin(s.v[:,0]*26+k)+.003*np.sin(s.v[:,2]*40); s.kind='sheet'; D.put(m,s,(X[0]+.01*k,y,X[2]-.008*k),(0,rng.uniform(-12,12),0)); 
        D.put(m,rope([(X[0]-.115,y+.002,X[2]+.108),(X[0],y+.004,X[2]+.114),(X[0]+.115,y+.002,X[2]+.106)],.011,10),tint=(.86,.86,.86))
    for sx,ang in((-1,14),(1,-6)):
        P=V(X[0]-.62+sx*.075,0,X[2]+.55); 
        D.put('plum',lathe([(0,.0),(.045,.0),(.052,.010),(.045,.020),(0,.020)],0,28),P,(0,ang,0),(1,1,2.5)); 
        toe=ball(.056,(1,.72,1.35),26,14); keep=toe.v[:,1]>-.004; D.put('plum',toe,P+rot(0,ang,0)@V(0,.020,-.062),(0,ang,0),tint=(1.15,1.1,1.2)); D.put('amber',plate(star(.018,5),.003,.001),P+rot(0,ang,0)@V(0,.060,-.080),(-78,ang,0))
    # what was worn on the way here, folded on top of the towels, and the boots under the stool. The robe is the first surface: hot_tub.gd dyes it
    C=Hero('tub_clothes',group='clothes'); y0=.632
    for k,(w,h,d,y) in enumerate(((.250,.046,.196,y0+.022),(.236,.040,.186,y0+.060))):
        s=stone((w,h,d),180+k,12,.92,.5); s.v[:,1]+=.0035*np.sin(s.v[:,0]*34+k*2)+.003*np.sin(s.v[:,2]*46+k); s.kind='sheet'; C.put('lilac',s,(X[0]+.006*k,y,X[2]),(0,4-9*k,0)); Q=s.v@rot(0,4-9*k,0).T+V(X[0]+.006*k,y,X[2]); pile=Q if k==0 else np.concatenate([pile,Q]); C.put('lilac',rope([(X[0]-.110,y,X[2]+.096-.003*k),(X[0],y+.003,X[2]+.103-.003*k),(X[0]+.108,y,X[2]+.095-.003*k)],.0100,12),tint=(.84,.84,.84))
    lies=lambda x,z,r=.016:pile[np.hypot(pile[:,0]-x,pile[:,2]-z)<r][:,1].max(); cx,cz=X[0]+.030,X[2]+.004; top=lies(cx,cz,.045)
    C.put('leather',rope([(cx+math.sin(a)*(.016+.0042*a/TAU*1.9),top+.0068,cz+math.cos(a)*(.016+.0042*a/TAU*1.9)) for a in np.linspace(0,TAU*3.4,70)],.0046,160))
    a=TAU*3.4; r=.016+.0042*3.4*1.9; o=V(cx+math.sin(a)*r,top+.0075,cz+math.cos(a)*r); C.put('brass',hoop(.0125,.0030,24),o,(0,20,0)); C.put('brass',plate(star(.014,5),.004,.001),(X[0]-.066,lies(X[0]-.066,X[2]+.04)+.001,X[2]+.040),(-90,0,12))
    for sx,ang in((-1,10),(1,-8)):
        P=V(X[0]+sx*.052,0,X[2]+.02); R=rot(0,ang,0); C.put('leather',shell([(.036,.030),(.037,.09),(.040,.150),(.045,.158),(.044,.168),(.036,.166),(.032,.150),(.030,.05)],24,30),P,R); C.put('leather',ball(.044,(1,.80,1.75),26,16),P+R@V(0,.036,.038),R); C.put('wood_dark',lathe([(0,0),(.046,0),(.048,.006),(.046,.013),(0,.013)],0,30),P+R@V(0,0,.036),R,(1,1,1.72)); C.put('leather',hoop(.0445,.0075,30),P+V(0,.160,0),R,tint=.8)
    place('props/hot_tub','Visual/Clothes','tub_clothes',stay=True)
    # a low bench by the wall of the tower, with firewood under it
    G=Hero('tub_bench',group='bench')
    for k,z in enumerate((-.125,.005,.135)): s=stone((1.10+.02*(k==1),.055,.122),70+k,8,.5,.35); G.put('wood',s,(0,.425,z),(0,rng.uniform(-.5,.5),0),tint=tone(.12,(1.1,1.02,.94)))
    for sx in(-1,1):
        G.put('wood_dark',stone((.075,.06,.40),75+sx,6,.5,.4),(sx*.42,.372,.005),tint=tone())
        for z in(-.13,.14): G.put('wood_dark',rope([(sx*.42,.37,z),(sx*.435,.2,z*1.08),(sx*.45,.012,z*1.2)],lambda t:.034-.006*t+.008*(t>.92),14))
    s=stone((.46,.085,.33),78,10,.95,.5); s.v[:,1]+=.005*np.sin(s.v[:,0]*18); s.kind='sheet'; G.put('plum',s,(-.22,.492,.005),(0,3,0),tint=(1.1,1.05,1.12))
    for i,(x,y,z) in enumerate([(-.30,.066,0),(-.165,.066,.01),(-.03,.064,-.01),(.105,.066,.0),(.24,.066,.01),(-.23,.178,.0),(-.095,.178,.01),(.035,.178,.0),(.17,.18,-.01)]):
        r=rng.uniform(.054,.063); l=lathe([(0,-.17),(r*.92,-.17),(r,-.155),(r*1.02,0),(r*.98,.155),(r*.90,.17),(0,.17)],0,18); G.put('wood' if i%2 else 'wood_dark',l,(x,y,z),(90,0,rng.uniform(-5,5)),tint=tone(.2))
        for s in(-1,1): G.put('wood_light',lathe([(0,.0),(r*.86,.0),(r*.86,.002),(0,.004)],0,18),(x,y,z+s*.171),(90 if s>0 else -90,0,0),tint=lambda p,r=r:1+.12*np.sin(np.linalg.norm(p,axis=1)/r*22))
    place('props/hot_tub','Visual/Things','tub_things'); place('props/hot_tub','Visual/Bench','tub_bench',stay=True)
def duck():
    # a rubber duck, or a rubber somebody: it wears the hat
    f=join(.012,ell((0,.030,0),(.046,.036,.058)),ell((0,.044,.052),(.022,.020,.030)),mirror(ell((.040,.034,.006),(.014,.020,.034),(0,-14,0)))); b=skin(f,(-.075,-.02,-.08),(.075,.085,.10),.0026)
    D=Hero('tub_duck',group='duck'); D.put('amber',b,tint=lambda p:np.outer(1.15+.25*sm(.0,.07,p[:,1]),(1.12,1.06,.72))); D.put('amber',skin(ell((0,.088,-.030),(.034,.032,.034)),(-.045,.045,-.075),(.045,.13,.02),.0024),tint=(1.42,1.34,.92))
    D.put('red_cap',skin(join(.004,ell((0,.083,-.066),(.017,.0055,.016)),ell((0,.077,-.063),(.014,.004,.012))),(-.03,.06,-.09),(.03,.10,-.04),.0016),tint=(1.35,1.25,.7))
    for s in(-1,1): D.put('ink',ball(.0058,(1,1.15,.8),14,10),(s*.0150,.097,-.0575)); D.put('cream',ball(.0017),(s*.0150+.002,.0995,-.0620))
    D.put('plum',lathe([(0,.0),(.044,.0),(.047,.003),(.043,.006),(.028,.008),(.025,.020),(.018,.040),(.010,.058),(.003,.072),(0,.074)],30,30,lambda q,g:q+np.stack([.012*sm(.03,.075,q[:,1]),0*g,.010*sm(.03,.075,q[:,1])],1)),(0,.113,-.026),(-6,0,4)); D.put('amber',hoop(.0275,.0032,28,1.3),(0,.123,-.026),(-6,0,4)); 
    place('props/hot_tub','Visual/Duck/Model','tub_duck')
def fungi():
    # one mushroom of height 1 per color and shape; dev/fungi39.py says where they stand
    forms={'a':(.34,.24,.050,.02),'b':(.27,.34,.042,-.04),'c':(.40,.17,.060,.03)}
    for k,(w,h,st,lean) in forms.items():
        stem=[(st*1.5,0),(st*1.35,.05),(st*1.0,.18),(st*.86,.45),(st*.80,.72),(st*.95,.82)]; bow=lambda q,g,l=lean:q+np.stack([l*np.sin(q[:,1]*3.1)*1.6,0*g,l*.6*np.sin(q[:,1]*4.5)],1)
        cap=[(0,.80+h*.10),(w*.5,.80+h*.03),(w*.90,.785),(w*1.0,.80),(w*.97,.80+h*.18),(w*.80,.80+h*.55),(w*.48,.80+h*.86),(w*.18,.80+h*.98),(0,.80+h)]
        def wob(q,g,s=len(k)+ord(k)): return q*np.stack([1+.035*np.sin(g*3+s),1+0*g,1+.035*np.sin(g*2+s)],1)+np.stack([0*g,.012*np.sin(g*3+s)*np.hypot(q[:,0],q[:,2])/w,0*g],1)
        for m in('teal','violet','rose'):
            F=Hero('fungus_%s_%s'%(k,m),group='f_'+k+m,seen=False); F.put('bone',lathe(stem,22,16,bow),tint=lambda p:np.outer(.72+.34*sm(0,.5,p[:,1]),(1,.98,.94)))
            F.put('bone',lathe([(st*.9,.655),(st*1.9,.640),(st*2.0,.632),(st*1.7,.628),(st*.85,.645)],10,20,wob),tint=(1.05,1,.95))
            def gill(p,w=w): g=np.arctan2(p[:,0],p[:,2]); r=np.hypot(p[:,0],p[:,2])/w; low=sm(.835,.80,p[:,1])*(r<.97); return np.outer((.72+.55*sm(.2,1.0,r)*0+.38*sm(.80,.80+h,p[:,1])),(1,1,1))*(1-low[:,None]*(.18+.22*np.sin(g*34)[:,None]))
            F.put('fungus_'+m,lathe(cap,34,34,wob),tint=gill)
            rr=np.random.default_rng(ord(k)); 
            for i in range(9):
                a=i*2.4+rr.uniform(0,.5); u=rr.uniform(.22,.86); x=u*w; prof=spline([(q[0],q[1]) for q in cap[3:]][::-1],40); j=int(np.argmin(np.abs(prof[:,0]-x))); y=prof[j,1]; s=rr.uniform(.030,.055)*(1.2-.5*u); d=prof[min(j+2,40)]-prof[max(j-2,0)]; tilt=math.degrees(math.atan2(-d[1],d[0]))
                F.put('cream',ball(s,(1,.42,1),14,8),(math.sin(a)*x,y,math.cos(a)*x),rot(0,math.degrees(a),0)@rot(tilt,0,0))
def bubble_ring():
    # a ring on a curly stem, in a dish of suds, on the rim of the tub; the film in it is in props/tub_dome.tscn
    T=Hero('bubble_ring'); T.put('brass',lathe([(0,0),(.058,0),(.066,.004),(.070,.012),(.066,.021),(.058,.020),(.052,.012),(0,.010)],30,44),tint=tone(.05))
    for i in range(3): a=math.radians(i*120+30); T.put('brass',ball(.011,(1,.7,1),16,10),(math.sin(a)*.056,.003,math.cos(a)*.056))
    rg=np.random.default_rng(6)
    for i in range(26): a=rg.uniform(0,TAU); r=.046*math.sqrt(rg.random()); b=rg.uniform(.006,.0135); T.put('cream',ball(b,(1,.85,1),14,9),(math.sin(a)*r,.012+b*.35+.010*(1-r/.046),math.cos(a)*r),tint=(1.06,1.06,1.10))
    T.put('brass',rope([(0,.008,0),(.006,.030,.001),(-.007,.052,0),(.004,.072,0),(0,.094,0)],lambda t:.0068-.0018*math.sin(t*math.pi),30)); T.put('brass',ball(.0105,(1,.85,1),18,12),(0,.088,0))
    p=hoop(.076,.0072,64,1.0,14); T.put('brass',p,(0,.17,0),(90,0,0))
    # a moon on top, two leaves where the stem meets the ring
    T.put('brass',plate(crescent(.017),.005,.0014),(-.002,.266,-.0025),(0,0,-20)); T.put('brass',ball(.0062,(1,1,1),14,10),(0,.250,0))
    for s in(-1,1): T.put('brass',rope([(0,.094,0),(s*.022,.090,0),(s*.040,.099,0),(s*.047,.113,0)],lambda t:.0050*(1-t)+.0012,16))
terrace(); tub(); duck(); fungi(); bubble_ring()
finish('terrace')
