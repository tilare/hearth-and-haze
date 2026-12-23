shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Lines between the stars of the dome.
#include "res://stars/veil.gdshaderinc"

varying float seen;

void vertex() {
	vec3 place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	seen = unveiled(normalize(place - CAMERA_POSITION_WORLD));
}

void fragment() {
	float across = abs(UV.x);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * seen * (smoothstep(1.0, 0.0, across) * 0.5 + smoothstep(0.45, 0.2, across) * 0.7);
}
