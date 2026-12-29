# The tower from outside: masonry, windows, eaves, roof, what carries the balcony, and the shaft down to the hill.
# Laid over the plain walls and cone of room/tower_room.tscn (Shell, Roof), which stay underneath and are what one bumps into.
# Places along the wall: x in meters clockwise from north, y up, z out of the wall. bow() bends them around the tower.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
exec(open(os.path.join(D,'dye.py'),encoding='utf8').read())
rng=np.random.default_rng(61); R=6.10; WIN=math.pi/4*R
def polar(a,r,y=0): a=math.radians(a); return V(math.sin(a)*r,y,-math.cos(a)*r)
def moved(p,pos=(0,0,0),r=None):
    M=np.eye(3) if r is None else rot(*r); return Piece(p.v@M.T+V(*pos),p.n@M.T,p.f,p.wear,M@np.asarray(p.axis,float) if np.ndim(p.axis)==1 else p.axis,p.kind)
def bow(p,r=R,x0=0.):
    # clockwise seen from above and outward make a mirrored frame: the triangles turn around
    q=p.v; g=(q[:,0]+x0)/R; rr=(r(q[:,1]) if callable(r) else r)+q[:,2]; c,s=np.cos(g),np.sin(g); turn=lambda d:np.stack([d[:,0]*c+d[:,2]*s,d[:,1],d[:,0]*s-d[:,2]*c],1)
    ax=turn(np.tile(np.asarray(p.axis,float),(len(q),1)))[0]; return Piece(np.stack([s*rr,q[:,1],-c*rr],1),turn(p.n),p.f[:,::-1],p.wear,ax,p.kind)
def tone(k=.12,c=(1,.98,.95)): return np.array(c)*(1+rng.uniform(-k,k))
def holes(y0,y1):
    # what a course of stones leaves open, as (from, to) along the wall
    o=[]; w=1.20+.33; top=2.2+w
    if y0<top: h=w if y0<2.2 else math.sqrt(max(0,w*w-(y0-2.2)**2)); o.append((-h,h))
    if y1>.96 and y0<3.10: o+=[(s*WIN-1.04,s*WIN+1.04) for s in(-1,1)]
    return sorted(o)
def course(put,y0,y1,L,free,seed,wide=(.46,.92),n=4,deep=.17,z=.0):
    # one row of stones, cut to fit between the openings
    x=-L; edges=[]
    for a,b in sorted(free)+[(L,L)]:
        if a-x>.12: edges.append((x,a))
        x=max(x,b)
    for a,b in edges:
        m=max(1,round((b-a)/rng.uniform(.60,.72))); w=rng.uniform(*wide,m); w*=(b-a)/w.sum(); u=a
        for i in range(m): put(moved(stone((w[i]-.014,y1-y0-.013,deep),int(seed+i*7),n,.42,.75,back=False),(u+w[i]/2,(y0+y1)/2,z+rng.uniform(-.010,.018)))); u+=w[i]
MATS=['stone','stone','stone_light','stone_dark','stone','stone_light']
QUARTER=['n','e','s','w']
def wall():
    H=[Hero('tower_wall_'+q,group='wall_'+q) for q in QUARTER]; ys=[-.52]
    while ys[-1]<3.55: ys.append(ys[-1]+rng.uniform(.28,.41))
    ys[-1]=3.70; L=math.pi*R
    def put(p):
        x=p.v[:,0].mean()/R; k=int(round(x/(math.pi/2)))%4; y=p.v[:,1].mean(); warm=1+.10*math.sin(x*3+1)*math.sin(y*1.3); H[k].put(MATS[int(rng.integers(6))],bow(p),tint=np.outer(np.ones(len(p.v)),tone(.13))*warm*(1-.16*sm(.5,-.6,p.v[:,1]))[:,None])
    for i,(a,b) in enumerate(zip(ys[:-1],ys[1:])): course(put,a,b,L,holes(a,b),i*131)
    # above the balcony the wall goes on up to its roof
    w=1.20+.33
    for a,b in((3.70,3.98),): course(put,a,b,3.35,[],991)
    for q,h in zip(QUARTER,H): place('room/tower_outside','Far/Wall'+q.upper(),h.name)
