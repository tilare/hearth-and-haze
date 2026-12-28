# The Squeakeasy, the club of the mice: the dark passage (placed twice, in the house and at the club, so that nobody
# notices being moved from one to the other), the hall and everything in it. Whoever dances there is in make_clubmice.py.
# Hall: middle of the floor at the origin, x +-1.30, z +-1.10, ceiling .76; the DJ is at -Z. One tenth of a room for people.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); exec(open(os.path.join(HERE,'make_house.py'),encoding='utf8').read().split('STONES=')[0].replace('__file__','os.path.join(HERE,"x")'))
rng=np.random.default_rng(74); C='res://props/club/%s.tres'
DARK=C%'club_passage'; CURTAIN=C%'club_curtain'; LIT=C%'club_glow'; FLOOR=C%'club_floor'; TILES=C%'club_tiles'; CONE=C%'club_cone'; BEAM=C%'club_beam'
BRICK=('6d5f6e','5d5262','7a6a74','534a5c','675a63')
X,Z,H=1.30,1.10,.76; DOOR=.62            # half the hall, its height, where along z the way out is
class At:
    def __init__(s,T,o,yaw=0,pitch=0,roll=0): s.T=T; s.o=V(*o); s.R=rot(pitch,yaw,roll)
    def put(s,m,p,pos=(0,0,0),r=None,k=1.0,tint=None):
        R=np.eye(3) if r is None else (rot(*r) if not isinstance(r,np.ndarray) else r); return s.T.put(m,p,s.R@V(*pos)+s.o,s.R@R,k,tint)
def drape(a,b,y0,y1,out,fold=.0045,wide=.016,seed=0):
    # heavy cloth from a to b (x,z), hanging in folds
    a,b=V(a[0],0,a[1]),V(b[0],0,b[1]); L=np.linalg.norm(b-a); n=max(int(L/wide*9),8); o=V(out[0],0,out[1])
    def f(u,v): q=u*L/wide*TAU; return a+(b-a)*u+V(0,y0+(y1-y0)*v,0)+o*(math.sin(q+seed)*fold*(1-.45*v)+math.sin(q*.37+seed*2)*fold*.5)
    return sheet(n,8,f,(out[0],0,out[1]),True)

def passage():
    # its own middle at the origin; x +-.05, z +-.20, .20 high; mouths on the +X side at z +-.155, .085 wide and .175 high
    T=Hero('club_passage'); T.reach=.05; vel=lambda s,h='5a2c5e':(lambda p:np.outer(.72+.5*noise3(p*V(60,16,60),s),col(h)))
    T.put(DARK,drape((-.050,.205),(-.050,-.205),0,.202,(1,0)),tint=vel(1))
    for a,b,y0 in((.205,.1975,0),(.1125,-.1125,0),(-.1975,-.205,0),(.1975,.1125,.175),(-.1125,-.1975,.175)): T.put(DARK,drape((.050,a),(.050,b),y0,.202,(-1,0),seed=a*70),tint=vel(2))
    for s in(-1,1): T.put(DARK,drape((-.052,s*.200),(.052,s*.200),0,.202,(0,-s),seed=s),tint=vel(3))
    T.put(DARK,sheet(6,20,lambda u,v:V(-.054+.108*u,.200-.006*math.sin(v*14)**2,-.207+.414*v),(0,-1,0),True),tint=vel(4,'3a2040')); T.put(DARK,sheet(8,30,lambda u,v:V(-.054+.130*u,.0010*math.sin(v*50)*math.sin(u*7),-.207+.414*v),(0,1,0),True),tint=vel(5,'6e2238'))
    for s in(-1,1):
        for e in(-1,1): z=s*.155+e*.0445; T.put(DARK,stone((.030,.180,.010),int(z*900)+300,6,.8,.4),(.061,.088,z),tint=vel(6,'4a2030'))
        T.put(DARK,stone((.030,.014,.099),int(s*7)+40,6,.8,.4),(.061,.181,s*.155),tint=vel(7,'4a2030'))
    # little lights along the foot, to find the way by
    B=Hero('club_passage_lights',seen=False)
    for i in range(13): B.put(LIT,ball(.0017,(1,1,1),10,6),(-.0425,.006,.18-i*.03),tint=flat('ff9ad0' if i<5 else '9a7cff' if i<9 else '6fe0ff',.5))
    # strips of velvet across both mouths. They give way to whoever comes through: the shader needs their middle, z +-.155
    K=Hero('club_curtain')
    for s in(-1,1):
        for i in range(9): z=s*.155-.0400+i*.0100; K.put(CURTAIN,sheet(6,14,lambda u,v,z=z,i=i:V(.0605+(.0028 if i%2 else -.0022)+.0016*math.cos((u-.5)*3),.002+.174*v,z+(u-.5)*.0135),(1,0,0),True),tint=lambda p,i=i:np.outer((.75+.4*noise3(p*V(90,20,90),i))*(.8+.2*(i%2)),col('8a2f56')))
def rope_():
    # the rope before the door of the landing: origin at the post it stays tied to, along +Z to the other one
    T=Hero('club_rope'); L=.104; T.put(P,rope([(0,.0545-.020*math.sin(t*math.pi),t*L) for t in np.linspace(0,1,24)],lambda t:.0042),tint=lambda p:np.outer(.7+.5*(np.sin(p[:,2]*900+p[:,1]*600+np.arctan2(p[:,0],p[:,1]-.045)*2)>0),col('9c2743')))
    for z in(.003,L-.003): T.put('brass',lathe([(0,-.005),(.0052,-.004),(.0056,.004),(0,.005)],0,18),(0,.0535,z),(90,0,0))

