shader_type spatial;
render_mode unshaded, shadows_disabled;
// Whatever of the wizard is not in the clothes while they hang in the wardrobe: nothing at all.

void vertex() {
	POSITION = vec4(2.0, 2.0, 2.0, 1.0);
}

void fragment() {
	discard;
}
