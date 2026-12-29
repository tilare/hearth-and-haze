shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_opaque, unshaded, shadows_disabled;
// A jellyfish of light: the bell pulses, everything below it trails along. The mesh hangs from y = 0.

uniform vec3 glow : source_color = vec3(0.4, 0.9, 0.9);
uniform float strength = 1.0;
instance uniform float late = 0.0;

varying vec3 paint;
varying float below;

void vertex() {
	float beat = TIME * 1.5 + late;
	float pull = pow(0.5 + 0.5 * sin(beat), 2.0);
	below = max(-VERTEX.y - 0.03, 0.0);
	float rim = 1.0 - smoothstep(0.0, 0.30, VERTEX.y);
	// The rim is drawn in and pushes; the tentacles follow late.
	float follow = pow(0.5 + 0.5 * sin(beat - below * 3.4), 2.0);
	VERTEX.xz *= 1.0 - 0.26 * rim * (below > 0.0 ? follow * exp(-below * 1.2) : pull);
	VERTEX.y += 0.05 * pull - 0.03 * below * follow;
	VERTEX.x += below * 0.16 * sin(TIME * 0.9 + late + below * 5.0) + below * below * 0.22;
	VERTEX.z += below * 0.12 * cos(TIME * 0.7 + late * 1.3 + below * 4.3);
	paint = COLOR.rgb;
}

void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float edge = pow(1.0 - facing, 1.6);
	vec3 painted = paint * paint * 2.2;
	ALBEDO = (glow * 0.55 + painted * glow * 0.9) * (0.55 + 1.5 * edge) * strength;
	ALPHA = clamp(0.24 + 0.62 * edge + 0.16 * step(0.001, below), 0.0, 0.92) * exp(-below * 0.55);
}
