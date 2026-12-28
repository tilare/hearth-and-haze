shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
// Strips of velvet across both ends of the passage. They give way to whoever comes through, and
// swing back. Lit by themselves, like the passage.
#include "res://props/club/club_light.gdshaderinc"

/// Where somebody is, in the measures of the mesh.
instance uniform vec3 visitor = vec3(0.0, -9.0, 0.0);
const float HALF_WIDTH = 0.0425;
const float TOP = 0.176;

varying vec3 own_place;

void vertex() {
	float middle = sign(VERTEX.z) * 0.155;
	float down = 1.0 - VERTEX.y / TOP;
	own_place = VERTEX;
	float near = (1.0 - smoothstep(0.015, 0.075, abs(visitor.x - VERTEX.x))) * (1.0 - smoothstep(0.05, 0.12, abs(visitor.z - middle)));
	float aside = VERTEX.z - middle;
	float side = aside < 0.0 ? -1.0 : 1.0;
	float pushed = side * (HALF_WIDTH - (HALF_WIDTH - abs(aside)) * 0.22);
	VERTEX.z = mix(VERTEX.z, middle + pushed, near * smoothstep(0.0, 0.35, down));
	VERTEX.x += near * down * 0.012 * sign(VERTEX.x - visitor.x);
	// The bass moves them.
	VERTEX.x += sin(VERTEX.z * 260.0 + club_beat.x * PI) * 0.0012 * down * down * (0.4 + club_beat.y);
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0));
	bool to_club = own_place.z < 0.0;
	vec3 glow = to_club ? club_color(club_beat.x * 0.125) * (0.7 + 0.8 * club_beat.y) : vec3(1.0, 0.36, 0.62) * 0.7;
	float low = pow(1.0 - clamp(own_place.y / TOP, 0.0, 1.0), 2.5);
	ALBEDO = paint * (glow * (0.10 + 1.5 * low) + vec3(0.05, 0.035, 0.06));
}
