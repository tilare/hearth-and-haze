shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, world_vertex_coords;
// A small flame on a wick: blue at its foot, clear around the wick, white and gold above, with a
// tip that wanders. Every flame is four points that all lie on the wick; this spreads them out
// toward whoever looks. UV is the corner (0 to 1), UV2 the width and height in meters.

uniform vec3 white : source_color = vec3(1.0, 0.93, 0.72);
uniform vec3 gold : source_color = vec3(1.0, 0.68, 0.24);
uniform vec3 tip : source_color = vec3(1.0, 0.36, 0.08);
uniform vec3 foot : source_color = vec3(0.16, 0.34, 1.0);
uniform float energy = 3.4;

varying flat float number;

float wander(float at) {
	return sin(at) * 0.5 + sin(at * 2.3 + 1.7) * 0.3 + sin(at * 5.1 + 0.4) * 0.2;
}

void vertex() {
	vec3 wick = VERTEX;
	number = fract(sin(dot(floor(MODEL_MATRIX[3].xz * 50.0) + floor(UV2 * 900.0), vec2(12.9898, 78.233))) * 43758.5453);
	vec3 aside = INV_VIEW_MATRIX[0].xyz;
	aside = normalize(vec3(aside.x, 0.0, aside.z) + vec3(0.0001, 0.0, 0.0));
	// From above it would be a line, so there it leans toward the eye.
	vec3 look = normalize(CAMERA_POSITION_WORLD - wick);
	vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.55 * smoothstep(0.3, 1.0, abs(look.y))));
	vec2 size = UV2 * vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	VERTEX = wick + aside * (UV.x - 0.5) * size.x + up * (UV.y - 0.10) * size.y + look * 0.004;
}

void fragment() {
	float time = TIME * (1.0 + 0.25 * number) + number * 60.0;
	// The quad is wider and higher than the flame, for its glow.
	vec2 p = vec2((UV.x - 0.5) * 2.0, (UV.y - 0.10) / 0.72);
	float tall = 0.90 + 0.10 * wander(time * 3.1);
	float y = p.y / tall;
	float x = p.x - (0.16 * wander(time * 1.7) + 0.06 * wander(time * 6.3 - y * 3.0)) * y * y;
	float inside = clamp(y, 0.0, 1.0);
	// A drop: round below, drawn out above.
	float wide = 0.36 * pow(inside, 0.42) * pow(1.0 - inside, 0.80) * 1.75;
	float across = abs(x) / max(wide, 0.001);
	float within = step(0.0, y) * step(y, 1.0);
	float body = (1.0 - smoothstep(0.55, 1.0, across)) * within;
	float heart = (1.0 - smoothstep(0.0, 0.85, across)) * within;
	vec3 color = mix(gold, white, smoothstep(0.15, 0.75, heart) * (1.0 - smoothstep(0.62, 0.95, y)));
	color = mix(color, tip, smoothstep(0.62, 1.0, y) * 0.75 + (1.0 - heart) * 0.25);
	float low = 1.0 - smoothstep(0.02, 0.24, y);
	color = mix(color, foot, low * 0.85);
	float solid = body * mix(1.0, 0.45, low);
	// Around the wick it is clear and dim.
	float hollow = (1.0 - smoothstep(0.05, 0.19, length(vec2(x * 0.9, (y - 0.13) * 0.8))));
	solid *= 1.0 - 0.45 * hollow;
	color *= 1.0 - 0.45 * hollow;
	float wick = (1.0 - smoothstep(0.025, 0.05, abs(p.x))) * (1.0 - smoothstep(0.13, 0.17, p.y)) * step(-0.14, p.y);
	color = mix(color * energy, vec3(0.05, 0.03, 0.03) + tip * 1.6 * smoothstep(0.10, 0.15, p.y), wick);
	solid = max(solid, wick);
	// The air glows a little.
	float halo = pow(max(1.0 - length(vec2(p.x, (UV.y - 0.45) * 1.85)), 0.0), 2.0) * 0.16;
	float share = solid + halo * (1.0 - solid);
	ALBEDO = mix(gold * 1.4, color, solid / max(share, 0.0001));
	ALPHA = share;
}
