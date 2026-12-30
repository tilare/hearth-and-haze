shader_type spatial;
render_mode cull_disabled;
// Leaves of the moonflower. They stir, and pull themselves in when somebody taps by day.

instance uniform float shy = 0.0;
/// The brass moon they hang on: its middle.
const vec3 MOON = vec3(0.002, 0.066, -0.012);

void vertex() {
	vec3 away = VERTEX - MOON;
	float far = smoothstep(0.030, 0.056, length(away));
	VERTEX = MOON + away * (1.0 - 0.24 * shy * far);
	VERTEX.y -= 0.004 * shy * far;
	VERTEX += vec3(sin(TIME * 0.8 + VERTEX.y * 60.0), 0.6 * sin(TIME * 0.6 + VERTEX.x * 70.0), cos(TIME * 0.7 + VERTEX.y * 50.0)) * 0.0007 * far;
}

void fragment() {
	vec3 paint = pow(max(COLOR.rgb, vec3(0.0)) * 2.0, vec3(1.15)) * 0.72;
	ALBEDO = paint;
	ROUGHNESS = 0.5;
	SPECULAR = 0.4;
	BACKLIGHT = paint * 0.4;
	EMISSION = paint * 0.04;
}
