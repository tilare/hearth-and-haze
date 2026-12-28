shader_type spatial;
render_mode unshaded, shadows_disabled;
// The passage exists twice, in the small house and at the club, and in its middle one is moved
// from the one to the other. So nothing around it may light it: the two would not look the same.
// Instead it lights itself, by three lamps that are not there.
#include "res://props/club/club_light.gdshaderinc"

varying vec3 own_place;
varying vec3 own_normal;

void vertex() {
	own_place = VERTEX;
	own_normal = NORMAL;
}

vec3 lamp(vec3 at, vec3 color, float reach, vec3 normal) {
	vec3 way = at - own_place;
	float far = length(way);
	float facing = 0.35 + 0.65 * max(dot(way / far, normal), 0.0);
	return color * facing * pow(max(1.0 - far / reach, 0.0), 2.0);
}

void fragment() {
	vec3 normal = normalize(own_normal) * (FRONT_FACING ? 1.0 : -1.0);
	vec3 paint = max(COLOR.rgb, vec3(0.0));
	float thump = 0.65 + 0.7 * club_beat.y;
	// The landing's lamp comes in under one curtain, the club under the other.
	vec3 light = lamp(vec3(0.045, 0.012, 0.155), vec3(1.0, 0.36, 0.62) * 0.9, 0.13, normal);
	light += lamp(vec3(0.045, 0.015, -0.155), club_color(club_beat.x * 0.125) * 2.4 * thump, 0.17, normal);
	light += lamp(vec3(0.0, 0.17, -0.06), vec3(0.45, 0.30, 0.75) * 0.42, 0.24, normal);
	light += vec3(0.026, 0.019, 0.036);
	ALBEDO = paint * light;
}
