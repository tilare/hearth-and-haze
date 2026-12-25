shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// A puff of steam from the engine: soft, uneven, and gone before it touches anything.
#include "res://trips/reality.gdshaderinc"
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

varying float seed;
varying vec4 shade;

void vertex() {
	seed = fract(INSTANCE_CUSTOM.x * 0.159 + float(INSTANCE_ID) * 0.37);
	shade = COLOR;
	// Faces the eyes, turned by the angle of the particle.
	float size = length(MODEL_MATRIX[0].xyz);
	float turned = INSTANCE_CUSTOM.x;
	vec2 at = mat2(vec2(cos(turned), sin(turned)), vec2(-sin(turned), cos(turned))) * VERTEX.xy;
	vec3 middle = (VIEW_MATRIX * MODEL_MATRIX[3]).xyz;
	MODELVIEW_MATRIX = mat4(1.0);
	VERTEX = middle + vec3(at * size, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 from = (UV - 0.5) * 2.0;
	float cloud = trip_noise(vec3(from * 2.1, seed * 40.0)) * 0.65 + trip_noise(vec3(from * 5.0, seed * 70.0)) * 0.35;
	float body = smoothstep(1.0, 0.15, length(from) + (0.5 - cloud) * 0.75);
	float behind = textureLod(depth_texture, SCREEN_UV, 0.0).r;
	vec4 there = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, behind, 1.0);
	float gap = VERTEX.z - there.z / there.w;
	float near = smoothstep(0.03, 0.12, -VERTEX.z);
	ALBEDO = shade.rgb * mix(0.55, 0.85, clamp(0.5 - from.y * 0.35 + (cloud - 0.5) * 0.4, 0.0, 1.0));
	ALPHA = shade.a * body * smoothstep(0.0, 0.04, gap) * near;
}
