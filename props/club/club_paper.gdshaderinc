// How paper flies out of the cannon, for scraps and streamers alike. All in the measures of the hall.
uniform vec3 from = vec3(1.0, 0.13, -0.68);
uniform vec3 way = vec3(-0.57, 0.64, 0.51);
/// Which shot, and how long ago it was.
uniform float number = 1.0;
uniform float seconds = 0.0;
uniform float lasts = 60.0;
/// How soon the air stops a piece: so many times over in a second.
const float DRAG = 3.4;
const float CEILING = 1.02;
/// The stage: half its width, its front and its height, and the podium with its radius and height.
const vec3 STAGE = vec3(0.80, -0.82, 0.092);
const vec4 PODIUM = vec4(0.46, 0.02, 0.120, 0.0495);

float luck(float id, float salt) {
	return fract(sin(id * 12.9898 + number * 0.731 + salt * 78.233) * 43758.5453);
}

/// Where a piece is thrown: a cone around the barrel, wider than high.
vec3 thrown(float id) {
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), way));
	vec3 up = cross(way, side);
	float turn = luck(id, 1.0) * 6.2832;
	float wide = sqrt(luck(id, 2.0));
	return normalize(way + side * cos(turn) * wide * 0.62 + up * sin(turn) * wide * 0.30);
}

/// What lies below: the floor, the stage or the podium.
float ground_at(vec2 place) {
	if (abs(place.x) < STAGE.x && place.y < STAGE.y) {
		return STAGE.z;
	}
	return distance(place, PODIUM.xy) < PODIUM.z ? PODIUM.w : 0.0045;
}

vec3 flight(vec3 dir, float far, float sinks, float t) {
	float slowed = 1.0 - exp(-DRAG * t);
	vec3 place = from + dir * far * slowed;
	place.y = min(place.y, CEILING - 0.02 * fract(far * 37.0)) - sinks * (t - slowed / DRAG);
	place.xz = clamp(place.xz, vec2(-1.57, -1.32), vec2(1.57, 1.32));
	return place;
}

/// Seconds until a piece lies on the floor.
float landing(vec3 dir, float far, float sinks) {
	vec3 last = from + dir * far;
	last.y = min(last.y, CEILING - 0.02 * fract(far * 37.0));
	float ground = ground_at(clamp(last.xz, vec2(-1.57, -1.32), vec2(1.57, 1.32)));
	return max((last.y - ground) / sinks + 1.0 / DRAG, 0.3);
}

vec3 hue(float share) {
	return clamp(abs(fract(share + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}
