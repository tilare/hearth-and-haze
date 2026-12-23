shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
// Leaves on the wind and fireflies: as far as one can see, on every side of the tower.
#include "res://climate/around_eyes.gdshaderinc"

uniform vec3 tint = vec3(1.0);
/// 1 shines by itself.
uniform float shine : hint_range(0.0, 1.0) = 0.0;

varying vec3 place;

void vertex() {
	float edge;
	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, edge);
	// They are solid, so at the edge they get smaller instead of fainter.
	VERTEX *= smoothstep(0.0, 0.5, edge);
	MODELVIEW_MATRIX = VIEW_MATRIX * model;
	place = (model * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (in_tower(place)) {
		discard;
	}
	ALBEDO = tint * COLOR.rgb * (1.0 - shine);
	EMISSION = tint * COLOR.rgb * shine;
	ROUGHNESS = 1.0;
}
