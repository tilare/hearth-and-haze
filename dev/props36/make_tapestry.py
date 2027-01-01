# The sky tapestry between window and chimney: an evening over the valley, sun and moon above the tower, woven in
# wool like the rug (make_rug.py, whose pads and lines it uses) and drawn by the same shader (trips/rug.gdshader).
# It lies flat while it is made, as the rug does: x across, z downward, y toward the room. P() turns x and "up" into that.
# The node Tapestry carries pole, loops and hooks; its child Wool the cloth, turned upright.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
src_=open(os.path.join(HERE,'make_rug.py'),encoding='utf8').read(); exec(src_[src_.index('from kit86'):src_.index("run('rug'")])
from carve import grain,cloth
W,H=.68,1.0; BW,BH=.565,.875; POLE=1.035
def ground(p):
    # it hangs in soft folds that open toward its lower edge
    d=np.clip((p[:,1]+H)/(2*H),0,1); return .026+(.006+.016*d)*np.sin(p[:,0]*9.5+.7+.5*d)+.006*d*np.sin(p[:,0]*19+2)
GAIN=1.75        # it hangs where little light falls
lay_=lay
def lay(T,xz,y,f,c,follow=1.,smooth=None): return lay_(T,xz,y,f,np.minimum(c*GAIN,.80+.10*c),follow)
def crooked(p): return p*np.stack([1+.006*np.sin(p[:,1]*3+1),np.ones(len(p))],1)
def P(q): q=np.atleast_2d(np.asarray(q,float)); return q[:,:2]*V(1,-1)
def put(T,q,h,c,**k): return pad(T,P(q),h,c,**k)
def thread(T,q,w,h,c,**k): return line(T,P(q),w,h,c,**k)
def round_(r,x=0,u=0,n=40,k=1.): g=np.linspace(0,TAU,n,False); return np.stack([np.cos(g)*r+x,np.sin(g)*r*k+u],1)
def strip(lo,hi,n=40):
    # between two lines across the picture
    x=np.linspace(-BW,BW,n); return np.concatenate([np.stack([x,lo(x)],1),np.stack([x,hi(x)],1)[::-1]])
def puff(cx,cu,w,seed,hs=(.5,.8,1.,.7,.45)):
    # a cloud: humps on a flat foot
    x=np.linspace(-w,w,90); y=np.zeros(90); m=len(hs)
    for i,h in enumerate(hs): c=(i-(m-1)/2)*2*w/(m+.6); r=w*.42*h; y=np.maximum(y,np.sqrt(np.maximum(r*r-(x-c)**2,0))*1.15)
    keep=y>.004; x,y=x[keep],y[keep]; return np.concatenate([np.stack([x+cx,y+cu],1),np.stack([x[::-1][::6]+cx,np.full(len(x[::6]),cu-.012)],1)]),np.stack([x+cx,y+cu],1)
