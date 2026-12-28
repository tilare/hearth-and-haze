shader_type spatial;
render_mode cull_disabled, shadows_disabled, diffuse_lambert_wrap;
// Punched out of tickets. Every piece tumbles in its own way.
varying vec3 paint;

vec3 hue(float share) {
	return clamp(abs(fract(share + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}

void vertex() {
	float id = float(INSTANCE_ID);
	float one = fract(sin(id * 12.9898) * 43758.5453);
	float two = fract(sin(id * 78.233) * 43758.5453);
	float a = TIME * (3.0 + 5.0 * one) + one * TAU;
	float b = TIME * (2.0 + 3.0 * two) + two * TAU;
	mat3 turn = mat3(vec3(cos(b), 0.0, -sin(b)), vec3(0.0, 1.0, 0.0), vec3(sin(b), 0.0, cos(b))) * mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(a), sin(a)), vec3(0.0, -sin(a), cos(a)));
	VERTEX = turn * VERTEX + vec3(sin(TIME * 1.3 + one * TAU), 0.0, cos(TIME * 1.1 + two * TAU)) * 0.02;
	NORMAL = turn * NORMAL;
	paint = mix(vec3(1.0), hue(one), 0.75);
}

void fragment() {
	ALBEDO = paint * 0.8;
	EMISSION = paint * 0.10;
	ROUGHNESS = 0.7;
}
