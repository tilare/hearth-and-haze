shader_type spatial;
render_mode ambient_light_disabled;
// A lake nobody has measured, under the floor. Something in it glows a little.
#include "res://trips/reality.gdshaderinc"

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float surface(vec2 at) {
	return trip_noise(vec3(at * 38.0, TIME * 0.35)) * 0.7 + trip_noise(vec3(at * 95.0 + 7.0, TIME * 0.6)) * 0.3;
}

void fragment() {
	float here = surface(place.xz);
	vec2 slope = vec2(surface(place.xz + vec2(0.003, 0.0)), surface(place.xz + vec2(0.0, 0.003))) - here;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(slope.x, 0.0, slope.y, 0.0)).xyz * 1.6);
	float deep = trip_noise(vec3(place.xz * 11.0, TIME * 0.12));
	ALBEDO = vec3(0.010, 0.045, 0.055);
	ROUGHNESS = 0.06;
	SPECULAR = 0.7;
	EMISSION = vec3(0.02, 0.22, 0.24) * smoothstep(0.42, 0.85, deep) * 0.5 + vec3(0.10, 0.55, 0.52) * smoothstep(0.72, 0.80, here) * 0.35;
}
