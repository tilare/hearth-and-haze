# What is in the universe in a jar, one level below the other: a sun with six planets, and the third of them from close by,
# with a tower on it. Meters in the frame of the jar, each thing around its own middle; props/jar_universe.gd moves them.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from minikit import *
M='res://props/curiosities/jar_things.tres'; J='props/jar_universe'
def new(n,seen=True): H=Hero(n,group='j_'+n); H.reach=.012; return H,Site(H,M)
def lit(q,p): q.extra=p; return q           # 0 glows, .5 does not
def globe(r,f,c,seg=96,rings=56,extra=None):
    # a ball whose skin is moved by f(n) in shares of the radius
    p=ball(1.,(1,1,1),seg,rings); n=unit(p.v); d=1+f(n); e=.012; t1=unit(np.cross(n,V(.31,.9,.29)+0*n)); t2=np.cross(n,t1); g1=f(unit(n+t1*e))-f(unit(n-t1*e)); g2=f(unit(n+t2*e))-f(unit(n-t2*e))
    q=Piece(n*d[:,None]*r,unit(n-(t1*g1[:,None]+t2*g2[:,None])/(2*e)),p.f,None,(0,1,0),'skin'); q.extra=None if extra is None else extra(n); q.look=lambda v:np.minimum(c(unit(v)),1.97); 
    if q.extra is None: del q.extra
    return q
def fbm(n,s,seed): return noise3(n*s+9,seed)*.55+noise3(n*s*2.1+9,seed+1)*.29+noise3(n*s*4.3+9,seed+2)*.16
def craters(P):
    def f(n):
        h=0*n[:,0]
        for c,r,d in P: a=np.arccos(np.clip(n@unit(V(*c)),-1,1))/r; h=h+d*(-1.*sm(1.,.55,a)+.55*np.exp(-((a-1.06)/.16)**2))
        return h
    return f
def sun():
    H,S=new('jar_sun'); f=lambda n:.025*(fbm(n,5,3)-.5); b=globe(.0215,f,lambda n:mix(dy('f08a28')[None],dy('ffe29a',1.1)[None],sm(.30,.66,fbm(n,6,5))),80,48,lambda n:0*n[:,0]); S.add(b,b.look)
    # tongues of fire that stand out all around
    for i in range(26):
        y=1-2*(i+.5)/26; a=i*2.39996; d=V(math.sin(a)*math.sqrt(1-y*y),y,math.cos(a)*math.sqrt(1-y*y)); s=unit(np.cross(d,V(.2,1,.1))); l=.0052*(.6+.8*rnd(i)); q=cord([d*.0205,d*(.0215+l*.5)+s*l*.28,d*(.0215+l)-s*l*.10,d*(.0215+l*1.25)-s*l*.45],lambda t:.0024*(1-t)**.8+.0001,12,8); q.extra=np.zeros(len(q.v)); S.add(q,lambda p:mix(dy('ffd870')[None],dy('f07020')[None],sm(.021,.028,np.linalg.norm(p,axis=1))))
    place(J,'Visual/Jar/Things/System/Sun','jar_sun',stay=True)
