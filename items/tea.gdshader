shader_type spatial;
render_mode cull_disabled;
// Tea in the cup: level with the world however the cup is held, clear at the edge where the
// glaze shines through and deep in the middle, with a few petals adrift on it. The mesh is a
// flat disc; this bends it into the cup and keeps its rim on the inside of the wall.

uniform vec3 liquid : source_color = vec3(0.66, 0.51, 0.18);
/// The petals, and the light that some leaves have in them.
uniform vec3 petal : source_color = vec3(0.64, 0.55, 0.88);
/// Lights that wander below the surface.
uniform float glitter : hint_range(0.0, 1.0) = 0.1;
/// Bubbles in a hurry.
uniform float fizz : hint_range(0.0, 1.0) = 0.0;

/// Height of the tea in the middle.
uniform float level = 0.05;
/// How far the surface leans, along the world's X and Z.
uniform vec2 slosh = vec2(0.0);
/// Small waves, right after something happened.
uniform float stir = 0.0;
#include "res://trips/reality.gdshaderinc"

const float DISC = 0.0475;
const float BOTTOM = 0.0145;
const float LIP = 0.0965;

varying vec2 across;
varying float ring;
varying float deep;

/// How wide the cup is inside, at a height.
float inside(float y) {
	return min(0.026 + 0.0195 * sqrt(clamp((y - BOTTOM) / 0.0145, 0.0, 1.0)), 0.0455) + 0.016 * max(y - 0.03, 0.0);
}

float height(vec2 p, vec3 up) {
	float lean = -dot(p, up.xz) / max(up.y, 0.22);
	float waves = stir * 0.0013 * (sin(p.x * 230.0 + TIME * 15.0) + sin(p.y * 260.0 - TIME * 17.0));
	return clamp(level + lean + waves, BOTTOM, LIP);
}

void vertex() {
	vec3 up = normalize((inverse(MODEL_MATRIX) * vec4(slosh.x, 1.0, slosh.y, 0.0)).xyz);
	ring = length(VERTEX.xz) / DISC;
	vec2 way = VERTEX.xz / max(length(VERTEX.xz), 0.00001);
	// Where the wall is depends on the height there, and the other way round.
	float y = level;
	for (int i = 0; i < 3; i++) {
		y = height(way * inside(y) * ring, up);
	}
	across = way * inside(y) * ring;
	deep = y - BOTTOM;
	const float STEP = 0.0015;
	float dx = height(across + vec2(STEP, 0.0), up) - y;
	float dz = height(across + vec2(0.0, STEP), up) - y;
	// It climbs the wall a little, as tea does.
	y += 0.0011 * smoothstep(0.90, 1.0, ring);
	NORMAL = normalize(vec3(-dx, STEP, -dz) - vec3(way.x, 0.0, way.y) * STEP * 0.8 * smoothstep(0.90, 1.0, ring));
	VERTEX = vec3(across.x, y, across.y);
}

void fragment() {
	float thick = clamp(deep / 0.05, 0.0, 1.0);
	// Slow whorls, darker and lighter, from the leaf that is still drawing.
	vec2 drift = vec2(sin(TIME * 0.11), cos(TIME * 0.13)) * 0.6;
	float bend = trip_noise(vec3(across * 55.0 + drift, TIME * 0.10));
	float whorl = trip_noise(vec3(across * 95.0 + bend * 2.4 + drift, TIME * 0.06 + 4.0));
	float depth = thick * (1.0 - 0.80 * ring * ring) * (0.80 + 0.40 * whorl);
	vec3 pure = max(mix(vec3(dot(liquid, vec3(0.3, 0.6, 0.1))), liquid, 1.35), vec3(0.0));
	vec3 clear = mix(vec3(0.92, 0.87, 0.76), pure, 0.62 + 0.33 * thick) * (0.70 + 0.45 * liquid);
	vec3 color = mix(clear, liquid * liquid * 0.55 + liquid * 0.16, clamp(depth, 0.0, 1.0));
	vec3 glow = liquid * liquid * 0.10 * (1.0 - depth);
	// Lamplight, bent by the surface, dances on the wall of the cup.
	float net = abs(sin(across.x * 210.0 + bend * 7.0 + TIME * 0.7) + sin(across.y * 190.0 - bend * 6.0 - TIME * 0.6));
	glow += mix(liquid, vec3(1.0, 0.9, 0.7), 0.5) * smoothstep(0.24, 0.0, net) * 0.07 * (1.0 - depth);
	// A thin veil of steam that slides over it.
	float veil = trip_noise(vec3(across * 42.0 + vec2(TIME * 0.10, -TIME * 0.07), TIME * 0.12));
	color = mix(color, vec3(0.86, 0.85, 0.84), smoothstep(0.56, 0.85, veil) * 0.13);
	vec3 bump = vec3(0.0);
	float dry = 0.0;
	// Petals: five of them, each with a crease, turning as they go.
	float span = 0.034 * smoothstep(0.0, 0.03, deep);
	for (int i = 0; i < 5; i++) {
		float n = float(i);
		float turn = n * 2.4 + TIME * (0.035 + 0.012 * n);
		vec2 at = vec2(sin(turn), cos(turn)) * span * (0.42 + 0.15 * n) + slosh * 0.012;
		float spin = n * 1.7 + TIME * (0.06 - 0.03 * n);
		vec2 p = mat2(vec2(cos(spin), -sin(spin)), vec2(sin(spin), cos(spin))) * (across - at) / (0.0052 + 0.0009 * n);
		float width = 0.52 * (1.0 - 0.30 * p.x);
		float shape = length(vec2(p.x, p.y / width));
		float here = 1.0 - smoothstep(0.90, 1.0, shape);
		// The tea draws up to its edge.
		color = mix(color, color * 0.62, (1.0 - smoothstep(1.0, 1.45, shape)) * (1.0 - here) * 0.8);
		vec3 leaf = petal * (0.62 + 0.40 * smoothstep(1.0, 0.0, abs(p.y) * 1.8) + 0.16 * p.x);
		leaf *= 1.0 - 0.28 * (1.0 - smoothstep(0.02, 0.10, abs(p.y)));
		color = mix(color, leaf, here);
		glow = mix(glow, petal * glitter * 0.5, here);
		bump += vec3(0.0, 0.0, 1.0) * p.y * here * 0.35;
		dry = max(dry, here);
	}
	// Lights below the surface, for the leaves that have them.
	vec2 cell = across * 170.0 + vec2(whorl, bend) * 1.5 + drift;
	float number = trip_hash(vec3(floor(cell), 3.0));
	float wink = pow(0.5 + 0.5 * sin(TIME * (0.8 + 2.0 * number) + number * 40.0), 3.0);
	glow += petal * step(1.0 - 0.42 * glitter, number) * smoothstep(0.34, 0.0, length(fract(cell) - 0.5)) * wink * glitter * 1.6 * (1.0 - dry);
	// And bubbles that cannot wait.
	vec2 pearl = across * 260.0;
	float when = trip_hash(vec3(floor(pearl), 8.0));
	float age = fract(TIME * (0.7 + when) + when * 13.0);
	float rim = smoothstep(0.12, 0.04, abs(length(fract(pearl) - 0.5) - 0.34 * age));
	color += (liquid + 0.35) * rim * step(1.0 - 0.45 * fizz * (0.4 + ring), when) * (1.0 - age) * 0.6 * (1.0 - dry);
	ALBEDO = color;
	EMISSION = glow;
	ROUGHNESS = mix(0.05, 0.6, dry);
	SPECULAR = mix(0.65, 0.3, dry);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(bump, 0.0)).xyz);
}
