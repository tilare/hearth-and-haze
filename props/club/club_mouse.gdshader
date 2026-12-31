shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// A mouse of the club, dancing. There are no bones: the fourth number of the paint tells which part
// a point belongs to and what it is made of, and every part turns about its joint, as the beat has
// it. Parts and joints repeat dev/props36/mousekit.py.
#include "res://props/club/club_light.gdshaderinc"

/// Which dance: 0 bounce, 1 two-step, 2 hands up, 3 twist, 4 slow nod, 5 at rest, 6 at the decks,
/// 7 a cheer, 8 hands folded, waiting for trouble, 9 walking, 10 in a conga line, 11 holding somebody up,
/// 12 being held up, 13 talking, 14 sitting and talking, 15 sitting asleep, 16 clapping, 17 scratching a record,
/// 18 an ear on the headphones, 19 hands up before it all comes back, 20 rolling a joint, 21 mixing a fizzing drink, both as far as `walked` says,
/// 22 polishing a glass. ClubMouse.Dance has the same list.
instance uniform float dance = 0.0;
instance uniform float next_dance = 0.0;
instance uniform float changing = 0.0;
/// Nobody is exactly on time.
instance uniform float late = 0.0;
/// Where the head turns, sideways and up.
instance uniform vec2 look = vec2(0.0);
/// How much they mean it.
instance uniform float zeal = 1.0;
/// For whoever talks.
instance uniform float talk = 0.0;
/// Steps taken so far, in radians.
instance uniform float walked = 0.0;
/// A drink in the right hand, which goes to the mouth now and then.
instance uniform float holding = 0.0;

/// Where both hands go: forward of the middle, up, in heights of a mouse; and how much they do.
instance uniform vec3 grasp = vec3(0.0);

const vec3 NECK = vec3(0.0, 0.60, 0.0);
const vec2 SHOULDER = vec2(0.150, 0.545);
const float HIP = 0.20;
const float ELBOW = 0.125;
/// The right hand, with the arm hanging. What it holds is modeled around the origin.
const vec3 HAND = vec3(-0.162, 0.265, 0.050);
const float SITS = 1.42;
/// From the elbow to the palm, and how much longer an arm gets for somebody who is carried.
const float FOREARM = 0.185;
const float STRETCH = 1.30;

varying vec3 own_place;
varying float shine;

struct Pose {
	/// Sideways and up, in heights of a mouse.
	vec2 hips;
	/// Lean sideways, forward, and turn.
	vec3 lean;
	vec3 head;
	/// Out to the side, forward, bend of the elbow; left and right.
	vec3 left;
	vec3 right;
	/// Feet lifted, left and right.
	vec2 feet;
	/// Legs swung forward, left and right.
	vec2 stride;
};

Pose blend_pose(Pose a, Pose b, float t) {
	return Pose(mix(a.hips, b.hips, t), mix(a.lean, b.lean, t), mix(a.head, b.head, t), mix(a.left, b.left, t), mix(a.right, b.right, t), mix(a.feet, b.feet, t), mix(a.stride, b.stride, t));
}

