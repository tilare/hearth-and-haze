shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// A low wall of warm light that spreads in a ring, brightest at the floor.

uniform float strength = 0.0;
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;

void fragment() {
	float high = 1.0 - UV.y;
	// Soft where it meets legs and furniture.
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_texture, SCREEN_UV).r, 1.0);
	float room = clamp((VERTEX.z - behind.z / behind.w) * 14.0, 0.0, 1.0);
	float wisps = 0.72 + 0.28 * sin(UV.x * TAU * 7.0 + TIME * 0.6) * sin(UV.x * TAU * 4.0 - TIME * 0.4);
	float light = pow(max(1.0 - high, 0.0), 2.6) * smoothstep(0.0, 0.04, high) * wisps;
	ALBEDO = mix(vec3(1.0, 0.50, 0.14), vec3(1.0, 0.22, 0.30), high) * light * mix(0.35, 1.0, room) * strength * 4.5;
}
