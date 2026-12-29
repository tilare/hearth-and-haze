# Writes what the orb shows: visions/scenes/*.tscn, all but empty_room (the room itself) and idle_king (stars). May run
# again; hand edits in these scenes are lost. Models: bash dev/made36.sh visions. Pictures: orbs86 all with SHOT=shot86.
import os,re,math,json
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')); M='res://assets/models/wizard_props/%s.res'
def g(*v): return ', '.join('%.5g'%x for x in v)
def T(x=0,y=0,z=0,k=1,rx=0,ry=0,rz=0):
    a,b,c=(math.radians(v) for v in(rx,ry,rz)); ca,sa,cb,sb,cc,sc=math.cos(a),math.sin(a),math.cos(b),math.sin(b),math.cos(c),math.sin(c); K=k if isinstance(k,tuple) else (k,k,k)
    R=[[cb*cc+sb*sa*sc,-cb*sc+sb*sa*cc,sb*ca],[ca*sc,ca*cc,-sa],[-sb*cc+cb*sa*sc,sb*sc+cb*sa*cc,cb*ca]]; return 'Transform3D(%s, %s)'%(g(*[R[i][j]*K[j] for i in range(3) for j in range(3)]),g(x,y,z))
def look(p,q):
    d=[q[i]-p[i] for i in range(3)]; h=math.hypot(d[0],d[2]); return T(*p,1,math.degrees(math.atan2(d[1],h)),math.degrees(math.atan2(-d[0],-d[2])))
