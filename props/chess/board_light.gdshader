shader_type spatial;
// Light on the squares of the chessboard: where one points, where a piece may go, the last move,
// a king in check. One quad over the board; props/chessboard.gd says what glows.
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;

/// By square, a1 first: color, and how strongly it glows.
uniform vec4 marks[64];
uniform float brightness = 0.9;

void fragment() {
	// h1 is at the right end of the last row.
	vec2 at = UV * 8.0;
	ivec2 cell = clamp(ivec2(floor(at)), ivec2(0), ivec2(7));
	vec4 mark = marks[cell.x + 8 * (7 - cell.y)];
	vec2 inside = fract(at) - 0.5;
	// A square with soft, round corners, brighter toward its edge.
	float edge = length(max(abs(inside) - 0.30, 0.0)) - 0.15;
	float shape = smoothstep(0.03, -0.03, edge);
	float rim = smoothstep(-0.14, 0.0, edge);
	ALBEDO = mark.rgb * brightness * (0.75 + 0.45 * rim);
	ALPHA = clamp(mark.a * shape * (0.45 + 0.55 * rim), 0.0, 1.0);
}
