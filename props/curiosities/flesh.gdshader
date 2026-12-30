shader_type spatial;
// Wet, soft things in jars: painted, with a little light coming through where they are thin.

uniform float wetness = 0.8;

void fragment() {
	vec3 paint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) * 2.0 : vec3(1.0);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	paint = pow(paint, vec3(1.25)) * 0.62;
	ALBEDO = paint;
	ROUGHNESS = mix(0.8, 0.24, wetness);
	SPECULAR = mix(0.3, 0.6, wetness);
	EMISSION = paint * (0.05 + 0.16 * edge * wetness);
}
