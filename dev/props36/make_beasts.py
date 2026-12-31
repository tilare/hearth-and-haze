# The animals of the valley: sheep, cows, hens, ducks, dogs and deer. Life size and a little larger, looking along +Z. The fourth number of the paint says which part a point
# belongs to, for village/beast.gdshader; the joints of every kind are written into its material, village/beasts/<kind>.tres.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sdf import *
ROOT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'); PARTS=dict(body=0,head=1,fl=2,fr=3,bl=4,br=5,tail=6,wing=7)
col=lambda h,k=1.0:lin(h)*k*1.35
def coat(c,s=0,f=6,a=.40): return lambda p:np.outer(.80+a*noise3(p*f,s),col(c))
JOINTS=dict(sheep=dict(neck=(0,.74,.34),reach_down=1.80,stretch=1.12,hip=.38,legs=(.28,-.30),swing=.55),cow=dict(neck=(0,1.14,.62),reach_down=1.50,stretch=1.10,hip=.70,legs=(.58,-.62),swing=.42),hen=dict(neck=(0,.28,.07),reach_down=2.0,hip=.15,legs=(.0,.0),swing=.7,pecks=9.),duck=dict(neck=(0,.17,.17),reach_down=1.1,hip=.05,legs=(0,0),swing=0.,floats=1.,pecks=2.),dog=dict(neck=(0,.60,.32),reach_down=.8,hip=.36,legs=(.24,-.26),swing=.7),deer=dict(neck=(0,1.02,.36),reach_down=2.15,stretch=1.35,hip=.68,legs=(.34,-.36),swing=.5))
def material(kind):
    d=os.path.join(ROOT,'village','beasts'); os.makedirs(d,exist_ok=True); v=lambda x:('Vector3(%g, %g, %g)' if len(x)==3 else 'Vector2(%g, %g)')%tuple(x) if isinstance(x,tuple) else '%s'%float(x)
    open(os.path.join(d,kind+'.tres'),'w',encoding='utf8',newline='\n').write('[gd_resource type="ShaderMaterial" format=3]\n\n[ext_resource type="Shader" path="res://village/beast.gdshader" id="1"]\n\n[resource]\nrender_priority = 0\nshader = ExtResource("1")\n'+''.join('shader_parameter/%s = %s\n'%(k,v(x)) for k,x in JOINTS[kind].items()))
class Beast:
    def __init__(s,n,kind): s.T=Hero('beast_'+n); s.T.reach=.10; s.M='res://village/beasts/%s.tres'%kind
    def put(s,part,p,pos=(0,0,0),r=None,k=1.0,tint=None,shiny=0): p.extra=np.full(len(p.v),(PARTS[part]*3+shiny+.5)/24*.88); return s.T.put(s.M,p,pos,r,k,coat(tint) if isinstance(tint,str) else tint)
    def eyes(s,x,y,z,r,yaw=60):
        for a in(-1,1): s.put('head',ball(r,(1,1.1,.7),8,6),(a*x,y,z),(0,a*yaw,0),tint=np.array(col('14100e')),shiny=1)
def limbs(b,x,zs,top,r,c,foot,hoof=.09,h=.045):
    for n,(s,z) in zip(('fl','fr','bl','br'),((1,zs[0]),(-1,zs[0]),(1,zs[1]),(-1,zs[1]))):
        back=z<0; L=chain([(s*x,top+.08,z),(s*x,top*.55,z+(-.02 if back else .015)*top*2),(s*x,.02,z)],[r*1.35,r*.85,r*.8],8); L=join(r*.5,L,ell((s*x,hoof*.45,z+r*.3),(r*1.05,hoof*.5,r*1.3)))
        def t(p): o=coat(c,2)(p); k=p[:,1]<hoof; o[k]=col(foot); return o
        b.put(n,skin(L,(s*x-r*2.2,-.01,z-r*3),(s*x+r*2.2,top+.10+r*1.5,z+r*3.2),h),tint=t)
