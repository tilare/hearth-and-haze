# The roof over the balcony with its posts: boards on shaped rafters, a ring beam on four turned posts, shingles like
# those of the tower. Its measures are also in climate/precipitation.gdshader, materials/surface.gdshaderinc and
# balcony10 in dev/build10.gd (which made the one before and must not run again). All of it is on visual layer 3.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from masonry import *
rng=np.random.default_rng(96)
C=V(0,0,-5.9); APEX=V(0,4.0,-5.75); EAVE,LOW=3.45,2.75; RAIL=3.1; SPAN=101.; SIDES=14; HIGH=2.655      # HIGH: middle of the ring beam
POSTS=(-97.4,-57.71,57.71,97.4)
WOODS=(('6e4a34','a87850'),('7a5238','b4845a'),('644230','9a6e4a'),('80583c','bc8c60')); OAK=('5f3f2c','976a47'); DEEP=('4c3123','7d553a')
def polar(a,r,y=0.): a=math.radians(a); return V(math.sin(a)*r,y,-math.cos(a)*r)
def cone(a,u): return APEX+(C+polar(a,EAVE,LOW)-APEX)*u
def under(a,u): d=np.cross(cone(a+1,u)-cone(a-1,u),cone(a,u+.01)-cone(a,u-.01)); d=unit(d); return d if d[1]<0 else -d
def rows(n,a0,a1): return [a0+(a1-a0)*i/n for i in range(n+1)]
def boards(T):
    T.add('wood_dark',sheet(60,4,lambda u,v:cone(-SPAN+2*SPAN*u,.03+.965*v)+V(0,-.028,0),(0,-1,0),True),'33211a')
    n=17; U=rows(n,.06,.992); step=2*SPAN/SIDES
    for k in range(n):
        cuts=[0]
        while cuts[-1]<SIDES: cuts.append(min(SIDES,cuts[-1]+int(rng.integers(2,5))))
        for i,j in zip(cuts,cuts[1:]):
            a0,a1=-SPAN+i*step,-SPAN+j*step; lift=rng.uniform(0,.006); skew=rng.uniform(-.004,.004); w,h=WOODS[int(rng.integers(4))]; tone=rng.uniform(.86,1.12); s0=rng.uniform(0,40)
            def f(u,v,k=k,a0=a0,a1=a1,lift=lift,skew=skew):
                t=U[k]+(U[k+1]-U[k])*(.018+.964*v); a=a0+(a1-a0)*u; e=.015*(1-abs(2*v-1)**9)+lift+skew*(v-.5); return cone(a,t)+under(a,t)*(.036+e)
            def look(p,k=k,w=w,h=h,tone=tone,s0=s0):
                g=np.arctan2(p[:,0]-C[0],-(p[:,2]-C[2])); r=np.hypot(p[:,0],p[:,2]-C[2]); t=(r/EAVE-U[k])/(U[k+1]-U[k]); s=g*max(r.mean(),.4)
                q=np.stack([s*1.1+s0,t*2.6+.12*np.sin(s*2.1+s0),0*s+k],1); m=noise3(q*V(.8,1.9,1),k); fine=noise3(np.stack([s*1.2+s0,t*6,0*s],1),k+7)
                return mix(flatc(p,w),flatc(p,h),sm(.25,.75,m))*(.80+.36*fine)[:,None]*(1-.55*np.abs(2*np.clip(t,0,1)-1)**8)[:,None]*tone
            for q in range(i,j):
                m=math.radians(-SPAN+(q+.5)*step); s=sheet(7,10,lambda u,v,q=q:f((q-i+u)/(j-i),v),(0,-1,0)); s.axis=V(math.cos(m),0,math.sin(m)); T.add('wood_light',s,look)
def rafters(T):
    for i in range(SIDES+1):
        a=-SPAN+i*2*SPAN/SIDES; b=rng.uniform(-.012,.012); a+=(.5 if i==0 else -.5 if i==SIDES else 0)
        P=[cone(a+b*30*math.sin(t*PI),t)+under(a,t)*(.052+.046) for t in rows(12,.07,.985)]
        # hewn by hand: fuller in the middle, thin where they meet, rounded off below at the tail
        sec=lambda t:boxy((.046+.032*sm(0,.45,t))*(1+.05*math.sin(t*9+i)),(.080+.028*sm(0,.5,t))*(1-.45*sm(.93,1,t)),20,5)
        T.add('wood',sweep(P,sec,46,tuple(-under(a,.5))),grain(*OAK,20+i))
        q=C+polar(a,RAIL,0); q[1]=cone(a,.8986)[1]-.115; r=C+polar(a,RAIL-.052,0); 
        for s in(-1,1): T.add('wood_light',at(ball(.0105,(1,1,.6),12,8),q+polar(a+90,.042*s)+V(0,.012,0),aim(polar(a+90,s))),'b98a5c')
