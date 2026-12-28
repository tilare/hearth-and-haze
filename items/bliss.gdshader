shader_type spatial;
// What is in the glass on the bar of the club: water, until a tablet falls in. Then color climbs
// through it, in three layers that never quite mix. The mesh is a column one meter wide and high;
// this pours it into the glass, level with the world however that is held. How the glass is shaped
// repeats wide() in dev/props36/make_bliss.py.

uniform vec3 low : source_color = vec3(1.0, 0.18, 0.49);
uniform vec3 middle : source_color = vec3(0.48, 0.24, 0.94);
uniform vec3 high : source_color = vec3(0.13, 0.82, 0.80);
/// From water to the finished drink.
uniform float dyed : hint_range(0.0, 1.0) = 0.0;
/// How many bubbles are on their way up.
uniform float fizz : hint_range(0.0, 1.0) = 0.0;
/// Height in the middle.
uniform float level = 0.1;
/// How far the surface leans, along the world's X and Z.
uniform vec2 slosh = vec2(0.0);
uniform float stir = 0.0;
#include "res://trips/reality.gdshaderinc"

const float TALL = 0.118;
const float BOTTOM = 0.0135;
const float LIP = 0.115;
const float FULL = 0.098;

varying vec3 at;
varying float lid;

float inside(float y) {
	return 0.0305 + 0.0085 * pow(clamp(y / TALL, 0.0, 1.0), 1.4) - 0.0024;
}

float height(vec2 p, vec3 up) {
	float lean = -dot(p, up.xz) / max(up.y, 0.22);
	float waves = stir * 0.0013 * (sin(p.x * 230.0 + TIME * 15.0) + sin(p.y * 260.0 - TIME * 17.0));
	return clamp(level + lean + waves, BOTTOM, LIP);
}

void vertex() {
	vec3 up = normalize((inverse(MODEL_MATRIX) * vec4(slosh.x, 1.0, slosh.y, 0.0)).xyz);
	float ring = length(VERTEX.xz);
	vec2 way = VERTEX.xz / max(ring, 0.00001);
	float top = level;
	for (int i = 0; i < 3; i++) {
		top = height(way * inside(top) * ring, up);
	}
	float y = mix(BOTTOM, top, VERTEX.y);
	// The glass is round at the bottom.
	float reach = inside(y) - 0.004 * pow(1.0 - clamp((y - BOTTOM) / 0.006, 0.0, 1.0), 2.0);
	lid = step(0.999, VERTEX.y) * step(ring, 0.999);
	NORMAL = lid > 0.5 ? up : vec3(way.x, -0.05, way.y);
	VERTEX = vec3(way.x * reach * ring, y, way.y * reach * ring);
	at = VERTEX;
}

float bubbles(vec2 place, float seconds, float seed) {
	// Columns of them, each at its own pace, swaying a little.
	vec2 cell = place * 260.0;
	float column = floor(cell.x);
	float chance = trip_hash(vec3(column, seed, 1.0));
	cell.y -= seconds * (7.0 + 9.0 * chance) + chance * 40.0;
	float number = trip_hash(vec3(column, floor(cell.y), seed + 3.0));
	vec2 spot = fract(cell) - 0.5 + vec2(0.22 * sin(cell.y * 1.7 + chance * 9.0), 0.0);
	float wide = 0.10 + 0.22 * number;
	return step(1.0 - 0.55 * fizz, number) * smoothstep(wide, wide * 0.55, length(spot));
}

void fragment() {
	float up = clamp(at.y / FULL, 0.0, 1.0);
	float around = atan(at.x, at.z);
	vec3 drift = vec3(at.x, at.y * 0.55 - TIME * 0.0035, at.z);
	float cloud = trip_noise(drift * 60.0 + vec3(0.0, 0.0, TIME * 0.12));
	float curl = trip_noise(drift * 115.0 + cloud * 2.6);
	float share = clamp(up + (cloud - 0.5) * 0.55, 0.0, 1.0);
	vec3 dye = mix(mix(low, middle, smoothstep(0.08, 0.52, share)), high, smoothstep(0.50, 0.95, share));
	dye *= 0.72 + 0.55 * curl;
	// Color sinks from the tablet in threads, then fills everything.
	float reached = smoothstep(0.0, 1.0, dyed * 2.3 - (1.0 - up) * 0.75 - (1.0 - curl) * 0.75);
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 water = mix(vec3(0.42, 0.52, 0.58), vec3(0.10, 0.13, 0.17), facing) * (0.8 + 0.4 * curl);
	vec3 color = mix(water, dye * mix(0.50, 1.0, pow(facing, 1.5)), reached);
	float pearls = bubbles(vec2(around * 0.034, at.y), TIME, 2.0) * (1.0 - lid) * smoothstep(0.86, 0.95, length(at.xz) / inside(at.y));
	// On top they gather at the rim.
	float ring = length(at.xz) / inside(at.y);
	vec2 cell = at.xz * 420.0;
	float froth = lid * step(1.0 - (0.25 + 0.7 * fizz) * smoothstep(0.45, 1.0, ring + 0.35 * fizz) * dyed, trip_hash(vec3(floor(cell), floor(TIME * 3.0 * fizz)))) * smoothstep(0.5, 0.3, length(fract(cell) - 0.5));
	color = mix(color, color * 0.55 + 0.45, clamp(pearls + froth * 0.8, 0.0, 1.0));
	ALBEDO = color;
	EMISSION = dye * dye * reached * mix(0.10, 0.62, facing * facing) + vec3(0.5) * pearls * 0.18;
	ROUGHNESS = 0.08;
	SPECULAR = 0.6;
}
