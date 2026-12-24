shader_type spatial;
render_mode cull_disabled;
// The sea in the bottle. props/bottle_ship.gd repeats height(), so that the ship rides on it.

/// How far the waves have come, and how high they go.
uniform float phase = 0.0;
uniform float rough = 0.3;
uniform float rain = 0.0;
/// 0 at night, 1 by day.
uniform float day = 1.0;
/// Where the surface lies when it is calm.
const float LEVEL = 0.105;
const vec3 DEEP = vec3(0.006, 0.045, 0.085);
const vec3 SHALLOW = vec3(0.012, 0.150, 0.190);
/// Which way the ship is turned: 22 degrees toward the room.
const vec2 COURSE = vec2(0.927, 0.375);
#include "res://trips/reality.gdshaderinc"

varying vec3 local;
varying float top;

float height(vec2 p) {
	return rough * (0.0046 * sin(p.x * 46.0 + phase) + 0.0022 * sin(p.x * 83.0 - p.y * 37.0 + phase * 1.6 + 1.0)
			+ 0.0014 * sin(p.y * 110.0 + p.x * 29.0 + phase * 2.1));
}

void vertex() {
	top = smoothstep(LEVEL - 0.022, LEVEL - 0.0005, VERTEX.y);
	VERTEX.y += height(VERTEX.xz) * top;
	local = VERTEX;
}

void fragment() {
	float up = smoothstep(0.9, 1.0, top);
	vec3 color;
	if (up > 0.5) {
		vec2 p = local.xz;
		vec2 fine = p + vec2(phase * 0.010, 0.0);
		float e = 0.0012;
		float h = height(p) + 0.0011 * trip_noise(vec3(fine * 210.0, phase * 0.3));
		float hx = height(p + vec2(e, 0.0)) + 0.0011 * trip_noise(vec3((fine + vec2(e, 0.0)) * 210.0, phase * 0.3));
		float hz = height(p + vec2(0.0, e)) + 0.0011 * trip_noise(vec3((fine + vec2(0.0, e)) * 210.0, phase * 0.3));
		vec3 n = normalize(vec3(h - hx, e, h - hz));
		NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n, 0.0)).xyz);
		float crest = smoothstep(0.35, 1.0, height(p) / 0.0075);
		color = mix(DEEP, SHALLOW, 0.30 + 0.5 * crest);
		// Foam on the crests, at the glass, around the hull and in its wake.
		float lace = trip_noise(vec3(fine * 420.0, phase * 0.5));
		vec2 q = vec2(dot(p, COURSE), dot(p, vec2(-COURSE.y, COURSE.x)));
		float hull = length((q - vec2(-0.004, 0.0)) / vec2(0.088, 0.0245));
		float behind = smoothstep(-0.06, -0.09, q.x) * smoothstep(-0.21, -0.09, q.x);
		float wake = behind * (smoothstep(0.010, 0.002, abs(abs(q.y) - 0.012 - (-0.07 - q.x) * 0.16)) + 0.5 * smoothstep(0.012, 0.0, abs(q.y)));
		float foam = crest * 0.75 + smoothstep(1.35, 1.0, hull) * 0.9 + wake * 0.9;
		foam = smoothstep(0.48, 0.80, foam * (0.45 + lace));
		// Drops of rain, each a short bright dot.
		vec2 cell = floor(p * 170.0);
		float when = fract(trip_hash(vec3(cell, 3.0)) + TIME * 1.7);
		float drop = smoothstep(0.35, 0.10, length(fract(p * 170.0) - 0.5)) * step(when, 0.12) * step(0.55, trip_hash(vec3(cell, floor(TIME * 1.7))));
		foam = max(foam, drop * rain);
		color = mix(color, vec3(0.78, 0.86, 0.88), foam);
		ROUGHNESS = mix(0.10, 0.7, foam);
		EMISSION = color * mix(0.10, 0.16, day) + vec3(0.02, 0.34, 0.36) * foam * 0.30 * (1.0 - day);
	} else {
		// Below the surface, seen through the glass: light from above that gets lost.
		float deep = clamp((LEVEL - local.y) / 0.075, 0.0, 1.0);
		float shafts = trip_noise(vec3(local.x * 60.0 + local.y * 24.0 + phase * 0.25, local.z * 30.0, phase * 0.12));
		color = mix(SHALLOW, DEEP * 0.6, smoothstep(0.0, 0.8, deep)) * (0.7 + 0.6 * shafts * (1.0 - deep));
		float line = smoothstep(0.0022, 0.0, LEVEL + height(local.xz) - local.y);
		color = mix(color, vec3(0.55, 0.80, 0.82), line * 0.5);
		ROUGHNESS = 0.35;
		EMISSION = color * mix(0.10, 0.18, day);
	}
	ALBEDO = color;
	SPECULAR = 0.6;
}
