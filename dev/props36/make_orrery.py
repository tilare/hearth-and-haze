# The orrery in place of a chandelier: a sun, planets and a moon in a cage of brass rings with candles on it.
# Its space: Y=0 is where the chain hangs from the beam. Works (sun, planets) are K times as large, at height W.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
from carve import *
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'make_stock.py'),encoding='utf8').read().split('def wax(')[1].join(['def wax(','']).split('\ndef ')[0])
S='props/orrery'; FIRE='res://props/orrery_sun.tres'; K=.85; W=-.64; MID=W-.62*K; R=.84      # MID the height of the sun, R the ring
HEIGHTS=[.105,.062,.088,.125,.070,.110,.056,.095]                                    # of the candles, from +X toward +Z
def planets():
    T=Shape('orrery_sun'); y=-.62; T.add('brass',cord([(0,-.72,0),(0,-.94,0)],.0052,10,10),'c98f36'); T.add('brass',lathe([(0,-.498),(.006,-.498),(.0085,-.505),(.0080,-.515),(.018,-.520),(.026,-.527),(0,-.530)],20,28),'dba844')
    def boil(q,g): k=1+.030*(noise3(q*V(24,24,24),2)-.5)*2; return q*k[:,None]
    T.put(FIRE,lathe([(math.sin(a)*.108,-math.cos(a)*.108) for a in np.linspace(0,PI,40)],0,60,boil),(0,y,0))
    for i in range(16):
        g=i/16*TAU; L=.074 if i%2==0 else .048; d=V(math.cos(g),0,math.sin(g)); s=V(-math.sin(g),0,math.cos(g)); T.add('brass',sweep([V(0,y,0)+d*(.104+L*t)+s*(.0075*math.sin(t*TAU*(1 if i%2==0 else 0))) for t in np.linspace(0,1,16)],lambda t,i=i:boxy(max(.0005,.0250*(1-t)**.8),max(.0005,.0085*(1-.7*t)),12,2.4),0,(0,1,0)),'e0ab44')
    T.add('brass',hoop(.1125,.0055,90),'c98f36',(0,y,0)); T.add('brass',lathe([(0,-.708),(.022,-.712),(.012,-.724),(.007,-.732),(0,-.733)],14,24),'dba844')
    T.add('brass',ball(.0135,(1,1.2,1),18,12),'dba844',(0,-.945,0)); place(S,'Visual/Works/Sun','orrery_sun',stay=True)
    def arm(T,r,y,by):
        T.add('brass',lathe([(.0100,y-.011),(.0150,y-.011),(.0170,y-.006),(.0170,y+.006),(.0150,y+.011),(.0100,y+.011)],14,28),'c98f36'); T.add('brass',cord([(-r*.32,y,0),(-r*.15,y+.006,0),(0,y+.003,0),(r*.5,y+.012,0),(r*.9,y+.004,0),(r,y-.003,0),(r+.010,y+.006,0),(r+.004,y+.014,0)],lambda t:.0052-.0018*t,60,12),'dba844')
        T.add('brass',at(plate(star(.026,5,.50),.010,.0035),(-r*.32-.004,y,-.005)),'e6b54e') if by%2 else T.add('brass',at(plate(crescent(.026,32),.010,.0035),(-r*.32,y,-.005)),'e6b54e')
        T.add('rope',cord([(r,y-.002,0),(r,y-.128,0)],.0022,8,8),'b5966a'); T.add('brass',hoop(.0040,.0012,14),'c98f36',(r,y-.004,0))
    for i,(r,y,s,name) in enumerate(((.27,-.40,.034,'orrery_clay'),(.40,-.50,.054,'orrery_sea'),(.56,-.74,.047,'orrery_lilac'),(.72,-.60,.074,'orrery_ringed'))):
        T=Shape(name); arm(T,r,y,i); c=V(r,y-.13-s,0); T.add('brass',lathe([(0,s+.004),(.0045,s+.003),(.0070,s-.001),(s*.24,s*.975),(0,s*.96)],10,18),'c98f36',c); globe=[(math.sin(a)*s,-math.cos(a)*s) for a in np.linspace(0,PI,60)]
        if i==0:
            K=np.random.default_rng(5).normal(size=(16,3)); K/=np.linalg.norm(K,axis=1)[:,None]; w=np.random.default_rng(6).uniform(.16,.40,16)
            def pit(q,g):
                n=q/s; d=np.zeros(len(q)); 
                for a,b in zip(K,w): t=np.linalg.norm(n-a,axis=1)/b; d+=b*.16*(np.where(t<1,-(1-t*t),0)+.5*np.exp(-((t-1.05)/.18)**2))
                return q*(1+d)[:,None]
            T.add('clay',lathe(globe,0,84,pit),lambda p:mix(flatc(p,'8a4a30'),flatc(p,'e09a68'),sm(.94,1.05,np.linalg.norm(p,axis=1)/s))*(.8+.4*noise3(p*90,4))[:,None],c)
        elif i==1:
            def look(p): q=p/s; n=noise3(q*1.9+.6*np.stack([noise3(q*4,1),noise3(q*4,2),noise3(q*4,3)],1),9); w=noise3(q*V(3,8,3)+2*noise3(q*3,4)[:,None],5); o=mix(mix(flatc(p,'1f5a66'),flatc(p,'4aa8a0'),sm(.40,.60,n)),flatc(p,'8fae5a'),sm(.565,.590,n)); return mix(o,flatc(p,'f4f0e0'),.85*np.maximum(sm(.60,.70,w),sm(.84,.90,np.abs(q[:,1]))))
            look.own=1; T.add('cream',lathe(globe,0,84),look,c)
        elif i==2:
            def look(p): q=p/s; t=q[:,1]*7+.9*(noise3(q*V(2.4,5,2.4),3)-.5)*2; c=mix(flatc(p,'6a5490'),flatc(p,'c8a8e0'),.5+.5*np.sin(t*2.2)); c=mix(c,flatc(p,'e8c8d8'),.7*sm(.7,1.,np.sin(t*1.1+1))); return mix(c,flatc(p,'8a3f6a'),.85*sm(.30,.20,np.sqrt(((np.arctan2(q[:,2],q[:,0])-.9)*.9)**2+((q[:,1]+.25)*1.7)**2)))
            look.own=1; T.add('cream',lathe(globe,0,84),look,c); T.add('brass',cord([c+V(s*.9,.006,0),c+V(.066,.014,0),c+V(.076,.020,0)],.0015,8,6),'c98f36'); T.add('cream',ball(.0145,seg=26,rings=18),lambda p:mix(flatc(p,'f0e0b8'),flatc(p,'a08868'),sm(.5,.65,noise3(p*150,2))),c+V(.080,.021,0))
        else:
            def look(p): q=p/s; t=q[:,1]*9+.5*(noise3(q*V(2,6,2),3)-.5); return mix(mix(flatc(p,'c98a4a'),flatc(p,'f4dcae'),.5+.5*np.sin(t*2)),flatc(p,'9a5a38'),.5*sm(.8,1.,np.sin(t*3.1+.5)))
            look.own=1; T.add('cream',lathe(globe,0,90),look,c); R=rot(18,0,12)
            for a,b,h in((1.30,1.52,'e8b04c'),(1.57,1.70,'a8703a'),(1.74,1.80,'f0cc80')): T.add('cream',at(lathe([(s*a,-.0010),(s*a+.001,.0010),(s*b-.001,.0010),(s*b,-.0010),(s*b-.001,-.0018),(s*a+.001,-.0018),(s*a,-.0010)],0,110),(0,0,0),R),lambda p,h=h:flatc(p,h)*(.72+.5*noise3(np.stack([np.linalg.norm(p-c,axis=1)*900,0*p[:,0],0*p[:,0]],1),3))[:,None],c)
        place(S,'Visual/Works/Planet%d'%(i+1),name,stay=True)

