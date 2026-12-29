# The keepsakes from the world of water. Everything hangs from 0 on the line; at home the same scenes stand or hang in the room.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
GL='res://materials/bottle_glass.tres'
def keep(n,node='Model',mesh=None,rem=(),**o): m=mesh or 'keep_'+n; T=Shape(m); place('fishing/models/'+n,node,m,list(rem),**o); return T
def gnome():
    T=keep('gnome'); F=-.358; f2=lambda p:np.stack([np.abs(p[:,0]),p[:,1],p[:,2]],1)
    # boots, a round tunic with folds, arms: one hand on the hip, one around a stick
    bo=mirror(join(.010,ell((.034,F+.018,.022),(.027,.019,.043)),cap((.031,F+.030,.002),(.030,F+.058,.0),.021,.022))); bo=cut(.002,bo,lambda p:p[:,1]-(F+.0003)); bo=cut(.0016,bo,lambda p:np.maximum(np.abs(p[:,1]-(F+.0085))-.0009,.0)-.0+.0*p[:,0]+np.where(np.abs(bo_d(p))<.003,0,1)) if False else bo
    T.add('leather',skin(bo,(-.075,F-.004,-.035),(.075,F+.085,.075),.0022),lambda p:mix(mix(flatc(p,'7a4a2c'),flatc(p,'4a2c20'),sm(F+.013,F+.006,p[:,1])),flatc(p,'9a6a42'),sm(.6,.75,noise3(p*60)))*(.85+.3*noise3(p*150))[:,None])
    tun=join(.020,ell((0,-.272,.002),(.066,.046,.056)),ell((0,-.236,0),(.050,.040,.043))); tun=push(tun,lambda p:-.0042*np.sin(np.arctan2(p[:,0],p[:,2])*9+np.sin(p[:,1]*40)*.7)*sm(-.262,-.312,p[:,1])); tun=join(.006,tun,cut(.004,ell((0,-.304,.002),(.078,.026,.066)),lambda p:-(p[:,1]+.300)-0*p[:,0]) if False else ell((0,-.302,.002),(.076,.022,.064)))
    arm=join(.006,chain([(.046,-.222,.0),(.076,-.250,.012),(.064,-.274,.042)],[.020,.0175,.0155],16),chain([(-.046,-.222,.0),(-.084,-.252,-.004),(-.062,-.282,.026)],[.020,.0175,.0155],16)); tun=join(.005,tun,push(arm,lambda p:-.0012*np.sin(p[:,1]*330+p[:,0]*120)))
    def green(p):
        c=mix(flatc(p,'4d6b34'),flatc(p,'7a9148'),noise3(p*26))*(.8+.35*noise3(p*190,2))[:,None]; g=np.arctan2(p[:,0],p[:,2]); return mix(c,flatc(p,'d8b25c'),sm(.0022,.0014,np.abs(p[:,1]+.3095+.004*np.sin(g*12)))*(np.hypot(p[:,0],p[:,2])>.05))
    T.add('pine',skin(tun,(-.115,-.335,-.075),(.115,-.190,.080),.0022),green)
    T.add('leather',sweep([(math.sin(g)*(.0665+.0012*math.sin(g*3)),-.2835-.004*math.cos(g),math.cos(g)*.0575+.002) for g in np.arange(64)/64*TAU],lambda t:boxy(.0055,.013,14),0,(0,1,0),False,True),'5a3424'); 
    for a,b in(((-.011,-.009),(.011,-.009)),((.011,-.009),(.011,.009)),((.011,.009),(-.011,.009)),((-.011,.009),(-.011,-.009))): T.add('brass',cord([(a[0],a[1]-.2875,.0635),(b[0],b[1]-.2875,.0635)],.0024,4,10),'e0ac45')
    # hands
    for x,z,s in((.0655,.052,1),(-.054,.040,-1)): T.add('skin',skin(join(.003,ell((x,-.281,z),(.0125,.0120,.0125)),*[cap((x+s*(-.004)+.0*i,-.276-.0058*i,z+.007),(x-s*.012,-.276-.0058*i,z+.0105-.001*i),.0042,.0036) for i in range(4)]),(x-.028,-.305,z-.018),(x+.028,-.255,z+.026),.0013),'d99b74',sc=60)
    # a face that has seen gardens: cheeks, brow, a nose like a potato
    H=V(0,-.178,.004); fa=join(.008,ell(H,(.0455,.0470,.0420)),mirror(ell(H+V(.0245,-.0075,.0290),(.0160,.0135,.0130))),mirror(chain([H+V(.006,.0185,.0385),H+V(.020,.0215,.0350),H+V(.033,.0160,.0245)],[.0052,.0058,.0036],10)),mirror(chain([H+V(.0440,.006,-.002),H+V(.0560,.0020,-.006)],[.0095,.0070],6))); fa=join(.0032,fa,ell(H+V(0,-.0040,.0520),(.0150,.0135,.0150)),mirror(ell(H+V(.0115,-.0075,.0460),(.0072,.0068,.0075))))
    fa=cut(.002,fa,mirror(ell(H+V(.0170,.0085,.0410),(.0088,.0058,.0060)))); fa=join(.0012,fa,mirror(ell(H+V(.0165,.0085,.0325),(.0095,.0080,.0072))))
    def face(p):
        x=np.abs(p[:,0]); q=p-H; c=mix(flatc(p,'e0a47c'),flatc(p,'c98560'),noise3(p*50)*.7); red=np.exp(-((x-.026)**2+(q[:,1]+.009)**2)/.00018)*sm(.0,.02,q[:,2])+np.exp(-(q[:,0]**2+(q[:,1]+.005)**2)/.00022)*sm(.050,.058,q[:,2]); c=mix(c,flatc(p,'c9543c'),np.clip(red,0,1)*.7)
        e=sm(1.05,.9,np.hypot((x-.0168)/.0078,(q[:,1]-.0083)/.0050))*(q[:,2]>.030)*(q[:,2]<.0425); c=mix(c,flatc(p,'f4ecd8'),e); i=np.hypot(x-.0165,(q[:,1]-.0082))*(1+0*x); c=mix(c,flatc(p,'2a1a18'),e*sm(.0040,.0032,i)); return c
    T.add('skin',skin(fa,(-.070,-.240,-.05),(.070,-.120,.080),.0014),face)
    for s in(-1,1): T.add('snow',cord([H+V(s*.0055,.0165,.0440),H+V(s*.0190,.0220,.0410),H+V(s*.0350,.0165,.0290),H+V(s*.0420,.0080,.0200)],lambda t:.0062*(1-.7*abs(t-.35)-.35*t),20,10),'e9e4da',g=.4,sc=120)
    # the beard: locks that part in the middle, moustache over it
    be=join(.007,ell((0,-.232,.036),(.034,.036,.022)),*[chain([(x*.7,-.205,.038),(x,-.240,.052-abs(x)*.35),(x*.78+.004*math.sin(i*2.),-.272-.016*math.cos(x*32),.056-abs(x)*.25)],[.0125,.0120,.0020],18) for i,x in enumerate((-.037,-.024,-.011,.003,.016,.029,.040))]); be=push(be,lambda p:-.0014*np.sin(p[:,0]*420+np.sin(p[:,1]*70)*2.2)); mo=mirror(chain([(.002,-.196,.0600),(.0165,-.2015,.0600),(.034,-.2010,.0490),(.0455,-.1900,.0370)],[.0065,.0088,.0060,.0012],24)); mo=push(mo,lambda p:-.0009*np.sin((p[:,1]*1.4+p[:,0]*.25)*900))
    hair=lambda p:mix(flatc(p,'b9b2ab'),flatc(p,'f6f2ea'),sm(.30,.65,noise3(p*V(260,36,160),3))); T.add('snow',skin(be,(-.062,-.302,.0),(.062,-.180,.085),.0015),hair); T.add('snow',skin(mo,(-.056,-.216,.028),(.056,-.182,.076),.0013),hair)
    # a hat that leans, with a brim rolled up, a patch and creases
    Y=-.1445; P=[(0,Y,.0),(.001,-.118,-.003),(.004,-.086,-.008),(.012,-.054,-.008),(.024,-.030,.001),(.031,-.0195,.008)]; R=[.0535,.0470,.0335,.0200,.0100,.0040]; ha=push(chain(P,R,40),lambda p:-.0022*np.sin(p[:,1]*150+np.sin(np.arctan2(p[:,0],p[:,2])*2)*1.6)*sm(-.140,-.100,p[:,1])*sm(-.03,-.06,p[:,1])); ha=cut(.002,ha,lambda p:p[:,1]-(Y-.0005)-.10*p[:,2])
    T.add('red_cap',skin(ha,(-.075,-.200,-.075),(.075,-.012,.075),.0020),lambda p:mix(flatc(p,'8e2a26'),flatc(p,'c2473a'),sm(.25,.75,noise3(p*V(40,26,40))))*(.84+.3*noise3(p*230,4))[:,None]); T.add('red_cap',sweep([(math.sin(g)*.0535,Y+.10*(math.cos(g)*.0535)+.0018*math.sin(g*3),math.cos(g)*.0535) for g in np.arange(60)/60*TAU],lambda t:circ(.0080+.0011*math.sin(t*TAU*4),12),0,None,False,True),'a5382f'); T.add('brass',ball(.0065,seg=16,rings=10),'e0ac45',(.0325,-.0175,.010))
    o=hit(ha,(-.018,-.098,.2),(0,0,-1)); T.add('amber',plate(star(.0125,5,.5),.0040,.0012),'d9a23e',o-V(0,0,.0016),(-20,-22,8))
    # his stick, taller than he deserves
    T.add('wood',cord([(.0780,F+.001,.050),(.0790,-.300,.052),(.0755,-.240,.0535),(.0790,-.180,.052),(.0740,-.155,.050)],lambda t:.0052+.0012*math.sin(t*23)+.002*t,40,12),'7a5236',g=.5,sc=80); T.add('wood',ball(.0095,(1,.9,1),16,12),'8a6040',(.0740,-.152,.050))
