# Bliss Bombs: the glass, what is in it, its straw and six tablets, in meters of a wizard of full size; and the soda fountain
# of the club they come from, in meters of the counter (props/club/club_fizzer.gd).
# Measures of the glass (H, wide) are repeated in items/bliss.gdshader and items/bliss_glass.gd
import sys,os; HERE=os.path.dirname(os.path.abspath(__file__)); exec(open(os.path.join(HERE,'make_house.py'),encoding='utf8').read().split('STONES=')[0].replace('__file__','os.path.join(HERE,"x")'))
rng=np.random.default_rng(76); H=.118
def wide(y): return .0305+.0085*np.clip(y/H,0,1)**1.4
def outline(f,n=110,most=1.6):          # around a flat shape given by its distance, seen from the middle
    t=np.linspace(0,most,600); out=[]
    for a in np.arange(n)/n*TAU: q=np.stack([np.sin(a)*t,np.cos(a)*t],1); d=f(q); i=np.nonzero(d<0)[0][-1]; k=d[i]/(d[i]-d[i+1]); r=t[i]+(t[i+1]-t[i])*k; out.append((np.sin(a)*r,np.cos(a)*r))
    return out[::-1]
def circle(x,y,r,k=1.0): return lambda q:np.hypot(q[:,0]-x,(q[:,1]-y)/k)-r
def join2(s,*f): 
    def g(q):
        d=np.stack([h(q) for h in f]); return -s*np.log(np.exp(-d/s).sum(0))
    return g
def tri(cx,cy,w,h,lean=0): 
    def g(q): x=q[:,0]-cx-lean*(q[:,1]-cy); y=q[:,1]-cy; return np.maximum(np.maximum(np.abs(x)/w+y/h-1,-y/h)*min(w,h),-9)
    return g
def ear2(s): 
    def g(q): x=(q[:,0]-s*.52); y=q[:,1]-.46; u=x*.94-s*y*-.34*-1; v=y*.94+s*x*-.34*-1; return (np.hypot(u/(.30-.20*np.clip(v,-.5,.6)),v/.52)-1)*.24
    return g
def star2(q): a=np.arctan2(q[:,0],q[:,1]); r=np.hypot(q[:,0],q[:,1]); return (r-(.80+.21*np.cos(5*a)+.045*np.cos(10*a)))*.7
def heart2(q): x=np.abs(q[:,0]); y=q[:,1]+.10; return (np.hypot(x,y-.56*np.sqrt(np.clip(x,0,1.5)+.045)+.10)-.82)*.7
def moon2(q): return np.maximum(np.hypot(q[:,0]-.12,q[:,1])-1.0,.80-np.hypot(q[:,0]-.62,q[:,1]-.16))
def box2(x,y,w,h,r): return lambda q:np.hypot(np.maximum(np.abs(q[:,0]-x)-w+r,0),np.maximum(np.abs(q[:,1]-y)-h+r,0))-r
R=.0185
def chalk(h,s): return lambda p:np.outer(.90+.18*noise3(p*330,s)-.10*(noise3(p*1500,s+3)>.62),col(h))
def tablet(name,f,hue,seed,extra=None,shape=None):
    T=Hero('bliss_'+name); T.reach=.004; e=shape if shape is not None else outline(f); e=[(x*R,y*R) for x,y in e]; h=.0092
    # a dome on both sides, as pressed tablets have
    p=plate(e,h,.0018); r=np.hypot(p.v[:,0],p.v[:,1])/R; T.put(P,p,(0,0,-h/2),tint=chalk(hue,seed)); inn=[(x*.80,y*.80) for x,y in e]
    if extra: extra(lambda pts,hue,z=h/2,t=.0013:T.put(P,plate([(x*R,y*R) for x,y in pts],t,.0004),(0,0,z-.0003),tint=chalk(hue,seed+9)),lambda x,y,s,hue,k=(1,1,.45):T.put(P,ball(s*R,k,20,12),(x*R,y*R,h/2),tint=chalk(hue,seed+5)))
def moonshape():
    # its middle lies outside of it, so both arcs are walked instead
    a=[(math.cos(t),math.sin(t)) for t in np.linspace(.72,TAU-.72,60)]; x0,y0=a[0]; c=.42; r=math.hypot(x0-c,y0); t0=math.atan2(y0,x0-c); b=[(c+r*math.cos(t),r*math.sin(t)) for t in np.linspace(TAU-t0,t0,46)[1:-1]]; q=np.array(a+b); q=np.array([q[(np.arange(i-2,i+3))%len(q)].mean(0) for i in range(len(q))]); q=q@rot(0,0,-24)[:2,:2].T+V(.10,.02); return [tuple(k) for k in q]
