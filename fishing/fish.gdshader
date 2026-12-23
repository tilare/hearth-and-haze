shader_type spatial;
// Fish: a smooth body that waves more toward the tail. The nose points along -Z.

uniform vec3 albedo : source_color = vec3(0.6);
uniform float roughness = 0.45;
uniform float metallic = 0.0;
uniform vec3 emission : source_color = vec3(0.0);
uniform float emission_energy = 0.0;
/// How far the tail swings, compared to how far back it is.
uniform float wave = 0.22;
uniform float waves_per_meter = 13.0;
/// Set by whoever moves the fish. On the hook it stays 0, and the fish wriggles by itself.
instance uniform float beat = 0.0;

void vertex() {
	float swing = beat > 0.0 ? beat : TIME * 9.0;
	float back = max(VERTEX.z + 0.06, 0.0);
	VERTEX.x += sin(swing - VERTEX.z * waves_per_meter) * back * wave;
}

void fragment() {
	// Painted shadows and spots, as on everything else: gray leaves the color as it is.
	vec3 paint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) * 2.0 : vec3(1.0);
	ALBEDO = albedo * paint;
	ROUGHNESS = roughness;
	METALLIC = metallic;
	EMISSION = emission * emission_energy;
}