Pose strike(float which, float b, float zest) {
	float down = 0.5 + 0.5 * cos(b * TAU);
	float sway = sin(b * PI);
	float slow = sin(b * PI * 0.5);
	Pose p = Pose(vec2(0.0, -0.030 * down), vec3(0.0), vec3(0.0), vec3(0.15, 0.1, 0.3), vec3(0.15, 0.1, 0.3), vec2(0.0), vec2(0.0));
	if (which < 0.5) {
		p.hips = vec2(0.012 * sway, -0.050 * down) * zest;
		p.lean = vec3(0.05 * sway, 0.06 + 0.06 * down, 0.0) * zest;
		p.head = vec3(0.06 * sway, 0.22 * down, 0.0) * zest;
		p.left = vec3(0.25, 0.55 + 0.35 * down * zest, 1.5 - 0.3 * down);
		p.right = vec3(0.25, 0.55 + 0.35 * (1.0 - down) * zest, 1.5 - 0.3 * down);
	} else if (which < 1.5) {
		p.hips = vec2(0.070 * sway, -0.022 * abs(cos(b * PI))) * zest;
		p.lean = vec3(-0.10 * sway, 0.05, 0.22 * sway) * zest;
		p.head = vec3(0.10 * sway, 0.08 * down, -0.2 * sway) * zest;
		p.left = vec3(0.30, 0.25 + 0.75 * sway * zest, 1.0);
		p.right = vec3(0.30, 0.25 - 0.75 * sway * zest, 1.0);
		p.feet = max(vec2(-sway, sway), vec2(0.0)) * 0.05 * zest;
	} else if (which < 2.5) {
		float hop = abs(sin(b * PI));
		p.hips = vec2(0.02 * slow, 0.060 * hop - 0.030) * zest;
		p.lean = vec3(0.07 * slow, -0.05, 0.0);
		p.head = vec3(0.08 * slow, -0.18, 0.0);
		p.left = vec3(2.55 + 0.22 * sway, 0.15, 0.25 + 0.3 * down);
		p.right = vec3(2.55 - 0.22 * sway, 0.15, 0.25 + 0.3 * down);
		p.feet = vec2(max(hop - 0.5, 0.0)) * 0.10 * zest;
	} else if (which < 3.5) {
		p.hips = vec2(0.02 * sway, -0.045 - 0.025 * slow) * zest;
		p.lean = vec3(0.0, 0.04, 0.62 * sway) * zest;
		p.head = vec3(0.0, 0.0, -0.62 * sway) * zest;
		p.left = vec3(0.85, 0.35 + 0.5 * sway, 1.1);
		p.right = vec3(0.85, 0.35 - 0.5 * sway, 1.1);
	} else if (which < 4.5) {
		p.hips = vec2(0.02 * slow, -0.018 * down);
		p.lean = vec3(0.04 * slow, 0.10, 0.0);
		p.head = vec3(0.05 * slow, 0.36 * down * zest, 0.0);
		p.left = vec3(0.20, 0.15, 0.55);
		p.right = vec3(0.35, 1.15 + 0.25 * down, 1.4);
	} else if (which < 5.5) {
		p.hips = vec2(0.012 * slow, -0.008 * down);
		p.lean = vec3(0.03 * slow, 0.0, 0.0);
		p.head = vec3(0.04 * slow, 0.07 * down, 0.0);
		p.left = vec3(0.12, 0.10, 0.35);
		p.right = vec3(0.12, 0.10, 0.35);
	} else if (which < 6.5) {
		float work = sin(b * PI * 0.25);
		p.hips = vec2(0.02 * slow, -0.030 * down) * zest;
		p.lean = vec3(0.06 * slow, 0.12, 0.12 * work);
		p.head = vec3(0.10 * slow, 0.26 * down, -0.1 * work) * zest;
		p.left = mix(vec3(0.35, 0.80 + 0.10 * sway, 0.75), vec3(1.55, 0.95, 2.15), smoothstep(0.35, 0.7, work));
		p.right = mix(vec3(0.35, 0.80 - 0.10 * sway, 0.75), vec3(2.7, 0.2, 0.3 + 0.25 * down), smoothstep(-0.55, -0.8, work));
	} else if (which < 7.5) {
		float hop = abs(sin(b * PI));
		p.hips = vec2(0.0, 0.070 * hop - 0.02);
		p.lean = vec3(0.0, -0.06, 0.0);
		p.head = vec3(0.10 * sway, -0.15, 0.0);
		p.left = vec3(2.45 + 0.35 * sin(b * TAU), 0.2, 0.2);
		p.right = vec3(2.45 - 0.35 * sin(b * TAU), 0.2, 0.2);
		p.feet = vec2(max(hop - 0.4, 0.0)) * 0.12;
	} else if (which < 8.5) {
		p.hips = vec2(0.0, -0.006 * down);
		p.head = vec3(0.0, 0.05 * down, 0.0);
		p.left = vec3(-0.42, 0.22, 0.95);
		p.right = vec3(-0.42, 0.16, 0.95);
	} else if (which < 9.5) {
		float step_ = sin(walked);
		p.hips = vec2(0.018 * step_, 0.014 * abs(cos(walked)));
		p.lean = vec3(-0.05 * step_, 0.09, 0.12 * step_);
		p.head = vec3(0.04 * step_, 0.02, -0.10 * step_);
		p.left = vec3(0.16, 0.10 - 0.55 * step_, 0.55);
		p.right = vec3(0.16, 0.10 + 0.55 * step_, 0.55);
		p.stride = vec2(step_, -step_) * 0.62;
		p.feet = max(vec2(cos(walked), -cos(walked)), vec2(0.0)) * 0.035;
	} else if (which < 10.5) {
		// Step, step, step, kick; the other side next time.
		float bar = fract(b * 0.25) * 4.0;
		float kick = smoothstep(2.75, 3.1, bar) * (1.0 - smoothstep(3.45, 3.95, bar));
		float side = mod(floor(b * 0.25), 2.0) * 2.0 - 1.0;
		p.hips = vec2(0.045 * sway, 0.018 * abs(sway) - 0.02);
		p.lean = vec3(-0.12 * sway + 0.10 * kick * side, 0.10, 0.10 * sway);
		p.head = vec3(0.12 * sway, -0.06, 0.12 * side * kick);
		p.left = vec3(0.02, 1.42 + 0.08 * sway, 0.12);
		p.right = vec3(0.02, 1.42 - 0.08 * sway, 0.12);
		p.stride = vec2(sway, -sway) * 0.42 * (1.0 - kick) + vec2(max(side, 0.0), max(-side, 0.0)) * kick * 1.0;
		p.feet = max(vec2(sway, -sway), vec2(0.0)) * 0.04 * (1.0 - kick);
	} else if (which < 11.5) {
		p.hips = vec2(0.02 * slow, -0.022 * down);
		p.lean = vec3(0.05 * slow, -0.10, 0.0);
		p.head = vec3(0.0, -0.42, 0.0);
		p.left = vec3(2.92, 0.10, 0.12 + 0.16 * down);
		p.right = vec3(2.92, 0.10, 0.28 - 0.16 * down);
	} else if (which < 12.5) {
		p.lean = vec3(0.10 * slow, 0.05 * sway, 0.10 * slow);
		p.head = vec3(0.12 * sway, 0.30, 0.0);
		// On the back: forward is up. Arms wide and high, legs kicking.
		p.left = vec3(2.05 + 0.40 * sway, 0.85 + 0.15 * slow, 0.20 + 0.3 * down);
		p.right = vec3(2.05 - 0.40 * sway, 0.85 - 0.15 * slow, 0.20 + 0.3 * down);
		p.stride = vec2(0.45 + 0.40 * sway, 0.45 - 0.40 * sway);
	} else if (which < 14.5) {
		// Whose turn it is changes every few beats.
		float turn = smoothstep(-0.2, 0.2, sin(b * 0.42 + late * 9.0));
		float word = sin(b * 2.3 + late * 5.0) * turn;
		p.hips = vec2(0.012 * slow, -0.006 * down);
		p.lean = vec3(0.04 * sin(b * 0.42), 0.05 * turn, 0.05 * word);
		p.head = vec3(0.10 * word, mix(0.10 * down, 0.12 * word, turn), 0.08 * sin(b * 0.7));
		p.left = vec3(0.25 + 0.25 * turn, 0.35 + 0.65 * turn + 0.25 * word, 0.7 + 0.5 * turn - 0.3 * word);
		p.right = vec3(0.20 + 0.15 * turn, 0.25 + 0.45 * turn * max(word, 0.0), 0.7 + 0.4 * turn);
		if (which > 13.5) {
			p.hips = vec2(0.0);
			p.stride = vec2(SITS + 0.10 * sway, SITS - 0.10 * sway);
			p.right.y = max(p.right.y, 0.55);
			p.left.y = max(p.left.y, 0.55);
		}
	} else if (which < 15.5) {
		// So deep that not even the bass gets through.
		float breath = sin(b * 0.45);
		p.lean = vec3(0.13, -0.04 + 0.03 * breath, 0.0);
		p.head = vec3(0.34, 0.34 + 0.05 * breath, 0.12);
		p.left = vec3(0.10, 0.42, 0.55);
		p.right = vec3(0.10, 0.36, 0.55);
		p.stride = vec2(SITS - 0.10, SITS - 0.22);
	} else if (which < 16.5) {
		float open = 0.5 - 0.5 * cos(b * TAU);
		p.hips = vec2(0.025 * sway, -0.022 * down);
		p.lean = vec3(-0.05 * sway, 0.05, 0.0);
		p.head = vec3(0.06 * sway, 0.08 * down, 0.0);
		p.left = vec3(-0.72 + 0.62 * open, 1.05, 0.70);
		p.right = vec3(-0.72 + 0.62 * open, 1.05, 0.70);
	} else if (which < 17.5) {
		// Back and forth twice as fast as the beat, and the other hand on the slider.
		float rub = sin(b * TAU) * step(0.25, fract(b * 0.25));
		p.hips = vec2(0.03 * sway, -0.035 * down);
		p.lean = vec3(0.07 * sway, 0.20, 0.16 + 0.10 * rub);
		p.head = vec3(0.10 * sway, 0.22 + 0.16 * down, -0.12);
		p.left = vec3(0.40, 0.98 + 0.26 * rub, 0.55 - 0.15 * rub);
		p.right = vec3(0.18, 0.80, 0.90 + 0.18 * step(0.5, fract(b * 0.5)));
	} else if (which < 18.5) {
		p.hips = vec2(0.02 * slow, -0.028 * down);
		p.lean = vec3(-0.10, 0.10, 0.10 * slow);
		p.head = vec3(-0.30, 0.16 + 0.14 * down, 0.10);
		p.left = vec3(0.10, 2.30, 1.25);
		p.right = vec3(0.35, 0.85 + 0.08 * sway, 0.70);
	} else if (which > 21.5) {
		// Round and round, then held up to see whether it shines.
		float round_ = fract(b / 18.0);
		float looks = smoothstep(0.62, 0.68, round_) * (1.0 - smoothstep(0.86, 0.94, round_));
		float rub = sin(b * PI) * (1.0 - looks);
		p.hips = vec2(0.012 * sway, -0.010 * down);
		p.lean = vec3(0.03 * slow, 0.08 - 0.10 * looks, 0.05 * slow);
		p.head = vec3(0.05 * slow + 0.12 * looks, 0.20 - 0.40 * looks, 0.05 * sway * (1.0 - looks));
		p.left = vec3(-0.46, 0.92 + 0.42 * looks + 0.03 * rub, 0.62);
		p.right = vec3(-0.44 + 0.05 * rub, 0.94 + 0.44 * looks - 0.06 * rub, 0.60);
	} else if (which > 20.5) {
		// `walked` goes once from the jar to the guest: reach over, dip in, hold it up to the light, over the glass,
		// let go, pull the lever, push the glass across. ClubFizzer has the same times, dev/reach110.py finds the arms.
		float u = walked / TAU;
		float over = smoothstep(0.00, 0.10, u) * (1.0 - smoothstep(0.18, 0.26, u));
		float dips = smoothstep(0.10, 0.14, u) * (1.0 - smoothstep(0.16, 0.20, u));
		float light = smoothstep(0.18, 0.27, u) * (1.0 - smoothstep(0.38, 0.46, u));
		float above = smoothstep(0.38, 0.46, u) * (1.0 - smoothstep(0.51, 0.57, u));
		float grabs = smoothstep(0.50, 0.57, u) * (1.0 - smoothstep(0.84, 0.90, u));
		float pulls = smoothstep(0.57, 0.61, u) * (1.0 - smoothstep(0.80, 0.84, u));
		float gives = smoothstep(0.88, 0.92, u) * (1.0 - smoothstep(0.96, 1.0, u));
		p.hips = vec2(0.006 * slow, -0.006 * down);
		p.lean = vec3(0.0, 0.12, 0.0);
		p.head = vec3(0.02 * slow, 0.18, 0.0);
		p.right = vec3(0.00, 1.05, 0.24);
		p.left = vec3(-0.12, 0.98, 0.07);
		p.lean = mix(p.lean, vec3(-0.10, 0.22 + 0.08 * dips, -0.34), over);
		p.head = mix(p.head, vec3(0.0, 0.16, -0.30), over);
		p.right = mix(p.right, mix(vec3(0.0, 2.06, 0.0), vec3(0.0, 1.36, 0.89), dips), over);
		p.lean = mix(p.lean, vec3(0.0, -0.04, -0.10), light);
		p.head = mix(p.head, vec3(0.06, -0.12, -0.24), light);
		p.right = mix(p.right, vec3(0.10, 2.20, 0.0), light);
		p.lean = mix(p.lean, vec3(0.0, 0.16, 0.05), above);
		p.head = mix(p.head, vec3(0.0, 0.30, 0.0), above);
		p.right = mix(p.right, vec3(-0.20, 1.32, 0.39), above);
		p.left = mix(p.left, mix(vec3(0.0, 1.66, 0.58), vec3(0.0, 1.00, 1.19), pulls), grabs);
		p.head = mix(p.head, vec3(-0.06, 0.26 + 0.05 * down, 0.12), grabs);
		p.lean = mix(p.lean, vec3(0.0, 0.34, 0.12), gives);
		p.right = mix(p.right, vec3(-0.40, 1.06, 0.36), gives);
		p.head = mix(p.head, vec3(0.08, -0.16, 0.0), gives);
	} else if (which > 19.5) {
		// `walked` goes once around for each joint: sprinkle, roll, lick, twist, lay it down, look up. ClubRoller has the same times.
		float u = walked / TAU;
		float sprinkles = smoothstep(0.02, 0.07, u) * (1.0 - smoothstep(0.20, 0.25, u));
		float licks = smoothstep(0.62, 0.67, u) * (1.0 - smoothstep(0.75, 0.79, u));
		float lays = smoothstep(0.85, 0.90, u) * (1.0 - smoothstep(0.93, 0.99, u));
		float looks = smoothstep(0.90, 0.94, u) * (1.0 - smoothstep(0.97, 1.0, u));
		float rubs = smoothstep(0.25, 0.30, u) * (1.0 - smoothstep(0.58, 0.62, u));
		float rub = sin(u * TAU * 26.0);
		float twists = smoothstep(0.79, 0.81, u) * (1.0 - smoothstep(0.84, 0.86, u));
		p.hips = vec2(0.006 * slow, -0.010 * down);
		p.lean = vec3(0.02 * slow, 0.20, 0.0);
		p.head = vec3(0.03 * slow, 0.30 - 0.34 * looks + 0.03 * down, 0.14 * sin((u - 0.71) * 40.0) * licks);
		p.left = vec3(-0.48, 0.88 + 0.055 * rub * rubs, 0.44);
		p.right = vec3(-0.47, 0.90 - 0.055 * rub * rubs + 0.05 * twists * sin(u * TAU * 60.0), 0.40);
		p.right = mix(p.right, vec3(-0.51 + 0.05 * sin(u * TAU * 34.0), 1.08, 0.54), sprinkles);
		p.left = mix(p.left, vec3(-0.50, 1.39, 0.65), licks);
		p.right = mix(p.right, vec3(-0.50, 1.39, 0.65), licks);
		p.right = mix(p.right, vec3(-0.20, 1.27, 0.0), lays);
	} else {
		float shake = sin(b * TAU * 2.0);
		p.hips = vec2(0.0, -0.045 + 0.012 * down);
		p.lean = vec3(0.02 * shake, -0.10, 0.0);
		p.head = vec3(0.0, -0.22, 0.0);
		p.left = vec3(2.70 + 0.05 * shake, 0.12, 0.10);
		p.right = vec3(2.70 - 0.05 * shake, 0.12, 0.10);
	}
	return p;
}

