shader_type spatial;
render_mode specular_schlick_ggx;
// Glass with a night sky in it. Each pixel looks into the bottle through several layers,
// so the stars inside shift against each other as you walk past.

uniform vec3 deep : source_color = vec3(0.03, 0.02, 0.14);
uniform vec3 haze : source_color = vec3(0.36, 0.16, 0.75);
uniform vec3 mist : source_color = vec3(0.10, 0.45, 0.85);
uniform vec3 rim : source_color = vec3(0.55, 0.70, 1.0);
/// Height of the liquid, in meters. Above it the glass is empty.
uniform float level = 0.125;
uniform float glow = 1.6;
uniform float stars_per_meter = 85.0;
#include "res://trips/reality.gdshaderinc"

varying vec3 local;
varying vec3 local_eye;

void vertex() {
	local = VERTEX;
	local_eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	if (trip_breathing > 0.0) {
		vec3 shift = trip_breath((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, TIME);
		VERTEX += (inverse(MODEL_MATRIX) * vec4(shift, 0.0)).xyz;
	}
}

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

vec3 turned(vec3 p, float angle) {
	float c = cos(angle);
	float s = sin(angle);
	return vec3(c * p.x + s * p.z, p.y, c * p.z - s * p.x);
}

void fragment() {
	vec3 into = normalize(local - local_eye);
	// Glass bends the view toward the middle.
	into = normalize(mix(into, -normalize(vec3(local.x, 0.0, local.z) + 0.0001), 0.25));
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 6; i++) {
		float depth = 0.006 + 0.016 * float(i);
		vec3 p = local + into * depth;
		// It turns like something stirred long ago, quicker in the middle.
		p = turned(p, TIME * (0.10 + 0.35 * exp(-length(p.xz) * 30.0)) + float(i) * 0.7);
		vec3 q = p * 46.0;
		float cloud = 0.5 + 0.5 * sin(q.x + 1.7 * sin(q.y * 0.9 + TIME * 0.21) + 1.3 * sin(q.z * 1.3));
		cloud *= 0.5 + 0.5 * sin(q.z * 1.1 - q.y * 0.7 + 2.0 * sin(q.x * 0.6 - TIME * 0.13));
		sum += mix(haze, mist, 0.5 + 0.5 * sin(q.y * 0.6 + float(i))) * cloud * cloud * 0.30;
		vec3 cell = floor(p * stars_per_meter);
		float seed = hash(cell + float(i) * 17.0);
		if (seed > 0.86) {
			vec3 middle = cell + 0.3 + 0.4 * vec3(hash(cell + 7.0), hash(cell + 13.0), hash(cell + 29.0));
			float size = mix(0.13, 0.34, fract(seed * 917.0));
			float twinkle = 0.55 + 0.45 * sin(TIME * (1.0 + 3.0 * fract(seed * 331.0)) + seed * 900.0);
			vec3 tint = mix(vec3(0.75, 0.88, 1.0), vec3(1.0, 0.85, 0.6), step(0.75, fract(seed * 77.0)));
			sum += tint * smoothstep(size, 0.0, distance(p * stars_per_meter, middle)) * twinkle * 3.0;
		}
	}
	float full = smoothstep(level + 0.002, level - 0.002, local.y);
	float surface = smoothstep(0.004, 0.0, abs(local.y - level));
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.5);
	ALBEDO = mix(vec3(0.10, 0.12, 0.20), deep, full);
	ROUGHNESS = 0.08;
	SPECULAR = 0.6;
	EMISSION = (deep + sum) * full * glow + rim * (edge * 0.45 + surface * 0.8);
}
