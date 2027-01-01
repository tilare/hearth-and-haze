# What the moody plant stands in and how it blooms: a thrown pot with a plum glaze that ran, its saucer, crumbly soil,
# stalk, petals, heart. The leaf is make_plant.py. Rim .28 wide at .425: the leaves hang over it (materials/wilting.gdshader).
# Soil and petals get their color from props/moody_plant.gd, so they are one material each.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
S_='props/moody_plant'; C_='Visual/Crown/Stem/'; RIM=.425
OUT=[(.168,.018),(.176,.020),(.186,.030),(.196,.060),(.212,.120),(.229,.190),(.243,.260),(.251,.310),(.2535,.335)]
def wall(y): return np.interp(y,[b for _,b in OUT],[a for a,_ in OUT])
def drips(seed=3,n=15):
    g=np.random.default_rng(seed); return [(i*TAU/n+g.uniform(-.12,.12),g.uniform(.03,.17)*(1.35 if i%4==0 else .8),g.uniform(.070,.115)) for i in range(n)]
DR=drips()
def glaze_low(a):
    # how far down the glaze ran, at this angle
    y=np.full(len(a),.322)
    for c,l,w in DR: e=np.abs((a-c+PI)%TAU-PI)/w; y=np.minimum(y,.322-l*np.maximum(1-e**2,0)**.45*(e<1))
    return y
def pot():
    T=Shape('plant_pot'); T.reach=.06
    clay=lambda p:mix(flatc(p,'b4683f'),flatc(p,'8e4a2c'),sm(.3,.75,noise3(p*V(7,26,7),2)))*(.84+.30*noise3(p*V(60,160,60),5))[:,None]*(.72+.28*sm(.0,.10,p[:,1]))[:,None]
    # thrown by hand: shallow furrows of the fingers, and not quite round
    def thrown(p,g): k=1+.006*np.sin(g*2+1)+.004*np.sin(g*3+p[:,1]*9); f=.0016*np.sin(p[:,1]*190+.5*np.sin(g)); r=np.hypot(p[:,0],p[:,2])+1e-6; return p*np.stack([k+f/r,np.ones(len(p)),k+f/r],1)
    T.add('clay',lathe([(0,.018)]+OUT+[(.250,.345),(.240,.350),(0,.350)],110,72,thrown),clay)
    # a fat rolled rim (painted_glaze takes twice the color, like every material that is all paint) with a lip inside, all of it glazed
    plum=lambda p:2*mix(flatc(p,'b45cb8'),flatc(p,'5cb0b2'),.85*sm(.50,.80,noise3(p*V(11,20,11),8)))*(.72+.5*noise3(p*24,9))[:,None]
    T.add('painted_glaze',shell([(.2500,.326),(.2600,.328),(.2700,.340),(.2785,.358),(.2800,.380),(.2785,.404),(.2700,.420),(.2580,.4250),(.2460,.4215),(.2385,.410),(.2360,.385),(.2370,.360),(.2440,.340)],64,80),plum)
    # the glaze that ran down: a skin over the pot, thickest at the end of every drop
    def run_(u,v): a=u*TAU; lo=glaze_low(np.array([a]))[0]; y=.336-(.336-lo)*v; t=.0044*math.sin(min(v*1.02,1)*PI*.5)**.4*(1-max(v-.90,0)/.10)**.5+.0035*math.exp(-((v-.86)/.10)**2)*(lo<.29)-.0010*(v>.985); r=wall(y)+t; return V(math.sin(a)*r,y,math.cos(a)*r)
    q=sheet(260,20,run_,(0,0,1)); d=(q.n[:,[0,2]]*q.v[:,[0,2]]).sum()
    if d<0: q.n=-q.n; q.f=q.f[:,::-1]
    T.add('painted_glaze',q,plum)
    # a belt of moons and stars pressed into the clay below
    for y in(.088,.158): T.add('clay',hoop(wall(y)+.001,.0036,80,.8),'c47a4c',(0,y,0))
    for i in range(14):
        a=(i+.5)*TAU/14; y=.123; r=wall(y)-.0006; R=rot(0,math.degrees(a))@rot(7); sh=crescent(.0200,26,cut=.80,off=.42) if i%2 else star(.0185,5,.48); T.add('clay',at(plate(sh,.0050,.0018),(math.sin(a)*r,y,math.cos(a)*r),R),'d08a58')
    # moss that came with the soil, near the rim
    g=np.random.default_rng(6)
    for i in range(20):
        a=g.uniform(.6,2.4)+(PI if i%3==0 else 0); r=g.uniform(.165,.222); s=g.uniform(.012,.026); T.add('leaf',ball(s,(1.2,.50,1.),14,8,lambda p:p*(1+.12*np.sin(p[:,:1]*420+i)*np.sin(p[:,2:]*390))),paint_('leaf','6f8a4a',.5,160,i,'4f6e3c'),(math.sin(a)*r,.404,math.cos(a)*r))
    for i in range(9):
        a=g.uniform(0,TAU); r=g.uniform(.12,.215); e=i; T.add('clay',ball(g.uniform(.007,.012),(1.25,.62,.95),18,12,lambda p,e=e:p*(1+.10*np.sin(p[:,:1]*260+e)+.07*np.sin(p[:,2:]*310+2*e))),('a89888','8a7c78','c0a890')[i%3],(math.sin(a)*r,.412,math.cos(a)*r),(0,g.uniform(0,360),0))
    place(S_,'Visual/Pot','plant_pot',['Visual/Rim'],at=(0,0,0))
    T=Shape('plant_saucer'); T.reach=.04
    T.add('clay',shell([(.02,.0005),(.190,.0005),(.214,.003),(.240,.014),(.258,.030),(.262,.0345),(.256,.0365),(.248,.033),(.232,.020),(.210,.0125),(.02,.0120)],60,72),lambda p:clay(p)*(.8+.35*sm(.01,.034,p[:,1]))[:,None])
    T.add('painted_glaze',hoop(.2575,.0046,80,.9),plum,(0,.0330,0)); place(S_,'Visual/Saucer','plant_saucer',at=(0,0,0))
