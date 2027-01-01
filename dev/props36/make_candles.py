# The nine candles that float below the beams, each burnt down in its own way, on a chased brass dish one sees from below.
# The middle of the wax is the origin. The flame (Part3, room/floating_candle.gd) hangs .015 over the top, at the end of the wick.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
S_='room/tower_room'; HALF=(.080,.105,.130)*3; R=.040
def candle(i):
    T=Shape('floating_candle_%d'%(i+1),group='float_%d'%i); T.reach=.03; h=HALF[i]; g=np.random.default_rng(i+40); low=g.uniform(0,TAU)
    runs=[(c+g.uniform(-.45,.45),g.uniform(.30,1.04),g.uniform(.12,.20)) for c in np.arange(7)*TAU/7]
    def body(p,a):
        # dipped by hand: a little crooked, a shoulder that melted down on one side, and wax that ran and set
        t=(p[:,1]+h)/(2*h); k=.012*np.sin(t*9+i)+.010*np.sin(a*2+i); y=p[:,1]-.0075*(1+np.cos(a-low))*sm(.55,1,t)*(np.hypot(p[:,0],p[:,2])>.02)
        for c,l,w in runs: e=np.abs((a-c+PI)%TAU-PI)/w; k=k+np.exp(-e**2*2.2)*sm(1-l-.03,1-l+.02,t)*(.125+.055*np.exp(-((t-(1-l)-.03)/(.006/h))**2))*sm(1.02,.95,t)
        q=p*np.stack([1+k,np.ones(len(p)),1+k],1); q[:,1]=y; q[:,0]+=.0035*np.sin(t*2.6+i)-.0035*math.sin(i); return q
    def paint(p):
        # lit from inside at the top
        t=(p[:,1]+h)/(2*h); hot=sm(.50,1.0,t); c=mix(flatc(p,('ead9b4','e6cf9c','eddfc2')[i%3]),flatc(p,'d8b880'),.55*sm(.35,.8,noise3(p*V(30,10,30),i))*(1-hot)); return c*(.84+.34*hot+.10*(noise3(p*90,i+3)-.5))[:,None]*(1+hot[:,None]*V(.10,.0,-.14))
    wall=[(R*(1-.05*j/30),-h+.004+(2*h-.010)*j/30) for j in range(31)]; T.add('wax',lathe([(0,-h),(R*.985,-h)]+wall+[(R*.90,h-.0005),(R*.80,h+.0005),(R*.68,h-.0035),(R*.50,h-.0080),(R*.22,h-.0092),(0,h-.0094)],0,80,body),paint)
    T.add('ink',cord([(0,h-.012,0),(.0006,h+.002,.0004),(-.0004,h+.0105,0),(.0010,h+.0165,.0008)],lambda t:.0016*(1-.3*t),12,8),'2a2026')
    # the puddle on the dish, one drop over its edge
    T.add('wax',lathe([(0,-h+.006),(R*1.02,-h+.0058),(R*1.16,-h+.0035),(R*1.22,-h+.0008),(0,-h+.0002)],20,48,lambda p,a:p*np.stack([1+.05*np.sin(a*3+i)+.04*np.sin(a*5+2*i)]*3,1)*V(1,0,1)+p*V(0,1,0)),paint)
    a=low+.3; u=V(math.sin(a),0,math.cos(a)); T.add('wax',sweep([u*.044+V(0,-h+.003,0),u*.0555+V(0,-h+.0075,0),u*.0600+V(0,-h+.001,0),u*.0605+V(0,-h-.018-.010*(i%2),0)],lambda t:circ(.0038+.0022*math.exp(-((t-.96)/.07)**2)-.002*(t>.985),10),24),paint)
    # the dish: chased in petals underneath, a pearled rim, a turned drop below with a star or a moon on a chain
    gold=lambda p:mix(flatc(p,'d29a3c'),flatc(p,'8e5a20'),sm(.50,.85,noise3(p*V(90,90,90),i)))*(.86+.24*noise3(p*300,2))[:,None]
    petals=lambda p,a:p+np.stack([0*a,-.0022*np.abs(np.sin(a*6))**.7*np.sin(np.clip(np.hypot(p[:,0],p[:,2])/.050,0,1)*PI),0*a],1)*(p[:,1]<-h-.0005)[:,None]
    T.add('brass',lathe([(0,-h-.0140),(.010,-h-.0138),(.022,-h-.0118),(.038,-h-.0075),(.050,-h-.0015),(.0565,-h+.0050),(.0575,-h+.0062),(.0555,-h+.0064),(.048,-h+.0010),(.036,-h-.0006),(0,-h-.0008)],60,72,petals),gold)
    for j in range(28): b=j*TAU/28; T.add('brass',ball(.0023,(1,1,1),10,7),'e2b04c',(math.sin(b)*.0575,-h+.0060,math.cos(b)*.0575))
    T.add('brass',lathe([(0,-h-.0120),(.0085,-h-.0130),(.0100,-h-.0165),(.0060,-h-.0200),(.0052,-h-.0220),(.0092,-h-.0265),(.0098,-h-.0305),(.0060,-h-.0360),(.0024,-h-.0392),(0,-h-.0400)],50,28),gold)
    y=-h-.0400; n=3+i%3
    for j in range(n): T.add('brass',at(ring_z(.0034,.0008,18),(0,y-.0024-.0052*j,0),rot(0,90*(j%2)),(.78,1.15,1)),'c8943a')
    y-=.0052*n+.0125; sh=[star(.0135,5,.48),crescent(.0130,28,cut=.80,off=.42),star(.0125,8,.60)][i%3]; T.add('brass',at(plate(sh,.0028,.0009),(0,y,-.0014),rot(0,40*i)),'e6b850')
    N='FloatingCandles/Candle%s/Part'%('' if i==0 else i+1); place(S_,N,'floating_candle_%d'%(i+1),[N+'2'])
def candles():
    for i in range(9): candle(i)
run('candles',candles)
