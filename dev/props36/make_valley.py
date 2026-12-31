# The valley: village, farms, mill, ruin, bridge, balloon, birds, and the land behind the tower.
# Meters, heights above the valley floor. What is far away is still made of boards and stones: there is a telescope.
import sys,os,re; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
from round import pieces
import terrain as G
WHO=[x for x in os.environ.get('WHO','').split(',') if x]
def drape(T,but=()):
    # everything was built on level ground at 0 and now goes down onto the land; `but` stays at its height
    for ps in T.parts.values():
        for q in ps:
            if id(q) in but: continue
            x,z=q.v[:,0],q.v[:,2]; gx,gz=G.slope(x,z); q.v=q.v+np.stack([0*x,G.height(x,z),0*x],1); q.n=unit(np.stack([q.n[:,0]-gx*q.n[:,1],q.n[:,1],q.n[:,2]-gz*q.n[:,1]],1))
def ids(T): return {id(q) for ps in T.parts.values() for q in ps}
def clear_of(x,z,more=2.): return G.road(np.array([x]),np.array([z]))[0]>more+1.5 and G.shore(np.array([x]),np.array([z]))[0]>more and not G.in_field(np.array([x]),np.array([z]),1.)[0]
def lum(h,base): return lin(h)/np.maximum(base,.004)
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
def fence(T,P,seed=0,mat='wood_light'):
    rng=np.random.default_rng(seed); P=np.array(P,float); 
    for a,b in zip(P[:-1],P[1:]):
        L=np.linalg.norm(b-a); n=max(2,int(L/2.2)); 
        for i in range(n): c=a+(b-a)*i/n; T.put(mat,rope([c,c+V(rng.uniform(-.05,.05),1.15+rng.uniform(-.1,.1),rng.uniform(-.05,.05))],lambda t:.10-.02*t),tint=rng.uniform(.75,1.1))
        for y in(.45,.88): T.put(mat,rope([a+(b-a)*t+V(0,y+.05*math.sin(t*9+y*7),0) for t in np.linspace(0,1,max(3,n))],.06),tint=.9)
def cloudtree(T,p,h,mat='tree_green',seed=0):
    rng=np.random.default_rng(seed); q=At(T,p,rng.uniform(0,360),h); q('wood_dark',rope([(0,0,0),(.02,.22,.01),(-.01,.5,0)],lambda t:.055-.025*t,5))
    for i in range(6): a=i*2.4; r=.24*math.sqrt((i+.3)/6); q(mat,ball(rng.uniform(.18,.26),(1,.9,1),12,8,lambda v:v*(1+.10*np.sin(v[:,:1]*30+seed)*np.cos(v[:,2:]*26))),(math.sin(a)*r,.62+.16*math.cos(i*1.7),math.cos(a)*r),tint=lambda p:.72+.5*sm(-.2,.25,p[:,1])+.25*(noise3(p*16,seed)-.5))
