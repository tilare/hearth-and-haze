// The moon as a real globe. dev/props36/moon.py worked out its ground once: how light it is, how it slopes, and how high
// the horizon stands on both sides. So rims and peaks throw true shadows, whatever the phase. climate/moon.gd says what is special tonight.

/// Light of the ground, dark seas, warmth.
uniform sampler2D moon_paint : filter_linear_mipmap_anisotropic, repeat_disable;
/// Slope to the right and up, horizon to the right and to the left.
uniform sampler2D moon_relief : filter_linear_mipmap_anisotropic, repeat_disable;
/// Half its width, in radians.
uniform float moon_size = 0.062;
uniform vec3 moon_tint = vec3(1.0);
/// The light it sheds on air and clouds.
uniform vec3 moon_light = vec3(1.0);
/// The middle of the shadow of an eclipse on its face, and how wide that is, in half widths of the moon.
uniform vec2 moon_shadow = vec2(99.0, 0.0);
uniform float moon_shadow_size = 2.6;
uniform float moon_ring : hint_range(0.0, 1.0) = 0.0;

/// The pictures reach a little past the edge. EDGE in dev/props36/moon.py.
const float MOON_EDGE = 1.01;

vec2 moon_place(vec2 face) {
	vec2 leaned = mat2(vec2(0.94, 0.34), vec2(-0.34, 0.94)) * face;
	return vec2(leaned.x, -leaned.y) / MOON_EDGE * 0.5 + 0.5;
}

/// `face` runs from -1 to 1 across it, `age` from 0 (dark) over 0.5 (full) to 1 (dark again).
vec4 moon_face(vec2 face, float age, vec2 along_x, vec2 along_y) {
	float off = length(face);
	vec2 place = moon_place(face);
	vec2 step_x = moon_place(face + along_x) - place;
	vec2 step_y = moon_place(face + along_y) - place;
	vec3 paint = textureGrad(moon_paint, place, step_x, step_y).rgb;
	vec4 relief = textureGrad(moon_relief, place, step_x, step_y);
	vec3 ground = vec3(mat2(vec2(0.94, 0.34), vec2(-0.34, 0.94)) * face, sqrt(max(1.0 - off * off, 0.0)));
	vec2 slope = relief.xy * 2.0 - 1.0;
	slope *= abs(slope);
	vec3 normal = normalize(ground - vec3(slope, -dot(slope, ground.xy) / max(ground.z, 0.2)));

	float angle = age * TAU;
	vec3 sun = vec3(sin(angle), 0.0, -cos(angle));
	float full = smoothstep(0.55, 1.0, sun.z);
	normal = normalize(mix(normal, ground, full * 0.65));
	float height = dot(ground, sun);
	float horizon = sun.x >= 0.0 ? relief.b : relief.a;
	// Seen from where the light comes from, nothing has a shadow.
	horizon *= horizon * smoothstep(0.04, 0.45, abs(sun.x));
	float lit = smoothstep(-0.025, 0.050, height / sqrt(max(1.0 - height * height, 0.0001)) - horizon);
	lit *= pow(clamp(dot(normal, sun), 0.0, 1.0), mix(0.62, 0.26, full));

	vec3 color = mix(vec3(0.95, 0.88, 0.74), vec3(0.43, 0.45, 0.55), paint.g * 0.88);
	color *= (0.06 + 1.52 * paint.r) * mix(vec3(0.95, 0.99, 1.07), vec3(1.05, 1.0, 0.92), paint.b);
	// What the sun does not reach is lit by our own world, most of all while the moon is thin.
	vec3 dark = vec3(0.030, 0.040, 0.080) * (0.20 + 1.2 * color.g) * mix(2.1, 0.6, smoothstep(-0.8, 0.4, sun.z)) * mix(0.7, 1.0, ground.z);
	vec3 bright = color * lit * 1.16 * moon_tint;

	// An eclipse: first it dims, then the round shadow comes, copper inside and with a thin rim of cold blue.
	float from = distance(face, moon_shadow);
	if (from < moon_shadow_size + 2.2) {
		float inside = smoothstep(moon_shadow_size + 0.04, moon_shadow_size - 0.06, from);
		float deep = from / moon_shadow_size;
		vec3 copper = mix(vec3(0.16, 0.036, 0.022), vec3(0.74, 0.27, 0.10), smoothstep(0.0, 0.92, deep));
		copper = mix(copper, vec3(0.62, 0.74, 0.86), smoothstep(0.91, 1.0, deep) * 0.55);
		bright *= mix(1.0, 0.66, smoothstep(moon_shadow_size + 1.8, moon_shadow_size, from));
		bright = mix(bright, color * lit * copper * 0.92, inside);
	}
	color = dark * (1.0 - lit * 0.8) + bright;
	// The air in front of its night glows as much as the air beside it. Among the lit rims shadows stay deep.
	float night = mix(0.46, 0.90, smoothstep(-0.14, 0.05, height));
	return vec4(color, smoothstep(1.0, 0.985, off) * mix(night, 1.0, lit));
}

/// The colored rings that thin cloud draws close around it, and the great ring of ice far out. `angle` is in radians.
vec3 moon_corona(float angle) {
	float out_there = max(angle - moon_size, 0.0) / 0.062;
	vec3 rings = vec3(exp(-pow(out_there - 1.45, 2.0) * 3.2), exp(-pow(out_there - 1.10, 2.0) * 3.6), exp(-pow(out_there - 0.75, 2.0) * 4.0));
	return exp(-out_there * 1.5) * vec3(0.95, 0.93, 0.86) * 0.55 + rings * 0.16;
}

vec3 moon_ice(float angle) {
	const float RING = 0.384;
	float out_there = angle - RING;
	vec3 edge = smoothstep(vec3(-0.030, -0.024, -0.018), vec3(0.014, 0.022, 0.030), vec3(out_there));
	return edge * exp(-max(out_there, 0.0) * 17.0) * vec3(0.62, 0.68, 0.84);
}
