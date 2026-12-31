// The moon as somebody would paint it: soft gray seas, round craters with a bright rim, rays around the youngest.
// Needs hash() and noise() of climate/clouds.gdshaderinc.

/// Half its width, in radians. Also in climate/passers_by.gd by sight only, and in stars/veil.gdshaderinc.
const float MOON_SIZE = 0.062;

/// Place and size of the seas, and of the craters.
const vec4 SEAS[7] = vec4[](
	vec4(-0.38, 0.34, 0.33, 1.0), vec4(0.10, 0.42, 0.24, 0.9), vec4(0.40, 0.16, 0.22, 1.0), vec4(0.52, -0.14, 0.15, 0.8),
	vec4(-0.52, -0.10, 0.27, 0.8), vec4(-0.20, -0.30, 0.20, 0.7), vec4(0.70, 0.30, 0.09, 1.0));
const vec3 CRATERS[9] = vec3[](
	vec3(0.12, -0.62, 0.115), vec3(-0.22, 0.02, 0.085), vec3(0.30, -0.38, 0.080), vec3(-0.58, 0.60, 0.060), vec3(0.62, 0.52, 0.055),
	vec3(-0.44, -0.58, 0.075), vec3(0.02, 0.10, 0.045), vec3(0.72, -0.36, 0.050), vec3(-0.76, 0.16, 0.045));

/// `face` runs from -1 to 1 across it, `age` from 0 (dark) over 0.5 (full) to 1 (dark again).
vec4 moon_face(vec2 face, float age) {
	float off = length(face);
	float round_there = sqrt(max(1.0 - off * off, 0.0));
	vec2 rough = (vec2(noise(face * 5.0 + 3.0), noise(face * 5.0 + 23.0)) - 0.5) * 0.16;
	float sea = 0.0;
	for (int i = 0; i < 7; i++) {
		sea = max(sea, smoothstep(SEAS[i].z * 1.12, SEAS[i].z * 0.72, distance(face + rough, SEAS[i].xy)) * SEAS[i].w);
	}
	float grain = noise(face * 11.0 + 7.0) * 0.6 + noise(face * 23.0) * 0.4;
	vec3 color = mix(vec3(0.92, 0.86, 0.72), vec3(0.42, 0.44, 0.53), sea * (0.70 + 0.45 * grain));
	color *= 0.93 + 0.14 * grain;
	// Bright splashes run out from the largest crater.
	vec2 from = face - CRATERS[0].xy;
	float streaks = noise(vec2(atan(from.y, from.x) * 4.5, 3.0)) * smoothstep(0.95, 0.10, length(from));
	color = mix(color, vec3(1.0, 0.96, 0.86), smoothstep(0.42, 0.75, streaks) * 0.45);
	for (int i = 0; i < 9; i++) {
		vec2 there = (face - CRATERS[i].xy) / CRATERS[i].z;
		float far = length(there);
		if (far < 1.5) {
			// Light comes from the upper left, as in every picture book.
			float slope = dot(there / max(far, 0.01), vec2(-0.6, 0.8));
			color *= 1.0 - 0.26 * smoothstep(0.92, 0.70, far) - 0.20 * slope * smoothstep(0.35, 0.78, far) * smoothstep(1.0, 0.85, far);
			color += vec3(0.13, 0.12, 0.10) * smoothstep(0.24, 0.0, abs(far - 1.02)) * (0.55 + 0.45 * slope);
		}
	}
	// Where the day ends on it. The horns lean a little, as they do in these parts.
	vec2 leaned = mat2(vec2(0.94, 0.34), vec2(-0.34, 0.94)) * face;
	float angle = age * TAU;
	float day = dot(vec3(leaned.x, leaned.y, round_there), vec3(sin(angle), 0.0, -cos(angle)));
	float lit = smoothstep(-0.10, 0.22, day);
	vec3 dark = vec3(0.075, 0.090, 0.165) * (0.7 + 0.5 * color.r);
	color = mix(dark, color * mix(0.74, 1.12, round_there), lit);
	return vec4(color, smoothstep(1.0, 0.955, off) * mix(0.72, 1.0, lit));
}
