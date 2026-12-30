# The curiosities on the two shelves above the apothecary table: writes their scenes in props/ and puts them into the
# room, as text. May run again; hand edits in the five scenes are lost then. Models: made36.sh curios
import os,re,math
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
M='res://assets/models/wizard_props/%s.res'; A='res://assets/audio/effects/%s.wav'; C='res://props/curiosities/%s.tres'; FONT='res://assets/fonts/im_fell_english/IMFellEnglishSC-Regular.ttf'
g=lambda *v:', '.join('%g'%round(x,6) for x in v)
def T(x=0,y=0,z=0,s=1,rx=0,ry=0):
    a,b=math.radians(rx),math.radians(ry); ca,sa,cb,sb=math.cos(a),math.sin(a),math.cos(b),math.sin(b)
    return 'Transform3D(%s)'%g(cb*s,sb*sa*s,sb*ca*s,0,ca*s,-sa*s,-sb*s,cb*sa*s,cb*ca*s,x,y,z)
class Scene:
    def __init__(s,name,root,script): s.name=name; s.ext={}; s.sub=[]; s.body=[]; s.n=0; s.body.append(f'[node name="{root}" type="Node3D"]\nscript = {s.res("Script",script)}\n'); s.node('Visual')
    def res(s,kind,path):
        if path not in s.ext: s.ext[path]=(kind,'%d_%s'%(len(s.ext)+1,re.sub(r'\W','',os.path.basename(path).split('.')[0])[:12]))
        return 'ExtResource("%s")'%s.ext[path][1]
    def subr(s,kind,**kw): s.n+=1; i=f'{kind}_{s.n}'; s.sub.append(f'[sub_resource type="{kind}" id="{i}"]\n'+''.join(f'{k} = {v}\n' for k,v in kw.items())); return f'SubResource("{i}")'
    def node(s,name,kind='Node3D',parent='.',at=None,unique=False,groups='',paths='',**kw):
        h=f'[node name="{name}" type="{kind}" parent="{parent}"'+(f' node_paths=PackedStringArray({paths})' if paths else '')+']\n'
        s.body.append(h+('unique_name_in_owner = true\n' if unique else '')+(f'transform = {at}\n' if at else '')+''.join(f'{k.replace("__","/")} = {v}\n' for k,v in kw.items()))
    def mesh(s,name,mesh,parent='Visual',at=None,unique=False,**kw): s.node(name,'MeshInstance3D',parent,at,unique,mesh=s.res('ArrayMesh',M%mesh),**kw)
    def sound(s,name,wav,db,at=None,unit=2.0,auto=False,bus='Effects',**kw):
        if auto: kw['autoplay']='true'
        s.node(name,'AudioStreamPlayer3D','.',at,True,stream=s.res('AudioStream',A%wav),volume_db=db,unit_size=unit,max_db=0.0,bus=f'&"{bus}"',**kw)
    def use(s,id,prompt,size,at,eye,hint,fov,only=False):
        s.node('Interactable','Area3D','.',None,collision_layer=2,collision_mask=0,monitoring='false',script=s.res('Script','res://interaction/interactable.gd'),id=f'&"{id}"',prompt=f'"{prompt}"')
        s.node('Shape','CollisionShape3D','Interactable',at,shape=s.subr('BoxShape3D',size='Vector3(%s)'%g(*size)))
        s.node('LeanIn','Node3D','.',eye,paths='"interactable"',script=s.res('Script','res://interaction/lean_in.gd'),interactable='NodePath("../Interactable")',hint=f'"{hint}        [{{put_away}}]  Step back"',fov=fov,**({'only_one':'true'} if only else {}))
    def words(s,name,text,parent,at,size,pixel,color='Color(0.2, 0.14, 0.16, 1)',**kw): s.node(name,'Label3D',parent,at,pixel_size=pixel,shaded='true',modulate=color,text='"%s"'%text.replace('\n','\\n'),font=s.res('FontFile',FONT),font_size=size,outline_size=0,line_spacing=-6.0,**kw)
    def light(s,name,parent,at,color,energy,reach): s.node(name,'OmniLight3D',parent,at,True,light_color=f'Color({color}, 1)',light_energy=energy,light_specular=0.15,omni_range=reach,omni_attenuation=1.3)
    def write(s): open(f'props/{s.name}.tscn','w',encoding='utf8',newline='\n').write('[gd_scene format=3]\n\n'+''.join(f'[ext_resource type="{k}" path="{p}" id="{i}"]\n' for p,(k,i) in s.ext.items())+'\n'+'\n'.join(s.sub)+('\n' if s.sub else '')+'\n'.join(s.body)); print('WROTE',s.name)
