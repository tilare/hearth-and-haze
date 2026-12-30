# The five jars with labels (props/specimens.gd): an eye, something from the drain, a mandrake, somebody's teeth, and
# last Tuesday. Scene: dev/shelves50.py. The eye's measures are in props/curiosities/eye.gdshader as well.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from minikit import *
from carve import grain,twine,leather
C='res://props/curiosities/'; GLASS,FLESH,WIGGLE,DRY,EYE=C+'clear_glass.tres',C+'flesh.tres',C+'specimen.tres',C+'little_things.tres',C+'eye.tres'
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
def teeth():
    # an old set: pink gums that follow every tooth, a plate, and a spring of brass at each end. The joint is at z -.016
    TH=np.array([-1.46,-1.16,-.90,-.66,-.43,-.215,.0]) ; W=[.0098,.0092,.0076,.0070,.0072,.0066,.0]
    arc=lambda t:V(math.sin(t)*.0300,0,math.cos(t)*.0335-.0075)
    def place_(up):
        # middles and widths along the arch, from left to right; the lower front teeth are smaller
        w=[.0096,.0092,.0072,.0070,.0070,.0062,.0076] if up else [.0100,.0094,.0074,.0070,.0066,.0056,.0056]; w=w+w[::-1]; L=np.linspace(-1.75,1.75,900); P=np.array([arc(t) for t in L]); s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]; m=s[-1]/2; k=(s[-1]*.94)/sum(w); e=m-sum(w)*k/2; out=[]
        for q in w: out.append((float(np.interp(e+q*k/2,s,L)),q*k)); e+=q*k
        return out
    for nm,up in(('spec_teeth_up',1),('spec_teeth_low',-1)):
        H,S=new(nm); T_=place_(up>0); r=np.random.default_rng(5+up); y=lambda q:q*up; ts=np.array([t for t,_ in T_])
        gum=chain([tuple(arc(t)+V(0,y(.0125),0)) for t in np.linspace(-1.62,1.62,30)],[.0066+.0014*sm(.7,1.5,abs(t)) for t in np.linspace(-1.62,1.62,30)],60)
        roots=join(.0015,*[ell(tuple(arc(t)*V(1.035,0,1.035)+V(0,y(.0118),.0004)),(w*.30,.0068,.0052),(0,math.degrees(t),0)) for t,w in T_]); plate_=ell((0,y(.0200 if up>0 else .0185),.004),(.0275,.0040,.0250)) if up>0 else ell((0,y(.0170),.021),(.017,.0044,.0060))
        f=join(.0030,gum,roots); f=join(.0050,f,plate_) 
        S.add(skin(f,(-.044,min(y(.002),y(.028)),-.026),(.044,max(y(.002),y(.028)),.038),.00105),lambda p:np.minimum(mix(mix(dy('b04858')[None],dy('e08488')[None],sm(.0055,.0135,np.abs(p[:,1]))*.8+.2*noise3(p*200,3)),dy('8a2c3c')[None],sm(.0072,.0050,np.abs(p[:,1]))*.7+.35*sm(.60,.72,noise3(p*V(260,90,260),6))),1.97))
        for i,(t,w) in enumerate(T_):
            k=min(i,13-i); mol=k<2; pre=k in(2,3); can=k==4; h=(.0072 if mol else .0078 if pre else .0094 if can else .0092 if k==5 else .0104)*(1. if up>0 else .92); d=.0090 if mol else .0076 if pre else .0062 if can else .0050
            if mol or pre: q=join(.0016,ell((0,0,0),(w*.47,h*.52,d*.48)),*[ell((sx*w*.21,-h*.40,sz*d*.24),(w*.20,h*.20,d*.20)) for sx in((-1,1) if mol else (0,)) for sz in(-1,1)])
            elif can: q=join(.0012,ell((0,.0004,0),(w*.46,h*.52,d*.50)),ell((0,-h*.40,.0002),(w*.22,h*.24,d*.28)))
            else: q=both(.0010,join(.0010,ell((0,.0008,-.0004),(w*.44,h*.60,d*.48)),ell((0,-h*.26,0),(w*.50,h*.36,d*.36))),lambda p,h=h:-(p[:,1]+h*.46)+.0002*np.sin(p[:,0]*2400))
            gold=(i==8 and up>0) or (i==2 and up<0); col=gr('c8902c','f4cc60',200) if gold else (lambda p,i=i,h=h:np.minimum(mix(dy('fbf4e0')[None],dy('d4b47a')[None],np.clip(sm(-.10,.55,p[:,1]/h)*.85+.35*sm(.55,.75,noise3(p*V(900,160,900)+i,i)),0,1)),1.97))
            m=skin(q,(-w,-h*.8,-d),(w,h*.8,d),.00055); R=rot(0,math.degrees(t),0)@rot(r.uniform(-4,4),r.uniform(-5,5),r.uniform(-3,3)); 
            if up<0: m.v=m.v*V(1,-1,1); m.f=m.f[:,::-1]; col=(lambda c:lambda p:c(p*V(1,-1,1)))(col); 
            if hasattr(m,'n') and up<0 and m.n is not None: m.n=m.n*V(1,-1,1)
            S.add(m,col,tuple(arc(t)*V(1.0,0,1.0)+V(0,y(.0062+(.0002 if k<4 else -.0002)+r.uniform(-.0003,.0003)),.0010)),R)
        for s in(-1,1):     # half of each spring, and its wire into the gum
            c=[(s*(.0345+.0013*(j/16)*2.4*up),.0036*math.sin(j*.785),-.0160+.0036*math.cos(j*.785)) for j in range(0,18)]; S.H.put('brass',cord(c,.00062,110,8),tint=1.1); S.H.put('brass',cord([c[0],(s*.0345,y(.0050),-.0105),(s*.0325,y(.0105),-.0060)],.00075,20,8),tint=1.1)
            S.H.put('brass',ball(.0022,(1,1,1),14,10),(s*.0330,y(.0108),-.0058),tint=1.15); S.H.put('brass',ball(.0016,(1,1,1),12,8),(s*.0345,0,-.0160),tint=1.) if up>0 else None
