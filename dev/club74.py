# The club of the mice: writes props/mouse_club.tscn and props/club/club_passage.tscn, and puts landing, passage, bouncer
# and walls into props/small_door.tscn and the club into the room, all as text. May run again; hand edits in the first two
# are lost then, and those nodes in the third. Measures: dev/props36/make_house.py, make_club.py
import os,re,math
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')); src=open('dev/shelves50.py',encoding='utf8').read().split('# ---- crystals')[0].replace('os.path.abspath(__file__)','os.path.abspath("dev/x")'); exec(src)
DEEP=-12.0; PLAIN=float(re.search(r'const PLAIN_SEAT: float = ([\d.]+)',open('player/wizard/wizard_seats.gd').read())[1]); S=.09
QUIET=dict(cast_shadow=0,gi_mode=0); USE='res://interaction/interactable.gd'; BOLD='res://assets/fonts/im_fell_english/IMFellEnglishSC-Regular.ttf'
def solid(s,body,name,x0,x1,y0,y1,z0,z1,unique=False,**kw): s.node(name,'CollisionShape3D',body,T((x0+x1)/2,(y0+y1)/2,(z0+z1)/2),unique,shape=s.subr('BoxShape3D',size='Vector3(%s)'%g(x1-x0,y1-y0,z1-z0)),**kw)
def round_(s,body,name,x,y,z,r,h): s.node(name,'CollisionShape3D',body,T(x,y+h/2,z),shape=s.subr('CylinderShape3D',radius=r,height=h))
def ramp(s,body,name,pts): s.node(name,'CollisionShape3D',body,None,shape=s.subr('ConvexPolygonShape3D',points='PackedVector3Array(%s)'%', '.join(g(*p) for p in pts)))
def use(s,name,id,prompt,at,size,parent='.',unique=False,**kw):
    s.node(name,'Area3D',parent,at,unique,collision_layer=2,collision_mask=0,monitoring='false',script=s.res('Script',USE),id=f'&"{id}"',prompt=f'"{prompt}"',**kw); s.node('Shape','CollisionShape3D',name if parent=='.' else parent+'/'+name,None,shape=s.subr('BoxShape3D',size='Vector3(%s)'%g(*size)))
def inst(s,name,scene,parent,at=None,paths='',unique=False,**kw): s.body.append(f'[node name="{name}" parent="{parent}"'+(f' node_paths=PackedStringArray({paths})' if paths else '')+f' instance={s.res("PackedScene",scene)}]\n'+('unique_name_in_owner = true\n' if unique else '')+(f'transform = {at}\n' if at else '')+''.join(f'{k} = {v}\n' for k,v in kw.items()))
def scene(name,root,script,paths='',**kw):
    s=Scene(name,root,script); s.body.clear(); s.body.append(f'[node name="{root}" type="Node3D"'+(f' node_paths=PackedStringArray({paths})' if paths else '')+f']\nscript = {s.res("Script",script)}\n'+''.join(f'{k} = {v}\n' for k,v in kw.items())); return s
def talker(s,name,data,parent,at,ear,idle='Vector2(45, 110)',unique=False): inst(s,name,'res://characters/talker.tscn',parent,at,unique=unique,character=s.res('Resource',f'res://characters/data/{data}.tres'),earshot=ear,idle_gap=idle)

# ---- the passage, twice in the game. Its middle at the origin, mouths on the +X side at z +-.155
s=scene('club/club_passage','ClubPassage','res://props/club/club_passage.gd')
s.mesh('Walls','club_passage','.',**QUIET); s.mesh('Lights','club_passage_lights','.',**QUIET); s.mesh('Curtain','club_curtain','.',extra_cull_margin=.05,**QUIET)
s.node('Body','StaticBody3D','.',collision_mask=0)
for n,*b in(('Ground',-.08,.078,-.02,0,-.23,.23),('Back',-.08,-.05,0,.2,-.23,.23),('EndIn',-.08,.078,0,.2,.2,.23),('EndOut',-.08,.078,0,.2,-.23,-.2),('Middle',.05,.078,0,.2,-.1125,.1125),('LintelIn',.05,.078,.175,.2,.11,.2),('LintelOut',.05,.078,.175,.2,-.2,-.11),('Top',-.08,.078,.2,.23,-.23,.23)): solid(s,'Body',n,*b)
s.write()

# ---- the club. Across x, the DJ at -Z, the way in at -X. All measures: dev/props36/club_plan.py
exec(open('dev/props36/club_plan.py',encoding='utf8').read())
np_ring=[i/20*2*math.pi for i in range(20)]
s=scene('mouse_club','MouseClub','res://props/mouse_club.gd')
inst(s,'Passage','res://props/club/club_passage.tscn','.',T(-X-.07,0,PASS))
s.node('Beat','Node','.',script=s.res('Script','res://props/club/club_beat.gd'))
for d in 'AB': s.node('Deck'+d,'AudioStreamPlayer','Beat',bus='&"Club"')
FRAME=dict(disable_3d='true',size='Vector2i(2, 2)',render_target_update_mode=0); PAGE_=s.res('Script','res://props/club/club_page.gd')
s.node('Queue','Node','.',script=s.res('Script','res://props/club/club_queue.gd')); s.node('Song','Node','.',script=PAGE_); s.node('Frame','SubViewport','Song',**FRAME)
s.node('Hall','Node3D','.',None,True,visible='false'); h='Hall'
for n in('hall','gallery','stage','footlights','marquee','drapes','booth','booth_glow','tiles_frame','tiles','bar','bottles','bar_glow','bar_glass','weed','lounge','candles','lamp_glow','cheese','jar','jar_earth','jar_glow','jar_glass','washroom','washroom_glow','rigs','strings','bulbs','neon'): s.mesh({'jar':'JarThings'}.get(n,n.title().replace('_','')),'club_'+n,h,T(*WALL) if 'tiles' in n else None,n=='tiles',**QUIET)
s.mesh('Floor','club_floor',h,None,True,**QUIET)
for sg,n in((-1,'Left'),(1,'Right')):
    s.mesh('Deck'+n,'club_deck',h,T(sg*.143,RISER+.1030,BZ-.002),True,**QUIET)
    v='Speaker'+n; s.node(v,'Node3D',h,T(sg*SPK[0],0,SPK[1],1,0,-sg*SPK[2]),script=s.res('Script','res://props/club/club_speaker.gd')); v=f'{h}/{v}'
    for part,mesh,y in(('Low','club_speaker_low',0),('Mid','club_speaker_mid',.2585),('Top','club_speaker_top',.3925)): s.mesh(part,mesh,v,T(0,y,0),**QUIET)
    for part,name,x,y,z,r in(('Low','Cone',0,.140,.060,.1040),('Mid','ConeA',-.051,.068,.0735,.0440),('Mid','ConeB',.051,.068,.0735,.0440)): s.mesh(name,'club_cone',v+'/'+part,T(x,y,z,r),**QUIET)
    s.node('Loose','Node3D',v,T(0,.3925,0))
    for i,(k,x,z) in enumerate(((0,-.088,.036),(1,.085,.030),(2,-.070,-.030),(0,.080,-.036))): s.mesh(f'Thing{i}',f'club_jumper_{k}',v+'/Loose',T(x*sg,0,z,1,0,i*67),**QUIET)
