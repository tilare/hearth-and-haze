# Paper that is held, kept or looked through: letters and envelopes, the raven's pouch, the sleeves of the records,
# the leaves of the Grimoire and its ribbon.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from carve import *
def old(h,h2,s,sx=1,sy=1,cx=0,cy=0): 
    # paper that has traveled: darker toward its edges, a fine grain
    return lambda p:mix(flatc(p,h),flatc(p,h2),np.clip(.75*sm(.80,1.02,np.maximum(np.abs(p[:,0]-cx)/sx,np.abs(p[:,1]-cy)/sy)+.14*noise3(p*40,s))+.22*sm(.5,.8,noise3(p*22,s+1)),0,1))*(.90+.18*noise3(p*220,s+2))[:,None]
def sealed(T,pos,r,h,R=None,seed=0,m='red_cap',n=1.):
    # a blob of wax somebody pressed a moon into; it looks to +Z
    R=np.eye(3) if R is None else R; q=turnz(lathe([(0,.0010*n),(r*.60,.0010*n),(r*.66,.0024*n),(r*.80,.0028*n),(r*.95,.0016*n),(r,.0002),(r*.97,-.0004),(0,-.0004)],34,44,lambda p,g:p*np.stack([1+.055*np.sin(g*3+seed)+.035*np.sin(g*5+seed*2)+.02*np.sin(g*8)]*3,1)*V(1,0,1)+p*V(0,1,0)))
    T.add(m,at(q,pos,R),h); T.add(m,at(plate(crescent(r*.40,22),.0010*n,.0004),V(*pos)+R@V(0,0,.0009*n),R@rot(0,0,25)),h)
def letter():
    # the text stands .0025 before the sheet, the thumb at its lower right edge: the middle keeps its place
    T=Shape('letter_sheet'); T.reach=.01; w,h=.102,.142
    def f(u,v):
        x,y=(u*2-1)*w,(v*2-1)*h; e=.0005*math.sin(y*97+1)+.0004*math.sin(y*230+4)+.0003*math.sin(y*610); k=.0005*math.sin(x*83)+.0004*math.sin(x*270+2)+.0003*math.sin(x*570)
        z=-.0120*(y/h)**2*abs(y/h)-.0030*(x/w)**2-.0011*math.exp(-((abs(y)-.047)/.0022)**2); c=max(0,(-x/w-y/h)-1.62)/.38; z-=.016*c*c
        return (x+(e*(1 if u>.5 else -1) if abs(u-.5)>.499 else 0),y+(k*(1 if v>.5 else -1) if abs(v-.5)>.499 else 0),z)
    def tint(p): fold=np.exp(-((np.abs(p[:,1])-.047)/.0016)**2); return old('f2e6c8','c49a62',4,w,h)(p)*(1-.20*fold)[:,None]
    T.add('paper',sheet(28,64,f,(0,0,1),True),tint)
    for a,b in(((.066,-.118),(.052,-.158)),((.074,-.118),(.083,-.161))): a,b=V(*a),V(*b); d=unit(b-a); e=V(-d[1],d[0]); T.add('plum',sheet(3,12,lambda u,v:(*(a+(b-a)*(v-(.10*(1-abs(u*2-1)) if v>.99 else 0))+e*(u-.5)*.0095),.0012-.0100*v*v+.0008*math.sin(v*8)),(0,0,1),True),cloth('7a4a86','54305c',3))
    place('items/letter','Sheet','letter_sheet')
    # its color comes from the letter (items/letter.gd); the node looks up, so the seal is made lying down
    K=Shape('letter_seal'); K.reach=.006; sealed(K,(0,-.0010,0),.0165,None,rot(-90),3,'painted_matte',1.5); [q.__setattr__('tint',np.ones((len(q.v),3))*(1.+.15*(i==1))) for i,q in enumerate(K.parts['painted_matte'])]; place('items/letter','Seal','letter_seal',stay=True,keep=True)
