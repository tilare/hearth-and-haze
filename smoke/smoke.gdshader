shader_type spatial;
render_mode blend_mix, cull_front, depth_draw_never, depth_test_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// Smoke with real thickness. The mesh is only a box; every pixel walks through it and
// adds up the smoke on the way. Puffs and rings are formulas, the other shapes are
// distance fields baked by dev/smoke.js. Curls bend the space the shape is read from,
// so a shape grows out of a cloud and comes apart in wisps instead of fading.

// Steps at full detail; Graphics takes fewer on weaker cards.
const int STEPS = 38;
#include "res://trips/nebula.gdshaderinc"
global uniform float volume_detail;
/// Distance at which the baked fields end.
const float BAND = 0.05;
const float RING_RADIUS = 0.2;

uniform sampler3D volume : filter_linear, repeat_disable;
/// Red, green and blue bend; alpha billows. Tiles.
uniform sampler3D noise : filter_linear, repeat_enable;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

/// The box that holds the smoke, and the part of it that the volume fills.
uniform vec3 box_low = vec3(-0.3);
uniform vec3 box_size = vec3(0.6);
uniform vec3 volume_low = vec3(-0.3);
uniform vec3 volume_size = vec3(0.6);

uniform vec3 tint : source_color = vec3(1.0);
/// How much light each meter of smoke takes away.
uniform float thickness = 55.0;
/// Light of its own, so shapes still read in a dark room.
uniform float glow : hint_range(0.0, 1.0) = 0.26;
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
/// 0 is still a cloud, 1 has taken its shape.
uniform float form : hint_range(0.0, 1.0) = 1.0;
uniform float age = 0.0;
uniform float seed = 0.0;
/// Local direction the wind pushes, larger for loose parts.
uniform vec3 bend = vec3(0.0);
/// 0 puff, 1 ring, 2 ship, 3 jellyfish, 4 dragon, 5 two rings.
uniform int motion = 0;
/// Curl of the outline, and how frayed it is, in meters.
uniform float curl = 0.012;
uniform float fray = 0.012;
/// Softness of the outline in meters.
uniform float softness = 0.007;
/// How small the billows are.
uniform float detail = 3.0;
uniform float cloud_radius = 0.11;
/// Place along the axis and size of each of two rings.
uniform vec2 hoop_a = vec2(0.0, 1.0);
uniform vec2 hoop_b = vec2(0.0, 1.0);

varying vec3 local_vertex;
varying flat vec3 local_camera;
varying flat float world_scale;

void vertex() {
	local_vertex = VERTEX;
	local_camera = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	world_scale = length(MODEL_MATRIX[0].xyz);
}

/// Undoes how the parts move, so the resting shape can be looked up.
vec3 settle(vec3 p) {
	if (motion == 2) {
		// Sails and pennants strain, and the wave below rolls.
		float high = smoothstep(0.05, 0.45, p.y);
		p.xz -= vec2(0.927, -0.375) * high * (0.010 + 0.008 * sin(age * 2.1 + p.y * 14.0 + p.z * 9.0));
		p.y += 0.016 * sin(p.z * 17.0 + age * 3.0) * smoothstep(-0.055, -0.1, p.y);
		p -= bend * 0.16 * high;
	} else if (motion == 3) {
		float below = smoothstep(0.02, -0.42, p.y);
		float bell = smoothstep(-0.08, 0.02, p.y);
		float pulse = sin(age * 2.6 - below * 3.5);
		p.xz /= 1.0 - 0.15 * pulse * (0.45 + 0.55 * smoothstep(0.13, -0.03, p.y));
		p.y -= 0.018 * pulse * bell;
		float turn = atan(p.z, p.x);
		p.x -= sin(age * 2.6 - below * 6.0 + turn) * below * 0.028;
		p.z -= cos(age * 2.1 - below * 5.0 + turn * 2.0) * below * 0.028;
		p -= bend * 0.6 * below;
	} else if (motion == 4) {
		float along = smoothstep(0.05, 0.42, p.z);
		float neck = smoothstep(-0.08, -0.3, p.z) * smoothstep(0.12, 0.05, abs(p.x));
		float span = smoothstep(0.03, 0.40, abs(p.x));
		float beat = age * 7.0;
		p.x -= sin(age * 3.4 - along * 4.5) * along * 0.055 + sin(age * 1.7) * 0.012 * neck;
		// The tips follow later than the shoulders. The body bobs against the beat.
		p.y -= (sin(beat - span * 1.1) * 0.165 + 0.04) * span * step(0.03, abs(p.x)) - sin(beat) * 0.012 * (1.0 - span);
		p -= bend * 0.35 * along;
	}
	return p;
}

