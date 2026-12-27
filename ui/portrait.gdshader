shader_type canvas_item;
// A small round picture of the wizard: a plum evening behind them, light from below, a brass rim.

uniform vec4 low : source_color = vec4(0.42, 0.23, 0.36, 1.0);
uniform vec4 high : source_color = vec4(0.13, 0.08, 0.19, 1.0);
uniform vec4 rim : source_color = vec4(0.85, 0.58, 0.25, 1.0);

void fragment() {
	vec2 from = UV * 2.0 - 1.0;
	float far = length(from);
	float soft = fwidth(far);
	vec4 seen = texture(TEXTURE, UV);
	vec3 behind = mix(high.rgb, low.rgb, smoothstep(-0.9, 1.0, from.y));
	behind += low.rgb * 0.35 * exp(-dot(from - vec2(0.0, 0.62), from - vec2(0.0, 0.62)) * 5.0);
	vec3 whole = mix(behind, seen.rgb, seen.a);
	whole *= 1.0 - 0.35 * smoothstep(0.72, 0.98, far);
	whole = mix(whole, rim.rgb, smoothstep(0.965 - soft, 0.965, far));
	COLOR = vec4(whole, 1.0 - smoothstep(1.0 - soft, 1.0, far)) * COLOR;
}
