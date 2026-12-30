// What Wisecaps do to surfaces: they swell, drift and grow patterns, and moss. Included by the shaders that
// trips/living_room.gd puts on the shared materials for as long as the trip lasts, and by those that are
// always there (rug, threads, plants). Needs trips/reality.gdshaderinc before it.

/// How alive surfaces are, with the waves of the trip, and how far the room has gone back to forest, without them.
global uniform float trip_alive;
global uniform float trip_grove;
/// The edges between things melt: all of them share one pattern.
global uniform float trip_union;
/// Music, as MusicPulse hears it.
global uniform float trip_pulse;
/// Where the eyes have rested for a while, and how much that shows.
global uniform vec4 trip_stare;
/// Feet and size of the player.
global uniform vec4 trip_walker;

/// The neighbor's house reaches into the wall there. It stays as it is, and so does the club.
const vec3 LIVING_HOUSE = vec3(-5.62, 0.2, -0.69);
const float LIVING_HOUSE_SIZE = 0.62;
const float LIVING_REACH = 13.0;

/// Whether a place takes part: tower, balcony and terrace, but nothing that is held before the eyes.
float living_here(vec3 place, vec3 eyes) {
	float held = smoothstep(0.34, 0.80, distance(place, eyes) / max(trip_walker.w, 0.05));
	float house = smoothstep(LIVING_HOUSE_SIZE, LIVING_HOUSE_SIZE + 0.08, distance(place, LIVING_HOUSE));
	return held * house * smoothstep(-2.6, -1.6, place.y) * (1.0 - smoothstep(LIVING_REACH - 3.0, LIVING_REACH, length(place.xz)));
}

/// The whole room swells: walls and ceiling in and out, the floor like slow water. A field that depends only
/// on the place, so whatever stands or hangs somewhere goes along.
vec3 living_swell(vec3 place, float passed) {
	float radius = max(length(place.xz), 0.001);
	float angle = atan(place.z, place.x);
	float wall = smoothstep(4.4, 5.4, radius) * (1.0 - smoothstep(6.0, 6.8, radius));
	float slow = sin(passed * 0.55 + angle * 3.0 + place.y * 1.1) * 0.6 + sin(passed * 0.37 - angle * 5.0 + place.y * 0.8) * 0.4;
	float floor_wave = sin(place.x * 1.5 + passed * 0.60) * 0.5 + sin(place.z * 1.8 - passed * 0.47 + place.x * 0.7) * 0.5;
	vec3 shift = vec3(-place.x, 0.0, -place.z) / radius * wall * slow * 0.042;
	shift.y += floor_wave * 0.011 * (1.0 - smoothstep(5.3, 5.8, radius)) + smoothstep(3.0, 4.6, place.y) * slow * 0.035;
	return shift;
}

/// Where a grain is looked up, so that it flows like slow water.
vec3 living_drift(vec3 p, float much, float passed) {
	vec3 q = p * 5.0;
	return p + much * 0.030 * vec3(
			sin(q.y * 1.7 + passed * 0.50) + sin(q.z * 1.1 - passed * 0.31),
			sin(q.z * 1.5 - passed * 0.43) + sin(q.x * 1.3 + passed * 0.27),
			sin(q.x * 1.9 + passed * 0.37) + sin(q.y * 1.2 - passed * 0.35));
}

/// Gold, moss, teal and rose, as things look in a forest with the sun coming in.
vec3 living_palette(float t) {
	return vec3(0.52, 0.47, 0.34) + vec3(0.42, 0.30, 0.27) * cos(TAU * (t + vec3(0.00, 0.17, 0.52)));
}

/// Fronds that unfold out of each other, with the rings of a tree between them. Two fields in space that run
/// across each other, so it has no seams on anything: one says which frond, the other how far along it.
/// Returns the color of a place, as a share of the palette, and how much of a line is there.
vec2 living_curls(vec3 p, float passed) {
	vec3 q = p * 2.5;
	float t = passed * 0.13;
	q += 0.60 * sin(q.yzx * 1.35 + vec3(t, 1.3 - t, 2.1 + t));
	q += 0.38 * sin(q.zxy * 2.30 - vec3(t * 1.4, 0.4, t * 0.9));
	q += 0.17 * sin(q.yzx * 4.30 + vec3(1.0, t * 1.9, 2.0 - t));
	vec3 one = sin(q);
	vec3 other = cos(q);
	float high = dot(one, other.yzx);
	float along = dot(other, one.zxy) + 0.35 * (q.x + q.y - q.z);
	// Which band, how far from its middle, always wandering outward.
	float band = high * 3.0 - passed * 0.045;
	float off = abs(fract(band) - 0.5) * 2.0;
	float rib = 1.0 - smoothstep(0.0, 0.16, off);
	// Leaflets on both sides, leaning along it, shorter toward its edge.
	float leaflet = abs(sin(along * 13.0 - off * 3.6 + passed * 0.22));
	float barbs = (1.0 - smoothstep(0.10, 0.55, leaflet)) * smoothstep(0.86, 0.60, off) * smoothstep(0.05, 0.2, off);
	// Rings where one frond ends and the next begins.
	float rings = (1.0 - smoothstep(0.0, 0.5, abs(sin(high * 34.0 - passed * 0.5)))) * smoothstep(0.80, 0.95, off);
	return vec2(high + floor(band) * 0.37, clamp(rib + barbs * 0.8 + rings * 0.6, 0.0, 1.0));
}

