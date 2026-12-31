shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// The rain outside, on the glass: small drops that gather and stay, large ones that run down in stops and
// starts, pushed aside by the same wind, and leave beads behind. Every drop is a little lens that shows the
// view upside down. In a storm water runs down the whole pane.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
/// How far the wind pushes a drop aside for every meter down.
uniform float slant = 0.0;
/// Runs faster in heavy rain.
uniform float seconds = 0.0;
/// The window goes along with its wall on Star Tincture.
global uniform float trip_cosmos;
uniform vec2 size = vec2(1.5, 1.7);

vec3 lots(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yxz + 33.33);
	return fract((q.xxy + q.yzz) * q.zyx);
}

/// Height of a round drop of radius r, in meters.
float dome(vec2 off, float r) {
	return sqrt(max(r * r - dot(off, off), 0.0)) * 0.6;
}

/// Drops that grow where they are until they run off.
float still(vec2 p, float cell, float share, float moment) {
	vec2 at = floor(p / cell);
	float life = seconds * 0.05 + lots(at + moment).z * 9.0;
	vec3 lot = lots(at + floor(life) * 17.0 + moment);
	float grown = smoothstep(0.0, 0.5, fract(life)) * smoothstep(1.0, 0.96, fract(life));
	float r = cell * (0.10 + 0.24 * lot.z * lot.z) * grown;
	vec2 middle = (at + 0.36 + 0.28 * lot.xy) * cell;
	vec2 off = p - middle;
	// None is quite round.
	off.x *= 1.0 + 0.12 * sin(off.y / cell * 6.0 + lot.x * 30.0);
	return lot.x * 0.62 + lot.y * 0.38 < share ? dome(off * vec2(1.0, 0.86), r) : 0.0;
}

/// Drops on their way down. `wiped` is where one has just passed.
float running(vec2 p, float lane, float share, float moment, inout float wiped) {
	const float WAY = 2.3;
	vec2 q = vec2(p.x - slant * p.y, p.y);
	float at = floor(q.x / lane);
	vec3 lot = lots(vec2(at, moment));
	float t = seconds * (0.055 + 0.075 * lot.x) + lot.y * 7.0;
	vec3 now = lots(vec2(at, floor(t) + moment * 3.0));
	if (now.z > share) {
		return 0.0;
	}
	// It hesitates, gathers, and goes on.
	float along = fract(t);
	along += 0.030 * sin(along * TAU * 4.0 + lot.z * 6.0) * smoothstep(0.0, 0.1, along);
	float head = along * WAY - 0.25;
	float wobble = (sin(p.y * 17.0 + lot.z * 40.0) * 0.12 + sin(p.y * 43.0 + lot.x * 20.0) * 0.05) * lane;
	float middle = (at + 0.35 + 0.30 * now.x) * lane + wobble;
	vec2 off = vec2(q.x - middle, p.y - head);
	float r = lane * (0.085 + 0.065 * now.y);
	float tail = off.y < 0.0 ? 0.42 : 1.0;
	float height = dome(off * vec2(1.0, tail), r);
	float behind = -off.y;
	if (behind > 0.0 && behind < 0.95) {
		float fresh = 1.0 - behind / 0.95;
		wiped = max(wiped, smoothstep(r * 1.5, r * 0.8, abs(off.x)) * smoothstep(0.0, r, behind) * smoothstep(0.0, 0.3, fresh));
		// What stays behind breaks into beads.
		float bead = floor(p.y / 0.017);
		vec3 mine = lots(vec2(bead, at + moment));
		vec2 away = vec2(off.x - (mine.x - 0.5) * r * 0.9, p.y - (bead + 0.5) * 0.017);
		height = max(height, dome(away, r * (0.20 + 0.45 * mine.y) * sqrt(fresh)));
		height = max(height, dome(vec2(off.x, 0.0), r * 0.55) * smoothstep(0.72, 1.0, fresh) * 0.7);
	}
	return height;
}

float water(vec2 p) {
	float wiped = 0.0;
	float run = running(p, 0.105, amount * 0.85, 3.0, wiped);
	run = max(run, running(p + vec2(0.043, 0.3), 0.062, amount * 0.75 - 0.05, 8.0, wiped));
	float rest = max(still(p, 0.034, 0.26 + 0.42 * amount, 1.0), still(p + p.yx * 0.31 + 0.013, 0.0165, 0.12 + 0.34 * amount, 5.0));
	return max(run, rest * (1.0 - wiped));
}

void fragment() {
	vec2 p = UV * size;
	const float STEP = 0.0011;
	float here = water(p);
	vec2 slope = vec2(water(p + vec2(STEP, 0.0)) - here, water(p + vec2(0.0, STEP)) - here) / STEP;
	slope = clamp(slope, vec2(-2.2), vec2(2.2));
	float drop = smoothstep(0.0, 0.0007, here);
	// The sheet of water that a storm throws against the glass.
	float sheet = smoothstep(0.72, 1.0, amount);
	vec2 q = vec2(p.x - slant * p.y, p.y);
	vec2 flow = vec2(sin(q.x * 31.0 + sin(q.y * 6.0 - seconds * 1.3) * 2.0), sin(q.x * 57.0 + sin(q.y * 9.0 - seconds * 2.1) * 2.6 + 2.0));
	vec2 bend = vec2(flow.x + flow.y * 0.6, flow.y * 0.4) * 0.0022 * sheet;
	vec2 seen = SCREEN_UV + bend + slope * vec2(0.040, 0.052) * drop;
	vec3 view = textureLod(screen, clamp(seen, vec2(0.002), vec2(0.998)), drop * 1.2).rgb;
	// Sky from below, the dark of the land from above, and one small light.
	view *= mix(1.0, 0.80 + 0.30 * clamp(slope.y, -1.0, 1.0) - 0.14 * dot(slope, slope), drop);
	vec3 up = normalize(vec3(-slope, 1.0));
	float glint = smoothstep(0.93, 0.985, dot(up, normalize(vec3(-0.42, -0.62, 0.72)))) * drop;
	view = max(view, vec3(0.0)) + glint * (0.12 + 0.55 * dot(textureLod(screen, vec2(SCREEN_UV.x, max(SCREEN_UV.y - 0.12, 0.0)), 4.0).rgb, vec3(0.33)));
	ALBEDO = view;
	ALPHA = max(drop * 0.96, sheet * 0.85) * smoothstep(0.0, 0.08, amount);
	ALPHA *= 1.0 - smoothstep(0.3, 0.6, trip_cosmos);
}
