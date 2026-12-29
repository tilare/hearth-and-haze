# What hangs on the wall and under the roof: portrait, clock, ladder, moons, pennants, planets, window frames, beams.
# Each is made around its own middle, looking to +Z, and hung where wall() says.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
from carve import *
F='room/furnishings'; R_='room/tower_room'
def wall(a,y,r,roll=0): R=rot(0,-a,0)@rot(0,0,roll); g=math.radians(a); return R,V(math.sin(g)*r,y,-math.cos(g)*r)
def hang(q): R,p=q; return [float(x) for i in range(3) for x in R[i]]+[float(x) for x in p]
def fold_at(R,p): return hang((R,p))
def picture(x,y):
    # the Previous Tenant, in oil: x, y in meters from the middle
    n=lambda s,k=0:noise3(np.stack([x*s,y*s,0*x],1),k); q=.011*(n(34,1)-.5); r=.011*(n(34,2)-.5); X=x+q; Y=y+r
    def c(h): return np.tile(col(h),(len(x),1))
    def lay(b,t,m): return mix(b,t,np.clip(m,0,1))
    el=lambda cx,cy,a,b,e=.10:sm(1+e,1-e,np.sqrt(((X-cx)/a)**2+((Y-cy)/b)**2))
    # evening behind an arch: sky, a low sun, mountains, a lake of mist
    P=mix(c('d08a4a'),c('33415c'),sm(.02,.44,Y)); P=mix(P,c('f0c070'),.75*np.exp(-((X-.20)**2/.02+(Y-.02)**2/.006))); P=lay(P,c('5a4a6a'),.5*sm(.50,.66,noise3(np.stack([X*6,Y*30,0*X],1),5))*sm(.05,.2,Y))
    P=lay(P,c('4a4668'),sm(.004,-.004,Y-(.045+.075*np.abs(np.sin(X*14+1))+.03*np.sin(X*31)))); P=lay(P,c('2f3a48'),sm(.004,-.004,Y-(-.035+.035*np.abs(np.sin(X*17+2.2))+.012*np.sin(X*47)))); P=lay(P,c('3a3f34'),sm(.004,-.004,Y+.075-.012*np.sin(X*20)))
    m=sm(.0305,.0275,np.hypot(X+.185,Y-.375))*sm(.0255,.0285,np.hypot(X+.172,Y-.383)); P=lay(P,c('ffeec0'),m)
    for i,(a,b) in enumerate(((-.10,.42),(.235,.33),(.12,.43),(-.22,.27),(.20,.42))): P=lay(P,c('ffeec0'),.9*sm(.0062,.0032,np.hypot(x-a,y-b)))
    # curtains, gathered to both sides
    for s in(-1,1): e=.355-.175*sm(-.15,.50,Y)**1.3-.02*np.sin(Y*13+s); w=sm(-.004,.004,s*X-e); f=.5+.5*np.sin((s*X-e)*95/(1+1.5*sm(.5,0,Y))+Y*7); P=lay(P,mix(c('3c1016'),c('a8352f'),f**1.4),w); P=lay(P,c('d09a3e'),w*sm(.013,.008,s*X-e))
    # robe, lit from the left, with a mantle's worth of folds
    sh=np.interp(Y,[-.55,-.47,-.30,-.16,-.07,-.02,.02],[.375,.36,.335,.300,.225,.155,.06]); w=sm(.004,-.004,np.abs(X)-sh)*sm(.05,.03,Y); f=.5+.5*np.sin(X*62+3.4*np.sin(Y*8+X*7)+Y*5*np.sign(X)); L=np.clip(.62-.95*X-.35*np.abs(X)/.3,0,1); P=lay(P,mix(c('2a1230'),c('8a4a86'),(.18+.55*f)*L+.12),w)
    P=lay(P,mix(c('1a0c1e'),c('5c2f5c'),L),w*sm(.018,.0,np.abs(np.abs(X)-(.115+.30*(-.02-Y))))*sm(-.02,-.06,Y)*.7)
    st=.043+.010*sm(-.1,-.47,Y); g=sm(.003,-.003,np.abs(X)-st)*w; P=lay(P,mix(c('8a561e'),c('e0a848'),.5+.5*np.sin(Y*300+np.sin(X*160)*1.4)*.4+.25*(L-.5)),g); P=lay(P,c('5c2f1a'),g*sm(.0035,.0055,np.abs(np.abs(X)-st+.0085)*-1+.009)*.75)
    for k in range(5): yy=-.27-.045*k; P=lay(P,c('5a2650'),g*sm(.0135,.0110,np.hypot(X,Y-yy))*sm(.0095,.012,np.hypot(X-.0062,Y-yy)))
    # a chain with a key
    ch=np.abs(np.hypot(X,(Y+.02)*.72)-.150); P=lay(P,mix(c('8a5a22'),c('f0c868'),.5+.5*np.sin(np.arctan2(X,Y)*70)),sm(.0060,.0038,ch)*sm(-.05,-.075,Y)*w*sm(.035,.05,np.abs(X)))
    # beard: long, combed, white where the light falls
    bw=np.interp(Y,[-.27,-.245,-.17,-.10,-.03,.05,.11],[.0,.014,.058,.093,.125,.142,.13])+.006*np.sin(Y*70+np.sign(X)); b=sm(.004,-.004,np.abs(X+.012*np.sin(Y*16))-bw)*sm(.125,.105,Y); hair=.5+.5*np.sin((X/(bw+.03))*21+2.2*np.sin(Y*19)+4*(n(18,8)-.5)); P=lay(P,mix(c('8a7a6c'),c('f4ead4'),np.clip(.25+.55*hair+.7*(L-.5),0,1)),b)
    # head and ears: there must have been a face
    P=lay(P,mix(c('7a4a36'),c('d8a07c'),L),el(0,.105,.128,.115)); 
    for s in(-1,1): P=lay(P,mix(c('8a5440'),c('d8a07c'),L),el(s*.142,.085,.030,.042)); 
    # hat: a tall one, bent at the tip, brim across
    cx=.012+.055*sm(.27,.44,Y)**1.3; hw=np.interp(Y,[.17,.22,.30,.38,.425,.45],[.128,.112,.072,.036,.016,.0]); fo=.5+.5*np.sin(Y*85+X*22); P=lay(P,mix(c('241030'),c('7d4580'),np.clip(.15+.35*fo+.8*(L-.42),0,1)),sm(.004,-.004,np.abs(X-cx)-hw)*sm(.165,.175,Y))
    yb=.185-.035*(X/.27)**2+.012*np.sin(X*13); P=lay(P,mix(c('1e0c28'),c('8a4e8c'),np.clip(.35+.9*(L-.4)+.4*sm(-.01,.02,Y-yb),0,1)),sm(.004,-.004,np.abs(Y-yb)-.0245*np.sqrt(np.clip(1-(X/.272)**2,0,1)))*sm(.272,.266,np.abs(X))); P=lay(P,mix(c('8a561e'),c('e8b450'),L),sm(.0125,.0095,np.abs(Y-.2215+.10*X**2))*sm(.002,-.004,np.abs(X-cx)-hw))
    a=np.arctan2(X-.012,Y-.292); d=np.hypot(X-.012,Y-.292); P=lay(P,c('f0c45c'),sm(.004,-.003,d-.034*(.52+.48*np.abs(np.cos(a*2.5))**1.7*np.sign(1)))) 
    # soot: somebody blew over the wrong end of the bellows
    a=np.arctan2(X,Y-.092); d=np.hypot(X/1.12,(Y-.092)*1.10); e=.150+.030*(n(15,11)-.5)*2+.022*np.sin(a*5+1)+.014*np.sin(a*11); so=sm(.018,-.034,d-e)*(.90+.10*n(60,3)); so=np.maximum(so,.55*sm(.13,.0,d-e)*sm(.52,.66,noise3(np.stack([np.sin(a)*7,np.cos(a)*7,d*9],1),4)))
    for i,(u,v,k) in enumerate(((-.21,.262,.024),(.245,-.005,.021),(.200,.300,.018),(-.262,.110,.013),(.105,-.150,.012),(-.150,-.075,.010),(.285,.185,.009),(-.07,.385,.009))): so=np.maximum(so,sm(k*1.25,k*.8,np.hypot(X-u,Y-v)*(1+.12*np.sin(np.arctan2(X-u,Y-v)*5+i))))
    P=lay(P,mix(c('0e0b0d'),c('2a2224'),n(40,6)),so)
    # varnish gone brown, strokes of the brush, dark corners
    P=P*(.86+.30*noise3(np.stack([x*150+y*60,y*34-x*20,0*x],1),7))[:,None]*mix(np.ones((len(x),3)),c('d8b070')*1.0,.30); return P*(1-.55*sm(.28,.62,np.hypot(x*1.15,y)))[:,None]
