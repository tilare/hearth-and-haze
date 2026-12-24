shader_type spatial;
// The pond of the little land: sky in it, rings from the rain, ice when it snows.
#include "res://props/curiosities/little_light.gdshaderinc"
#include "res://trips/reality.gdshaderinc"

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float ripple = trip_noise(vec3(local.xz * 210.0, TIME * 0.8));
	vec3 color = mix(vec3(0.02, 0.16, 0.20), little_sky(0.5), 0.45 + 0.35 * ripple) * mix(0.55, 1.0, day);
	vec2 cell = floor(local.xz * 190.0);
	float age = fract(TIME * 1.3 + trip_hash(vec3(cell, 1.0)));
	float ring = smoothstep(0.10, 0.0, abs(length(fract(local.xz * 190.0) - 0.5) - age * 0.45)) * (1.0 - age);
	color += ring * wet * (1.0 - step(0.3, snow)) * 0.35 * mix(0.3, 1.0, day);
	color = mix(color, vec3(0.62, 0.76, 0.86) * mix(0.18, 0.85, day), smoothstep(0.25, 0.8, snow) * 0.85);
	ALBEDO = color * 0.3;
	ROUGHNESS = 0.15;
	EMISSION = color * 0.55;
}
