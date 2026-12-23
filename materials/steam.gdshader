shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled, unshaded;
// A puff of steam on a small ball: thick in the middle, gone before its edge.

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * smoothstep(0.15, 1.0, facing) * facing * 0.75;
}
