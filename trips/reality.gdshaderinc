// What trips do to solid surfaces. Set by the Trips autoload and TripRipples.
global uniform float trip_cosmos;
global uniform float trip_breathing;
global uniform float trip_geometry;
global uniform float trip_flow;
global uniform float trip_ripples;
/// A ring of light around a footstep or a note: center x, center z, radius, strength.
global uniform vec4 trip_ripple;

/// How far roof and sky have opened. The same as Trips.opened().
#define TRIP_OPENED min(trip_cosmos / 0.8, 1.0)

/// Just outside the inner wall and the roof boards.
const float ROOM_RADIUS = 5.8;

float trip_hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float trip_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 near = vec4(trip_hash(i), trip_hash(i + vec3(1, 0, 0)), trip_hash(i + vec3(0, 1, 0)), trip_hash(i + vec3(1, 1, 0)));
	vec4 far = vec4(trip_hash(i + vec3(0, 0, 1)), trip_hash(i + vec3(1, 0, 1)), trip_hash(i + vec3(0, 1, 1)), trip_hash(i + vec3(1, 1, 1)));
	vec4 mixed = mix(near, far, f.z);
	return mix(mix(mixed.x, mixed.y, f.x), mix(mixed.z, mixed.w, f.x), f.y);
}

/// Jewel tones that run into each other: amber, rose, violet, teal.
vec3 trip_palette(float t) {
	return vec3(0.56, 0.42, 0.55) + vec3(0.44, 0.34, 0.42) * cos(TAU * (t + vec3(0.02, 0.42, 0.62)));
}

/// How far the walls push into the room, as the whole tower breathes.
vec3 trip_breath(vec3 place, float passed) {
	float radius = max(length(place.xz), 0.001);
	float wall = smoothstep(4.6, 5.4, radius) * (1.0 - smoothstep(6.0, 6.6, radius));
	return vec3(-place.x, 0.0, -place.z) / radius * wall * trip_breathing * 0.055 * sin(passed * 0.9);
}

float trip_stars(vec3 dir, float scale, float rarity, float passed) {
	vec3 p = dir * scale;
	vec3 cell = floor(p);
	float seed = trip_hash(cell);
	if (seed < rarity) {
		return 0.0;
	}
	vec3 center = cell + 0.3 + 0.4 * vec3(trip_hash(cell + 7.0), trip_hash(cell + 13.0), trip_hash(cell + 29.0));
	float size = mix(0.07, 0.24, fract(seed * 917.0));
	float twinkle = 0.75 + 0.25 * sin(passed * (0.6 + fract(seed * 331.0)) + seed * 900.0);
	return smoothstep(size, size * 0.25, distance(p, center)) * twinkle * (0.5 + size * 7.0);
}

/// A planet as a flat disc with bands and a lit side. Returns color and cover.
vec4 trip_planet(vec3 dir, vec3 where, float size, vec3 dark, vec3 light, float ring) {
	where = normalize(where);
	if (dot(dir, where) < 0.7) {
		return vec4(0.0);
	}
	vec3 side = normalize(cross(where, vec3(0.3, 0.2, 1.0)));
	vec2 face = vec2(dot(dir, side), dot(dir, cross(side, where))) / size;
	float disc = smoothstep(1.0, 0.985, length(face));
	float band = floor((face.y + 0.12 * sin(face.x * 3.0)) * 5.0 + 5.0);
	vec3 color = mix(dark, light, fract(band * 0.37)) * mix(0.10, 1.35, smoothstep(-0.55, 0.75, dot(face, vec2(0.75, 0.5))));
	vec4 result = vec4(color, disc);
	if (ring > 0.0) {
		vec2 flat_face = vec2(face.x * 0.94 + face.y * 0.34, (face.y * 0.94 - face.x * 0.34) * 4.2);
		float out_there = length(flat_face);
		float shown = smoothstep(1.35, 1.4, out_there) * smoothstep(2.2, 2.12, out_there) * (0.45 + 0.55 * step(0.3, fract(out_there * 5.5)));
		// The near half passes in front.
		shown *= max(step(flat_face.y, 0.0), 1.0 - disc);
		result = mix(result, vec4(light * 0.9, 1.0), shown * ring);
	}
	return result;
}

