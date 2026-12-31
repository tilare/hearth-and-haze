shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
// A single leaf that is moved by a script: in the whirl on the terrace, on the hot tub, on a window.
uniform vec3 albedo : source_color = vec3(0.85, 0.47, 0.17);
/// 1 for a MultiMesh whose leaves bring their own colors.
uniform float many = 0.0;

void fragment() {
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	ALBEDO = COLOR.rgb * 2.0 * mix(albedo, vec3(1.0), many);
	BACKLIGHT = ALBEDO * 0.45;
	ROUGHNESS = 0.95;
}
