# The ceiling of the tower: boards between the rafters, painted as a night sky above the collar beams, and three
# dormers one can see out of. The dormers are the same ones as outside (roof() in make_tower.py) and as the cuts
# DormerCut1 to 3 in the Roof of room/tower_room.tscn: ANGLES and the measures below stand in all three places.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
R_='room/tower_room'; ANGLES=(-60,60,180); W,LOW,EAVE,RIDGE=.45,5.17,6.12,6.52; FRONT=5.54
rl=lambda y:5.75*(10.35-np.asarray(y,float))/6.3*.9914-.030      # the face of the boards; the cone of the Roof is behind it
IN=lambda g:unit(V(-math.sin(g)*.7399,-.6727,math.cos(g)*.7399))
DY=.1776; Y0=LOW-6*DY; COLLAR=6.98
def width(y): return 0. if y<LOW-1e-4 or y>RIDGE else W if y<=EAVE else W*(RIDGE-y)/(RIDGE-EAVE)
WOODS=(('6e4a34','a87850'),('7a5238','b4845a'),('644230','9a6e4a'),('80583c','bc8c60')); SKY=('2a46cc','5a7cf6')
def ceiling():
    T=Shape('ceiling_boards'); T.reach=.12; rng=np.random.default_rng(91)
    def board(y0,y1,g0,g1,seed,sky,k):
        # g0 and g1: angles at its ends, each a function of the height
        w=abs(g1(y0)-g0(y0))*float(rl(y0)); nu=max(2,int(w/.12)); lift=rng.uniform(0,.007); skew=rng.uniform(-.004,.004)
        def f(u,v):
            y=y0+(y1-y0)*(.012+.976*v); g=g0(y)+(g1(y)-g0(y))*u; e=.017*(1-abs(2*v-1)**11)*(1-(abs(2*u-1)**60)*.8)+lift+skew*(u-.5); r=float(rl(y)); return V(math.sin(g)*r,y,-math.cos(g)*r)+IN(g)*(e-.014)
        gm=(g0((y0+y1)/2)+g1((y0+y1)/2))/2; q=sheet(nu,6,f,tuple(IN(gm))); q.axis=V(math.cos(gm),0,math.sin(gm)); a,b=WOODS[int(rng.integers(4))]; j=rng.uniform(.84,1.12)*k
        def look(p):
            g=np.arctan2(p[:,0],-p[:,2]); s=np.hypot(p[:,0],p[:,2])*g; t=np.stack([s*.9,p[:,1]*17,0*s],1); n=noise3(t+V(seed*3.1,seed,0),seed); c=mix(flatc(p,a),flatc(p,b),sm(.2,.8,n))*(.86+.28*noise3(np.stack([s*2.2,p[:,1]*60,0*s],1),seed+4))[:,None]
            v=np.clip((p[:,1]-y0)/(y1-y0),0,1); c=c*(1-.55*np.abs(2*v-1)**9)[:,None]
            if sky>0:
                paint=mix(flatc(p,SKY[0]),flatc(p,SKY[1]),sm(.25,.8,noise3(p*1.7,8)))*(.90+.2*n)[:,None]; bare=sm(.74,.80,noise3(np.stack([s*2.6,p[:,1]*9,0*s],1),seed+9))*.5; bare=np.maximum(bare,.45*np.abs(2*v-1)**20); c=mix(c,paint,sky*(1-bare))
            return c*j
        T.add('cream' if sky>.5 else 'wood_light',q,look)
    y=Y0; n=0
    while y<9.86:
        y1=min(y+DY,9.95); mid=(y+y1)/2; sky=float(sm(COLLAR-.02,COLLAR+.02,mid)); 
        for i in range(12):
            a=i*30; g=math.radians(a); h=math.radians(15); end=lambda s:(lambda q:g+s*h)
            a_=a if a<=180 else a-360; own=a_ in ANGLES or (a_==180 and 180 in ANGLES)
            if own and y1>LOW+1e-3 and y<RIDGE: 
                for s in(-1,1): e=lambda q,s=s:g+s*math.asin(min(width(max(q,LOW))/float(rl(q)),1)) if q<RIDGE else g; board(y,y1,(end(-1) if s<0 else e),(e if s<0 else end(1)),n*7+i+s,sky,1.); 
            elif i%2==n%2 and rl(mid)>1.6:       # a joint somewhere in the bay
                c=g+rng.uniform(-.13,.13); board(y,y1,end(-1),lambda q,c=c:c,n*7+i,sky,1.); board(y,y1,lambda q,c=c:c,end(1),n*7+i+40,sky,1.)
            else: board(y,y1,end(-1),end(1),n*7+i,sky,1.)
        y=y1; n+=1
    # gilded stars on the painted part, the moon in one bay and the sun in the one across; none behind a rafter
    put=lambda sh,a,y,roll,h='d9ab4c':T.add('gilt',at(sh,V(math.sin(a)*float(rl(y)),y,-math.cos(a)*float(rl(y)))+IN(a)*.012,aim(IN(a),roll)),h)
    P=[]; tries=0; big=[(math.radians(330),8.02),(math.radians(150),8.02)]
    while len(P)<66 and tries<6000:
        tries+=1; y=rng.uniform(7.16,9.45); i=int(rng.integers(12)); r=float(rl(y)); room=math.radians(15)-.17/r
        if room<.02 or rng.uniform()>r/3.: continue
        a=math.radians(30*i)+rng.uniform(-room,room); q=V(math.sin(a)*r,y,-math.cos(a)*r)
        if any(np.linalg.norm(q-o)<.26 for o in P) or any(np.linalg.norm(q-V(math.sin(b)*float(rl(z)),z,-math.cos(b)*float(rl(z))))<.40 for b,z in big): continue
        P.append(q); k=rng.uniform(); s=.036+.034*k*k
        if k>.86: put(plate(star(.095,8,.42),.008,.002),a,y,rng.uniform(0,40))
        else: put(plate(star(s,5,.44),.007,.0018),a,y,rng.uniform(0,72))
    a,y=big[0]; put(plate(crescent(.165,44),.012,.004),a,y,20,'e3bb62')
    a,y=big[1]; put(plate(star(.200,16,.68),.010,.003),a,y,0,'cf9a3c'); put(turnz(lathe([(0,.026),(.05,.024),(.092,.014),(.104,.004),(.104,-.004),(0,-.004)],20,44)),a,y,0,'e6bb5a')
    # where all rafters meet: a turned boss with a sun
    T.add('wood',at(lathe([(0,-.150),(.045,-.145),(.075,-.118),(.066,-.090),(.090,-.072),(.150,-.060),(.250,-.044),(.345,-.020),(.385,.010),(.392,.045),(.370,.075),(.392,.095),(.400,.150),(0,.150)],70,64),(0,9.62,0)),grain('6e4a34','a87850',5)); T.add('brass',at(plate(star(.235,16,.60),.012,.004),(0,9.572,0),(90,0,0)),'d9a548'); T.add('brass',at(ball(.050,(1,1,1),24,16),(0,9.462,0)),'e6bb5a')
    # a moulding that covers where wood ends and sky begins
    g=np.arange(97)[:-1]/96*TAU; r=float(rl(COLLAR)); T.add('wood',loop([(math.sin(a)*(r-.012),COLLAR-.018,-math.cos(a)*(r-.012)) for a in g],.026,240,12),grain('6e4a34','a87850',6)); T.add('brass',loop([(math.sin(a)*(r-.030),COLLAR+.022,-math.cos(a)*(r-.030)) for a in g],.0095,240,8),'c8943c')
    place(R_,'Structure/Ceiling','ceiling_boards',stay=True)
