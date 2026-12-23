shader_type spatial;
render_mode cull_disabled;
// Rolled paper that burns from the tip. Everything beyond `front` (along -Z) is gone; before it
// the paper glows, then is black, then brown.

uniform float front = -0.134;
/// How hot the edge is, the same number as the ember's.
uniform float heat = 0.0;
/// Whether it has been lit at all.
uniform float lit : hint_range(0.0, 1.0) = 0.0;
#include "res://trips/reality.gdshaderinc"

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	// The edge creeps ahead here and there.
	float uneven = (trip_noise(vec3(place.xy * 420.0, front * 60.0)) - 0.5) * 0.0032 * lit;
	float left = place.z - front - uneven;
	if (left < 0.0) {
		discard;
	}
	vec3 paper = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2));
	// Creases, and whatever is inside showing through.
	float crease = trip_noise(place * vec3(520.0, 520.0, 130.0));
	float herb = smoothstep(0.58, 0.80, trip_noise(place * vec3(330.0, 330.0, 210.0) + 9.0));
	paper *= 0.86 + 0.24 * crease;
	paper = mix(paper, paper * vec3(0.62, 0.68, 0.42), herb * 0.45);
	float burnt = lit * (1.0 - smoothstep(0.0004, 0.0024, left));
	float brown = lit * (1.0 - smoothstep(0.0015, 0.0085, left + (crease - 0.5) * 0.003));
	paper = mix(paper, vec3(0.20, 0.095, 0.035), brown * 0.8);
	paper = mix(paper, vec3(0.012, 0.010, 0.010), burnt);
	ALBEDO = paper;
	ROUGHNESS = 0.95;
	BACKLIGHT = vec3(0.10, 0.08, 0.05) * (1.0 - burnt);
	EMISSION = vec3(1.0, 0.22, 0.04) * heat * lit * (1.0 - smoothstep(0.0, 0.0011, left)) * 0.55;
}
