// Rings where drops fall on water and wet stone. Shared by puddles (materials/surface.gdshaderinc) and by
// river and lake (room/water.gdshader). Gives the slope of the surface (x, y) and how bright the rings are (z).
vec3 rain_rings(vec2 p, float time, float amount) {
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 3; i++) {
		vec2 q = p + vec2(float(i) * 0.37, float(i) * 0.71);
		vec2 cell = floor(q);
		float start = trip_hash(vec3(cell, float(i) + 3.0));
		float beat = time * (0.9 + 0.5 * start) + start * 7.0;
		vec3 lot = vec3(trip_hash(vec3(cell, floor(beat) + 1.0)), trip_hash(vec3(cell, floor(beat) + 23.0)), trip_hash(vec3(cell, floor(beat) + 51.0)));
		if (lot.z > amount) {
			continue;
		}
		float age = fract(beat);
		vec2 off = fract(q) - 0.3 - 0.4 * lot.xy;
		float r = length(off);
		float wave = r - age * 0.30;
		float ring = sin(clamp(wave * 42.0, -PI, PI)) * (1.0 - age) * (1.0 - age) * smoothstep(0.30, 0.22, r);
		sum += vec3(off / max(r, 0.001) * ring, max(ring, 0.0));
	}
	return sum;
}
