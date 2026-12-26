shader_type spatial;
render_mode depth_draw_opaque, cull_back;
// The water in the hot tub. The surface is real; everything below it is drawn on it: each pixel follows
// the bent line of sight down to the staves or to the floor. Bubbles rise from three nozzles.
#include "res://trips/reality.gdshaderinc"

const float WIDE = 1.175;
const float DEEP = 0.62;
/// A bench runs around the inside.
const float BENCH = 0.86;
const float BENCH_DEEP = 0.36;
/// Rings that spread: place across the tub, age in seconds, strength.
uniform vec4 rings[8];
/// How warm it is, from 0 to 1; the nozzles run with it.
uniform float heat : hint_range(0.0, 1.0) = 1.0;
/// Waves from somebody moving.
uniform float stir = 0.0;
/// Drops falling into it.
uniform float rain : hint_range(0.0, 1.0) = 0.0;
/// Where wizards are in it, and how much of each.
uniform vec3 bodies[4];
/// Their color from above, and how much of the water it covers.
uniform vec4 looks[4];
uniform vec3 shallow : source_color = vec3(0.30, 0.66, 0.66);
uniform vec3 deep_color : source_color = vec3(0.03, 0.17, 0.22);
uniform vec3 wood : source_color = vec3(0.36, 0.20, 0.12);
uniform vec3 lamp : source_color = vec3(1.0, 0.56, 0.20);

varying vec2 at;
varying vec3 eye;

/// The three nozzles in the wall.
vec2 nozzle(int i) {
	float turn = 0.6 + float(i) * 2.0944;
	return vec2(cos(turn), sin(turn)) * 0.84;
}

float boil(vec2 p) {
	float most = 0.0;
	for (int i = 0; i < 3; i++) {
		most += exp(-dot(p - nozzle(i), p - nozzle(i)) * 13.0);
	}
	return most * heat;
}

float height(vec2 p) {
	float h = 0.0042 * sin(p.x * 7.0 + TIME * 1.3 + 1.5 * sin(p.y * 5.0 + TIME * 0.7)) + 0.0036 * sin(p.y * 9.0 - TIME * 1.6 + p.x * 3.0);
	h *= 0.5 + stir * 2.6 + heat * 0.35;
	h += boil(p) * (0.012 + 0.020 * (trip_noise(vec3(p * 13.0, TIME * 3.4)) - 0.5) * 2.0);
	for (int i = 0; i < 8; i++) {
		float away = distance(p, rings[i].xy);
		float front = rings[i].z * 0.62;
		h += rings[i].w * 0.016 * exp(-rings[i].z * 1.7) * sin((away - front) * 34.0) * exp(-pow((away - front) * 6.5, 2.0));
	}
	return h;
}

