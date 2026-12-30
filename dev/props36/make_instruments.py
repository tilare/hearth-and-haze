# Instruments: lute and stand, telescope, magic lantern with its moth, the lantern on the balcony table, the duck in the tub, wand, binding of the Grimoire.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit86 import *
from carve import *
def table_of(y,Y,X): return np.interp(y,Y,X)
def lute():
    S='items/lute'; T=Shape('lute_body')          # strings, hands and grips stay where they were: so do neck, board and pegs
    Y=[-.004,.005,.03,.06,.09,.13,.155,.185,.21,.24,.27,.30,.33,.36,.40,.425,.441]; W=[.06,.104,.137,.156,.168,.1755,.1765,.1745,.166,.157,.137,.116,.094,.074,.050,.037,.026]; Z=[-.03,-.075,-.105,-.122,-.129,-.138,-.142,-.142,-.139,-.129,-.113,-.095,-.079,-.062,-.043,-.031,-.014]
    yy=np.linspace(-.004,.441,400); k_=np.exp(-(np.arange(-24,25)/11)**2); k_/=k_.sum(); soft_=lambda q:np.convolve(np.pad(np.interp(yy,Y,q),24,mode='reflect',reflect_type='odd'),k_,'valid'); W,Z=soft_(W),soft_(Z); Y=yy
    ys=np.concatenate([np.linspace(-.004,.02,7),np.linspace(.03,.441,46)]); N=11; k=121; rows=[]
    for y in ys:
        w,d=np.interp(y,Y,W),.036-np.interp(y,Y,Z); a=np.linspace(0,PI,k); m=(a/PI*N)%1; q=1-.016*np.abs(np.sin(m*PI))**.5*-1-.016; g=1-.022*np.exp(-(np.minimum(m,1-m)/.05)**2); g[0]=g[-1]=1
        rows.append(np.stack([np.cos(a)*w*g,0*a+y,.036-np.sin(a)*d*g],1))
    v=np.array(rows); u=v.reshape(-1,3); I=np.arange(len(u)).reshape(v.shape[:2]); f=np.stack([I[:-1,:-1],I[1:,:-1],I[1:,1:],I[:-1,1:]],-1).reshape(-1,4); t=np.concatenate([f[:,[0,1,2]],f[:,[0,2,3]]]); from hero import normals; n=normals(u,t)
    if (n*(u-V(0,.18,.0))).sum()<0: n=-n; t=t
    else: t=t[:,::-1]
    B=Piece(u,n,t,None,V(0,1,0),'rope'); an=np.tile(np.linspace(0,PI,k),len(ys))
    def ribs(p): i=np.clip((an/PI*N).astype(int),0,N-1); m=(an/PI*N)%1; c=np.where((i%2)[:,None]==1,streak(p,'5a3323','8a553a',4,1),streak(p,'9a6638','d0985c',6,1)); return c*(1-.55*np.exp(-(np.minimum(m,1-m)/.045)**2))[:,None]
    ribs.own=1; T.add('wood_light',B,ribs)
    T.add('wood_dark',block((.150,.030,.030),1.),grain('4c3026','744a38',3),(0,-.0005,.018),(-18,0,0))
    # the board: spruce, light in the middle where the hand has been
    ol=[(np.interp(y,Y,W)+.0028,y) for y in np.linspace(-.004,.446,60)]; o=[(0,-.0125),(.05,-.0110),(.085,-.0070)]+ol+[(-x,y) for x,y in ol[::-1]]+[(-.085,-.0070),(-.05,-.0110)]
    bo=plate(o,.0125,.0022); bo.axis=V(0,1,0); T.add('wood_light',bo,lambda p:mix(streak(p,'c08c50','e8c088',3,1,1.8),flatc(p,'8a5a34'),np.clip(.55*sm(.115,.19,np.abs(p[:,0]))+.35*sm(.42,.6,noise3(p*V(14,14,14),6))*sm(.02,.2,np.abs(p[:,1]-.15)),0,1)),(0,0,.0320))
    E=[(x*.972,y*.972+.0060) for x,y in o]; T.add('ink',loop([(x,y,.0444) for x,y in E],.0011,260,6),'3a241c'); E=[(x*.950,y*.950+.0108) for x,y in o]; T.add('ivory',loop([(x,y,.0444) for x,y in E],.0008,260,6),'e8dab8')
    # rose: six rings through each other, over the dark
    c=V(0,.240,.0446); T.add('ink',plate(disc(.0470,60,1.),.0004,.0001),'120c10',c)
    for r,h,w in((.0490,'8a5630',.0026),(.0545,'3a241c',.0011),(.0610,'3a241c',.0011)): T.add('wood_light' if w>.002 else 'ink',at(ring_z(r,w,90,.7),c+V(0,0,.0006)),h)
    for i in range(36): g=i/36*TAU; T.add('ivory' if i%2 else 'red_cap',at(plate([(-.0036,0),(0,-.0021),(.0036,0),(0,.0021)],.0006,.0001),c+V(math.sin(g)*.0578,math.cos(g)*.0578,0),(0,0,90-math.degrees(g))),'e8dab8' if i%2 else '8a2f2c')
    for i in range(8): g=i/8*TAU; T.add('wood_light',at(ring_z(.0205,.0012,40,.8),c+V(math.sin(g)*.0265,math.cos(g)*.0265,.0010+.0004*(i%2))),grain('9a6638','c89058',i))
    T.add('wood_light',at(plate(star(.0140,8,.5),.0022,.0007),c+V(0,0,.0006)),'c89058'); T.add('wood_light',at(ring_z(.0165,.0011,40,.8),c+V(0,0,.0012)),'b07a44')
    # bridge with curled ends, saddle; points where the fingerboard runs out
    b=[(-.074,0),(-.066,.0060),(-.058,.0068),(-.050,.0040),(-.030,.0072),(.030,.0072),(.050,.0040),(.058,.0068),(.066,.0060),(.074,0),(.066,-.0040),(.056,-.0020),(.046,-.0068),(-.046,-.0068),(-.056,-.0020),(-.066,-.0040)]; T.add('wood_dark',plate(dense(b,.004),.0088,.0022),grain('3c2620','6a4434',5),(0,.0850,.0440)); T.add('ivory',block((.052,.0022,.0036),1.),'e8dab8',(0,.0885,.0524))
    for s in(-1,0,1): T.add('ink',plate([(s*.0165-.0072,.386),(s*.0165+.0072,.386),(s*.0165+.0052,.374),(s*.0165,.346 if s==0 else .357),(s*.0165-.0052,.374)][::-1],.0020,.0006),'2a1c1c',(0,0,.0440))
    # neck and fingerboard, moons between the frets
    sec=np.array([(math.cos(a)*.0250,math.sin(a)*.0255) for a in np.linspace(0,-PI,22)]+[(-.0250,.0008),(.0250,.0008)]); T.add('wood_dark',sweep([(0,y,.0425) for y in np.linspace(.412,.7805,20)],lambda t:sec[::-1]*V(1,1.,) ,0,(0,0,1)),grain('4a2c22','7a4a36',7)); T.add('wood_dark',at(ball(1,(.0252,.030,.0245),30,20),(0,.418,.0185)),grain('4a2c22','7a4a36',8))
    T.add('ink',plate([(-.026,.380),(.026,.380),(.026,.7805),(-.026,.7805)],.0052,.0012),lambda p:streak(p,'1c1416','3a2a2a',4,1),(0,0,.0428)); F_=[.735,.692,.649,.606,.563,.52,.477]
    for y in F_: T.add('brass',cord([(-.0262,y,.0482),(.0262,y,.0482)],.0011,4,8),'e6b54e')
    mids=[(a+b_)/2 for a,b_ in zip([.7805]+F_[:-1],F_)]
    for i,y in enumerate(mids):
        if i in(2,4,6): T.add('ivory',plate(disc(.0050,26) if i==4 else [(x if i==2 else -x,q) for x,q in crescent(.0052,24)][::1 if i==2 else -1],.0005,.0001),'e8dab8',(0,y,.0479))
    T.add('ivory',block((.054,.0065,.0125),1.),'e8dab8',(0,.7780,.0480))
    # pegbox, bent back; a moon at its end; pegs like little leaves
    P=V(0,.782,.032); R=rot(-62,0,0); L=lambda q,p=(0,0,0),r=(0,0,0):at(at(q,p,r),P,R); w=lambda y:.0245-.0065*y/.165
    for s in(-1,1): T.add('wood_dark',L(sweep([(s*(w(y)-.0030),y,0) for y in np.linspace(-.004,.166,12)],lambda t:boxy(.0062,.0265-.006*t,16,4),0,(0,0,1))),grain('4a2c22','7a4a36',s+10))
    T.add('wood_dark',L(plate([(-w(0),0),(w(0),0),(w(.165),.165),(-w(.165),.165)],.0050,.0012),(0,0,-.0125)),grain('4a2c22','7a4a36',12)); T.add('ink',L(plate([(-.017,.004),(.017,.004),(.013,.158),(-.013,.158)],.0004,0),(0,0,-.0072)),'120c10')
    T.add('wood_dark',L(ball(1,(.0195,.0125,.0125),24,16),(0,.1660,0)),grain('4a2c22','7a4a36',13)); T.add('brass',L(at(plate(crescent(.0215,34),.0085,.0028),(0,0,-.0042)),(0,.1900,0),(0,0,90)),'e0ac45'); T.add('brass',L(ball(.0058,seg=18,rings=12),(0,.1925,0)),'f0cc70')
    for i in range(8):
        s=1 if i%2==0 else -1; y=.025+.016*i; T.add('wood_light',L(cord([(-s*.014,y,0),(s*.046,y,0)],lambda t:.0030+.0009*t,8,12)),'8a5230'); T.add('ivory',L(hoop(.0044,.0012,16),(s*.0265,y,0),(0,0,90)),'e8dab8')
        T.add('wood_light',L(plate([(math.sin(a)*.0092*(1+.10*math.cos(a)),-math.cos(a)*.0092) for a in np.linspace(0,TAU,26,False)][::-1],.0052,.0019),(s*.0555,y,-.0026)),'a86a3c'); T.add('ivory',L(ball(.0024,seg=12,rings=8),(s*.0655,y,0)),'e8dab8')
        x=-.020+.0057*([0,7,1,6,2,5,3,4][i]); a=V(x,.7795,.0540); e=P+R@V(s*.006*(1 if i<6 else .5),y,.001); T.add('ivory',cord([a,V(x,.7830,.0525),e],.00055,8,5),'e8dab8')
    V_='Visual/'; place(S,'Visual/Bowl','lute_body',[V_+q for q in('Rib','Rib2','Rib3','Rib4','Board','Hole','Rosette','RosetteInner','RosetteBar','RosetteBar2','RosetteBar3','Bridge','Neck','Fingerboard','Nut','Pegbox')]+[V_+'Fret%s'%(i if i>1 else '') for i in range(1,8)]+[V_+'Pegbox/'+q for q in('Box','Knob')]+[V_+'Pegbox/%s%s'%(q,i if i>1 else '') for q in('Peg','PegHead') for i in range(1,9)])
    # its stand: bent wood, a carved moon between the feet, horns lined with leather
    D=Shape('lute_stand'); g=lambda k:grain('4c3026','85593f',k)
    for s in(-1,1):
        D.add('wood_dark',cord([(s*.196,.010,.088),(s*.186,.050,.078),(s*.150,.140,.057),(s*.112,.245,.032),(s*.091,.335,.014),(s*.088,.352,.010)],lambda t:.0185+.0035*math.sin(t*PI)-.004*t,50,18),g(3+s)); D.add('wood_dark',ball(1,(.0245,.0135,.0245),22,14),g(5+s),(s*.196,.0130,.088)); D.add('brass',at(hoop(.0195,.0028,30),(s*.187,.046,.0790),stand(unit(V(-s*.30,1,-.2)))),'c98f36')
        D.add('wood_dark',cord([(s*.112,.226,.040),(s*.107,.236,.080),(s*.100,.240,.125),(s*.100,.262,.168),(s*.102,.276,.174)],lambda t:.0125-.0035*t,30,14),g(8+s)); D.add('leather',block((.034,.018,.092),1.),leather('8a4a34',s+3),(s*.100,.2595,.110)); D.add('brass',ball(.0098,seg=18,rings=12),'dba844',(s*.102,.283,.175))
        D.add('wood_dark',cord([(0,.742,-.046),(s*.030,.744,-.044),(s*.056,.752,-.034),(s*.063,.766,-.006),(s*.058,.779,.020),(s*.050,.786,.030)],lambda t:.0135-.0055*t,30,14),g(12+s)); D.add('leather',at(lathe([(0,-.024),(.0105,-.022),(.0125,0),(.0105,.022),(0,.024)],20,20),(s*.0535,.763,-.004),stand((0,.35,1))),leather('8a4a34',s+6)); D.add('brass',ball(.0075,seg=16,rings=10),'dba844',(s*.0485,.790,.034))
    D.add('wood_dark',cord([(0,.012,-.206),(0,.10,-.196),(0,.38,-.130),(0,.62,-.074),(0,.752,-.048)],lambda t:.0215-.0065*t+.003*math.sin(t*PI*3)**2,60,18),g(20)); D.add('wood_dark',ball(1,(.0255,.0135,.0255),22,14),g(21),(0,.0130,-.207)); D.add('brass',lathe([(0,-.004),(.0125,-.004),(.0140,.002),(.0090,.010),(.0105,.018),(.0060,.030),(0,.031)],24,24),'dba844',(0,.7600,-.047))
    D.add('wood_dark',cord([(-.128,.192,.044),(-.06,.214,.046),(0,.220,.046),(.06,.214,.046),(.128,.192,.044)],lambda t:.0130+.003*math.sin(t*PI),36,16),g(23)); D.add('wood_dark',cord([(0,.205,-.168),(0,.196,-.08),(0,.206,.040)],.0115,24,14),g(24)); D.add('brass',at(plate(crescent(.034,36),.009,.003),(-.004,.166,.0420)),'d6a040'); D.add('brass',plate(star(.0115,5,.45),.007,.002),'f0c55c',(.0165,.170,.0430)); D.add('brass',cord([(-.0245,.196,.046),(-.0245,.206,.046)],.0018,4,8),'c98f36')
    place('props/lute','Visual/FrontLeg','lute_stand',['Visual/'+q for q in('Cradle','FrontLeg2','Cradle2','BackLeg','Bar','Rest','RestPad','RestPad2')])
