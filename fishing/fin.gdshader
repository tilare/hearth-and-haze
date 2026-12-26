shader_type spatial;
render_mode cull_disabled;
// Fins: rays with a thin skin between them. COLOR.a says how dense a place is. The globe shows only solid things
// (props/aquarium_glass.gdshader), so what is thin is left out pixel by pixel, in an even pattern, instead of being blended.
#include "res://fishing/fish.gdshaderinc"

uniform float roughness = 0.45;
/// Light that comes through from behind.
uniform float translucent = 0.6;
uniform float glow_energy = 0.0;

void vertex() {
	swim(VERTEX, NORMAL, 0.0);
}

/// 0 to 1, spread evenly over every four by four pixels.
float pattern(vec2 at) {
	vec2 p = mod(floor(at), 2.0);
	vec2 q = mod(floor(at * 0.5), 2.0);
	return (abs(p.x - p.y) * 8.0 + p.y * 4.0 + abs(q.x - q.y) * 2.0 + q.y + 0.5) / 16.0;
}

void fragment() {
	vec3 color = albedo * max(COLOR.rgb, vec3(0.0)) * 2.0;
	ALBEDO = color;
	ROUGHNESS = roughness;
	SPECULAR = 0.35;
	BACKLIGHT = color * translucent;
	EMISSION = color * glow * glow_energy;
	if (clamp((COLOR.a - 0.1) * 2.1, 0.0, 1.0) <= pattern(FRAGCOORD.xy)) {
		discard;
	}
}