def sheep(n,wool,face,small=False,horns=False):
    b=Beast(n,'sheep'); f0=join(.08,ell((0,.66,-.02),(.34,.34,.52)),ell((0,.78,.30),(.24,.25,.24))); lump=lambda p:.045*(np.sin(p[:,0]*19)*np.sin(p[:,1]*17+1)*np.sin(p[:,2]*18)+.6*noise3(p*7,3))
    b.put('body',skin(push(f0,lump),(-.45,.30,-.70),(.45,1.18,.66),.046),tint=lambda p:np.outer((.72+.55*noise3(p*9,2))*(1-.25*sm(.62,.38,p[:,1])),col(wool)))
    h=join(.05,cap((0,.74,.32),(0,.98,.60),.17,.115),ell((0,.97,.70),(.092,.095,.155))); b.put('head',skin(h,(-.22,.54,.10),(.22,1.14,.90),.032),tint=lambda p:mix(coat(wool,2)(p),coat(face,4)(p),(p[:,2]>.60-.25*(p[:,1]-.98)).astype(float)))
    b.put('head',ball(.12,(1.05,.75,.95),12,8,lambda v:v*(1+.14*np.sin(v[:,:1]*60)*np.sin(v[:,2:]*60))),(0,1.07,.57),tint=wool)
    for s in(-1,1): b.put('head',ball(.085,(1.25,.32,.6),9,6),(s*.155,1.0,.585),(0,0,s*-18),tint=face); horns and b.put('head',rope([(s*.07,1.06,.60),(s*.18,1.12,.52),(s*.22,1.02,.46),(s*.20,.93,.55),(s*.17,.96,.64)],lambda t:.042*(1-.7*t),14),tint='b8a078')
    b.eyes(.078,1.005,.735,.017); limbs(b,.15,(.28,-.30),.36,.050,face,'2a2422',.06,.026); b.put('tail',ball(.09,(.8,1.3,.7),9,7),(0,.70,-.56),tint=wool)
def cow(n,base,spot_,muzzle='d8a890',horns=True,seed=1,amount=.5):
    b=Beast(n,'cow'); f0=join(.16,ell((0,1.04,-.36),(.42,.46,.56)),ell((0,1.04,.28),(.41,.48,.56)),ell((0,.84,.0),(.43,.36,.66)),mirror(ell((.20,1.28,-.78),(.12,.12,.12)))); f1=cut(.05,f0,cap((0,1.60,-.35),(0,1.60,.15),.10))
    def t(p): m=sm(amount-.04,amount+.04,noise3(p*V(2.1,1.7,1.8),seed)); return mix(coat(base,2,4,.22)(p),coat(spot_,3,4,.3)(p),m)
    b.put('body',skin(f1,(-.60,.40,-1.12),(.60,1.68,1.02),.066),tint=t)
    h=join(.09,cap((0,1.16,.60),(0,1.52,1.08),.30,.16),ell((0,1.50,1.20),(.165,.185,.19)),ell((0,1.36,1.42),(.125,.115,.15))); 
    def th(p): o=t(p); k=(p[:,2]>1.42); o[k]=col(muzzle); k=(np.abs(p[:,0])<.055)&(p[:,1]>1.40)&(p[:,2]>1.1)&(p[:,2]<=1.42); o[k]=col('f0e8da'); return o
    b.put('head',skin(h,(-.40,.80,.24),(.40,1.76,1.62),.046),tint=th); [b.put('head',ball(.020,seg=6,rings=5),(s*.05,1.40,1.555),tint='5a3a34') for s in(-1,1)]
    for s in(-1,1): b.put('head',ball(.13,(1.35,.38,.75),10,7),(s*.27,1.55,1.10),(0,s*15,s*-16),tint=spot_); horns and b.put('head',rope([(s*.10,1.66,1.12),(s*.24,1.74,1.12),(s*.31,1.88,1.16)],lambda t:.040*(1-.75*t),10),tint='d8c8a0')
    b.eyes(.135,1.55,1.28,.026,55); limbs(b,.21,(.58,-.62),.62,.092,base,'3a302c',.11,.042); b.put('body',ball(.19,(1,.75,1),12,8),(0,.52,-.42),tint=muzzle)
    b.put('tail',rope([(0,1.36,-.92),(0,1.30,-1.06),(.02,.95,-1.12),(.03,.68,-1.10)],lambda t:.030-.006*t,10),tint=base); b.put('tail',ball(.065,(.9,1.7,.9),9,7),(.03,.60,-1.10),tint=spot_); b.put('head',hoop(.235,.020,16,1.4,6),(0,1.36,.84),(-36,0,0),tint='7a3b34'); b.put('head',lathe([(.018,.05),(.045,.02),(.058,-.05),(0,-.05)],0,10),(0,1.09,1.02),tint='c8a04c',shiny=1)
