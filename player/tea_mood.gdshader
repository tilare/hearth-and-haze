shader_type canvas_item;
render_mode blend_mul;
// A breath of color around the edges of the view. It only filters light, so dark
// places stay dark.

uniform vec3 tint : source_color = vec3(1.0, 0.8, 0.5);
uniform float amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float edge = smoothstep(0.15, 0.85, distance(UV, vec2(0.5)) * 1.25);
	float drift = 0.88 + 0.12 * sin(TIME * 0.6 + UV.x * 3.0);
	vec3 filter_color = tint / max(max(tint.r, tint.g), max(tint.b, 0.01));
	COLOR = vec4(mix(vec3(1.0), filter_color, amount * mix(0.22, 1.0, edge) * drift), 1.0);
}
