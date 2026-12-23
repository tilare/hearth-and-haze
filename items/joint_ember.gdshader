shader_type spatial;
render_mode cull_disabled;
// The burning end: gray ash with the fire in its cracks, brighter with every draw.

uniform float emission_energy = 0.0;
#include "res://trips/reality.gdshaderinc"

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	float hot = clamp(emission_energy / 7.0, 0.0, 1.0);
	float cracks = trip_noise(place * 5.5 + vec3(0.0, 0.0, TIME * 0.25));
	float fire = smoothstep(0.62 - 0.45 * hot, 0.80 - 0.25 * hot, cracks + 0.22 * place.z);
	ALBEDO = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2)) * mix(1.0, 0.25, fire);
	ROUGHNESS = 1.0;
	EMISSION = mix(vec3(1.0, 0.16, 0.02), vec3(1.0, 0.42, 0.10), hot) * fire * emission_energy * 0.24;
}
