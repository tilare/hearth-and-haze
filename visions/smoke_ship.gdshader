shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_always, shadows_disabled;
// A ship made of smoke: solid enough to sail, frayed where the wind gets at it.

uniform vec3 pale : source_color = vec3(0.72, 0.76, 0.95);
uniform vec3 dusk : source_color = vec3(0.26, 0.24, 0.48);
/// The size of the grain; the model is small.
uniform float grain = 46.0;

#include "res://trips/reality.gdshaderinc"

varying vec3 local;

void vertex() {
	float sails = smoothstep(0.02, 0.10, VERTEX.y);
	VERTEX.x -= 0.004 * sails * sin(VERTEX.y * 60.0 - TIME * 3.0);
	VERTEX.z += 0.003 * sails * sin(VERTEX.y * 50.0 + TIME * 2.3);
	local = VERTEX;
}

void fragment() {
	vec3 p = local * grain + vec3(TIME * 0.9, -TIME * 0.35, 0.0);
	float n = 0.62 * trip_noise(p) + 0.38 * trip_noise(p * 2.3 + 4.0);
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 1.5);
	float fray = smoothstep(0.03, 0.14, local.y) * 0.30 + 0.12;
	ALBEDO = mix(dusk, pale, clamp(n * 1.1 + 0.25 * COLOR.g, 0.0, 1.0));
	EMISSION = pale * (0.10 + 0.22 * edge);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	ALPHA = clamp(smoothstep(fray - 0.18, fray + 0.30, n) * (0.90 - 0.35 * edge) + 0.10, 0.0, 1.0);
}
