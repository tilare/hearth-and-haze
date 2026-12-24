shader_type spatial;
render_mode unshaded, shadows_disabled;
// Sun and moon of the little land.

uniform vec3 color : source_color = vec3(1.0, 0.8, 0.4);
uniform float strength = 1.6;

void fragment() {
	float side = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = color * strength * (0.65 + 0.5 * side);
}
