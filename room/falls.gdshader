shader_type spatial;
render_mode cull_disabled, specular_disabled, depth_draw_never;
// The water that feeds the river: out of the ice, down cascades into a pool, over the edge, past rocks, into spray.
// UV is across and meters below the edge (negative: upstream of it). Paint: green how steep it runs, blue 1 for sheets
// of spray, 0.8 for the rainbow that stands in it (dev/props36/range.py).

uniform vec3 sky_color : source_color = vec3(0.6, 0.7, 0.8);
uniform float seconds = 0.0;
/// How clearly the rainbow shows. Set by room/valley.gd.
uniform float rainbow : hint_range(0.0, 1.0) = 0.0;
/// 1 in a hard winter: it slows down and turns to ice.
global uniform float snow_cover;
#include "res://trips/reality.gdshaderinc"
#include "res://trips/islands.gdshaderinc"
#include "res://room/land.gdshaderinc"

/// Rocks that part the falling water: across (-1 to 1), meters below the edge, half their width across, height.
/// The same are built by ROCKS in dev/props36/range.py.
const vec4 ROCKS[3] = vec4[](vec4(-0.34, 4.0, 0.36, 2.6), vec4(0.40, 20.0, 0.34, 2.4), vec4(-0.28, 33.0, 0.34, 2.2));

varying vec3 place;
varying flat float isle_here;
varying float isle_near;
varying float isle_edge;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	isle_here = -1.0;
	isle_near = -1.0;
	isle_edge = 9999.0;
	if (trip_islands > 0.0) {
		vec3 isle = isle_find(UV2);
		isle_here = isle.x;
		isle_near = isle.x;
		isle_edge = isle.z;
		VERTEX += isle_shift(isle.x, UV2, TIME);
	}
}

