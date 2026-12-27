# The chessboard as something to play with, written into props/chessboard.tscn: a whole set, trays, light on the squares, close-up. Ran once.
import re
f='props/chessboard.tscn'; s=open(f,encoding='utf8').read(); assert 'Tray' not in s
def res(name): return re.search(r'name="%s"[^\[]*?mesh = ExtResource\("([^"]+)"\)'%name,s)[1]
bp,wp=res('BlackPawn6'),res('WhitePawn1')
s=s.replace('name="BlackBishop3"','name="BlackPawn8"').replace('mesh = ExtResource("round_030")','mesh = ExtResource("%s")'%bp)
s=re.sub(r'\[ext_resource [^\n]*id="round_030"\]\n','',s)
i=s.index('[node name="CushionA"'); turn='-0.996, 0, %s, 0, 1, 0, %s, 0, -0.996, 0, 0, 0'
s=s[:i]+''.join('[node name="WhitePawn%d" type="MeshInstance3D" parent="Visual/Pieces"]\ntransform = Transform3D(%s)\nmesh = ExtResource("%s")\nmetadata/square = ""\n\n'%(n,turn%(a,b),wp) for n,a,b in((7,'0.0893','-0.0893'),(8,'-0.0893','0.0893')))+s[i:]
# where the taken ones stand: x .290 or .336, eight in a row
def at(name,x,row):
    global s
    p=re.compile(r'(name="%s"[^\n]*\ntransform = Transform3D\()([^)]*)\)'%name); m=p.search(s); v=[q.strip() for q in m[2].split(',')]; v[9:]=[str(x),'-0.0415',str(round((row-3.5)*.046,4))]; s=s[:m.start()]+m[1]+', '.join(v)+')'+s[m.end():]
for k,n in enumerate(['WhiteRook1','WhiteBishop2','WhiteQueen1','WhiteRook2','WhitePawn7','WhitePawn8']): at(n,.290,k+1)
for k,n in enumerate(['BlackPawn6','BlackPawn7','BlackPawn8']): at(n,-.290,6-k)
i=s.index('[node name="CushionA"')
s=s[:i]+'''[node name="TrayWhite" type="MeshInstance3D" parent="Visual"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0.31, 0, 0)

[node name="TrayBlack" type="MeshInstance3D" parent="Visual"]
transform = Transform3D(-1, 0, 0, 0, 1, 0, 0, 0, -1, -0.31, 0, 0)

[node name="Light" type="MeshInstance3D" parent="Visual"]
unique_name_in_owner = true
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.2928, 0)
visible = false
cast_shadow = 0
mesh = SubResource("light_mesh")

'''+s[i:]
s=s.replace('[sub_resource type="BoxShape3D" id="cushion_43"]','''[sub_resource type="ShaderMaterial" id="light_look"]
render_priority = 0
shader = ExtResource("light_shader")

[sub_resource type="PlaneMesh" id="light_mesh"]
material = SubResource("light_look")
size = Vector2(0.368, 0.368)

[sub_resource type="BoxShape3D" id="trays_71"]
size = Vector3(0.77, 0.28, 0.44)

[sub_resource type="BoxShape3D" id="cushion_43"]''',1)
s=s.replace('size = Vector3(0.56, 0.42, 0.56)','size = Vector3(0.82, 0.42, 0.56)')
s=s.replace('[ext_resource type="Script" path="res://interaction/seat.gd" id="seat_43"]','''[ext_resource type="Script" path="res://interaction/seat.gd" id="seat_43"]
[ext_resource type="Script" path="res://interaction/lean_in.gd" id="lean_71"]
[ext_resource type="Shader" path="res://props/chess/board_light.gdshader" id="light_shader"]
[ext_resource type="AudioStream" path="res://assets/audio/effects/chess_place.wav" id="snd_place"]''')
s=s.replace('[node name="Interactable" type="Area3D" parent="."','''[node name="Trays" type="CollisionShape3D" parent="Body"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.14, 0)
shape = SubResource("trays_71")

[node name="Interactable" type="Area3D" parent="."''',1)
s=s.replace('[node name="WhiteSeat" type="Node3D"','''[node name="LeanIn" type="Node3D" parent="." node_paths=PackedStringArray("interactable")]
unique_name_in_owner = true
transform = Transform3D(1, 0, 0, 0, 0.6, 0.8, 0, -0.8, 0.6, 0, 0.75, 0.4)
script = ExtResource("lean_71")
interactable = NodePath("../Interactable")
fov = 52.0
from_seat = true
hears = true

[node name="Sound" type="AudioStreamPlayer3D" parent="."]
unique_name_in_owner = true
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.3, 0)
stream = ExtResource("snd_place")
volume_db = -12.0
max_db = -8.0
unit_size = 3.0
max_polyphony = 4
bus = &"Effects"

[node name="WhiteSeat" type="Node3D"''',1)
open(f,'w',encoding='utf8',newline='\n').write(s)
