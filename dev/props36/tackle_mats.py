# After "bash dev/made36.sh tackle": gives every surface of the rod the shader that bends it (fishing/rod.gdshader),
# with the color of the material the model was made in.
import re,json,os
D=os.path.dirname(os.path.abspath(__file__)); P=os.path.join(D,'..','..'); f=os.path.join(P,'items','fishing_rod.tscn'); s=open(f,encoding='utf8').read()
surfs=[q for n,q,*_ in json.load(open(os.path.join(D,'out','hero_tackle.json'))) if n=='fishing_rod_rod'][0]
node=re.search(r'\[node name="Rod" [^\n]*\n(?:[^\n]+\n)*',s)[0]; clean=re.sub(r'surface_material_override/[^\n]*\n','',node)
for i in re.findall(r'surface_material_override/\d+ = SubResource\("([^"]*)"\)',node): s=re.sub(r'\[sub_resource type="ShaderMaterial" id="%s"\]\n(?:[^\n]+\n)*\n'%re.escape(i),'',s)
m=re.search(r'\[ext_resource type="Shader"[^\n]*path="res://fishing/rod.gdshader" id="([^"]*)"',s); sh=m[1] if m else 'rod_shader'; new=''
if not m: i=s.index('[ext_resource'); s=s[:i]+'[ext_resource type="Shader" path="res://fishing/rod.gdshader" id="rod_shader"]\n'+s[i:]
for i,(path,*_) in enumerate(surfs):
    t=open(os.path.join(P,path.replace('res://','')),encoding='utf8').read(); g=lambda k:re.search(r'shader_parameter/%s = (.*)'%k,t)[1]
    new+='[sub_resource type="ShaderMaterial" id="rod_%d"]\nrender_priority = 0\nshader = ExtResource("%s")\n'%(i,sh)+''.join('shader_parameter/%s = %s\n'%(k,g(k)) for k in('albedo','roughness','metallic'))+'shader_parameter/rod_length = 1.9\nshader_parameter/bend = Vector3(0, 0, 0)\n\n'; clean=clean.rstrip('\n')+'\nsurface_material_override/%d = SubResource("rod_%d")\n'%(i,i)
s=s.replace(node,clean); i=s.index('[sub_resource'); s=s[:i]+new+s[i:]; open(f,'w',encoding='utf8',newline='\n').write(s); print('ROD',len(surfs))
