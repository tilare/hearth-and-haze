shader_type canvas_item;
// The eyes' share of a trip. Everything moves slowly, and nothing flashes.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec4 tint = vec4(1.0);
uniform float softness : hint_range(0.0, 1.0) = 0.0;
uniform float color_shift : hint_range(0.0, 1.0) = 0.0;
uniform float warp : hint_range(0.0, 1.0) = 0.0;
/// The view mirrored around its middle, stronger toward the edges.
uniform float fold : hint_range(0.0, 1.0) = 0.0;
/// Richer colors, and a warm light that comes in from the edges.
uniform float warmth : hint_range(0.0, 1.0) = 0.0;
/// The view breathes with the music, the more the further from its middle.
uniform float swell : hint_range(0.0, 1.0) = 0.0;
uniform float sway : hint_range(0.0, 1.0) = 1.0;
/// Whether colors come back paler from this one, not richer.
uniform float pale = 0.0;
uniform float afterglow : hint_range(0.0, 1.0) = 0.0;

vec3 turn_hue(vec3 color, float angle) {
	const vec3 GRAY = vec3(0.57735);
	return color * cos(angle) + cross(GRAY, color) * sin(angle) + GRAY * dot(GRAY, color) * (1.0 - cos(angle));
}

void fragment() {
	vec2 from_center = SCREEN_UV - 0.5;
	float edge = smoothstep(0.15, 0.75, length(from_center));
	// Straight ahead stays still, which keeps this comfortable.
	vec2 wave = vec2(sin(SCREEN_UV.y * 7.0 + TIME * 0.55), sin(SCREEN_UV.x * 6.0 - TIME * 0.47));
	vec2 uv = SCREEN_UV + wave * 0.010 * warp * edge;

	uv -= from_center * 0.011 * swell * sway * edge;
	if (fold > 0.0) {
		vec2 shape = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
		vec2 p = from_center * shape;
		float part = TAU / 6.0;
		float turned = TIME * 0.06;
		float a = abs(mod(atan(p.y, p.x) + turned + part * 0.5, part) - part * 0.5) - turned * 0.5;
		vec2 mirrored = length(p) * vec2(cos(a), sin(a)) / shape + 0.5;
		uv = mix(uv, clamp(mirrored, 0.002, 0.998), fold * 0.85 * smoothstep(0.10, 0.55, length(p)));
	}

	vec2 split = from_center * 0.012 * color_shift * edge;
	vec3 sharp = vec3(
			textureLod(screen, uv + split, 0.0).r,
			textureLod(screen, uv, 0.0).g,
			textureLod(screen, uv - split, 0.0).b);
	float blur = max(softness, afterglow * 0.55);
	vec3 soft = textureLod(screen, uv, 2.0).rgb * 0.6 + textureLod(screen, uv, 3.5).rgb * 0.4;
	vec3 color = mix(sharp, soft, blur * mix(0.06, 0.6, edge));
	color += max(soft - 0.4, 0.0) * 0.4 * blur;

	float angle = sin(TIME * 0.16 + from_center.x * 2.2 + from_center.y * 1.4) * 0.5 * color_shift;
	color = turn_hue(color, angle * mix(0.55, 1.0, edge));
	float gray = dot(color, vec3(0.3, 0.55, 0.15));
	color = mix(vec3(gray), color, 1.0 + 0.35 * color_shift + 0.24 * warmth + mix(0.22, -0.30, pale) * afterglow);
	color *= tint.rgb * mix(vec3(1.0), mix(vec3(1.07, 1.02, 0.94), vec3(0.97, 0.98, 1.02), pale), afterglow);
	// Amber above and rose below, and no line between them.
	vec3 ember = mix(vec3(1.0, 0.36, 0.34), vec3(1.0, 0.62, 0.26), smoothstep(0.9, 0.1, SCREEN_UV.y + 0.12 * sin(SCREEN_UV.x * 3.0 + TIME * 0.2)));
	float near = edge * edge * warmth;
	color += ember * near * (0.05 + 0.07 * swell) + color * ember * near * 0.25;
	color *= 1.0 + 0.05 * swell;
	COLOR = vec4(max(color, 0.0) * (1.0 - edge * 0.16 * softness), 1.0);
}
