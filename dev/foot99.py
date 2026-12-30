# The body of the foot of the wall (node WallFoot in room/tower_room.tscn), so that nobody tiny steps into its stones.
# Run again after changing FREE, LEDGE or OUT in props36/make_stonework.py: python dev/foot99.py
import re,math,os
os.chdir(os.path.dirname(os.path.abspath(__file__))); s=open('props36/make_stonework.py',encoding='utf8').read(); R=float(re.search(r'^R=([\d.]+)',s,re.M)[1])
FREE=eval(re.search(r'^FREE=(\[.*\])',s,re.M)[1]); LEDGE=float(re.search(r'LEDGE=([\d.]+)',s)[1]); FACE=R-.045; H=LEDGE+.30; DEEP=.18; f='../room/tower_room.tscn'; t=open(f,encoding='utf8').read()
t=re.sub(r'\[sub_resource type="BoxShape3D" id="foot99_\d+"\]\n.*?\n\n','',t,flags=re.S); t=re.sub(r'\[node name="[^"]*" type="[^"]*" parent="(?:\.|WallFoot)" groups=\["foot99"\]\]\n(?:.+\n)*\n?','',t)
subs=[]; nodes=['[node name="WallFoot" type="StaticBody3D" parent="." groups=["foot99"]]\ncollision_mask = 0\n\n']; k=0
for (a,wa),(b,wb) in zip(FREE,FREE[1:]+FREE[:1]):
    a0=a+math.degrees(wa/R); L=(b-math.degrees(wb/R)-a0)%360; n=math.ceil(L/7.5); w=2*FACE*math.sin(math.radians(L/n/2)); subs.append('[sub_resource type="BoxShape3D" id="foot99_%d"]\nsize = Vector3(%.4f, %.3f, %.2f)\n\n'%(a,w,H,DEEP))
    for i in range(n):
        k+=1; g=math.radians(a0+(i+.5)*L/n); r=FACE+DEEP/2; c,d=math.cos(g),math.sin(g)
        nodes.append('[node name="Shape%d" type="CollisionShape3D" parent="WallFoot" groups=["foot99"]]\ntransform = Transform3D(%.6f, 0, %.6f, 0, 1, 0, %.6f, 0, %.6f, %.4f, %.3f, %.4f)\nshape = SubResource("foot99_%d")\n\n'%(k,c,-d,d,c,d*r,LEDGE-H/2,-c*r,a))
i=t.index('[node name='); t=t[:i]+''.join(subs)+t[i:]; i=t.index('[node name="Plaster" '); t=t[:i]+''.join(nodes)+t[i:]
open(f,'w',encoding='utf8',newline='\n').write(t); print('FOOT',k,'boxes')
