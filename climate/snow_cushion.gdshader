shader_type spatial;
// Snow that has piled up on railings, sills and roof. The mesh (dev/props36/tops.py) lies on the stone;
// red in its paint is how high the snow stands there, green when it comes.
#include "res://trips/reality.gdshaderinc"
#include "res://climate/aurora.gdshaderinc"
global uniform float snow_cover;
/// 0 while the roof below it drifts apart on Star Tincture.
uniform float there : hint_range(0.0, 1.0) = 1.0;
uniform vec3 snow : source_color = vec3(0.90, 0.93, 1.0);

varying vec3 place;

void vertex() {
	float much = smoothstep(COLOR.g * 0.35, 0.65 + COLOR.g * 0.35, snow_cover) * there;
	VERTEX.y += COLOR.r * much - 0.012 * (1.0 - smoothstep(0.0, 0.012, COLOR.r * much));
	NORMAL = normalize(mix(vec3(0.0, 1.0, 0.0), NORMAL, much));
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (trip_breathing > 0.0) {
		VERTEX += trip_breath(place, TIME);
	}
}

void fragment() {
	float soft = trip_noise(place * 34.0) * 0.6 + trip_noise(place * 90.0) * 0.4;
	ALBEDO = snow * (0.90 + 0.14 * soft);
	// Single grains catch the light from close by.
	float close = 1.0 - smoothstep(1.5, 5.0, length(VERTEX));
	float grain = trip_hash(floor(place * 260.0) + floor(CAMERA_POSITION_WORLD * 14.0));
	EMISSION = vec3(0.5, 0.6, 0.8) * step(0.9965, grain) * close * 0.5;
	if (aurora_glow.g > 0.001) {
		EMISSION += ALBEDO * aurora_on(place, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y);
	}
	SSS_STRENGTH = 0.0;
	BACKLIGHT = vec3(0.16, 0.20, 0.28);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
