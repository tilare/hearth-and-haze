shader_type spatial;
render_mode shadows_disabled;
// The jar of Bliss Bombs on the bar. A lamp lies under it, so the lowest glow most, and all of
// them a little more with the bass.
#include "res://props/club/club_light.gdshaderinc"

/// Heights between which the light fades, in the frame of the jar.
uniform vec2 fades = vec2(0.008, 0.036);
uniform float glow : hint_range(0.0, 2.0) = 1.15;

varying float height;

void vertex() {
	height = VERTEX.y;
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0));
	float near = 1.0 - smoothstep(fades.x, fades.y, height);
	ALBEDO = paint;
	ROUGHNESS = 0.75;
	SPECULAR = 0.3;
	EMISSION = paint * glow * (0.40 + near) * (0.85 + 0.35 * club_pulse(club_beat.x, 2.0) * club_beat.z);
}
