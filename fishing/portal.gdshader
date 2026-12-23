shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// The hole in the air behind which everything is water. A flat square; the line of sight goes on
// behind it, through sheets of water at several distances. UV runs over the square, 1 is the rim.
#include "res://trips/reality.gdshaderinc"

/// How far it is open, from 0 to 1.
uniform float open = 1.0;
/// Rings on the surface: place, age, strength.
uniform vec4 touches[6];
/// Something large is near.
uniform float bite = 0.0;
uniform vec3 above : source_color = vec3(0.45, 0.93, 0.88);
uniform vec3 middle : source_color = vec3(0.05, 0.42, 0.52);
uniform vec3 below : source_color = vec3(0.03, 0.05, 0.20);
uniform vec3 foam : source_color = vec3(0.80, 1.0, 0.96);
uniform float brightness = 1.0;

/// The square reaches this much further than the rim, for spray and light.
const float MARGIN = 1.35;
/// Radius of the rim in meters.
const float WIDE = 1.25;

varying vec3 eye;
varying vec3 flat_at;

void vertex() {
	flat_at = VERTEX;
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

float ripple(vec2 p) {
	float h = 0.05 * sin(p.x * 4.0 + TIME * 1.4) * sin(p.y * 5.0 - TIME * 1.1);
	for (int i = 0; i < 6; i++) {
		float away = distance(p, touches[i].xy);
		float front = touches[i].z * 0.9;
		h += touches[i].w * exp(-touches[i].z * 1.6) * sin((away - front) * 24.0) * exp(-pow((away - front) * 4.2, 2.0)) * 0.35;
	}
	return h;
}

float leaf_shape(vec2 p, float l, float w) {
	return length(vec2(p.x / l, p.y / (w * max(1.0 - 0.55 * p.x / l, 0.05)))) - 1.0;
}

/// A shoal: one fish per cell, all going the same way. Returns how much of it is here.
float shoal(vec2 q, float size, float speed, float seed) {
	q.x += TIME * speed;
	q.y += 0.25 * sin(q.x * 0.9 + TIME * 0.5);
	vec2 cell = floor(q / size);
	float chance = trip_hash(vec3(cell, seed));
	if (chance < 0.62) {
		return 0.0;
	}
	vec2 p = q / size - cell - 0.5 - (vec2(fract(chance * 37.0), fract(chance * 91.0)) - 0.5) * 0.4;
	p.x *= sign(speed) * -1.0;
	float swing = sin(TIME * 7.0 + chance * 80.0) * 0.06;
	p.y += swing * smoothstep(0.1, -0.35, p.x);
	float body = leaf_shape(p, 0.24, 0.085);
	vec2 t = p + vec2(0.27, 0.0);
	float tail = max(abs(t.y) - 0.02 - 0.55 * max(-t.x + 0.05, 0.0), abs(t.x) - 0.08);
	return max(1.0 - smoothstep(0.0, 0.18, body), 1.0 - smoothstep(0.0, 0.02, tail));
}

float weed(vec2 q, float seed, float ground) {
	float cell = floor(q.x * 2.2);
	float chance = trip_hash(vec3(cell, seed, 3.0));
	float tall = ground + 0.5 + chance * 1.7;
	float bend = sin(q.y * 2.3 + TIME * 0.9 + chance * 20.0) * 0.13 * smoothstep(ground, tall, q.y);
	float off = abs(q.x * 2.2 - cell - 0.5 + bend * 2.2);
	float thick = 0.16 * (1.0 - smoothstep(ground, tall, q.y)) + 0.02;
	return (1.0 - smoothstep(thick, thick + 0.05, off)) * step(q.y, tall) * step(0.35, chance);
}

float bubbles(vec2 q, float size, float speed, float seed) {
	q.y -= TIME * speed;
	q.x += 0.10 * sin(q.y * 3.0 + seed);
	vec2 cell = floor(q / size);
	float chance = trip_hash(vec3(cell, seed + 40.0));
	vec2 p = q / size - cell - 0.5 - (vec2(fract(chance * 37.0), fract(chance * 91.0)) - 0.5) * 0.6;
	float r = 0.06 + 0.12 * fract(chance * 13.0);
	float d = length(p);
	return step(0.70, chance) * (smoothstep(0.05, 0.0, abs(d - r)) + 0.8 * smoothstep(0.035, 0.0, length(p - vec2(-0.35, 0.35) * r)));
}

/// A tower at the bottom of the sea, a little like another one. x is the shape, y its lit windows.
vec2 sunken(vec2 q) {
	q.x += 0.03 * sin(q.y * 1.7 + TIME * 0.4);
	float wall = max(abs(q.x) - 0.42 - 0.04 * sin(q.y * 9.0) * 0.3, abs(q.y + 1.2) - 1.5);
	float top = max(abs(q.x) - 0.52, abs(q.y - 0.38) - 0.10);
	float roof = max(abs(q.x + 0.10 * (q.y - 0.5)) - 0.62 * (1.0 - (q.y - 0.46) / 1.35), max(0.46 - q.y, q.y - 1.81));
	float side = max(abs(q.x - 0.75) - 0.20, abs(q.y + 1.5) - 1.2);
	float cone = max(abs(q.x - 0.75) - 0.30 * (1.0 - (q.y + 0.3) / 0.6), max(-0.3 - q.y, q.y - 0.3));
	float d = min(min(min(wall, top), roof), min(side, cone));
	float light = min(length((q - vec2(0.05, -0.25)) * vec2(1.0, 0.75)) - 0.11, length((q - vec2(0.75, -0.75)) * vec2(1.0, 0.7)) - 0.06);
	return vec2(1.0 - smoothstep(0.0, 0.05, d), 1.0 - smoothstep(0.0, 0.03, light));
}

vec3 water(float height) {
	return mix(mix(below, middle, smoothstep(-4.5, 0.4, height)), above, smoothstep(0.2, 4.6, height));
}

void fragment() {
	vec2 p = flat_at.xy;
	vec2 unit = p / WIDE;
	float turn = atan(unit.y, unit.x);
	float far = length(unit);
	// It tears open as a crooked slit and then rounds itself.
	float grown = smoothstep(0.0, 1.0, open);
	float slit = mix(0.16, 1.0, smoothstep(0.25, 0.9, open));
	vec2 torn = unit / max(vec2(slit, mix(0.6, 1.0, grown)) * grown, vec2(0.0001));
	float lap = trip_noise(vec3(cos(turn) * 2.2, sin(turn) * 2.2, TIME * 0.7)) - 0.5;
	float tatter = trip_noise(vec3(cos(turn) * 7.0, sin(turn) * 7.0, TIME * 1.3 + 5.0)) - 0.5;
	float rim = length(torn) + lap * 0.12 + tatter * 0.05 * (1.0 + 3.0 * (1.0 - grown));

	const float STEP = 0.03;
	float h = ripple(p);
	vec2 slope = vec2(ripple(p + vec2(STEP, 0.0)) - h, ripple(p + vec2(0.0, STEP)) - h) / STEP;
	vec3 way = normalize(vec3(p, 0.0) - eye);
	float ahead = max(abs(way.z), 0.18);
	// Near the rim the water bulges, and everything behind it bends.
	vec2 bent = way.xy / ahead * 0.72 + slope * 0.34 + unit * pow(clamp(rim, 0.0, 1.0), 6.0) * 0.7;

	vec2 farthest = p + bent * 11.0;
	vec3 color = water(farthest.y * 0.62);
	// Light from a surface somewhere far above.
	float ray = trip_noise(vec3((farthest.x + farthest.y * 0.35) * 0.75, TIME * 0.12, 1.0)) * trip_noise(vec3((farthest.x + farthest.y * 0.35) * 2.1, TIME * 0.2, 7.0));
	color += above * smoothstep(0.24, 0.62, ray) * smoothstep(-3.5, 4.5, farthest.y) * 0.42;
	// Whoever is large and has time.
	vec2 whale = p + bent * 9.0 - vec2(mod(TIME * 0.32, 26.0) - 13.0, 1.1 + 0.3 * sin(TIME * 0.2));
	float giant = 1.0 - smoothstep(-0.05, 0.10, leaf_shape(vec2(whale.x, whale.y + 0.10 * sin(TIME * 0.8 - whale.x)), 2.3, 0.62));
	color = mix(color, below * 1.4, giant * 0.42);
	// The other tower, on its rock.
	vec2 far_side = p + bent * 7.0;
	vec2 tower = sunken((far_side - vec2(0.5, -1.5)) * 0.85);
	float rock = 1.0 - smoothstep(-0.05, 0.10, far_side.y + 3.4 - 0.9 * trip_noise(vec3(far_side.x * 0.7, 2.0, 3.0)) - exp(-far_side.x * far_side.x * 0.35) * 0.8);
	color = mix(color, mix(below, middle, 0.45), max(tower.x, rock) * 0.72);
	color += vec3(1.0, 0.62, 0.22) * tower.y * tower.x * (1.1 + 0.2 * sin(TIME * 3.0));
	vec2 there = p + bent * 4.6;
	color = mix(color, mix(below, middle, 0.30), shoal(there, 0.72, 0.42, 1.0) * 0.75);
	color = mix(color, mix(below, middle, 0.18), weed(there * 0.8 + 3.0, 2.0, -1.0) * 0.8);
	vec2 near = p + bent * 2.3;
	color = mix(color, mix(below, vec3(0.92, 0.52, 0.20), 0.45), shoal(near + 7.0, 0.95, -0.34, 9.0) * 0.8);
	color = mix(color, below * 0.8, weed(near * 0.9, 6.0, -2.3) * 0.85);
	color += above * bubbles(p + bent * 1.5, 0.42, 0.42, 2.0) * 0.5;
	color += foam * bubbles(p + bent * 0.5, 0.26, 0.30, 5.0) * 0.55;
	// A shadow that comes closer while something is on the line.
	float shade = bite * smoothstep(0.62, 0.0, length((p + bent * 0.8 - 0.12 * vec2(sin(TIME * 2.1), cos(TIME * 1.7))) * vec2(0.8, 1.3)));
	color = mix(color, below * 0.5, shade * 0.75);

	// The skin of the water, seen from the side of the air.
	float shine = pow(clamp(slope.x * 0.5 + slope.y * 0.9 + 0.30, 0.0, 1.0), 5.0);
	color += foam * shine * 0.9;
	float glancing = pow(1.0 - abs(way.z), 3.0);
	color = mix(color, above, glancing * 0.45);

	// The rim: water rolling over an edge that is not there.
	float inside = 1.0 - smoothstep(0.965, 1.0, rim);
	float roll = smoothstep(0.80, 0.97, rim);
	float strands = trip_noise(vec3(turn * 9.0 + rim * 7.0 - TIME * 1.1, rim * 5.0, TIME * 0.5));
	color = mix(color, mix(above, foam, strands) * (0.55 + 0.75 * strands), roll * 0.85);
	// Light and mist around it.
	float halo = exp(-max(rim - 1.0, 0.0) * 9.0) * (1.0 - smoothstep(1.0, MARGIN, far));
	float drops = smoothstep(0.80, 0.92, trip_noise(vec3(turn * 11.0, rim * 16.0 - TIME * 2.2, 3.0))) * smoothstep(1.25, 1.0, rim);
	float alpha = max(inside, max(halo * 0.38, drops * 0.8 * (1.0 - smoothstep(1.1, MARGIN, far))));
	color = mix(mix(above, foam, drops), color, inside);
	ALBEDO = color * brightness;
	ALPHA = alpha * smoothstep(0.0, 0.12, open);
}
