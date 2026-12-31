shader_type spatial;
render_mode cull_back, depth_draw_opaque;
// Icicles under the edge of the balcony roof (dev/props36/tops.py). Red in the paint: how far below its root
// a point hangs, green its moment, blue the same as a share of the whole.
/// How far they have grown.
uniform float ice : hint_range(0.0, 1.0) = 0.0;
global uniform float wetness;

void vertex() {
	float grown = smoothstep(COLOR.g * 0.45, 0.55 + COLOR.g * 0.45, ice);
	VERTEX.y += COLOR.r * (1.0 - grown);
	// Thin before long.
	VERTEX.xz -= NORMAL.xz * 0.030 * (1.0 - grown) * (1.0 - COLOR.b) * step(0.001, 1.0 - grown);
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	ALBEDO = mix(vec3(0.42, 0.56, 0.68), vec3(0.88, 0.94, 1.0), rim);
	ALPHA = mix(0.42, 0.92, rim) * smoothstep(0.02, 0.10, ice);
	ROUGHNESS = 0.08;
	SPECULAR = 0.8;
}