NO={'gi_mode':0}
# ---- crystals
s=Scene('crystals','Crystals','res://props/crystals.gd'); s.mesh('Bed','crystal_bed'); s.node('Row','Node3D','Visual',T(0,.011,0),True)
COL=['0.42, 0.2, 0.72','0.1, 0.5, 0.26','0.86, 0.42, 0.08','0.08, 0.42, 0.62','0.82, 0.24, 0.42','0.4, 0.52, 0.2','0.9, 0.66, 0.16','0.62, 0.74, 0.95']
for i,c in enumerate(COL): s.mesh(f'Crystal{i+1}',f'crystal_{i}','Visual/Row',T(-.415+.1186*i,0,(.012,-.012,.016,-.008,.010,-.014,.012,-.004)[i],1,0,i*40),**NO,instance_shader_parameters__hue=f'Color({c}, 1)')
s.use('crystals','Look at the crystals',(1.02,.32,.20),T(0,.15,0),T(0,.19,.78,1,-7),'[Wheel]  Another one        [{use_item}]  Make it ring',42.0)
s.node('Ring','AudioStreamPlayer3D','.',T(0,.1,.05),True,stream=s.subr('AudioStreamPolyphonic',polyphony=16),volume_db=-9.0,unit_size=2.5,max_db=0.0,bus='&"Effects"'); s.write()
# ---- ship
s=Scene('bottle_ship','BottleShip','res://props/bottle_ship.gd'); s.mesh('Stand','bottle_stand'); s.mesh('Sea','bottle_sea',**NO); s.node('Ship','Node3D','Visual',T(0,.105,0,1,0,-22),True); s.mesh('Brig','bottle_brig','Visual/Ship',T(-.010,0,0,1.08),**NO)
s.light('SternLight','Visual/Ship',T(-.070,.066,0),'1, 0.66, 0.32',.02,.3); s.node('Island','Node3D','Visual',T(.1,.105,-.060),True); s.mesh('Rock','bottle_light','Visual/Island',T(0,0,0,.85),**NO); s.mesh('Lamp','bottle_lamp','Visual/Island',T(0,0,0,.85),material_override=s.res('Material',C%'bottle_lamp'),**NO)
s.node('Whale','Node3D','Visual',T(0,.08,.052),True); s.mesh('Body','bottle_whale','Visual/Whale',T(0,0,0,.62),**NO); s.mesh('Glass','bottle_glass_big',cast_shadow=0,**NO)
s.words('Plaque','S.S. Unlikely','Visual',T(-.022,.0342,.0963,1,-8),40,.00036,'Color(0.16, 0.09, 0.05, 1)')
s.use('bottle_ship','Look at the ship in the bottle',(.56,.30,.25),T(.03,.14,.01),T(.02,.175,.47,1,-5),'[{use_item}]  Blow into the sails',38.0)
s.sound('Waves','bottle_sea',-20.0,T(0,.12,.05),.55,True,max_distance=3.0); s.sound('Breath','ship_breath',-9.0,T(0,.12,.05)); s.sound('WhaleSound','whale_small',-9.0,T(0,.12,.05),1.0); s.write()
# ---- land (models: made36.sh land)
s=Scene('little_land','LittleLand','res://props/little_land.gd'); K='Visual/Land'; s.node('Land','Node3D','Visual',T(0,0,0,.80))
for n,m in(('Base','land_base'),('Sky','land_sky'),('Ground','land_ground'),('Pond','land_pond'),('Windows','land_windows'),('Knob','land_knob')): s.mesh(n,m,K,**({} if n in('Base','Knob') else {**NO,'cast_shadow':0}))
s.mesh('Sun','land_sun',K,None,True,cast_shadow=0,**NO); s.mesh('Moon','land_moon',K,None,True,cast_shadow=0,**NO); s.node('Clouds','Node3D',K,T(0,.250,0),True)
for i in range(4): s.mesh(f'Cloud{i+1}','land_cloud',f'{K}/Clouds',T((0,-.03,.035,.0)[i],(.022,0,.008,.004)[i],(-.05,.02,-.02,.05)[i],(.8,1.25,1.3,1.15)[i],0,i*70),cast_shadow=0,**NO)
s.mesh('Sails','land_sails',K,T(.0656,.1261,-.0498,.0235,0,-20),True,**NO,cast_shadow=0)
s.node('Statue','Node3D',K,T(0,.0594,.030),True)
for i in range(4): s.mesh(f'Part{i+1}',f'land_statue_{i}',f'{K}/Statue',None,cast_shadow=0,**NO)
s.node('Folk','Node3D',K,None,True); s.node('Sheep','Node3D',K,None,True)
for i in range(7): s.mesh(f'Somebody{i+1}','land_folk',f'{K}/Folk',None,cast_shadow=0,**NO)
for i in range(4): s.mesh(f'Sheep{i+1}','land_sheep',f'{K}/Sheep',None,cast_shadow=0,**NO)
for n,mat,num,life,v in(('Drops','little_rain',170,.42,.45),('Flakes','little_snow',300,3.4,.055)):
    p=s.subr('ParticleProcessMaterial',emission_shape=3,emission_box_extents='Vector3(0.098, 0.004, 0.098)',direction='Vector3(0.06, -1, 0)',spread=2.0 if n=='Drops' else 14.0,initial_velocity_min=v*.9,initial_velocity_max=v*1.1,gravity='Vector3(0, 0, 0)'); q=s.subr('QuadMesh',material=s.res('Material',C%mat))
    s.node(n,'GPUParticles3D',K,T(0,.243,0),True,cast_shadow=0,emitting='false',amount=num,lifetime=life,local_coords='true',visibility_aabb='AABB(-0.15, -0.2, -0.15, 0.3, 0.24, 0.3)',process_material=p,draw_pass_1=q)