def frames():
    T=Hero('tower_frames',group='frames'); bput=lambda m,p,x0=0.,t=None:T.put(m,bow(p,R,x0),tint=tone() if t is None else t)
    # around the arch: long and short stones by turns, then a ring of wedges with a star on the middle one
    ys=np.linspace(0.0,2.2,7)
    for s in(-1,1):
        for i,(a,b) in enumerate(zip(ys[:-1],ys[1:])): w=.33 if i%2==0 else .25; bput(['stone_light','stone'][i%2],moved(stone((w,b-a-.012,.27),i*3+s+9,6,.40,.6),(s*(1.205+w/2),(a+b)/2,.005)))
    n=11
    for i in range(n):
        a=(i+.5)/n*math.pi; key=i==n//2; h=.33+.07*key; p=stone((math.pi*(1.2+h/2)/n-.012,h,.27+.05*key),i+40,6,.40,.6); u=1+(p.v[:,1]/h)*(.26); p.v[:,0]*=u; bput('stone_light' if i%2==0 else 'stone',moved(p,(math.cos(a)*(1.205+h/2),2.2+math.sin(a)*(1.205+h/2),.005+.02*key),(0,0,math.degrees(a)-90)))
    for s in(-1,1):
        x0=s*WIN
        for t in(-1,1):
            q=np.linspace(1.10,2.80,6)
            for i,(a,b) in enumerate(zip(q[:-1],q[1:])): w=.28 if i%2==0 else .20; bput(['stone_light','stone'][i%2],moved(stone((w,b-a-.012,.25),i*5+t+60,6,.40,.6),(t*(.755+w/2),(a+b)/2,.0)),x0)
        for i in range(5): w=.415; p=stone((w-.012,.30+.05*(i==2),.27),i+80,6,.40,.6); p.v[:,0]+=p.v[:,1]*(i-2)*.16; bput('stone_light' if i%2==0 else 'stone',moved(p,((i-2)*w,2.965+.02*(i==2),.005)),x0)
        bput('stone_light',moved(stone((2.02,.125,.42),90+s,9,.5,.4),(0,1.025,.05)),x0)
        # a box of flowers on two irons
        bput('wood',moved(stone((1.42,.19,.24),93+s,8,.35,.4),(0,.80,.235)),x0,tone(.05,(1.0,.92,.86))); bput('wood_dark',moved(stone((1.48,.045,.28),95+s,8,.6,.4),(0,.895,.235)),x0)
        for x in(-.45,.45): bput('iron',rope([(x,.98,.12),(x,.93,.37),(x,.70,.37),(x,.66,.25),(x,.60,.10)],.012,18),x0,1.0)
        for i in range(40):
            x=rng.uniform(-.66,.66); z=.235+rng.uniform(-.09,.12); y=.93+rng.uniform(0,.07); bput(['leaf','sage','plant_leaf'][i%3],moved(ball(rng.uniform(.040,.065),(1,.55,1),8,6),(x,y,z),(rng.uniform(-30,30),0,rng.uniform(-30,30))),x0,tone(.2,(1,1,1)))
        for i in range(30):
            x=rng.uniform(-.66,.66); z=.24+rng.uniform(-.08,.15); y=.99+rng.uniform(0,.08); c=['lavender','red_cap','amber','cream'][int(x*3+9)%4]
            for k in range(5): a=k*TAU/5; bput(c,moved(ball(.015,(1.1,.5,1),6,4),(x+math.cos(a)*.017,y,z+math.sin(a)*.017)),x0,tone(.12,(1,1,1)))
            bput('leaf_gold',moved(ball(.010,(1,.8,1),6,4),(x,y+.005,z)),x0,1.0)
        for i in range(7): x=-.6+.2*i; bput('leaf',rope([(x,.93,.36),(x+.03,.85,.41),(x+rng.uniform(-.05,.05),.70+rng.uniform(-.1,.06),.39)],lambda t:.012-.007*t,10),x0,tone(.2,(1,1,1)))
        # shutters laid back against the wall, each with a moon cut into it
        for t in(-1,1):
            c=lin('54385e'); m='plum'; tn=c/np.maximum(alb(m),.01)
            near=t==-s; o=.0 if not near else -.0825       # the one beside the balcony's post is narrower
            for k in range(2 if near else 3): w=.165; bput(m,moved(stone((w-.006,1.66,.040),k+t*7+110,7,.45,.35),(t*(1.10+(k+.5)*w),1.955,.155+.012*k),(0,t*4,0)),x0,tn*rng.uniform(.88,1.14))
            for y in(1.32,2.58): bput(m,moved(stone((.30 if near else .47,.085,.035),int(y*9)+t+20,7,.5,.35),(t*(1.345+o),y,.195),(0,t*4,0)),x0,tn*.8); bput('iron',moved(stone((.22 if near else .30,.030,.014),7,5,.5,.2),(t*(1.24+o*.5),y+.0,.218),(0,t*4,0)),x0,1.0)
            bput('brass',moved(plate(crescent(.085),.012,.003),(t*(1.345+o),2.02,.196),(0,t*4,20*t)),x0,1.0)
    place('room/tower_outside','Frames','tower_frames')
def leaf_shape():
    # five points, slightly folded along the middle
    xy=[(0,-.42),(.10,-.40),(.40,-.46),(.44,-.12),(.62,.12),(.30,.18),(.18,.42),(0,.66),(-.18,.42),(-.30,.18),(-.62,.12),(-.44,-.12),(-.40,-.46),(-.10,-.40)]; v=[(0,0,.10)]+[(x,y,.16*abs(x)*-1+.02) for x,y in xy]; n=len(xy); f=np.array([[0,1+i,1+(i+1)%n] for i in range(n)]); v=np.array(v,float); nn=normals(v,f)
    if nn[:,2].sum()<0: nn=-nn
    nn=unit(nn*V(1,1,1)+V(0,0,.6)); c=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])[:,2]; f=np.where(c[:,None]>0,f[:,::-1],f); return Piece(v,nn,f,None,(0,1,0),'sheet')
LEAF=leaf_shape()
def ivy(T,x0,y0,h,wide,seed,r=R):
    g=np.random.default_rng(seed)
    for s in range(5):
        x,y=x0+g.uniform(-.25,.25),y0; P=[(x,y,.10)]; top=y0+h*g.uniform(.55,1.0); lean=(s-2)*wide*.5
        while y<top: y+=.16; f=(y-y0)/h; x=x0+(P[0][0]-x0)+lean*f**1.2+.13*math.sin(y*2.1+s*2+seed); P.append((x,y,.105+.02*math.sin(y*5+s)))
        if len(P)<3: continue
        T.put('wood_dark',bow(rope(P,lambda t:.022-.014*t,len(P)*2),r),tint=.9)
        for i,(a,b,c) in enumerate(P[1:]):
            for k in range(5):
                d=g.uniform(.05,.26)*(1-.5*i/len(P)); w=g.uniform(0,TAU); q=moved(LEAF,(0,0,0)); q.v=q.v*g.uniform(.085,.135); q=moved(q,(a+math.cos(w)*d,b+math.sin(w)*d*.8,c+g.uniform(.02,.075)),(g.uniform(-35,5),g.uniform(-30,30),g.uniform(130,230)))
                T.put(['leaf','sage','plant_leaf','leaf'][int(g.integers(4))],bow(q,r),tint=np.outer(np.ones(len(q.v)),(1,1,1))*g.uniform(.55,1.05))
