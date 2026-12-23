shader_type spatial;
render_mode cull_disabled;
// The top of the beer: dark amber with bubbles, and a head of foam that is thick at first and
// then breaks up. The mesh is a disc that this bends into place.

uniform vec3 deep : source_color = vec3(0.60, 0.29, 0.06);
uniform vec3 amber : source_color = vec3(0.98, 0.68, 0.20);
uniform vec3 cream : source_color = vec3(0.97, 0.92, 0.80);
/// 1 is a fresh head, 0 is none.
uniform float foam : hint_range(0.0, 1.0) = 0.6;
#include "res://items/beer_level.gdshaderinc"
#include "res://trips/reality.gdshaderinc"

const float HEAD = 0.023;

varying vec2 across;
varying float ring;

/// Distance to the nearest bubble, its number, and the way to its middle.
vec4 bubbles(vec2 p) {
	vec2 cell = floor(p);
	vec4 best = vec4(9.0);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 c = cell + vec2(float(x), float(y));
			vec2 middle = c + 0.15 + 0.7 * vec2(trip_hash(vec3(c, 1.0)), trip_hash(vec3(c, 5.0)));
			float size = 0.45 + 0.6 * trip_hash(vec3(c, 9.0));
			float away = distance(p, middle) / size;
			if (away < best.x) {
				best = vec4(away, trip_hash(vec3(c, 3.0)), (p - middle) / size);
			}
		}
	}
	return best;
}

/// How much foam lies here: it holds on longest at the wood, in patches elsewhere.
float cover(vec2 p, float r) {
	float patches = trip_noise(vec3(p * 85.0, 1.0)) * 0.65 + trip_noise(vec3(p * 210.0, 4.0)) * 0.35;
	float wood = smoothstep(0.70, 0.95, r);
	return smoothstep(0.0, 0.16, patches + foam * 1.35 + wood * 0.34 - 0.92);
}

float rise(vec2 p, float r) {
	float lumps = trip_noise(vec3(p * 95.0, 2.0)) * 0.75 + trip_noise(vec3(p * 200.0, 6.0)) * 0.12;
	float dome = 1.0 - 0.45 * pow(r, 5.0);
	return cover(p, r) * (0.0012 + HEAD * foam * foam * dome * (0.72 + 0.32 * lumps));
}

void vertex() {
	across = VERTEX.xz;
	ring = UV.x;
	vec3 up = beer_up(MODEL_MATRIX);
	float base = beer_height(across, up, TIME);
	float here = rise(across, ring);
	// The node itself moves with the level.
	VERTEX.y = base - level + here;
	const float STEP = 0.0016;
	float dx = beer_height(across + vec2(STEP, 0.0), up, TIME) + rise(across + vec2(STEP, 0.0), ring) - base - here;
	float dz = beer_height(across + vec2(0.0, STEP), up, TIME) + rise(across + vec2(0.0, STEP), ring) - base - here;
	NORMAL = normalize(vec3(-dx, STEP, -dz));
}

void fragment() {
	float white = cover(across, ring);
	// Foam: coarse bubbles, and finer ones in between.
	vec4 coarse = bubbles(across * 330.0 + 0.4 * trip_noise(vec3(across * 60.0, TIME * 0.05)));
	vec4 fine = bubbles(across * 820.0);
	float open = smoothstep(0.35, 0.0, foam) * 0.6 + 0.4;
	vec3 froth = cream * (0.80 + 0.16 * smoothstep(1.0, 0.2, fine.x) + 0.10 * coarse.y);
	froth *= 1.0 - 0.34 * open * smoothstep(0.62, 1.0, coarse.x);
	froth = mix(froth, froth * vec3(1.0, 0.86, 0.62), (1.0 - foam) * 0.35);
	// Beer: light comes back from close to the wood, hardly any from the middle.
	float depth = smoothstep(0.045, 0.12, level) * (1.0 - 0.65 * ring * ring);
	vec3 liquid = mix(amber, deep, clamp(depth, 0.0, 1.0));
	// Bubbles gather in rafts that shift about.
	vec4 raft = bubbles(across * 300.0 + vec2(sin(TIME * 0.21), cos(TIME * 0.17)) * 0.8);
	float shown = step(0.80 - 0.25 * ring, raft.y) * (1.0 - smoothstep(0.42, 0.5, raft.x));
	float rim = shown * smoothstep(0.20, 0.42, raft.x);
	liquid = mix(liquid, cream, rim * 0.55);
	// Strings of them come up from below.
	vec2 string_at = floor(across * 140.0);
	float chain = trip_hash(vec3(string_at, 2.0));
	float pop = fract(TIME * (0.5 + chain) + chain * 17.0);
	vec2 from = (fract(across * 140.0) - 0.5);
	float spark = step(0.86, chain) * (1.0 - smoothstep(0.02, 0.06, abs(length(from) - pop * 0.38))) * (1.0 - pop);
	liquid += amber * spark * 0.9;
	ALBEDO = mix(liquid, froth, white);
	ROUGHNESS = mix(0.07, 0.85, white);
	SPECULAR = mix(0.6, 0.3, white);
	vec2 bump = mix(raft.zw * shown * 0.35, coarse.zw * 0.34 + fine.zw * 0.16, white);
	vec3 bumped = (VIEW_MATRIX * MODEL_MATRIX * vec4(bump.x, 0.0, bump.y, 0.0)).xyz;
	NORMAL = normalize(NORMAL + bumped);
	EMISSION = amber * amber * 0.10 * (1.0 - white) * (1.0 - depth * 0.6);
	// Light wanders about in foam before it leaves.
	EMISSION += froth * vec3(1.0, 0.82, 0.60) * white * 0.035;
}
