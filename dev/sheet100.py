# Where the magic lantern, its sheet and the armchair are: change the measures here, then run `bash dev/np.sh sheet100.py`.
# Written as text, which is safe for scenes with a MultiMesh. The same measures stand at the top of dev/props36/make_sheet.py
# (width, height of the beam) and in lantern() of make_instruments.py (yaw and tilt, printed below).
import re,os,math,base64
import numpy as np
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')); V=lambda *a:np.array(a,float)
SHEET=V(3.0,3.20,-1.712)      # middle of the rail, straight under TieBeam; its face looks to +Z
STAND=V(1.95,0,1.70)          # below TieBeam2
CLOTH=(2.34,1.35); PICTURE=(2.25,1.266); TOP=.045
CHAIR=V(1.9,0,1.5); CHAIR_YAW=131.565
LENS=V(0,2.05,.30); WAS=-3.83                   # the tilt Visual/Panes was made with
def Ry(d): c,s=math.cos(math.radians(d)),math.sin(math.radians(d)); return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def Rx(d): c,s=math.cos(math.radians(d)),math.sin(math.radians(d)); return np.array([[1,0,0],[0,c,-s],[0,s,c]])
def T(B,o): return 'Transform3D(%s)'%', '.join('%.7g'%(x+0) for x in [*np.round(np.asarray(B),8).reshape(-1),*np.round(o,6)])
d=SHEET-STAND; yaw=math.degrees(math.atan2(d[0],d[2])); W=Ry(yaw); S=W.T; at=lambda p:S@(SHEET+V(*p)-STAND)        # S: from the sheet's space into the lantern's
half=TOP+PICTURE[1]/2; mid=at((0,-half,0)); aim=(mid-LENS)/np.linalg.norm(mid-LENS); tilt=-math.degrees(math.asin(aim[1])); R=Rx(tilt)
hinge=np.linalg.solve(Rx(WAS),V(0,2.124601,.299015)-LENS); more=Rx(tilt-WAS)
move={'Hanging':(S,at((0,0,0))),'CordUse':(S,at((-1.30,-1.28,.02))),'SheetUse':(S,mid),'LeanIn':(S,at((0,-half,1.32))),'RoomLight':(S@Ry(180),at((0,-half,.12))),
 'SmokeLight':(R@Ry(180),LENS),'DownSound':(np.eye(3),mid),'UpSound':(np.eye(3),mid),'Visual/Cap':(R,LENS+R@hinge),'Visual/Panes':(more,LENS-more@LENS)}
f='props/magic_lantern.tscn'; s=open(f,encoding='utf8').read(); blocks=re.split(r'(?m)^(?=\[)',s)
def path(h): n=re.search(r' name="([^"]*)"',h)[1]; p=re.search(r' parent="([^"]*)"',h); return '' if not p else n if p[1]=='.' else p[1]+'/'+n
def setting(b,key,v):
    h,*rest=b.rstrip('\n').split('\n'); hit=[i for i,l in enumerate(rest) if l.startswith(key+' = ')]
    if hit: rest[hit[0]]='%s = %s'%(key,v)
    else: rest.insert(1 if rest and rest[0].startswith('unique_name') else 0,'%s = %s'%(key,v))
    return '\n'.join([h]+rest)+'\n\n'
# the light between lens and sheet, one wall after the other; UV.x says how far along
c=[at((x*PICTURE[0]/2,-TOP-y*PICTURE[1],0)) for x,y in((-1,0),(1,0),(1,1),(-1,1))]; n=[LENS+S[:,0]*x*.035+V(0,.035-.07*y,0) for x,y in((-1,0),(1,0),(1,1),(-1,1))]; P=[]; U=[]
for i in range(4):
    j=(i+1)%4
    for q,u in((n[i],0),(c[i],1),(c[j],1),(n[i],0),(c[j],1),(n[j],0)): P.append(q); U.append((u,0))
P=np.array(P,'<f4'); lo,hi=P.min(0),P.max(0); b64=lambda a:base64.b64encode(np.array(a,'<f4').tobytes()).decode()
for i,b in enumerate(blocks):
    h=b.split('\n')[0]
    if h.startswith('[node'):
        p=path(h)
        if p.startswith('Hanging/Moth'): blocks[i]=''; continue
        if p in move: b=setting(b,'transform',T(*move[p]))
        if p=='Hanging/Cord': b=setting(b,'transform',T(np.eye(3),V(-1.30,0,.02)))
        if p=='Hanging/Sheet': b=setting(setting(setting(setting(b,'custom_aabb','AABB(-1.25, -%g, -0.3, 2.5, %g, 0.6)'%(CLOTH[1]+.1,CLOTH[1]+.2)),'metadata/length','%g'%CLOTH[1]),'metadata/picture_size','Vector2(%g, %g)'%PICTURE),'metadata/picture_top','%g'%TOP)
        if p=='RoomLight': b=setting(b,'area_size','Vector2(%g, %g)'%PICTURE)
        if p=='SmokeLight': b=setting(b,'spot_angle','19.0')
        if p=='Hanging/Roller' and 'name="Ropes"' not in s: b+='[node name="Ropes" type="MeshInstance3D" parent="Hanging"]\n\n'
        blocks[i]=b
    elif 'id="ArrayMesh_o1g62"' in h:
        b=re.sub(r'"aabb": AABB\([^)]*\)','"aabb": AABB(%s)'%', '.join('%.7g'%x for x in [*lo,*(hi-lo)]),b); b=re.sub(r'"vertex_data": PackedByteArray\("[^"]*"\)','"vertex_data": PackedByteArray("%s")'%b64(P),b); blocks[i]=re.sub(r'"attribute_data": PackedByteArray\("[^"]*"\)','"attribute_data": PackedByteArray("%s")'%b64(U),b)
    elif 'id="ShaderMaterial_5ahip"' in h: blocks[i]=setting(setting(setting(b,'shader_parameter/cloth_size','Vector2(%g, %g)'%CLOTH),'shader_parameter/picture_size','Vector2(%g, %g)'%PICTURE),'shader_parameter/picture_top','%g'%TOP)
    elif 'id="PlaneMesh_dcq2w"' in h: blocks[i]=setting(setting(b,'size','Vector2(%g, %g)'%CLOTH),'center_offset','Vector3(0, %g, 0)'%(-CLOTH[1]/2))
    elif 'id="BoxShape3D_7sag0"' in h: blocks[i]=setting(b,'size','Vector3(0.24, 1, 0.24)')
    elif 'id="BoxShape3D_6y60y"' in h: blocks[i]=setting(b,'size','Vector3(%g, %g, 0.1)'%PICTURE)
s=''.join(blocks); s=re.sub(r'(?m)^\[ext_resource [^\n]*id="made_sheet_moth(_wing)?"\]\n','',s); open(f,'w',encoding='utf8',newline='\n').write(s.rstrip('\n')+'\n')
f='room/tower_room.tscn'; s=open(f,encoding='utf8').read()
for name,B,o in(('MagicLantern',W,STAND),('Armchair',Ry(CHAIR_YAW),CHAIR)):
    s,k=re.subn(r'(?m)(^\[node name="%s" parent="Props"[^\n]*\n)transform = [^\n]*'%name,lambda m:m[1]+'transform = '+T(B,o),s); assert k==1,name
open(f,'w',encoding='utf8',newline='\n').write(s); print('lantern(): yaw %.2f, tilt %.2f; the lens is %.2f m from the picture'%(yaw,tilt,np.linalg.norm(mid-LENS)))
