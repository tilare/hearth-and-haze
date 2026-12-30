# The sheet of the magic lantern, carried by two clockwork moths, and the glass of the lantern itself.
# Sheet: X along the rail, +Z toward whoever watches, 0 at the middle of the rail.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
from carve import *
S='props/magic_lantern'; W=1.36; LENS='res://props/lantern_lens.tres'; LEAK='res://props/lantern_leak.tres'
g=lambda h,k=1,s=30:(lambda p:flatc(p,h)*(.80+.40*noise3(p*s,k))[:,None])
def finial(T,x,y=0,z=0,k=1.):
    s=1 if x>0 else -1; T.add('brass',lathe([(0,-.010),(.030,-.010),(.034,-.004),(.034,.010),(.026,.016),(.020,.022),(.028,.032),(.031,.044),(.024,.056),(.012,.062),(.009,.070),(.013,.078),(.010,.088),(0,.092)],70,36),g('d6a040',3),(x,y,z),stand((s,0,0)),k)
def rail():
    T=Shape('sheet_rail'); n=140
    # the roller, with the rest of the cloth around it
    T.add('wood_dark',lathe([(0,-W),(.021,-W),(.0225,-W+.02),(.0225,W-.02),(.021,W),(0,W)],0,30),g('5a3426',2,V(8,90,8)),(0,0,-.012),(0,0,90))
    T.add('cream',lathe([(.018,-1.325),(.0305,-1.325),(.0320,-1.31),(.0320,1.31),(.0305,1.325),(.018,1.325)],0,36,lambda q,a:q*np.stack([1+.022*np.sin(a*3+q[:,1]*2),1+0*a,1+.022*np.cos(a*2+q[:,1]*3)],1)),lambda p:flatc(p,'cbbca4')*(.86+.22*noise3(p*V(5,60,60),4))[:,None],(0,0,-.012),(0,0,90))
    # a carved board before it: waves along the lower edge, the moon in the middle, stars going away from it
    up=[(x,.052+.040*math.exp(-(x/.20)**2)+.012*math.exp(-((abs(x)-W+.06)/.07)**2)) for x in np.linspace(-W+.03,W-.03,120)]; lo=[(x,-.030-.010*abs(math.sin(x*TAU/.227*.5))) for x in np.linspace(W-.03,-W+.03,240)]
    T.add('wood',at(plate(up+lo,.020,.0055),(0,0,.024)),lambda p:streak(p,'6d4430','a06c48',5,0)); T.add('brass',cord([(x,y-.010,.0445) for x,y in up],.0030,160,8),g('d6a040',5))
    T.add('brass',at(plate(crescent(.034,44),.008,.0026),(-.004,.030,.043),rot(0,0,0)),'f0c55c'); T.add('brass',at(plate(star(.013,5,.45),.007,.002),(.022,.034,.043)),'f0c55c')
    for i in range(1,8):
        for s in(-1,1): T.add('brass',at(plate(star(.017-.0011*i,5 if i%2 else 4,.45 if i%2 else .35),.006,.002),(s*(.055+.165*i),.012+.006*math.sin(i*2),.043),rot(0,0,i*17)),'e6b54e')
    for s in(-1,1): finial(T,s*W,0,-.004); T.add('brass',at(hoop(.026,.0055,36),(s*(W-.075),.074,.012),(90,0,0)),'c98f36')
    place(S,'Hanging/Roller','sheet_rail',stay=True)
def bar():
    T=Shape('sheet_bar')
    T.add('wood_dark',lathe([(0,-1.345),(.013,-1.345),(.0165,-1.32),(.0165,-.05),(.021,-.03),(.021,.03),(.0165,.05),(.0165,1.32),(.013,1.345),(0,1.345)],0,28),g('5a3426',6,V(8,90,8)),(0,-.006,0),(0,0,90))
    for s in(-1,1): finial(T,s*1.345,-.006,0,.62)
    for x in(-.66,.66): T.add('brass',lathe([(.016,-.012),(.0205,-.010),(.0205,.010),(.016,.012)],14,28),'c98f36',(x,-.006,0),(0,0,90))
    T.add('brass',at(plate(crescent(.016,30),.007,.0022),(-.002,-.006,.0185)),'f0c55c')
    # a fringe with a tassel at either end
    for i in range(133):
        x=-1.30+i*2.6/132; T.add('plum',cord([(x,-.018,0),(x+.002*math.sin(i*2.3),-.036-.006*abs(math.sin(i*1.7)),.003*math.sin(i)),(x+.003*math.sin(i*1.9),-.054-.007*abs(math.sin(i*1.7)),.002)],lambda t:.0026+.0012*t,4,5),'7a4a80' if i%4 else 'c98f36')
    for s in(-1,1):
        T.add('plum',lathe([(0,0),(.010,-.002),(.013,-.012),(.009,-.020),(.013,-.034),(.018,-.064),(.017,-.082),(0,-.084)],40,26,lambda q,a:q*np.stack([1+.10*np.cos(a*9)*(q[:,1]<-.022),1+0*a,1+.10*np.cos(a*9)*(q[:,1]<-.022)],1)),'5a2f68',(s*1.325,-.022,0)); T.add('brass',hoop(.0098,.0026,24),'d6a040',(s*1.325,-.042,0))
    place(S,'Hanging/Bar/Model','sheet_bar',stay=True)