def rnd(i): x=math.sin(i*127.1)*43758.5453; return x-math.floor(x)
def on(S,d,k): d=unit(V(*d)); return stand(d)
def planets():
    # 1: rock that has not cooled down
    H,S=new('jar_planet_0'); r=.0070; cr=lambda n:np.abs(fbm(n,3.4,11)-.5)*2; f=lambda n:.10*(fbm(n,4,2)-.5)-.07*sm(.075,.01,cr(n)); b=globe(r,f,lambda n:mix(np.minimum(np.outer(.6+.8*noise3(n*9,3),dy('5e4a4c')),1.97),mix(dy('ffb040')[None],dy('e0481c')[None],sm(.0,.05,cr(n))),sm(.065,.035,cr(n))),80,50,lambda n:.5*sm(.03,.07,cr(n))); S.add(b,b.look); place(J,'Visual/Jar/Things/System/Planet1','jar_planet_0',stay=True)
    # 2: moss, and mushrooms larger than its hills
    H,S=new('jar_planet_1'); r=.0088; f=lambda n:.09*(fbm(n,3,7)-.5); b=globe(r,f,lambda n:mix(dy('4f7a3a')[None],dy('a8b858')[None],sm(.3,.7,fbm(n,7,4))),80,50); S.add(b,b.look)
    for i,(d,k) in enumerate((((.1,1,.15),1.),((.75,.55,.4),.7),((-.6,.7,.3),.62),((.5,-.1,.9),.72),((-.75,-.1,.7),.85),((.2,-.8,.6),.6),((.9,-.4,-.1),.7),((-.4,.2,-.9),.9),((.4,.5,-.8),.7),((-.9,-.5,-.3),.6))):
        R=on(S,d,k); o=unit(V(*d))*r*.97; q=S.at(o,R,.0046*k); q.add(lathe([(0,-.1),(.17,-.1),(.13,.3),(.12,.75),(0,.8)],20,16),gr('f0e4cc','fff4e0',5)); q.add(lathe([(0,.62),(.42,.60),(.60,.66),(.58,.80),(.40,1.02),(.16,1.13),(0,1.15)],30,26),fl(('d0483c','e08a3c','c85a9a')[i%3]))
        for j in range(6): a=j*2.4; e=.16+.055*j; q.add(ball(.062,(1,.45,1),8,6),'fff4e0',(math.sin(a)*e,1.13-e*e*1.35,math.cos(a)*e))
    place(J,'Visual/Jar/Things/System/Planet2','jar_planet_1',stay=True)
    # 3: the one with the tower, from far away
    H,S=new('jar_planet_2'); r=.0108; b=globe(r,relief,skin_color,100,60); S.add(b,b.look); t=S.at((0,r*1.03,0),None,.0052); tower(t.__class__(H,M,t.pos,t.R,t.k,H,M)); place(J,'Visual/Jar/Things/System/Planet3','jar_planet_2',stay=True)
    for q in range(5): a=q*1.3; S.add(ball(.0026,(1.5,.5,1),12,8),'ffffff',(math.sin(a)*r*1.16*math.cos(q*.5-.8),r*1.16*math.sin(q*.5-.8),math.cos(a)*r*1.16*math.cos(q*.5-.8)),(0,math.degrees(a),0))
    # 4: a giant in stripes, with rings
    H,S=new('jar_planet_3'); r=.0150; band=lambda n:n[:,1]*5.2+.55*(fbm(n*V(1,3,1),3,6)-.5)*2
    def stripes(n): t=band(n); C=[dy(h) for h in('e8c89a','c88a5a','f0dcb8','b8685a','e0aa78','d8c0a8')]; i=np.floor(t).astype(int)%6; j=(i+1)%6; w=sm(.72,1.,t-np.floor(t)); c=mix(np.array(C)[i],np.array(C)[j],w); d=np.hypot((np.arctan2(n[:,0],n[:,2])-.5)*.8,(n[:,1]+.34)*2.2); return mix(c,dy('a8443a')[None],sm(.34,.22,d+.05*np.sin(d*40)))
    b=globe(r,lambda n:-.045*n[:,1]**2,stripes,110,80); S.add(b,b.look)
    for r0,r1,h in((.0175,.0190,'c8a888'),(.0193,.0207,'8a6a78'),(.0210,.0222,'e0c8a0')):
        q=lathe([(r0,-.00012),(r1,-.00012),(r1+.0001,0),(r1,.00012),(r0,.00012)],0,110); q=shell([(r0,-.00014),(r1,-.00014),(r1,.00014),(r0,.00014)],0,110); S.add(q,lambda p,h=h:np.minimum(np.outer(.7+.6*noise3(np.stack([np.hypot(p[:,0],p[:,2])*5200,0*p[:,0],0*p[:,0]],1),3),dy(h)),1.97))
    place(J,'Visual/Jar/Things/System/Planet4','jar_planet_3',stay=True)
    # 5: ice, with crystals growing out of it
    H,S=new('jar_planet_4'); r=.0086; f=lambda n:.05*(np.floor(fbm(n,3.2,8)*7)/7-.4)
    b=globe(r,f,lambda n:mix(dy('7ab8d8')[None],dy('eafaff')[None],sm(.3,.7,fbm(n,6,9))),80,50); S.add(b,b.look)
    for i in range(16): y=1-2*(i+.5)/16; a=i*2.39996+1; d=V(math.sin(a)*math.sqrt(1-y*y),y,math.cos(a)*math.sqrt(1-y*y)); h=.0022+.0030*rnd(i+3); w=h*.24; q=S.at(d*r*.95,on(S,d+.25*V(rnd(i)-.5,rnd(i+9)-.5,.0),1),1.); q.add(at(lathe([(0,0),(w,0),(w*1.1,h*.7),(w*.55,h*.88),(0,h)],0,6),(0,0,0)),lambda p,h=h:mix(dy('4a98c8')[None],dy('f0fcff')[None],sm(0,h,p[:,1])))
    place(J,'Visual/Jar/Things/System/Planet5','jar_planet_4',stay=True)
    # 6: an old one that everything has hit
    H,S=new('jar_planet_5'); r=.0078; P=[((.3,.4,1),.42,.07),((-.7,.1,.7),.30,.06),((.8,-.3,.4),.34,.06),((0,-.7,.7),.30,.05),((-.2,.9,.2),.36,.06),((.6,.7,-.2),.24,.05),((-.6,-.5,-.4),.4,.07),((.2,.1,-1),.45,.07),((.9,.2,-.5),.26,.05),((-.9,.4,-.2),.28,.05),((-.25,-.15,1),.20,.05)]; cf=craters(P); f=lambda n:cf(n)+.05*(fbm(n,4,5)-.5)
    b=globe(r,f,lambda n:np.minimum(mix(dy('6a5a88')[None],dy('b8a4c8')[None],sm(-.05,.05,cf(n)+.05*(fbm(n,8,3)-.5))),1.97),110,70); S.add(b,b.look); place(J,'Visual/Jar/Things/System/Planet6','jar_planet_5',stay=True)
    H,S=new('jar_moon'); cf2=craters([((.3,.3,1),.5,.09),((-.7,.3,.5),.36,.08),((.4,-.7,.5),.4,.08),((0,.2,-1),.6,.08)]); b=globe(.0062,lambda n:cf2(n)+.03*(fbm(n,5,2)-.5),lambda n:mix(dy('8a8698')[None],dy('e4deda')[None],sm(-.05,.05,cf2(n))),70,44); S.add(b,b.look); place(J,'Visual/Jar/Things/World/Moon','jar_moon',stay=True)
    H,S=new('jar_orbits')
    for r in ORBITS: q=hoop(r,.00020,180,1.,5); q.extra=np.zeros(len(q.v)); S.add(q,fl('5a5aa8',.55))
    place(J,'Visual/Jar/Things/System/Orbits','jar_orbits',stay=True)
