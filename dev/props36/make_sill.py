# The sill of the doorway to the balcony: two old oak planks between the jambs, worn hollow where everybody walks, with the
# moon in brass between them. Boards end before it (make_room.py), the doorstep of stone begins behind it (make_masonry.py).
# It stands 6 mm proud at most: there is no body for it, and somebody tiny walks here too.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from masonry import *
def sill():
    T=Shape('door_sill'); T.reach=.03; W=1.245
    hollow=lambda x:.0032*np.exp(-(x/.46)**2)
    for k,(a,b) in enumerate(((5.357,5.428),(5.494,5.590))):
        def top(v,d,l,k=k): return .0085-hollow(v[:,0])-.0065*(1-np.sqrt(np.maximum(1-(1-np.clip(d/.013,0,1))**2,0)))+.0012*(noise3(np.column_stack([v*V(2.2,30),0*d+k]),3)-.5)
        P=np.array(dense([(-W,a),(W,a),(W,b),(-W,b)],.03)); q=lay(tile(P,top,.030,(.0015,.004,.008,.013),drop=.03,seed=k)); T.add('wood_dark',q,grain('4a2f20','7a4f33',k+3))
    # between them a strip of slate-blue wood with the phases of the moon let into it
    P=np.array(dense([(-W,5.4295),(W,5.4295),(W,5.4925),(-W,5.4925)],.03)); T.add('wood_dark',lay(tile(P,lambda v,d,l:.0062-hollow(v[:,0])-.0025*(1-np.clip(d/.004,0,1)),.030,(.002,.004),drop=.03,seed=5)),grain('33283a','4a3b50',9))
    y=lambda x:.0060-float(hollow(x)); m=V(0,0,-5.461); up=lambda x,s:dict(pos=(x,y(x)-.0006,-5.461),r=rot(-90)@rot(0,0,s))
    n=5
    for i in range(-n,n+1):
        x=i*.205; r=.0215; p=abs(i); s=1 if i>0 else -1; b=old_brass('c4933f','8a6230')
        if p==0: o=disc(.0235,44)
        elif p<=3: k=(None,.55,0.,-.52)[p]; g=np.linspace(-PI/2,PI/2,22); o=[(-math.cos(t)*r*s,math.sin(t)*r) for t in g]+[(math.cos(t)*r*k*s,math.sin(t)*r) for t in g[::-1][1:-1]]
        else: o=star(.0150 if p==4 else .0110,8 if p==4 else 5,.48)
        T.add('brass',plate(ccw(np.array(o)),.0022,.0007),b,**up(x,0))
        if p<n: X=(i+.5)*.205; T.add('brass',plate(star(.0062,4,.42),.0020,.0006),b,**up(X,0))
        if i==n: T.add('brass',plate(star(.0062,4,.42),.0020,.0006),b,**up(-.5*.205-(n-1)*.205,0))
    for z in(5.4288,5.4932): T.add('brass',sweep([(x,.0068-float(hollow(x)),-z) for x in np.linspace(-W,W,60)],lambda t:boxy(.0052,.0050,14,3.),0,(0,1,0)),old_brass('c4933f','8a6230'))
    # wrought nails with square heads
    for x in(-1.08,-.72,.72,1.08):
        for z in(5.392,5.542): T.add('iron',at(lathe([(0,.0024),(.0060,.0018),(.0085,-.0006),(0,-.0006)],0,14),(x+.004*math.sin(x*90),.0082,-z)),1 and '6a6470')
    place('room/tower_room','Structure/DoorSill','door_sill')
run('sill',sill)
