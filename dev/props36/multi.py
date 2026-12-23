# Gives a MultiMesh in a scene another mesh, as text, so its many places survive.
import re,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from place import clean,P
for sc,qs in (('room/environment',(('6wm7n','pine_a'),('swxf5','pine_b'))),('room/valley',(('dxalq','tree_a'),('xq1ra','tree_b'),('cdmjt','tree_c')))):
    f=os.path.join(P,sc+'.tscn'); s=open(f,encoding='utf8').read()
    for i,m in qs:
        s=re.sub(r'(\[sub_resource type="MultiMesh" id="MultiMesh_%s"\]\n.*?\nmesh = )[^\n]*'%i,r'\1ExtResource("made_%s")'%m,s,count=1,flags=re.S)
        if 'id="made_%s"]'%m not in s: k=s.index('\n',s.index('[gd_scene'))+1; s=s[:k]+'\n[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/%s.res" id="made_%s"]'%(m,m)+s[k:]
    open(f,'w',encoding='utf8',newline='\n').write(clean(s)); print('MULTI',sc)
f=os.path.join(P,'room','tower_room.tscn'); s=open(f,encoding='utf8').read()
if not re.search(r'name="Boards"[^\n]*\n(?:[^\[\n][^\n]*\n)*layers = 0',s): s=re.sub(r'(\[node name="Boards"[^\n]*\n)',r'\1layers = 0\n',s); s=re.sub(r'(\[node name="Floor" type="CSGCombiner3D"[^\n]*\n)',r'\1layers = 0\n',s)
open(f,'w',encoding='utf8',newline='\n').write(s)
