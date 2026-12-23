shader_type spatial;
render_mode cull_back, depth_draw_never;
// A globe of glass with water in it. What is inside is seen through the water, a little bent
// and a little greener. The middle of the globe is the origin of the mesh.

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform vec3 water : source_color = vec3(0.16, 0.50, 0.52);
uniform float globe_radius = 0.5;
/// Height of the water above the middle.
uniform float level = 0.30;
/// How much the water is moving, after a bump or a splash.
uniform float slosh = 0.0;
uniform vec2 slosh_way = vec2(1.0, 0.0);
#include "res://trips/reality.gdshaderinc"

varying vec3 local;
varying vec3 local_eye;

void vertex() {
	local = VERTEX;
	local_eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	vec3 into = normalize(local - local_eye);
	vec3 outward = normalize(local);
	float facing = clamp(-dot(into, outward), 0.0, 1.0);
	// How far the view runs through the globe.
	float through = 2.0 * globe_radius * facing;
	float here = level + slosh * dot(local.xz, slosh_way) * sin(TIME * 7.0) + 0.0015 * sin(TIME * 1.7 + local.x * 22.0);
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
	float edge = pow(1.0 - facing, 3.0);
	color += vec3(0.55, 0.85, 0.88) * (edge * 0.13 + smoothstep(0.006, 0.0, abs(local.y - here)) * 0.16);
	ALBEDO = vec3(0.0);
	EMISSION = color;
	ROUGHNESS = 0.06;
	SPECULAR = 0.6;
}