def duckpaint(T,s):
    # the Drowned Duck, painted in layers on one side of the board (s = 1 front, -1 back)
    R=None if s>0 else(0,180,0); L=lambda pts,z,m,h,**o:T.add(m,plate(pts,.0012,.0004),h,(0,0,s*(.0160+z*.0011)),R,**o); sp=lambda P,n:[tuple(q[:2]) for q in loopline(P,n)]
    W=.148; y0,y1=-.322,-.092; top=lambda x:-.092+.030*math.cos(x/W*PI/2)-0
    arch=[(-W,-.300),(W,-.300)]+[(x,-.105+.040*math.cos(x/W*PI/2)) for x in np.linspace(W,-W,30)]
    L(arch,0,'sage',lambda p:mix(flatc(p,'e2b878'),flatc(p,'8fa9a0'),sm(-.17,-.09,p[:,1]))*(.85+.3*noise3(p*V(30,220,1)))[:,None])
    L(disc(.021,30),0.6,'cream','f3dfa8') if False else None
    T.add('cream',plate(disc(.0190,30),.0012,.0004),'f6e3b0',(s*.086,-.104,s*.0168),R)
    # hills, then water seen from the side
    L([(-W,-.170)]+[(x,-.150+.012*math.sin(x*42+1)+.006*math.sin(x*90)) for x in np.linspace(-W,W,40)]+[(W,-.170)],1.4,'pine','5f7a4a'); wl=lambda x:-.160+.0042*math.sin(x*105)
    L([(-W,-.300)]+[(W,-.300)]+[(x,wl(x)) for x in np.linspace(W,-W,70)],2.2,'slate',lambda p:mix(flatc(p,'22485e'),flatc(p,'4f93a0'),sm(-.285,-.165,p[:,1]))*(.86+.28*noise3(p*V(26,150,1),4))[:,None]); T.add('cream',cord([(s*x,wl(x),s*.0198) for x in np.linspace(-W+.003,W-.003,70)],.0021,0,8),'e6efe6')
    for x0,y,w in((-.120,-.190,.026),(.105,-.200,.030),(-.095,-.268,.030),(.112,-.262,.022)): T.add('slate',cord([(s*(x0+w*(u-.5)*1.6),y+.003*math.sin(u*9),s*.0192) for u in np.linspace(0,1,12)],lambda t:.0014*math.sin(t*PI)+.0002,0,8),'7fb4b4')
    # weed
    for x,h,q in((-.128,.060,1),(-.114,.045,2),(.126,.058,3),(.138,.040,4)): T.add('leaf',cord([(s*(x+.006*math.sin(u*6+q)),-.300+h*u,s*.0200) for u in np.linspace(0,1,14)],lambda t:.0032*(1-t)+.0005,0,8),'4f7a4a')
    # the duck: tail up, body, neck, head; under water, and past caring
    body=[(-.094,-.186),(-.086,-.214),(-.060,-.246),(-.016,-.262),(.026,-.254),(.047,-.232),(.049,-.212),(.070,-.206),(.081,-.190),(.074,-.172),(.054,-.166),(.034,-.174),(.027,-.194),(.012,-.208),(-.018,-.210),(-.050,-.208),(-.074,-.190)]
    L(sp([(x+.000,y) for x,y in body],110),4.4,'cream',lambda p:mix(flatc(p,'c9bfa6'),flatc(p,'faf3e0'),sm(-.262,-.205,p[:,1]+.006*noise3(p*V(70,300,1))))); L(sp([(-.046,-.216),(-.010,-.214),(.016,-.224),(.004,-.241),(-.022,-.247),(-.058,-.232),(-.066,-.219)],50),5.6,'cream','ddd2b8'); 
    for i in range(3): T.add('cream',cord([(s*(-.050+.012*i),-.224-.005*i,s*.0232),(s*(-.020+.010*i),-.229-.005*i,s*.0232),(s*(.000+.004*i),-.224-.004*i,s*.0232)],.0008,10,6),'9a8f78')
    L(sp([(.076,-.186),(.090,-.189),(.105,-.194),(.108,-.198),(.098,-.202),(.084,-.203),(.075,-.198)],40),4.0,'amber','e08a2c'); T.add('amber',cord([(s*.078,-.1955,s*.0222),(s*.092,-.1980,s*.0222),(s*.104,-.1975,s*.0216)],.0008,10,6),'8a4a1c')
    L(disc(.0052,18),5.4,'ink','1f1a22') if False else T.add('ink',plate(disc(.0050,18),.0010,.0003),'1f1a22',(s*.0640,-.1835,s*.0212),R); T.add('cream',cord([(s*.0575,-.1805,s*.0225),(s*.0640,-.1782,s*.0226),(s*.0705,-.1808,s*.0225)],.0013,8,6),'b8ab90')
    for x,y in((-.020,-.262),(.006,-.264)): T.add('amber',cord([(s*x,y,s*.0205),(s*(x-.006),y-.012,s*.0205),(s*(x-.016),y-.0185,s*.0205)],.0022,8,8),'e08a2c'); T.add('amber',plate(sp([(-.004,.004),(-.016,-.008),(-.009,-.007),(-.004,-.012),(.001,-.007),(.006,-.008),(.003,.002)],24),.0011,.0003),'e08a2c',(s*(x-.016),y-.019,s*.0199),R)
    for x,y,r in((.113,-.185,.0036),(.120,-.177,.0026),(.110,-.170,.0046)): T.add('cream',ring_z(r,.0009,20),'e6f2ee',(s*x,y,s*.0205))