void vertex() {
	at = VERTEX.xz;
	VERTEX.y += height(at) * (1.0 - smoothstep(0.90, 1.0, length(at) / WIDE) * 0.6);
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

float drops(vec2 p, float grid, float speed, out vec2 slope) {
	vec2 cell = floor(p * grid);
	float seed = trip_hash(vec3(cell, 5.0));
	float t = TIME * speed + seed * 7.0;
	vec2 middle = vec2(trip_hash(vec3(cell, floor(t))), trip_hash(vec3(cell.yx, floor(t) + 3.0))) * 0.5 + 0.25;
	vec2 q = fract(p * grid) - middle;
	float ring = smoothstep(0.07, 0.0, abs(length(q) - fract(t) * 0.42)) * (1.0 - fract(t));
	slope = normalize(q + 0.0001) * ring;
	return ring * step(seed, rain);
}

void fragment() {
	const float STEP = 0.008;
	float here = height(at);
	vec2 slope = vec2(height(at + vec2(STEP, 0.0)) - here, height(at + vec2(0.0, STEP)) - here) / STEP;
	float fine = trip_noise(vec3(at * 42.0, TIME * 1.1));
	slope += (vec2(fine, trip_noise(vec3(at.yx * 42.0 + 9.0, TIME * 1.1))) - 0.5) * (0.07 + 0.30 * boil(at));
	vec2 splash;
	float wet = drops(at, 9.0, 1.7, splash);
	slope += splash * wet * 0.8;
	vec3 up = normalize(vec3(-slope.x, 1.0, -slope.y));

	// Down into the tub.
	vec3 way = refract(normalize(vec3(at.x, 0.0, at.y) - eye), up, 0.75);
	way.y = min(way.y, -0.08);
	float b = dot(at, way.xz);
	float a = max(dot(way.xz, way.xz), 0.0001);
	float side = (-b + sqrt(max(b * b - a * (dot(at, at) - WIDE * WIDE), 0.0))) / a;
	float down = DEEP / -way.y;
	float far = min(side, down);
	bool upright = side < down;
	// The seat of the bench, or its front.
	float seat = BENCH_DEEP / -way.y;
	float inner = b * b - a * (dot(at, at) - BENCH * BENCH);
	float front = inner > 0.0 ? (-b + sqrt(inner)) / a : -1.0;
	bool on_seat = seat < far && length(at + way.xz * seat) > BENCH;
	if (on_seat) {
		far = seat;
		upright = true;
	} else if (front > seat && front < down) {
		far = front;
		upright = true;
	}
	vec3 hit = vec3(at.x, 0.0, at.y) + way * far;
	float board = upright ? atan(hit.z, hit.x) * (on_seat ? 2.546 : 5.411) : hit.x * 6.0 + 3.0;
	float seam = smoothstep(0.0, 0.07, abs(fract(board) - 0.5) - 0.0) * smoothstep(0.5, 0.44, abs(fract(board) - 0.5));
	vec3 ground = wood * (0.62 + 0.5 * trip_hash(vec3(floor(board), 1.0, 2.0))) * (0.35 + 0.65 * seam);
	// Dark under the lip of the bench.
	ground *= on_seat ? 1.15 * (0.6 + 0.4 * smoothstep(BENCH, BENCH + 0.04, length(hit.xz))) : 1.0;
	// Light, gathered by the waves, dances over the wood.
	vec2 net_at = hit.xz * 9.0 + hit.y * 4.0;
	float net = abs(sin(net_at.x + 2.2 * trip_noise(vec3(net_at * 0.6, TIME * 0.7))) + sin(net_at.y - 2.2 * trip_noise(vec3(net_at.yx * 0.6 + 4.0, TIME * 0.6))));
	float caustic = smoothstep(0.42, 0.0, net);
	vec3 murk = mix(shallow, deep_color, smoothstep(0.05, 1.1, far));
	float gone = 1.0 - exp(-far * 2.1);
	vec3 color = mix(ground * (0.9 + 0.7 * caustic), murk * 0.75, gone);
	// Somebody's robe, spread out in the water.
	for (int i = 0; i < 4; i++) {
		float there = bodies[i].z * smoothstep(0.44, 0.10, distance(hit.xz * 0.6 + at * 0.4, bodies[i].xy) + 0.05 * fine);
		color = mix(color, looks[i].rgb, there * looks[i].a);
	}
	// The stove warms one side; the lamp of it reaches through the water.
	float warm_side = smoothstep(1.1, -1.25, at.x);
	vec3 glow = lamp * heat * (0.050 + 0.17 * warm_side * warm_side) * (0.55 + 0.45 * caustic) + shallow * heat * 0.045;

	// Bubbles: foam over the nozzles, and pearls that drift away from them.
	float churn = boil(at);
	float foam = smoothstep(0.42, 0.95, churn * 0.95 + (trip_noise(vec3(at * 26.0, TIME * 2.6)) - 0.5) * 0.9 + (fine - 0.5) * 0.5);
	vec2 grid = at * 34.0 + vec2(sin(TIME * 0.23), cos(TIME * 0.19)) * 2.0;
	float pearl_seed = trip_hash(vec3(floor(grid), 9.0));
	float size = 0.16 + 0.26 * fract(pearl_seed * 17.0);
	vec2 off = fract(grid) - 0.5;
	float pearl = smoothstep(size, size - 0.10, length(off)) * step(pearl_seed, 0.05 + 0.55 * min(churn + heat * 0.10 * smoothstep(0.95, 1.17, length(at)), 1.0));
	float edge = pearl * smoothstep(size - 0.20, size, length(off));
	color = mix(color, vec3(0.82, 0.90, 0.92), clamp(foam * 0.72 + edge * 0.45 + wet * 0.35, 0.0, 0.9));
	slope += off * pearl * 0.9;
	color *= mix(0.72, 1.0, smoothstep(0.0, 0.05, WIDE - length(at)));

	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(vec3(-slope.x, 1.0, -slope.y)), 0.0)).xyz);
	ALBEDO = color;
	EMISSION = glow * (1.0 - foam * 0.5);
	ROUGHNESS = mix(0.06, 0.55, foam);
	SPECULAR = 0.55;
}