def telescope():
    S='props/telescope'; T=Shape('telescope_stand'); g=lambda k:grain('5f3c2a','a06a46',k)
    for i in range(3):
        R=rot(0,120*i,0); L=lambda q,p=(0,0,0),r=(0,0,0):at(at(q,p,r),(0,0,0),R); top,foot=V(0,1.055,.058),V(0,.030,.396); d=unit(foot-top)
        for s in(-1,1): T.add('wood',L(sweep([top+V(s*.017,0,0),top+d*.35+V(s*.0165,0,0),top+d*.62+V(s*.0115,0,0)],lambda t:boxy(.0125,.030+.004*math.sin(t*PI),16,3.4),24,(0,0,1))),g(i*3+s))
        T.add('wood',L(sweep([top+d*.40,top+d*.7,foot-d*.03],lambda t:boxy(.0150-.002*t,.0300-.008*t,18,3.2),24,(0,0,1))),g(i*3+7))
        for t,w in((.42,.052),(.615,.043)): q=top+d*t; T.add('brass',L(at(block((w,.026,.044),1.),q,rot(-math.degrees(math.atan2(d[2],-d[1])),0,0))),'c98f36'); T.add('brass',L(at(lathe([(0,.016),(.0085,.015),(.0100,.010),(.0100,.004),(.0060,.002),(.0055,-.01),(0,-.01)],20,18),q+V(w/2+.002,0,0),stand((1,0,0)))),'e6b54e')
        T.add('brass',L(at(lathe([(0,.0),(.0060,.004),(.0125,.022),(.0170,.040),(.0185,.060),(.0165,.066),(0,.067)],24,24),foot-d*-.030+V(0,.0,0),stand(-d))),'c98f36'); T.add('brass',L(ball(1,(.024,.0065,.024),24,12)),'b98434') if False else T.add('leather',L(ball(1,(.026,.0085,.026),24,12),(0,.0075,.4085)),leather('4a2f26',i))
        T.add('brass',L(at(lathe([(0,-.031),(.0125,-.030),(.0140,-.025),(.0140,.025),(.0125,.030),(0,.031)],24,24),(0,1.056,.060),stand((1,0,0)))),'dba844')
        T.add('brass',L(cord([(0,.500,.026),(0,.490,.100),(0,.506,.170),(0,.520,.218)],lambda t:.0058-.0012*t,30,12)),'d6a040'); T.add('brass',L(ball(.0095,seg=16,rings=10),(0,.521,.221)),'e6b54e')
    T.add('brass',lathe([(0,.486),(.020,.486),(.029,.492),(.031,.501),(.027,.510),(.013,.516),(.009,.526),(0,.528)],30,36),'c98f36'); T.add('brass',hoop(.0365,.0030,40),'e6b54e',(0,.500,0))
    eng=lambda p:flatc(p,'c98f36')*(.82+.30*noise3(p*V(50,50,50),4))[:,None]
    T.add('brass',lathe([(0,1.034),(.040,1.034),(.060,1.040),(.076,1.052),(.080,1.066),(.0765,1.080),(.066,1.088),(.058,1.094),(.060,1.104),(.052,1.112),(.034,1.118),(.0265,1.130),(.0245,1.150),(.0290,1.168),(.036,1.180),(.034,1.192),(.020,1.197),(0,1.198)],80,60),eng); 
    for i in range(16): a=i/16*TAU; T.add('brass',ball(.0036,seg=12,rings=8),'f0cc70',(math.sin(a)*.0790,1.066,math.cos(a)*.0790))
    place(S,'Visual/Leg','telescope_stand',['Visual/'+q for q in('Foot','Brace','Leg2','Foot2','Brace2','Leg3','Foot3','Brace3','Head','Post')])
    B=Shape('telescope_barrel'); tz=lambda pr,n=60,s=60,w=None:turnz(lathe([(r,-z) for r,z in pr[::-1]],n,s,w)) if False else Zlathe(pr,n,s,w)
    def Zlathe(pr,n,s,w): p=lathe(pr,n,s,w); return at(p,(0,0,0),stand((0,0,1)))
    lea=lambda p:mix(flatc(p,'4c2348'),flatc(p,'8a4a80'),sm(.3,.75,noise3(p*V(30,30,30),3)))*(.80+.36*noise3(p*V(330,330,330),4))[:,None]*(1-.25*sm(.62,.74,noise3(p*V(60,60,9),7)))[:,None]
    B.add('plum',Zlathe([(0,-.135),(.0600,-.135),(.0620,-.128),(.0622,.05),(.0620,.232),(.0600,.238),(0,.238)],50,72,None),lea); B.add('plum',Zlathe([(0,.222),(.080,.222),(.0835,.230),(.0840,.48),(.0835,.728),(.080,.735),(0,.735)],70,80,None),lea)
    B.add('wood_dark',Zlathe([(0,-.420),(.0405,-.420),(.0420,-.412),(.0415,-.27),(.0420,-.122),(0,-.120)],40,56,None),lambda p:streak(p,'4c3026','8a5b40',5,2)); B.add('brass',Zlathe([(0,-.606),(.0250,-.606),(.0262,-.598),(.0262,-.41),(0,-.410)],20,48,None),lambda p:flatc(p,'d6a040')*(.80+.34*noise3(p*V(60,60,20),4))[:,None])
    B.add('ink',Zlathe([(0,-.6390),(.014,-.6390),(.016,-.6350),(.030,-.6420),(.0385,-.6380),(.0405,-.6280),(.0370,-.6140),(.0285,-.6040),(0,-.603)],40,56,None),'2c2228')
    def ring(z,r,w,h=.006,m='c98f36'): B.add('brass',Zlathe([(r-.004,z-w),(r+h*.5,z-w),(r+h,z-w*.72),(r+h*.72,z-w*.40),(r+h*1.05,z-w*.12),(r+h*1.05,z+w*.12),(r+h*.72,z+w*.40),(r+h,z+w*.72),(r+h*.5,z+w),(r-.004,z+w)],40,84,None),lambda p:flatc(p,m)*(.82+.30*noise3(p*V(70,70,70),4))[:,None])
    ring(-.410,.0425,.016,.008); ring(-.130,.0620,.018,.007); ring(.0,.0620,.026,.0085); ring(.230,.0835,.019,.0055); ring(.500,.0835,.012,.0065); ring(.705,.0835,.016,.0070)
    B.add('brass',Zlathe([(.076,.722),(.0880,.722),(.0945,.732),(.0975,.746),(.0975,.760),(.0930,.7700),(.0860,.7725),(.0800,.7700),(.0790,.758),(.0790,.735)],50,96,lambda q,g:q*(1+.012*np.cos(g*32)*sm(.092,.096,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1)+q*V(0,1,0)),'d6a040')
    B.add('slate',Zlathe([(0,.7690),(.030,.7680),(.055,.7645),(.0795,.7580),(.0795,.750),(0,.750)],40,60,None),lambda p:mix(flatc(p,'141a30'),flatc(p,'5a78a8'),.75*sm(.030,.0,np.hypot(p[:,0]+.030,p[:,1]-.034))+.18*sm(.05,.08,np.hypot(p[:,0],p[:,1]))))
    # a map of the sky in gold leaf, on the leather
    rng=np.random.default_rng(12); pts=[(.55,.300),(.95,.355),(.70,.420),(1.20,.440),(-.35,.330),(-.70,.385),(-.30,.445),(.10,.375),(-1.10,.310),(.75,.560),(1.15,.610),(.35,.585),(.60,.655),(-.45,.560),(-.80,.625),(-.20,.640),(-1.25,.575),(2.0,.36),(2.4,.44),(2.8,.33),(2.2,.60),(2.7,.62),(-2.0,.40),(-2.4,.34),(-2.2,.58),(-2.7,.63)]; r=.0842
    def on(a,z,q=r): return V(math.sin(a)*q,math.cos(a)*q,z)
    for i,(a,z) in enumerate(pts): R=np.column_stack([V(math.cos(a),-math.sin(a),0),V(0,0,-1),V(math.sin(a),math.cos(a),0)]); R=R if np.linalg.det(R)>0 else R*V(-1,1,1); B.add('brass',at(plate(star(.0082 if i%3 else .0112,5,.42),.0012,.0004),on(a,z),R),'f0c55c')
    for i,j in((0,1),(1,2),(2,3),(4,5),(4,7),(7,6),(9,10),(9,11),(9,12),(13,14),(13,15),(17,18),(18,19),(20,21),(22,23),(24,25)): a,b=pts[i],pts[j]; B.add('brass',cord([on(a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,r+.0001) for t in np.linspace(.13,.87,8)],.0006,0,6),'d6a040')
    R=np.column_stack([V(1,0,0),V(0,0,-1),V(0,1,0)]); B.add('brass',at(plate(crescent(.021,34),.0014,.0005),V(0,.0621,.115),R),'f0c55c'); 
    for i in range(7): a=(i-3)*.32; R=np.column_stack([V(math.cos(a),-math.sin(a),0),V(0,0,-1),V(math.sin(a),math.cos(a),0)]); B.add('brass',at(plate(star(.0056,5,.42),.0012,.0004),on(a,.185-.010*abs(i-3),.0622),R),'f0c55c')
    # finder in two clamps, focus wheel, the joint it rests in
    c=V(.066,.075,-.020); F_=lambda pr,s=30:at(lathe(pr,30,s),c,stand((0,0,1))); B.add('brass',F_([(0,-.118),(.0110,-.118),(.0150,-.112),(.0150,-.098),(.0110,-.090),(.0125,.040),(.0170,.056),(.0195,.090),(.0215,.100),(.0215,.112),(.0170,.114),(0,.112)]),'d6a040'); B.add('slate',F_([(0,.1165),(.010,.1155),(.0165,.1130),(0,.110)]),'2c3c60')
    for z in(-.075,.045): B.add('brass',at(hoop(.0165,.0038,30),c+V(0,0,z),(90,0,0)),'b98434'); B.add('brass',cord([(.036,.046,-.020+z),(.058,.066,-.020+z)],.0050,6,12),'b98434')
    k=V(-.058,0,-.300); B.add('brass',at(lathe([(0,.0340),(.0060,.0335),(.0085,.0300),(.0190,.0290),(.0225,.0260),(.0225,.0165),(.0190,.0135),(.0070,.0125),(.0065,-.022),(0,-.022)],40,72,lambda q,g:q*(1+.030*np.cos(g*24)*sm(.018,.022,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1)+q*V(0,1,0)),k,stand((-1,0,0))),'c98f36')
    B.add('brass',lathe([(0,-.118),(.020,-.116),(.034,-.108),(.045,-.094),(.050,-.076),(.048,-.060),(0,-.050)],40,44),'c98f36'); B.add('brass',at(lathe([(0,-.060),(.0125,-.060),(.0165,-.054),(.0165,-.046),(.0085,-.042),(.0085,.042),(.0165,.046),(.0165,.054),(.0125,.060),(0,.060)],40,28),(0,-.076,0),stand((1,0,0))),'e6b54e')
    place(S,'Visual/Barrel/Tube','telescope_barrel',['Visual/Barrel/'+q for q in('Joint','Ring','Tube2','Ring2','Tube3','Ring3','Ring4','Tube4','Ring5','Ring6','Ring7','Ring8','Finder','Knob','Star','Star2','Star3')])
def lantern():
    S='props/magic_lantern'; T=Shape('magic_lantern'); C=V(0,2.05,.30); up=4.23; yaw=-162.89
    # what it hangs from: rope around the beam, a brass bail
    [T.add('rope',q,twine('b5966a','7a5c3c')) for q in laid([(0,2.597,0),(.004,3.0,.002),(-.003,3.7,-.002),(0,4.215,0)],.0140,.080)]; RB=rot(0,yaw,0)
    for o in(-.030,0,.030): [T.add('rope',at(q,(0,4.35,0),RB),twine('b5966a','7a5c3c')) for q in laid([(o,a*.119+.022*math.sin(g),b*.119+.022*math.cos(g)) for a,b,g0 in((1,1,0),(1,-1,90),(-1,-1,180),(-1,1,270)) for g in np.radians(np.linspace(g0,g0+90,7))],.0132,.080,True)]
    for i in range(3): T.add('rope',hoop(.0195,.0100,22),twine('b5966a','7a5c3c'),(0,4.190-.019*i,0),(8*(i-1),0,6))
    T.add('rope',at(loop([(-.0,.02,0),(-.018,-.012,0),(0,-.040,0),(.018,-.012,0)],.0090,40,10),(0,2.585,0)),twine('b5966a','7a5c3c')); 
    for i in range(4): T.add('rope',hoop(.0178,.0076,20),twine('b5966a','7a5c3c'),(0,2.614+.0145*i,0))
    T.add('brass',cord([(-.128,2.05,0),(-.127,2.16,0),(-.120,2.34,0),(-.100,2.455,0),(-.055,2.508,0),(0,2.522,0),(.055,2.508,0),(.100,2.455,0),(.120,2.34,0),(.127,2.16,0),(.128,2.05,0)],lambda t:.0066+.0030*math.exp(-((t-.5)/.05)**2),110,14),'d6a040'); T.add('brass',at(hoop(.0190,.0048,30),(0,2.545,0),(90,0,0)),'e6b54e')
    for s in(-1,1): T.add('brass',at(lathe([(0,.016),(.010,.015),(.0165,.010),(.0180,.003),(.0150,0),(.0120,-.012),(0,-.012)],24,30,lambda q,g:q*(1+.05*np.cos(g*9)*sm(.013,.016,np.hypot(q[:,0],q[:,2])))[:,None]),(s*.1285,2.05,0),stand((s,0,0))),'e6b54e')
    R=rot(-8.21,0,0); L=lambda q,p=(0,0,0),r=(0,0,0):at(at(q,p,r),C,R); ham=lambda h,k=3:lambda p:flatc(p,h)*(.76+.46*noise3(p*V(28,28,28),k))[:,None]*(.9+.2*noise3(p*V(110,110,110),k+1))[:,None]
    # case: sheet brass between copper frames, engraved with moons
    T.add('brass',L(block((.224,.232,.262),.6),(0,0,-.30)),ham('b07a30'))
    for y in(-1,1):
        for w,h,t in((.254,.012,.294),(.244,.010,.284),(.264,.008,.304)): T.add('copper',L(block((w,h,t),.9),(0,y*(.1165+(.264-w)*.35+.0005),-.30)),ham('b5623a',5)) if w!=.244 else T.add('copper',L(block((w,h,t),.9),(0,y*.1085,-.30)),ham('b5623a',5))
    for x in(-1,1):
        for z in(-1,1): T.add('copper',L(block((.020,.214,.020),1.),(x*.1085,0,-.30+z*.1275)),ham('c87246',6)); T.add('brass',L(ball(.0125,seg=18,rings=12),(x*.112,-.140,-.30+z*.132)),'d6a040')
        for z in(-1,1):
            for y in(-.075,-.025,.025,.075): T.add('brass',L(ball(.0036,seg=10,rings=8),(x*.1190,y,-.30+z*.1275)),'f0cc70')
        # round windows with a molded rim, petals around it
        T.add('copper',L(lathe([(.0480,-.004),(.0490,.0045),(.0525,.0075),(.0570,.0060),(.0600,.0085),(.0640,.0070),(.0660,0),(.0650,-.004)],30,72),(x*.1135,0,-.30),stand((x,0,0))),ham('d07c4c',7))
        for i in range(12): a=i/12*TAU; T.add('brass',L(at(leafy(.021,.011,.2,.3,0,5,7),(0,0,0),aim((0,math.cos(a),math.sin(a)),90*x if False else 0)),(x*.1150,math.cos(a)*.066,-.30+math.sin(a)*.066)),'d6a040')
        for y in(-.082,.082): T.add('iron',L(lathe([(0,-.012),(.0060,-.012),(.0060,.012),(0,.012)],8,14),(x*.1190,y,-.405)),'4a4350'); T.add('iron',L(block((.004,.012,.034),1.),(x*.1180,y,-.388)),'4a4350')
        T.add('brass',L(lathe([(0,.0180),(.0080,.0175),(.0110,.0120),(.0075,.0050),(.0060,-.002),(0,-.002)],20,20),(x*.1130,0,-.2150),stand((x,0,0))),'e6b54e')
    # back: slits for the heat, hoods over them, a moon above and stars
    for i in range(5):
        X=-.05+i*.025; T.add('copper',L(sweep([(X,-.0090,-.4375),(X,-.0090,-.4400)],lambda t:boxy(.017,.056,16,5),0,(0,1,0)),(0,0,0)),'8a4a2c') if False else T.add('copper',L(at(loop(dense([(-.0078,-.027),(.0078,-.027),(.0078,.027),(-.0078,.027)],.006) and [(a,b,0) for a,b in dense([(-.0078,-.027),(.0078,-.027),(.0078,.027),(-.0078,.027)],.006)],.0016,60,8),(X,.02,-.4335))),'d07c4c')
    Rb=(0,180,0); T.add('copper',L(plate(crescent(.0165,32),.0036,.0012),(-.004,.074,-.4310),Rb),'e08a58')
    for x,y,r in((-.034,.074,.008),(.036,.074,.008),(-.070,.060,.006),(.070,.060,.006),(-.05,-.045,.007),(0,-.055,.010),(.05,-.045,.007)): T.add('copper',L(plate(star(r,5,.45),.0030,.0010),(x,y,-.4310),Rb),'e08a58')
    # the tube with its lens
    Z=lambda pr,n=50,s=72,w=None:L(lathe(pr,n,s,w),(0,0,0),stand((0,0,1)))
    T.add('copper',Z([(0,-.176),(.088,-.176),(.092,-.170),(.088,-.162),(.074,-.158),(.0690,-.150),(.0690,-.106),(.0725,-.100),(.0690,-.094),(.0560,-.092),(0,-.092)]),ham('b5623a',8)); T.add('brass',Z([(0,-.096),(.0560,-.096),(.0560,-.060),(.0585,-.057),(.0560,-.054),(.0560,-.028),(0,-.028)]),ham('c08a36',9))
    T.add('copper',Z([(.0470,-.030),(.0600,-.030),(.0650,-.024),(.0660,-.012),(.0660,-.004),(.0620,.004),(.0540,.0060),(.0500,.0030),(.0480,-.004),(.0470,-.018)],50,108,lambda q,g:q*(1+.018*np.cos(g*36)*sm(.0635,.0655,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1)+q*V(0,1,0)),ham('d07c4c',10))
    T.add('ink',Z([(0,-.0150),(.0490,-.0160),(.0490,-.022),(0,-.022)],4,50),'0c0a14')      # behind the glass, which is lantern_lens in make_sheet.py
    # chimney with a crown
    T.add('copper',L(lathe([(0,.124),(.074,.124),(.076,.130),(.066,.136),(.059,.146),(.0560,.190),(.0500,.232),(0,.232)],50,60),(0,0,-.32)),ham('b5623a',11)); T.add('brass',L(lathe([(.040,.230),(.0700,.236),(.0790,.243),(.0790,.250),(.0720,.256),(.040,.256)],24,60),(0,0,-.32)),ham('c98f36',12))
    for i in range(10): a=i/10*TAU; T.add('brass',L(cord([(math.sin(a)*.0600,.250,math.cos(a)*.0600),(math.sin(a)*.0640,.268,math.cos(a)*.0640)],.0042,6,10),(0,0,-.32)),'d6a040')
    T.add('copper',L(lathe([(.02,.262),(.0800,.262),(.0870,.266),(.0850,.272),(.0600,.288),(.0360,.306),(.0170,.322),(.0110,.330),(0,.331)],44,60,lambda q,g:q*(1+.035*np.abs(np.cos(g*5))*sm(.02,.07,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1)+q*V(0,1,0)),(0,0,-.32)),ham('c06a40',13)); T.add('brass',L(at(plate(crescent(.0150,30),.0060,.0020),(-.002,0,-.003)),(0,.348,-.32),(0,30,0)),'f0c55c')
    # wick wheel, and a wooden grip below
    T.add('brass',L(cord([(.112,-.05,-.22),(.166,-.05,-.22)],.0062,6,12)),'d6a040'); T.add('wood_dark',L(lathe([(0,.026),(.010,.025),(.0175,.018),(.0190,.010),(.0150,.002),(0,0)],24,36,lambda q,g:q*(1+.05*np.cos(g*8))[:,None]*V(1,0,1)+q*V(0,1,0)),(.162,-.05,-.22),stand((1,0,0))),grain('5a3a2b','8a5b40',4))
    T.add('iron',L(cord([(0,-.12,-.30),(0,-.15,-.296)],.0125,6,14)),'4a4350'); T.add('wood_dark',L(at(lathe([(0,0),(.0150,.001),(.0165,.010),(.0145,.022),(.0190,.050),(.0205,.072),(.0165,.094),(.0195,.104),(.0140,.112),(0,.113)],40,32),(0,-.145,-.2965),rot(173.6,0,0))),grain('5a3a2b','8a5b40',6))
    place(S,'Visual/Model','magic_lantern')
    # somebody asleep against the glass, on either side
    M=Shape('lantern_moth')
    for x in(-1,1):
        o=V(x*.1200,.002,-.30); B=np.column_stack([V(0,0,-x),V(0,1,0),V(x,0,0)]); Q=lambda q,p=(0,0,0),r=(0,0,0):L(at(at(q,p,r),o,B))       # its own space: +Y ahead, +Z away from the glass
        for s in(-1,1):
            for k,(ln,wd,a,z) in enumerate(((.040,.030,58,.0032),(.028,.027,118,.0018))):
                def f(u,v,ln=ln,wd=wd,a=a,z=z,s=s): t=u; w=wd*(.10+.90*t**.75)*(1-.55*t**7); c=(v-.5)*w-.004*t; g=math.radians(a); dx,dy=math.sin(g),math.cos(g); X=dx*ln*t+dy*c*1.0; Y_=dy*ln*t-dx*c; return (s*(X+.002),Y_+.003,z+.0035*math.sin(t*2.6)-.0010*t+.0008*math.sin(v*9))
                def look(p,ln=ln): t=np.hypot(p[:,0],p[:,1])/ln; c=mix(flatc(p,'8a6a4a'),flatc(p,'e0c8a0'),noise3(p*V(260,260,260),3)); c=mix(c,flatc(p,'4a3430'),.85*np.maximum(sm(.07,.03,np.abs(t-.86)),sm(.05,.02,np.abs(t-.48-.05*np.sin(p[:,1]*600))))); return mix(c,flatc(p,'d88a4a'),.9*sm(.16,.10,np.abs(t-.64))*sm(.10,.05,np.abs(np.arctan2(p[:,1],np.abs(p[:,0]))-.35)))
                look.own=1; M.add('cream',Q(sheet(16,12,f,(0,0,1),True)),None) if False else M.add('cream',at(sheet(16,12,f,(0,0,1),True),C+R@o,R@B),look)
            M.add('ink',Q(cord([(s*.0012,.0135,.0040),(s*.0060,.0215,.0050),(s*.0120,.0240,.0040)],.00045,10,5)),'6a5040')
            for i in range(6): t=i/6; M.add('ink',Q(cord([(s*(.0035+.0075*t),.0180+.0055*t,.0046),(s*(.0050+.0090*t),.0160+.0055*t,.0040)],.0003,3,4)),'6a5040')
        M.add('cream',Q(ball(1,(.0040,.0085,.0040),18,14),(0,.0060,.0040)),lambda p:mix(flatc(p,'7a5a44'),flatc(p,'f0dcb8'),noise3(p*V(700,700,700),4))); M.add('cream',Q(ball(1,(.0032,.0105,.0032),18,16),(0,-.0090,.0034)),lambda p:mix(flatc(p,'6a4a38'),flatc(p,'c8a880'),.5+.5*np.sin(p[:,1]*1900))); M.add('ink',Q(ball(.0026,seg=14,rings=10),(0,.0140,.0040)),'3a2a2a')
    place(S,'Visual/Moth','lantern_moth')
def balcony_light():
    S='props/table_lantern'; T=Shape('table_lantern'); g=lambda k:grain('5a3a2a','a06c48',k); H=.62
    # a round top out of five boards, held by a rim
    n=5; w=.58/n
    for i in range(n):
        x0,x1=-.29+i*w+.0010,-.29+(i+1)*w-.0010; q=[(x,-math.sqrt(max(.283**2-x*x,0))) for x in np.linspace(max(x0,-.2825),min(x1,.2825),14)]; q=q+[(x,-z) for x,z in q[::-1]]; T.add('wood',at(plate(dense(q,.03),.030,.0035),(0,H-.031+.0008*(i%2),0),(-90,0,0)),(lambda i:lambda p:mix(streak(p,'6d4430','b07a50',i+3,2),flatc(p,'3a241c'),.6*np.exp(-((np.hypot(p[:,0]-.155,p[:,2]+.13)-.040)/.0028)**2)*sm(.60,.61,p[:,1])))(i))
    T.add('wood_dark',lathe([(.268,-.034),(.280,-.040),(.292,-.036),(.299,-.024),(.298,-.010),(.292,-.0020),(.284,-.0010),(.279,-.004),(.279,-.030)],50,110),lambda p:streak(p,'4c3026','85593f',4,0),(0,H,0))
    for i in range(12): a=i/12*TAU; T.add('brass',ball(.0042,seg=12,rings=8),'d6a040',(math.sin(a)*.2985,H-.018,math.cos(a)*.2985))
    T.add('wood_dark',block((.30,.022,.050),.9),g(9),(0,H-.043,.0)); T.add('wood_dark',block((.050,.022,.30),.9),g(10),(0,H-.044,0))
    T.add('wood_dark',lathe([(0,.115),(.030,.115),(.044,.124),(.050,.145),(.046,.172),(.034,.190),(.029,.200),(.036,.210),(.043,.222),(.034,.236),(.027,.250),(.029,.275),(.046,.300),(.055,.328),(.050,.356),(.034,.384),(.026,.410),(.024,.450),(.026,.490),(.034,.505),(.028,.518),(.036,.535),(.060,.552),(.074,.566),(0,.568)],120,56,lambda q,a:q*(1+.05*np.cos(a*8)*sm(.29,.31,q[:,1])*sm(.37,.35,q[:,1]))[:,None]*V(1,0,1)+q*V(0,1,0)),g(5)); T.add('brass',hoop(.0290,.0034,40),'c98f36',(0,.200,0)); T.add('brass',hoop(.0270,.0028,40),'c98f36',(0,.250,0))
    for i in range(3):
        a=i*TAU/3+.5; d=V(math.cos(a),0,math.sin(a)); T.add('wood_dark',cord([d*.025+V(0,.150,0),d*.075+V(0,.176,0),d*.130+V(0,.140,0),d*.172+V(0,.070,0),d*.212+V(0,.026,0),d*.240+V(0,.024,0)],lambda t:.0225-.006*t+.0035*math.sin(t*PI),44,18),g(12+i)); T.add('wood_dark',ball(1,(.027,.0165,.027),22,16),g(16+i),d*.243+V(0,.0175,0))
        for k in(-1,0,1): e=V(math.cos(a+k*.55),0,math.sin(a+k*.55)); T.add('wood_dark',ball(.0098,(1,.85,1),14,10),g(18+k),d*.243+e*.023+V(0,.010,0))
    # the lantern: forged ribs that bulge, a hood with stars cut into it
    o=V(-.02,H,-.05); K=lambda q,p=(0,0,0),r=(0,0,0):at(at(q,p,r),o); fe='4a4350'
    T.add('iron',K(lathe([(0,.0),(.098,.0),(.1010,.004),(.0990,.010),(.0900,.0150),(.0930,.021),(.0880,.026),(.0780,.0265),(.0600,.0225),(0,.0225)],50,72)),fe,g=.5)
    for i in range(4): a=(i+.5)*TAU/4; T.add('brass',K(ball(.0100,(1,.7,1),16,10),(math.sin(a)*.088,-.0005+.006,math.cos(a)*.088)),'c98f36')
    for i in range(8):
        a=i/8*TAU; d=V(math.sin(a),0,math.cos(a)); T.add('iron',K(cord([d*.082+V(0,.022,0),d*.0930+V(0,.075,0),d*.0965+V(0,.140,0),d*.0920+V(0,.210,0),d*.0820+V(0,.262,0)],.0040,26,10)),fe,g=.5)
    for y,r in((.088,.0945),(.200,.0930)): T.add('iron',K(hoop(r,.0032,72),(0,y,0)),fe,g=.5)
    for i in range(8): a=(i+.5)/8*TAU; q=V(math.sin(a)*.0935,.200,math.cos(a)*.0935); T.add('brass',K(plate(crescent(.0120,26) if i%2 else star(.0110,5,.45),.0028,.0009),q-V(0,.018,0)+V(math.sin(a),0,math.cos(a))*-.001,(0,math.degrees(a),0)),'d6a040'); T.add('brass',K(cord([q,q-V(0,.008,0)],.0011,3,6)),'c98f36')
    T.add('iron',K(lathe([(.060,.2575),(.0980,.2560),(.1060,.2600),(.1080,.2660),(.1030,.2700),(.0920,.2760),(.0700,.2920),(.0480,.3130),(.0330,.3260),(.0270,.3340),(0,.3345)],50,96,lambda q,a:q*(1+.030*np.abs(np.cos(a*4))*sm(.03,.09,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1)+q*V(0,1,0))),fe,g=.5)
    for i in range(8): a=(i+.5)/8*TAU; T.add('brass',K(at(plate(star(.0105,5,.45),.0024,.0008),(0,0,0),rot(0,math.degrees(a),0)@rot(-52,0,0)),(math.sin(a)*.0790,.2875,math.cos(a)*.0790)),'e6b54e')
    T.add('brass',K(lathe([(0,.332),(.0260,.332),(.0275,.338),(.0200,.344),(.0170,.352),(.0220,.360),(.0150,.367),(0,.368)],30,40)),'c98f36'); T.add('brass',K(cord([V(math.sin(t)*.0430,.4010-math.cos(t)*.0400,0) for t in np.linspace(0,TAU,60)],.0050,0,12)),'d6a040'); T.add('wood_dark',K(cord([V(math.sin(t)*.0430,.4010-math.cos(t)*.0400,0) for t in np.linspace(PI-.75,PI+.75,20)],lambda t:.0072+.0014*math.sin(t*PI),0,14)),g(22))
    # a candle that has seen some evenings
    def run(q,a): y=q[:,1]; d=sm(.098,.060,y)*0+np.where(y>.02,(.0035*np.sin(a*3+1)+.0022*np.sin(a*7))*sm(.02,.09,y),0); s=.0030*np.maximum(np.sin(a*5+.6),0)*sm(.095,.080,y); return np.stack([q[:,0]*(1+s/.030),y+d*(np.hypot(q[:,0],q[:,2])>.012),q[:,2]*(1+s/.030)],1)
    T.add('wax',K(lathe([(0,.0220),(.0400,.0220),(.0420,.0250),(.0360,.0290),(.0310,.0340),(.0295,.060),(.0285,.0900),(.0270,.0985),(.0210,.0985),(.0120,.0930),(0,.0920)],60,48,run)),lambda p:mix(flatc(p,'f0dcb0'),flatc(p,'c89a62'),sm(.68,.63,p[:,1])*.6)); T.add('ink',K(cord([(0,.091,0),(.0008,.104,.0004),(.0016,.1145,0)],.0018,8,8)),'241c1c')
    # what somebody left beside it: a mug of tea gone cold, a book with a leaf in it, their spectacles
    m=V(.170,H,.100); glaze=lambda p:mix(mix(flatc(p,'8a5a40'),flatc(p,'c08a60'),noise3(p*V(120,120,120),3)),mix(flatc(p,'3f6a70'),flatc(p,'8ab8a8'),noise3(p*V(60,60,60),4)),sm(-.003,.003,p[:,1]-H-.026-.007*np.sin(np.arctan2(p[:,0]-.17,p[:,2]-.10)*3+.6)-.004*np.sin(np.arctan2(p[:,0]-.17,p[:,2]-.10)*7)))
    T.add('cream',at(lathe([(0,.0010),(.0280,.0010),(.0320,.004),(.0350,.014),(.0375,.034),(.0385,.054),(.0400,.0660),(.0392,.0690),(.0370,.0680),(.0350,.056),(.0340,.040),(0,.038)],70,60,lambda q,a:q*(1+.008*np.sin(q[:,1]*520))[:,None]*V(1,0,1)+q*V(0,1,0)),m),glaze); T.add('ink',at(lathe([(0,.0540),(.0340,.0545),(.0353,.0552),(.0350,.052),(0,.052)],10,44),m),lambda p:mix(flatc(p,'4a2414'),flatc(p,'8a4a24'),sm(.026,.035,np.hypot(p[:,0]-.17,p[:,2]-.10))))
    T.add('cream',at(cord([(.0360,.0580,0),(.0540,.0590,0),(.0620,.0430,0),(.0560,.0240,0),(.0350,.0170,0)],lambda t:.0062-.0010*math.sin(t*PI),34,14),m,rot(0,-20,0)),glaze); T.add('silver',at(cord([(-.012,.045,-.010),(-.030,.0725,-.020),(-.046,.094,-.030)],lambda t:.0022+.0010*t,12,10),m),'c8c4c8'); T.add('silver',at(ball(1,(.0052,.0080,.0024),16,12),m+V(-.050,.099,-.0325),(0,55,28)),'c8c4c8')
    tome(T,.172,.030,.128,(-.075,H,.165),24,'leaf',seed=4); Rb=rot(0,24,0); b=lambda x,y,z:V(-.075,H,.165)+Rb@V(x,y,z)
    T.add('red_cap',sweep([b(.030,.0160,-.050),b(.032,.0160,-.074),b(.036,.0060,-.088),b(.040,.0022,-.104)],lambda t:boxy(.0085,.0010,10,4),16,(0,1,0)),'a8352f'); T.add('leaf_orange',at(leafy(.034,.021,.2,.15,.03),b(-.052,.0170,-.050),rot(-4,24+172,0)),veins('b5662c','e0a050',.021,.034,6))
    for s in(-1,1): T.add('brass',at(hoop(.0165,.0013,34),b(.004+s*.0205,.0335,.002),Rb@rot(6,0,0)),'d6a040'); T.add('brass',cord([b(.004+s*.0365,.0340,.002),b(.004+s*.040,.0335,-.012),b(.004+s*.030,.0322,-.044),b(.004+s*.026,.0318,-.050)],.0010,16,6),'d6a040')
    T.add('brass',cord([b(-.0005,.0340,.000),b(.004,.0355,-.0035),b(.0085,.0340,.000)],.0012,10,6),'d6a040')
    place(S,'Visual/Model','table_lantern')
def duck():
    # a rubber duck that looks along -Z; it wears the hat
    hull=join(.022,ell((0,.030,.004),(.043,.032,.056)),ell((0,.036,-.030),(.034,.033,.030)),cap((0,.040,.046),(0,.066,.074),.022,.0085)); hull=join(.010,hull,mirror(ell((.040,.041,.010),(.0105,.0190,.0330),(8,-7,0))),mirror(ell((.040,.050,.036),(.0070,.0100,.0170),(24,-10,0))))
    neck=join(.016,hull,cap((0,.052,-.030),(0,.078,-.034),.024,.024)); f=join(.010,neck,ell((0,.092,-.036),(.0325,.0310,.0325))); f=join(.008,f,mirror(ell((.0165,.086,-.056),(.0125,.0110,.0100))))
    D=Shape('tub_duck'); fe=lambda p:.5+.5*np.sin(p[:,2]*430+np.sin(p[:,1]*240)*1.4)
    D.add('cream',skin(f,(-.065,-.01,-.085),(.065,.135,.095),.0017),lambda p:mix(mix(flatc(p,'e8a020'),flatc(p,'ffd84a'),sm(.0,.085,p[:,1])),flatc(p,'c87a18'),np.clip(.40*sm(.012,.0,p[:,1])+.30*sm(.036,.044,np.abs(p[:,0]))*sm(.62,.95,fe(p))*sm(-.02,.0,p[:,2]),0,1)))
    bill=join(.005,ell((0,.0865,-.0755),(.0175,.0062,.0165),(8,0,0)),ell((0,.0800,-.0715),(.0140,.0046,.0130),(-6,0,0))); bill=join(.004,bill,ell((0,.0935,-.066),(.0085,.0060,.0080))); D.add('cream',skin(bill,(-.03,.065,-.10),(.03,.105,-.045),.0011),lambda p:mix(flatc(p,'f08a30'),flatc(p,'a84818'),.8*sm(.0016,.0006,np.abs(p[:,1]-.0828-.05*(p[:,2]+.0755)*-1*0))*sm(-.055,-.06,p[:,2])+.7*sm(.0022,.0012,np.hypot(np.abs(p[:,0])-.0048,p[:,2]+.0760))*sm(.088,.090,p[:,1])))
    for s in(-1,1): e=V(s*.0190,.0945,-.0625); D.add('cream',ball(1,(.0072,.0088,.0052),20,14),'fff4e0',e,(0,-s*28,0)); D.add('ink',ball(1,(.0050,.0064,.0040),18,12),'1c1418',e+V(s*.0010,-.0004,-.0028),(0,-s*28,0)); D.add('cream',ball(.0016,seg=10,rings=8),'ffffff',e+V(-s*.0006,.0028,-.0066))
    def slump(q,g): y=q[:,1]; t=np.clip(y/.080,0,1); return np.stack([q[:,0]*(1+.05*np.sin(y*300)*t)+.017*sm(.45,1.,t),y+.0024*np.sin(g*3)*(np.hypot(q[:,0],q[:,2])>.034),q[:,2]*(1+.05*np.sin(y*300)*t)+.012*sm(.45,1.,t)],1)
    hat=[(0,.0),(.0460,-.0010),(.0490,.0014),(.0470,.0042),(.0310,.0070),(.0278,.0120),(.0225,.0300),(.0145,.0500),(.0070,.0680),(.0025,.0780),(0,.0790)]; D.add('plum',at(lathe(hat,50,56,slump),(0,.1135,-.029),(-7,0,5)),cloth('4c2446','8a4a7c',4)); D.add('amber',at(lathe([(.0270,.0062),(.0308,.0075),(.0302,.0125),(.0280,.0150),(.0250,.0150)],16,48),(0,.1135,-.029),(-7,0,5)),cloth('b5792c','e8b050',5)); D.add('brass',at(plate(star(.0068,5,.45),.0022,.0007),(0,.1235,-.0598),(-6,180,0)),'f0cc70')
    place('props/hot_tub','Visual/Duck/Model','tub_duck')
def wand():
    # held between -.06 and .06: there it stays as thick as it was
    T=Shape('wand_stick'); ax=[(0,0,.0730),(0,.001,.030),(.001,0,-.040),(-.002,.002,-.140),(.002,0,-.240),(0,.001,-.3280)]; Zs=[-.330,-.30,-.24,-.14,-.075,-.045,.03,.0735]; Rs=[.0040,.0050,.0064,.0080,.0092,.0098,.0100,.0114]
    P=spline(ax,90); T_,X,U=frames(P,(0,1,0)); k=36; g=np.arange(k)/k*TAU; rows=[]
    for i,p in enumerate(P):
        z=p[2]; r=np.interp(z,Zs,Rs); tw=sm(-.070,-.100,z); a=g; q=r*(1+tw*(.13*np.abs(np.cos(a*1.5-z*95))-.05)+tw*.14*sum(math.exp(-((z-c)/.0085)**2)*np.maximum(np.cos(a-b),0)**2 for c,b in((-.118,.6),(-.176,3.4),(-.226,1.9),(-.272,5.2)))+.02*np.sin(a*5+z*200)*(1-tw)); rows.append(p+X[i]*(np.cos(a)*q)[:,None]+U[i]*(np.sin(a)*q)[:,None])
    s=grid([P[:1]]+rows+[P[-1:]],False,None,None,'rope'); s.axis=V(0,0,1); T.add('wood_dark',s,lambda p:mix(streak(p,'4c2c20','a06a46',5,2,1.6),flatc(p,'2f1a14'),.55*sm(-.070,-.100,p[:,2])*sm(.45,.15,np.abs(np.cos(np.arctan2(p[:,1],p[:,0])*1.5-p[:,2]*95)))))
    # a vine of brass that winds up it, with leaves; a grip bound in cord; a moon at the end
    def on(z,a,l=.0012): i=int(np.argmin(np.abs(P[:,2]-z))); r=np.interp(z,Zs,Rs)*1.06+l; return P[i]*V(1,1,0)+V(math.cos(a)*r,math.sin(a)*r,z)
    T.add('brass',cord([on(z,z*62+1) for z in np.linspace(-.082,-.268,60)],lambda t:.00115-.0006*t,0,8),'e0ac45')
    for z in(-.110,-.146,-.182,-.216): a=z*62+1; T.add('brass',at(leafy(.013,.0066,.5,.3,0,5,7),on(z,a),aim(V(math.cos(a+.9)*.55,math.sin(a+.9)*.55,-1),0)),'e6b54e')
    for z,w in((-.0640,.0016),(-.0600,.0011),(.0610,.0013)): i=int(np.argmin(np.abs(P[:,2]-z))); T.add('brass',at(hoop(np.interp(z,Zs,Rs)+.0006,w,36),P[i],(90,0,0)),'e6b54e')
    T.add('brass',at(lathe([(0,-.004),(.0118,-.004),(.0126,0),(.0112,.0042),(.0070,.0066),(.0052,.0090),(0,.0095)],20,32),(0,0,.0720),stand((0,0,1))),'d6a040'); T.add('brass',at(plate(crescent(.0098,30),.0040,.0013),(0,0,.0890),rot(0,90,0)@rot(0,0,90)),'f0c55c')
    for i in range(4): a=i/4*TAU+.4; T.add('wood_dark',cord([(math.cos(a)*.0036,math.sin(a)*.0036+.001,-.318),(math.cos(a)*.0082,math.sin(a)*.0082+.001,-.328),(math.cos(a)*.0074,math.sin(a)*.0074+.001,-.340),(math.cos(a)*.0030,math.sin(a)*.0030+.001,-.349)],lambda t:.0015-.0008*t,14,8),'7a4c34')
    place('player/wand','Grip/Stick','wand_stick',['Grip/Rings'])
def binding():
    S='grimoire/grimoire'; lea=lambda k:(lambda p:mix(flatc(p,'3c1c3a'),flatc(p,'7a4070'),sm(.28,.78,noise3(p*V(26,26,26),k)))*(.80+.36*noise3(p*V(420,420,420),k+1))[:,None]*(1+.55*sm(.120,.133,np.abs(p[:,1]))+.0*p[:,0])[:,None])
    for side,name in((-1,'grimoire_front'),(1,'grimoire_back')):
        T=Shape(name); half='Book/%sHalf/'%('Left' if side<0 else 'Right'); B=lambda q,p=(0,0,0),r=(0,0,0):at(at(q,p,r),(0,0,0),rot(0,180,0))          # what is made to look to +Z looks away from the reader
        T.add('plum',block((.188,.266,.0052),1.),lea(3+side)); f=-.0026
        # gold tooling: a double line, vines in the corners, stars strewn between
        for k,w in((.0835,.0010),(.0790,.0006)): T.add('brass',loop([(x,y,-.0027) for x,y in dense([(-k,-k-.0390),(k,-k-.0390),(k,k+.0390),(-k,k+.0390)],.004)],w,240,6),'d6a040')
        for sx in(-1,1):
            for sy in(-1,1):
                c=V(sx*.0790,sy*.1180,0); q=[(0,0),(-.034,0),(-.030,-.006),(-.021,-.006),(-.0165,-.0135),(-.0135,-.0165),(-.006,-.021),(-.006,-.030),(0,-.034)]; q=[(sx*x*-1,sy*y) for x,y in q]; 
                T.add('brass',B(plate(dense(q,.004),.0024,.0008),(-sx*.0935*-1*-1 if False else -sx*.0932,sy*.1322,.0018)) if False else B(plate(dense([(-sx*(.0932+x),sy*(.1322+y)) for x,y in((0,0),(-.034,0),(-.030,-.006),(-.021,-.006),(-.0165,-.0135),(-.0135,-.0165),(-.006,-.021),(-.006,-.030),(0,-.034))],.004),.0026,.0009),(0,0,.0020)),lambda p:flatc(p,'c98f36')*(.78+.40*noise3(p*V(130,130,130),4))[:,None])
                T.add('brass',B(ball(1,(.0042,.0042,.0026),16,10),(-sx*.0855,sy*.1245,.0044)),'f0cc70')
                T.add('brass',B(cord([(-sx*.060,sy*.118,.0027),(-sx*.048,sy*.110,.0027),(-sx*.052,sy*.098,.0027),(-sx*.060,sy*.100,.0027),(-sx*.058,sy*.106,.0027)],.0008,24,6)),'d6a040'); T.add('brass',B(cord([(-sx*.074,sy*.100,.0027),(-sx*.066,sy*.086,.0027),(-sx*.070,sy*.074,.0027),(-sx*.075,sy*.079,.0027)],.0008,20,6)),'d6a040')
                T.add('brass',B(plate(star(.0058,5,.42),.0010,.0003),(-sx*.044,sy*.074,.0024)),'f0c55c')
        if side<0:
            # a sun with a teal stone, its rays laid in gold, the moon's phases above and below
            T.add('brass',B(turnz(lathe([(.029,-.001),(.0300,.0020),(.0330,.0032),(.0355,.0026),(.0375,.0036),(.0400,.0024),(.0410,-.001)],20,84)),(0,0,.0026)),'d6a040')
            for i in range(16): a=i/16*TAU; l=.0165 if i%2==0 else .0100; T.add('brass',B(sweep([V(math.sin(a)*(.0425+l*t)+math.cos(a)*.0016*math.sin(t*6)*(i%2==0),math.cos(a)*(.0425+l*t)-math.sin(a)*.0016*math.sin(t*6)*(i%2==0),.0030) for t in np.linspace(0,1,10)],lambda t:boxy(max(.0004,.0050*(1-t)**.8),max(.0004,.0020*(1-.6*t)),10,2.6),0,(0,0,1))),'f0c55c')
            T.add('ink',B(plate(disc(.0295,50),.0010,.0003),(0,0,.0024)),'241a34'); T.add('brass',B(plate(star(.0240,8,.55),.0022,.0008),(0,0,.0028)),'d6a040'); T.add('brass',B(ring_z(.0118,.0014,36),(0,0,.0052)),'f0cc70'); T.add('teal_glow',B(ball(1,(.0106,.0106,.0052),28,18),(0,0,.0048)),None)
            for sy in(-1,1):
                for i in range(5): X=(i-2)*.0175; k=abs(i-2); T.add('brass',B(plate(disc(.0062,24),.0012,.0004) if k==0 else plate([(x if i<2 else -x,y) for x,y in crescent(.0062 if k==1 else .0050,22,)][::1 if i<2 else -1],.0012,.0004),(X,sy*.0905,.0024)),'f0c55c')
        else:
            T.add('brass',B(plate(crescent(.030,44),.0024,.0009),(-.003,0,.0024)),'d6a040'); T.add('brass',B(plate(star(.0130,5,.45),.0024,.0008),(.0135,.002,.0024)),'f0c55c'); T.add('brass',loop([(math.sin(a)*.045,math.cos(a)*.058,-.0027) for a in np.linspace(0,TAU,60,False)],.0008,120,6),'d6a040')
            for i in range(12): a=i/12*TAU; T.add('brass',B(plate(star(.0034,5,.42),.0010,.0003),(math.sin(a)*.0505,math.cos(a)*.0640,.0024)),'f0c55c')
        place(S,half+'Cover',name,[half+'Corner',half+'Corner2']+([half+q for q in('Seal','Seal2','Ray','Ray2','Ray3','Ray4','Ray5','Ray6','Gem')] if side<0 else []),stay=True)
    T=Shape('grimoire_spine'); sec=np.array([(-.015,.0030),(-.0135,-.0012),(-.008,-.0034),(0,-.0044),(.008,-.0034),(.0135,-.0012),(.015,.0030)]); T.add('plum',sweep([(0,y,0) for y in np.linspace(-.133,.133,24)],lambda t:sec,0,(0,0,1)),lea(8))
    for y in(-.100,-.050,0,.050,.100): T.add('brass',sweep([(x,y,-.0044*(1-(x/.0165)**2)-.0005+.0032*(x/.0165)**2) for x in np.linspace(-.0163,.0163,14)],lambda t:boxy(.0062,.0040,12,3),0,(0,1,0)),lambda p:flatc(p,'c98f36')*(.78+.40*noise3(p*V(130,130,130),4))[:,None])
    for y in(-.075,-.025,.025,.075): T.add('brass',at(plate(star(.0062,5,.45),.0012,.0004),(0,y,-.0044),(0,180,0)),'f0c55c')
    place(S,'Book/Spine/Back','grimoire_spine',['Book/Spine/Band','Book/Spine/Band2','Book/Spine/Band3'],stay=True)
def jar():
    # the universe in a jar: a carved foot for the shelf, a cork that was sealed more than once, and the label everybody ignores
    S='props/jar_universe'; T=Shape('jar_foot'); T.add('wood_dark',lathe([(0,.0),(.112,.0),(.119,.004),(.116,.010),(.106,.013),(.109,.018),(.104,.024),(.092,.0265),(.088,.0230),(0,.0230)],50,90),grain('4c3026','85593f',4))
    for i in range(12):
        a=i/12*TAU; d=V(math.sin(a),0,math.cos(a)); T.add('brass',at(plate([(x if i%4<2 else -x,y) for x,y in crescent(.0055,20)][::1 if i%4<2 else -1] if i%2 else star(.0052,5,.45),.0016,.0005),d*.1165+V(0,.0070,0),(0,math.degrees(a),0)),'e0ac45')
    T.add('brass',hoop(.0905,.0026,80),'c98f36',(0,.0232,0))
    C=Shape('jar_cork'); C.add('brass',hoop(.0945,.0085,60),'c98f36',(0,.402,0)); C.add('wood_light',lathe([(0,.398),(.083,.398),(.086,.42),(.090,.452),(.084,.463),(0,.464)],40,48),lambda p:mix(flatc(p,'8a6038'),flatc(p,'d8ac74'),noise3(p*V(110,110,110),3)))
    def drip(q,a): y=q[:,1]; r=np.hypot(q[:,0],q[:,2]); l=.013*np.maximum(np.sin(a*4+.5),-.4)+.010*np.sin(a*7+2); return np.stack([q[:,0]*(1+.03*np.sin(a*9)),y-l*sm(.458,.440,y)*(r>.07),q[:,2]*(1+.03*np.sin(a*9))],1)
    C.add('red_cap',lathe([(0,.480),(.050,.481),(.076,.478),(.0915,.468),(.0960,.455),(.0955,.440),(.0925,.434),(.0895,.440),(.088,.455),(0,.460)][::-1],70,96,drip),lambda p:mix(flatc(p,'7a1f22'),flatc(p,'c84a40'),noise3(p*V(40,40,40),6))); C.add('red_cap',at(lathe([(0,.0),(.030,.0),(.033,.004),(.028,.007),(.024,.0045),(0,.0045)],24,40),(0,.4795,0)),'a8352f'); C.add('red_cap',at(plate(star(.018,6,.5),.003,.001),(0,.4835,0),(-90,0,0)),'c84a40')
    for i in range(3): C.add('rope',hoop(.0915,.0042,60),twine('b5966a','7a5c3c'),(0,.3705+.0072*i,0),(3*(i-1),0,2)) 
    G=Shape('jar_tag'); o=[(-.046,-.022),(.040,-.0235),(.045,-.018),(.0445,.017),(.030,.0255),(-.030,.0245),(-.0455,.012)]; G.add('cream',plate(dense(o,.004),.0024,.0007),lambda p:mix(flatc(p,'c8a878'),flatc(p,'f0dcb4'),noise3(p*V(60,60,60),3)-.35*sm(.036,.046,np.abs(p[:,0]))),(0,0,-.0012)); G.add('brass',ring_z(.0042,.0012,24,.8),'d6a040',(0,.0185,.0012)); G.add('rope',cord([(0,.0185,.002),(-.004,.034,-.002),(-.010,.056,-.012)],.0016,12,8),twine('b5966a','7a5c3c'))
    place(S,'Visual/Stand','jar_foot'); place(S,'Visual/Jar/Cork','jar_cork'); place(S,'Visual/Jar/Tag/Paper','jar_tag')
run('instruments',jar,lute,telescope,lantern,balcony_light,duck,wand,binding)
