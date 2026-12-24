# Ran once: writes the scenes of the new seats, puts them into the room and makes the niche. From the project folder.
import re,math
def tr(at=(0,0,0),yaw=0):
    c,s=math.cos(math.radians(yaw)),math.sin(math.radians(yaw)); return 'Transform3D(%.6g, 0, %.6g, 0, 1, 0, %.6g, 0, %.6g, %g, %g, %g)'%(c,s,-s,c,*at)
def scene(file,root,uid,prompt,mesh,boxes,use,use_at,eye,look,exit,pitch,lines,yaw=180,cushion=None,cat=None,crossed=False,sound='bump_wood',tilt=1.6,rock=True):
    o=['[gd_scene format=3]\n','[ext_resource type="Script" path="res://props/plain_seat.gd" id="1"]','[ext_resource type="Script" path="res://interaction/interactable.gd" id="2"]','[ext_resource type="Script" path="res://interaction/seat.gd" id="3"]','[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/%s.res" id="made_%s"]\n'%(mesh[1],mesh[1])]
    for i,(s,at) in enumerate(boxes): o.append('[sub_resource type="BoxShape3D" id="solid%d"]\nsize = Vector3(%g, %g, %g)\n'%(i,*s))
    o.append('[sub_resource type="BoxShape3D" id="use"]\nsize = Vector3(%g, %g, %g)\n'%use)
    np=' node_paths=PackedStringArray("cushion")' if cushion else ''
    o.append('[node name="%s" type="Node3D"%s]\nscript = ExtResource("1")\nlines = Array[String]([%s])'%(root,np,', '.join('"%s"'%l for l in lines)))
    if cushion: o.append('cushion = NodePath("%s")'%cushion)
    if cat: o.append('cat_lines = Array[String]([%s])'%', '.join('"%s"'%l for l in cat))
    o.append('\n[node name="Visual" type="Node3D" parent="."]\n\n[node name="%s" type="MeshInstance3D" parent="Visual"]\nmesh = ExtResource("made_%s")\n'%mesh)
    o.append('[node name="Body" type="StaticBody3D" parent="."]\ncollision_mask = 0\n')
    for i,(s,at) in enumerate(boxes): o.append('[node name="Shape%d" type="CollisionShape3D" parent="Body"]\ntransform = %s\nshape = SubResource("solid%d")\n'%(i,tr(at),i))
    o.append('[node name="Use" type="Area3D" parent="."]\ncollision_layer = 2\ncollision_mask = 0\nmonitoring = false\nscript = ExtResource("2")\nid = &"%s"\nprompt = "%s"\nreach = 2.6\n\n[node name="Shape" type="CollisionShape3D" parent="Use"]\ntransform = %s\nshape = SubResource("use")\n'%(uid,prompt,tr(use_at)))
    o.append('[node name="Seat" type="Node3D" parent="." node_paths=PackedStringArray("eye", "exit", "interactable")]\nscript = ExtResource("3")\neye = NodePath("../Eye")\nexit = NodePath("../Exit")\ninteractable = NodePath("../Use")\nyaw_limit = %g\nrest_pitch = %g%s\n'%(math.radians(yaw),math.radians(pitch),'\ncross_legged = true' if crossed else ''))
    o.append('[node name="Eye" type="Marker3D" parent="."]\ntransform = %s\n\n[node name="Exit" type="Marker3D" parent="."]\ntransform = %s\n'%(tr(eye,look),tr(exit)))
    open('props/%s.tscn'%file,'w',encoding='utf8',newline='\n').write('\n'.join(o))
scene('stool','Stool','stool','Sit on the stool',('Stool','stool'),[((.40,.42,.40),(0,.21,0))],(.46,.30,.46),(0,.36,0),(0,1.12,0),180,(0,.02,.62),-6,["A stool. It supports you, which is more than can be said for most advisers.","Three legs, no opinions. You sit.","From here the apothecary table looks like a career."],cat=["The cat has the stool. The cat has always had the stool.","You could ask the cat to move. You could also ask the mountains."],tilt=2.4)
scene('hearth_cushion','HearthCushion','hearth_cushion','Sit down by the fire',('Cushion','cushion_wine'),[((.42,.12,.42),(0,.06,0))],(.60,.30,.60),(0,.13,0),(0,.93,0),180,(0,.02,-.66),2,["You sit down by the fire, as people did before there were chairs, and after a few drinks.","The cushion exhales. So do you.","Close enough to feel the fire, far enough to keep the beard."],cushion='Visual/Cushion',crossed=True,sound='bump_soft')
scene('garden_chair','GardenChair','garden_chair','Sit in the other chair',('Chair','garden_chair'),[((.50,.44,.48),(0,.22,0)),((.50,.50,.10),(0,.69,-.22))],(.66,.96,.60),(0,.48,0),(0,1.16,.0),180,(0,.02,.62),-6,["The other chair. It does not rock, and is at peace with that.","A chair for company. Today the company is you.","Two chairs, one lantern, one valley. The arithmetic of a good evening."])
scene('window_seat','WindowSeat','window_seat','Climb into the window',('Seat','window_seat'),[((1.50,.46,1.10),(0,.23,.18)),((.12,2.3,.12),(-.80,1.6,.24)),((.12,2.3,.12),(.80,1.6,.24))],(1.40,.55,.92),(0,.66,.20),(-.10,1.40,.14),0,(0,.02,1.16),-4,["You fold yourself into the window. The tower politely looks the other way.","Half indoors, half weather. The best half of both.","Somewhere down there, somebody is looking up and wondering who has the time."],crossed=True,rock=False)
# ---- into the room
f='room/tower_room.tscn'; s=open(f,encoding='utf8').read()
def drop(s,path):
    p,n=path.rsplit('/',1) if '/' in path else ('.',path); q=re.escape(path)
    return re.sub(r'(?ms)^\[node name="%s" [^\n]*parent="%s"[^\n]*\n.*?(?=^\[)|^\[node [^\n]*parent="%s(?:/[^"]*)?"[^\n]*\n.*?(?=^\[|\Z)'%(re.escape(n),re.escape(p),q),'',s)
