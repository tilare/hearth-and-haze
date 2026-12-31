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

/// Where the light of that sky comes from: below the horizon, so that every planet has a night side of its own.
const vec3 PLANET_SUN = vec3(0.597, -0.717, 0.358);
/// Inner and outer edge of the rings, in radii of their planet.
const vec2 PLANET_RINGS = vec2(1.38, 2.25);

/// How dense the rings are, so far from the middle: broad bands, fine grooves and one clear gap.
float planet_rings(float away) {
	float thick = smoothstep(PLANET_RINGS.x, PLANET_RINGS.x + 0.10, away) * smoothstep(PLANET_RINGS.y, PLANET_RINGS.y - 0.04, away);
	thick *= 1.0 - 0.92 * smoothstep(0.055, 0.025, abs(away - 1.93));
	return thick * (0.66 + 0.20 * sin(away * 23.0) + 0.14 * sin(away * 71.0 + 1.0));
}

/// Craters on a ball: how high the ground stands.
float planet_craters(vec3 p) {
	float stands = 0.0;
	float many = 2.6;
	float worth = 1.0;
	for (int i = 0; i < 3; i++) {
		vec3 q = p * many + float(i) * 7.3;
		vec3 pit_cell = floor(q);
		vec3 pit = pit_cell + 0.35 + 0.3 * vec3(trip_hash(pit_cell + 1.0), trip_hash(pit_cell + 5.0), trip_hash(pit_cell + 9.0));
		float size = 0.20 + 0.14 * trip_hash(pit_cell + 13.0);
		float away = distance(q, pit) / size;
		stands += worth * (smoothstep(0.95, 0.45, away) * -0.75 + 0.45 * smoothstep(0.35, 0.0, abs(away - 1.0)));
		many *= 2.1;
		worth *= 0.5;
	}
	return stands;
}

/// How high the ground or the clouds stand, for the shadows they throw on themselves.
float planet_height(vec3 p, int kind) {
	return kind == 2 ? planet_craters(p) * 0.075 : (trip_noise(p * 2.3 + 2.0) * 0.86 + 0.38 * trip_noise(p * 7.0) + 0.16 * trip_noise(p * 19.0)) * 0.10;
}

