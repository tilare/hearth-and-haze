# Two things the wind on the balcony plays with: the chime and the washing line. Socks and their pegs are make_small.py.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
S_='room/balcony'
def chime():
    # it hangs from its origin and ends at -.515: length and lightness in the scene belong to that
    T=Shape('wind_chime'); T.reach=.04; drift=grain('a89078','6a5644',3)
    T.add('iron',at(ring_z(.0095,.0020,26),(0,-.008,0)),None)
    # a crescent of brass carries a disc of driftwood by three cords; five pipes hang from that, each tuned to another mood
    T.add('brass',at(plate(crescent(.033,40,.80,.42),.0052,.0018),(0,-.050,-.0026),rot(0,0,-90)),'d6a040'); T.add('brass',at(plate(star(.0095,5,.46),.0040,.0014),(0,-.045,-.0020)),'f0cc70'); T.add('brass',cord([(0,-.017,0),(0,-.025,0)],.0016,4,8),'c8943a')
    top=V(0,-.084,0); T.add('brass',ball(.0055,(1,.8,1),16,10),'c8943a',tuple(top))
    for i in range(3): a=i*TAU/3+.3; T.add('rope',cord([tuple(top),(math.sin(a)*.026,-.104,math.cos(a)*.026),(math.sin(a)*.049,-.126,math.cos(a)*.049)],.0013,8,6),'c8a870')
    def knotty(p,a): return p*np.stack([1+.05*np.sin(a*3+1)+.03*np.sin(a*7)]*3,1)*V(1,0,1)+V(0,1,0)*(p+.0022*np.sin(a*2)[:,None])
    T.add('wood_light',lathe([(0,-.124),(.040,-.124),(.055,-.1265),(.0600,-.132),(.0560,-.1385),(.040,-.1405),(0,-.1405)],44,52,knotty),drift)
    T.add('brass',hoop(.0585,.0017,48),'c8943a',(0,-.1325,0))
    L=(.285,.245,.215,.190,.262); verd=lambda s:(lambda p:mix(flatc(p,'dca648'),flatc(p,'6fa890'),.75*sm(.55,.80,noise3(p*V(40,14,40)+s,s))+.5*sm(.03,0.,np.abs(p[:,1]-p[:,1].min())))*(.84+.28*noise3(p*V(200,20,200),s+2))[:,None])
    for i,l in enumerate(L):
        a=i*TAU/5; x,z=math.sin(a)*.042,math.cos(a)*.042; y=-.158; T.add('rope',cord([(x,-.139,z),(x,y-.006,z)],.0011,4,6),'c8a870'); T.add('brass',at(hoop(.0040,.0011,14,1.,8),(x,y-.001,z),rot(90,math.degrees(a))),'c8943a')
        T.add('brass',at(lathe([(.0052,-l),(.0078,-l),(.0080,-l+.004),(.0076,-l+.008),(.0076,-.010),(.0080,-.006),(.0074,-.001),(.0040,0),(0,0),],40,22),(x,y-.004,z)),verd(i)); T.add('ink',at(lathe([(0,-l+.006),(.0054,-l+.006),(.0054,-l)],6,18),(x,y-.004,z)),'2a2026')
        for yy in(-.030,-l+.030): T.add('brass',at(hoop(.0076,.0012,20),(x,y+yy,z)),'f0cc70')
    # the clapper, and a leaf of glass that catches the wind
    T.add('rope',cord([(0,-.139,0),(0,-.44,0)],.0011,14,6),'c8a870'); T.add('wood_light',lathe([(0,-.262),(.010,-.263),(.021,-.268),(.0245,-.2745),(.0210,-.281),(.010,-.286),(0,-.287)],34,34),drift); T.add('teal_glow',ball(.0062,(1,1,1),18,12),None,(0,-.330,0)); T.add('brass',ball(.0042,(1,.8,1),14,8),'e0ac45',(0,-.340,0)); T.add('brass',ball(.0042,(1,.8,1),14,8),'e0ac45',(0,-.320,0))
    T.add('teal_glow',at(leafy(.078,.046,.30,.10,.015,10,14),(0,-.438,0),rot(90)),None); T.add('brass',cord([(0,-.436,.0010),(0,-.476,-.0006),(0,-.515,-.0100)],.0010,12,6),'e0ac45'); T.add('brass',at(ring_z(.0044,.0011,16),(0,-.434,0)),'c8943a')
    place(S_,'Cover/WindChime/Model','wind_chime')
