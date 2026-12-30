shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// Chunky ice facets that grow inward from the edges of each window pane.

uniform float frost : hint_range(0.0, 1.0) = 0.0;
/// The window goes along with its wall on Star Tincture.
global uniform float trip_cosmos;
uniform vec2 size = vec2(1.5, 1.7);
/// Heights of the crossbar, as a fraction from the top.
uniform float bar = 0.382;

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

float edge_distance(vec2 uv) {
	float x = min(uv.x, min(1.0 - uv.x, abs(uv.x - 0.5))) * size.x;
	float y = min(uv.y, min(1.0 - uv.y, abs(uv.y - bar))) * size.y;
	return min(x, y);
}

void fragment() {
	const float CELLS = 17.0;
	vec2 p = UV * size * CELLS;
	vec2 cell = floor(p);
	float nearest = 9.0;
	float second = 9.0;
	vec2 owner = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = cell + vec2(float(x), float(y));
			vec2 point = c + hash2(c);
			float d = distance(p, point);
			if (d < nearest) {
				second = nearest;
				nearest = d;
				owner = point;
			} else if (d < second) {
				second = d;
			}
		}
	}
	vec2 random = hash2(owner);
	// Each facet freezes at its own moment, edges first.
	float start = edge_distance(owner / (CELLS * size)) * 1.9 + random.x * 0.22;
	float grown = smoothstep(start, start + 0.16, frost);
	float ridge = 1.0 - smoothstep(0.02, 0.12, second - nearest);

	ALBEDO = mix(vec3(0.62, 0.74, 0.90), vec3(0.93, 0.97, 1.0), max(random.y * 0.7, ridge));
	ALPHA = grown * mix(0.45 + 0.35 * random.x, 0.92, ridge);
	ALPHA *= 1.0 - smoothstep(0.3, 0.6, trip_cosmos);
	ROUGHNESS = 0.35;
	NORMAL = normalize(NORMAL + vec3((random - 0.5) * 0.7, 0.0));
	EMISSION = vec3(0.35, 0.45, 0.65) * 0.12 * grown;
}
