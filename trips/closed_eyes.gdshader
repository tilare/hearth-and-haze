shader_type canvas_item;
// What is behind closed eyes on Wisecaps (trips/closed_eyes.gd), and the lids that sink before it.

uniform float closed : hint_range(0.0, 1.0) = 0.0;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
/// Music. Obeys Settings.flashing already.
uniform float pulse : hint_range(0.0, 1.0) = 0.0;

float grain(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float soft(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(grain(i), grain(i + vec2(1.0, 0.0)), f.x), mix(grain(i + vec2(0.0, 1.0)), grain(i + vec2(1.0, 1.0)), f.x), f.y);
}

/// Embers, moss, gold and plum.
vec3 ember(float t) {
	return vec3(0.46, 0.25, 0.17) + vec3(0.44, 0.27, 0.17) * cos(TAU * (t + vec3(0.02, 0.20, 0.55)));
}

/// A wreath of leaves around the middle, endless inward and outward.
float wreath(vec2 p, float count, float turn, float drift) {
	float far = log(length(p) + 0.0001);
	float angle = atan(p.y, p.x) + turn + far * 0.55;
	vec2 cell = vec2(angle / TAU * count, far * count / TAU - drift);
	cell.x += 0.5 * mod(floor(cell.y), 2.0);
	vec2 q = fract(cell) - 0.5;
	float width = 0.34 * sin(PI * clamp(q.y + 0.5, 0.0, 1.0)) * (1.0 - 0.45 * (q.y + 0.5));
	float leaf = smoothstep(width + 0.045, width - 0.02, abs(q.x));
	float vein = smoothstep(0.035, 0.0, abs(q.x)) + 0.6 * smoothstep(0.10, 0.0, abs(fract(q.y * 5.0 + abs(q.x) * 3.5) - 0.5)) * leaf;
	return leaf * (0.35 + 0.30 * (q.y + 0.5)) + vein * leaf * 0.5;
}

void fragment() {
	vec2 size = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 p = (UV - 0.5) * vec2(size.x / size.y, 1.0) * 2.0;
	float t = TIME;
	// It never lies quite still.
	vec2 bent = p + 0.10 * vec2(sin(p.y * 2.3 + t * 0.31), sin(p.x * 2.0 - t * 0.27)) + 0.05 * vec2(sin(p.y * 5.1 - t * 0.4), cos(p.x * 4.7 + t * 0.36));
	float far = length(bent);
	float swells = 0.75 + 0.25 * sin(t * 0.42) + 0.55 * pulse;
	// Rings of a tree, growing.
	float wobble = soft(bent * 2.2 + 3.0) * 0.9 + soft(bent * 5.0) * 0.25;
	float rings = pow(0.5 + 0.5 * sin((far + wobble * 0.32) * 26.0 - t * 0.9), 3.0);
	float outer = wreath(bent, 14.0, t * 0.035, t * 0.10);
	float inner = wreath(bent * 1.15, 9.0, -t * 0.05, t * 0.10 + 0.4);
	float which = 0.5 + 0.5 * sin(t * 0.11);
	vec3 light = ember(far * 0.32 - t * 0.030) * outer * (0.55 + 0.45 * which);
	light += ember(far * 0.25 + 0.35 + t * 0.022) * inner * (1.0 - 0.6 * which) * 0.8;
	light += ember(wobble * 0.5 + 0.12 - t * 0.017) * rings * mix(0.20, 0.46, 1.0 - which);
	light *= swells * smoothstep(0.02, 0.35, far) * (1.0 - smoothstep(1.2, 2.2, far) * 0.7);
	// Spores rise from below.
	for (int i = 0; i < 3; i++) {
		float layer = float(i);
		vec2 q = p * (5.0 + layer * 3.0) + vec2(sin(t * 0.2 + layer * 2.0) * 0.6, t * (0.30 + 0.12 * layer));
		vec2 cell = floor(q);
		vec2 inside = fract(q) - 0.5 - 0.32 * vec2(grain(cell) - 0.5, grain(cell + 7.0) - 0.5) * 2.0;
		light += ember(grain(cell + 3.0)) * smoothstep(0.11, 0.0, length(inside)) * step(0.62, grain(cell + 11.0)) * (0.5 + 0.5 * sin(t * 1.1 + grain(cell) * TAU)) * 0.9;
	}
	// Warm dark, with the glow of the hearth through the lids.
	vec3 dark = vec3(0.060, 0.018, 0.012) * (1.0 - 0.35 * far) + vec3(0.012, 0.004, 0.010);
	vec3 behind = max(dark, vec3(0.004)) + light * light * (0.8 + 1.1 * strength);
	// The lids meet a little below the middle, and their edges are soft.
	float bow = 0.16 * (1.0 - p.x * p.x * 0.32);
	float meet = 0.18;
	float gap = 1.45 * (1.0 - smoothstep(0.0, 0.82, closed));
	float above = smoothstep(-0.16, 0.05, (meet - gap * (1.0 + bow)) - p.y);
	float below = smoothstep(-0.16, 0.05, p.y - (meet + gap * (0.75 + bow)));
	float lid = max(max(above, below), smoothstep(0.55, 0.85, closed));
	// First it is only dark, then the eyes get used to it.
	float used = smoothstep(0.78, 1.0, closed);
	COLOR = vec4(mix(dark * 0.7, behind, used), lid);
}