def village():
    T=Hero('village_houses',(-45,-55,-190)); T.reach=.9
    H=[(-16.2,-14.3,26.7,5.9),(-.4,13.6,12.8,4.2),(15.0,21.0,-20,4.2),(-12.9,14.6,9.5,5.7),(1.5,23.0,-6,5.4),(-25.0,-5.0,38,5.3),(21.0,6.4,-30.9,4.05),(-6.0,-24.0,9,4.7),(21.5,-5.0,-24,4.4),(11.6,10.6,-12,5.0),(5.0,-25.0,-10,5.8),(-7.8,5.6,20,4.9),(8.8,-13.2,2.4,6.3),(-8.5,-15.0,7,4.4),(15.5,-20.5,-28,4.4),(-20.4,6.2,15.6,5.4)]
    for i,(x,z,a,s) in enumerate(H): house(T,(x,0,z),a,s,i)
    # a little church with a crooked spire, a well, an oak with a bench, paths and lamps
    q=At(T,(-2.5,0,-6.0),14); wc=dye('cream','d8cbb0'); q('stone',stone((5.2,.9,8.2),71,6,.3,.2),(0,.2,-1)); q('cream',block((4.6,3.6,7.6),.8),(0,2.3,-1.0),tint=wc); qq=At(T,V(-2.5,0,-6.0)+rot(0,14,0)@V(0,0,-1.0),14+90); roof(qq,'slate',7.6,4.6,4.05,7.2,dye('slate','5a6384'),.08,.35,.17,0,.25,9,3)
    for z in(-1,): q('cream',plate([(-2.3,0),(2.3,0),(0,3.0)],.2,.02),(0,4.05,2.65),tint=wc)
    q('stone_light',block((2.5,8.2,2.5),1.2),(0,4.1,3.4),tint=lambda p:.85+.3*noise3(p*1.4,2)); 
    for y in(.8,4.4,7.6): q('stone',block((2.8,.26,2.8),1.2),(0,y,3.4))
    for a in(0,90,180,270): window(q,math.sin(math.radians(a))*1.27,6.2,3.4+math.cos(math.radians(a))*1.27,.62,1.3,(0,a,0))
    q('slate',lathe([(1.95,8.05),(1.62,8.35),(1.15,9.2),(.80,10.4),(.48,12.0),(.18,13.8),(.02,14.6)],40,8,lambda v,g:v+np.outer(sm(9.5,14.6,v[:,1])**1.5,V(.55,0,.1))),(0,0,3.4),(0,22.5,0),tint=dye('slate','5a6384')); q('brass',ball(.16,seg=12,rings=8),(.56,14.7,3.5)); q('brass',plate(crescent(.34),.07,.02),(.56,15.2,3.5),(0,0,-90))
    q('wood',plate([(-.7,0),(.7,0)]+[(.7*math.cos(a),1.5+.7*math.sin(a)) for a in np.linspace(0,math.pi,14)],.14,.03),(0,.5,4.62)); q('window_light',plate(disc(.55),.08,.02),(0,5.1,2.82)); 
    for s in(-1,1):
        for z in(-3.4,-1.2,1.0): window(q,s*2.33,2.6,z,.55,1.5,(0,90*s,0))
    q=At(T,(5.6,0,1.0),20)
    for i in range(11): a=i/11*TAU; 
    for r in range(3):
        for i in range(10): a=(i+.5*(r%2))/10*TAU; q('stone_light',stone((.56,.34,.34),i+r*20,4,.5),(math.sin(a)*.86,.18+r*.32,math.cos(a)*.86),(0,math.degrees(a),0))
    for s in(-1,1): q('wood_dark',rope([(s*.86,0,0),(s*.82,2.4,0)],.09))
    roof(At(T,(5.6,0,1.0),20),'red_cap',2.2,1.5,2.3,3.1,dye('red_cap','96483a'),.03,.2,.10,0,.2,4,5); q('wood',rope([(-.86,1.9,0),(.86,1.9,0)],.10)); q('orb_sea' if 'orb_sea' in MAT else 'slate',lathe([(0,.62),(.75,.62)],0,20))
    cloudtree(T,(5.0,0,-4.6),5.2,'tree_gold',3); cloudtree(T,(-14.5,0,-2.0),4.6,'tree_green',4); cloudtree(T,(14.6,0,2.0),4.2,'tree_rust',5); cloudtree(T,(-19.0,0,16.5),4.8,'tree_green',6); cloudtree(T,(24.0,0,14.0),4.4,'tree_green',8); cloudtree(T,(-1.5,0,-17.5),4.2,'tree_gold',9)
    for x,z in((2.6,5.0),(6.6,16),(-9,3.4),(11,1.6)):
        T.put('iron',rope([(x,0,z),(x,2.3,z)],.06)); T.put('window_light',ball(.17,(1,1.25,1),10,7),(x,2.5,z)); T.put('iron',lathe([(.26,2.64),(.02,2.9)],0,10),(x,0,z))
    fence(T,[(-11,0,20.5),(-17.5,0,19.5),(-18.6,0,13.5)],2); fence(T,[(18,0,-10),(25,0,-9),(26.5,0,-2)],3); fence(T,[(-1.6,0,-28.4),(-10,0,-28.6)],4)
    v='Landscape/Village/House'; place('room/environment',v,'village_houses',[v+'%d'%i for i in range(2,17)]+[v+'/Part'+k for k in('','2','3','4')],at=(0,0,0))
FIELDS=[[-121,-157,29,18,14,"field_wheat"],[-85,-121,20,19,14,"field_green"],[-120,-121,22,20,14,"field_soil"],[-49,-110,13,18,14,"field_wheat"],[-128,-184,26,30,14,"field_green"],[13,-248,22,22,-18,"field_wheat"],[5,-139,21,16,-18,"field_green"],[4,-108,19,17,14,"field_soil"],[-24,-264,34,22,-18,"field_green"],[-21,-81,26,15,14,"field_wheat"]]
# every farm: x, z, yaw, seed
FARMS=[[-100,-140,20,21],[-26,-112,10,24],[78,120,213,33],[-78,112,145,37],[20,172,187,40],[140,84,239,45]]
SOUTH=[[59,151,29,22,20,"field_wheat"],[99,139,24,20,20,"field_green"],[82,178,34,22,20,"field_soil"],[-70,142,25,21,-24,"field_green"],[-105,124,25,18,-24,"field_wheat"],[-96,162,34,24,-24,"field_soil"],[4,205,29,18,5,"field_green"],[-150,60,30,26,60,"field_wheat"],[148,57,25,19,-65,"field_green"],[164,97,21,19,-65,"field_wheat"]]
def field(T,x,z,w,d,yaw,mat,seed):
    q=At(T,(x,0,z),yaw); rng=np.random.default_rng(seed); soil='field_soil'; n=int(d/1.9)
    q(soil if mat!='field_wheat' else 'field_wheat',sheet(24,18,lambda u,v:V((u-.5)*(w+1.5)*(1+.03*math.sin(v*9+seed)),.30-1.1*max(abs(u-.5)*2,abs(v-.5)*2)**14,(v-.5)*(d+1.5)*(1+.03*math.sin(u*8+seed))),(0,1,0)),tint=lambda p:.72+.35*noise3(p*.7,seed))
    for i in range(n): # rows along X
        zz=-d/2+1.2+i*(d-2.4)/(n-1); L=w-2.2
        if mat=='field_wheat':
            q('amber' if i%3 else 'field_wheat',sheet(int(L*1.6),6,lambda u,v,zz=zz,i=i:V((u-.5)*L,.25+(1.15+.16*math.sin(u*L*2.1+i*1.7)+.13*math.sin(u*L*5.3+i))*math.sin(v*math.pi)**.55*min(1,8*u,8*(1-u))**.5,zz+(v-.5)*1.55+.10*math.sin(u*9+i)),(0,1,0)),tint=lambda p:np.outer((.62+.42*sm(.3,1.4,p[:,1]))*(.82+.36*noise3(p*V(1.1,1,1.1),seed)),(1,.92,.75)))
        elif mat=='field_green':
            q(soil,sheet(20,4,lambda u,v,zz=zz:V((u-.5)*L,.22+.30*math.sin(v*math.pi),zz+(v-.5)*1.3),(0,1,0)),tint=.8)
            for k in range(int(L/1.45)): c=(-L/2+.7+k*1.45+rng.uniform(-.1,.1),.62,zz+rng.uniform(-.08,.08)); r=rng.uniform(.42,.58); q('field_green',ball(r,(1,.80,1),9,6,lambda v,k=k:v*(1+.14*np.sin(np.arctan2(v[:,0],v[:,2])*5+k))[:,None]),c,tint=lambda p,r=r:(.70+.55*sm(-r*.4,r*.8,p[:,1])))
        else:
            q(soil,sheet(int(L),5,lambda u,v,zz=zz,i=i:V((u-.5)*L,.22+(.52+.07*math.sin(u*31+i*2))*math.sin(v*math.pi)**.8,zz+(v-.5)*1.6),(0,1,0)),tint=lambda p:.60+.55*sm(.2,.75,p[:,1]))
            if i%3==1:
                for k in range(int(L/2.6)): q('tree_rust',ball(.55,(1,.72,1),12,8,lambda v:v*(1-.12*np.abs(np.cos(np.arctan2(v[:,0],v[:,2])*4)))[:,None]),(-L/2+1.2+k*2.6+rng.uniform(-.5,.5),.85,zz+rng.uniform(-.2,.2)),tint=(1.3,.95,.6)); 
    # a hedge along two sides, a fence along one
    for a,b in(((-w/2-1.4,-d/2-1.2),(w/2+1.4,-d/2-1.2)),((-w/2-1.4,-d/2-1.2),(-w/2-1.4,d/2+1.2))):
        a,b=V(a[0],0,a[1]),V(b[0],0,b[1]); m=int(np.linalg.norm(b-a)/1.7)
        for i in range(m+1): r=rng.uniform(.85,1.35); q('tree_green',ball(r,(1.1,.85,1.1),9,6),a+(b-a)*i/m+V(0,r*.5,0),tint=lambda p,r=r:.62+.42*sm(-r*.5,r,p[:,1]))
    c=[q.o+q.R@V(*v) for v in((-w/2,0,d/2+1.4),(w/2+1.4,0,d/2+1.4),(w/2+1.4,0,-d/2))]; fence(T,c,seed,'wood')
