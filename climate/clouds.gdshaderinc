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

/// Density of the clouds in this direction. They show where it rises above the edge.
float cloud_shape(vec3 dir, float drift) {
	vec2 p = dir.xz / (dir.y + 0.16) * 0.9 + vec2(drift, drift * 0.2);
	return fbm(p + vec2(0.0, fbm(p * 0.7) * 0.8));
}

float cloud_edge(float scattered, float covered) {
	return mix(0.78, 0.0, max(scattered * 0.62, covered));
}
