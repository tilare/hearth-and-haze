shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Curtains of rain, and white gusts of a blizzard, that wander across the valley. Drawn on wide rings
// around the tower (climate/weather_far.gd), each a different distance away.
#include "res://trips/reality.gdshaderinc"
#include "res://room/land.gdshaderinc"

uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec3 color : source_color = vec3(0.7);
uniform float rain = 0.0;
uniform float snow = 0.0;
/// How far the wind has carried them, in meters, and how much of a gust there is.
uniform float blown = 0.0;
uniform float gust = 0.5;
uniform float seconds = 0.0;
/// How it leans, sideways for every meter down.
uniform float slant = 0.1;
instance uniform float moment = 0.0;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float far = length(place.xz);
	// Around the ring in meters. The wind blows to the right over the valley, and to the left behind the tower.
	float along = atan(place.x, -place.z) * far;
	float whole = round(TAU * far / 180.0) * 180.0 / (TAU * far);
	along *= whole;
	float down = -place.y;
	float leaning = along + down * slant * -1.0 + moment * 70.0;
	// Where a curtain hangs: broad and slow.
	float mass = texture(noise, vec2((leaning - blown) / 360.0, moment + down / 900.0 + seconds * 0.004)).r;
	mass = mass * 0.65 + 0.35 * texture(noise, vec2((leaning - blown * 1.3) / 180.0, 0.37 + moment)).r;
	float hangs = smoothstep(0.62 - 0.22 * gust, 0.86 - 0.16 * gust, mass);
	float fine = texture(noise, vec2(leaning / 15.0, (place.y + seconds * 34.0) / 260.0 + moment)).r;
	float finer = texture(noise, vec2(leaning / 5.0, (place.y + seconds * 46.0) / 170.0)).r;
	float streaks = smoothstep(0.35, 0.80, fine * 0.5 + finer * 0.5);
	float wet = rain * hangs * (0.74 + 0.30 * streaks);
	// Driving snow is torn along the wind instead.
	float torn = texture(noise, vec2((along - blown * 2.2) / 90.0, place.y / 55.0 + moment)).r * 0.6
			+ texture(noise, vec2((along - blown * 3.1) / 45.0, place.y / 18.0 - seconds * 0.03)).r * 0.4;
	float white = snow * mix(smoothstep(0.52, 0.86, torn * 0.6 + mass * 0.5) * mix(0.35, 0.95, gust), 1.0, smoothstep(0.45, 0.95, gust) * 0.75);
	float ground = textureLod(land_shadow, land_uv(place), 0.0).g - 70.0;
	float shown = smoothstep(0.0, 16.0, place.y - ground);
	shown *= smoothstep(118.0, 45.0, place.y);
	// Looking down one would see them end on, as rays.
	shown *= 1.0 - smoothstep(0.25, 0.62, normalize(CAMERA_POSITION_WORLD - place).y);
	ALBEDO = color * mix(1.0, 1.10, streaks * step(0.001, rain));
	ALPHA = clamp(wet * 0.44 + white * 0.72, 0.0, 0.92) * shown;
}
