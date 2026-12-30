shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled, unshaded, cull_disabled, skip_vertex_transform;
// Smoke out of chimneys. Every puff is a square that faces the eyes and finds its own way: out of
// the pot as thick as the pot is wide, up while it is warm, then along with the wind, wider and
// thinner. One MultiMesh for all chimneys: its color holds chance values, custom data the rest.

/// A clock of its own, so that pausing and slower days are up to the script.
uniform float seconds = 0.0;
/// How far the wind has got, in meters per second.
uniform vec3 wind = vec3(1.0, 0.0, -0.2);
uniform vec4 bright : source_color = vec4(0.9, 0.9, 0.92, 1.0);
uniform vec4 dark : source_color = vec4(0.5, 0.5, 0.58, 1.0);
/// Where the light comes from.
uniform vec3 light_from = vec3(0.4, 0.8, 0.2);
/// How many households have a fire going, from 0 to 1.
uniform float busy = 0.6;
uniform float thickness = 0.8;
/// Seconds from the pot to nothing.
uniform float life = 15.0;
/// Radius of a pot in meters, and of a puff at its end.
uniform float mouth = 0.20;
uniform float widest = 2.6;
uniform float rise = 1.25;

#include "res://trips/islands.gdshaderinc"

varying float age;
varying float strength;
varying vec4 chance;
varying vec3 to_light;

void vertex() {
	// Custom data: when this puff is due (0 to 1), and how fond this household is of its fire.
	float due = INSTANCE_CUSTOM.x;
	float fond = INSTANCE_CUSTOM.y;
	chance = COLOR;
	age = fract(seconds / life + due);
	float round_ = floor(seconds / life + due);
	float turn = fract(sin(round_ * 12.9898 + chance.x * 78.233) * 43758.5453);
	float t = age * life;
	strength = smoothstep(fond - 0.08, fond + 0.08, busy);
	vec3 place = MODEL_MATRIX[3].xyz;
	if (trip_islands > 0.0) {
		vec3 isle = isle_find(place.xz);
		strength *= step(2.0 * ISLE_MARGIN, isle.z);
		place += isle_shift(isle.x, place.xz, TIME);
	}
	// Warm smoke climbs quickly and slows down; the wind takes hold of it little by little.
	float up = rise * 5.0 * (1.0 - exp(-t / 5.0)) + 0.32 * t;
	float along = t - 2.2 * (1.0 - exp(-t / 2.2));
	place.y += up;
	place += wind * along;
	// It wanders, all the puffs of a chimney together, so the column bends instead of falling apart.
	float bend = t * t / (t + 6.0);
	place.x += sin(seconds * 0.31 - t * 0.33 + fond * 40.0) * 0.16 * bend + (chance.y - 0.5) * 0.11 * bend;
	place.z += cos(seconds * 0.27 - t * 0.29 + fond * 23.0) * 0.16 * bend + (chance.z - 0.5) * 0.11 * bend;
	float radius = mix(mouth * 1.25, widest, pow(age, 0.72)) * mix(0.8, 1.2, chance.w);
	float angle = (turn + chance.x) * TAU + seconds * 0.10 * (chance.y - 0.5);
	vec2 corner = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * VERTEX.xy;
	vec4 seen = VIEW_MATRIX * vec4(place, 1.0);
	seen.xy += corner * radius * 2.0;
	VERTEX = seen.xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
	// The light, in the plane of the square that has been turned.
	vec3 lit = normalize((VIEW_MATRIX * vec4(light_from, 0.0)).xyz);
	to_light = vec3(transpose(mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)))) * lit.xy, lit.z);
	POSITION = PROJECTION_MATRIX * seen;
	if (strength < 0.01 || thickness < 0.01) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	}
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	vec2 q = p * 2.1 + chance.xy * 37.0;
	float lumps = noise(q + seconds * 0.05) * 0.62 + noise(q * 2.3 - seconds * 0.07) * 0.38;
	// A ball with a lumpy edge, painted rather than photographed.
	float reach = length(p) + (0.5 - lumps) * 0.62;
	float body = 1.0 - smoothstep(0.42, 0.86, reach);
	vec3 round_ = normalize(vec3(p + (vec2(lumps) - 0.5) * 0.8, sqrt(max(1.0 - dot(p, p), 0.05))));
	float light = smoothstep(-0.5, 0.9, dot(round_, to_light));
	ALBEDO = mix(dark.rgb, bright.rgb, light);
	// Dense at the pot, thinning out all the way, and gone well before its time is up.
	float thin = smoothstep(0.0, 0.02, age) * pow(1.0 - age, 1.7);
	ALPHA = clamp(body * thin * thickness * strength, 0.0, 1.0);
}
