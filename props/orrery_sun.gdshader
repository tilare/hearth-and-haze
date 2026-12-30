shader_type spatial;
render_mode unshaded, shadows_disabled;
// The small sun in the middle of the orrery: slow fire on a ball. Put out, it is dull amber glass.

uniform float glow : hint_range(0.0, 1.0) = 1.0;
uniform vec3 deep : source_color = vec3(0.80, 0.20, 0.03);
uniform vec3 gold : source_color = vec3(1.0, 0.52, 0.10);
uniform vec3 pale : source_color = vec3(1.0, 0.78, 0.36);
#include "res://trips/reality.gdshaderinc"

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	vec3 q = place * 26.0;
	float slow = TIME * 0.16;
	float bend = trip_noise(q * 0.8 + slow);
	float boil = trip_noise(q + bend * 2.6 + vec3(0.0, -slow * 2.0, slow));
	float fine = trip_noise(q * 2.9 - bend * 2.0 + slow * 1.7);
	float heat = boil * 0.7 + fine * 0.3;
	vec3 fire = mix(deep, gold, smoothstep(0.25, 0.55, heat));
	fire = mix(fire, pale, smoothstep(0.55, 0.80, heat));
	float edge = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	fire *= mix(0.75, 1.0, edge) * 3.2;
	vec3 cold = mix(vec3(0.16, 0.055, 0.02), vec3(0.34, 0.15, 0.05), heat) * (0.35 + 0.65 * edge) + vec3(0.35) * pow(edge, 40.0) * 0.4;
	ALBEDO = mix(cold, fire, glow);
}