def envelope(name,hue,wax,seed):
    # upright, its back with flaps and seal to +Z, in the middle of itself
    T=Shape(name); T.reach=.008; w,h,d=.0825,.0550,.0042; ed=old(hue,'b88c56',seed,w,h)
    T.add('paper',sweep([(x,0,0) for x in np.linspace(-w,w,40)],lambda t:boxy(2*h*(1+.006*math.sin(t*19+seed)),2*d*(.35+.65*min(1,min(t,1-t)*9)**.5),44,9.),0,(0,0,1)),ed)
    def flap(P,z,k): 
        # a triangle with soft edges, thickest where it is glued
        a,b,c=map(lambda q:V(*q),P); n=26
        def f(u,v): q=a*(1-u)+b*u; o=c*V(.985,.985); m=q*(1-v)+o*v; r=min(u,1-u)*(1-v)*6; return (m[0],m[1],z+.0014*min(1,r)**.5+.0007*math.sin(u*7+v*5+seed))
        T.add('paper',sheet(n,16,f,(0,0,1)),lambda p:ed(p)*(1.0-.20*np.exp(-((p[:,2]-z)/.0005)**2))[:,None]*k)
    flap([(-w*.985,-h*.95),(-w*.985,h*.95),(-.012,-.004)],d*.96,.95); flap([(w*.985,-h*.95),(w*.985,h*.95),(.012,-.004)],d*.96,.95); flap([(-w*.97,-h*.97),(w*.97,-h*.97),(0,.006)],d*1.10,.99); flap([(-w*.97,h*.97),(w*.97,h*.97),(.001,-.017)],d*1.36,1.06)
    sealed(T,(.001,-.012,d*1.36+.0018),.0135,wax,None,seed); return T
def envelopes():
    T=envelope('envelope_rack_a','efe2c2','a83a34',1); U=envelope('envelope_rack_b','e2cfa4','7a4a86',5); S_='props/trinket_shelf'
    for i in range(8): place(S_,'Visual/Envelopes/Envelope%s/Paper'%('' if i==0 else i+1),'envelope_rack_'+'ab'[i%2],stay=True)
    # the one the raven lays down, face down on the tray
    E=envelope('envelope_raven','efe2c2','a83a34',3); R=rot(-90); k=1.10
    for m,ps in E.parts.items():
        for q in ps: q.v=(q.v*k)@R.T+V(0,.0050,0); q.n=q.n@R.T; q.axis=R@np.asarray(q.axis,float); 
    N='Visual/Envelope'; place('props/raven_perch',N+'/Paper','envelope_raven',[N+'/Seal',N+'/Fold',N+'/Fold2'],at=(0,0,0))
def pouch():
    T=Shape('raven_pouch'); T.reach=.02; P=[(0,.0005),(.022,.0005),(.034,.006),(.0405,.020),(.0400,.036),(.0330,.052),(.0200,.064),(.0125,.0705),(.0125,.0745),(.0190,.084),(.0265,.0935),(.0285,.0985),(.0265,.0975),(.0160,.084),(.0095,.074),(0,.073)]
    def gathered(p,g):
        y=p[:,1]; k=.10*sm(.030,.062,y)*np.cos(g*11+.6*np.sin(g*3))*(1-.25*sm(.085,.1,y))+.16*sm(.075,.095,y)*np.cos(g*11+.6*np.sin(g*3)); sag=.05*np.sin(g*2+1)*sm(.05,.02,y); return p*np.stack([1+k+sag]*3,1)*V(1,0,1)+V(0,1,0)*(p+.004*np.sin(g*3+1)[:,None]*sm(.08,.1,y)[:,None])
    hide=leather('a0643c',4); T.add('leather',lathe([(a,b) for a,b in P],58,56,gathered),lambda p:hide(p)*(1+.25*sm(.06,.09,p[:,1]))[:,None]*(.72+.28*sm(0,.02,p[:,1]))[:,None])
    for a in(0,PI*.5,PI,PI*1.5): T.add('leather',cord([(math.sin(a)*r*1.012,y,math.cos(a)*r*1.012) for r,y in((.030,.0035),(.0405,.018),(.0402,.034),(.0335,.050))],.0011,16,6),'5a3220')
    for j in range(2):
        for q in laid([(math.cos(t)*.0150,.0705+.0042*j,math.sin(t)*.0150) for t in np.arange(28)*TAU/28],.0032,.010,True): T.add('amber',q,twine('e0ac50','a8742c'))
    for s in(-1,1): T.add('amber',cord([(s*.003,.0725,.0150),(s*.014,.0745,.0235),(s*.024,.062,.0330),(s*.023,.040,.0455),(s*.026,.022,.0470)],.0016,24,8),'d8a040'); T.add('teal_glow' if s>0 else 'brass',ball(.0042,(1,1,1),16,10),None if s>0 else 'e0ac45',(s*.026,.0185,.0470)); T.add('amber',at(hoop(.0068,.0014,20,1.,8),(s*.0085,.0735,.0165),rot(70,0,s*35)),'d8a040')
    # a patch, since it has been dropped before
    T.add('plum',at(sheet(10,10,lambda u,v:((u-.5)*.024,(v-.5)*.022,-((u-.5)**2+(v-.5)**2)*.012),(0,0,1)),(-.0135,.029,.0388),rot(-3,-19,8)),cloth('8a5a92','5a3462',2))
    place('props/raven_perch','Visual/Pouch/Sack','raven_pouch',['Visual/Pouch/Tie'],at=(0,0,0))