def line():
    # in its own slightly turned space; the curve is that of the old one, the socks hang on it
    T=Shape('washing_line'); T.reach=.04; way=[(-2.574,1.952,-7.525),(-2.561,1.923,-7.36),(-2.553,1.900,-7.18),(-2.544,1.885,-7.00),(-2.533,1.889,-6.83),(-2.535,1.893,-6.65),(-2.527,1.917,-6.476),(-2.518,1.956,-6.30),(-2.509,2.000,-6.118),(-2.500,2.046,-5.965)]
    for q in laid(spline(way,110),.0062,.026): T.add('rope',q,twine('d8bc88','8f7048'))
    # the post: two turns around it, a knot, an end that was never cut
    o=V(-2.621,1.951,-7.556); r=.070
    for j in range(2): T.add('rope',at(hoop(r,.0060,44,1.,10),tuple(o+V(0,.007-.013*j,0)),rot(3*(1-2*j),0,2)),twine('d8bc88','8f7048'))
    k=V(-2.574,1.951,-7.512); [T.add('rope',ball(.0125,(1,.9,1.1),16,10),'c8a468',tuple(k+V(*d))) for d in((0,0,0),(.007,-.006,.008),(-.006,.005,.009))]; T.add('rope',cord([tuple(k),tuple(k+V(.012,-.040,.012)),tuple(k+V(.006,-.085,.018)),tuple(k+V(.014,-.118,.014))],lambda t:.0050,18,9),twine('d8bc88','8f7048')); [T.add('rope',cord([tuple(k+V(.014,-.116,.014)),tuple(k+V(.014+.008*math.sin(a),-.142,.014+.008*math.cos(a)))],.0014,5,5),'e0c898') for a in np.arange(6)]
    # the arm: forged, from a plate on the wall, with a scroll below it and a wheel of brass for the line
    dark=paint_('iron','5a5866',.4,60,2,'343240'); T.add('iron',sweep([(-2.5,2.050,-5.30),(-2.5,2.052,-5.50),(-2.5,2.056,-5.66),(-2.5,2.054,-5.82),(-2.5,2.058,-5.93),(-2.5,2.072,-5.962),(-2.5,2.088,-5.952),(-2.5,2.088,-5.932)],lambda t:circ(.0120-.0055*t,12),40),dark)
    T.add('iron',sweep([(-2.5,1.820,-5.300),(-2.5,1.880,-5.420),(-2.5,1.930,-5.520),(-2.5,1.965,-5.600),(-2.5,2.010,-5.680),(-2.5,2.030,-5.745),(-2.5,2.012,-5.772),(-2.5,1.996,-5.752),(-2.5,2.008,-5.735)],lambda t:circ(.0085-.0038*t,10),40),dark); T.add('iron',cord([(-2.5,2.056,-5.710),(-2.5,2.026,-5.716)],.0085,4,10),dark)
    T.add('brass',at(lathe([(0,.008),(.017,.008),(.021,.0070),(.0165,.0020),(.0165,-.0020),(.021,-.0070),(.017,-.008),(0,-.008)],30,36),(-2.5,2.033,-5.945),rot(0,0,90)),'c8943a'); T.add('iron',cord([(-2.515,2.033,-5.945),(-2.485,2.033,-5.945)],.0042,4,10),dark)
    for s in(-1,1): T.add('iron',cord([(-2.5+s*.012,2.033,-5.945),(-2.5+s*.011,2.058,-5.938)],.0032,5,8),dark)
    place(S_,'WashingLine','washing_line',stay=True)
run('breeze',chime,line)
