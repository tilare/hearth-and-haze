// Brass and glass in the room mirror the burning sky in the arch and in the two windows. No lamp does this: the
// place where the mirrored line of sight meets the wall decides. Used by materials/surface.gdshaderinc and the glasses.

/// Color of that sky; black but for sunset and, weaker, dawn. Set by room/room_environment.gd.
global uniform vec4 evening_light;
global uniform vec4 sun_way;
/// The wall with its openings, as in room/behind_walls.gd: compass angle and half its width, lowest and highest point.
const float EVENING_WALL = 5.7;
const vec4 EVENING_ARCH = vec4(0.0, 0.215, 0.0, 3.3);
const vec4 EVENING_WINDOW = vec4(0.785, 0.13, 1.1, 2.8);

float evening_opening(vec2 at, vec4 opening) {
	return smoothstep(opening.y + 0.035, opening.y - 0.035, abs(at.x - opening.x)) * smoothstep(opening.z - 0.15, opening.z + 0.15, at.y) * smoothstep(opening.w + 0.15, opening.w - 0.25, at.y);
}

/// What comes back from a place in the world when its surface mirrors toward `back`.
vec3 evening_gleam(vec3 place, vec3 back) {
	float c = dot(place.xz, place.xz) - EVENING_WALL * EVENING_WALL;
	if (c > 0.0 || place.y < -0.5 || place.y > 8.0) {
		return vec3(0.0);
	}
	float a = max(dot(back.xz, back.xz), 0.0001);
	float b = dot(place.xz, back.xz);
	vec3 hit = place + back * ((-b + sqrt(max(b * b - a * c, 0.0))) / a);
	vec2 at = vec2(atan(hit.x, -hit.z), hit.y);
	// The sun goes down on the western side; east of it the sky is rose.
	float gold = evening_opening(at, EVENING_ARCH) + 1.2 * evening_opening(at, vec4(-EVENING_WINDOW.x, EVENING_WINDOW.yzw));
	// The sun itself is a hot point in the middle of it, larger than life, since most of what shines here is small.
	gold *= 1.0 + 3.5 * exp(-8.0 * distance(back, sun_way.xyz));
	return evening_light.rgb * gold + evening_light.rgb * vec3(0.42, 0.34, 0.9) * evening_opening(at, EVENING_WINDOW);
}
