# What stands where in the valley: the one list that terrain.py, forest.py, pots.py, houses.py and make_valley.py share
# (54 in TECHNICAL.md). x to the east, z to the south, meters; a yaw of 0 looks south, 90 east. After any change: bash dev/land.sh
import math
# every hill: x, z, radius, height, seed. On the second stand the stones, on the fourth the watchtower
HILLS=[(120,230,70,22,1.),(-150,200,60,20,2.),(-210,60,60,16,3.),(230,40,64,22,4.),(-20,300,80,26,5.)]
# every field: x, z, wide, deep, yaw, what grows
FIELDS=[[-121,-157,29,18,14,"wheat"],[-85,-121,20,19,14,"cabbage"],[-120,-121,22,20,14,"pumpkin"],[-49,-110,13,18,14,"stubble"],[-128,-184,26,30,14,"wheat"],[13,-248,22,22,-18,"stubble"],[5,-139,21,16,-18,"lavender"],[4,-108,19,17,14,"beans"],[-24,-268,34,22,-18,"sunflower"],[-21,-81,26,15,14,"wheat"]]
SOUTH=[[59,151,29,22,20,"wheat"],[99,139,24,20,20,"cabbage"],[82,178,34,22,20,"stubble"],[-70,142,25,21,-24,"beans"],[-105,124,25,18,-24,"wheat"],[-96,162,34,24,-24,"pumpkin"],[4,205,29,18,5,"lavender"],[-150,60,30,26,60,"wheat"],[148,57,25,19,-65,"sunflower"],[164,97,21,19,-65,"stubble"]]
# every farm: x, z, yaw, seed. What is special about each is in make_valley.py, farm()
FARMS=[[-100,-140,20,21],[-26,-112,10,24],[78,120,213,33],[-78,112,145,37],[20,172,187,40],[140,84,239,45]]
VILLAGE=(-45.,-190.,15.); RUIN=(178.,-198.,13.4); MILL=(-92.,-168.); TOWER=19.
def rise(z):
    # the village climbs its hill a little, so that the back rows look over the front ones; z from its middle
    s=lambda a,b,x:(lambda t:t*t*(3-2*t))(min(max((x-a)/(b-a),0),1)); return 5.*s(-6,-36,z)-1.5*s(14,36,z)
# ---- the village, seen from its middle. The square stays open toward the tower: from up there one looks down at 16 degrees,
# and a house hides 25 m of what is behind it.
SQUARE=(1.,2.,10.)
# every house: x, z, yaw, wide, deep, floors, roof (0 tiles, 1 thatch), look, what is beside it
HOUSES=[(-17.5,2.5,62,7.2,6.0,2,0,1,'bench'),(-16.5,14.0,72,6.4,5.6,1,1,2,'barrel'),(-14.5,25.0,48,6.8,5.8,1,0,3,'garden'),(-28.5,18.0,58,6.4,5.6,1,1,0,'garden'),
 (17.0,16.5,-58,6.6,5.8,1,0,4,'bench'),(20.0,27.0,-40,6.4,5.6,1,1,1,'garden'),
 (-21.0,-9.0,38,7.0,6.0,2,0,4,'logs'),(-33.0,-1.5,55,6.6,5.6,1,1,3,'garden'),(-32.5,-16.5,34,6.8,5.8,1,0,2,'hives'),(-20.0,-22.5,20,6.6,5.8,2,0,0,'wash'),
 (-9.5,-27.0,8,6.4,5.6,1,1,4,'garden'),(12.5,-24.5,-8,6.8,5.8,2,0,3,'logs'),(24.0,-14.5,-24,6.8,5.8,1,0,1,'wash'),(23.0,-26.0,-14,6.4,5.6,1,1,2,'garden'),(34.0,-5.0,-42,6.6,5.8,1,0,0,'barrel'),
 (-15.0,-36.5,12,6.6,5.6,1,0,1,'barrel'),(-1.5,-38.5,0,6.4,5.6,1,1,0,'garden'),(12.0,-36.0,-10,6.6,5.8,1,0,4,'garden')]
