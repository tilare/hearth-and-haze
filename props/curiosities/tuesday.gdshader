shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
// Last Tuesday, as far as it could be saved: a gray afternoon with a little rain, turning slowly.
// One quad that faces the eyes, cut to the shape of the jar.

/// How much of it comes back.
instance uniform float again = 0.0;
/// Half the width and half the height of the quad.
const vec2 SIZE = vec2(0.060, 0.072);
#include "res://trips/reality.gdshaderinc"

varying vec2 at;

void vertex() {
	at = VERTEX.xy;
	vec3 middle = MODEL_MATRIX[3].xyz;
	vec3 to = CAMERA_POSITION_WORLD - middle;
	vec3 side = normalize(vec3(to.z, 0.0, -to.x) + vec3(0.00001));
	VERTEX = (inverse(MODEL_MATRIX) * vec4(middle + side * VERTEX.x + vec3(0.0, VERTEX.y, 0.0), 1.0)).xyz;
}

void fragment() {
	float widest = 0.0525 * sqrt(max(1.0 - pow(abs(at.y + 0.008) / 0.066, 2.4), 0.0));
	float inside = smoothstep(1.0, 0.72, abs(at.x) / max(widest, 0.001)) * step(0.001, widest);
	float r = length(at) / 0.055;
	float turn = atan(at.y, at.x) + TIME * (0.10 + 0.9 * again) - r * 2.4;
	vec3 p = vec3(cos(turn) * r, sin(turn) * r, TIME * 0.05) * 2.6;
	float mist = trip_noise(p + trip_noise(p * 2.1) * 1.2) * 0.65 + trip_noise(p * 3.7) * 0.35;
	vec3 color = mix(vec3(0.16, 0.19, 0.27), vec3(0.62, 0.66, 0.74), smoothstep(0.30, 0.72, mist));
	color = mix(color, vec3(0.95, 0.72, 0.42), smoothstep(0.55, 0.85, mist) * (0.25 + 0.6 * again));
	vec2 wet = vec2(at.x * 420.0, at.y * 60.0 + TIME * 5.0);
	float rain = step(0.93, trip_hash(vec3(floor(wet), 2.0))) * smoothstep(0.5, 0.0, abs(fract(wet.x) - 0.5));
	color += rain * 0.22;
	ALBEDO = color * (0.55 + 0.6 * again);
	ALPHA = inside * mix(0.35, 0.85, smoothstep(0.25, 0.65, mist));
}
