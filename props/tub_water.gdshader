shader_type spatial;
render_mode depth_draw_opaque, cull_back;
// The water in the hot tub. The surface is real; everything below it is drawn on it: each pixel follows
// the bent line of sight down to the staves or to the floor. Bubbles rise from three nozzles.
#include "res://trips/reality.gdshaderinc"
#include "res://climate/heaven.gdshaderinc"
#include "res://climate/aurora.gdshaderinc"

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
uniform vec3 shallow : source_color = vec3(0.24, 0.74, 0.70);
uniform vec3 deep_color : source_color = vec3(0.03, 0.27, 0.38);
uniform vec3 wood : source_color = vec3(0.60, 0.38, 0.23);
/// Froth, and the light strokes of the brush on every crest.
uniform vec3 froth : source_color = vec3(0.90, 0.97, 0.95);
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

/// Round things that crowd each other: how far to the middle of the nearest (x) and to the seam with the
/// next one (y), its number (z), and the way to its middle.
vec3 crowd(vec2 p, out vec2 toward) {
	vec2 cell = floor(p);
	float first = 9.0;
	float second = 9.0;
	float number = 0.0;
	toward = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = cell + vec2(float(x), float(y));
			float h = trip_hash(vec3(c, 3.0));
			vec2 m = c + 0.5 + 0.34 * vec2(sin(h * 40.0 + TIME * 0.5), cos(h * 71.0 + TIME * 0.4)) - p;
			float d = length(m);
			if (d < first) {
				second = first;
				first = d;
				number = h;
				toward = m;
			} else if (d < second) {
				second = d;
			}
		}
	}
	return vec3(first, second - first, number);
}