def frame():
    T=Shape('orrery_frame'); g=lambda h,k:(lambda p:flatc(p,h)*(.80+.40*noise3(p*V(34,34,34),k))[:,None])
    def link(c,Q,k=1.0):
        P=[(math.cos(a)*.017,math.sin(a)*.017+(.030 if math.sin(a)>0 else -.030),0) for a in np.arange(20)/20*TAU]; T.add('brass',loop(P,.0060,40,10),g('8a6430',1),c,Q,k)
    top=MID+R
    n=int((-.02-top)/.070) if top<-.09 else 1
    for i in range(n): link((0,-.030-.070*i,0),rot(0,90*(i%2),0),1.05)
    y0=-.030-.070*(n-1)-.045
    T.add('brass',lathe([(0,y0),(.010,y0-.002),(.026,y0-.012),(.040,y0-.028),(.036,y0-.040),(.018,y0-.050),(.013,y0-.064),(.022,y0-.078),(.050,y0-.090),(.056,y0-.100),(.046,y0-.110),(.016,y0-.120),(.0095,y0-.135),(.0095,W-.500*K),(0,W-.500*K)],90,40),g('d6a040',2))
    # quarters of a circle down to the ring, with leaves where they meet it
    for k in range(4):
        q=rot(0,45+90*k,0); P=[q@V(math.sin(a)*R,MID+math.cos(a)*R,0) for a in np.linspace(.035,PI/2-.03,40)]; P[0]=q@V(.02,y0-.100,0)
        T.add('brass',sweep(P,lambda t:boxy(.0125,.0230,14,3.),0,tuple(q@V(0,0,1))),g('c98f36',3+k)); 
        for t,s in((.30,.026),(.62,.022)): a=t*PI/2; c=q@V(math.sin(a)*(R+.010),MID+math.cos(a)*(R+.010),0); T.add('brass',at(plate(star(s,6 if t<.5 else 5,.45),.006,.002),c,aim(q@V(math.sin(a),math.cos(a),0))),'f0cc70')
    # the ring: a flat band between two beads, moons in all their phases along the outside
    T.add('brass',shell([(R-.010,MID-.034),(R+.010,MID-.034),(R+.014,MID-.028),(R+.012,MID-.022),(R+.0085,MID-.018),(R+.0085,MID+.018),(R+.012,MID+.022),(R+.014,MID+.028),(R+.010,MID+.034),(R-.010,MID+.034),(R-.014,MID+.028),(R-.0095,MID+.020),(R-.0095,MID-.020),(R-.014,MID-.028),(R-.010,MID-.034)],0,180),g('b98230',8))
    T.add('plum',shell([(R+.0080,MID-.0165),(R+.0098,MID-.0165),(R+.0098,MID+.0165),(R+.0080,MID+.0165),(R+.0080,MID-.0165)],0,180),'3a2350')
    for i in range(48):
        a=(i+.5)/48*TAU; d=V(math.cos(a),0,math.sin(a)); Q=aim(d); c=d*(R+.0095)+V(0,MID,0)
        if i%6==0: ph=i//6; r=.0125; T.add('ivory',at(plate(disc(r,26),.0030,.0010),c,Q),'f4e8c8') if ph==4 else T.add('ivory',at(plate(crescent(r,26,.80 if ph%2 else .92,.42 if ph%2 else .75),.0030,.0010),c,Q@rot(0,0,180 if ph>4 else 0)),'f4e8c8')
        else: T.add('brass',at(plate(star(.0075 if i%2 else .0050,5,.45),.0026,.0008),c,Q),'f0cc70')
    # another circle, tilted as the way of the planets is
    Q=rot(0,20,0)@rot(0,0,23.5); r=R-.055
    T.add('brass',sweep([Q@V(math.sin(a)*r,0,math.cos(a)*r)+V(0,MID,0) for a in np.arange(150)/150*TAU],lambda t:boxy(.0065,.0260,12,3.),0,tuple(Q@V(0,1,0)),False,True),g('d6a040',12))
    for i in range(24):
        a=i/24*TAU; d=Q@V(math.sin(a),0,math.cos(a)); T.add('copper',ball(.0062 if i%2 else .0100,seg=16,rings=10),'c87246',d*(r+.0045)+V(0,MID,0))
    # candles on the ring, each on a brass leaf
    for i,h in enumerate(HEIGHTS):
        a=i/8*TAU; d=V(math.cos(a),0,math.sin(a)); c=d*(R+.062)+V(0,MID+.012,0); p=lambda x,y:d*x+V(0,MID+y,0)
        T.add('brass',cord([p(R+.008,-.010),p(R+.034,-.040),p(R+.066,-.030),p(R+.064,.010)],lambda t:.0082-.0015*t,20,12),g('c98f36',20+i)); T.add('brass',ball(.0095,seg=16,rings=10),'d6a040',p(R+.044,-.048))
        T.add('brass',lathe([(0,-.012),(.012,-.008),(.030,.004),(.041,.018),(.042,.024),(.035,.022),(.022,.012),(0,.010)],30,36,lambda q,g_:q*np.stack([1+.05*np.cos(g_*8),1+0*g_,1+.05*np.cos(g_*8)],1)),g('d6a040',30+i),c); wax(T,c+V(0,.012,0),.0165,h,40+i)
    place(S,'Visual/Frame','orrery_frame',stay=True)
