shader_type spatial;
render_mode cull_disabled;
// A sea that is taking the weather personally. Drawn on a finely divided plane.

uniform vec3 deep : source_color = vec3(0.03, 0.07, 0.16);
uniform vec3 shallow : source_color = vec3(0.10, 0.30, 0.42);
uniform vec3 foam : source_color = vec3(0.78, 0.86, 0.95);
uniform float high = 0.34;

#include "res://trips/reality.gdshaderinc"

varying vec2 place;

float hill(vec2 p, vec2 way, float length_, float speed) {
	float s = 0.5 + 0.5 * sin(dot(p, way) * 6.2831 / length_ + TIME * speed);
	return 1.0 - 2.0 * pow(1.0 - s, 0.75);
}

float height(vec2 p) {
	p += 0.18 * vec2(sin(p.y * 1.1 + TIME * 0.3), sin(p.x * 0.9 - TIME * 0.2));
	float h = 0.55 * hill(p, vec2(0.92, 0.39), 3.4, 1.15) + 0.28 * hill(p, vec2(0.60, -0.80), 1.9, 1.7)
			+ 0.13 * hill(p, vec2(-0.30, 0.95), 1.05, 2.3) + 0.06 * hill(p, vec2(0.98, -0.2), 0.52, 3.4);
	return h * high;
}

void vertex() {
	place = VERTEX.xz;
	VERTEX.y += height(place);
}

void fragment() {
	float e = 0.03;
	float h = height(place);
	vec2 slope = vec2(height(place + vec2(e, 0.0)) - h, height(place + vec2(0.0, e)) - h) / e;
	vec2 drift_ = place * 3.0 + vec2(TIME * 0.5, 0.0);
	float fine = trip_noise(vec3(drift_ * 2.6, TIME * 0.7));
	slope += 0.35 * vec2(trip_noise(vec3(drift_ * 3.0, TIME)) - 0.5, trip_noise(vec3(drift_ * 3.0 + 9.0, TIME)) - 0.5);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(vec3(-slope.x, 1.0, -slope.y)), 0.0)).xyz);
	float up = h / high;
	float crest = smoothstep(0.42, 0.85, up + 0.5 * (fine - 0.5));
	float lace = smoothstep(0.58, 0.72, trip_noise(vec3(place * 4.2 + 0.3 * slope, TIME * 0.35))) * smoothstep(-0.7, 0.4, up) * 0.45;
	float white = clamp(crest + lace, 0.0, 1.0);
	ALBEDO = mix(mix(deep, shallow, smoothstep(-0.5, 0.9, up)), foam, white * 0.9);
	ROUGHNESS = mix(0.16, 0.85, white);
	SPECULAR = 0.6;
}
