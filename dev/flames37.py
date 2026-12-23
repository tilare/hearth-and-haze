# Puts the candle flame of flames37.gd on every node that still shows a cone of flame_core.
import re,os
P=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')
SKIP=('Star','Star2')
for f in('props/fireplace','props/small_door','props/table_lantern','room/tower_room'):
    p=os.path.join(P,f+'.tscn'); s=open(p,encoding='utf8').read(); m=re.search(r'\[ext_resource [^\n]*materials/flame_core\.tres" id="([^"]*)"\]\n',s)
    if not m: continue
    n=0; blocks=re.split(r'(?m)^(?=\[)',s)
    for i,b in enumerate(blocks):
        if b.startswith('[node') and 'material_override = ExtResource("%s")'%m[1] in b:
            b=re.sub(r'material_override = [^\n]*\n','',b); b=re.sub(r'mesh = [^\n]*','mesh = ExtResource("candle_flame")',b); n+=1
            if 'cast_shadow' not in b: b=b.replace('mesh =','cast_shadow = 0\nmesh =')
            if 'small_door' in f: b=re.sub(r'transform = [^\n]*','transform = Transform3D(0.5, 0, 0, 0, 0.42, 0, 0, 0, 0.5, -0.075, 0.026, 0.021)',b)
            if 'table_lantern' in f: b=re.sub(r'transform = [^\n]*','transform = Transform3D(1.15, 0, 0, 0, 1.15, 0, 0, 0, 1.15, 0, 0.016, 0)',b)
            blocks[i]=b
    s=''.join(blocks).replace(m[0],'[ext_resource type="ArrayMesh" path="res://assets/models/wizard_props/candle_flame.res" id="candle_flame"]\n'); s=re.sub(r'\[ext_resource [^\n]*id="(round_\d+)"\]\n',lambda q:q[0] if 'ExtResource("%s")'%q[1] in s else '',s); open(p,'w',encoding='utf8',newline='\n').write(s); print('FLAME NODES',f,n)
