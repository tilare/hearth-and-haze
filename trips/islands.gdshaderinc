// The land breaks into islands on Star Tincture. For whatever shaders draw land, trees and river.
// Everything belongs to the seed it is nearest to (a larger weight reaches further); the island of
// the tower and that of the village never move. Seeds, warp and gap are read by dev/isles93.gd, which
// gives the models their anchors and makes the rock below: run it after changing anything here.
/// 0 while the land is whole, 1 when it has come apart. Set by Trips.
global uniform float trip_islands;

const int ISLES = 31;
/// Meters of ground lost on each side of a crack.
const float ISLE_MARGIN = 12.0;
/// East, south, weight, and how far it rises or sinks.
const vec4 ISLE_SEEDS[ISLES] = vec4[](
	vec4(0.0, 0.0, -8.0, 0.0),
	vec4(-46.0, -187.0, 10.0, 0.0),
	vec4(178.0, -190.0, 4.0, 17.0),
	vec4(196.0, -58.0, -4.0, -13.0),
	vec4(224.0, 52.0, 8.0, 12.0),
	vec4(48.0, 268.0, 56.0, -15.0),
	vec4(-154.0, 206.0, 2.0, 16.0),
	vec4(-206.0, 76.0, 4.0, -9.0),
	vec4(-196.0, -78.0, -2.0, 20.0),
	vec4(68.0, -320.0, 0.0, -14.0),
	vec4(-168.0, -318.0, 0.0, 9.0),
	vec4(-338.0, -170.0, 6.0, -16.0),
	vec4(-372.0, 24.0, 8.0, 24.0),
	vec4(-328.0, 212.0, 6.0, -12.0),
	vec4(-150.0, 392.0, 6.0, 26.0),
	vec4(196.0, 420.0, 10.0, 18.0),
	vec4(342.0, 196.0, 8.0, -14.0),
	vec4(388.0, -8.0, 6.0, 26.0),
	vec4(338.0, -172.0, 4.0, -9.0),
	vec4(236.0, -346.0, 6.0, 27.0),
	vec4(-20.0, -476.0, 10.0, 21.0),
	vec4(420.0, -420.0, 0.0, -10.0),
	vec4(590.0, -190.0, 0.0, 34.0),
	vec4(610.0, 110.0, 0.0, -8.0),
	vec4(480.0, 400.0, 0.0, 30.0),
	vec4(20.0, 610.0, 0.0, 10.0),
	vec4(-420.0, 440.0, 0.0, 32.0),
	vec4(-610.0, 150.0, 0.0, 6.0),
	vec4(-590.0, -170.0, 0.0, 36.0),
	vec4(-370.0, -430.0, 0.0, 30.0),
	vec4(170.0, -610.0, 0.0, 40.0));

/// Cracks are not straight.
vec2 isle_warp(vec2 p) {
	return p + vec2(sin(p.y * 0.045 + 1.0), sin(p.x * 0.041 + 2.3)) * 9.0 + vec2(sin(p.y * 0.118 + p.x * 0.05), sin(p.x * 0.131 - p.y * 0.04)) * 4.5;
}

/// Its island, the next one, and how far the crack between them is: grows by about 2 per meter.
vec3 isle_find(vec2 p) {
	vec2 q = isle_warp(p);
	vec3 found = vec3(0.0, 0.0, 9999.0);
	float first = 9999.0;
	float second = 9999.0;
	for (int i = 0; i < ISLES; i++) {
		float off = distance(q, ISLE_SEEDS[i].xy) - ISLE_SEEDS[i].z;
		if (off < first) {
			second = first;
			found.y = found.x;
			first = off;
			found.x = float(i);
		} else if (off < second) {
			second = off;
			found.y = float(i);
		}
	}
	found.z = second - first;
	return found;
}

/// They go one after another.
float isle_amount(float isle) {
	float late = fract(isle * 0.618034) * 0.40;
	return smoothstep(late, late + 0.60, trip_islands);
}

/// How far something at `p` has gone from its place, on that island.
vec3 isle_shift(float isle, vec2 p, float isle_time) {
	int i = int(isle + 0.5);
	if (i < 2) {
		return vec3(0.0);
	}
	vec4 seed_at = ISLE_SEEDS[i];
	float far = length(seed_at.xy);
	vec2 away = seed_at.xy / far * (10.0 + far * 0.045);
	float sway = isle_time * 0.11 + isle * 2.4;
	vec2 lean = vec2(sin(sway), cos(sway * 0.83 + 1.0)) * 0.016 + vec2(sin(isle * 5.1), cos(isle * 3.7)) * 0.035;
	float up = seed_at.w + sin(sway * 1.3) * 2.6 + dot(p - seed_at.xy, lean);
	return vec3(away.x, up, away.y) * isle_amount(isle);
}
