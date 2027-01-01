shader_type spatial;
render_mode specular_disabled;
// River and lake, seen from high above: shallow and clear at the edge, deep in the middle, with the sky on it,
// long ripples that run along with the stream, foam at the banks and slow glitter.
// Paint of the mesh (dev/props36/ground.py): red how deep, green how far from the shore, blue and alpha where it runs.

uniform vec3 deep : source_color = vec3(0.07, 0.22, 0.29);
uniform vec3 shallow : source_color = vec3(0.32, 0.52, 0.46);
uniform vec3 sky_color : source_color = vec3(0.6, 0.7, 0.8);
uniform vec3 sun_color : source_color = vec3(1.0);
uniform float glitter = 1.0;
uniform float seconds = 0.0;
global uniform float snow_cover;
#include "res://trips/reality.gdshaderinc"
#include "res://trips/islands.gdshaderinc"
#include "res://room/land.gdshaderinc"
#include "res://climate/rain_rings.gdshaderinc"
#include "res://climate/heaven.gdshaderinc"
#include "res://climate/aurora.gdshaderinc"
global uniform float rain_now;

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

/// Ripples stretched along the stream and carried by it. Two of these take turns, or it would tear in the bends.
float ripples(vec2 p, vec2 way, float passed) {
	vec2 q = vec2(dot(p, way), dot(p, vec2(-way.y, way.x)));
	q.x -= passed;
	return trip_noise(vec3(q * vec2(0.11, 0.42), 1.0)) * 0.6 + trip_noise(vec3(q * vec2(0.34, 1.1), 5.0)) * 0.4;
}

void fragment() {
	vec2 way = COLOR.ba * 2.0 - 1.0;
	float speed = clamp(length(way), 0.0, 1.0);
	way = way / max(length(way), 0.001);
	float beat = seconds * 0.09;
	float first = fract(beat);
	float second = fract(beat + 0.5);
	float run = mix(ripples(place.xz, way, first * 16.0 * speed), ripples(place.xz + 40.0, way, second * 16.0 * speed), abs(first - 0.5) * 2.0);

	float grazing = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.5);
	float depth = COLOR.r;
	float edge = (COLOR.g - 0.25) * 16.0;
	vec3 color = mix(shallow, deep, smoothstep(0.10, 0.85, depth + (run - 0.5) * 0.25));
	color = mix(color, sky_color, 0.20 + 0.62 * grazing + (run - 0.5) * 0.30);
	// Foam: a thin line that breathes at the bank, and loose streaks in the current.
	float lap = 0.9 + 0.7 * sin(seconds * 0.5 + place.x * 0.21 + place.z * 0.17) + (run - 0.5) * 3.0;
	float foam = smoothstep(1.0, 0.2, abs(edge - lap)) * 0.45;
	foam += smoothstep(0.66, 0.76, run) * speed * 0.16;
	color = mix(color, vec3(0.86, 0.90, 0.90) * (0.45 + 0.55 * dot(sky_color, vec3(0.33))), foam);

	// Glints that catch the light one after another, larger than life so they read from up here.
	vec2 grid = place.xz * vec2(0.34, 0.80) + vec2(sin(place.z * 0.21), sin(place.x * 0.17)) * 0.8;
	grid.x += cell(vec2(floor(grid.y), 3.0)) * 7.0;
	vec2 inside = (fract(grid) - 0.5) * 2.0;
	float ripple = smoothstep(1.0, 0.15, length(inside * vec2(1.0, 1.5 + inside.x * inside.x)));
	float spark = ripple * pow(max(sin(seconds * (0.5 + cell(grid) * 0.9) + cell(grid + 17.0) * TAU), 0.0), 14.0);
	if (rain_now > 0.0) {
		// Rain takes the shine off the water and covers it with rings, wider than real ones for the same reason.
		float pixel = length(fwidth(place.xz));
		float rings = rain_rings(place.xz * 0.42, TIME * 0.8, rain_now).z * smoothstep(1.0, 0.3, pixel);
		color = mix(color, sky_color * 0.78, rain_now * 0.30);
		color += sky_color * rings * 0.34;
	}
	vec3 light = land_light(place);
	color *= mix(vec3(1.0), light, 0.35);
	color += sun_color * spark * glitter * 0.30 * light.g;
	color = mix(color, vec3(0.66, 0.75, 0.86) * (0.72 + 0.50 * smoothstep(0.3, 0.7, run)), snow_cover * 0.75);
	ALBEDO = color * 0.35;
	EMISSION = color * 0.42 * (0.35 + 0.65 * dot(sky_color, vec3(0.33)));
	ROUGHNESS = 0.6;
	if (sun_shine.r + moon_shine.r > 0.001) {
		// Sun and moon lay a path of glints across it, wherever nothing throws a shadow.
		vec3 to_eye = normalize(CAMERA_POSITION_WORLD - place);
		float open = 1.0 - clamp((1.0 - light.g) / max((1.0 - land_shade.g) * land_shade.a, 0.02), 0.0, 1.0);
		open *= (1.0 - 0.75 * snow_cover) * (1.0 - 0.8 * rain_now) * smoothstep(0.0, 0.25, COLOR.g + COLOR.r);
		if (sun_shine.r > 0.001) {
			EMISSION += sun_shine.rgb * glitter_path(place, to_eye, sun_way.xyz, 0.095, seconds) * open * 2.1;
		}
		if (moon_shine.r > 0.001) {
			// A thin moon only draws a thread.
			float full = 1.0 - abs(moon_shine.a - 0.5) * 2.0;
			EMISSION += moon_shine.rgb * glitter_path(place, to_eye, moon_way.xyz, mix(0.030, 0.080, full), seconds * 0.8) * open * mix(0.35, 0.80, full);
		}
	}
	if (aurora_state.x > 0.002) {
		// The curtains stand upside down in it, drawn long by the ripples.
		vec3 back = reflect(normalize(place - CAMERA_POSITION_WORLD), vec3(0.0, 1.0, 0.0));
		back = normalize(back + vec3((run - 0.5) * 0.05, (run - 0.5) * 0.34, 0.0));
		EMISSION += aurora_curtains(back, 7, 0.5) * (0.30 + 0.45 * grazing) * (1.0 - 0.75 * snow_cover);
	}
	if (trip_cosmos > 0.0) {
		// On Star Tincture it is the Milky Way.
		ALBEDO *= 1.0 - TRIP_OPENED;
		EMISSION = mix(EMISSION, trip_milky_way(place, TIME), TRIP_OPENED);
	}
}
