shader_type spatial;
render_mode cull_disabled;
// Lace: what the foam leaves on the wood when the beer goes down.

uniform vec3 cream : source_color = vec3(0.95, 0.89, 0.76);
/// The highest the foam has been, and how much of it still sticks.
uniform float mark = 0.0;
uniform float sticks : hint_range(0.0, 1.0) = 0.0;
#include "res://items/beer_level.gdshaderinc"
#include "res://trips/reality.gdshaderinc"

varying vec3 place;
varying float over;

void vertex() {
	place = VERTEX;
	over = VERTEX.y - beer_height(VERTEX.xz, beer_up(MODEL_MATRIX), TIME);
}

void fragment() {
	// Rings from one gulp to the next, torn into holes that run down.
	float around = atan(place.x, place.z);
	float web = trip_noise(vec3(cos(around) * 5.0, place.y * 130.0, sin(around) * 5.0)) * 0.6
			+ trip_noise(vec3(cos(around) * 13.0, place.y * 330.0, sin(around) * 13.0)) * 0.4;
	float rings = 0.5 + 0.5 * cos(place.y * 340.0 + 1.5 * sin(around * 3.0));
	float left = web + rings * 0.24 - (1.0 - sticks) * 0.75 - smoothstep(0.02, 0.09, over) * 0.12;
	if (left < 0.60 || place.y > mark + 0.002 * sin(around * 5.0) || over < -0.004) {
		discard;
	}
	ALBEDO = cream * (0.55 + 0.4 * web);
	ROUGHNESS = 0.8;
}
