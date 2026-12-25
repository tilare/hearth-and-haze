shader_type spatial;
render_mode unshaded, shadows_disabled;
// Glass with a small flame behind it.
uniform vec3 color : source_color = vec3(1.0, 0.70, 0.32);
uniform float energy : hint_range(0.0, 8.0) = 2.2;

void fragment() {
	float middle = pow(max(dot(NORMAL, VIEW), 0.0), 1.5);
	ALBEDO = mix(color * vec3(1.0, 0.72, 0.45), vec3(1.0, 0.93, 0.76), middle) * energy * mix(0.6, 1.0, middle);
}