def tuesday():
    H,S=new('spec_tuesday',DRY); r=np.random.default_rng(3); g0=.0165
    # a round of wet cobbles with a gutter; a puddle; a street clock; a small table with soup, a chair pushed back, an umbrella
    S.add(lathe([(0,.0090),(.036,.0090),(.0445,.0130),(.0455,.0150),(.0440,.0162),(0,.0162)],30,64),gr('4a4652','7a7480',200)); n=0
    for a in range(11):
        for b in range(11):
            x,z=(a-5)*.0084+(b%2)*.0042,(b-5)*.0076
            if math.hypot(x,z)>.0405: continue
            n+=1; S.add(stone((.0078,.0040,.0070),n,6,.7,.7),gr('5a5866','9a96a4',260,n),(x+r.uniform(-.0004,.0004),.0158,z+r.uniform(-.0004,.0004)),(r.uniform(-4,4),r.uniform(-8,8),r.uniform(-4,4)))
    S2=Site(H,FLESH); S2.add(lathe([(0,.0190),(.0115,.0190),(.0132,.0183),(.0125,.0176),(0,.0176)],0,44,lambda q,g:q*(1+.14*np.sin(g*3+1)+.07*np.sin(g*5))[:,None]*V(1,0,1)+q*V(0,1,0)),lambda p:np.minimum(mix(dy('3a4a66')[None],dy('8aa0bc')[None],sm(.4,.7,noise3(p*120,3))),1.97),(-.006,0,.028))
    I='2f3a40'; cx,cz=-.0155,-.004; iron=gr('26343a','4a5e62',200)
    S.add(lathe([(0,0),(.0072,0),(.0078,.0020),(.0052,.0042),(.0040,.0100),(.0052,.0118),(.0026,.0140),(.0022,.0400),(.0036,.0420),(.0022,.0440),(0,.0445)],50,28),iron,(cx,g0,cz)); c=V(cx,.0765,cz)
    S.add(lathe([(0,-.0042),(.0165,-.0042),(.0185,-.0030),(.0190,0),(.0185,.0030),(.0166,.0046),(.0160,.0032),(0,.0032)],50,56),iron,tuple(c),(90,0,0))
    def dial(p): a=np.arctan2(p[:,0],p[:,2]); d=np.hypot(p[:,0],p[:,2]); m=(np.abs(((a/TAU*12+.5)%1)-.5)<(.10+.0*d))&(d>.0112)&(d<.0145); k=(np.abs(((a/TAU*60+.5)%1)-.5)<.14)&(d>.0146)&(d<.0154); c=mix(dy('fbeecb')[None],dy('e0b878')[None],sm(.006,.016,d+.004*noise3(p*200,2))); return np.minimum(np.where((m|k)[:,None],dy('2a1c1c')[None],c),1.97)
    S.add(sheet(150,46,lambda u,v:V(math.sin(u*TAU)*.0162*v,0,math.cos(u*TAU)*.0162*v),(0,1,0)),dial,tuple(c+V(0,0,.0036)),rot(90,0,0)@rot(0,180,0)); [S.add(cord([(cx+s*.0150,.0905,cz),(cx+s*.0060,.0965,cz),(cx,.0958,cz)],.0009,16,8),iron) for s in(-1,1)]; S.add(lathe([(0,.0945),(.0040,.0945),(.0046,.0965),(.0020,.0990),(.0006,.1040),(0,.1042)],20,20),iron,(cx,0,cz))
    # the table: a cloth, soup, a spoon, bread, a candle that went out
    t=S.at((.0195,g0+.001,.0095),(0,-18,0)); w=gr('6b432a','9a6a44',160); t.add(lathe([(0,.0230),(.0130,.0230),(.0140,.0242),(.0132,.0254),(0,.0256)],20,40),w); t.add(lathe([(.0,0),(.0065,0),(.0058,.0018),(.0022,.0040),(.0018,.0130),(.0028,.0160),(.0020,.0232),(0,.0232)],50,24),w)
    t.add(lathe([(0,.0262),(.0136,.0262),(.0150,.0250),(.0156,.0225),(.0166,.0165),(.0160,.0164),(.0148,.0222),(.0140,.0246)],50,140,lambda q,g:q*(1+.055*np.sin(g*8)*sm(.0245,.017,q[:,1]))[:,None]*V(1,0,1)+q*V(0,1,0)),lambda p:np.minimum(np.where(((np.floor(p[:,0]*330)+np.floor(p[:,2]*330))%2>0)[:,None],dy('c8564c')[None],dy('f4e6cc')[None])*(.85+.3*noise3(p*400,2))[:,None],1.97))
    t.add(shell([(0,.0266),(.0036,.0266),(.0064,.0300),(.0076,.0328),(.0070,.0330),(.0056,.0302),(0,.0290)],40,40),gr('5a86a0','8ab4c4',200),(-.0015,0,.002)); t.add(lathe([(0,.0318),(.0066,.0318),(0,.0319)],0,30),gr('d8742c','f0a848',500),(-.0015,0,.002)); [t.add(ball(.0011,(1,.6,1),8,6),('6f9a3c','e8c050','c8442c')[j%3],(-.0015+.0040*math.sin(j*2.4),.0320,.002+.0036*math.cos(j*2.4))) for j in range(6)]
    t.add(cord([(.0020,.0318,.0040),(.0066,.0345,.0062),(.0110,.0375,.0080)],lambda q:.00060+.0004*sm(.2,0,q),16,8),gr('b8b4b8','e8e4e4',200)); t.add(ball(.0036,(1.5,.75,1),18,12,lambda q:q*(1+.05*np.sin(q[:,:1]*2600))),gr('a8662c','dca058',400),(.0070,.0286,-.0050),(0,30,0)); t.add(cord([(-.0085,.0262,-.0045),(-.0085,.0325,-.0045)],.0015,8,12),'f0e4c8'); t.add(cord([(-.0085,.0325,-.0045),(-.0082,.0340,-.0045)],.0003,4,6),'2a2020')
    # the umbrella, left open on the ground
    u=S.at((-.0285,.0265,.0160),(-38,-34,16),.86); u.add(lathe([(0,.0125),(.006,.0114),(.013,.0070),(.0180,.0006),(.0172,.0002),(.0124,.0060),(.0056,.0100),(0,.0110)],50,128,lambda q,g:q*(1-.07*np.abs(np.sin(g*4))**.7*sm(.004,.016,np.hypot(q[:,0],q[:,2])))[:,None]*V(1,0,1)+q*V(0,1,0)+np.stack([0*g,-.0022*np.abs(np.cos(g*4))**4*sm(.012,.018,np.hypot(q[:,0],q[:,2])),0*g],1)),lambda p:np.minimum(np.where((np.floor(np.arctan2(p[:,0],p[:,2])/(PI/4))%2>0)[:,None],dy('6a3f86')[None],dy('d8a040')[None])*(.85+.3*noise3(p*300,2))[:,None],1.97)); u.add(cord([(0,.0145,0),(0,-.0100,0),(.0005,-.0135,0),(.0030,-.0145,0),(.0042,-.0125,0)],.0007,30,8),w)
    # the page of that day, on its way down
    k=S.at((.0225,.0700,-.0010),(10,-16,-14)); k.add(sheet(24,24,lambda a,b:V((a-.5)*.0230,(b-.5)*.0260,.0020*math.sin(a*3.4+b)+.0016*math.sin(b*4)),(0,0,1),True),lambda p:np.minimum(np.where((p[:,1]>.0068)[:,None],dy('b0483c')[None],mix(dy('f8eed2')[None],dy('dcc494')[None],noise3(p*140,2))),1.97)); 
    # and its cloud
    f=join(.006,*[ell(((-.0205+.0085*j),.1030+.0022*math.sin(j*2.4),r.uniform(-.004,.004)),(.0105,(.0070,.0098,.0118,.0108,.0086,.0062)[j],.0110)) for j in range(6)],ell((-.004,.1105,.002),(.0095,.0080,.0085)),ell((.007,.1085,.004),(.0085,.0070,.0080))); S.add(skin(both(.003,push(f,lambda p:.0026*(noise3(p*210,3)-.5)),lambda p:.0985-p[:,1]),(-.036,.092,-.018),(.036,.124,.018),.0011),lambda p:np.minimum(mix(dy('5a6076')[None],dy('d8dce6')[None],sm(.098,.115,p[:,1])),1.97))
    Q,s=new('spec_hands',DRY); s.add(ball(.0016,(1,1,.6),14,10),I); s.add(cord([(0,-.002,0),(0,.0070,0)],lambda t:.0008,8,8),I); s.add(plate([(-.0017,0),(0,.0040),(.0017,0),(0,-.0010)],.0007,.0002),I,(0,.0060,-.0003))
    Q,s=new('spec_hand2',DRY); s.add(cord([(0,-.003,.0010),(0,.0105,.0010)],lambda t:.0006,8,8),I); s.add(plate([(-.0012,0),(0,.0040),(.0012,0),(0,-.0008)],.0006,.0002),I,(0,.0095,.0008))
run('specimens',jars,lids,eye,drain,mandrake,teeth,tuesday)
