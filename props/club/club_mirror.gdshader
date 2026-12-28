shader_type spatial;
render_mode unshaded, shadows_disabled;
// The little mirrors of the ball. Each shows one point of the hall, and the hall is mostly lights.
#include "res://props/club/club_light.gdshaderinc"

void fragment() {
	vec3 way = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	vec2 seen = vec2(atan(way.x, way.z) * 3.0, way.y * 5.0);
	float lamp = pow(max(sin(seen.x + club_beat.x * 0.4) * sin(seen.y * 1.3 + 1.0), 0.0), 5.0);
	float other = pow(max(sin(seen.x * 1.7 - 2.0) * cos(seen.y - club_beat.x * 0.3), 0.0), 6.0);
	vec3 color = vec3(0.035, 0.03, 0.05) + club_warm.rgb * lamp * 1.9 + club_cool.rgb * other * 1.9;
	ALBEDO = color + vec3(1.0) * pow(max(way.y, 0.0), 10.0) * 0.25;
}
