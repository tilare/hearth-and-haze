# Text edits that put the land behind the tower and the birds into the scenes: nodes for the meshes of
# make_valley.py (needs numpy: bash dev/np.sh props36/put_south.py). May run again at any time.
import os,re,sys
D=os.path.dirname(os.path.abspath(__file__)); P=os.path.join(D,'..','..'); sys.path.insert(0,D)
from place import clean
from terrain import SOUTH_FIELDS as SOUTH
f=os.path.join(P,'room/valley.tscn'); s=open(f,encoding='utf8').read()
s=re.sub(r'(?ms)^\[node name="South[^\n]*\n.*?(?=^\[|\Z)','',s); s=re.sub(r'(?m)^\[ext_resource [^\n]*id="made_(valley_south|mountains_south\w*)"\]\n','',s)
ext='';nodes=''
for m in('valley_south',): ext+='[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/%s.res" id="made_%s"]\n'%(m,m); nodes+='[node name="South%s" type="MeshInstance3D" parent="."]\ncast_shadow = 0\ngi_mode = 0\nmesh = ExtResource("made_%s")\n\n'%('Land',m)
i=s.index('\n',s.index('[gd_scene'))+1; s=s[:i]+'\n'+ext+s[i:].lstrip('\n'); s=s.rstrip('\n')+'\n\n'+nodes
open(f,'w',encoding='utf8',newline='\n').write(s)
f=os.path.join(P,'climate/weather_effects.tscn'); s=open(f,encoding='utf8').read()
if 'made_valley_bird' not in s:
    s=s.replace('mesh = SubResource("ArrayMesh_aov0h")','mesh = ExtResource("made_valley_bird")'); s=re.sub(r'(?ms)^\[sub_resource type="ArrayMesh" id="ArrayMesh_aov0h"\]\n.*?(?=^\[)','',s); i=s.index('\n',s.index('[gd_scene'))+1; s=s[:i]+'\n[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/valley_bird.res" id="made_valley_bird"]\n'+s[i:].lstrip('\n'); open(f,'w',encoding='utf8',newline='\n').write(s)
print('SOUTH',len(SOUTH),'fields')
