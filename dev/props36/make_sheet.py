# The sheet of the magic lantern, its ropes, and the glass of the lantern itself.
# Sheet: X along the rail, +Z toward whoever watches, 0 at the middle of the rail.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
from carve import *
# W: half the rail, HALF: half the cloth, UP: the middle of the beam above the rail; the same measures as in dev/sheet100.py
S='props/magic_lantern'; W=1.20; HALF=1.17; UP=1.15; LENS='res://props/lantern_lens.tres'; LEAK='res://props/lantern_leak.tres'
g=lambda h,k=1,s=30:(lambda p:flatc(p,h)*(.80+.40*noise3(p*s,k))[:,None])
def finial(T,x,y=0,z=0,k=1.):
    s=1 if x>0 else -1; T.add('brass',lathe([(0,-.010),(.030,-.010),(.034,-.004),(.034,.010),(.026,.016),(.020,.022),(.028,.032),(.031,.044),(.024,.056),(.012,.062),(.009,.070),(.013,.078),(.010,.088),(0,.092)],70,36),g('d6a040',3),(x,y,z),stand((s,0,0)),k)
def rail():
    T=Shape('sheet_rail'); n=140
    # the roller, with the rest of the cloth around it
    T.add('wood_dark',lathe([(0,-W),(.021,-W),(.0225,-W+.02),(.0225,W-.02),(.021,W),(0,W)],0,30),g('5a3426',2,V(8,90,8)),(0,0,-.012),(0,0,90))
    T.add('cream',lathe([(.018,-HALF),(.0305,-HALF),(.0320,-HALF+.015),(.0320,HALF-.015),(.0305,HALF),(.018,HALF)],0,36,lambda q,a:q*np.stack([1+.022*np.sin(a*3+q[:,1]*2),1+0*a,1+.022*np.cos(a*2+q[:,1]*3)],1)),lambda p:flatc(p,'cbbca4')*(.86+.22*noise3(p*V(5,60,60),4))[:,None],(0,0,-.012),(0,0,90))
    # a carved board before it: waves along the lower edge, the moon in the middle, stars going away from it
    up=[(x,.052+.040*math.exp(-(x/.20)**2)+.012*math.exp(-((abs(x)-W+.06)/.07)**2)) for x in np.linspace(-W+.03,W-.03,120)]; lo=[(x,-.030-.010*abs(math.sin(x*TAU/.227*.5))) for x in np.linspace(W-.03,-W+.03,240)]
    T.add('wood',at(plate(up+lo,.020,.0055),(0,0,.024)),lambda p:streak(p,'6d4430','a06c48',5,0)); T.add('brass',cord([(x,y-.010,.0445) for x,y in up],.0030,160,8),g('d6a040',5))
    T.add('brass',at(plate(crescent(.034,44),.008,.0026),(-.004,.030,.043),rot(0,0,0)),'f0c55c'); T.add('brass',at(plate(star(.013,5,.45),.007,.002),(.022,.034,.043)),'f0c55c')
    for i in range(1,7):
        for s in(-1,1): T.add('brass',at(plate(star(.017-.0011*i,5 if i%2 else 4,.45 if i%2 else .35),.006,.002),(s*(.055+.165*i),.012+.006*math.sin(i*2),.043),rot(0,0,i*17)),'e6b54e')
    for s in(-1,1): finial(T,s*W,0,-.004); T.add('brass',at(hoop(.026,.0055,36),(s*(W-.075),.074,.012),(90,0,0)),'c98f36')
    place(S,'Hanging/Roller','sheet_rail',stay=True)