def turned_(q,a,x=0,u=0,k=1.): c,s=math.cos(a),math.sin(a); return np.asarray(q,float)@np.array([[c,s],[-s,c]])*k+V(x,u)
def wool():
    T=Shape('tapestry_wool'); T.reach=.02; q=np.random.default_rng(12)
    # the cloth itself, its border and what it is framed with
    pad(T,box(W,H,.012),.0,'38224f',d=.03,seed=3,soft_=.004); S=.0008; frame=even(box(BW+.012,BH+.012,.012),.01)
    # the sky in bands, as weavers do it: night above, embers at the horizon
    wave=lambda u,a,k,o:(lambda x:u+a*np.sin(x*k+o)+.35*a*np.sin(x*k*2.7+o*2)-.10*(x+.24)**2)
    edges=[lambda x:np.full(len(x),-.42)]+[wave(u,a,k,o) for u,a,k,o in((.02,.010,7,1.),(.115,.011,6,2.),(.215,.012,7,.4),(.33,.013,5,3.),(.46,.014,6,5.),(.61,.014,5,1.5))]+[lambda x:np.full(len(x),BH)]
    for i,c in enumerate(('e0a04a','d27a3e','b95548','8f4260','5e3468','3a2a60','241f4c')): put(T,strip(edges[i],edges[i+1],60),.0022,c,base=S,soft_=.0035,d=.016,seed=i)
    B=S+.0022
    # the sun: a round of gold, straight and licking rays in turn, as in the middle of the rug
    sx,su=-.235,.205
    for i in range(20):
        a=(i+.5)*TAU/20; big=i%2; F=flame(.205 if big else .165,.046 if big else .038,0 if big else .075); put(T,turned_(F+V(0,.128),-a,sx,su),.0040,'e2a840' if big else 'c9652f',base=B,seed=i,d=.009,soft_=.006)
    put(T,round_(.128,sx,su,64),.0066,'e6b04a',base=B,soft_=.012,d=.01,seed=40); thread(T,round_(.108,sx,su,64),.0075,.0022,'b8702c',closed=True,base=B+.0060,d=.01); put(T,round_(.072,sx,su,48),.0026,'f0cc74',base=B+.0060,soft_=.008,d=.008,seed=41)
    for i in range(12): a=i*TAU/12; thread(T,[(sx+math.sin(a)*r,su+math.cos(a)*r) for r in(.079,.100)],.006,.0018,'b8702c',base=B+.0062,d=.006)
    # the moon: a globe with its seas and craters, turned to the sun, in a thin ring of ice
    mx,mu=.262,.640
    thread(T,round_(.168,mx,mu,90),.0050,.0016,'8d86b8',closed=True,base=B,d=.012); put(T,round_(.118,mx,mu,64),.0062,'dcd2bb',base=B,soft_=.012,d=.009,seed=50); M_=B+.0058
    g=np.linspace(-1.30,1.30,40); lim=np.stack([np.cos(g)*.117,np.sin(g)*.117],1); inn=np.stack([np.cos(g[::-1])*.050+.012,np.sin(g[::-1])*.117],1); put(T,turned_(np.concatenate([lim,inn]),-.45,mx,mu),.0020,'6a6392',base=M_,soft_=.005,d=.008,seed=51)
    for x,u,a,b,t in((-.050,.040,.034,.024,.4),(-.020,-.008,.024,.020,0),(-.062,-.030,.022,.028,.3),(-.012,.070,.020,.013,.2),(-.030,-.068,.018,.012,-.3)): put(T,turned_(round_(1,0,0,26)*V(a,b)*(1+.10*np.sin(np.linspace(0,TAU,26,False)*3+x*90))[:,None],t,mx+x,mu+u),.0015,'aaa0a8',base=M_,soft_=.0040,d=.006,seed=52)
    for x,u,r in((.012,.040,.010),(-.085,.012,.008),(-.006,-.046,.009),(-.044,.084,.006)): thread(T,round_(r,mx+x,mu+u,18),.0038,.0014,'f2ead2',closed=True,base=M_,d=.004)
    # stars, three of them joined as one does through the telescope
    fig=[(-.455,.700),(-.360,.770),(-.245,.715),(-.140,.765),(-.060,.690),(-.170,.620),(-.245,.715)]; thread(T,dense([(a,b) for a,b in fig],.02,False),.0036,.0012,'a79fd0',base=B,d=.014)
    for k,(x,u) in enumerate(fig[:-1]): put(T,turned_(starry(.026 if k%2 else .020,5,.46),q.uniform(0,6),x,u),.0042,'efe0b4' if k%2 else 'd9a044',base=B,d=.005,soft_=.0042,seed=60+k)
    taken=[(V(mx,mu),.185),(V(sx,su),.36)]+[(V(x,u),.052) for x,u in fig]+[(V(.19,.25),.25)]; n=0
    for _ in range(3000):
        p=V(q.uniform(-BW+.03,BW-.03),.40+.45*q.uniform(0,1)**.8); r=.016 if n<9 else .0065
        if n>=46: break
        if any(np.hypot(*(p-c))<w+r for c,w in taken): continue
        taken.append((p,r+.018)); n+=1
        if r>.01: put(T,turned_(starry(r,4 if n%3 else 5,.44),q.uniform(0,6),*p),.0036,('e6d8ae','b9a6d8')[n%2],base=B,d=.0045,soft_=.0036,seed=n)
        else: put(T,round_(r*q.uniform(.7,1.),*p,9),.0026,('d8ccA0','9f94cc')[n%2],base=B,d=.003,soft_=.0036,seed=n)
    # clouds with a bright hem
    for cx,cu,w,hs,c,c2 in((.43,.360,.155,(.5,.8,1.,.6),'a85a72','eab08a'),(-.475,.470,.115,(.5,.9,.7),'5c3f78','b98ab0'),(.05,.085,.120,(.5,1.,.7,.4),'cf7a52','f2c684')):
        o,top=puff(cx,cu,w,1,hs); o[:,0]=np.clip(o[:,0],-BW+.002,BW-.002); top=top[np.abs(top[:,0])<BW-.01]; put(T,o,.0036,c,base=B+.0022,soft_=.0060,d=.010,seed=5); thread(T,top-V(0,.009),.0062,.0018,c2,base=B+.0054,d=.010)
    # mountains: two ranges, the Mountain with its snow and the fall
    def ridge(pts): x=np.linspace(-BW,BW,150); X,Y=zip(*pts); return np.stack([x,np.interp(x,X,Y)+.008*np.sin(x*41)+.005*np.sin(x*77+1)],1)
    far=ridge([(-BW,-.03),(-.47,.045),(-.40,-.03),(-.24,-.075),(-.10,-.02),(-.02,.035),(.07,-.04),(.2,-.02),(.33,.06),(.42,-.01),(BW,.05)]); near=ridge([(-BW,-.14),(-.44,-.06),(-.33,-.17),(-.20,-.20),(-.08,-.14),(.04,-.19),(.2,-.15),(.30,-.06),(.400,.085),(.47,-.01),(BW,-.06)])
    foot=lambda u:[(BW,u),(0,u),(-BW,u)]; F1=B+.0052; put(T,np.concatenate([far,foot(-.30)]),.0034,'6a5290',base=F1,d=.012,soft_=.005,seed=70); put(T,np.concatenate([near,foot(-.46)]),.0038,'463a72',base=F1+.0034,d=.012,soft_=.006,seed=71); F2=F1+.0072
    def cap_(r,lo,hi,drop,base,seed): k=(r[:,0]>lo)&(r[:,0]<hi); t=r[k]-V(0,.004); m=len(t); low=t-np.stack([np.zeros(m),drop*np.sin(np.linspace(0,PI,m))**.7*(1+.45*np.sin(np.arange(m)*1.9))+.004],1); put(T,np.concatenate([t,low[::-1]]),.0018,'e2d6e2',base=base,d=.006,soft_=.0036,seed=seed)
    cap_(far,-.52,-.415,.030,F1+.0030,72); cap_(far,-.065,.030,.026,F1+.0030,73); cap_(near,.335,.452,.052,F2-.0002,74); cap_(near,-.49,-.395,.026,F2-.0002,75)
    thread(T,curve([(.372,-.02),(.362,-.10),(.372,-.17),(.362,-.26)],20),.011,.0022,'cfe0e6',base=F2,d=.012)
    # woods at their foot
    L1=ridge([(-BW,-.27),(-.3,-.255),(0,-.285),(.3,-.25),(BW,-.265)]); put(T,np.concatenate([L1,foot(-.60)]),.0040,'2c4a4c',base=F2,d=.014,soft_=.005,seed=76); F3=F2+.0040
    def pine(x,u,h,c,base,seed):
        w=h*.30; o=[(x,u+h)]
        for i in range(3): y=u+h*(.66-.29*i); k=w*(.50+.25*i); o+=[(x+k,y-.02*h),(x+k*.52,y+.01*h)] if i<2 else [(x+k,y)]
        o+=[(x+w*.16,u+h*.08),(x+w*.16,u),(x-w*.16,u),(x-w*.16,u+h*.08)]; o+=[(2*x-a,b) for a,b in o[1:6][::-1]]; put(T,o,.0036,c,base=base,d=.007,soft_=.0044,seed=seed)
    for i,x in enumerate(np.linspace(-BW+.035,BW-.035,17)): pine(x+q.uniform(-.008,.008),-.345+q.uniform(-.012,.012),q.uniform(.090,.125),('3c6258','31564f','4a7060')[i%3],F3-.0004,80+i)
    # meadows, and the river out of the lake down to the front
    L2=ridge([(-BW,-.36),(-.35,-.385),(-.05,-.35),(.2,-.34),(BW,-.37)]); put(T,np.concatenate([L2,foot(-BH)]),.0040,'5f7a4a',base=F3+.0022,d=.016,soft_=.006,seed=100); F4=F3+.0062
    c=curve([(-.06,-.372),(-.20,-.43),(-.13,-.52),(-.02,-.60),(-.16,-.71),(-.215,-.856)],60); w=np.linspace(.012,.085,61); d=np.gradient(c,axis=0); d/=np.hypot(*d.T)[:,None]; s=np.stack([-d[:,1],d[:,0]],1); put(T,np.concatenate([c+s*w[:,None],(c-s*w[:,None])[::-1]]),.0024,'5e93a8',base=F4,d=.011,soft_=.005,seed=101)
    for i in range(6,58,4): k=w[i]*.55; o=q.uniform(-.3,.3)*w[i]; m=c[i]+s[i]*o; thread(T,[m-V(k*.8,0),m+V(0,.003),m+V(k*.8,0)],.0055,.0016,('f0c068','dfeaec','e89a58')[i%3],base=F4+.0022,d=.006,taper=lambda t:max(math.sin(PI*min(max(t,.04),.96)),.1)**.6)
    # the hill of the tower, and the nearest bank with flowers
    hill=np.stack([np.linspace(-.03,BW,50),-.60+.20*np.sin(np.linspace(.05,1.,50)*PI*.78)**1.1],1); put(T,np.concatenate([hill,[(BW,-BH),(.02,-BH),(-.05,-.74)]]),.0044,'4a6a48',base=F4+.0024,d=.014,soft_=.007,seed=102); F5=F4+.0066
    tx=.215; g=-.455
    path_=curve([(tx-.015,g+.01),(.16,-.55),(.25,-.64),(.20,-.74),(.25,-.860)],34); thread(T,path_,.030,.0022,'c8a878',base=F5-.0006,d=.012,taper=lambda t:.35+.65*t)
    # the tower: stone in two shades, courses, a balcony, lit windows, a bent hat with a star on it
    put(T,[(tx-.082,g),(tx-.068,g+.30),(tx-.066,g+.50),(tx+.066,g+.50),(tx+.068,g+.30),(tx+.082,g)],.0062,'c4b6bc',base=F5,d=.012,soft_=.008,seed=103); Z=F5+.0060
    put(T,[(tx+.022,g+.004),(tx+.018,g+.496),(tx+.061,g+.496),(tx+.063,g+.30),(tx+.076,g+.004)],.0016,'8d7f9c',base=Z,d=.012,soft_=.004,seed=104)
    for j in range(8):
        u=g+.045+j*.058; x=np.linspace(-.068,.066,12); thread(T,np.stack([tx+x,u+.006*np.cos(x*22)],1),.0032,.0010,'6a5d80',base=Z+.0012,d=.012)
        for x in((-.035,.012) if j%2 else (-.055,-.010)): thread(T,[(tx+x,u),(tx+x,u+.027),(tx+x,u+.054)],.0030,.0009,'6a5d80',base=Z+.0011,d=.010)
    arch=lambda x,u,w,h:np.concatenate([[(x-w,u),(x+w,u)],np.stack([np.cos(np.linspace(0,PI,11))*w+x,np.sin(np.linspace(0,PI,11))*w+u+h],1)])
    for x,u,w_,h in((-.018,.37,.021,.040),(-.022,.205,.014,.026),(.012,.120,.012,.022)): put(T,arch(tx+x,g+u,w_+.007,h),.0024,'4a3350',base=Z+.0008,d=.006,soft_=.003,seed=105); put(T,arch(tx+x,g+u+.005,w_,h-.004),.0022,'f4bc58',base=Z+.0028,d=.005,soft_=.004,seed=106)
    put(T,arch(tx-.018,g+.002,.022,.045),.0024,'5a3424',base=Z+.0008,d=.006,soft_=.004,seed=107)
    put(T,[(tx-.108,g+.335),(tx-.108,g+.350),(tx+.030,g+.350),(tx+.030,g+.335)],.0040,'7a4a34',base=Z+.0006,d=.007,soft_=.004,seed=108)
    for x in np.linspace(-.102,.022,6): thread(T,[(tx+x,g+.350),(tx+x,g+.378)],.0060,.0026,'8a583c',base=Z+.0020,d=.008)
    thread(T,[(tx-.108,g+.381),(tx+.03,g+.381)],.0085,.0032,'9a6844',base=Z+.0026,d=.012)
    roof=np.concatenate([[(tx-.104,g+.490),(tx,g+.478),(tx+.104,g+.490)],curve([(tx+.104,g+.490),(tx+.052,g+.600),(tx+.020,g+.715),(tx+.030,g+.800)],16)[1:],curve([(tx+.030,g+.800),(tx-.012,g+.720),(tx-.050,g+.600),(tx-.104,g+.490)],16)[1:-1]]); put(T,roof,.0060,'7c2f5e',base=Z+.0010,d=.010,soft_=.008,seed=109)
    for j,k in enumerate((.18,.38,.58)): y=g+.49+.30*k; r=.100*(1-k)**1.1; x=np.linspace(-1,1,12); thread(T,np.stack([tx+x*r*.86+.012*k,y-.010*(1-x*x)],1),.0055,.0016,'b4608a',base=Z+.0066,d=.010)
    put(T,turned_(starry(.026,5,.46),.2,tx+.032,g+.822),.0050,'f0c258',base=B+.0060,d=.005,soft_=.005,seed=110)
    # smoke from its chimney, in rings of course
    for j,(x,u,r) in enumerate(((.118,.628,.016),(.150,.680,.021),(.188,.742,.027))): thread(T,turned_(round_(1,0,0,26)*V(r,r*.62),.3,tx+x,g+u),.0065,.0026,'d8c8dc',closed=True,base=B+.0056,d=.006)
    # two houses of the village with light in them, trees, and somebody small and orange who watches all this
    for k,(x,u,s_) in enumerate(((-.415,-.520,1.),(-.500,-.575,1.15),(-.330,-.560,.95))):
        put(T,[(x-.036*s_,u),(x-.036*s_,u+.044*s_),(x+.036*s_,u+.044*s_),(x+.036*s_,u)],.0036,'d8c2a0',base=F4,d=.008,soft_=.004,seed=120+k); put(T,[(x-.048*s_,u+.040*s_),(x,u+.088*s_),(x+.048*s_,u+.040*s_)],.0044,('a4472f','8e3a4a','b05a34')[k],base=F4+.0016,d=.007,soft_=.005,seed=123+k)
        put(T,[(x-.008,u+.012),(x-.008,u+.030),(x+.008,u+.030),(x+.008,u+.012)],.0016,'f4bc58',base=F4+.0034,d=.004,soft_=.002,seed=126)
    for k,(x,u,r) in enumerate(((-.300,-.455,.030),(-.520,-.480,.026),(-.440,-.690,.042),(-.345,-.790,.034),(.480,-.560,.040))):
        thread(T,[(x,u-r*1.5),(x,u-r*.5)],.009,.003,'5a3a2a',base=F5,d=.008); put(T,round_(r,x,u,22)*1.,.0052,('7a8a3e','8a9a4a','c07a34','6a8a4a','a88a3a')[k],base=F5+.0016,d=.007,soft_=.008,seed=130+k)
    cat=np.array([(-.020,0),(-.024,.018),(-.016,.034),(-.014,.042),(-.018,.052),(-.017,.066),(-.009,.059),(.001,.059),(.008,.066),(.010,.052),(.007,.042),(.014,.030),(.021,.014),(.020,0)])*1.15; put(T,cat+V(.395,-.545),.0052,'d98a3a',base=F5,d=.004,soft_=.005,seed=140); thread(T,curve([(.415,-.541),(.438,-.540),(.442,-.520),(.432,-.506)],12),.0085,.0036,'d98a3a',base=F5,d=.005)
    for _ in range(54):
        x,u=q.uniform(-BW+.02,BW-.02),q.uniform(-.862,-.60); i=np.argmin(np.hypot(*(c-V(x,u)).T)); j=np.hypot(*(path_-V(x,u)).T).min()
        if np.hypot(*(c[i]-V(x,u)))<w[i]+.016 or j<.026 or np.hypot(x+.44,u+.69)<.05 or np.hypot(x+.345,u+.79)<.05 or np.hypot(x-.42,u+.52)<.05: continue
        put(T,round_(.0068,x,u,8),.0034,('e6d2a0','c98aa8','d9a044','a79fd0')[_%4],base=F5,d=.003,soft_=.005,seed=_)
    # border: a vine in waves with leaves, a moon or a star in each corner
    mid=lambda a,b:(a+b)/2; X,Y=mid(W,BW)+.002,mid(H,BH)+.004; put_=lambda q_,h,c,**k:put(T,q_,h,c,base=S,**k)
    for s in(-1,1):
        u=np.linspace(-Y+.085,Y-.085,150); k=9; vine=lambda a,s=s:np.stack([s*X+.020*np.sin(a*TAU*k/(2*Y-.17)+s),a],-1); thread(T,vine(u),.0095,.0032,'7d8a58',base=S,d=.014)
        for i in range(30): a=-Y+.11+i*(2*Y-.22)/29; L,m=leaf(.052,.026,.1); th=(-1 if i%2 else 1)*1.0; z=lambda q_:turned_(q_,th,*vine(np.array([a]))[0]); put_(z(L),.0036,('6f8a5c','8a9a5e','b98a3c')[i%3],d=.008,soft_=.0042,seed=i)
        x=np.linspace(-X+.085,X-.085,110); k2=6; vin2=lambda a,s=s:np.stack([a,s*Y+.022*np.sin(a*TAU*k2/(2*X-.17)+s)],-1); thread(T,vin2(x),.0095,.0032,'7d8a58',base=S,d=.014)
        for i in range(20): a=-X+.105+i*(2*X-.21)/19; L,m=leaf(.052,.026,.1); th=PI/2+(-1 if i%2 else 1)*1.0; z=lambda q_:turned_(q_,th,*vin2(np.array([a]))[0]); put_(z(L),.0036,('6f8a5c','8a9a5e','b98a3c')[i%3],d=.008,soft_=.0042,seed=i)
        for t in(-1,1):
            if s*t>0: put_(turned_(np.array(crescent(.044,40,cut=.80,off=.40)),PI*.25 if s<0 else PI*1.25,s*X,t*Y),.0052,'dcc794',d=.007,soft_=.007,seed=7)
            else: put_(turned_(starry(.046,8,.56),.0,s*X,t*Y),.0052,'d9a044',d=.007,soft_=.007,seed=8)
    cording(T,frame,.0085,'d0953c','8c5420',.032,y0=.0016); cording(T,even(box(W,H,.012),.01),.0100,'8a4a72','3a1c40',.036,y0=.0004)
    n=25
    for i in range(n): x=(i-(n-1)/2)*(2*W-.06)/(n-1)+q.uniform(-.004,.004); f=float(ground(np.array([[x,H]]))[0])-.006; tassel(T,q,i,lambda Q,x=x:np.stack([Q[:,0]+x,H+.004+Q[:,1]*1.45],1),f)
    print('WOOL',sum(len(p.f) for p in T.parts[M]),'triangles')
