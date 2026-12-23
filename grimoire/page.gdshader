shader_type spatial;
render_mode cull_disabled, specular_disabled;
// A sheet of paper hinged at the spine. The mesh runs from x = 0 (spine) to 1 (edge);
// `turn` swings it from the right half (0) to the left half (1).

uniform sampler2D front_ink : source_color, filter_linear, repeat_disable, hint_default_transparent;
uniform sampler2D back_ink : source_color, filter_linear, repeat_disable, hint_default_transparent;
uniform vec3 paper : source_color = vec3(0.93, 0.85, 0.68);
uniform vec3 aged : source_color = vec3(0.70, 0.52, 0.31);
uniform vec2 page_size = vec2(0.18, 0.25);
uniform float turn : hint_range(0.0, 1.0) = 0.0;
/// How far the edge trails behind the hinge. Its sign follows the direction.
uniform float curl = 0.0;
/// Height of the soft bulge near the spine. Flat while the book is closed.
uniform float bulge = 0.012;
uniform float lift = 0.0;
/// Keeps the text readable in the dark.
uniform float glow = 0.16;

varying vec3 page_normal;
varying vec2 place;

vec3 bend(float x) {
	float angle = PI * turn - curl * sin(PI * turn) * x;
	float rise = bulge * sin(PI * pow(max(x, 0.0), 0.55)) + lift;
	return vec3(cos(angle) * x * page_size.x, 0.0, sin(angle) * x * page_size.x + rise);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

void vertex() {
	place = VERTEX.xy;
	vec3 along = bend(min(VERTEX.x + 0.01, 1.0)) - bend(max(VERTEX.x - 0.01, 0.0));
	VERTEX = bend(VERTEX.x) + vec3(0.0, VERTEX.y * page_size.y, 0.0);
	NORMAL = normalize(cross(along, vec3(0.0, 1.0, 0.0)));
	page_normal = MODELVIEW_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	vec3 normal = normalize(page_normal);
	bool front = dot(normal, VIEW) > 0.0;
	NORMAL = front ? normal : -normal;
	vec2 uv = vec2(front ? place.x : 1.0 - place.x, 0.5 - place.y);
	vec4 ink = front ? texture(front_ink, uv) : texture(back_ink, uv);
	vec2 border = min(uv, 1.0 - uv);
	float stain = noise(uv * vec2(5.0, 7.0)) * 0.6 + noise(uv * 23.0) * 0.25 + noise(uv * vec2(240.0, 60.0)) * 0.15;
	float wear = smoothstep(0.09, 0.0, min(border.x, border.y) + stain * 0.05);
	vec3 color = mix(paper, aged, clamp(wear * 0.55 + (stain - 0.4) * 0.22, 0.0, 1.0));
	// The gutter is always in shadow.
	color *= mix(0.55, 1.0, smoothstep(0.0, 0.11, place.x));
	ALBEDO = color * (1.0 - ink.a) + ink.rgb;
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * glow;
}
