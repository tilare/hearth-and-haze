# The little houses and trees in the visions of the orb (make_visions.py); the valley itself has houses.py.
from sdf import *
ALB={}
def alb(m):
    if m not in ALB: t=open(os.path.join(D,'..','..','materials',m+'.tres'),encoding='utf8').read(); c=re.search(r'albedo = Color\(([^)]*)\)',t); v=[float(x) for x in c[1].split(',')[:3]]; ALB[m]=np.array([x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in v])
    return ALB[m]
def dye(m,h,k=1.): return np.minimum(lin(h)/np.maximum(alb(m),.01),1.95)*k
class At:
    # puts shapes down in a corner of the world of its own
    def __init__(s,T,pos,yaw=0,k=1.): s.T=T; s.o=V(*pos); s.R=rot(0,yaw,0); s.k=k
    def __call__(s,m,p,pos=(0,0,0),r=(0,0,0),k=1.,tint=None):
        k=np.array(k if isinstance(k,(tuple,list)) else (k,)*3,float)*s.k; return s.T.put(m,p,s.o+s.R@(V(*pos)*s.k),s.R@rot(*r),tuple(k),tint)
def roof(q,mat,L,W,y0,y1,tint,sag=.10,over=.35,thick=.16,z=0,flare=.30,rows=9,seed=0,ridge=True):
    # two curved slopes along X with rows of shingles, thick at the eaves
    rng=np.random.default_rng(seed); h=y1-y0
    for s in(-1,1):
        def f(u,v,low=0.):
            x=(u-.5)*(L+over*2); w=v; y=y1-h*(w**(1+flare)*.28+w*.72)-sag*math.sin(u*math.pi)*(1-w*.5)-.0; zz=(W/2+over)*w; t=(w*rows)%1; y+=.055*(1-t)*(0 if v in(0,) else 1)+.018*math.sin(x*9+int(w*rows)*2.4+seed); return V(x,y-low-over*.35*w*h/W,z+s*zz)
        q(mat,sheet(26,rows*3,lambda u,v:f(u,v),(0,1,0)),tint=lambda p:np.outer(.86+.30*noise3(p*1.6+seed,3)+.14*noise3(p*5,4),tint)); q(mat,sheet(12,4,lambda u,v:f(u,v,thick),(0,-1,0)),tint=np.array(tint)*.5)
        q(mat,rope([f(u,1,thick*.45) for u in np.linspace(0,1,14)],thick*.55),tint=np.array(tint)*.9)
        for e in(0,1): q('wood_dark',rope([f(e,v,thick*.45)+V((.03 if e else -.03),0,0) for v in np.linspace(0,1,8)],thick*.60))
    if ridge: q(mat,rope([(x,y1-sag*math.sin((x/(L+over*2)+.5)*math.pi)+.05,z) for x in np.linspace(-(L/2+over+.05),L/2+over+.05,12)],lambda t:.13+.025*math.sin(t*40)),tint=np.array(tint)*.85)
def window(q,x,y,z,w,h,r=(0,0,0),shut=None,arch=False):
    R=rot(*r); at=lambda a,b,c:V(x,y,z)+R@V(a,b,c)
    q('window_light',block((w,h,.05),.3),(x,y,z),r)
    for a in(-1,1): q('wood_dark',block((.09,h+.14,.13)),at(a*w/2,0,.02),r); 
    q('wood_dark',block((w+.26,.10,.20)),at(0,-h/2-.03,.04),r); q('wood_dark',block((w+.18,.10,.15)),at(0,h/2+.03,.03),r); q('wood_dark',block((.045,h,.09)),at(0,0,.03),r); q('wood_dark',block((w,.045,.09)),at(0,0,.03),r)
    if shut is not None:
        for a in(-1,1): q('plum',block((w*.50,h+.05,.05)),at(a*(w*.5+w*.27+.05),0,.02),(r[0],r[1]+a*-14,r[2]),tint=dye('plum',shut))