def stack(T,x,z,r,seed): T.put('field_wheat',lathe([(r*.92,0),(r*1.06,r*.3),(r*1.0,r*.9),(r*.72,r*1.5),(r*.3,r*2.0),(.05,r*2.25)],18,16,lambda q,g:q*(1+.05*np.sin(g*7+q[:,1]*3+seed))[:,None]),(x,0,z),tint=lambda p:.75+.4*noise3(p*V(3,.8,3),seed)); T.put('wood_dark',rope([(x,r*2.1,z),(x+.05,r*2.6,z)],.07)); T.put('rope',hoop(r*.98,.08,18),(x,r*.98,z))
def barn(T,pos,yaw,s,seed):
    q=At(T,pos,yaw); w,d,h=s*1.5,s*1.05,s*.62; rc=dye('red_cap','8e3f33'); wc=dye('wood','7d4a34')
    q('stone',stone((w+.4,.9,d+.4),seed,6,.3,.2),(0,.2,0)); n=int(w/.75)
    for z in(-1,1):
        for i in range(n): q('wood',block((w/n*.97,h,.18)),(-w/2+w/n*(i+.5),.5+h/2,z*d/2),tint=wc*(.85+.3*rnd_(i+seed)))
    m=int(d/.75)
    for x in(-1,1):
        for i in range(m): zz=-d/2+d/m*(i+.5); hh=h+(s*.50)*(1-abs(zz)/(d/2)); q('wood',block((.18,hh,d/m*.97)),(x*w/2,.5+hh/2,zz),tint=wc*(.85+.3*rnd_(i*3+seed)))
    roof(q,'field_wheat' if seed%2 else 'red_cap',w,d,.45+h,.5+h+s*.56,dye('field_wheat','a08048') if seed%2 else rc,.10,.45,.2,0,.25,8,seed)
    for a in(-1,1): q('wood_light',block((1.15,2.5,.12)),(a*.62,1.75,d/2+.16)); q('cream',rope([(a*.62-.45,.65,d/2+.26),(a*.62+.45,2.85,d/2+.26)],.07)); q('cream',rope([(a*.62+.45,.65,d/2+.26),(a*.62-.45,2.85,d/2+.26)],.07))
    q('window_light',block((.7,.7,.1),.5),(w*.33,1.9,d/2+.12)); q('window_light',plate(disc(.42),.10,.02),(w/2+.12,.5+h+.5,0),(0,90,0))
