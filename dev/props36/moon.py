# The moon as a real globe (10 in TECHNICAL.md). Only numpy:  bash dev/moon.sh
#   craters by the thousand, old worn ones first, then seas of lava that drown them, then young ones with sharp rims and rays.
#   Every point also knows how high its horizon stands toward both sides, so rims and peaks throw true shadows at every phase.
# Writes out_slim/moon_paint.bin (light, sea, warmth of the ground) and moon_relief.bin (slope x, slope y, horizon to the right and to the left).
# x to the right, y up, z toward whoever looks; the sun goes around the y axis. Heights are parts of the moon's radius.
import os,math
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)); O=os.path.join(D,'out_slim'); N=2048; EDGE=1.01
rng=np.random.default_rng(12)
def sm(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def lean(x,y): return .94*x-.34*y,.34*x+.94*y                                        # the face leans, as climate/moon.gdshaderinc does
g=((np.arange(N)+.5)/N*2-1)*EDGE; X,Y=np.meshgrid(g.astype('f4'),-g.astype('f4')); R2=X*X+Y*Y; IN=R2<1; k=np.where(IN,1,1/np.sqrt(np.maximum(R2,1e-6))); PX,PY=X*k,Y*k; PZ=np.sqrt(np.maximum(1-PX*PX-PY*PY,0))
def h3(i,j,k,s): v=np.sin(i*127.1+j*311.7+k*74.7+s*19.19)*43758.5453; return v-np.floor(v)
def noise(x,y,z,s=0):
    x,y,z=[np.asarray(a,'f8') for a in(x,y,z)]; i,j,k=np.floor(x),np.floor(y),np.floor(z); u,v,w=x-i,y-j,z-k; u,v,w=[a*a*(3-2*a) for a in(u,v,w)]; o=0
    for a in(0,1):
        for b in(0,1):
            for c in(0,1): o=o+h3(i+a,j+b,k+c,s)*(u if a else 1-u)*(v if b else 1-v)*(w if c else 1-w)
    return o.astype('f4')
def fbm(f,n,s):
    o=0;a=.5;t=0
    for i in range(n): o=o+a*noise(PX*f,PY*f,PZ*f,s+i); t+=a; a*=.5; f*=2.1
    return o/t
H=((fbm(2.2,3,1)-.5)*.020+(fbm(9,3,5)-.5)*.010).astype('f4'); LIGHT=np.full((N,N),.5,'f4')
def patch(c,r):
    # the part of the picture within r (in radians) of a place, and how far each point is, in radians
    e=min(r*1.02,1.); q=lambda v:int((v/EDGE*.5+.5)*N); a=slice(max(q(c[0]-e),0),min(q(c[0]+e)+2,N)); b=slice(max(q(-c[1]-e),0),min(q(-c[1]+e)+2,N))
    if a.stop-a.start<2 or b.stop-b.start<2: return None
    d=PX[b,a]*c[0]+PY[b,a]*c[1]+PZ[b,a]*c[2]; return (b,a),np.arccos(np.clip(d,-1,1))
def around(p,c):
    # compass angle of every point of a patch, seen from the middle of the crater
    u=np.cross([0,1,0],c); u/=np.linalg.norm(u)+1e-9; v=np.cross(c,u); return np.arctan2(PX[p]*v[0]+PY[p]*v[1]+PZ[p]*v[2],PX[p]*u[0]+PY[p]*u[1]+PZ[p]*u[2])
def crater(c,r,fresh=.5,bright=0.,rays=0.,floor=None):
    # fresh: 1 sharp, 0 worn down to a dimple
    global H
    got=patch(c,r*2.6)
    if got is None: return
    p,d=got; lot=rng.uniform(0,99); x=d/r; big=sm(.022,.07,r)
    if r>.012: t=around(p,c); x=x*(1+(.030+.05*big)*(noise(np.cos(t)*2.3+lot,np.sin(t)*2.3,lot*.7,3)-.5)*2+.018*np.sin(t*rng.integers(5,9)+lot)*big)     # never quite round
    deep=r*(.20*(1-big)+.075*big)*(.30+.70*fresh); rim=deep*.30*(.4+.6*fresh); flat=.42*big+.10
    bowl=-deep*(1-sm(flat,1.,x)**(1.1-.3*big)); inside=np.where(x<1,bowl+rim*sm(.55,1,x),0); outer=np.where(x>=1,rim*np.maximum(1-(x-1)/1.5,0)**2.6,0); y=inside+outer
    if big>.25 and fresh>.35:
        y=y+np.where(x<1,deep*.10*np.sin((x-.5)*26)*sm(.52,.62,x)*sm(1.,.9,x)*big,0)                                                                    # terraces, and a peak in the middle
        a=rng.uniform(0,6.3); q=np.hypot(x*np.cos(t-a)*1.5+.03,x*np.sin(t-a)); y=y+deep*.62*big*np.maximum(1-q/.20,0)**1.3*(.7+.6*noise(PX[p]/r*7,PY[p]/r*7,lot,4))
    keep=np.where(x<1,1-.88*fresh*sm(1.02,.75,x),1.)                                                                                                    # wipes out what was there
    m=H[p][x<1.15]; level=m.mean() if m.size else 0; H[p]=(level+(H[p]-level)*keep+y).astype('f4')
    if bright: LIGHT[p]+=(bright*(sm(1.9,.5,x)*.7+.3*sm(1.25,.95,x)*sm(.7,.95,x))).astype('f4')
    if floor is not None: LIGHT[p]+=(floor*sm(.72,.55,x)).astype('f4')
    if rays:
        (p,d)=patch(c,min(rays,1.5)); t=around(p,c); x=d/r; s=noise(np.cos(t)*4.2+lot,np.sin(t)*4.2,1.5,6)*.40+noise(np.cos(t)*19+lot,np.sin(t)*19,4.5,7)*.60; s=sm(.50,.72,s+.10*(noise(PX[p]*14,PY[p]*14,lot,8)-.5))
        LIGHT[p]+=(.30*s*sm(rays,rays*.15,d)*sm(.9,1.6,x)+.16*sm(4.2,1.,x)).astype('f4')
def anywhere():
    while True:
        v=rng.normal(size=3); v/=np.linalg.norm(v)
        if v[2]>-.02: return v
def at(x,y): x,y=lean(x,y); return np.array([x,y,math.sqrt(max(1-x*x-y*y,0))])
# the old highlands, full of craters
for r in sorted(.011*(1-rng.uniform(0,.985,5200))**(-.56),reverse=True): crater(anywhere(),min(r,.105),rng.uniform(.10,.62)*(1 if r<.05 else .8))
# seas: basins that filled up. The same places as ever
SEAS=[(-.38,.34,.33,1.),(.10,.42,.24,.9),(.40,.16,.22,1.),(.52,-.14,.15,.8),(-.52,-.10,.27,.8),(-.20,-.30,.20,.7),(.70,.30,.09,1.)]; W=[(noise(PX*a+3,PY*a,PZ*a,s)-.5)*b+(noise(PX*a*2.7,PY*a*2.7,PZ*a*2.7,s+2)-.5)*b*.55+(noise(PX*a*7,PY*a*7,PZ*a*7,s+4)-.5)*b*.25 for a,b,s in((3.4,.34,21),(3.4,.34,41))]
near=np.full((N,N),9.,'f4'); shore=np.full((N,N),9.,'f4')
for x,y,r,much in SEAS:
    c=at(x,y); d=np.arccos(np.clip(PX*c[0]+PY*c[1]+PZ*c[2]+0,-1,1)); r=math.asin(min(r,.99))*1.06; shore=np.minimum(shore,(d+W[0]*r*1.7-r)/1.); near=np.minimum(near,np.abs(d-r*1.10)/r+0*d)
ragged=shore+(H-H.mean())*5.; SEA=sm(.022,-.022,ragged); wrinkle=np.maximum(.10-np.abs(fbm(5.5,2,61)-.5)*1.0,0)*10
crag=fbm(26,4,70); H=(H+sm(.13,.0,np.abs(shore-.045))*(1-SEA)*.030*sm(.40,.72,crag)*(.4+.9*noise(PX*4,PY*4,PZ*4,77))).astype('f4')                             # mountains along the coasts
level=-.012+(fbm(1.5,2,80)-.5)*.004; H=(H*(1-SEA)+SEA*(level+(H-H.mean())*.055+.0016*wrinkle*sm(-.02,-.06,shore))).astype('f4')
# rilles, and the wall that is much too straight
def line(P,wide,deep,step=0.):
    global H
    for a,b in zip(P[:-1],P[1:]):
        a,b=np.array(a),np.array(b); n=np.cross(a,b); n/=np.linalg.norm(n); m=(a+b)/np.linalg.norm(a+b); L=math.acos(np.clip(a@b,-1,1)); p,_=patch(m,L*.5+wide*8); off=PX[p]*n[0]+PY[p]*n[1]+PZ[p]*n[2]; u=np.cross(n,m); al=PX[p]*u[0]+PY[p]*u[1]+PZ[p]*u[2]; ends=sm(L*.5+wide*2,L*.5-wide*2,np.abs(al))
        if step: H[p]+=(step*ends*sm(-wide,wide,off)*np.exp(-np.maximum(off,0)/(wide*14))).astype('f4')
        else: H[p]=np.minimum(H[p],H[p]-deep*ends*np.exp(-(off/wide)**2)).astype('f4')
for x0,y0,a0,n in((-.10,.56,.3,16),(.28,.02,2.1,14),(-.58,.12,1.2,18)):
    P=[];a=a0;x,y=x0,y0
    for i in range(n): P.append(at(x,y)); a+=rng.uniform(-.75,.75); a=a0+(a-a0)*.8; x+=.018*math.cos(a); y+=.018*math.sin(a)
    line(P,.0032,.0045)
line([at(-.235,-.215),at(-.150,-.335)],.0022,0,.0034)
# younger craters, also in the seas
for r in sorted(.0065*(1-rng.uniform(0,.985,2600))**(-.50),reverse=True): f=rng.uniform(.55,1.); crater(anywhere(),min(r,.042),f,bright=(.17 if rng.uniform()<.33 else .03)*f)
# those one knows by sight: with rays, with a dark floor, and four toes and a pad
crater(at(.12,-.62),.092,1.,.10,rays=1.35); crater(at(-.22,.02),.062,1.,.14,rays=.42); crater(at(-.56,.22),.034,1.,.20,rays=.34); crater(at(.66,.50),.026,1.,.22,rays=.40)
crater(at(-.12,.70),.072,.75,floor=-.24); crater(at(.30,-.38),.080,.85); crater(at(-.44,-.58),.095,.7); crater(at(.72,-.36),.060,.8,floor=-.16); crater(at(-.62,.56),.055,.8); crater(at(.02,.13),.040,.95,.05); crater(at(.44,-.62),.070,.6)
px,py=.262,.300; crater(at(px,py),.040,1.,floor=-.25)
for dx,dy in((-.062,.030),(-.024,.070),(.026,.070),(.064,.028)): crater(at(px+dx,py+dy),.0175,1.,floor=-.25)
H=(H+(fbm(60,3,90)-.5)*.0022*(1-.75*SEA)).astype('f4')
H=H*.60
# --- what the shader asks
step=2*EDGE/N; Hx=np.zeros_like(H); Hy=np.zeros_like(H); Hx[:,1:-1]=(H[:,2:]-H[:,:-2])/(2*step); Hy[1:-1]=(H[:-2]-H[2:])/(2*step)
lost=~IN|(np.roll(~IN,1,0)|np.roll(~IN,-1,0)|np.roll(~IN,1,1)|np.roll(~IN,-1,1)); Hx[lost]=0; Hy[lost]=0; dot=Hx*PX+Hy*PY; gx,gy=Hx-dot*PX,Hy-dot*PY          # the slope along the ground
def pack(v): return np.sign(v)*np.sqrt(np.clip(np.abs(v),0,1))*.5+.5
M=3072; lon=((np.arange(M)+.5)/M-.5)*math.pi; dl=math.pi/M; steps=np.unique(np.round(np.geomspace(1,300,130)).astype(int)); east=np.zeros((N,N),'f4'); west=np.zeros((N,N),'f4')
for j in range(N):
    y=-g[j]
    if abs(y)>.996: continue
    c=math.sqrt(1-y*y); row=np.interp(c*np.sin(lon),g,H[j]); e=np.full(M,-1.); w=np.full(M,-1.); soft=np.pad(row,300,'edge')
    for s in steps: a=s*dl*c; e=np.maximum(e,(soft[300+s:300+s+M]-row)/a-a*.5); w=np.maximum(w,(soft[300-s:300-s+M]-row)/a-a*.5)
    f=np.arcsin(np.clip(g/c,-1,1)); east[j]=np.interp(f,lon,e); west[j]=np.interp(f,lon,w)
q=lambda v:np.clip(np.round(v*255),0,255).astype('u1'); hor=lambda v:q(np.sqrt(np.clip(v,0,1)))
np.stack([q(pack(gx)),q(pack(gy)),hor(east),hor(west)],-1).tofile(os.path.join(O,'moon_relief.bin'))
tone=SEA*sm(.030,-.050,ragged+(fbm(9,4,120)-.5)*.10)*(.62+.38*sm(.32,.66,fbm(2.7,4,130)))+0*SEA; grain=fbm(40,4,95); mott=fbm(7,4,99); hill=np.clip((H-(-.004))*9,-.10,.12); LIGHT=LIGHT+(mott-.5)*.30+(grain-.5)*.16+hill*(1-SEA); warm=sm(.35,.65,fbm(2.6,3,110))
np.stack([q(LIGHT*.8),q(tone),q(warm)],-1).tofile(os.path.join(O,'moon_paint.bin'))
print('MOON heights',H[IN].min().round(4),H[IN].max().round(4),'sea',SEA[IN].mean().round(2),'light',np.percentile(LIGHT[IN],[1,50,99]).round(2),'slopes',np.percentile(np.hypot(gx,gy)[IN],[50,95,99.5]).round(2),'horizon',np.percentile(east[IN],[50,95,99.5]).round(3))