s.mesh('Glass','land_glass',K,cast_shadow=0,material_override=s.res('Material',C%'dome_glass'),**NO); s.light('LandLight',K,T(0,.27,.07),'1, 0.92, 0.78',.1,.45)
s.use('little_land','Look into the little land',(.30,.36,.28),T(0,.17,0),T(0,.200,.47,1,-11.5),'[Wheel]  Hurry their day        [{use_item}]  Other weather',35.0)
s.sound('Hello','land_hello',-8.0,T(0,.1,.1),1.0); s.sound('Tap','glass_tap',-12.0,T(0,.2,.1)); s.write()
# ---- specimens
s=Scene('specimens','Specimens','res://props/specimens.gd'); s.node('Jars','Node3D','Visual',T(0,0,0,1.25),True)
X=[-.375,-.200,-.015,.165,.345]; NAMES=['Eye','Drain','Mandrake','Koi','Moon']; R=[.0560,.0620,.0490,.0628,.0560]; WORDS=['Eye,\nunclaimed','From\nthe drain','Do not\nwake','Koi,\nunframed','Opens\nlate']; LIQ=['0.72, 0.62, 0.32','0.22, 0.46, 0.4','0.62, 0.4, 0.16','0.66, 0.74, 0.70']
for i,n in enumerate(NAMES):
    J=f'Visual/Jars/{n}Jar'; s.node(f'{n}Jar','Node3D','Visual/Jars',T(X[i],0,(0,-.012,.008,.004,-.006)[i])); s.mesh('Glass',f'specimen_{i}_glass',J,cast_shadow=0,**NO); s.mesh('Lid',f'specimen_{i}_lid',J); s.mesh('Label',f'specimen_{i}_label',J,cast_shadow=0); s.words('Words',WORDS[i],J,T(0,.0260,R[i]+.0016),44,(.0002,.0002,.0002,.0002,.0002)[i])
    if i in(1,2,3): s.mesh('Floor',f'specimen_{i}_floor',J,**NO)
    if i<4: s.mesh('Ink' if i==1 else 'Liquid',f'specimen_{i}_liquid',J,None,i==1,cast_shadow=0,**NO,instance_shader_parameters__hue=f'Color({LIQ[i]}, 1)')
