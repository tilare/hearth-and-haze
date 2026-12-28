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

# ---- the club. Across x, the DJ at -Z, the way in at -X
X,Z,H,DOOR=1.30,1.10,.76,.62
s=scene('mouse_club','MouseClub','res://props/mouse_club.gd')
inst(s,'Passage','res://props/club/club_passage.tscn','.',T(-1.37,0,.775))
s.node('Beat','Node','.',script=s.res('Script','res://props/club/club_beat.gd'))
for d in 'AB': s.node('Deck'+d,'AudioStreamPlayer','Beat',bus='&"Club"')
FRAME=dict(disable_3d='true',size='Vector2i(2, 2)',render_target_update_mode=0); PAGE_=s.res('Script','res://props/club/club_page.gd')
s.node('Queue','Node','.',script=s.res('Script','res://props/club/club_queue.gd')); s.node('Song','Node','.',script=PAGE_); s.node('Frame','SubViewport','Song',**FRAME)
s.node('Hall','Node3D','.',None,True,visible='false'); h='Hall'
for n in('hall','booth','tiles_frame','tiles','bar','bar_glass','lounge','cheese','rigs','strings','bulbs','neon'): s.mesh(n.title().replace('_',''),'club_'+n,h,T(0,.360,-1.045) if 'tiles' in n else None,n=='tiles',**QUIET)
s.mesh('Floor','club_floor',h,None,True,**QUIET)
for sg,n in((-1,'Left'),(1,'Right')):
    s.mesh('Deck'+n,'club_deck',h,T(sg*.140,.185,-.772),True,**QUIET); s.node('Speaker'+n,'Node3D',h,T(sg*.930,0,-.880,1,0,-sg*24)); s.mesh('Case','club_speaker',f'{h}/Speaker{n}',**QUIET); s.mesh('Cone','club_cone',f'{h}/Speaker{n}',**QUIET)