def soil():
    T=Shape('plant_soil'); g=np.random.default_rng(2)
    def f(p,a): r=np.hypot(p[:,0],p[:,2]); q=np.stack([p[:,0]*30,0*r,p[:,2]*30],1); return p+np.stack([0*r,(.011*(noise3(q,1)-.5)+.006*(noise3(q*3.1,2)-.5)+.010*np.exp(-(r/.07)**2)-.010*sm(.17,.24,r))*(r<.235),0*r],1)
    T.put('wood_dark',lathe([(0,0)]+[(r,0) for r in np.linspace(.008,.241,30)],0,64,f),tint=lambda p:.70+.75*noise3(p*V(70,70,70),4))
    for i in range(70): a=g.uniform(0,TAU); r=.225*math.sqrt(g.uniform(.03,1)); s=g.uniform(.004,.0095); T.put('wood_dark',stone(V(1.3,.9,1.)*s*1.6,i+20,3,.5),(math.sin(a)*r,.001+g.uniform(-.001,.002)-.008*(r>.19),math.cos(a)*r),(g.uniform(-20,20),g.uniform(0,360),0),tint=g.uniform(.6,1.35))
    place(S_,'Visual/Soil','plant_soil',keep=True,at=(0,.418,0))
def bloom():
    L=Shape('plant_stalk',group='stalk'); gr=lambda p:mix(flatc(p,'5f8a4c'),flatc(p,'7a4a62'),.7*sm(.30,.52,p[:,1]))*(.82+.34*noise3(p*V(160,18,160),3))[:,None]
    way=[(0,-.010,0),(.004,.10,.004),(.014,.24,.004),(.012,.38,.000),(.002,.48,.010),(0,.518,.0205)]; W=spline(way,80); on=lambda t:W[int(t*80)]
    L.add('leaf',sweep(way,lambda t:circ(.0088-.0030*t+.0016*math.exp(-((t-.36)/.022)**2)+.0014*math.exp(-((t-.68)/.02)**2)+.0024*sm(.95,1.,t),14),70),gr)
    for t,a,l in((.36,40,.062),(.68,215,.046)): L.add('leaf',at(leafy(l,l*.42,.55,.30,.02,6,14),on(t)+V(0,-.002,0),rot(0,a)@rot(-62)),veins('5f8a4c','a8c07a',l*.42,l,6,2))
    place(S_,C_+'Stalk','plant_stalk')
    # two kinds of petal. Closed they stand around the heart like hands, open they lie like a water lily's
    for k,(ln,wd,hollow) in enumerate(((.142,.072,.026),(.122,.060,.024))):
        P_=Shape('plant_petal_%d'%k,group='petal_%d'%k)
        def f(u,v,ln=ln,wd=wd,h=hollow,k=k):
            s=v*2-1; o=math.sin(PI*min(1,.055+.945*u)**.86)**.72*(1-.10*u)*(1-.55*max(u-.86,0)/.14*abs(s)); w=wd/2*o*(1+.035*math.sin(u*19+k)*abs(s)); tip=.010*max(u-.80,0)/.20
            return V(w*math.sin(s*1.25)/math.sin(1.25),u*ln,h*math.sin(PI*u**.85)*(1-.10*s*s)-.016*s*s*o+tip*1.2+.0022*math.sin(u*23+s*4)*abs(s)**2)
        q=sheet(26,14,f,(0,0,1),True); u=lambda p:p[:,1]/ln
        def shade(p,wd=wd,ln=ln):
            t=p[:,1]/ln; s=np.abs(p[:,0])/(wd/2); fine=np.cos(np.arctan2(p[:,0],p[:,1]+.030)*74)*.07*sm(.05,.3,t); return np.clip(1.10-.50*sm(.42,.0,t)+.30*sm(.55,1.0,t)+.16*np.exp(-(s/.07)**2)*sm(1,.5,t)+fine+.14*(noise3(p*46,k)-.5)+.14*sm(.62,.95,s),.3,1.9)
        P_.put('lilac',q,tint=shade)
        for i in range(k,12,2): place(S_,C_+'Flower/Petals/Petal%s/Blade/Surface'%('' if i==0 else i+1),'plant_petal_%d'%k,keep=True)
    E=Shape('plant_heart',group='heart'); g=np.random.default_rng(5)
    E.add('amber',lathe([(0,-.010),(.013,-.008),(.0165,.000),(.0145,.0090),(.0085,.0145),(0,.0160)],30,32,lambda p,a:p*(1+.04*np.sin(a*9)*sm(0,.01,p[:,1]))[:,None]),paint_('amber','d99a3a',.5,300,2,'a86a24'))
    for i in range(26): a=i*2.4; r=.012*math.sqrt((i+.5)/26); E.add('amber',ball(.0021,(1,1,1),10,7),'f0c058',(math.sin(a)*r,.0158-.35*r,math.cos(a)*r))
    for i in range(15):
        a=i*TAU/15+g.uniform(-.1,.1); o=g.uniform(.020,.027); h=g.uniform(.030,.041); d=V(math.sin(a),0,math.cos(a)); E.add('cream',cord([d*.011+V(0,.004,0),d*(.013+.3*(o-.013))+V(0,h*.55,0),d*o+V(0,h,0)],.00085,10,6),'e8c8a0'); E.add('amber',ball(.0030,(.8,1.35,.8),12,8),'e0922e',tuple(d*(o+.0004)+V(0,h+.002,0)),(g.uniform(-30,30),0,g.uniform(-30,30)))
    place(S_,C_+'Flower/Heart','plant_heart',at=(0,.008,0))
    U=Shape('plant_cup',group='cup'); U.add('leaf',lathe([(0,-.018),(.0060,-.017),(.0110,-.010),(.0165,.000),(.0175,.007),(.013,.010),(0,.010)],40,30),paint_('leaf','6a9050',.4,120,3,'4c6e40'))
    for i in range(6): U.add('leaf',at(at(leafy(.046,.024,.50,.22,.02,6,12),(0,0,.012)),V(0,.001,0),rot(0,i*60+15)@rot(-14)),veins('6a9050','b0c888',.024,.046,5,i))
    place(S_,C_+'Flower/Cup','plant_cup',stay=True)
run('potted',pot,soil,bloom)