# x, z, yaw, wide, deep
TAVERN=(-8.5,-12.5,14,10.4,7.2); BAKERY=(10.0,-11.0,-14,7.6,6.4); SMITHY=(17.5,-1.5,-38,7.0,6.0); CHURCH=(2.0,-24.5,2,6.4,12.0)
WELL=(4.8,-3.2); LINDEN=(-5.6,5.6)
STALLS=[(-3.6,-1.6,24,0),(1.0,-5.4,2,1),(7.6,1.4,-52,2),(-7.8,.4,64,3)]
# street lamps
LAMPS=[(-1.6,10.6),(8.6,8.4),(-10.4,2.2),(7.4,-6.6),(-3.4,-9.0),(4.2,20.5),(-10.8,15.6),(-14.4,-18.6),(7.9,-17.5),(18.6,6.0),(5.2,-31.0)]; FARMLAMP=(-3.4,1.6)      # the latter in every farm
# a landing stage in the river, with a hut: where it begins, and which way it goes
DOCK=(36.5,-222.,90.)
# where the balloon lands: x, z, yaw (its steps look at the tower), how wide and high the platform is; then, seen from there, the pilot's hut (x, z, yaw, wide, deep), lamps, wind sock
BALLOON=(98.,-165.,-32.); BALLOONDECK=(4.4,.80); BALLOONHUT=(-12.6,-5.0,16,6.2,5.4); BALLOONLAMPS=[(-4.6,5.4),(5.6,3.4)]; BALLOONMAST=(8.2,-4.6,6.6); BALLOONBENCH=(-9.0,1.6,24)
WATCHER=(29.,11.)                       # their tower is a scene of its own (stars/watcher.tscn)
# trodden ways of the village, points and half their width; painted only
VPATHS=[([(4,29),(5.5,22),(5,14),(3,8)],1.5),([(25,7),(18,7.5),(11,6),(6,4)],1.2),([(-23,8.5),(-17,8.2),(-10,9),(-5,6)],.9),([(-9.5,10),(-9.5,18),(-7,28),(4,27)],.7),([(-23,8.5),(-30,7.5),(-36,6.5)],1.1),([(-8,2),(-13,-4),(-16,-14),(-14,-20)],.9),([(-15.5,-14),(-25.7,-15.5),(-26.8,-7),(-25,3),(-23,8.5)],.7),([(4,-7),(6.5,-16),(6.5,-28),(6,-33)],.9),([(-14,-20),(-14.9,-30),(-9,-32.3),(6,-32.5),(13,-30)],.7),([(9,-2),(12,-6),(18,-8),(19,-19),(12,-19)],.8),([(18,-8),(25.5,-7),(27,0),(25,7)],.8),([(19,-19),(17.5,-29)],.6),([(10,6),(10,13),(13.5,22),(5,24)],.7)]
# fenced meadows for animals beside farms: x, z, wide, deep, yaw, whose
PADDOCKS=[(-107,-98,20,16,0,'sheep'),(8,-85,20,16,20,'cows'),(62,81,20,16,-20,'sheep'),(-12,163,20,15,-20,'cows')]
# ---- what follows from the numbers above; pots.py and the villagers ask for it
def ridge_of(w,d,floors,ground=2.65,upper=2.4): e=.5+ground+(upper if floors>1 else 0); return e,e+d*.60      # eaves and ridge above the floor
def chimney_of(w,d,floors): return (w*.27,ridge_of(w,d,floors)[1]+.75,-d*.12)                                  # the top of its stones, in the house
def spot(o,yaw,u,v): a=math.radians(yaw); return (o[0]+u*math.cos(a)+v*math.sin(a),o[1]-u*math.sin(a)+v*math.cos(a))
FARMHOUSE=(-6.5,-4.5,16,7.4,6.0)                                      # in its farm: x, z, yaw, wide, deep; seen from the farm's middle
def farmhouse_of(f): p=spot(f[:2],f[2],*FARMHOUSE[:2]); return (p[0],p[1],f[2]+FARMHOUSE[2],*FARMHOUSE[3:],2 if f[3]%2 else 1)
def balloonhut(): p=spot(BALLOON[:2],BALLOON[2],*BALLOONHUT[:2]); return (*p,BALLOON[2]+BALLOONHUT[2],*BALLOONHUT[3:])
def door_of(h): return spot(h[:2],h[2],-h[3]*.2,h[4]/2+.9)            # a step before the door
def chimneys_apart():
    # tavern and smithy have theirs elsewhere
    x,z,a,w,d=TAVERN; e=3.35+2.5; t=ridge_of(w,d,2,2.85,2.5)[1]; o=[((x,z,a),(w*.30,t+1.2,-d*.10)),((x,z,a),(-w*.30,t+1.1,-d*.12))]; x,z,a,w,d=SMITHY; return o+[((x,z,a),(w*.27,ridge_of(w,d,1)[1]+1.,-d*.12))]
if __name__=='__main__':
    # python dev/props36/plan.py: which houses touch each other, and which ways lead through one
    R=[('house %d'%i,*h[:5]) for i,h in enumerate(HOUSES)]+[('tavern',*TAVERN),('bakery',*BAKERY),('smithy',*SMITHY),('church',*CHURCH),('watcher',*WATCHER,0,5.4,5.4),('well',*WELL,0,2,2)]; bad=[]
    def corners(r,m=.8): return [spot(r[1:3],r[3],u,v) for u,v in((-r[4]/2-m,-r[5]/2-m),(r[4]/2+m,-r[5]/2-m),(r[4]/2+m,r[5]/2+m),(-r[4]/2-m,r[5]/2+m))]
    def touch(A,B):
        for P in(A,B):
            for i in range(4):
                n=(P[(i+1)%4][1]-P[i][1],P[i][0]-P[(i+1)%4][0]); a=[p[0]*n[0]+p[1]*n[1] for p in A]; b=[p[0]*n[0]+p[1]*n[1] for p in B]
                if max(a)<min(b) or max(b)<min(a): return False
        return True
    bad+=[(a[0],b[0]) for i,a in enumerate(R) for b in R[i+1:] if touch(corners(a),corners(b))]
    for n,x,z,y,w,d in R:
        for k,(P,hw) in enumerate(VPATHS):
            for p,q in zip(P[:-1],P[1:]):
                for t in range(21):
                    X,Z=p[0]+(q[0]-p[0])*t/20-x,p[1]+(q[1]-p[1])*t/20-z; a=math.radians(y); u,v=X*math.cos(a)-Z*math.sin(a),X*math.sin(a)+Z*math.cos(a)
                    if abs(u)<w/2+hw*.4 and abs(v)<d/2+hw*.4 and ('way %d'%k,n) not in bad: bad.append(('way %d'%k,n))
    print('IN THE WAY',bad)
