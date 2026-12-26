# Writes room/high_shelf.tscn: the six pieces of the high shelf, the titles on its books and who lives there. May run
# again after `bash made36.sh shelf`; it overwrites hand edits there. The first time it takes the old shelf out of the furnishings.
import json,math,os,re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')); M='assets/models/wizard_props/'
q=json.load(open('dev/props36/out/shelf_labels.json')); ext={}; o=[]
def res(kind,path): ext.setdefault(path,(kind,'r%d'%(len(ext)+1))); return 'ExtResource("%s")'%ext[path][1]
def T3(R,p): return 'transform = Transform3D(%s)'%', '.join('%.6g'%x for x in [*R[0],*R[1],*R[2],*p])
def mesh(n): return res('ArrayMesh','res://'+M+n+'.res')
FONT='res://assets/fonts/im_fell_english/IMFellEnglishSC-Regular.ttf'
def title(l,name,parent,font):
    c=[int(l['color'][j:j+2],16)/255 for j in(0,2,4)]
    return '[node name="%s" type="Label3D" parent="%s"]\n%s\nvisibility_range_end = 2.2\npixel_size = %.6g\nshaded = true\nmodulate = Color(%.3g, %.3g, %.3g, 1)\noutline_modulate = Color(0, 0, 0, 0)\ntext = %s\nfont = %s\nfont_size = 64\noutline_size = 0\n'%(name,parent,T3(l['R'],l['pos']),l['size']/64,*c,json.dumps(l['text']),font)
o.append('[node name="HighShelf" type="Node3D"]\n')
for i in range(6):
    a=math.radians(217.5+15*i); r=5.30; o.append('[node name="Segment%d" type="MeshInstance3D" parent="."]\n%s\nmesh = %s\n'%(i+1,T3([[math.cos(a),0,-math.sin(a)],[0,1,0],[math.sin(a),0,math.cos(a)]],(math.sin(a)*r,2.92,-math.cos(a)*r)),mesh('shelf_%d'%i)))
    for k in('lights','glass'):
        n='shelf_%s_%d'%(k,i)
        if os.path.exists(M+n+'.res'): o.append('[node name="%s" type="MeshInstance3D" parent="Segment%d"]\ncast_shadow = 0\ngi_mode = 0\nmesh = %s\n'%(k.capitalize(),i+1,mesh(n)))
    for k,l in enumerate([l for l in q['labels'] if l['seg']==i]):
        o.append(title(l,'Title%d'%(k+1),'Segment%d'%(i+1),res('FontFile',FONT)))
for i,(x,y,z) in enumerate([(-.58,.104,.03),(-.50,.164,-.02)]): # the candles of the fifth piece
    a=math.radians(277.5); o.append('[node name="Flame%d" type="MeshInstance3D" parent="."]\n%s\ncast_shadow = 0\nmesh = %s\n'%(i+1,T3([[1,0,0],[0,1,0],[0,0,1]],(math.sin(a)*5.30+math.cos(a)*x-math.sin(a)*z,2.92+y+.012,-math.cos(a)*5.30+math.sin(a)*x+math.cos(a)*z)),mesh('candle_flame')))
o.append('[node name="Folk" type="Node3D" parent="."]\nscript = %s\n'%res('Script','res://room/shelf_folk.gd'))
for f in q['folk']:
    a=math.radians(217.5+15*f['seg']); X=(math.cos(a),math.sin(a)); Z=(-math.sin(a),math.cos(a)); x,y,z=f['pos']; t=a*-1+math.radians(f['yaw']); k=f['size']; c,s=math.cos(t)*k,math.sin(t)*k
    o.append('[node name="%s" type="MeshInstance3D" parent="Folk"]\n%s\ncast_shadow = 0\ngi_mode = 0\nvisibility_range_end = 9.0\nmesh = %s\nmetadata/mood = &"%s"\n'%(f['mesh'][5:].capitalize(),T3([[c,0,s],[0,k,0],[-s,0,c]],(math.sin(a)*5.30+X[0]*x+Z[0]*z,2.92+y,-math.cos(a)*5.30+X[1]*x+Z[1]*z)),mesh(f['mesh']),f['mood']))
f='room/furnishings.tscn'; s=open(f,encoding='utf8').read()
if 'high_shelf.tscn' not in s:
    s=re.sub(r'(?m)^\[node name="Segment\d" [^\[]*','',s); s=re.sub(r'(?m)^\[ext_resource [^\n]*id="round_00[0-5]"\]\n','',s)
    s=s.replace('[node name="HighShelf" type="Node3D" parent="." unique_id=1912955060]','[node name="HighShelf" parent="." unique_id=1912955060 instance=ExtResource("high_shelf")]').replace('\n[ext_resource','\n[ext_resource type="PackedScene" path="res://room/high_shelf.tscn" id="high_shelf"]\n[ext_resource',1); open(f,'w',encoding='utf8',newline='\n').write(s)
open('room/high_shelf.tscn','w',encoding='utf8',newline='\n').write('[gd_scene format=3]\n\n'+''.join('[ext_resource type="%s" path="%s" id="%s"]\n'%(k,p,i) for p,(k,i) in ext.items())+'\n'+'\n'.join(o)); print('SHELF',len(q['labels']),'titles',len(q['folk']),'residents')

f='props/fireplace.tscn'; s=open(f,encoding='utf8').read(); s=re.sub(r'(?m)^\[node name="MantelTitle[^\[]*','',s); s=re.sub(r'\[ext_resource [^\n]*id="mantel_font"\]\n','',s)
s=s.replace('\n[ext_resource','\n[ext_resource type="FontFile" path="%s" id="mantel_font"]\n[ext_resource'%FONT,1); i=s.index('[node',s.index('[node name="Books"')+5)
s=s[:i]+'\n'.join(title(l,'MantelTitle%d'%(k+1),'Visual/Books','ExtResource("mantel_font")') for k,l in enumerate(l for l in q['labels'] if l['seg']==9))+'\n'+s[i:]; open(f,'w',encoding='utf8',newline='\n').write(s)
