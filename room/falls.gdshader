shader_type spatial;
render_mode cull_disabled, specular_disabled, depth_draw_never;
// Where the river comes down into the valley: strands of white water that fall, break at a ledge and vanish in spray.
// UV is across and meters from the top; blue paint is 1 for the sheet of spray before its foot (dev/props36/range.py).

uniform vec3 sky_color : source_color = vec3(0.6, 0.7, 0.8);
uniform float seconds = 0.0;
/// 1 in a hard winter: it slows down and turns to ice.
global uniform float snow_cover;
#include "res://trips/reality.gdshaderinc"
#include "res://trips/islands.gdshaderinc"
#include "res://room/land.gdshaderinc"

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (trip_islands > 0.0) {
		VERTEX += isle_shift(isle_find(UV2).x, UV2, TIME);
	}
}

void fragment() {
	float light = 0.10 + 0.90 * dot(sky_color, vec3(0.33));
	vec3 white = mix(vec3(0.93, 0.96, 0.98), sky_color, 0.22);
	float across = abs(UV.x - 0.5) * 2.0;
	if (COLOR.b > 0.5) {
		// Spray climbs slowly out of the pool and thins out.
		vec2 p = vec2(UV.x * 5.0, UV.y * 2.6 - seconds * 0.05);
		float cloud = trip_noise(vec3(p, seconds * 0.06)) * 0.6 + trip_noise(vec3(p * 2.3, seconds * 0.09 + 5.0)) * 0.4;
		ALPHA = smoothstep(0.18, 0.75, cloud + 0.25 - UV.y * 0.75) * smoothstep(1.0, 0.25, across) * smoothstep(1.0, 0.5, UV.y) * 0.62;
		ALBEDO = white * 0.4;
		EMISSION = white * 0.42 * light;
	} else {
		float fallen = UV.y;
		float strand = trip_noise(vec3(UV.x * 9.0, fallen * 0.045 - seconds * 0.42, 2.0));
		float thread = trip_noise(vec3(UV.x * 26.0, fallen * 0.11 - seconds * 0.85, 7.0));
		float burst = trip_noise(vec3(UV.x * 5.0, fallen * 0.16 - seconds * 0.60, 11.0));
		float body = strand * 0.5 + thread * 0.3 + burst * 0.2;
		vec3 color = mix(vec3(0.42, 0.60, 0.68), white, smoothstep(0.30, 0.62, body));
		color = mix(color, vec3(0.72, 0.84, 0.94), snow_cover * 0.35);
		vec3 shade = mix(vec3(1.0), range_light(place), 0.45);
		ALPHA = smoothstep(1.0, 0.72, across + (strand - 0.5) * 0.55) * smoothstep(0.12, 0.42, body + 0.18);
		ALBEDO = color * 0.40 * shade;
		EMISSION = color * 0.40 * light * shade;
	}
	ROUGHNESS = 1.0;
	if (trip_cosmos > 0.0) {
		ALBEDO *= 1.0 - TRIP_OPENED;
		EMISSION = mix(EMISSION, vec3(0.55, 0.50, 1.0) * (0.3 + 0.5 * COLOR.r), TRIP_OPENED);
	}
}
