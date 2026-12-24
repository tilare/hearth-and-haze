shader_type spatial;
// Windows of the little land: dark glass by day, lamps behind them in the evening.
#include "res://props/curiosities/little_light.gdshaderinc"

void fragment() {
	float lit = clamp(1.15 - day * 1.6 + dusk * 0.3 + gray * 0.25, 0.0, 1.0);
	ALBEDO = vec3(0.10, 0.12, 0.16);
	ROUGHNESS = 0.3;
	EMISSION = vec3(1.0, 0.56, 0.18) * lit * (1.9 + 0.12 * sin(TIME * 5.0)) + little_sky(0.4) * day * 0.08;
}