def portrait():
    T=Shape('portrait'); W,H=.82,1.04; n,m=160,206
    def f(u,v): x=(u-.5)*.75; y=(v-.5)*.97; return x,y,.0215
    p=sheet(n,m,f,(0,0,1)); im=picture; k=noise3(np.stack([p.v[:,0]*150+p.v[:,1]*60,p.v[:,1]*34-p.v[:,0]*20,0*p.v[:,0]],1),7); p.v[:,2]+=.0022*(k-.5); P_=Shape('portrait_oil'); P_.add('cream',p,lambda q:im(q[:,0],q[:,1]))
    T.add('wood_dark',block((W-.02,H-.02,.018),.8),'33211b',(0,0,.010))
    # frame: hollow, bead, leaves, all gilded and rubbed
    gold=lambda p:mix(flatc(p,'d59c36'),flatc(p,'7a4a22'),sm(.50,.78,noise3(p*V(24,24,24),3))*.8)*(.80+.36*noise3(p*V(120,120,120),5))[:,None]
    sec=np.array([(-.052,.012),(-.052,.030),(-.047,.035),(-.040,.033),(-.034,.028),(-.022,.026),(-.008,.031),(.004,.042),(.014,.052),(.024,.056),(.033,.051),(.036,.040),(.036,.020),(.034,.004),(-.040,.004)]); e=dense([(-W/2,-H/2,0),(W/2,-H/2,0),(W/2,H/2,0),(-W/2,H/2,0)],.02)
    s=sec*V(1,1); q=np.array([[a,b] for a,b in s]); L=[]
    for (ax,ay),(bx,by),yaw in(((-W/2,-H/2),(W/2,-H/2),0),((W/2,-H/2),(W/2,H/2),90),((W/2,H/2),(-W/2,H/2),180),((-W/2,H/2),(-W/2,-H/2),270)):
        l=math.hypot(bx-ax,by-ay); k=max(2,int(l/.03)); rows=[np.array([[ -l/2+l*t-a*(1 if t==0 else 0)*-1*0,-a,b] for a,b in q]) for t in np.linspace(0,1,k)]
        for i,t in((0,-1),(-1,1)): rows[i]=np.array([[t*(l/2+a),-a,b] for a,b in q])
        g=grid(rows[::-1],False,None,None,'rope'); g.axis=V(1,0,0); T.add('brass',at(g,((ax+bx)/2,(ay+by)/2,0),(0,0,yaw)),gold,g=.0)
        for i in range(int(l/.0165)): x=-l/2+.045+(i+.5)*.0165; T.add('brass',at(at(ball(.0062,(1,1,.7),12,8),(x,.0465,.0330)),((ax+bx)/2,(ay+by)/2,0),(0,0,yaw)),'e6b54e') if x<l/2-.045 else None
        for i in range(int(l/.115)): x=(i-(int(l/.115)-1)/2)*.115; 
        for i in range(int(l/.115)):
            x=(i-(int(l/.115)-1)/2)*.115; 
            for sg in(-1,1): T.add('brass',at(at(leafy(.050,.022,.35,.35,.0,6,9),(x,.0105,.0375),aim((sg,-.42,.06),0)),((ax+bx)/2,(ay+by)/2,0),(0,0,yaw)),veins('b57f2c','f0c55c',.022,.050,5))
    for sx in(-1,1):
        for sy in(-1,1):
            c=V(sx*W/2,sy*H/2,.040); b=math.degrees(math.atan2(sy,sx)); T.add('brass',at(turnz(lathe([(0,.030),(.012,.029),(.020,.024),(.026,.014),(.040,.010),(.047,.004),(.047,-.02),(0,-.02)],30,44)),c),gold)
            for a in(-72,-36,0,36,72): T.add('brass',at(leafy(.062,.030,.7,.30,0,8,10),c+V(0,0,.004),aim((math.cos(math.radians(b+a)),math.sin(math.radians(b+a)),.32),0)),veins('b57f2c','f0c55c',.030,.062,5))
            for a in(150,210): T.add('brass',at(leafy(.070,.026,.6,.30,0,8,10),c+V(0,0,.004),aim((math.cos(math.radians(b+a+(15 if a<180 else -15))),math.sin(math.radians(b+a+(15 if a<180 else -15))),.30),0)),veins('b57f2c','f0c55c',.026,.070,5))
    T.add('brass',plate(crescent(.036,36),.014,.005),gold,(0,H/2+.012,.044),(0,0,90)); T.add('brass',plate(star(.015,5,.45),.010,.003),'f0c55c',(0,H/2+.028,.046))
    # the plate with the name; the letters lie at .064
    o=[(-.262,-.030),(-.250,-.040),(.250,-.040),(.262,-.030),(.256,-.016),(.270,0),(.256,.016),(.262,.030),(.250,.040),(-.250,.040),(-.262,.030),(-.256,.016),(-.270,0),(-.256,-.016)]; T.add('brass',plate(dense(o,.012),.012,.003),lambda p:flatc(p,'b98a3e')*(.82+.32*noise3(p*V(30,160,60),4))[:,None],(0,-H/2,.0495)); T.add('wood_dark',block((.50,.074,.050),.8),'4a2f26',(0,-H/2,.026))
    for s in(-1,1): T.add('brass',ball(.0058,(1,1,.6),14,10),'f0c55c',(s*.246,-H/2,.0612))
    place(F,'Portrait/Oil','portrait_oil'); place(F,'Portrait','portrait',at=fold_at(rot(0,-90,0)@rot(0,0,-2.2),V(4.725,2.24,0)))
