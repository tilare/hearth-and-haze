# Pulls the wall stones apart: none may touch another. Reads and rewrites in_walls.json (12 numbers per stone).
# Stones only get smaller, so they cannot grow into a window; the smallest ones are left out.
import json,math,os,sys
D=os.path.dirname(os.path.abspath(__file__)); F=os.path.join(D,'in_walls.json'); W=json.load(open(F)); S=[]
for k in('1','2'):
    a=W[k]
    for i in range(0,len(a),12):
        m=a[i:i+12]; s=[math.sqrt(sum(m[r*4+c]**2 for r in range(3))) for c in range(3)]; o=[m[3],m[7],m[11]]; g=math.atan2(o[0],-o[2]); S.append(dict(k=k,m=m,s0=s[:],s=s[:],u=g*5.45,v=o[1],face=round((math.degrees(math.atan2(m[2]*(1 if m[2]*o[0]+m[10]*o[2]>0 else -1),-m[10]*(1 if m[2]*o[0]+m[10]*o[2]>0 else -1))))/15)))
        q=S[-1]; q['du']=q['dv']=0
L=math.tau*5.45
def gap(a,b): return .045 if a['face']!=b['face'] else .026
def clash(a,b):
    d=(b['u']-a['u']+L/2)%L-L/2; e=b['v']-a['v']; x=(a['s'][0]+b['s'][0])/2+gap(a,b)-abs(d); y=(a['s'][1]+b['s'][1])/2+gap(a,b)-abs(e); return (x,y,d,e) if x>1e-4 and y>1e-4 else None
def count(): return sum(1 for i,a in enumerate(S) for b in S[i+1:] if clash(a,b))
print('before',len(S),'stones',count(),'touch')
for turn in range(60):
    n=0
    for i,a in enumerate(S):
        for b in S[i+1:]:
            c=clash(a,b)
            if not c: continue
            n+=1; x,y,d,e=c; ax=0 if x<y else 1; cut=(x if ax==0 else y)/2+.0005; sg=(1 if (d if ax==0 else e)>0 else -1)
            for q,z in((a,-1),(b,1)): q['s'][ax]-=cut; q['du' if ax==0 else 'dv']+=z*sg*cut/2; q['u' if ax==0 else 'v']+=z*sg*cut/2
    S=[q for q in S if q['s'][0]>.15 and q['s'][1]>.13]
    if not n: break
print('after',len(S),'stones',count(),'touch')
# New ones where there is room, away from arch and windows (angle, half width, from, to)
import random
random.seed(5); HOLES=[(0,1.75,-1,3.95),(-math.pi/4*5.45,1.15,.75,3.15),(math.pi/4*5.45,1.15,.75,3.15)]; faces={}
for q in S: faces.setdefault(q['face'],[]).append(q)
new=0
for turn in range(9000):
    f=random.choice(list(faces)); q=random.choice(faces[f][:3]); w=random.uniform(.30,.58); h=random.uniform(.20,.30); m=q['m'][:]; l=q['s0'][0]; ux=[m[0]/l,0,m[8]/l]; n=(math.sin(math.radians(f*15)),-math.cos(math.radians(f*15))); k=m[3]*n[0]+m[11]*n[1]; along=random.uniform(-.72+w/2,.72-w/2); tx=(-n[1],n[0]); m[3]=n[0]*k+tx[0]*along; m[11]=n[1]*k+tx[1]*along; m[7]=random.uniform(.25,3.95)
    c=dict(k=random.choice('12'),m=m,s0=q['s0'][:],s=[w,h,q['s0'][2]],u=math.atan2(m[3],-m[11])*5.45,v=m[7],face=f,du=0,dv=0)
    if any(abs((c['u']-a+L/2)%L-L/2)<b+w/2 and lo-h/2<c['v']<hi+h/2 for a,b,lo,hi in HOLES) or any(clash(c,b) for b in S): continue
    S.append(c); new+=1
    if new>=75: break
print('new',new,'now',len(S),count(),'touch')
O={'1':[],'2':[]}
for q in S:
    m=q['m'][:]
    x=[m[0],m[4],m[8]]; l=q['s0'][0]; ux=[c/l for c in x]; o=[m[3],m[7],m[11]]; right=[-o[2],0,o[0]] # growing angle
    sg=1 if ux[0]*right[0]+ux[2]*right[2]>0 else -1
    for r in range(3): m[r*4]*=q['s'][0]/q['s0'][0]; m[r*4+1]*=q['s'][1]/q['s0'][1]; m[r*4+3]+=ux[r]*sg*q['du']+(q['dv'] if r==1 else 0)
    O[q['k']]+=[round(c,8) for c in m]
if '--write' in sys.argv: json.dump(O,open(F,'w'))