def vines():
    T=Hero('tower_ivy',group='ivy'); ivy(T,-6.95,-.55,4.0,.55,3); ivy(T,-2.35,-.02,3.1,.30,4); ivy(T,6.75,-.55,3.7,.50,5); ivy(T,2.05,-.02,1.5,.22,6); ivy(T,14.5,-.55,3.9,.7,7); ivy(T,-13.0,-.55,3.2,.7,8)
    place('room/tower_outside','Far/Ivy','tower_ivy')
def eaves():
    T=Hero('tower_eaves',group='eaves'); n=24
    for i in range(n):
        a=(i+.5)*360/n; aa=(a+180)%360-180
        if abs(aa)<33: continue
        T.put('wood_dark',bow(moved(stone((TAU*R/n-.012,.20,.24),i,6,.45,.35),(0,3.80,.03)),R,math.radians(aa)*R),tint=tone(.10,(1.1,1.05,1)))
    for i in range(48):
        a=(i+.5)*360/48; aa=(a+180)%360-180; low=abs(aa)<33
        T.put('wood',bow(moved(stone((.085,.105,1.0),i,5,.5,.35),(0,3.885,.44)),R,math.radians(aa)*R),tint=tone(.12,(.95,.88,.82)))
        if i%2 and not low: T.put('wood_dark',bow(rope([(0,3.26,.13),(0,3.44,.20),(0,3.66,.40),(0,3.84,.74)],lambda t:.050-.008*t,12),R,math.radians(aa)*R),tint=tone(.1,(1.15,1.05,1))); T.put('stone',bow(moved(stone((.17,.15,.24),i+5,5,.5,.5),(0,3.20,.07)),R,math.radians(aa)*R),tint=tone())
    s=shell([(6.0,3.955),(6.6,3.93),(7.10,3.905),(7.13,3.99),(6.6,4.02),(6.0,3.985),(6.0,3.955)],0,96); T.put('wood_dark',s,tint=lambda p:.8+.18*np.sin(np.arctan2(p[:,0],p[:,2])*96))
    place('room/tower_outside','Far/Eaves','tower_eaves')
ROOF=[(7.20,3.90),(6.86,4.10),(6.32,4.62),(5.20,5.82),(3.62,7.56),(1.92,9.43),(.97,10.52),(.45,11.30),(.24,11.95),(.12,12.55)]
def bent(q): f=sm(10.4,12.7,q[:,1]); return q+np.stack([.52*f*f,0*f-.10*f*f,.16*f],1)
DORMERS=(-60,60,180)     # also in make_ceiling.py, and as cuts in room/tower_room.tscn
def clear(v):
    # no shingles where the dormers have their rooms
    v=v.copy()
    for a in DORMERS:
        q=v@rot(0,180-a,0); x,y,z=q.mean(0)
        if z<2.5 or abs(x)>.9 or not 5.0<y<6.8: continue
        if abs(x)<.36 and y>5.20: return None
        m=(np.abs(q[:,0])<.49)&(q[:,1]>5.24)&(q[:,1]<6.62)&(q[:,2]<5.74); q[m,0]=.49 if x>0 else -.49; v=q@rot(0,180-a,0).T
    return v