def loopline(P,n):
    Q=np.array([(x,y,0) for x,y in P],float); m=len(Q); o=[]
    for i in range(n):
        t=i/n*m; j=int(t); f=t-j; a,b,c,d=(Q[(j+q)%m] for q in(-1,0,1,2)); o.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return o
def pub_sign():
    T=keep('pub_sign'); W=.180
    out=[(-W,-.350),(W,-.350),(W,-.110)]+[(x,-.110+.052*math.cos(x/W*PI/2)**.8) for x in np.linspace(W-.004,-W+.004,34)]+[(-W,-.110)]
    T.add('wood_dark',plate(out,.030,.004),'4c3026',(0,0,-.015),g=.5,sc=60)
    for s in(-1,1):
        R=None if s>0 else(0,180,0); inn=[(-.150,-.302),(.150,-.302),(.150,-.106)]+[(x,-.106+.041*math.cos(x/.150*PI/2)) for x in np.linspace(.147,-.147,30)]+[(-.150,-.106)]
        T.add('amber',loop([(q[0],q[1],s*.0155) for q in dense(inn,.012)],.0042,220,10),'c8923a',g=.5,sc=90); duckpaint(T,s)
        # the name goes on this ribbon
        T.add('cream',plate([(-.146,-.311),(.146,-.311),(.140,-.3285),(.146,-.345),(-.146,-.345),(-.140,-.3285)],.0042,.0012),'e2cf9f',(0,0,s*.0150),R,g=.35,sc=50)
        for x in(-.165,.165):
            for y in(-.335,-.125): T.add('iron',turnz(lathe([(0,.0042),(.0036,.0034),(.0052,0)],10,16)),'6a5f66',(x,y,s*.0150),R)
    for x in(-.120,.120):
        T.add('iron',cord([(x,-.092,0),(x,-.070,0)],.0055,6),'4b434c'); T.add('iron',ring_z(.0085,.0026,24),'5a515a',(x,-.0600,0)); T.add('iron',hoop(.0085,.0026,24),'5a515a',(x,-.0465,0),(0,0,90)); T.add('iron',ring_z(.0095,.0027,24),'5a515a',(x,-.0310,0)); T.add('iron',cord([(x,-.023,0),(x+.006,-.013,0),(x,-.003,0),(x-.007,-.009,0)],.0028,14),'5a515a')
    # and what it hangs from at home, forged: from the wall out, with a scroll below
    B=Shape('keep_bracket'); place('fishing/keepsakes','Bracket','keep_bracket')
    a=V(4.712,2.708,2.724); c=V(4.330,2.708,2.500); d=unit(c-a); L=float(np.linalg.norm(c-a)); P=lambda x,y:a+d*x+V(0,y,0); yaw=math.degrees(math.atan2(d[0],d[2]))
    B.add('iron',at(plate([(.026*math.cos(t)*(1+.10*math.cos(4*t)),.080*math.sin(t)) for t in np.linspace(0,TAU,40)[:-1]],.012,.004),P(-.004,.022),(0,yaw,0)),'443c45',g=.5,sc=70)
    B.add('iron',sweep([P(0,0),P(L*.5,.002),P(L-.004,0)],lambda t:boxy(.012,.017,16),16,(0,1,0)),'4b434c',g=.5,sc=70); B.add('iron',sweep([P(.004,.080),P(.075,.090),P(.170,.060),P(.250,.022),P(.300,.016),P(.318,.036),P(.302,.052),P(.288,.040)],lambda t:boxy(.009,.011*(1-.45*t),14),70,(0,1,0)),'4b434c',g=.5,sc=70)
    B.add('iron',cord([(4.330,2.708,2.335),(4.330,2.708,2.665)],lambda t:.0068+.0012*math.sin(t*PI)**2,16),'4b434c',g=.5,sc=70)
    for z in(2.330,2.670): B.add('iron',ball(.0125,(1,1,1.1),18,12),'5e545c',(4.330,2.708,z))
    B.add('iron',ball(.0145,seg=18,rings=12),'5e545c',(4.330,2.708,2.5))
    for y in(-.034,.078): B.add('iron',ball(.0070,seg=14,rings=8),'6a5f66',P(.009,y))
