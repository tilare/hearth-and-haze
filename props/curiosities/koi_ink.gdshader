shader_type spatial;
render_mode unshaded, shadows_disabled, cull_front, depth_draw_never, depth_test_disabled;
// Ink in water: a thread that the koi leaves behind, and the cloud it turns into. Walked through, inside a box.

instance uniform float swum = 0.0;
/// How much of the fish is ink.
instance uniform float cloudy = 0.0;
uniform sampler2D depths : hint_depth_texture, filter_nearest;
/// Half of the box, and its middle above the foot of the jar.
const vec3 SIZE = vec3(0.054, 0.038, 0.052);
const float MIDDLE = 0.053;
const int STEPS = 18;
#include "res://trips/reality.gdshaderinc"
#include "res://props/curiosities/koi_path.gdshaderinc"

varying vec3 local;
varying vec3 eyes;

void vertex() {
	local = VERTEX;
	eyes = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

float ink(vec3 p) {
	vec3 curl = vec3(trip_noise(p * 85.0 + vec3(0.0, -TIME * 0.10, 0.0)), trip_noise(p * 85.0 + 21.0), trip_noise(p * 85.0 + vec3(47.0, 0.0, TIME * 0.08))) - 0.5;
	float behind = mod(swum - atan(p.x, p.z / 0.82), TAU);
	vec3 bent = p + curl * (0.004 + 0.009 * behind);
	float wide = 0.0016 + 0.0024 * behind;
	float thread = exp(-dot(bent - koi_path(swum - behind), bent - koi_path(swum - behind)) / (wide * wide));
	thread *= smoothstep(1.2, 1.9, behind) * smoothstep(4.6, 2.0, behind) * 0.55;
	float cloud = 0.0;
	if (cloudy > 0.0) {
		vec3 from = p + curl * 0.034 * cloudy - koi_path(swum - 0.35);
		float reach = 0.010 + 0.019 * cloudy;
		cloud = exp(-dot(from, from) / (reach * reach)) * smoothstep(0.30, 0.62, trip_noise(p * 150.0 + curl * 5.0)) * 2.2 * cloudy;
	}
	return thread + cloud;
}

void fragment() {
	vec3 way = normalize(local - eyes);
	vec3 a = (-SIZE - eyes) / way;
	vec3 b = (SIZE - eyes) / way;
	vec3 near = min(a, b);
	float start = max(max(near.x, near.y), max(near.z, 0.0));
	float stop = length(local - eyes);
	// Not through the fish or the paper.
	vec4 seen = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, textureLod(depths, SCREEN_UV, 0.0).r, 1.0);
	vec3 solid = (inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 1.0)).xyz;
	stop = min(stop, length(solid - eyes));
	float stride = max(stop - start, 0.0) / float(STEPS);
	float at = start + stride * trip_hash(vec3(FRAGCOORD.xy, 1.0));
	float clear = 1.0;
	float red = 0.0;
	float all = 0.0;
	for (int i = 0; i < STEPS; i++) {
		vec3 p = eyes + way * at + vec3(0.0, MIDDLE, 0.0);
		float much = ink(p) * step(length(p.xz), 0.053);
		all += much;
		red += much * smoothstep(0.55, 0.68, trip_noise(p * 75.0 + 9.0));
		clear *= exp(-much * stride * 190.0);
		at += stride;
	}
	ALBEDO = mix(vec3(0.012, 0.011, 0.020), vec3(0.34, 0.030, 0.012), red / max(all, 0.0001));
	ALPHA = 1.0 - clear;
}