ORBITS=(.036,.052,.073,.106,.133,.148)
# ---- the small world. North is up, and the tower stands on it
R=.078
def height(n):
    # 0 is the sea; land rises to .1 of the radius
    a=np.arccos(np.clip(n[:,1],-1,1)); h=fbm(n,1.75,21)-.505+.30*np.exp(-(a/.50)**2)-.10*np.exp(-((a-.95)/.25)**2)*.6
    return h
def peaks(n):
    h=height(n); r=1-np.abs(noise3(n*4.2+3,31)-.5)*2; r2=1-np.abs(noise3(n*9.+3,32)-.5)*2; w=sm(.09,.20,h)*sm(.40,.62,np.arccos(np.clip(n[:,1],-1,1))); return w*(.65*r**3+.35*r2**2*r)
def relief(n):
    h=height(n); land=sm(-.012,.045,h); return -.012+land*(.020+.035*np.clip(h,0,.3))+.125*peaks(n)
def skin_color(n):
    h=height(n)+.018*(noise3(n*26,4)-.5); k=peaks(n); f=noise3(n*7,14); N=len(n)
    sea=mix(dy('1f4f8c')[None],dy('3a8ab8')[None],sm(-.16,-.02,h)); sea=mix(sea,dy('8ad0cc')[None],sm(-.026,-.010,h)*.8); sea=sea*(.9+.2*noise3(n*V(12,46,12),9))[:,None]
    land=mix(dy('5f8f42')[None],dy('9aa850')[None],sm(.35,.65,f)); land=mix(land,dy('3f7044')[None],sm(.56,.66,noise3(n*5+2,17))*.85); land=mix(land,dy('e0cc90')[None],sm(.022,.006,h)); land=mix(land,np.outer(.75+.5*noise3(n*30,6),dy('8c7f88')),sm(.10,.24,k)); land=mix(land,dy('f4f6ff')[None],sm(.36,.46,k+.08*(noise3(n*22,7)-.5)))
    c=mix(sea,land,sm(-.004,.004,h)); a=np.arccos(np.clip(-n[:,1],-1,1)); return np.minimum(mix(c,dy('eef4ff')[None],sm(.62,.50,a+.10*(noise3(n*9,8)-.5))),1.97)
