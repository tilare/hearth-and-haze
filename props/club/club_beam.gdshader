shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The light of one lamp in the haze. Runs along -Y from the lamp, 0.96 long.
instance uniform vec3 tint : source_color = vec3(1.0);
instance uniform float strength = 0.0;
uniform float density = 0.30;
const float LENGTH = 0.96;

varying vec3 world;
varying float along;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	along = clamp(-VERTEX.y / LENGTH, 0.0, 1.0);
}

float drifting(vec3 p) {
	return 0.5 + 0.25 * sin(p.x * 31.0 + TIME * 0.6 + sin(p.z * 23.0)) + 0.25 * sin(p.y * 43.0 - TIME * 0.5 + sin(p.x * 27.0 + p.z * 12.0));
}

void fragment() {
	// Thin where the eyes look past its edge, thick through the middle.
	float through = pow(abs(dot(NORMAL, VIEW)), 1.8);
	float light = density * through * mix(2.4, 0.35, smoothstep(0.0, 0.6, along)) * (1.0 - smoothstep(0.65, 1.0, along));
	light *= 0.55 + 0.6 * drifting(world);
	// Never a wall in front of the eyes.
	light *= smoothstep(0.03, 0.22, length(VERTEX));
	ALBEDO = tint * light * strength;
}