CM='res://props/club/club_mouse.gd'
def mouse(name,look,parent,at,dance,unique=False,**kw): s.node(name,'MeshInstance3D',parent,at,unique,mesh=s.res('ArrayMesh',M%('mouse_'+look)),script=s.res('Script',CM),dance=dance,stands_firm='true',**kw)
mouse('Dj','dj',h,T(0,.085,-.900,.135),6,True,notices=.7)
s.node('Crowd','Node3D',h,None,True,paths='"beat"',script=s.res('Script','res://props/club/club_crowd.gd'),beat='NodePath("../../Beat")')
s.node('Cheer','AudioStreamPlayer3D',h+'/Crowd',T(0,.12,0),stream=s.res('AudioStream',A%'fireworks_cheer'),volume_db=-3.0,pitch_scale=1.7,unit_size=1.0,max_db=0.0,bus='&"Effects"')
s.node('Lights','Node3D',h,None,True,paths='"beat"',script=s.res('Script','res://props/club/club_lights.gd'),beat='NodePath("../../Beat")')
s.mesh('Ball','club_ball',h+'/Lights',T(0,.550,-.05),True,**QUIET)
def lamp(name,x,y,z,color,energy,reach,**kw): s.node(name,'OmniLight3D',h+'/Lights',T(x,y,z),True,light_color=f'Color({color}, 1)',light_energy=energy,omni_range=reach,omni_attenuation=1.2,light_volumetric_fog_energy=0.0,**{'light_specular':.3,**kw})
s.node('Specks','MeshInstance3D',h+'/Lights',T(0,H/2,0),True,cast_shadow=0,gi_mode=0,mesh=s.subr('BoxMesh',size='Vector3(%s)'%g(2*X+.1,H+.06,2*Z+.1)),material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/club/club_specks.gdshader')))
s.node('Confetti','GPUParticles3D',h,T(0,.70,-.05),True,emitting='false',amount=420,lifetime=6.0,one_shot='true',explosiveness=.55,cast_shadow=0,gi_mode=0,visibility_aabb='AABB(-1.3, -0.9, -1.1, 2.6, 1.0, 2.2)',process_material=s.subr('ParticleProcessMaterial',emission_shape=3,emission_box_extents='Vector3(0.7, 0.01, 0.6)',direction='Vector3(0, -1, 0)',spread=40.0,initial_velocity_min=.02,initial_velocity_max=.12,gravity='Vector3(0, -0.11, 0)',damping_min=.08,damping_max=.2),draw_pass_1=s.subr('QuadMesh',size='Vector2(0.013, 0.009)',material=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/club/club_confetti.gdshader'))))
lamp('FloorGlow',0,.10,-.05,'1, 0.4, 0.6',.2,.85,light_specular=0.0); lamp('WallGlow',0,.36,-.82,'0.3, 0.7, 1',.2,1.0)
lamp('BarLight',1.08,.40,0,'1, 0.72, 0.42',.34,.75); lamp('CheeseLight',-1.10,.16,-.58,'1, 0.68, 0.3',.22,.55); lamp('LoungeLight',-.15,.26,.84,'1, 0.5, 0.6',.26,.85); lamp('DoorLight',-1.16,.22,.62,'0.75, 0.45, 1',.16,.6); lamp('StageLight',0,.40,-.70,'1, 0.8, 0.62',.11,.45)
# signs
def sign(name,text,x,y,z,ry,size,color): s.words(name,text,h,T(x,y,z,1,0,ry),size,.00040,color)
sign('House1','THE SQUEAKEASY',0,.690,-1.030,0,118,'Color(1, 0.42, 0.7, 1)'); s.body[-1]=s.body[-1].replace('shaded = true','shaded = false')
sign('House2','No cats. No exceptions. No cats.',-1.283,.330,-.24,90,62,'Color(0.93, 0.86, 0.72, 1)'); sign('House3','Tips: buttons only',1.243,.425,.005,-90,62,'Color(1, 0.8, 0.5, 1)')
# solid things
s.node('Body','StaticBody3D','.',collision_mask=0); b='Body'
for n,*q in(('Ground',-X-.02,X+.1,-.05,0,-Z-.1,Z+.1),('Top',-X-.1,X+.1,H-.01,H+.05,-Z-.1,Z+.1),('North',-X-.1,X+.1,0,H,-Z-.1,-Z),('South',-X-.1,X+.1,0,H,Z,Z+.1),('East',X,X+.1,0,H,-Z,Z),
    ('West1',-X-.1,-X,0,H,-Z,DOOR-.0475),('West2',-X-.1,-X,0,H,1.0,Z),('West3',-X-.02,-X,.178,H,DOOR-.05,1.0),('West4',-X-.02,-X,0,.18,DOOR+.0475,1.0),
    ('Stage',-.56,.56,0,.085,-Z,-.690),('Booth',-.222,.222,.08,.180,-.826,-.714),('Tiles',-.70,.70,0,.65,-Z,-1.020),
    ('Screen',.270,.434,.085,.245,-.806,-.774),('Counter',.932,1.040,0,.107,-.458,.466),('Shelves',1.205,1.30,0,.42,-.46,.46),('Barrel',.965,1.075,.10,.198,.030,.120),
    ('Sofa1',-.650,-.290,0,.060,.905,1.03),('Sofa1Back',-.650,-.290,.06,.145,1.005,1.05),('Sofa2',0,.360,0,.060,.905,1.03),('Sofa2Back',0,.360,.06,.145,1.005,1.05),
    ('Bean1',-1.215,-1.085,0,.045,.105,.235),('Bean2',-1.215,-1.085,0,.045,.305,.435),('Cheese',-1.21,-1.03,0,.116,-.72,-.53)): solid(s,b,n,*q)
ramp(s,b,'Ruler',[(x,y,z) for z in(-.950,-.842) for x,y in((.772,0),(.515,.088),(.515,0))])
for sg,n in((-1,'Left'),(1,'Right')): round_(s,b,'Speaker'+n,sg*.930,0,-.890,.105,.40)
for i,z in enumerate((-.300,-.095,.300)): round_(s,b,f'Stool{i+1}',.850,0,z,.030,.062)
for i,x in enumerate((-.470,.180)): round_(s,b,f'Table{i+1}',x,0,.765,.033,.062)
round_(s,b,'DjBody',0,.085,-.905,.030,.13); round_(s,b,'KeeperBody',1.125,0,.030,.030,.13)
use(s,'DjUse','club_dj','Talk to the DJ',T(0,.165,-.895),(.10,.17,.08)); talker(s,'DjTalker','club_dj','.',T(0,.245,-.88),1.3)
# the screen beside the DJ, facing whoever stands behind it
s.node('Booth','Node3D','.',T(.352,.085,-.790,1,0,180),paths='"queue"',script=s.res('Script','res://props/club/club_booth.gd'),queue='NodePath("../Queue")')
s.mesh('Stand','club_screen','Booth',**QUIET); s.node('Screen','MeshInstance3D','Booth',T(0,.1150,.0075,1,-14),True,mesh=s.subr('QuadMesh',size='Vector2(0.1561, 0.068)'),**QUIET)
use(s,'Use','club_booth','Choose a song',T(0,.085,.004),(.185,.150,.050),'Booth')
s.node('LeanIn','Node3D','Booth',T(0,.1450,.1290,1,-14),paths='"interactable"',script=s.res('Script','res://interaction/lean_in.gd'),interactable='NodePath("../Use")',fov=40.0,hint='"[Mouse]  Point, click and scroll        [Keys]  Type        [Alt] [Left]  Back one page        [Esc]  Step back"')
s.node('Page','Node','Booth',script=PAGE_,for_choosing='true'); s.node('Frame','SubViewport','Booth/Page',**FRAME)
s.node('Desk','SubViewport','Booth',disable_3d='true',size='Vector2i(2480, 1080)',render_target_update_mode=0); s.node('View','Control','Booth/Desk',script=s.res('Script','res://props/club/club_desk.gd'),offset_right=2480.0,offset_bottom=1080.0)
# where to sit
SEAT=s.res('Script','res://interaction/seat.gd'); PS=s.res('Script','res://props/plain_seat.gd')
def seat(i,x,z,yaw,top,lines,prompt):
    n=f'Seat{i}'; s.node(n,'Node3D','.',T(x,0,z,1,0,yaw),script=PS,lines='Array[String]([%s])'%', '.join(f'"{l}"' for l in lines))
    use(s,'Use',f'club_seat_{i}',prompt,T(0,.060,.0),(.120,.125,.110),n)
    s.node('Seat','Node3D',n,None,paths='"eye", "exit", "interactable"',script=SEAT,eye='NodePath("../Eye")',exit='NodePath("../Exit")',interactable='NodePath("../Use")',yaw_limit=2.4,rest_pitch=.03,for_the_tiny='true')
    s.node('Eye','Marker3D',n,T(0,top+PLAIN*S,.012,1,0,180)); s.node('Exit','Marker3D',n,T(0,.004,.105 if i<5 else .115))
SOFA=["A sardine tin, reupholstered. There is still a hint of the sea.","The lid is rolled up behind you like a very small wave.","From here one can see everybody pretend not to look at each other."]
for i,x in enumerate((-.544,-.396,.106,.254)): seat(i+1,x,.962,180,.060,SOFA,'Sit in the sardine tin')
for i,(z,yaw) in enumerate(((.170,78),(.370,104))): seat(i+5,-1.150,z,yaw,.045,["An actual bean. It has been sat in by better mice than you.","The bean takes your shape, and keeps its opinion to itself.","It is very hard to leave a bean."],'Sink into the bean')
# ---- the bar
s.node('Bar','Node3D','.',None,True,script=s.res('Script','res://props/club/club_bar.gd'))
s.node('Keeper','Node3D','Bar'); mouse('Mouse','barkeep','Bar/Keeper',T(1.120,0,.030,.138,0,-90),5,notices=.7); talker(s,'Talker','club_barkeep','Bar/Keeper',T(1.112,.160,.030),.8)
use(s,'Interactable','club_barkeep','Ask for a beer',T(1.112,.150,.030),(.070,.100,.090),'Bar/Keeper')
use(s,'Barrel','club_barrel','Pour yourself a beer',T(1.000,.150,.100),(.130,.095,.075),'Bar'); use(s,'Cap','club_joints','Take a joint',T(.979,.110,-.180),(.070,.034,.070),'Bar')
use(s,'MugSpot','club_mug','Take the mug',T(.960,.112,.010),(.036,.036,.036),'Bar'); use(s,'PipeSpot','club_pipe','Take the pipe',T(.975,.118,.345),(.070,.044,.110),'Bar')
IH=s.res('Script','res://interaction/item_home.gd')
def home(name,at,item,scene_,inter=None,**kw): s.node(name,'Node3D','Bar',at,True,paths='"item"'+(', "interactable"' if inter else ''),script=IH,item=f'NodePath("{item}")',**({'interactable':f'NodePath("../{inter}")'} if inter else {})); inst(s,item,scene_,'Bar/'+name,**kw)
home('MugHome',T(.960,.1008,.010,S,0,-55),'Tankard','res://items/tankard.tscn','MugSpot'); home('JointHome',T(.979,.1055,-.180,S,0,70),'Joint','res://items/joint.tscn'); home('PipeHome',T(.990,.1180,.364,S,8,12),'LongPipe','res://items/long_pipe.tscn','PipeSpot',weed=s.res('Resource','res://pipeweed/widows_plum.tres'))
# Bliss Bombs: a button full of them, and a glass of water (trips/bliss_dose.gd). dev/props36/make_bliss.py
home('BlissHome',T(.960,.1003,.200,.135),'BlissGlass','res://items/bliss_glass.tscn')
s.node('Bliss','Node3D','Bar',T(.966,.1003,.234,.17,0,-90),paths='"glass_home", "interactable", "morsel"',script=s.res('Script','res://trips/bliss_dose.gd'),glass_home='NodePath("../BlissHome")',trip=s.res('Resource','res://trips/data/bliss_bombs.tres'),interactable='NodePath("Use")',morsel='NodePath("Tablet")')
s.mesh('Bowl','bliss_bowl','Bar/Bliss',**QUIET); s.mesh('Pile','bliss_pile','Bar/Bliss',**QUIET); s.mesh('Tablet','bliss_star','Bar/Bliss',T(-.02,.045,.02,1,-80),**QUIET)
use(s,'Use','club_bliss','Drop a Bliss Bomb into the water',T(.10,.05,.02),(.40,.24,.30),'Bar/Bliss')
s.node('Sound','AudioStreamPlayer','Bar/Bliss',stream=s.res('AudioStream',A%'bliss_plop'),volume_db=-9.0,bus='&"Effects"'); s.node('Fizz','AudioStreamPlayer3D','Bar/Bliss',stream=s.res('AudioStream',A%'bliss_fizz'),unit_size=.5,volume_db=-6.0,max_db=-3.0,bus='&"Effects"')
K=.125; s.node('PourSpot','Node3D','Bar',T(.9525,.1008,.075,S,0,-125),True)
s.node('Tap','Node3D','Bar',T(.9675,.1315,.075,K,0,-90),True,script=s.res('Script','res://props/beer_tap.gd')); t='Bar/Tap'
s.mesh('Part','keg_tap',t,**QUIET); s.node('Handle','Node3D',t,T(0,.022,.12),True); s.mesh('Part','keg_handle',t+'/Handle',**QUIET); s.node('Spout','Node3D',t,T(0,-.057,.12),True); s.node('Stream','Node3D',t+'/Spout',None,True)
s.node('Mesh','MeshInstance3D',t+'/Spout/Stream',T(0,-.5,0),cast_shadow=0,material_override=s.subr('ShaderMaterial',shader=s.res('Shader','res://props/beer_stream.gdshader'),**{'shader_parameter/beer':'Color(0.9, 0.56, 0.12, 1)','shader_parameter/glint':'Color(1, 0.86, 0.52, 1)'}),mesh=s.subr('CylinderMesh',top_radius=.0078,bottom_radius=.0052,height=1.0,radial_segments=20,rings=14))
s.node('Drip','Node3D',t+'/Spout',None,True); s.mesh('Part','cargo_marble',t+'/Spout/Drip',None,visible='false'); s.node('Splash','GPUParticles3D',t+'/Spout',T(0,-.1,0),True,emitting='false',amount=1,cast_shadow=0)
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
for n,*q in(('Landing',-2.6,-1.39,0,.607,-6.4,-5.06),('Railing',-1.44,-1.34,0,1.70,-5.10,-4.42),('Store',1.31,2.5,0,2.6,-6.3,-4.98),('Kitchen',1.72,2.5,0,2.55,-4.98,-2.50),('Hearth',1.66,2.5,0,2.62,-2.28,-.62),('Bed',-2.5,-1.36,0,.60,-2.54,-.36),('FenceLeft',.14,.36,0,.10,-5.0,-4.83),('FenceRight',.76,.92,0,.10,-5.0,-4.83)): big(n,*q)
m=lambda x,y,z:(x*.09,.007+y*.09,z*.09)
ramp(s,b,'Steps',[m(x,y,z) for x in(-2.6,-1.39) for y,z in((-.03,-4.22),(.607,-5.06),(-.03,-5.06))]); ramp(s,b,'Stairs',[m(x,y,z) for z in(-6.4,-5.06) for x,y in((-1.50,.607),(1.31,2.833),(1.31,0),(-1.50,0))])
pillar('Armchair',.66,-1.74,.50,1.14); pillar('LanternTable',.52,-2.58,.30,.85); pillar('Table',1.17,.42,.46,.79); pillar('Stool',.70,.02,.20,.42); pillar('Spool',-2.16,-2.86,.26,.60); round_(s,b,'Post1',-.078,.262,-.0430,.007,.07); round_(s,b,'Post2',-.078,.262,-.1540,.007,.07)
s.node('Leaf','StaticBody3D','.',collision_mask=0); solid(s,'Leaf','LeafShape',-.115,.036,0,.23,.118,.140,True)
use(s,'TalkTo','small_neighbor','Talk to the very small wizard',T(0,.85,0),(.75,1.75,.75),'Visual/SmallWizard',True,enabled='false')
s.node('FireLight','OmniLight3D','Visual',T(.143,.040,-.1305),True,light_color='Color(1, 0.6, 0.28, 1)',light_energy=0.0,omni_range=.42)
s.node('LandingLight','OmniLight3D','Visual',T(.100,.405,-.250),True,light_color='Color(1, 0.74, 0.46, 1)',light_energy=.05,omni_range=.42); s.node('Neon','OmniLight3D','Visual',T(-.060,.475,-.100),True,light_color='Color(1, 0.36, 0.62, 1)',light_energy=.05,omni_range=.30)
s.words('Sign','The Squeakeasy','Visual/Upstairs',T(-.1100,.4600,-.095,1,0,90),60,.00020,'Color(1, 0.62, 0.8, 1)'); s.body[-1]=s.body[-1].replace('shaded = true','shaded = false')
s.node('Bouncer','Node3D','.',T(-.082,.262,-.196),True,paths='"house"',script=s.res('Script','res://props/club/bouncer.gd'),house='NodePath("..")',visible='false'); mouse('Mouse','bouncer','Bouncer',T(0,0,0,.172,0,72),8,notices=.45)
talker(s,'Talker','club_bouncer','Bouncer',T(.010,.198,0),.7,'Vector2(50, 120)'); use(s,'Interactable','club_bouncer','Ask to be let in',T(.004,.088,0),(.085,.176,.078),'Bouncer')
s.node('Rope','Node3D','Bouncer',T(.004,0,.046),True); s.mesh('Mesh','club_rope','Bouncer/Rope',**QUIET)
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
