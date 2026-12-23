# Weather on all sides: the falling things follow the eyes. As text; ran once.
import os,re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
def rd(p): return open(p,encoding='utf8').read()
def wr(p,s): open(p,'w',encoding='utf8',newline='\n').write(s)
wr('climate/around_eyes.gdshaderinc','''// For everything that falls or drifts outside: a box of air that goes along with whoever looks.
// A particle that leaves it on one side is drawn on the other, so there is weather on all sides
// of the tower, however few particles there are. Particles keep their place in the world while the
// eyes move. Nothing is drawn inside the tower or under its roof.

/// Size of the box in meters. 0 along an axis leaves that axis alone.
uniform vec3 around = vec3(0.0);

/// The tower and the cone on it.
const float TOWER_RADIUS = 6.1;
const float ROOF_RADIUS = 6.7;
const float ROOF_FROM = 4.1;
const float ROOF_HEIGHT = 7.2;

mat4 beside_eyes(mat4 model, vec3 eyes, out float edge) {
	vec3 size = max(around, vec3(0.001));
	vec3 off = model[3].xyz - eyes;
	vec3 wrapped = mod(off + size * 0.5, size) - size * 0.5;
	vec3 used = step(vec3(0.001), around);
	model[3].xyz = eyes + mix(off, wrapped, used);
	// Fades out toward the faces of the box, where things change sides.
	vec3 share = abs(wrapped) / size * 2.0 * used;
	edge = 1.0 - smoothstep(0.72, 1.0, max(share.x, max(share.y, share.z)));
	return model;
}

bool in_tower(vec3 place) {
	float out_from_middle = length(place.xz);
	return (place.y < ROOF_FROM + 0.1 && out_from_middle < TOWER_RADIUS)
			|| (place.y >= ROOF_FROM && out_from_middle < ROOF_RADIUS * (1.0 - (place.y - ROOF_FROM) / ROOF_HEIGHT));
}
''')
s=rd('climate/precipitation.gdshader')
def sub(a,b):
    global s
    assert s.count(a)==1,a; s=s.replace(a,b)
sub('// checks for itself, so no wind and no low frame rate can carry a drop through.\n','// checks for itself, so no wind and no low frame rate can carry a drop through.\n#include "res://climate/around_eyes.gdshaderinc"\n')
sub('const float TOWER_RADIUS = 6.1;\nconst float TOWER_HEIGHT = 4.2;\n','')
sub('varying vec3 place;\n','varying vec3 place;\nvarying float edge;\n')
sub('	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;\n','	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, edge);\n	MODELVIEW_MATRIX = VIEW_MATRIX * model;\n	place = (model * vec4(VERTEX, 1.0)).xyz;\n')
sub('	bool in_tower = length(place.xz) < TOWER_RADIUS && place.y < TOWER_HEIGHT;\n	if (under_roof || in_tower) {','	if (under_roof || in_tower(place)) {')
sub('tint.a * COLOR.a *','tint.a * COLOR.a * edge *')
wr('climate/precipitation.gdshader',s)
wr('climate/drifting.gdshader','''shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
// Leaves on the wind and fireflies: as far as one can see, on every side of the tower.
#include "res://climate/around_eyes.gdshaderinc"

uniform vec3 tint = vec3(1.0);
/// 1 shines by itself.
uniform float shine : hint_range(0.0, 1.0) = 0.0;

varying vec3 place;

void vertex() {
	float edge;
	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, edge);
	// They are solid, so at the edge they get smaller instead of fainter.
	VERTEX *= smoothstep(0.0, 0.5, edge);
	MODELVIEW_MATRIX = VIEW_MATRIX * model;
	place = (model * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (in_tower(place)) {
		discard;
	}
	ALBEDO = tint * COLOR.rgb * (1.0 - shine);
	EMISSION = tint * COLOR.rgb * shine;
	ROUGHNESS = 1.0;
}
''')
p='climate/weather_effects.tscn'; s=rd(p)
s=s.replace('[ext_resource type="Script" path="res://climate/weather_effects.gd"','[ext_resource type="Shader" path="res://climate/drifting.gdshader" id="91_drift"]\n[ext_resource type="Script" path="res://climate/weather_effects.gd"',1)
BOX={'Rain':((34,18,34),9000,'BoxMesh_5uh1v','ynem4'),'Snow':((14,9,14),4200,'SphereMesh_7ecwh','g2xyr'),'SnowFar':((44,24,44),9300,'SphereMesh_wv4vi','n12qo'),'Leaves':((28,12,28),500,None,None),'Fireflies':((24,0,24),170,None,None)}
for n,(b,k,m,mat) in BOX.items():
    i=s.index('[node name="%s" type="GPU'%n); j=s.index('\n\n',i); q=s[i:j]
    q=re.sub(r'\namount = \d+','\namount = %d'%k,q); q=re.sub(r'visibility_aabb = AABB\([^)]*\)','visibility_aabb = AABB(-80, -60, -80, 160, 120, 160)',q); q=re.sub(r'transform = Transform3D\([^)]*\)','transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, %g, 0)'%(.6 if n=='Fireflies' else 1.5),q)
    if n=='Leaves': q=q.replace('QuadMesh_ijl11','QuadMesh_drift')
    s=s[:i]+q+s[j:]
    # spread evenly over the whole box to begin with
    pid=re.search(r'process_material = SubResource\("([^"]+)"\)',q)[1]; i=s.index('id="%s"'%pid); j=s.index('emission_box_extents',i); e=s.index('\n',j); s=s[:j]+'emission_box_extents = Vector3(%g, %g, %g)'%(b[0]/2,(b[1] or 4.4)/2,b[2]/2)+s[e:]
    if mat: a='id="StandardMaterial3D_%s"]\nshader = ExtResource("90_fall")\n'%mat; assert a in s; s=s.replace(a,a+'shader_parameter/around = Vector3(%g, %g, %g)\n'%b)
