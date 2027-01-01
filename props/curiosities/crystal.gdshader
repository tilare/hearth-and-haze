shader_type spatial;
// A crystal one can almost look into: cloudy at the foot, clear at the tip, with a light of its
// own that swells when it rings. Each has its color per instance.

instance uniform vec3 hue : source_color = vec3(0.6, 0.4, 0.9);
/// How strongly it rings, from 0 to 1, and whether it is the one that was chosen.
instance uniform float ringing = 0.0;
instance uniform float chosen = 0.0;
#include "res://trips/reality.gdshaderinc"
#include "res://climate/evening.gdshaderinc"

varying vec3 local;

void vertex() {
	local = VERTEX;
}

/// Veils inside, long and leaning.
float veils(vec3 p) {
	p += (trip_noise(p * 36.0) - 0.5) * 0.030;
	float veil = trip_noise(p * vec3(62.0, 17.0, 62.0));
	float fine = trip_noise(p * vec3(170.0, 48.0, 170.0) + 11.0);
	return veil * 0.72 + fine * 0.28;
}

void fragment() {
	float side = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	// What seems to lie behind the face: looked up deeper along the bent line of sight, at two depths.
	vec3 into = normalize((inverse(VIEW_MATRIX * MODEL_MATRIX) * vec4(refract(-VIEW, NORMAL, 0.62), 0.0)).xyz);
	float near = veils(local + into * 0.007);
	float far = veils(local + into * 0.022 + 0.3);
	float tip = smoothstep(0.03, 0.19, local.y);
	vec3 deep = hue * hue * 0.55;
	vec3 inner = mix(deep, hue * 1.15, smoothstep(0.15, 0.75, far));
	inner = mix(inner, mix(hue, vec3(1.0), 0.55), smoothstep(0.35, 0.95, near) * 0.45 + tip * 0.22);
	float worn = COLOR.a < 0.9 ? clamp(COLOR.r * 2.0, 0.6, 1.3) : 1.0;
	// Worn edges are milky and catch the light.
	ALBEDO = mix(inner, mix(hue, vec3(1.0), 0.7), smoothstep(1.02, 1.25, worn) * 0.6);
	ROUGHNESS = 0.10;
	SPECULAR = 0.8;
	float wave = 0.75 + 0.25 * sin(local.y * 130.0 - TIME * 26.0);
	EMISSION = inner * (0.10 + 0.22 * side * side) + hue * (0.40 * chosen + ringing * wave * (0.45 + 0.9 * smoothstep(0.3, 0.9, far)));
	if (evening_light.r > 0.001) {
		vec3 spot = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		EMISSION += evening_gleam(spot, (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz) * mix(hue, vec3(1.0), 0.6) * (0.25 + 0.75 * side) * 2.2;
	}
	// The chosen one also has a bright outline, which shows on the pale ones too.
	EMISSION += mix(hue, vec3(1.0, 0.93, 0.8), 0.5) * chosen * 0.80 * side * side;
}