def cord_():
    T=Shape('sheet_cord'); tw=twine('b06a8a','5a2f58'); T.add('rope',cord([(.03,.02,-.02),(0,-.30,0),(.005,-1.0,0),(0,-1.74,0)],.0062,120,10),tw); T.add('brass',lathe([(0,0),(.007,-.001),(.013,-.010),(.010,-.018),(.017,-.026),(.018,-.034),(0,-.036)],24,26),'d6a040',(0,-1.735,0))
    T.add('brass',at(plate(star(.040,5,.50),.014,.0050),(0,-1.805,-.007)),'f0c55c'); T.add('plum',lathe([(0,0),(.009,-.002),(.011,-.012),(.008,-.018),(.012,-.032),(.017,-.070),(.016,-.090),(0,-.092)],40,26,lambda q,a:q*np.stack([1+.10*np.cos(a*9)*(q[:,1]<-.020),1+0*a,1+.10*np.cos(a*9)*(q[:,1]<-.020)],1)),'5a2f68',(0,-1.838,0))
    place(S,'Hanging/Cord/Model','sheet_cord',stay=True)
# ---- the moths: 0 is the ring of the rail they hold on to, the wings spread along X
B=.135      # height of the shoulders
def edge(t):
    # how far a wing reaches in every direction, from -72 to 66 degrees: two lobes
    d=-72+138*t; a=.205*math.exp(-((d-34)/34)**2)+.128*math.exp(-((d+42)/30)**2)+.020; return math.radians(d),a*(1+.018*math.cos(d*.42))
def moth():
    T=Shape('sheet_moth')
    T.add('brass',ball(1,(.0195,.0270,.0195),26,18),g('c98f36',7,60),(0,B,0)); T.add('cream',at(shell([(.017,-.012),(.030,-.004),(.033,.006),(.027,.016),(.016,.018),(.017,-.012)],30,60,lambda q,a:q*np.stack([1+.09*np.sin(a*17)+.06*np.sin(a*31+q[:,1]*300),1+0*a,1+.09*np.sin(a*17)+.06*np.sin(a*31+q[:,1]*300)],1)),(0,B+.016,0)),lambda p:mix(flatc(p,'8a6a94'),flatc(p,'f0dcc8'),noise3(p*V(230,90,230),4)))
    # head, eyes, feelers like small ferns
    T.add('brass',ball(1,(.0155,.0140,.0150),24,16),'d6a040',(0,B+.041,.004))
    for s in(-1,1):
        T.add('teal_glow',ball(.0068,seg=18,rings=12),None,(s*.0110,B+.0440,.0110)); q=spline([(s*.005,B+.052,.006),(s*.020,B+.082,.012),(s*.046,B+.100,.014),(s*.066,B+.096,.012)],24); T.add('brass',cord(q,.0013,0,6),'e6b54e')
        for i in range(3,24): d=unit(q[min(i+1,24)]-q[i-1]); n=V(-d[1],d[0],0); L=.012*math.sin(i/24*PI)+.003; [T.add('copper',cord([q[i],q[i]+(n*k+d*.6)*L],.0006,2,4),'c87246') for k in(-1,1)]
    # the back part: rings that slide into each other, and a key to wind it up
    for i in range(6): r=.0165*(1-.105*i); T.add('copper' if i%2 else 'brass',lathe([(0,.008),(r*.9,.007),(r,.001),(r*.96,-.007),(r*.7,-.010),(0,-.010)],24,28),'b5623a' if i%2 else 'd6a040',(0,B-.030-.0135*i,-.001*i)); 
    T.add('brass',cord([(0,B,-.016),(0,B,-.040)],.0030,4,10),'c98f36'); [T.add('brass',at(hoop(.0095,.0028,24),(s*.0098,B,-.043),(90,0,0)),'e6b54e') for s in(-1,1)]
    # legs, around the ring
    for s in(-1,1):
        for z,y in((.010,-.004),(-.006,-.018)): T.add('brass',cord([(s*.010,B+y,z),(s*.040,B-.040+y,z*1.8),(s*.026,.052,z*1.4),(s*.010,.028,z*.6),(0,.022,0)],lambda t:.0026-.0009*t,26,8),'c98f36')
    place(S,'Hanging/Moth1/Body','sheet_moth',stay=True); place(S,'Hanging/Moth2/Body','sheet_moth',stay=True)
