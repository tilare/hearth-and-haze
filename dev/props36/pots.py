# Where lamps light the ground (room/village_lights.gd), and where smoke can come out: the mouths of all chimney pots, worked out from the same numbers as the houses
# (plan.py). `bash dev/np.sh props36/pots.py` writes them into room/valley.tscn. The test
# `chimneys` compares them with the real models.
import math,os,re,sys
D=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,D); import terrain as G; from plan import *
RIM=.42                                    # from the top of the stones to the rim of the pot
def ground(x,z): return float(G.height([x],[z])[0])
def pot(x,z,yaw,at): p=spot((x,z),yaw,at[0],at[2]); out.append((p[0],ground(x,z)+at[1]+RIM,p[1]))
out=[]
for x,z,a,w,d,fl,*_ in HOUSES+[(*BAKERY,1)]: pot(VILLAGE[0]+x,VILLAGE[1]+z,a,chimney_of(w,d,fl))
for (x,z,a),at in chimneys_apart(): pot(VILLAGE[0]+x,VILLAGE[1]+z,a,at)
for f in FARMS:
    x,z,a,w,d,fl=farmhouse_of(f); c=chimney_of(w,d,fl); p=spot((x,z),a,c[0],c[2]); out.append((p[0],ground(*f[:2])+c[1]+RIM,p[1]))
x,z,a,w,d=balloonhut(); c=chimney_of(w,d,1); p=spot((x,z),a,c[0],c[2]); out.append((p[0],ground(*BALLOON[:2])+c[1]+RIM,p[1]))
lamps=[(VILLAGE[0]+x,ground(VILLAGE[0]+x,VILLAGE[1]+z)+3.05,VILLAGE[1]+z) for x,z in LAMPS]+[(p[0],ground(*f[:2])+3.05,p[1]) for f in FARMS for p in[spot(f[:2],f[2],*FARMLAMP)]]
lamps+=[(p[0],ground(*BALLOON[:2])+3.05,p[1]) for l in BALLOONLAMPS for p in[spot(BALLOON[:2],BALLOON[2],*l)]]
x,z=spot(TAVERN[:2],TAVERN[2],0,TAVERN[4]/2+1.1); lamps.append((VILLAGE[0]+x,ground(VILLAGE[0]+x,VILLAGE[1]+z)+2.5,VILLAGE[1]+z))
x,z=spot(SMITHY[:2],SMITHY[2],-SMITHY[3]/2+1.5,SMITHY[4]/2-1.2); fire=(VILLAGE[0]+x,ground(VILLAGE[0]+SMITHY[0],VILLAGE[1]+SMITHY[1])+2.0,VILLAGE[1]+z)
line='pots = PackedVector3Array('+', '.join('%.3f'%c for p in out for c in p)+')'
if __name__=='__main__':
    f=os.path.join(D,'..','..','room','valley.tscn'); t=open(f,encoding='utf8').read(); t,n=re.subn(r'pots = PackedVector3Array\([^)]*\)',lambda m:line,t); assert n==1; t,n=re.subn(r'lamps = PackedVector3Array\([^)]*\)\nforge = Vector3\([^)]*\)','lamps = PackedVector3Array('+', '.join('%.3f'%c for p in lamps for c in p)+')\nforge = Vector3(%.3f, %.3f, %.3f)'%fire,t); assert n==1; open(f,'w',encoding='utf8',newline='\n').write(t); print(len(out),'pots')