def hall():
    T=Hero('club_hall',group='hall'); T.reach=.10
    # foundation stones all around, behind them more stones
    k=0
    def wall(a,b,out,skip=None):
        nonlocal k
        a,b=V(a[0],0,a[1]),V(b[0],0,b[1]); L=np.linalg.norm(b-a); u=(b-a)/L; R=np.stack([u,V(0,1,0),np.cross(u,V(0,1,0))],1)
        if R[:,2]@V(out[0],0,out[1])<0: R=np.stack([-u,V(0,1,0),np.cross(-u,V(0,1,0))],1)
        y=-.01
        for r,h in enumerate((.165,.140,.155,.135,.150,.06)):
            x=-(r%2)*.09
            while x<L:
                w=rng.uniform(.17,.27); m=min(x+w,L+.03); x0=max(x,-.03); x+=w
                if m-x0<.05: continue
                spans=[(x0,m)]
                if skip and y<.186: s0,s1=skip; spans=[(p,q) for p,q in((x0,min(m,s0)),(max(x0,s1),m)) if q-p>.012]
                for p,q in spans:
                    # thin where the passage lies right behind (z .565 to .985), or they stand in it
                    k+=1; z0,z1=sorted(((a+u*p)[2],(a+u*q)[2])); thin=skip and y<.21 and z1>.56 and z0<.99; deep,back=(.020,.003) if thin else (.09,.045-.006*rng.random())
                    T.put(P,stone((q-p-.004,h-.005,deep),k+900,6,.42,.35 if thin else .75),a+u*(p+q)/2+V(0,y+h/2,0)-R[:,2]*back,R,tint=grain(BRICK[k%5],26,.42,k))
            y+=h
    wall((-X,-Z),(X,-Z),(0,1)); wall((X,-Z),(X,Z),(-1,0)); wall((X,Z),(-X,Z),(0,-1)); wall((-X,Z),(-X,-Z),(1,0),(Z-DOOR-.054,Z-DOOR+.054))
    T.put(P,stone((.020,.092,.112),70,6,.42,.35),(-X-.003,.250,DOOR),tint=grain(BRICK[2],26,.42,70)) # above the door, thin as its neighbors
    T.put(P,stone((.046,.036,.16),71,7,.5,.5),(-X+.007,.196,DOOR),tint=long('5a3520',2)); [T.put(P,stone((.040,.186,.020),72+s,7,.5,.5),(-X+.004,.090,DOOR+s*.054),tint=long('5a3520',1)) for s in(-1,1)]; T.put(P,sheet(4,6,lambda u,v:V(-X-.012+.032*u,.0014,DOOR-.045+.09*v),(0,1,0),True),tint=flat('6e2238'))
    # floor: old boards, waxed by many small feet
    for i in range(12):
        z=-Z+.0925+i*.1835; x=-X-.002
        while x<X: w=min(rng.uniform(.7,1.2),X+.02-x); T.put(P,stone((w-.003,.024,.181),i*7+int(x*10)+400,8,.30,.18),(x+w/2,-.0125,z),tint=long(('4a3040','533546','3f2937')[(i+int(x*3))%3],0,.42,i)); x+=w
    # overhead: the undersides of the floorboards of the tower, joists, and nails that came through
    for i in range(9): T.put(P,stone((2*X+.1,.03,.262),i+500,9,.25,.25),(0,H+.013,-Z+.09+i*.2645),tint=long(('5b3d2c','4f3426','654636')[i%3],0,.45,i))
    for i,x in enumerate((-.92,-.31,.31,.92)): beam(T,(x,H-.035,-Z-.03),(x,H-.035,Z+.03),.075,.075,'4a2f22',seed=540+i,bow=.004,n=12)
    for i in range(34): x,z=rng.uniform(-1.2,1.2),rng.uniform(-1.0,1.0); h=rng.uniform(.018,.05); T.put('iron',rope([(x,H+.004,z),(x+rng.uniform(-.006,.006),H-h,z+rng.uniform(-.006,.006))],lambda t:.0034*(1-t*.75)),tint=1.4) if min(abs(x-q) for q in(-.92,-.31,.31,.92))>.05 else None
    # a pipe along one corner, and cables along everything
    T.put('copper',rope([(X-.05,-.02,Z-.05),(X-.05,.62,Z-.05),(X-.09,.68,Z-.05),(-X+.09,.68,Z-.05),(-X+.05,.72,Z-.05),(-X+.05,.80,Z-.05)],.020,60)); [T.put('brass',hoop(.021,.006,28,1.6,10),(x,.68,Z-.05),(0,0,90)) for x in(-.8,.0,.8)]
    for j,(y,c) in enumerate(((.640,'17131c'),(.652,'3a1822'),(.630,'17131c'))):
        for s in(-1,1): T.put(P,rope([(s*(.30+.02*j),.20,-Z+.012),(s*.62,y-.05*math.sin(j+1),-Z+.012),(s*(X-.02),y,-Z+.02),(s*(X-.012),y-.03,-.5),(s*(X-.012),y,0),(s*(X-.012),y-.035,.5),(s*(X-.02),y,Z-.02)],.0045,80),tint=flat(c))
    # around the dance floor: rulers, because somebody insisted it be exact
    for (x,z,L,t) in((0,-.565,1.38,0),(0,.465,1.38,0),(-.690,-.05,1.03,90),(.690,-.05,1.03,90)):
        q=At(T,(x,.0012,z),t); q.put(P,block((L,.012,.050),1.2),(0,0,0),tint=long('c99b4c',0,.3)); 
        for i in range(int(L/.0125)): q.put(P,block((.0011,.0006,.020 if i%8==0 else .0125 if i%4==0 else .008),.6),(-L/2+.006+i*.0125,.0062,-.024+(.020 if i%8==0 else .0125 if i%4==0 else .008)/2),tint=flat('2a1a14'))
    # the stage: three books, spines to the crowd
    for i,(h,c,w,d) in enumerate(((.034,'5e2234',1.12,.42),(.026,'24505a',1.06,.40),(.025,'6b4a1e',1.02,.385))):
        y=(0,.034,.060)[i]; zc=-Z+.05+d/2-.03; T.put(P,stone((w-.012,h-.012,d-.012),80+i,8,.2,.05),(0,y+h/2,zc-.004),tint=lambda p:np.outer(.8+.3*(np.sin(p[:,1]*2600)>0)*(np.abs(p[:,2])<.5),col('e8d9b4')))
        for s in(-1,1): T.put(P,block((w,.0060,d),1),(0,y+h/2+s*(h/2-.003),zc),tint=grain(c,40,.35,i))
        T.put(P,rope([(-w/2,y+h/2,zc+d/2-.004),(w/2,y+h/2,zc+d/2-.004)],h/2),tint=grain(c,40,.35,i)); [T.put('brass',rope([(x+dx,y+.004,zc+d/2+h/2-.0085+.004*0),(x+dx,y+h/2,zc+d/2+h/2-.0030),(x+dx,y+h-.004,zc+d/2+h/2-.0085)],.0018,10)) for x in(-w*.32,w*.32) for dx in(0,.010)]
    # a ruler leads up to it
    q=At(T,(.640,.0420,-.895),0,0,-19.5); q.put(P,block((.268,.007,.105),1.2),(0,0,0),tint=long('c99b4c',0,.3)); [q.put(P,block((.004,.004,.098),1),(-.115+i*.026,.0045,0),tint=flat('6b4425')) for i in range(10)]
    # doors nobody has ever seen open
    for i,z in enumerate((-.330,-.150)):
        q=At(T,(-X+.006,0,z),90); q.put(P,block((.100,.190,.016),1.6),(0,.095,0),tint=long(('7a3a4c','3a5f6a')[i],1,.35,i)); [q.put(P,stone((.011,.205,.022),90+s+i*4,6,.5,.3),(s*.056,.100,.002),tint=long('4a2f22',1)) for s in(-1,1)]; q.put(P,stone((.130,.013,.024),94+i,6,.5,.3),(0,.202,.002),tint=long('4a2f22',0)); q.put('brass',ball(.0058),(.036,.090,.013)); q.put('brass',plate(disc(.017,24),.0020,.0005),(0,.150,.008))
        for s in(-1,1): q.put(P,plate(disc(.0062,16),.0010,.0003),(s*.0075,.1585,.0098),tint=flat('2a1a24'))
        q.put(P,plate(disc(.0088,18),.0010,.0003),(0,.1475,.0098),tint=flat('2a1a24'))