def wing():
    # turns about its root, at 0
    T=Shape('sheet_moth_wing'); P=lambda u,v,o=0.:(lambda a,r:(math.cos(a)*r*u,math.sin(a)*r*u,.016*math.sin(u*PI*.9)+o))(*edge(v))
    def look(p):
        a=np.degrees(np.arctan2(p[:,1],p[:,0])); r=np.hypot(p[:,0],p[:,1]); R=np.array([edge(min(max((x+72)/138,0),1))[1] for x in a]); u=r/np.maximum(R,.01); c=mix(flatc(p,'e8c8a0'),flatc(p,'a8649a'),sm(.15,.60,u)); c=mix(c,flatc(p,'4a2a66'),sm(.58,.92,u)); c=mix(c,flatc(p,'f0d8a0'),.8*sm(.035,.012,np.abs(u-.80-.02*np.sin(a*.7))))
        for x,y,s in((.118,.078,.024),(.062,-.058,.016)):
            d=np.hypot(p[:,0]-x,p[:,1]-y)/s; c=mix(c,flatc(p,'f0c55c'),sm(1.05,.95,d)); c=mix(c,flatc(p,'2a6a78'),sm(.78,.68,d)); c=mix(c,flatc(p,'1a1430'),sm(.42,.32,d)); c=mix(c,flatc(p,'fff4e0'),sm(.16,.08,np.hypot(p[:,0]-x+s*.12,p[:,1]-y-s*.12)/s))
        return c*(.86+.28*noise3(p*V(160,160,160),6))[:,None]
    T.add('cream',sheet(34,70,P,(0,0,1),True),look)
    T.add('brass',cord([P(1.,v) for v in np.linspace(0,1,110)],.0026,0,8),'dba844')
    for v in(.06,.22,.36,.50,.63,.76,.88,.97): T.add('brass',cord([P(u,v+.02*math.sin(u*3),.0008) for u in np.linspace(.02,.99,20)],lambda t:.0023-.0011*t,0,6),'c98f36')
    for i in(1,2):
        for q,s in(('WingL',1),('WingR',-1)): place(S,'Hanging/Moth%d/%s'%(i,q),'sheet_moth_wing',stay=True)
# ---- the lantern: C and R as in make_instruments.py
C=V(0,2.05,.30); R=rot(-3.83,0,0); L=lambda q,p=(0,0,0),r=(0,0,0):at(at(q,p,r),C,R)
def glass():
    T=Shape('lantern_lens'); T.put(LENS,L(lathe([(0,.0150),(.016,.0138),(.032,.0095),(.044,.0015),(.0490,-.0070),(.0490,-.014),(0,-.014)],50,72),(0,0,0),stand((0,0,1)))); place(S,'Visual/Glass','lantern_lens')
    # what comes out at the back, between the slits and through the hood
    T=Shape('lantern_leaks')
    for i in range(5): T.put(LEAK,L(block((.0150,.0530,.0016),.3),(-.05+i*.025,.02,-.4325)))
    T.put(LEAK,L(lathe([(.0555,.232),(.0560,.236),(.0560,.262),(.0555,.264),(.040,.264),(.040,.232)],0,48),(0,0,-.32))); place(S,'Visual/Leaks','lantern_leaks')
def cap_():
    # the lid of the lens; 0 is its hinge, above the rim
    T=Shape('lantern_cap'); y=-.0745
    T.add('copper',at(lathe([(0,.0290),(.018,.0275),(.038,.0220),(.054,.0140),(.0655,.0060),(.0690,.0010),(.0690,-.0050),(.0660,-.0060),(.0650,-.0010),(.050,.0105),(.030,.0180),(0,.0220)],50,72,lambda q,a:q*np.stack([1+.012*np.cos(a*18)*(np.hypot(q[:,0],q[:,2])>.06),1+0*a,1+.012*np.cos(a*18)*(np.hypot(q[:,0],q[:,2])>.06)],1)),(0,y,0),stand((0,0,1))),g('d07c4c',4))
    T.add('brass',at(plate(crescent(.022,36),.006,.0020),(-.004,y,.0245)),'f0c55c'); T.add('brass',at(plate(star(.009,5,.45),.005,.0016),(.013,y+.002,.0255)),'f0c55c')
    T.add('brass',lathe([(0,-.017),(.0070,-.017),(.0070,.017),(0,.017)],0,20),'c98f36',(0,.002,.002),(0,0,90)); T.add('brass',cord([(0,.002,.002),(0,-.006,.008),(0,-.016,.012)],.0056,8,10),'c98f36')
    place(S,'Visual/Cap/Model','lantern_cap')
run('sheet',rail,bar,cord_,moth,wing,glass,cap_)