# ---------------- records: the cover takes its color from the record (props/record_sleeve.gd), the picture is its own
B3=lambda q,*a:at(q,*a)
def sleeves():
    T=Shape('sleeve_cover'); T.reach=.01; M_='cream'; g=.150
    def card(u,v):
        x,y=(u-.5)*2*g,(v-.5)*2*g; r=math.hypot(x,y+.042); worn=.0012*(1-.5) if max(abs(x),abs(y))>.147 else 0; return (x*(1-.008*(abs(y)>.146 and abs(x)>.146)),y*(1-.008*(abs(y)>.146 and abs(x)>.146)),.0026-worn+.0005*math.exp(-((r-.095)/.0022)**2)+.0004*math.exp(-((r-.128)/.0018)**2)*0)
    def wear(p): x,y=np.abs(p[:,0]),np.abs(p[:,1]); e=np.maximum(x,y); r=np.hypot(p[:,0],p[:,1]+.042); return np.clip(.96+.55*sm(.1425,.1490,e+.004*(noise3(p*90,3)-.5)*2)+.26*np.exp(-((r-.095)/.003)**2)*sm(.35,.6,noise3(p*25,6))+.20*(noise3(p*30,1)-.5)+.12*(noise3(p*300,2)-.5),.4,1.9)
    T.put(M_,sheet(70,70,card,(0,0,1)),tint=wear); T.put(M_,block((.2985,.2985,.0050),.9),(0,0,-.0006),tint=.95)
    # a frame in relief, with a star where its lines meet
    k=.1375; T.put(M_,loop([(x,y,.0028) for x,y in dense([(-k,-k),(k,-k),(k,k),(-k,k)],.02)],.0008,120,6),tint=1.75); k=.1325; T.put(M_,loop([(x,y,.0027) for x,y in dense([(-k,-k),(k,-k),(k,k),(-k,k)],.02)],.0005,120,6),tint=1.6)
    for sx in(-1,1):
        for sy in(-1,1): T.put(M_,plate(star(.0062,4,.42),.0011,.0004),(sx*.1350,sy*.1350,.0026),tint=1.85)
    place('props/record_sleeve','Cover','sleeve_cover',stay=True,keep=True)
    U=Shape('sleeve_medal'); U.reach=.006; U.put(M_,lathe([(0,.0006),(.0640,.0006),(.0660,.0014),(.0680,.0018),(.0700,.0012),(.0706,0),(0,0)],60,90),tint=lambda p:np.where(np.hypot(p[:,0],p[:,2])>.0645,1.45,.62+.25*noise3(p*60,2)))
    place('props/record_sleeve','Emblem','sleeve_medal',stay=True,keep=True)
