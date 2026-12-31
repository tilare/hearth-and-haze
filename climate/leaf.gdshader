shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
// Leaves in the air: they glide on their side, tip over and spin, each in its own time. The models are
// lighter copies of those that lie on the floor (dev/tops.sh).
#include "res://climate/around_eyes.gdshaderinc"

/// How large beside those on the floor.
uniform float size = 1.5;
/// 1 for those that came through the arch.
uniform float indoors = 0.0;

const vec3 COLORS[4] = { vec3(0.694, 0.185, 0.024), vec3(0.434, 0.056, 0.027), vec3(0.745, 0.392, 0.042), vec3(0.342, 0.107, 0.022) };

varying vec3 place;
varying flat vec3 tint;

vec3 lots(float id) {
	return fract(sin(vec3(id * 12.9898, id * 78.233, id * 37.719) + 0.7) * 43758.5453);
}

mat3 turned(vec3 axis, float angle) {
	float s = sin(angle);
	float c = cos(angle);
	float o = 1.0 - c;
	return mat3(
			vec3(o * axis.x * axis.x + c, o * axis.x * axis.y + axis.z * s, o * axis.z * axis.x - axis.y * s),
			vec3(o * axis.x * axis.y - axis.z * s, o * axis.y * axis.y + c, o * axis.y * axis.z + axis.x * s),
			vec3(o * axis.z * axis.x + axis.y * s, o * axis.y * axis.z - axis.x * s, o * axis.z * axis.z + c));
}

void vertex() {
	float edge;
	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, edge);
	vec3 lot = lots(float(INSTANCE_ID) + 1.0);
	float time = TIME * (0.8 + 0.6 * lot.x) + lot.y * 50.0;
	// A long glide, rocking, and now and then a quick tumble.
	float tumble = smoothstep(0.55, 1.0, sin(time * 0.7)) * 5.0 * sin(time * 2.1);
	mat3 lay = turned(vec3(0.0, 1.0, 0.0), time * (lot.z - 0.5) * 5.0 + lot.x * TAU)
			* turned(vec3(1.0, 0.0, 0.0), 0.75 * sin(time * 1.9) + tumble)
			* turned(vec3(0.0, 0.0, 1.0), 0.65 * sin(time * 2.6 + 1.3));
	tint = COLORS[int(lot.y * 37.0) % 4] * mix(0.8, 1.2, lot.z);
	// None grows huge right before the eyes.
	float close = mix(smoothstep(0.5, 1.5, distance(model[3].xyz, CAMERA_POSITION_WORLD)), 1.0, indoors);
	float large = close * size * length(model[1].xyz) * smoothstep(0.0, 0.5, max(edge, indoors));
	vec3 off = vec3(sin(time * 1.9), 0.35 * cos(time * 3.8), cos(time * 1.7)) * 0.16;
	place = model[3].xyz + off + lay * VERTEX * large;
	VERTEX = place;
	NORMAL = lay * NORMAL;
	MODELVIEW_MATRIX = VIEW_MATRIX;
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
}

void fragment() {
	if (indoors < 0.5 && in_tower(place)) {
		discard;
	}
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	// Paint of the mesh is gray around .5, see materials/tinted.gdshader.
	ALBEDO = tint * COLOR.rgb * 2.0;
	BACKLIGHT = ALBEDO * 0.45;
	ROUGHNESS = 1.0;
}