def rnd_(i): return (math.sin(i*127.1)*43758.5453)%1
def farm(T,x,z,yaw,seed):
    # house, barn, stacks, a cart and an apple tree around a yard
    R=rot(0,yaw,0); P=lambda a,b:V(x,0,z)+R@V(a,0,b)
    house(T,P(-6,-4),yaw+18,5.6,seed); barn(T,P(6.5,-4.5),yaw-14,6.2,seed); 
    for i,(a,b) in enumerate(((10,5),(12.5,3.0))): c=P(a,b); stack(T,c[0],c[2],1.35-.2*i,seed+i)
    cloudtree(T,P(-10.5,4),5.5,'tree_green',seed); cloudtree(T,P(0,-11),6.0,'tree_gold',seed+1); q=At(T,P(1.0,4.2),yaw+35); q('wood',block((1.5,.5,2.6)),(0,.95,0)); q('wood',block((.12,.6,2.6)),(-.72,1.3,0)); q('wood',block((.12,.6,2.6)),(.72,1.3,0)); q('field_wheat',ball(.9,(.75,.7,1.3),12,8),(0,1.3,0)); q('wood_dark',rope([(0,.8,1.2),(0,.35,3.2)],.07))
    for a in(-1,1): q('wood_dark',hoop(.55,.09,20),(a*.90,.60,0),(0,0,90)); [q('wood_dark',rope([(a*.9,.6,0),(a*.9,.6+.5*math.sin(g),.5*math.cos(g))],.05)) for g in np.arange(6)/6*TAU]
    fence(T,[P(-12,7.5),P(-3,8.8)],seed); fence(T,[P(4,9.2),P(13,7.5),P(14.5,-2)],seed+1)
def scarecrow(T,x,z,yaw):
    q=At(T,(x,0,z),yaw); q('wood_dark',rope([(0,0,0),(0,2.6,0)],.07)); q('wood_dark',rope([(-1.0,1.95,0),(1.0,2.0,0)],.055)); q('plum',lathe([(.55,.9),(.42,1.4),(.30,2.0),(.10,2.2)],10,14),(0,0,0)); q('field_wheat',ball(.24,seg=12,rings=8),(0,2.45,0)); q('plum_dark',lathe([(.50,2.58),(.22,2.62),(.16,2.95),(.02,3.45)],14,16),(0,0,0))
    for s in(-1,1): q('plum',rope([(s*.2,1.95,0),(s*.85,1.98,0)],lambda t:.13+.05*t)); q('field_wheat',rope([(s*.85,1.98,0),(s*1.12,1.95,0)],lambda t:.09*(1-t)+.01))
def curve(P,n): return spline([(P[i],0,P[i+1]) for i in range(0,len(P),2)],n)
RIVER=[470,-640,300,-430,170,-330,104,-275,48,-222,36,-160,58,-104,130,-62,300,-20,640,70]
def stacks(T,F,rng):
    # beside the wheat, wherever nobody drives
    k=0
    for x,z,w,d,yaw,m in F:
        if m!='field_wheat': continue
        a=math.radians(yaw)
        for u in(-.32,-.12,.2):
            u=u*w+rng.uniform(-1,1); v=d/2+3.4+rng.uniform(0,1.2); c=(x+u*math.cos(a)+v*math.sin(a),z-u*math.sin(a)+v*math.cos(a))
            if clear_of(*c,1.5) and min(math.hypot(c[0]-f[0],c[1]-f[1]) for f in FARMS)>13: stack(T,c[0],c[1],rng.uniform(1.15,1.5),k); k+=1
def shoreside(T):
    # boulders and reeds along the water, in groups
    rng=np.random.default_rng(31); n=0; W=G.WATER
    while n<150:
        a=rng.uniform(-.5,2.05); r=rng.uniform(100,330); x,z=math.sin(a)*r,-math.cos(a)*r; s=float(G.shore(np.array([x]),np.array([z]))[0])
        if not -2.2<s<2.0 or math.hypot(x-37,z+183)<19: continue
        n+=1
        if n%2:
            for i in range(rng.integers(1,5)):
                k=rng.uniform(.7,2.3)*(.55 if i else 1); T.put('stone' if (n+i)%3 else 'stone_light',stone((k*1.3,k*.85,k),n*7+i,4,.62,1.5),(x+rng.uniform(-2,2)*(i>0),k*.16,z+rng.uniform(-2,2)*(i>0)),(rng.uniform(-9,9),rng.uniform(0,360),rng.uniform(-9,9)),tint=rng.uniform(.75,1.05))
        else:
            for i in range(rng.integers(9,20)):
                p=V(x+rng.normal(0,1.3),0,z+rng.normal(0,1.3)); h=rng.uniform(1.3,2.7); l=V(rng.normal(0,.22),h,rng.normal(0,.22)); b=max(0,W-float(G.height(p[:1],p[2:])[0]))*.7
                T.put('field_green',rope([p,p+V(l[0]*.35,(h+b)*.55,l[2]*.35),p+l+V(0,b,0)],lambda t:.085*(1-t)+.02,4),tint=rng.uniform(.75,1.25))
                if i%4==0: T.put('leather',rope([p+l*V(.8,.86,.8)+V(0,b,0),p+l*V(1,1.04,1)+V(0,b,0)],.10),tint=.9)