def box_flowers(q,x,y,z,w,rng):
    q('wood',block((w,.16,.20)),(x,y,z))
    for i in range(int(w/.16)): q(['red_cap','amber','lavender'][i%3],ball(.10,(1,.9,1),8,5),(x-w/2+.09+i*.16,y+.14+.03*rng.uniform(0,1),z+.03*rng.uniform(-1,1)))
WALLS=['e2cfa6','d9b98d','cfc0ae','d8a98a','dcd0b8']; ROOFS=[('plum','7a4a66'),('red_cap','96483a'),('slate','55607c'),('field_wheat','a98a4e'),('plum','6d4a72')]
def house(T,pos,yaw,s,seed):
    rng=np.random.default_rng(seed*13+5); q=At(T,pos,yaw); kind=seed%4; w=s*(1.12 if kind!=2 else .90); d=s*.88; wall=s*(.58 if kind!=1 else .74); top=s*(1.22 if kind!=1 else 1.34); wc=dye('cream',WALLS[seed%5]); rm,rc=ROOFS[seed%5]; rc=dye(rm,rc)
    q('stone',stone((w+.30,.75,d+.30),seed,6,.3,.25),(0,.18,0))
    q('cream',block((w,wall,d),.8),(0,.45+wall/2,0),tint=lambda p:np.outer(.88+.22*noise3(p*1.3+seed,1)-.12*sm(-wall*.2,-wall*.5,p[:,1]),wc)); eave=.45+wall
    # timber: posts, belts, braces
    for x in(-w/2,w/2):
        for z in(-d/2,d/2): q('wood_dark',block((.24,wall+.05,.24)),(x,.45+wall/2,z))
    for y in(.50,.45+wall*(.52 if kind==1 else .97)): 
        for z in(-1,1): q('wood_dark',block((w+.2,.20,.14)),(0,y,z*(d/2+.02)))
        for x in(-1,1): q('wood_dark',block((.14,.20,d+.2)),(x*(w/2+.02),y,0))
    for x in(-1,1): q('wood_dark',rope([(x*(w/2-.15),.55,d/2+.03),(x*(w/2-.15-s*.13),.45+wall*.5,d/2+.03),(x*(w/2-.10),.40+wall*.95,d/2+.03)],.075,8))
    # gables, front ones on every second house
    for x in(-1,1): q('cream',plate([(-d/2,0),(d/2,0),(0,top-eave-.15)],.16,.02),(x*(w/2-.08),eave,0),(0,90,0),tint=wc*.95); q('wood_dark',rope([(x*(w/2+.09),eave,0),(x*(w/2+.09),top-.3,0)],.08)); window(q,x*(w/2+.10),eave+(top-eave)*.30,0,.42,.50,(0,90*x,0))
    roof(q,rm,w,d,eave-.02,top,rc,.06+.05*rng.uniform(),.42,.17,0,.30,8,seed)
    if kind in(0,3):
        g=s*.40; q('cream',block((g,s*.40,.5)),(-s*.10,eave+.10,d/2+.02),tint=wc); q('cream',plate([(-g/2,0),(g/2,0),(0,s*.26)],.14,.02),(-s*.10,eave+.10+s*.19,d/2+.17),tint=wc*.96); window(q,-s*.10,eave+.18,d/2+.30,.62,.78)
        qq=At(T,V(*pos)+q.R@V(-s*.10,0,d/2-.35),yaw+90); roof(qq,rm,1.3,g,eave+.08+s*.18,eave+.16+s*.45,rc,.02,.20,.12,0,.2,5,seed+9)
    # door, step, lamp, windows
    dx=s*(.22 if kind%2 else -.26) if kind!=2 else 0; dw,dh=.95,1.75
    q('wood_dark',block((dw+.26,dh+.20,.14)),(dx,.50+dh/2,d/2+.03)); q('wood',plate([(-dw/2,0),(dw/2,0)]+[(dw/2*math.cos(a),dh-dw/2+dw/2*math.sin(a)) for a in np.linspace(0,math.pi,14)],.10,.02),(dx,.50,d/2+.09),tint=dye('wood',['5a6e58','8a4a3a','4f5f80','7a5a32'][seed%4])); q('brass',ball(.06,seg=8,rings=5),(dx+dw*.32,1.30,d/2+.22)); q('stone_light',stone((1.5,.28,.8),seed+40,5,.4),(dx,.22,d/2+.55)); q('window_light',ball(.10,(1,1.3,1),10,7),(dx+dw*.85,2.05,d/2+.24)); q('iron',rope([(dx+dw*.85,2.25,d/2+.05),(dx+dw*.85,2.34,d/2+.20),(dx+dw*.85,2.18,d/2+.24)],.025,6))
    sh=['5e6f86','7a4a5a','6d7f56','9a6a3a'][(seed+1)%4]; wx=[x for x in(-s*.30,s*.02,s*.32) if abs(x-dx)>.95]
    for x in wx[:2]: window(q,x,.45+min(wall*.52,1.62),d/2+.05,.62,.80,shut=sh); box_flowers(q,x,.45+min(wall*.52,1.62)-.60,d/2+.18,.95,rng) if rng.uniform()<.7 else 0
    if kind==1:
        for x in(-s*.30,0,s*.30): window(q,x,.45+wall*.77,d/2+.05,.56,.66,shut=sh)
    for x in(-1,1): window(q,x*(w/2+.05),.45+min(wall*.52,1.62),-d*.1,.60,.76,(0,90*x,0),sh)
    # a chimney where the smoke comes from
    c=V(s*.22,0,-s*.05); H=s*1.28; n=int((H-eave+.4)/.34)+1
    for i in range(n): q('stone_dark',stone((.80+.07*(i%2),.36,.78+.06*((i+1)%2)),seed*7+i,4,.45,.8),(c[0],H-.18-.34*i,c[2]),(0,(i%2)*4,0))
    q('stone',stone((1.02,.18,1.0),seed+3,4,.5,.6),(c[0],H+.02,c[2])); q('clay',lathe([(.20,0),(.24,.02),(.20,.30),(.23,.36),(.17,.36),(.15,.05)],0,14),(c[0],H+.08,c[2]))
    # something beside the house
    if seed%3==0: # a lean-to with logs
        for i in range(4):
            for j in range(4-i): q('wood',lathe([(0,-.55),(.13,-.55),(.14,-.5),(.14,.5),(.13,.55),(0,.55)],0,8),(w/2+.55+j*.27+i*.13,.17+i*.23,.3),(90,0,0),tint=rng.uniform(.8,1.2))
    if seed%3==1: q('wood',lathe([(0,0),(.32,0),(.38,.35),(.34,.8),(.30,.8),(.28,.72),(0,.72)],14,14),(-w/2-.6,0,d*.3)); q('orb' if False else 'slate',lathe([(0,.70),(.29,.70)],0,12),(-w/2-.6,0,d*.3))
def cloudtree(T,p,h,mat='tree_green',seed=0):
    rng=np.random.default_rng(seed); q=At(T,p,rng.uniform(0,360),h); q('wood_dark',rope([(0,0,0),(.02,.22,.01),(-.01,.5,0)],lambda t:.055-.025*t,5))
    for i in range(6): a=i*2.4; r=.24*math.sqrt((i+.3)/6); q(mat,ball(rng.uniform(.18,.26),(1,.9,1),12,8,lambda v:v*(1+.10*np.sin(v[:,:1]*30+seed)*np.cos(v[:,2:]*26))),(math.sin(a)*r,.62+.16*math.cos(i*1.7),math.cos(a)*r),tint=lambda p:.72+.5*sm(-.2,.25,p[:,1])+.25*(noise3(p*16,seed)-.5))
