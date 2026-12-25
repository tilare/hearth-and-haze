# Writes props/railway.tscn, the train of the high shelf, as text. Run from dev/: bash np.sh train52.py
# May run again; hand edits in that scene are lost then. The way is in props36/rail.py, the models in props36/make_train.py.
# "place" as argument also puts it into the room.
import os,re,sys,math
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'props36'))
import rail
exec(open(os.path.join(HERE,'shelves50.py'),encoding='utf8').read().split('# ---- crystals')[0].replace('os.path.abspath(__file__)','os.path.join(HERE,"x")'))
R='res://props/railway/%s.tres'; W=rail.WAY; MO=rail.mouths()
STATION=277.5; BOOK=244.5
s=Scene('railway','Railway','res://props/railway.gd'); s.body.clear()       # no Visual: a trip would make the rails breathe
CAR=s.res('Script','res://props/railway/rail_car.gd'); SEAT=s.res('Script','res://interaction/seat.gd'); USE=s.res('Script','res://interaction/interactable.gd')
yaw=lambda a:-a                                                             # a thing before the side a, looking into the room
def at(a,x,d,y,ry=0): p=rail.side(a,x,d); return T(p[0],y,p[1],1,0,yaw(a)+ry)
def polar(a,r,y,ry=0): p=rail.polar(a,r); return T(p[0],y,p[1],1,0,yaw(a)+ry)
# ---- what lies still
s.node('Way')
for n in('rail_station','rail_shelf','rail_mantel','rail_ledge_shelf','rail_ledge_mantel'): s.mesh(n.replace('_',' ').title().replace(' ',''),n,'Way')
b=rail.polar(BOOK,rail.SHELF_R); s.node('Book','Node3D','Way',T(b[0],rail.SHELF_Y+rail.BED,b[1],1,0,90-BOOK)); s.mesh('Boring','rail_book','Way/Book')
s.words('Title','On Boring','Way/Book',T(-.1570,.205,0,1,0,-90),64,.00072,'Color(0.95, 0.78, 0.42, 1)'); s.words('Volume','volume the second, with a hole','Way/Book',T(-.1570,.160,0,1,0,-90),40,.00040,'Color(0.95, 0.78, 0.42, 1)')
s.node('Station','Node3D','Way',at(STATION,0,0,0)); K='Way/Station'; s.mesh('Platform','rail_platform',K); s.mesh('LampGlass','rail_lamp',K,cast_shadow=0,**NO)
s.words('Name','Skirting Halt',K,T(-.120,.112,.2898),48,.00033,'Color(0.16, 0.1, 0.16, 1)')
s.light('StationLight',K,T(.150,.213,.310),'1, 0.72, 0.4',.06,.55)
s.node('Buttons','Node3D',K,None,True); PILE=[(-.205,.330,5),(-.246,.312,4),(-.214,.290,5)]; HUE=['0.72, 0.46, 0.23','0.48, 0.25, 0.42','0.81, 0.76, 0.64','0.3, 0.5, 0.54','0.56, 0.24, 0.2','0.37, 0.48, 0.29']; k=0
for lay in range(5):
    for x,z,h in PILE:
        if lay<h: k+=1; s.mesh(f'Button{k}','rail_button',K+'/Buttons',T(x+.003*math.sin(k*2.4),lay*.0054,z+.003*math.cos(k*1.7),1,0,k*47),gi_mode=0)
s.node('SignalPost','Node3D',K,T(.50,0,.42,1,0,-12)); s.mesh('Post','rail_signal',K+'/SignalPost'); s.mesh('SignalArm','rail_signal_arm',K+'/SignalPost',T(0,.302,0),True)
s.node('Signal','Area3D',K+'/SignalPost',None,True,collision_layer=2,collision_mask=0,monitoring='false',script=USE,id='&"train"',prompt='"Give the signal"'); s.node('Shape','CollisionShape3D',K+'/SignalPost/Signal',T(.02,.17,0),shape=s.subr('BoxShape3D',size='Vector3(0.15, 0.36, 0.1)'))
for n,t,w,f in(('UpperShelf','Upper Shelf',(polar(223.5,5.165,rail.SHELF_Y)),0),('HearthEnd','Hearth End',T(4.530,rail.MANTEL_Y,.50,1,0,-90),0)):
    s.node(n,'Node3D','Way',w); s.mesh('Board','rail_halt','Way/'+n); s.words('Name',t,'Way/'+n,T(0,.105,.0052),48,.00036,'Color(0.16, 0.1, 0.16, 1)')
