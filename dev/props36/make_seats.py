# More places to sit: a chair for the balcony, two cushions before the hearth, and the window seat.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
_small=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'make_small.py'),encoding='utf8').read()
_run=os.environ.pop('WHO',None); exec(_small[:_small.index('# ---------------- boots')]); exec(_small[_small.index('# ---------------- floor cushions'):_small.index('def cushions()')])
_place=place; ALONG=lambda t:t
def turnedleg(T,a,b,r,mat='wood',tint=None):
    # a turned stick from a to b: a bulge, two rings, slim ends
    q=lambda t:r*(.78+.42*math.exp(-((t-.42)/.20)**2)+.34*math.exp(-((t-.16)/.022)**2)+.34*math.exp(-((t-.74)/.022)**2)); a,b=V(*a),V(*b)
    T.put(mat,rope([tuple(a+(b-a)*i/40) for i in range(41)],q),tint=tint)
grain=lambda s:(lambda p:.86+.26*noise3(p*V(9,30,9),s)+.10*np.sin(p[:,0]*140+4*noise3(p*8,s)))
# ---------------- a chair as old as the rocking one, but calmer. Faces +Z, the seat is at .45
def garden_chair():
    T=Hero('garden_chair'); Y=.415
    def seat(q,g): k=1+.10*np.abs(np.cos(g))**3; d=np.hypot(q[:,0]*.92,q[:,2]); return np.stack([q[:,0]*1.04,q[:,1]-.012*np.exp(-(d/.14)**2)*(q[:,1]>0),q[:,2]*.94*k],1)
    T.put('wood',lathe([(0,-.020),(.16,-.022),(.215,-.020),(.236,-.010),(.240,.004),(.230,.016),(.20,.021),(.12,.018),(0,.016)],36,56,seat),(0,Y,0),tint=grain(1))
    for x,z in((-1,1),(1,1),(-1,-1),(1,-1)): turnedleg(T,(x*.215,.004,z*.215-.01),(x*.150,Y-.01,z*.145),.0215,tint=.92)
    for z in(-1,1): turnedleg(T,(-.186,.165,z*.180-.008),(.186,.165,z*.180-.008),.0115,tint=.85)
    turnedleg(T,(-.186,.215,-.17),(-.186,.215,.16),.0115,tint=.85); turnedleg(T,(.186,.215,-.17),(.186,.215,.16),.0115,tint=.85)
    top=lambda t:V(math.sin(t)*.268,.905+.040*math.cos(t*1.5),-.075-.215*math.cos(t)); 
    for t in(-.78,-.39,0,.39,.78): b=V(math.sin(t*1.0)*.205,Y+.012,-.03-.150*math.cos(t)); turnedleg(T,b,top(t)-V(0,.02,0),.0105 if t else .013,tint=1.0)
    # the rail at the top, fat in the middle, with a moon on it
    P=[tuple(top(t)) for t in np.linspace(-1.12,1.12,41)]; T.put('wood',moved(rope([(p[0],p[1]/1.0,p[2]) for p in P],lambda t:.021+.013*math.sin(t*math.pi)**2,0)),tint=grain(2))
    T.put('brass',plate(crescent(.030),.007,.002),V(0,.935,-.262)+V(-.006,0,0),(8,0,20))
    # arms that bend out and rest on posts
    for x in(-1,1):
        P=[(x*.245,.735,-.165),(x*.292,.700,-.06),(x*.305,.688,.08),(x*.292,.684,.185),(x*.268,.682,.215)]
        T.put('wood',rope(P,lambda t:.0165+.012*sm(.45,.9,t)-.010*sm(.95,1.0,t),36),tint=grain(3+x)); turnedleg(T,(x*.212,Y+.008,.095),(x*.296,.680,.12),.0145)
        turnedleg(T,(x*.214,Y+.008,-.10),(x*.246,.735,-.16),.0135)
    def tuft(q,g):
        sq=1/np.maximum(np.abs(np.sin(g)),np.abs(np.cos(g)))**.45; f=np.abs(np.cos(g*4))**.7; rr=np.hypot(q[:,0],q[:,2])/.2; return np.stack([q[:,0]*sq,q[:,1]-.010*(1-f)*np.exp(-((rr-.45)/.35)**2)*(q[:,1]>.03),q[:,2]*sq*.93],1)
    T.put('amber',lathe([(0,.004),(.12,.0),(.172,.006),(.188,.026),(.178,.046),(.13,.060),(.07,.056),(.025,.046),(0,.042)],40,72,tuft),(0,Y+.018,.005),tint=lambda p:.82+.28*noise3(p*20,5)); T.put('plum',lathe([(0,.010),(.014,.008),(.017,.002),(0,-.004)],12,20),(0,Y+.062,.005))
    place('props/garden_chair','Visual/Chair','garden_chair')
