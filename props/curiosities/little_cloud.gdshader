shader_type spatial;
render_mode shadows_disabled;
// A cloud for the little land, soft at the edge. `there` lets it gather and dissolve.
#include "res://props/curiosities/little_light.gdshaderinc"
#include "res://trips/reality.gdshaderinc"

instance uniform float there = 1.0;

varying vec3 local;
varying vec3 facing;

void vertex() {
	VERTEX += NORMAL * (trip_noise(VERTEX * 130.0 + TIME * 0.15) - 0.6) * 0.006;
	local = VERTEX;
	facing = NORMAL;
}

void fragment() {
	float side = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 paint = mix(vec3(0.95), vec3(0.42, 0.45, 0.52), gray * (0.55 - 0.35 * facing.y));
	ALBEDO = paint * 0.10;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	EMISSION = little_light(paint, normalize(facing)) * 1.1;
	ALPHA = there * smoothstep(0.0, 0.62, side + 0.25 * (trip_noise(local * 190.0 + TIME * 0.2) - 0.5)) * 0.94;
}