def bridge(T):
    # three arches of hewn stone, wide enough for a cart, with lamps at both ends and above the piers
    q=At(T,(36.6,0,-183.3)); rng=np.random.default_rng(6); L=19.; deck=lambda x:1.75+2.7*(1-(x/L)**2); A=((-9.6,3.1),(0,4.1),(9.6,3.1)); y0=G.WATER-.5
    def free(x,y,pad=0): return all((x-c)**2+(max(y-y0,0))**2>(r+pad)**2 for c,r in A)
    for i in range(27):
        x=(i-13)/13*L; t=-math.degrees(math.atan(2.7*2*x/L**2)); 
        for z in(-1.6,0,1.6): q('stone_light',stone((1.52,.5,1.66),i*3+int(z*2),4,.3,.8),(x,deck(x)-.1,z),(0,0,t),tint=rng.uniform(.85,1.12))
        for s in(-1,1): q('stone',stone((1.5,.95,.5),i*5+s,4,.35,.8),(x,deck(x)+.5,s*2.45),(0,0,t),tint=rng.uniform(.85,1.12)); q('stone_light',stone((1.6,.22,.72),i*5+s+99,4,.45,.8),(x,deck(x)+1.06,s*2.45),(0,0,t),tint=rng.uniform(.9,1.1))
    for s in(-1,1):
        for j in range(8):
            y=-1.7+j*.72
            for i in range(-19,20):
                x=i*1.02+(.5 if j%2 else 0)
                if abs(x)>L or y+.3>deck(x) or not free(x,y,.55): continue
                q('stone' if (i+j*3)%5 else 'stone_dark',stone((1.0,.70,.7),i*17+j*5+s,4,.35,.9),(x,y,s*2.15),tint=rng.uniform(.80,1.12))
        for c,r in A:
            n=int(r*3.6)
            for i in range(n): a=(i+.5)/n*math.pi; q('stone_light',stone((.78,.86,.85),i+int(c)*9+s,4,.35,.8),(c+math.cos(a)*(r+.32),y0+math.sin(a)*(r+.32),s*2.2),(0,0,math.degrees(a)),tint=rng.uniform(.9,1.12))
        for x in(-4.9,4.9): q('stone_dark',lathe([(1.15,-2.6),(1.05,1.0),(.85,1.5),(.1,1.9)],10,16),(x,0,s*2.6),tint=lambda p:.85+.3*noise3(p*1.4,3)); 
        for x in(-L,-4.9,4.9,L): y=deck(x); q('stone',stone((.95,1.9,.85),int(x)+60,5,.35,.8),(x,y+.75,s*2.5)); q('iron',rope([(x,y+1.6,s*2.5),(x,y+2.35,s*2.5)],.06)); q('window_light',ball(.2,(1,1.25,1),10,7),(x,y+2.5,s*2.5)); q('iron',lathe([(.30,y+2.66),(.02,y+2.95)],0,10),(x,0,s*2.5))
    # the undersides of the arches
    for c,r in A: q('stone_dark',sheet(18,2,lambda u,v,c=c,r=r:V(c+math.cos(u*math.pi)*r,y0+math.sin(u*math.pi)*r,(v-.5)*4.3),(0,-1,0),True),tint=.9)