def weathervane():
    T=keep('weathervane'); T.add('iron',lathe([(0,-.460),(.0085,-.460),(.0100,-.452),(.0100,-.400),(.0085,-.390),(.0085,-.260),(.0100,-.250),(.0070,-.240),(.0060,-.170),(.0060,-.030),(.0085,-.026),(.0070,-.018),(0,-.016)],0,20),'4b434c',g=.5,sc=60); T.add('brass',lathe([(.009,-.468),(.021,-.462),(.0245,-.448),(.018,-.436),(.011,-.430)],20,32),'c78f34',g=.5,sc=70); T.add('brass',lathe([(.007,-.383),(.016,-.374),(.0185,-.362),(.016,-.350),(.007,-.341)],20,32),'c78f34',g=.5,sc=70); T.add('brass',lathe([(.006,-.225),(.0105,-.219),(.0065,-.213)],10,24),'d9a43f')
    G={'N':[[(-.5,-.7),(-.5,.7)],[(-.5,.7),(.5,-.7)],[(.5,-.7),(.5,.7)]],'E':[[(-.45,-.7),(-.45,.7)],[(-.45,.7),(.5,.7)],[(-.45,0),(.35,0)],[(-.45,-.7),(.5,-.7)]],'S':[[(.5,.5),(.1,.74),(-.45,.5),(-.30,.1),(.35,-.15),(.45,-.5),(-.05,-.74),(-.5,-.5)]],'W':[[(-.75,.7),(-.35,-.7)],[(-.35,-.7),(0,.25)],[(0,.25),(.35,-.7)],[(.35,-.7),(.75,.7)]]}
    for c,a in(('N',180),('E',90),('S',0),('W',-90)):
        R=rot(0,a,0); T.add('iron',at(cord([(0,-.362,.012),(0,-.360,.050),(0,-.362,.093)],lambda t:.0050-.0012*t,10),(0,0,0),R),'4b434c',g=.5,sc=70); T.add('iron',at(cord([(0,-.395,.010),(0,-.392,.030),(0,-.374,.040),(0,-.366,.030),(0,-.374,.024)],.0024,18,8),(0,0,0),R),'4b434c')
        R2=R@(rot(0,0,0) if c in'NS' else rot(0,0,0))
        for S in G[c]: T.add('brass',at(cord([(x*.0165,y*.0165-.362,.100) for x,y in S],.0034,len(S)*8 if len(S)>2 else 4,10),(0,0,0),R2),'dfa63c')
    A=keep('weathervane','Turning/Arrow','keep_vane'); ver=lambda p:mix(mix(flatc(p,'a8582f'),flatc(p,'d08a50'),sm(.3,.7,noise3(p*70,2))),flatc(p,'5fa08c'),sm(.62,.95,noise3(p*V(46,34,46),6)+.42*sm(.045,-.02,p[:,1]))*.7)
    R=(0,90,0)  # +x of the outline goes to -Z
    A.add('brass',cord([(0,-.030,.190),(0,-.030,-.215)],.0062,10),'c78f34',g=.5,sc=70); A.add('brass',at(plate([(-.030,0),(-.042,.034),(.040,0),(-.042,-.034)],.010,.003),(-.005,-.030,-.233),R),'d9a43f',g=.5,sc=70)
    for i in range(4): 
        for s in(-1,1): A.add('brass',at(plate(leafline(.062,.017),.005,.0016),(-.0025,-.030,.150+.022*i),rot(0,90,0)@rot(0,0,180-s*42)),'d9a43f',g=.5,sc=70)
    for z in(-.10,.07): A.add('brass',at(cord([(0,-.030,z),(0,-.052,z+.012),(0,-.060,z+.034),(0,-.046,z+.040),(0,-.044,z+.028)],.0030,18,8),(0,0,0)),'c78f34')
    # the cat, on its way after something: beaten copper, bulging, with hammer marks
    q=lambda x,y,r:(x,y,r); S=[ell((0,.034,.020),(.0125,.0300,.0560),(8,0,0)),ell((0,.047,-.030),(.0125,.0260,.0290)),ell((0,.078,-.066),(.0135,.0220,.0230)),ell((0,.070,-.085),(.0085,.0110,.0120))]
    S+=[chain([(0,.034,-.036),(0,.012,-.050),(0,-.012,-.040),(0,-.0225,-.052)],[.0125,.0100,.0072,.0070],16),chain([(0,.040,-.044),(0,.030,-.082),(0,.040,-.104)],[.0115,.0085,.0070],14),chain([(0,.026,.052),(0,.004,.064),(0,-.012,.046),(0,-.0225,.040)],[.0200,.0125,.0075,.0072],16),chain([(0,.036,.066),(0,.052,.096),(0,.088,.104),(0,.112,.086),(0,.108,.066),(0,.096,.070)],[.0090,.0074,.0066,.0060,.0050,.0030],34)]
    S+=[mirror(chain([(.0055,.092,-.062),(.0090,.115,-.060)],[.0110,.0030],8))]; c=join(.008,*S); c=push(c,lambda p:-.0005*np.abs(np.sin(p[:,2]*230+np.sin(p[:,1]*150))*np.sin(p[:,1]*220+1)))
    c=cut(.0012,c,mirror(lambda p:np.maximum(np.hypot(p[:,1]-.081,p[:,2]+.074)-.0040,.0088-p[:,0]))); A.add('copper',skin(c,(-.03,-.034,-.115),(.03,.122,.118),.0019),ver)
