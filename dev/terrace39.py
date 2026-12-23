# Opens the railing of the balcony to the west and adds the terrace: floor, railing, limits. As text; may run again.
import re,os,math
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
def rd(p): return open(p,encoding='utf8').read()
def wr(p,s): open(p,'w',encoding='utf8',newline='\n').write(s)
C=(0,-5.9); R=3.1; T=(-4.730,-7.123); RT=2.15
def pol(m,a,r): a=math.radians(a); return m[0]+math.sin(a)*r,m[1]-math.cos(a)*r
p='room/balcony.tscn'; s=rd(p); B=re.split(r'(?m)^(?=\[)',s)
def is_(b,name,parent): return b.startswith('[node name="%s" '%name) and 'parent="%s"'%parent in b.split('\n')[0]
gone=[('Shape','BalconyLimit'),('Shape2','BalconyLimit'),('Shape3','BalconyLimit'),('Shape','RailBody'),('Shape2','RailBody'),('Shape3','RailBody')]
if 'name="TerraceRailing"' not in s:
    B=[b for b in B if not any(is_(b,*g) for g in gone)]
    s=''.join(B); sub=[]; nodes=[]
    def box(n,parent,name,L,h,w,at,a,y):
        i='terrace_%d'%len(sub); sub.append('[sub_resource type="BoxShape3D" id="%s"]\nsize = Vector3(%.4f, %g, %g)\n\n'%(i,L,h,w)); g=math.radians(-a); c,z=math.cos(g),math.sin(g)
        nodes.append('[node name="%s" type="CollisionShape3D" parent="%s"]\ntransform = Transform3D(%.6f, 0, %.6f, 0, 1, 0, %.6f, 0, %.6f, %.4f, %g, %.4f)\nshape = SubResource("%s")\n\n'%(name,parent,c,z,-z,c,at[0],y,at[1],i))
    e=math.degrees(math.atan2(C[0]-T[0],-(C[1]-T[1])))
    # what is left of the old railing beside the opening, and the round of the new one
    arcs=[(C,R,-101,-93.4,1)]+[(T,RT,e+26.0+i*(308/15),e+26.0+(i+1)*(308/15),0) for i in range(15)]
    for k,(m,r,a0,a1,_) in enumerate(arcs):
        L=2*r*math.sin(math.radians((a1-a0)/2)); a=(a0+a1)/2; at=pol(m,a,r*math.cos(math.radians((a1-a0)/2)))
        box(None,'BalconyLimit','Terrace%d'%(k+1),L+.12,5,.2,at,a,2.5); h=1.05 if m is C else .82; box(None,'RailBody','Terrace%d'%(k+1),L+.04,h,.2,at,a,h/2)
    # floor
    nodes.append('[node name="TerraceSlab" type="CSGCylinder3D" parent="BalconyFloor"]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, %g, -0.185, %g)\nradius = 2.3\nheight = 0.35\nsides = 40\nmaterial = ExtResource("1_mo33c")\n\n'%T)
    for n in('TerraceRailing','TerraceFloor','TerraceUnder'): nodes.append('[node name="%s" type="MeshInstance3D" parent="."]\n\n'%n)
    i=s.index('[node '); s=s[:i]+''.join(sub)+s[i:].rstrip('\n')+'\n\n'+''.join(nodes)
    # the washing line hangs on the east side now, where nobody walks: turned about the upright axis
    g=2*math.atan2(.10,1.55)*-1
    a=(-2.50,-5.95); b=(2.50,-5.95)
    def move(x,z): dx,dz=x-a[0],z-a[1]; c,k=math.cos(g),math.sin(g); return b[0]+c*dx+k*dz, b[1]-k*dx+c*dz
    def turned(x,y,z): c,k=math.cos(g),math.sin(g); u,w=move(x,z); return 'transform = Transform3D(%.6f, 0, %.6f, 0, 1, 0, %.6f, 0, %.6f, %.5f, %.5f, %.5f)'%(c,k,-k,c,u,y,w)
    s=re.sub(r'(\[node name="WashingLine"[^\n]*\n)',lambda m:m[1]+turned(0,0,0)+'\n',s)
    def sock(m): v=[float(q) for q in m[2].split(',')][9:]; return m[1]+turned(*v)
    s=re.sub(r'(\[node name="Sock\d"[^\n]*\n(?:unique[^\n]*\n)?)transform = Transform3D\(([^)]*)\)',sock,s); s=s.replace('\n\n\n','\n\n'); wr(p,s)
    k=rd('fishing/keepsakes.tscn'); k=re.sub(r'(\[node name="SpareSock"[^\n]*\n)transform = Transform3D\(([^)]*)\)',sock,k)
    # the signpost would stand in the way
    k=re.sub(r'(\[node name="Signpost"[^\n]*\n)transform = Transform3D\(([^)]*)\)',lambda m:m[1]+'transform = Transform3D(%s, %g, 1.42, %g)'%(', '.join(m[2].split(', ')[:9]),T[0]+.92,T[1]-1.58),k); wr('fishing/keepsakes.tscn',k)
r=rd('room/tower_room.tscn')
if 'name="HotTub"' not in r:
    o=(-.968,-.25); x,z=T[0]+o[0]*.66,T[1]+o[1]*.66; ex,ez=-o[0],-o[1]
    i=r.index('[ext_resource'); r=r[:i]+'[ext_resource type="PackedScene" path="res://props/hot_tub.tscn" id="hottub_39"]\n'+r[i:]
    i=r.index('[node name="Keepsakes" '); r=r[:i]+'[node name="HotTub" parent="Props" instance=ExtResource("hottub_39")]\ntransform = Transform3D(%g, 0, %g, 0, 1, 0, %g, 0, %g, %.4f, 0, %.4f)\n\n'%(ez,ex,-ex,ez,x,z)+r[i:]; wr('room/tower_room.tscn',r)
print('terrace')