/// The night behind the ceiling, in one direction. It turns slowly.
vec3 trip_cosmos_light(vec3 dir, float passed) {
	float turn = passed * 0.022;
	vec3 axis = normalize(vec3(0.25, 1.0, 0.15));
	dir = dir * cos(turn) + cross(axis, dir) * sin(turn) + axis * dot(axis, dir) * (1.0 - cos(turn));
	vec3 drift = dir * 2.3;
	float cloud = trip_noise(drift + trip_noise(drift * 1.7 + 4.0) * 1.3) * 0.6 + trip_noise(drift * 3.9 + 9.0) * 0.28 + trip_noise(drift * 9.0) * 0.12;
	float lane = trip_noise(dir * 1.3 + 20.0);
	vec3 color = mix(vec3(0.010, 0.008, 0.035), vec3(0.05, 0.02, 0.10), lane);
	vec3 gas = mix(vec3(0.55, 0.12, 0.42), vec3(0.06, 0.45, 0.55), smoothstep(0.35, 0.65, lane));
	color += gas * pow(smoothstep(0.42, 0.95, cloud), 1.4) * 0.95;
	color += vec3(1.0, 0.62, 0.3) * pow(smoothstep(0.62, 0.95, cloud), 2.0) * 0.8;
	color += vec3(0.9, 0.93, 1.0) * trip_stars(dir, 46.0, 0.982, passed) * 1.6;
	color += vec3(1.0, 0.85, 0.7) * trip_stars(dir, 90.0, 0.980, passed) * 0.8;
	vec4 giant = trip_planet(dir, vec3(0.45, 0.85, -0.35), 0.20, vec3(0.30, 0.10, 0.28), vec3(1.0, 0.62, 0.34), 1.0);
	color = mix(color, giant.rgb, giant.a);
	vec4 small = trip_planet(dir, vec3(-0.62, 0.62, 0.35), 0.075, vec3(0.03, 0.22, 0.28), vec3(0.35, 0.95, 0.88), 0.0);
	color = mix(color, small.rgb, small.a);
	vec4 lune = trip_planet(dir, vec3(0.1, 0.8, 0.62), 0.035, vec3(0.4, 0.36, 0.45), vec3(0.95, 0.9, 0.85), 0.0);
	return mix(color, lune.rgb, lune.a);
}

/// Where the river was: a band of stars that flows. `place` is on the ground, `along` its way there.
vec3 trip_milky_way(vec3 place, float passed) {
	vec3 p = vec3(place.x, 0.0, place.z);
	vec3 flow = vec3(passed * 0.9, 0.0, passed * 1.3);
	float curd = trip_noise((p - flow) * 0.055) * 0.6 + trip_noise((p - flow * 1.4) * 0.17 + 7.0) * 0.4;
	float lane = smoothstep(0.42, 0.62, trip_noise((p - flow * 0.6) * 0.031 + 20.0));
	vec3 color = mix(vec3(0.035, 0.03, 0.16), vec3(0.34, 0.24, 0.72), smoothstep(0.34, 0.75, curd));
	color += vec3(1.0, 0.45, 0.70) * smoothstep(0.52, 0.80, curd) * 0.45;
	color *= 1.0 - 0.55 * lane;
	for (int i = 0; i < 2; i++) {
		float many = i == 0 ? 0.42 : 1.05;
		vec3 q = (p - flow * (0.8 + 0.4 * float(i))) * many;
		vec3 cell = floor(q);
		float chance = trip_hash(cell + 3.0);
		vec2 at = 0.3 + 0.4 * vec2(trip_hash(cell + 7.0), trip_hash(cell + 13.0));
		float near = distance(fract(q.xz), at);
		color += vec3(0.95, 0.95, 1.0) * smoothstep(0.20, 0.03, near) * step(0.55, chance) * (0.6 + 0.4 * sin(passed * (1.0 + chance) + chance * 80.0)) * (i == 0 ? 2.6 : 1.3);
	}
	return color;
}

float trip_hexagon(vec2 p) {
	p = abs(p);
	return max(p.x * 0.866 + p.y * 0.5, p.y);
}

/// Nested hexagons that crawl over the stone.
vec3 trip_lattice(vec3 place, float passed) {
	// Twenty-two cells around the room, so that the pattern meets itself.
	vec2 p = vec2(atan(place.z, place.x) / TAU * 22.0, place.y * 0.64 + passed * 0.035);
	vec2 whole = p;
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 3; i++) {
		p = fract(p) - 0.5;
		float turn = passed * (0.05 + 0.03 * float(i)) * (i == 1 ? -1.0 : 1.0);
		vec2 q = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
		float away = trip_hexagon(q);
		float line = abs(sin(away * 13.0 - passed * 0.55)) / 13.0;
		vec3 color = trip_palette(away * 0.9 + float(i) * 0.31 + whole.y * 0.12 + passed * 0.045);
		sum += color * pow(0.0075 / max(line, 0.004), 1.25) * smoothstep(0.62, 0.35, away) * (1.0 - 0.25 * float(i));
		p = p * 2.0 + 0.5;
	}
	return min(sum, vec3(1.6));
}

vec3 trip_ring(vec4 ring, vec3 place) {
	float off = abs(distance(place, vec3(ring.x, 0.5, ring.y)) - ring.z);
	float band = smoothstep(0.17, 0.0, off) + 0.35 * smoothstep(0.10, 0.0, abs(off - 0.24));
	return trip_palette(ring.z * 0.16 + ring.x * 0.1) * band * ring.w;
}

vec3 trip_rings(vec3 place) {
	return trip_ring(trip_ripple, place) * 0.6;
}