mat3 turn_x(float a) {
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(a), sin(a)), vec3(0.0, -sin(a), cos(a)));
}

mat3 turn_y(float a) {
	return mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a)));
}

mat3 turn_z(float a) {
	return mat3(vec3(cos(a), sin(a), 0.0), vec3(-sin(a), cos(a), 0.0), vec3(0.0, 0.0, 1.0));
}

/// Bends an arm so that its palm lies at `goal`: forward and up from the shoulder.
vec3 reach_for(vec2 goal, out float longer) {
	float far = length(goal);
	longer = clamp(far / ((ELBOW + FOREARM) * 0.97), 1.0, STRETCH);
	float upper = ELBOW * longer;
	float lower = FOREARM * longer;
	far = clamp(far, 0.08, (upper + lower) * 0.985);
	float inner = acos(clamp((upper * upper + lower * lower - far * far) / (2.0 * upper * lower), -1.0, 1.0));
	float bend = PI - inner;
	return vec3(0.02, atan(goal.x, -goal.y) - atan(lower * sin(bend), upper + lower * cos(bend)), bend);
}

/// Where a point of an arm goes, with the arm out, forward and bent. `all` is the turn of it.
vec3 move_arm(vec3 v, float side, vec3 arm, out mat3 all) {
	vec3 joint = vec3(SHOULDER.x * side, SHOULDER.y, 0.0);
	vec3 q = v - joint;
	float below = smoothstep(ELBOW - 0.045, ELBOW + 0.045, -q.y);
	mat3 fore = turn_x(-arm.z * below);
	vec3 elbow = vec3(0.012 * side, -ELBOW, 0.004);
	q = mix(q, elbow + fore * (q - elbow), below);
	// Inward means around the back of the chest for a hanging arm, and across the front for a raised one.
	float across = arm.x < 0.0 ? smoothstep(0.6, 0.95, arm.y) : 0.0;
	mat3 upper = turn_y(arm.x * side * across) * turn_z(arm.x * side * (1.0 - across)) * turn_x(-arm.y);
	all = upper * fore;
	return joint + upper * q;
}