def leafline(L,W): return [(L*t,W/2*math.sin(PI*t**.8)) for t in np.linspace(0,1,12)]+[(L*t,-W/2*math.sin(PI*t**.8)) for t in np.linspace(1,0,12)[1:-1]]
def signpost():
    T=keep('signpost'); bark=lambda p:mix(mix(flatc(p,'5d4232'),flatc(p,'8a6b50'),sm(.3,.7,noise3(p*V(90,9,90),2))),flatc(p,'6f8248'),sm(.55,.72,noise3(p*24,7))*sm(-.60,-.92,p[:,1]))
    po=chain([(.010,-.952,0),(.006,-.700,.004),(-.003,-.420,-.002),(.002,-.150,.002),(0,-.012,0)],[.034,.0265,.0245,.0240,.0235],60); po=push(po,lambda p:-.0030*np.abs(np.sin(np.arctan2(p[:,2],p[:,0])*3.5+p[:,1]*5))*1-.0018*noise3(p*V(120,20,120))); po=join(.008,po,ell((.020,-.545,.010),(.012,.016,.012)),ell((-.020,-.800,.012),(.014,.012,.012))); po=cut(.003,po,lambda p:-(p[:,1]+.016)); po=cut(.003,po,lambda p:p[:,1]+.9495)
    T.add('wood_dark',skin(po,(-.055,-.965,-.055),(.060,0,.055),.0034),bark); T.add('wood',lathe([(0,-.018),(.036,-.018),(.039,-.013),(.034,-.004),(.016,.0075),(0,.010)],20,28),'8a6040',g=.5,sc=50)
    for j,(y,a,s,h1,h2) in enumerate(((-.13,14,1,'a98156','c79c6a'),(-.27,-22,-1,'8a6040','a87b50'),(-.41,48,1,'b08a5c','cfa874'))):
        rng=np.random.default_rng(j); jag=[(-.100+rng.uniform(-.010,.006)+(.014 if i%2 else 0),-.044+.088*i/7) for i in range(8)]                                    # the back end is broken off
        o=[(.196,-.047),(.274,.001),(.196,.047)]; ed=[(x,-.045+.0016*math.sin(x*60+j)) for x in np.linspace(-.085,.190,16)]; eu=[(x,.045+.0016*math.sin(x*50+j*2)) for x in np.linspace(.190,-.085,16)]; P=ed+o+eu+jag[::-1][1:-1]; P=[(x*s,q) for x,q in P]; R=rot(0,a,0)
        def wood(p,R=R,y=y,h1=h1,h2=h2,j=j): q=(p-V(0,y,0))@R; n=noise3(q*V(9,150,40)+j*7,1); c=mix(flatc(p,h1),flatc(p,h2),sm(.25,.75,n)); k=np.abs(np.hypot((q[:,0]-(-.045 if j!=1 else .06)*1),(q[:,1]+.018)*1.4)); c=c*(1-.45*np.exp(-(k/.0055)**2))[:,None]; return mix(c,flatc(p,'8a8f86'),.35*sm(.5,.8,noise3(q*V(30,30,30),5)))
        T.add('wood_light',at(plate(P,.0165,.0035),R@V(0,0,.0245)+V(0,y,0),R),wood)
        for x in(-.012,.012): T.add('iron',at(turnz(lathe([(0,.0030),(.0036,.0024),(.0050,0)],8,14)),R@V(x*1.0,(.028 if x>0 else -.030),.0408)+V(0,y,0),R),'5a515a')
        T.add('rope',cord([R@V(x,yy,z)+V(0,y,0) for x,yy,z in((-.026,.050,.012),(-.0275,.0505,.034),(-.014,.052,.0435),(.0,.0528,.0436)) ],.0035,16),'c6a36c') if False else None
    # what it brought along
    for i in range(4): g=i*1.7; T.add('weed_green',leafy(.17+.03*i,.020,.5,.1,.25,4,16,lambda v:max(.15,1-v)**.6),veins('4c6a3c','7f9a4c',.02,.18,4,i),(math.sin(g)*.024,-.485-.03*i,math.cos(g)*.024),rot(0,math.degrees(g),0)@rot(78,0,0))
