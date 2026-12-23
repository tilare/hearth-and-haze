shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The light between the lantern and the sheet, with dust turning in it.
// UV.x runs from the lens (0) to the sheet (1), UV.y around the edge.

uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.62);
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float density = 0.34;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float soft_noise(vec3 p) {
	return 0.5 + 0.25 * sin(p.x * 3.1 + TIME * 0.4 + sin(p.z * 2.3)) + 0.25 * sin(p.y * 5.3 - TIME * 0.3 + sin(p.x * 4.1 + p.z));
}

void fragment() {
	float along = UV.x;
	// Bright near the lens, thin where it has spread out, and gone at the sheet itself.
	float light = density * mix(2.6, 0.35, smoothstep(0.0, 0.55, along)) * smoothstep(1.0, 0.9, along);
	light *= 0.55 + 0.6 * soft_noise(world * 1.7);
	// Never a wall in front of the eyes.
	light *= smoothstep(0.6, 3.4, length(VERTEX));
	float total = dot(tint, vec3(0.3333));
	ALBEDO = mix(vec3(total), tint, 1.3) * light * strength;
}