def land():
    T=Hero('valley_land'); T.reach=.9
    for i,f in enumerate(FIELDS): field(T,*f,i)
    rng=np.random.default_rng(4)
    stacks(T,FIELDS,rng); [farm(T,*f) for f in FARMS[:2]]; [scarecrow(T,FIELDS[k][0]+2,FIELDS[k][1]+1,a) for k,a in((2,30),(3,10),(5,-20))]; shoreside(T)
    before=ids(T)
    bridge(T)
    # the ruin on its hill, one light still on
    q=At(T,(178,0,-198));
    def ring(cx,cz,r0,r1,y0,y1,k,holes=()):
        rows=int((y1-y0)/1.25)
        for j in range(rows):
            t=j/rows; r=r0+(r1-r0)*t; m=int(TAU*r/2.1)
            for i in range(m):
                a=(i+.5*(j%2))/m*TAU; 
                if j>rows-5 and math.sin(a*1.0+.6)>.0+(rows-j)*.30-.55: continue
                q('stone' if (i*7+j*3)%5 else 'stone_dark',stone((TAU*r/m*.97,1.22,1.1),i+j*50+k,4,.35,.8),(cx+math.sin(a)*r,y0+1.25*(j+.5),cz+math.cos(a)*r),(0,math.degrees(a),0),tint=rng.uniform(.80,1.14))
    ring(-3,0,5.4,4.7,13,38,1); 
    for j in range(8):
        for i in range(8-max(0,j-4)*2): q('stone' if (i+j)%4 else 'stone_dark',stone((2.1,1.2,1.9),i+j*9+300,4,.35,.8),(2.6+i*2.05+(j%2)*1.0,14.0+j*1.22,2.0-.42*i*.0),(0,0,0),tint=rng.uniform(.8,1.14))
    q('window_light',plate([(-.75,0),(.75,0)]+[(.75*math.cos(a),1.8+.75*math.sin(a)) for a in np.linspace(0,math.pi,12)],.4,.05),(-4,26,5.0),(0,-8,0)); 
    for k in range(9): a=k*.5+.4; q('tree_green',ball(.9,(1.4,.7,1),9,6),(-3+math.sin(a)*5.3,15+k*1.9,math.cos(a)*5.3),(0,math.degrees(a),0),tint=.75)
    fixed=ids(T)-before
    for a,b in((9,5.5),(12,7),(6,8),(-9,7),(14.5,-1)): q('stone',stone((2.0,1.3,1.6),int(a*3+b),4,.5,1.2),(a,.3,b),(10,a*40,8))
    cloudtree(T,(187,0,-191),7,'tree_rust',7)
    # the mill: plaster tower, gallery, a cap like an onion
    q=At(T,(-92,0,-168)); wc=dye('cream','ded0ae'); q('stone',lathe([(5.4,0),(5.3,1.2),(5.0,2.2),(4.7,2.4),(0,2.4)],16,28,lambda v,g:v*(1+.02*np.sin(g*9+v[:,1]*4))[:,None])); q('cream',lathe([(4.7,2.3),(4.3,4.5),(3.75,8),(3.3,11),(3.1,13),(0,13)],30,32),tint=lambda p:np.outer(.88+.22*noise3(p*V(.9,.5,.9),4),wc)); q('wood_dark',hoop(3.25,.22,32),(0,12.8,0)); q('red_cap',lathe([(3.65,12.75),(3.75,13.3),(3.5,14.5),(2.7,15.9),(1.5,17.0),(.5,17.7),(.12,18.6),(.02,18.7)],34,28,lambda v,g:v*(1+.018*np.cos(g*14))[:,None]*V(1,0,1)+v*V(0,1,0)),tint=dye('red_cap','9a4638')); q('brass',ball(.26,seg=12,rings=8),(0,18.8,0))
    q('wood',lathe([(4.1,4.55),(5.9,4.5),(5.95,4.7),(4.1,4.75)],0,36)); q('wood_light',hoop(5.7,.10,40),(0,5.75,0))
    for i in range(18): a=i/18*TAU; q('wood_light',rope([(math.sin(a)*5.7,4.6,math.cos(a)*5.7),(math.sin(a)*5.7,5.75,math.cos(a)*5.7)],.08)); 
    for i in range(9): a=(i+.5)/9*TAU; q('wood_dark',rope([(math.sin(a)*4.5,2.9,math.cos(a)*4.5),(math.sin(a)*5.6,4.5,math.cos(a)*5.6)],.13))
    q('wood',plate([(-.85,0),(.85,0)]+[(.85*math.cos(a),1.9+.85*math.sin(a)) for a in np.linspace(0,math.pi,14)],.2,.03),(0,.5,4.95)); q('stone_light',stone((2.4,.4,1.4),3,5,.4),(0,.2,5.9))
    window(q,0,7.9,3.80,.9,1.2); window(q,3.75,7.4,.0,.8,1.1,(0,90,0)); window(q,-3.75,7.4,0,.8,1.1,(0,-90,0)); window(q,0,10.9,3.40,.7,.8); q('wood_dark',rope([(0,13.2,2.0),(0,13.2,4.6)],.34))
    for i in range(4): q('cream',lathe([(0,0),(.42,.05),(.48,.4),(.36,.8),(.14,.95),(.2,1.05),(0,1.05)],14,12),(3.4+i*.5,0 if i<3 else .6,5.6-.5*(i%2)),tint=(.95,.85,.7))
    drape(T,fixed); place('room/valley','Land','valley_land')
    S=Hero('mill_sails',group='sails'); q=At(S,(0,0,0)); q('wood_dark',ball(.75,seg=16,rings=10)); q('brass',ball(.34,seg=12,rings=8),(0,0,.62))
    for i in range(4):
        g=i*90+17; w=At(S,(0,0,0)); R=rot(0,0,g)
        def p(m,a,b,c,rad,t=None,R=R): S.put(m,rope([R@V(*a),R@V(*b)],rad),tint=t)
        p('wood_dark',(0,0,0),(0,10.2,0),0,.17)
        for k in range(9): y=2.2+k*.95; p('wood_light',(-.25,y,.05),(2.15,y,.05),0,.055)
        p('wood_light',(2.12,2.1,.05),(2.12,9.9,.05),0,.075); p('wood_light',(1.05,2.1,.05),(1.05,9.9,.05),0,.05)
        S.put('cream',sheet(8,20,lambda u,v,R=R:R@V(.12+1.95*u,2.4+7.3*v-.25*math.sin(u*math.pi),.12+.30*math.sin(u*math.pi)*(.75+.25*math.sin(v*math.pi*4))),R@V(0,0,1),True),tint=lambda p:.86+.24*noise3(p*1.2,i))
    place('room/valley','Mill/Sails','mill_sails')
    B=Hero('valley_boat',group='boat'); q=At(B,(0,.3,0)); hull=lambda u,v:V(1.15*math.sin((v-.5)*math.pi)*math.sin(min(max(u,.0),1)*math.pi)**.55*1.0,-.35+.95*abs(v-.5)**1.6*2.2+.35*(2*u-1)**2,(u-.5)*5.8); q('wood',sheet(22,12,hull,(0,-1,0),True)); 
    for v in(0,1): q('wood_light',rope([hull(u,v) for u in np.linspace(0,1,20)],.075))
    q('wood_dark',rope([(0,-.2,.6),(0,5.4,.5)],.09)); q('cream',sheet(12,14,lambda u,v:V(.55*math.sin(u*math.pi)*math.sin(v*math.pi*.9),.9+4.1*v,.55-(.1+2.4*(1-v))*u),(1,0,0),True)); q('amber',plate([(0,0),(.9,.2),(0,.45)],.03,.005),(0,5.0,.5),(0,90,0)); q('wood',block((1.6,.1,.4)),(0,.15,-1.4)); place('room/valley','Boat','valley_boat',stay=True)
    C=Hero('valley_none',group='none'); C.put('stone_dark',ball(.05,seg=6,rings=4),(-60,17,-205)); place('room/valley','Chimneys','valley_none')
