# The shape of the land around the tower: one height for every place, which everything outside stands on (04 in TECHNICAL.md).
# x to the east, z to the south, meters above the valley floor (70 m below the room). Only numpy, so Blender and any Python can use it.
#   height(x,z)   the ground             shore(x,z)   meters from the water's edge, below zero in the water
#   road(x,z)     meters from the middle of the nearest road              flow(x,z)   where the water runs
# After any change: bash dev/land.sh, which also puts trees, chimneys, islands and shadows onto it.
import os,re,math
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)); _S=open(os.path.join(D,'make_valley.py'),encoding='utf8').read()
def _of(n): return eval(re.search(r'^%s=(.*)$'%n,_S,re.M)[1])
SOUTH_FIELDS=_of('SOUTH'); FIELDS=_of('FIELDS')+SOUTH_FIELDS; HILLS=_of('HILLS'); FARMS=_of('FARMS')
WATER=.22                                   # height of river and lake
VILLAGE=(-45.,-190.,15.); RUIN=(178.,-198.,13.4); MILL=(-92.,-168.); TOWER=19.
RIVER=[(470,-640),(300,-430),(170,-330),(104,-275),(48,-222),(36,-160),(58,-104),(130,-62),(300,-20),(640,70)]
LAKE=(154.,-262.,70.,38.)
ROADS=[ # the way from the tower to the village, in bends up its hill
 [(2,13),(-14,17),(-29,9),(-38,-9),(-42,-30),(-52,-52),(-62,-72),(-67,-92),(-66,-110),(-63,-126),(-46,-133),(-28,-138),(-22,-148),(-31,-156),(-41,-161)],
 [(-19,-181),(-10,-186),(-3,-195),(4,-203),(12,-201),(16,-191),(19,-183.3)], [(54,-183.3),(80,-189),(112,-193),(140,-187),(163,-191),(174,-190)],
 [(-64,-189),(-76,-188),(-83,-178),(-83,-164),(-90,-157),(-98,-149)], [(-90,-156),(-80,-149),(-71,-140),(-63,-126)],
 [(-27,-108),(-36,-96),(-48,-92),(-67,-91)],
 [(-38,-9),(-55,2),(-66,24),(-68,50),(-62,78),(-40,112),(0,140),(8,170),(30,210),(20,270),(-30,350)], [(-40,112),(-62,118),(-76,118)], [(8,168),(16,172)],
 [(0,140),(26,129),(60,127),(76,124)], [(76,124),(94,112),(114,104),(130,92),(138,86)] ]
PATHS=[([(x-45,z-190) for x,z in P],w) for P,w in(([(4,29),(4.5,17),(4,8),(1.2,1.5),(1,-1)],1.1),([(1.2,2),(9,4),(17,3),(26,9)],.9),([(2,2),(-5,1.5),(-13,2),(-19,1)],.9),([(-13,2),(-16,-5),(-13,-9)],.7),([(4,1),(7,-6),(14,-9),(13,-15)],.7),([(4,-1),(2,-14),(-1,-20)],.8))] # in the village: painted only
def sm(a,b,x): t=np.clip((np.asarray(x,float)-a)/(b-a),0,1); return t*t*(3-2*t)
def spline(P,step=2.5):
    P=np.array(P,float); Q=np.concatenate([2*P[:1]-P[1:2],P,2*P[-1:]-P[-2:-1]]); o=[]
    for k in range(len(P)-1):
        a,b,c,d=Q[k:k+4]; n=max(2,int(np.linalg.norm(c-b)/step))
        for f in np.arange(n)/n: o.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return np.array(o+[P[-1]])
def near(x,z,L,cap=1e9):
    # distance to a line of points, how far along it (as an index), and the side
    p=np.stack([np.ravel(x),np.ravel(z)],1).astype(float); best=np.full(len(p),float(cap)); at=np.zeros(len(p)); side=np.zeros(len(p)); lo,hi=L.min(0)-min(cap,1e6),L.max(0)+min(cap,1e6)
    use=np.where(((p>=lo)&(p<=hi)).all(1))[0]
    for c in range(0,len(use),20000):
        u=use[c:c+20000]; q=p[u][:,None]; a=L[None,:-1]; d=(L[1:]-L[:-1])[None]; t=np.clip(((q-a)*d).sum(2)/(d*d).sum(2),0,1); r=q-a-d*t[...,None]; e=(r*r).sum(2); k=e.argmin(1); i=np.arange(len(u)); m=np.sqrt(e[i,k]); ok=m<best[u]
        best[u[ok]]=m[ok]; at[u[ok]]=(k+t[i,k])[ok]; side[u[ok]]=(d[0,k,0]*r[i,k,1]-d[0,k,1]*r[i,k,0])[ok]
    s=np.shape(x); return best.reshape(s),at.reshape(s),side.reshape(s)