def pictures():
    # around the middle of the medal, .062 wide, not thicker than .005
    def new(n): T=Shape('sleeve_'+n,group=n); T.reach=.008; return T
    pl=lambda T,m,h,P,t=.0016,x=0,y=0,z=0,r=0,b=.0005:T.add(m,at(plate(P,t,b),(x,y,z),rot(0,0,r)),h)
    ln=lambda T,m,h,P,w,z=.0010,n=0:T.add(m,sweep([(a,b,z) for a,b in P],lambda t:boxy(w(t) if callable(w) else w,.0016,10,3.),n,(0,0,1)),h)
    smooth=lambda P,n=40:[tuple(q[:2]) for q in spline([(a,b,0) for a,b in P],n)]
    dome=lambda T,m,h,r,x,y,z=0,k=(1,1,.35),rr=0:T.add(m,at(ball(r,k,24,14),(x,y,z),rot(0,0,rr)),h)
    T=new('ambient_relaxing_loop'); ln(T,'teal_glow',None,[(math.sin(t)*.044,math.sin(2*t)*.022+.006) for t in np.linspace(0,TAU,90)],lambda t:.0052+.0022*math.sin(t*TAU*2)); [pl(T,'brass','e0ac45',star(r,5,.45),.0018,x,y,.0006) for x,y,r in((0,.042,.0075),(-.032,-.034,.005),(.034,-.032,.0062),(.0,-.030,.0038),(.046,.034,.0042))]; pl(T,'lilac','c8a4d4',crescent(.0115,26),.0020,-.036,.040,.0004)
    T=new('cathedral_in_the_forest')
    for x,h,w in((-.046,.052,.013),(-.029,.074,.016),(.030,.070,.016),(.047,.048,.013)): [pl(T,'leaf',('3f6a44','558456','74a264')[j],smooth([(-w*(1-.25*j),0),(-w*.35*(1-.2*j),h*.16),(0,h*.52),(w*.35*(1-.2*j),h*.16),(w*(1-.25*j),0)],24),.0018,x,-.042+h*.25*j*1.0,.0004+.0007*j) for j in range(3)]
    for x in(-.0105,.0105): ln(T,'stone_light','cfc4b8',[(x,-.046),(x,.006)],.0042)
    ln(T,'stone_light','cfc4b8',smooth([(-.0105,.005),(-.008,.018),(0,.030),(.008,.018),(.0105,.005)]),.0042); pl(T,'amber','f0b850',smooth([(-.0082,-.046),(-.0082,.004),(-.006,.015),(0,.0245),(.006,.015),(.0082,.004),(.0082,-.046)],50),.0012,0,0,.0003); ln(T,'wood_dark','5a3a22',[(0,-.046),(0,.022)],.0012,.0018); [ln(T,'wood_dark','5a3a22',[(-.008,y),(.008,y)],.0012,.0018) for y in(-.030,-.014,.002)]; pl(T,'brass','f0cc70',star(.0068,8,.5),.0018,0,.045,.0006)
    T=new('kings_feast'); pl(T,'brass','d6a040',[(-.034,.004),(-.040,.040),(-.022,.022),(-.012,.048),(0,.024),(.012,.048),(.022,.022),(.040,.040),(.034,.004)],.0026); ln(T,'brass','f0cc70',[(-.035,.006),(.035,.006)],.0072,.0022); [dome(T,m,h,.0046,x,y,.0026) for x,y,m,h in((-.040,.042,'red_cap','c8443a'),(-.012,.050,'teal_glow',None),(.012,.050,'teal_glow',None),(.040,.042,'red_cap','c8443a'),(-.018,.0065,'red_cap','c8443a'),(0,.0065,'teal_glow',None),(.018,.0065,'red_cap','c8443a'))]
    dome(T,'leather','b0703a',.019,.002,-.024,.0004,(1.15,.78,.20),-18); dome(T,'leather','c88a4c',.010,-.012,-.021,.0016,(1.,.7,.25),-18); ln(T,'ivory','f0e4cc',[(.020,-.030),(.036,-.036)],.0055,.0012); [dome(T,'ivory','f0e4cc',.0042,.038,-.036+s*.0034,.0008) for s in(-1,1)]; ln(T,'silver','d8dce8',smooth([(-.044,-.042),(-.015,-.047),(.015,-.047),(.044,-.042)]),.0026)
    T=new('moss_listening')
    for x,y,a,b,h in((-.022,-.030,.030,.019,'5e8448'),(.024,-.032,.030,.017,'4c7040'),(0,-.022,.026,.024,'7aa256')): dome(T,'leaf',paint_('leaf',h,.5,260,3,'8ab060'),1,x,y,.0002,(a,b,.0030))
    ear=smooth([(-.006,-.008),(-.014,.012),(-.012,.034),(.004,.044),(.019,.034),(.018,.016),(.008,.006),(.007,-.006),(-.001,-.012),(-.006,-.008)],60); pl(T,'skin','e0a884',ear[:-1],.0026,0,0,.0016); ln(T,'skin','a86a50',smooth([(-.006,.012),(-.006,.030),(.005,.037),(.013,.030),(.010,.020),(.002,.016),(.004,.006)]),.0022,.0042); [ln(T,'cream','f0e6c8',smooth([(.030+.007*j,.008+.004*j),(.035+.008*j,.020),(.030+.007*j,.032-.004*j+.008*j)]),.0017) for j in range(3)]; [(ln(T,'leaf','a8c870',[(x,y),(x+.001,y+.013)],.0010),dome(T,'amber','e0a040',.0020,x+.001,y+.014,.001)) for x,y in((-.036,-.018),(-.028,-.012),(.034,-.018),(.042,-.022))]
    T=new('tavern_after_everyone_left'); ln(T,'wood_dark','8a5632',[(-.052,-.024),(.052,-.024)],.0085); [ln(T,'wood_dark','744626',[(x,-.026),(x*1.1,-.050)],.0062,.0006) for x in(-.034,.034)]
    pl(T,'wood_light','c08a50',[(-.034,-.020),(-.032,.008),(-.010,.008),(-.008,-.020)],.0026); [ln(T,'iron','70707c',[(-.033,y),(-.009,y)],.0026,.0030) for y in(-.014,.002)]; ln(T,'wood_light','c08a50',smooth([(-.009,.004),(.001,.002),(.001,-.012),(-.009,-.014)]),.0042); pl(T,'wax','efe2c0',[(.018,-.020),(.018,.004),(.021,.006),(.025,.003),(.025,-.020)],.0024); pl(T,'amber','f8c860',smooth([(.0215,.008),(.0178,.016),(.0215,.030),(.0252,.016),(.0215,.008)],24)[:-1],.0016,0,0,.0006); ln(T,'lilac','b89ac4',smooth([(.0215,.032),(.016,.038),(.024,.044),(.018,.052)]),lambda t:.0024*(1-.7*t))
    for x in(-.030,-.012): ln(T,'wood_light','a87444',[(x,-.049),(x,-.032)],.0026,.0002)
    pl(T,'silver','d8dcec',crescent(.0100,24),.0018,-.036,.038,.0004)
    T=new('the_lute_of_least_resistance'); body=smooth([(0,.006),(.012,.000),(.021,-.016),(.018,-.032),(0,-.040),(-.018,-.032),(-.021,-.016),(-.012,.000),(0,.006)],60)[:-1]; R=-38
    for m,h,P,t,z in(('wood_light','d09450',body,.0030,.0002),): pl(T,m,h,P,t,0,0,z,R,.0011)
    c,s=math.cos(math.radians(R)),math.sin(math.radians(R)); q=lambda P:[(x*c-y*s,x*s+y*c) for x,y in P]; ln(T,'wood_dark','6a3e24',q([(0,-.002),(0,.046)]),.0062,.0026); ln(T,'wood_dark','6a3e24',q([(0,.045),(-.003,.051),(-.011,.054)]),.0056,.0024); T.add('ink',at(plate(disc(.0062,24),.0010,.0003),(*q([(0,-.014)])[0],.0030)),'2a1c20'); T.add('brass',at(ring_z(.0066,.0008,28),(*q([(0,-.014)])[0],.0038)),'d6a040'); [ln(T,'cream','f4ead0',q([(x,-.030),(x*.7,.044)]),.0007,.0044) for x in(-.0036,-.0012,.0012,.0036)]; ln(T,'wood_dark','6a3e24',q([(-.008,-.031),(.008,-.031)]),.0026,.0036)
    for x,y in((-.040,.014),(-.030,.034),(.036,-.022)): dome(T,'plum','8a5a94',.0052,x,y,.0004,(1.2,.9,.4),20); ln(T,'plum','8a5a94',[(x+.0052,y+.001),(x+.0062,y+.018)],.0016); ln(T,'plum','8a5a94',smooth([(x+.0062,y+.018),(x+.011,y+.014),(x+.012,y+.009)]),.0022)
    T=new('the_old_tower_inn'); pl(T,'stone_light','b8aaa4',[(-.016,-.048),(-.013,.006),(.013,.006),(.016,-.048)],.0030); g=np.random.default_rng(2); [pl(T,'stone_light',('c8bab0','9c9094')[i%2],[(-.0032,-.0018),(.0032,-.0018),(.0032,.0018),(-.0032,.0018)],.0012,x,y,.0026,0,.0006) for i,(x,y) in enumerate(((-.009,-.040),(.008,-.036),(-.006,-.026),(.009,-.022),(-.008,-.002),(.008,-.003)))]; pl(T,'plum','7a4a86',smooth([(-.021,.004),(-.010,.018),(-.001,.046),(.003,.050),(.010,.020),(.021,.004)],40),.0032,0,0,.0004); pl(T,'amber','f8c860',smooth([(-.0045,-.018),(-.0045,-.008),(0,-.003),(.0045,-.008),(.0045,-.018)],20),.0012,0,0,.0030); pl(T,'wood_dark','6a4226',smooth([(-.006,-.048),(-.006,-.036),(0,-.031),(.006,-.036),(.006,-.048)],20),.0012,0,0,.0030)
    ln(T,'iron','787884',[(.014,-.008),(.036,-.008)],.0022,.0014); pl(T,'wood_light','c89458',[(.020,-.030),(.020,-.014),(.040,-.014),(.040,-.030)],.0020,0,0,.0004); pl(T,'brass','8a5a20',crescent(.0052,20),.0010,.030,-.022,.0022); [ln(T,'iron','787884',[(x,-.009),(x,-.014)],.0012,.0014) for x in(.023,.037)]; ln(T,'leaf','6f9450',smooth([(-.054,-.046),(-.030,-.050),(0,-.048),(.030,-.050),(.054,-.046)]),.0062,.0004); pl(T,'silver','dfe3f2',crescent(.0098,24),.0018,-.034,.030,.0004); [pl(T,'brass','f0cc70',star(r,4,.4),.0014,x,y,.0004) for x,y,r in((.034,.034,.006),(-.044,.006,.004),(.024,.048,.0038))]
    T=new('the_tower_dreams_of_being_a_tree'); ln(T,'wood','8a6044',smooth([(0,-.046),(.001,-.024),(-.001,-.004),(.001,.010)]),lambda t:.0195-.0060*t,.0014); pl(T,'amber','f8c860',smooth([(-.0032,-.014),(-.0032,-.007),(0,-.003),(.0032,-.007),(.0032,-.014)],16),.0012,0,0,.0026); pl(T,'amber','f8c860',smooth([(-.0026,-.032),(-.0026,-.026),(0,-.023),(.0026,-.026),(.0026,-.032)],16),.0012,.002,0,.0026)
    for s in(-1,1): ln(T,'wood','8a6044',smooth([(s*.003,.002),(s*.016,.014),(s*.028,.018)]),lambda t:.0062-.003*t); ln(T,'wood','8a6044',smooth([(s*.006,-.044),(s*.020,-.049),(s*.034,-.046)]),lambda t:.0066-.0052*t)
    ln(T,'wood','8a6044',smooth([(0,.006),(.002,.022),(-.002,.034)]),lambda t:.0062-.003*t)
    for x,y,r,h in((-.032,.018,.016,'5a8a58'),(.033,.018,.016,'4c7a50'),(-.016,.034,.017,'74a264'),(.017,.035,.017,'66965c'),(0,.045,.014,'8ab870'),(0,.024,.013,'4c7a50')): dome(T,'leaf',paint_('leaf',h,.5,240,2),r,x,y,.0006,(1,.85,.20))
    for x,y in((-.034,.020),(-.014,.038),(.020,.038),(.034,.014),(.002,.048)): pl(T,'brass','f0cc70',star(.0042,5,.45),.0014,x,y,.0036)
