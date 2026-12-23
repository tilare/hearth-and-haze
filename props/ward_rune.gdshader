shader_type spatial;
// One sign cut into an arch stone: a stave with a few strokes, chosen by `sign_seed`.
// It is faintly there by day and glows while the ward stands.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://trips/reality.gdshaderinc"

instance uniform float sign_seed = 0.0;
instance uniform float power = 0.0;
uniform vec3 glow_color : source_color = vec3(0.25, 0.85, 0.78);

float stroke(vec2 p, vec2 a, vec2 b) {
	vec2 way = b - a;
	return length(p - a - way * clamp(dot(p - a, way) / dot(way, way), 0.0, 1.0));
}

float pick(float number) {
	return trip_hash(vec3(sign_seed * 3.7, number, 2.0));
}

void vertex() {
	if (trip_breathing > 0.0) {
		VERTEX += trip_breath((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, TIME);
	}
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0, -2.0);
	float side = pick(1.0) > 0.5 ? 0.34 : -0.34;
	float near = stroke(p, vec2(0.0, -0.66), vec2(0.0, 0.66));
	near = min(near, stroke(p, vec2(0.0, 0.6 - pick(2.0) * 0.5), vec2(side, 0.25 - pick(3.0) * 0.5)));
	if (pick(4.0) > 0.3) {
		near = min(near, stroke(p, vec2(0.0, -0.1 - pick(5.0) * 0.4), vec2(-side, 0.12 - pick(6.0) * 0.3)));
	}
	if (pick(7.0) > 0.5) {
		near = min(near, stroke(p, vec2(side, 0.25 - pick(3.0) * 0.5), vec2(0.0, -0.45)));
	}
	float line = smoothstep(0.075, 0.035, near);
	float halo = exp(-near * 6.5) * smoothstep(1.0, 0.6, max(abs(p.x), abs(p.y)));
	float beat = 0.82 + 0.18 * sin(TIME * 0.8 + sign_seed * 2.1);
	ALBEDO = mix(vec3(0.05, 0.05, 0.07), glow_color * (0.7 + 0.8 * line) * beat * 1.25, min(power * 1.5, 1.0));
	ALPHA = clamp(line * mix(0.22, 0.95, min(power, 1.0)) + halo * 0.34 * power * beat, 0.0, 1.0);
}