def booth():
    T=Hero('club_booth',group='booth'); Y=.085
    # a matchbox to stand behind, striking surface to the crowd's left
    T.put(P,stone((.440,.088,.110),101,10,.16,.08),(0,Y+.044,-.770),tint=lambda p:mix(np.tile(col('d9a23c'),(len(p),1)),col('5a2a22'),(np.abs(p[:,0])>.205)*.95)*(.86+.28*noise3(p*50,2))[:,None])
    q=At(T,(0,Y+.044,-.7142)); q.put(P,plate([(-.190,-.034),(.190,-.034),(.190,.034),(-.190,.034)],.0012,.0004),tint=flat('b6402e')); q.put(P,plate([(-.184,-.029),(.184,-.029),(.184,.029),(-.184,.029)],.0014,.0004),tint=flat('f0dcae'))
    for s in(-1,1): q.put(P,plate([(a*.021,b*.021) for a,b in crescent(1)],.0018,.0004),(s*.150,0,.0004),(0,0,0 if s<0 else 180),tint=flat('b6402e')); [q.put(P,plate([(a,b) for a,b in star(.006,5,.45)],.0018,.0004),(s*(.114-.014*(i%2)),.015*(i-1),.0004),tint=flat('24505a')) for i in range(3)]
    # what lies on it: the mixer, made of a harmonica, knobs from pins, faders from matches
    T.put('iron',block((.105,.014,.070),1.4),(0,Y+.0955,-.775),tint=2.2); 
    for i in range(5):
        for j in range(2): T.put('brass',ball(.0036,(1,.8,1),12,8),(-.040+i*.020,Y+.1045,-.793+j*.014)); 
    for i in range(3): T.put(P,block((.0022,.0010,.022),1),(-.026+i*.026,Y+.1030,-.757),tint=flat('0c0a10')); T.put('red_cap',block((.0080,.0040,.0050),1.4),(-.026+i*.026,Y+.1050,-.757+(-.006,.004,-.002)[i]))
    for s in(-1,1):
        T.put(P,block((.108,.012,.098),1.6),(s*.140,Y+.0940,-.772),tint=grain('2b2530',60,.3)); T.put('brass',lathe([(0,0),(.0060,0),(.0050,.004),(.0040,.012),(0,.013)],0,18),(s*.140+.043,Y+.100,-.808)); T.put('brass',rope([(s*.140+.043,Y+.1105,-.808),(s*.140+.040,Y+.1115,-.782),(s*.140+.026,Y+.1090,-.762)],.0014,14)); T.put('ink',block((.0060,.0040,.0100),1.3),(s*.140+.025,Y+.1080,-.7595),(0,38,0))
        T.put('brass',ball(.0040,(1,.6,1),12,8),(s*.140-.045,Y+.101,-.735))
    # a glass of something for the DJ and a needle case of spare needles
    T.put('iron',shell([(.0095,0),(.0108,.002),(.0092,.018),(.0086,.0200),(.0080,.019),(.0088,.002)],0,24),(-.206,Y+.088,-.745),tint=2.4)
    K=Hero('club_deck'); K.put(P,lathe([(0,.0040),(.026,.0040),(.029,.0052),(.0385,.0062),(.0415,.0045),(.0410,.0010),(.036,0),(0,0)],0,56),tint=lambda p:np.outer(.7+.7*(np.sin(np.hypot(p[:,0],p[:,2])*2600)>.2)*(np.hypot(p[:,0],p[:,2])>.030),col('1d1822')))
    K.put('red_cap',lathe([(0,.0050),(.0130,.0050),(.0135,.0040)],0,36)); [K.put('ink',lathe([(0,.0056),(.0026,.0054),(.0030,.0045)],0,14),(math.sin(i*TAU/4+.785)*.0062,0,math.cos(i*TAU/4+.785)*.0062)) for i in range(4)]; K.put('star_white',block((.0020,.0010,.010),1),(0,.0060,.0215))
    # the wall behind: sequins, two dozen to a row. Their places are also in club_tiles.gdshader
    W=Hero('club_tiles',seen=False); 
    for i in range(26):
        for j in range(10): W.put(TILES,block((.0455,.0455,.010),2.0),((i-12.5)*.050,(j-4.5)*.050,0),tint=1)
    F=Hero('club_tiles_frame'); a,b=.672,.272
    for s in(-1,1): F.put(P,stone((2*a+.05,.030,.034),120+s,10,.4,.3),(0,s*b,.002),tint=long('3a2430',0)); F.put(P,stone((.030,2*b+.03,.034),124+s,10,.4,.3),(s*a,0,.002),tint=long('3a2430',1))
    F.put(P,block((2*a,2*b,.010),1),(0,0,-.012),tint=flat('0c0a12')); [F.put('brass',ball(.0055,(1,1,.6),12,8),(s*(a),(k)*.13,.020)) for s in(-1,1) for k in(-2,-1,0,1,2)]
    # speakers: a sardine-in-tomato tin below, a thimble above, on a cotton reel
    S=Hero('club_speaker'); tin=[(0,-.125),(.090,-.125),(.0935,-.121),(.0900,-.116)]; 
    for i in range(9): tin+=[(.0885 if i%2 else .0915,-.105+i*.024)]
    S.put('iron',lathe(tin+[(.0905,.100),(.0950,.105),(.0940,.110),(.0850,.109),(.0800,.100),(0,.085)],0,64),(0,.098,-.02),(90,0,0),tint=2.3); S.put(P,shell([(.0921,-.070),(.0926,-.070),(.0926,.068),(.0921,.068)],0,64),(0,.098,-.02),(90,0,0),tint=lambda p:mix(np.tile(col('b6402e'),(len(p),1)),col('f0dcae'),(np.abs(p[:,1])<.030)*(np.sin(np.arctan2(p[:,0],p[:,2])*7)>-.4)*1.)); 
    for s in(-1,1): S.put(P,stone((.030,.030,.17),130+s,6,.6,.4),(s*.060,.012,-.02),tint=long('5a3520',2))
    S.put(P,lathe([(0,0),(.055,0),(.056,.008),(.030,.018),(.030,.044),(.056,.054),(.055,.062),(0,.062)],0,40),(0,.194,-.03),tint=grain('caa06a',60,.3)); S.put(P,lathe([(.030,.017),(.041,.019),(.043,.031),(.041,.043),(.030,.045)],0,36,lambda q,g:q*np.stack([1+.010*np.sin(q[:,1]*2400),1+0*g,1+.010*np.sin(q[:,1]*2400)],1)),(0,.194,-.03),tint=flat('24505a'))
    S.put('brass',shell([(.030,-.050),(.033,-.049),(.042,-.010),(.052,.030),(.060,.052),(.063,.055),(.061,.058),(.055,.054),(.047,.030),(.037,-.008),(.029,-.044)],0,56,lambda q,g:q*np.stack([1-.012*(np.sin(g*30)*np.sin(q[:,1]*300)>.4)]*3,1)),(0,.318,-.02),(90,0,0)); S.put('brass',lathe([(0,-.050),(.032,-.050),(.030,-.046),(0,-.046)],0,40),(0,.318,-.02),(90,0,0)); S.put('iron',rope([(-.052,.256,-.03),(-.066,.290,-.025),(-.066,.318,-.02)],.004,14),tint=1.6); S.put('iron',rope([(.052,.256,-.03),(.066,.290,-.025),(.066,.318,-.02)],.004,14),tint=1.6)
    G=Hero('club_cone',seen=False); G.put(CONE,lathe([(.0830,.000),(.0770,.0065),(.0700,.0020),(.0560,-.014),(.0300,-.026),(.0290,-.023),(.018,-.013),(0,-.0095)],0,56),(0,.098,.078),(90,0,0),tint=lambda p:np.outer(.8+.4*noise3(p*160,3),col('2b2430'))); G.put(CONE,lathe([(.0480,.000),(.0440,.0040),(.0390,.0),(.0180,-.014),(.0100,-.007),(0,-.005)],0,48),(0,.318,.005),(90,0,0),tint=lambda p:np.outer(.8+.4*noise3(p*160,3),col('6e2238')))