s.mesh('Eye','spec_eye','Visual/Jars/EyeJar',T(0,.080,0),True,**NO); s.words('Ticket','1 of 2','Visual/Jars/EyeJar',T(.0266,.1090,.0553,1,4,24),40,.00013); s.mesh('Squid','spec_squid','Visual/Jars/DrainJar',T(0,.010,0,.93),True,**NO); s.mesh('Asleep','spec_mandrake','Visual/Jars/MandrakeJar',T(0,.0170,0),True,**NO); s.mesh('Awake','spec_mandrake_awake','Visual/Jars/MandrakeJar',T(0,.0170,0),True,visible='false',**NO)
K='Visual/Jars/KoiJar'; s.mesh('Paper','spec_koi_paper',K,cast_shadow=0,**NO); s.mesh('Koi','spec_koi',K,None,True,cast_shadow=0,**NO,extra_cull_margin=.1)
s.node('Trail','MeshInstance3D',K,T(0,.053,0),True,cast_shadow=0,**NO,mesh=s.subr('BoxMesh',material=s.res('Material',C%'koi_ink'),size='Vector3(0.108, 0.076, 0.104)'),visibility_range_end=3.2,visibility_range_end_margin=.4)
K='Visual/Jars/MoonJar'; s.mesh('Garden','spec_moon_base',K,**NO); s.mesh('Leaves','spec_moon_leaves',K,None,True,cast_shadow=0,**NO); s.node('Flowers','Node3D',K,None,True)
for n,at,k in(('Large',(0,.0600,-.0030),.74),('High',(-.0170,.1000,-.0010),.40),('Low',(.0290,.0440,.0030),.42)):
    s.node(n,'Node3D',K+'/Flowers',T(*at,k)); s.mesh('Calyx','spec_moon_calyx',f'{K}/Flowers/{n}',cast_shadow=0,**NO); s.mesh('Bloom','spec_moon_bloom',f'{K}/Flowers/{n}',cast_shadow=0,**NO)
for n,num,life,once in(('Pollen',16,7.0,0),('Puff',70,3.6,1)):
    p=s.subr('ParticleProcessMaterial',emission_shape=3,emission_box_extents='Vector3(0.030, 0.026, 0.016)' if not once else 'Vector3(0.006, 0.006, 0.004)',direction='Vector3(0, 0.55, 1)',spread=180.0 if not once else 70.0,initial_velocity_min=.001 if not once else .012,initial_velocity_max=.004 if not once else .042,gravity='Vector3(0, 0.0004, 0)' if not once else 'Vector3(0, -0.0015, 0)',damping_min=0.0 if not once else .010,damping_max=0.0 if not once else .016,scale_min=.5,scale_max=1.0); q=s.subr('QuadMesh',material=s.res('Material',C%'pollen'))
    s.node(n,'GPUParticles3D',K,T(0,.068,.006 if not once else .018),True,cast_shadow=0,emitting='false',amount=num,lifetime=life,**({'one_shot':'true','explosiveness':.92} if once else {}),local_coords='true',visibility_aabb='AABB(-0.07, -0.07, -0.07, 0.14, 0.14, 0.14)',process_material=p,draw_pass_1=q)
