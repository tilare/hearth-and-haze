// How much of a direction in the night sky can be seen past clouds, haze and the moon.
#include "res://climate/clouds.gdshaderinc"

uniform float stars = 0.0;
uniform float clouds = 0.0;
uniform float overcast = 0.0;
uniform float cloud_drift = 0.0;
uniform vec3 moon_direction = vec3(0.0, -1.0, 0.0);
uniform float moon_size = 0.062;
uniform vec3 sun_direction = vec3(0.0, -1.0, 0.0);
/// The moon before the sun, as in climate/sun.gdshaderinc.
uniform vec3 sun_moon = vec3(99.0, 0.0, 0.0);
uniform float seconds = 0.0;

float unveiled(vec3 dir) {
	if (dir.y <= 0.0) {
		return 0.0;
	}
	float covered = storm_cover(dir, cloud_drift, overcast);
	float edge = cloud_edge(clouds, covered);
	float cover = smoothstep(edge, edge + 0.09, cloud_shape(dir, cloud_drift)) * smoothstep(0.0, 0.14, dir.y);
	float behind_moon = smoothstep(moon_size * 0.97, moon_size * 1.08, acos(clamp(dot(dir, moon_direction), -1.0, 1.0)));
	// In an eclipse neither the moon nor the brightest of the crown lets any through.
	behind_moon *= mix(1.0, smoothstep(0.045, 0.075, acos(clamp(dot(dir, sun_direction), -1.0, 1.0))), sun_moon.z);
	if (storm_sky.z * storm_sky.w > 0.0) {
		cover = max(cover, storm_tower(dir, seconds, vec2(0.0, 1.0)).a * storm_sky.w * 1.08);
	}
	return stars * (1.0 - covered) * (1.0 - cover * 0.92) * smoothstep(0.0, 0.2, dir.y) * behind_moon;
}