def hen(n,c,tail_,cock=False):
    k=1.18 if cock else 1.0; b=Beast(n,'hen'); f0=join(.04,ell((0,.245,-.01),(.105,.10,.155)),ell((0,.30,.075),(.075,.085,.075))); b.put('body',skin(f0,(-.15,.12,-.20),(.15,.42,.18),.021),tint=c); neck=join(.03,cap((0,.28,.07),(0,.43*k,.135),.068,.040),ell((0,.455*k,.145),(.043,.045,.048))); b.put('head',skin(neck,(-.09,.18,-.02),(.09,.58,.22),.017),tint=c)
    b.put('head',lathe([(.018,0),(.0,.05)],0,8),(0,.450*k,.185),(98,0,0),tint='d89a3c'); b.put('head',plate([(-.05,-.01),(.05,-.01),(.055,.045),(.028,.02),(.006,.062),(-.02,.022),(-.042,.044)],.014,.004),(0,.500*k,.140),(0,90,0),(1.3*k,1.3*k,1),tint='c03428'); b.put('head',ball(.018,(.7,1.4,.7),7,5),(0,.415*k,.178),tint='c03428'); b.eyes(.036,.465*k,.165,.008,65)
    for s in(-1,1): b.put('wing',ball(.10,(.28,.72,1.15),10,7),(s*.098,.265,-.02),(8,0,s*6),tint=tail_ if cock else c); b.put('fl' if s>0 else 'fr',rope([(s*.045,.16,0),(s*.045,.02,.0),(s*.045,.012,.05)],.012,5),tint='d89a3c')
    for i in(-2,-1,0,1,2): b.put('tail',rope([(i*.012,.27,-.12),(i*.022,.38+.05*cock,-.20),(i*.035,.42+.02*cock-abs(i)*.015,-.27-.05*cock),(i*.04,.36,-.31-.08*cock)][:4 if cock else 3],lambda t:.030*(1-.55*t),8),tint=tail_)
def duck(n,c,head,wing,small=1.):
    b=Beast(n,'duck'); f0=join(.04,ell((0,.055,0),(.115,.085,.19)),ell((0,.10,-.17),(.05,.04,.07))); b.put('body',skin(f0,(-.15,-.05,-.27),(.15,.18,.22),.022),tint=c); h=join(.03,cap((0,.10,.15),(0,.24,.185),.048,.036),ell((0,.265,.20),(.046,.046,.055))); b.put('head',skin(h,(-.08,.04,.07),(.08,.34,.28),.017),tint=lambda p:np.where((np.abs(p[:,1]-.175)<.014)[:,None],col('f2ece0'),coat(head,3,12)(p)))
    b.put('head',ball(.030,(.9,.34,1.5),9,6),(0,.250,.270),tint='d8a040'); b.eyes(.038,.280,.222,.008,60); [b.put('wing',ball(.13,(.25,.42,1.05),10,7),(s*.098,.095,-.03),tint=wing) for s in(-1,1)]
def dog(n,c,d,ears='flop'):
    b=Beast(n,'dog'); f0=join(.07,ell((0,.50,.17),(.145,.165,.19)),ell((0,.50,-.17),(.125,.135,.20))); t=lambda p:mix(coat(c,2,12,.5)(p),coat(d,3,12,.4)(p),sm(.02,-.02,p[:,1]-.44+.05*np.sin(p[:,2]*9))); b.put('body',skin(f0,(-.24,.28,-.45),(.24,.74,.44),.030),tint=t)
    h=join(.04,cap((0,.58,.28),(0,.74,.38),.095,.085),ell((0,.77,.42),(.105,.098,.105)),ell((0,.735,.54),(.050,.045,.085))); b.put('head',skin(h,(-.18,.44,.14),(.18,.92,.66),.025),tint=lambda p:np.where((np.abs(p[:,0])<.028+.4*np.clip(p[:,2]-.50,0,1))[:,None]&(p[:,2:]>.40),coat(d,3,12)(p),coat(c,2,12)(p)))
    b.put('head',ball(.022,(1.2,.9,.8),8,6),(0,.755,.622),tint='1a1412',shiny=1); b.eyes(.050,.800,.500,.013,30); [b.put('head',ball(.062,(.42,1.25,.8),9,7),(s*.105,.775 if ears=='flop' else .87,.40),(0,0,s*(14 if ears=='flop' else -12)),tint=c) for s in(-1,1)]
    limbs(b,.085,(.24,-.26),.36,.040,c,d,.09,.022); b.put('tail',rope([(0,.56,-.34),(0,.66,-.46),(0,.80,-.50),(0,.88,-.44)],lambda t:.036*(1+.5*math.sin(t*math.pi))*(1-.55*t),10),tint=lambda p:np.where((p[:,1:2]>.80),col(d),coat(c,2)(p)))