/// The pattern repeats itself around the spot one stares at, in seven mirrored parts.
vec3 living_fold(vec3 place, vec3 eyes) {
	vec3 ahead = normalize(trip_stare.xyz - eyes);
	vec3 side = normalize(cross(ahead, vec3(0.021, 1.0, 0.013)));
	vec3 up = cross(side, ahead);
	vec3 d = place - trip_stare.xyz;
	vec2 flat_place = vec2(dot(d, side), dot(d, up));
	const float PART = TAU / 7.0;
	float angle = abs(mod(atan(flat_place.y, flat_place.x), PART) - PART * 0.5);
	flat_place = length(flat_place) * vec2(cos(angle), sin(angle));
	return trip_stare.xyz + side * flat_place.x + up * flat_place.y + ahead * dot(d, ahead) * 0.25;
}

/// Paints the patterns. `much` is how much this surface takes part.
void living_paint(vec3 place, vec3 eyes, float much, float passed, inout vec3 color, inout vec3 light) {
	float stared = trip_stare.w * exp(-dot(place - trip_stare.xyz, place - trip_stare.xyz) * 1.1 / max(distance(trip_stare.xyz, eyes) * 0.45, 0.05));
	float strong = much * (pow(trip_alive, 1.5) * (0.80 + 0.25 * trip_pulse) + stared * 1.5 * trip_alive);
	if (strong < 0.004) {
		return;
	}
	vec2 curl = living_curls(place, passed);
	if (stared > 0.01) {
		curl = mix(curl, living_curls(living_fold(place, eyes) * 1.5, passed * 1.3), smoothstep(0.04, 0.35, stared));
	}
	if (trip_union > 0.004) {
		// By where one looks, not by what is there.
		curl = mix(curl, living_curls(normalize(place - eyes) * 1.55, passed), trip_union * 0.85);
	}
	// Too far away for fine lines.
	float fine = 1.0 - smoothstep(5.0, 12.0, distance(place, eyes));
	vec3 paint = living_palette(curl.x * 0.17 + passed * 0.021 + place.y * 0.06);
	float bright = dot(color, vec3(0.3, 0.55, 0.15));
	vec3 tinted = mix(color * (0.45 + 1.45 * paint), paint * (bright * 1.1 + 0.05), 0.40 + 0.42 * trip_union);
	color = mix(color, tinted, clamp(strong * 0.95, 0.0, 0.9));
	// Lines only ever brighten: dark ones would cancel out with their own glow on whatever is well lit.
	color *= 1.0 + strong * (0.22 * sin(curl.x * 2.0) - 0.12 + 1.15 * curl.y * fine);
	color = min(color, vec3(0.95));
	light += paint * strong * (curl.y * fine * (0.055 + 0.06 * bright + 0.07 * trip_union) + 0.012);
}

/// Moss: how much of it covers a place. It creeps out of corners and over whatever looks up.
float living_moss(vec3 place, float up) {
	if (trip_grove <= 0.001) {
		return 0.0;
	}
	float patches = trip_noise(place * 1.15 + 3.0) * 0.66 + trip_noise(place * 4.3) * 0.25 + trip_noise(place * 17.0) * 0.09;
	float low = 1.0 - smoothstep(0.0, 1.7, place.y);
	float rim = smoothstep(3.0, 5.2, length(place.xz)) * 0.12;
	float wants = patches + max(up, 0.0) * 0.17 + low * (0.08 + rim) - smoothstep(-0.15, -0.6, up) * 0.4;
	float edge = mix(1.35, 0.66, trip_grove);
	return smoothstep(edge, edge + 0.075, wants);
}

vec3 living_moss_color(vec3 place, out float height) {
	float tufts = trip_noise(place * 95.0);
	float clumps = trip_noise(place * 21.0 + 4.0);
	height = tufts * 0.6 + clumps * 0.7;
	vec3 green = mix(vec3(0.022, 0.050, 0.014), vec3(0.105, 0.175, 0.036), tufts * 0.55 + clumps * 0.45);
	return mix(green, vec3(0.20, 0.21, 0.05), smoothstep(0.62, 0.9, trip_noise(place * 6.0 + 9.0)) * 0.6);
}
