shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// Fog from the teapot, as deep as a mouse's knees and here and there deeper. A flat box over the hall; every
// pixel walks through it and adds up what is there, as in club_jar_haze.gdshader. It is lit from
// below, by the buttons, so it has the colors of the floor.
#include "res://props/club/club_light.gdshaderinc"
const int STEPS = 20;
global uniform float volume_detail;
/// Half the box, and how high above the floor its middle is.
const vec3 HALF = vec3(1.595, 0.11, 1.345);
const float LIFT = 0.11;
const float THICKNESS = 15.0;
/// The podium: where, and how far its light reaches.
const vec2 PODIUM = vec2(0.46, 0.02);
/// The way out, which has to look the same from either side.
const vec2 WAY_OUT = vec2(-1.60, 0.97);
/// The stage with its frame: half its width, and its front. None of it gets up there, or behind.
const vec2 STAGE = vec2(1.0, -0.80);

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
/// How much fog there is, how far it has crept from the spout, and how hard it is blowing.
uniform float amount = 0.0;
uniform float reach = 0.0;
uniform float blowing = 0.0;
uniform vec3 spout = vec3(-0.96, 0.095, -0.66);
/// Where the stream meets the floor.
uniform vec3 falls = vec3(-0.70, 0.02, -0.43);
/// The feet of wizards: they wade, and it closes behind them.
uniform vec4 waders[4];
/// How bright the lamp over the podium is.
uniform float podium = 0.0;

varying vec3 own_place;
varying flat vec3 eye;

void vertex() {
	own_place = VERTEX + vec3(0.0, LIFT, 0.0);
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz + vec3(0.0, LIFT, 0.0);
}

float billows(vec3 p) {
	vec3 q = p * vec3(13.0, 20.0, 13.0) + vec3(TIME * 0.22, -TIME * 0.10, TIME * 0.16);
	q += 0.8 * sin(q.zxy * 0.9 + TIME * 0.13);
	float a = sin(q.x) * sin(q.z + 1.0) + sin(q.y * 1.1 + 2.0) * sin(q.x * 0.8 + 3.0) * 0.7;
	q = q * 2.1 + 4.0;
	float b = sin(q.x) * sin(q.z) + sin(q.y) * sin(q.z + 1.7);
	return clamp(0.5 + 0.30 * a + 0.13 * b, 0.0, 1.0);
}

/// Distance to the stream out of the spout, which bends down to the floor.
float stream(vec3 p, out float along) {
	vec3 way = falls - spout;
	along = clamp(dot(p.xz - spout.xz, way.xz) / dot(way.xz, way.xz), 0.0, 1.0);
	vec3 middle = mix(spout, falls, along);
	middle.y = mix(spout.y + 0.05 * along, falls.y, along * along);
	return distance(p, middle);
}

void fragment() {
	vec3 along = own_place - eye;
	float whole = length(along);
	along /= whole;
	// In and out of the box.
	vec3 inverse_way = 1.0 / (abs(along) + 0.00001) * mix(vec3(-1.0), vec3(1.0), step(0.0, along));
	vec3 near = (-HALF * sign(inverse_way) + vec3(0.0, LIFT, 0.0) - eye) * inverse_way;
	float start = max(max(near.x, max(near.y, near.z)), 0.004);
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	float end = min(whole, -behind.z / behind.w * whole / -VERTEX.z);
	if (end <= start) {
		discard;
	}
	int steps = int(float(STEPS) * volume_detail);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float clear = 1.0;
	vec3 light = vec3(0.0);
	float before = start;
	float pulse = mix(0.4, club_beat.y, club_beat.w);
	for (int i = 0; i < steps; i++) {
		// Short steps near the eyes, long ones further off.
		float share = float(i + 1) / float(steps);
		float after = start + (end - start) * share * mix(share, 1.0, 0.25);
		float stride = after - before;
		vec3 p = eye + along * (before + stride * jitter);
		before = after;
		float billow = billows(p);
		float top = 0.030 + 0.075 * billow * billow;
		float thick = amount * smoothstep(top, top * 0.35, p.y) * (0.35 + 0.65 * billow);
		float away = distance(p.xz, falls.xz);
		thick *= smoothstep(reach, reach - 0.35, away);
		for (int w = 0; w < 4; w++) {
			thick *= mix(1.0, smoothstep(0.015, 0.075, distance(p.xz, waders[w].xz)), waders[w].w);
		}
		float down;
		float out_of_it = stream(p, down);
		thick += blowing * 2.2 * smoothstep(0.012 + 0.055 * down, 0.0, out_of_it + (billow - 0.5) * 0.03);
		thick *= max(smoothstep(STAGE.x - 0.03, STAGE.x + 0.03, abs(p.x)), smoothstep(STAGE.y - 0.05, STAGE.y, p.z));
		thick *= smoothstep(0.10, 0.30, distance(p.xz, WAY_OUT)) * smoothstep(0.012, 0.09, distance(p, eye));
		float taken = 1.0 - exp(-thick * THICKNESS * stride);
		// Two colors that wander over the floor, brighter near it, and the lamp of the podium.
		vec3 floor_light = club_color(0.5 + 0.5 * sin(p.x * 2.6 + club_beat.x * 0.2) * cos(p.z * 3.1 - club_beat.x * 0.13));
		vec3 lit = floor_light * (0.10 + 0.24 * club_beat.z + 0.12 * pulse * club_beat.z) * mix(1.25, 0.6, clamp(p.y / 0.09, 0.0, 1.0)) + vec3(0.035, 0.030, 0.050);
		vec2 off = p.xz - PODIUM;
		lit += vec3(1.0, 0.86, 0.64) * podium * 0.50 * exp(-dot(off, off) * 34.0);
		light += clear * taken * lit * mix(0.65, 1.2, billow);
		clear *= 1.0 - taken;
		if (clear < 0.02) {
			break;
		}
	}
	float cover = 1.0 - clear;
	if (cover < 0.004) {
		discard;
	}
	ALBEDO = light / cover;
	ALPHA = min(cover, 0.96);
}