void fragment() {
	const float STEP = 0.008;
	float here = height(at);
	vec2 slope = vec2(height(at + vec2(STEP, 0.0)) - here, height(at + vec2(0.0, STEP)) - here) / STEP;
	vec2 waves = slope;
	float churn = boil(at);
	float fine = trip_noise(vec3(at * 15.0, TIME * 0.9));
	slope += (vec2(fine, trip_noise(vec3(at.yx * 15.0 + 9.0, TIME * 0.9))) - 0.5) * (0.13 + 0.26 * churn);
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
	vec2 net_at = hit.xz * 4.6 + vec2(hit.y * 3.0, hit.y * 2.0);
	net_at += 0.32 * vec2(sin(net_at.y * 1.7 + TIME * 0.8), cos(net_at.x * 1.9 - TIME * 0.7));
	net_at += 0.11 * vec2(sin(net_at.y * 5.3 - TIME * 0.9), sin(net_at.x * 4.7 + TIME * 1.1));
	vec2 unused;
	float seam_of_light = crowd(net_at, unused).y;
	float caustic = smoothstep(0.34, 0.0, seam_of_light) * 0.45 + smoothstep(0.10, 0.0, seam_of_light);
	// Water takes the red out of things first, so wood turns green and then blue with depth.
	vec3 through = exp(-far * vec3(2.9, 0.85, 0.75));
	float gone = 1.0 - exp(-far * 1.55);
	vec3 murk = mix(shallow, deep_color, smoothstep(0.10, 1.25, far));
	vec3 color = ground * (0.85 + 0.95 * caustic) * through + murk * gone * 0.62 + shallow * caustic * 0.20 * (1.0 - gone * 0.6);
	// Somebody's robe, spread out in the water.
	for (int i = 0; i < 4; i++) {
		float there = bodies[i].z * smoothstep(0.44, 0.10, distance(hit.xz * 0.6 + at * 0.4, bodies[i].xy) + 0.05 * fine);
		color = mix(color, looks[i].rgb, there * looks[i].a);
	}
	// The stove warms one side; the lamp of it reaches through the water.
	float warm_side = smoothstep(1.1, -1.25, at.x);
	// Warm only close by: more orange in this much teal makes mud.
	vec3 glow = lamp * heat * 0.16 * pow(warm_side, 5.0) * (0.55 + 0.45 * caustic) + mix(shallow, deep_color, 0.62) * heat * (0.085 + 0.085 * caustic * (1.0 - gone * 0.5));

	// Froth over the nozzles: bubbles packed side by side, large where it boils, small at its hem, where
	// they part and drift off one by one. Each has a bright rim, a clear middle and a glint.
	float blur = max(length(fwidth(at)) * 0.7, 0.0004);
	float ragged = trip_noise(vec3(at * 7.0, TIME * 0.55)) - 0.5;
	float wall_edge = smoothstep(0.060, 0.004, WIDE - length(at) + ragged * 0.05);
	float foam = smoothstep(0.24, 0.86, churn + ragged * 0.55 + (trip_noise(vec3(at * 19.0, TIME * 1.4)) - 0.5) * 0.22);
	foam = max(foam, wall_edge * (0.28 + 0.45 * heat) * smoothstep(-0.15, 0.25, ragged + heat * 0.2));
	float froth_seen = 0.0;
	float glint = 0.0;
	for (int layer = 0; layer < 2; layer++) {
		float many = layer == 0 ? 21.0 : 46.0;
		vec2 toward;
		vec2 drift = vec2(sin(TIME * 0.21 + float(layer)), cos(TIME * 0.17)) * 0.05;
		vec3 c = crowd((at + drift) * many, toward);
		float soft = blur * many;
		// Whether there is a bubble here at all: everywhere in the froth, seldom outside.
		float share = foam * 1.25 + (layer == 0 ? 0.035 : 0.075) * heat * (0.4 + churn * 3.0);
		float there = smoothstep(c.z - 0.06, c.z + 0.06, share);
		float size = mix(0.20 + 0.20 * fract(c.z * 17.0), 0.62, foam);
		float inside = smoothstep(size + soft, size - soft, c.x) * there;
		float rim = inside * smoothstep(size - 0.17 - soft, size - 0.02, c.x);
		float seam = inside * foam * smoothstep(0.16 + soft, 0.02, c.y);
		float strength = (layer == 0 ? 1.0 : 0.75) * smoothstep(0.55, 0.20, soft);
		froth_seen = max(froth_seen, max(rim * 0.62, max(seam * 0.80, inside * foam * 0.50)) * strength);
		glint = max(glint, smoothstep(0.13 + soft, 0.05, length(toward - vec2(0.12, 0.13) * size * 2.0)) * inside * strength * 0.55);
		slope += toward * inside * 0.9 * strength;
	}
	froth_seen = max(froth_seen, foam * foam * 0.62);
	// The crests carry a stroke of light, as a painter would set it.
	float crest = smoothstep(0.55, 1.0, trip_noise(vec3(at * vec2(5.0, 8.5) + slope * 0.9, TIME * 0.35))) * (0.10 + 0.10 * heat);
	color += shallow * crest * (1.0 - foam);
	color = mix(color, froth, clamp(froth_seen + glint + wet * 0.30, 0.0, 0.94));
	color *= mix(0.72, 1.0, smoothstep(0.0, 0.05, WIDE - length(at)));

	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(vec3(-slope.x, 1.0, -slope.y)), 0.0)).xyz);
	ALBEDO = color;
	EMISSION = glow * (1.0 - foam * 0.5);
	ROUGHNESS = mix(0.05, 0.60, clamp(froth_seen, 0.0, 1.0));
	// The picture of the moon takes the place of its plain highlight.
	SPECULAR = mix(0.6, 0.22, clamp(moon_shine.r + sun_shine.r, 0.0, 1.0));
	if (sun_shine.r + moon_shine.r > 0.001) {
		// Sun or moon lies on the water as a wobbling disc, which breaks up as soon as somebody moves.
		vec2 tilt = waves * 0.55 + (slope - waves) * 0.10;
		vec3 seen = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
		vec3 mirror_way = reflect(seen, normalize((MODEL_MATRIX * vec4(-tilt.x, 1.0, -tilt.y, 0.0)).xyz));
		EMISSION += mirrored_lights(mirror_way) * 0.85 * (1.0 - clamp(froth_seen * 1.1, 0.0, 1.0)) * (1.0 - 0.7 * wet);
	}
	if (aurora_state.x > 0.002) {
		vec3 seen = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
		vec3 back = reflect(seen, normalize(vec3(-slope.x * 0.30, 1.0, -slope.y * 0.30)));
		EMISSION += aurora_curtains(back, 9, 0.5) * mix(0.35, 0.85, pow(1.0 - clamp(-seen.y, 0.0, 1.0), 2.0)) * (1.0 - clamp(froth_seen * 1.1, 0.0, 1.0));
	}
	if (trip_cosmos > 0.0) {
		// Still enough of a mirror for a galaxy.
		vec3 ahead = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
		vec3 back = reflect(ahead, normalize(vec3(-slope.x * 0.35, 1.0, -slope.y * 0.35)));
		back.y = abs(back.y);
		float mirror = TRIP_OPENED * mix(0.62, 0.95, pow(1.0 - clamp(-ahead.y, 0.0, 1.0), 2.0)) * (1.0 - clamp(froth_seen, 0.0, 1.0) * 0.8);
		ALBEDO *= 1.0 - mirror;
		EMISSION = EMISSION * (1.0 - mirror * 0.8) + trip_cosmos_light(back, TIME) * mirror * 1.25;
		SPECULAR = 0.3 * (1.0 - mirror);
		ROUGHNESS = max(ROUGHNESS, 0.55 * TRIP_OPENED);
	}
}