# ---------------- three legs, a round top with the rings of the tree in it. The top is at .42
def stool():
    T=Hero('stool'); warp=lambda q,g:q*np.stack([1+.022*np.sin(g*3+1),1+0*g,1+.022*np.sin(g*3+1)],1)-np.stack([0*g,.010*np.exp(-(np.hypot(q[:,0],q[:,2])/.10)**2)*(q[:,1]>0),0*g],1)
    T.put('wood_light',lathe([(0,-.030),(.12,-.032),(.176,-.026),(.192,-.008),(.190,.010),(.172,.024),(.12,.027),(.06,.026),(0,.026)],40,64,warp),(0,.394,0),tint=lambda p:(.86+.12*np.sin(np.hypot(p[:,0]-.02,p[:,2])*230+3*noise3(p*14,4)))*(.92+.2*noise3(p*30,2)))
    for i in range(3):
        a=TAU*i/3; d=V(math.sin(a),0,math.cos(a)); turnedleg(T,d*.200+V(0,.004,0),d*.105+V(0,.378,0),.021,'wood_dark',1.2)
        b=TAU*(i+1)/3; e=V(math.sin(b),0,math.cos(b)); turnedleg(T,d*.172+V(0,.115+.018*i,0),e*.172+V(0,.115+.018*i,0),.0095,'wood_dark',1.1)
    place('props/stool','Visual/Stool','stool')
# ---------------- before the hearth
def hearth():
    cushion('cushion_wine','X',.300,.140,'plum','amber',2); cushion('cushion_sage','X',.290,.150,'sage','cream',5); PLACES[:]=[q for q in PLACES if not q['node'].endswith('/X')]
    place('props/hearth_cushion','Visual/Cushion','cushion_wine',stay=True)
