shader_type spatial;
// Everything of the wizard but the eyes: smooth, unlike the furniture. Embroidery is drawn here, so a
// wardrobe only has to change numbers.
// COLOR.r is how open a place lies (0 deep in a fold), COLOR.g where the skin blushes.

uniform vec3 albedo : source_color = vec3(0.5);
/// What lies in the folds.
uniform vec3 depth_color : source_color = vec3(0.1, 0.05, 0.15);
uniform vec3 thread : source_color = vec3(0.85, 0.6, 0.2);
uniform float roughness = 0.85;
/// 0 plain, 1 moons and stars, 2 a vine, 3 waves, 4 stripes around, 5 mushrooms, 6 fish, 7 feathers.
uniform int pattern = 0;
/// Width of one repeat compared to the height of the band.
uniform float repeat_width = 1.4;
uniform vec3 blush : source_color = vec3(0.75, 0.25, 0.18);
/// Light that shines through thin cloth and skin.
uniform float softness = 0.12;
/// How much of this part turns to toad, and to night.
uniform float toad_share = 0.0;
uniform float night_share = 1.0;
uniform float toad = 0.0;
/// The arms before the player's eyes glow less than the reflection, which stands in the dark.
instance uniform float night_light = 1.0;
/// Breath: the outside swells by this much.
instance uniform float swell = 0.0;
#include "res://trips/reality.gdshaderinc"
#include "res://player/wizard/wizard_arriving.gdshaderinc"

const vec3 TOAD = vec3(0.16, 0.22, 0.07);
const vec3 WART = vec3(0.28, 0.29, 0.10);

varying vec3 local;

void vertex() {
	local = VERTEX;
	VERTEX *= 1.0 + swell * trip_breathing * 0.07 * sin(TIME * 0.9 + VERTEX.y * 3.0);
	arriving = 0.0;
	if (arrived < 1.0) {
		arriving = arriving_glow(VERTEX.y);
		VERTEX = arrive_at(VERTEX, TIME);
	}
}

float star_shape(vec2 p, float r) {
	// Five points, by folding.
	const vec2 k1 = vec2(0.809016994, -0.587785252);
	const vec2 k2 = vec2(-0.809016994, -0.587785252);
	p.x = abs(p.x);
	p -= 2.0 * max(dot(k1, p), 0.0) * k1;
	p -= 2.0 * max(dot(k2, p), 0.0) * k2;
	p.x = abs(p.x);
	p.y -= r;
	vec2 ba = 0.45 * vec2(-k1.y, k1.x) - vec2(0.0, 1.0);
	float h = clamp(dot(p, ba) / dot(ba, ba), 0.0, r);
	return length(p - ba * h) * sign(p.y * ba.x - p.x * ba.y);
}

float leaf(vec2 p, float angle, float len, float wide) {
	p = mat2(vec2(cos(angle), -sin(angle)), vec2(sin(angle), cos(angle))) * p;
	float along = clamp(p.x / len, 0.0, 1.0);
	return length(p - vec2(along * len, 0.0)) - wide * sin(along * PI) * 0.9;
}

/// Distance to the thread, in heights of the band. p.y runs from -0.5 to 0.5.
float stitches(vec2 p, float cell) {
	float found = 1.0;
	if (pattern == 3 || pattern > 4) {
		// The band runs from the top down.
		p.y = -p.y;
	}
	if (pattern == 1) {
		float which = floor(p.x / cell);
		vec2 q = vec2(p.x - (which + 0.5) * cell, p.y);
		if (mod(which, 2.0) < 0.5) {
			found = max(length(q) - 0.235, 0.20 - length(q - vec2(0.105, 0.045)));
		} else {
			found = star_shape(q, 0.215);
		}
		vec2 dot_at = vec2(abs(q.x) - cell * 0.5, abs(q.y) - 0.13);
		found = min(found, length(dot_at) - 0.034);
		found = min(found, length(vec2(dot_at.x, q.y)) - 0.050);
	} else if (pattern == 2) {
		float turn = p.x / cell * PI;
		float bend = sin(turn) * 0.15;
		float slope = cos(turn) * 0.15 * PI / cell;
		found = abs(p.y - bend) / sqrt(1.0 + slope * slope) - 0.026;
		float which = floor(p.x / cell);
		float up = mod(which, 2.0) < 0.5 ? 1.0 : -1.0;
		vec2 q = vec2(p.x - (which + 0.5) * cell, p.y * up);
		found = min(found, leaf(q - vec2(-0.10, 0.12), -2.45, 0.30, 0.075));
		found = min(found, leaf(q - vec2(0.02, 0.13), -0.95, 0.27, 0.070));
		found = min(found, length(q - vec2(-0.02, -0.20)) - 0.052);
	} else if (pattern == 3) {
		float x = fract(p.x / cell) * cell - cell * 0.5;
		vec2 q = vec2(x, p.y + 0.10);
		found = abs(length(q) - 0.26) - 0.028;
		found = min(found, abs(length(q) - 0.13) - 0.026);
		found = max(found, -q.y - 0.10);
	} else if (pattern == 5) {
		// A large one in the middle of each repeat, a small one between.
		for (int i = 0; i < 2; i++) {
			float big = i == 0 ? 1.0 : 1.7;
			float x = fract(p.x / cell + 0.5 * float(i)) * cell - cell * 0.5;
			vec2 q = (vec2(x, p.y) - vec2(0.0, i == 0 ? 0.0 : -0.09)) * big;
			float cap = max(length(q * vec2(0.95, 1.15)) - 0.27, -q.y);
			cap = max(cap, 0.045 - length(q - vec2(0.09, 0.09)));
			cap = max(cap, 0.036 - length(q - vec2(-0.08, 0.13)));
			float stem = max(abs(q.x) - 0.055 - 0.05 * smoothstep(0.0, -0.25, q.y), max(q.y + 0.035, -q.y - 0.24));
			found = min(found, min(cap, stem) / big);
		}
	} else if (pattern == 6) {
		float x = fract(p.x / cell) * cell - cell * 0.5;
		vec2 q = vec2(x, p.y - 0.03 * sin(p.x / cell * PI));
		float body = (length((q - vec2(0.05, 0.0)) / vec2(0.29, 0.155)) - 1.0) * 0.155;
		body = max(body, 0.028 - length(q - vec2(0.21, 0.035)));
		float tail = max(abs(q.y) - (-0.17 - q.x) * 0.95, max(-q.x - 0.38, q.x + 0.17));
		found = min(body, tail);
		found = min(found, length(vec2(abs(x) - cell * 0.5, p.y - 0.09)) - 0.045);
		found = min(found, length(vec2(abs(x) - cell * 0.5 + 0.07, p.y + 0.09)) - 0.030);
	} else if (pattern == 7) {
		float which = floor(p.x / cell);
		float up = mod(which, 2.0) < 0.5 ? 1.0 : -1.0;
		vec2 q = vec2(p.x - (which + 0.5) * cell, p.y * up);
		q = mat2(vec2(0.946, -0.325), vec2(0.325, 0.946)) * q;
		float vane = leaf(q - vec2(-0.40, 0.0), 0.0, 0.88, 0.215);
		// The quill, and two places where it has seen weather.
		vane = max(vane, 0.014 - abs(q.y));
		vane = max(vane, 0.020 - abs(q.x - 0.10 - abs(q.y) * 0.8));
		vane = max(vane, 0.016 - abs(q.x + 0.09 - abs(q.y) * 0.8));
		found = min(vane, max(abs(q.y) - 0.020, abs(q.x + 0.45) - 0.10));
	}
	return found;
}