arch=lambda x,y:np.where(y<5.74,np.maximum(np.abs(x)-.31,5.30-y),np.hypot(x,y-5.74)-.31)
def around(o): return [(-.31-o,5.30-o),(-.31-o,5.52),(-.31-o,5.74)]+[(-(.31+o)*math.cos(g),5.74+(.31+o)*math.sin(g)) for g in np.linspace(.12,PI-.12,16)]+[(.31+o,5.74),(.31+o,5.52),(.31+o,5.30-o)]
def dormer():
    # in the frame of its node: +Z out of the roof, heights as in the room
    T=Shape('dormer_inside'); T.reach=.14; z0=lambda x,y:math.sqrt(float(rl(y))**2-x*x)+.02; pl=lambda p:mix(flatc(p,'cbb892'),flatc(p,'efe0bd'),sm(.2,.8,noise3(p*4,3)))*(.93+.12*noise3(p*22,5))[:,None]
    for s in(-1,1): T.add('cream',sheet(26,18,lambda u,v:(s*(W+.004*math.sin(u*9+v*5)),LOW-.01+(EAVE-LOW+.03)*v,z0(W,LOW+(EAVE-LOW)*v)+(FRONT-z0(W,LOW+(EAVE-LOW)*v))*u),(-s,0,0)),pl)
    # its own little ceiling, boards along it
    for s in(-1,1):
        for i in range(3):
            def f(u,v,i=i,s=s): t=(i+v)/3; y=EAVE+(RIDGE-EAVE)*t; x=s*W*(1-t); a=z0(x,y)-.0; e=.002; return (x-s*e*.66,y-e*.75,a+(FRONT-a)*u)
            T.add('wood_light',sheet(16,12,f,(-s*.66,-.75,0)),lambda p,i=i,s=s:grain(*WOODS[(i+s)%4],70+i*3+s)(p)*(1-.75*np.abs(2*np.clip((p[:,1]-EAVE)/(RIDGE-EAVE)*3-i,0,1)-1)**12)[:,None])     # seams are painted: the sun would shine into real ones
    T.add('wood',at(stone((.10,.09,2.05),4,9,.4,.2),(0,RIDGE-.030,4.52)),grain('6e4a34','a87850',7))
    # the wall with the window, its frame and bars, the sill
    def wall(p): x,y,z=p.T; d=np.maximum.reduce([np.abs(x)-.47,5.10-y,y-(6.56-np.maximum(np.abs(x)-.0,0)*.80),np.abs(z-(FRONT-.03))-.030]); return np.maximum(d,-(arch(x,y)-.004))
    T.add('cream',skin(wall,(-.50,5.06,FRONT-.09),(.50,6.60,FRONT+.03),.016),pl); T.add('wood',rope([(x,y,FRONT-.064) for x,y in around(.018)],.030,60),grain('6e4a34','a87850',9))
    T.add('wood',rope([(0,5.29,FRONT-.050),(0,5.66,FRONT-.050),(0,6.06,FRONT-.050)],.0165,8),grain('6e4a34','a87850',10)); T.add('wood',rope([(-.32,5.66,FRONT-.050),(0,5.66,FRONT-.050),(.32,5.66,FRONT-.050)],.0165,8),grain('6e4a34','a87850',11)); T.add('brass',at(plate(star(.030,8,.55),.008,.002),(0,5.66,FRONT-.066),(0,180,0)),'dba844')
    T.add('wood_light',at(stone((.92,.046,FRONT-4.60),12,10,.6,.2),(0,LOW-.010,(FRONT+4.60)/2)),grain('8a5c3c','bd8a58',12)); T.add('wood_light',at(stone((.70,.040,.13),13,10,.7,.2),(0,5.262,FRONT-.095)),grain('8a5c3c','bd8a58',13))
    # the casing that hides where the boards were cut
    n=V(0,-.6727,-.7399); c=lambda x,y,o=.012:V(x,y,math.sqrt(float(rl(y))**2-x*x))+n*o
    for s in(-1,1):
        T.add('wood_dark',sweep([c(s*.475,LOW-.03),c(s*.475,5.6),c(s*.475,EAVE+.03)],lambda t:boxy(.085,.052,22,4),24,n),grain('5a3b2b','8a5f42',14+s)); T.add('wood_dark',sweep([c(s*.505,EAVE-.03,.016),c(s*.25,(EAVE+RIDGE)/2+.03,.016),c(-s*.012,RIDGE+.060,.016)],lambda t:boxy(.085,.050,22,4),20,n),grain('5a3b2b','8a5f42',17+s))
        T.add('brass',at(plate(star(.021,5,.46),.006,.0016),c(s*.475,EAVE+.005,.044),aim(n)),'dba844')
    T.add('wood_dark',at(stone((1.13,.085,.13),18,11,.6,.25),c(0,LOW-.035,.030),aim(-n)@rot(90)@rot(-90)),grain('5a3b2b','8a5f42',19)); T.add('brass',at(plate(crescent(.052,34),.009,.0025),c(0,RIDGE+.035,.046),aim(n,-35)),'dba844')
    for i in(1,2,3): place(R_,'Structure/Dormer%d'%i,'dormer_inside',stay=True)
