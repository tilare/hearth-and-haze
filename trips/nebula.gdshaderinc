// Smoke on Star Tincture: it is lit from inside like the gas between the stars, and stars are
// being made in it. For the shaders that draw smoke, which have names of their own for everything
// in trips/reality.gdshaderinc.
global uniform float trip_cosmos;

float nebula_hash(vec3 q) {
	q = fract(q * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yxz + 33.33);
	return fract((q.x + q.y) * q.z);
}

/// Color of the gas where it is this dense (0 to 1). `q` is a place in it, about 1 across a cloud;
/// what the smoke was before still shows a little.
vec3 nebula_gas(vec3 q, float dense, vec3 smoke_tint, float passed) {
	float lane = 0.5 + 0.5 * sin(q.x * 2.7 + sin(q.y * 3.1 + passed * 0.13) * 1.4 + q.z * 2.1 + passed * 0.09);
	vec3 gas = mix(vec3(0.95, 0.16, 0.62), vec3(0.08, 0.62, 0.85), smoothstep(0.25, 0.75, lane));
	gas = mix(gas, vec3(0.42, 0.16, 0.95), 0.45 * (0.5 + 0.5 * sin(q.y * 4.3 - q.z * 2.9 + 1.0)));
	gas = mix(gas, vec3(1.0, 0.62, 0.30), smoothstep(0.62, 1.0, dense) * 0.75);
	return gas * mix(vec3(1.0), smoke_tint, 0.35);
}

/// Points of light in it that come and go.
float nebula_stars(vec3 q, float many, float passed) {
	vec3 cell = floor(q * many);
	float chance = nebula_hash(cell);
	if (chance < 0.86) {
		return 0.0;
	}
	vec3 at = cell + 0.3 + 0.4 * vec3(nebula_hash(cell + 7.0), nebula_hash(cell + 13.0), nebula_hash(cell + 29.0));
	float wide = mix(0.10, 0.26, fract(chance * 917.0));
	float life = 0.5 + 0.5 * sin(passed * (0.7 + fract(chance * 331.0)) + chance * 900.0);
	return smoothstep(wide, wide * 0.2, distance(q * many, at)) * life;
}