s.mesh('Stubs','rail_stubs','Way',cast_shadow=0,gi_mode=0); s.node('Mouths')
for i,(k,_,p,a) in enumerate(MO):
    x=math.cos(math.radians(a))*p[0]+math.sin(math.radians(a))*p[2]; s.mesh(f'Mouth{i+1}',f'rail_portal_{i%3}','Mouths',at(a,x,0,p[1]))
# ---- where small feet can stand
s.node('Body','StaticBody3D')
for i in range(8):
    a=202.5+15*i; half=.70; x0,x1=-half,half
    if i==0: x0=.33
    if i==7: x1=-.34
    s.node(f'Ledge{i+1}','CollisionShape3D','Body',at(a,(x0+x1)/2,.262,rail.SHELF_Y-.02),shape=s.subr('BoxShape3D',size='Vector3(%s)'%g(x1-x0,.04,.525)))
    s.node(f'Things{i+1}','CollisionShape3D','Body',at(a,(x0+x1)/2,.10,rail.SHELF_Y+.15),shape=s.subr('BoxShape3D',size='Vector3(%s)'%g(x1-x0,.30,.20)))
s.node('Mantel','CollisionShape3D','Body',T((rail.MANTEL_X-.078+4.545)/2,rail.MANTEL_Y-.02,0),shape=s.subr('BoxShape3D',size='Vector3(%s)'%g(4.545-rail.MANTEL_X+.078,.04,2.70)))
B=lambda x,y,sx,sy,n:s.node(n,'CollisionShape3D','Body',None,transform=place_in_book(x,y),shape=s.subr('BoxShape3D',size='Vector3(%s)'%g(sx,sy,.40)))
def place_in_book(x,y): r=math.radians(90-BOOK); return T(b[0]+math.cos(r)*x,rail.SHELF_Y+rail.BED+y,b[1]-math.sin(r)*x,1,0,90-BOOK)
B(-.120,.17,.068,.375,'BookLeft'); B(.105,.17,.038,.375,'BookRight'); B(0,.310,.24,.13,'BookTop')
# nobody walks into the holes
for i,(k,_,p,a) in enumerate(MO): x=math.cos(math.radians(a))*p[0]+math.sin(math.radians(a))*p[2]; s.node(f'Hole{i+1}','CollisionShape3D','Body',at(a,x,-.10,p[1]+.13),shape=s.subr('BoxShape3D',size='Vector3(0.24, 0.32, 0.16)'))
# ---- below the floor
s.node('Below','Node3D','.',None,True,visible='false'); s.node('Halls','Node3D','Below',None,True)
# the dark goes on where a tunnel ends
DARK=s.subr('StandardMaterial3D',cull_mode=2,shading_mode=0,albedo_color='Color(0.004, 0.003, 0.004, 1)'); ends=[]
for i,(k,j,p,a) in enumerate(MO): j=max(j-126,1) if i%2==0 else min(j+126,len(W[k])-2); ends.append((k,j))
for k in(1,3,5): ends+=[(k,1),(k,len(W[k])-2)]
s.node('Ends','Node3D','Way'); s.node('Ends','Node3D','Below')
for i,(k,j) in enumerate(ends): d=W[k][j+1]-W[k][j-1]; p=W[k][j]; s.node(f'End{i+1}','MeshInstance3D','Way/Ends' if i<6 else 'Below/Ends',T(p[0],p[1]+.12,p[2],1,0,math.degrees(math.atan2(d[0],d[2]))),cast_shadow=0,gi_mode=0,mesh=s.subr('QuadMesh',material=DARK,size='Vector2(0.26, 0.34)'))
L=[('1, 0.72, 0.42',[(-.21,.27,.02),(.22,.28,-.24),(.20,.28,.32)],.065,.8),('0.35, 0.9, 0.85',[(-.22,.30,-.30),(.24,.32,.10),(-.20,.34,.36)],.065,.9),('1, 0.76, 0.5',[(-.22,.30,.19),(.20,.32,-.15),(.18,.30,.35)],.065,.9)]
def spot(k,z,x,y): P=W[k]; i=int(round((len(P)-1)/2+z*100)); d=P[i+1]-P[i-1]; d=d/math.hypot(d[0],d[2]); return P[i][0]+d[2]*x,P[i][1]-rail.BED+y,P[i][2]-d[0]*x
for i,(n,x) in enumerate((('cellar',()),('grotto',('water',)),('lost',()))):
    H=f'Below/Halls/{n.title()}'; s.node(n.title(),'Node3D','Below/Halls',None)
    for m in(f'rail_under_{i}',f'rail_hall_{i}',f'rail_{n}',f'rail_{n}_glow',*[f'rail_{n}_{q}' for q in x]): s.mesh(m.replace('rail_','').title().replace('_',''),m,H,cast_shadow=0,gi_mode=0)
    c,P,e,r=L[i]
    for j,q in enumerate(P): s.node(f'Light{j+1}','OmniLight3D',H,T(*spot(2*i+1,q[2],q[0],q[1])),light_color=f'Color({c}, 1)',light_energy=e,light_specular=0.2,omni_range=r,omni_attenuation=1.2)
