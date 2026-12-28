shader_type spatial;
render_mode unshaded, shadows_disabled;
// The wall behind the DJ: 32 by 13 sequins, each a single point of a picture. The pictures are made
// up here, one after another, and are only as bright as the music is loud.
#include "res://props/club/club_light.gdshaderinc"

const vec2 COUNT = vec2(32.0, 13.0);
const float PITCH = 0.05;

/// The film of a song somebody chose, and how much of it is on the wall.
uniform sampler2D film : source_color, filter_linear, repeat_disable;
uniform float film_share = 0.0;

varying vec3 own_place;

void vertex() {
	own_place = VERTEX;
}

float heart(vec2 p) {
	p.y += 0.18 - 0.55 * sqrt(abs(p.x) + 0.02);
	return length(p);
}

/// Two ears and a face, the sign of the house.
float mouse_head(vec2 p) {
	float face = length(p * vec2(1.0, 1.06)) - 0.62;
	float ear = length(vec2(abs(p.x) - 0.62, p.y - 0.62)) - 0.38;
	return min(face, ear);
}

vec3 picture(vec2 cell, float beat) {
	vec2 at = (cell - COUNT * 0.5 + 0.5) / (COUNT.y * 0.5);
	float way = mod(floor(beat / 32.0), 6.0);
	float thump = 0.35 + 0.65 * club_pulse(beat, 2.6);
	if (way < 0.5) {
		// Bars that dance, as on a radio.
		float high = 0.22 + 0.62 * abs(sin(cell.x * 1.7 + floor(beat * 2.0) * 2.3) * sin(cell.x * 0.61 + beat * 0.7)) * (0.5 + 0.7 * club_beat.y);
		float lit = step((cell.y + 0.5) / COUNT.y, high);
		return club_color((cell.y + 0.5) / COUNT.y) * (0.06 + lit * 0.95);
	}
	if (way < 1.5) {
		float ring = 0.5 + 0.5 * cos((length(at) * 5.0 - beat * PI * 0.5));
		return club_color(length(at) * 0.6 + beat * 0.03) * (0.05 + pow(ring, 3.0));
	}
	if (way < 2.5) {
		float shape = 0.0;
		for (int i = -1; i <= 1; i++) {
			shape = max(shape, 1.0 - smoothstep(-0.05, 0.12, mouse_head((at - vec2(float(i) * 1.75, -0.1)) / (0.78 + 0.16 * thump))));
		}
		return mix(club_cool.rgb * 0.08, club_warm.rgb, shape) * (0.4 + 0.7 * thump);
	}
	if (way < 3.5) {
		// Plasma, for whoever stares.
		float wave = sin(at.x * 2.1 + beat * 0.6) + sin(at.y * 3.0 - beat * 0.4) + sin((at.x + at.y) * 1.7 + beat * 0.3);
		return club_color(wave * 0.4) * (0.25 + 0.55 * thump);
	}
	if (way < 4.5) {
		float falling = club_hash(vec2(cell.x, 1.0)) * COUNT.y - beat * (1.0 + club_hash(vec2(cell.x, 2.0)));
		float drop = mod(cell.y - falling, COUNT.y);
		return club_color(club_hash(vec2(cell.x, 5.0))) * (0.04 + pow(max(1.0 - drop / 6.0, 0.0), 2.0));
	}
	float inside = 1.0 - smoothstep(0.42, 0.60, heart(at * vec2(1.0, 1.0)) / (0.72 + 0.22 * thump));
	return mix(club_cool.rgb * (0.05 + 0.10 * club_hash(cell + floor(beat))), club_warm.rgb, inside) * (0.45 + 0.65 * thump);
}

/// Each sequin shows its own piece of the film, a little larger than it is, like a small lens.
vec3 film_at(vec2 cell, vec2 within) {
	vec2 at = (cell + 0.5 + within * 0.8) / COUNT;
	// The wall is wider than any film: top and bottom are cut off.
	vec2 share = vec2(at.x, 0.5 + (0.5 - at.y) * (COUNT.y / COUNT.x) * 16.0 / 9.0);
	vec2 near = vec2(0.006, 0.010);
	vec3 seen = (texture(film, share).rgb * 2.0 + texture(film, share + near).rgb + texture(film, share - near).rgb
			+ texture(film, share + vec2(near.x, -near.y)).rgb + texture(film, share + vec2(-near.x, near.y)).rgb) / 6.0;
	float light = dot(seen, vec3(0.3, 0.55, 0.15));
	vec3 tinted = club_color(light * 1.2) * light * 1.4;
	// White is no light for a club: it takes the colors of the moment, and does not blind anybody.
	float white = light * (1.0 - smoothstep(0.1, 0.6, max(seen.r, max(seen.g, seen.b)) - min(seen.r, min(seen.g, seen.b))));
	return mix(seen, tinted, 0.28 + 0.5 * white) / (1.0 + 0.9 * light) * (0.95 + 0.8 * club_beat.y) + club_color(at.x + at.y) * 0.035;
}

void fragment() {
	vec2 cell = floor(own_place.xy / PITCH + COUNT * 0.5);
	vec3 color = picture(cell, club_beat.x);
	// Each sequin is a small dome that catches its own light.
	vec2 within = fract(own_place.xy / PITCH + COUNT * 0.5) - 0.5;
	color = mix(color, film_at(cell, within), film_share);
	float dome = 1.0 - dot(within, within) * 2.4;
	float side = max(dot(NORMAL, VIEW), 0.0);
	ALBEDO = color * dome * (0.55 + 0.6 * side) * mix(0.40 + 0.38 * club_beat.z, 1.30, film_share);
}