def hanger():
    # a turned pole with a sun at one end and a moon at the other, loops of cloth, two forged hooks
    T=Shape('tapestry_pole'); wood=grain('5a3a2a','3a2219',3); L=W+.085; r=.0215; z=.045
    prof=[(0,-L)]+[(r*(1+.10*math.cos(i*1.0)*.5+.55*math.exp(-((abs(i/40*2-1)-.93)/.028)**2)),-L+2*L*i/40) for i in range(41)]+[(0,L)]; T.add('wood_dark',lathe(prof,160,28),wood,(0,POLE,z),(0,0,90))
    for s in(-1,1): T.add('brass',lathe([(0,0),(.026,.001),(.030,.008),(.024,.016),(.014,.022),(.012,.030),(.017,.036),(.010,.044),(0,.045)],40,28),None,(s*(L-.002),POLE,z),(0,0,-90*s))
    x=-(L+.072); T.add('brass',plate([(a*1.,b) for a,b in starry(.050,10,.62)][::1],.010,.003),None,(x,POLE,z-.005)); T.add('brass',ball(.024,(1,1,.55),26,14),None,(x,POLE,z+.003))
    T.add('brass',plate(crescent(.052,36,cut=.80,off=.42),.012,.0035),None,(L+.058,POLE,z-.006))
    for i in range(7):
        x=(i-3)*(2*W-.12)/6; w=.036; front=float(ground(np.array([[x,-H]]))[0])+.004
        def f(u,v,x=x):
            a=u*2.6-.35; 
            if u<.22: k=u/.22; return V(x+(v-.5)*2*w,(H-.050)*(1-k)+(POLE)*k,front*(1-k)+(z+r+.0055)*k)
            a=(u-.22)/.78*PI*1.12; return V(x+(v-.5)*2*w*(1-.06*math.sin(a)),POLE+(r+.0055)*math.sin(a),z+(r+.0055)*math.cos(a))
        T.add('plum',sheet(26,6,f,(0,0,1),True),cloth('6a3a6e','4a2452',i)); 
        for s in(-1,1): T.add('amber',cord([f(u,.5+s*.40)+V(0,0,.0016 if u<.3 else 0) for u in np.linspace(.02,.5,12)],.0024,14,8),'c98a34')
        T.add('amber',ball(.0115,(1,1,.55),18,10),'d9a044',(x,H-.030,front+.005))
    for s in(-1,1):
        x=s*.245; T.add('iron',sweep([(x,POLE+.020,-.16),(x,POLE-.010,-.04),(x,POLE-.034,z-.010),(x,POLE-.033,z+.016),(x,POLE-.010,z+.036),(x,POLE+.020,z+.040),(x,POLE+.030,z+.050)],lambda t:boxy(.014,.0085*(1-.5*t)),40),'3a3438')
S_='room/furnishings'; R_=[.3827,0,-.9239,0,1,0,.9239,0,.3827,4.914,2.82,-2.143]
def tapestry():
    wool(); hanger(); place(S_,'Tapestry','tapestry_pole',at=R_); place(S_,'Tapestry/Wool','tapestry_wool',keep=True,stay=True)
run('tapestry',tapestry)