def screen():
    # the small screen beside the DJ: what was the lid of a tin of mints, on a cotton reel. Its picture (.156 x .068) is a node of its own
    # origin on the stage, front +Z, leaning back by 14 degrees about (0,.1150,0)
    T=Hero('club_screen',group='booth'); q=At(T,(0,.1150,0),0,-14); w,h=.0850,.0410
    q.put(P,block((2*w,2*h,.0080),2.4),(0,0,0),tint=grain('24505a',60,.34,3)); q.put(P,block((.1600,.0720,.0020),.8),(0,0,.0050),tint=flat('0c0a12'))
    for s in(-1,1): q.put('brass',rope([(s*w,-h+.004,.0045),(s*w,h-.004,.0045)],.0024,12)); q.put('brass',rope([(-w+.004,s*h,.0045),(w-.004,s*h,.0045)],.0024,24)); [q.put('brass',ball(.0040,(1,1,.8),16,10),(s*w,k*h,.0045)) for k in(-1,1)]
    q.put(P,plate([(a*.024,b*.024) for a,b in crescent(1)],.0016,.0004),(.010,0,-.0046),(0,180,0),tint=flat('f0dcae')); [q.put(P,plate(star(.0065-.0012*i,5,.45),.0016,.0004),(-.030-.014*i,.008-.012*(i%2),-.0046),(0,180,0),tint=flat('f0dcae')) for i in range(3)]
    T.put(P,lathe([(0,0),(.030,0),(.0310,.004),(.0290,.009),(.0150,.014),(.0140,.046),(.0290,.051),(.0310,.056),(.0300,.060),(0,.060)],0,44),(0,0,0),tint=grain('caa06a',60,.3)); T.put(P,lathe([(.014,.0130),(.0215,.0150),(.0235,.030),(.0215,.0455),(.014,.0470)],0,40,lambda q,g:q*np.stack([1+.010*np.sin(q[:,1]*2400),1+0*g,1+.010*np.sin(q[:,1]*2400)],1)),(0,0,0),tint=flat('8e2f44'))
    T.put('brass',rope([(0,.058,0),(0,.072,-.004),(0,.090,-.0075)],lambda t:.0060-.0020*t,20))

