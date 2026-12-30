shader_type spatial;
render_mode specular_disabled;
// River and lake, seen from high above: sky on the surface and slow glitter.

uniform vec3 deep : source_color = vec3(0.10, 0.21, 0.27);
uniform vec3 sky_color : source_color = vec3(0.6, 0.7, 0.8);
uniform vec3 sun_color : source_color = vec3(1.0);
uniform float glitter = 1.0;
uniform float seconds = 0.0;
global uniform float snow_cover;
#include "res://trips/reality.gdshaderinc"
#include "res://trips/islands.gdshaderinc"

varying vec3 place;

float cell(vec2 p) {
	return fract(sin(dot(floor(p), vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (trip_islands > 0.0) {
		// The river does not break: it flows on through space from one island to the next.
		vec3 isle = isle_find(place.xz);
		float mine = 0.5 + 0.5 * smoothstep(0.0, 34.0, isle.z);
		VERTEX += mix(isle_shift(isle.y, place.xz, TIME), isle_shift(isle.x, place.xz, TIME), mine);
	}
}

void fragment() {
	float grazing = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.0);
	vec3 color = mix(deep, sky_color, 0.30 + 0.6 * grazing);
	// Long soft ripples that catch the light one after another, larger than life so they read from up here.
	vec2 grid = place.xz * vec2(0.34, 0.80) + vec2(sin(place.z * 0.21), sin(place.x * 0.17)) * 0.8;
	grid.x += cell(vec2(floor(grid.y), 3.0)) * 7.0;
	vec2 inside = (fract(grid) - 0.5) * 2.0;
	float ripple = smoothstep(1.0, 0.15, length(inside * vec2(1.0, 1.5 + inside.x * inside.x)));
	float spark = ripple * pow(max(sin(seconds * (0.5 + cell(grid) * 0.9) + cell(grid + 17.0) * TAU), 0.0), 14.0);
	color *= 1.0 + 0.10 * sin(place.x * 0.13 + sin(place.z * 0.09) * 2.0) * sin(place.z * 0.11);
	color += sun_color * spark * glitter * 0.30;
	color = mix(color, vec3(0.72, 0.79, 0.88), snow_cover * 0.75);
	ALBEDO = color * 0.35;
	EMISSION = color * 0.42 * (0.35 + 0.65 * dot(sky_color, vec3(0.33)));
	ROUGHNESS = 0.6;
	if (trip_cosmos > 0.0) {
		// On Star Tincture it is the Milky Way.
		ALBEDO *= 1.0 - TRIP_OPENED;
		EMISSION = mix(EMISSION, trip_milky_way(place, TIME), TRIP_OPENED);
	}
}