def clock():
    T=Shape('clock')
    def wavy(q,g): r=np.hypot(q[:,0],q[:,2]); k=1+.030*np.cos(g*12)*sm(.235,.27,r); return np.stack([q[:,0]*k,q[:,1],q[:,2]*k],1)
    T.add('wood_dark',turnz(lathe([(0,0),(.262,0),(.270,.008),(.271,.026),(.262,.036),(.256,.040),(.250,.052),(.242,.058),(.234,.054),(0,.054)],50,168,wavy)),lambda p:streak(p,'4c3026','85593f',6,1,.8))
    # crown with a moon asleep, leaves to both sides, a drop below
    o=[(-.165,-.02),(-.150,.030),(-.118,.040),(-.098,.075),(-.058,.082),(-.042,.118),(0,.142),(.042,.118),(.058,.082),(.098,.075),(.118,.040),(.150,.030),(.165,-.02)]; T.add('wood_dark',plate(dense(o,.008)[::-1],.034,.009),lambda p:streak(p,'4c3026','85593f',7,0,.8),(0,.235,.0)); T.add('brass',plate(crescent(.034,36),.008,.0026),'dba844',(-.004,.312,.0330)); T.add('brass',plate(star(.0105,5,.45),.006,.0018),'f0c55c',(.0165,.316,.0330))
    for s in(-1,1):
        for a,l in((62,.075),(84,.058),(40,.060)): T.add('wood_light',at(leafy(l,l*.44,.7,.3,.03,8,12),(s*.045,.268,.036),aim((s*math.sin(math.radians(a)),math.cos(math.radians(a)),.18),0)),veins('8a5a38','c9966a',l*.44,l,5))
    o=[(-.110,.03),(-.090,-.012),(-.052,-.020),(-.036,-.052),(0,-.078),(.036,-.052),(.052,-.020),(.090,-.012),(.110,.03)]; T.add('wood_dark',plate(dense(o,.008),.030,.008),lambda p:streak(p,'4c3026','85593f',9,0,.8),(0,-.255,0)); T.add('brass',turnz(lathe([(0,.012),(.008,.010),(.0125,.004),(.0135,0),(0,-.002)],12,28)),'dba844',(0,-.290,.030))
    # two weights on chains, for the look of it
    for s,l in((-1,.150),(1,.215)):
        for i in range(int(l/.0085)): T.add('brass',at(hoop(.0046,.0011,16,1),(s*.060,-.262-i*.0085,.026),(90 if i%2 else 90,0,90 if i%2 else 0)),'c08a34')
        y=-.262-l; T.add('wood_dark',lathe([(0,.006),(.006,.004),(.010,-.004)]+[(.0125+.0045*math.sin(PI*min(1,t*1.15+.12))+.0022*((t*7)%1),-.008-t*.052) for t in np.linspace(0,1,29)]+[(.005,-.064),(0,-.066)],0,30),lambda p:mix(flatc(p,'4c3026'),flatc(p,'a87a50'),sm(.3,.9,np.sin(p[:,1]*840)*.5+.5)),(s*.060,y,.026))
    T.add('brass',ring_z(.232,.0125,110,.8),lambda p:flatc(p,'c98f36')*(.80+.36*noise3(p*V(60,60,60),4))[:,None],(0,0,.0600)); T.add('brass',ring_z(.2160,.0035,110),'efc25c',(0,0,.0660))
    # the face is painted; its words lie at .0725
    D=Shape('clock_face'); face=lambda p:mix(flatc(p,'f0dcae'),flatc(p,'b48c54'),.8*sm(.12,.225,np.hypot(p[:,0],p[:,1]))+.30*sm(.5,.7,noise3(p*22,3)))
    D.add('cream',turnz(lathe([(r,.0705) for r in np.linspace(0,.221,16)]+[(.221,.066),(0,.066)],0,120)),face); place(F,'Clock/Face','clock_face')
    for r,w in((.2110,.0006),(.2025,.0006)): T.add('ink',ring_z(r,w,110),'3a2430',(0,0,.0706))
    for i in range(60):
        g=i/60*TAU; r=.2068; T.add('ink',at(plate([(-.0034,0),(0,-.0072),(.0034,0),(0,.0072)] if i%5==0 else [(-.0007,-.003),(.0007,-.003),(.0007,.003),(-.0007,.003)],.0006,0),(math.sin(g)*r,math.cos(g)*r,.0704),(0,0,-math.degrees(g))),'3a2430')
    T.add('amber',plate(star(.044,8,.55),.0010,.0003),'b5702c',(0,0,.0702))
    # one hand, and it means it
    h=[(-.0075,-.040),(0,-.052),(.0075,-.040),(.0045,-.022),(.0075,0),(.0050,.030),(.0135,.046),(.0125,.060),(.0040,.066),(.0045,.098),(.0120,.100),(0,.140),(-.0120,.100),(-.0045,.098),(-.0040,.066),(-.0125,.060),(-.0135,.046),(-.0050,.030),(-.0075,0),(-.0045,-.022)]; T.add('ink',plate(h,.0035,.0010),'4a3440',(0,0,.0765),(0,0,-118)); T.add('brass',turnz(lathe([(0,.0105),(.0080,.0088),(.0135,.0035),(.0145,-.002),(0,-.003)],16,30)),'efc25c',(0,0,.0790))
    place(F,'Clock','clock',at=hang(wall(157.5,2.45,5.37)))
