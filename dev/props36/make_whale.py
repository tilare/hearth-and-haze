# The whale of Star Tincture: 25 m long, head along -Z. Drawn by trips/star_whale.gdshader, so its paint is no color:
# red says where light runs (grooves of the throat, a line along the side), green is the eye.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
M='res://trips/star_whale.tres'
def whale():
    T=Hero('star_whale'); T.reach=.9
    L=np.array([(-10.6,-.10,.55),(-9.6,-.05,1.05),(-8.0,.0,1.55),(-6.0,.05,1.98),(-3.6,.08,2.22),(-1.0,.10,2.20),(1.6,.18,1.92),(4.2,.30,1.46),(6.8,.42,.96),(9.0,.48,.60),(10.8,.48,.40),(12.0,.46,.30)]); z_,y_,r_=L.T
    P=spline(np.column_stack([r_,y_,z_]),70); R,Y,Z=P.T
    def trunk(p):
        z=np.clip(p[:,2],Z[0],Z[-1]); y=np.interp(z,Z,Y); r=np.interp(z,Z,R); flat_=1.04-.34*sm(5,11,z); tall=np.where(p[:,1]>y,.88,1.0)
        return (np.sqrt((p[:,0]/flat_)**2+((p[:,1]-y)/tall)**2+(p[:,2]-z)**2)-r)*.85
    jaw=ell((0,-.75,-7.6),(1.62,1.25,3.6)); brow=ell((0,.45,-8.0),(1.20,.72,2.9)); hump=ell((0,1.72,3.4),(.34,.62,1.15)); fin=chain([(0,1.9,3.3),(0,2.45,3.9),(0,2.55,4.45)],[.34,.20,.08],10)
    body=join(.55,trunk,jaw,brow); body=join(.35,body,hump,fin)
    # the mouth: a long line that turns down before the eye
    lip=mirror(chain([(.25,-.18,-11.2),(1.25,-.16,-9.6),(1.78,-.30,-7.4),(1.98,-.62,-5.9)],[.07,.085,.085,.05],30)); body=cut(.10,body,lip)
    flip=mirror(chain([(1.7,-.75,-4.7),(3.2,-1.05,-4.1),(5.0,-1.35,-2.9),(6.7,-1.45,-1.5),(7.9,-1.35,-.2)],[.62,.70,.62,.46,.16],26)); thin=lambda p:flip(np.column_stack([p[:,0],p[:,1]*2.7+(2.7-1)*(.62+.10*np.abs(p[:,0])),p[:,2]]))*.5
    fluke=mirror(chain([(0,.46,11.7),(1.3,.50,12.2),(2.7,.60,13.1),(3.9,.74,14.3)],[.55,.66,.50,.10],20)); fl=lambda p:fluke(np.column_stack([p[:,0],(p[:,1]-.5)*3.4+.5,p[:,2]]))*.42; fl=cut(.25,fl,ell((0,.5,14.1),(.42,1,1.1)))
    all_=join(.45,body,thin); all_=join(.40,all_,fl)
    def groove(p):
        a=np.arctan2(p[:,0],-(p[:,1]-np.interp(p[:,2],Z,Y))); under=sm(1.25,1.0,np.abs(a))*sm(-10.2,-9.2,p[:,2])*sm(1.2,-1.6,p[:,2]); return .5+.5*np.cos(a*17),under
    def lines(p): c,u=groove(p); knobs=.05*sm(-6.8,-7.6,p[:,2])*np.clip(np.sin(p[:,2]*5.2)*np.sin(np.abs(p[:,0])*6.0),0,1)*(p[:,1]>.45); return -.085*c**3*u+knobs
    shape=push(all_,lines)
    def light(p):
        c,u=groove(p); side=np.exp(-((p[:,1]-np.interp(p[:,2],Z,Y)-.10*np.sin(p[:,2]*.55))/.055)**2)*sm(-5.2,-4.4,p[:,2])*sm(10.5,8,p[:,2])*(np.abs(p[:,0])<2.6)
        edge=sm(2.4,3.4,np.abs(p[:,0]))*.25; return np.column_stack([np.clip(c**6*u*.8+side+edge,0,1),np.zeros(len(p)),.5+0*c])
    T.put(M,skin(shape,(-8.4,-2.6,-11.6),(8.4,3.0,15.0),.115),tint=light)
    for s in(-1,1):
        T.put(M,ball(.17,(.7,1,1.1),18,14),(s*1.93,-.18,-6.35),tint=lambda p:np.tile([0,1,0.],(len(p),1)))
        lid=ell((s*1.86,-.02,-6.35),(.20,.17,.42)); T.put(M,skin(lid,(min(s*1.5,s*2.2),-.3,-6.9),(max(s*1.5,s*2.2),.3,-5.8),.05),tint=lambda p:np.tile([.35,0,.5],(len(p),1)))
    place('trips/star_whale','Body','star_whale',keep=False)
whale(); finish('whale')
