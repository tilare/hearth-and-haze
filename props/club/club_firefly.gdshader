shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// Fireflies in the earth around the jar. Each glows up and goes out in its own time.
varying float glow;

void vertex() {
	float own = INSTANCE_CUSTOM.x + float(INSTANCE_ID) * 1.7;
	float life = INSTANCE_CUSTOM.y;
	glow = pow(max(sin(TIME * 0.7 + own * 5.0), 0.0), 3.0) * smoothstep(0.0, 0.15, life) * smoothstep(1.0, 0.85, life);
}

void fragment() {
	float middle = pow(max(dot(NORMAL, VIEW), 0.0), 2.5);
	ALBEDO = vec3(0.85, 1.0, 0.35) * middle * glow * 1.6;
}
