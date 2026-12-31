# Arms of a mouse of the club that reach a given place: solves (out, forward, bend) for the poses of Dance.FIZZ in
# props/club/club_mouse.gdshader. Places are in meters of the counter of the soda fountain (club_fizzer.gd); change POSES and run.
import numpy as np, math
V=lambda *a:np.array(a,float); c,s=math.cos,math.sin
X=lambda a:np.array([[1,0,0],[0,c(a),-s(a)],[0,s(a),c(a)]]); Y=lambda a:np.array([[c(a),0,s(a)],[0,1,0],[-s(a),0,c(a)]]); Z=lambda a:np.array([[c(a),-s(a),0],[s(a),c(a),0],[0,0,1]])
SIZE=.138; AT=V(.062,-.0403,0); TIP=V(0,-.020,.125)
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(min(max((x-a)/(b-a),0),1))
def arm(v,side,a):
    j=V(.150*side,.545,0); q=v-j; e=V(.012*side,-.125,.004); q=e+X(-a[2])@(q-e); k=sm(.6,.95,a[1]) if a[0]<0 else 0
    return j+Y(a[0]*side*k)@Z(a[0]*side*(1-k))@X(-a[1])@q
def out(v,lean,hips=0): h=V(0,.20,0); return h+Y(lean[2])@X(lean[1])@Z(lean[0])@(v-h)+V(0,hips,0)
def world(v): return AT+SIZE*V(-v[2],v[1],v[0])
def place(side,a,lean,tip): return world(out(arm(V(.162*side,.265,.050),side,a)+(TIP if tip else 0),lean))
def solve(side,goal,lean,tip,seed=0):
    r=np.random.default_rng(seed); best=(1e9,None); f=lambda a:np.linalg.norm(place(side,a,lean,tip)-V(*goal))*1000+.25*max(0,a[2]-1.9)+(.4*abs(a[0]) )
    for _ in range(60):
        a=V(r.uniform(-.7,1.2),r.uniform(.2,2.4),r.uniform(0,1.8)); st=.3; v=f(a)
        for i in range(500):
            b=a+r.normal(0,st,3); b=np.clip(b,[-.75,-.2,0],[1.6,2.9,2.2]); w=f(b)
            if w<v: a,v=b,w
            else: st=max(st*.985,.0005)
        if v<best[0]: best=(v,a)
    a=best[1]; return a, place(side,a,lean,tip)
POSES=[('jar above',-1,(.009,.047,-.040),(-.10,.22,-.34),1),('jar in',-1,(.009,.033,-.040),(-.10,.30,-.34),1),('light',-1,(.024,.066,-.034),(0,-.04,-.10),1),('glass',-1,(0,.0285,-.012),(0,.16,.05),1),('push',-1,(.014,.016,-.002),(0,.34,.12),0),
 ('lever',1,(.024,.0510,.024),(0,.12,0),0),('lever down',1,(.027,.040,.024),(0,.12,0),0),('rest right',-1,(.020,.022,-.022),(0,.12,0),0),('rest left',1,(.022,.016,.018),(0,.12,0),0)]
if __name__=='__main__':
    for n,side,g,lean,t in POSES: a,p=solve(side,g,lean,t); print('%-11s vec3(%.2f, %.2f, %.2f)  lean %s  off by %.1f mm'%(n,*a,lean,1000*np.linalg.norm(p-V(*g))))