def _hash(i,j,s): v=np.sin(i*127.1+j*311.7+s*74.7)*43758.5453; return v-np.floor(v)
def noise(x,z,size,s=0):
    x,z=np.asarray(x,float)/size+s*17.3,np.asarray(z,float)/size-s*9.1; i,j=np.floor(x),np.floor(z); u,v=x-i,z-j; u,v=u*u*u*(u*(u*6-15)+10),v*v*v*(v*(v*6-15)+10)
    return (_hash(i,j,s)*(1-u)+_hash(i+1,j,s)*u)*(1-v)+(_hash(i,j+1,s)*(1-u)+_hash(i+1,j+1,s)*u)*v
_R=spline(RIVER,6.); _W=[spline(r) for r in ROADS]
def shore(x,z):
    x,z=np.asarray(x,float),np.asarray(z,float); d,at,_=near(x,z,_R); wide=13.5+3.2*np.sin(at*.23)+1.6*np.sin(at*.61+1); wide=wide-3.0*np.exp(-((x-36)**2+(z+183)**2)/900)
    q=np.hypot((x-LAKE[0])/LAKE[2],(z-LAKE[1])/LAKE[3]); lake=(q-1)*LAKE[3]*1.15; a=d-wide; h=np.clip(.5+.5*(lake-a)/16,0,1); s=lake*(1-h)+a*h-16*h*(1-h)
    return s+(noise(x,z,17,3)-.5)*5.0+(noise(x,z,6,4)-.5)*1.8
def flow(x,z):
    _,at,_=near(x,z,_R); k=np.clip(at.astype(int),0,len(_R)-2); d=(_R[1:]-_R[:-1])[k]; return d/np.linalg.norm(d,axis=-1,keepdims=True)
def _land(x,z):
    x,z=np.asarray(x,float),np.asarray(z,float); r=np.hypot(x,z); far=sm(210,430,r)
    h=2.0+(noise(x,z,96,1)*7.5+noise(x,z,41,2)*2.6-2.0)*(1+1.5*far)+noise(x,z,15,5)*.5+sm(320,540,r)*16
    for hx,hz,hr,hh,s in HILLS:
        g=np.arctan2(x-hx,z-hz); d=np.hypot(x-hx,z-hz)/(hr*(1+.10*np.sin(g*2+s)+.05*np.sin(g*5+s))); h=h*(1-.6*sm(1,.3,d))+hh*sm(1.08,.05,d)
    def mound(h,x0,z0,top,flat,foot,waves):
        g=np.arctan2(x-x0,z-z0); d=np.hypot(x-x0,z-z0); f=foot*(1+waves*(np.sin(g*3+1)+.6*np.sin(g*5+2.4))); t=np.clip((d-flat)/(f-flat),0,1); k=1-(1-(1-t)**1.7)**1.15; return h*(1-k)+top*k
    h=mound(h,0,0,TOWER,20,66,.06); h=mound(h,VILLAGE[0],VILLAGE[1],VILLAGE[2],31,63,.055); return mound(h,RUIN[0],RUIN[1],RUIN[2],13,42,.05)
def _wet(h,x,z):
    # lowland along the water, a beach, and a bed below it
    s=shore(x,z); low=WATER+1.5+.6*noise(x,z,23,6); k=sm(4,46,s); h=low*(1-k)+h*k; h=np.where(s<9,WATER+(h-WATER)*sm(-1.5,9,s)+np.minimum(s,0)*0,h); return np.where(s<0,WATER-2.6*(1-np.exp(s/4.5)),np.maximum(h,WATER+.02+.05*np.maximum(s,0))),s
PADS=[]             # x, z, radius that is level, where it ends, height
def _pads(h,x,z):
    for px,pz,a,b,y in PADS: k=1-sm(a,b,np.hypot(x-px,z-pz)); h=h*(1-k)+y*k
    return h
def _raw(x,z): h,_=_wet(_land(x,z),x,z); return h
for px,pz,a,b in [(f[0],f[1],14.5,26) for f in FARMS]+[(MILL[0],MILL[1],7,17)]+[(HILLS[1][0],HILLS[1][1],11,24),(HILLS[3][0],HILLS[3][1],5,14)]:
    g=np.linspace(0,math.tau,16)[:-1]; PADS.append((px,pz,a,b,float(_raw(px+np.sin(g)*a*.7,pz+np.cos(g)*a*.7).mean())))
