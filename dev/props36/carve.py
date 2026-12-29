# Colors for things of wood, cloth and leather, after "from kit86 import *". Each gets the points of its own shape.
from kit86 import *
def streak(p,h,h2,seed=0,along=0,s=1.):
    # long grain along one axis, with darker lines and now and then a knot
    k=V(46,46,46)*s; k[along]=2.6*s; q=p+.012*np.stack([noise3(p*3.1,seed+a) for a in(1,2,3)],1); n=noise3(q*k,seed); m=noise3(q*k*V(3.1,3.1,3.1),seed+4)
    c=mix(np.tile(col(h),(len(p),1)),np.tile(col(h2),(len(p),1)),sm(.25,.75,n)); return c*(.80+.34*m)[:,None]*(1-.42*sm(.60,.72,noise3(q*k*1.7,seed+8)))[:,None]
def grain(h,h2,seed=0,s=1.):
    seed=int(abs(seed)*7)+3
    def f(p): e=np.ptp(p,0); return streak(p+V(seed*.37,seed*.21,seed*.13),h,h2,seed,int(np.argmax(e)),s)
    f.own=1; return f
def cloth(h,h2,seed=0):
    def f(p): return mix(flatc(p,h),flatc(p,h2),sm(.25,.8,noise3(p*26,seed)))*(.86+.26*noise3(p*V(420,420,420),seed+3))[:,None]
    return f
def leather(h,seed=0): 
    return lambda p:flatc(p,h)*(.72+.55*noise3(p*46,seed))[:,None]*(.9+.2*noise3(p*400,seed+2))[:,None]
def twine(h,h2):
    # the turns of a rope, by the angle around the shape's own middle line are not known: slanted stripes do
    return lambda p:mix(flatc(p,h2),flatc(p,h),sm(-.7,.5,np.sin((p[:,0]+p[:,1]*.8+p[:,2])*620)))
def tome(T,w,h,d,pos,yaw,c,gold=True,seed=0):
    # a book lying on its side: w along the spine, d deep, h thick; pos is the middle of its foot, the spine looks to +Z
    R=rot(0,yaw,0); P=V(*pos); L=lambda q,p,r=None:at(at(q,p,r),P,R); b=.0052
    for y in(b/2,h-b/2): T.add('leather' if c!='plum' else 'plum',L(block((w,b,d),1.),(0,y,0)),leather(TOME[c],seed))
    T.add('leather' if c!='plum' else 'plum',L(sweep([(-w/2,h/2,d/2-.004),(0,h/2,d/2-.004),(w/2,h/2,d/2-.004)],lambda t:np.array([[h/2*math.cos(a)*1.0,(.012+.0)*abs(math.sin(a))*(1 if math.sin(a)>0 else -.25)] for a in np.linspace(0,TAU,30,False)])[:,[1,0]]*V(-1,1),12,(0,1,0)),(0,0,0)),leather(TOME[c],seed+1))
    T.add('cream',L(block((w-.014,h-2*b+.001,d-.012),.8),(0,h/2,-.004)),lambda p:mix(flatc(p,'e6d3a8'),flatc(p,'b89a6a'),sm(.35,.65,noise3(p*V(6,900,6),seed)))) 
    if gold:
        for x in(-.36,-.18,.18,.36): T.add('brass',L(sweep([(x*w,h/2+math.sin(a)*(h/2+.0006),d/2-.004+.0128*math.cos(a)) for a in np.linspace(-1.35,1.35,18)],lambda t:circ(.0020,8),0),(0,0,0)),'d6a040')
        T.add('brass',L(plate(crescent(h*.26,24),.0014,.0004),(0,h/2,d/2+.0082)),'e0ac45')
        for sx in(-1,1):
            for sz in(-1,): T.add('brass',L(block((.022,.0022,.022),1.),(sx*(w/2-.010),h+.0002,sz*(d/2-.010))),'cf983a')
TOME=dict(leather='7a3f2a',leaf='4f6a44',plum='6a3560',slate='4a5a6a',red='8a2f2c')