def balloon():
    B=Hero('balloon',group='balloon'); B.reach=1.0; prof=[(0,9.3),(1.6,9.18),(3.7,8.4),(5.6,6.7),(6.9,4.2),(7.35,1.6),(6.95,-1.2),(5.75,-4.1),(4.0,-6.9),(2.35,-8.9),(1.75,-9.6)]; P=spline([(r,y,0) for r,y in prof],44); n=16; S=10
    for k in range(n):
        rows=[]; mat='balloon_glow' if k%2 else 'balloon_cream'
        for r,y,_ in P:
            r=max(r,.001); a=(k+np.linspace(0,1,S+1))/n*TAU; puff=1+.042*np.sin(np.linspace(0,1,S+1)*math.pi)*sm(.2,2.5,r); rows.append(np.stack([np.sin(a)*r*puff,np.full(S+1,y),np.cos(a)*r*puff],1))
        R=np.array(rows); B.put(mat,sheet(len(R)-1,S,lambda u,v:R[round(u*(len(R)-1)),round(v*S)],(math.sin((k+.5)/n*TAU),0,math.cos((k+.5)/n*TAU))),tint=lambda p:.80+.30*sm(-9,8,p[:,1])+.10*noise3(p*.6,k))
    at=lambda a,y,o=.12:(lambda r:V(math.sin(a)*(r+o),y,math.cos(a)*(r+o)))(np.interp(-y,-P[:,1],P[:,0]))
    for k in range(n): a=k/n*TAU; B.put('amber',rope([at(a,y,.02) for y in P[2:,1]],.055))
    for y0,w in((1.9,.62),(-3.4,.42)): # painted bands of cloth that follow the bulges
        def band(u,v,y0=y0,w=w): f=(u*n)%1; y=y0+(v-.5)*2*w; r=np.interp(-y,-P[:,1],P[:,0])*(1+.042*math.sin(f*math.pi))+.05+.05*math.sin(v*math.pi); return V(math.sin(u*TAU)*r,y,math.cos(u*TAU)*r)
        B.put('plum',sheet(160,5,band,(0,0,1),True)); [B.put('amber',rope([band(u,v) for u in np.linspace(0,1,161)],.085)) for v in(0,1)]
    for k in range(8):
        a=(k+.5)/8*TAU; c=at(a,4.9,.32); nrm=unit(V(math.sin(a),.50,math.cos(a))); R=np.stack([V(math.cos(a),0,-math.sin(a)),np.cross(nrm,V(math.cos(a),0,-math.sin(a))),nrm],1); B.put('amber',plate(crescent(.95) if k%2 else star(1.0,5,.42),.10,.03),c,R)
    B.put('plum',shell([(1.80,-9.5),(1.95,-10.2),(1.88,-10.2),(1.74,-9.5),(1.80,-9.5)],0,48,lambda v,g:v+V(0,1,0)*(.16*np.abs(np.sin(g*8))*sm(-9.9,-10.2,v[:,1]))[:,None])); B.put('amber',hoop(1.80,.07,40),(0,-9.55,0))
    # basket: woven, with a padded rim, sandbags, and somebody's lunch
    def weave(v,g): r=np.hypot(v[:,0],v[:,2]); k=1+.028*np.sin(g*20+np.floor((v[:,1]+20)/.17)*math.pi)*sm(.4,.9,r); c=np.abs(np.sin(g*2))**4*.0; return np.stack([v[:,0]*k,v[:,1],v[:,2]*k],1)
    B.put('leather',lathe([(0,-14.6),(1.0,-14.6),(1.16,-14.5)]+[(1.16+.16*t+.012*(i%2),-14.5+1.75*t) for i,t in enumerate(np.linspace(0,1,24))]+[(1.22,-12.75),(1.05,-14.35),(0,-14.35)],0,60,weave),tint=lambda p:.85+.35*noise3(p*V(7,3,7),1)); B.put('plum',hoop(1.32,.14,48),(0,-12.72,0)); B.put('wood_dark',hoop(1.18,.07,40),(0,-14.5,0))
    for k in range(8): a=k/8*TAU; B.put('rope',rope([(math.sin(a)*1.28,-12.7,math.cos(a)*1.28),(math.sin(a)*1.5,-11.2,math.cos(a)*1.5),(math.sin(a)*1.78,-9.6,math.cos(a)*1.78)],.035,6))
    for k in range(6): a=(k+.5)/6*TAU; B.put('sage',lathe([(0,0),(.17,.03),(.20,.25),(.12,.42),(.06,.46),(.10,.52),(0,.52)],12,12),(math.sin(a)*1.48,-13.75,math.cos(a)*1.48)); B.put('rope',rope([(math.sin(a)*1.46,-13.25,math.cos(a)*1.46),(math.sin(a)*1.36,-12.7,math.cos(a)*1.36)],.025))
    B.put('copper',lathe([(0,0),(.26,.0),(.30,.2),(.20,.42),(.24,.52),(.18,.52),(.14,.2),(0,.2)],14,18),(0,-11.6,0)); [B.put('iron',rope([(s*.25,-11.55,0),(s*1.30,-12.65,0)],.04)) for s in(-1,1)]
    # the traveler, in a cap and a long scarf
    B.put('slate',lathe([(0,-14.2),(.36,-14.1),(.38,-13.2),(.26,-12.6),(.12,-12.45),(0,-12.45)],16,16),(.35,0,.25)); B.put('skin',ball(.24,seg=16,rings=10),(.35,-12.22,.25)); B.put('leather',lathe([(.27,0),(.25,.10),(.16,.22),(0,.26)],10,16),(.35,-12.18,.25)); B.put('red_cap',hoop(.17,.08,16),(.35,-12.46,.25)); B.put('red_cap',rope([(.35,-12.45,.05),(.2,-12.5,-.6),(.35,-12.55,-1.2),(.15,-12.35,-1.9)],.07,12)); B.put('slate',rope([(.60,-12.75,.30),(.90,-12.55,.50),(1.20,-12.55,.55)],.09,6))
    place('room/valley','Balloon/Model','balloon')
