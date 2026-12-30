shader_type spatial;
// The haze under the dome. Every pixel walks through the bubble and adds it up. A little of it
// gathers under the crown; the more there is, the further down it reaches, until it lies on the
// water. What came in last keeps its color for a while.
render_mode unshaded, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled;

const int STEPS = 26;
#include "res://trips/nebula.gdshaderinc"
global uniform float volume_detail;
const int ARRIVALS = 6;
const float ARRIVAL_SECONDS = 9.0;
const vec3 MIDDLE = vec3(0.0, 1.55, 0.0);
const float RADIUS = 1.32;
const float WATER = 0.80;
const float TOP = 2.87;
/// How much each meter hides when the dome is full.
const float THICKNESS = 2.1;

/// Red, green and blue bend; alpha billows. Tiles.
uniform sampler3D noise : filter_linear, repeat_enable;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform float amount = 0.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 fresh_tint : source_color = vec3(1.0);
uniform float fresh = 0.0;
/// Smoke that has just come apart: place and seconds.
uniform vec4 arrivals[ARRIVALS];
uniform vec3 sky : source_color = vec3(0.5, 0.6, 0.8);
uniform float daylight = 1.0;

varying vec3 local_vertex;
varying flat vec3 local_camera;

void vertex() {
	local_vertex = VERTEX + MIDDLE;
	local_camera = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz + MIDDLE;
}

float density(vec3 p, out float arriving, out float billow) {
	// It turns slowly, the middle faster than the edge.
	float turn = TIME * 0.05 * (1.4 - length(p.xz) * 0.5);
	vec3 q = vec3(p.x * cos(turn) - p.z * sin(turn), p.y, p.x * sin(turn) + p.z * cos(turn));
	vec3 bent = texture(noise, q * 0.31 + vec3(0.0, -TIME * 0.008, 0.0)).rgb - 0.5;
	billow = texture(noise, q * 0.55 + bent * 0.45 + vec3(0.0, -TIME * 0.013, TIME * 0.006)).a;
	float height = (p.y - WATER) / (TOP - WATER);
	float deep = 1.0 - amount * 1.25;
	float layer = smoothstep(deep - 0.35, deep + 0.35, height + (billow - 0.5) * 0.7);
	float thin = amount * mix(0.12, 1.0, layer);
	arriving = 0.0;
	for (int i = 0; i < ARRIVALS; i++) {
		float age = arrivals[i].w / ARRIVAL_SECONDS;
		if (age < 1.0) {
			float wide = 0.16 + 0.75 * sqrt(age);
			vec3 off = p + bent * 0.7 - arrivals[i].xyz - vec3(0.0, 0.25 * age, 0.0);
			arriving += exp(-dot(off, off) / (wide * wide)) * (1.0 - age) * (1.0 - age) * smoothstep(0.0, 0.08, age);
		}
	}
	// Never the same everywhere: thick folds with clear air between them.
	float folds = mix(smoothstep(0.32, 0.72, billow) * 1.5, 0.12 + 1.25 * smoothstep(0.25, 0.75, billow), amount * 0.8);
	return (thin + arriving * 0.5) * folds;
}

void fragment() {
	vec3 along = local_vertex - local_camera;
	float whole = length(along);
	along /= whole;
	// Through the bubble, but not through the water.
	vec3 from_middle = local_camera - MIDDLE;
	float b = dot(from_middle, along);
	float c = dot(from_middle, from_middle) - RADIUS * RADIUS;
	float inside = b * b - c;
	if (inside <= 0.0) {
		discard;
	}
	float start = max(-b - sqrt(inside), 0.02);
	float end = -b + sqrt(inside);
	if (along.y < -0.0001) {
		end = min(end, (WATER - local_camera.y) / along.y);
	}
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	end = min(end, -behind.z / behind.w * whole / -VERTEX.z);
	if (end <= start) {
		discard;
	}
	int steps = int(float(STEPS) * volume_detail);
	float stride = (end - start) / float(steps);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float clear = 1.0;
	vec3 light = vec3(0.0);
	for (int i = 0; i < steps; i++) {
		vec3 p = local_camera + along * (start + stride * (float(i) + jitter));
		float arriving;
		float billow;
		float d = density(p, arriving, billow);
		// Soft toward the film, the water and the eyes.
		d *= smoothstep(RADIUS, RADIUS - 0.10, distance(p, MIDDLE)) * smoothstep(0.05, 0.35, distance(p, local_camera))
				* smoothstep(WATER - 0.02, WATER + 0.02, p.y);
		float taken = 1.0 - exp(-d * THICKNESS * stride);
		float is_fresh = clamp(fresh * smoothstep(0.75, 0.35, billow + 0.35 * (1.0 - fresh)) * 1.5 + arriving * 1.4 * step(0.001, fresh), 0.0, 1.0);
		vec3 own = mix(tint, fresh_tint, is_fresh);
		// Lit by the sky from above, and by itself in the thick folds.
		float high = clamp((p.y - WATER) / (TOP - WATER), 0.0, 1.0);
		vec3 lit = own * (sky * (0.35 + 0.65 * high) * (0.45 + 0.35 * min(daylight, 1.3)) * (0.55 + 0.6 * billow) + own * mix(0.06, 0.95, smoothstep(0.30, 0.78, billow)));
		if (trip_cosmos > 0.0) {
			float thick = smoothstep(0.30, 0.78, billow);
			vec3 gas = nebula_gas(p * 1.3, thick, own, TIME) * mix(0.05, 0.62, thick);
			lit = mix(lit, gas + vec3(1.0, 0.92, 0.85) * nebula_stars(p, 7.0, TIME) * 3.0, min(trip_cosmos / 0.8, 1.0));
		}
		light += clear * taken * lit;
		clear *= 1.0 - taken;
		if (clear < 0.02) {
			break;
		}
	}
	float cover = 1.0 - clear;
	if (cover < 0.003) {
		discard;
	}
	ALBEDO = light / cover;
	ALPHA = cover;
}