def ladder():
    T=Shape('ladder'); f=V(0,0,.46); h=V(0,3.18,-.03); rng=np.random.default_rng(6)
    side=lambda s,u:f+(h-f)*u+V(s*(.19-.0266*u),0,0)+V(.006*math.sin(u*7+s*2),0,.004*math.sin(u*9+s))
    for s in(-1,1): T.add('wood_dark',sweep([side(s,u) for u in np.linspace(-.004,1,40)],lambda t,s=s:boxy(.040-.006*t+.003*math.sin(t*23+s),.054-.008*t+.003*math.sin(t*17),20,3.2),160,(0,0,1)),grain('4c3026','85593f',s+4)); T.add('iron',sweep([side(s,u) for u in np.linspace(-.005,.012,4)],lambda t:boxy(.0465,.0605,20,3.4),0,(0,0,1)),'4a4350',g=.4)
    for i in range(9):
        u=(i+.75)/9.6; a,b=side(-1,u),side(1,u); w=.0255*(1 if i%4 else 1.06); a=a-V(.020,0,0); b=b+V(.020,0,0); mid=(a+b)/2-V(0,.0035,0)
        T.add('wood',sweep([a,(a+mid)/2-V(0,.001,0),mid,(b+mid)/2-V(0,.001,0),b],lambda t,i=i:boxy(.030+.003*math.sin(t*9+i),.034-.006*math.exp(-((t-.5)/.22)**2),18,2.7),34,(0,0,1)),(lambda i:(lambda p:mix(streak(p,'6d4430','9a6a44',i+3,0),flatc(p,'d8ac7c'),.75*np.exp(-((p[:,0])/.075)**2)*sm(.35,.6,noise3(p*V(18,60,60),i)))))(i))
        for s,q in((-1,side(-1,u)),(1,side(1,u))):          # lashed crosswise with rope
            for k in range(4): d=(k-1.5)*.0066; T.add('rope',loop([q+V(x*.0245,d+y*.0225,z*.0315) for x,y,z in((-1,-1,-1),(-1,-1,1),(1,1,1),(1,1,-1))] if (k%2) else [q+V(x*.0245,d+y*.0225,z*.0315) for x,y,z in((-1,1,-1),(-1,1,1),(1,-1,1),(1,-1,-1))],.0040,30,8),twine('b5966a','7a5c3c'))
            T.add('rope',ball(.0088,(1,1,.8),12,8),twine('b5966a','7a5c3c'),q+V(s*.006,0,.035))
    for s in(-1,1): q=side(s,.985); T.add('iron',sweep([q+V(0,-.10,-.022),q+V(0,-.02,-.028),q+V(0,.030,-.034),q+V(0,.044,-.060),q+V(0,.030,-.086),q+V(0,.0,-.088)],lambda t:boxy(.020,.0085,14,4),30,(1,0,0)),'4a4350',g=.4)
    R,p=wall(288.5,0,5.0); L=np.array([[.999144,.041365,-.000286],[-.041365,.999048,-.013841],[-.000286,.013841,.999904]]); place(F,'Ladder','ladder',at=fold_at(L@R,L@p+V(-.032538,-.197596,-.010887)))
def moons():
    T=Shape('moon_phases'); rng=np.random.default_rng(8)
    T.add('wood_dark',sweep([(-.52,.150,.035),(-.2,.156,.036),(.2,.156,.036),(.52,.150,.035)],lambda t:boxy(.034,.050+.012*math.exp(-((t-.5)/.12)**2),20,3),60,(0,1,0)) if False else sweep([(-.52,.150,.035),(-.2,.156,.036),(.2,.156,.036),(.52,.150,.035)],lambda t:circ(.0185+.0075*math.exp(-((t-.5)/.10)**2)+.0012*math.sin(t*60),20),110),lambda p:streak(p,'4c3026','85593f',6,0))
    for s in(-1,1): T.add('brass',at(lathe([(0,-.004),(.0215,-.004),(.0235,0),(.0215,.010),(.0135,.016),(.0120,.022),(.0185,.032),(.0165,.044),(.0070,.054),(0,.056)],40,30),(s*.518,.150,.035),stand((s,0,0))),'c98f36'); T.add('brass',plate(star(.012,5,.45),.005,.0016),'f0c55c',(s*.36,.1535,.0535)); T.add('iron',cord([(s*.30,.155,-.015),(s*.30,.140,.010),(s*.30,.126,.034),(s*.30,.135,.058),(s*.30,.160,.062)],.0058,20,10),'4a4350')
    T.add('brass',plate(crescent(.0155,30),.005,.0016),'f0c55c',(-.002,.156,.0580))
    # five times the same moon, its craters always in the same place
    C=[(rng.uniform(-.055,.055),rng.uniform(-.055,.055),rng.uniform(.006,.016)) for _ in range(17)]; R=.078
    def shape(q,g):
        x,z=q[:,0],q[:,2]; d=0*x
        for a,b,r in C: t=np.hypot(x-a,z-b)/r; d+=r*.17*(np.where(t<1,-(1-t*t),0)+.55*np.exp(-((t-1.05)/.20)**2))
        return np.stack([x,q[:,1]+d*(q[:,1]>0),z],1)
    base=turnz(lathe([(0,.0225),(.02,.0218),(.04,.0192),(.055,.0156),(.066,.0110),(.073,.0062),(.0775,0),(.074,-.004),(0,-.005)],80,120,shape))
    for i in range(5):
        x=(i-2)*.23; y=-.004*(i%2)
        def look(p,i=i):
            u,v=p[:,0]/R,p[:,1]/R; xt=np.sqrt(np.clip(1-v*v,0,1)); k=[.55,-.45,-9,-.45,.55][i]; s=1 if i<2 else -1; lit=sm(-.05,.06,s*u-k*xt); n=noise3(p*V(34,34,34),4)
            c=mix(flatc(p,'f2dfb0'),flatc(p,'a98a62'),.8*sm(.50,.66,n)); 
            for a,b,r in C: c=c*(1-.35*sm(1.,.6,np.hypot(p[:,0]-a,-p[:,1]-b*1)/r)*.0)[:,None]
            return mix(mix(flatc(p,'22223c'),flatc(p,'3f3f62'),n)*(.9),c,lit)*(.88+.22*noise3(p*150,5))[:,None]
        look.own=1; T.add('cream',base,look,(x,y,.026)); T.add('brass',ring_z(R+.0005,.0036,90),'c98f36',(x,y,.0255)); T.add('brass',at(hoop(.0055,.0014,18),(x,y+R+.0072,.0255),(90,0,0)),'c98f36')
        T.add('rope',cord([(x,.134,.036),(x+.001,.110,.034),(x,y+R+.011,.0265)],.0022,10,8),'b5966a'); T.add('amber' if i%2 else 'plum',ball(.0068,(1,.9,1),14,10),'d8963c' if i%2 else '8a4a80',(x,.112,.034))
        T.add('rope',hoop(.0205,.0026,26),'b5966a',(0,0,0)) if False else T.add('rope',at(hoop(.0215,.0026,26),(x,.153+.002*(2-abs(i-2))*.5,.0355),(0,0,90)),'b5966a')
        if i<4: X=x+.115; T.add('rope',cord([(X,.136,.036),(X,.055,.032)],.0016,6,6),'b5966a'); T.add('brass',plate(star(.0135,5,.45),.0040,.0013),'dba844',(X,.040,.030))
    place(F,'MoonPhases','moon_phases',at=hang(wall(232.5,2.30,5.38)))