/// One ring, with the smoke rolling around its tube as in a real vortex.
float hoop(vec3 p, vec2 place, out vec3 rolled) {
	p.z -= place.x;
	float around = atan(p.y, p.x);
	float wobble = 1.0 + 0.035 * sin(around * 3.0 + age * 1.6 + seed) + 0.022 * sin(around * 5.0 - age * 2.1);
	p.z -= 0.010 * sin(around * 2.0 + age * 1.8 + seed);
	vec2 tube = vec2(length(p.xy) - RING_RADIUS * place.y * wobble, p.z);
	float turned = age * 2.0 + around * 2.0;
	vec2 roll = mat2(vec2(cos(turned), sin(turned)), vec2(-sin(turned), cos(turned))) * tube;
	rolled = vec3(cos(around), sin(around), 0.0) * 0.26 + vec3(roll.x, 0.0, roll.y) * 4.0;
	// A groove winds around the tube.
	float groove = atan(roll.y, roll.x);
	return length(tube) - 0.036 * mix(1.0, place.y, 0.6) * (1.0 + 0.16 * sin(groove * 2.0));
}

float puffs(vec3 p) {
	float d = 1.0;
	for (int i = 0; i < 5; i++) {
		float n = float(i) * 2.4 + seed;
		vec3 at = vec3(sin(n), cos(n * 1.7), sin(n * 2.3 + 1.0)) * 0.062;
		float one = length(p - at) - 0.056;
		float h = clamp(0.5 + 0.5 * (d - one) / 0.07, 0.0, 1.0);
		d = mix(d, one, h) - 0.07 * h * (1.0 - h);
	}
	return d;
}

float baked(vec3 p) {
	vec3 at = (p - volume_low) / volume_size;
	vec3 inside = clamp(at, 0.0, 1.0);
	float d = (texture(volume, inside).r * 2.0 - 1.0) * BAND;
	return d + length((at - inside) * volume_size);
}

/// Distance to the edge of the smoke, before it frays. `grain` is where to read detail.
float shape(vec3 p, out vec3 grain) {
	grain = p;
	if (motion == 0) {
		return puffs(p);
	}
	if (motion == 1) {
		return hoop(p, vec2(0.0, 1.0), grain);
	}
	if (motion == 5) {
		vec3 other;
		float a = hoop(p, hoop_a, grain);
		float b = hoop(p, hoop_b, other);
		grain = a < b ? grain : other;
		return min(a, b);
	}
	return baked(settle(p));
}

/// The outline as it is now: bent, frayed, still forming or already leaving.
float smoke(vec3 p, out float billow) {
	vec3 slow = p * 1.9 + seed * 0.13 + vec3(0.0, -age * 0.035, age * 0.02);
	vec3 bent = texture(noise, slow).rgb - 0.5;
	float loose = 1.0 - form + dissolve * 1.3;
	vec3 grain;
	float d = shape(p + bent * (curl + loose * 0.11), grain);
	billow = texture(noise, grain * detail + seed * 0.31 + vec3(0.0, -age * 0.045, 0.0)).a;
	d += (0.5 - billow) * (fray + loose * 0.05);
	if (form < 1.0) {
		float cloud = length(p * vec3(1.0, 1.15, 1.0)) - cloud_radius * (0.75 + 0.5 * form) + (0.5 - billow) * 0.09;
		d = mix(cloud, d, smoothstep(0.0, 1.0, form));
	}
	// The thin parts go first, and holes open where the smoke is thin.
	return d + dissolve * dissolve * (0.012 + 0.10 * (1.0 - billow));
}