def _profile(P):
    # a road does not follow every bump, and nowhere climbs more than it must
    y=_pads(_raw(P[:,0],P[:,1]),P[:,0],P[:,1]); a,b=y[0],y[-1]; n=len(y)
    for _ in range(60 if n>8 else 6): y[1:-1]=(y[:-2]+2*y[1:-1]+y[2:])/4; y[0],y[-1]=a,b
    return y
_Y=[_profile(P) for P in _W]
def road(x,z,cap=60.):
    d=np.full(np.shape(x),cap)
    for P in _W: d=np.minimum(d,near(x,z,P,cap)[0])
    return d
def height(x,z):
    x,z=np.asarray(x,float),np.asarray(z,float); h,s=_wet(_land(x,z),x,z); h=_pads(h,x,z); top=np.zeros(x.shape); sum_=np.zeros(x.shape); k_=np.zeros(x.shape)
    for P,y in zip(_W,_Y):
        d,at,_=near(x,z,P,14.); k=1-sm(2.2,11.,d); w=k**2+1e-9; top+=np.interp(at,np.arange(len(y)),y)*w*(d<14); sum_+=w*(d<14); k_=np.maximum(k_,k*(d<14))
    k_=k_*sm(-.5,3,s); return np.where(sum_>0,h*(1-k_)+top/np.maximum(sum_,1e-9)*k_,h)
def track(x,z,cap=12.):
    # meters from the edge of whatever is trodden: roads, and the paths of the village
    d=road(x,z,cap)-1.55
    for P,w in PATHS: d=np.minimum(d,near(x,z,spline(P,1.5),cap)[0]-w)
    return d
def slope(x,z,e=.8): return (height(x+e,z)-height(x-e,z))/(2*e),(height(x,z+e)-height(x,z-e))/(2*e)
def in_field(x,z,more=2.):
    o=np.zeros(np.shape(x),bool)
    for fx,fz,w,d,yaw,_ in FIELDS: a=math.radians(yaw); u=(x-fx)*math.cos(a)-(z-fz)*math.sin(a); v=(x-fx)*math.sin(a)+(z-fz)*math.cos(a); o|=(np.abs(u)<w/2+more)&(np.abs(v)<d/2+more)
    return o
def check():
    SHEDS=[(x+a*math.cos(math.radians(y))+b*math.sin(math.radians(y)),z-a*math.sin(math.radians(y))+b*math.cos(math.radians(y)),r) for x,z,y,_ in FARMS for a,b,r in((-6,-4,6),(6.5,-4.5,7.5))]
    bad=[]
    for i,(x,z,w,d,yaw,m) in enumerate(FIELDS):
        a=math.radians(yaw); U,V_=np.meshgrid(np.linspace(-w/2-2,w/2+2,14),np.linspace(-d/2-2,d/2+2,14)); X=x+U*math.cos(a)+V_*math.sin(a); Z=z-U*math.sin(a)+V_*math.cos(a); gx,gz=slope(X,Z); s=np.hypot(gx,gz)
        w=[n for n,b in (('road',road(X,Z).min()<1.8),('water',shore(X,Z).min()<4),('steep %.2f'%s.max(),s.max()>.42),('farm',min(np.hypot(X-px,Z-pz).min()-r for px,pz,r in SHEDS)<0)) if b]
        for j,o in enumerate(FIELDS):
            if j>i:
                b=math.radians(o[4]); u=(X-o[0])*math.cos(b)-(Z-o[1])*math.sin(b); v=(X-o[0])*math.sin(b)+(Z-o[1])*math.cos(b)
                if ((abs(u)<o[2]/2+.5)&(abs(v)<o[3]/2+.5)).any(): w.append('field %d'%j)
        if w: bad.append((i,FIELDS[i][:2],w))
    for P,y in zip(_W,_Y): g=np.abs(np.diff(y))/np.linalg.norm(np.diff(P,axis=0),axis=1); print('road',P[0].round(),P[-1].round(),'steepest %.2f'%g.max(),'water %.1f'%shore(P[:,0],P[:,1]).min())
    print('PADS',[tuple(np.round(p,1)) for p in PADS]); print('FIELDS IN THE WAY',bad)
if __name__=='__main__': check()
