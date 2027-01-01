shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
// Thin blown glass: hardly there from the front, clear at the edge, with a bright reflection.

#include "res://climate/evening.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.80, 0.90, 0.96);
uniform float body : hint_range(0.0, 1.0) = 0.035;
uniform float edge : hint_range(0.0, 1.0) = 0.50;
/// How strongly lamps are reflected.
uniform float shine : hint_range(0.0, 1.0) = 0.7;

void fragment() {
	float side = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = tint;
	ROUGHNESS = 0.06;
	SPECULAR = shine;
	// The far wall is seen through the near one.
	ALPHA = mix(body, edge, side * side * side) * (FRONT_FACING ? 1.0 : 0.45);
	if (evening_light.r > 0.001 && FRONT_FACING) {
		vec3 spot = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec3 gleam = evening_gleam(spot, (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz) * shine * 4.0;
		EMISSION = gleam;
		ALPHA = max(ALPHA, clamp(gleam.r * 0.40, 0.0, 0.75));
	}
}
