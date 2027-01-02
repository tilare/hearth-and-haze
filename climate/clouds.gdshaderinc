// Noise and cloud cover, shared by the sky and by the stars that hide behind it.

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.52 + noise(p * 2.1 + 5.0) * 0.28 + noise(p * 4.3 + 9.0) * 0.14 + noise(p * 8.7) * 0.06;
}

/// Round heads, one beside the other: 1 in the middle of each.
float puffs(vec2 p) {
	vec2 cell = floor(p);
	float near = 1.0;
	for (int i = 0; i < 9; i++) {
		vec2 at = cell + vec2(float(i % 3) - 1.0, float(i / 3) - 1.0);
		vec2 lot = vec2(hash(at), hash(at + 31.0));
		vec2 off = p - at - 0.15 - 0.7 * lot;
		near = min(near, dot(off, off) * (0.75 + 0.9 * lot.y));
	}
	return 1.0 - sqrt(near);
}

vec2 cloud_place(vec3 dir, float drift) {
	return dir.xz / (dir.y + 0.16) * 0.9 + vec2(drift, drift * 0.2);
}

/// How thick the clouds are over a place: wide fields, with round heads at their edges.
float cloud_at(vec2 p) {
	float field = noise(p) * 0.52 + noise(p * 2.1 + 5.0 + noise(p * 0.7) * 1.5) * 0.28 + 0.10;
	return field + (puffs(p * 3.4 + 2.0) - 0.45) * 0.20 + (puffs(p * 8.0) - 0.45) * 0.07;
}

/// Density of the clouds in this direction. They show where it rises above the edge.
float cloud_shape(vec3 dir, float drift) {
	return cloud_at(cloud_place(dir, drift));
}

float cloud_edge(float scattered, float covered) {
	return mix(0.78, 0.0, max(scattered * 0.62, covered));
}

/// Great heaps of cloud that stand over the mountains in fair weather and move along with the day.
/// x and y: which way the cloud turns there, z: how high in the heap, alpha: how solid. `much` is how many.
vec4 cloud_heaps(vec3 dir, float drift, float much) {
	const float ROUND = 9.0;
	float across = atan(dir.x, -dir.z) / TAU * ROUND + drift * 0.25;
	float height = dir.y / length(dir.xz) * ROUND / TAU;
	vec2 there = vec2(across, height);
	// Every edge is made of smaller heads, and those of smaller ones.
	float curls = (puffs(there * 9.0 + 3.0) - 0.45) * 0.55 + (puffs(there * 21.0 + 7.0) - 0.45) * 0.30;
	float sum = 0.0;
	vec2 turned = vec2(0.0);
	float high = 0.0;
	for (int i = -1; i <= 1; i++) {
		float at = floor(across) + float(i);
		float lot = mod(at, ROUND);
		float size = smoothstep(0.80 - much * 1.7, 1.30 - much * 1.7, hash(vec2(lot, 71.0)));
		if (size <= 0.0) {
			continue;
		}
		float broad = 0.62 + 0.38 * size;
		vec2 p = vec2(across - at - 0.3 - 0.4 * hash(vec2(lot, 17.0)), height - 0.16) / broad;
		for (int k = 0; k < 9; k++) {
			// Five along the foot, three on those, one on top.
			float row = k < 5 ? 0.0 : (k < 8 ? 1.0 : 2.0);
			float place = k < 5 ? float(k) - 2.0 : (k < 8 ? float(k) - 6.0 : 0.0);
			vec2 mine = vec2(hash(vec2(lot, float(k) + 3.0)), hash(vec2(lot, float(k) + 40.0)));
			vec2 middle = vec2(place * 0.155 + (mine.x - 0.5) * 0.13 + row * (hash(vec2(lot, 5.0)) - 0.5) * 0.16, row * 0.135 + (mine.y - 0.5) * 0.07);
			float wide = (0.165 - 0.022 * row - 0.018 * abs(place) * (1.0 - row * 0.5)) * (0.85 + 0.35 * mine.y);
			vec2 off = (p - middle) / wide;
			float weight = exp(-dot(off, off) * 1.5) * size;
			sum += weight;
			turned += off * weight;
			high += p.y * weight;
		}
	}
	if (sum < 0.02) {
		return vec4(0.0);
	}
	float body = sum + curls * 0.42 * smoothstep(1.6, 0.3, sum);
	return vec4(turned / sum + vec2(0.0, curls * 0.9), clamp(high / sum * 2.6, 0.0, 1.0), smoothstep(0.24, 0.36, body));
}

/// A thunderstorm (climate/storm.gd): how far its front has come and how far the clear sky behind it, both in radians
/// from the northern horizon over the zenith; how far the cloud over the mountains has grown; how much there is of it all.
global uniform vec4 storm_sky;
/// Where that cloud stands, as in climate/storm.gd.
const float STORM_COMPASS = 0.30;

/// How far over the sky a direction lies on the way of the storm, a little ragged. All fronts are bows from west to east.
float storm_along(vec3 dir, float drift) {
	float along = atan(max(dir.y, 0.0), -dir.z);
	vec2 p = dir.xz / (abs(dir.y) + 0.30);
	return along + 0.22 * dir.x * dir.x + (noise(p * 1.3 + drift * 3.0) - 0.5) * 0.07 + (noise(p * 4.1 - drift * 5.0) - 0.5) * 0.045;
}