void vertex() {
	own_place = VERTEX;
	int code = int(COLOR.a / 0.88 * 24.0);
	int part = code / 3;
	shine = float(code - part * 3);
	float b = club_beat.x - late * 0.12;
	// Without music everybody waits politely.
	float zest = zeal * (0.45 + 0.65 * club_beat.z);
	Pose p = strike(floor(dance + 0.5), b, zest);
	if (changing > 0.0) {
		p = blend_pose(p, strike(floor(next_dance + 0.5), b, zest), smoothstep(0.0, 1.0, changing));
	}
	float sip = 0.0;
	if (holding > 0.0) {
		float round_ = fract(b / 24.0 + late * 0.37);
		sip = smoothstep(0.0, 0.05, round_) * (1.0 - smoothstep(0.16, 0.22, round_)) * step(1.0, holding);
		vec3 hold = mix(vec3(0.10, 0.62 + 0.05 * cos(b * TAU), 1.05), vec3(-0.22, 1.02, 1.62), sip);
		p.right = mix(p.right, hold, holding);
		p.head.y = mix(p.head.y, -0.16, sip);
		p.head.xz *= 1.0 - sip;
	}
	float longer = 1.0;
	if (grasp.z > 0.0) {
		// On tiptoe, looking up, and both hands under whoever comes by.
		p.hips = mix(p.hips, vec2(p.hips.x * 0.3, 0.022), grasp.z);
		p.lean = mix(p.lean, vec3(0.0), grasp.z);
		p.head.y = mix(p.head.y, -0.44, grasp.z);
		vec3 under = reach_for(grasp.xy - vec2(0.0, SHOULDER.y + 0.022), longer);
		longer = mix(1.0, longer, grasp.z);
		p.left = mix(p.left, under, grasp.z);
		p.right = mix(p.right, under, grasp.z);
	}
	vec3 v = VERTEX;
	mat3 all = mat3(1.0);
	if (part == 4 || part == 5) {
		// Legs give way below the hips.
		float share = clamp(v.y / HIP, 0.0, 1.2);
		float lifted = part == 4 ? p.feet.x : p.feet.y;
		v.xy += p.hips * smoothstep(0.1, 1.0, share);
		v.y += lifted * (1.0 - share * 0.6);
		mat3 swing = turn_x(-(part == 4 ? p.stride.x : p.stride.y));
		vec3 hip = vec3(0.0, HIP + p.hips.y, 0.0);
		v = hip + swing * (v - hip);
		all = swing;
	} else {
		if (part == 1) {
			mat3 head = turn_y(look.x + p.head.z) * turn_x(p.head.y - look.y + talk * 0.05) * turn_z(p.head.x);
			v = NECK + head * (v - NECK);
			all = head;
		} else if (part == 2 || part == 3) {
			float side = part == 2 ? 1.0 : -1.0;
			vec3 arm = part == 2 ? p.left : p.right;
			v.y = SHOULDER.y + (v.y - SHOULDER.y) * mix(1.0, longer, smoothstep(0.02, 0.06, SHOULDER.y - v.y));
			v = move_arm(v, side, arm, all);
		} else if (part == 7) {
			// A drink stays upright, whatever the arm does, but for the last bit of the way to the mouth.
			vec3 hand = move_arm(HAND, -1.0, p.right, all);
			all = turn_x(-0.75 * sip);
			v = hand + all * v;
		} else if (part == 6) {
			float along = clamp((-v.z - 0.11) / 0.24, 0.0, 1.0);
			v.x += sin(b * PI - along * 2.0) * 0.07 * along * zest;
			v.y += (0.5 + 0.5 * sin(b * PI * 0.5 - along)) * 0.05 * along;
		}
		// The upper body leans and turns about the hips.
		float upper_share = smoothstep(0.12, 0.45, own_place.y);
		if (part != 0) {
			upper_share = part == 6 ? 0.0 : 1.0;
		}
		mat3 torso = turn_y(p.lean.z * upper_share) * turn_x(p.lean.y * upper_share) * turn_z(p.lean.x * upper_share);
		vec3 hip = vec3(0.0, HIP, 0.0);
		v = hip + torso * (v - hip);
		all = torso * all;
		v.xy += p.hips;
	}
	VERTEX = v;
	NORMAL = normalize(all * NORMAL);
}

