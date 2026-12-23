shader_type spatial;
// The rod: a bend that grows toward the tip. The rod stands along +Y.

uniform vec3 albedo : source_color = vec3(0.4);
uniform float roughness = 0.6;
uniform float metallic = 0.0;
uniform float rod_length = 1.9;
/// Where the tip is pulled to, in meters.
uniform vec3 bend = vec3(0.0);

void vertex() {
	float t = clamp(VERTEX.y / rod_length, 0.0, 1.0);
	VERTEX += bend * t * t;
}

void fragment() {
	// Painted shadows and spots, as on everything else: gray leaves the color as it is.
	vec3 paint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) * 2.0 : vec3(1.0);
	ALBEDO = albedo * paint;
	ROUGHNESS = roughness;
	METALLIC = metallic;
}