def pennants():
    for k,(node,a,name) in enumerate((('Pennant',-20.5,'pennant_sun'),('Pennant2',21.0,'pennant_moon'))):
        T=Shape(name); W=.42; ph=k*1.7
        low=lambda x:-.42-.20*(1-abs(x)/(W/2)); top=.548
        def z(x,y): t=sm(.5,-.6,y); return .046+(.0045+.0125*t)*math.sin(x*27+ph+.8*math.sin(y*4+ph))+.0045*math.sin(x*61+y*5)*t+.012*t*math.cos(y*3+ph)
        def f(u,v): x=(u-.5)*W; y=top+(low(x)-top)*v; return (x*(1-.035*math.sin(v*PI)),y,z(x,y))
        c=sheet(72,190,f,(0,0,1),True)
        def look(p):
            x,y=p[:,0]/(1-.035*np.sin(np.clip((top-p[:,1])/1.05,0,1)*PI)),p[:,1]; l=-.42-.20*(1-np.abs(x)/(W/2)); d=y-l; e=W/2-np.abs(x); th=.88+.16*np.sin(x*1500)*.5+.12*np.sin(y*1300)*.5
            c=mix(flatc(p,'4a2040'),flatc(p,'7d3f68'),noise3(p*V(11,11,11),3)); gold=mix(flatc(p,'c07f2c'),flatc(p,'f0bc58'),.5+.5*np.sin((x+y)*700)); cr=flatc(p,'f0dcae')
            c=mix(c,gold,sm(.112,.108,d)*sm(.020,.024,d)); c=mix(c,gold,sm(.0025,.001,np.abs(d-.128)-.0022)); c=mix(c,gold,sm(.0025,.001,np.abs(e-.014)-.0028)*sm(.12,.13,d)); c=mix(c,gold,sm(.0025,.001,np.abs(y-.455)-.010)); c=mix(c,gold,sm(.0025,.001,np.abs(y-.428)-.0022))
            u=((x+W)/.052)%1; g=((u-.5)*.052); c=mix(c,flatc(p,'5c2a50'),sm(.0022,-.0010,np.hypot(g,d-.066)-.0125)*(sm(-.0010,.0022,np.hypot(g-.0060,d-.066)-.0100) if k else 1))
            r=np.hypot(x,y-.16); a=np.arctan2(x,y-.16)
            if k==0: s=r-(.050+.072*np.abs(np.cos(a*4))**3.2); c=mix(c,cr,sm(.002,-.002,s)*sm(.036,.040,r)); c=mix(c,gold,sm(.030,.026,r)); c=mix(c,gold,sm(.0022,.0008,np.abs(r-.138)-.0016))
            else: c=mix(c,cr,sm(.002,-.002,r-.112)*sm(-.002,.002,np.hypot(x-.046,y-.182)-.092)); s=np.hypot(x-.052,y-.176); b=np.arctan2(x-.052,y-.176); c=mix(c,gold,sm(.002,-.002,s-.036*(.45+.55*np.abs(np.cos(b*2.5))**2)))
            for q,(sx,sy,sr) in enumerate(((-.12,.34,.016),(.13,.33,.013),(.0,-.10,.020),(-.11,-.09,.012),(.12,-.12,.014),(-.05,-.235,.011),(.055,-.245,.013),(0,.375,.012))): s=np.hypot(x-sx,y-sy); b=np.arctan2(x-sx,y-sy); c=mix(c,gold if q%2 else cr,sm(.0018,-.0014,s-sr*(.38+.62*np.abs(np.cos(b*2))**4)))
            return c*(th*(.86+.24*noise3(p*V(60,60,60),6)))[:,None]
        T.add('cream',c,look)
        T.add('wood_dark',sweep([(-.262,.552,.046),(-.1,.5525,.0465),(.1,.5515,.0455),(.262,.552,.046)],lambda t:circ(.0145+.001*math.sin(t*40),16),40),lambda p:streak(p,'4c3026','85593f',6,0)); 
        for s in(-1,1): T.add('brass',at(lathe([(0,-.004),(.0175,-.004),(.0185,.002),(.0110,.008),(.0100,.014),(.0195,.026),(.0175,.038),(.0060,.050),(0,.052)],36,28),(s*.258,.552,.046),stand((s,0,0))),'c98f36')
        T.add('rope',cord([(-.215,.566,.046),(-.10,.625,.030),(0,.668,.022),(.10,.625,.030),(.215,.566,.046)],.0040,40,10),twine('b5966a','7a5c3c')); T.add('iron',at(lathe([(0,.030),(.0105,.028),(.0115,.024),(.0050,.020),(.0045,-.01),(0,-.01)],20,18),(0,.664,.008),stand((0,.15,1))),'4a4350')
        for i in range(9): x=(i-4)*.048; T.add('plum',sweep([(x,.548,.0640),(x,.566,.0560),(x,.5695,.046),(x,.566,.0360),(x,.548,.0300)],lambda t:boxy(.026,.0036,12,4),14,(1,0,0)),cloth('6a305a','9a5a86',i)) 
        def tassel(x,y,zz,s):
            T.add('amber',ball(.0085*s,(1,1.1,1),16,12),'d8963c',(x,y-.008*s,zz)); T.add('brass',hoop(.0062*s,.0018*s,20),'f0c55c',(x,y-.0165*s,zz)); r=np.random.default_rng(3)
            for i in range(26): g=i*2.4; q=.0056*s*math.sqrt((i+.5)/26); T.add('amber',cord([(x+math.sin(g)*q,y-.015*s,zz+math.cos(g)*q),(x+math.sin(g)*q*1.7,y-.034*s,zz+math.cos(g)*q*1.7),(x+math.sin(g)*q*2.0,y-(.062+.006*r.random())*s,zz+math.cos(g)*q*2.0)],.0013*s,6,6),'d8963c' if i%3 else '8a4a2a')
        tassel(0,-.619,z(0,-.62),1.25)
        for s in(-1,1): tassel(s*.207,-.424,z(s*.207,-.42),.9)
        place(F,node,name,at=hang(wall(a,3.05,5.37)))
