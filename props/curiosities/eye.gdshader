shader_type spatial;
// An eye without anybody around it. It looks along its own +Z. The iris lies behind the clear bulge in front of it:
// each pixel there looks through to it. The same measures as in dev/props36/make_specimens.py.
#include "res://trips/reality.gdshaderinc"

const float RADIUS = 0.029;
/// How wide the clear part is, and how deep the iris lies, both in radii.
const float WIDTH = 0.50;
const float IRIS_AT = 0.80;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 p = local / RADIUS;
	float d = length(p.xy);
	float around = atan(p.y, p.x);
	// The white is not white: yellow in front, rosy toward the back.
	vec3 color = mix(vec3(0.86, 0.79, 0.66), vec3(0.78, 0.44, 0.36), smoothstep(0.45, -0.8, p.z) * 0.85);
	color *= 0.90 + 0.2 * trip_noise(p * 9.0);
	// Veins that branch on their way to the iris, thick ones and fine ones.
	float wander = trip_noise(p * 4.0) * 2.8 + trip_noise(p * 10.0) * 1.0;
	float near = mix(1.0, d, step(0.0, p.z));
	float vein = smoothstep(0.16, 0.0, abs(sin(around * 3.5 + wander))) * smoothstep(0.58, 0.98, near);
	float fine = smoothstep(0.13, 0.0, abs(sin(around * 9.0 + wander * 2.3 + 1.0))) * smoothstep(0.52, 0.80, near) * 0.5;
	color = mix(color, vec3(0.58, 0.05, 0.04), clamp(vein * 0.85 + fine * 0.6, 0.0, 0.9));

	vec3 toward = normalize((inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 into = refract(-toward, normalize(vec3(p.xy, max(p.z, 0.2))), 1.0 / 1.33);
	vec3 seen = p + into * max((p.z - IRIS_AT) / max(-into.z, 0.15), 0.0);
	float r = length(seen.xy);
	float turn = atan(seen.y, seen.x);
	float fibers = trip_noise(vec3(cos(turn) * 13.0, sin(turn) * 13.0, r * 5.0)) * 0.55 + trip_noise(vec3(cos(turn) * 34.0, sin(turn) * 34.0, r * 4.0)) * 0.45;
	float widens = 0.165 + 0.018 * sin(TIME * 0.6) + 0.008 * trip_noise(vec3(turn * 2.0, 0.0, 3.0));
	vec3 iris = mix(vec3(0.010, 0.13, 0.14), vec3(0.16, 0.66, 0.50), smoothstep(0.28, 0.72, fibers));
	float frill = 0.255 + 0.025 * sin(turn * 21.0 + 3.0 * fibers);
	iris = mix(iris, vec3(0.95, 0.50, 0.08) * (0.45 + 0.8 * fibers), smoothstep(frill + 0.03, frill - 0.03, r));
	iris *= mix(1.0, 0.12, smoothstep(0.37, 0.46, r));
	iris = mix(iris, vec3(0.002), smoothstep(widens + 0.015, widens - 0.01, r));
	// Light gathers on the side away from the lamp, as it does in a lens.
	iris *= 0.75 + 0.9 * smoothstep(0.1, -0.4, seen.y);
	float clear = smoothstep(WIDTH, WIDTH - 0.07, d) * step(0.0, p.z);
	color = mix(color, iris, clear);
	ALBEDO = color;
	ROUGHNESS = mix(0.16, 0.05, clear);
	SPECULAR = 0.7;
	EMISSION = color * mix(0.05, 0.22, clear);
}
