shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Somebody in the valley, seen from far above. There are no bones: the fourth number of the paint tells which part a
// point belongs to and what it is made of. A pose says where hands and feet are, elbows and knees follow from that.
// Parts and joints repeat dev/props36/folkkit.py. They are about 1 high and look along +Z.
#include "res://village/folk_ways.gdshaderinc"

/// What the upper body does; Villager.Pose has the same list.
instance uniform float pose = 0.0;
instance uniform float next_pose = 0.0;
instance uniform float changing = 0.0;
/// Nobody does anything at the same time as the next one.
instance uniform float late = 0.0;
/// Where the head turns, sideways and up.
instance uniform vec2 look = vec2(0.0);
/// Steps taken so far, in radians, and how much the legs walk.
instance uniform float walked = 0.0;
instance uniform float stride = 0.0;
/// Lanterns are lit after dark.
instance uniform float lit = 0.0;

const vec3 NECK = vec3(0.0, 0.655, 0.0);
const vec3 HIP = vec3(0.062, 0.30, 0.0);
const vec3 SHOULDER = vec3(0.150, 0.600, 0.0);
const float ARM = 0.15;
const float LEG = 0.13;
const float ANKLE = 0.04;
const float WAIST = 0.33;

struct Pose {
	vec3 hips;
	/// Sideways, forward, turned.
	vec3 lean;
	vec3 head;
	/// Where the hands are: out to their side, up, forward.
	vec3 left;
	vec3 right;
	/// The same for the ankles.
	vec3 foot_left;
	vec3 foot_right;
	/// What the right hand holds: how far it is turned forward from hanging down, and how far up it the left hand is.
	float hold;
	float grip;
};

Pose blend(Pose a, Pose b, float t) {
	return Pose(mix(a.hips, b.hips, t), mix(a.lean, b.lean, t), mix(a.head, b.head, t), mix(a.left, b.left, t), mix(a.right, b.right, t),
			mix(a.foot_left, b.foot_left, t), mix(a.foot_right, b.foot_right, t), mix(a.hold, b.hold, t), mix(a.grip, b.grip, t));
}

/// From 0 to 1 and back within one round of `t`, up slowly, down fast.
float strike(float t) {
	float u = fract(t);
	return smoothstep(0.0, 0.58, u) * (1.0 - smoothstep(0.66, 0.80, u));
}

