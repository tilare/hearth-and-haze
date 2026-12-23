shader_type spatial;
render_mode unshaded, shadows_disabled;
// A small colored light.
void fragment() {
	ALBEDO = COLOR.rgb * COLOR.rgb * 2.6 + 0.12;
}
