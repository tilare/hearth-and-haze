# The niche behind the pondering orb: a carved stone arch in the wall, painted inside as a night sky, with gilded
# stars and candles on its ledge. In the frame of the node Structure/OrbNiche of room/tower_room.tscn: +Z into the room,
# the face of the wall at z 0. The hole is NicheCut2 in the Shell there (dev/niche95.py): W, TOP and LEDGE stand in both.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
W,SP,LEDGE,DEEP=.60,1.84,.50,.25; TOP=SP+W
def back(x,y):
    # how far behind the wall the painted face is
    r=np.clip((np.asarray(x)**2+np.maximum(np.asarray(y)-SP,0)**2)/W**2,0,1); return -DEEP*np.sqrt(1-r)
def inward(x,y):
    e=1e-3; k=.985; f=lambda a,b:float(back(np.clip(a,-W*k,W*k),b)); return unit(V(-(f(x+e,y)-f(x-e,y))/(2*e),-(f(x,y+e)-f(x,y-e))/(2*e),1))
def sky(p):
    x,y,z=p.T; h=np.clip((y-LEDGE)/(TOP-LEDGE),0,1); q=np.stack([x,y,z*0],1)
    c=mix(flatc(p,'7a4a94'),flatc(p,'3a3f9c'),sm(.02,.38,h+.10*(noise3(q*4,1)-.5))); c=mix(c,flatc(p,'1c2a78'),sm(.35,.95,h+.12*(noise3(q*5,2)-.5))); c=mix(c,flatc(p,'d08a6a'),sm(.17,.0,h)*.75)
    # brushwork: broad strokes that follow the arch
    a=np.arctan2(x,np.maximum(y-1.2,.05)); r=np.hypot(x,y-1.2); s=noise3(np.stack([a*3.2,r*34,0*r],1),4); c=c*(.84+.34*s)[:,None]
    # the river of the sky, from low left to high right
    d=(x*.80-(y-1.72)*.60); band=np.exp(-(d/.15)**2)*(.35+.9*noise3(q*7,6)*noise3(q*19,7)*1.6); c=mix(c,flatc(p,'9a8fd8'),np.clip(band*.75,0,.8)); c=mix(c,flatc(p,'d9c4e8'),sm(.60,.80,noise3(q*64,8))*np.exp(-(d/.11)**2)*.7)
    # hills along the ledge, one behind the other, and a tower on one of them
    for i,(b,am,co) in enumerate(((.300,.10,'8a62a0'),(.200,.085,'4a3f86'),(.105,.06,'1e1c48'))):
        g=x*(5+i*2.3)+i*2.1; top=LEDGE+b+am*(np.abs(np.sin(g))*.62+.38*np.abs(np.sin(g*2.3+1)))*(.7+.5*noise3(q*V(3,0,0),i+20)); c=mix(c,flatc(p,co)*(.85+.3*noise3(q*40,i+9))[:,None],sm(.0045,-.0045,y-top))
        if i==1:
            tx=.37; ty=LEDGE+.262; w=.021; t=np.maximum(np.abs(x-tx)-w,np.abs(y-ty-.045)-.058); roof=np.maximum(np.abs(x-tx-.10*np.clip(y-ty-.10,0,1))-(.036-(y-ty-.10)*.44),-(y-ty-.10)); c=mix(c,flatc(p,'2c2658'),sm(.003,-.003,np.minimum(t,roof))); c=mix(c,flatc(p,'ffcf70'),sm(.003,-.002,np.hypot((x-tx)*1.4,y-ty-.062)-.0085))
    return c*.62*(1-.30*sm(.80,1.,(x*x+np.maximum(y-SP,0)**2)/W**2))[:,None]
def bent(p,R0):
    # a stone from flat to its place in the arch: x becomes the angle
    r=R0+p.v[:,1]; a=p.v[:,0]/R0; s,c=np.sin(a),np.cos(a); f=lambda v,o:np.stack([v[:,0]*c+v[:,1]*s,-v[:,0]*s+v[:,1]*c,v[:,2]],1); q=Piece(np.stack([s*r,c*r,p.v[:,2]],1),f(p.n,0),p.f,p.wear,p.axis,p.kind); return q