Pose take(int which, float t) {
	float slow = sin(t * 0.7);
	float breath = sin(t * 1.6);
	Pose p = Pose(vec3(0.006 * slow, 0.0, 0.0), vec3(0.015 * slow, 0.0, 0.0), vec3(0.03 * slow, 0.02 * breath, 0.12 * sin(t * 0.31)),
			vec3(0.180, 0.312 + 0.004 * breath, 0.030), vec3(0.180, 0.312 + 0.004 * breath, 0.030),
			vec3(0.066, ANKLE, 0.0), vec3(0.066, ANKLE, 0.0), 0.0, 0.0);
	bool sits = which == 6 || which == 7 || which == 13 || which == 21 || which == 24;
	if (sits) {
		p.hips = vec3(0.0, -0.05, 0.0);
		p.foot_left = vec3(0.075, 0.045, 0.175);
		p.foot_right = vec3(0.070, 0.045, 0.165);
		p.left = vec3(0.095, 0.335, 0.150);
		p.right = vec3(0.095, 0.335, 0.150);
		p.lean = vec3(0.02 * slow, 0.03, 0.0);
	}
	if (which == 1) {
		float swing = sin(walked);
		p.lean = vec3(0.0, 0.06, 0.10 * swing);
		p.head = vec3(0.0, 0.0, -0.08 * swing);
		p.left = vec3(0.185, 0.325, 0.02 - 0.11 * swing);
		p.right = vec3(0.185, 0.325, 0.02 + 0.11 * swing);
	} else if (which == 2) {
		p.lean = vec3(0.0, -0.05, 0.0);
		p.left = vec3(0.095, 0.400, 0.190);
		p.right = p.left;
	} else if (which == 3) {
		p.right = vec3(0.200, 0.470, 0.150 + 0.012 * sin(walked));
	} else if (which == 4) {
		p.right = vec3(0.110, 0.520, 0.125);
		p.hold = 3.75;
	} else if (which == 5) {
		// Whose turn it is changes every few seconds.
		float turn = smoothstep(-0.2, 0.2, sin(t * 0.55));
		float word = sin(t * 3.1) * turn;
		p.lean = vec3(0.03 * slow, 0.04 * turn, 0.06 * word);
		p.head = vec3(0.08 * word, mix(0.06 * breath, 0.10 * word, turn), 0.05 * slow);
		p.right = mix(p.right, vec3(0.170, 0.450 + 0.040 * word, 0.180), turn);
		p.left = mix(p.left, vec3(0.170, 0.400 - 0.040 * word, 0.150), turn * 0.8);
	} else if (which == 7) {
		p.lean = vec3(0.05, 0.10 + 0.02 * breath, 0.0);
		p.head = vec3(0.10, 0.48 + 0.05 * breath, 0.0);
		p.left = vec3(0.040, 0.360, 0.130);
		p.right = vec3(0.040, 0.350, 0.135);
	} else if (which == 8) {
		// On the back, hands behind the head, one leg over the other.
		p.lean = vec3(0.0, 0.012 * breath, 0.0);
		p.head = vec3(0.10, 0.12, 0.25);
		p.left = vec3(0.115, 0.800, -0.070);
		p.right = vec3(0.115, 0.800, -0.070);
		p.foot_left = vec3(-0.010, 0.060, 0.075);
		p.foot_right = vec3(0.060, ANKLE, 0.0);
	} else if (which == 9) {
		float up = strike(t * 0.55);
		p.lean = vec3(0.0, 0.42 - 0.24 * up, -0.10);
		p.head = vec3(0.0, 0.12, 0.0);
		p.right = vec3(0.040, 0.400 + 0.150 * up, 0.200);
		p.hold = 0.62 + 0.75 * up;
		p.grip = 0.20;
		p.foot_left.z = 0.09;
	} else if (which == 10) {
		float swing = sin(t * 2.0);
		p.lean = vec3(0.0, 0.26, 0.62 * swing);
		p.head = vec3(0.0, 0.15, -0.3 * swing);
		p.right = vec3(0.070, 0.390, 0.200);
		p.hold = 0.80;
		p.grip = 0.22;
		p.foot_left = vec3(0.095, ANKLE, 0.06);
		p.foot_right = vec3(0.095, ANKLE, -0.05);
	} else if (which == 11) {
		float up = strike(t * 0.85);
		p.lean = vec3(0.0, 0.26 - 0.16 * up, 0.10 * up);
		p.head = vec3(0.0, 0.22, 0.0);
		p.right = vec3(0.080, 0.400 + 0.300 * up, 0.215 - 0.05 * up);
		p.left = vec3(0.060, 0.410, 0.220);
		p.hold = 1.35 + 1.15 * up;
		p.foot_left.z = 0.06;
	} else if (which == 12) {
		float swing = sin(t * 2.3);
		p.lean = vec3(0.0, 0.16, 0.34 * swing);
		p.head = vec3(0.0, 0.22, -0.2 * swing);
		p.right = vec3(0.050, 0.385, 0.165);
		p.hold = 0.42 + 0.20 * swing;
		p.grip = 0.20;
	} else if (which == 13) {
		float nibble = smoothstep(0.93, 0.96, sin(t * 0.23));
		p.right = vec3(0.080, 0.400 + 0.02 * nibble * sin(t * 9.0), 0.180);
		p.hold = 1.92 + 0.03 * breath + 0.10 * nibble;
		p.head = vec3(0.0, 0.10 + 0.05 * breath, 0.06 * slow);
	} else if (which == 14) {
		p.right = vec3(0.300 + 0.070 * sin(t * 7.0), 0.850, 0.060);
		p.lean = vec3(0.04, -0.05, 0.0);
		p.head = vec3(0.06, -0.12, 0.0);
	} else if (which == 15) {
		p.right = vec3(0.140, 0.780, 0.230);
		p.head = vec3(0.0, -0.28, 0.0);
		p.lean = vec3(0.0, -0.08, 0.0);
	} else if (which == 16) {
		float toss = strike(t * 0.40);
		p.lean = vec3(0.0, 0.42 - 0.30 * toss, 0.75 * smoothstep(0.55, 1.0, toss));
		p.right = vec3(0.050, 0.350 + 0.110 * toss, 0.210);
		p.hold = 0.72 + 0.72 * toss;
		p.grip = 0.22;
		p.foot_left.z = 0.08;
	} else if (which == 17) {
		float toss = smoothstep(0.55, 0.95, sin(t * 1.5));
		p.left = vec3(0.050, 0.410, 0.170);
		p.right = mix(vec3(-0.020, 0.440, 0.180), vec3(0.300, 0.470, 0.170), toss);
		p.lean = vec3(0.0, 0.14, -0.25 * toss);
		p.head = vec3(0.0, 0.28, 0.0);
	} else if (which == 18) {
		p.left = vec3(0.090 + 0.045 * sin(t * 1.7), 0.440 + 0.020 * sin(t * 3.4), 0.215);
		p.right = vec3(0.090 + 0.045 * sin(t * 1.3 + 1.0), 0.440 + 0.020 * sin(t * 2.6), 0.215);
		p.lean = vec3(0.0, 0.10, 0.10 * slow);
		p.head = vec3(0.0, 0.18 + 0.05 * breath, 0.15 * slow);
	} else if (which == 19) {
		float up = strike(t * 0.36);
		p.lean = vec3(0.0, 0.40 - 0.50 * up, 0.0);
		p.right = vec3(0.020, 0.400 + 0.380 * up, 0.210 - 0.10 * up);
		p.hold = 1.10 + 1.90 * up;
		p.grip = 0.10;
		p.foot_left = vec3(0.100, ANKLE, 0.03);
		p.foot_right = vec3(0.100, ANKLE, -0.03);
	} else if (which == 20) {
		float down = smoothstep(0.5, 0.9, sin(t * 0.55));
		p.left = mix(vec3(0.120 + 0.03 * sin(t * 2.0), 0.800, 0.140), vec3(0.080, 0.300, 0.230), down);
		p.right = mix(vec3(0.120, 0.800 + 0.02 * sin(t * 2.6), 0.140), vec3(0.080, 0.300, 0.230), down);
		p.lean = vec3(0.0, mix(-0.05, 0.75, down), 0.0);
		p.head = vec3(0.0, mix(-0.22, 0.1, down), 0.0);
	} else if (which == 21) {
		float sip = smoothstep(0.80, 0.95, sin(t * 0.40));
		p.right = mix(vec3(0.100, 0.405, 0.180), vec3(-0.010, 0.690, 0.165), sip);
		p.hold = 0.75 * sip;
		p.head = vec3(0.02 * slow, -0.16 * sip + 0.04 * breath, 0.18 * slow * (1.0 - sip));
		p.left = vec3(0.110, 0.390, 0.170);
	} else if (which == 22) {
		float hop = abs(sin(t * 4.5));
		p.hips = vec3(0.0, 0.05 * hop, 0.0);
		p.foot_left.y += 0.05 * hop;
		p.foot_right.y += 0.05 * hop;
		p.left = vec3(0.310 + 0.05 * sin(t * 9.0), 0.840, 0.050);
		p.right = vec3(0.310 - 0.05 * sin(t * 9.0), 0.840, 0.050);
		p.head = vec3(0.05 * sin(t * 4.5), -0.20, 0.0);
	} else if (which == 23) {
		float dab = sin(t * 2.7) * smoothstep(-0.2, 0.3, sin(t * 0.5));
		p.right = vec3(0.070, 0.600 + 0.030 * dab, 0.250);
		p.hold = 1.75;
		p.left = vec3(0.090, 0.440, 0.170);
		p.head = vec3(0.12 * slow, -0.06, 0.10 * slow);
		p.lean = vec3(0.0, mix(-0.08, 0.05, smoothstep(-0.2, 0.3, sin(t * 0.5))), 0.0);
	} else if (which == 24) {
		p.left = vec3(0.040, 0.420 + 0.012 * sin(t * 7.0), 0.165);
		p.right = vec3(0.040, 0.420 - 0.012 * sin(t * 7.0), 0.165);
		p.hold = 1.2;
		p.head = vec3(0.0, 0.26, 0.0);
	} else if (which == 25) {
		p.right = vec3(0.050, 0.470 + 0.080 * sin(t * 2.6), 0.200 + 0.050 * cos(t * 2.6));
		p.left = p.right;
		p.lean = vec3(0.0, 0.14 + 0.06 * cos(t * 2.6), 0.0);
	} else if (which == 26) {
		float toss = strike(t * 0.34);
		p.lean = vec3(0.0, 0.40 - 0.42 * toss, 0.45 * toss);
		p.right = vec3(0.060, 0.360 + 0.170 * toss, 0.200);
		p.hold = 0.75 + 1.35 * toss;
		p.grip = 0.22;
		p.foot_left.z = 0.08;
	} else if (which == 27) {
		p.lean = vec3(0.0, 0.92, 0.12 * slow);
		p.head = vec3(0.0, -0.15, 0.0);
		p.left = vec3(0.100, 0.280 + 0.04 * sin(t * 2.1), 0.230);
		p.right = vec3(0.100, 0.280 - 0.04 * sin(t * 2.1), 0.230);
		p.foot_left.z = 0.05;
		p.foot_right.z = -0.04;
		p.hips.z = -0.04;
	}
	return p;
}