def roof():
    T=Hero('tower_roof',group='roof',seen=True); P=spline(ROOF,240); S=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))]); at=lambda s:V(np.interp(s,S,P[:,0]),np.interp(s,S,P[:,1]),0)
    p=shell([(max(r-.05,.02),y-.02) for r,y in P[::8]],0,72); p.v=bent(p.v)
    for a in DORMERS: q=p.v[p.f].mean(1)@rot(0,180-a,0); p.f=p.f[~((np.abs(q[:,0])<.55)&(q[:,1]>5.0)&(q[:,1]<6.75)&(q[:,2]>2.5))]
    T.put('plum_dark',p,tint=.7)
    s=.0; k=0; step=.385
    while s<S[-1]-.95:
        a,b=at(max(s-.06,0)),at(s+.50); d=unit((a-b)[None])[0]; m=(a+b)/2; r=m[0]; n=max(7,round(TAU*r/.47)); tall=np.linalg.norm(a-b)
        for i in range(n):
            g=(i+(k%2)*.5+rng.uniform(-.06,.06))/n*TAU; w=TAU*max(r,a[0])/n*.985; q=stone((w,.060,tall),i*3+k*17,3 if k<9 else 2,.60,.8); 
            # narrower toward the top, rounded at the bottom, lying on the one below
            u=q.v[:,2]/tall+.5; q.v[:,0]*=(b[0]/a[0] if a[0]>0 else 1)+(1-(b[0]/a[0]))*u; q.v[:,2]-=.10*np.maximum(u-.7,0)/.3*(q.v[:,0]/(w/2))**2*tall*.5; q.v[:,1]+=.050*u+rng.uniform(-.006,.010)
            out=V(math.sin(g),0,-math.cos(g)); X=V(math.cos(g),0,math.sin(g)); Z=out*d[0]+V(0,d[1],0); Y=np.cross(Z,X); Y=Y if Y[1]>0 else -Y; M=np.stack([X,Y,Z],1); f=q.f if np.linalg.det(M)>0 else q.f[:,::-1]
            v=q.v@M.T+out*m[0]+V(0,m[1],0); v=clear(bent(v)); h=rng.uniform(); mat='plum' if h<.80 else 'plum_dark' if h<.93 else 'slate'
            c=np.array([.80,.80,.72])*rng.uniform(.70,1.12)*(1.7 if mat!='plum' else 1); 
            if v is None: rng.uniform(); continue
            moss=sm(.62,.82,noise3(v*.55,9))*sm(9,4.5,v[:,1]); t=mix(np.tile(c*alb(mat),(len(v),1)),lin('4d5c38'),moss*.75)*(.86+.22*u)[:,None]
            T.put(mat,Piece(v,q.n@M.T,f,q.wear,X,'stone'),tint=t/np.maximum(alb(mat),.01))
        s+=step; k+=1
    # the tip leans, and carries a moon
    c=lathe([(max(P[i][0]+.045,.03),P[i][1]) for i in range(int(len(P)*.905),len(P),3)],0,30); c.v=bent(c.v); T.put('plum',c,tint=(.80,.80,.72)); tip=bent(V(0,12.55,0)[None])[0]
    T.put('brass',lathe([(.15,-.06),(.17,0),(.12,.05),(.07,.08),(.10,.14),(.15,.21),(.10,.29),(.045,.34),(.03,.42),(.022,.95),(0,.96)],44,28),tip,(3,0,-9)); T.put('brass',moved(plate(crescent(.30),.05,.014),(0,0,-.025),(0,0,90)),tip+V(.20,1.30,.0),(0,24,-9)); T.put('brass',moved(plate(star(.09,5),.035,.008),(0,0,-.017)),tip+V(.21,1.36,.0),(0,24,-9))
    # three attic windows, each with a hat of its own
    for j,a in enumerate(DORMERS):
        Q=lambda m,p,pos=(0,0,0),r=(0,0,0),tint=None,a=a:T.put(m,moved(p,pos,r),polar(a,0),rot(0,180-a,0),tint=tint)     # z out of the roof
        # front and cheeks around the room behind it, which is `dormer` in make_ceiling.py (the same measures there)
        z,y=5.62,5.10; plaster=lambda p:np.outer(.90+.18*noise3(p*3,j),(1,.93,.84))
        def front(p): x,h,o=p.T; d=np.maximum.reduce([np.abs(x)-.51,y-.03-h,h-6.26,np.abs(o-(z-.035))-.035]); return np.maximum(d,-np.where(h<5.74,np.maximum(np.abs(x)-.31,5.30-h),np.hypot(x,h-5.74)-.31))
        Q('cream',skin(front,(-.54,5.03,z-.10),(.54,6.30,z+.03),.02),tint=plaster)
        for x in(-1,1):
            box=block((.034,1.16,1.6),.8); deep=z-.80+box.v[:,2]; box.v[:,2]+=np.maximum(5.95-(box.v[:,1]+.55+y-4.05)*.913-deep,0)     # it ends inside the roof, or it would hang into the room
            Q('cream',box,(x*.493,y+.55,z-.80),tint=plaster)
        for x in(-.52,.52): Q('wood_dark',stone((.13,1.22,.15),j*3+int(x*10),6,.45,.4),(x,y+.52,z),tint=tone())
        Q('wood_dark',stone((1.24,.12,.26),j+3,6,.5,.4),(0,y+.08,z+.05)); Q('wood_dark',stone((1.14,.12,.16),j+4,6,.5,.4),(0,y+1.06,z+.01))
        Q('wood',rope([(-.34,y+.17,z+.05),(-.34,y+.62,z+.05)]+[(-.34*math.cos(g),y+.64+.34*math.sin(g),z+.05) for g in np.linspace(.1,math.pi-.1,14)]+[(.34,y+.62,z+.05),(.34,y+.17,z+.05)],.035),tint=.9)
        Q('wood_dark',rope([(0,y+.18,z+.045),(0,y+.96,z+.045)],.018,4)); Q('wood_dark',rope([(-.32,y+.55,z+.045),(.32,y+.55,z+.045)],.018,4))
        Q('cream',plate([(-.55,0),(.55,0),(0,.66)],.10,.01),(0,y+1.10,z-.10),tint=(1,.93,.84))
        for sx in(-1,1):
            for r in range(4):
                for c in range(5): Q('plum',stone((.43,.055,.40),r*9+c+j,3,.6,.7),(sx*(.70-.21*r),y+1.02+.235*r+.055,z+.14-.19-.36*c),(0,0,-sx*48),tint=np.array([.82,.82,.74])*rng.uniform(.74,1.1))
        Q('plum',rope([(0,y+1.84,z+.20),(0,y+1.80,z-.6),(0,y+1.84,z-1.8)],.085,14),tint=(.72,.70,.64)); Q('brass',ball(.075,(1,1.1,1),14,10),(0,y+1.95,z+.18))
    # the chimney of the hearth
    c=polar(90,5.0); 
    for i in range(11): 
        w=1.10-.012*i
        for s in(-1,1): T.put(MATS[int(rng.integers(6))],stone(((w/2-.006) if i%2 else w,.275,w if i%2 else (w/2-.006)),i*5+s,5,.42,.7),c+V(s*w/4 if i%2 else 0,5.55+.285*i,0 if i%2 else s*w/4),(0,rng.uniform(-1.5,1.5),0),tint=tone())
    T.put('stone_light',stone((1.36,.16,1.36),4,8,.5,.5),c+V(0,8.62,0)); T.put('stone',stone((1.18,.13,1.18),6,8,.5,.5),c+V(0,8.75,0))
    for z,h in((-.25,.60),(.26,.46)): T.put('clay',lathe([(.20,0),(.235,.03),(.19,h*.5),(.20,h*.86),(.235,h*.92),(.225,h),(.17,h),(.15,h*.4),(0,h*.35)],30,26),c+V(0,8.80,z),tint=tone())
    place('room/tower_outside','Far/Roof','tower_roof')