def tablets():
    tablet('star',star2,'ffd0e0',1,lambda pl,b:pl([(x*.45,y*.45) for x,y in outline(star2)],'ff8fb4'))
    tablet('moon',None,'cdbcff',2,lambda pl,b:[b(x,y,s,'8f74ea') for x,y,s in((-.66,.12,.10),(-.52,-.46,.08),(-.44,.60,.075))],moonshape())
    tablet('heart',heart2,'ffb27e',3,lambda pl,b:pl([(x*.50,y*.50-.02) for x,y in outline(heart2)],'f4702f'))
    cap2=join2(.05,lambda q:np.maximum(circle(0,-.02,.98,.92)(q),-(q[:,1]+.06)),box2(0,-.42,.34,.55,.2))
    tablet('mushroom',cap2,'a9e8d2',4,lambda pl,b:(b(-.42,.26,.16,'f4fff8'),b(.10,.52,.17,'f4fff8'),b(.50,.20,.13,'f4fff8'),pl([(x,y) for x,y in outline(box2(0,0,.24,.30,.12),60)] if False else [(x*.24,y*.26-.52) for x,y in disc(1,40)],'f4fff8',t=.0009)))
    toad2=join2(.06,circle(0,-.14,.92,.78),circle(-.50,.50,.34),circle(.50,.50,.34))
    tablet('toad',toad2,'b9dc6c',5,lambda pl,b:(b(-.50,.52,.22,'f7f3d0'),b(.50,.52,.22,'f7f3d0'),b(-.48,.54,.10,'33402a',(1,1,2.1)),b(.48,.54,.10,'33402a',(1,1,2.1)),smile(b,.52,-.16,.20,'6f8f34'),b(-.12,.12,.045,'6f8f34'),b(.12,.12,.045,'6f8f34')))
    cat2=join2(.045,circle(0,-.10,.86,.88),ear2(-1),ear2(1))
    tablet('cat',cat2,'ffcf7a',6,lambda pl,b:(b(-.33,.02,.11,'5a3520'),b(.33,.02,.11,'5a3520'),b(0,-.20,.085,'e0607a'),smile(b,.15,-.31,.09,'8a5a30',-.15),smile(b,.15,-.31,.09,'8a5a30',.15),[b(s*(.52+.09*i),-.22+j*.17+j*i*.035,.035,'8a5a30') for s in(-1,1) for j in(-1,0,1) for i in range(3)]))
def smile(b,w,y,d,hue,x=0): [b(x+w*u,y-d*(1-u*u),.045,hue) for u in np.linspace(-1,1,int(26*w/.3)+5)]
def glass():
    # thick foot, thin lip
    T=Hero('bliss_glass'); ys=np.linspace(.004,H,26); T.put('bottle_glass',shell([(.003,0),(wide(0)-.0035,.0004),(wide(0)-.0008,.0016)]+[(wide(y),y) for y in ys]+[(wide(H)-.0009,H+.0010)]+[(wide(y)-.0019,y) for y in np.linspace(H,.0125,24)]+[(wide(0)-.0060,.0095),(.003,.0090)],0,72))
def drink():
    # a column that the shader pours into shape: how far out in x and z, how far up in y, both from 0 to 1. The lid is where y is 1
    T=Hero('bliss_drink'); n=72; rows=[(1.0,k/14) for k in range(15)]+[(r,1.0) for r in(.93,.8,.6,.4,.2)]
    v=[(0,0,0)]+[(math.sin(a)*r,y,math.cos(a)*r) for r,y in rows for a in np.arange(n)/n*TAU]+[(0,1,0)]; f=[]; g=lambda k,i:1+k*n+i%n
    for k in range(len(rows)-1): 
        for i in range(n): f+=[(g(k,i),g(k,i+1),g(k+1,i+1)),(g(k,i),g(k+1,i+1),g(k+1,i))]
    f+=[(0,g(0,i+1),g(0,i)) for i in range(n)]+[(len(v)-1,g(len(rows)-1,i),g(len(rows)-1,i+1)) for i in range(n)]; T.put(P,soft(np.array(v,float),np.array(f),80))
def rims():
    # so that one sees it on a pale counter: gilt where one drinks and around the foot
    T=Hero('bliss_glass_rims'); T.put('brass',hoop(wide(H)-.0004,.0017,72,1,12),(0,H-.0002,0)); T.put('brass',lathe([(wide(.006)-.0010,.0024),(wide(.003)+.0008,.0026),(wide(.006)+.0013,.0060),(wide(.010)+.0008,.0094),(wide(.010)-.0010,.0096)],0,72))
    for i in range(10): a=i/10*TAU; r=wide(.040); T.put('brass',plate(star(.0052,5,.45),.0008,.0003),(math.sin(a)*(r-.0001),.040+.004*(i%2),math.cos(a)*(r-.0001)),(0,math.degrees(a),0))
STRIPE=lambda p:np.where((np.sin(p[:,1]*330+np.arctan2(p[:,0],p[:,2]))>0)[:,None],col('d8385e'),col('f6eee0'))
def straw():
    # of paper, bent at the top, leaning away from whoever drinks
    T=Hero('bliss_straw'); T.reach=.004; P_=[(.010,.016,.010),(.002,.075,-.006),(-.006,.132,-.022),(-.013,.146,-.030),(-.026,.153,-.040)]; q=rope(P_,.0042,60); T.put(P,q,tint=lambda p:np.where((np.sin(p[:,1]*420+p[:,0]*160)>0)[:,None],col('d8385e'),col('f6eee0')))
names=('star','moon','heart','mushroom','toad','cat')
tablets(); glass(); rims(); drink(); straw()
made={h.name:h for h in Hero.all}; import copy
def lay(T,name,at,M,k,mat,extra=None,out=None):
    # a tablet once more, somewhere else, k times as large; out: only what looks that way
    for ps in made['bliss_'+name].parts.values():
        for p in ps:
            q=copy.deepcopy(p); q.v=(q.v*k)@M.T+V(*at); q.n=q.n@M.T; q.axis=M@q.axis
            if out is not None: q.f=q.f[(q.n[q.f].mean(1)@out)>-.15]
            if len(q.f)==0: continue
            if extra is not None: q.extra=np.full(len(q.v),extra)
            T.parts.setdefault(mat,[]).append(q)
exec(open(os.path.join(HERE,'make_fizz.py'),encoding='utf8').read())
finish('bliss')
