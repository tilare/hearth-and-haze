shader_type spatial;
render_mode shadows_disabled;
// Bottles of the bar: colored glass with a light behind and below, without paying for real glass.

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0));
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	// Light runs along the walls of the glass and through its thick middle.
	float rim = pow(1.0 - facing, 2.2);
	float through = 0.16 + 0.34 * pow(facing, 3.0);
	ALBEDO = paint * 0.35;
	ROUGHNESS = 0.07;
	SPECULAR = 0.7;
	EMISSION = paint * through + (paint * 0.6 + 0.10) * rim * 0.55;
}