def sills():
    # what somebody carried all the way up there: a fern, a nest, books and a candle
    T=Shape('dormer_things_1'); y=LOW+.013; T.reach=.05
    T.add('clay',at(lathe([(0,0),(.062,0),(.070,.010),(.088,.110),(.098,.114),(.100,.140),(.090,.143),(.082,.128),(0,.124)],40,40),(.14,y,4.93)),grain('a85c3c','d08a5c',3)); r=np.random.default_rng(4)
    for i in range(26): a=i*2.4; T.add('leaf',at(leafy(r.uniform(.20,.34),.050,r.uniform(1.1,2.1),.15,.05,4,12),(.14,y+.125,4.93),rot(0,math.degrees(a))@rot(-r.uniform(25,62))),veins('4d7440','9cb86a',.050,.30,8,i))
    place(R_,'Structure/Dormer1/Things','dormer_things_1',stay=True)
    T=Shape('dormer_things_2'); T.reach=.04
    for i in range(70): a=r.uniform(0,TAU); R1=r.uniform(.092,.125); h=r.uniform(.012,.070); w=r.uniform(.7,1.5); T.add('wicker' if os.path.exists(os.path.join(D,'..','..','materials','wicker.tres')) else 'wood_light',cord([(-.12+math.sin(a+w*t)*(R1+.012*math.sin(t*5+i)),y+h+.012*math.sin(t*4+i*2),4.90+math.cos(a+w*t)*(R1+.012*math.sin(t*5+i))) for t in np.linspace(0,1,7)],.0042,14,6),('8a6a44','b08c5c','6e5236')[i%3])
    T.add('wood_dark',at(lathe([(0,.014),(.07,.018),(.105,.050),(.112,.040),(.10,.004),(0,0)],24,30),(-.12,y,4.90)),'5c4630')
    for i,(x,z,q) in enumerate(((-.150,4.885,20),(-.095,4.875,-40),(-.118,4.932,80))): T.add('cream',at(lathe([(0,-.038),(.016,-.034),(.027,-.016),(.028,.0),(.022,.022),(.012,.034),(0,.038)],26,26),(x,y+.040,z),(72,q,0)),paint_('cream','a8c4c4',.3,60,i,'8aa8b0'))
    place(R_,'Structure/Dormer2/Things','dormer_things_2',stay=True)
    T=Shape('dormer_things_3'); T.reach=.04
    for i,(m,h,w,d,t,q) in enumerate((('plum','6a3f7c',.21,.28,.050,6),('sage','5f7a58',.20,.26,.042,-9),('amber','a8642c',.18,.24,.036,14))):
        b=y+(0,.052,.096)[i]; T.add('cream',at(stone((w-.014,t-.014,d-.012),i,7,.3,.2),(-.16,b+t/2,4.95),(0,q,0)),'e8dab8'); 
        for z in(.004,t-.004): T.add(m,at(stone((w,.009,d),i+9,7,.5,.2),(-.16,b+z,4.95),(0,q,0)),h)
        M=rot(0,q); T.add(m,at(stone((.012,t,d),i+19,7,.6,.2),V(-.16,b+t/2,4.95)+M@V(-w/2,0,0),(0,q,0)),h)
    T.add('brass',at(lathe([(0,0),(.055,0),(.062,.006),(.058,.014),(.030,.018),(.026,.034),(.030,.040),(0,.040)],30,36),(.17,y,4.92)),'c8943c'); T.add('cream',at(lathe([(0,.0),(.021,.0),(.022,.03),(.0205,.085),(.021,.098),(.015,.104),(0,.101)],24,28,lambda q,g:q*np.stack([1+.05*np.sin(g*3)*(q[:,1]>.04),1+0*g,1+.05*np.sin(g*3)*(q[:,1]>.04)],1)),(.17,y+.038,4.92)),'efe2c4'); T.add('ink',cord([(.17,y+.138,4.92),(.172,y+.150,4.92),(.177,y+.158,4.921)],.0022,8,6),'2c2426')
    place(R_,'Structure/Dormer3/Things','dormer_things_3',stay=True)
run('ceiling',ceiling,dormer,sills)
