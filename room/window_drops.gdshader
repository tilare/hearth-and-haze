shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
// Raindrops on the pane: some sit still, some run down and leave a trail.

uniform float amount : hint_range(0.0, 1.0) = 0.0;
/// The window goes along with its wall on Star Tincture.
global uniform float trip_cosmos;
uniform vec2 size = vec2(1.5, 1.7);

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float drop(vec2 offset, float radius) {
	return smoothstep(radius, radius * 0.55, length(offset));
}

void fragment() {
	vec2 p = UV * size;
	// Still drops.
	vec2 cell = floor(p * 17.0);
	vec2 r = hash2(cell);
	vec2 to_drop = fract(p * 17.0) - 0.25 - 0.5 * hash2(cell + 3.0);
	float still = step(1.0 - amount * 0.6, r.x) * drop(to_drop, 0.1 + 0.16 * r.y);
	float wet = still;
	float glint = still * drop(to_drop + vec2(0.05, 0.06), 0.07);
	// Runners, one per lane.
	vec2 q = vec2(p.x * 11.0, p.y * 1.3);
	vec2 s = hash2(vec2(floor(q.x), 9.0));
	float fall = fract(q.y - TIME * (0.12 + 0.2 * s.x) - s.y);
	float x = fract(q.x) - 0.5 + sin(p.y * 21.0 + s.x * 40.0) * 0.14;
	float runner = drop(vec2(x, (fall - 0.92) * 7.5), 0.22);
	float trail = smoothstep(0.09, 0.0, abs(x)) * smoothstep(0.15, 0.9, fall) * step(fall, 0.92) * 0.45;
	float active = step(1.0 - amount * 0.75, s.y);
	wet += (runner + trail) * active;
	glint += drop(vec2(x + 0.05, (fall - 0.93) * 7.5 + 0.05), 0.09) * active;
	ALBEDO = vec3(0.62, 0.72, 0.85);
	EMISSION = vec3(0.7, 0.8, 0.95) * glint * 0.5;
	ROUGHNESS = 0.05;
	ALPHA = clamp(wet * 0.34 + glint * 0.6, 0.0, 0.85) * smoothstep(0.0, 0.1, amount);
	ALPHA *= 1.0 - smoothstep(0.3, 0.6, trip_cosmos);
}