def bar():
    T=Hero('club_bar',group='bar'); x0=.985
    # the counter: dominoes on a palisade of matches
    for i in range(6):
        z=-.375+i*.152; T.put(P,stone((.106,.0135,.150),140+i,9,.5,.08),(x0,.0935,z),tint=lambda p:np.outer(.9+.2*noise3(p*40),col('ece0c4')))
        T.put(P,block((.092,.0011,.0020),1),(x0,.1003,z),tint=flat('241a22')); a,b=((1,4),(2,5),(6,3),(4,4),(5,1),(3,6))[i]
        for n,s in((a,-1),(b,1)):
            for u,w in {1:[(0,0)],2:[(-1,-1),(1,1)],3:[(-1,-1),(0,0),(1,1)],4:[(-1,-1),(1,1),(-1,1),(1,-1)],5:[(-1,-1),(1,1),(-1,1),(1,-1),(0,0)],6:[(-1,-1),(1,1),(-1,1),(1,-1),(-1,0),(1,0)]}[n]: T.put(P,lathe([(0,.0005),(.0052,.0007),(.0060,0)],0,16),(x0+u*.025,.1000,z+s*.037+w*.020),tint=flat('241a22'))
    for i in range(48): z=-.440+i*.0190; T.put(P,stone((.0085,.0850,.0088),i+160,4,.4,.25),(x0-.034+.0015*math.sin(i*2.1),.0425+.0015*math.sin(i),z),tint=long('c79a62',1,.35,i)); T.put('red_cap' if i%3 else 'lilac',ball(.0072,(1,1.15,1),12,8),(x0-.034+.0015*math.sin(i*2.1),.0840,z))
    T.put('brass',rope([(x0-.062,.018,-.44),(x0-.062,.018,.46)],.0038)); [T.put('brass',rope([(x0-.062,.018,z),(x0-.036,.022,z)],.0028)) for z in(-.40,-.12,.16,.44)]
    # behind it: shelves of what passes for bottles
    for y in(.125,.235,.345): T.put(P,stone((.085,.010,.900),180+int(y*100),12,.4,.2),(X-.046,y,.005),tint=long('5a3520',2))
    for z in(-.435,.445): T.put(P,stone((.090,.420,.013),190+int(z*10),9,.4,.2),(X-.046,.210,z),tint=long('4a2f22',1))
    hues=('b8413a','3f8f96','d9a23c','6fae5c','8f6fd0','d06a9c','e8dcc0'); g=0
    for y in(.130,.240):
        z=-.405
        while z<.415:
            w=rng.uniform(.013,.022); h=rng.uniform(.045,.080); c=hues[int(rng.integers(7))]; g+=1; kind=int(rng.integers(4)); zz=z+w
            prof={0:[(0,0),(w,0),(w,h*.55),(w*.35,h*.72),(w*.32,h*.95),(w*.42,h*.96),(w*.42,h),(0,h)],1:[(0,0),(w*.7,.001),(w,h*.30),(w*.75,h*.58),(w*.28,h*.70),(w*.30,h*.94),(0,h*.95)],2:[(0,0),(w*.9,0),(w,h*.08),(w*.85,h*.45),(w*.95,h*.62),(w*.3,h*.72),(w*.3,h*.93),(0,h*.94)],3:[(0,0),(w*.8,0),(w,h*.12),(w,h*.62),(w*.5,h*.72),(w*.36,h*.90),(0,h*.91)]}[kind]
            T.put(P,lathe(prof,0,28),(X-.046+rng.uniform(-.012,.008),y,zz),tint=lambda p,c=c,h=h:np.outer(.55+.75*sm(0,h*.6,p[:,1])*(p[:,1]<h*.62)+.35*(p[:,1]>=h*.62),col(c))); T.put('wood_light',lathe([(0,0),(w*.27,0),(w*.33,h*.10),(0,h*.11)],0,16),(X-.046,y+h*.94,zz)) if kind!=0 else None; z+=2*w+rng.uniform(.004,.016)
    for i,(z,c) in enumerate(((-.36,'d9a23c'),(-.24,'b6402e'),(-.10,'24505a'),(.06,'6a3a72'),(.21,'4d6b45'),(.35,'b8763a'))): T.put(P,stone((.060,.040+.012*(i%2),.095),200+i,7,.4,.2),(X-.046,.350+.020+.006*(i%2),z),tint=grain(c,60,.35,i))
    # the barrel: an acorn that takes its job seriously, on two matches
    q=At(T,(x0+.030,.1003,.075)); q.put(P,lathe([(0,-.050),(.012,-.049),(.030,-.036),(.040,-.012),(.042,.012),(.038,.030),(0,.030)],0,48),(0,.049,0),(0,0,-90),tint=lambda p:np.outer(.75+.45*noise3(p*V(70,14,70),4),col('b07a3c'))); q.put(P,lathe([(0,.058),(.006,.057),(.008,.047),(.030,.043),(.046,.030),(.0475,.018),(.044,.014),(0,.016)],0,48,lambda q,g:q*np.stack([1+.035*np.sin(g*14+q[:,1]*300)*np.sin(q[:,1]*420),1+0*g,1+.035*np.sin(g*14+q[:,1]*300)*np.sin(q[:,1]*420)],1)),(0,.049,0),(0,0,-90),tint=grain('6b4425',90,.45,2))
    for s in(-1,1): q.put(P,rope([(s*.022,.004,-.034),(s*.022,.006,.034)],.0052),tint=long('c79a62',2))
    # three stools: bottle caps on cotton reels
    for i,z in enumerate((-.300,-.095,.300)):
        q=At(T,(x0-.135,0,z),i*31); q.put(P,lathe([(0,0),(.026,0),(.0265,.005),(.013,.011),(.012,.036),(.0265,.043),(.026,.048),(0,.048)],0,36),tint=grain('caa06a',60,.3)); q.put('red_cap' if i%2 else 'orb_sea',lathe([(0,.0095),(.026,.0090),(.0300,.0065),(.0325,.0),(.0300,.001),(0,.003)],0,84,lambda q,g:q*np.stack([1+.045*np.sin(g*21)*sm(.026,.032,np.hypot(q[:,0],q[:,2])),1+0*g,1+.045*np.sin(g*21)*sm(.026,.032,np.hypot(q[:,0],q[:,2]))],1)),(0,.048,0)); q.put(P,ball(.026,(1,.26,1),30,10),(0,.0580,0),tint=grain('6a2340',50,.3))
    # an upturned cork for the pipe, a cap with what has been rolled already, a bead of pipeweed
    T.put(P,lathe([(0,0),(.021,0),(.023,.004),(.0225,.012),(.0200,.0145),(0,.0125)],0,36),(x0-.004,.1000,.330),tint=grain('b98a58',120,.5,3)); T.put('orb_sea',lathe([(0,.0018),(.0245,.0020),(.0270,.0085),(.0295,.0080),(.0265,.0),(0,0)],0,84,lambda q,g:q*np.stack([1+.040*np.sin(g*21)*sm(.024,.029,np.hypot(q[:,0],q[:,2])),1+0*g,1+.040*np.sin(g*21)*sm(.024,.029,np.hypot(q[:,0],q[:,2]))],1)),(x0-.006,.1000,-.180))
    for i,(x,z,a) in enumerate(((-.010,.002,64),(-.004,-.004,78),(.004,.001,71),(.0095,.004,88))): q=At(T,(x0-.006+x,.1036+.0012*(i%2),-.180+z),a); q.put(P,lathe([(0,-.0085),(.00062,-.0085),(.00085,0),(.00115,.0080),(.0007,.0092),(0,.0096)],0,14),(0,0,0),(90,0,0),tint=lambda p:mix(np.tile(col('efe6d2'),(len(p),1)),col('b8a06a'),(p[:,1]<-.0055)*.8))
    J=At(T,(x0-.004,.1000,.395)); J.put(P,lathe([(0,.001),(.0125,.002),(.0150,.008),(.0135,.0165),(0,.0185)],22,30),tint=lambda p:np.outer(.7+.7*noise3(p*600,3),col('5f8a4a'))); J.put('wood_light',lathe([(0,.0230),(.0085,.0230),(.0098,.0200),(.0092,.0265),(0,.0285)],0,24)); 
    N=Hero('club_bar_glass'); N.put('bottle_glass',shell([(.0150,0),(.0175,.004),(.0180,.012),(.0140,.0195),(.0105,.0225),(.0098,.0222),(.0130,.0185),(.0168,.012),(.0165,.005),(.0145,.0014)],0,36),(x0-.004,.1000,.395))