a='[sub_resource type="Gradient" id="Gradient_fop75"]'; assert a in s
s=s.replace(a,'[sub_resource type="ShaderMaterial" id="Drift_leaf"]\nshader = ExtResource("91_drift")\nshader_parameter/around = Vector3(28, 12, 28)\n\n[sub_resource type="QuadMesh" id="QuadMesh_drift"]\nmaterial = SubResource("Drift_leaf")\nsize = Vector2(0.1, 0.065)\n\n'+a)
i=s.index('[sub_resource type="StandardMaterial3D" id="StandardMaterial3D_6wpah"]'); j=s.index('\n\n',i)
s=s[:i]+'[sub_resource type="ShaderMaterial" id="StandardMaterial3D_6wpah"]\nshader = ExtResource("91_drift")\nshader_parameter/around = Vector3(24, 0, 24)\nshader_parameter/tint = Vector3(2.6, 2.9, 0.7)\nshader_parameter/shine = 1.0'+s[j:]
# a few leaves for the terrace too, between the others in the order they appear
import math,random; random.seed(40); blocks=re.findall(r'\[node name="Leaf\d*" type="MeshInstance3D" parent="Litter"[^\[]*',s)
for k,(x,z) in enumerate([(-3.35,-7.0),(-3.6,-8.3),(-3.15,-6.2),(-4.35,-8.85),(-3.9,-5.5),(-3.0,-7.6),(-4.6,-5.25),(-3.75,-7.75)]):
    b=blocks[k*3+1]; new=re.sub(r'name="Leaf\d*"','name="TerraceLeaf%d"'%(k+1),b); new=re.sub(r' unique_id=\d+','',new); m=re.search(r'Transform3D\(([^)]*)\)',new); v=m[1].split(', '); v[9:]=['%g'%x,'0.016','%g'%z]; new=new.replace(m[0],'Transform3D(%s)'%', '.join(v)); s=s.replace(b,b.rstrip('\n')+'\n\n'+new.rstrip('\n')+'\n\n')
wr(p,re.sub(r'\n{3,}','\n\n',s)); print('weather')
