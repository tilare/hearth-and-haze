shader_type spatial;
render_mode cull_disabled;
// Water plants that lean with a slow current, more toward the top.

uniform vec3 albedo : source_color = vec3(0.25, 0.45, 0.3);
uniform float roughness = 0.8;
uniform float root_y = -0.36;

void vertex() {
	float up = max(VERTEX.y - root_y, 0.0);
	VERTEX.x += sin(TIME * 0.7 + VERTEX.y * 7.0 + VERTEX.z * 9.0) * up * up * 0.32;
	VERTEX.z += cos(TIME * 0.53 + VERTEX.y * 6.0 + VERTEX.x * 9.0) * up * up * 0.24;
}

void fragment() {
	// Painted shadows and spots, as on everything else: gray leaves the color as it is.
	vec3 paint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) * 2.0 : vec3(1.0);
	ALBEDO = albedo * paint;
	ROUGHNESS = roughness;
	// Light comes through the leaves.
	BACKLIGHT = albedo * paint * 0.55;
}
