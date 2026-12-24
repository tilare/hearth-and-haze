shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
// One drop of rain, or one flake of snow, over the little land.

uniform vec3 color : source_color = vec3(0.7, 0.85, 1.0);
/// How round it is: 0 a streak, 1 a flake.
uniform float round_ = 0.0;
uniform float bright = 1.0;

void vertex() {
	// Turned to the eyes around its own height.
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 to = CAMERA_POSITION_WORLD - at;
	vec3 side = normalize(vec3(to.z, 0.0, -to.x) + vec3(0.00001));
	float wide = mix(0.00022, 0.0009, round_);
	float high = mix(0.0050, 0.0009, round_);
	vec3 world = at + side * VERTEX.x * 2.0 * wide + vec3(0.0, 1.0, 0.0) * VERTEX.y * 2.0 * high;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	ALBEDO = color * bright;
	ALPHA = mix(0.55 * (1.0 - abs(p.x)) * (1.0 - abs(p.y)), smoothstep(1.0, 0.45, length(p)) * 0.9, round_);
}
