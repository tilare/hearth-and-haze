shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, shadows_disabled;
// What a full mug leaves on the table: a stain with a darker edge where it dried, open somewhere,
// a faint wash inside, and a few drops beside it. Lies on a flat square; no two are alike.
#include "res://trips/reality.gdshaderinc"

/// Which one it is.
instance uniform float number = 0.0;
/// Radius of the foot of the mug, as a share of the square.
const float FOOT = 0.335;
uniform vec3 stain : source_color = vec3(0.29, 0.135, 0.045);

void fragment() {
	vec2 at = UV - 0.5;
	float turn = atan(at.y, at.x);
	float wobble = (trip_noise(vec3(at * 7.0, number * 3.7)) - 0.5) * 0.022;
	float away = length(at) - FOOT + wobble;
	float blot = trip_noise(vec3(at * 19.0, number * 1.9 + 4.0));
	// Wide where the mug stood in it, almost gone on the other side.
	float share = 0.5 + 0.5 * cos(turn - number * 2.4);
	share = mix(0.22, 1.0, smoothstep(0.05, 0.75, share + (blot - 0.5) * 0.5));
	float wide = mix(0.010, 0.030, share);
	float ring = smoothstep(wide, wide * 0.35, abs(away));
	float edge = smoothstep(0.007, 0.0, abs(abs(away) - wide * 0.72));
	float wash = smoothstep(0.0, -0.05, away) * (0.4 + 0.6 * blot) * 0.16;
	float drops = 0.0;
	for (int i = 0; i < 4; i++) {
		float a = number * 2.4 + float(i) * 0.31 - 0.5;
		vec2 place = vec2(cos(a), sin(a)) * (0.405 + 0.045 * fract(sin(float(i) * 7.3 + number * 5.1) * 43.7));
		drops = max(drops, smoothstep(0.016, 0.010, length(at - place)) * step(0.35, fract(sin(float(i) * 3.1 + number) * 91.0)));
	}
	ALBEDO = stain * (0.8 + 0.4 * blot);
	ALPHA = clamp(ring * share * 0.52 + edge * share * 0.30 + wash + drops * 0.5, 0.0, 0.85);
	ROUGHNESS = 0.32;
	SPECULAR = 0.45;
}