def C(h): return 'Color(%s, 1)'%g(*[int(h[i:i+2],16)/255 for i in(0,2,4)])
class Scene:
    def __init__(s,name,air,ambient,energy=.9,fog=0,sun='ffd9a8',sun_energy=1.6,sun_at=(-40,-50),cam=((0,1,4),(0,1,0)),fov=42,**scene):
        s.name=name; s.ext={}; s.sub=[]; s.n=0; s.late=scene; s.body=[]
        kw=dict(background_mode=1,background_color=C(air),ambient_light_source=2,ambient_light_color=C(ambient),ambient_light_energy=energy,tonemap_mode=2,glow_enabled='true',glow_intensity=.8,glow_hdr_threshold=1.1,ssao_enabled='true',ssao_radius=.35,ssao_intensity=1.6)
        if fog: kw.update(fog_enabled='true',fog_light_color=C(air),fog_density=fog)
        s.node('World','WorldEnvironment',environment=s.subr('Environment',**kw)); s.node('Sun','DirectionalLight3D',at=T(0,0,0,1,sun_at[0],sun_at[1]),light_color=C(sun),light_energy=sun_energy,shadow_enabled='true',directional_shadow_max_distance=30.0)
        s.node('Camera','Camera3D',at=look(*cam),current='true',fov=float(fov))
    def res(s,kind,path):
        if path not in s.ext: s.ext[path]=(kind,'%d_%s'%(len(s.ext)+1,re.sub(r'\W','',os.path.basename(path).split('.')[0])[:14]))
        return 'ExtResource("%s")'%s.ext[path][1]
    def subr(s,kind,**kw): s.n+=1; i=f'{kind}_{s.n}'; s.sub.append(f'[sub_resource type="{kind}" id="{i}"]\n'+''.join(f'{k.replace("__","/")} = {v}\n' for k,v in kw.items())); return f'SubResource("{i}")'
    def node(s,name,kind='Node3D',parent='.',at=None,paths='',**kw): s.body.append(f'[node name="{name}" type="{kind}" parent="{parent}"'+(f' node_paths=PackedStringArray({paths})' if paths else '')+']\n'+(f'transform = {at}\n' if at else '')+''.join(f'{k.replace("__","/")} = {v}\n' for k,v in kw.items()))
    def mesh(s,name,mesh,parent='.',at=None,**kw): s.node(name,'MeshInstance3D',parent,at,mesh=s.res('ArrayMesh',M%mesh),**kw)
    def copy(s,name,scene,parent='.',at=None,part='Visual',without=(),turned=None,**kw):
        if without: kw['without']='Array[NodePath]([%s])'%', '.join(f'NodePath("{w}")' for w in without)
        if turned: kw['turned']='Dictionary[NodePath, Vector3]({%s})'%', '.join(f'NodePath("{k}"): Vector3({g(*v)})' for k,v in turned.items())
        s.node(name,'Node3D',parent,at,script=s.res('Script','res://visions/vision_copy.gd'),scene=f'"res://{scene}"',part=f'NodePath("{part}")',**kw)
    def rug(s,k): s.mesh('Rug','rug',at=T(0,.010,0,k),material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://trips/rug.gdshader'),**{'shader_parameter/rim_color':'Color(0.42, 0.208, 0.376, 1)','shader_parameter/color_1':'Color(0.647, 0.482, 0.659, 1)','shader_parameter/color_2':'Color(0.263, 0.137, 0.263, 1)','shader_parameter/color_3':'Color(0.851, 0.58, 0.247, 1)','shader_parameter/color_4':'Color(0.42, 0.208, 0.376, 1)'}))
    def wizard(s,at,parent='.',**kw):
        s.node('Wizard','Node3D',parent,at,script=s.res('Script','res://visions/vision_wizard.gd'),**kw); p='Wizard' if parent=='.' else parent+'/Wizard'
        s.body.append(f'[node name="Figure" parent="{p}" instance={s.res("PackedScene","res://player/wizard/wizard_figure.tscn")}]\ntransform = {T(0,0,0,1,0,180)}\n'); s.node('Motion','Node',p,None,'"figure"',script=s.res('Script','res://player/wizard/wizard_motion.gd'),figure='NodePath("../Figure")')
    def light(s,name,at,color,energy,reach,parent='.',shadow=False): s.node(name,'OmniLight3D',parent,at,light_color=C(color),light_energy=energy,omni_range=reach,omni_attenuation=1.2,shadow_bias=.04,**({'shadow_enabled':'true'} if shadow else {}))
    def flame(s,name,at,parent='.',k=1): s.mesh(name,'candle_flame',parent,at,cast_shadow=0)
    def flakes(s,name,at,size,box,way,amount,life,color,stretch=1.,glow=0.,wild=.1):
        m=s.subr('StandardMaterial3D',transparency=1,shading_mode=0,albedo_color=color,billboard_mode=0 if stretch!=1 else 3,**({'emission_enabled':'true','emission':color,'emission_energy_multiplier':glow} if glow else {}),**({'cull_mode':2} if stretch!=1 else {}))
        q=s.subr('QuadMesh',material=m,size=f'Vector2({g(size,size*stretch)})') if stretch!=1 else s.subr('SphereMesh',material=m,radius=size/2,height=size,radial_segments=8,rings=4)
        p=s.subr('ParticleProcessMaterial',emission_shape=3,emission_box_extents=f'Vector3({g(*box)})',direction=f'Vector3({g(*way)})',spread=4.0 if stretch!=1 else 25.0,initial_velocity_min=math.dist((0,0,0),way)*.8,initial_velocity_max=math.dist((0,0,0),way)*1.2,gravity='Vector3(0, 0, 0)',scale_min=.5,scale_max=1.2,**({'turbulence_enabled':'true','turbulence_noise_strength':wild,'turbulence_noise_scale':2.0} if wild else {}))
        s.node(name,'GPUParticles3D',at=at,amount=amount,lifetime=life,preprocess=life,cast_shadow=0,process_material=p,draw_pass_1=q,visibility_aabb='AABB(-12, -12, -12, 24, 24, 24)')
    def write(s,root):
        kw=dict(s.late); paths=[k for k in('turning','hopping','drifting','breathing','rolling') if k in kw]
        for k in paths: kw[k]=f'NodePath("{kw[k]}")'
        head=f'[node name="{root}" type="Node3D"'+(' node_paths=PackedStringArray(%s)'%', '.join(f'"{p}"' for p in paths) if paths else '')+f']\nscript = {s.res("Script","res://visions/vision_scene.gd")}\n'+''.join(f'{k} = {v}\n' for k,v in kw.items())
        open(f'visions/scenes/{s.name}.tscn','w',encoding='utf8',newline='\n').write('[gd_scene format=3]\n\n'+''.join(f'[ext_resource type="{k}" path="{p}" id="{i}"]\n' for p,(k,i) in s.ext.items())+'\n'+'\n'.join(s.sub)+'\n'+head+'\n'+'\n'.join(s.body)); print('WROTE',s.name)
EYE='Visual'
# a village in the shadow of a hill
s=Scene('great_cat','e8a878','c99ac0',.8,.010,cam=((0,2.0,6.6),(0,.95,0)),fov=45,sun_at=(-32,-48),breathing='Hill'); s.mesh('Land','vis_great_land'); s.node('Hill',at=T(.15,-.12,-1.35,6.4)); s.copy('Cat','props/cat.tscn','Hill',T(0,0,0,1,0,78),eyes_open=0.0,turned={'Head':(16,14,0)})
s.node('Smoke','MultiMeshInstance3D',script=s.res('Script','res://climate/chimney_smoke.gd'),pots='PackedVector3Array(%s)'%g(*[c for p in json.load(open('dev/props36/vision_pots.json')) for c in p]),mouth=.018,widest=.16,thickness=.8); s.write('GreatCat')
# on a hill of ash
s=Scene('cold_truth','1c2436','4a5a80',.8,.035,'a8c0ff',1.1,(-38,-60),((1.0,1.15,4.3),(-.10,.95,0)),44); s.mesh('Ash','vis_ash_hill'); s.wizard(T(.15,-.045,0,1,0,-8),look='Vector2(0.45, -0.16)',tired=.25,habits='Array[StringName]([&"beard", &"shrug", &"yawn"])',habit_gap=9.0)
s.light('LastEmber',T(-1.0,.30,.55),'ff7a3a',1.6,2.2); s.flakes('Flakes',T(0,2,0),.022,(4,2.5,3),(-.22,-.20,.03),130,12.0,'Color(0.72, 0.74, 0.86, 0.8)'); s.flakes('Sparks',T(-1.0,.1,.35),.012,(.16,.02,.16),(-.05,.30,0),9,3.0,'Color(1, 0.5, 0.2, 1)',glow=3.0); s.write('ColdTruth')
# a very small wizard, among things that are not
s=Scene('smaller_wizard','1a1230','6a5a9a',.8,0,'8a78ff',.7,(-40,40),((1.75,1.95,4.3),(-.30,.84,.1)),42); s.mesh('Floor','vis_giant_floor'); s.copy('Alcove','props/orb_alcove.tscn',at=T(0,0,-.45),without=('Orb',));
s.node('Orb','MeshInstance3D',at=T(0,1.1,-.45),mesh=s.subr('SphereMesh',radius=.205,height=.41,material=s.subr('StandardMaterial3D',albedo_color=C('6a50d8'),roughness=.15,emission_enabled='true',emission=C('6a50e8'),emission_energy_multiplier=.7)))
s.wizard(T(-.34,0,.70,1,0,150),look='Vector2(0.0, -0.25)',surprise=.15,habits='Array[StringName]([&"beard", &"nod", &"look"])',habit_gap=7.0); s.light('Glow',T(0,1.25,-.02),'9a88ff',1.6,3.4,shadow=True); s.light('Warm',T(2.4,1.8,1.6),'ffb070',.5,4.0); s.write('SmallerWizard')
# a lecture
s=Scene('toad_professor','2b1d33','8a6f9a',.75,0,'ffd9a8',.7,(-46,-34),((.0,2.35,5.1),(0,1.12,0)),42); s.mesh('Hall','vis_lecture'); s.copy('Professor','props/toad.tscn',at=T(0,.26,-.42,1.5),without=('Hat',),turned={'Head':(-4,0,0)}); s.mesh('Cap','vis_mortarboard',at=T(0,1.40,-.40,1.25,-4,8,2)); s.node('Class')
for i,(x,z,k,y,a) in enumerate(((-1.55,1.52,.62,.20,172),(-.78,1.55,.55,.20,186),(.02,1.50,.60,.20,180),(.80,1.54,.52,.20,176),(1.55,1.50,.64,.20,190),(-1.2,2.38,.60,.24,183),(1.15,2.36,.56,.24,174))): s.copy(f'Student{i+1}','props/toad.tscn','Class',T(x,y-.385*k,z,k,0,a),without=('Hat','Stool','Cushion'),turned={'Head':((-6,4,2,-8,5,-3,0)[i],(6,-9,0,8,-6,4,-5)[i],0)})
s.copy('Guest','props/raven_perch.tscn','Class',T(-.05,.245,2.38,1.05,0,176),part='Raven/Model',without=('LeftWing','RightWing'))
for i,p in enumerate(((-2.35,2.25,-1.37),(2.35,2.25,-1.37),(.38,.97,.70))): s.flame(f'Flame{i+1}',T(*p)); s.light(f'Light{i+1}',T(p[0]*.96,p[1]+.05,p[2]+.12),'ffb060',(1.5,1.5,.8)[i],(3.4,3.4,1.8)[i])
s.light('Lamp',T(0,2.7,1.0),'ffc27a',1.5,4.2); s.write('ToadProfessor')
# who reads the mail
s=Scene('raven_post','2e1c1a','b89ac8',.6,0,'ffd9a8',1.3,(-38,-42),((.62,.92,2.25),(.06,.40,0)),42); s.mesh('Desk','vis_office'); s.copy('Raven','props/raven_perch.tscn',at=T(0,.03,.02,1.95,0,16),part='Raven/Model',without=('LeftWing','RightWing'),turned={'Head':(17,8,6)},worn=s.res('ArrayMesh',M%'vis_spectacles'),worn_by='NodePath("Head")',worn_at=T(0,.020,.062)); 
for i,p in enumerate(((-.50,.315,-.22),(1.40,.225,-.30))): s.flame(f'Flame{i+1}',T(*p)); s.light(f'Light{i+1}',T(p[0],p[1]+.06,p[2]+.10),'ffb060',.9,2.2)
s.write('RavenPost')
# furniture, dancing
s=Scene('dancing_stools','5a2f56','c08ab0',.7,0,'ffd9a8',1.2,(-44,-40),((0,1.75,4.15),(0,.62,0)),43,turning='Ring',hopping='Ring',hop_height=.14,hop_speed=3.4,turn_speed=.22); s.mesh('Room','vis_parlor'); s.rug(1.05); s.copy('Stand','props/lute.tscn',at=T(0,.01,0)); s.copy('Lute','items/lute.tscn',at=T(0,.285,.115,1,-13)); s.node('Ring')
for i,(sc,k) in enumerate((('stool',1.1),('garden_chair',.92),('hearth_cushion',1.),('stool',1.),('rocking_chair',.85),('stool',1.15),('hearth_cushion',.95),('garden_chair',.88))): a=i/8*math.tau; s.copy(f'Dancer{i+1}',f'props/{sc}.tscn','Ring',T(math.sin(a)*1.42,.012,math.cos(a)*1.42,k,0,math.degrees(a)))
s.light('Lamp',T(0,2.6,1.2),'ffb880',1.5,5.0); s.write('DancingStools')
# just a chair
s=Scene('just_a_chair','4a3a52','a08aa8',.75,0,'ffd9a8',1.3,(-44,-44),((0,1.15,3.35),(0,.58,0)),42); s.mesh('Room','vis_parlor',at=T(0,0,.4)); s.rug(.72); s.copy('Chair','props/armchair.tscn',at=T(0,.012,0,1,0,-22)); s.light('Lamp',T(-.8,2.3,1.4),'ffb880',1.4,4.0); s.write('JustAChair')
# doors
s=Scene('many_doors','b898d0','8a78b0',.8,.045,cam=((0,2.1,5.9),(0,1.0,0)),fov=48,sun_at=(-36,-52)); s.mesh('Field','vis_door_field'); s.node('Doors')
for i,(x,z,a,d) in enumerate(((-1.75,1.0,14,2),(.05,.55,-3,1),(1.80,1.15,-14,4),(-.78,-.9,10,5),(1.02,-1.2,-12,3),(-2.7,-1.4,18,4),(3.0,-1.3,-20,2),(-1.75,-3.0,6,3),(.35,-3.3,0,2),(2.2,-3.6,-10,1),(-3.9,-4.0,15,1),(4.6,-4.2,-16,5),(-.9,-5.6,5,4),(1.5,-6.2,-6,5),(-3.0,-6.8,9,2),(3.6,-7.2,-12,3),(.2,-8.6,2,1),(-5.8,-7.5,20,5),(6.2,-8.2,-18,4),(-1.8,-10,6,1),(2.4,-10.6,-5,2))):
    y=.10*math.sin(x*.8)*math.cos(z*.6+1)+.05*math.sin(x*2+z)-.06; s.mesh(f'Door{i+1}',f'vis_door_{d}','Doors',T(x,y,z,1,0,a,(i*37%5-2)*.9))
s.flakes('Seeds',T(0,1.4,0),.018,(4,1.4,3),(.18,.05,.03),60,12.0,'Color(1, 0.96, 0.86, 0.9)'); s.write('ManyDoors')
# the tower in a snow globe
s=Scene('snow_globe','3a2a30','b89a90',.7,0,'ffd9a8',1.3,(-36,-46),((0,1.0,3.35),(0,.72,0)),42); s.mesh('Shelf','vis_shelf'); s.mesh('Base','vis_globe_base'); s.node('Tower',at=T(0,.60,0,.040,0,14)); s.copy('Outside','room/tower_outside.tscn','Tower',part='Far',without=('Smoke',)); s.mesh('Frames','tower_frames','Tower')
s.node('Within','MeshInstance3D','Tower',T(0,2.0,0),mesh=s.subr('CylinderMesh',top_radius=5.55,bottom_radius=5.55,height=4.4,material=s.subr('StandardMaterial3D',albedo_color=C('3a2018'),emission_enabled='true',emission=C('ff9a40'),emission_energy_multiplier=1.4))); s.mesh('Foot','vis_tower_foot','Tower')
s.node('Glass','MeshInstance3D',at=T(0,.86,0),cast_shadow=0,mesh=s.subr('SphereMesh',radius=.68,height=1.36,radial_segments=96,rings=48),material_override=s.res('Material','res://props/curiosities/clear_glass.tres'))
s.node('Plaque','Label3D',at=T(0,.163,.74),pixel_size=.0011,shaded='true',modulate=C('2a1810'),text='"Home, more or less"',font=s.res('FontFile','res://assets/fonts/im_fell_english/IMFellEnglishSC-Regular.ttf'),font_size=40,outline_size=0); s.flakes('Snow',T(0,.95,0),.011,(.36,.30,.36),(.02,-.07,.01),150,5.0,'Color(1, 1, 1, 0.95)',wild=.04); s.light('Window',T(0,.72,.42),'ffb060',.25,.7); s.flame('Flame',T(-1.98,.64,.05,3.2)); s.light('Candle',T(-1.9,.95,.2),'ffb060',1.2,3.0); s.write('SnowGlobe')
# jellyfish, going south
s=Scene('jellyfish_river','10243a','4a9aa8',.8,.030,'a8f0e0',.9,(-30,-150),((0,.75,5.0),(0,1.05,0)),46,drifting='River',drift='Vector3(0.16, 0, 0)',drift_span=4.2); s.mesh('Clouds','vis_cloud_sea',at=T(0,-1.35,0)); s.node('River')
J=[s.subr('ShaderMaterial',shader=s.res('Shader','res://visions/jelly.gdshader'),render_priority=0,shader_parameter__glow=C(c),shader_parameter__strength=1.0) for c in('58d8d0','8a78f0','f090c8')]
for i,(x,y,z,k,d) in enumerate(((-3.6,1.55,-.6,.95,0),(-2.5,.75,.5,.72,2),(-1.5,2.05,-1.8,.9,1),(-.5,1.15,.2,1.12,1),(.6,2.0,-1.0,.8,0),(1.5,.85,.7,.66,0),(2.3,1.65,-.4,1.0,2),(3.4,1.0,-1.4,.95,1),(3.9,2.3,-2.4,.8,0),(-4.0,2.4,-3.0,.75,1),(-.1,2.75,-3.4,.7,2))): s.mesh(f'Jelly{i+1}',f'vis_jelly_{d}','River',T(x,y,z,k,0,i*40,-8),cast_shadow=0,material_override=J[d],instance_shader_parameters__late=round(i*1.7,1))
s.flakes('Stars',T(0,5,-16),.05,(16,6,1),(0,.001,0),150,60.0,'Color(0.9, 0.97, 1, 1)',glow=1.2,wild=0); s.write('JellyfishRiver')
# a ship of smoke in a storm
s=Scene('storm_ship','2a3148','55618a',.9,.055,'b8c4ff',1.2,(-34,-120),((0,1.0,4.6),(0,.72,0)),44,rolling='Ship'); s.node('Sea','MeshInstance3D',at=T(0,-.05,-3),mesh=s.subr('PlaneMesh',size='Vector2(26, 20)',subdivide_width=259,subdivide_depth=199,material=s.subr('ShaderMaterial',shader=s.res('Shader','res://visions/storm_sea.gdshader')))) 
s.node('Ship',at=T(.10,.30,.1,1,0,-24)); s.mesh('Brig','bottle_brig','Ship',T(0,0,0,11.5),cast_shadow=0,material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://visions/smoke_ship.gdshader'))); s.light('Stern',T(-.75,.62,.1),'ffb060',1.0,1.8,'Ship')
s.flakes('Rain',T(0,2.4,.8),.0045,(4.5,2.2,2.6),(-1.7,-7.5,.2),900,.9,'Color(0.78, 0.84, 1, 0.34)',stretch=46.,wild=0); s.flakes('Spray',T(.2,.35,.4),.018,(1.3,.06,.5),(-.5,.5,.1),70,1.2,'Color(0.86, 0.92, 1, 0.6)',wild=.2); s.write('StormShip')
# tankards on parade
s=Scene('tankard_parade','c88a50','b07088',.75,.02,'ffd9a8',1.5,(-38,-52),((1.75,1.35,2.75),(-.15,.22,-.55)),42,hopping='Parade',hop_height=.10,hop_speed=4.2); s.mesh('Bar','vis_bar'); s.mesh('Wall','vis_keg_wall',at=T(0,0,.2)); s.node('Parade')
n=0
for r in range(6):
    for c in range(3):
        x,z=-.62+c*.60+(r%2)*.10,1.35-r*.92; n+=1; s.node(f'Mug{n}',parent='Parade',at=T(x,.005,z,2.7,0,(n*53%50)-115)); s.mesh('Wood','mug',f'Parade/Mug{n}'); s.mesh('Foam','vis_mug_foam',f'Parade/Mug{n}',T(0,0,0,1,0,n*70))
s.mesh('Banner','vis_banner','Parade/Mug2',T(-.055,.10,0,.62,6,115,0)); s.light('Lamp',T(-.6,1.9,-.4),'ffc27a',1.6,4.0); s.write('TankardParade')