# ---------------- the seat in the window. Root on the floor below the old window, +Z into the room: the wall is at z .1 to .2,
# the niche goes back to -.36 and is 1.5 wide, open from .44 to 2.8. The glass stands at -.38.
def nook():
    T=Hero('window_seat'); T.reach=.30; F=.70; B=-.355; W=.735
    wall=lambda x:.103+.1317*abs(x)
    # the old chest, longer now: planks, bands, a lock
    n=0
    for i in range(3):
        y=.075+.118*i; T.put('wood',stone((1.44,.112,.045),30+i,7,.30,.35),(0,y,F-.035),tint=grain(30+i))
    for x in(-1,1):
        for i in range(3): T.put('wood',stone((.045,.112,.56),40+i+x,6,.30,.35),(x*.700,.075+.118*i,F-.32),tint=grain(40+i+x))
    T.put('wood_dark',stone((1.50,.035,.62),51,7,.4,.3),(0,.020,F-.300))
    for x in(-.52,.52):
        T.put('brass',sheet(3,20,lambda u,v,x=x:(x+(u-.5)*.050,.030+.355*v,F-.006+.003*math.sin(u*math.pi)),(0,0,1),True),tint=lambda p:.80+.3*noise3(p*30,3))
        for y in(.07,.19,.31): T.put('brass',ball(.0085,(1,1,.6),12,8),(x,y,F-.002),tint=1.15)
    T.put('brass',plate([(-.040,.045),(-.046,0),(-.030,-.040),(0,-.058),(.030,-.040),(.046,0),(.040,.045)],.010,.003),(0,.315,F-.014)); T.put('iron',plate(disc(.0085),.002,0),(0,.318,F-.003)); T.put('iron',plate([(-.004,0),(.004,0),(.006,-.022),(-.006,-.022)],.002,0),(0,.316,F-.003))
    # the board one sits on, with a soft round edge, running into the niche
    for i,(z0,z1) in enumerate(((.46,F+.035),(.235,.455),(-.06,.230),(B,-.065))):
        w=1.52 if z0>.2 else 1.475; T.put('wood_light' if 0 else 'wood',stone((w,.042,z1-z0),60+i,7,.45,.25),(0,.418,(z0+z1)/2),tint=grain(60+i))
    # panels at the sides and overhead, boards standing
    for x in(-1,1):
        for i in range(4):
            z0=B+.01+i*.133; z1=z0+.128; z1=min(z1,wall(.75)+.035); T.put('wood',stone((.026,2.33,z1-z0),70+i+5*x,7,.35,.2),(x*(W+.005),1.605,(z0+z1)/2),tint=grain(70+i+5*x))
    for i in range(4):
        z0=B+.01+i*.133; T.put('wood',stone((1.45,.026,.128),85+i,7,.35,.2),(0,2.783,z0+.064),tint=grain(85+i))
    # below the glass: two panels in a frame, and a ledge just wide enough for a cup
    T.put('wood',stone((1.45,.61,.030),90,7,.2,.15),(0,.765,B-.004),tint=grain(90))
    for x in(-.362,.362):
        for q,s in(((x,1.005),(.60,.050)),((x,.505+.03),(.60,.050)),((x-.300,.77),(.050,.50)),((x+.300,.77),(.050,.50))): T.put('wood_dark',stone((s[0],s[1],.026),int(100+x*10+q[1]*9),6,.4,.2),(q[0],q[1],B+.020),tint=1.15)
        T.put('brass',plate(star(.052,5,.5) if x<0 else crescent(.050),.008,.002),(x,.78,B+.010),(0,0,0 if x<0 else 20))
    T.put('wood',stone((1.47,.040,.150),110,7,.5,.2),(0,1.090,B+.045),tint=grain(110))
    # the frame around the niche, on the wall
    for x in(-1,1):
        T.put('wood_dark',stone((.115,2.46,.075),120+x,8,.40,.3),(x*.802,1.655,wall(.80)+.022),(0,-7.5*x,0),tint=lambda p:1.1+.25*noise3(p*V(20,4,20),6)); T.put('wood_dark',ball(.050,(1,1,.75)),(x*.802,2.945,wall(.8)+.035)); T.put('brass',plate(star(.030,5,.5),.008,.002),(x*.802,2.90-.03,wall(.8)+.058))
        T.put('wood_dark',stone((.86,.125,.080),124+x,7,.42,.3),(x*.405,2.862,wall(.40)+.026),(0,-7.5*x,0),tint=1.12)
    T.put('wood_dark',stone((.20,.17,.10),128,6,.45,.3),(0,2.875,wall(0)+.045),tint=1.15); T.put('brass',plate(crescent(.052),.010,.003),(.006,2.878,wall(0)+.092),(0,0,25))
    # upholstery: one long cushion, buttoned
    def pad(u,v,top=True):
        x=(u-.5)*2; z=(v-.5)*2; e=(1-abs(x)**14)*(1-abs(z)**10); X,Z=x*.705,z*.475+.135
        bx=((X+.70)/.35)%1-.5; bz=((Z+.36)/.33)%1-.5; r=math.hypot(bx*.35,bz*.33); return X,.440+.088*max(e,0)**.42-.022*math.exp(-(r/.040)**2)-.006*math.exp(-(min(abs(bx)*.35,abs(bz)*.33)/.012)**2),Z
    T.put('plum',sheet(90,56,pad,(0,1,0)),tint=lambda p:(.84+.26*noise3(p*16,7))*(1+.05*np.sin(p[:,0]*330)*np.sin(p[:,2]*330)))
    for i in range(4):
        for j in range(3):
            x=-.70+.35*(i+.5); z=-.36+.33*(j+.5)
            if abs(x)<.66 and -.30<z<.57: T.put('amber',ball(.011,(1,.55,1),12,8),(x,.512,z))
    T.put('amber',rope([(-.695,.468,.612),(-.3,.470,.618),(.3,.470,.618),(.695,.468,.612)],.0075,40)); 
    # two pillows against the sides, a blanket somebody forgot to fold
    def pillow(mat,trim,at,r,s,seed):
        def pil(q,g): c,sn=np.cos(g),np.sin(g); k=1/np.maximum(np.abs(c),np.abs(sn))**.72; return np.stack([q[:,0]*k,q[:,1]*(1-.0*k),q[:,2]*k],1)
        P=[(0,-.062),(.10,-.056),(.155,-.034),(.180,-.006),(.182,.006),(.155,.034),(.10,.056),(0,.062)]; T.put(mat,lathe([(a*s,b*s) for a,b in P],30,64,pil),at,r,tint=lambda p:.82+.3*noise3(p*18,seed)); R=rot(*r)
        g=np.linspace(0,TAU,81); k=1/np.maximum(np.abs(np.cos(g)),np.abs(np.sin(g)))**.72; T.put(trim,rope([tuple(V(*at)+R@V(math.sin(a)*.184*s*q,0,math.cos(a)*.184*s*q)) for a,q in zip(g,k)],.0055*s))
    pillow('amber','plum',(-.615,.735,.08),(0,8,-76),1.0,11); pillow('lilac','cream',(.600,.715,-.10),(0,-14,74),.92,12); pillow('sage','cream',(-.505,.665,-.13),(12,30,-58),.74,13)
    for i in range(4): T.put(['blanket','cream','blanket','amber'][i],stone((.30-.012*i,.022,.24-.008*i),140+i,8,.9,.6),(.545,.535+.021*i,.435),(0,-9+3*i,0),tint=lambda p:.85+.25*noise3(p*V(60,20,60),i))
    place('props/window_seat','Visual/Seat','window_seat')
for f in(garden_chair,stool,hearth,nook):
    if not _run or f.__name__ in _run.split(','): f()
finish('seats')
