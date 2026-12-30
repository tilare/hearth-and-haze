shader_type spatial;
render_mode cull_disabled;
// A flower that is wound up like an umbrella by day and unwinds at night. The mesh is the open one.

/// 0 a bud, 1 in full bloom.
instance uniform float open = 0.0;
/// Shine, more than usual right after it was tapped.
instance uniform float glow = 1.0;
/// Length of a petal from the middle to its edge. bloom() repeats bloom_r() in dev/props36/make_specimens.py.
const float LONG = 0.060;

varying float along;
varying float around;

float bloom(float s) {
	return 0.0014 + 0.05 * s + 0.035 * pow(clamp((s - 0.024) / 0.036, 0.0, 1.0), 1.25);
}

vec3 shape(float s, float a) {
	float t = s / LONG;
	float wide = bloom(s) * (1.0 + 0.065 * cos(5.0 * a) * smoothstep(0.5, 1.0, t));
	vec2 opened = vec2(wide, s - wide);
	// The bud: slim, thickest above its middle, in five folds that wind around it.
	float shut = 1.0 - open;
	float thick = 0.0016 + 0.0044 * smoothstep(0.18, 0.62, t) * (1.0 - smoothstep(0.66, 1.0, t) * 0.96);
	thick *= 1.0 - 0.30 * smoothstep(0.25, 0.5, t) * (0.5 + 0.5 * cos(5.0 * a));
	vec2 bud = vec2(thick, s * 0.80);
	// The edge lets go first.
	float loose = smoothstep(0.0, 1.0, clamp(open * 1.5 - 0.5 * (1.0 - t), 0.0, 1.0));
	vec2 now = mix(bud, opened, loose);
	// Halfway it is a funnel with ruffles.
	now.y += 0.0030 * sin(5.0 * a + 1.2) * t * t * loose * shut * 2.0;
	float turn = a + shut * 5.2 * smoothstep(0.12, 1.0, t);
	return vec3(sin(turn) * now.x, now.y, cos(turn) * now.x);
}

void vertex() {
	float s = length(VERTEX.xz) + VERTEX.y;
	float a = atan(VERTEX.x, VERTEX.z);
	along = s / LONG;
	around = a;
	vec3 here = shape(s, a);
	vec3 sideways = shape(s, a + 0.03) - shape(s, a - 0.03);
	vec3 outward = shape(min(s + 0.0008, LONG), a) - shape(s - 0.0008, a);
	NORMAL = normalize(cross(outward, sideways));
	// It breathes a little.
	VERTEX = here + NORMAL * 0.0006 * open * along * sin(TIME * 0.9 + a * 2.0);
}

void fragment() {
	// Five folds run to the tips; between them it is thinner and bluer.
	float fold = 0.5 + 0.5 * cos(5.0 * around);
	float ray = pow(fold, 14.0 - 8.0 * along) * smoothstep(0.32, 0.55, along);
	float fine = 0.5 + 0.5 * cos(70.0 * around + sin(along * 24.0) * 1.5);
	vec3 petal = mix(vec3(0.34, 0.42, 0.78), vec3(0.80, 0.82, 0.97), smoothstep(0.42, 0.98, along + 0.10 * fold)) * (0.90 + 0.10 * fine);
	petal = mix(petal, vec3(0.95, 0.96, 0.74), ray * 0.85);
	petal = mix(vec3(0.60, 0.74, 0.30), petal, smoothstep(0.36, 0.52, along));
	// The bud is greener where its folds meet.
	vec3 bud = mix(vec3(0.72, 0.78, 0.60), vec3(0.42, 0.55, 0.28), pow(0.5 + 0.5 * cos(5.0 * around), 2.0));
	vec3 paint = mix(bud, petal, smoothstep(0.05, 0.7, open)) * max(COLOR.r * 2.0, 0.0);
	ALBEDO = paint * mix(0.80, 0.42, open);
	ROUGHNESS = 0.7;
	SPECULAR = 0.2;
	EMISSION = paint * paint * mix(vec3(0.03), vec3(0.42, 0.46, 0.56) * glow, open);
}