# ---- the train
s.node('Train'); FREIGHT=('button','crumb','marble','letter','thimble','snail'); seats=[]; cars=[]
BEHIND={'Engine':0,'CoachRed':.173,'CoachBlue':.328,'Wagon':.4735}
for n,m,ax in(('Engine','train_engine',.052),('CoachRed','train_coach_red',.042),('CoachBlue','train_coach_blue',.042),('Wagon','train_wagon',.036)):
    C=f'Train/{n}'; wh=[f'Wheel{j+1}' for j in range(4)]; cars.append(C)
    s.node(n,'Node3D','Train',None,paths='"wheels"',script=CAR,behind=BEHIND[n],axle=ax,wheels='[%s]'%', '.join(f'NodePath("{w}")' for w in wh)); s.mesh('Model',m,C,gi_mode=0)
    for j,w in enumerate(wh): s.mesh(w,'train_wheel',C,T((-.034,.034)[j%2],.018,(-ax,ax)[j//2]),gi_mode=0)
    if m.startswith('train_coach'):
        for j,z in enumerate((.020,-.040)):
            q=f'Row{j+1}'; i=len(seats)+1; seats.append(f'{C}/{q}')
            s.node(q,'Node3D',C,None,paths='"eye", "exit", "interactable"',script=SEAT,eye=f'NodePath("../Eye{j+1}")',exit=f'NodePath("../../../Exits/Exit{i}")',interactable=f'NodePath("../Use{j+1}")',yaw_limit=2.7,rest_pitch=-0.09,turns_along='true',for_the_tiny='true')
            s.node(f'Eye{j+1}','Node3D',C,T(0,.130,z)); s.node(f'Use{j+1}','Area3D',C,collision_layer=2,collision_mask=0,monitoring='false',script=USE,id=f'&"train_seat_{i}"',prompt='"Take a seat"',enabled='false')
            s.node('Shape','CollisionShape3D',f'{C}/Use{j+1}',T(0,.062,z+.004),shape=s.subr('BoxShape3D',size='Vector3(0.106, 0.085, 0.056)'))
s.mesh('Lantern','train_lamp','Train/Engine',cast_shadow=0,gi_mode=0); s.mesh('Driver','train_driver','Train/Engine',T(0,.050,-.068),gi_mode=0); s.light('Lamp','Train/Engine',T(0,.115,.16),'1, 0.78, 0.5',.16,.9)
s.node('Freight','Node3D','Train/Wagon')
for f in FREIGHT: s.mesh(f.title(),'cargo_'+f,'Train/Wagon/Freight',gi_mode=0)
s.node('Exits')
for i in range(4): s.node(f'Exit{i+1}','Node3D','Exits')
gr=s.subr('Gradient',offsets='PackedFloat32Array(0, 0.12, 1)',colors='PackedColorArray(0.86, 0.84, 0.9, 0, 0.86, 0.84, 0.9, 0.34, 0.8, 0.78, 0.86, 0)'); gt=s.subr('GradientTexture1D',gradient=gr,use_hdr='true')
cu=s.subr('Curve',_data='[Vector2(0, 0.3), 0.0, 1.6, 0, 0, Vector2(1, 1), 0.3, 0.0, 0, 0]',point_count=2); ct=s.subr('CurveTexture',curve=cu)
pm=s.subr('ParticleProcessMaterial',emission_shape=1,emission_sphere_radius=.004,angle_max=360.0,direction='Vector3(0, 1, 0)',spread=9.0,initial_velocity_min=.09,initial_velocity_max=.14,gravity='Vector3(0, 0.02, 0)',damping_min=.05,damping_max=.08,scale_min=.6,scale_max=1.3,scale_curve=ct,color_ramp=gt,turbulence_enabled='true',turbulence_noise_strength=.12,turbulence_noise_scale=5.0)
sp=s.subr('QuadMesh',material=s.res('Material',R%'puff'),size='Vector2(0.075, 0.075)')
s.node('Smoke','GPUParticles3D','Train/Engine',T(0,.144,.056),True,cast_shadow=0,emitting='false',amount=36,lifetime=1.8,visibility_aabb='AABB(-1.5, -0.5, -1.5, 3, 2, 3)',process_material=pm,draw_pass_1=sp)
def snd(n,w,db,parent,u=1.0,far=0): s.node(n,'AudioStreamPlayer3D',parent,T(0,.06,0),True,stream=s.res('AudioStream',A%w),volume_db=db,unit_size=u,max_db=0.0,bus='&"Effects"',**({'max_distance':far} if far else {}))
snd('RunSound','train_run',-17.0,'Train/CoachRed',1.6,8.0); snd('Whistle','train_whistle',-12.0,'Train/Engine',1.6); snd('SteamSound','train_steam',-12.0,'Train/Engine',1.8); snd('LeverSound','train_lever',-12.0,K+'/SignalPost',1.0)
# ---- the root, which knows them all
pts=lambda P:'PackedVector3Array(%s)'%', '.join('%.4f'%c for p in P for c in p)
arr=lambda L:'['+', '.join(f'NodePath("{x}")' for x in L)+']'
holes=[c for j in range(0,6,2) for c in(MO[j][1]*.01,MO[j+1][1]*.01)]
s.body.insert(0,'[node name="Railway" type="Node3D" node_paths=PackedStringArray("cars", "seats", "freight")]\n'+f'script = {s.res("Script","res://props/railway.gd")}\nstretches = Array[PackedVector3Array]([{", ".join(pts(P) for P in W)}])\nholes = PackedVector2Array({", ".join("%.2f"%h for h in holes)})\ncars = {arr(cars)}\nseats = {arr(seats)}\nfreight = {arr("Train/Wagon/Freight/"+f.title() for f in FREIGHT)}\n')
s.write(); print('WRITTEN',len(s.body),'nodes')
if 'place' in sys.argv:
    f='room/tower_room.tscn'; t=open(f,encoding='utf8').read()
    # holes in the wall itself. What is left of their sides is not drawn, since the tunnels lie there
    t=re.sub(r'(?m)^\[node name="TrainCut\d"[^\[]*','',t); t=re.sub(r'(?m)^\[ext_resource [^\n]*id="unseen_52"\]\n','',t); i=t.rindex('[ext_resource'); i=t.index('\n',i)+1; t=t[:i]+'[ext_resource type="Material" path="res://props/railway/unseen.tres" id="unseen_52"]\n'+t[i:]
    w,h=.0955,.2615; arch=[(w,-.0225),(w,h-w)]+[(w*math.cos(q*math.pi/14),h-w+w*math.sin(q*math.pi/14)) for q in range(1,14)]+[(-w,h-w),(-w,-.0225)]; new=''
    for i,(k,_,p,a) in enumerate(MO): x=math.cos(math.radians(a))*p[0]+math.sin(math.radians(a))*p[2]; new+=f'[node name="TrainCut{i+1}" type="CSGPolygon3D" parent="Shell"]\ntransform = {at(a,x,.06,p[1])}\noperation = 2\npolygon = PackedVector2Array({", ".join("%.4f, %.4f"%q for q in arch)})\ndepth = 0.36\nmaterial = ExtResource("unseen_52")\n\n'
    i=t.index('[node name="WindowCut"'); t=t[:i]+new+t[i:]; open(f,'w',encoding='utf8',newline='\n').write(t); print('CUT')
    if 'railway.tscn' not in t: i=t.rindex('[ext_resource'); i=t.index('\n',i)+1; t=t[:i]+'[ext_resource type="PackedScene" path="res://props/railway.tscn" id="railway_52"]\n'+t[i:]; t=t.rstrip('\n')+'\n\n[node name="Railway" parent="Props" instance=ExtResource("railway_52")]\n'; open(f,'w',encoding='utf8',newline='\n').write(t); print('PLACED')
