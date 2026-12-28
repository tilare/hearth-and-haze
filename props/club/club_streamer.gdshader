shader_type spatial;
render_mode cull_disabled, shadows_disabled, diffuse_lambert_wrap;
// Paper streamers: each follows its own head out of the cannon, curls up as it slows, and sinks as a spiral.
#include "res://props/club/club_paper.gdshaderinc"
const float WIDE = 0.0075;
const float LONG = 0.26;
varying vec3 paint;

vec3 centre(float u, vec3 dir, float far, float sinks, float t, float id, out vec3 axis) {
	float here = max(t - u * 0.20, 0.0);
	vec3 place = flight(dir, far, sinks, here);
	float curled = smoothstep(0.12, 1.3, t);
	axis = normalize(vec3(dir.x, 0.12 * (1.0 - curled), dir.z));
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), axis));
	float turn = u * mix(9.0, 40.0, luck(id, 9.0)) + t * 1.2 * (1.0 - smoothstep(4.0, 9.0, t));
	float around = 0.013 * curled * (0.45 + 0.55 * u);
	// Pulled apart along its way, or all of it would end in one place.
	place += axis * (0.5 - u) * LONG * curled * mix(0.7, 1.1, luck(id, 10.0));
	place += side * (cos(turn) * around + sin(u * 5.0 + luck(id, 11.0) * 6.28 + t * 0.7) * 0.020 * curled) + vec3(0.0, sin(turn) * around, 0.0);
	place.y = max(place.y, ground_at(place.xz) + 0.001);
	return place;
}

void vertex() {
	float id = float(INSTANCE_ID) + 700.0;
	vec3 dir = thrown(id);
	float far = mix(0.55, 1.45, luck(id, 3.0));
	float sinks = mix(0.14, 0.21, luck(id, 4.0));
	float t = min(seconds, landing(dir, far, sinks) + 0.3);
	float u = VERTEX.z + 0.5;
	vec3 axis;
	vec3 ignored;
	vec3 here = centre(u, dir, far, sinks, t, id, axis);
	vec3 next = centre(u + 0.012, dir, far, sinks, t, id, ignored);
	vec3 along = next - here;
	along = length(along) > 0.00001 ? normalize(along) : axis;
	vec3 across = axis - along * dot(axis, along);
	if (length(across) < 0.25) {
		across = cross(along, vec3(0.0, 1.0, 0.0));
	}
	across = normalize(across);
	float gone = smoothstep(lasts - 1.0 - 10.0 * luck(id, 7.0), lasts - 10.0 * luck(id, 7.0), seconds);
	VERTEX = here + across * VERTEX.x * WIDE * (1.0 - gone);
	NORMAL = normalize(cross(across, along));
	paint = mix(vec3(1.0), hue(luck(id, 8.0)), 0.85);
}

void fragment() {
	ALBEDO = paint * 0.8;
	EMISSION = paint * 0.13;
	ROUGHNESS = 0.6;
}