void fragment() {
	vec3 along = local_vertex - local_camera;
	float whole = length(along);
	along /= whole;
	vec3 inverse_along = 1.0 / (along + vec3(equal(along, vec3(0.0))) * 1.0e-5);
	vec3 near_side = (box_low - local_camera) * inverse_along;
	vec3 far_side = (box_low + box_size - local_camera) * inverse_along;
	vec3 entries = min(near_side, far_side);
	vec3 exits = max(near_side, far_side);
	float start = max(max(entries.x, max(entries.y, entries.z)), 0.02);
	float end = min(exits.x, min(exits.y, exits.z));

	// Stops at whatever stands inside or in front of the smoke.
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	float ray_depth = -VERTEX.z / whole;
	end = min(end, -behind.z / behind.w / ray_depth);
	if (end <= start) {
		discard;
	}

	vec3 up = normalize((inverse(MODEL_MATRIX) * vec4(0.25, 1.0, 0.3, 0.0)).xyz);
	int steps = int(float(STEPS) * volume_detail);
	float smallest = (end - start) / float(steps);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float t = start + smallest * jitter;
	float clear = 1.0;
	float light = 0.0;
	float seen = 0.0;
	float seen_at = 0.0;
	for (int i = 0; i < steps; i++) {
		vec3 p = local_camera + along * t;
		float billow;
		float d = smoke(p, billow);
		float amount = smoothstep(softness, -softness * 1.6, d);
		// Hurries through clear air, and takes small steps in smoke.
		float stride = max(d * 0.7, smallest * (amount > 0.0 ? 0.55 : 0.8));
		stride = min(stride, smallest * 6.0);
		if (amount > 0.01) {
			float taken = 1.0 - exp(-amount * thickness * mix(0.18, 1.35, billow) * stride);
			float other;
			float above = smoke(p + up * 0.022, other);
			// Bright where the next bit toward the light is clear air.
			float lit = clamp(0.5 + (above - d) / 0.034, 0.0, 1.0) * 0.75 + billow * 0.35;
			light += clear * taken * lit;
			seen += clear * taken;
			seen_at += clear * taken * t;
			clear *= 1.0 - taken;
			if (clear < 0.05) {
				break;
			}
		}
		t += stride;
		if (t > end) {
			break;
		}
	}
	if (seen < 0.004) {
		discard;
	}
	light /= seen;
	vec3 place = local_camera + along * (seen_at / seen);
	// Lamps light it where it is, not where the box is.
	vec4 in_view = VIEW_MATRIX * MODEL_MATRIX * vec4(place, 1.0);
	LIGHT_VERTEX = in_view.xyz;
	// Rounded like the whole cloud. The marching above already shaded the details.
	vec3 outward = (VIEW_MATRIX * MODEL_MATRIX * vec4(place - box_low - box_size * 0.5, 0.0)).xyz;
	NORMAL = normalize(mix(normalize(-in_view.xyz), normalize(outward + 1.0e-5), 0.45));
	ALBEDO = tint * mix(0.30, 1.15, light);
	EMISSION = tint * glow * mix(0.08, 1.15, light);
	if (trip_cosmos > 0.0) {
		vec3 q = (place - box_low) / box_size.x;
		vec3 gas = nebula_gas(q * 2.0 + seed, light, tint, age);
		float open = min(trip_cosmos / 0.8, 1.0);
		float born = nebula_stars(q + seed, 24.0, age) + nebula_stars(q * 1.0 + seed + 3.0, 13.0, age);
		ALBEDO *= 1.0 - 0.8 * open;
		EMISSION = mix(EMISSION, gas * mix(0.16, 1.25, light) + vec3(1.0, 0.92, 0.85) * born * 2.6, open);
	}
	ROUGHNESS = 1.0;
	ALPHA = clamp(seen * (1.0 - 0.35 * dissolve), 0.0, 1.0);
}
