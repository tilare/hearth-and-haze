shader_type spatial;
// Glowing threads in the floor (trips/grove_threads.gd). Light runs through them toward the middle and
// back, brighter around whoever walks there, and as a wave from every step and note.
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;

#include "res://trips/reality.gdshaderinc"
#include "res://trips/living.gdshaderinc"

uniform float grown : hint_range(0.0, 1.0) = 0.0;
/// Middle and radius of each wave of light, and its strength.
uniform vec4 waves[6];
uniform float wave_strengths[6];
/// By the great tree.
uniform float called : hint_range(0.0, 1.0) = 0.0;
uniform vec3 color : source_color = vec3(0.30, 0.85, 0.66);
uniform vec3 bright : source_color = vec3(1.0, 0.86, 0.52);

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += living_swell(place, TIME) * trip_alive;
}

void fragment() {
	// They grow outward from the middle.
	float here = 1.0 - smoothstep(grown * 7.0 - 0.8, grown * 7.0, UV.y);
	// At the rim of a triangle it may be guessed a little beyond 1.
	float inward = max(1.0 - abs(UV.x), 0.0);
	float core = pow(inward, 2.5);
	float soft = pow(inward, 1.2) * 0.22;
	float run = pow(0.5 + 0.5 * sin(UV.y * 3.4 + TIME * (0.7 + 0.5 * COLOR.r) + COLOR.r * 40.0), 10.0);
	float homeward = pow(0.5 + 0.5 * sin(UV.y * 2.2 + TIME * 2.4), 4.0) * called;
	float near = 1.0 - smoothstep(0.1, 1.3, distance(place, trip_walker.xyz));
	float wave = 0.0;
	for (int i = 0; i < 6; i++) {
		float away = distance(place, waves[i].xyz) - waves[i].w;
		wave += wave_strengths[i] * smoothstep(0.55, 0.0, abs(away));
	}
	float light = 0.16 + 0.42 * run + 0.55 * near + 1.1 * wave + 0.35 * trip_pulse + 1.4 * homeward + 0.4 * called;
	vec3 shade = mix(color, bright, clamp(run * 0.5 + wave + called * 0.8, 0.0, 1.0));
	float fades = 1.0 - smoothstep(0.75, 1.0, COLOR.g);
	ALBEDO = shade * light * (core + soft) * here * fades;
}