def bird():
    # flies toward -Z; the shader lifts whatever is far from the middle. Wings and tail are closed sheets whose hem is
    # cut into feathers: single quills lay too far apart, and most of them were gone after slim.py
    B=Hero('valley_bird'); body=join(.03,ell((0,0,.02),(.075,.07,.26)),ell((0,.03,-.22),(.058,.055,.075)),cap((0,.0,.22),(0,.005,.42),.045,.03)); q=skin(lambda p:body(p),(-.12,-.1,-.36),(.12,.13,.48),.018); G=lin('4a4658')/FE_; W=lin('b9b2b8')/FE_
    B.put('feather',q,tint=lambda p:mix(G,W,sm(.0,-.05,p[:,1]))); B.put('amber',lathe([(0,.10),(.012,.04),(.022,0),(0,0)],10,12),(0,.03,-.285),(-90,0,0))
    def vane(N,root,way,L,deep,shade,under,lift=0.,nv=6):
        # N feathers side by side: root(u), way(u) and length L(u) along the hem, deep(u) how far they part at the tips
        nu=N*6; k=lambda u:abs(2*((u*N)%1)-1) if u<1 else 1.
        def at(u,v): l=L(u)*v; return root(u)+way(u)*l*(1-deep(u)*k(u)**2)+V(0,lift+.010*(1-k(u))*v-.16*l*v,0)
        p=sheet(nu,nv,at,(0,1,0),True); n=len(p.v)//2; p.v=p.v+p.n*.004
        C=np.array([(.80+.30*(1-k(i/nu)))*(1.08 if int(i/6)%2 else .92)*(1-.25*(j/nv)**3) for i in range(nu+1) for j in range(nv+1)])
        top=np.outer(C*shade,G); below=mix(G,W,under)[None]*C[:,None]*np.ones((1,3)); B.put('feather',p,tint=np.concatenate([top,below])); assert n==len(C)
    for s in(-1,1):
        arm=lambda u,s=s:V(s*(.03+.68*u),.018+.02*math.sin(u*math.pi),-.06-.13*math.sin(min(u/.42,1)*math.pi/2)+.19*max((u-.42)/.58,0)**1.5)
        fan=lambda u,s=s:V(s*math.sin(math.radians(3+70*u**1.9)),0,math.cos(math.radians(3+70*u**1.9)))
        vane(13,arm,fan,lambda u:.33+.06*math.sin(u*math.pi)-.02*u,lambda u:.10+.40*float(sm(.50,1,u)),1.,.35)
        vane(10,arm,fan,lambda u:.17-.05*u,lambda u:.22,1.45,.55,.011,3)
        B.put('feather',rope([arm(u) for u in np.linspace(0,1,24)],lambda t:.030-.020*t),tint=G*1.2)
    vane(7,lambda u:V((u-.5)*.05,.006,.33),lambda u:V(math.sin((u-.5)*1.25),0,math.cos((u-.5)*1.25)),lambda u:.33-.05*math.sin(u*math.pi),lambda u:.22,1.05,.3)
FE_=V(.1470,.1470,.2140)
def south():
    # the land behind the tower, which used to be missing: farms, a second wood, hills, and mountains all the way around
    T=Hero('valley_south'); T.reach=.9
    for i,f in enumerate(SOUTH): field(T,*f,i+30)
    [farm(T,*f) for f in FARMS[2:]]; [scarecrow(T,SOUTH[k][0]+2,SOUTH[k][1]-1,a) for k,a in((0,190),(4,160))]; rng=np.random.default_rng(12); stacks(T,SOUTH,rng)
    # a standing circle on one of them, and a watch tower that nobody watches
    x,z,r,h,_=HILLS[1]
    for i in range(9): a=i/9*TAU; T.put('stone_light',stone((1.6,4.2+1.2*rnd_(i),1.1),i+90,5,.35,1.3),(x+math.sin(a)*9,1.2,z+math.cos(a)*9),(rng.uniform(-6,6),math.degrees(a),rng.uniform(-8,8)))
    x,z,r,h,_=HILLS[3]; q=At(T,(x,-.5,z)); q('stone',lathe([(3.2,0),(2.9,2),(2.6,9),(2.9,9.6),(3.1,10.4),(0,10.4)],20,24),tint=lambda p:.8+.35*noise3(p*V(1.2,2,1.2),6)); q('plum',lathe([(3.7,10.2),(2.2,12.2),(1.0,14.6),(.05,17)],18,20)); window(q,0,8.0,2.72,.8,1.2); q('amber',plate([(0,0),(1.8,.4),(0,.8)],.05,.01),(0,16.8,0)); q('wood_dark',rope([(0,16.5,0),(0,18,0)],.06))
    drape(T)
    N=Hero('mountains_south',group='mtss'); F=Hero('mountains_south_far',group='mtsf'); Sn=Hero('mountains_south_snow',group='mtsn'); rng=np.random.default_rng(77); import make_room_parts as mr
    for i in range(15): a=math.radians(112+136*i/14+rng.uniform(-3,3)); d=rng.uniform(400,500); r=rng.uniform(75,120); mr.peak(N,Sn,'mountain',math.sin(a)*d,-math.cos(a)*d,r,r*rng.uniform(1.0,1.3),i+100,r>92)
    for i in range(13): a=math.radians(108+144*i/12+rng.uniform(-4,4)); d=rng.uniform(610,700); r=rng.uniform(130,190); mr.peak(F,Sn,'mountain_far',math.sin(a)*d,-math.cos(a)*d,r,r*rng.uniform(1.05,1.35),i+200,True)
HILLS=[(120,230,70,22,1.),(-150,200,60,20,2.),(-210,60,60,16,3.),(230,40,64,22,4.),(-20,300,80,26,5.)]
if __name__=='__main__':
    for n in('village','land','balloon','bird','south'):
        if not WHO or n in WHO: globals()[n]()
    finish('valley')