/// How much of the sky is overcast there, where `covered` is how much it would be without a storm.
float storm_cover(vec3 dir, float drift, float covered) {
	if (storm_sky.w <= 0.0) {
		return covered;
	}
	float along = storm_along(dir, drift);
	return mix(covered, smoothstep(storm_sky.x, storm_sky.x - 0.05, along) * smoothstep(storm_sky.y - 0.10, storm_sky.y + 0.22, along + step(storm_sky.y, 0.001)), storm_sky.w);
}

/// The cloud itself: a tower of heads that boils up and spreads into an anvil. x: how much of it faces `light` (a way on
/// the picture, to the right and up), y: how far up in it, alpha: how solid. Measured on a flat picture to the north, so
/// that the anvil stays level.
vec4 storm_tower(vec3 dir, float age, vec2 light) {
	float grown = storm_sky.z;
	if (grown <= 0.0 || -dir.z < 0.30 || dir.y < 0.0) {
		return vec4(0.0);
	}
	vec2 p = (vec2(dir.x, dir.y) / -dir.z - vec2(tan(STORM_COMPASS), 0.0)) / 1.32;
	float top = mix(0.16, 0.74, grown);
	if (p.y > top + 0.10 || p.x > 1.35 || p.x < -0.95) {
		return vec4(0.0);
	}
	// Heads roll upward in it, slowly, and no row of them is straight.
	vec2 rolls = vec2(0.0, age * 0.004);
	vec2 bent = p - rolls + vec2(noise(p * 5.0 - rolls * 4.0), noise(p * 5.0 + 9.0)) * 0.08;
	vec2 step_to = light * 0.030;
	float heads = puffs(bent * 4.6 + 3.0) - 0.5;
	float small = puffs(bent * 11.0 + 11.0) - 0.5;
	float tiny = puffs(bent * 27.0) - 0.5;
	float slope = (heads + 0.5 - puffs((bent + step_to) * 4.6 + 3.0)) * 2.6 + (small + 0.5 - puffs((bent + step_to * 0.5) * 11.0 + 11.0)) * 1.3 + (tiny + 0.5 - puffs((bent + step_to * 0.22) * 27.0)) * 0.8;
	float high = p.y / top;
	float body = mix(0.40, 0.22, smoothstep(0.10, 0.70, high)) * mix(0.70, 1.0, grown) - abs(p.x + 0.05 * sin(p.y * 7.0 + 1.0));
	// Lower towers lean against it.
	body = max(body, 0.19 - length(vec2(p.x + 0.36, p.y - top * 0.34)));
	body = max(body, 0.17 - length(vec2(p.x - 0.35, p.y - top * 0.28)));
	body = max(body, 0.14 - length(vec2(p.x - 0.60, p.y - top * 0.14)));
	body = min(body, top - 0.02 - p.y) + heads * 0.12 + small * 0.05 + tiny * 0.018;
	// The anvil: level on top, drawn out to the right, its underside sloping back to the tower.
	float spreads = smoothstep(0.60, 1.0, grown);
	float reach = abs(p.x) / mix(0.20, p.x > 0.0 ? 1.22 : 0.66, spreads);
	float streaks = (noise(vec2(p.x * 5.0, p.y * 38.0)) - 0.5) * 0.030 + (noise(vec2(p.x * 13.0, p.y * 80.0)) - 0.5) * 0.014;
	float thick = mix(0.26, 0.035, smoothstep(0.0, 0.9, reach));
	float anvil = min(min(top + 0.02 - p.y, p.y - top + thick) + streaks + small * 0.018, (1.0 - reach) * 0.16 + streaks);
	float in_anvil = smoothstep(0.0, 0.05, anvil) * spreads;
	float solid = max(smoothstep(0.0, 0.016, body), in_anvil * 0.94);
	// The whole tower is round as well, and darker toward its foot and under the anvil.
	float round_whole = dot(vec2(p.x * 2.2, high * 0.9 - 0.45), light);
	float faces = slope + heads * 0.35 + round_whole * 0.8 - 0.35 * spreads * smoothstep(0.62, 0.80, high) * smoothstep(0.97, 0.85, high);
	float level = smoothstep(top - thick, top, p.y) * 1.3 - 0.55 + streaks * 12.0;
	return vec4(mix(faces, level, in_anvil * smoothstep(0.07, -0.02, body)), clamp(high, 0.0, 1.0), 0.0, solid);
}

/// The shelf of cloud at its front. x: how deep under its edge, from 0, y: light on it, alpha: how solid. `behind` is
/// how far the front has already passed there.
vec3 storm_shelf(float behind, vec3 dir, float drift) {
	float size = 0.16 + 0.24 * smoothstep(0.1, 0.7, storm_sky.x);
	float deep = behind / size;
	float light = 0.0;
	float solid = 0.0;
	// Mostly by compass, or the heads near the horizon would all point at whoever looks.
	vec2 p = dir.xz / (dir.y + 0.9) * 1.9;
	for (int i = 0; i < 4; i++) {
		// Layer under layer, each torn in its own way, each with light along its edge and dark below.
		float row = float(i);
		vec2 along = p * (1.5 + row * 0.5) + vec2(drift * (5.0 + row * 3.0), row * 7.3);
		float torn = (noise(along) - 0.5) * 0.42 + (noise(along * 3.1) - 0.5) * 0.20;
		float edge = deep - row * 0.30 - torn * (0.35 + row * 0.25) + (puffs(along * 3.7) - 0.5) * 0.24 + (puffs(along * 9.0) - 0.5) * 0.08;
		float covers = smoothstep(0.0, 0.05 + row * 0.02, edge);
		light = mix(light, exp(-max(edge, 0.0) * 5.0) * (1.0 - row * 0.17), covers);
		solid = max(solid, covers);
	}
	return vec3(deep, light, solid);
}
