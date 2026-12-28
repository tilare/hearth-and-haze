shader_type spatial;
// Wax of the little candles: the flame above shines down through it, so it glows from within.

/// How much light comes through.
uniform float glows : hint_range(0.0, 2.0) = 0.5;
uniform vec3 flame : source_color = vec3(1.0, 0.72, 0.42);

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0)) * 1.6;
	ALBEDO = paint * 0.55;
	ROUGHNESS = 0.45;
	EMISSION = paint * flame * glows;
}
