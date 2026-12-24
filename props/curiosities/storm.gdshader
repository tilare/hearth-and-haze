shader_type spatial;
render_mode unshaded, blend_add, shadows_disabled, cull_disabled, depth_draw_never;
// Lightning in a flask. One quad that faces the eyes; every bolt runs from the knob in the middle
// to the glass, and most of them prefer the finger on the other side of it.

/// How much of a storm is left, from 0 to 1.
uniform float charge = 0.6;
/// Where the finger is, from the knob, in meters, and how much it is there.
uniform vec2 finger = vec2(0.0);
uniform float touched = 0.0;
/// Right after it was let go or fed.
uniform float burst = 0.0;
/// Counts up; the bolts jump with it.
uniform float clock = 0.0;
const int BOLTS = 6;
#include "res://trips/reality.gdshaderinc"

varying vec2 at;

void vertex() {
	at = VERTEX.xy;
	vec3 middle = MODEL_MATRIX[3].xyz;
	vec3 to = normalize(CAMERA_POSITION_WORLD - middle);
	vec3 side = normalize(vec3(to.z, 0.0, -to.x) + vec3(0.00001));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(middle + side * VERTEX.x + cross(to, side) * VERTEX.y, 1.0)).xyz;
}

/// Half the width of the flask at a height, from the knob.
float wide(float y) {
	return 0.077 * sqrt(max(1.0 - pow(abs(y) / 0.079, 2.6), 0.0));
}

float jagged(float along, float seed) {
	float a = trip_noise(vec3(along * 62.0, seed, 0.0)) - 0.5;
	float b = trip_noise(vec3(along * 190.0, seed, 5.0)) - 0.5;
	return a * 0.030 + b * 0.011;
}

void fragment() {
	float r = length(at);
	float inside = smoothstep(1.0, 0.94, abs(at.x) / max(wide(at.y), 0.0001)) * step(0.0002, wide(at.y));
	vec3 light = vec3(0.0);
	float toward = atan(finger.y, finger.x);
	float power = charge * (0.75 + 0.25 * touched) + burst;
	for (int i = 0; i < BOLTS; i++) {
		float n = float(i);
		if (n + 0.5 > 1.0 + float(BOLTS - 1) * power) {
			break;
		}
		// Each keeps its place for a moment and then fades into the next, without a hard flicker.
		float pace = 1.7 + 0.37 * n + burst * 2.0;
		float step_ = floor(clock * pace + n * 0.37);
		float life = fract(clock * pace + n * 0.37);
		float free = trip_hash(vec3(n, step_, 1.0)) * TAU + 0.35 * sin(clock * 0.7 + n);
		float led = toward + (trip_hash(vec3(n, step_, 2.0)) - 0.5) * 0.55;
		float drawn = touched * step(n, 3.5);
		float a = mix(free, led, drawn);
		vec2 along = vec2(cos(a), sin(a));
		float far = dot(at, along);
		float off = dot(at, vec2(-along.y, along.x));
		float seed = n * 17.0 + step_ * 3.1 + life * 0.35;
		float bend = jagged(far, seed) * smoothstep(0.008, 0.030, far);
		float d = abs(off - bend);
		float shown = smoothstep(0.006, 0.012, far) * smoothstep(0.0, 0.18, life) * smoothstep(1.0, 0.55, life);
		light += (vec3(0.80, 0.86, 1.0) * smoothstep(0.0013, 0.0003, d) * 1.5 + vec3(0.32, 0.40, 1.0) * 0.0000060 / (d * d + 0.0000100) * 0.8) * shown;
		// A twig that leaves it halfway.
		float fork = 0.022 + 0.022 * trip_hash(vec3(n, step_, 4.0));
		float lean = (trip_hash(vec3(n, step_, 5.0)) - 0.5) * 1.6;
		float t = abs(off - bend - (far - fork) * lean - jagged(far, seed + 40.0) * 0.4 * smoothstep(0.0, 0.02, far - fork));
		light += vec3(0.42, 0.50, 1.0) * smoothstep(0.0009, 0.0002, t) * step(fork, far) * smoothstep(fork + 0.035, fork, far) * shown * 0.8;
	}
	// The knob glows, and a violet haze hangs around it.
	light += vec3(0.55, 0.50, 1.0) * (0.07 * exp(-r * 52.0) + 0.28 * exp(-r * 130.0)) * (0.4 + power);
	light += vec3(0.30, 0.22, 0.75) * 0.05 * power * trip_noise(vec3(at * 45.0, clock * 0.5));
	// Where a bolt meets the glass under the finger.
	light += vec3(0.70, 0.72, 1.0) * exp(-length(at - finger) * 190.0) * touched * (0.3 + power) * 0.9;
	ALBEDO = light * inside * (0.55 + 0.9 * power);
}