def lounge():
    T=Hero('club_lounge',group='lounge'); 
    # sardine tins with the lids rolled up for a back; they look at the DJ
    for j,(x,c) in enumerate(((-.470,'8a2f56'),(.180,'2f6f78'))):
        q=At(T,(x,0,.965),180); L,W=.340,.118; ring=lambda k,y:[(math.copysign(1,math.cos(t))*(L/2-.030)*k+math.cos(t)*.030*k*1.0,y,math.copysign(1,math.sin(t))*(W/2-.030)*k+math.sin(t)*.030*k) for t in(np.arange(72)/72*TAU+.02)]
        for (a,ya),(b,yb) in(((.97,.006),(1.0,.012)),((1.0,.012),(1.0,.052)),((1.0,.052),(1.03,.056)),((1.03,.056),(.985,.058)),((.985,.058),(.975,.030))): q.put('iron',grid([np.array(ring(a,ya)),np.array(ring(b,yb))],False,None,V(0,1,0)) if False else sheet(72,1,lambda u,v,a=a,ya=ya,b=b,yb=yb:(lambda A,B:V(*A)*(1-v)+V(*B)*v)(ring(a,ya)[int(round(u*72))%72],ring(b,yb)[int(round(u*72))%72]),(0,1,0),True),tint=2.6)
        for s in(-1,1):
            q.put(P,stone((.142,.030,.098),210+j*4+s,12,.95,.35),(s*.074,.044,.004),tint=grain(c,40,.34,j+s)); [q.put('brass',ball(.0020,(1,.5,1),8,5),(s*.074+dx,.0590,.004+dz)) for dx in(-.030,.030) for dz in(-.018,.022)]
            q.put(P,stone((.036,.034,.108),230+j*4+s,9,.95,.3),(s*.157,.062,.002),tint=grain(c,40,.34,j+s+4))
        # the lid: up behind and rolled over, with the key still in it
        lid=[(0,.054,-.056),(0,.080,-.064),(0,.105,-.074),(0,.128,-.082),(0,.140,-.079),(0,.143,-.069),(0,.135,-.063),(0,.128,-.068)]; lid=spline(lid,40); q.put('iron',sheet(24,40,lambda u,v,lid=lid:V((u-.5)*(L-.02),0,0)+lid[int(round(v*40))],(0,0,1),True),tint=lambda p:np.outer(2.2+.5*(np.abs(np.sin(p[:,0]*90))>.96),(1,1,1))); q.put(P,stone((.300,.060,.018),250+j,12,.95,.3),(0,.088,-.056),(-14,0,0),tint=grain(c,40,.34,j+9))
        q.put('brass',rope([(L/2-.018,.136,-.072),(L/2+.014,.136,-.072)],.0030)); q.put('brass',hoop(.010,.0026,26,1),(L/2+.024,.136,-.072),(90,0,0))
        # a table: a cork, and on it a bead with a flame in it
        t=At(T,(x,0,.765)); t.put(P,lathe([(0,0),(.030,0),(.032,.004),(.030,.040),(.032,.046),(0,.046)],0,40),tint=grain('b98a58',90,.5,j)); t.put('brass',lathe([(0,0),(.0105,0),(.0115,.0016),(.0040,.0030),(0,.003)],0,24),(0,.046,0))
        t.put('iron',shell([(.0062,0),(.0070,.001),(.0062,.012),(.0056,.0125),(.0052,.012),(.0060,.0015)],0,20),(.018,.046,.008),tint=2.4)
    # two beans to lie about in, by the left wall
    for j,(z,yaw,c) in enumerate(((.170,78,'8e3247'),(.370,104,'3f5a34'))):
        q=At(T,(-1.150,0,z),yaw); f=join(.030,ell((0,.030,.010),(.066,.036,.062)),ell((0,.062,-.040),(.060,.050,.026))); f=cut(.018,f,ell((0,.094,.012),(.044,.042,.046))); q.put(P,skin(f,(-.09,-.01,-.09),(.09,.13,.09),.0052),tint=lambda p,c=c:np.outer((.78+.4*noise3(p*V(30,30,30),j))*(1-.45*(np.abs(p[:,0])<.0016)),col(c))); q.put(P,ball(.009,(1.5,.9,.4),16,9),(0,.090,-.0655),tint=flat('f0e4c6'))
    # a wedge of cheese that is also a lamp
    G=Hero('club_cheese',seen=False); q=At(G,(-1.120,0,-.620),58); a=[(0,-.115),(.085,.075),(.060,.090),(0,.096),(-.060,.090),(-.085,.075)]; f0=lambda p:np.maximum.reduce([np.abs(p[:,1]-.060)-.056,(p[:,2]-.085),(np.abs(p[:,0])*.913-(p[:,2]+.115)*.408)])-.004
    f=f0; 
    for x,y,z,r in((.030,.115,-.020,.018),(-.020,.118,.035,.024),(.015,.118,.065,.012),(-.004,.116,-.062,.010),(.052,.070,.020,.020),(.024,.040,-.040,.014),(-.050,.075,.000,.017),(-.060,.035,.060,.015),(.020,.070,.088,.022),(-.035,.045,.088,.015),(.045,.030,.088,.012)): f=cut(.004,f,ell((x,y,z),r))
    q.put(C%'club_cheese',skin(f,(-.11,-.005,-.13),(.11,.13,.10),.0046),tint=lambda p:np.outer(.85+.3*noise3(p*50,3)-.35*sm(.006,.020,-f0(p)),col('f0b43c')))

