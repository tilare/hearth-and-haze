// Where the beer is in the tankard, however that is held: level with the world, plus whatever
// it is sloshing. Heights are in the tankard's own meters, x and z go across it.

/// Height of the beer in the middle.
uniform float level = 0.1;
/// How far the surface leans, along the world's X and Z.
uniform vec2 slosh = vec2(0.0);
/// Small waves, right after something happened.
uniform float stir = 0.0;

const float LIP = 0.147;
const float BELOW = 0.02;

vec3 beer_up(mat4 to_world) {
	return normalize((inverse(to_world) * vec4(slosh.x, 1.0, slosh.y, 0.0)).xyz);
}

float beer_height(vec2 across, vec3 up, float seconds) {
	float lean = -dot(across, up.xz) / max(up.y, 0.22);
	float waves = stir * 0.0022 * (sin(across.x * 150.0 + seconds * 13.0) + sin(across.y * 170.0 - seconds * 15.0));
	return clamp(level + lean + waves, BELOW, LIP);
}