def shaft_r(y): return np.interp(y,[-69,-62,-50,-34,-18,-8,-2.2,-1.3],[10.6,9.5,8.3,7.35,6.65,6.25,6.0,5.92])
def base():
    T=Hero('tower_base',group='base'); Y=np.concatenate([np.linspace(-69,-14,24),np.linspace(-12,-1.2,14)]); T.put('stone',lathe([(shaft_r(y)-.03,y) for y in Y],0,64),tint=lambda p:np.outer(.80+.22*noise3(p*.35,2)+.12*noise3(p*1.4,5),(1,.97,.95)))
    # the room stands out over the shaft, on a ring of stone brackets
    n=44
    for i in range(n):
        x=(i-n/2+.5)*TAU*R/n; T.put(['stone_light','stone'][i%2],bow(moved(stone((TAU*R/n-.012,.26,.52),i,5,.45,.6),(0,-.64,.0)),R,x),tint=tone())
        if i%2: 
            for k,(d,y) in enumerate(((.42,-.90),(.27,-1.14),(.14,-1.36))): T.put('stone',bow(moved(stone((.42-.04*k,.225,.30+d),i*3+k,4,.5,.6),(0,y,-.23+d/2)),R,x),tint=tone())
    # courses near the top, fewer and fewer stones further down
    y=-1.52; i=0
    while y>-60:
        h=rng.uniform(.36,.50)*(1 if y>-10 else 1.5); n=int(TAU*shaft_r(y)/(.85 if y>-10 else 1.3)); share=1 if y>-5.5 else .55 if y>-10 else .22
        for j in range(n):
            if rng.uniform()>share: continue
            w=TAU*R/n; q=moved(stone((w*shaft_r(y)/R-.014,h-.014,.20),i,3,.42,.8,back=False),(0,y-h/2,-.01)); q.v[:,0]*=R/shaft_r(y); T.put(MATS[int(rng.integers(6))],bow(q,shaft_r,(j+.5*(i%2))*w),tint=tone(.13)); i+=1
        y-=h; i+=1
    for y in(-13.5,-31,-47):
        n=40
        for j in range(n): q=moved(stone((TAU*R/n-.004,.55,.62),j+int(-y),4,.5,.6),(0,y,.0)); T.put('stone_light',bow(q,lambda yy:shaft_r(y),(j+.5)*TAU*R/n),tint=tone())
    # windows up the stairs that nobody has ever found the door to
    for j in range(8):
        y=-5.0-5.4*j; x=(-.6+j*.62)*R*1.0; r=lambda yy,y=y:shaft_r(y)
        q=lambda m,p,pos=(0,0,0),t=None:T.put(m,bow(moved(p,pos),r,x),tint=t); q('window_light',plate([(-.24,-.5),(.24,-.5)]+[(.24*math.cos(g),.3+.24*math.sin(g)) for g in np.linspace(0,math.pi,14)],.05,.01),(0,y,.12))
        for s in(-1,1):
            for k in range(3): q('stone_light',stone((.24,.32,.28),j+k,4,.5,.6),(s*.37,y-.36+.33*k,.08),tone())
        for k in range(5): g=(k+.5)/5*math.pi; q('stone_light',stone((.25,.25,.28),j+k+5,4,.6,.6),(math.cos(g)*.38,y+.42+.36*math.sin(g),.08),tone())
        q('stone_light',stone((.98,.15,.40),j,5,.5,.5),(0,y-.60,.12),tone())
    place('room/environment','Landscape/TowerBase','tower_base',at=(0,70,0))
C=V(0,0,-5.9); TC=V(-4.730,0,-7.123)
def under():
    # what carries the balcony: rings of stone that get smaller toward the tower, and a carved drop at the end
    U=Hero('balcony_under',group='under'); s=0
    for r,y,h,n in((3.42,-.175,.27,40),(3.10,-.47,.32,34),(2.72,-.80,.34,28),(2.24,-1.15,.36,22),(1.70,-1.52,.38,16),(1.12,-1.90,.38,10),(.62,-2.24,.32,6)):
        for i in range(n):
            a=(i+(.5 if s%2 else 0))*360/n; q=C+polar(a,r-.18)
            if math.hypot(q[0],q[2])<5.98 or math.hypot(*(q-TC)[[0,2]])<2.05: continue
            p=moved(stone((TAU*(r-.18)/n-.010,h,.36),i*3+s,5,.42,.55)); g=p.v[:,0]/(r-.18)+math.radians(a); rr=r-.18+p.v[:,2]; c,ss=np.cos(g),np.sin(g); t=lambda d:np.stack([d[:,0]*c+d[:,2]*ss,d[:,1],d[:,0]*ss-d[:,2]*c],1)
            U.put(['stone','stone_light','stone','stone_dark'][int(rng.integers(4))],Piece(np.stack([C[0]+ss*rr,y+p.v[:,1],C[2]-c*rr],1),t(p.n),p.f[:,::-1],p.wear,t(np.tile(V(1,0,0),(len(p.v),1)))[0],p.kind),tint=tone(.13))
        s+=1
    U.put('stone_dark',lathe([(0,-2.34),(.40,-2.30),(1.0,-1.98),(1.55,-1.60),(2.08,-1.24),(2.55,-.88),(2.95,-.54),(3.2,-.26),(3.2,-.12),(0,-.12)],0,40),C); U.put('stone_light',lathe([(.42,.0),(.46,-.06),(.36,-.16),(.30,-.22),(.36,-.32),(.26,-.48),(.09,-.60),(0,-.62)][::-1],36,30),C+V(0,-2.36,-.30))
    place('room/balcony','BalconyUnder','balcony_under')
