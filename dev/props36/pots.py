# Where smoke can come out: the mouths of all chimney pots, worked out from the same numbers as the houses
# (make_valley.py, make_tower.py). `python dev/props36/pots.py` writes them into room/valley.tscn. The test
# `chimneys` compares them with the real models.
import math,os,re
D=os.path.dirname(os.path.abspath(__file__)); S=open(os.path.join(D,'make_valley.py'),encoding='utf8').read()
def pot(x,y,z,yaw,s):
    a=math.radians(yaw); u,w=s*.22,-s*.05; return (x+math.cos(a)*u+math.sin(a)*w,y+s*1.28+.42,z-math.sin(a)*u+math.cos(a)*w)
out=[]
H=eval(re.search(r'def village\(\):.*?H=(\[.*?\])\n',S,re.S)[1])
for x,z,a,s in H: out.append(pot(-45+x,15,-190+z,a,s))              # the village stands on a hill
for x,z,yaw,seed in (map(float,m) for m in re.findall(r'[ ;]farm\(T,([-\d.]+),([-\d.]+),([-\d.]+),([-\d.]+)\)',S)):
    a=math.radians(yaw); out.append(pot(x-6*math.cos(a)-4*math.sin(a),0,z+6*math.sin(a)-4*math.cos(a),yaw+18,5.6))
line='pots = PackedVector3Array('+', '.join('%.3f'%c for p in out for c in p)+')'
if __name__=='__main__':
    f=os.path.join(D,'..','..','room','valley.tscn'); t=open(f,encoding='utf8').read(); t,n=re.subn(r'pots = PackedVector3Array\([^)]*\)',lambda m:line,t); assert n==1; open(f,'w',encoding='utf8',newline='\n').write(t); print(len(out),'pots')
