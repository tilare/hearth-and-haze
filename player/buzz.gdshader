shader_type canvas_item;
// Soft focus toward the edges, a warm tint and a gentle bloom.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float haze : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float edge = smoothstep(0.12, 0.75, distance(SCREEN_UV, vec2(0.5)));
	vec3 sharp = textureLod(screen, SCREEN_UV, 0.0).rgb;
	vec3 soft = textureLod(screen, SCREEN_UV, 2.2).rgb * 0.6 + textureLod(screen, SCREEN_UV, 3.4).rgb * 0.4;
	vec3 color = mix(sharp, soft, amount * mix(0.12, 0.85, edge));
	color += max(soft - 0.35, 0.0) * 0.45 * amount;
	color *= mix(vec3(1.0), vec3(1.10, 1.0, 0.84), amount);
	color = mix(color, vec3(dot(color, vec3(0.3, 0.5, 0.2))) * vec3(1.02, 1.0, 0.98) + 0.015, haze * 0.12);
	COLOR = vec4(color * (1.0 - edge * 0.22 * amount), 1.0);
}
