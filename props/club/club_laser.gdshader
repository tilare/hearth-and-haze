shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// One thread of light, along -Y.
instance uniform vec3 tint : source_color = vec3(0.3, 1.0, 0.5);
instance uniform float strength = 0.0;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float through = pow(abs(dot(NORMAL, VIEW)), 2.0);
	float haze = 0.6 + 0.4 * sin(world.x * 37.0 + TIME * 0.7 + sin(world.z * 29.0 + world.y * 41.0));
	ALBEDO = tint * strength * (0.25 + 0.75 * through) * haze;
}
