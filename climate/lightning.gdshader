shader_type spatial;
// A bolt of lightning (climate/bolt.gd): a thin white channel in a violet glow. NORMAL is the way it runs there, UV.x goes
// across it from -1 to 1, UV.y says when the strike gets there, UV2 how wide and how bright it is.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled, skip_vertex_transform;

uniform float reach = 1.0;
uniform float bright = 1.0;

void vertex() {
	vec3 at = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 along = (MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	VERTEX = at + normalize(cross(along, at) + vec3(0.00001)) * UV.x * UV2.x;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float across = abs(UV.x);
	float core = smoothstep(0.15, 0.06, across);
	float glow = exp(-across * across * 11.0) * (1.0 - across);
	// While it grows, its tip is the brightest.
	float tip = exp(-max(reach - UV.y, 0.0) * 22.0) * (1.0 - smoothstep(0.9, 1.0, reach));
	float there = 1.0 - smoothstep(reach - 0.02, reach + 0.001, UV.y * 0.98);
	ALBEDO = (vec3(1.0, 0.97, 1.0) * core * 3.4 + vec3(0.30, 0.26, 0.85) * glow * 0.9) * bright * UV2.y * there * (1.0 + 1.5 * tip);
}
