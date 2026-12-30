shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, shadows_disabled;
// The near side of the jar with the universe: a pale edge, and a window reflected in it.

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 color = vec3(0.55, 0.62, 0.95) * pow(1.0 - facing, 2.6) * 0.42;
	vec3 seen = normalize(NORMAL);
	vec2 pane = vec2(seen.x + 0.46, seen.y - 0.38);
	color += vec3(1.0, 0.96, 0.9) * 0.16 * smoothstep(0.085, 0.075, abs(pane.x)) * smoothstep(0.16, 0.14, abs(pane.y)) * step(0.012, abs(pane.x)) * step(0.012, abs(pane.y));
	ALBEDO = color;
}
