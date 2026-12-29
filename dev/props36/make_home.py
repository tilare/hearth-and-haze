# The inside of the small house, ground floor. Everything here is as large as if a wizard of ordinary size lived in it:
# props/small_home.tscn (dev/home78.gd) hangs it into the house at .09, so that paint, grain and furniture of the tower fit.
# Origin on the floor below the front wall, X along the wall, Z toward the door. Bodies: dev/club74.py repeats the measures.
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
from sdf import *
exec(open(os.path.join(HERE,'dye.py')).read())
GLOW='res://room/shelf_window.tres'; rng=np.random.default_rng(78)
# half widths before and behind the plaster of the tower, the plaster, front and back wall, ceiling, the floor above
SLIM,WIDE,PLASTER,FRONT,BACK,TOP,UP=1.756,2.5,-.333,1.20,-6.278,2.645,2.833
# stairs: three risers up to a landing in the corner, then eleven along the back wall
SIDE,TURN,RISE,RUN,HEAD=-5.06,-1.39,UP/14,.27,1.31; REST=3*RISE
def flat(m,h,k=1.0): c=dye(m,h)*k; return lambda p:np.tile(c,(len(p),1))
def uneven(m,h,s=1.2,k=.20,seed=0): c=dye(m,h); return lambda p:np.outer(1-k/2+k*noise3(p*s,seed),c)
def bar(T,m,a,b,w,d,tint=None,seed=0,bow=0,n=6,rough=.35):
    a,b=V(*a),V(*b); L=np.linalg.norm(b-a); u=(b-a)/L; f=V(0,0,1) if abs(u[2])<.9 else V(1,0,0); s=np.cross(u,f); s/=np.linalg.norm(s); f=np.cross(s,u)
    q=stone((w,L,d),seed,n,.30,rough); q.v[:,0]+=bow*(1-(q.v[:,1]/(L/2))**2)+w*.05*np.sin(q.v[:,1]*5+seed); q.axis=V(0,1,0); T.put(m,q,(a+b)/2,np.stack([s,u,f],1),tint=tint)
