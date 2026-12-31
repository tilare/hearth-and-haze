shader_type canvas_item;
// The valley, drifting slowly, darker where there is something to read.

/// Where the picture is right now, in shares of its size.
uniform vec2 drift = vec2(0.0);
/// The picture is a little larger than the window, so that it can drift.
uniform float room : hint_range(0.0, 0.2) = 0.035;

void fragment() {
	vec2 at = mix(vec2(room), vec2(1.0 - room), UV) + drift * room;
	vec3 color = texture(TEXTURE, at).rgb;
	// By the window, not by the picture, of which a wide or tall window shows only a part.
	float left = 1.0 - smoothstep(0.0, 0.62, SCREEN_UV.x);
	float low = smoothstep(0.42, 0.85, SCREEN_UV.y);
	float high = 1.0 - smoothstep(0.0, 0.4, SCREEN_UV.y);
	float dark = clamp(left * (0.34 + 0.62 * low + 0.14 * high) + 0.10 * low, 0.0, 0.85);
	COLOR = vec4(mix(color, vec3(0.055, 0.028, 0.080), dark), 1.0);
}