def planets():
    T=Shape('planet_sun'); y=-.62; T.add('rope',cord([(0,.0,0),(.002,-.25,.001),(0,-.52,0)],.0055,30,10),twine('b5966a','7a5c3c')); T.add('rope',cord([(0,-.72,0),(0,-.94,0)],.0045,10,8),twine('b5966a','7a5c3c')); T.add('brass',lathe([(0,-.498),(.006,-.498),(.0085,-.505),(.0080,-.515),(.018,-.520),(.026,-.527),(0,-.530)],20,28),'dba844')
    def boil(q,g): k=1+.030*(noise3(q*V(24,24,24),2)-.5)*2; return q*k[:,None]
    T.add('amber',lathe([(math.sin(a)*.112,-math.cos(a)*.112) for a in np.linspace(0,PI,60)],0,90,boil),lambda p:mix(mix(flatc(p,'c4682a'),flatc(p,'f8c860'),sm(.30,.70,noise3(p*V(24,24,24)+3*np.stack([noise3(p*14,5),noise3(p*14,6),noise3(p*14,7)],1),2))),flatc(p,'fff0b0'),.6*sm(.62,.75,noise3(p*40,8))),(0,y,0))
    for i in range(16):
        g=i/16*TAU; L=.074 if i%2==0 else .048; d=V(math.cos(g),0,math.sin(g)); s=V(-math.sin(g),0,math.cos(g)); T.add('brass',sweep([V(0,y,0)+d*(.104+L*t)+s*(.0075*math.sin(t*TAU*(1 if i%2==0 else 0))) for t in np.linspace(0,1,16)],lambda t,i=i:boxy(max(.0005,.0250*(1-t)**.8),max(.0005,.0085*(1-.7*t)),12,2.4),0,(0,1,0)),'e0ab44')
    T.add('brass',hoop(.1125,.0055,90),'c98f36',(0,y,0)); T.add('brass',lathe([(0,-.708),(.022,-.712),(.012,-.724),(.007,-.732),(0,-.733)],14,24),'dba844')
    T.add('brass',ball(.0135,(1,1.2,1),18,12),'dba844',(0,-.945,0)); place(F,'Planets/Sun','planet_sun',stay=True)
    def arm(T,r,y,by):
        T.add('brass',lathe([(.0100,y-.011),(.0150,y-.011),(.0170,y-.006),(.0170,y+.006),(.0150,y+.011),(.0100,y+.011)],14,28),'c98f36'); T.add('brass',cord([(-r*.32,y,0),(-r*.15,y+.006,0),(0,y+.003,0),(r*.5,y+.012,0),(r*.9,y+.004,0),(r,y-.003,0),(r+.010,y+.006,0),(r+.004,y+.014,0)],lambda t:.0052-.0018*t,60,12),'dba844')
        T.add('brass',at(plate(star(.026,5,.50),.010,.0035),(-r*.32-.004,y,-.005)),'e6b54e') if by%2 else T.add('brass',at(plate(crescent(.026,32),.010,.0035),(-r*.32,y,-.005)),'e6b54e')
        T.add('rope',cord([(r,y-.002,0),(r,y-.128,0)],.0022,8,8),'b5966a'); T.add('brass',hoop(.0040,.0012,14),'c98f36',(r,y-.004,0))
    for i,(r,y,s,name) in enumerate(((.27,-.40,.034,'planet_clay'),(.40,-.50,.054,'planet_sea'),(.56,-.74,.047,'planet_lilac'),(.72,-.60,.074,'planet_ringed'))):
        T=Shape(name); arm(T,r,y,i); c=V(r,y-.13-s,0); T.add('brass',lathe([(0,s+.004),(.0045,s+.003),(.0070,s-.001),(s*.24,s*.975),(0,s*.96)],10,18),'c98f36',c); globe=[(math.sin(a)*s,-math.cos(a)*s) for a in np.linspace(0,PI,60)]
        if i==0:
            K=np.random.default_rng(5).normal(size=(16,3)); K/=np.linalg.norm(K,axis=1)[:,None]; w=np.random.default_rng(6).uniform(.16,.40,16)
            def pit(q,g):
                n=q/s; d=np.zeros(len(q)); 
                for a,b in zip(K,w): t=np.linalg.norm(n-a,axis=1)/b; d+=b*.16*(np.where(t<1,-(1-t*t),0)+.5*np.exp(-((t-1.05)/.18)**2))
                return q*(1+d)[:,None]
            T.add('clay',lathe(globe,0,84,pit),lambda p:mix(flatc(p,'8a4a30'),flatc(p,'e09a68'),sm(.94,1.05,np.linalg.norm(p,axis=1)/s))*(.8+.4*noise3(p*90,4))[:,None],c)
        elif i==1:
            def look(p): q=p/s; n=noise3(q*1.9+.6*np.stack([noise3(q*4,1),noise3(q*4,2),noise3(q*4,3)],1),9); w=noise3(q*V(3,8,3)+2*noise3(q*3,4)[:,None],5); o=mix(mix(flatc(p,'1f5a66'),flatc(p,'4aa8a0'),sm(.40,.60,n)),flatc(p,'8fae5a'),sm(.565,.590,n)); return mix(o,flatc(p,'f4f0e0'),.85*np.maximum(sm(.60,.70,w),sm(.84,.90,np.abs(q[:,1]))))
            look.own=1; T.add('cream',lathe(globe,0,84),look,c)
        elif i==2:
            def look(p): q=p/s; t=q[:,1]*7+.9*(noise3(q*V(2.4,5,2.4),3)-.5)*2; c=mix(flatc(p,'6a5490'),flatc(p,'c8a8e0'),.5+.5*np.sin(t*2.2)); c=mix(c,flatc(p,'e8c8d8'),.7*sm(.7,1.,np.sin(t*1.1+1))); return mix(c,flatc(p,'8a3f6a'),.85*sm(.30,.20,np.sqrt(((np.arctan2(q[:,2],q[:,0])-.9)*.9)**2+((q[:,1]+.25)*1.7)**2)))
            look.own=1; T.add('cream',lathe(globe,0,84),look,c); T.add('brass',cord([c+V(s*.9,.006,0),c+V(.066,.014,0),c+V(.076,.020,0)],.0015,8,6),'c98f36'); T.add('cream',ball(.0145,seg=26,rings=18),lambda p:mix(flatc(p,'f0e0b8'),flatc(p,'a08868'),sm(.5,.65,noise3(p*150,2))),c+V(.080,.021,0))
        else:
            def look(p): q=p/s; t=q[:,1]*9+.5*(noise3(q*V(2,6,2),3)-.5); return mix(mix(flatc(p,'c98a4a'),flatc(p,'f4dcae'),.5+.5*np.sin(t*2)),flatc(p,'9a5a38'),.5*sm(.8,1.,np.sin(t*3.1+.5)))
            look.own=1; T.add('cream',lathe(globe,0,90),look,c); R=rot(18,0,12)
            for a,b,h in((1.30,1.52,'e8b04c'),(1.57,1.70,'a8703a'),(1.74,1.80,'f0cc80')): T.add('cream',at(lathe([(s*a,-.0010),(s*a+.001,.0010),(s*b-.001,.0010),(s*b,-.0010),(s*b-.001,-.0018),(s*a+.001,-.0018),(s*a,-.0010)],0,110),(0,0,0),R),lambda p,h=h:flatc(p,h)*(.72+.5*noise3(np.stack([np.linalg.norm(p-c,axis=1)*900,0*p[:,0],0*p[:,0]],1),3))[:,None],c)
        place(F,'Planets/Orbits/Planet%s'%(i+1 if i else ''),name,stay=True)
