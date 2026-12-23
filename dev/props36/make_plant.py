# The leaf of the moody plant: long, folded softly along the middle, with veins. Up along +Y, bending out along +Z.
# materials/wilting.gdshader bends it further when the plant is thirsty, which takes enough points along its length.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
T=Hero('plant_leaf',group='leaf'); L=.45
def f(u,v):
    s=(v-.5)*2; w=.061*(math.sin(math.pi*min(1,.10+.90*u))**.62)*(1-.30*u)*(1+.035*math.sin(u*26+s*2)); y=u*L; z=.087*u**2-.017*(1-s*s)**1.0*math.sin(math.pi*min(1,.15+.85*u))+.004*math.sin(u*17+s*3)*abs(s)
    return V(s*w,y,z+.008)
q=sheet(30,12,f,(0,0,1),True)
def tint(p):
    u=p[:,1]/L; w=.061*np.sin(math.pi*np.clip(.10+.90*u,0,1))**.62*(1-.30*u)+1e-5; s=np.abs(p[:,0])/w; vein=np.exp(-(s/.05)**2)*.45+np.exp(-((((p[:,1]*30-s*.9)%1)-.5)/.10)**2)*.16*sm(1.0,.4,s)
    return .74+.30*u+.22*noise3(p*30,2)+vein-.16*sm(.75,1,s)*0+.12*sm(.86,1.0,s)
T.put('leaf',q,tint=tint)
T.put('leaf',rope([(0,0,-.009),(0,.10,-.006),(0,.25,.010),(0,.44,.083)],lambda t:.0042*(1-.8*t)+.0004,18),tint=1.25)
B='Visual/Crown/Leaves/Leaf%s/Blade/Surface'
for i in range(13): place('props/moody_plant',B%('' if i==0 else str(i+1)),'plant_leaf',keep=True)
finish('plant')
