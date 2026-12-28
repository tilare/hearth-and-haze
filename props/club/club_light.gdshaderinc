// What the club's lights are doing right now, set every frame by props/club/club_beat.gd while
// somebody is near enough to see it.
/// x counts beats, y is how hard the bass hits (0 to 1), z how wild it is altogether (0 to 1),
/// w how much things may flash, from the player's settings.
global uniform vec4 club_beat;
/// The two colors of the moment.
global uniform vec4 club_warm : source_color;
global uniform vec4 club_cool : source_color;

float club_hash(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

/// The two colors and what lies between them.
vec3 club_color(float share) {
	vec3 mixed = mix(club_warm.rgb, club_cool.rgb, 0.5 - 0.5 * cos(share * PI));
	// Halfway between two colors lies grey, and grey is no light for a club.
	return max(mix(vec3(dot(mixed, vec3(0.3, 0.5, 0.2))), mixed, 1.6), vec3(0.0));
}

/// 1 on the beat, falling until the next; gently, however the settings are.
float club_pulse(float beats, float sharpness) {
	return mix(0.45, exp(-fract(beats) * sharpness), club_beat.w);
}
