shader_type spatial;
// The film in the brass ring on the rim of the tub, always ready for one more bubble.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://trips/reality.gdshaderinc"

/// Brighter when somebody looks at it.
instance uniform float power = 0.3;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float out_from_middle = length(p);
	if (out_from_middle > 1.0) {
		discard;
	}
	float swirl = trip_noise(vec3(p * 1.6, TIME * 0.25) + 2.0 * trip_noise(vec3(p * 1.1, TIME * 0.17)));
	vec3 rainbow = 0.62 + 0.38 * cos(TAU * ((swirl * 1.7 + p.y * 0.5) * vec3(1.0, 1.22, 1.46) + vec3(0.0, 0.30, 0.55)));
	ALBEDO = rainbow * (0.7 + 0.6 * power);
	ALPHA = clamp(0.16 + 0.35 * smoothstep(0.5, 1.0, out_from_middle) + 0.30 * power * (0.4 + swirl), 0.0, 0.9);
}