def windows():
    T=Shape('window_frame'); g=lambda k,h='4c3026',h2='7f563d':grain(h,h2,k)
    def bar(a,b,w,d,k,ax):
        # a molded bar: thick in the middle, a quarter round toward the glass
        s=np.array([(-w/2,-d*.30),(-w/2,d*.30),(-w*.40,d*.36),(-w*.33,d*.37),(-w*.24,d*.50),(w*.24,d*.50),(w*.33,d*.37),(w*.40,d*.36),(w/2,d*.30),(w/2,-d*.30),(w*.40,-d*.36),(w*.24,-d*.50),(-w*.24,-d*.50),(-w*.40,-d*.36)]); a,b=V(*a),V(*b); n=max(3,int(np.linalg.norm(b-a)/.03)); r=np.random.default_rng(k); j=V(1,0,0) if ax else V(0,1,0)
        T.add('wood_dark',sweep([a+(b-a)*t+j*(.0012*math.sin(t*11+k)) for t in np.linspace(0,1,n)],lambda t:s*(1+.025*math.sin(t*23+k)),0,(0,0,1)),g(k))
    for x in(-.75,.75): bar((x,-.875,0),(x,.875,0),.074,.086,3 if x<0 else 4,1)
    bar((0,-.83,0),(0,.83,0),.056,.074,5,1)
    for y,k in((-.85,6),(.85,7)): bar((-.785,y,.001),(.785,y,.001),.074,.088,k,0)
    bar((-.73,.2,.001),(.73,.2,.001),.056,.076,8,0)
    for x in(-.75,.75):
        for y in(-.85,.85): T.add('wood_dark',block((.088,.088,.094),1.),g(9+x+y),(x,y,0)); T.add('brass',turnz(lathe([(0,.0075),(.009,.0062),(.0150,.0020),(.0160,0),(0,-.002)],12,28)),'c98f36',(x,y,.0465))
        for y in(-.74,.74,.2): 
            for q in(-1,1): T.add('wood_light',turnz(lathe([(0,.0030),(.0050,.0024),(.0060,0),(0,-.002)],8,16)),'a8744a',(x,y+q*.030,.0420),(0,0,0))
    # a carved sun where the bars cross; a latch
    T.add('wood',plate(disc(.060,60,1.),.013,.005),grain('5f3c2c','96684a',4),(0,.2,.0330)); T.add('brass',plate(star(.047,8,.52),.007,.0024),'c98f36',(0,.2,.0440)); T.add('brass',ball(.0155,(1,1,.55),24,14),'efc25c',(0,.2,.0520))
    T.add('brass',plate([(-.011,-.052),(0,-.060),(.011,-.052),(.011,.052),(0,.060),(-.011,.052)],.005,.0016),'c98f36',(0,-.27,.0365)); T.add('brass',turnz(lathe([(0,.022),(.0075,.021),(.0085,.014),(.0065,0),(0,0)],14,22)),'dba844',(0,-.262,.0400)); T.add('brass',cord([(0,-.262,.056),(.020,-.268,.060),(.044,-.285,.058),(.066,-.290,.058)],lambda t:.0066-.0010*t+.0022*math.exp(-((t-1)/.12)**2),24,14),'efc25c')
    for n in('Window','Window2'): place(R_,n+'/Frame','window_frame',[n+'/Frame%d'%i for i in range(2,7)],at=[1,0,0,0,1,0,0,0,1,0,0,0])
    S=Shape('window_sill')
    for i,(z,w) in enumerate(((-.134,.150),(.012,.140),(.143,.128))): S.add('wood',block((1.80,.074,w),.8),grain('6d4430','a87850',i+2),(.002*(-1)**i,.0080,z))
    S.add('wood_dark',sweep([(-.86,-.0370,.172),(.86,-.0370,.172)],lambda t:np.array([(-.0,-.016),(.016,-.010),(.020,.004),(.012,.012),(-.014,.012),(-.014,-.016)])[::-1],0,(0,1,0)) if False else block((1.72,.022,.300),.9),grain('4c3026','7f563d',5),(0,-.0345,.0))
    for x in(-.62,.62):
        o=[(0,0),(.150,0),(.150,-.022),(.118,-.034),(.096,-.062),(.070,-.082),(.046,-.090),(.040,-.120),(.018,-.142),(0,-.146)]; S.add('wood_dark',at(plate(dense(o,.008)[::-1],.050,.008),(x-.025,-.044,-.02),(0,-90,0)) if False else at(plate(dense(o,.008),.050,.008),(x+.025,-.044,.02),(0,-90,0)),grain('4c3026','7f563d',x+8))
    place(R_,'Window2/Sill','window_sill',at=[1,0,0,0,1,0,0,0,1,0,-.9,.2])
