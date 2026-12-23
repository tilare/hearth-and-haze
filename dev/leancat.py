# Places the close-up of the cat: python dev/leancat.py <eye x y z> <aim x y z> <fov>
import re,math,sys
v=list(map(float,sys.argv[1:8])); eye,aim,fov=v[:3],v[3:6],v[6]
z=[a-b for a,b in zip(eye,aim)]; l=math.hypot(*z); z=[q/l for q in z]
x=[z[2],0,-z[0]]; l=math.hypot(*x); x=[q/l for q in x]
y=[z[1]*x[2]-z[2]*x[1],z[2]*x[0]-z[0]*x[2],z[0]*x[1]-z[1]*x[0]]
t=', '.join('%.7g'%q for q in [x[0],y[0],z[0],x[1],y[1],z[1],x[2],y[2],z[2],*eye])
p=__import__('os').path.dirname(__import__('os').path.dirname(__import__('os').path.abspath(__file__)))+'/props/cat.tscn'; s=open(p,encoding='utf8',newline='').read()
a=s.index('[node name="LeanIn"'); b=s.index('\n[node',a); L=s[a:b]
L=re.sub(r'transform = [^\n]*','transform = Transform3D(%s)'%t,L); L=re.sub(r'\nfov = [^\n]*','',L)
L=re.sub(r'(\nhint = )',r'\nfov = %g\1'%fov,L); open(p,'w',encoding='utf8',newline='').write(s[:a]+L+s[b:])
