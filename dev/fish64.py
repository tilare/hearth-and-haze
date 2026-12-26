# Hangs every fish by its nose (dev/props36/make_fish.py says where that is) and writes how each swims into its catch. After `made36.sh fish`.
import json,re,os
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); N=json.load(open(os.path.join(R,'dev/props36/out/noses.json')))
# size compared to the hook, pace, how many, habit
SWIM=dict(ordinary_fish=(.40,.08,3,'remembers'),goldfish=(.42,.08,3,'forgets'),puddle_minnow=(.36,.13,5,'schools'),moonfish=(.45,.05,1,'keeps_late_hours'),ember_koi=(.40,.065,1,'smolders'),frost_char=(.39,.08,1,'keeps_cool'),storm_eel=(.52,.10,1,'winds_around'),mist_ray=(.48,.055,1,'glides'),star_sprat=(.27,.09,5,'keeps_formation'),impossible_fish=(.48,.08,1,'shows_another_side'),pufferfish=(.42,.06,1,'puffs_up'),hermit_crab=(.62,.016,1,''))
NEW=dict(pufferfish=('A pufferfish','It is not angry. It is only round about things.\nTap the glass and it will make its point, all over.'),hermit_crab=('A hermit crab, with teacup','The cup went missing years ago. It has been furnished since,\nand the crab would like to know who is asking.'))
for f,(size,pace,most,habit) in SWIM.items():
    p=os.path.join(R,'fishing/models/%s.tscn'%f); s=open(p,encoding='utf8').read(); at='transform = Transform3D(1, 0, 0, 0, 0.29552, -0.95534, 0, 0.95534, 0.29552, 0, -0.112, 0.042)' if f=='hermit_crab' else 'transform = Transform3D(1, 0, 0, 0, -4.371139e-08, -1, 0, 1, -4.371139e-08, 0, %.4g, 0)'%-N[f]
    if f=='hermit_crab': at='transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.099, 0)'          # by the handle of its cup
    head,rest=re.split(r'(?=\[node name="Model")',s); rest=re.sub(r'(\[node name="Model"[^\n]*\n)(transform[^\n]*\n)?',lambda m:m[1]+at+'\n',rest,count=1); open(p,'w',encoding='utf8',newline='\n').write(head+rest)
    p=os.path.join(R,'fishing/catches/%s.tres'%f)
    if f in NEW: s='[gd_resource type="Resource" script_class="CatchData" format=3]\n\n[ext_resource type="PackedScene" path="res://fishing/models/%s.tscn" id="1_model"]\n[ext_resource type="Script" path="res://fishing/catch_data.gd" id="2_data"]\n\n[resource]\nscript = ExtResource("2_data")\nid = &"%s"\ntitle = "%s"\ntext = "%s"\nkind = 2\nscene = ExtResource("1_model")\n'%((f,f)+NEW[f])
    else: s=open(p,encoding='utf8').read()
    s=re.sub(r'(?m)^(most|swimming_size|pace|habit|walks) = .*\n','',s); s=re.sub(r'\[ext_resource[^\n]*id="habit"\]\n','',s).rstrip()+'\n'
    if habit: s=s.replace('\n[resource]\n','[ext_resource type="Script" path="res://fishing/habits/%s.gd" id="habit"]\n\n[resource]\n'%habit,1)
    s+=('most = %d\n'%most if most>1 else '')+'swimming_size = %g\npace = %g\n'%(size,pace)+('habit = ExtResource("habit")\n' if habit else 'walks = true\n'); open(p,'w',encoding='utf8',newline='\n').write(s)
