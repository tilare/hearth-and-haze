shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
// Steam over the hot tub: soft torn puffs that always face the camera. As bright as the sky lets it be.
#include "res://trips/reality.gdshaderinc"

uniform vec3 tint : source_color = vec3(0.8);
uniform float strength = 1.0;

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;

/// Middle and radius of the dome over the tub, which the steam does not leave. 0 without one.
global uniform vec4 tub_dome;

// The height of the water, below which nothing may be cut off.
const float WATER = 0.80;

varying float seed;

void vertex() {
	seed = INSTANCE_CUSTOM.x + float(INSTANCE_ID) * 1.37;
	float size = length(MODEL_MATRIX[0].xyz);
	mat4 facing = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * facing * mat4(vec4(size, 0.0, 0.0, 0.0), vec4(0.0, size, 0.0, 0.0), vec4(0.0, 0.0, size, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float soft = 1.0 - smoothstep(0.0, 1.0, length(p));
	float torn = trip_noise(vec3(p * 1.7 + seed, TIME * 0.22 + seed)) * 0.65 + trip_noise(vec3(p * 4.3 - seed, TIME * 0.35)) * 0.35;
	ALBEDO = tint * COLOR.rgb;
	// Fades before it touches water or wood, so no puff is cut off by them.
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_texture, SCREEN_UV).r, 1.0);
	float room = smoothstep(0.0, 0.22, VERTEX.z - behind.z / behind.w);
	vec3 place = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float height = place.y;
	if (tub_dome.w > 0.0) {
		soft *= smoothstep(tub_dome.w, tub_dome.w - 0.25, distance(place, tub_dome.xyz));
	}
	soft *= room * smoothstep(WATER, WATER + 0.16, height);
	// Never thick right before the eyes.
	ALPHA = clamp(soft * smoothstep(0.28, 0.75, torn) * COLOR.a * strength, 0.0, 1.0) * smoothstep(0.15, 0.9, -VERTEX.z);
}