def world():
    H,S=new('jar_world'); L=Hero('jar_world_lights',group='j_jar_world_l'); S.L=L; S.lmat=M
    b=globe(R,relief,skin_color,300,170); S.add(b,b.look); one=lambda d:R*(1+float(relief(unit(V(*d))[None])[0])); rng=np.random.default_rng(12)
    def spot(d,k,turn=0.,sink=0.): d=unit(V(*d)); return S.at(d*(one(d)-sink),stand(d)@rot(0,turn,0),k)
    tower(spot((0,1,0),.036,0,.0008))
    # woods, the darker the ground the thicker
    n=0; P=[]; T=0
    while n<330 and T<20000:
        T+=1; d=unit(rng.normal(size=3)); q=d[None]; h=float(height(q)[0]); k=float(peaks(q)[0]); a=math.acos(d[1])
        if h<.020 or k>.17 or a<.17 or a>2.4 or any(np.linalg.norm(d-e)<.040 for e in P[-60:]): continue
        wood=float(noise3(q*5+2,17)[0])
        if rng.random()>(.10+1.5*max(wood-.46,0)*4): continue
        P.append(d); n+=1; s=spot(d,rng.uniform(.0050,.0082),rng.uniform(0,360),.0002)
        if rng.random()<.62 or k>.04: pine_far(s,n)
        else: tree_far(s,n)
    # a few villages, a lighthouse, sails
    V_=[]; T=0
    while len(V_)<15 and T<9000:
        T+=1; d=unit(rng.normal(size=3)*V(1,.6,1)+(V(0,.25,0))) if len(V_)%5==0 else unit(V_[len(V_)//5*5]+rng.normal(size=3)*.085)
        q=d[None]; h=float(height(q)[0])
        if .016<h<.10 and float(peaks(q)[0])<.05 and math.acos(d[1])>.34 and all(np.linalg.norm(d-e)>.10 for e in V_): V_.append(d)
    for i,d in enumerate(V_): cottage(spot(d,.0074,rng.uniform(0,360),.0003),(('8a3f34','b5604a'),('5a4a80','8068a8'),('a87434','d09a4c'))[i%3],'f0e0bc',i,ivy=False)
    c=0; T=0
    while c<7 and T<4000:
        T+=1; d=unit(rng.normal(size=3)); 
        if float(height(d[None])[0])>-.06 or abs(d[1])>.6: continue
        c+=1; s=S.at(d*R*.990,stand(d)@rot(0,rng.uniform(0,360),0),.0062); s.add(skin(both(.02,ell((0,.12,0),(.50,.24,.20)),lambda p:p[:,1]-.16-.5*p[:,0]**2),(-.6,-.2,-.3),(.6,.4,.3),.06),gr('6a4028','8f5c38',5)); s.add(cord([(0,.1,0),(0,1.05,0)],.028,4,7),WOOD_)
        s.add(sheet(8,8,lambda u,v:V(.05+.20*math.sin(u*PI)*math.sin(v*PI*.8+.3),1.0-.78*v,(u-.5)*(.45+.35*v)),(1,0,0),True),'f6ead0')
    T=0
    while T<4000:
        T+=1; d=unit(rng.normal(size=3)*V(1,.5,1)+V(0,.2,.5)); h=float(height(d[None])[0])
        if .004<h<.014: break
    s=spot(d,.0125,0,.0003); s.add(lathe([(0,0),(.20,0),(.17,.1),(.12,.85),(.18,.88),(.18,.93),(0,.93)],0,20),lambda p:np.where((np.floor(p[:,1]*5)%2>0)[:,None],dy('c0483c')[None],dy('f4e8d4')[None])); s.light(ball(.085,(1,1.1,1),10,8),(0,1.0,0)); s.add(lathe([(0,1.08),(.16,1.08),(.02,1.28),(0,1.29)],0,14),'8a3a34')
    # somebody in the southern sea
    T=0
    while T<4000:
        T+=1; d=unit(rng.normal(size=3)*V(1,.3,1)+V(0,-.35,.4)); 
        if float(height(d[None])[0])<-.10: break
    s=S.at(d*R*.985,stand(d)@rot(0,60,0),.013)
    for i in range(3): s.add(skin(both(.03,lambda p,i=i:np.abs(np.hypot(p[:,0]-(i-1)*.62,p[:,1])-.24)*1.-(.105-.018*i)+np.abs(p[:,2])*.55,lambda p:-p[:,1]),(-1.1,-.1,-.3),(1.1,.5,.3),.05),gr('3f7a6a','8ab88a',6,i))
    s.add(skin(join(.06,cap((-1.12,-.1,0),(-1.16,.42,0),.12,.10),ell((-1.27,.50,0),(.20,.12,.12))),(-1.6,-.2,-.3),(-.9,.75,.3),.04),gr('3f7a6a','8ab88a',6,8)); [s.add(ball(.034,(1,1,1),8,6),'101018',(-1.31,.56,z*.10)) for z in(-1,1)]
    place(J,'Visual/Jar/Things/World/Globe','jar_world',stay=True); place(J,'Visual/Jar/Things/World/Globe/Lights','jar_world_lights',stay=True)
    H,S=new('jar_clouds')
    for i in range(11):
        y=[.15,-.25,.45,-.55,.30,-.05,.55,-.40,.05,-.70,.36][i]; a=i*2.39996; d=V(math.sin(a)*math.sqrt(1-y*y),y,math.cos(a)*math.sqrt(1-y*y)); s=S.at(d*R*1.185,stand(d)@rot(0,i*50,0),.0125*(.75+.6*rnd(i+1))); r2=np.random.default_rng(i); f=join(.10,*[ell(((j-2)*.40,.05*math.sin(j*2+i),r2.uniform(-.2,.2)),(r2.uniform(.26,.42),r2.uniform(.16,.25),r2.uniform(.24,.38))) for j in range(5)]); s.add(skin(push(f,lambda p,i=i:.10*(noise3(p*5,i)-.5)),(-1.5,-.5,-.9),(1.5,.6,.9),.075),lambda p:mix(dy('b8c4e0')[None],dy('ffffff')[None],sm(-.25,.2,p[:,1])))
    place(J,'Visual/Jar/Things/World/Clouds','jar_clouds',stay=True)
def pine_far(S,i): 
    for j in range(3): S.add(lathe([(0,0),(.34-.08*j,0),(.36-.08*j,.03),(.12,.30),(.004,.46),(0,.46)],0,9),lambda p:mix(dy('2c5a40',.9)[None],dy('5a9060',1.1)[None],sm(0,.45,p[:,1])),(0,.10+.24*j,0),(0,j*20+i*13,0))
def tree_far(S,i): S.add(cord([(0,-.1,0),(0,.45,0)],.06,3,6),WOOD_); [S.add(ball(.25,(1,.85,1),10,7),lambda p:mix(dy('4f7a35',.8)[None],dy(('9ab850','c89a48','86a848')[i%3],1.1)[None],sm(-.22,.22,p[:,1])),(math.sin(a)*.17,.58+.13*(j==0),math.cos(a)*.17)) for j,a in enumerate((0,2.1,4.2))]
run('jar',sun,planets,world)
