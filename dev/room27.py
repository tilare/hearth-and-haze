# Puts the props of stage 27 into the tower room, as text. May be run again.
import re,os,math,sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
p='room/tower_room.tscn'; s=open(p,encoding='utf8',newline='').read(); crlf='\r\n' in s; s=s.replace('\r\n','\n')
def tr(x,y,z,yaw):
    a=math.radians(yaw); c,n=math.cos(a),math.sin(a); return 'Transform3D(%.6g, 0, %.6g, 0, 1, 0, %.6g, 0, %.6g, %g, %g, %g)'%(c,n,-n,c,x,y,z)
def res(path,i):
    global s
    if 'path="%s"'%path not in s: k=s.index('[ext_resource'); s=s[:k]+'[ext_resource type="PackedScene" path="%s" id="%s"]\n'%(path,i)+s[k:]
def prop(name,file,t,parent='Props'):
    global s
    if not os.path.exists(file): print('missing',file); return
    res('res://'+file,name.lower()+'_27'); s=re.sub(r'\n\[node name="%s" parent="%s"[^\]]*\]\n(?:[^\[\n].*\n)*'%(name,re.escape(parent)),'\n',s)
    s=s.rstrip('\n')+'\n\n[node name="%s" parent="%s" instance=ExtResource("%s_27")]\n'%(name,parent,name.lower())+('transform = %s\n'%t if t else '')
def move(name,parent,t):
    global s
    s,n=re.subn(r'(\[node name="%s"[^\]]*parent="%s"[^\]]*\]\ntransform = )Transform3D\([^)]*\)'%(name,re.escape(parent)),lambda m:m.group(1)+t,s); assert n==1,(name,n)
def spot(name,t,charm,likes,hates=()):
    global s
    s=re.sub(r'\n\[node name="%s" type="Marker3D" parent="CatSpots"[^\]]*\]\n(?:[^\[\n].*\n)*'%name,'\n',s); i=re.search(r'path="res://characters/cat_spot.gd" id="([^"]+)"',s).group(1)
    n='\n[node name="%s" type="Marker3D" parent="CatSpots"]\ntransform = %s\ngizmo_extents = 0.3\nscript = ExtResource("%s")\ncharm = %s\nlikes = Array[StringName]([%s])\n'%(name,t,i,charm,', '.join('&"%s"'%q for q in likes)); k=s.index('[node name="Furnishings" parent="."'); s=s[:k]+n.lstrip('\n')+'\n'+s[k:]
d=math.radians(40); prop('FishingSpot','props/fishing_spot.tscn',tr(math.sin(d)*3.1,0,-5.9-math.cos(d)*3.1,-40))
prop('Keepsakes','fishing/keepsakes.tscn','','.')
exec(open('dev/room27_more.py',encoding='utf8').read()) if os.path.exists('dev/room27_more.py') else None
s=re.sub(r'\n{3,}','\n\n',s); open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s); print('room ok')