varying float shine;
varying vec3 own_place;
varying vec3 stands;

void vertex() {
	own_place = VERTEX;
	int code = int(COLOR.a / 0.88 * 24.0);
	int part = code / 3;
	shine = float(code - part * 3);
	float t = TIME + late * 37.0;
	Pose p = take(int(pose + 0.5), t);
	if (changing > 0.0) {
		p = blend(p, take(int(next_pose + 0.5), t), smoothstep(0.0, 1.0, changing));
	}
	if (stride > 0.0) {
		float s = sin(walked);
		float c = cos(walked);
		p.hips = mix(p.hips, vec3(0.010 * s, 0.012 * abs(c) - 0.006, 0.0), min(stride, 1.0));
		p.foot_left = mix(p.foot_left, vec3(0.055, ANKLE + 0.055 * max(c, 0.0), 0.125 * s), min(stride, 1.0));
		p.foot_right = mix(p.foot_right, vec3(0.055, ANKLE + 0.055 * max(-c, 0.0), -0.125 * s), min(stride, 1.0));
	}
	vec3 v = VERTEX;
	mat3 all = mat3(1.0);
	float side = v.x < 0.0 ? -1.0 : 1.0;
	mat3 torso = turn_y(p.lean.z) * turn_x(p.lean.y) * turn_z(p.lean.x);
	vec3 waist = vec3(0.0, WAIST, 0.0);
	if (part == 4 || part == 5) {
		side = part == 4 ? 1.0 : -1.0;
		vec3 ankle = (part == 4 ? p.foot_left : p.foot_right) * vec3(side, 1.0, 1.0);
		vec3 rest = HIP * vec3(side, 1.0, 1.0);
		vec3 joint = rest + p.hips;
		vec3 knee = bend(joint, ankle, LEG, vec3(side * 0.12, 0.0, 1.0));
		vec3 on_foot = ankle + v - vec3(rest.x, ANKLE, 0.0);
		float foot = 1.0 - smoothstep(0.055, 0.095, v.y);
		v = mix(on_limb(v, rest, joint, knee, ankle, LEG, all), on_foot, foot);
		all = foot > 0.5 ? mat3(1.0) : all;
	} else if (part == 6) {
		// Cloth over both legs goes where they go.
		float down = max(HIP.y - v.y, 0.0);
		vec3 off = vec3(0.0);
		for (int i = 0; i < 2; i++) {
			float s = i == 0 ? 1.0 : -1.0;
			vec3 ankle = (i == 0 ? p.foot_left : p.foot_right) * vec3(s, 1.0, 1.0);
			vec3 rest = HIP * vec3(s, 1.0, 1.0);
			vec3 joint = rest + p.hips;
			vec3 knee = bend(joint, ankle, LEG, vec3(s * 0.12, 0.0, 1.0));
			vec3 at = down < LEG ? mix(joint, knee, down / LEG) : mix(knee, ankle, (down - LEG) / LEG);
			float share = smoothstep(-0.10, 0.10, v.x * s);
			off += (at - (rest - vec3(0.0, down, 0.0))) * share;
		}
		off.y *= mix(1.0, 0.75, step(HIP.y, v.y));
		vec3 upper = waist + torso * (v - waist) + p.hips;
		float above = smoothstep(0.28, 0.40, v.y);
		all = above > 0.5 ? torso : mat3(1.0);
		v = mix(v + off, upper, above);
	} else {
		if (part == 1) {
			mat3 head = turn_y(look.x + p.head.z) * turn_x(p.head.y - look.y) * turn_z(p.head.x);
			v = NECK + head * (v - NECK);
			all = head;
		} else if (part == 2 || part == 3 || part == 7) {
			vec3 right = p.right * vec3(-1.0, 1.0, 1.0);
			vec3 joint = SHOULDER * vec3(-1.0, 1.0, 1.0);
			vec3 pole = vec3(-0.55, -0.7, -0.55);
			vec3 elbow = bend(joint, right, ARM, pole);
			mat3 tool = turn_x(-p.hold);
			if (part == 7) {
				v = right + tool * v;
				all = tool;
			} else if (part == 3) {
				v = on_limb(v, joint, joint, elbow, right, ARM, all);
			} else {
				vec3 left = p.left;
				left = mix(left, right + tool * vec3(0.0, p.grip, 0.0) + vec3(0.02, 0.0, 0.0), smoothstep(0.0, 0.08, p.grip));
				joint = SHOULDER;
				elbow = bend(joint, left, ARM, pole * vec3(-1.0, 1.0, 1.0));
				v = on_limb(v, joint, joint, elbow, left, ARM, all);
			}
		}
		float share = part == 0 ? smoothstep(0.24, 0.42, own_place.y) : 1.0;
		mat3 upper = share > 0.999 ? torso : turn_y(p.lean.z * share) * turn_x(p.lean.y * share) * turn_z(p.lean.x * share);
		v = waist + upper * (v - waist) + p.hips;
		all = upper * all;
	}
	NORMAL = normalize(all * NORMAL);
	VERTEX = with_the_land(v, MODEL_MATRIX);
	stands = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0));
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	paint *= 0.88 + 0.24 * trip_noise(own_place * vec3(26.0, 18.0, 26.0));
	ROUGHNESS = shine > 0.5 ? 0.35 : 0.92;
	SPECULAR = 0.25;
	// It settles on hats and shoulders as they walk through it.
	float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	paint = mix(paint, vec3(0.80, 0.84, 0.94), 0.55 * snow_cover * smoothstep(0.62, 0.95, up) * step(shine, 1.5));
	ALBEDO = paint * land_light(stands + vec3(0.0, 0.6, 0.0));
	if (shine > 1.5) {
		EMISSION = paint * (0.15 + 5.0 * lit);
	}
}
