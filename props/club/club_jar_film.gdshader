shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// The film across the mouth of the jar: hardly there, but for a rim of color and rings where somebody
// has just gone through.
#include "res://props/club/club_light.gdshaderinc"

const float RADIUS = 0.165;
/// Place, seconds, strength.
uniform vec4 touches[6];

varying vec2 place;

void vertex() {
	place = VERTEX.xy;
}

void fragment() {
	float far = length(place);
	if (far > RADIUS) {
		discard;
	}
	float rim = smoothstep(0.55, 1.0, far / RADIUS);
	float wave = 0.0;
	for (int i = 0; i < 6; i++) {
		float age = touches[i].z;
		if (age < 1.6) {
			float off = length(place - touches[i].xy) - age * 0.16;
			wave += touches[i].w * exp(-off * off * 6000.0) * (1.0 - age / 1.6);
		}
	}
	float drift = place.y * 26.0 + sin(place.x * 19.0 + TIME * 0.35) * 1.3 + TIME * 0.25;
	vec3 film = 0.5 + 0.5 * cos(drift + vec3(0.0, 2.1, 4.2));
	ALBEDO = mix(film, vec3(1.0), 0.25) * 0.8;
	ALPHA = clamp(0.018 + rim * 0.13 + wave * 0.55, 0.0, 0.7);
}
