# The five jars with labels (props/specimens.gd): an eye, something from the drain, a mandrake, a koi of ink, and
# a moonflower. Scene: dev/shelves50.py. The eye's measures are in props/curiosities/eye.gdshader as well.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from minikit import *
from carve import grain,twine,leather
C='res://props/curiosities/'; GLASS,FLESH,WIGGLE,DRY,EYE,KOI=C+'clear_glass.tres',C+'flesh.tres',C+'specimen.tres',C+'little_things.tres',C+'eye.tres',C+'koi.tres'
SPEC=[[(.040,.0),(.052,.003),(.0555,.012),(.0560,.110),(.0520,.128),(.0440,.138),(.0430,.146),(.0470,.150)],[(.042,.0),(.056,.004),(.0620,.020),(.0620,.120),(.0570,.150),(.0450,.166),(.0425,.176),(.0460,.181)],[(.036,.0),(.046,.003),(.0490,.014),(.0490,.150),(.0450,.172),(.0360,.184),(.0350,.192),(.0390,.197)],[(.046,.0),(.060,.004),(.0640,.018),(.0610,.070),(.0500,.098),(.0440,.106),(.0440,.114),(.0480,.118)],[(.030,.0),(.044,.004),(.0540,.026),(.0580,.060),(.0520,.096),(.0360,.122),(.0280,.140),(.0275,.152),(.0315,.157)]]
FILL=[.112,.142,.150,.092,0]
def new(n,mat=FLESH,seen=False): H=Hero(n,group='sp_'+n,seen=seen); H.reach=.006; return H,Site(H,mat)
def rim(prof,y): p=np.array(prof); return float(np.interp(y,p[:,1],p[:,0]))
def soft(prof):         # no corners where the glass turns
    P=[V(*q,0) for q in prof]; Q=[P[0]]
    for a,b,c in zip(P,P[1:],P[2:]):
        k=min(.49,.016/max(np.linalg.norm(b-a),1e-9)),min(.49,.016/max(np.linalg.norm(c-b),1e-9)); u,w=b+(a-b)*k[0],b+(c-b)*k[1]; Q+=[(1-t)**2*u+2*t*(1-t)*b+t*t*w for t in np.linspace(0,1,6)]
    return [(q[0],q[1]) for q in Q+[P[-1]]]
def jars():
    for i,prof in enumerate(SPEC):
        n='specimen_%d'%i; o=soft(prof); lip=[(prof[-1][0]+.0006,prof[-1][1]+.0014),(prof[-1][0]-.0016,prof[-1][1]+.0022)]
        G=Hero(n+'_glass',group=n); inn=[(max(r-.0032,.0),y+(.004 if y<.01 else 0)) for r,y in o][::-1]; G.put(GLASS,shell([(0,.004)]+o+lip+inn+[(0,.008)],130,64))
        if FILL[i]:
            Q=Hero(n+'_liquid',group=n+'q'); ys=np.linspace(.008,FILL[i],30); Q.put(C+'specimen_liquid.tres',lathe([(0,.0078)]+[(rim(o,q)-.0036,q) for q in ys]+[(rim(o,FILL[i])-.0046,FILL[i]-.0007),(0,FILL[i]-.0008)],0,56),tint=1.0)
        r=rim(prof,.026); Z=Shape(n+'_label'); w,h=(.0440,.0275); e=lambda t,k:.0004*math.sin(t*9+k)+.0002*math.sin(t*21+k*2)
        def paper(u,v,i=i,r=r): a=((u-.5)*w+e(v,i)*(abs(u-.5)*2)**6*np.sign(u-.5))/r; q=r+.0005+.0022*sm(.86,1.,u)*sm(.72,1.,v)*(i%2)+.0018*sm(.14,0.,u)*sm(.75,1.,v)*(1-i%2); return V(math.sin(a)*q,.0125+h*v+e(u,i+3)*(abs(v-.5)*2)**6,math.cos(a)*q)
        def aged(p,i=i,r=r): x=np.arctan2(p[:,0],p[:,2])*r/w*2; y=(p[:,1]-.0125)/h*2-1; d=np.maximum(np.abs(x),np.abs(y)); c=mix(dy('efe0bc')[None],dy('c49a5e')[None],np.clip(sm(.80,1.02,d+.25*(noise3(p*260,i)-.5))+.7*sm(.60,.72,noise3(p*120,i+4)),0,1)); return np.minimum(c*.86,1.97)
        Site(Z,DRY).add(sheet(64,44,paper,(0,0,1),True),aged)
