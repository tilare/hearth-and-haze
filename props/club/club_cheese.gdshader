shader_type spatial;
render_mode shadows_disabled;
// A lamp that is also dinner. Lit from within, so it glows most where it is thinnest and in its holes.

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0));
	float deep = 1.0 - smoothstep(0.32, 0.66, paint.r);
	float edge = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 2.0);
	ALBEDO = paint * 0.9;
	ROUGHNESS = 0.45;
	EMISSION = vec3(1.0, 0.52, 0.12) * (0.16 + 0.75 * deep + 0.22 * edge);
}
