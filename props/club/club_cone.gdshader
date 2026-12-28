shader_type spatial;
render_mode shadows_disabled;
// The paper of the speakers, which props/club/club_speaker.gd pushes out with the bass.

#include "res://props/club/club_light.gdshaderinc"
varying float from_middle;

void vertex() {
	from_middle = length(VERTEX.xy);
}

void fragment() {
	ALBEDO = max(COLOR.rgb, vec3(0.0));
	ROUGHNESS = 0.8;
	// A ring of light around the edge and a little on the cap, as strong as the bass.
	float ring = smoothstep(0.74, 0.82, from_middle) * smoothstep(0.99, 0.92, from_middle) + 0.5 * smoothstep(0.34, 0.20, from_middle);
	EMISSION = club_color(0.25) * ring * (0.08 + 0.55 * club_beat.y * mix(0.3, 1.0, club_beat.w));
}
