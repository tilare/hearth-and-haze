shader_type spatial;
// The cloud from under the dome on its way down into the valley. Soft balls that turn over as
// they go, torn by the same noise as all smoke here, and lit by the sky and by themselves.
render_mode unshaded, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled;

const int STEPS = 34;
#include "res://trips/nebula.gdshaderinc"
global uniform float volume_detail;
const int BALLS = 18;

/// Red, green and blue bend; alpha billows. Tiles.
uniform sampler3D noise : filter_linear, repeat_enable;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
/// The box around everything, in the space of the tub.
uniform vec3 box_middle = vec3(0.0);
uniform vec3 box_scale = vec3(1.0);
/// Place and radius; and how far each has turned over.
uniform vec4 balls[BALLS];
uniform float turns[BALLS];
uniform float age = 0.0;
uniform float strength = 1.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 sky : source_color = vec3(0.5, 0.6, 0.8);
uniform float daylight = 1.0;
/// Away from the tower, the same as OUT in the script.
uniform vec3 out_way = vec3(0.6314, 0.0, -0.7755);

varying vec3 local_vertex;
varying flat vec3 local_camera;

void vertex() {
	local_vertex = VERTEX * box_scale + box_middle;
	local_camera = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz * box_scale + box_middle;
}

/// How much is here. `grain` turns along with the balls, `high` is 1 on top of them.
float gather(vec3 p, vec3 bent, out vec3 grain, out float high, out float wide) {
	float sum = 0.0;
	grain = vec3(0.0);
	high = 0.0;
	wide = 0.0;
	vec3 side = vec3(out_way.z, 0.0, -out_way.x);
	for (int i = 0; i < BALLS; i++) {
		vec3 off = (p - balls[i].xyz) / balls[i].w + bent * 0.55;
		float far = dot(off, off);
		if (far >= 1.0) {
			continue;
		}
		float w = (1.0 - far) * (1.0 - far);
		vec3 own = vec3(dot(off, out_way), off.y, dot(off, side));
		float c = cos(turns[i]);
		float s = sin(turns[i]);
		grain += w * vec3(own.x * c + own.y * s, own.y * c - own.x * s, own.z);
		high += w * off.y;
		wide += w * balls[i].w;
		sum += w;
	}
	if (sum > 0.0) {
		grain /= sum;
		high = 0.5 + 0.5 * high / sum;
		wide /= sum;
	}
	return sum;
}

void fragment() {
	vec3 along = local_vertex - local_camera;
	float whole = length(along);
	along /= whole;
	// Only as far as there is anything on the way.
	float start = 1.0e6;
	float end = 0.0;
	for (int i = 0; i < BALLS; i++) {
		vec3 off = local_camera - balls[i].xyz;
		float b = dot(off, along);
		float reach = balls[i].w * 1.15;
		float inside = b * b - dot(off, off) + reach * reach;
		if (inside > 0.0) {
			float half_way = sqrt(inside);
			if (-b + half_way > 0.0) {
				start = min(start, -b - half_way);
				end = max(end, -b + half_way);
			}
		}
	}
	start = max(start, 0.03);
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
		vec3 grain;
		float high;
		float wide;
		vec3 bent = texture(noise, p * 0.13 / (1.0 + age * 0.12) + vec3(0.0, age * 0.01, 0.0)).rgb - 0.5;
		float sum = gather(p, bent, grain, high, wide);
		if (sum <= 0.0) {
			continue;
		}
		float billow = texture(noise, grain * 0.42 + bent * 0.2).a * 0.62 + texture(noise, grain * 1.15 + bent * 0.4 + 0.37).a * 0.38;
		float d = smoothstep(0.05, 0.75, min(sum, 1.4) * 0.8 + (billow - 0.60) * 2.2) * strength;
		// Larger balls are thinner, so the bank hides about as much as the cloud did.
		float taken = 1.0 - exp(-d * 2.6 / wide * stride * smoothstep(0.05, 0.5, distance(p, local_camera)));
		float top = clamp(high * 0.9 + (billow - 0.5) * 1.1 + 0.1, 0.0, 1.0);
		vec3 lit = tint * (sky * mix(0.30, 1.0, top) * (0.45 + 0.35 * min(daylight, 1.3)) * (0.55 + 0.6 * billow) + tint * mix(0.08, 0.95, smoothstep(0.30, 0.75, billow) * (0.4 + 0.6 * top)));
		if (trip_cosmos > 0.0) {
			float thick = smoothstep(0.30, 0.75, billow) * (0.4 + 0.6 * top);
			lit = mix(lit, nebula_gas(p * 0.5, thick, tint, TIME) * mix(0.10, 1.0, thick) + vec3(1.0, 0.92, 0.85) * nebula_stars(p, 3.0, TIME) * 3.0, min(trip_cosmos / 0.8, 1.0));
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
