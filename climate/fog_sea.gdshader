shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// On a misty day fog fills the valley like a sea: long swells and round billows, lit from the side of the
// sun, out of which hills, towers and treetops rise.
#include "res://trips/reality.gdshaderinc"

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 lit : source_color = vec3(1.0);
uniform vec3 shade : source_color = vec3(0.6);
uniform vec3 far_color : source_color = vec3(0.8);
uniform vec3 toward_light = vec3(0.0, 1.0, 0.0);
uniform float seconds = 0.0;
/// Height of the largest billows, in meters.
uniform float swell = 9.0;

varying vec3 place;

float height_at(vec2 p) {
	float wide = texture(noise, p / 610.0 + vec2(seconds * 0.0011, 0.0)).r;
	float broad = texture(noise, p / 230.0 + vec2(seconds * 0.0026, seconds * 0.0009)).r;
	// Round on top, narrow between.
	float heads = 1.0 - abs(texture(noise, p / 104.0 + vec2(seconds * 0.0050, 0.3) + broad * 0.12).r * 2.0 - 1.0);
	return (wide * 0.9 + broad * 0.65 + heads * heads * 0.30) - 0.85;
}

float curls(vec2 p) {
	float a = 1.0 - abs(texture(noise, p / 47.0 + vec2(seconds * 0.008, 0.1)).r * 2.0 - 1.0);
	float b = 1.0 - abs(texture(noise, p / 19.0 + vec2(seconds * 0.013, 0.6)).r * 2.0 - 1.0);
	return a * 0.65 + b * 0.35;
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	place.y += height_at(place.xz) * swell;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(place, 1.0)).xyz;
}

void fragment() {
	const float STEP = 5.0;
	float far = length(VERTEX);
	float near = smoothstep(700.0, 120.0, far);
	float here = height_at(place.xz) * swell + curls(place.xz) * 1.9 * near;
	float right = height_at(place.xz + vec2(STEP, 0.0)) * swell + curls(place.xz + vec2(STEP, 0.0)) * 1.9 * near;
	float back = height_at(place.xz + vec2(0.0, STEP)) * swell + curls(place.xz + vec2(0.0, STEP)) * 1.9 * near;
	vec3 up = normalize(vec3(here - right, STEP * 0.8, here - back));
	float light = clamp(dot(up, normalize(toward_light + vec3(0.0, 0.35, 0.0))) * 0.75 + 0.25, 0.0, 1.0);
	light = mix(light, 1.0, smoothstep(0.0, 6.0, here) * 0.30);
	vec3 color = mix(shade, lit, smoothstep(0.25, 0.95, light));
	color = mix(color, far_color, smoothstep(260.0, 950.0, far) * 0.75);
	// The deeper something stands in it, the less one sees of it.
	float depth = textureLod(depth_texture, SCREEN_UV, 0.0).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	float through = max(length(behind.xyz / behind.w) - far, 0.0);
	float thick = 1.0 - exp(-through * 0.085);
	// Nothing at the foot of the tower itself, and an edge that melts away.
	float rim = smoothstep(9.0, 30.0, length(place.xz)) * smoothstep(1150.0, 900.0, length(place.xz));
	ALBEDO = color;
	ALPHA = thick * amount * rim * 0.985;
}