def deer(n,antlers=False,k=1.):
    b=Beast(n,'deer'); c='a8734a'; f0=join(.09,ell((0,.98,.26),(.17,.22,.24)),ell((0,.98,-.26),(.165,.20,.28)),ell((0,.95,0),(.155,.185,.32))); 
    def t(p): o=coat(c,2,6,.25)(p); o=mix(o,col('e8d8bc')[None],sm(.86,.79,p[:,1])); s=(noise3(p*16,5)>.72)&(p[:,1]>1.02)&(not antlers); o[s]=col('ecdcc0'); return o
    b.put('body',skin(f0,(-.28,.70,-.64),(.28,1.28,.58),.040),tint=t); h=join(.05,cap((0,1.02,.34),(0,1.44,.62),.125,.070),ell((0,1.50,.68),(.075,.080,.10)),ell((0,1.465,.80),(.045,.042,.085))); b.put('head',skin(h,(-.19,.84,.16),(.19,1.64,.93),.030),tint=lambda p:mix(coat(c,2,6,.25)(p),col('e8d8bc')[None],((p[:,1]<1.455)&(p[:,2]>.66)).astype(float)))
    b.put('head',ball(.020,(1.2,.8,.8),7,5),(0,1.478,.885),tint='1a1412'); b.eyes(.066,1.520,.720,.014,60)
    for s in(-1,1):
        b.put('head',ball(.085,(.45,1.35,.7),9,7),(s*.115,1.60,.60),(0,0,s*-48),tint=c)
        if antlers: b.put('head',rope([(s*.035,1.57,.63),(s*.12,1.74,.56),(s*.24,1.90,.58),(s*.22,2.06,.66)],lambda t:.020*(1-.55*t),12),tint='c8b08a'); [b.put('head',rope([P,Q],lambda t:.013*(1-.5*t)),tint='c8b08a') for P,Q in(((s*.10,1.71,.57),(s*.10,1.84,.70)),((s*.21,1.86,.57),(s*.34,1.98,.56)))]
    limbs(b,.095,(.34,-.36),.70,.038,c,'2a2220',.06,.024); b.put('tail',ball(.05,(.9,1.4,.6),8,6),(0,1.03,-.55),tint='f0e6d4')
if __name__=='__main__':
    [material(k) for k in JOINTS]
    sheep('sheep','efe6d4','3a302c'); sheep('sheep_pale','f4ecdc','d8c0a4'); sheep('ram','e0d2b8','4a3a32',horns=True); sheep('sheep_dark','5a4a42','2a2220')
    cow('cow_red','a85a38','f0e6d6',seed=1,amount=.60); cow('cow_pied','f0e8dc','2e2a2c',seed=4,amount=.52); cow('cow_dun','c89a64','e8d4b0',seed=7,amount=.72)
    hen('hen_red','a8562e','5a3020'); hen('hen_white','f0e8dc','d8ccb8'); hen('hen_grey','6e6a70','3e3a42'); hen('cock','c87a34','24504a',True)
    duck('duck','9a8a78','5c4a38','6e5c4a'); duck('drake','b8b4ac','2c6a48','8a7a68'); duck('duck_white','f4eee2','f4eee2','ece2d2')
    dog('dog','8a5a34','f0e4d0'); dog('dog_black','2e2a2c','f0e8dc','up'); deer('doe'); deer('stag',True); finish('beasts')