def lids():
    y=[p[-1][1] for p in SPEC]; r=[p[-1][0] for p in SPEC]
    # a brass screw top with ribs all around, an eye on top of it
    H=Shape('specimen_0_lid'); H.add('brass',lathe([(0,y[0]-.004),(r[0]+.0010,y[0]-.012),(r[0]+.0030,y[0]-.010),(r[0]+.0036,y[0]+.006),(r[0]+.0010,y[0]+.0098),(r[0]-.006,y[0]+.0108),(r[0]-.009,y[0]+.0096),(0,y[0]+.0100)],60,170,lambda q,g:q*(1+.018*np.sin(g*42)*sm(y[0]-.010,y[0]-.006,q[:,1])*sm(y[0]+.007,y[0]+.004,q[:,1])*sm(.02,.04,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1)+q*V(0,1,0)),'d09a3e')
    H.add('brass',hoop(r[0]+.0030,.0011,80),'b07a2c',(0,y[0]-.0105,0)); H.add('brass',ball(.0135,(1,.30,.60),30,14),'e2b450',(0,y[0]+.0104,0)); H.add('brass',ball(.0050,(1,.7,1),20,12),'6a4a24',(0,y[0]+.0138,0)); ro=SPEC[0]
    H.add('rope',cord([(math.sin(a)*.0452,.1400+.0006*math.sin(a*5),math.cos(a)*.0452) for a in np.linspace(0,TAU,30)],.0011,70,8),twine('d8c094','a08050')); H.add('rope',cord([(.0165,.1400,.0425),(.0230,.1330,.0480),(.0258,.1225,.0530)],.0008,20,7),'c8ac7c')
    def tag(p): return np.minimum(mix(dy('d8b06a')[None],dy('f0d69a')[None],noise3(p*160,2)),1.97)
    Site(H,DRY).add(plate([(-.0085,.0105),(-.0055,.0140),(.0055,.0140),(.0085,.0105),(.0085,-.0110),(-.0085,-.0110)],.0011,.0004),tag,(.0262,.1100,.0538),(4,24,-4)); H.add('brass',hoop(.0015,.0005,18),'d6a040',(.0258,.1213,.0550),(90,24,0))
    # a wooden stopper that is held down by wire, for good reasons
    H=Shape('specimen_1_lid'); H.add('wood_dark',lathe([(0,y[1]-.012),(r[1]-.0055,y[1]-.012),(r[1]-.0040,y[1]+.0015),(r[1]+.0040,y[1]+.0024),(r[1]+.0060,y[1]+.0070),(r[1]+.0036,y[1]+.0125),(r[1]-.004,y[1]+.0150),(.017,y[1]+.0180),(0,y[1]+.0186)],60,64),grain('5a3828','8a5a3c',2)); H.add('clay',hoop(r[1]+.0006,.0019,60),'a8483c',(0,y[1]+.0012,0)); w='5e5a62'
    H.add('silver',cord([(math.sin(a)*.0446,.1745,math.cos(a)*.0446) for a in np.linspace(0,TAU,40)],.0012,90,8),w)
    for s in(-1,1): H.add('silver',cord([(s*.0446,.1745,0),(s*.0535,.1800,.0),(s*.0545,y[1]+.0100,.0),(s*.0350,y[1]+.0215,.0),(0,y[1]+.0225,0)],.0013,40,8),w); H.add('silver',ball(.0026,(1,1,1),14,10),w,(s*.0452,.1745,0))
    H.add('silver',cord([(.0040,.1745,.0446),(.0045,.1660,.0500),(0,.1600,.0545),(-.0045,.1660,.0500),(-.0040,.1745,.0446)],.0013,40,8),w); H.add('brass',lathe([(0,0),(.0075,0),(.0082,.0016),(.0060,.0030),(0,.0032)],20,30),'c08a38',(0,y[1]+.0205,0))
    # cloth over the cork, tied down twice, and a little bell that must not ring
    H=Shape('specimen_2_lid'); q=lathe([(0,y[2]+.0125),(.020,y[2]+.0128),(r[2]-.006,y[2]+.0105),(r[2]+.0012,y[2]+.0030),(r[2]-.0005,y[2]-.0070),(r[2]+.0030,y[2]-.0110),(r[2]+.0100,y[2]-.0185),(r[2]+.0128,y[2]-.0260),(r[2]+.0116,y[2]-.0262),(r[2]+.0080,y[2]-.0185),(r[2]+.0010,y[2]-.0110)],90,190,lambda q,g:q*(1+(.085*np.sin(g*13)+.03*np.sin(g*5+1))*sm(y[2]-.006,y[2]-.022,q[:,1])+.012*np.sin(g*13)*sm(y[2]+.006,y[2]-.004,q[:,1]))[:,None]*V(1,0,1)+q*V(0,1,0)+np.stack([0*g,.0030*np.sin(g*4+2)*sm(y[2]-.014,y[2]-.026,q[:,1]),0*g],1))
    def patch(p): a=np.arctan2(p[:,0],p[:,2]); d=np.hypot(p[:,0],p[:,2]); s=(np.abs(((a*8/TAU)%1)-.5)<.07)&(np.abs(((d*70+p[:,1]*40)%1)-.5)<.12); return np.minimum(np.where(s[:,None],dy('e8c878')[None],mix(dy('6a3a68')[None],dy('8d5688')[None],noise3(p*120,3)))*(.82+.34*noise3(p*V(700,500,700),5))[:,None],1.97)
    Site(H,DRY).add(q,patch)
    for dy_,k in((-.0062,0),(-.0088,1)): H.add('rope',cord([(math.sin(a)*(r[2]+.0010),y[2]+dy_+.0005*math.sin(a*3+k),math.cos(a)*(r[2]+.0010)) for a in np.linspace(0,TAU,30)],.0014,80,8),twine('e0c89c','a88858'))
    z=r[2]+.0020; yy=y[2]-.0075; H.add('rope',cord([(0,yy,z),(.0110,yy+.0050,z+.0045),(.0135,yy-.0030,z+.0030),(.0010,yy-.0004,z+.0008),(-.0110,yy+.0052,z+.0045),(-.0135,yy-.0030,z+.0030),(0,yy,z)],.0011,60,8),twine('e0c89c','a88858')); [H.add('rope',cord([(0,yy,z+.0010),(s*.0060,yy-.0110,z+.0090),(s*(.0085 if s>0 else .0052),yy-.0230,z+.0125)],.0010,24,8),twine('e0c89c','a88858')) for s in(-1,1)]
    H.add('brass',lathe([(0,.0100),(.0020,.0098),(.0042,.0070),(.0050,.0030),(.0068,.0004),(.0060,0),(.0046,.0020),(0,.0030)],40,28),'d6a040',(.0085,yy-.0330,z+.0125)); H.add('brass',ball(.0016,(1,1,1),12,8),'b8822c',(.0085,yy-.0335,z+.0125))
    # a dome of brass, polished by somebody who took great care of what is in there
    H=Shape('specimen_3_lid'); H.add('brass',lathe([(0,y[3]-.003),(r[3]+.0010,y[3]-.003),(r[3]+.0040,y[3]-.0010),(r[3]+.0044,y[3]+.0024),(r[3]+.0014,y[3]+.0046),(r[3]-.0002,y[3]+.0100),(r[3]-.0060,y[3]+.0190),(r[3]-.0180,y[3]+.0262),(.012,y[3]+.0296),(.0060,y[3]+.0310),(.0050,y[3]+.0350),(.0086,y[3]+.0385),(.0098,y[3]+.0430),(.0070,y[3]+.0480),(0,y[3]+.0500)],110,64),'d8a444'); H.add('brass',hoop(r[3]+.0004,.0012,70),'a87428',(0,y[3]+.0070,0)); H.add('clay',hoop(r[3]-.001,.0022,60),'b0605a',(0,y[3]-.0045,0))
    for i in range(12): a=i*TAU/12; H.add('brass',ball(.0022,(1,1,.6),12,8),'f0c664',(math.sin(a)*(r[3]-.0020),y[3]+.0135,math.cos(a)*(r[3]-.0020)),(0,math.degrees(a),0))
    # a cork under far too much sealing wax
    H=Shape('specimen_4_lid'); Site(H,DRY).add(lathe([(0,y[4]-.022),(r[4]-.0085,y[4]-.022),(r[4]-.0045,y[4]+.001),(r[4]-.0030,y[4]+.0130),(r[4]-.0070,y[4]+.0170),(0,y[4]+.0180)],50,44),gr('8a5c34','cc9c62',420,7,.4))
    def drip(q,g): d=np.clip(np.sin(g*3+.6),0,1)**2*.020+np.clip(np.sin(g*5+2),0,1)**3*.012; k=sm(y[4]+.004,y[4]-.010,q[:,1]); e=np.stack([0*g,-d*k,0*g],1); w=q+e; o=np.interp(w[:,1],[p[1] for p in SPEC[4]],[p[0] for p in SPEC[4]]); h=np.hypot(q[:,0],q[:,2]); s=np.where(k>0,np.minimum(h,np.maximum(h,o+.0016)*1.)/np.maximum(h,1e-6),1.); s=np.where(k>.5,(o+.0014)/np.maximum(h,1e-6),1.)*k+(1-k); return w*np.stack([s,1+0*s,s],1)
    WAX=lambda p:np.minimum(mix(dy('6a1830')[None],dy('a83048')[None],noise3(p*90,4)),1.97)
    Site(H,FLESH).add(lathe([(0,y[4]+.0186),(r[4]-.008,y[4]+.0182),(r[4]-.0010,y[4]+.0140),(r[4]+.0016,y[4]+.0030),(r[4]+.0022,y[4]-.0010),(r[4]+.0010,y[4]-.0060),(r[4]-.0006,y[4]-.0100)],70,120,drip),WAX)
    s=Site(H,FLESH,(0,.1315,.0350),rot(-22,0,0)); s.add(ball(.0100,(1,1.05,.32),36,20,lambda q:q*(1+.07*np.sin(np.arctan2(q[:,1],q[:,0])*5+1))[:,None]*V(1,1,0)+q*V(0,0,1)),WAX); s.add(hoop(.0068,.0008,40),WAX,(0,0,.0028),(90,0,0)); s.add(plate(crescent(.0046,26),.0018,.0006),WAX,(0,0,.0026))
def eye():
    H,S=new('spec_eye'); R=.0290; q=ball(R,(1,1,1.02),130,96,lambda v:v+np.stack([0*v[:,0],0*v[:,0],(v[:,2]>0)*R*.115*np.clip(1-(np.hypot(v[:,0],v[:,1])/R/.52)**2,0,1)**1.2],1))
    H.put(EYE,q,tint=1.0)
    red=lambda p:np.minimum(mix(dy('8a2a28')[None],dy('d0685c')[None],sm(.3,.7,noise3(p*V(700,700,60),3))),1.97)
    for i in range(4):      # the muscles that used to turn it, cut short
        a=i*PI/2+.4; D=lambda t:V(math.cos(a),math.sin(a),0)*R*(1.012*math.cos(t))+V(0,0,-R*1.03*math.sin(t)); f=lambda u,v,a=a,D=D:(D(.20+.80*u) if u<.72 else D(.776)+V(math.cos(a)*(-.004*(u-.72)/.28),math.sin(a)*(-.004*(u-.72)/.28),-.018*(u-.72)/.28+.0014*math.sin(v*17+i)*(u>.9)))+V(-math.sin(a),math.cos(a),0)*(v-.5)*(.0165-.0045*u)+V(math.cos(a),math.sin(a),0)*(.0016*math.sin(v*PI)**.6)
        S.add(sheet(40,18,f,(math.cos(a),math.sin(a),0),True),lambda p:mix(red(p),dy('ecd4bc')[None],sm(-.0085,-.0050,p[:,2])))
    P=[(0,0,-R*.93),(.001,-.001,-R*1.25),(.004,-.005,-R*1.50),(.002,-.012,-R*1.72),(-.004,-.020,-R*1.80)]
    for k in range(5): t0=k*TAU/5; S.add(cord([(np.array(p)+V(math.cos(t0+j*1.1),math.sin(t0+j*1.1),0)*(.0030 if j<4 else .0052)) for j,p in enumerate(P)],lambda t:.0030*(1-.55*t),36,9),(red,gr('d8b490','f0d4b4',300,k),red,gr('4a5a8a','6a78a8',300),gr('d8b490','f0d4b4',300,k))[k])
def drain():
    H,S=new('spec_squid',WIGGLE); r=np.random.default_rng(4)
    # a heavy head that leans back, brows, a web between the arms, a funnel at the side
    head=join(.012,ell((.001,.100,-.005),(.0230,.0280,.0225),(-14,0,6)),ell((.002,.117,-.010),(.0150,.0150,.0140)),ell((0,.076,.001),(.0190,.0150,.0180)),ell((0,.062,0),(.0215,.0110,.0205))); head=join(.0045,head,mirror(ell((.0135,.0815,.0125),(.0088,.0084,.0074)))); head=join(.0040,head,mirror(cap((.0060,.0900,.0165),(.0205,.0890,.0095),.0026,.0020)),cap((.0165,.066,-.004),(.0255,.0630,.004),.0052,.0036))
    head=cut(.0015,head,mirror(ell((.0142,.0808,.0196),(.0060,.0050,.0060)))); head=push(head,lambda p:.0006*sm(.50,.80,noise3(p*150,3))+.0007*np.sin(p[:,1]*900)*sm(.112,.128,p[:,1]))
    A,B,D=dy('c46a92'),dy('6a2f62'),dy('f0b0b4')
    def hide(p): c=mix(A[None],B[None],sm(.48,.66,noise3(p*110,5))*.85); c=mix(c,D[None],sm(.62,.72,noise3(p*260,9))*.6); c=mix(c,D[None]*.95,sm(.070,.056,p[:,1])*sm(.020,.012,np.hypot(p[:,0],p[:,2]))*.8); return np.minimum(c*(.86+.28*noise3(p*600,2))[:,None],1.97)
    S.add(skin(head,(-.034,.044,-.034),(.036,.140,.030),.00095),hide)
    for s in(-1,1):        # gold eyes with a slit lying on its side, and lids that would rather be shut
        c=V(s*.0140,.0808,.0148); q=ball(.0056,(1,1,.95),30,22); S.add(q,lambda p:np.minimum(mix(mix(dy('e8b83c')[None],dy('8a5a18')[None],sm(.0030,.0052,np.hypot(p[:,0],p[:,1]))),dy('08060a')[None],((np.abs(p[:,1]+.0008+.0004*np.cos(p[:,0]*900))<.0011)&(np.abs(p[:,0])<.0036)&(p[:,2]>0))*1.),1.97),tuple(c),(0,s*24,0)); lid=ball(.0063,(1,1,1),30,22); 
        def shut(q): q=q.copy(); q[:,1]=np.maximum(q[:,1],.0006+.0010*np.cos(q[:,0]*260)); return q
        S.add(ball(.0063,(1,1,1),34,26,shut),hide,tuple(c),(8,s*24,s*-10)); S.add(ball(.0063,(1,1,1),30,22,lambda q:np.stack([q[:,0],np.minimum(q[:,1],-.0040),q[:,2]],1)),hide,tuple(c),(0,s*24,0))
    ends=[]
    for k in range(8):
        a=k*TAU/8+.22; l=.85+.3*r.random(); cu=(-1,1)[k%2]; e=lambda g,rr,y:(math.sin(a+g*cu)*rr,y,math.cos(a+g*cu)*rr)
        P=[e(0,.010,.066),e(.02,.0215,.056),e(.16,.0285,.042*l),e(.40,.0345,.024),e(.72,.0400,.0095),e(1.06,.0375,.0062),e(1.30,.0300,.0085)]
        if k==0: P=[e(0,.010,.066),e(-.1,.0230,.057),e(-.2,.0330,.050),e(-.3,.0385,.056),e(-.42,.0370,.070),e(-.60,.0330,.0780),e(-.74,.0325,.0715)]
        else:       # a tip that curls up
            t=V(*P[-1]); o=V(*e(1.36,.0250,.0125)); P+=[tuple(o),e(1.24,.0225,.0185),e(1.08,.0250,.0205),e(1.05,.0285,.0170)]
        rad=lambda t:.0074*(1-t)**.75+.0012; S.add(cord(P,rad,90,18),lambda p:hide(p)); Q=spline(P,90)
        for j in range(12,86,3):
            t=j/90; T_=unit(Q[min(j+1,89)]-Q[j-1]); out=unit(V(Q[j][0],0,Q[j][2])); n=unit(np.cross(T_,np.cross(-out if k else -V(0,1,0)+out*.2,T_))) if j<70 else unit(np.cross(T_,V(0,1,0))*cu); b=np.cross(T_,n); w=rad(t)
            if j>=70 or k>=0:
                for z in(-1,1): c=Q[j]+(n*.80+b*z*.52)*w; m=unit(n*.80+b*z*.52); M=np.stack([unit(np.cross(m,T_)),m,-unit(np.cross(T_,m))*-1],1); z0=w*.34; S.add(lathe([(0,.0),(z0*1.0,.0),(z0*1.1,z0*.45),(z0*.7,z0*.62),(z0*.35,z0*.25),(0,z0*.20)],0,12),lambda p:np.minimum(mix(dy('f8cdd0')[None],dy('9a4a6a')[None],sm(z0*.55,z0*.2,np.hypot(p[:,0],p[:,2]))),1.97),tuple(c),turn_to(m))
        if k==0: ends=P
    # what it was holding on to: the plug, on its chain
    e0=V(*ends[-1]); pl=V(e0[0]-.001,.0285,e0[2]+.001); n=11
    for j in range(n): t=j/(n-1); c=e0+(pl+V(0,.0095,0)-e0)*t+V(.0016*math.sin(t*PI),0,0); S.add(hoop(.00135,.00042,14),gr('b08a4c','e0c080',300,j),tuple(c),(0 if j%2 else 90,j*90,90 if j%2 else 0))
    S.add(lathe([(0,0),(.0072,0),(.0084,.0062),(.0102,.0068),(.0102,.0092),(.0088,.0098),(0,.0098)],40,34),gr('2a2428','4a4046',300),tuple(pl-V(0,.0010,0)),(6,0,-8)); 
    F,s=new('specimen_1_floor',DRY,True); s.add(lathe([(0,.0076),(.050,.0076),(.0525,.0086),(.0530,.0100),(.050,.0106),(0,.0100)],0,64),gr('4a5a4c','7a8a70',200)); q=s
    for j in range(26): a=r.uniform(0,TAU); d=.049*math.sqrt(r.random()); k=r.uniform(.0016,.0042); q.add(stone((k*1.3,k*.8,k),j,5,.7,1.),gr(('6a6a70','8a7a6a','566a60')[j%3],('9a9aa0','b8a890','84988a')[j%3],300,j),(math.sin(a)*d,.0100+k*.2,math.cos(a)*d),(0,j*40,0))
    for j in range(5): a=j*1.3+.5; q.add(cord([(math.sin(a)*.044,.010,math.cos(a)*.044),(math.sin(a+.1)*.045,.024,math.cos(a+.1)*.045),(math.sin(a+.02)*.046,.036+.004*j,math.cos(a+.02)*.046)],lambda t:.0011*(1-.6*t),24,7),gr('3f6a48','7a9a5c',200,j))
def turn_to(m):      # turns +Y toward m
    m=unit(np.array(m,float)); a=unit(np.cross(m,V(0,0,1) if abs(m[2])<.9 else V(1,0,0))); return np.stack([a,m,np.cross(a,m)],1)
def mandrake():
    for nm,up in(('spec_mandrake',0),('spec_mandrake_awake',1)):
        H,S=new(nm); r=np.random.default_rng(8); B=join(.011,ell((0,.086,0),(.0205,.0225,.0185)),ell((0,.105,-.001),(.0125,.0130,.0120)),ell((.001,.056,0),(.0185,.0195,.0170)),ell((0,.046,.004),(.0150,.0140,.0140)))
        legs=mirror(lambda p:chain([(.008,.040,.0),(.0145,.027,.004),(.0125,.0150,.002),(.0160,.0040,.007)],[.0105,.0078,.0056,.0026],14)(p)); twist=chain([(.0125,.0150,.002),(.0050,.0060,.010)],[.0040,.0012],8)
        arm=mirror(chain([(.0160,.0700,.0),(.0275,.0620,.004),(.0225,.0520,.0140),(.0090,.0520,.0205)],[.0066,.0052,.0044,.0030],14)) if not up else mirror(chain([(.0160,.0700,.0),(.0290,.0680,.003),(.0335,.0830,.006),(.0300,.0985,.009)],[.0066,.0052,.0042,.0026],14))
        hx,hy,hz=(.0060,.0515,.0212) if not up else (.0295,.1000,.0095); fing=mirror(join(.0012,*[chain([(hx,hy,hz),(hx-.0035*(1-up)+.0045*(j-1)*up,hy+(.0022*(j-1))*(1-up)+.0060*up,hz+.0006),(hx-.0070*(1-up)+.0070*(j-1)*up,hy+(.0032*(j-1)-.001)*(1-up)+.0105*up,hz-.0005)],[.0022,.0015,.0007],6) for j in range(3)]))
        f=join(.006,B,legs,arm); f=join(.0025,f,twist,fing); f=join(.0045,f,ell((0,.0830,.0195),(.0046,.0062,.0058),(-20,0,0)),mirror(ell((.0040,.0800,.0180),(.0028,.0024,.0030))),mirror(ell((.0115,.0790,.0135),(.0062,.0055,.0050)))); f=join(.0030,f,mirror(ell((.0088,(.0985 if up else .0945),.0150),(.0072,.0024,.0040),(0,0,(-24 if up else 12)))))
        for j in range(14):         # rootlets
            a=r.uniform(0,TAU); y=r.uniform(.018,.066); 
            if math.cos(a)>.1: continue
            x=math.sin(a)*.0150; z=math.cos(a)*.0140; f=join(.0022,f,chain([(x*.8,y,z*.8),(x*1.25,y-.002,z*1.25),(x*1.5,y-.007,z*1.55)],[.0020,.0012,.0005],6))
        if up:
            f=cut(.0018,f,mirror(ell((.0088,.0895,.0205),(.0050,.0054,.0060)))); f=cut(.0022,f,ell((0,.0690,.0195),(.0074,.0098,.0110))); f=join(.0012,f,mirror(cap((.0072,.0745,.0165),(.0068,.0640,.0165),.0012)))
        else:
            f=join(.0022,f,mirror(ell((.0090,.0890,.0150),(.0056,.0044,.0046)))); f=cut(.0010,f,mirror(chain([(.0045,.0880,.0205),(.0090,.0866,.0208),(.0138,.0884,.0180)],[.0006,.0007,.0005],6))); f=cut(.0010,f,chain([(-.0062,.0720,.0180),(-.0010,.0708,.0200),(.0045,.0722,.0185)],[.0007,.0012,.0007],8)); f=join(.0018,f,ell((-.0005,.0688,.0168),(.0050,.0022,.0040)))
        rings=lambda p:.00038*np.sin(p[:,1]*620+3*noise3(p*70,2)+2*np.sin(np.arctan2(p[:,0],p[:,2])*2))*sm(.45,.62,noise3(p*V(60,150,60),6))*(1-.75*sm(.006,.014,p[:,2])*sm(.062,.070,p[:,1])*sm(.103,.098,p[:,1]))+.0009*(noise3(p*V(200,200,200),3)-.5)
        def bark(p): n=.5*noise3(p*V(60,150,60),4)+.5*noise3(p*V(200,200,200),6); c=mix(dy('8a5c34')[None],dy('d8ac74')[None],sm(.15,.85,n)); c=mix(c,dy('d88a64')[None],.55*np.exp(-((np.abs(p[:,0])-.0115)**2+(p[:,1]-.079)**2)/.00003)*(p[:,2]>0)+.45*np.exp(-(p[:,0]**2+(p[:,1]-.082)**2)/.00002)*(p[:,2]>.014)); c=c*(1-.55*sm(.62,.72,noise3(p*V(110,1100,110),7)))[:,None]; c=mix(c,dy('4a3020')[None],sm(.026,.004,p[:,1])*.7); return np.minimum(c,1.97)
        def face(p):
            c=bark(p)
            if up: c=mix(c,dy('4a1420')[None],sm(1.10,.86,((p[:,0]/.0074)**2+((p[:,1]-.0690)/.0098)**2))*(p[:,2]>.004)); c=mix(c,dy('2a1814')[None],sm(1.05,.9,((np.abs(p[:,0])-.0088)/.0050)**2+((p[:,1]-.0895)/.0054)**2)*(p[:,2]>.006)*(p[:,2]<.019))
            else: c=mix(c,dy('2a1810')[None],np.exp(-((p[:,1]-(.0866+25*(np.abs(p[:,0])-.0092)**2))/.0007)**2)*(np.abs(np.abs(p[:,0])-.0092)<.0050)*(p[:,2]>.010)+np.exp(-((p[:,1]-(.0708+42*p[:,0]**2))/.0008)**2)*(np.abs(p[:,0])<.0058)*(p[:,2]>.010))
            return np.minimum(c,1.97)
        S.add(skin(push(f,rings),(-.046,-.002,-.030),(.046,.122,.034),.00090),face)
        if up:
            for s in(-1,1): S.add(ball(.0049,(1,1,.9),30,22),lambda p:np.minimum(mix(mix(dy('fff0cc')[None],dy('d85a44')[None],(np.abs(np.sin(np.arctan2(p[:,1],p[:,0])*5+3*noise3(p*500,2)))**14)*sm(.0026,.0044,np.hypot(p[:,0],p[:,1]))*.8),dy('140a08')[None],sm(.0015,.0011,np.hypot(p[:,0],p[:,1]))*(p[:,2]>0)),1.97),(s*.0089,.0893,.0152),(0,s*6,0))
            S.add(skin(join(.002,ell((0,.0630,.0125),(.0046,.0026,.0058)),ell((0,.0760,.0085),(.0010,.0030,.0010))),(-.008,.055,.002),(.008,.082,.022),.0007),gr('b8485a','e07a80',400)); [S.add(block((.0020,.0024,.0016),1.),gr('e8dcb0','fbf4d8',400,j),((j-1.5)*.0025,.0772 if j%3 else .0768,.0165)) for j in range(4)]
        # a tuft of leaves: hanging in its sleep, on end when awake. And a flower
        n=9
        for k in range(n):
            a=k*TAU/n+.2; L=.040+.010*r.random(); sh=(.95,.10) if up else (.62,1.9); d=V(math.sin(a),0,math.cos(a)); side=V(math.cos(a),0,-math.sin(a))
            def leaf(u,v,a=a,L=L,d=d,side=side,k=k): e=.30+.42*(k%2); b=(PI/2-e*.55) if up else (PI/2-e*.4-2.0*u); w=.0100*max(math.sin(min(u*1.02,1)*PI),0)**.75*(1+.10*math.sin(u*30)); x=np.array([0.,0.]); m=int(u*12)+1; x=sum(np.array([math.cos((PI/2-e*.55) if up else (PI/2-e*.5-1.75*t)),math.sin((PI/2-e*.55) if up else (PI/2-e*.5-1.75*t))]) for t in np.linspace(0,u,m))*(L*u/m); s=(v-.5)*2; return V(0,.1130,-.001)+d*(.0035+x[0]*.72)+V(0,x[1],0)+side*s*w+V(0,.0035*abs(s)*math.sin(u*PI)-.0010*math.sin(v*18)*math.sin(u*PI),0)
            def green(p,k=k,d=d,side=side): s=np.abs(p@side)/.0100; t=(p@d); c=mix(dy('3f6a30')[None],dy('86ac50')[None],noise3(p*150,k)); rib=np.exp(-(s/.07)**2)+.55*np.exp(-(np.sin((t*1.4+p[:,1]-s*.010)*620)/.22)**2)*(s>.05); return np.minimum(mix(c,dy('c4d48a')[None],np.clip(rib,0,1)*.75),1.97)
            S.add(sheet(34,16,leaf,(0,1,0) if not up else tuple(-d),True),green)
        S.add(cord([(0,.112,0),(.002,.126,.004),(.004,.134 if up else .129,.010)],.0011,16,8),gr('5f8a40','9ab860',200)); fc=V(.004,.135 if up else .129,.011)
        for k in range(5): a=k*TAU/5; S.add(ball(.0034,(.75,.35,1.25),14,10),gr('8a62b8','c09ae0',300,k),tuple(fc+V(math.sin(a)*.0032,.0004,math.cos(a)*.0032)),(-24,math.degrees(a),0))
        S.add(ball(.0018,(1,1,1),12,8),'f0c850',tuple(fc+V(0,.0012,0)))
    F,s=new('specimen_2_floor',DRY,True); s.add(lathe([(0,.0085),(.043,.0085),(.0450,.0110),(.0445,.0165),(.040,.0190),(.020,.0200),(0,.0200)],50,60,lambda q,g:q+np.stack([0*g,.0024*(noise3(q*90,2)-.5)*(q[:,1]>.013),0*g],1)),lambda p:np.minimum(mix(dy('2f2018')[None],dy('7a5436')[None],noise3(p*V(200,420,200),4)),1.97)); r=np.random.default_rng(2)
    for j in range(46): a=r.uniform(0,TAU); d=.041*math.sqrt(r.uniform(.12,1)); k=r.uniform(.0018,.0042); s.add(ball(k,(1.2,.7,1.2),12,8),gr('4f7a34','a0bc56',400,j),(math.sin(a)*d,.0195,math.cos(a)*d)) if j%3 else s.add(stone((k*1.2,k*.8,k),j,5,.7,1.),gr('7a6e70','aea2a2',300,j),(math.sin(a)*d,.0192,math.cos(a)*d))
def koi():
    # it lies along Z, head to +Z; koi_path.gdshaderinc bends it along its way. Alpha of the paint: .5 the body, less toward the edge of a fin
    H,S=new('spec_koi',KOI); one=lambda p:np.ones((len(p),3)); dark=lambda p:np.full((len(p),3),.07)
    P=[(0,0,.0150),(0,.0004,.0080),(0,.0006,-.0010),(0,.0002,-.0120),(0,0,-.0230),(0,0,-.0320)]; W=[.0030,.0062,.0076,.0066,.0040,.0021]
    f=join(.004,*[ell(p,(w*.80,w,.0085)) for p,w in zip(P,W)]); f=join(.0022,f,ell((0,-.0012,.0195),(.0028,.0024,.0030)),mirror(ell((.0036,.0012,.0120),(.0026,.0030,.0034))))
    body=skin(f,(-.010,-.012,-.046),(.010,.012,.028),.00055); body.extra=np.full(len(body.v),.5); S.add(body,one)
    for s in(-1,1): e=ball(.0011,(.6,1,1),14,10); e.extra=np.full(len(e.v),.5); S.add(e,dark,(s*.0055,.0020,.0146)); b=cord([(s*.0018,-.0022,.0205),(s*.0036,-.0036,.0222),(s*.0044,-.0052,.0218)],lambda t:.00040*(1-.7*t),10,6); b.extra=np.full(len(b.v),.5); S.add(b,dark)
    def fin(f,nu,nv,up):      # u from the body to the edge
        q=sheet(nu,nv,f,up,True); a=np.array([[.46*(1-(i/nu)**1.7)+.015 for j in range(nv+1)] for i in range(nu+1)]).reshape(-1); q.extra=np.concatenate([a,a]); S.add(q,one)
    for s in(1,-1):           # the tail: two long veils
        fin(lambda u,v,s=s:V(.0016*math.sin(u*7+v*5)*u,s*(.0008+.0170*u**1.15*(v**.8)-.0030*u*u*(1-v)),-.0330-.0300*u*(.55+.45*math.sin(v*PI*.85))-.0020*math.sin(v*22)*u*u),26,20,(1,0,0))
    fin(lambda u,v:V(.0010*math.sin(u*5+v*6)*u,.0066-.0030*v+.0105*u*math.sin((v*.86+.14)*PI)**.7,.0070-.0250*v-.0090*u),16,24,(1,0,0))
    for s in(-1,1):
        fin(lambda u,v,s=s:V(s*(.0048+.0150*u*math.sin((v*.8+.15)*PI)**.6),-.0034-.0060*u-.0016*math.sin(u*4+v*3),.0100-.0050*v-.0120*u*(.35+v)),18,16,(0,1,0))
        fin(lambda u,v,s=s:V(s*(.0034+.0075*u),-.0048-.0050*u,-.0100-.0040*v-.0085*u*(.3+v)),12,10,(0,1,0))
def koi_paper():
    # the sheet it swam off, standing in the water; koi_paper.gdshader paints it
    H,S=new('spec_koi_paper',C+'koi_paper.tres'); H.reach=.0002; A0,Y0,Y1=1.24,.0135,.0865
    def f(u,v):
        a=(u-.5)*2*A0; y=Y0+(Y1-Y0)*v; e=abs(u-.5)*2; r=min(.0545,rim(SPEC[3],y)-.0070)-.0035*sm(.90,1.,e)*(1+.4*math.sin(v*9)); y+=(.0007*math.sin(u*19)+.0004*math.sin(u*47+2))*(abs(v-.5)*2)**5; a+=(.012*math.sin(v*13)+.007*math.sin(v*31))*np.sign(u-.5)*e**8
        return V(math.sin(a)*r,y,-math.cos(a)*r)
    S.add(sheet(80,24,f,(0,0,1)),lambda p:np.ones((len(p),3))); r=np.random.default_rng(6)
    F,s=new('specimen_3_floor',DRY,True)
    for j in range(30): a=r.uniform(0,TAU); d=.046*math.sqrt(r.uniform(.02,1)); k=r.uniform(.0034,.0072); s.add(stone((k*1.5,k*.75,k*1.2),j+3,6,.8,.8),gr(*(('2c2c36','565666') if j%4 else ('8a8088','b8aeb0')),260,j),(math.sin(a)*d,.0078+k*.34,math.cos(a)*d*.96),(r.uniform(-8,8),r.uniform(0,180),0))
# How the open flower is drawn: distance from the middle and height at s along a petal add up to s, so moonflower.gdshader
# finds s again and can fold the flower up. Change both.
def bloom_r(s): x=np.clip((s-.024)/.036,0,1); return .0014+.05*s+.035*x**1.25
MOON_C,MOON_R=V(.002,.0660,-.0140),.0345
def crescent_at(d,off=0.,z=0.): a=math.radians(d); return MOON_C+V(math.cos(a)*(MOON_R+off),math.sin(a)*(MOON_R+off),z)
def moonflower():
    H,S=new('spec_moon_bloom',C+'moonflower.tres')
    def f(u,v): s=.060*v; a=u*TAU; q=bloom_r(s); q=q*(1+.065*math.cos(5*a)*sm(.5,1.,v)); return V(math.sin(a)*q,s-q,math.cos(a)*q)
    S.add(sheet(80,30,f,(0,1,0)),lambda p:np.ones((len(p),3)))
    H,S=new('spec_moon_calyx',DRY); S.add(cord([(0,-.0090,0),(.0004,-.0040,0),(0,.0010,0)],lambda t:.0011+.0004*t,10,10),gr('5a7a3c','8aa858',300)); S.add(lathe([(0,-.0006),(.0018,-.0004),(.0030,.0020),(.0026,.0050),(.0020,.0052),(0,.0030)],30,30,lambda q,g:q*(1+.10*np.cos(g*5))[:,None]*V(1,0,1)+q*V(0,1,0)),gr('4f7236','86a650',400))
    for k in range(5): S.add(leafy(.0085,.0036,-.35,.25),veins('4f7236','9cba66',.0036,.0085,4,k),(0,.0012,0),rot(0,k*72,0)@rot(-66,0,0))
    H,S=new('spec_moon_base',DRY); r=np.random.default_rng(12)
    S.add(lathe([(0,.0085),(.038,.0085),(.0445,.0125),(.0470,.0170),(.0440,.0195),(.024,.0225),(0,.0240)],50,60,lambda q,g:q+np.stack([0*g,.0030*(noise3(q*80,4)-.5)*(q[:,1]>.013),0*g],1)),lambda p:np.minimum(mix(dy('241a1c')[None],dy('5e4434')[None],noise3(p*V(200,420,200),4)),1.97))
    for j in range(66):
        a=r.uniform(0,TAU); d=.042*math.sqrt(r.uniform(.03,1)); k=r.uniform(.0018,.0046); y=.0232-.0040*(d/.042)**2
        S.add(ball(k,(1.2,.75,1.2),12,8),gr('3f6a44','86a85c',400,j),(math.sin(a)*d,y,math.cos(a)*d)) if j%5 else S.add(stone((k*1.5,k,k*1.2),j,5,.7,1.),gr('6c6a86','a6a4bc',300,j),(math.sin(a)*d,y,math.cos(a)*d))
    # a crescent of brass to climb on
    A=np.linspace(58,302,40); H.put('brass',cord([tuple(crescent_at(d)) for d in A],lambda t:.0007+.0040*math.sin(t*PI)**1.4,90,14),tint=1.12)
    for d in(58,302): H.put('brass',ball(.0017,(1,1,1),14,10),tuple(crescent_at(d)),tint=1.2)
    b=crescent_at(262); H.put('brass',cord([(b[0]-.001,.016,b[2]),(b[0]+.0008,.024,b[2]),tuple(b)],.0015,14,10),tint=1.05)
    # the vine around it, with branches to its three flowers and tendrils
    G=gr('4a6a36','82a052',240,3); V_=[(.016,.0215,.004),(.004,.0245,-.004)]+[tuple(crescent_at(d,.0036*math.cos(d*.105),.0036*math.sin(d*.105))) for d in np.linspace(278,66,46)]
    S.add(cord(V_,lambda t:.0017*(1-.55*t),190,10),G)
    for q in([crescent_at(196,-.001),(-.020,.0500,-.0060),(-.008,.0540,-.0040),(0,.0600,-.0030)],[crescent_at(104),(-.0140,.1010,-.0090),(-.0170,.1000,-.0010)],[crescent_at(292),(.0240,.0370,-.0060),(.0290,.0440,.0030)]): S.add(cord([tuple(x) for x in q],lambda t:.0012-.0002*t,26,9),G)
    for d,s,k in((226,-1,.8),(150,-1,1.),(76,1,.9)):
        o=crescent_at(d,.002,.003); S.add(cord([tuple(o+V(s*(.0010+.0050*t)*k,.0060*t*k,.0030*t)+V(math.cos(t*15),math.sin(t*15),0)*.0024*t*(1-.55*t)) for t in np.linspace(0,1,34)],lambda t:.00050*(1-.6*t),70,6),gr('7a9a4c','a8c070',300))
    H,S=new('spec_moon_leaves',C+'moonleaf.tres')     # hearts, as the real ones have
    heart=lambda v:max(math.sin(PI*min(v*.94+.06,1)**.55),0)**.72
    for i,(d,y,p,l,o) in enumerate(((250,-28,14,.021,.004),(222,-62,30,.024,.003),(200,-86,8,.019,.004),(176,-70,42,.023,.003),(150,-104,16,.020,.004),(128,-50,48,.019,.003),(92,8,40,.0165,.003),(74,58,26,.0170,.003),(285,52,20,.0215,.003),(270,96,34,.018,.004),(236,20,4,.016,.004))):
        q=crescent_at(d,.001,.003); R=rot(0,y,0)@rot(p,0,0); e=q+R@V(0,0,o+.004); S.add(cord([tuple(q),tuple(q+(e-q)*.5+V(0,.0012,0)),tuple(e)],.0006,8,7),G)
        def lobes(u,v,l=l,i=i): x=u*2-1; w=l*.47*heart(v); z=l*(v-.20*math.exp(-(v/.16)**2)*(abs(x)**.8)*1.); return V(x*w,.0030*abs(x)*(1-v*.4)-.10*l*v*v*1.6+.0007*math.sin(v*14+x*3+i),z)
        S.add(sheet(14,18,lobes,(0,1,0),True),veins('2f5a3c','8fb06a',l*.94,l,6,i),tuple(e),R)
run('specimens',jars,lids,eye,drain,mandrake,koi,koi_paper,moonflower)