# ---------------- the Grimoire
def leaves():
    # a stack of leaves that no longer lie quite true, gold on their edges worn to paper. Top at z 0 of its node + .0102; grimoire.gd squeezes its height
    for side,node,name in((-1,'Left','grimoire_leaves_l'),(1,'Right','grimoire_leaves_r')):
        T=Shape(name); T.reach=.006; g=np.random.default_rng(5+side); n=18; t=.0204/n
        def gilt(p):
            # worn where thumbs go
            e=sm(.35,.62,noise3(p*V(60,60,500),3+side)+.35*sm(.03,-.08,p[:,1])*(p[:,0]*side>.06)); return mix(flatc(p,'e6ae48'),flatc(p,'d8c294'),e)*(.72+.42*noise3(p*V(8,8,1700),6))[:,None]
        for i in range(n):
            z=-.0102+t*(i+.5); o=(i/n-.5); w=.1795-.0016*abs(o)*2-g.uniform(0,.0016); h=.2475-g.uniform(0,.0024); x=-side*(.0898-w/2)+0*o; T.add('cream',block((w,h,t*.93),.35),gilt,(x,g.uniform(-.0006,.0006),z))
        # headband, and two leaves with a corner turned down by somebody
        for s in(-1,1): T.add('red_cap',sweep([(-side*.0885,s*.1246,-.0095),(-side*.0885,s*.1250,0),(-side*.0885,s*.1246,.0080)],lambda u:circ(.0019,8),12),lambda p:mix(flatc(p,'b84a3c'),flatc(p,'e6c070'),(np.sin(p[:,2]*2600)>0)*1.))
        place('grimoire/grimoire','Book/%sHalf/%sStack/Pages'%(node,node),name,stay=True)