s.light('MoonLight',K,T(0,.070,-.034),'0.68, 0.78, 1',0,.55)
s.use('specimens','Look at the jars',(1.06,.30,.18),T(-.02,.14,0),T(0,.125,.44,1,-5),'[Wheel]  Another jar        [{use_item}]  Tap the glass',40.0)
s.sound('Tap','glass_tap',-9.0); 
for n,w,db,i in(('EyeSound','eye_roll',-12.0,0),('DrainSound','drain_fright',-10.0,1),('MandrakeSound','mandrake',-12.0,2),('KoiSound','koi_ink',-10.0,3),('MoonSound','moonflower',-12.0,4)): s.sound(n,w,db,T(X[i]*1.25,.09,.03))
s.write()
# ---- storm
s=Scene('bottled_storm','BottledStorm','res://props/bottled_storm.gd'); s.mesh('Foot','storm_foot'); s.mesh('Core','storm_core'); s.node('Bolts','MeshInstance3D','Visual',T(0,.118,0),cast_shadow=0,gi_mode=0,mesh=s.subr('QuadMesh',material=s.res('Material',C%'storm'),size='Vector2(0.17, 0.17)')); s.mesh('Glass','storm_glass',cast_shadow=0,**NO)
s.light('StormLight','Visual',T(0,.13,.10),'0.62, 0.66, 1',.2,1.5)
s.use('bottled_storm','Look at the bottled lightning',(.22,.36,.22),T(0,.165,0),T(0,.165,.42,1,-4),'[Mouse]  Put a finger on the glass        [{use_item}]  Let it go',40.0)
s.sound('Hum','storm_hum',-20.0,T(0,.12,0),.5,True,max_distance=3.0); s.sound('Crack','storm_crack',-6.0,T(0,.12,0),3.0); s.write()
# ---- into the room
R0=5.36; LOW,HIGH=1.60,2.10; SHELF={1:127.5,2:142.5}
def spot(k,x,y,z): a=math.radians(SHELF[k]); return T(math.sin(a)*R0+math.cos(-a)*x+math.sin(-a)*z,y,-math.cos(a)*R0-math.sin(-a)*x+math.cos(-a)*z,1,0,-SHELF[k])
f='room/furnishings.tscn'; t=open(f,encoding='utf8').read(); t=re.sub(r'(?m)^\[node name="(Remedies|Curios)\d"[^\[]*','',t); t=re.sub(r'(?m)^\[ext_resource [^\n]*(id="round_01[23]"|curio_shelf)[^\n]*\n','',t)
i=t.rindex('[ext_resource'); i=t.index('\n',i)+1; t=t[:i]+'[ext_resource type="ArrayMesh" path="%s" id="made_curio_shelf"]\n'%(M%'curio_shelf')+t[i:]; i=t.index('[node name="Notice"'); t=t[:i]+''.join(f'[node name="Curios{k}" type="MeshInstance3D" parent="."]\ntransform = {spot(k,0,LOW,0)}\nmesh = ExtResource("made_curio_shelf")\n\n' for k in SHELF)+t[i:]; open(f,'w',encoding='utf8',newline='\n').write(t)
f='room/tower_room.tscn'; t=open(f,encoding='utf8').read(); P=[('BottleShip','bottle_ship',1,-.235,LOW,.138),('JarUniverse','jar_universe',1,.33,LOW,.138),('BottledStorm','bottled_storm',2,.31,LOW,.135),('Crystals','crystals',1,0,HIGH,.140),('LittleLand','little_land',2,-.20,LOW,.150),('Specimens','specimens',2,.02,HIGH,.140)]
for n,sc,*w in P:
    t=re.sub(r'(?m)^\[node name="%s" parent="Props"[^\[]*'%n,'',t); t=re.sub(r'(?m)^\[ext_resource [^\n]*id="%s_50"\]\n'%sc,'',t); i=t.rindex('[ext_resource'); i=t.index('\n',i)+1; t=t[:i]+f'[ext_resource type="PackedScene" path="res://props/{sc}.tscn" id="{sc}_50"]\n'+t[i:]; t=t.rstrip('\n')+f'\n\n[node name="{n}" parent="Props" instance=ExtResource("{sc}_50")]\ntransform = {spot(*w)}\n'
open(f,'w',encoding='utf8',newline='\n').write(t); print('PLACED')