/// A planet as a real ball that turns around a leaning axis. Kinds: 0 a giant of gas with rings and a companion,
/// 1 a sea with land and clouds, 2 bare rock with craters. Returns color and cover.
vec4 trip_planet(vec3 dir, vec3 where, float size, int kind, float passed) {
	where = normalize(where);
	// The orbit of the companion reaches 35 degrees to each side of the giant.
	if (dot(dir, where) < 0.70) {
		return vec4(0.0);
	}
	vec3 its_side = normalize(cross(where, vec3(0.3, 0.2, 1.0)));
	vec3 its_top = cross(its_side, where);
	// Across, up, and toward whoever looks. The ball has a radius of 1.
	vec2 its_face = vec2(dot(dir, its_side), dot(dir, its_top)) / size;
	float its_reach = length(its_face);
	if (its_reach > (kind == 0 ? 3.3 : 1.6)) {
		return vec4(0.0);
	}
	vec3 its_sun = vec3(dot(PLANET_SUN, its_side), dot(PLANET_SUN, its_top), -dot(PLANET_SUN, where));
	vec3 its_axis = normalize(kind == 0 ? vec3(0.42, 0.80, 0.40) : kind == 1 ? vec3(-0.35, 0.85, 0.38) : vec3(0.2, 0.9, -0.3));
	vec3 its_first = normalize(cross(its_axis, vec3(0.0, 0.0, 1.0)));
	vec3 its_second = cross(its_axis, its_first);
	float its_soft = 0.0011 / size;
	float its_disc = smoothstep(1.0 + its_soft, 1.0 - its_soft, its_reach);
	vec3 its_air = kind == 0 ? vec3(1.0, 0.62, 0.42) : kind == 1 ? vec3(0.30, 0.80, 1.0) : vec3(0.0);
	vec4 its_result = vec4(0.0);
	// The companion of the giant circles in the plane of the rings.
	float round_it = passed * 0.045 + 0.9;
	vec3 its_companion = (its_first * cos(round_it) + its_second * sin(round_it)) * 2.75;

	if (its_reach < 1.0 + its_soft) {
		vec3 n = vec3(its_face, sqrt(max(1.0 - its_reach * its_reach, 0.0)));
		float its_turn = passed * (kind == 0 ? 0.060 : 0.040);
		vec2 flat_place = mat2(vec2(cos(its_turn), sin(its_turn)), vec2(-sin(its_turn), cos(its_turn))) * vec2(dot(n, its_first), dot(n, its_second));
		vec3 p = vec3(flat_place, dot(n, its_axis));
		vec3 its_color;
		vec3 its_bent = n;
		if (kind == 0) {
			// Bands that flow past each other, and a storm between two of them.
			vec3 its_storm = p - normalize(vec3(0.75, 0.55, -0.34));
			float its_eye = length(its_storm * vec3(1.0, 1.0, 1.9));
			float its_curl = trip_noise(p * vec3(3.0, 3.0, 9.0) + 4.0) - 0.5 + 0.5 * (trip_noise(p * vec3(8.0, 8.0, 22.0)) - 0.5);
			float its_lat = p.z + 0.085 * its_curl + 0.09 * smoothstep(0.55, 0.15, its_eye) * sign(its_storm.z);
			float its_broad = 0.5 + 0.5 * sin(its_lat * 15.0);
			float its_fine = trip_noise(vec3(p.xy * 1.6, its_lat * 31.0));
			its_color = mix(vec3(0.42, 0.13, 0.17), vec3(0.95, 0.62, 0.34), smoothstep(0.15, 0.85, its_broad * 0.75 + its_fine * 0.35));
			its_color = mix(its_color, vec3(1.0, 0.84, 0.62), smoothstep(0.55, 0.95, 0.5 + 0.5 * sin(its_lat * 9.0 + 2.0)) * 0.65);
			its_color = mix(its_color, vec3(0.38, 0.20, 0.42), smoothstep(0.62, 0.95, abs(p.z)) * 0.75);
			its_color *= 0.80 + 0.40 * its_fine;
			its_color = mix(its_color, vec3(0.80, 0.22, 0.12) * (0.8 + 0.4 * sin(its_eye * 34.0)), smoothstep(0.34, 0.24, its_eye) * 0.85);
			its_color = mix(its_color, vec3(1.0, 0.80, 0.60), smoothstep(0.05, 0.0, abs(its_eye - 0.33)) * 0.5);
		} else {
			float here = planet_height(p, kind);
			const float STEP = 0.02;
			vec3 its_slope = (vec3(planet_height(p + vec3(STEP, 0.0, 0.0), kind), planet_height(p + vec3(0.0, STEP, 0.0), kind), planet_height(p + vec3(0.0, 0.0, STEP), kind)) - here) / STEP;
			// Back from the ground that turns to the view.
			vec2 back = its_slope.xy * mat2(vec2(cos(its_turn), sin(its_turn)), vec2(-sin(its_turn), cos(its_turn)));
			its_slope = its_first * back.x + its_second * back.y + its_axis * its_slope.z;
			its_slope -= n * dot(its_slope, n);
			if (kind == 1) {
				float its_land = smoothstep(0.070, 0.077, here);
				vec3 its_ground = mix(vec3(0.20, 0.42, 0.24), vec3(0.62, 0.52, 0.30), smoothstep(0.080, 0.105, here));
				its_color = mix(mix(vec3(0.02, 0.16, 0.30), vec3(0.06, 0.48, 0.55), smoothstep(0.045, 0.074, here)), its_ground, its_land);
				its_color = mix(its_color, vec3(0.92, 0.97, 1.0), smoothstep(0.80, 0.88, abs(p.z) + 0.10 * trip_noise(p * 7.0)));
				its_bent = normalize(n - its_slope * its_land * 0.55);
				// Clouds, blown along and curled up.
				vec3 q = p * vec3(3.4, 3.4, 7.5) + vec3(passed * 0.02, 0.0, 3.0);
				float its_cloud = smoothstep(0.54, 0.80, trip_noise(q + 1.6 * trip_noise(q * 0.9 + 5.0)) * 0.72 + trip_noise(q * 3.7) * 0.28);
				its_color = mix(its_color, vec3(0.95, 0.97, 1.0), its_cloud * 0.88);
				its_bent = normalize(mix(its_bent, n, its_cloud));
				vec3 its_shine = normalize(its_sun + vec3(0.0, 0.0, 1.0));
				its_color += vec3(1.0, 0.9, 0.7) * pow(max(dot(n, its_shine), 0.0), 50.0) * (1.0 - its_land) * (1.0 - its_cloud) * 0.8;
			} else {
				its_color = mix(vec3(0.50, 0.43, 0.52), vec3(0.93, 0.86, 0.78), smoothstep(0.30, 0.70, trip_noise(p * 2.2 + 8.0)));
				its_color *= 0.85 + 2.2 * here;
				its_bent = normalize(n - its_slope * 1.0);
			}
		}
		float its_day = smoothstep(-0.10, 0.75, dot(its_bent, its_sun)) * smoothstep(-0.22, 0.12, dot(n, its_sun));
		if (kind == 0) {
			// The shadow of the rings on the ball, and that of the companion.
			float ahead = -dot(n, its_axis) / dot(its_sun, its_axis);
			if (ahead > 0.0) {
				its_day *= 1.0 - 0.78 * planet_rings(length(n + its_sun * ahead));
			}
			vec3 off = its_companion - n;
			float toward = dot(off, its_sun);
			its_day *= toward > 0.0 ? smoothstep(0.09, 0.15, length(off - its_sun * toward)) * 0.9 + 0.1 : 1.0;
		}
		// Darker where it bends away, warm where day ends, never quite black at night.
		float bends = 1.0 - n.z;
		vec3 its_shade = mix(vec3(0.040, 0.034, 0.105), mix(vec3(0.85, 0.42, 0.28), vec3(0.88), smoothstep(0.05, 0.55, its_day)), its_day);
		its_color *= its_shade * (1.0 - 0.45 * bends * bends);
		its_color += its_air * pow(bends, 2.6) * (0.05 + 0.42 * smoothstep(-0.25, 0.6, dot(n, its_sun)));
		its_result = vec4(its_color, its_disc);
	}
	// Air around it, on the side of the sun.
	float its_glow = exp(-max(its_reach - 1.0, 0.0) * 13.0) * smoothstep(-0.5, 0.9, dot(its_face / max(its_reach, 0.001), its_sun.xy)) * 0.30 * (1.0 - its_disc);
	its_result.rgb = mix(its_air, its_result.rgb, its_result.a);
	its_result.a = max(its_result.a, kind == 2 ? 0.0 : its_glow);

	if (kind == 0) {
		// A slanting sheet through the middle: where this line of sight meets it.
		vec3 its_spot = vec3(its_face, -(its_face.x * its_axis.x + its_face.y * its_axis.y) / its_axis.z);
		float away = length(its_spot);
		float thick = planet_rings(away);
		if (thick > 0.0) {
			// The near half passes in front, the shadow of the ball falls across the far one.
			float seen_ring = thick * (its_spot.z > 0.0 ? 1.0 : 1.0 - its_disc);
			float along = dot(its_spot, its_sun);
			float its_dark = along < 0.0 ? smoothstep(1.03, 0.96, length(its_spot - its_sun * along)) : 0.0;
			vec3 its_ice = mix(vec3(0.80, 0.55, 0.46), vec3(0.88, 0.76, 0.62), 0.5 + 0.5 * sin(away * 11.0)) * mix(1.0, 0.07, its_dark);
			its_result.rgb = mix(its_result.rgb, its_ice, seen_ring * 0.92);
			its_result.a = max(its_result.a, seen_ring * 0.92);
		}
		vec2 off_ball = (its_face - its_companion.xy) / 0.115;
		float ball = length(off_ball);
		float seen_ball = smoothstep(1.0 + its_soft * 8.0, 1.0 - its_soft * 8.0, ball) * (its_companion.z > 0.0 ? 1.0 : 1.0 - its_disc);
		if (seen_ball > 0.0) {
			vec3 m = vec3(off_ball, sqrt(max(1.0 - ball * ball, 0.0)));
			vec3 its_rock = vec3(0.66, 0.74, 0.86) * (0.75 + 0.5 * trip_noise(m * 3.0)) * mix(0.05, 1.05, smoothstep(-0.10, 0.7, dot(m, its_sun)));
			its_result.rgb = mix(its_result.rgb, its_rock, seen_ball);
			its_result.a = max(its_result.a, seen_ball);
		}
	}
	return its_result;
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
	vec4 giant = trip_planet(dir, vec3(0.45, 0.85, -0.35), 0.20, 0, passed);
	color = mix(color, giant.rgb, giant.a);
	vec4 small = trip_planet(dir, vec3(-0.62, 0.62, 0.35), 0.095, 1, passed);
	color = mix(color, small.rgb, small.a);
	vec4 lune = trip_planet(dir, vec3(0.1, 0.8, 0.62), 0.050, 2, passed);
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