def bar():
    T=Shape('sheet_bar')
    T.add('wood_dark',lathe([(0,-HALF-.02),(.013,-HALF-.02),(.0165,-HALF+.005),(.0165,-.05),(.021,-.03),(.021,.03),(.0165,.05),(.0165,HALF-.005),(.013,HALF+.02),(0,HALF+.02)],0,28),g('5a3426',6,V(8,90,8)),(0,-.006,0),(0,0,90))
    for s in(-1,1): finial(T,s*(HALF+.02),-.006,0,.62)
    for x in(-.58,.58): T.add('brass',lathe([(.016,-.012),(.0205,-.010),(.0205,.010),(.016,.012)],14,28),'c98f36',(x,-.006,0),(0,0,90))
    T.add('brass',at(plate(crescent(.016,30),.007,.0022),(-.002,-.006,.0185)),'f0c55c')
    # a fringe with a tassel at either end
    for i in range(117):
        x=-HALF+.025+i*(2*HALF-.05)/116; T.add('plum',cord([(x,-.018,0),(x+.002*math.sin(i*2.3),-.036-.006*abs(math.sin(i*1.7)),.003*math.sin(i)),(x+.003*math.sin(i*1.9),-.054-.007*abs(math.sin(i*1.7)),.002)],lambda t:.0026+.0012*t,4,5),'7a4a80' if i%4 else 'c98f36')
    for s in(-1,1):
        T.add('plum',lathe([(0,0),(.010,-.002),(.013,-.012),(.009,-.020),(.013,-.034),(.018,-.064),(.017,-.082),(0,-.084)],40,26,lambda q,a:q*np.stack([1+.10*np.cos(a*9)*(q[:,1]<-.022),1+0*a,1+.10*np.cos(a*9)*(q[:,1]<-.022)],1)),'5a2f68',(s*HALF,-.022,0)); T.add('brass',hoop(.0098,.0026,24),'d6a040',(s*HALF,-.042,0))
    place(S,'Hanging/Bar/Model','sheet_bar',stay=True)
def cord_():
    T=Shape('sheet_cord'); tw=twine('b06a8a','5a2f58'); T.add('rope',cord([(.03,.02,-.02),(0,-.30,0),(.005,-.90,0),(0,-1.54,0)],.0062,110,10),tw); T.add('brass',lathe([(0,0),(.007,-.001),(.013,-.010),(.010,-.018),(.017,-.026),(.018,-.034),(0,-.036)],24,26),'d6a040',(0,-1.535,0))
    T.add('brass',at(plate(star(.040,5,.50),.014,.0050),(0,-1.605,-.007)),'f0c55c'); T.add('plum',lathe([(0,0),(.009,-.002),(.011,-.012),(.008,-.018),(.012,-.032),(.017,-.070),(.016,-.090),(0,-.092)],40,26,lambda q,a:q*np.stack([1+.10*np.cos(a*9)*(q[:,1]<-.020),1+0*a,1+.10*np.cos(a*9)*(q[:,1]<-.020)],1)),'5a2f68',(0,-1.638,0))
    place(S,'Hanging/Cord/Model','sheet_cord',stay=True)
# ---- the ropes: around the beam above (UP over the rail), down, and through the rings of the rail, as the lantern hangs from its own
def ropes():
    T=Shape('sheet_ropes'); tw=twine('b5966a','7a5c3c'); r=.0135; y=.074; o=lambda q,x:at(q,(x,0,.012))
    for s in(-1,1):
        x=s*(W-.075); [T.add('rope',o(q,x),tw) for q in laid([(0,y+.052,0),(.004*s,y+.30,.003),(-.003*s,y+.66,-.002),(0,UP-.135,0)],r*1.15,.085)]
        for k in(-.033,0,.033): c=.142; e=.022; corner=[(k,a*(c-e)+e*math.sin(g)*1.,b*(c-e)+e*math.cos(g)*1.) for a,b,g0 in((1,1,0),(1,-1,90),(-1,-1,180),(-1,1,270)) for g in np.radians(np.linspace(g0+90*0,g0+90,7))]; [T.add('rope',o(at(q,(0,UP,0)),x),tw) for q in laid(corner,r*1.05,.085,True)]
        for i in range(3): T.add('rope',o(at(hoop(.0215,.0115,22),(0,UP-.160-.022*i,0),(8*(i-1),0,6*s)),x),tw)
        T.add('rope',o(at(loop([(0,.022,0),(-.021,-.012,0),(0,-.040,0),(.021,-.012,0)],.0118,40,10),(0,y+.042,0)),x),tw)
        for i in range(4): T.add('rope',o(at(hoop(.0195,.0088,20),(0,y+.074+.0165*i,0)),x),tw)
    place(S,'Hanging/Ropes','sheet_ropes',stay=True)
# ---- the lantern: C and R as in make_instruments.py
C=V(0,2.05,.30); R=rot(-8.21,0,0); L=lambda q,p=(0,0,0),r=(0,0,0):at(at(q,p,r),C,R)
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
run('sheet',rail,bar,cord_,ropes,glass,cap_)
