shader_type canvas_item;
// The inside of a telescope: a round view with a brass rim, and a small mark in the middle.

/// Of the round view, as a part of the screen's height.
uniform float radius = 0.47;
uniform float on_star : hint_range(0.0, 1.0) = 0.0;
uniform float stargazing : hint_range(0.0, 1.0) = 0.0;

/// The dark glass, which swings in from the side before the sun.
uniform float dark_glass : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 size = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 p = (SCREEN_UV - 0.5) * vec2(size.x / size.y, 1.0);
	float from_center = length(p);
	float outside = smoothstep(radius - 0.004, radius, from_center);
	// The edge of the lens gathers a little darkness.
	float shade = smoothstep(radius * 0.72, radius, from_center) * 0.55;
	float rim = smoothstep(0.007, 0.0, abs(from_center - radius - 0.006)) * smoothstep(0.02, 0.1, radius);
	vec3 brass = vec3(0.72, 0.47, 0.20) * (0.35 + 0.65 * smoothstep(-0.5, 0.5, p.x * 0.6 - p.y));
	vec3 color = mix(vec3(0.02, 0.012, 0.028), brass, rim * 0.6);
	float alpha = max(outside, shade);
	if (dark_glass > 0.0) {
		float from_glass = length(p - vec2(1.0 - dark_glass, (1.0 - dark_glass) * 0.35) * 1.15);
		float frame = smoothstep(0.011, 0.004, abs(from_glass - radius * 1.01)) * (1.0 - outside);
		float behind = smoothstep(radius, radius - 0.004, from_glass) * (1.0 - smoothstep(0.75, 1.0, dark_glass));
		color = mix(mix(color, vec3(0.05, 0.022, 0.008), behind), brass * 0.8, frame);
		alpha = max(alpha, max(frame, behind * 0.92));
	}
	// The mark steps back when there is a star to look at.
	float mark_size = mix(0.0035, 0.0, on_star);
	float mark = smoothstep(mark_size + 0.0012, mark_size, from_center) * (1.0 - on_star) * mix(0.35, 0.8, stargazing);
	color = mix(color, vec3(1.0, 0.86, 0.62), mark * (1.0 - outside));
	COLOR = vec4(color, max(alpha, mark));
}