float soft_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(club_hash(i.xy + i.z * 17.0), club_hash(i.xy + vec2(1.0, 0.0) + i.z * 17.0), f.x);
	float c = mix(club_hash(i.xy + vec2(0.0, 1.0) + i.z * 17.0), club_hash(i.xy + vec2(1.0) + i.z * 17.0), f.x);
	float e = mix(club_hash(i.xy + i.z * 17.0 + 17.0), club_hash(i.xy + vec2(1.0, 0.0) + i.z * 17.0 + 17.0), f.x);
	float g = mix(club_hash(i.xy + vec2(0.0, 1.0) + i.z * 17.0 + 17.0), club_hash(i.xy + vec2(1.0) + i.z * 17.0 + 17.0), f.x);
	return mix(mix(a, c, f.y), mix(e, g, f.y), f.z);
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0));
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	if (shine < 0.5) {
		paint *= 0.82 + 0.36 * soft_noise(own_place * vec3(130.0, 34.0, 130.0));
		ROUGHNESS = 0.92;
		SPECULAR = 0.2;
	} else {
		ROUGHNESS = 0.16;
	}
	ALBEDO = paint;
	// The lights of the hall catch in the tips of the fur.
	vec3 rim = club_color(NORMAL.x * 0.5 + 0.5 + club_beat.x * 0.03) * edge * (0.10 + 0.22 * club_beat.z);
	EMISSION = shine > 1.5 ? paint * 1.5 : rim * (paint + 0.15);
}
