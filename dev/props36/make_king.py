# The Idle King as the orb shows him: fifteen stars and the lines between them (the same as in the telescope), and around
# them, in dust so fine that one sees it only after a while, the king: crown, beard, robe, one leg over the other.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
S_='visions/scenes/idle_king'
ST=[(-.55,.95),(-.35,1.2),(-.2,1.),(0,1.28),(.2,1.),(.35,1.2),(.55,.95),(0,.62),(-.5,.15),(.55,.2),(-.35,-.5),(.45,-.45),(1.15,-.6),(1.45,-1.),(-.95,-.2)]
LN=[(0,1),(1,2),(2,3),(3,4),(4,5),(5,6),(0,6),(7,8),(7,9),(8,10),(9,11),(10,11),(11,12),(12,13),(8,14)]; BIG={3:.120,7:.105,0:.085,6:.085,9:.085,14:.080}
def king():
    T=Shape('king_stars'); T.reach=.01; g=np.random.default_rng(3)
    for i,(x,y) in enumerate(ST):
        r=BIG.get(i,.066); T.add('star_white',ball(r*.26,(1,1,.8),20,14),None,(x,y,0))
        # four long thin rays, four short ones
        for j in range(8):
            a=j*PI/4+.06*(i%3-1); l=r*(1.25 if j%2==0 else .55); T.add('star_white',cord([(x+math.cos(a)*r*.16,y+math.sin(a)*r*.16,0),(x+math.cos(a)*l*.5,y+math.sin(a)*l*.5,0),(x+math.cos(a)*l,y+math.sin(a)*l,0)],lambda t,r=r:r*.085*(1-t)**1.5+.0006,12,8),None)
    L=Shape('king_lines',group='lines'); L.reach=.01
    for a,b in LN:
        a_,b_=V(*ST[a],0),V(*ST[b],0); d=unit(b_-a_); p,q=a_+d*(BIG.get(a,.066)*.62),b_-d*(BIG.get(b,.066)*.62); n=max(3,int(np.linalg.norm(q-p)/.045))
        # chains of light, thinner in the middle
        L.add('orb',cord([tuple(p+(q-p)*t) for t in np.linspace(0,1,12)],lambda t:.0042*(.45+.55*abs(2*t-1)**1.5),24,8),None)
        for k in range(1,n): L.add('star_white',ball(.0058*(.6+.4*abs(2*k/n-1)),(1,1,1),8,6),None,tuple(p+(q-p)*k/n))
    F=Shape('king_dust',group='dust'); F.reach=.01
    def trail(P,n,closed=False,size=.0062,spread=.012,z=-.03,m='star_white'):
        W=spline([(a,b,0) for a,b in (P+P[:1] if closed else P)],400); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(W,axis=0),axis=1))]
        for t in np.sort(g.uniform(0,s[-1],int(n*1.7))):
            o=V(*[np.interp(t,s,W[:,i]) for i in range(3)])+V(g.normal(0,spread),g.normal(0,spread),z+g.normal(0,.02)); F.add(m,ball(size*1.45*g.uniform(.35,1.)**1.5,(1,1,1),7,5),None,tuple(o))
    # crown with its band, a long patient face with closed eyes, a beard down to the lap
    trail([(-.55,.95),(-.50,.86),(-.25,.81),(0,.795),(.25,.81),(.50,.86),(.55,.95)],70); trail([(-.44,.83),(-.47,.62),(-.42,.44)],30); trail([(.44,.83),(.47,.62),(.42,.44)],30)
    for s in(-1,1): trail([(s*.27,.645),(s*.20,.610),(s*.12,.640)],22,size=.0078,spread=.004); trail([(s*.30,.735),(s*.20,.765),(s*.10,.735)],16,spread=.007); trail([(s*.05,.455),(s*.17,.420),(s*.30,.470)],24,spread=.009)
    trail([(-.02,.60),(-.055,.50),(0,.475),(.055,.50)],20,spread=.005); trail([(-.42,.46),(-.36,.20),(-.18,-.05),(0,-.16),(.18,-.05),(.36,.20),(.42,.46)],90)
    for s in(-.5,.1,.6): trail([(s*.34,.36),(s*.30,.16),(s*.14,-.06)],22,spread=.010,size=.0052)
    # shoulders, one arm on the rest, the other holding up his head as if it were heavy
    trail([(-.45,.42),(-.66,.30),(-.78,.06),(-.95,-.20),(-1.02,-.27),(-.93,-.33)],60); trail([(-.55,.02),(-.70,-.14),(-.90,-.30)],26); trail([(.45,.42),(.68,.28),(.80,.02),(.70,-.22)],44); trail([(.62,-.20),(.56,.04),(.47,.32),(.44,.44)],34)
    # the robe over his knees, a leg crossed over, a slipper that hangs from its toes
    trail([(-.50,-.05),(-.46,-.35),(-.52,-.70),(-.44,-1.06),(-.20,-1.16),(.10,-1.13)],70); trail([(.55,-.18),(.80,-.38),(1.15,-.50),(1.28,-.58)],48); trail([(-.35,-.50),(.05,-.64),(.45,-.66),(.86,-.72),(1.08,-.74)],60); trail([(1.28,-.58),(1.42,-.78),(1.47,-.94),(1.62,-.98),(1.66,-1.05),(1.50,-1.10),(1.34,-1.06),(1.22,-.84),(1.08,-.74)],76); trail([(.20,-.68),(.16,-.90),(.12,-1.12)],28)
    for k in(-.30,-.08): trail([(k,-.58),(k-.04,-.84),(k-.02,-1.10)],22,size=.0050)
    # the throne, which is only hinted at
    trail([(-1.04,-.34),(-1.02,-.80),(-1.08,-1.30)],44,size=.0052); trail([(.74,-.66),(.78,-1.0),(.72,-1.30)],40,size=.0052); trail([(-.78,.34),(-.84,.90),(-.66,1.36),(-.30,1.58),(0,1.66),(.30,1.58),(.66,1.36),(.84,.90),(.80,.30)],130,size=.0052,spread=.018)
    # and the sky behind, denser along one band
    for i in range(330):
        x,y=g.uniform(-2.7,2.7),g.uniform(-2.5,2.5)
        if i%2: y=.55*x+g.normal(0,.35)
        F.add('star_white' if i%5 else 'orb',ball(.0042+.0105*g.uniform()**4,(1,1,1),8,6),None,(x,y,-1+g.uniform(-.25,.25)))
    import re as R_; t=open(os.path.join(D,'..','..',S_+'.tscn'),encoding='utf8').read(); N=R_.findall(r'\[node name="((?:Line|Star|Far)\d+)"',t)
    place(S_,'Star','king_stars',N,at=(0,0,0)); place(S_,'Line','king_lines',at=(0,0,0)); place(S_,'Far','king_dust',at=(0,0,0))
run('king',king)
