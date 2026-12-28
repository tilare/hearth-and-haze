shader_type spatial;
render_mode shadows_disabled;
// The paper of the speakers, which moves with the bass. They look along +Z.
#include "res://props/club/club_light.gdshaderinc"

void vertex() {
	vec2 middle = VERTEX.y > 0.21 ? vec2(0.0, 0.318) : vec2(0.0, 0.098);
	float reach = VERTEX.y > 0.21 ? 0.048 : 0.083;
	float out_there = length(VERTEX.xy - middle) / reach;
	VERTEX.z += (1.0 - smoothstep(0.55, 0.98, out_there)) * 0.010 * club_beat.y * sin(club_beat.x * 60.0 + 1.0);
}

void fragment() {
	ALBEDO = max(COLOR.rgb, vec3(0.0));
	ROUGHNESS = 0.8;
}
