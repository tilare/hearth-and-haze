shader_type spatial;
render_mode cull_back, depth_draw_never, shadows_disabled;
// Whatever they are kept in. Darker where one looks through more of it.

instance uniform vec3 hue : source_color = vec3(0.55, 0.62, 0.25);
/// Ink, or annoyance.
instance uniform float cloudy = 0.0;
#include "res://trips/reality.gdshaderinc"

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float side = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float swirl = trip_noise(vec3(local.xz * 40.0, local.y * 30.0 - TIME * 0.4) + trip_noise(local * 60.0 + TIME * 0.3) * 1.5);
	float murk = clamp(cloudy * (0.55 + 0.75 * swirl), 0.0, 1.0);
	ALBEDO = mix(hue, vec3(0.02, 0.012, 0.035), murk);
	EMISSION = hue * 0.05 * (1.0 - murk);
	ROUGHNESS = 0.2;
	ALPHA = mix(0.11 + 0.42 * side * side, 0.96, murk);
}