def phase(T,o,face,k,r):
    # they are a model of their own, which is hardly thinned out
    T=T.moons
    # a turned wooden ring around a dark field, in it the moon as a rounded piece of old brass: 0 full, 1 and 2 waning,
    # 9 a star. Brass, not gilt: that one shines by itself and looks pasted on out here
    M=aim(face); T.add('wood',at(ring_z(r,.0058,44,.9),o+unit(face)*.0045,M),grain(*OAK,int(r*900)+k)); T.add('wood',at(plate(disc(r,40),.0030,.0008),o,M),'a87850')
    if k==0: P=np.array(circle(r*.76,48))
    elif k==9: P=soften(np.array(dense(star(r*.80,8,.54),.0035)),1)
    else: P=turned_(soften(np.array(dense(crescent(r*.76,44,(.86,.90)[abs(k)-1],(.62,.36)[abs(k)-1]),.003)),1),180 if k>0 else 0)
    f=pillow(.0070,.013); pits=((-.30,.28,.24),(.32,.05,.17),(-.10,-.36,.20),(.18,.46,.12),(-.52,-.12,.11))
    def top(v,d,l):
        z=f(v,d,l)
        if k==0:
            for x,y,s in pits: z=z-.0016*sm(1.,.6,np.hypot(v[:,0]/r/.76-x,v[:,1]/r/.76-y)/s)
        return z
    q=tile(P,top,.0055,(.0008,.0022,.0042,.0070,.0105),(),(),.002,3); T.add('brass',at(q,o+unit(face)*.0028,M),lambda p:old_brass('d8a650','9a6c30')(p)*(.55+.55*sm(.0,.005,q.d))[:,None])
def beam(T):
    # one piece from post to post, with a bead below and a groove along both faces
    def sec(t): 
        s=boxy(.128,.132,40,7); g=np.exp(-((s[:,1]+.022)/.0085)**2); s[:,0]*=1-.13*g; s[:,0]*=1+.07*np.exp(-((s[:,1]+.047)/.012)**2); return s
    cuts=[-SPAN-1.2,*POSTS[1:3],SPAN+1.2]
    for j,(a0,a1) in enumerate(zip(cuts,cuts[1:])):
        seed=40+j*3
        def look(p,seed=seed):
            g=np.arctan2(p[:,0],-(p[:,2]-C[2]))*RAIL; r=np.hypot(p[:,0],p[:,2]-C[2]); q=np.stack([g*.9+seed,p[:,1]*17,r*17],1); m=noise3(q,seed); fine=noise3(q*V(2.6,3.6,3.6),seed+2); groove=np.exp(-((p[:,1]-HIGH+.022)/.010)**2)
            return mix(flatc(p,OAK[0]),flatc(p,OAK[1]),sm(.25,.75,m))*(.80+.34*fine)[:,None]*(1-.45*groove)[:,None]
        # in straight pieces from rafter to rafter, for the grain cannot follow a bend; the shape and paint go on
        edge=[a0+.1]+[x for x in rows(SIDES,-SPAN,SPAN) if a0+1<x<a1-1]+[a1-.1]
        for x0,x1 in zip(edge,edge[1:]): s=sweep([C+polar(a,RAIL,HIGH+.004*math.sin(a*.09+j)) for a in rows(6,x0,x1)],sec,0,(0,1,0),False); m=math.radians((x0+x1)/2); s.axis=V(math.cos(m),0,math.sin(m)); T.add('wood',s,look)
    # the moon goes through its phases above the middle, each in a round field cut into the beam
    for a,k in((0,0),(-3.1,1),(3.1,-1),(-6.0,2),(6.0,-2)): phase(T,C+polar(a,RAIL-.0600,HIGH+.018),-polar(a,1),k,(.046,.040,.034)[abs(k)])
    for a in(POSTS[1],POSTS[2]): phase(T,C+polar(a,RAIL-.0600,HIGH+.018),-polar(a,1),9,.040)
    T.add('wood',sweep([cone(a,1.0)+V(0,-.040,0) for a in rows(70,-SPAN,SPAN)],lambda t:boxy(.034,.082,18,5),0,(0,1,0)),lambda p:mix(flatc(p,DEEP[0]),flatc(p,OAK[1]),sm(.3,.75,noise3(np.stack([np.arctan2(p[:,0],-(p[:,2]-C[2]))*4,p[:,1]*30,0*p[:,0]],1),5))))
    # iron hooks for whatever hangs here (the places of WindChime and both ferns in room/balcony.tscn)
    for a in(28.86,-23.09,77.91):
        h=lambda r,y:C+polar(a,r,y); T.add('iron',cord([h(3.045,2.690),h(3.005,2.722),h(2.965,2.728),h(2.950,2.706),h(2.950,2.690)],.0062,26,10),'3a3436'); T.add('iron',at(lathe([(0,.006),(.015,.005),(.018,0),(0,0)],10,20),h(3.036,2.690),stand(-polar(a,1))),'3a3436'); T.add('iron',at(hoop(.0095,.0032,18,1,8),h(2.950,2.680),stand(polar(a+90,1))),'3a3436')