s=drop(s,'Decor/Stool'); s=drop(s,'Window/Sill')
a='-3.9597979, 1.95, -3.9597979)'; assert s.count(a)==1
k=.38*math.sqrt(.5); s=s.replace(a,'%.5f, 1.95, %.5f)'%(-3.9597979-k,-3.9597979-k))
k=5.37*math.sqrt(.5); cut='[node name="WindowCut2" type="CSGBox3D" parent="Shell"]'; assert s.count(cut)==1
s=s.replace(cut,'[node name="NicheCut" type="CSGBox3D" parent="Shell"]\ntransform = Transform3D(0.70710677, 0, 0.70710677, 0, 1, 0, -0.70710677, 0, 0.70710677, %.5f, 0.78, %.5f)\noperation = 2\nsize = Vector3(1.5, 0.68, 1.2)\nmaterial = ExtResource("2_pucur")\n\n'%(-k,-k)+cut)
i=s.rindex('[ext_resource'); i=s.index('\n',i)+1
s=s[:i]+''.join('[ext_resource type="PackedScene" path="res://props/%s.tscn" id="%s_48"]\n'%(n,n) for n in('stool','hearth_cushion','garden_chair','window_seat'))+'[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/cushion_sage.res" id="cushion_sage_48"]\n'+s[i:]
rt=math.sqrt(.5); add='''
[node name="Stool" parent="Props" node_paths=PackedStringArray("cat_spot") instance=ExtResource("stool_48")]
transform = %s
cat_spot = NodePath("../../CatSpots/Stool")

[node name="HearthCushion" parent="Props" instance=ExtResource("hearth_cushion_48")]
transform = %s

[node name="HearthCushion2" parent="Props" instance=ExtResource("hearth_cushion_48")]
transform = %s
other_look = ExtResource("cushion_sage_48")

[node name="GardenChair" parent="Props" instance=ExtResource("garden_chair_48")]
transform = %s

[node name="WindowSeat" parent="Props" instance=ExtResource("window_seat_48")]
transform = Transform3D(0.70710677, 0, 0.70710677, 0, 1, 0, -0.70710677, 0, 0.70710677, -3.9597979, 0, -3.9597979)
'''%(tr((1.6,0,3.0),40),tr((3.05,.014,-.98),68),tr((3.05,.014,.16),94),tr((2.42,0,-6.62),160))
s=s.rstrip('\n')+'\n'+add
s=s.replace('0.08716, 0, 1, 0, -0.08716, 0, -0.99619, 1.6, 0, -7)','0.08716, 0, 1, 0, -0.08716, 0, -0.99619, 1.35, 0, -7)').replace('2.34, 0, -6.95)','1.95, 0, -7.25)')
c=re.search(r'\[node name="WindowSill"[^\n]*\n(transform = [^\n]*)',s); s=s.replace(c[1],c[1].replace('-3.8, 1.097, -3.8)','%.4f, 0.525, %.4f)'%(-3.9598+rt*.48+rt*.30,-3.9598-rt*.48+rt*.30)))
g=re.search(r'\[node name="Stool" type="Marker3D"[^\n]*\n(?:[^\n\[]+\n)*',s)[0]; s=s.replace(g,re.sub(r'(\[node name="Stool" type="Marker3D"[^\n]*?)\]\n',r'\1 node_paths=PackedStringArray("seat")]\n',g)+'seat = NodePath("../../Props/Stool/Seat")\n')
open(f,'w',encoding='utf8',newline='\n').write(s)
f='room/furnishings.tscn'; s=open(f,encoding='utf8').read(); s=drop(drop(s,'WindowChest'),'WindowChestBody'); open(f,'w',encoding='utf8',newline='\n').write(s)
f='room/balcony.tscn'; s=open(f,encoding='utf8').read(); m=re.search(r'\[node name="LemonTree" [^\n]*\n',s)[0]; s=s.replace(m,m+'transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0.27, 0, 0.18)\n').replace('2.45, 0.18, -6.1)','2.72, 0.18, -5.92)'); open(f,'w',encoding='utf8',newline='\n').write(s)