def rock(h,h2,seed): return lambda p:mix(flatc(p,h),flatc(p,h2),sm(.25,.75,noise3(p*9,seed)))*(.84+.30*noise3(p*38,seed+3))[:,None]*(1-.35*sm(.72,.80,noise3(p*70,seed+5)))[:,None]
ROCK=(('7d7488','a59bac'),('867b8a','b0a4ae'),('72697f','978ea4'),('8d8288','b8aaa8'))
def niche():
    T=Shape('orb_niche_sky'); T.reach=.10; S=Shape('orb_niche'); S.reach=.12
    T.add('cream',sheet(130,120,lambda u,v:(lambda x,y:V(x,y,float(back(x,y))))(-W*math.cos(u*PI),LEDGE-.01+(SP-LEDGE+.01)*v),(0,0,1)),sky)
    def dome(u,v): a=(u-.5)*PI; r=W*math.sin(v*PI/2); x,y=math.sin(a)*r,SP+math.cos(a)*r; return V(x,y,-DEEP*math.cos(v*PI/2))
    T.add('cream',sheet(130,60,dome,(0,0,1)),sky)
    # gilding. Everything lies on the painted face
    def put(sh,x,y,roll=0,h='dcae4e',up=.0015): S.add('gilt',at(sh,V(x,y,float(back(x,y)))+inward(x,y)*up,aim(inward(x,y),roll)),h)
    def line(P,r,h='c89a42'): S.add('gilt',cord([V(x,y,float(back(x,y)))+inward(x,y)*.001 for x,y in P],r,len(P)*2,6),h)
    C=(0,1.33); phases=[]
    for i in range(9):
        a=math.radians(-104+26*i); x,y=C[0]+math.sin(a)*.445,C[1]+.27+math.cos(a)*.445*1.02; k=abs(i-4); phases.append((x,y)); r=(.060,.043,.039,.034,.029)[k]
        if k==0:
            put(plate(disc(r,48),.006,.002),x,y,0,'f0cf82'); put(plate(star(r*1.55,16,.70),.003,.001),x,y,0,'c8923a')
            S.add('gilt',at(ball(.0052,(1,1.1,.6),12,8),V(x-.020,y+.012,float(back(x,y))+.0088)),'8a5a24'); S.add('gilt',at(ball(.0052,(1,1.1,.6),12,8),V(x+.020,y+.012,float(back(x,y))+.0088)),'8a5a24'); S.add('gilt',cord([(x-.024,y-.012,float(back(x,y))+.0085),(x,y-.026,float(back(x,y))+.0088),(x+.024,y-.012,float(back(x,y))+.0085)],.0022,14,8),'8a5a24')
        elif k==4: S.add('gilt',at(ring_z(r,.0024,40,.7),V(x,y,float(back(x,y)))+inward(x,y)*.002,aim(inward(x,y))),'dcae4e')
        else: put(plate(crescent(r,32,(.80,.92,.99,1.)[k],(.42,.62,.42,.42)[k] if k!=1 else .95),.005,.0016),x,y,(0 if i>4 else 180),'e6bd62')
    # rays around the place where the orb is seen
    for i in range(32):
        a=i/32*TAU; r0,r1=.262,(.335 if i%4==0 else .300 if i%2==0 else .285); P=[(C[0]+math.sin(a)*r,C[1]-.33+math.cos(a)*r) for r in(r0,(r0+r1)/2,r1)]; line(P,(lambda t,i=i:(.0044 if i%4==0 else .0028)*(1-.85*t)),'d8a848')
    line([(C[0]+math.sin(a)*.250,C[1]-.33+math.cos(a)*.250) for a in np.linspace(0,TAU,60)],.0026)
    # figures nobody has names for, joined by thin lines, and loose stars between them
    P=[]; FIG=(((-.47,1.96),(-.36,2.03),(-.27,2.12),(-.16,2.10)),((.20,2.26),(.31,2.15),(.29,2.03),(.41,1.97),(.45,1.85)),((-.50,1.18),(-.43,1.05),(-.48,.95),(-.38,.99)),((.40,1.30),(.50,1.22),(.44,1.10),(.52,1.03)))
    for f in FIG:
        for a,b in zip(f[:-1],f[1:]): a_,b_=np.array(a),np.array(b); d=unit(b_-a_)*.020; line([tuple(a_+d+(b_-a_-2*d)*t) for t in np.linspace(0,1,5)],.0013,'a88a5a')
        for i,(x,y) in enumerate(f): put(plate(star(.019 if i%2 else .014,5,.44),.0035,.001),x,y,i*23); P.append((x,y))
    rng=np.random.default_rng(95); n=0
    while n<78:
        x,y=rng.uniform(-.56,.56),rng.uniform(LEDGE+.40,TOP-.05)
        if math.hypot(x,max(y-SP,0))>.555 or any(math.hypot(x-a,y-b)<.047 for a,b in P) or any(math.hypot(x-a,y-b)<.085 for a,b in phases) or math.hypot(x,y-C[1]+.33)<.35: continue
        P.append((x,y)); n+=1; s=rng.uniform(.0055,.0135)
        if s<.0085: S.add('gilt',at(ball(s*.42,(1,1,.55),10,7),V(x,y,float(back(x,y)))+inward(x,y)*.001),'f0d896')
        else: put(plate(star(s,4 if rng.random()<.35 else 5,.36),.003,.0009),x,y,rng.uniform(0,72),'e4b859')
    # ---- stone around it
    rng=np.random.default_rng(7); k=0
    for s in(-1,1):
        y=LEDGE+.10; hs=(.235,.27,.225,.25,.245)
        for i,h in enumerate(hs):
            w=.225 if i%2==0 else .180; S.add('stone',stone((w,h-.010,.21),int(20+i*3+s),9,.34,.55),rock(*ROCK[(i+(s>0))%4],i*2+s+3),(s*(W+.036+w/2),y+h/2,-.020+.004*math.sin(i*4))); y+=h
    print('SPRING',y,SP)
    n=11; st=PI/n
    for i in range(n):
        if i==n//2: continue
        a=-PI/2+(i+.5)*st; p=stone((st*(W+.05)-.008,.205 if i%2 else .235,.21),60+i,9,.32,.55); p.v=p.v+V(0,(.205 if i%2 else .235)/2+.036-.05,0); q=bent(p,W+.05); S.add('stone',at(q,(0,SP,-.018),rot(0,0,-math.degrees(a))),rock(*ROCK[(i*3)%4],i+11))
    # the keystone, with a moon over the edge of everything
    p=stone((st*(W+.05)+.035,.330,.25),91,11,.30,.45); p.v=p.v*np.stack([1+.55*p.v[:,1],1+0*p.v[:,0],1+0*p.v[:,0]],1); S.add('stone',at(p,(0,SP+W+.036+.150,-.004)),rock('8d8288','c0b2b0',5))
    S.add('gilt',at(plate(crescent(.072,44),.016,.005),(-.014,SP+W+.205,.118),(0,0,0)),'e6bd62'); S.add('gilt',at(plate(star(.026,5,.45),.012,.003),(.040,SP+W+.205,.118)),'e6bd62')
    # two slim twisted columns, and the roll that goes on over the arch
    for s in(-1,1):
        tw=lambda q,g,s=s:np.stack([q[:,0]*(1+.13*np.cos(4*g+s*q[:,1]*46)),q[:,1],q[:,2]*(1+.13*np.cos(4*g+s*q[:,1]*46))],1); c=(s*(W+.008),0,.060)
        S.add('stone_light',lathe([(.032,y) for y in np.linspace(LEDGE+.17,SP-.085,260)],0,48,tw),rock('9a8f9c','c8bcc2',8),c)
        S.add('stone_light',lathe([(0,LEDGE+.098),(.056,LEDGE+.098),(.058,LEDGE+.112),(.050,LEDGE+.122),(.044,LEDGE+.130),(.052,LEDGE+.143),(.048,LEDGE+.158),(.036,LEDGE+.168),(.030,LEDGE+.180),(0,LEDGE+.18)],50,36),rock('9a8f9c','c8bcc2',9),c); S.add('brass',hoop(.0355,.0065,36),'d6a040',(c[0],LEDGE+.176,c[2])); S.add('brass',hoop(.0355,.0065,36),'d6a040',(c[0],SP-.092,c[2]))
        S.add('stone_light',lathe([(0,SP-.090),(.033,SP-.088),(.036,SP-.070),(.052,SP-.040),(.064,SP-.022),(.066,SP-.006),(.060,SP+.006),(0,SP+.006)],50,40),rock('9a8f9c','c8bcc2',10),c)
        for i in range(8):      # leaves on the capital
            a=(i+.5)/8*TAU; d=V(math.sin(a),0,math.cos(a)); L=at(leafy(.068,.034,1.25,.25),(0,0,0),rot(-90)); S.add('stone_light',at(L,V(c[0],SP-.086,c[2])+d*.035,rot(0,math.degrees(a)+180)),rock('a89ca6','d2c6c8',i))
    g=lambda t:V(-math.cos(t*PI)*(W+.008),SP+.006+math.sin(t*PI)*(W+.008),.060); S.add('stone_light',cord([g(t) for t in np.linspace(0,1,40)],.036,120,18),rock('9a8f9c','c8bcc2',12)); S.add('gilt',cord([g(t)*V(.948,1,1)+V(0,-SP*0-.031*math.sin(t*PI),-.012) for t in np.linspace(0,1,40)],.0085,120,10),'d8a848')
    # reveal between columns and the painted face
    S.add('stone_dark',sheet(90,3,lambda u,v:(lambda a:V(-math.cos(a)*W*1.004,SP+math.sin(a)*W*1.004,.06-.075*v))(u*PI),(0,-1,0),True),rock('5a5268','7a7088',2))
    for s in(-1,1): S.add('stone_dark',sheet(24,3,lambda u,v:V(s*W*1.004,LEDGE+(SP-LEDGE)*u,.06-.075*v),(-s,0,0),True),rock('5a5268','7a7088',2))
    # the ledge, on two carved brackets, over a panel with the moon in it
    S.add('stone_light',stone((1.80,.095,.52),33,14,.42,.35),rock('9a8f98','c6b8b6',21),(0,LEDGE+.052,-.045)); S.add('stone',stone((1.66,.050,.40),34,12,.5,.3),rock(*ROCK[0],22),(0,LEDGE-.010,-.045))
    for i,(x,w) in enumerate(((-.655,.27),(-.33,.36),(.33,.36),(.655,.27))): S.add('stone',stone((w,.40,.20),40+i,10,.24,.45),rock(*ROCK[i],30+i),(x,.265,-.050))
    S.add('stone_dark',stone((.30,.40,.18),47,10,.24,.3),rock('5e566c','7e748c',36),(0,.265,-.050)); S.add('gilt',at(plate(star(.082,8,.52),.010,.003),(0,.275,.040)),'c8953c'); S.add('gilt',at(plate(disc(.036,40),.008,.003),(0,.275,.048)),'ecc878')
    S.add('stone_dark',stone((1.72,.090,.30),48,14,.4,.35),rock('5e566c','867c92',37),(0,.040,-.050))
    for s in(-1,1):
        b=[(0,0),(.10,0),(.112,-.030),(.090,-.070),(.050,-.100),(.034,-.150),(.030,-.190),(0,-.200)]; S.add('stone_light',at(plate([(-z,y) for z,y in b][::-1],.075,.010),(s*.655-.0375,LEDGE-.030,.048),(0,90,0)),rock('9a8f98','c6b8b6',50+s))
    # candles that have been here for a while
    for i,(x,z,h,r) in enumerate(((-.505,.075,.150,.028),(-.415,.110,.085,.032),(-.425,.005,.215,.026),(.440,.020,.180,.028),(.510,.090,.100,.031))):
        y=LEDGE+.096
        def melt(q,a,h=h,i=i,r=r): f=1+.07*np.sin(a*3+i*2)+.05*np.sin(a*5+i); up=sm(h*.55,h,q[:,1]); return np.stack([q[:,0]*f,q[:,1]-up*.010*(1+np.sin(a*2+i)),q[:,2]*f],1)
        S.add('wax',lathe([(0,0),(r*1.75,0),(r*1.80,.006),(r*1.45,.012),(r*1.12,.022),(r,.045),(r*.97,h*.6),(r*.98,h-.012),(r*.86,h),(r*.62,h-.002),(r*.40,h-.010),(0,h-.012)],48,34,melt),lambda p,h=h:mix(flatc(p,'c89a5e'),flatc(p,'f6e6c0'),sm(-.1,.9,(p[:,1]-LEDGE-.09)/h)),(x,y,z))
        for j in range(4): a=j*1.7+i; l=h*(.25+.18*((j*7+i*3)%4)); d=V(math.sin(a),0,math.cos(a)); S.add('wax',cord([V(x,y+h-.010,z)+d*r*.93,V(x,y+h-l*.5,z)+d*r*1.03,V(x,y+h-l,z)+d*r*1.06],lambda t:.0040+.0030*sm(.6,1,t)*(1-sm(.93,1,t)),14,8),'f0dcae')
        S.add('ink',cord([(x,y+h-.014,z),(x+.001,y+h+.002,z),(x+.003,y+h+.010,z)],.0016,6,6),'2a2020'); print('CANDLE',[round(v,4) for v in(x,y+h+.002,z)])
    R_='room/tower_room'; place(R_,'Structure/OrbNiche/Sky','orb_niche_sky',stay=True); place(R_,'Structure/OrbNiche/Stone','orb_niche',stay=True)
run('niche',niche)
