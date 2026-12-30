shader_type spatial;
render_mode unshaded, blend_mix, depth_prepass_alpha, shadows_disabled, fog_disabled, cull_back;
// A whale made of stars and the dark between them. It swims without bones: the back half swings up
// and down, the long fins row slowly. The paint of the mesh says where light runs along it.
#include "res://trips/reality.gdshaderinc"

/// Where it is in the stroke of its tail.
uniform float beat = 0.0;
/// 0 loose stars, 1 all of it.
uniform float gathered : hint_range(0.0, 1.0) = 1.0;

varying vec3 own;

void vertex() {
	own = VERTEX;
	float back = smoothstep(-6.0, 14.0, VERTEX.z);
	VERTEX.y += 1.7 * back * back * sin(beat - back * 2.2) - 0.22 * sin(beat) * (1.0 - back);
	float out_there = max(abs(VERTEX.x) - 1.9, 0.0) * step(VERTEX.z, 6.0);
	VERTEX.y += out_there * 0.26 * sin(beat * 0.5 - out_there * 0.22);
	VERTEX.z += out_there * 0.12 * cos(beat * 0.5);
	// The tips of the fluke follow.
	float tip = max(abs(VERTEX.x) - 0.6, 0.0) * step(11.0, VERTEX.z);
	VERTEX.y += tip * 0.22 * sin(beat - 3.0);
}

float points(vec3 p, float radius, float share) {
	vec3 cell = floor(p);
	float chance = trip_hash(cell);
	if (chance > share) {
		return 0.0;
	}
	vec3 at = cell + 0.3 + 0.4 * vec3(trip_hash(cell + 7.0), trip_hash(cell + 13.0), trip_hash(cell + 29.0));
	return smoothstep(radius, radius * 0.15, distance(p, at)) * (0.65 + 0.35 * sin(TIME * (0.8 + chance * 9.0) + chance * 700.0));
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - facing, 2.4);
	float cloud = trip_noise(own * 0.42 + vec3(0.0, 0.0, TIME * 0.12)) * 0.65 + trip_noise(own * 1.1 + 5.0) * 0.35;
	vec3 color = mix(vec3(0.012, 0.018, 0.10), vec3(0.05, 0.10, 0.38), cloud);
	color += mix(vec3(0.40, 0.06, 0.55), vec3(0.02, 0.45, 0.70), smoothstep(-5.0, 7.0, own.z + own.y * 2.0)) * pow(smoothstep(0.42, 0.85, cloud), 1.5) * 0.9;
	color += vec3(0.12, 0.62, 1.0) * rim * 1.7;
	color += vec3(0.35, 0.85, 1.0) * max(COLOR.r, 0.0) * (0.55 + 0.45 * sin(own.z * 1.1 - TIME * 1.6)) * 0.85;
	float stars = points(own * 1.15, 0.22, 0.55) * 2.6 + points(own * 2.7 + 3.0, 0.24, 0.40) * 1.5;
	color += vec3(0.92, 0.95, 1.0) * stars;
	color += vec3(1.0, 0.80, 0.45) * step(0.5, COLOR.g) * 3.4;
	// It gathers out of loose stars and falls apart into them again.
	float here = smoothstep(gathered * 1.3 - 0.3, gathered * 1.3, trip_noise(own * 0.9 + 11.0));
	ALBEDO = color;
	ALPHA = clamp((0.74 + rim * 0.26 + stars) * (1.0 - here), 0.0, 1.0);
	ALPHA = max(ALPHA, clamp(stars, 0.0, 1.0) * smoothstep(0.0, 0.25, gathered));
}