def lights():
    # rigs: two knitting needles hung from the joists
    T=Hero('club_rigs',group='rigs')
    for z in(-.36,.26):
        T.put('iron',rope([(-1.08,.640,z),(1.02,.640,z)],lambda t:.0085*(1-.0*t)),tint=2.6); T.put('red_cap',ball(.020,(1,1,1),20,12),(-1.09,.640,z)); T.put('iron',lathe([(0,.045),(.0085,0),(0,-.001)],0,16),(1.02,.640,z),(0,0,-90),tint=2.6)
        for x in(-.92,-.31,.31,.92): T.put('rope',rope([(x,.70,z),(x+.004,.640,z)],.0028)); T.put('rope',hoop(.011,.0030,22,1.2),(x,.640,z),(0,0,90))
    T.put('iron',rope([(0,.76,-.05),(0,.655,-.05)],.0024),tint=2)
    # one lamp: a thimble in a bent hairpin. It shines along -Y of its head; the pin hangs from the needle
    A=Hero('club_yoke'); A.put('iron',rope([(-.026,-.040,0),(-.027,-.010,0),(-.012,.002,0),(.012,.002,0),(.027,-.010,0),(.026,-.040,0)],.0022,24),tint=1.8); A.put('iron',lathe([(0,.012),(.006,.011),(.0075,.004),(.006,-.001),(0,-.002)],0,18),tint=1.8)
    B=Hero('club_head'); B.put('iron',shell([(.0130,.026),(.0165,.022),(.0205,-.012),(.0225,-.024),(.0215,-.026),(.0190,-.012),(.0150,.018),(.0120,.022)],0,36,lambda q,g:q*np.stack([1-.018*(np.sin(g*22)*np.sin(q[:,1]*900)>.3)]*3,1)),tint=2.4); B.put('iron',lathe([(0,.028),(.012,.0265),(.013,.024),(0,.023)],0,30),tint=2.4); B.put(LIT,lathe([(0,-.0185),(.0195,-.0185),(.0198,-.0175)],0,30),tint=flat('ffffff',.6)); B.put('brass',lathe([(0,-.029),(.0036,-.029),(.0036,.029),(0,.029)],0,14),(0,0,0),(0,0,90))
    # its beam, from the lamp at 0 along -Y; thin air, all of it in the shader
    L=Hero('club_beam',seen=False); rows=[np.stack([np.sin(np.arange(32)/32*TAU)*r,np.full(32,-y),np.cos(np.arange(32)/32*TAU)*r],1) for y,r in((0,.018),(.18,.040),(.40,.068),(.72,.108))]; L.put(BEAM,grid(rows,False,None,V(0,1,0)))
    # the ball: a glass bauble somebody covered in mirrors, one evening at a time
    M=Hero('club_ball'); M.put('ink',ball(.079,(1,1,1),40,24)); M.put('brass',lathe([(0,.100),(.012,.099),(.0135,.080),(.017,.074),(0,.070)],0,28)); M.put('brass',hoop(.008,.0018,20,1),(0,.106,0),(90,0,0))
    for i in range(15):
        b=(i+.5)/15*math.pi; n=max(int(round(TAU*math.sin(b)/.205)),4)
        for j in range(n): a=(j+.5*(i%2))/n*TAU; d=V(math.sin(b)*math.sin(a),math.cos(b),math.sin(b)*math.cos(a)); e=unit(np.cross(V(0,1,0),d)); M.put(C%'club_mirror',block((.0152,.0152,.0035),1.4),d*.0795,np.stack([e,np.cross(d,e),d],1)@rot(rng.uniform(-4,4),rng.uniform(-4,4),0),tint=1)
    # strings of bulbs along all walls
    W=Hero('club_strings',group='strings'); BULB=C%'club_bulbs'; G=Hero('club_bulbs',group='strings',seen=False); hue=('ff5f8a','ffb03a','6fe06a','4fd0ff','b07cff'); k=0
    for a,b in(((-X,-Z),(-X,DOOR-.13)),((-X,DOOR+.13),(-X,Z)),((-X,Z),(X,Z)),((X,Z),(X,.5)),((X,-.5),(X,-Z)),((-X,-.75),(-.02,.02)),((-X,.98),(-.02,.06)),((X,.98),(.02,.06)),((X,-.75),(.02,.02))):
        hang=.555 if abs(b[0])>.1 else .640; a,b=V(a[0]*.985,.555,a[1]*.985),V(b[0]*.985,hang,b[1]*.985); n=max(int(np.linalg.norm(b-a)/.42),1)
        for i in range(n):
            p,q=a+(b-a)*i/n,a+(b-a)*(i+1)/n; pts=[p+(q-p)*t-V(0,.055*math.sin(t*math.pi),0) for t in np.linspace(0,1,15)]; W.put(P,rope(pts,.0017),tint=flat('1a1620')); W.put('iron',ball(.0050,(1,1,1),12,8),p,tint=1.6)
            for t in(2,5,8,11): k+=1; c=pts[t]; W.put(P,lathe([(0,.004),(.0034,.003),(.0036,-.003),(0,-.004)],0,14),c-V(0,.004,0),tint=flat('1a1620')); G.put(BULB,ball(.0085,(1,1.3,1),16,10),c-V(0,.0175,0),tint=flat(hue[k%5],.62))
    # signs of glowing glass: over the bar a mouse with a mug, over the DJ nothing, over the way out an arrow
    N=Hero('club_neon',seen=False); c=lambda h,k=.62:flat(h,k); q=At(N,(X-.012,.520,.02),-90); circ=lambda x,y,r,a=0,b=TAU,n=30:[(x+math.cos(t)*r,y+math.sin(t)*r,.006) for t in np.linspace(a,b,n)]
    q.put(LIT,rope(circ(-.10,0,.046,.62,TAU-.62+3.14*0),.0030),tint=c('ff5fae')); [q.put(LIT,rope(circ(-.10+s*.044,.050,.027),.0030),tint=c('ff5fae')) for s in(-1,1)]; [q.put(LIT,ball(.0044),(-.10+s*.017,.010,.006),tint=c('ffe0f0')) for s in(-1,1)]; [q.put(LIT,rope([(-.10+s*.012,-.012+k*.007,.006),(-.10+s*.050,-.014+k*.016,.006)],.0013),tint=c('ffe0f0')) for s in(-1,1) for k in(-1,0,1)]
    q.put(LIT,rope([(.045,.045,.006),(.050,-.045,.006),(.100,-.045,.006),(.105,.045,.006),(.045,.045,.006)],.0030,60),tint=c('ffb03a')); q.put(LIT,rope([(.105,.028,.006),(.132,.024,.006),(.132,-.024,.006),(.103,-.028,.006)],.0030,24),tint=c('ffb03a')); q.put(LIT,rope([(.040,.050,.006),(.052,.064,.006),(.066,.056,.006),(.080,.070,.006),(.094,.058,.006),(.110,.052,.006)],.0034,30),tint=c('fff0d0'))
    e=At(N,(-X+.012,.236,DOOR),90); e.put(LIT,rope([(-.030,0,.004),(.024,0,.004)],.0024),tint=c('6fe06a')); e.put(LIT,rope([(.010,.014,.004),(.028,0,.004),(.010,-.014,.004)],.0024),tint=c('6fe06a'))
    # the dance floor: coat buttons lit from below, 11 by 8. Their places are also in club_floor.gdshader
    D_=Hero('club_floor',seen=False); 
    for i in range(11):
        for j in range(8):
            o=V((i-5)*.118,-.0075,(j-3.5)*.118-.05); D_.put(FLOOR,lathe([(0,.0060),(.024,.0060),(.029,.0085),(.050,.0095),(.0560,.0070),(.0570,0),(0,0)],0,40),o,tint=1); [D_.put('ink',lathe([(0,.0064),(.0044,.0064),(.0050,.0058)],0,14),o+V(math.sin(a)*.0125,0,math.cos(a)*.0125)) for a in(np.arange(4)*TAU/4+.785)]
    D_.put(P,block((1.35,.002,.98),1),(0,-.0090,-.05),tint=flat('0c0a12'))
for f in(passage,rope_,hall,booth,screen,bar,lounge,lights):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('club')