CM='res://props/club/club_mouse.gd'
def mouse(name,look,parent,at,dance,unique=False,**kw): s.node(name,'MeshInstance3D',parent,at,unique,mesh=s.res('ArrayMesh',M%('mouse_'+look)),script=s.res('Script',CM),dance=dance,stands_firm='true',**kw)
mouse('Dj','dj',h,T(*DJ),6,True,notices=.7)
s.node('Crowd','Node3D',h,None,True,paths='"beat", "sofas", "bed", "podium"',script=s.res('Script','res://props/club/club_crowd.gd'),beat='NodePath("../../Beat")',podium='NodePath("../Podium")',sofas='[%s]'%', '.join(f'NodePath("../../Seat{i}/Seat")' for i in range(1,5)),bed='NodePath("../SpeakerRight/Mid")')
s.node('Cheer','AudioStreamPlayer3D',h+'/Crowd',T(0,.12,0),stream=s.res('AudioStream',A%'fireworks_cheer'),volume_db=-3.0,pitch_scale=1.7,unit_size=1.0,max_db=0.0,bus='&"Effects"')
s.node('Lights','Node3D',h,None,True,paths='"beat"',script=s.res('Script','res://props/club/club_lights.gd'),beat='NodePath("../../Beat")')
s.mesh('Ball','club_ball',h+'/Lights',T(*BALL),True,**QUIET)
def lamp(name,x,y,z,color,energy,reach,**kw): s.node(name,'OmniLight3D',h+'/Lights',T(x,y,z),True,light_color=f'Color({color}, 1)',light_energy=round(energy*1.8,3),omni_range=reach,omni_attenuation=1.2,light_volumetric_fog_energy=0.0,**{'light_specular':.3,**kw})
s.node('Specks','MeshInstance3D',h+'/Lights',T(0,H/2,0),True,cast_shadow=0,gi_mode=0,mesh=s.subr('BoxMesh',size='Vector3(%s)'%g(2*X+.1,H+.06,2*Z+.1)),material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/club/club_specks.gdshader')))
s.node('Confetti','GPUParticles3D',h,T(0,.98,0),True,emitting='false',amount=560,lifetime=7.0,one_shot='true',explosiveness=.55,cast_shadow=0,gi_mode=0,visibility_aabb='AABB(-1.6, -1.1, -1.35, 3.2, 1.2, 2.7)',process_material=s.subr('ParticleProcessMaterial',emission_shape=3,emission_box_extents='Vector3(0.9, 0.01, 0.7)',direction='Vector3(0, -1, 0)',spread=40.0,initial_velocity_min=.02,initial_velocity_max=.12,gravity='Vector3(0, -0.12, 0)',damping_min=.08,damping_max=.2),draw_pass_1=s.subr('QuadMesh',size='Vector2(0.013, 0.009)',material=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/club/club_confetti.gdshader'))))
lamp('FloorGlow',0,.10,0,'1, 0.4, 0.6',.2,1.05,light_specular=0.0); lamp('WallGlow',0,.52,-1.12,'0.3, 0.7, 1',.2,1.1); lamp('StageLight',0,.56,-.86,'1, 0.8, 0.62',.22,.62); lamp('FootLight',0,.17,-.80,'1, 0.72, 0.46',.16,.60,light_specular=0.0)
WARM='1, 0.74, 0.45'
for i,z in enumerate((-.40,0,.40)): lamp(f'BarLight{i+1}',X-.19,.235,z,'1, 0.70, 0.40',.13,.46); lamp(f'CounterLight{i+1}',1.13,.29,z,WARM,.10,.42)
lamp('CheeseLight',CHEESE[0]+.03,.17,CHEESE[1],'1, 0.68, 0.3',.07,.45)
for sg,n in((-1,'Left'),(1,'Right')): lamp('Speaker'+n+'Light',sg*1.10,.34,-.80,'1, 0.62, 0.55',.13,.42)
for i,(x,z) in enumerate(((SOFAS[0]+.02,1.090),(SOFAS[1]+.02,1.090),(CLOAK[0],1.120),(-1.36,.60))): lamp(f'LoungeLight{i+1}',x,.262,z,('1, 0.62, 0.44','1, 0.66, 0.42',WARM,'0.9, 0.58, 0.9')[i],.17,.50)
lamp('StairLight',1.12,.62,1.10,'1, 0.66, 0.5',.12,.70); lamp('GalleryLight1',-1.36,.62,0,'1, 0.62, 0.62',.17,.62); lamp('GalleryLight2',-.20,.62,1.10,'0.86, 0.6, 1',.15,.70); lamp('DoorLight',-X+.14,.22,DOOR,'0.75, 0.45, 1',.12,.45)
lamp('JarLight',-2.10,.225,JZ,'1, 0.70, 0.42',.16,.42); lamp('JarGlow',-2.16,.50,JZ+.05,'0.35, 0.95, 0.85',.14,.42,light_specular=.1); lamp('JarGlow2',-2.02,.04,JZ-.10,'0.6, 0.45, 1',.12,.38,light_specular=.1)
lamp('WashLight',-1.90,.262,.30,'1, 0.86, 0.66',.18,.52); lamp('MirrorLight',-1.88,.24,.06,'1, 0.86, 0.68',.10,.32)
# signs
def sign(name,text,x,y,z,ry,size,color,lit=False): s.words(name,text,h,T(x,y,z,1,0,ry),size,.00040,color); s.body[-1]=s.body[-1].replace('shaded = true','shaded = false') if lit else s.body[-1]
sign('House1','THE SQUEAKEASY',0,.904,SF+.0470,0,150,'Color(1, 0.78, 0.52, 1)',True)
sign('House2','No cats. No exceptions. No cats.',-X+.030,.386,.490,90,34,'Color(0.93, 0.86, 0.72, 1)'); sign('House3','Tips: buttons only',X-.262,.527,0,-90,52,'Color(1, 0.86, 0.6, 1)')
INK='Color(0.16, 0.08, 0.14, 1)'
for i,(x,y,z,ry,a,b,c) in enumerate(((-X+.0155,.300,.72,90,'TONIGHT','DJ Whiskers','and every night. He has nowhere else to be.'),(-X+.0155,.300,.265,90,'LOST','one tail','Sentimental value. Also structural.'),(X-.0205,.47,-.80,-90,'LADIES NIGHT','is Tuesday','Gentlemen: also Tuesday.'),(X-.0205,.35,.76,-90,'WANTED','A cat','Not here. Anywhere else.'))):
    r=math.radians(ry); up=lambda d:(x,y+d,z)
    s.words(f'Poster{i+1}A',a,h,T(*up(.040),1,0,ry),44,.00034,INK); s.words(f'Poster{i+1}B',b,h,T(*up(.008),1,0,ry),56 if i!=2 else 46,.00034,INK); s.words(f'Poster{i+1}C',c.replace('. ','.\\n',1),h,T(*up(-.034),1,0,ry),24,.00034,INK)
sign('Cloak1','CLOAKROOM',CLOAK[0]-.03,.268,Z-.055,180,44,'Color(0.95, 0.84, 0.6, 1)'); sign('Cloak2','Tails at your own risk',CLOAK[0]-.02,.0430,CLOAK[1]-.0325,180,20,'Color(0.95, 0.84, 0.6, 1)')
s.words('Slate','Brown: 1 button\\nOther brown: 2\\nTap: ask nicely',h,T(1.305+(0.00391),.1000+0.03592,-.440+(-0.00142),1,-12,-70),15,.00036,'Color(0.9, 0.92, 0.9, 1)')
WX=W1-.005
for i,(t,x,y,z,ry,k) in enumerate((('for a good time call the cat',-2.0,.300,WS-.0095,180,26),('NO',-1.80,.262,WS-.0095,180,40),('squeak if you read this',WX,.300,.27,-90,24),('the cheese is a lie\\nthe cheese is a lamp',WX,.268,.575,-90,20),('Bertram was here\\nBertram left',-1.80,.312,WS-.0095,180,20),('I love whoever is reading this\\n(it is probably the queue)',-2.10,.255,WS-.0095,180,18))): s.words(f'Scrawl{i+1}',t,h,T(x,y,z,1,0,ry),k,.00036,('Color(0.95, 0.75, 0.82, 1)','Color(0.86, 0.9, 0.62, 1)','Color(0.7, 0.88, 0.95, 1)')[i%3])
s.words('Occupied','OCCUPIED\\nsince Tuesday',h,T(-2.0425,.178,WS-.018-.196*1.5,1,0,90),22,.00036,INK)
# washroom doors, which open for whoever comes
for i,d in enumerate(WD): s.node(f'WashDoor{i+1}','Node3D',h,T(-X-.012,0,d-.0475),script=s.res('Script','res://props/club/club_door.gd')); s.mesh('Leaf','club_door',f'{h}/WashDoor{i+1}',**QUIET); s.node('Sound','AudioStreamPlayer3D',f'{h}/WashDoor{i+1}',T(0,.09,.045),stream=s.res('AudioStream',A%'small_door'),volume_db=-16.0,pitch_scale=1.5,unit_size=.35,max_db=-12.0,bus='&"Effects"')
# the jar keeps what is smoked in it
# a living flame on every candle, and a little light of its own on the table under it. .24 of a flame upstairs
for i,(x,y,z,r,ch) in enumerate(CANDLES):
    s.mesh(f'Flame{i+1}','candle_flame',h,T(x,y+ch*.95+.030*.24,z,.24),**QUIET)
    if i<6: s.node(f'CandleLight{i+1}','OmniLight3D',h+'/Lights',T(x,y+ch+.016,z),script=s.res('Script','res://room/flicker_light.gd'),sway=.0015,light_color='Color(1, 0.66, 0.32, 1)',light_energy=.026,omni_range=.20,omni_attenuation=1.4,light_specular=.2,light_volumetric_fog_energy=0.0)
s.node('Jar','Node3D',h,T((JX1+JX2)/2,JA,JZ),True,script=s.res('Script','res://props/club/club_jar.gd'))
s.node('Haze','MeshInstance3D',h+'/Jar',visible='false',cast_shadow=0,gi_mode=0,mesh=s.subr('BoxMesh',size='Vector3(%s)'%g(JX1-JX2+.02,2*JR,2*JR)),material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/club/club_jar_haze.gdshader')))
s.node('Film','MeshInstance3D',h+'/Jar',T(JX0-.030-(JX1+JX2)/2,0,0,1,0,90),cast_shadow=0,gi_mode=0,mesh=s.subr('QuadMesh',size='Vector2(%s)'%g(2*JN,2*JN)),material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/club/club_jar_film.gdshader')))
s.node('Fireflies','GPUParticles3D',h+'/Jar',amount=34,lifetime=9.0,preprocess=9.0,cast_shadow=0,gi_mode=0,visibility_aabb='AABB(-0.5, -0.45, -0.45, 1.0, 0.9, 0.9)',process_material=s.subr('ParticleProcessMaterial',emission_shape=6,emission_ring_axis='Vector3(1, 0, 0)',emission_ring_height=.50,emission_ring_radius=.365,emission_ring_inner_radius=.325,direction='Vector3(1, 0, 0)',spread=180.0,initial_velocity_min=.002,initial_velocity_max=.008,gravity='Vector3(0, 0, 0)'),draw_pass_1=s.subr('SphereMesh',radius=.0032,height=.0064,radial_segments=10,rings=5,material=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/club/club_firefly.gdshader'))))
lamp('FogLight',FOG[0]-.03,.27,FOG[1]+.18,'1, 0.80, 0.60',.16,.46); lamp('PopperLight',POP[0]-.10,.28,POP[1]+.17,'1, 0.80, 0.60',.16,.48)
# to play with: a turning podium with a lamp, the fog machine, the cannon (make_clubtoys.py)
SND=lambda name,parent,at,file,db,**kw: s.node(name,'AudioStreamPlayer3D',parent,at,stream=s.res('AudioStream',A%file),volume_db=db,**{**dict(unit_size=.5,max_db=db,bus='&"Effects"'),**kw})
s.node('Podium','Node3D',h,T(POD[0],0,POD[1]),True,script=s.res('Script','res://props/club/club_podium.gd')); q=h+'/Podium'
s.mesh('Case','club_podium',q,**QUIET); s.mesh('Glow','club_podium_glow',q,**QUIET); s.mesh('Wheel','club_cog',q,**QUIET)
s.node('Body','StaticBody3D',q,collision_mask=0); s.node('Slope','CollisionShape3D',q+'/Body',None,shape=s.subr('ConvexPolygonShape3D',points='PackedVector3Array(%s)'%', '.join(g(math.sin(a)*r,y,math.cos(a)*r) for r,y in((PR+.018,0),(PT+.004,PH)) for a in np_ring)))
lx,ly,lz=-.130,RIGY-.045,RIGS[1]-POD[1]; aim=(-lx,PH+.05-ly,-lz); L_=math.sqrt(sum(c*c for c in aim)); yv=[-c/L_ for c in aim]; xv=[yv[1],-yv[0],0]; m_=math.hypot(*xv[:2]); xv=[c/m_ for c in xv]; zv=[xv[1]*yv[2]-xv[2]*yv[1],xv[2]*yv[0]-xv[0]*yv[2],xv[0]*yv[1]-xv[1]*yv[0]]
s.mesh('Yoke','club_yoke',q,T(lx,ly+.040,lz),**QUIET); s.mesh('Lamp','club_head',q,'Transform3D(%s)'%g(*[v[i] for i in range(3) for v in(xv,yv,zv)],lx,ly,lz),**QUIET)
s.mesh('Beam','club_beam',q+'/Lamp',T(0,-.019,0),**QUIET); s.node('Spot','SpotLight3D',q+'/Lamp','Transform3D(1, 0, 0, 0, 0, 1, 0, -1, 0, 0, -0.02, 0)',light_color='Color(1, 0.9, 0.74, 1)',light_energy=0.0,spot_range=1.35,spot_angle=11.0,spot_attenuation=.5,light_specular=.6,light_volumetric_fog_energy=0.0)
s.node('FogMachine','Node3D','.',T(FOG[0],0,FOG[1],1,0,FOG[2]),script=s.res('Script','res://props/club/club_fog.gd')); q='FogMachine'
s.mesh('Cart','club_fogger',q,**QUIET); s.mesh('Tin','club_fogger_tin',q,T(0,.0925,0),**QUIET); s.mesh('Lid','club_fogger_lid',q+'/Tin',T(-.006,.0388,-.022),**QUIET); s.mesh('Needle','club_fogger_needle',q+'/Tin',T(-.0439,.0109,.0290,1,-12,-90),**QUIET)
s.words('Label','PEA\nSOUP',q+'/Tin',T(-.0365,.0186,-.0140,1,-27,-90),24,.00040,'Color(0.16, 0.26, 0.10, 1)')
s.node('Panel','Node3D',q,T(-.0830,.0585,-.0370,1,55,-90)); s.mesh('Button','club_fogger_button',q+'/Panel',T(0,.0060,0),**QUIET)
s.mesh('Sign','club_fogger_sign',q,T(-.0775,.1772,-.0370,1,-4,-90),**QUIET); s.mesh('Arrow','club_fogger_arrow',q,T(-.0850,.1430,-.0370,1,4,-90),**QUIET)
s.node('Flames','Node3D',q)
for i,(x,y,z,r,ch) in enumerate(FOG_CANDLES): s.mesh(f'Flame{i+1}','candle_flame',q+'/Flames',T(x,y+ch*.95+.030*.17,z,.17),**QUIET)
s.node('Burner','OmniLight3D',q,T(0,.045,0),script=s.res('Script','res://room/flicker_light.gd'),sway=.001,light_color='Color(1, 0.62, 0.28, 1)',light_energy=.022,omni_range=.12,omni_attenuation=1.4,light_specular=.2,light_volumetric_fog_energy=0.0)
use(s,'Use','club_fog','Press the button',T(-.020,.105,0),(.180,.215,.230),q); SND('Click',q,T(-.08,.07,-.04),'fog_button',-8.0); SND('Steam',q,T(0,.09,.10),'fog_steam',-8.0)
a=math.radians(FOG[2]); sp=lambda f,y:'Vector3(%s)'%g(FOG[0]+math.sin(a)*f,y,FOG[1]+math.cos(a)*f)
s.node('FloorFog','MeshInstance3D',h,T(0,.11,0),True,visible='false',cast_shadow=0,gi_mode=0,mesh=s.subr('BoxMesh',size='Vector3(3.19, 0.22, 2.69)'),material_override=s.subr('ShaderMaterial',render_priority=-1,shader=s.res('Shader','res://props/club/club_fog.gdshader'),**{'shader_parameter/spout':sp(.112,.083),'shader_parameter/falls':sp(.42,.018)}))
s.body.append(f'[node name="Popper" type="Node3D" parent="." node_paths=PackedStringArray("hall")]\ntransform = {T(POP[0],0,POP[1],1,0,POP[2])}\nscript = {s.res("Script","res://props/club/club_popper.gd")}\nhall = NodePath("../Hall")\n'); q='Popper'
s.mesh('Carriage','club_popper',q,**QUIET); s.mesh('Tube','club_popper_tube',q,T(0,.0560,0,1,-AIM),**QUIET); s.mesh('Paper','club_popper_paper',q+'/Tube',**QUIET); s.mesh('String','club_popper_string',q+'/Tube',T(0,0,-.0440,1,AIM),**QUIET); s.node('Muzzle','Node3D',q+'/Tube',T(0,0,.100))
s.node('Light','OmniLight3D',q+'/Tube/Muzzle',T(0,0,.03),light_color='Color(1, 0.8, 0.55, 1)',light_energy=0.0,omni_range=.6,light_volumetric_fog_energy=0.0)
s.node('Puff','GPUParticles3D',q+'/Tube/Muzzle',emitting='false',amount=40,lifetime=1.3,one_shot='true',explosiveness=.95,cast_shadow=0,gi_mode=0,process_material=s.subr('ParticleProcessMaterial',emission_shape=1,emission_sphere_radius=.018,direction='Vector3(0, 0, 1)',spread=24.0,initial_velocity_min=.12,initial_velocity_max=.55,gravity='Vector3(0, 0.02, 0)',damping_min=.6,damping_max=1.1,scale_min=.6,scale_max=1.6),draw_pass_1=s.subr('SphereMesh',radius=.0022,height=.0044,radial_segments=8,rings=4,material=s.subr('StandardMaterial3D',albedo_color='Color(0.86, 0.82, 0.88, 1)',roughness=1.0)))
use(s,'Use','club_popper','Pull the string',T(0,.075,.005),(.130,.160,.190),q); SND('Bang',q,T(0,.12,.05),'popper_bang',-5.0); SND('Load',q,T(0,.08,0),'popper_load',-14.0)
# solid things
s.node('Body','StaticBody3D','.',collision_mask=0); b='Body'; WY=X+.1; low=GY-GT
for n,*q in(('Ground',W0-.1,X+.1,-.05,0,-Z-.1,Z+.1),('Top',-WY,X+.1,H-.01,H+.05,-Z-.1,Z+.1),('North',-WY,X+.1,0,H,-Z-.1,-Z),('South',-WY,X+.1,0,H,Z,Z+.1),('East',X,X+.1,0,H,-Z,Z),
    ('West1',-WY,-X,0,H,-Z,JZ-.150),('WestJar',-WY,-X,JA+JN,H,JZ-.150,JZ+.150),('West2',-WY,-X,0,H,JZ+.150,WD[0]-.047),('West3',-WY,-X,0,H,WD[0]+.047,WD[1]-.047),('West4',-WY,-X,0,H,WD[1]+.047,DOOR-.0475),('WestTop1',-WY,-X,.188,H,WD[0]-.05,WD[0]+.05),('WestTop2',-WY,-X,.188,H,WD[1]-.05,WD[1]+.05),
    ('West5',-X-.02,-X,.178,H,DOOR-.05,Z),('West6',-X-.02,-X,0,.18,DOOR+.0475,Z),
    ('Stage',-SW,SW,0,STAGE,-Z,SF),('Riser',-RW,RW,STAGE,RISER,-Z,RF),('Booth',-.232,.232,RISER,RISER+.090,BZ-.058,BZ+.058),('Tiles',-.84,.84,0,.90,-Z,-1.278),('Screen',.270,.434,RISER,RISER+.160,BZ-.016,BZ+.016),('Records',-.41,-.31,RISER,RISER+.075,-1.045,-.955),
    ('FrameLeft',-1.0,-.850,0,H,SF-.056,SF+.012),('FrameRight',.850,1.0,0,H,SF-.056,SF+.012),('WingLeft',-.905,-.802,0,H,-Z,SF-.04),('WingRight',.802,.905,0,H,-Z,SF-.04),
    ('Counter',.932+BAR,1.040+BAR,0,.107,-BL,BL),('Shelves',X-.108,X,0,.51,-BL-.005,BL+.005),('Barrel',.965+BAR,1.075+BAR,.10,.198,.030,.120),
    ('GalleryWest',-X,GW,low,GY,GN,Z),('GallerySouth',GW,GE,low,GY,GS,Z),('Rail1',GW-.022,GW-.010,GY,GY+.086,GN,GS+.022),('Rail2',GW-.010,GE,GY,GY+.086,GS+.010,GS+.022),('Rail3',-X,GW-.01,GY,GY+.086,GN+.010,GN+.022),('Rail4',GE-.022,GE-.010,GY,GY+.086,GS+.01,SZ0-.004),('Rail5',GE-.022,GE-.010,GY,GY+.086,SZ1+.004,Z),
    ('Cloak',CLOAK[0]-.175,CLOAK[0]+.175,0,.091,CLOAK[1]-.042,CLOAK[1]+.034),('Prize',.27,.57,GY,GY+.185,Z-.08,Z),
    ('JarFloor',JX2,-X+.03,JF-.02,JF,JZ-.26,JZ+.26),('JarNeckL',-1.765,-X+.02,0,.45,JZ-.30,JZ-.100),('JarNeckR',-1.765,-X+.02,0,.45,JZ+.100,JZ+.30),('JarL',JX2,-1.765,0,.6,JZ-.36,JZ-.252),('JarR',JX2,-1.765,0,.6,JZ+.252,JZ+.36),('JarEnd',JX2-.05,JX2+.035,0,.6,JZ-.3,JZ+.3),('JarTop',JX2,-X,JA+.235,.6,JZ-.3,JZ+.3),('JarTable',-2.135,-2.065,JF,JF+.034,JZ-.034,JZ+.034),('JarBooks',-1.925,-1.875,JF,JF+.034,JZ-.225,JZ-.175),
    ('WashWest',W0-.1,W0,0,WH,WN-.1,WS+.1),('WashNorth',W0,-WY,0,WH,WN-.1,WN),('WashSouth',W0,-WY,0,WH,WS,WS+.1),('WashTop',W0,-WY,WH,WH+.05,WN,WS),('Basins',-2.035,-1.725,0,.096,WN,WN+.086),('Stalls',W0,-2.046,0,.27,WS-.018-.196*3-.008,WS),
    ('Popper',POP[0]-.052,POP[0]+.052,0,.13,POP[1]-.050,POP[1]+.050),('Crate1',X-.19,X-.03,0,.15,-.84,-.68),('Crate2',X-.155,X-.025,0,.125,.675,.805),('Lid',-X,-X+.075,0,.29,JZ+.166,JZ+.444)): solid(s,b,n,*q)
round_(s,b,'Cheese',CHEESE[0],0,CHEESE[1],.098,.100)
for i,x in enumerate(SOFAS): solid(s,b,f'Sofa{i+1}',x-.176,x+.176,0,.042,SZ-.056,SZ+.056); solid(s,b,f'Sofa{i+1}Back',x-.176,x+.176,.04,.120,SZ+.040,SZ+.075); round_(s,b,f'SofaTable{i+1}',x+.02,0,1.040,.031,.056)
for i,(x,z) in enumerate(CUPS): solid(s,b,f'Cup{i+1}',x-.125,x+.058,GY,GY+.050,z-.115,z+.115); solid(s,b,f'Cup{i+1}Back',x-.135,x-.105,GY,GY+.115,z-.115,z+.115); round_(s,b,f'CupTable{i+1}',-1.265,GY,z,.031,.056)
for i,(x,z) in enumerate(BEANS): round_(s,b,f'Bean{i+1}',x,GY,z,.066,.054)
round_(s,b,'BeanTable',-.34,GY,1.02,.031,.056)
for i,(x,z) in enumerate(((-X+.06,GN+.08),(-X+.07,Z-.08),(.72,Z-.06))): round_(s,b,f'Plant{i+1}',x,GY,z,.032,.09)
for i,(x,z) in enumerate(COLUMNS): round_(s,b,f'Pencil{i+1}',x-.012*(x<=GW+.01),0,z+.012*(z>=GS-.01),.020,low)
for sg,n in((-1,'Left'),(1,'Right')):
    round_(s,b,'Speaker'+n,sg*SPK[0],0,SPK[1],.125,.60); ramp(s,b,'StageSteps'+n,[(sg*.60+x,y,z) for x in(-.095,.095) for y,z in((0,SF+.122),(STAGE,SF),(0,SF))]); ramp(s,b,'RiserSteps'+n,[(sg*x,y,z) for z in(-1.232,-1.078) for x,y in((RW+.095,STAGE),(RW,RISER),(RW,STAGE))])
ramp(s,b,'JarSteps',[(x,y,z) for z in(JZ-.105,JZ+.105) for x,y in((-1.400,0),(-X+.030,JF),(-X+.030,0))])
ramp(s,b,'Stairs',[(x,y,z) for z in(SZ0,SZ1) for x,y in((SX1+.012,0),(SX1-.056,.043),(SX0+.006,GY+.0004),(SX0-.030,GY+.0004),(SX0-.002,0))])
for n,z in(('Banister1',SZ0+.004),('Banister2',SZ1-.012)): ramp(s,b,n,[(x,y,z+d) for d in(0,.008) for x,y in((SX1-.02,0),(SX1-.02,.100),(SX0,GY+.080),(SX0,GY-.05))])
s.node('FogMachine','CollisionShape3D',b,T(FOG[0]-.018*math.cos(math.radians(FOG[2])),.07,FOG[1]+.018*math.sin(math.radians(FOG[2])),1,0,FOG[2]),shape=s.subr('BoxShape3D',size='Vector3(0.158, 0.14, 0.17)'))
for i,z in enumerate(STOOLS): round_(s,b,f'Stool{i+1}',STX,0,z,.026,.066)
round_(s,b,'DjBody',0,RISER,DJ[2],.030,.19); round_(s,b,'KeeperBody',1.125+BAR,0,.030,.030,.13); round_(s,b,'CloakBody',CLOAK[0],0,1.235,.030,.13)
use(s,'DjUse','club_dj','Talk to the DJ',T(0,DJ[1]+.085,DJ[2]),(.10,.17,.08)); talker(s,'DjTalker','club_dj','.',T(0,DJ[1]+.185,DJ[2]+.02),1.5)
s.node('Cloakroom','Node3D','.',script=s.res('Script','res://props/club/club_chatter.gd'),topics='Array[StringName]([&"chat"])'); mouse('Mouse','cloak','Cloakroom',T(CLOAK[0],.012,1.235,.140,0,180),4,notices=.6); talker(s,'Talker','club_cloak','Cloakroom',T(CLOAK[0],.178,1.215),.8,'Vector2(60, 140)'); use(s,'Interactable','club_cloak','Hand in your coat',T(CLOAK[0],.115,1.215),(.11,.13,.09),'Cloakroom')
s.node('Stall','Node3D','.',script=s.res('Script','res://props/club/club_chatter.gd'),topics='Array[StringName]([&"chat"])',knocks='true'); zq=WS-.018-.196*1.5; talker(s,'Talker','club_stall','Stall',T(-2.06,.215,zq),.6,'Vector2(70, 160)'); use(s,'Interactable','club_stall','Knock',T(-2.045,.120,zq),(.03,.19,.165),'Stall'); s.node('Knock','AudioStreamPlayer3D','Stall',T(-2.045,.12,zq),stream=s.res('AudioStream',A%'small_knock'),volume_db=-8.0,unit_size=.5,max_db=-6.0,bus='&"Effects"')
# the screen beside the DJ, facing whoever stands behind it
s.node('Booth','Node3D','.',T(.352,RISER,BZ,1,0,180),paths='"queue"',script=s.res('Script','res://props/club/club_booth.gd'),queue='NodePath("../Queue")')
s.mesh('Stand','club_screen','Booth',**QUIET); s.node('Screen','MeshInstance3D','Booth',T(0,.1150,.0075,1,-14),True,mesh=s.subr('QuadMesh',size='Vector2(0.1561, 0.068)'),**QUIET)
use(s,'Use','club_booth','Choose a song',T(0,.085,.004),(.185,.150,.050),'Booth')
s.node('LeanIn','Node3D','Booth',T(0,.1450,.1290,1,-14),paths='"interactable"',script=s.res('Script','res://interaction/lean_in.gd'),interactable='NodePath("../Use")',fov=40.0,hint='"[Mouse]  Point, click and scroll        [Keys]  Type        [Alt] [Left]  Back one page        [Esc]  Step back"')
s.node('Page','Node','Booth',script=PAGE_,for_choosing='true'); s.node('Frame','SubViewport','Booth/Page',**FRAME)
s.node('Desk','SubViewport','Booth',disable_3d='true',size='Vector2i(2480, 1080)',render_target_update_mode=0); s.node('View','Control','Booth/Desk',script=s.res('Script','res://props/club/club_desk.gd'),offset_right=2480.0,offset_bottom=1080.0)
# where to sit. After moving one or changing its shape: dev/seats58.gd
SEAT=s.res('Script','res://interaction/seat.gd'); PS=s.res('Script','res://props/plain_seat.gd')
def seat(n,id,x,y,z,yaw,top,lines,prompt,out,size=(.120,.110,.110),back=0,**kw):
    s.node(n,'Node3D','.',T(x,y,z,1,0,yaw),script=PS,lines='Array[String]([%s])'%', '.join(f'"{l}"' for l in lines)); use(s,'Use',id,prompt,T(0,size[1]/2,back),size,n)
    s.node('Seat','Node3D',n,None,paths='"eye", "exit", "interactable"',script=SEAT,eye='NodePath("../Eye")',exit='NodePath("../Exit")',interactable='NodePath("../Use")',yaw_limit=2.4,rest_pitch=.03,for_the_tiny='true',**kw)
    s.node('Eye','Marker3D',n,T(0,top+(PLAIN if 'cross_legged' not in kw else .84)*S,0,1,0,180)); s.node('Exit','Marker3D',n,T(out[0],.004,out[1]))
SOFA=["A sardine tin, reupholstered. There is still a hint of the sea.","The lid is rolled up behind you like a very small wave.","From here one can see everybody pretend not to look at each other."]
CUPL=["A teacup with a bite taken out of it. The best table in the house.","Box seats. The box is porcelain.","From up here the dance floor looks almost organized."]
BEAN=["An actual bean. It has been sat in by better mice than you.","The bean takes your shape, and keeps its opinion to itself.","It is very hard to leave a bean."]
JARL=["Inside the glass, the music is only a heartbeat somebody else is having.","The earth glows a little. It has been told not to.","Whoever buried this jar forgot what for. This, probably."]
STL=["The regulars nod. You are a regular now.","A stool that does not wobble. In here, that is a luxury.","Elbows on the dominoes. Do not finish the row."]
for i in range(4): sg=-1 if i%2==0 else 1; seat(f'Seat{i+1}',f'club_seat_{i+1}',SOFAS[i//2]+sg*.072,0,SZ-.014,180,.043,SOFA,'Sit in the sardine tin',(-sg*.024,.100),(.130,.115,.110),-.005)
for i,(x,z) in enumerate(BEANS): seat(f'Seat{i+5}',f'club_seat_{i+5}',x,GY,z-.018,180,.0545,BEAN,'Sink into the bean',(.09,-.004),(.140,.125,.130),-.01)
for i in range(4): sg=-1 if i%2==0 else 1; x,z=CUPS[i//2]; seat(f'Seat{i+7}',f'club_seat_{i+7}',x+.018,GY,z+sg*.046,90,.0525,CUPL,'Sit in the teacup',(-sg*.060,.090),(.088,.120,.130),-.02)
for i,(x,z,yaw) in enumerate(CUSHIONS): seat(f'Seat{i+11}',f'club_seat_{i+11}',x,JF,z,yaw,.0225,JARL,'Sit on the cushion',((.0,.13),(-.10,.03),(.10,.03))[i],(.115,.045,.115),cross_legged='true')
for i,z in enumerate(STOOLS): seat(f'Stool{i+1}',f'club_stool_{i+1}',STX,0,z,90,.0675,STL,'Sit at the bar',(0,-.075),(.062,.082,.062))
# ---- the bar
s.node('Bar','Node3D','.',T(BAR,0,0),True,script=s.res('Script','res://props/club/club_bar.gd'))
s.node('Keeper','Node3D','Bar'); mouse('Mouse','barkeep','Bar/Keeper',T(1.120,0,.030,.138,0,-90),5,notices=.7); talker(s,'Talker','club_barkeep','Bar/Keeper',T(1.112,.160,.030),.8)
use(s,'Interactable','club_barkeep','Ask for a beer',T(1.112,.150,.030),(.070,.100,.090),'Bar/Keeper')
use(s,'Barrel','club_barrel','Pour yourself a beer',T(1.0085,.155,.075),(.105,.120,.105),'Bar'); use(s,'Cap','club_joints','Take a joint',T(.977,.114,-.180),(.042,.030,.064),'Bar')
use(s,'MugSpot','club_mug','Take the mug',T(.960,.112,.010),(.036,.036,.036),'Bar'); use(s,'PipeSpot','club_pipe','Take the pipe',T(.975,.118,.345),(.070,.044,.110),'Bar')
IH=s.res('Script','res://interaction/item_home.gd')
def home(name,at,item,scene_,inter=None,**kw): s.node(name,'Node3D','Bar',at,True,paths='"item"'+(', "interactable"' if inter else ''),script=IH,item=f'NodePath("{item}")',**({'interactable':f'NodePath("../{inter}")'} if inter else {})); inst(s,item,scene_,'Bar/'+name,**kw)
home('MugHome',T(.960,.1008,.010,S,0,-55),'Tankard','res://items/tankard.tscn','MugSpot'); home('JointHome',T(.9755,.109,-.180,S,0,-90),'Joint','res://items/joint.tscn'); home('PipeHome',T(.990,.1180,.364,S,8,12),'LongPipe','res://items/long_pipe.tscn','PipeSpot',weed=s.res('Resource','res://pipeweed/widows_plum.tres'))
# whoever rolls: the tray at the origin, the mouse on a matchbox behind it, at +X (see club_roller.gd)
r_='Bar/Roller'; s.node('Roller','Node3D','Bar',T(1.000,.1003,-.180),script=s.res('Script','res://props/club/club_roller.gd'),paper=s.res('ArrayMesh',M%'mousecup_roll_sheet'),rolled=s.res('ArrayMesh',M%'mousecup_roll_joint'))
s.mesh('Tray','club_tray',r_,**QUIET); s.node('Joints','Node3D',r_,None,True)
for i in range(8): s.mesh(f'Joint{i+1}','club_joint',r_+'/Joints',T(-.0247,.0088,(i-3.5)*.0066),**QUIET)
s.mesh('Flying','club_joint',r_,None,True,visible='false',**QUIET); mouse('Mouse','roller',r_,T(.062,-.0403,0,.138,0,-90),20,notices=0); talker(s,'Talker','club_roller',r_,T(.055,.100,0),.8,'Vector2(70, 150)')
use(s,'Interactable','club_roller','Watch the master at work',T(.060,.050,0),(.070,.100,.085),r_)
# the soda fountain: the mouse on a box behind it, at +X (see club_fizzer.gd). Models: dev/props36/make_fizz.py. The glass waits before it, on the side of the guests
f_='Bar/Fizzer'; FZ=.212; s.node('Fizzer','Node3D','Bar',T(1.000,.1003,FZ),script=s.res('Script','res://props/club/club_fizzer.gd'),polishing=s.res('ArrayMesh',M%'mousecup_fizz_polish'),tongs=s.res('ArrayMesh',M%'mousecup_fizz_tongs'))
for n in('bar','glow','sweets','glass'): s.mesh(n.title(),'fizz_'+n,f_,**QUIET)
s.mesh('Lever','fizz_lever',f_,T(.006,.0360,.026),**QUIET); mouse('Mouse','fizzer',f_,T(.062,-.0403,0,.138,0,-90),22,notices=.45,late=.3); talker(s,'Talker','club_fizzer',f_,T(.055,.112,0),.8,'Vector2(80, 170)')
use(s,'Interactable','club_fizzer','Ask for a Bliss Bomb',T(.062,.058,0),(.066,.100,.085),f_)
s.node('Spout','Node3D',f_,T(0,.0268,.010,.125)); s.node('Stream','Node3D',f_+'/Spout'); s.node('Mesh','MeshInstance3D',f_+'/Spout/Stream',T(0,-.5,0),cast_shadow=0,material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/beer_stream.gdshader'),**{'shader_parameter/beer':'Color(0.72, 0.86, 0.92, 1)','shader_parameter/glint':'Color(1, 1, 1, 1)'}),mesh=s.subr('CylinderMesh',top_radius=.0082,bottom_radius=.0060,height=1.0,radial_segments=20,rings=14))
for n,a,db in(('Soda','fizz_soda',0.0),('Slide','fizz_slide',-8.0)): s.node(n,'AudioStreamPlayer3D',f_,T(0,.03,.01),stream=s.res('AudioStream',A%a),unit_size=.5,volume_db=db,max_db=0.0,bus='&"Effects"')
home('BlissHome',T(.9500,.1003,FZ-.004,.17),'BlissGlass','res://items/bliss_glass.tscn')
s.node('Bliss','Node3D','Bar',T(.970,.1003,FZ,.17,0,-90),paths='"glass_home", "fizzer", "interactable", "morsel"',script=s.res('Script','res://trips/bliss_dose.gd'),glass_home='NodePath("../BlissHome")',fizzer='NodePath("../Fizzer")',trip=s.res('Resource','res://trips/data/bliss_bombs.tres'),interactable='NodePath("Use")',morsel='NodePath("Tablet")')
s.mesh('Tablet','bliss_star','Bar/Bliss',T(0,.045,0),**QUIET); use(s,'Use','club_bliss','Ask for a Bliss Bomb',T(-.01,.11,.03),(.70,.22,.36),'Bar/Bliss')
s.node('Sound','AudioStreamPlayer','Bar/Bliss',stream=s.res('AudioStream',A%'bliss_plop'),volume_db=-9.0,bus='&"Effects"'); s.node('Fizz','AudioStreamPlayer3D','Bar/Bliss',stream=s.res('AudioStream',A%'bliss_fizz'),unit_size=.5,volume_db=-6.0,max_db=-3.0,bus='&"Effects"')
K=.125; s.node('PourSpot','Node3D','Bar',T(.9525,.1008,.075,S,0,-125),True)
s.node('Tap','Node3D','Bar',T(.9675,.1315,.075,K,0,-90),True,script=s.res('Script','res://props/beer_tap.gd')); t='Bar/Tap'
s.mesh('Part','keg_tap',t,**QUIET); s.node('Handle','Node3D',t,T(0,.022,.12),True); s.mesh('Part','keg_handle',t+'/Handle',**QUIET); s.node('Spout','Node3D',t,T(0,-.057,.12),True); s.node('Stream','Node3D',t+'/Spout',None,True)
s.node('Mesh','MeshInstance3D',t+'/Spout/Stream',T(0,-.5,0),cast_shadow=0,material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/beer_stream.gdshader'),**{'shader_parameter/beer':'Color(0.9, 0.56, 0.12, 1)','shader_parameter/glint':'Color(1, 0.86, 0.52, 1)'}),mesh=s.subr('CylinderMesh',top_radius=.0078,bottom_radius=.0052,height=1.0,radial_segments=20,rings=14))
s.node('Drip','Node3D',t+'/Spout',None,True); s.node('Part','MeshInstance3D',t+'/Spout/Drip',T(0,0,0,1),cast_shadow=0,mesh=s.subr('SphereMesh',radius=.007,height=.020,radial_segments=14,rings=8,material=s.subr('StandardMaterial3D',albedo_color='Color(0.95, 0.62, 0.2, 1)',roughness=.1)))
s.node('Splash','GPUParticles3D',t+'/Spout',T(0,-.1,0),True,emitting='false',amount=22,lifetime=.38,local_coords='true',cast_shadow=0,process_material=s.subr('ParticleProcessMaterial',emission_shape=1,emission_sphere_radius=.012,direction='Vector3(0, 1, 0)',spread=62.0,initial_velocity_min=.12,initial_velocity_max=.32,gravity='Vector3(0, -2.6, 0)'),draw_pass_1=s.subr('SphereMesh',radius=.0045,height=.009,radial_segments=10,rings=5,material=s.subr('StandardMaterial3D',albedo_color='Color(0.98, 0.86, 0.6, 1)',roughness=.2)))
s.node('PourSound','AudioStreamPlayer3D',t,None,True,stream=s.res('AudioStream',A%'beer_pour'),unit_size=1.0,volume_db=-4.0,max_db=0.0,bus='&"Effects"')
s.write()

# ---- the house: nodes of the same name and place are replaced, so this may run again
F='props/small_door.tscn'; old=open(F,encoding='utf8').read(); old=re.sub(r'\[ext_resource [^\n]*id="c74_[^\n]*\n','',old); old=re.sub(r'\[sub_resource [^\n]*id="c74_[^\n]*\n(?:[^\n\[]+\n)*\n?','',old)
old=re.sub(r'(?s)\[node name="Shape" type="CollisionShape3D" parent="Body"[^\n]*\n.*?(?=\[node)','',old); old=re.sub(r'(?s)\[sub_resource type="BoxShape3D" id="BoxShape3D_as1qb"\]\nsize[^\n]*\n\n','',old)
s=scene('x','X','res://props/small_door.gd'); s.body.clear()
s.mesh('Upstairs','house_upstairs','Visual',None,True,visible='false',gi_mode=0)
inst(s,'Passage','res://props/club/club_passage.tscn','.',T(-.180,.262,-.250),unique=True,visible='false')
b='Body'
for n,*q in(('Floor',-.25,.25,-.03,.007,-.60,.125),('FrontLeft',-.180,-.112,0,.27,.104,.146),('FrontRight',.033,.180,0,.27,.104,.146),('FrontTop',-.12,.04,.228,.27,.104,.146),
    ('SideLeft',-.19,-.158,0,.27,-.02,.13),('SideRight',.158,.19,0,.27,-.02,.13),('ReturnLeft',-.25,-.158,0,.27,-.030,0),('ReturnRight',.158,.25,0,.27,-.030,0),
    ('Left',-.25,-.225,0,.51,-.60,-.0),('Right',.225,.25,0,.51,-.60,0),('Back',-.25,.25,0,.51,-.60,-.565),('UpFront',-.25,.25,.256,.51,-.030,0),
    ('Storey',-.25,.25,.247,.262,-.458,.13),('StoreyLeft',-.25,-.145,.247,.262,-.60,-.458),('StoreyRight',.118,.25,.247,.262,-.60,-.458),('Banister',-.128,.108,0,.336,-.4615,-.4555),
    ('Roof',-.20,.20,.268,.43,-.0,.18),('UpTop',-.25,.25,.50,.53,-.60,0),('Wall1',-.130,-.112,.262,.50,-.358,-.1405),('Wall2',-.130,-.112,.262,.50,-.0495,-.03),('Wall3',-.130,-.112,.438,.50,-.145,-.045),('Wall4',-.112,-.050,.262,.50,-.372,-.358),('Wall5',-.064,-.050,.262,.50,-.462,-.360),('Wall6',-.236,-.050,.262,.50,-.462,-.452),
    ('Crates',.137,.225,.262,.345,-.085,-.030),('Bench',.187,.225,.262,.312,-.278,-.122)): solid(s,b,n,*q)
# the ground floor, in meters of somebody small, as in dev/props36/make_home.py and dev/home78.gd
def big(n,*q): solid(s,b,n,*[v*.09+(.007 if i in(2,3) else 0) for i,v in enumerate(q)])
def pillar(n,x,z,r,h): round_(s,b,n,x*.09,.007,z*.09,r*.09,h*.09)
for n,*q in(('Landing',-2.6,-1.39,0,.607,-6.4,-5.06),('Railing',-1.44,-1.34,0,1.70,-5.10,-4.42),('Store',1.31,2.5,0,2.6,-6.3,-4.98),('Kitchen',1.72,2.5,0,2.55,-4.98,-2.50),('Hearth',1.66,2.5,0,2.62,-2.28,-.62),('Bed',-2.5,-1.15,0,.60,-2.64,-.36),('FenceLeft',.14,.36,0,.10,-5.0,-4.83),('FenceRight',.76,.92,0,.10,-5.0,-4.83)): big(n,*q)
m=lambda x,y,z:(x*.09,.007+y*.09,z*.09)
ramp(s,b,'Steps',[m(x,y,z) for x in(-2.6,-1.39) for y,z in((-.03,-4.22),(.607,-5.06),(-.03,-5.06))]); ramp(s,b,'Stairs',[m(x,y,z) for z in(-6.4,-5.06) for x,y in((-1.50,.607),(1.31,2.833),(1.31,0),(-1.50,0))])
pillar('Armchair',.66,-1.74,.50,1.14); pillar('LanternTable',.52,-2.58,.30,.85); pillar('Table',1.17,.42,.46,.79); pillar('Stool',.70,.02,.20,.42); pillar('Spool',-2.16,-2.92,.26,.60); round_(s,b,'Post1',-.078,.262,-.0430,.007,.07); round_(s,b,'Post2',-.078,.262,-.1540,.007,.07)
s.node('Leaf','StaticBody3D','.',collision_mask=0); solid(s,'Leaf','LeafShape',-.115,.036,0,.23,.118,.140,True)
use(s,'TalkTo','small_neighbor','Talk to the very small wizard',T(0,.85,0),(.75,1.75,.75),'Visual/SmallWizard',True,enabled='false')
s.node('FireLight','OmniLight3D','Visual',T(.143,.040,-.1305),True,light_color='Color(1, 0.6, 0.28, 1)',light_energy=0.0,omni_range=.42)
s.node('LandingLight','OmniLight3D','Visual',T(.100,.405,-.250),True,light_color='Color(1, 0.74, 0.46, 1)',light_energy=.05,omni_range=.42); s.node('Neon','OmniLight3D','Visual',T(-.060,.475,-.100),True,light_color='Color(1, 0.36, 0.62, 1)',light_energy=.05,omni_range=.30)
s.words('Sign','The Squeakeasy','Visual/Upstairs',T(-.1100,.4600,-.095,1,0,90),60,.00020,'Color(1, 0.62, 0.8, 1)'); s.body[-1]=s.body[-1].replace('shaded = true','shaded = false')
s.node('Bouncer','Node3D','.',T(-.082,.262,-.196),True,paths='"house"',script=s.res('Script','res://props/club/bouncer.gd'),house='NodePath("..")',visible='false'); mouse('Mouse','bouncer','Bouncer',T(.014,0,0,.172,0,72),8,notices=.45)
talker(s,'Talker','club_bouncer','Bouncer',T(.010,.198,0),.7,'Vector2(50, 120)'); use(s,'Interactable','club_bouncer','Ask to be let in',T(.004,.088,0),(.085,.176,.078),'Bouncer')
s.node('Rope','MeshInstance3D','Bouncer',T(.004,0,.046),True,script=s.res('Script','res://props/club/club_rope.gd'),cast_shadow=0,gi_mode=0)
s.node('RopeBody','StaticBody3D','Bouncer',collision_mask=0); solid(s,'Bouncer/RopeBody','RopeShape',-.006,.012,0,.16,.030,.170,True); s.node('Self','StaticBody3D','Bouncer',collision_mask=0); solid(s,'Bouncer/Self','Shape',-.036,.034,0,.16,-.040,.038)
s.node('RopeSound','AudioStreamPlayer3D','Bouncer',T(0,.06,.1),True,stream=s.res('AudioStream',A%'tea_tin'),volume_db=-12.0,pitch_scale=1.3,unit_size=.6,max_db=-3.0,bus='&"Effects"')
head=lambda q:tuple(re.search(k+r'="([^"]*)"',q.split('\n')[0]) and re.search(k+r'="([^"]*)"',q.split('\n')[0])[1] for k in('name','parent')); fresh={head(q) for q in s.body}
parts=re.split(r'(?m)^(?=\[node )',old); old=parts[0]+''.join(q for q in parts[1:] if head(q) not in fresh)
new='\n'.join(s.body); ext=''.join(f'[ext_resource type="{k}" path="{p}" id="{i}"]\n' for p,(k,i) in s.ext.items() if f'ExtResource("{i}")' in new+''.join(s.sub)); sub='\n'.join(s.sub)+'\n'
for i in sorted(re.findall(r' id="([^"]+)"\]',ext+sub),key=len,reverse=True): new,ext,sub=[re.sub(r'(?<=")%s(?=")'%re.escape(i),'c74_'+i,q) for q in(new,ext,sub)]
i=old.index('[ext_resource'); old=old[:i]+ext+old[i:]; i=old.index('[node'); old=old[:i]+sub+old[i:]

# parts of Visual have to come before whatever follows it, which does not matter to Godot: parents are there already
open(F,'w',encoding='utf8',newline='\n').write(old.rstrip('\n')+'\n\n'+new); print('WROTE small_door')

# ---- the room
F='room/tower_room.tscn'; r=open(F,encoding='utf8').read()
if 'HouseCut2' not in r:
    a='[node name="WindowCut" '; r=r.replace(a,'[node name="HouseCut2" type="CSGBox3D" parent="Shell"]\ntransform = Transform3D(0.13052595, 0, 0.9914449, 0, 1, 0, -0.9914449, 0, 0.13052595, -5.69831, 0.2545, -0.7502)\noperation = 2\nsize = Vector3(0.47, 0.515, 0.545)\nmaterial = ExtResource("unseen_52")\n\n'+a,1)
if 'MouseClub' not in r:
    i=r.index('[ext_resource'); r=r[:i]+'[ext_resource type="PackedScene" path="res://props/mouse_club.tscn" id="club_74"]\n'+r[i:]
    a='[node name="FloatingCandles" '; r=r.replace(a,f'[node name="MouseClub" parent="Props" node_paths=PackedStringArray("house") instance=ExtResource("club_74")]\ntransform = Transform3D(0.13052595, 0, 0.9914449, 0, 1, 0, -0.9914449, 0, 0.13052595, 0, {DEEP:g}, 0)\nhouse = NodePath("../SmallDoor")\n\n'+a,1)
open(F,'w',encoding='utf8',newline='\n').write(r); print('WROTE room')
