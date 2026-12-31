// What everything outside, far below the tower, has in common: the shadows that lie on it. They are not shadow maps,
// which reach only as far as the balcony. room/land_shadow.gd works out, for every place, up to which height it lies
// in shadow, and whatever is lower than that is shaded.
global uniform sampler2D land_shadow : filter_linear, repeat_disable;
/// Color of the shade, and how strong it is.
global uniform vec4 land_shade;
/// Where the clouds are that throw shadows of their own (x, y), and how strong those are.
global uniform vec4 land_clouds;
/// Half the width of the land the maps cover. Also in dev/props36/ground.py and room/land_shadow.gd.
const float LAND_HALF = 420.0;
/// Whatever has its origin below this is part of the land.
const float LAND_BELOW = -40.0;

vec2 land_uv(vec3 place) {
	return place.xz / (2.0 * LAND_HALF) + 0.5;
}

/// How much light gets there, as a color to multiply with.
vec3 land_light(vec3 place) {
	vec2 uv = land_uv(place);
	vec2 off = abs(uv - 0.5) * 2.0;
	float inside = 1.0 - smoothstep(0.90, 0.99, max(off.x, off.y));
	float under = textureLod(land_shadow, uv, 0.0).r - (place.y + 70.0);
	float dark = smoothstep(0.25, 1.9, under) * inside;
	if (land_clouds.z > 0.0) {
		float cloud = trip_noise(vec3((place.xz + land_clouds.xy) * 0.0062, 3.0)) * 0.7 + trip_noise(vec3((place.xz + land_clouds.xy) * 0.017, 9.0)) * 0.3;
		dark = max(dark, smoothstep(0.50, 0.68, cloud) * land_clouds.z);
	}
	return mix(vec3(1.0), land_shade.rgb, dark * land_shade.a);
}
