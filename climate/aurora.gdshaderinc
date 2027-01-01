// The northern lights, for the sky and for whatever mirrors them. Curtains hang over a flat map north of the tower:
// where the folded line of one stands, a sheet of light rises. All rays are upright, so that overhead they meet in
// one point, as they do in nature. All globals are set by climate/aurora.gd.

/// How much of it there is, how wild it is (0 a quiet arc, 1 an outburst), the time, and how much may pulse.
global uniform vec4 aurora_state;
/// How long ago the last four notes of the lute were, in seconds, and how high each of them was, from 0 to 1.
global uniform vec4 aurora_ages;
global uniform vec4 aurora_tones;
/// The light that falls from it on everything outdoors.
global uniform vec4 aurora_glow;

/// Notes are gone after this many seconds.
const float AURORA_NOTE = 7.0;
const vec3 AURORA_GREEN = vec3(0.035, 1.0, 0.30);
const vec3 AURORA_CRIMSON = vec3(0.95, 0.025, 0.13);
const vec3 AURORA_VIOLET = vec3(0.42, 0.08, 0.95);
const vec3 AURORA_HEM = vec3(1.0, 0.10, 0.52);

float aurora_hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float aurora_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(aurora_hash(i), aurora_hash(i + vec2(1.0, 0.0)), f.x),
			mix(aurora_hash(i + vec2(0.0, 1.0)), aurora_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

/// Two such numbers for the price of one.
vec2 aurora_pair(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 x = vec4(i.x, i.x + 1.0, i.x, i.x + 1.0);
	vec4 y = vec4(i.y, i.y, i.y + 1.0, i.y + 1.0);
	vec4 a = fract(x * 0.1031);
	vec4 b = fract(y * 0.1030);
	vec4 c = fract(x * 0.0973);
	vec4 mixed = a * (b + 33.33) + b * (c + 33.33) + c * (a + 33.33);
	a += mixed;
	b += mixed;
	c += mixed;
	vec4 share = vec4((1.0 - f.x) * (1.0 - f.y), f.x * (1.0 - f.y), (1.0 - f.x) * f.y, f.x * f.y);
	return vec2(dot(fract((a + b) * c), share), dot(fract((a + c) * b), share));
}

/// The same along a line only.
float aurora_line(float p, float row) {
	float i = floor(p);
	float f = fract(p);
	return mix(aurora_hash(vec2(i, row)), aurora_hash(vec2(i + 1.0, row)), f * f * (3.0 - 2.0 * f));
}

/// A number for each pixel, spread so evenly that it reads as smooth.
float aurora_lot(vec2 pixel) {
	return fract(52.9829189 * fract(dot(floor(pixel), vec2(0.06711056, 0.00583715))));
}

/// Where a place on the map lies once the folds are pulled straight: x along the curtains, y to the north.
vec2 aurora_unfolded(vec2 p, float wild, float passed) {
	vec2 slow = aurora_pair(p * vec2(0.58, 0.45) + vec2(passed * 0.016, 3.0 + passed * 0.005)) - 0.5;
	p += slow * vec2(1.5, 1.7 + 0.5 * wild);
	vec2 tight = aurora_pair(p * 2.2 + vec2(passed * 0.07, 17.0 - passed * 0.03)) - 0.5;
	return p + tight * (0.24 + 0.42 * wild);
}

/// The mean brightness of a sheet of this width at 0 on the way from `a` to `b`.
float aurora_gathered(float a, float b, float wide) {
	float run = (b - a) / wide;
	float middle = 1.0 / cosh(clamp((a + b) * 0.5 / wide, -20.0, 20.0));
	float exact = (tanh(b / wide) - tanh(a / wide)) / (abs(run) < 0.001 ? 0.001 : run);
	return mix(middle * middle, exact, smoothstep(0.01, 0.05, abs(run)));
}

/// How far along the way from `a` to `b` the middle of the light of a sheet at 0 lies, all in widths of that sheet.
float aurora_middle(float a, float b) {
	float gathered = tanh(b) - tanh(a);
	float rough = clamp(-a / (abs(b - a) < 0.001 ? 0.001 : b - a), 0.0, 1.0);
	float off_a = a * tanh(a) - abs(a) - log(1.0 + exp(-2.0 * abs(a)));
	float off_b = b * tanh(b) - abs(b) - log(1.0 + exp(-2.0 * abs(b)));
	float exact = abs(gathered) < 0.0001 ? rough : ((off_b - off_a) / gathered - a) / (b - a);
	// Too short or too far away for exact numbers.
	return clamp(mix(mix(0.5, rough, smoothstep(0.1, 2.0, abs(b - a))), exact, smoothstep(0.002, 0.02, abs(gathered))), 0.0, 1.0);
}

/// Everything of it in one direction, in so many steps. `lot` (0 to 1, another one for each pixel) moves these a little.
vec3 aurora_curtains(vec3 dir, int steps, float lot) {
	if (dir.y < 0.015 || aurora_state.x < 0.002) {
		return vec3(0.0);
	}
	float wild = aurora_state.y;
	float passed = aurora_state.z;
	// The map bends down toward the horizon.
	vec2 way = vec2(dir.x, -dir.z) / (dir.y + 0.085);
	float tall = mix(0.62, 1.45, wild);
	// How wide a sheet is, and how far north each one stands. The later ones come only with the outburst.
	float wide = mix(0.085, 0.050, wild);
	const float NORTH[4] = {3.05, 1.95, 1.0, -0.25};
	float there[4] = {0.62 + 0.38 * wild, smoothstep(0.12, 0.45, wild), smoothstep(0.38, 0.72, wild), smoothstep(0.62, 0.95, wild) * 0.85};
	float tones[4] = {aurora_tones.x, aurora_tones.y, aurora_tones.z, aurora_tones.w};
	float slant = sqrt(1.0 + dot(way, way)) * tall;
	vec3 sum = vec3(0.0);
	vec2 before = aurora_unfolded(way, wild, passed);
	float from = 0.0;
	for (int i = 1; i <= steps; i++) {
		// Closer together at the lower hem, where it is brightest.
		float to = i == steps ? 1.0 : (float(i) + lot - 0.5) / float(steps);
		to *= mix(to, 1.0, 0.45);
		vec2 here = aurora_unfolded(way * (1.0 + to * tall), wild, passed);
		for (int k = 0; k < 4; k++) {
			if (there[k] < 0.01) {
				continue;
			}
			float d0 = before.y - NORTH[k];
			float d1 = here.y - NORTH[k];
			if (min(abs(d0), abs(d1)) > wide * 14.0 && d0 * d1 > 0.0) {
				continue;
			}
			// What a line of sight gathers between two steps is worked out in full, so that no step ever shows:
			// a thin bright sheet, and the faint light around it.
			float run = d1 - d0;
			float sheet = aurora_gathered(d0, d1, wide);
			float haze = aurora_gathered(d0, d1, wide * 4.0);
			float much = (sheet + haze * 0.13) * (to - from);
			// Where the middle of that light lies decides which ray it is and how high up.
			float meets = aurora_middle(d0 / wide, d1 / wide);
			float high = mix(from, to, meets);
			float along = mix(before.x, here.x, meets);
			float row = float(k) * 7.0;
			float blend = abs(here.x - before.x) * min(wide * 2.5 / max(abs(run), 0.0001), 1.0);
			// The faint light beside it has no rays of its own.
			float beside = d0 * d1 > 0.0 ? min(abs(d0), abs(d1)) / wide : 0.0;
			blend = mix(blend, max(abs(here.x - before.x), 0.15), smoothstep(0.3, 2.0, beside));
			vec3 clear = smoothstep(vec3(0.8), vec3(0.15), blend * vec3(7.0, 23.0, 61.0));
			float rays = mix(0.5, aurora_line(along * 7.0 + passed * 0.11, row + 1.0), clear.x) * 0.55 + mix(0.5, aurora_line(along * 23.0 - passed * 0.35, row + 2.0), clear.y) * 0.45;
			float fine = mix(0.5, aurora_line(along * 61.0 + passed * 0.9, row + 3.0), clear.z);
			rays = mix(0.62 + 0.38 * rays, smoothstep(0.16, 0.80, rays) * (0.72 + 0.56 * fine), 0.35 + 0.65 * wild);
			// Brightness wanders along the curtain, fast once it is wild.
			float wanders = aurora_line(along * 0.9 - passed * 0.05, row + 4.0);
			float races = aurora_line(along * 1.7 - passed * 0.85, row + 5.0);
			float bright = mix(0.45 + 0.75 * wanders, 0.35 + 1.30 * mix(0.5, races, aurora_state.w), wild * 0.75);
			// Every ray reaches up as far as it can.
			float reach = mix(0.45, 1.0, rays) * (0.75 + 0.5 * wanders);
			float up = high / reach;
			float body = exp(-up * 4.3) * smoothstep(0.0, 0.035, high) * 1.35;
			float crown = smoothstep(0.26, 0.72, up) * exp(-up * 1.5) * mix(0.25, 0.95, wild);
			float hem = exp(-high * 34.0) * wild * wild * (0.35 + 0.9 * races);
			vec3 light = AURORA_GREEN * body + mix(AURORA_CRIMSON, AURORA_VIOLET, smoothstep(0.45, 0.85, wanders) * 0.55) * crown + AURORA_HEM * hem * 0.55;
			light *= rays * bright;
			if (aurora_ages.x < AURORA_NOTE) {
				// A note runs along it to both sides, in a color of its own.
				vec4 fronts = (abs(vec4(along)) - aurora_ages * 0.85) * 3.2;
				vec4 notes = exp(-fronts * fronts) * exp(-aurora_ages * 0.42) * smoothstep(vec4(AURORA_NOTE), vec4(AURORA_NOTE - 2.0), aurora_ages);
				float heard[4] = {notes.x, notes.y, notes.z, notes.w};
				for (int n = 0; n < 4; n++) {
					vec3 tone = mix(mix(AURORA_CRIMSON, AURORA_HEM, smoothstep(0.0, 0.4, tones[n])), mix(vec3(0.05, 0.75, 0.95), AURORA_VIOLET, smoothstep(0.55, 1.0, tones[n])), smoothstep(0.35, 0.60, tones[n]));
					light += (tone * 1.5 + 0.10) * exp(-up * 1.9) * heard[n] * (0.45 + 0.55 * rays);
				}
			}
			sum += light * much * there[k];
		}
		before = here;
		from = to;
	}
	// A quiet glow behind all of it, low in the north.
	float glow = exp(-abs(dir.y - 0.22) * 5.0) * smoothstep(0.35, -0.75, dir.z) * 0.030;
	return (sum * slant * 1.55 + AURORA_GREEN * glow * (0.5 + wild)) * aurora_state.x * smoothstep(0.015, 0.16, dir.y);
}

/// What falls of it on a place outdoors that faces `up` so far. It drifts over the land in wide patches.
vec3 aurora_on(vec3 place, float up) {
	vec2 drifted = place.xz * 0.0085 + vec2(aurora_state.z * 0.07, aurora_state.z * 0.02);
	float patch_here = smoothstep(0.25, 0.80, aurora_noise(drifted) * 0.7 + aurora_noise(drifted * 2.7 + 11.0) * 0.3);
	return aurora_glow.rgb * (0.22 + 1.35 * patch_here) * (0.10 + 0.90 * smoothstep(-0.5, 1.0, up));
}
