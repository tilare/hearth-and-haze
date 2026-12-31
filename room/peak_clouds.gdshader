shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Clouds that cling to the highest mountains: sheets before their flanks (dev/props36/range.py) that melt into the rock
// behind them. Paint: red a lot of its own. Set by room/valley.gd.

uniform float amount : hint_range(0.0, 1.0) = 0.5;
uniform vec3 lit_color : source_color = vec3(0.9);
uniform vec3 shade_color : source_color = vec3(0.6, 0.65, 0.75);
uniform float seconds = 0.0;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
/// Over so many meters it sinks into what is behind it.
const float SOFT = 55.0;
#include "res://trips/reality.gdshaderinc"
#include "res://trips/islands.gdshaderinc"

void fragment() {
	vec2 at = UV * vec2(3.4, 1.35) + COLOR.r * 31.0;
	float t = seconds * 0.006;
	float wide = trip_noise(vec3(at * 0.9 + vec2(t, 0.0), t * 0.7));
	float mid = trip_noise(vec3(at * 2.3 + vec2(t * 2.0, -t), t + 5.0));
	float fine = trip_noise(vec3(at * 5.6 + vec2(t * 3.0, -t * 2.0), t * 2.0 + 9.0));
	float finest = trip_noise(vec3(at * 13.0 + vec2(t * 4.0, -t * 3.0), t * 3.0 + 2.0));
	float puffs = wide * 0.46 + mid * 0.30 + fine * 0.16 + finest * 0.08;
	// Through the telescope they have more to them, and thin out so that one sees the rock behind.
	float close = 1.0 - smoothstep(0.0012, 0.0045, length(fwidth(at)));
	if (close > 0.0) {
		vec3 q = vec3(at * vec2(22.0, 26.0) + vec2(t * 5.0, -t * 3.0), t * 4.0);
		float wisp = trip_noise(q) * 0.5 + trip_noise(q * 2.3 + 4.0) * 0.3 + trip_noise(q * 5.1 + 8.0) * 0.2;
		puffs += ((wisp - 0.5) * 0.34 - 0.10) * close;
	}
	vec2 off = UV * 2.0 - 1.0;
	// Flat below, heaped above.
	float high = off.y < 0.0 ? off.y * 1.5 : off.y;
	float shape = 1.0 - smoothstep(0.15, 1.0, length(vec2(off.x, high)));
	float dense = puffs * 0.85 + shape * 0.60 - mix(1.00, 0.50, amount * (0.6 + 0.4 * COLOR.r));
	float a = smoothstep(0.0, 0.26, dense) * smoothstep(0.0, 0.35, shape);
	float depth = textureLod(depth_texture, SCREEN_UV, 0.0).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	a *= smoothstep(0.0, SOFT, VERTEX.z - behind.z / behind.w);
	// Lit from above; its belly is in its own shade.
	float lit = smoothstep(-0.55, 0.55, off.y + (mid - 0.5) * 1.1 + (fine - 0.5) * 0.6);
	ALBEDO = mix(shade_color, lit_color, lit);
	ALPHA = a * mix(0.86, 0.50, close) * (1.0 - trip_islands);
}
