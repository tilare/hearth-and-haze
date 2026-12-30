shader_type spatial;
// The great tree of Wisecaps: wood and leaves of light. The paint of the mesh says when a place appears
// (red), how bright it is (green), and gives each strand and leaf a number of its own (blue).
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never;

#include "res://trips/reality.gdshaderinc"
#include "res://trips/living.gdshaderinc"

uniform float grown : hint_range(0.0, 1.0) = 0.0;
uniform float gone : hint_range(0.0, 1.0) = 0.0;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
uniform bool leaves = false;
uniform vec3 deep : source_color = vec3(0.10, 0.46, 0.36);
uniform vec3 warm : source_color = vec3(1.0, 0.70, 0.30);
/// Nobody is shut in: it is thinnest this close to the eyes.
const vec2 THIN = vec2(0.25, 1.7);

varying vec3 place;
varying vec3 own;

void vertex() {
	own = VERTEX;
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float high = clamp(VERTEX.y / 4.0, 0.0, 1.0);
	vec3 shift = vec3(sin(TIME * 0.45 + VERTEX.y * 0.8), 0.0, cos(TIME * 0.38 + VERTEX.y * 0.7)) * 0.045 * high;
	if (leaves) {
		// One after another they come loose and sail down.
		float mine = COLOR.b;
		float fall = clamp((gone * 1.5 - mine * 0.5) / 1.0, 0.0, 1.0);
		shift.y -= fall * fall * (VERTEX.y - 0.05);
		shift.xz += fall * vec2(sin(TIME * 0.9 + mine * 60.0), cos(TIME * 0.8 + mine * 47.0)) * 0.42;
		shift += vec3(sin(TIME * 1.3 + mine * 90.0), sin(TIME * 1.7 + mine * 70.0), 0.0) * 0.012;
	}
	VERTEX += shift;
	place += shift;
}

void fragment() {
	float when = clamp(COLOR.r, 0.0, 0.97);
	float appears = smoothstep(when - 0.02, when + 0.07, grown * 1.08);
	// The growing tip is brightest.
	float tip = appears * (1.0 - smoothstep(when + 0.05, when + 0.22, grown * 1.08));
	float facing = abs(dot(normalize(NORMAL), VIEW));
	float rim = pow(1.0 - facing, 1.6);
	float away = distance(place, CAMERA_POSITION_WORLD);
	float thin = smoothstep(THIN.x, THIN.y, away);
	// Sap: light that climbs along the strands.
	float climb = pow(0.5 + 0.5 * sin(own.y * 5.0 - TIME * 1.7 + COLOR.b * 30.0 + trip_noise(own * 4.0) * 5.0), 5.0);
	float grain = trip_noise(vec3(own.x * 30.0, own.y * 4.0, own.z * 30.0));
	vec2 curl = living_curls(own * 0.8 + 3.0, TIME);
	vec3 shade = mix(deep, warm, clamp(own.y / 4.2 * 0.8 + climb * 0.45 + 0.12 * curl.x, 0.0, 1.0));
	float light;
	if (leaves) {
		shade = mix(living_palette(COLOR.b * 0.5 + own.y * 0.1 + TIME * 0.02) * 1.1, warm, 0.30);
		light = (0.07 + 0.24 * COLOR.g) * (0.75 + 0.25 * sin(TIME * 0.7 + COLOR.b * 50.0) + 0.5 * trip_pulse) * smoothstep(0.02, 0.35, place.y) * (1.0 - smoothstep(0.8, 1.0, gone));
	} else {
		light = (0.09 + 0.40 * rim + 0.20 * climb + 0.14 * curl.y) * (0.6 + 0.8 * grain) * (1.0 - smoothstep(0.0, 0.75, gone + (1.0 - when) * 0.15));
	}
	light += tip * (leaves ? 0.30 : 0.55);
	ALBEDO = shade * light * appears * thin * strength;
}
