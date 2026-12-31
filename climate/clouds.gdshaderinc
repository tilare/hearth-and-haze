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
