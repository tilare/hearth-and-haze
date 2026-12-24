// The light in the little land, which has a day of its own. Set by props/little_land.gd.

/// 1 by day, 0 at night, and how red the sun is.
uniform float day = 1.0;
uniform float dusk = 0.0;
/// Where the sun (or the moon) stands, in the space of the land.
uniform vec3 sun = vec3(0.3, 0.8, 0.4);
/// Snow on the ground, rain on it, clouds above it.
uniform float snow = 0.0;
uniform float wet = 0.0;
uniform float gray = 0.0;

vec3 little_sky(float up) {
	vec3 by_day = mix(vec3(0.62, 0.80, 0.90), vec3(0.16, 0.42, 0.78), up);
	vec3 at_dusk = mix(vec3(1.00, 0.46, 0.18), vec3(0.32, 0.20, 0.46), smoothstep(0.0, 0.75, up));
	vec3 by_night = mix(vec3(0.050, 0.070, 0.180), vec3(0.012, 0.014, 0.060), up);
	vec3 color = mix(mix(by_night, by_day, day), at_dusk, dusk * 0.85);
	return mix(color, vec3(dot(color, vec3(0.3, 0.5, 0.2))) * vec3(0.92, 0.98, 1.08), gray * 0.75);
}

/// What a painted surface sends out under this light.
vec3 little_light(vec3 paint, vec3 normal) {
	vec3 warm = mix(mix(vec3(0.16, 0.20, 0.42), vec3(1.0, 0.94, 0.80), day), vec3(1.0, 0.50, 0.24), dusk * 0.8);
	float straight = max(dot(normal, normalize(sun)), 0.0) * (1.0 - 0.75 * gray);
	return paint * (warm * straight * 0.66 + little_sky(0.6) * (0.26 + 0.16 * normal.y) + 0.012);
}