void fragment() {
	float light = 0.10 + 0.90 * dot(sky_color, vec3(0.33));
	vec3 white = mix(vec3(0.93, 0.96, 0.98), sky_color, 0.22);
	float side = UV.x * 2.0 - 1.0;
	float across = abs(side);
	if (COLOR.b > 0.9) {
		// Spray climbs slowly out of the pool, leans over and thins out.
		vec2 p = vec2(UV.x * 5.0 + UV.y * 0.8 - seconds * 0.02, UV.y * 2.6 - seconds * 0.06) + COLOR.g * 17.0;
		float cloud = trip_noise(vec3(p, seconds * 0.06)) * 0.6 + trip_noise(vec3(p * 2.3, seconds * 0.09 + 5.0)) * 0.4;
		float shape = 1.0 - across * across - UV.y * UV.y * 0.9;
		ALPHA = smoothstep(0.30, 0.95, cloud * 0.75 + shape * 0.55) * smoothstep(1.0, 0.45, across) * smoothstep(1.0, 0.55, UV.y) * 0.60 * (1.0 - 0.5 * snow_cover);
		ALBEDO = white * 0.4;
		EMISSION = white * 0.42 * light;
	} else if (COLOR.b > 0.5) {
		vec2 from = vec2(side * 0.95, UV.y * 1.05 + 0.02);
		float far = length(from);
		float band = (far - 0.72) / 0.17;
		vec3 color = clamp(vec3(1.5 - abs(band - 1.0) * 2.6, 1.35 - abs(band - 0.52) * 3.2, 1.4 - abs(band - 0.10) * 3.0), 0.0, 1.0);
		float mist = trip_noise(vec3(UV.x * 4.0, UV.y * 3.0 - seconds * 0.05, seconds * 0.05));
		ALPHA = smoothstep(0.0, 0.25, band) * smoothstep(1.05, 0.80, band) * smoothstep(0.98, 0.70, UV.y + 0.15 * across) * smoothstep(0.25, 0.65, mist) * rainbow * 0.42;
		ALBEDO = vec3(0.0);
		EMISSION = (color * 0.9 + 0.12) * light;
	} else {
		float fallen = UV.y;
		float steep = COLOR.g;
		// The rocks: water piles up above, parts, and leaves a gap that closes further down.
		float gap = 0.0;
		float foam = 0.0;
		for (int i = 0; i < 3; i++) {
			float below = fallen - ROCKS[i].y;
			float off = abs(side - ROCKS[i].x + 0.03 * sin(fallen * 0.7 + seconds * 1.3));
			float half_gap = ROCKS[i].z * sqrt(clamp(1.0 - below / 5.5, 0.0, 1.0)) * (0.75 + 0.5 * trip_noise(vec3(fallen * 0.5, float(i) * 9.0, seconds * 0.6)));
			gap = max(gap, step(0.0, below) * smoothstep(half_gap + 0.03, half_gap - 0.05, off) * step(0.001, half_gap));
			foam = max(foam, exp(-pow((off - half_gap - 0.05) / 0.07, 2.0)) * smoothstep(-2.5, 0.0, below) * smoothstep(11.0, 1.0, below));
		}
		float speed = mix(0.12, 1.0, steep);
		float strand = trip_noise(vec3(UV.x * 9.0, fallen * 0.045 - seconds * 0.42, 2.0));
		float thread = trip_noise(vec3(UV.x * 26.0, fallen * 0.11 - seconds * 0.85, 7.0));
		float burst = trip_noise(vec3(UV.x * 5.0, fallen * 0.16 - seconds * 0.60, 11.0));
		float body = strand * 0.5 + thread * 0.3 + burst * 0.2 + foam * 0.35;
		vec3 color = mix(vec3(0.42, 0.60, 0.68), white, smoothstep(0.30, 0.62, body));
		// Where it lies quiet it is deep green, with the sky in it and a little foam that drifts.
		float ripple = trip_noise(vec3(place.xz * 0.9, seconds * 0.35)) * 0.5 + trip_noise(vec3(place.xz * 0.35 + 9.0, seconds * 0.2)) * 0.5;
		float drifting = trip_noise(vec3(place.xz * vec2(0.55, 0.55) + 3.0, seconds * 0.12));
		vec3 quiet = mix(vec3(0.13, 0.36, 0.40), mix(vec3(0.24, 0.50, 0.54), sky_color, 0.5), smoothstep(0.35, 0.68, ripple));
		quiet = mix(quiet, white, smoothstep(0.62, 0.72, drifting + 0.10 * across) * 0.6);
		float still = smoothstep(0.24, 0.07, steep);
		color = mix(color, quiet, still);
		color = mix(color, vec3(0.72, 0.84, 0.94), snow_cover * 0.35);
		vec3 shade = mix(vec3(1.0), range_light(place), 0.45);
		float falling = smoothstep(1.0, 0.72, across + (strand - 0.5) * 0.55) * smoothstep(0.12, 0.42, body + 0.18) * (1.0 - gap * mix(1.0, 0.45, smoothstep(0.35, 0.65, thread)));
		ALPHA = mix(falling, smoothstep(1.0, 0.90, across) * 0.93, still);
		ALBEDO = color * 0.40 * shade;
		EMISSION = color * 0.40 * light * shade;
	}
	ROUGHNESS = 1.0;
	if (trip_islands > 0.0 && isle_here >= 0.0) {
		if (isle_edge < 2.0 * ISLE_MARGIN * isle_amount(max(isle_here, 1.0)) && dot(abs(dFdx(UV2)) + abs(dFdy(UV2)), vec2(1.0)) > 0.0 || abs(isle_near - isle_here) > 0.001) {
			discard;
		}
	}
	if (trip_cosmos > 0.0) {
		ALBEDO *= 1.0 - TRIP_OPENED;
		EMISSION = mix(EMISSION, vec3(0.55, 0.50, 1.0) * (0.3 + 0.5 * COLOR.r), TRIP_OPENED);
	}
}
