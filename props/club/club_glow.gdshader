shader_type spatial;
render_mode unshaded, shadows_disabled;
// Bulbs, neon and lenses: they shine in the color they are painted with.
#include "res://props/club/club_light.gdshaderinc"

uniform float energy : hint_range(0.0, 8.0) = 1.6;
/// How much they follow the beat, each a little differently.
uniform float follows : hint_range(0.0, 1.0) = 0.0;
/// For lamps: the color of the moment instead of their own, times this.
instance uniform vec3 instead : source_color = vec3(0.0);

varying vec3 own_place;

void vertex() {
	own_place = VERTEX;
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0)) * 1.6;
	float which = club_hash(floor(own_place.xz * 9.0));
	float beat = mix(1.0, 0.35 + 1.1 * club_pulse(club_beat.x * 0.5 + floor(which * 4.0) * 0.25, 2.2), follows * (0.4 + 0.6 * club_beat.z));
	paint = mix(paint, instead, step(0.001, dot(instead, vec3(1.0))));
	float middle = pow(max(dot(NORMAL, VIEW), 0.0), 1.4);
	ALBEDO = mix(paint, vec3(dot(paint, vec3(0.45))) + paint * 0.6, middle * 0.28) * energy * beat;
}
