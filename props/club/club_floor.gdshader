shader_type spatial;
render_mode shadows_disabled;
// Coat buttons with light under them. Which ones shine is decided anew on every beat, in one of
// four ways that take turns. 11 by 8, as in dev/props36/make_club.py.
#include "res://props/club/club_light.gdshaderinc"

const float PITCH = 0.118;
/// Where the wizard stands, in the measures of the floor. That button is always happy to see them.
uniform vec3 visitor = vec3(0.0, -9.0, 0.0);

varying vec3 own_place;

void vertex() {
	own_place = VERTEX;
}

float shine(vec2 cell, float beat) {
	float way = mod(floor(beat / 16.0), 4.0);
	vec2 from_middle = cell - vec2(5.0, 3.5);
	if (way < 0.5) {
		return step(0.62, club_hash(cell + floor(beat) * 7.0));
	}
	if (way < 1.5) {
		return smoothstep(0.9, 0.1, abs(length(from_middle) - mod(beat * 1.5, 7.0)));
	}
	if (way < 2.5) {
		return mod(cell.x + cell.y + floor(beat), 2.0);
	}
	return smoothstep(1.6, 0.2, abs(mod(cell.x - beat * 1.375 + 11.0, 11.0) - 5.0));
}

void fragment() {
	vec2 cell = floor(vec2(own_place.x, own_place.z + 0.05) / PITCH + vec2(5.5, 4.0));
	float beat = club_beat.x;
	float now = shine(cell, beat);
	float before = shine(cell, beat - 1.0);
	float on = mix(before, now, smoothstep(0.0, 0.18, fract(beat)));
	on *= mix(0.75, 1.0, club_pulse(beat, 2.0));
	float here = 1.0 - smoothstep(0.05, 0.13, length(own_place.xz - visitor.xz) + max(-visitor.y - 1.0, 0.0));
	vec3 color = club_color(club_hash(cell + 3.0) * 1.2 + beat * 0.0625);
	vec3 paint = max(COLOR.rgb, vec3(0.0)) * 2.0;
	float edge = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 3.0);
	ALBEDO = vec3(0.16, 0.14, 0.19) * paint;
	ROUGHNESS = 0.28;
	EMISSION = color * paint * (0.035 + on * (0.20 + 0.34 * club_beat.z) + edge * 0.05);
	EMISSION += vec3(1.0, 0.82, 0.55) * paint * here * 0.28;
}