# ---------------- somebody in the village, on a tower of their own, with a telescope (stars/watcher.gd)
def watcher():
    T=Hero('watcher_tower',group='watcher'); rt=lambda y:np.interp(y,[-1,0,.8,8.4],[2.75,2.62,2.42,2.00]); q=T.put
    T.put('stone_dark',lathe([(rt(y)-.10,y) for y in np.linspace(-1,8.6,10)],0,32),tint=.8); y=-.5; i=0
    while y<8.3:
        h=rng.uniform(.36,.50); n=round(TAU*rt(y)/.86)
        for j in range(n):
            a=(j+.5*(i%2)+rng.uniform(-.05,.05))/n*TAU; w=TAU/n; p=stone((w*rt(y)-.02,h-.02,.26),i*31+j,3,.45,.9,back=False); r=rt(y+h/2)-.04; g=p.v[:,0]/rt(y)+a; rr=r+p.v[:,2]; c,s=np.cos(g),np.sin(g); t=lambda d:np.stack([d[:,0]*c+d[:,2]*s,d[:,1],d[:,0]*s-d[:,2]*c],1)
            T.put(MATS[int(rng.integers(6))],Piece(np.stack([s*rr,y+h/2+p.v[:,1],-c*rr],1),t(p.n),p.f[:,::-1],p.wear,(0,1,0),p.kind),tint=tone(.16,(1.04,.98,.92)))
        y+=h; i+=1
    # a round door with a lamp over it, two windows
    d=[(-.52,0),(.52,0)]+[(.52*math.cos(g),1.35+.52*math.sin(g)) for g in np.linspace(0,math.pi,16)]; z=2.52
    q('wood',plate(d,.12,.02),(0,.10,z-.02),tint=dye('wood','7a4a3a')); q('iron',rope([(-.42,.62,z+.12),(.25,.62,z+.12)],.035,4)); q('iron',rope([(-.42,1.35,z+.12),(.25,1.35,z+.12)],.035,4)); q('brass',ball(.07,seg=10,rings=7),(.34,.98,z+.15))
    for k in range(9): g=(k+.5)/9*math.pi; q('stone_light',stone((.27,.30,.34),k,4,.5,.6),(math.cos(g)*.70,1.45+math.sin(g)*.70,z-.02),(0,0,math.degrees(g)-90),tint=tone())
    for s in(-1,1):
        for k in range(3): q('stone_light',stone((.32,.44,.34),k+s+9,4,.5,.6),(s*.70,.28+.45*k,z-.02),tint=tone())
    q('stone_light',stone((1.7,.26,.95),12,5,.5,.5),(0,.02,z+.35))
    for a,y in((0,5.6),(-64,3.7)):
        M=rot(0,a,0); Q=lambda m,p,pos=(0,0,0),r=(0,0,0),tint=None:T.put(m,p,M@V(*pos),M@rot(*r),tint=tint); z=rt(y)+.10; Q('window_light',plate([(-.30,-.45),(.30,-.45)]+[(.30*math.cos(g),.30+.30*math.sin(g)) for g in np.linspace(0,math.pi,14)],.06,.01),(0,y,z-.02))
        for s in(-1,1): Q('wood_dark',stone((.13,.86,.18),3,5,.5,.4),(s*.35,y-.10,z+.02)); Q('plum',stone((.36,.90,.07),s+6,5,.5,.4),(s*.63,y-.08,z-.02),(0,s*22,0),dye('plum','7a4a66'))
        Q('wood_dark',stone((.95,.13,.30),5,5,.5,.4),(0,y-.52,z+.06)); Q('wood_dark',rope([(0,y-.45,z+.05),(0,y+.55,z+.05)],.028,4)); Q('wood_dark',rope([(-.30,y+.05,z+.05),(.30,y+.05,z+.05)],.028,4))
        for k in range(5): g=(k+.5)/5*math.pi; Q('stone_light',stone((.27,.24,.24),k+20,4,.5,.6),(math.cos(g)*.44,y+.34+math.sin(g)*.42,z-.01),(0,0,math.degrees(g)-90),tone())
    # brackets, a floor of boards, battlements worn round
    for i in range(16): a=i*22.5+11; T.put('stone',stone((.34,.42,.62),i,4,.55,.6),polar(a,2.22,8.42),(0,-a,0),tint=tone())
    n=20
    for i in range(n): a=(i+.5)*360/n; T.put('stone_light',stone((TAU*2.62/n-.02,.34,.60),i+3,4,.5,.6),polar(a,2.50,8.80),(0,-a,0),tint=tone()); T.put('stone',stone((TAU*2.60/n-.015,.26,.34),i+30,4,.5,.6),polar(a,2.58,9.10),(0,-a,0),tint=tone())
    for i in range(10): a=i*36+18; T.put(['stone_light','stone'][i%2],stone((.78,.50,.38),i+50,5,.55,.7),polar(a,2.57,9.46),(rng.uniform(-3,3),-a,0),tint=tone()) if i not in(4,5) else T.put('stone',stone((.70,.20,.38),i+50,5,.55,.7),polar(a,2.57,9.30),(0,-a,0),tint=tone())
    for i in range(12): x=-2.2+.4*i; l=2*math.sqrt(max(.3,2.36**2-x*x)); T.put('wood',stone((.385,.10,l),i+70,5,.4,.3),(x,9.14,0),tint=tone(.15,(1,.93,.86)))
    # the telescope: brass and plum, on three legs, turned to the only other light at this hour
    e=V(.62,10.55,.55); d=unit(V(0,.25,.97)[None])[0]; tube=lambda s0,s1,r0,r1,m,t=None:T.put(m,rope([e+d*(s0+(s1-s0)*u) for u in np.linspace(0,1,8)],lambda u:r0+(r1-r0)*u),tint=t)
    tube(-.62,-.46,.060,.052,'brass'); tube(-.48,-.10,.082,.090,'brass'); tube(-.12,.62,.130,.150,'plum',dye('plum','7a3f6e')); tube(.60,1.22,.185,.205,'plum',dye('plum','8a4a7c'))
    for s,r in((-.12,.145),(.60,.200),(1.20,.225)): T.put('brass',hoop(r,.032,26,1.2,8),e+d*s,rot(90-14.4,0,0))
    T.put('orb',lathe([(0,.03),(.12,.022),(.19,0)],0,20),e+d*1.23,rot(90-14.4,0,0),tint=.7); T.put('brass',ball(.13,seg=14,rings=9),e-V(0,.20,0))
    for i in range(3): g=math.radians(i*120+30); T.put('wood',rope([e-V(0,.22,0),e+V(math.sin(g)*.26,-.8,math.cos(g)*.26),V(e[0]+math.sin(g)*.52,9.2,e[2]+math.cos(g)*.52)],lambda t:.060-.012*t,8),tint=tone())
    # a crooked post for the lantern, a stool with books and a cup, a flag
    T.put('wood_dark',rope([(-1.75,9.15,.75),(-1.78,10.1,.77),(-1.70,11.0,.80),(-1.80,11.62,.86),(-2.02,11.78,.90),(-2.10,11.66,.90)],lambda t:.085-.035*t,24)); T.put('iron',lathe([(0,.62),(.05,.60),(.10,.52),(.34,.36),(.30,.33),(.0,.34)],0,18),(-2.1,10.98,.9)); T.put('iron',lathe([(0,-.34),(.22,-.34),(.27,-.28),(.22,-.24),(0,-.24)],0,18),(-2.1,10.98,.9))
    for i in range(4): g=i*TAU/4+.4; T.put('iron',rope([(-2.1+math.sin(g)*.23,10.72,.9+math.cos(g)*.23),(-2.1+math.sin(g)*.29,10.98,.9+math.cos(g)*.29),(-2.1+math.sin(g)*.24,11.33,.9+math.cos(g)*.24)],.022,6))
    T.put('wood',lathe([(0,.50),(.33,.50),(.36,.55),(.33,.61),(0,.61)],0,24),(1.45,9.2,-.70),tint=tone())
    for i in range(3): g=i*TAU/3; T.put('wood_dark',rope([(1.45+math.sin(g)*.22,9.72,-.70+math.cos(g)*.22),(1.45+math.sin(g)*.32,9.2,-.70+math.cos(g)*.32)],.045,4))
    for i,(m,w) in enumerate((('red_cap',.42),('leaf',.38),('plum',.34))): T.put(m,stone((w,.10,.30),i+5,5,.35,.3),(1.42,9.87+.11*i,-.70),(0,i*23-14,0))
    T.put('wood_dark',rope([(1.3,9.2,-1.6),(1.32,11.2,-1.62),(1.27,13.0,-1.60)],lambda t:.06-.02*t,10)); T.put('brass',ball(.10,seg=12,rings=8),(1.27,13.05,-1.6))
    fl=sheet(14,8,lambda u,v:V(1.27+.05+u*1.25,12.92-v*.80*(1-u*.62)-.12*math.sin(u*3.2),-1.6+.13*math.sin(u*7+v)*u),(0,0,1),True); T.put('red_cap',fl,tint=lambda p:.85+.25*np.sin(p[:,0]*6)**2)
    place('stars/watcher','Turret','watcher_tower',['Platform','Window','Door','Merlon']+['Merlon%d'%i for i in range(2,11)]+['Pole','Cap','Leg','Leg2','Leg3','Tube','Rim'])
    # the watcher. Feet at 0, looking at +Z; about as tall as their patience
    W=Hero('watcher_wizard',group='watcher_w'); fold=lambda q,g:np.stack([q[:,0]*(1+.075*np.sin(g*9+q[:,1]*2)*sm(1.3,.1,q[:,1])),q[:,1]+.02*np.sin(g*4)*sm(.2,.0,q[:,1]),q[:,2]*(1+.075*np.sin(g*9+q[:,1]*2)*sm(1.3,.1,q[:,1]))],1)
    robe=dye('leaf','4e7a4a'); W.put('leaf',lathe([(0,.02),(.50,.02),(.57,.03),(.55,.12),(.47,.50),(.39,.90),(.345,1.20),(.27,1.42),(.16,1.52),(0,1.54)],50,64,fold),tint=lambda p:np.outer(.82+.30*sm(0,1.4,p[:,1]),robe)); W.put('amber',rope([(.56*math.sin(a)*(1+.075*math.sin(a*9+.2)),.075,.56*math.cos(a)*(1+.075*math.sin(a*9+.2))) for a in np.linspace(0,TAU,90)],.026)); W.put('rope',hoop(.395,.030,40,1.2,8),(0,.88,0)); W.put('rope',rope([(.10,.88,.40),(.13,.70,.46),(.12,.52,.50)],.022,10))
    for s in(-1,1): W.put('leather',ball(.13,(.85,.62,1.45),16,10),(s*.19,.06,.50))
    # the arm at the telescope
    W.put('leaf',lathe([(0,0),(.10,.0),(.125,.10),(.145,.34),(.175,.58),(.165,.60),(.10,.55),(0,.50)],26,24),(.25,1.30,.05),rot(0,0,0)@rot(64,58,0),tint=robe); W.put('skin',skin(join(.03,ell((0,0,0),(.085,.070,.095)),chain([(-.05,.02,.06),(-.06,.05,.12)],.030),chain([(.02,.03,.07),(.03,.05,.14)],.030),chain([(.05,.02,.06),(.07,.03,.12)],.028)),(-.14,-.12,-.14),(.14,.14,.20),.012),(.68,1.40,.36),(0,40,0))
    fy=1.70; face=join(.05,ell((0,fy,.02),(.215,.225,.205)),ell((0,fy-.03,.245),(.062,.060,.085)),mirror(ell((.10,fy-.055,.165),(.070,.055,.055))),mirror(ell((.225,fy-.01,.0),(.035,.075,.050)))); W.put('skin',skin(face,(-.32,1.40,-.28),(.32,2.0,.40),.017),tint=lambda p:mix(np.ones((len(p),3)),V(1.35,.72,.68),sm(.10,.02,np.linalg.norm(np.abs(p*V(1,1,1))-V(.12,fy-.05,.20),axis=1))*.6+sm(.09,.03,np.linalg.norm(p-V(0,fy-.03,.31),axis=1))*.6))
    strands=lambda p:.012*np.sin(np.arctan2(p[:,0],p[:,2]+.2)*26+np.sin(p[:,1]*9)*1.2); beard=push(join(.05,ell((0,1.50,.165),(.185,.16,.10)),ell((0,1.28,.24),(.165,.24,.09)),ell((.02,1.02,.33),(.085,.22,.060)),mirror(ell((.17,1.62,.09),(.055,.13,.09)))),strands); W.put('cream',skin(beard,(-.34,.70,-.06),(.34,1.85,.50),.017),tint=(1.12,1.10,1.06)); W.put('cream',skin(push(mirror(chain([(.02,fy-.095,.285),(.11,fy-.115,.265),(.20,fy-.17,.21)],[.042,.045,.018],8)),lambda p:.006*np.sin(p[:,0]*90)),(-.27,1.45,.10),(.27,1.72,.36),.012),tint=(1.2,1.18,1.12))
    for s in(-1,1):
        W.put('cream',ball(.066,(1,1.15,.7),18,12),(s*.088,fy+.055,.185),tint=(1.25,1.25,1.25)); W.put('ink',ball(.031,(1,1.15,.6),14,9),(s*.080,fy+.062,.226)); W.put('cream',rope([(s*.035,fy+.135,.215),(s*.10,fy+.165,.205),(s*.175,fy+.125,.160)],lambda t:.026-.012*t,10),tint=(1.15,1.12,1.06))
    hat=dye('leaf','3f6a44'); lean=lambda q,g:q+np.stack([-.24*sm(2.1,2.95,q[:,1])**2,.02*np.sin(g*2+1)*sm(.30,.5,np.hypot(q[:,0],q[:,2])),-.16*sm(2.0,2.9,q[:,1])],1); W.put('leaf',lathe([(.20,1.83),(.36,1.815),(.52,1.80),(.545,1.815),(.52,1.835),(.34,1.86),(.245,1.90),(.235,2.0),(.205,2.18),(.150,2.45),(.085,2.75),(.03,2.98),(0,3.0)],60,48,lean),tint=lambda p:np.outer(.85+.25*noise3(p*5,3),hat)); W.put('amber',hoop(.243,.036,36,1.3,8),(0,1.925,0)); W.put('amber',plate(star(.075,5),.03,.006),(-.005,2.16,.200),(-10,0,0)); W.put('amber',plate(star(.045,5),.03,.006),(.09,2.40,.115),(-10,30,0))
    place('stars/watcher','Wizard','watcher_wizard',['Wizard/Part']+['Wizard/Part%d'%i for i in range(2,9)]+['Wizard/Arm','Wizard/Arm2'],at=(-.10,9.19,.30))
    A=Hero('watcher_arm'); A.put('leaf',lathe([(0,.05),(.085,.03),(.105,-.06),(.115,-.30),(.150,-.58),(.205,-.80),(.195,-.82),(.12,-.74),(0,-.70)][::-1],36,26,lambda q,g:q*np.stack([1+.05*np.sin(g*5),1+0*g,1+.05*np.sin(g*5)],1)),tint=robe); A.put('amber',hoop(.200,.020,26,1.2,8),(0,-.80,0)); A.put('skin',skin(join(.03,ell((0,-.93,0),(.085,.095,.055)),cap((0,-.70,0),(0,-.90,0),.055),*[chain([(x*.7,-.97,.0),(x*1.35,-1.09+abs(x)*.35,.01)],.027) for x in(-.075,-.025,.025,.075)],chain([(-.06,-.90,.02),(-.135,-.95,.05)],.027)),(-.2,-1.18,-.10),(.2,-.62,.14),.012)); place('stars/watcher','Arm/Sleeve','watcher_arm',['Arm/Hand'])
    G=Hero('watcher_glass',seen=False); G.put('window_light',lathe([(0,-.26),(.20,-.26),(.245,-.1),(.255,.08),(.21,.33),(0,.34)],16,20)); place('stars/watcher','Lantern','watcher_glass',keep=True,at=(-2.1,10.98,.9))
for f in(wall,frames,vines,eaves,roof,base,under,watcher):
    if not os.environ.get('WHO') or f.__name__ in os.environ['WHO'].split(','): f()
finish('tower')