def beam(T,m,w,h,L,seed,h1,h2,k=36,step=.055,knots=5):
    # hewn with an axe: a chamfer that wavers, flat scallops, cracks along it, knots; along Z, its underside is what one sees
    r=np.random.default_rng(seed); n=int(L/step); K=[(r.uniform(-L/2+.3,L/2-.3),r.uniform(0,TAU),r.uniform(.022,.042)) for _ in range(knots)]; g=np.arange(k)/k*TAU+PI/k; c,s=np.cos(g),np.sin(g); l=(np.abs(c)**7+np.abs(s)**7)**(-1/7); rows=[]; peri=np.stack([c*l*w/2,s*l*h/2],1)
    for i in range(n+1):
        z=-L/2+L*i/n; q=np.stack([peri[:,0],peri[:,1],0*c+z],1); d=noise3(np.stack([c*2.2,s*2.2,0*c+z*3.4],1),seed); e=noise3(np.stack([c*9,s*9,0*c+z*1.1],1),seed+3); a=1-.050*np.abs(d-.5)*2-.030*sm(.60,.72,e); rows.append(q*np.stack([a,a,1+0*a],1))
    p=grid([np.zeros((1,3))+V(0,0,-L/2)]+rows+[np.zeros((1,3))+V(0,0,L/2)],False,None,None,'rope'); p.axis=V(0,0,1)
    def look(q):
        a=np.arctan2(q[:,1]/h,q[:,0]/w); x=q/V(w,h,1); u=np.stack([x[:,0]*4.6,x[:,1]*4.6,q[:,2]*1.0],1); o=streak(np.stack([q[:,0],q[:,1],q[:,2]],1),h1,h2,seed,2,1.0); e=noise3(np.stack([np.cos(a)*9,np.sin(a)*9,q[:,2]*1.1],1),seed+3); o=o*(1-.55*sm(.60,.70,e))[:,None]
        for z,b,rr in K: da=np.abs((a-b+PI)%TAU-PI)*w*.55; t=np.hypot(da,(q[:,2]-z)*.75)/rr; o=mix(o,flatc(q,'3a231b'),.85*sm(1.,.75,t)*(.55+.45*np.sin(t*15)))
        return o
    look.own=1; T.add(m,p,look); return T
def strap(T,z,w,h,t=.0045,l=.062):
    s=boxy(w*1.012+t*2,h*1.012+t*2,40,8); T.add('iron',sweep([(0,0,z-l/2),(0,0,z+l/2)],lambda q:s,0,(0,1,0),False),'4a4350',g=.5,sc=60)
    for sx in(-1,1):
        for y in(-.28,.28): T.add('iron',at(lathe([(0,.0065),(.0070,.0050),(.0105,.0010),(.0105,-.002),(0,-.002)],10,16),(sx*(w/2*1.012+t),y*h,z),stand((sx,0,0))),'5c5462')
    for x in(-.28,.28): T.add('iron',at(lathe([(0,.0065),(.0070,.0050),(.0105,.0010),(.0105,-.002),(0,-.002)],10,16),(x*w,-(h/2*1.012+t),z),stand((0,-1,0))),'5c5462')
def beams():
    T=Shape('beam_tie'); beam(T,'wood',.246,.246,10.5,3,'6d4430','a3704a',40,.06,14)
    for z in(-4.35,4.35): strap(T,z,.240,.240)
    # carved where the third beam lies across: a sun between two moons, on both sides, and pegs that hold it
    for s in(-1,1):
        T.add('wood_dark',at(plate(star(.052,8,.52),.006,.002),(s*.1195,0,0),(0,90*s,0)),'3f281f')
        for z in(-1,1): T.add('wood_dark',at(plate(crescent(.040,34),.006,.002),(s*.1195,0,z*.20),(0,90*s,0)),'3f281f'); T.add('wood_dark',at(plate(star(.016,5,.45),.006,.002),(s*.1195,.01,z*.32),(0,90*s,0)),'3f281f')
        for z in(-.075,.075): T.add('wood_light',at(lathe([(0,.012),(.013,.011),(.0155,.006),(.0150,-.004),(0,-.004)],14,18),(z*.6,-.1190,s*.07),stand((0,-1,0))),'a8744a')
    for n in('TieBeam','TieBeam2'): place(R_,'Structure/'+n,'beam_tie',stay=True)
    T=Shape('beam_high'); beam(T,'wood',.226,.226,11.4,8,'6d4430','a3704a',40,.06,12)
    for z in(-4.9,4.9): strap(T,z,.220,.220)
    place(R_,'Structure/TieBeam3','beam_high',stay=True)
    T=Shape('beam_rafter'); beam(T,'wood',.196,.196,7.433,12,'63402e','9a6a48',28,.085,8)
    for z in(-3.10,3.20): 
        for s in(-1,1): T.add('wood_light',at(lathe([(0,.010),(.011,.009),(.013,.004),(.0125,-.004),(0,-.004)],12,14),(s*.0955,0,z),stand((s,0,0))),'a8744a')
    for i in range(1,13): place(R_,'Structure/Rafter%s'%(i if i>1 else ''),'beam_rafter',stay=True)
    T=Shape('beam_ring'); beam(T,'wood_dark',.246,.246,2.785,21,'4c3026','7f563d',36,.06,4); strap(T,-1.30,.240,.240,.004,.085); 
    for i in range(1,13): place(R_,'Structure/RingBeam%s'%(i if i>1 else ''),'beam_ring',stay=True)
    T=Shape('beam_collar'); beam(T,'wood_dark',.134,.134,1.501,31,'4c3026','7f563d',24,.09,2)
    for i in range(1,13): place(R_,'Structure/CollarBeam%s'%(i if i>1 else ''),'beam_collar',stay=True)
run('walls',portrait,clock,ladder,moons,pennants,planets,windows,beams)
