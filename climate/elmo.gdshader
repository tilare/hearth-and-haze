shader_type spatial;
// Saint Elmo's fire: a brush of violet threads that stands on whatever reaches into a thunderstorm. Always upright.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;

instance uniform float strength = 0.0;
instance uniform float lot = 0.0;

float noise1(float x) {
	float at = floor(x);
	float part = fract(x);
	return mix(fract(sin(at * 127.1) * 43758.5), fract(sin((at + 1.0) * 127.1) * 43758.5), part * part * (3.0 - 2.0 * part));
}

void vertex() {
	vec3 middle = MODEL_MATRIX[3].xyz;
	vec3 toward = INV_VIEW_MATRIX[3].xyz - middle;
	vec3 right = normalize(vec3(toward.z, 0.0, -toward.x) + vec3(0.0001, 0.0, 0.0));
	float size = length(MODEL_MATRIX[1].xyz);
	vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), normalize(cross(toward, right)), 0.5));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(middle + (right * VERTEX.x + up * (VERTEX.y + 0.5 - 0.23)) * size, 1.0)).xyz;
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, (1.0 - UV.y) * 1.30 - 0.30);
	float seconds = TIME + lot * 17.0;
	float light = 0.0;
	// Threads fan out from one point, each breathing in its own time.
	for (int i = 0; i < 7; i++) {
		float number = float(i) - 3.0;
		float lean = number * 0.15 + (noise1(seconds * 2.1 + number * 9.0) - 0.5) * 0.16;
		float tall = (0.55 + 0.45 * noise1(seconds * 3.0 + number * 5.3)) * (1.0 - 0.075 * abs(number)) * (0.45 + 0.55 * strength);
		float off = abs(p.x - lean * p.y * (1.0 + 0.7 * p.y) - 0.02 * sin(p.y * 16.0 + seconds * 7.0 + number));
		light += exp(-off * mix(70.0, 34.0, p.y)) * smoothstep(tall, tall * 0.25, p.y) * smoothstep(-0.02, 0.05, p.y);
	}
	float root = exp(-dot(p * vec2(1.0, 0.8), p * vec2(1.0, 0.8)) * 42.0);
	float halo = exp(-dot(p - vec2(0.0, 0.25), p - vec2(0.0, 0.25)) * 7.0) * smoothstep(1.0, 0.5, abs(p.x)) * smoothstep(1.0, 0.7, p.y) * smoothstep(-0.14, 0.05, p.y);
	// Nothing may reach the edge of the square it is drawn on.
	light *= smoothstep(1.0, 0.8, abs(p.x));
	root *= smoothstep(-0.30, -0.12, p.y);
	ALBEDO = (vec3(0.42, 0.34, 1.0) * light * 0.75 + vec3(0.75, 0.72, 1.0) * root * 1.1 + vec3(0.16, 0.10, 0.50) * halo * 0.5) * strength;
}