void fragment() {
	float open = COLOR.r;
	vec3 base = mix(depth_color, albedo, smoothstep(0.0, 1.0, open));
	float rough = roughness;
	float metal = 0.0;
	if (pattern == 4) {
		base = mix(base, thread, smoothstep(0.46, 0.54, abs(fract(COLOR.g * 9.0) - 0.5) * 2.0));
	} else if (pattern > 0) {
		vec2 p = vec2(UV.x * repeat_width, UV.y - 0.5);
		float edge = max(fwidth(p.y), 0.004);
		float gold = 1.0 - smoothstep(-edge, edge, stitches(p, repeat_width));
		// A cord along either edge, and a fine line inside it.
		float rim = abs(p.y);
		gold = max(gold, smoothstep(0.435 - edge, 0.435 + edge, rim));
		gold = max(gold, 1.0 - smoothstep(0.012, 0.012 + edge * 1.5, abs(rim - 0.375)));
		// Threads catch the light a little differently each.
		float twist = 0.88 + 0.12 * sin((p.x + p.y) * 95.0) * clamp(1.0 - edge * 22.0, 0.0, 1.0);
		base = mix(base, thread * twist, gold);
		rough = mix(rough, 0.5, gold);
		metal = 0.35 * gold;
	}
	if (pattern != 4) {
		base = mix(base, base * (vec3(0.6) + blush), COLOR.g);
	}
	float wart = smoothstep(0.62, 0.72, trip_noise(local * 34.0));
	ALBEDO = mix(base, mix(TOAD, WART, wart), toad * toad_share);
	ROUGHNESS = mix(rough, 0.55, toad * toad_share);
	METALLIC = metal;
	SPECULAR = 0.3;
	BACKLIGHT = ALBEDO * softness;
	float night = trip_cosmos * night_share;
	if (night > 0.0) {
		vec3 dir = normalize(vec3(local.x * 1.7, 0.75 + local.y * 0.9, local.z * 1.7 + 0.35));
		// The night has an edge that creeps up the robe. Stars by direction of sight, or the cloth would
		// stretch them.
		float up = smoothstep(0.0, 0.25, night * 1.35 - 0.1 - 0.35 * trip_noise(local * 6.0));
		ALBEDO *= 1.0 - up;
		SPECULAR *= 1.0 - up;
		// Up close the clouds have to be smaller, or a sleeve is all one color.
		vec3 drift = (dir + local * 5.0 * (1.0 - night_light)) * 2.3 + vec3(0.0, TIME * 0.02, 0.0);
		float cloud = trip_noise(drift + trip_noise(drift * 1.7 + 4.0) * 1.3) * 0.65 + trip_noise(drift * 4.0 + 9.0) * 0.35;
		vec3 gas = mix(vec3(0.5, 0.12, 0.45), vec3(0.06, 0.38, 0.55), smoothstep(0.3, 0.7, trip_noise(dir * 1.9 + 20.0)));
		vec3 light = vec3(0.015, 0.012, 0.06) + gas * pow(max(smoothstep(0.3, 0.95, cloud), 0.0001), 1.3);
		vec3 sight = normalize(mat3(INV_VIEW_MATRIX) * -VIEW);
		light += vec3(0.9, 0.93, 1.0) * trip_stars(sight, 95.0, 0.965, TIME) * 2.6;
		float rim_light = pow(clamp(1.0 - abs(dot(NORMAL, normalize(VIEW))), 0.0, 1.0), 2.5);
		EMISSION = (light + vec3(0.35, 0.28, 0.85) * rim_light * 0.22 * night_light) * up * night_light;
	}
	if (arriving > 0.0) {
		EMISSION += ARRIVING_LIGHT * arriving * arriving * 1.6;
	}
}
