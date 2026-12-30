shader_type spatial;
// The sheet the koi swam off: washed hills, a sun, reeds, a seal, and rings where the fish was. Brush and ink, drawn here,
// since in the points of the mesh the thin strokes would cost more triangles than the rest of the jar.

/// Radius on which the sheet stands.
const float BEND = 0.053;
const vec3 INK = vec3(0.022, 0.020, 0.032);
const vec3 RED = vec3(0.56, 0.055, 0.025);
#include "res://trips/reality.gdshaderinc"

varying vec3 here;

void vertex() {
	here = VERTEX;
}

/// 1 inside a stroke of that half width, soft by one pixel.
float stroke(float off, float wide) {
	float soft = max(fwidth(off), 0.00012);
	return smoothstep(wide + soft, wide - soft, abs(off));
}

void fragment() {
	vec2 p = vec2(atan(here.x, -here.z) * BEND, here.y);
	float cloudy = trip_noise(here * 150.0);
	float fiber = trip_noise(here * vec3(900.0, 160.0, 900.0));
	float bristle = trip_noise(here * vec3(1500.0, 260.0, 1500.0) + 5.0);
	float old = clamp(0.5 * smoothstep(0.35, 0.8, cloudy) + 0.8 * smoothstep(0.055, 0.066, abs(p.x) + 0.006 * cloudy) + 0.5 * smoothstep(0.018, 0.012, p.y), 0.0, 1.0);
	vec3 paint = mix(vec3(0.90, 0.80, 0.60), vec3(0.66, 0.50, 0.28), old);
	// Hills: dark along the ridge, washed out below.
	for (int i = 0; i < 2; i++) {
		float n = float(i);
		float ridge = mix(0.0690, 0.0600, n) + mix(0.0075, 0.0060, n) * sin(p.x * mix(95.0, 140.0, n) + 2.0 + n * 3.0) + 0.0020 * sin(p.x * mix(255.0, 380.0, n) + 1.0);
		float wash = smoothstep(ridge + 0.0005, ridge - 0.0004, p.y) * smoothstep(ridge - 0.020, ridge - 0.0005, p.y);
		paint = mix(paint, INK, wash * mix(0.30, 0.52, n) * (0.75 + 0.5 * cloudy));
	}
	paint = mix(paint, RED, 0.9 * smoothstep(0.0064, 0.0060, length(p - vec2(0.0270, 0.0760)) + 0.0004 * bristle));
	// Reeds, one stroke each, from thick to thin.
	for (int i = 0; i < 10; i++) {
		float n = float(i);
		float left = step(n, 4.5);
		float foot = mix(0.0400, -0.0530, left) + mix(n - 5.0, n, left) * 0.0036;
		float high = 0.026 + 0.030 * trip_hash(vec3(n, 3.0, 7.0));
		float t = clamp((p.y - 0.014) / high, 0.0, 1.0);
		float off = p.x - foot - (trip_hash(vec3(n, 9.0, 1.0)) - 0.4) * 0.012 * t * t * (left * 2.0 - 1.0);
		float under = step(p.y, 0.014 + high);
		paint = mix(paint, INK, stroke(off, 0.0009 * (1.0 - t * 0.85)) * under * (0.60 + 0.35 * bristle));
		if (i == 1 || i == 7) {
			vec2 tip = vec2(off / 0.0016, (p.y - 0.010 - high) / 0.0058);
			paint = mix(paint, vec3(0.16, 0.050, 0.022), 0.9 * smoothstep(1.1, 0.9, length(tip)));
		}
	}
	// Water, a few dry strokes.
	for (int i = 0; i < 5; i++) {
		float n = float(i);
		float off = p.y - 0.0225 - 0.0052 * n - 0.0008 * sin(p.x * 230.0 + n * 2.0);
		float where = smoothstep(0.48, 0.60, trip_noise(vec3(p.x * 60.0, n * 3.1, 7.0))) * smoothstep(0.046, 0.040, abs(p.x));
		paint = mix(paint, INK, stroke(off, 0.00042) * where * (0.35 + 0.6 * bristle));
	}
	// Rings where it left.
	for (int i = 0; i < 2; i++) {
		vec2 q = (p - vec2(0.002, 0.0485)) / (vec2(0.0210, 0.0078) * (1.0 - 0.38 * float(i)));
		float off = (length(q) - 1.0 + 0.05 * sin(p.x * 300.0)) * 0.0078;
		paint = mix(paint, INK, stroke(off, 0.00045) * smoothstep(0.30, 0.55, trip_noise(vec3(q * 1.6, float(i) * 4.0))) * (0.35 + 0.6 * bristle));
	}
	// The seal of whoever painted it.
	vec2 seal = abs(p - vec2(0.0345, 0.0260));
	float square = smoothstep(0.0040, 0.0037, max(seal.x, seal.y) + 0.0003 * bristle);
	float cut = max(stroke(seal.x - 0.0016, 0.00035), stroke(seal.y - 0.0010, 0.00035));
	paint = mix(paint, RED, 0.92 * square * (1.0 - 0.85 * cut * step(max(seal.x, seal.y), 0.0030)));
	ALBEDO = paint * (0.90 + 0.16 * fiber);
	EMISSION = ALBEDO * 0.05;
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
