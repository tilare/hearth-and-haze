shader_type spatial;
render_mode cull_back, depth_draw_never;
// A globe of glass with water in it. What is inside is seen through the water, a little bent
// and a little greener. Above the waterline one looks down on the surface.

#include "res://trips/reality.gdshaderinc"
#include "res://props/aquarium_water.gdshaderinc"

/// Above this there is no glass: the neck is open.
uniform float open_above = 100.0;

varying vec3 local;
varying vec3 local_eye;

void vertex() {
	local = VERTEX;
	local_eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	if (local.y > open_above) {
		discard;
	}
	vec3 into = normalize(local - local_eye);
	vec3 outward = normalize(local);
	float facing = clamp(-dot(into, outward), 0.0, 1.0);
	// How far the view runs through the globe.
	float through = 2.0 * globe_radius * facing;
	float here = surface_height(local.xz) + 0.0015 * sin(TIME * 1.7 + local.x * 22.0);
	float wet = smoothstep(here + 0.002, here - 0.002, local.y);
	vec3 bent = (VIEW_MATRIX * MODEL_MATRIX * vec4(outward, 0.0)).xyz;
	vec2 shift = -bent.xy * (1.0 - facing) * 0.045 * mix(0.3, 1.0, wet);
	vec3 behind = textureLod(screen, SCREEN_UV + shift, 0.0).rgb;
	float murk = wet * (1.0 - exp(-through * 0.75));
	// Light that wanders over the water, brighter toward the surface.
	vec3 p = local * 9.0;
	float web = trip_noise(p + vec3(TIME * 0.25, TIME * 0.12, 0.0)) - trip_noise(p * 1.1 + vec3(0.0, TIME * 0.17, TIME * 0.21));
	web = pow(1.0 - min(abs(web) * 3.2, 1.0), 5.0);
	vec3 color = mix(behind, water * 0.34, murk);
	color += water * web * wet * 0.10 * smoothstep(-0.5, 0.35, local.y);
	float ahead = to_surface(local, into);
	if (ahead > 0.0 && ahead < through) {
		vec3 spot = local + into * ahead;
		if (wet < 0.5) {
			// Dry glass, and the water behind it.
			float eye = length(local - local_eye) + ahead;
			color = mix(look_down(spot, into, eye, SCREEN_UV, INV_PROJECTION_MATRIX, mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX)), color, wet);
		} else {
			// From below, the surface is a mirror that has nothing but water to show.
			vec2 slope = ripples(spot.xz);
			float shallow = 1.0 - clamp(into.y + 0.5 * dot(into.xz, slope), 0.0, 1.0);
			color = mix(color, water * (0.42 + 0.9 * abs(slope.x)), smoothstep(0.25, 0.75, shallow) * 0.55 * wet);
		}
	}
	float edge = pow(1.0 - facing, 3.0);
	color += vec3(0.55, 0.85, 0.88) * (edge * 0.13 + smoothstep(0.006, 0.0, abs(local.y - here)) * 0.16);
	ALBEDO = vec3(0.0);
	EMISSION = color;
	ROUGHNESS = 0.06;
	SPECULAR = 0.6;
}