def slab(T,m,x0,x1,y0,y1,z0,z1,seed=0,tint=None,n=9,bevel=.15,rough=.10,axis=None):
    q=stone((x1-x0,y1-y0,z1-z0),seed,n,bevel,rough); q.axis=V(*axis) if axis else q.axis; return T.put(m,q,((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),tint=tint)
def board(T,m,x0,x1,y0,y1,z0,z1,axis=(1,0,0),tint=None,bevel=1.0):
    q=block((x1-x0,y1-y0,z1-z0),bevel); q.axis=V(*axis); return T.put(m,q,((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),tint=tint)
class At:
    def __init__(s,T,o,yaw=0,k=1.0): s.T=T; s.o=V(*o); s.R=rot(0,yaw,0); s.k=k
    def put(s,m,p,pos=(0,0,0),r=None,k=1.0,tint=None):
        R=np.eye(3) if r is None else (rot(*r) if not isinstance(r,np.ndarray) else r); return s.T.put(m,p,s.R@V(*pos)*s.k+s.o,s.R@R,k*s.k,tint)
def plaque(T,m,xy,p,r,h=.012,turn=0,tint=None):
    return T.put(m,plate([(a*r,b*r) for a,b in xy],h,h*.3),p,(0,0,turn),tint=tint)
PLASTERED='dfc79f'; SAGE='5d7a6c'; OAK='7d5334'

def shell_():
    T=Hero('home_shell',group='shell'); T.reach=.35; pl=lambda s:uneven('cream',PLASTERED,1.3,.16,s)
    slab(T,'cream',-2.62,2.62,-.05,UP,BACK-.16,BACK,1,pl(1),12)
    for s in(-1,1):
        x=sorted((s*WIDE,s*2.62)); slab(T,'cream',*x,-.05,UP,BACK-.1,PLASTER+.1,3+s,pl(2),12); x=sorted((s*SLIM,s*1.92)); slab(T,'cream',*x,-.05,UP,PLASTER-.02,FRONT+.05,6+s,pl(3),9); x=sorted((s*SLIM,s*2.6)); slab(T,'cream',*x,-.05,UP,PLASTER,PLASTER+.13,9+s,pl(4),7)
    # the front, around the door
    for i,b in enumerate(((-1.80,-1.29,-.02,2.72),(.42,1.80,-.02,2.72),(-1.32,.45,2.47,2.72))): slab(T,'cream',*b,FRONT-.02,FRONT+.045,12+i,pl(5+i),7,.3)
    for x in(-1.33,.46): bar(T,'wood_dark',(x,0,FRONT-.02),(x,2.52,FRONT-.02),.13,.09,seed=int(x*50)+100)
    bar(T,'wood_dark',(-1.44,2.53,FRONT-.03),(.57,2.53,FRONT-.03),.15,.10,seed=31)
    # floor: boards of all lengths, nailed down at both ends
    board(T,'wood_dark',-2.55,2.55,-.09,-.035,BACK-.05,PLASTER,tint=.35); board(T,'wood_dark',-1.8,1.8,-.09,-.035,PLASTER-.02,1.40,tint=.35)
    x=-WIDE; k=0
    while x<WIDE-.02:
        w=min(rng.uniform(.17,.25),WIDE-x); w=WIDE-x if WIDE-x-w<.1 else w; c=x+w/2; end=1.42 if abs(c)+w/2<SLIM+.10 else PLASTER+.02; z=BACK-.02
        while z<end-.02:
            l=rng.uniform(1.3,2.6); l=end-z if end-z-l<.7 else l; q=stone((w-.012,.045,l-.010),k+200,5,.35,.16); q.axis=V(0,0,1); T.put('floor_wood',q,(c,-.0225,z+l/2),tint=rng.uniform(.82,1.18)*V(1,rng.uniform(.96,1.02),rng.uniform(.90,1.0)))
            for zz in(z+.05,z+l-.05):
                for s in(-1,1): T.put('iron',ball(.009,(1,.35,1),8,4),(c+s*(w*.5-.045),.001,zz))
            z+=l; k+=1
        x+=w
    # ceiling: boards along the house, beams across it, and the marks of a broom
    x=-WIDE-.05; k=0
    while x<WIDE:
        w=.27
        for z0,z1 in(((SIDE-.02,PLASTER+.05) if TURN-.2<x+w and x<HEAD else (BACK,PLASTER+.05)),((PLASTER,FRONT+.05) if abs(x+w/2)<SLIM+.05 else (0,0))):
            if z1>z0: q=stone((w-.012,.050,z1-z0),k+500,5,.35,.12); q.axis=V(0,0,1); T.put('wood',q,(x+w/2,TOP+.028,(z0+z1)/2),tint=rng.uniform(.62,.82))
            k+=1
        x+=w
    for i,z in enumerate((-.62,-1.90,-3.18,-4.46)): bar(T,'wood_dark',(-2.53,2.54,z),(2.53,2.54,z),.19,.17,seed=600+i,bow=.02,n=9,tint=1.15)
    bar(T,'wood_dark',(-1.8,2.55,.42),(1.8,2.55,.42),.17,.16,seed=606,bow=.02,n=8,tint=1.15); bar(T,'wood_dark',(-2.53,2.53,SIDE+.02),(2.53,2.53,SIDE+.02),.17,.14,seed=607,n=9,tint=1.1)
    for s in(-1,1):
        for z in((-1.90,-3.18) if s<0 else (-2.42,)):
            bar(T,'wood_dark',(s*2.455,0,z),(s*2.455,2.50,z),.17,.13,seed=int(620+z*9),tint=1.15); 
            if s<0: T.put('wood_dark',rope([(s*2.40,1.98,z),(s*2.28,2.20,z),(s*2.02,2.36,z),(s*1.86,2.47,z)],lambda t:.045+.012*math.sin(t*math.pi),20),tint=1.15)
        bar(T,'wood_dark',(s*(SLIM+.02),0,PLASTER+.01),(s*(SLIM+.02),2.62,PLASTER+.01),.17,.17,seed=640+s,tint=1.15)
    for i,(x,z) in enumerate(((-1.55,-3.62),(-1.30,-3.80),(-1.44,-3.95),(-1.12,-3.56),(-1.62,-3.88))): T.put('soot',lathe([(0,0),(.055+.012*(i%2),.002),(.040,.012),(0,.007)],0,18),(x,TOP+.004,z),(180,i*40,0),tint=1.6)
    # wainscot: boards with a rail on top and a foot below
    def panel(a,b,seed,skip=lambda c:False):
        a,b=V(*a),V(*b); L=np.linalg.norm(b-a); n=max(1,int(round(L/.175))); u=(b-a)/L; R=np.stack([u,V(0,1,0),np.cross(u,V(0,1,0))],1); on=[not skip(a+u*(i+.5)*L/n) for i in range(n)]
        for i in range(n):
            if on[i]: q=stone((L/n-.008,.86,.045),seed+i,4,.55,.12); q.axis=V(0,1,0); T.put('wood_light',q,a+u*(i+.5)*L/n+V(0,.45,0),R,tint=dye('wood_light',SAGE)*rng.uniform(.88,1.08))
        i=0
        while i<n:
            j=i
            while j<n and on[j]: j+=1
            if j>i:
                l=(j-i)*L/n; c=a+u*(i+j)/2*L/n
                for y,h,d in((.90,.055,.105),(.855,.035,.075),(.055,.11,.070)): q=block((l,h,d),1.2); q.axis=V(1,0,0); T.put('wood_dark' if y>.88 else 'wood_light',q,c+V(0,y,0),R,tint=1.25 if y>.88 else dye('wood_light',SAGE)*.9)
            i=max(j,i+1)
    e=.02
    for s in(-1,1):
        panel((s*(WIDE-e),0,SIDE+.62 if s<0 else BACK),(s*(WIDE-e),0,PLASTER),700+s*20,lambda c,s=s:s>0 and -2.25<c[2]<-.66); panel((s*(SLIM-e),0,PLASTER+.08),(s*(SLIM-e),0,FRONT-.03),760+s*10); panel((s*(SLIM+.09),0,PLASTER-e),(s*(WIDE-.02),0,PLASTER-e),780+s*6)
    panel((-SLIM,0,FRONT-.04),(-1.40,0,FRONT-.04),800); panel((.53,0,FRONT-.04),(SLIM,0,FRONT-.04),810)
    # the window from within: frame, sill, a rod, and curtains that are nearly drawn
    W=At(T,(1.18,1.60,FRONT-.02),180)
    G=Hero('home_pane',group='pane',seen=False); At(G,(1.18,1.60,FRONT-.02),180).put('cream',block((.78,.78,.01),1),(0,0,.004))
    for a,b in(((-.40,-.40),(-.40,.40)),((.40,-.40),(.40,.40)),((-.44,.41),(.44,.41)),((0,-.38),(0,.38)),((-.38,.02),(.38,.02))):
        thin=a[0]==0 or a[1]==.02; w=.035 if thin else .085; q=block((abs(b[0]-a[0])+w,abs(b[1]-a[1])+w,.04 if thin else .07),1.2); q.axis=V(0,1,0) if a[0]==b[0] else V(1,0,0); W.put('wood',q,((a[0]+b[0])/2,(a[1]+b[1])/2,.03))
    q=block((1.02,.055,.19),1.4); W.put('wood',q,(0,-.44,.08)); W.put('brass',rope([(-.62,.53,.12),(.62,.53,.12)],.014)); [W.put('brass',ball(.030),(s*.63,.53,.12)) for s in(-1,1)]
    for s in(-1,1):
        def cloth(u,v,s=s): x=s*(.60-u*(.40-.16*math.exp(-((v-.62)/.13)**2)*1.0)*1.0); return V(x+s*.02*math.sin(v*4),.52-v*1.02,.125+.032*math.sin(u*27+1.5*math.sin(v*2))*(.5+.5*v)+.012*math.sin(u*11+v*3))
        W.put('blanket',sheet(56,30,cloth,(0,0,1),True),tint=lambda p:np.outer(np.where(np.abs(((p[:,1]+2)*9)%1-.5)<.06,1.5,1.0),dye('blanket','a8553a')))
        W.put('amber',rope([(s*.60,-.115,.15),(s*.50,-.13,.195),(s*.42,-.115,.16)],.014,14)); 
    # hooks by the door, with a scarf, a bag and an umbrella in a thimble below
    H=At(T,(-SLIM+.035,1.62,.45),90); q=block((1.10,.13,.045),1.4); H.put('wood',q)
    for i in range(4): x=-.42+i*.28; H.put('brass',rope([(x,.0,.02),(x,-.02,.09),(x,.02,.125),(x,.065,.12)],.013,14)); H.put('brass',ball(.020),(x,.068,.12))
    H.put('blanket',sheet(18,60,lambda u,v:V(-.42+(u-.5)*(.13+.05*abs(v-.5)*2)+.012*math.sin(v*20),.045-abs(v-.42)*1.45+.10*max(0,1-abs(v-.42)*14)*.4,.10+.045*(1 if v>.42 else -1)*min(1,abs(v-.42)*9)+.014*math.sin(u*12+v*3)),(0,0,1),True),tint=lambda p:np.outer(np.ones(len(p)),dye('blanket','c2912f'))*np.where(np.abs((p[:,1]*7)%1-.5)<.17,.55,1.)[:,None])
    bag=join(.05,ell((.14,-.44,.10),(.17,.15,.07)),ell((.14,-.36,.10),(.13,.10,.06))); H.put('leather',skin(bag,(-.08,-.66,-.01),(.36,-.20,.22),.018)); H.put('leather',plate([(-.14,.0),(.14,.0),(.12,-.14),(.0,-.20),(-.12,-.14)],.018,.006),(.14,-.30,.155),(-8,0,0),tint=.75); H.put('brass',ball(.018),(.14,-.44,.185)); H.put('leather',rope([(.02,-.34,.10),(.10,.0,.10),(.14,.03,.10),(.18,.0,.10),(.26,-.34,.10)],.012,24),tint=.75)
    U=V(-1.52,0,.98); T.put('iron',shell([(.125,0),(.14,.02),(.120,.30),(.112,.33),(.103,.31),(.112,.03)],0,40,lambda q,g:q*np.stack([1+.012*np.sin(g*26)*(q[:,1]>.06),1+0*g,1+.012*np.sin(g*26)*(q[:,1]>.06)],1)),U,tint=2.6)
    for i in range(5): T.put('iron',hoop(.128-.0040*i,.006,40),U+V(0,.06+i*.045,0),tint=2.9)
    T.put('plum',rope([U+V(.02,.06,0),U+V(.0,.45,-.01),U+V(-.03,.86,-.02)],lambda t:.026+.040*math.sin(min(t*1.15,1)*math.pi)**.6*(t<.87),30),tint=dye('plum','5d3f8f')); T.put('wood',rope([U+V(-.03,.86,-.02),U+V(-.035,1.02,-.02),U+V(.01,1.08,-.02),U+V(.05,1.03,-.02)],.017,16))

def stairs():
    T=Hero('home_stairs',group='stairs'); T.reach=.30; W0,W1=BACK+.005,SIDE; wine='7a2437'
    def step(x0,x1,z0,z1,y,s,ax):
        # one tread with a worn middle and the board below it
        q=stone((x1-x0,.05,z1-z0),s,6,.45,.14); across=2 if ax==0 else 0; q.v[:,1]-=.007*np.exp(-(q.v[:,across]/.28)**2)*(q.v[:,1]>0); q.axis=V(0,0,1) if ax==0 else V(1,0,0); T.put('wood',q,((x0+x1)/2,y-.025,(z0+z1)/2),tint=rng.uniform(.95,1.12))
    # the two steps before the landing, the first one wider and round at its corner
    for i in(0,1):
        y=(i+1)*RISE; z1=-4.46-i*.30; step(-2.49,TURN+(.10 if i==0 else .035),SIDE-.02,z1+.03+(.05 if i==0 else 0),y,900+i,1); board(T,'wood_light',-2.49,TURN+(.05 if i==0 else 0),0,y-.04,SIDE,z1,(1,0,0),tint=dye('wood_light',SAGE)*.95)
    q=stone((TURN+2.49+.02,.05,W1-W0+.03),905,8,.35,.12); T.put('wood',q,((TURN-2.49)/2+.01,REST-.025,(W0+W1)/2+.015)); board(T,'wood_light',-2.49,TURN,.0,REST-.04,SIDE-.03,SIDE,tint=dye('wood_light',SAGE)*.95)
    line=lambda x:REST+RISE+(x-TURN)/RUN*RISE     # along the noses of the steps
    for i in range(10): x=TURN+i*RUN; y=REST+(i+1)*RISE; step(x-.035,x+RUN+.01,W0,W1+.02,y,910+i,0)
    for i in range(11): x=TURN+i*RUN; y=REST+i*RISE; board(T,'wood_light',x,x+.025,y-.02,y+RISE-.03,W0,W1,(0,0,1),tint=dye('wood_light',SAGE)*rng.uniform(.9,1.05))
    # the side toward the room: a slanted board over upright ones, which leave room for a very small house
    n=15; w=(HEAD-TURN)/n
    for i in range(n):
        x=TURN+i*w; low=.66 if .34<x+w/2<.90 else .0; hi=line(x+w)-.40
        if hi>low+.05: q=stone((w-.008,hi-low,.045),930+i,5,.5,.12); q.axis=V(0,1,0); T.put('wood_light',q,(x+w/2,(low+hi)/2,W1-.01),tint=dye('wood_light',SAGE)*rng.uniform(.88,1.06))
    a,b=V(TURN-.02,line(TURN)-.29,W1+.012),V(HEAD+.02,line(HEAD)-.36,W1+.012); bar(T,'wood',a,b,.34,.055,seed=950,n=8,rough=.12); u=(b-a)/np.linalg.norm(b-a); o=V(-u[1],u[0],0); T.put('wood_dark',rope([a-o*.15+V(0,0,.03),b-o*.15+V(0,0,.03)],.018),tint=1.3); T.put('wood_dark',rope([a+o*.13+V(0,0,.03),b+o*.13+V(0,0,.03)],.018),tint=1.3)
    board(T,'wood_light',TURN,HEAD+.03,0,.11,W1+.0,W1+.03,tint=dye('wood_light',SAGE)*.8) if False else [board(T,'wood_light',x0,x1,0,.11,W1,W1+.032,tint=dye('wood_light',SAGE)*.85) for x0,x1 in((TURN,.35),(.89,HEAD+.03))]
    # its end toward the store below the upper floor
    for i in range(7): z=W0+i*.174; q=stone((.045,TOP,.166),970+i,4,.5,.12); q.axis=V(0,1,0); T.put('wood_light',q,(HEAD+.01,TOP/2,z+.087),tint=dye('wood_light',SAGE)*rng.uniform(.85,1.0))
    # posts, railing, and turned sticks between them
    def newel(x,z,y0,h):
        q=stone((.125,h,.125),int(x*70+z*90)+2000,5,.35,.12); q.axis=V(0,1,0); T.put('wood_dark',q,(x,y0+h/2,z),tint=1.35); T.put('wood_dark',lathe([(0,0),(.085,0),(.092,.018),(.070,.040),(.040,.055),(.052,.085),(.066,.125),(.052,.165),(.020,.182),(0,.184)],36,28),(x,y0+h,z),tint=1.5)
    def stick(x,y0,y1,z):
        h=y1-y0
        if h>.12: T.put('wood',lathe([(0,0),(.026,0),(.026,h*.12),(.014,h*.16),(.024,h*.30),(.020,h*.46),(.012,h*.62),(.015,h*.80),(.024,h*.86),(.024,h),(0,h)],44,14),(x,y0,z),tint=1.1)
    RX=TURN+.0; newel(RX,-4.44,0,1.12); newel(RX,W1,0,1.92)
    r=lambda P:T.put('wood_dark',rope(P,.036,24),tint=1.45)
    r([(RX,1.02,-4.44),(RX,1.24,-4.74),(RX,1.52,W1)])
    for z,y in((-4.60,RISE),(-4.72,RISE),(-4.85,2*RISE),(-4.96,2*RISE)): stick(RX-.0,y,1.02+(-4.44-z)*.82-.03,z)
    end=-.02; r([(RX,line(RX)+.76,W1),((RX+end)/2,line((RX+end)/2)+.79,W1),(end,TOP-.10,W1)])
    for i in range(10):
        for k in(.07,.205):
            x=TURN+i*RUN+k; y=REST+(i+1)*RISE; stick(x,y,min(line(x)+.76,2.47),W1)
    # a carpet over all of it, held by brass rods
    c=lambda p:np.outer(.86+.25*noise3(p*5,2),dye('blanket',wine)); xm=(-2.49+TURN)/2; zm=(W0+W1)/2; w=.33; tr=lambda x0,x1,y0,y1,z0,z1:T.put('blanket',stone((x1-x0,y1-y0,z1-z0),int(rng.integers(900)),5,.8,.12),((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),tint=c)
    for i in(0,1): y=(i+1)*RISE; z1=-4.46-i*.30; tr(xm-w,xm+w,y-.006,y+.012,z1-.31,z1+(.09 if i==0 else .04)); tr(xm-w,xm+w,y-RISE,y+.006,z1-.004,z1+.016); T.put('brass',rope([(xm-w-.05,y+.018,z1-.285),(xm+w+.05,y+.018,z1-.285)],.009))
    tr(xm-w,xm+w,REST-.006,REST+.012,zm-w,W1+.04); tr(xm-w,xm+w,REST-RISE,REST,SIDE+.0,SIDE+.016); tr(xm+w-.02,TURN+.0,REST-.006,REST+.0115,zm-w,zm+w)
    for i in range(10):
        x=TURN+i*RUN; y=REST+(i+1)*RISE; tr(x-.045,x+RUN+.004,y-.008,y+.011,zm-w,zm+w); tr(x-.022,x+.002,y-RISE,y+.004,zm-w,zm+w); T.put('brass',rope([(x-.028,y-RISE+.022,zm-w-.05),(x-.028,y-RISE+.022,zm+w+.05)],.009))
    for s in(-1,1):
        T.put('amber',rope([(xm+s*w*.90,REST+.013,W1+.03),(xm+s*w*.90,REST+.013,zm-w if s<0 else zm+w)],.008))
        for i in range(10): x=TURN+i*RUN; y=REST+(i+1)*RISE; T.put('amber',rope([(x-.040,y+.012,zm+s*w*.90),(x+RUN,y+.012,zm+s*w*.90)],.008))
    # on the way up: stamps in frames, each of which says the same
    for k,(x,y,h,t) in enumerate(((-1.95,1.72,'a8485a',-3),(-.86,2.10,'3f6f78',2))): stamp(T,(x,y,W0+.005),h,t)

def stamp(T,at,hue,turn):
    A=At(T,at); w,h=.24,.30; R=rot(0,0,turn); put=lambda m,q,p,r=(0,0,0),tint=None:A.put(m,q,R@V(*p),R@rot(*r),tint=tint)
    for a,b in(((-w-.05,-h-.05),(w+.05,-h-.05)),((w+.05,-h-.05),(w+.05,h+.05)),((w+.05,h+.05),(-w-.05,h+.05)),((-w-.05,h+.05),(-w-.05,-h-.05))): L=abs(b[0]-a[0])+abs(b[1]-a[1])+.05; q=block((L,.055,.045),1.4); put('wood',q,((a[0]+b[0])/2,(a[1]+b[1])/2,.022),(0,0,0 if a[1]==b[1] else 90))
    put('wood_dark',block((2*w+.08,2*h+.08,.012),1),(0,0,.006)); ed=[]
    for a,b in(((-w,-h),(w,-h)),((w,-h),(w,h)),((w,h),(-w,h)),((-w,h),(-w,-h))):
        n=16 if a[1]==b[1] else 20
        for i in range(n): t=i/n; k=1-.05*(i%2)-.03; ed.append(((a[0]+(b[0]-a[0])*t)*k,(a[1]+(b[1]-a[1])*t)*k))
    put('paper',plate(ed,.012,.003),(0,0,.012)); put('cream',plate([(-.18,-.24),(.18,-.24),(.18,.24),(-.18,.24)],.008,.002),(0,0,.022),tint=lambda p:mix(np.tile(dye('cream',hue),(len(p),1)),dye('cream',hue)*1.5,sm(-.24,.24,p[:,1])))
    put('cream',plate([(a*.14,b*.14) for a,b in((-.35,-1),(.35,-1),(.35,.35),(.8,.35),(.0,1.2),(-.8,.35),(-.35,.35))],.008,.002),(0,-.01,.029),tint=flat('cream','f6e3c2'))

def bed():
    # a matchbox for a bed and matches for its posts. Origin on the floor at its middle, head toward +Z
    T=Hero('home_bed',group='bed'); T.reach=.25; w,l=.54,1.03; blue='3f5f8a'
    for s in(-1,1):
        slab(T,'wood_light',s*w-.02,s*w+.02,.16,.50,-l,l,20+s,lambda p:mix(np.tile(dye('wood_light',blue),(len(p),1)),dye('wood_light','5a2f2a')*(.8+.4*noise3(p*60))[:,None],((np.abs(p[:,1])<.09))*1.),8,.4,.1,(0,0,1)); 
    slab(T,'wood_light',-w,w,.16,.50,-l-.02,-l+.02,24,flat('wood_light','c9a55c'),7,.4,.1,(1,0,0)); slab(T,'wood_light',-w,w,.18,.24,-l,l,25,None,6)
    # the label of the box is the head of the bed
    hb=[(-w,.0),(w,.0),(w,.52),(w*.72,.66),(w*.36,.74),(0,.77),(-w*.36,.74),(-w*.72,.66),(-w,.52)]; T.put('wood_light',plate(hb,.05,.012),(0,.30,l+.03),(0,180,0),tint=dye('wood_light','c9a55c')); L=At(T,(0,.76,l-.022),180)
    L.put('cream',plate([(a*.42,b*.21) for a,b in disc(1,40)],.012,.004),tint=flat('cream','b6403c')); L.put('cream',plate([(a*.38,b*.175) for a,b in disc(1,40)],.012,.004),(0,0,.007),tint=flat('cream','f0e0b8')); plaque(L,'brass',star(1,5,.45),(0,-.005,.017),.105); [plaque(L,'brass',crescent(1),(s*.23,0,.017),.060,.010,0 if s<0 else 180) for s in(-1,1)]
    for x in(-w-.02,w+.02):
        for z,h in((l+.03,1.42),(-l-.02,.98)): q=stone((.085,h,.085),int(x*90+z*70)+300,5,.25,.18); q.axis=V(0,1,0); T.put('wood_light',q,(x,h/2,z),tint=1.12); T.put('red_cap',lathe([(0,-.075),(.052,-.07),(.074,-.02),(.076,.04),(.056,.095),(.022,.120),(0,.123)],30,26),(x,h+.0,z))
    q=block((2*w,.06,.05),1.4); T.put('wood_light',q,(0,.82,-l-.02),tint=1.05)
    T.put('ivory',stone((2*w-.05,.24,2*l-.05),31,10,.9,.16),(0,.44,.0),tint=.95); 
    # quilt: squares sewn together, over the mattress and down its side
    sq=.17; hues=('b6403c','d9b25c','4a7f86','8f6fb0','d8c39a','5d7a6c','c9703a')
    def lay(u,v):
        s=(u-.5)*1.62; z=-l+.02+v*1.50; e=.50; a=abs(s); over=max(0,a-e); r=.085; t=min(over/r,math.pi/2); x=min(a,e)+math.sin(t)*r; y=.575-(1-math.cos(t))*r-max(0,over-r*math.pi/2)
        puff=.020*abs(math.sin((s+.085)/sq*math.pi)*math.sin(z/sq*math.pi))**.45; hump=.050*math.exp(-((s-.05)/.20)**2)*(1-sm(.45,1.0,v))*(.6+.4*math.sin(v*5)); fold=.016*math.sin(z*13+2*math.sin(s*3))*min(1,over*4)
        n=V(math.sin(t)*np.sign(s),math.cos(t),0); p=V(x*np.sign(s),y+hump,z)+n*(puff+fold+.012); p[1]=max(p[1],.30+.02*math.sin(z*9)); return p
    q=sheet(120,110,lay,(0,1,0),True); g=np.array([[(i/120-.5)*1.62,-l+.02+j/110*1.50] for i in range(121) for j in range(111)]); g=np.concatenate([g,g]); ix=(np.floor((g[:,0]+.085)/sq)*3+np.floor(g[:,1]/sq)*2).astype(int)%7; cs=np.array([dye('cream',h) for h in hues])[ix]
    seam=np.minimum(np.abs((g[:,0]+.085)/sq-np.round((g[:,0]+.085)/sq)),np.abs(g[:,1]/sq-np.round(g[:,1]/sq))); dots=(np.sin(g[:,0]*150)*np.sin(g[:,1]*150)>.55)&(ix%3==0); T.put('cream',q,tint=cs*(1-.35*np.exp(-(seam/.05)**2))[:,None]*np.where(dots,1.35,1.)[:,None])
    T.put('ivory',stone((1.20,.055,.22),33,9,.95,.3),(0,.605,.50),tint=1.05)
    for s in(-1,1): T.put('ivory',stone((.46,.17,.34),35+s,10,.98,.5),(s*.245,.655,.79),(-16,s*6,s*3),tint=1.08)

def things():
    T=Hero('home_things',group='things'); T.reach=.22
    # a rug of old rags, wound and sewn
    c=V(-.45,0,-2.55); hs=('7a2437','d2b487','4a7f86','8c5a3a','d9b25c','6a4a86','d2b487','7a2437','5d7a6c','d2b487','7a2437')
    T.put('blanket',lathe([(0,.012),(1.0,.012),(1.0,0),(0,0)],0,56),c,k=(1.14,1,.86),tint=.6)
    for i,h in enumerate(hs):
        r=.06+i*.1; n=int(60+i*26); a=np.linspace(0,TAU,n+1)[:-1]; P=np.stack([np.sin(a)*r*1.10,.017+.004*np.sin(a*n/4),np.cos(a)*r*.83],1); g=rng.uniform(.8,1.2,n); q=tube(P,[.047]*n,True,8); q.v[:,1]=.017+(q.v[:,1]-.017)*.36; ang=np.arctan2(q.v[:,0]/1.10,q.v[:,2]/.83)
        T.put('blanket',q,c,tint=np.outer(1+.30*np.sin(ang*n/5+q.v[:,1]*90),dye('blanket',h)))
    # spools: beside the bed, and below the button that is the table
    def spool(at,r,h,hue,seed):
        A=At(T,at); A.put('wood_light',lathe([(0,0),(r,0),(r*1.03,h*.03),(r*1.0,h*.08),(r*.62,h*.15),(r*.60,h*.5),(r*.62,h*.85),(r*1.0,h*.92),(r*1.03,h*.97),(r,h),(0,h)],0,44)); N=int(h*.68/.018); prof=[(0,h*.155)]
        for i in range(N*5+1): t=i/(N*5); prof.append((r*(.80+.09*math.sin(t*math.pi)**.5)+.0075*math.sin(i/5*TAU),h*(.155+.69*t)))
        A.put('blanket',lathe(prof+[(0,h*.845)],0,40),tint=lambda p:np.outer(.85+.3*noise3(p*V(6,60,6),seed),dye('blanket',hue))); A.put('blanket',rope([(r*.86,h*.4,.05),(r*1.0,h*.22,.10),(r*1.05,.02,.16),(r*1.5,.008,.24),(r*1.3,.008,.42)],.007,30),tint=dye('blanket',hue))
    spool((-2.16,0,-2.92),.25,.56,'3f6f78',3); B=V(1.17,0,.42); spool(B,.26,.70,'a83a34',5)
    b=[(0,.0),(.40,.0),(.455,.018),(.470,.045),(.462,.075),(.430,.088),(.395,.080),(.365,.060),(0,.060)]; T.put('ivory',lathe(b,0,60),B+V(0,.70,0),tint=lambda p:np.outer(.86+.22*noise3(p*V(5,1,14),6),dye('ivory','d8a46a')))
    for x,z in((-1,-1),(1,-1),(-1,1),(1,1)): T.put('ink',lathe([(0,.002),(.042,.002),(.046,0),(0,0)],0,20),B+V(x*.085,.7595,z*.085))
    for s in(-1,1): T.put('rope',rope([B+V(-.085*s,.758,-.085),B+V(-.04*s,.788,-.04),B+V(.04*s,.788+.012*s,.04),B+V(.085*s,.758,.085)],.017,14),tint=1.1)
    # lamp: the cap of an acorn, and a bead that shines
    L=V(-.45,0,-2.42); T.put('iron',rope([L+V(0,2.64,.0),L+V(.004,2.35,0),L+V(0,2.17,0)],.010,12)); T.put('iron',lathe([(0,.0),(.06,0),(.05,.03),(0,.045)],0,20),L+V(0,2.60,0)); cap=[(.012,.20),(.07,.19),(.16,.145),(.225,.07),(.245,.0),(.232,-.012),(.215,.0),(.195,.06),(.135,.125),(.05,.165)]
    q=shell(cap,60,64,lambda p,g:p*np.stack([1+.022*np.sin(g*20+p[:,1]*60)*np.sin(p[:,1]*95),1+0*g,1+.022*np.sin(g*20+p[:,1]*60)*np.sin(p[:,1]*95)],1)); T.put('wood',q,L+V(0,1.98,0),tint=1.15); T.put('wood_dark',rope([L+V(0,2.17,0),L+V(.01,2.24,.01)],.022,6)); T.put(GLOW,ball(.085,(1,1.08,1),26,16),L+V(0,1.98,0))
    # shelf above the bed; its books come from the tower
    for y in(1.52,):
        q=block((.24,.045,1.34),1.4); q.axis=V(0,0,1); T.put('wood',q,(-2.375,y,-1.12)); 
        for z in(-.62,-1.62): T.put('wood_dark',plate([(0,0),(.20,0),(.17,-.04),(.07,-.09),(.03,-.20),(0,-.22)],.04,.010),(-2.49,y-.02,z+.02),tint=1.3)
    # a broom, worn at the wrong end
    T.put('wood',rope([(-2.10,.02,-3.52),(-2.30,1.05,-3.58),(-2.42,1.62,-3.62)],.021,16),tint=1.15); d=unit(V(-.12,.57,-.04)); q=lathe([(0,0),(.034,0),(.040,.05),(.075,.16),(.115,.36),(.085,.37),(0,.35)],30,40,lambda p,g:p*np.stack([1+.05*np.sin(g*17),1+.03*np.sin(g*7),.50+.03*np.sin(g*17)],1)); T.put('rope',q,(-2.415,1.60,-3.62),(0,0,8),tint=1.0); [T.put('red_cap',hoop(.044+.006*k,.010,24,1),(-2.415-.006*k,1.645+k*.035,-3.62),(0,0,8)) for k in(0,1)]
    # above the fire: the neighbor from next door, as they are known in here
    P=At(T,(2.005,1.78,-1.45),-90); fr=[(-.36,-.26),(.36,-.26),(.36,.26),(-.36,.26)]
    for a,b_ in zip(fr,fr[1:]+fr[:1]): L_=math.hypot(b_[0]-a[0],b_[1]-a[1])+.07; q=block((L_,.075,.055),1.5); P.put('brass',q,((a[0]+b_[0])/2,(a[1]+b_[1])/2,.028),(0,0,0 if a[1]==b_[1] else 90))
    P.put('cream',plate(fr,.02,.002),(0,0,.0),tint=lambda p:mix(np.outer(.8+.4*noise3(p*7,4),dye('cream','5f7d86')),np.outer(.85+.3*noise3(p*V(3,40,3),4),dye('cream','7a4c2e')),(p[:,1]<-.12)*1.)); P.put('cream',plate([(-.36,-.125),(.36,-.125),(.36,-.105),(-.36,-.105)],.004,.001),(0,0,.019),tint=flat('cream','4a2c1c'))
    for s in(-1,1):
        boot=join(.03,cap_(s*.12,.14,s*.115,-.10,.062,.056),ell((s*.155,-.135,.0),(.100,.050,.05))); P.put('leather',skin(lambda p:np.maximum(boot(p),-p[:,2]-.0),(-.32,-.21,-.02),(.32,.24,.075),.010),(0,0,.018),tint=1.1); P.put('leather',stone((.16,.055,.05),50+s,7,.8,.2),(s*.12,.125,.045),tint=1.5); P.put('leather',stone((.20,.020,.05),52+s,6,.6,.2),(s*.152,-.182,.035),tint=.5)
def cap_(x0,y0,x1,y1,a,b): return cap((x0,y0,0),(x1,y1,0),a,b)

def tiny():
    # the house of somebody even smaller, below the stairs. Origin on the floor before the door, in the plane of the boards
    T=Hero('home_tiny',group='tiny'); T.reach=.08; X0,X1=-.13,.13; wall='e6d3b0'; H=.50
    pl=lambda s:uneven('cream',wall,9,.18,s)
    for i,b in enumerate(((-.235,X0,0,.66),(X1,.415,0,.66),(X0-.01,X1+.01,H,.66))): slab(T,'cream',*b,-.05,.012,60+i,pl(i),8,.25,.2)
    for a,b,w in(((X0-.012,0),(X0-.012,H+.03),.030),((X1+.012,0),(X1+.012,H+.03),.030),((X0-.05,H+.015),(X1+.05,H+.012),.034),((-.225,.02),(-.225,.60),.032),((.400,.02),(.400,.60),.032),((-.24,.60),(.42,.60),.034),((X1+.02,.17),(.400,.17),.024)): bar(T,'wood_dark',(*a,.018),(*b,.018),w,.030,seed=int((a[0]+b[1])*200)+400,bow=.002,tint=1.2)
    x=-.24; k=0
    while x<.40:
        w=rng.uniform(.04,.065)
        if not(X0-.05<x+w/2<X1+.03): T.put('stone',stone((w*.95,rng.uniform(.038,.055),.030),k+80,5,.7,.7),(x+w/2,.022,.018),tint=rng.uniform(.85,1.2))
        x+=w; k+=1
    # a roof over it, two rows and a half of shingles on either side
    top=.90; ex=.375; mx=.088; yb=.60
    an=math.atan2(top-yb,ex); Ln=math.hypot(ex,top-yb)
    T.put('cream',plate([(-.31,0),(.31,0),(0,.245)],.03,.004),(mx,.60,-.022),tint=pl(7)); 
    for s in(-1,1):
        u=V(-s*math.cos(an),math.sin(an),0); o=V(s*math.sin(an),math.cos(an),0); R=np.stack([V(0,0,-s),u,o],1); T.put('wood_dark',block((.20,Ln,.012),1),V(mx+s*ex/2,(yb+top)/2,.045),R,tint=.7)
        for r in range(6):
            for j in range(4):
                z=-.035+j*.053+(r%2)*.024
                if z<.150: T.put('clay',stone((.050,Ln/6*1.5,.012),int(rng.integers(900)),5,.75,.6),V(mx+s*ex,yb,z)+u*((r+.5)/6*Ln)+o*(.011+.002*rng.random()),R@rot(5,0,rng.uniform(-4,4)),tint=dye('clay',('4f7f7c','436c70','5d8f88')[int(rng.integers(3))]))
        bar(T,'wood_dark',V(mx+s*(ex-.01),yb-.018,.140),V(mx+s*.004,top-.022,.140),.030,.018,seed=90+s,tint=1.35)
    T.put('clay',rope([(mx,top+.012,-.03),(mx,top+.012,.15)],.020),tint=dye('clay','3c5f63'))
    # a pipe for the smoke of the smallest stove there is, up the boards
    T.put('copper',rope([(.32,.78,.0),(.32,.80,.05),(.32,.86,.075),(.32,1.10,.075)],.019,20)); T.put('copper',lathe([(0,.055),(.040,.030),(.044,.022),(.022,.026),(.022,0)],0,22),(.32,1.10,.075)); T.put('copper',hoop(.021,.005,20),(.32,.98,.075))
    # a round window, a lamp, a number nobody has asked for, a box for letters
    T.put(GLOW,lathe([(0,.004),(.040,.004),(.040,0),(0,0)],0,28),(.265,.34,.013),(90,0,0)); T.put('wood_dark',hoop(.043,.009,32,1.1),(.265,.34,.018),(90,0,0),tint=1.4); T.put('wood_dark',rope([(.225,.34,.020),(.305,.34,.020)],.0035),tint=1.4); T.put('wood_dark',rope([(.265,.30,.020),(.265,.38,.020)],.0035),tint=1.4)
    T.put('iron',rope([(-.185,.47,.02),(-.185,.50,.055),(-.185,.485,.085),(-.185,.465,.087)],.0045,14)); T.put('iron',lathe([(0,.030),(.012,.026),(.027,.010),(.022,.006),(0,.006)],0,20),(-.185,.435,.087)); T.put('iron',lathe([(0,0),(.020,0),(.022,.005),(0,.008)],0,20),(-.185,.380,.087)); T.put(GLOW,ball(.017,(1,1.3,1),14,10),(-.185,.413,.087)); [T.put('iron',rope([(-.185+math.sin(i*TAU/4+.7)*.020,.385,.087+math.cos(i*TAU/4+.7)*.020),(-.185+math.sin(i*TAU/4+.7)*.022,.442,.087+math.cos(i*TAU/4+.7)*.022)],.0022)) for i in range(4)]
    T.put('wood',rope([(.47,.0,.20),(.47,.20,.20)],.010)); T.put('red_cap',stone((.060,.055,.095),91,7,.7,.15),(.47,.225,.20)); T.put('brass',rope([(.504,.225,.21),(.504,.265,.21)],.004)); T.put('brass',ball(.009),(.504,.268,.21)); T.put('paper',block((.034,.030,.05),.6),(.468,.235,.255),(8,0,6))
    # step, mat, a garden of moss with a fence of splinters
    T.put('stone',stone((.34,.030,.13),92,8,.7,.5),(0,.012,.075),tint=1.1); T.put('rope',stone((.20,.010,.075),93,8,.8,.3),(0,.030,.082),tint=lambda p:np.outer(.7+.5*(np.sin(p[:,0]*190)>0),V(1,.9,.75)))
    for x0,x1 in((-.42,-.20),(.20,.41)):
        T.put('sage',stone((x1-x0,.030,.16),int(x0*90)+200,9,.95,.9),((x0+x1)/2,.006,.11),tint=lambda p:np.outer(.7+.7*noise3(p*50),V(.85,1.05,.7)))
        for j in range(int((x1-x0)/.036)): h=rng.uniform(.085,.105); T.put('wood_light',plate([(-.011,0),(.011,0),(.011,h-.012),(0,h),(-.011,h-.012)],.008,.002),(x0+.018+j*.036,.0,.195),(rng.uniform(-4,4),0,rng.uniform(-4,4)),tint=1.25)
        for y in(.035,.070): T.put('wood_light',rope([(x0,y,.194),(x1,y,.194)],.005),tint=1.1)
        for j in range(5):
            x=rng.uniform(x0+.03,x1-.03); z=rng.uniform(.05,.16); h=rng.uniform(.06,.12); T.put('leaf',rope([(x,.01,z),(x+.004,h*.6,z),(x-.003,h,z+.004)],.0032,6)); f=V(x-.003,h,z+.006); c=('e58fb0','f0c24a','d8503e','c9a5ea','f3ead2')[j]
            for k in range(6): T.put('cream',ball(.011,(1,.45,1),10,6),f+V(math.sin(k*TAU/6)*.013,math.cos(k*TAU/6)*.013,.0),(90,0,0),tint=flat('cream',c))
            T.put('amber',ball(.0085,(1,1,.8),10,7),f+V(0,0,.005)); T.put('leaf',ball(.016,(1,.25,.5),10,6),(x+.013,h*.45,z),(0,0,35))
    # the room behind the door: stripes, a rug, a hearth of three pebbles, and in the back wall one more door
    Z0=-.62; strip=lambda p:np.outer(np.where((p[:,0]*18+p[:,2]*18)%1<.5,.92,1.12),dye('cream','8fa7b5')); A,B=-.33,.36
    slab(T,'cream',A-.02,B+.02,0,.62,Z0-.03,Z0,95,strip,24,.1,.05); slab(T,'cream',A-.03,A,0,.62,Z0,-.045,96,strip,24,.1,.05); slab(T,'cream',B,B+.03,0,.62,Z0,-.045,97,strip,24,.1,.05); slab(T,'wood',A,B,.60,.63,Z0,-.04,98,.7,6); slab(T,'floor_wood',A,B,-.004,.010,Z0,.0,99,1.1,6,axis=(0,0,1))
    for i in range(3): bar(T,'wood_dark',(A,.585,-.14-i*.17),(B,.585,-.14-i*.17),.030,.030,seed=110+i)
    for i,h in enumerate(('a83a34','e0c07a','4a7f86')): r=.125-i*.040; T.put('blanket',lathe([(0,.014+i*.001),(r-.006,.014+i*.001),(r,.011),(r,.009),(0,.009)],0,36),(.0,.0,-.27),tint=dye('blanket',h))
    dx=.085; T.put('wood_light',plate([(-.022,0),(.022,0)]+[(math.cos(t)*.022,.062+math.sin(t)*.022) for t in np.linspace(0,math.pi,14)],.006,.0015),(dx,.012,Z0),tint=dye('wood_light','b6403c')); T.put('wood_dark',rope([(dx-.026,.010,Z0+.004),(dx-.026,.066,Z0+.004),(dx-.017,.083,Z0+.004),(dx,.090,Z0+.004),(dx+.017,.083,Z0+.004),(dx+.026,.066,Z0+.004),(dx+.026,.010,Z0+.004)],.0042,30),tint=1.4); T.put('brass',ball(.0035),(dx+.013,.045,Z0+.008)); T.put(GLOW,lathe([(0,.002),(.007,.002),(.007,0),(0,0)],0,16),(dx,.070,Z0+.006),(90,0,0)); T.put('rope',block((.046,.004,.024),1.2),(dx,.013,Z0+.022),tint=1.3)
    T.put(GLOW,ball(.020,(1,1.1,1),16,10),(.0,.50,-.31)); T.put('iron',rope([(0,.585,-.31),(0,.515,-.31)],.003)); T.put('copper',lathe([(0,.028),(.012,.026),(.036,.004),(.038,0),(.030,.002),(0,.018)],0,24),(0,.505,-.31))
    # a picture in there: a dot, in a frame that is much too large for it
    T.put('brass',hoop(.044,.008,28,1),(-.15,.36,Z0+.006),(90,0,0)); T.put('paper',lathe([(0,.003),(.042,.003),(.042,0),(0,0)],0,26),(-.15,.36,Z0+.002),(90,0,0)); T.put('ink',ball(.004),(-.15,.355,Z0+.006))
    D_=Hero('home_tiny_door',group='tinydoor'); D_.reach=.06; h=.485; w=X1-X0-.008
    for i in range(4): a=(i+.5)*w/4; q=stone((w/4-.002,h-.004*(i%2),.018),120+i,6,.45,.25); q.axis=V(0,1,0); D_.put('wood_light',q,(a,h/2,0),tint=dye('wood_light','3f6f78')*rng.uniform(.88,1.1))
    for y in(.10,.38): D_.put('iron',rope([(.0,y,.011),(.12,y,.011),(.185,y,.011),(.200,y+.012,.011),(.190,y+.024,.011)],lambda t:.0065-.003*t,20)); [D_.put('iron',ball(.0055,(1,1,.7),10,6),(x,y,.016),tint=1.6) for x in(.03,.09,.15)]
    D_.put('brass',ball(.013),(w-.030,.225,.026)); D_.put('brass',lathe([(0,0),(.016,0),(.014,.005),(.006,.008),(.005,.016)],0,20),(w-.030,.225,.008),(90,0,0)); D_.put('brass',ball(.011),(w-.030,.225,-.020)); plaque(D_,'brass',star(1,5,.45),(w/2,.31,.009),.034,.006)

ALL=dict(shell=shell_,stairs=stairs,bed=bed,things=things,tiny=tiny)
for n,f in ALL.items():
    if not os.environ.get('WHO') or n in os.environ['WHO'].split(','): f()
finish('home')