def ribbon():
    # silk, out of the lower edge, forked, with a small moon sewn on so that it finds its way back
    T=Shape('grimoire_ribbon'); w=.0044; f=lambda u,v:((u*2-1)*w*(1+.10*math.sin(v*9))+.0016*math.sin(v*6),.024-.062*v+(.0055*(1-abs(u*2-1)) if v>.999 else 0),.0006+.0026*math.sin(v*5.5)-.0060*v*v+.0007*math.cos((u-.5)*5))
    T.add('red_cap',sheet(8,34,f,(0,0,1),True),lambda p:mix(flatc(p,'c8503e'),flatc(p,'8a2c34'),sm(.3,.8,noise3(p*V(90,30,90),2)))*(.82+.34*np.abs(np.sin(p[:,0]*2400)))[:,None])
    for s in(-1,1): T.add('brass',cord([tuple(V(*f((s*.80+1)/2,v))+V(0,0,.0003)) for v in np.linspace(0,.96,22)],.00028,0 or 30,6),'e0ac45')
    T.add('brass',at(plate(crescent(.0040,22),.0011,.0004),tuple(V(*f(.5,.82))+V(0,0,.0005)),rot(6,0,20)),'f0cc70'); place('grimoire/grimoire','Book/Ribbon','grimoire_ribbon',stay=True)
run('post',letter,envelopes,pouch,sleeves,pictures,leaves,ribbon)
