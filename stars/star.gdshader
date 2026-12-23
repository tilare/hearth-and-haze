shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled, skip_vertex_transform;
// One star of the dome. INSTANCE_CUSTOM holds its size, twinkle, warmth and highlight.
#include "res://stars/veil.gdshaderinc"

/// Half the width of the largest star, glow included, in radians.
const float SPREAD = 0.017;

varying vec4 traits;
varying float seen;

void vertex() {
	vec3 center = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 toward = center - CAMERA_POSITION_WORLD;
	traits = INSTANCE_CUSTOM;
	seen = unveiled(normalize(toward));
	float size = SPREAD * mix(0.45, 1.0, traits.x) * (1.0 + 0.35 * traits.w);
	VERTEX = (VIEW_MATRIX * vec4(center, 1.0)).xyz + vec3(VERTEX.xy * 2.0 * size * length(toward), 0.0);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float from_center = length(p);
	float twinkle = 0.86 + 0.14 * sin(seconds * (1.3 + traits.y * 2.4) + traits.y * 40.0);
	// The warm star glows up slowly every so often, as if somebody took a long, calm breath.
	float breath = traits.z * pow(max(sin(seconds * 0.16), 0.0), 6.0);
	float core = smoothstep(0.17, 0.06, from_center);
	float halo = pow(max(1.0 - from_center, 0.0), 4.0) * (0.35 + breath);
	vec2 spike = abs(p);
	float rays = max(1.0 - from_center, 0.0) * (exp(-spike.x * 46.0) + exp(-spike.y * 46.0)) * 0.4 * traits.x;
	float ring = smoothstep(0.05, 0.02, abs(from_center - 0.62)) * traits.w * 0.55;
	vec3 color = mix(vec3(0.80, 0.88, 1.0), vec3(1.0, 0.94, 0.86), fract(traits.y * 7.0));
	color = mix(color, vec3(1.0, 0.36, 0.20), traits.z);
	float light = (core * (0.55 + traits.x) + halo + rays) * twinkle * (1.0 + 1.2 * breath) * traits.x;
	ALBEDO = color * light * (1.0 + traits.w * 0.8) + vec3(1.0, 0.84, 0.55) * ring;
	ALPHA = seen;
}
