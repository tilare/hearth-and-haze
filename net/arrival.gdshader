shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// The light somebody arrives in: a circle of moons and stars on the floor (kind 0), and the ribbons
// that rise from it (kind 1). Drawn with formulas, so nothing is ever on it but light.

uniform int kind = 0;
/// How far the circle has been drawn, and how strongly all of it shines.
uniform float open = 0.0;
uniform float strength = 0.0;
uniform vec3 magic : source_color = vec3(0.16, 0.78, 0.72);
uniform vec3 warm : source_color = vec3(1.0, 0.62, 0.22);

float ring(float r, float at, float wide) {
	float edge = fwidth(r) + 0.004;
	return 1.0 - smoothstep(wide, wide + edge, abs(r - at));
}

float star(vec2 p, float size) {
	float turn = atan(p.x, p.y);
	float point = abs(fract(turn / TAU * 5.0 + 0.5) - 0.5) * 2.0;
	float edge = fwidth(p.y) + 0.004;
	return 1.0 - smoothstep(-edge, edge, length(p) - size * mix(1.0, 0.42, point));
}

float moon(vec2 p, float size) {
	float edge = fwidth(p.y) + 0.004;
	return 1.0 - smoothstep(-edge, edge, max(length(p) - size, size * 0.86 - length(p - vec2(size * 0.42, size * 0.12))));
}

float circle(vec2 p) {
	float r = length(p);
	// It is drawn around, beginning at the back.
	float turn = atan(p.x, p.y) / TAU + 0.5;
	float drawn = 1.0 - smoothstep(open * 1.1 - 0.1, open * 1.1, turn);
	float light = ring(r, 0.93, 0.010) + ring(r, 0.885, 0.004) + ring(r, 0.60, 0.007) + 0.7 * ring(r, 0.30, 0.005);
	float slow = TIME * 0.05;
	float cell = floor((turn + slow) * 10.0);
	float middle = ((cell + 0.5) / 10.0 - slow - 0.5) * TAU;
	vec2 out_there = vec2(sin(middle), cos(middle));
	vec2 q = vec2(dot(p, vec2(out_there.y, -out_there.x)), dot(p, out_there) - 0.745);
	light += mod(cell, 2.0) < 0.5 ? star(q, 0.088) : moon(q, 0.078);
	float fine = abs(fract((turn - slow * 1.6) * 40.0) - 0.5);
	light += (1.0 - smoothstep(0.05, 0.12, fine)) * smoothstep(0.50, 0.51, r) * (1.0 - smoothstep(0.55, 0.56, r)) * 0.7;
	float glow = exp(-r * 2.6) * 0.30 * open;
	return (light * drawn + glow) * (1.0 - smoothstep(0.95, 1.0, r));
}

void fragment() {
	float light;
	float gold;
	if (kind == 0) {
		light = circle((UV - 0.5) * 2.0);
		gold = smoothstep(0.55, 0.95, length(UV - 0.5) * 2.0);
	} else {
		float high = 1.0 - UV.y;
		float broad = pow(0.5 + 0.5 * sin(TAU * (UV.x * 3.0 + high * 1.1 - TIME * 0.45)), 7.0);
		float thin = pow(0.5 + 0.5 * sin(TAU * (UV.x * 5.0 + high * 1.9 - TIME * 0.75) + 1.7), 16.0);
		light = 0.55 * broad + 0.75 * thin + 0.05;
		// Out of the floor, and into nothing at the top.
		light *= smoothstep(0.0, 0.05, high) * (1.0 - smoothstep(0.35 + 0.35 * open, 0.55 + 0.45 * open, high));
		gold = thin * 0.8;
		// A curtain, not a glass tube: it has no outline.
		light *= smoothstep(0.05, 0.65, abs(dot(NORMAL, normalize(VIEW))));
		// Whoever stands in it wants to see the room.
		light *= mix(0.30, 1.0, smoothstep(0.8, 1.8, length(VERTEX)));
	}
	ALBEDO = mix(magic, warm, gold) * light * strength;
}
