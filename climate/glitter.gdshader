shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;
// Diamond dust: ice too fine to be seen, except for the moment in which it turns to the light.
#include "res://climate/around_eyes.gdshaderinc"
#include "res://climate/shelter.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0);

varying vec3 place;
varying float spark;
varying flat float hue;

void vertex() {
	float faint;
	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, faint);
	float id = float(INSTANCE_ID) + 1.0;
	float lot = fract(sin(id * 78.233) * 43758.5453);
	hue = fract(sin(id * 12.9898) * 43758.5453);
	vec3 middle = model[3].xyz;
	vec3 toward = normalize(CAMERA_POSITION_WORLD - middle);
	spark = pow(max(sin(TIME * (0.9 + 1.6 * lot) + lot * 60.0), 0.0), 14.0) * faint * smoothstep(0.6, 1.6, distance(CAMERA_POSITION_WORLD, middle));
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), toward));
	float wide = 0.045 + 0.006 * distance(CAMERA_POSITION_WORLD, middle);
	place = middle + (right * VERTEX.x + cross(toward, right) * VERTEX.y) * wide * (0.6 + 0.8 * lot);
	VERTEX = place;
	MODELVIEW_MATRIX = VIEW_MATRIX;
}

void fragment() {
	if (in_tower(place)) {
		discard;
	}
	vec2 p = abs(UV * 2.0 - 1.0);
	float star = max(0.0, 1.0 - length(p)) * (0.035 / (p.x * p.y * 6.0 + 0.035)) + smoothstep(0.22, 0.0, length(p));
	vec3 color = mix(vec3(1.0), 0.5 + 0.5 * cos(TAU * (hue + vec3(0.0, 0.33, 0.67))), 0.30);
	ALBEDO = color * tint * star * spark * 5.0;
}