def bottled_message():
    T=keep('bottled_message',rem=['Glass'])
    T.put(GL,lathe([(0,-.2790),(.018,-.2800),(.030,-.2885),(.0445,-.2900),(.0500,-.2830),(.0505,-.2700),(.0500,-.1650),(.0470,-.1400),(.0330,-.1130),(.0200,-.0960),(.0172,-.0820),(.0172,-.0560),(.0180,-.0535),(.0225,-.0510),(.0230,-.0430),(.0205,-.0395),(.0160,-.0390)],90,56,lambda q,g:q*np.stack([1+.010*np.sin(g*2+q[:,1]*20),np.ones_like(g),1+.010*np.sin(g*3+q[:,1]*30)],1)),tint=lambda p:mix(flatc(p,'a9d8b4'),flatc(p,'6fae8c'),sm(-.22,-.29,p[:,1]))/.6)
    T.add('wood_light',lathe([(0,-.075),(.0140,-.075),(.0152,-.045),(.0166,-.028),(.0150,-.0245),(0,-.0240)],20,26,lambda q,g:q*(1+.03*np.sin(g*5+q[:,1:2].ravel()*300))[:,None]*V(1,0,1)+q*V(0,1,0)),'c79c6a',g=.6,sc=160); T.add('red_cap',skin(join(.004,lambda p:np.maximum(np.hypot(p[:,0],p[:,2])-.0205,np.abs(p[:,1]+.0425)-.0045)-.0020,chain([(.021,-.044,.006),(.0215,-.062,.007)],[.0040,.0034],5),chain([(-.012,-.044,.018),(-.0125,-.072,.0185)],[.0042,.0036],6),chain([(-.015,-.044,-.016),(-.0145,-.055,-.0160)],[.004,.0032],4)),(-.03,-.085,-.03),(.03,-.03,.03),.0013),'8e2a30')
    T.add('rope',cord([(0,-.024,0),(.004,-.014,0),(0,-.002,0),(-.005,-.013,0),(0,-.025,0)],.0016,20),'c6a36c')
    # the letter, rolled up, curling at the ends, with a ribbon
    R=rot(6,0,8); o=V(.002,-.204,0); n=70
    def roll(u,v): a=u*2.2*TAU; r=.0110+.0085*u+.0040*abs(v*2-1)**3*u; return (math.sin(a)*r,(v-.5)*.132+.004*math.sin(a+v*2)*u,math.cos(a)*r)
    T.add('paper',at(sheet(n,18,roll,(0,0,1),True),o,R),lambda p:mix(flatc(p,'d9bd8a'),flatc(p,'f2e2b8'),sm(.25,.7,noise3(p*46)))*(1-.35*sm(.052,.066,np.abs((p-o)@R[:,1])))[:,None])
    for i in range(7): g0=-.9; T.add('ink',at(cord([(math.sin(g0+u*(1.6 if i%3 else 1.1))*.0212,.040-.0125*i+.0008*math.sin(u*40+i),math.cos(g0+u*(1.6 if i%3 else 1.1))*.0212) for u in np.linspace(0,1,40)],.00055,0,6),o,R),'3a2c34') if abs(i-3)>.5 else None
    T.add('red_cap',at(hoop(.0212,.0024,36,1.6),o,R),'9a2f34'); T.add('red_cap',at(cord([(.001,0,.022),(.009,-.012,.026),(.006,-.026,.024)],.0018,10),o,R),'9a2f34'); T.add('red_cap',at(cord([(-.001,0,.022),(-.008,-.014,.026),(-.011,-.024,.022)],.0018,10),o,R),'9a2f34')
    # sand, and a shell that came along
    T.add('sand',lathe([(0,-.2715),(.0300,-.2725),(.0470,-.2755),(.0475,-.2800),(.0300,-.2795),(0,-.2765)],0,40,lambda q,g:q+np.stack([0*g,.0022*np.sin(g*2+1)*(q[:,1]>-.277),0*g],1)),'d8bd8a',g=.5,sc=300); T.add('cream',at(plate([(0,-.008)]+[(math.cos(t)*.012*(1+.06*math.cos(t*14)),math.sin(t)*.012*(1+.06*math.cos(t*14))) for t in np.linspace(-.6,PI+.6,40)],.0035,.0012),(-.024,-.2700,.020),(-70,20,10)),'e8b8a0')
def small_cloud():
    # only a box: fishing/small_cloud.gdshader draws what is in it
    T=Shape('keep_cloud'); place('fishing/models/small_cloud','Puffs/Model','keep_cloud'); T.put('res://fishing/small_cloud.tres',block((.46,.27,.34),.02),(0,-.105,0))
run('keeps',gnome,pub_sign,weathervane,signpost,bottled_message,small_cloud)