def moon():
    # half of it light, half dark; turned by the hour. It hangs beside the sea, on an arm of its own
    s=.0165; T=Shape('orrery_moon_arm'); T.add('brass',cord([(0,.060,0),(.040,.064,0),(.086,.052,0),(.098,.030,0),(.098,s,0)],.0016,26,8),'dba844'); T.add('brass',hoop(.0060,.0018,20),'c98f36',(0,.060,0)); place(S,'Visual/Works/Planet2/MoonArm','orrery_moon_arm',stay=True)
    M=Shape('orrery_moon'); f=lambda p:mix(mix(flatc(p,'f6ecd0'),flatc(p,'c0b090'),sm(.52,.66,noise3(p*170,2))),mix(flatc(p,'2a2a4a'),flatc(p,'1c1c36'),noise3(p*170,2)),sm(-.0008,.0008,p[:,0])); M.add('cream',lathe([(math.sin(a)*s,-math.cos(a)*s) for a in np.linspace(0,PI,30)],0,44),f); place(S,'Visual/Works/Planet2/MoonArm/Moon','orrery_moon',stay=True)
def hand():
    # goes around once a day: a sun on one end, a moon on the other
    T=Shape('orrery_hand'); y=MID-.030-.235; r=R-.10
    T.add('brass',lathe([(.007,.016),(.017,.013),(.022,.004),(.022,-.004),(.017,-.013),(.007,-.016)],20,30),'d6a040',(0,y,0)); T.add('brass',cord([(-r,y+.10,0),(-r*.6,y+.012,0),(0,y,0),(r*.6,y+.012,0),(r,y+.10,0)],lambda t:.0040+.0030*math.sin(t*PI),70,12),'dba844')
    for s in(-1,1):
        c=V(s*r,y+.125,0); Q=stand((0,0,1)) if 0 else rot(0,90,0)
        if s>0: T.add('brass',at(plate(star(.040,12,.68),.008,.0025),c-V(.004,0,0),Q),'f0b848'); T.add('amber',at(ball(1,(.020,.020,.009),24,14),c,Q),'ffd070')
        else: T.add('ivory',at(plate(crescent(.034,34),.010,.0034),c-V(.005,0,0),Q),'f4e8c8')
    place(S,'Visual/Hand','orrery_hand',stay=True)
run('orrery',planets,frame,moon,hand)
if __name__=='__main__': print('MID',MID,'candles',[(round(math.cos(i/8*TAU)*(R+.062),4),round(MID+.024+h,4),round(math.sin(i/8*TAU)*(R+.062),4)) for i,h in enumerate(HEIGHTS)])
