shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Snow: every flake has a size and a way to tumble of its own. From close by it is a star with six
// arms, no two alike, from further away a soft tuft, and a storm draws all of them out into streaks.
#include "res://climate/around_eyes.gdshaderinc"
#include "res://climate/shelter.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
uniform float fade_near = 0.5;
uniform float fade_far = 1.8;
/// Smallest and largest, across, in meters.
uniform vec2 sizes = vec2(0.02, 0.05);
/// How it is blown, in m/s.
uniform vec3 rush = vec3(0.0);
/// As long as an eye keeps a picture.
const float LINGERS = 0.03;

varying vec3 place;
varying float edge;
varying flat vec4 lot;
varying float drawn_out;

vec4 lots(float id) {
	return fract(sin(vec4(id * 12.9898, id * 78.233, id * 37.719, id * 4.581) + 1.7) * 43758.5453);
}

void vertex() {
	float faint;
	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, faint);
	lot = lots(float(INSTANCE_ID % 8192) + 1.0);
	vec3 middle = model[3].xyz;
	vec3 toward = CAMERA_POSITION_WORLD - middle;
	float far = length(toward);
	toward /= far;
	float speed = length(rush);
	drawn_out = smoothstep(2.6, 6.0, speed);
	float size = mix(sizes.x, sizes.y, lot.x * lot.x) * length(model[0].xyz);
	float pixel = far * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	float seen = max(size, pixel * 1.7);
	edge = faint * mix(0.45, 1.0, clamp(size / seen, 0.0, 1.0));
	// Tumbling: it turns in its own plane, and that plane rocks.
	float turn = lot.y * TAU + TIME * (lot.z - 0.5) * 2.4;
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), toward));
	vec3 up = cross(toward, right);
	vec3 a = right * cos(turn) + up * sin(turn);
	vec3 b = up * cos(turn) - right * sin(turn);
	float rock = mix(0.45, 1.0, abs(cos(TIME * (0.6 + lot.w) + lot.x * 20.0)));
	vec3 way = normalize(rush + vec3(0.0, -0.001, 0.0));
	way = normalize(way - toward * dot(way, toward) * 0.9);
	a = normalize(mix(a, normalize(cross(way, toward)), drawn_out));
	b = normalize(mix(b, way, drawn_out));
	place = middle + a * VERTEX.x * seen * mix(rock, 0.55, drawn_out) + b * VERTEX.y * (seen + speed * LINGERS * drawn_out * (0.5 + lot.w));
	VERTEX = place;
	MODELVIEW_MATRIX = VIEW_MATRIX;
}

/// Distance from p to the line from a to b.
float line(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	return distance(p, a + ab * clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0));
}

float crystal(vec2 p) {
	float turn = mod(atan(p.y, p.x) + PI / 6.0, PI / 3.0) - PI / 6.0;
	vec2 q = length(p) * vec2(cos(turn), abs(sin(turn)));
	const vec2 OUT = vec2(0.5, 0.866);
	float d = line(q, vec2(0.0), vec2(0.92, 0.0)) - 0.045;
	float first = 0.30 + 0.12 * lot.y;
	d = min(d, line(q, vec2(first, 0.0), vec2(first, 0.0) + OUT * (0.12 + 0.16 * lot.z)) - 0.040);
	d = min(d, line(q, vec2(0.60, 0.0), vec2(0.60, 0.0) + OUT * (0.12 + 0.20 * lot.w)) - 0.038);
	d = min(d, line(q, vec2(0.80, 0.0), vec2(0.80, 0.0) + OUT * 0.10 * lot.x) - 0.034);
	// A plate in the middle.
	d = min(d, q.x - (0.10 + 0.14 * lot.w));
	return d;
}

void fragment() {
	if (under_balcony_roof(place) || in_tower(place)) {
		discard;
	}
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float pixel = fwidth(r);
	float tuft = smoothstep(1.0, 0.15, r) * 0.95;
	float star = smoothstep(pixel, -pixel, crystal(p)) + 0.22 * smoothstep(0.95, 0.0, r);
	ALBEDO = tint.rgb;
	float shape = mix(star, tuft, max(smoothstep(0.05, 0.13, pixel), drawn_out));
	ALPHA = min(tint.a * shape * mix(1.0, 0.62, drawn_out), 1.0) * edge * COLOR.a * smoothstep(fade_near, fade_far, length(VERTEX));
}