def post(T,a,seed,braces):
    o=C+polar(a,RAIL); Y0,Y1=1.055,HIGH-.060; R=rot(0,-a,0); high=Y1-Y0; e=lambda y:(y-Y0)/high; bow=.013*(1 if seed%2 else -1)
    line=lambda y:o+V(0,y,0)+polar(a+90,bow*math.sin((e(y)-e(1.95))*PI*1.15)*sm(1.12,1.4,y)*sm(2.52,2.3,y))      # straight at foot, head and washing line
    # a stone shoe, a square foot, a turned shaft, a square head
    T.add('stone_light',at(stone((.225,.075,.225),seed,8,.55,.4),o+V(0,1.075,0),R),'a89ca4',g=.3)
    T.add('wood',at(stone((.168,.165,.168),seed+3,9,.42,.35),o+V(0,1.185,0),R),grain(*OAK,seed))
    P=[line(y) for y in np.linspace(1.25,2.50,30)]
    def r(t):
        y=1.25+1.25*t; q=.0615+.010*math.exp(-((y-1.62)/.20)**2)-.004*sm(1.7,2.3,y)
        for c,h,w in((1.275,.020,.014),(1.315,.012,.009),(1.92,.006,.007),(1.98,.006,.007),(2.41,.010,.009),(2.455,.020,.014)): q+=h*math.exp(-((y-c)/w)**2)
        return q-.0045*math.exp(-((y-1.95)/.016)**2)
    T.add('wood',sweep(P,lambda t:circ(r(t),28),150),grain(*OAK,seed+1)); T.add('brass',at(hoop(.0725,.0055,36,1.4,10),line(1.345)),'b98838')
    T.add('wood',at(stone((.158,.120,.158),seed+5,9,.42,.35),o+V(0,2.535,0),R),grain(*OAK,seed+2))
    d=-polar(a,1); phase(T,o+V(0,1.187,0)+d*.0815,d,2 if seed%2 else -2,.046)
    for s in braces:
        on=lambda t,y:C+polar(a+s*t,RAIL,y); Q=[on(.9,2.02),on(1.7,2.16),on(3.6,2.355),on(6.4,2.505),on(9.4,2.575),on(10.6,2.590)]
        T.add('wood',sweep(Q,lambda t:boxy(.066+.016*math.sin(t*PI),.050,22,5),44,tuple(polar(a+s*5,1))),grain(*OAK,seed+6+s))
        for t,y in((1.75,2.155),(8.6,2.560)): 
            q=C+polar(a+s*t,RAIL-.0265,y); T.add('wood_light',at(ball(.0125,(1,1,.55),14,8),q,aim(-polar(a+s*t,1))),'bd8f60')
def shingles(T):
    long=float(np.linalg.norm(cone(0,1)-APEX)); s=long+.045; k=0
    while s>.35:
        u1,u0=s/long,max(s-.40,.02)/long; um=(u0+u1)/2; n=max(5,round(math.radians(2*SPAN)*EAVE*u1/.335)); 
        for i in range(-(k%2),n):
            a0=-SPAN+(i+(k%2)*.5)*2*SPAN/n; a1=a0+2*SPAN/n; a0,a1=max(a0,-SPAN-.5),min(a1,SPAN+.5)
            if a1-a0<2: continue
            a=(a0+a1)/2; m=cone(a,um); x1,x0=(math.radians(a1-a0)*EAVE*u*.985 for u in(u1,u0)); h=rng.uniform(); j=rng.uniform(.72,1.12)
            if np.hypot(m[0],m[2])<6.02: continue
            tall=long*(u1-u0); q=stone((x1,.040,tall),i*3+k*17+400,4,.6,.7); w=q.v[:,2]/tall+.5; q.v[:,0]*=(x0/x1)*(1-w)+w; q.v[:,2]-=.060*np.maximum(w-.7,0)/.3*(np.abs(q.v[:,0])/(x1/2))**2.4; q.v[:,1]+=.030*w+rng.uniform(-.004,.006)
            Z=unit(cone(a,1)-cone(a,.5)); Y=-under(a,um); X=unit(np.cross(Y,Z)); M=np.stack([X,Y,Z],1); v=q.v@M.T+m+Y*.022; mat='plum' if h<.80 else 'plum_dark' if h<.93 else 'slate'
            c=np.array([.80,.80,.72])*j*(1.7 if mat!='plum' else 1); moss=sm(.60,.80,noise3(v*1.1,9))*sm(.35,.9,um); t=mix(np.tile(c*alb(mat),(len(v),1)),lin('4d5c38'),moss*.7)*(.80+.26*w)[:,None]*(.9+.2*noise3(v*24,k))[:,None]
            T.put(mat,Piece(v,q.n@M.T,q.f,q.wear,X,'stone'),tint=t/np.maximum(alb(mat),.01))
        s-=.262; k+=1
def cover():
    T=Shape('balcony_cover'); T.reach=.10; T.moons=Shape('balcony_moons'); T.moons.reach=.012; boards(T); rafters(T); beam(T); shingles(T)
    for i,(a,b) in enumerate(zip(POSTS,((1,),(-1,1),(-1,1),(-1,)))): post(T,a,60+i*11,b)
    place('room/balcony','Cover/Roof','balcony_cover'); place('room/balcony','Cover/Moons','balcony_moons')
run('cover',cover)
