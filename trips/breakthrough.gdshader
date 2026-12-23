shader_type canvas_item;
render_mode unshaded;
// Where Toad Venom goes. The room tears open in the middle and gives way to places,
// each a function of its own: a flower made of light first, a warm light last, and between them
// some of these: a jeweled passage, the court of a very large toad, a net of jewels that hold
// each other, a deep sea with somebody in it, a procession of toads carrying towers, a garden.
// Everything moves slowly and nothing flashes.

/// How far the room has given way.
uniform float cover : hint_range(0.0, 1.0) = 0.0;
/// How much of each place there is: flower, passage, court, light, net, deep, procession, garden.
uniform float places[8];
/// How far the stay in the deep has come, from 0 to 1.
uniform float stay = 0.5;
/// Every trip has its own colors and its own number of petals.
uniform float palette = 0.0;
uniform float petals = 12.0;
/// Darkens the view behind a revelation.
uniform float quiet = 0.0;
/// The camera's basis, turned so that the way in lies straight ahead.
uniform mat3 look;
uniform float lens = 0.77;
/// Meters traveled, and how far the player leans out of the middle.
uniform float travel = 0.0;
uniform vec2 wander = vec2(0.0);
uniform int passage_steps = 54;

const float FLOOR_Y = -2.5;
const vec3 TOAD = vec3(0.0, -0.75, -7.2);

mat2 turn(float a) {
	float c = cos(a);
	float s = sin(a);
	return mat2(vec2(c, s), vec2(-s, c));
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

/// Saturated jewels: ruby, amber, emerald, sapphire, violet.
vec3 jewel(float t) {
	vec3 c = 0.5 + 0.5 * cos(TAU * (t + palette + vec3(0.0, 0.36, 0.64)));
	return c * c * (3.0 - 2.0 * c);
}

/// Folds a plane into one slice of n equal ones.
vec2 slice(vec2 p, float n) {
	float part = TAU / n;
	float a = abs(mod(atan(p.y, p.x) + part * 0.5, part) - part * 0.5);
	return length(p) * vec2(cos(a), sin(a));
}

/// Rings of petals that keep opening out of the middle.
vec3 flower_at(vec2 p, float t, float n, float grain) {
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		float age = fract(t * 0.045 + float(i) * 0.25);
		float near = smoothstep(0.0, 0.3, age) * smoothstep(1.0, 0.65, age);
		float zoom = mix(5.5, 0.55, sqrt(age));
		// Lines finer than the screen would only shimmer.
		float clear = smoothstep(0.9, 0.25, grain * zoom * 15.0 * 2.5);
		vec2 q = turn(t * 0.05 * (i % 2 == 0 ? 1.0 : -1.0) + float(i) * 0.7) * p * zoom;
		q = slice(q, n);
		float petal = 1e3;
		for (int j = 0; j < 3; j++) {
			vec2 c = q - vec2(0.42 + 0.52 * float(j), 0.0);
			c.y *= 2.3 + 0.5 * float(j);
			petal = min(petal, length(c) - 0.27 - 0.05 * float(j));
			q = slice(turn(0.13) * q, n);
		}
		float lines = abs(sin(petal * 15.0 - t * 0.7)) / 15.0;
		float body = smoothstep(0.02, -0.12, petal);
		vec3 color = jewel(petal * 0.8 + age * 0.9 + float(i) * 0.21 + t * 0.03);
		sum += near * (color * mix(0.22, pow(0.010 / (lines + 0.005), 1.15), clear) * 0.62 + color.brg * body * 0.34);
	}
	return sum;
}

vec3 flower(vec2 p, float t, float n) {
	return flower_at(p, t, n, max(length(dFdx(p)), length(dFdy(p))));
}

float box(vec3 p, vec3 b) {
	vec3 d = abs(p) - b;
	return length(max(d, 0.0)) + min(max(d.x, max(d.y, d.z)), 0.0);
}

float smooth_min(float a, float b, float k) {
	float h = max(k - abs(a - b), 0.0) / k;
	return min(a, b) - h * h * k * 0.25;
}

/// Distance, and a number that colors the carving.
vec2 passage_map(vec3 p, float t) {
	p.xy = turn(p.z * 0.09 + 0.5 * sin(p.z * 0.06)) * p.xy;
	float middle = length(p.xy);
	p.xy = slice(p.xy, 8.0);
	vec3 q = vec3(p.x - 2.5, p.y, mod(p.z, 3.0) - 1.5);
	float trap = 1e3;
	float size = 1.0;
	for (int i = 0; i < 4; i++) {
		q = abs(q) - vec3(0.46, 0.34, 0.62) / (1.0 + 0.12 * float(i));
		q.xy = turn(0.52) * q.xy;
		q.xz = turn(0.38 + 0.13 * sin(t * 0.17)) * q.xz;
		q *= 1.45;
		size *= 1.45;
		trap = min(trap, abs(length(q.xy) - 0.4));
	}
	return vec2(max(box(q, vec3(0.75, 0.16, 1.1)) / size, 1.15 - middle), trap);
}

vec3 passage(vec3 from, vec3 dir, float t, vec2 pixel) {
	float far = 0.15 * hash(pixel);
	vec3 glow = vec3(0.0);
	vec2 hit = vec2(1.0);
	bool found = false;
	for (int i = 0; i < passage_steps; i++) {
		vec3 p = from + dir * far;
		hit = passage_map(p, t);
		glow += jewel(p.z * 0.045 + t * 0.03) * exp(-hit.x * 14.0) * 0.007;
		if (hit.x < 0.0012 * far + 0.0008) {
			found = true;
			break;
		}
		far += hit.x * 0.72;
		if (far > 26.0) {
			break;
		}
	}
	vec3 deep = jewel(t * 0.02 + 0.62) * vec3(0.20, 0.12, 0.30) + vec3(0.32, 0.17, 0.05) * pow(max(dot(dir, vec3(0.0, 0.0, -1.0)), 0.0), 18.0);
	vec3 color = deep;
	if (found) {
		vec3 p = from + dir * far;
		vec2 e = vec2(0.0025 + 0.001 * far, 0.0);
		vec3 n = normalize(vec3(passage_map(p + e.xyy, t).x, passage_map(p + e.yxy, t).x, passage_map(p + e.yyx, t).x) - hit.x);
		float lit = 0.22 + 0.78 * max(dot(n, -dir), 0.0);
		float vein = pow(0.03 / (abs(sin(hit.y * 16.0 - t * 0.8)) * 0.4 + 0.03), 1.1);
		vec3 stone = jewel(hit.y * 1.3 + p.z * 0.09 + t * 0.03);
		// Corners stay dark, veins glow.
		float open = clamp(passage_map(p + n * 0.22, t).x / 0.22, 0.0, 1.0);
		stone = mix(stone, stone * stone, 0.7);
		color = stone * lit * lit * (0.12 + 0.75 * open) + jewel(hit.y * 0.5 + p.z * 0.07 + 0.45) * vein * vein * 0.55;
		color += pow(1.0 - abs(dot(n, dir)), 4.0) * vec3(0.35, 0.20, 0.55) * open;
		color = mix(color, deep, 1.0 - exp(-far * far * 0.0055));
	}
	return color + glow;
}

float capsule(vec3 p, vec3 a, vec3 b, float r) {
	vec3 ab = b - a;
	return length(p - a - ab * clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0)) - r;
}

float gem(vec3 p, float size) {
	p = abs(p);
	return (p.x + p.y + p.z - size) * 0.577;
}

/// Where the hand of one of its arms is.
vec3 hand(int arm, float t) {
	float lift = 0.15 + float(arm) * 1.35 + 0.22 * sin(t * 0.55 + float(arm) * 1.9);
	float out_there = 3.0 + 0.35 * sin(t * 0.4 + float(arm) * 2.3);
	return vec3(out_there - 0.35 * float(arm), lift, 0.75 - 0.3 * float(arm));
}

/// Distance and what it is: 1 skin, 2 eye, 3 gem, 4 courtier.
vec2 court_map(vec3 p, float t) {
	vec3 q = p - TOAD;
	q.y -= 0.05 * sin(t * 0.8);
	vec3 m = vec3(abs(q.x), q.yz);
	float swell = 0.04 * sin(t * 0.8 + 1.0);
	float skin = (length(q * vec3(0.72, 1.0, 0.85)) - 1.75 - swell);
	skin = smooth_min(skin, length((q - vec3(0.0, 1.75, 0.55)) * vec3(0.60, 1.10, 0.9)) - 1.10, 0.42);
	skin = smooth_min(skin, length((m - vec3(1.75, -1.05, 0.75)) * vec3(0.85, 1.1, 0.75)) - 0.8, 0.4);
	skin = smooth_min(skin, length(m - vec3(0.84, 2.62, 0.95)) - 0.44, 0.35);
	skin = smooth_min(skin, length(q - vec3(0.0, 2.92, 0.90)) - 0.38, 0.3);
	float gems = 1e3;
	for (int i = 0; i < 3; i++) {
		vec3 h = hand(i, t);
		vec3 elbow = vec3(2.15, h.y * 0.45 - 0.25, 0.2);
		skin = smooth_min(skin, min(capsule(m, vec3(1.25, 0.35, 0.2), elbow, 0.17), capsule(m, elbow, h, 0.13)), 0.22);
		skin = smooth_min(skin, length(m - h) - 0.23, 0.12);
		vec3 g = m - h - vec3(0.0, 0.62, 0.0);
		g.xz = turn(t * 0.5 + float(i)) * g.xz;
		gems = min(gems, gem(g, 0.30));
	}
	vec2 best = vec2(skin * 0.75, 1.0);
	float eyes = min(length(m - vec3(0.86, 2.68, 1.10)) - 0.40, length(q - vec3(0.0, 2.98, 1.02)) - 0.345);
	if (eyes < best.x) {
		best = vec2(eyes, 2.0);
	}
	if (gems < best.x) {
		best = vec2(gems, 3.0);
	}
	// Eight courtiers in a ring around the visitor, each with too much to juggle.
	float part = TAU / 8.0;
	float a = atan(p.x, -p.z);
	float who = floor(a / part);
	a = (fract(a / part) - 0.5) * part;
	vec3 c = vec3(length(p.xz) * sin(a), p.y - FLOOR_Y, length(p.xz) * cos(a) - 5.0);
	float mood = who * 2.4;
	c.y -= 0.16 + 0.16 * sin(t * 1.1 + mood);
	c.x += 0.12 * sin(t * 0.7 + mood) * c.y;
	float robe = length(vec2(length(c.xz), c.y - 0.35) * vec2(1.0, 0.75)) - 0.36;
	float head = length(c - vec3(0.0, 0.98, 0.0)) - 0.23;
	float hat = max(dot(vec2(length(c.xz - vec2(0.05, 0.0) * max(c.y - 1.1, 0.0)), c.y - 1.75), vec2(0.93, 0.36)), 1.08 - c.y);
	float brim = max(length(c.xz) - 0.36, abs(c.y - 1.10) - 0.018);
	float someone = min(smooth_min(robe, head, 0.12), min(hat, brim));
	float toys = 1e3;
	for (int i = 0; i < 3; i++) {
		float w = t * 0.9 + float(i) * TAU / 3.0 + mood;
		vec3 g = c - vec3(0.62 * cos(w), 1.35 + 0.62 * sin(w), -0.32);
		g.xy = turn(w) * g.xy;
		toys = min(toys, gem(g, 0.12));
	}
	if (someone * 0.8 < best.x) {
		best = vec2(someone * 0.8, 4.0 + 0.05 * (who + 4.0));
	}
	if (toys < best.x) {
		best = vec2(toys, 3.0);
	}
	return best;
}

vec3 court_walls(vec3 from, vec3 dir, float t) {
	vec3 above = flower(dir.xz / (abs(dir.y) + 0.42) * 0.9, t * 0.8, 16.0) * 0.42;
	// A halo of slow rays behind the host.
	vec2 q = vec2(dir.x, dir.y - 0.22) / max(-dir.z, 0.05);
	float ray = 0.5 + 0.5 * sin(atan(q.y, q.x) * 24.0 + sin(t * 0.25) * 2.0);
	float halo = step(dir.z, 0.0) * smoothstep(1.25, 0.25, length(q));
	above += mix(jewel(length(q) * 0.7 - t * 0.04), vec3(1.0, 0.72, 0.3), 0.55) * halo * (0.25 + 0.45 * ray);
	if (dir.y > -0.02) {
		return above;
	}
	float far = (FLOOR_Y - from.y) / dir.y;
	vec2 ground = (from + dir * far).xz;
	vec3 tiles = flower(ground * 0.28, t * 0.5, 12.0) * 0.5;
	return mix(tiles, above, smoothstep(6.0, 22.0, far));
}

vec3 court(vec3 from, vec3 dir, float t) {
	vec3 color = court_walls(from, dir, t);
	float far = 0.4;
	vec2 hit = vec2(1.0, 0.0);
	bool found = false;
	vec3 glow = vec3(0.0);
	for (int i = 0; i < 60; i++) {
		hit = court_map(from + dir * far, t);
		if (hit.y == 3.0) {
			glow += jewel(far * 0.2 + t * 0.06) * exp(-hit.x * 9.0) * 0.035;
		}
		if (hit.x < 0.0015 * far) {
			found = true;
			break;
		}
		far += hit.x * 0.85;
		if (far > 13.5) {
			break;
		}
	}
	if (found) {
		vec3 p = from + dir * far;
		vec2 e = vec2(0.004, 0.0);
		vec3 n = normalize(vec3(court_map(p + e.xyy, t).x, court_map(p + e.yxy, t).x, court_map(p + e.yyx, t).x) - hit.x);
		float lit = 0.25 + 0.5 * max(dot(n, normalize(vec3(0.3, 0.8, 0.5))), 0.0) + 0.35 * max(dot(n, -dir), 0.0);
		float rim = pow(1.0 - max(dot(n, -dir), 0.0), 3.0);
		if (hit.y == 1.0) {
			vec3 q = p - TOAD;
			vec2 tile = slice(vec2(abs(q.x), q.y - 0.4), 10.0) * 2.4;
			float weave = abs(sin(tile.x * 5.0 - t * 0.6) * cos(tile.y * 9.0) + 0.4 * sin(q.z * 6.0));
			vec3 skin = mix(vec3(0.05, 0.34, 0.24), jewel(tile.x * 0.13 + t * 0.03), 0.55);
			color = skin * lit * 1.05 + jewel(tile.x * 0.2 - t * 0.05 + 0.4) * pow(0.045 / (weave + 0.045), 1.2) * 0.75;
			// A smile that has read everything, and two nostrils.
			float smile = abs(q.y - 1.52 - 0.17 * q.x * q.x) - 0.030 * smoothstep(1.45, 0.9, abs(q.x));
			float mouth = max(smoothstep(0.012, -0.012, smile) * step(abs(q.x), 1.42), smoothstep(0.05, 0.035, length(vec2(abs(q.x) - 0.17, q.y - 2.12)))) * step(0.3, q.z);
			color = mix(color, vec3(0.06, 0.01, 0.05), mouth) + rim * vec3(1.0, 0.65, 0.3) * 0.8;
		} else if (hit.y == 2.0) {
			// Its eyes stay on the visitor.
			vec3 q = p - TOAD;
			vec3 middle = abs(q.x) < 0.45 ? vec3(0.0, 2.98, 1.02) : vec3(0.86 * sign(q.x), 2.68, 1.10);
			middle += TOAD + vec3(0.0, 0.05 * sin(t * 0.8), 0.0);
			vec3 facing = normalize(from - middle);
			vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), facing));
			vec3 on = normalize(p - middle);
			vec2 iris = vec2(dot(on, side), dot(on, cross(facing, side)));
			float r = length(iris);
			vec3 gold = mix(vec3(1.0, 0.72, 0.2), jewel(r * 1.4 - t * 0.07), 0.45) * (0.75 + 0.35 * sin(atan(iris.y, iris.x) * 30.0));
			color = mix(gold, vec3(0.30, 0.10, 0.02), smoothstep(0.72, 0.85, r));
			color *= smoothstep(0.0, 0.05, length(iris * vec2(0.42, 1.5)) - 0.19);
			color += pow(max(dot(reflect(dir, n), normalize(vec3(0.3, 0.8, 0.5))), 0.0), 40.0);
			// A slow blink, one eye after another.
			float lid = smoothstep(0.985, 1.0, sin(t * 0.37 + middle.x * 0.9));
			color = mix(color, vec3(0.10, 0.42, 0.28) * lit, step(mix(1.1, -1.1, lid), iris.y));
		} else if (hit.y == 3.0) {
			color = jewel(dot(n, vec3(0.6, 0.3, 0.2)) + t * 0.07) * (0.7 + 0.5 * lit) + rim * 0.5;
		} else {
			float who = fract(hit.y) * 20.0;
			float band = step(0.5, fract((p.y + 0.08 * sin(atan(n.x, n.z) * 6.0)) * 4.0));
			vec3 cloth = mix(jewel(who * 0.125 + 0.1), jewel(who * 0.125 + 0.55), band);
			color = cloth * lit * 1.1 + rim * jewel(who * 0.125 + 0.3) * 0.9;
		}
		color = mix(color, court_walls(from, dir, t), smoothstep(9.0, 13.5, far));
	}
	return color + glow;
}

vec3 warmth(vec3 dir, vec2 p, float t) {
	float ahead = 0.5 - 0.5 * dir.z;
	float breath = 0.5 + 0.5 * sin(t * 0.5);
	float core = exp(-dot(p, p) * (1.5 - 0.3 * breath));
	vec3 warm = mix(vec3(0.62, 0.10, 0.16), vec3(0.95, 0.42, 0.08), smoothstep(0.2, 1.0, ahead) * 0.8);
	warm = mix(warm, vec3(2.0, 1.35, 0.62), core * 0.85);
	return warm + flower(p * 0.7, t * 0.5, 12.0) * vec3(0.30, 0.17, 0.05);
}

float hash3(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

/// Distance to an egg shape, never too large.
float egg(vec3 p, vec3 r) {
	return (length(p / r) - 1.0) * min(r.x, min(r.y, r.z));
}

vec3 stars(vec3 dir, float scale, float t) {
	vec3 p = dir * scale;
	vec3 cell = floor(p);
	float seed = hash3(cell);
	vec3 middle = 0.3 + 0.4 * vec3(hash3(cell + 7.0), hash3(cell + 13.0), hash3(cell + 29.0));
	float size = mix(0.05, 0.16, fract(seed * 57.0));
	float there = step(0.72, seed) * smoothstep(size, size * 0.2, distance(p - cell, middle));
	return mix(vec3(1.0), jewel(seed * 9.0), 0.45) * there * (0.8 + 0.2 * sin(t * (0.5 + seed) + seed * 90.0));
}

// ---- The net: a jewel at every crossing, and every other jewel inside it.

const float MESH = 2.7;

vec3 net_bend(vec3 p, float t) {
	p.x += 0.42 * sin(p.z * 0.13 + t * 0.05);
	p.y += 0.34 * sin(p.z * 0.10 + 1.0);
	return p;
}

/// Distance, whether it is a jewel, and how near a traveling light is.
vec3 net_map(vec3 p, float t) {
	p = net_bend(p, t);
	vec3 id = floor(p / MESH);
	vec3 q = p - (id + 0.5) * MESH;
	float own = hash3(id);
	float node = length(q) - 0.34 - 0.04 * sin(t * 0.9 + own * 6.0);
	vec3 around = vec3(length(q.yz), length(q.xz), length(q.xy));
	float strand = min(around.x, min(around.y, around.z));
	float way = around.x == strand ? p.x + id.y * 1.7 + id.z : (around.y == strand ? p.y + id.x * 2.3 + id.z : p.z + id.x * 1.1 + id.y * 1.9);
	float bead = pow(0.5 + 0.5 * cos((way / MESH - t * 0.11) * TAU), 24.0);
	strand -= 0.012 + 0.035 * bead;
	return vec3(min(node, strand), step(node, strand), bead);
}

vec3 net(vec3 from, vec3 dir, float t, vec2 pixel) {
	vec3 deep = mix(vec3(0.05, 0.02, 0.10), jewel(t * 0.01 + dir.y * 0.25 + 0.7) * 0.10, 0.7) + stars(dir, 34.0, t) * 0.35;
	float far = 0.12 * hash(pixel);
	vec3 glow = vec3(0.0);
	vec3 hit = vec3(1.0);
	bool found = false;
	for (int i = 0; i < passage_steps; i++) {
		vec3 p = from + dir * far;
		hit = net_map(p, t);
		glow += jewel(p.z * 0.06 + p.x * 0.05 + 0.2) * (0.25 + 1.6 * hit.z * (1.0 - hit.y)) * exp(-hit.x * 11.0) * 0.016 * exp(-far * 0.07);
		if (hit.x < 0.001 * far + 0.0008) {
			found = true;
			break;
		}
		far += hit.x * 0.86;
		if (far > 30.0) {
			break;
		}
	}
	vec3 color = deep;
	if (found) {
		vec3 p = from + dir * far;
		vec3 b = net_bend(p, t);
		vec3 id = floor(b / MESH);
		float own = hash3(id);
		if (hit.y > 0.5) {
			vec3 n = normalize(b - (id + 0.5) * MESH);
			vec3 r = reflect(dir, n);
			float rim = pow(1.0 - max(dot(n, -dir), 0.0), 2.5);
			// What a jewel shows is all of it again.
			vec2 inside = r.xy / (1.0 + abs(r.z)) * 1.5;
			color = flower_at(inside, t * 0.8 + own * 60.0, petals, 0.004 * far) * 0.75;
			color += stars(r, 9.0, t) * 0.8 + jewel(own * 0.5 + 0.1) * (0.10 + 0.9 * rim) + pow(max(dot(r, normalize(vec3(0.3, 0.8, 0.4))), 0.0), 40.0);
		} else {
			color = jewel(b.z * 0.06 + 0.3) * (0.30 + 2.2 * hit.z);
		}
		color = mix(color, deep, 1.0 - exp(-far * far * 0.0042));
	}
	return color + glow;
}

// ---- The deep: a sea with lanterns, and somebody very old swimming through it.

const float SEABED = -4.2;

vec3 swimmer_place(float t) {
	return vec3(mix(-13.0, 11.0, stay), 1.0 + 0.35 * sin(t * 0.3), -6.9 + 0.8 * sin(stay * PI));
}

/// The swimmer, seen from its own middle, swimming along x.
float swimmer(vec3 q, float t) {
	float far = length(q * vec3(0.55, 1.0, 1.0)) - 4.4;
	if (far > 0.6) {
		return far;
	}
	float behind = max(-q.x - 0.5, 0.0);
	q.y -= 0.045 * behind * behind * sin(t * 0.75 + q.x * 0.35);
	vec3 m = vec3(q.xy, abs(q.z));
	float d = egg(q, vec3(3.6, 1.22, 1.35));
	d = smooth_min(d, egg(q - vec3(1.7, 0.12, 0.0), vec3(2.0, 1.02, 1.16)), 0.4);
	vec3 a = q - vec3(-1.8, 0.05, 0.0);
	float along = clamp(-a.x / 3.6, 0.0, 1.0);
	d = smooth_min(d, (length(a + vec3(along * 3.6, 0.0, 0.0)) - mix(0.85, 0.17, along)) * 0.8, 0.5);
	vec3 f = m - vec3(-5.55, 0.05, 0.75);
	f.x += 0.45 * f.z;
	d = smooth_min(d, egg(f, vec3(0.48, 0.10, 0.95)), 0.22);
	vec3 w = m - vec3(1.0, -0.75, 1.55);
	w.y += 0.55 * w.z + 0.20 * sin(t * 0.6) * (w.z + 0.6);
	w.x += 0.45 * w.z;
	return smooth_min(d, egg(w, vec3(0.55, 0.12, 1.15)), 0.25);
}

/// Lanterns of the sea: distance and number.
vec2 lanterns(vec3 p, float t) {
	const float ROOM = 4.6;
	p.y -= t * 0.16;
	vec3 id = floor(p / ROOM);
	vec3 q = p - (id + 0.5) * ROOM;
	float own = hash3(id + 3.0);
	if (own < 0.42) {
		return vec2(1.1, own);
	}
	q -= (vec3(hash3(id + 11.0), hash3(id + 17.0), hash3(id + 23.0)) - 0.5) * 1.1;
	float beat = sin(t * 1.3 + own * 40.0);
	float r = 0.40 + 0.05 * beat;
	float bell = max(length(q * vec3(1.0, 1.15 + 0.12 * beat, 1.0)) - r, -q.y - 0.10);
	vec2 s = slice(q.xz, 7.0);
	float hang = -q.y;
	s.x -= 0.24 - 0.05 * beat + 0.06 * sin(hang * 5.0 - t * 1.7 + own * 9.0);
	float arms = max(length(s) - 0.016 * smoothstep(1.7, 0.2, hang), max(q.y, hang - 1.6));
	return vec2(min(bell, arms * 0.8), own);
}

vec3 water(vec3 from, vec3 dir, float t) {
	vec3 color = mix(vec3(0.012, 0.02, 0.09), vec3(0.03, 0.26, 0.32), smoothstep(-0.35, 0.95, dir.y));
	vec2 round = dir.xz / (length(dir.xz) + 0.001);
	float shafts = noise(round * 4.0 + 9.0 + t * 0.06) * noise(round * 11.0 + 30.0 - t * 0.09);
	color += vec3(0.25, 0.65, 0.62) * shafts * smoothstep(0.0, 1.0, dir.y + 0.15) * 0.8;
	if (dir.y < -0.03) {
		float far = (SEABED - from.y) / dir.y;
		vec2 ground = (from + dir * far).xz;
		vec3 bed = flower(ground * 0.22, t * 0.35, petals) * 0.55;
		color = mix(color, bed * vec3(0.6, 1.0, 1.1), exp(-far * far * 0.006));
	}
	return color;
}

vec3 deep_sea(vec3 from, vec3 dir, float t) {
	vec3 back = water(from, dir, t);
	vec3 where = swimmer_place(t);
	float far = 0.8;
	vec3 glow = vec3(0.0);
	int what = 0;
	for (int i = 0; i < 64; i++) {
		vec3 p = from + dir * far;
		float body = swimmer(p - where, t);
		vec2 lamp = lanterns(p, t);
		// They keep a polite distance from the visitor.
		lamp.x = max(lamp.x, 1.5 - length(p - from));
		glow += jewel(lamp.y * 3.0 + 0.1) * exp(-max(lamp.x, 0.0) * 8.0) * 0.028 * exp(-far * 0.08);
		float next = min(body, lamp.x);
		if (next < 0.0015 * far) {
			what = body < lamp.x ? 1 : 2;
			break;
		}
		far += next * 0.8;
		if (far > 24.0) {
			break;
		}
	}
	vec3 color = back;
	if (what == 1) {
		vec3 q = from + dir * far - where;
		vec2 e = vec2(0.012, 0.0);
		vec3 n = normalize(vec3(swimmer(q + e.xyy, t), swimmer(q + e.yxy, t), swimmer(q + e.yyx, t)) - swimmer(q, t));
		float rim = pow(1.0 - max(dot(n, -dir), 0.0), 3.0);
		float lit = 0.30 + 0.55 * max(n.y, 0.0) + 0.25 * max(dot(n, -dir), 0.0);
		// A night sky worn as a skin, and a pale throat with folds.
		vec3 skin = vec3(0.045, 0.06, 0.20) * lit * 1.6 + stars(vec3(q.xy, q.z * 0.5) * 0.5, 11.0, t) * 1.1;
		skin += flower_at(vec2(q.x * 0.34 + 0.2, q.y * 0.62), t * 0.5, petals, 0.004) * 0.34 * smoothstep(-0.55, 0.1, q.y);
		float throat = smoothstep(-0.25, -0.60, q.y - 0.10 * (q.x - 1.0)) * smoothstep(-1.2, 0.4, q.x);
		skin = mix(skin, vec3(0.62, 0.70, 0.78) * lit * (0.65 + 0.35 * smoothstep(-0.3, 0.5, sin(q.z * 24.0 + q.y * 9.0))), throat * 0.8);
		vec2 eye = vec2(q.x - 2.35, q.y + 0.06);
		float r = length(eye * vec2(0.8, 1.25));
		float open = smoothstep(0.17, 0.15, r) * step(abs(sin(t * 0.21)), 0.985);
		vec3 iris = mix(vec3(1.0, 0.72, 0.25), vec3(0.02), smoothstep(0.085, 0.07, r)) + smoothstep(0.03, 0.015, length(eye - vec2(0.03, 0.035)));
		skin = mix(skin, iris, open) + smoothstep(0.05, 0.0, abs(r - 0.20)) * vec3(0.10, 0.16, 0.30);
		color = mix(skin + rim * vec3(0.20, 0.65, 0.75) * 0.8, back, 1.0 - exp(-far * far * 0.0035));
	} else if (what == 2) {
		vec3 p = from + dir * far;
		vec2 lamp = lanterns(p, t);
		color = mix(back, jewel(lamp.y * 3.0 + 0.1) * 0.9 + 0.12, 0.75 * exp(-far * far * 0.006));
	}
	return color + glow;
}

// ---- The procession: every toad carries a tower, and somebody is home in all of them.

const float PACE = 0.42;
const float TRACK = -2.3;
const vec2 APART = vec2(11.5, 10.0);

vec3 on_track(vec3 p) {
	p.xz = turn(-0.42) * p.xz;
	return p;
}

/// Which toad, and the point seen from its middle, walking along x.
vec3 walker_near(vec3 p, float t, out vec2 id) {
	p = on_track(p);
	id.y = clamp(floor((-p.z - 2.8) / APART.y), 0.0, 3.0);
	p.z += 2.8 + (id.y + 0.5) * APART.y;
	float row = id.y * 4.3;
	p.x -= t * PACE * (1.0 + 0.08 * sin(id.y * 5.0)) + row;
	id.x = floor(p.x / APART.x + 0.5);
	p.x -= id.x * APART.x;
	p.y -= TRACK + 1.42;
	return p;
}

/// Distance and what it is: 1 skin, 2 eye, 3 tower, 4 roof, 5 grass.
vec2 walker(vec3 q, float t, vec2 id) {
	float far = length(q - vec3(0.0, 1.0, 0.0)) - 3.7;
	if (far > 0.8) {
		return vec2(far, 0.0);
	}
	float step_time = t * 1.05 + hash(id) * 6.0;
	q.y -= 0.05 * sin(step_time * 2.0);
	vec3 m = vec3(q.xy, abs(q.z));
	float side = q.z < 0.0 ? 0.0 : PI;
	float skin = egg(q, vec3(1.75, 0.92, 1.28));
	skin = smooth_min(skin, egg(q - vec3(1.45, 0.28, 0.0), vec3(0.95, 0.62, 1.05)), 0.35);
	skin = smooth_min(skin, length(m - vec3(1.62, 0.86, 0.60)) - 0.31, 0.18);
	vec3 fore = vec3(1.25 + 0.38 * sin(step_time + side), -1.30 + 0.22 * max(cos(step_time + side), 0.0), 1.25);
	skin = smooth_min(skin, capsule(m, vec3(0.95, -0.35, 1.0), fore, 0.19), 0.2);
	skin = smooth_min(skin, egg(m - fore - vec3(0.12, -0.02, 0.0), vec3(0.34, 0.10, 0.26)), 0.1);
	vec3 hind = vec3(-0.75 - 0.38 * sin(step_time + side), -1.30 + 0.22 * max(-cos(step_time + side), 0.0), 1.45);
	skin = smooth_min(skin, egg(m - vec3(-1.0, -0.42, 1.12), vec3(0.85, 0.52, 0.42)), 0.25);
	skin = smooth_min(skin, capsule(m, vec3(-1.45, -0.62, 1.30), hind, 0.16), 0.15);
	skin = smooth_min(skin, egg(m - hind - vec3(0.15, -0.02, 0.0), vec3(0.42, 0.10, 0.28)), 0.1);
	vec2 best = vec2(skin, 1.0);
	float eye = length(m - vec3(1.70, 0.90, 0.68)) - 0.265;
	if (eye < best.x) {
		best = vec2(eye, 2.0);
	}
	vec3 h = q - vec3(-0.35, 0.72, 0.0);
	float grass = egg(h, vec3(1.0, 0.36, 0.92));
	if (grass < best.x) {
		best = vec2(grass, 5.0);
	}
	float round = length(h.xz);
	float tower = max(round - 0.40 + 0.03 * h.y, abs(h.y - 0.95) - 0.85);
	tower = min(tower, max(round - 0.58, abs(h.y - 1.22) - 0.035));
	tower = min(tower, max(length(h.xz - vec2(-0.30, 0.18)) - 0.07, abs(h.y - 2.05) - 0.35));
	if (tower < best.x) {
		best = vec2(tower, 3.0);
	}
	float roof = max(dot(vec2(round, h.y - 2.75), vec2(0.86, 0.51)), 1.78 - h.y);
	if (roof < best.x) {
		best = vec2(roof, 4.0);
	}
	return best;
}

vec3 night(vec3 dir, float t) {
	vec3 color = mix(vec3(0.015, 0.012, 0.05), vec3(0.10, 0.04, 0.16), noise(dir.xy * 2.2 + 4.0) * noise(dir.zy * 3.1 + 9.0) * 2.0);
	color += stars(dir, 26.0, t) * 1.1 + stars(dir, 61.0, t) * 0.6;
	return color + flower(dir.xy / (abs(dir.z) + 0.6) * 0.8, t * 0.4, petals) * 0.13;
}

vec3 procession(vec3 from, vec3 dir, float t) {
	vec3 back = night(dir, t);
	if (dir.y < -0.015) {
		// They walk on nothing, and it rings.
		float ground = (TRACK - from.y) / dir.y;
		vec2 id;
		vec3 q = walker_near(from + dir * ground, t, id);
		float beat = t * 1.05 + hash(id) * 6.0;
		float rings = 0.0;
		for (int i = 0; i < 4; i++) {
			vec2 foot = vec2(i < 2 ? 1.25 : -0.75, i % 2 == 0 ? 1.3 : -1.3);
			float age = fract((beat + (i == 0 || i == 3 ? 0.0 : PI)) / TAU);
			float off = length(q.xz - foot) - age * 2.6;
			rings += exp(-off * off * 90.0) * (1.0 - age) * (1.0 - age);
		}
		vec3 low = night(vec3(dir.x, -dir.y, dir.z), t) * 0.35 + jewel(id.x * 0.23 + id.y * 0.31 + 0.2) * rings * 0.9;
		back = mix(back, low, exp(-ground * 0.035));
	}
	float far = 1.0;
	vec2 hit = vec2(1.0, 0.0);
	vec2 id = vec2(0.0);
	vec3 q = vec3(0.0);
	bool found = false;
	vec3 glow = vec3(0.0);
	for (int i = 0; i < 84; i++) {
		q = walker_near(from + dir * far, t, id);
		hit = walker(q, t, id);
		// Somebody is home.
		glow += vec3(1.0, 0.55, 0.18) * exp(-length(q - vec3(-0.35, 1.75, 0.0)) * 2.6) * 0.022;
		if (hit.x < 0.0014 * far) {
			found = true;
			break;
		}
		// No further than the edge of this toad's own ground.
		vec2 edge = APART * 0.5 - abs(q.xz);
		far += min(hit.x * 0.8, max(min(edge.x, edge.y), 0.0) + 0.45);
		if (far > 46.0) {
			break;
		}
	}
	vec3 color = back;
	if (found) {
		vec2 e = vec2(0.006 + 0.0006 * far, 0.0);
		vec3 n = normalize(vec3(walker(q + e.xyy, t, id).x, walker(q + e.yxy, t, id).x, walker(q + e.yyx, t, id).x) - hit.x);
		vec3 toward = -on_track(dir);
		float lit = 0.22 + 0.55 * max(dot(n, normalize(vec3(0.5, 0.75, 0.45))), 0.0) + 0.25 * max(dot(n, toward), 0.0);
		float rim = pow(1.0 - max(dot(n, toward), 0.0), 3.0);
		float own = id.x * 0.23 + id.y * 0.31;
		if (hit.y == 1.0) {
			vec2 tile = slice(vec2(q.x * 0.7, q.y + 0.2), 9.0) * 2.0;
			float weave = abs(sin(tile.x * 5.0 - t * 0.5) * cos(tile.y * 8.0));
			color = mix(vec3(0.07, 0.32, 0.20), jewel(own + 0.1), 0.35) * lit * 1.3 + jewel(own + tile.x * 0.15 + 0.4) * pow(0.04 / (weave + 0.04), 1.3) * 0.55;
			float smile = smoothstep(0.03, 0.015, abs(q.y - 0.16 - 0.10 * abs(q.z))) * step(1.75, q.x);
			color = mix(color, vec3(0.05, 0.02, 0.05), smile);
		} else if (hit.y == 2.0) {
			vec3 on = normalize(vec3(q.xy, abs(q.z)) - vec3(1.70, 0.90, 0.68));
			vec2 look_at = vec2(dot(on, normalize(vec3(-0.35, 0.0, 0.94))), on.y - 0.1);
			color = mix(vec3(1.0, 0.70, 0.18), vec3(0.02), smoothstep(0.30, 0.24, length(look_at * vec2(0.55, 1.5)))) * (0.5 + 0.6 * lit);
			color += pow(max(dot(n, normalize(vec3(0.3, 0.8, 0.6))), 0.0), 60.0);
		} else if (hit.y == 5.0) {
			color = vec3(0.13, 0.40, 0.14) * lit * (0.8 + 0.4 * noise(q.xz * 9.0));
		} else if (hit.y == 4.0) {
			color = mix(vec3(0.34, 0.12, 0.34), jewel(own + 0.55), 0.4) * lit * (0.75 + 0.35 * step(0.5, fract(q.y * 6.0)));
		} else {
			vec3 h = q - vec3(-0.35, 0.72, 0.0);
			float a = atan(h.z, h.x) / TAU * 7.0;
			vec2 pane = vec2((fract(a) - 0.5) * 0.36, mod(h.y, 0.72) - 0.42);
			float window = smoothstep(0.015, 0.0, max(abs(pane.x) - 0.055, abs(pane.y) - 0.10)) * step(length(h.xz), 0.45) * step(0.35, h.y);
			color = vec3(0.42, 0.38, 0.42) * lit * (0.85 + 0.25 * hash(floor(vec2(a * 3.0, h.y * 9.0))));
			color = mix(color, vec3(2.4, 1.35, 0.45), window);
		}
		color += rim * jewel(own + 0.35) * 0.45;
		color = mix(color * 1.45, back, smoothstep(24.0, 44.0, far));
	}
	return color + glow;
}

// ---- The garden: large, soft, and awake here and there.

const float SOIL = -1.55;
const float BED = 3.5;

float soil(vec2 p) {
	return SOIL + 0.16 * sin(p.x * 0.7 + 1.0) * cos(p.y * 0.55);
}

/// Distance and what it is: 1 ground, 2 stem, 3 cap, 4 eye; then the number of the plant.
vec3 garden_map(vec3 p, float t) {
	float ground = (p.y - soil(p.xz)) * 0.8;
	vec2 id = floor(p.xz / BED);
	float own = hash(id + 5.0);
	vec3 q = vec3(p.x - (id.x + 0.5) * BED - (own - 0.5) * 0.7, p.y - SOIL, p.z - (id.y + 0.5) * BED - (fract(own * 17.0) - 0.5) * 1.2);
	float high = 1.3 + 2.1 * fract(own * 31.0);
	float wide = 0.62 + 0.40 * fract(own * 53.0);
	q.x -= 0.10 * q.y * sin(t * 0.45 + own * 20.0);
	q.z -= 0.07 * q.y * cos(t * 0.38 + own * 11.0);
	float breath = 1.0 + 0.05 * sin(t * 0.9 + own * 30.0);
	float stem = max(length(q.xz) - 0.13 - 0.10 * exp(-q.y * 2.5) - 0.02 * high, q.y - high) * 0.85;
	vec3 c = q - vec3(0.0, high, 0.0);
	float dome = egg(c, vec3(wide * breath, wide * 0.62, wide * breath));
	float cap = max(dome, -(egg(c + vec3(0.0, 0.22 * wide, 0.0), vec3(wide * 0.98, wide * 0.42, wide * 0.98))));
	cap = max(cap, -c.y - 0.08);
	vec2 best = ground < stem ? vec2(ground, 1.0) : vec2(stem, 2.0);
	if (cap < best.x) {
		best = vec2(cap, 3.0);
	}
	if (own > 0.45) {
		vec3 y = q - vec3(0.0, high * 0.62, 0.15 + 0.02 * high);
		float eye = length(vec3(abs(y.x) - 0.10, y.yz)) - 0.085;
		if (eye < best.x) {
			best = vec2(eye, 4.0);
		}
	}
	return vec3(best, own);
}

vec3 dusk(vec3 dir, float t) {
	vec3 color = mix(vec3(0.30, 0.10, 0.22), vec3(0.05, 0.04, 0.18), smoothstep(-0.05, 0.7, dir.y));
	return color + flower(dir.xz / (abs(dir.y) + 0.5) * 0.8, t * 0.5, petals) * 0.30 * smoothstep(0.0, 0.5, dir.y) + stars(dir, 30.0, t) * smoothstep(0.1, 0.5, dir.y) * 0.7;
}

vec3 garden(vec3 from, vec3 dir, vec2 p, float t) {
	vec3 back = dusk(dir, t);
	float far = 0.3;
	vec3 hit = vec3(1.0, 0.0, 0.0);
	bool found = false;
	vec3 glow = vec3(0.0);
	for (int i = 0; i < 76; i++) {
		hit = garden_map(from + dir * far, t);
		if (hit.y == 3.0) {
			glow += jewel(hit.z * 2.0 + 0.05) * exp(-hit.x * 7.0) * 0.010 * exp(-far * 0.08);
		}
		if (hit.x < 0.0014 * far) {
			found = true;
			break;
		}
		far += min(hit.x * 0.72, 0.9);
		if (far > 26.0) {
			break;
		}
	}
	vec3 color = back;
	if (found) {
		vec3 at = from + dir * far;
		vec2 e = vec2(0.004 + 0.0008 * far, 0.0);
		vec3 n = normalize(vec3(garden_map(at + e.xyy, t).x, garden_map(at + e.yxy, t).x, garden_map(at + e.yyx, t).x) - hit.x);
		float lit = 0.25 + 0.5 * max(n.y, 0.0) + 0.3 * max(dot(n, -dir), 0.0);
		float rim = pow(1.0 - max(dot(n, -dir), 0.0), 3.0);
		vec2 id = floor(at.xz / BED);
		vec2 middle = (id + 0.5) * BED + vec2((hit.z - 0.5) * 0.7, (fract(hit.z * 17.0) - 0.5) * 1.2);
		vec2 round = at.xz - middle;
		if (hit.y == 1.0) {
			color = vec3(0.04, 0.13, 0.10) * lit + flower_at(at.xz * 0.30, t * 0.4, petals, 0.003 * far) * 0.30;
			color += jewel(hit.z * 2.0 + 0.05) * exp(-length(round) * 1.6) * smoothstep(1.15, 0.3, length(round)) * 0.45;
		} else if (hit.y == 2.0) {
			color = vec3(0.72, 0.62, 0.58) * lit * (0.75 + 0.25 * sin(at.y * 26.0 + 3.0 * sin(atan(round.y, round.x) * 3.0))) * 0.75;
		} else if (hit.y == 4.0) {
			// Heavy lids; they open when they feel like it.
			float awake = smoothstep(-0.55, 0.35, sin(t * 0.33 + hit.z * 40.0));
			float lid = mix(-0.9, 0.55, awake);
			color = mix(vec3(0.95, 0.92, 0.82), vec3(0.03), smoothstep(0.55, 0.45, length(n.xy - vec2(0.12 * sin(t * 0.4 + hit.z * 9.0), -0.1))));
			color = mix(color, vec3(0.55, 0.42, 0.42), step(lid, n.y)) * (0.4 + 0.7 * lit);
		} else if (n.y < -0.15) {
			float gills = 0.5 + 0.5 * sin(atan(round.y, round.x) * 44.0);
			color = (jewel(hit.z * 2.0 + 0.25) * 0.7 + 0.15) * (0.35 + 0.75 * gills);
		} else {
			vec2 spot = slice(turn(hit.z * 6.0) * round, 7.0);
			float dots = min(length(spot - vec2(0.34, 0.0)) - 0.085, min(length(round) - 0.12, length(spot - vec2(0.62, 0.10)) - 0.06));
			color = jewel(hit.z * 2.0 + 0.05 + length(round) * 0.35 - t * 0.02) * lit * 1.25;
			color = mix(color, vec3(1.0, 0.93, 0.80) * lit * 1.2, smoothstep(0.02, -0.01, dots));
		}
		color += rim * jewel(hit.z * 2.0 + 0.3) * 0.4 * step(1.5, hit.y);
		color = mix(color, back, 1.0 - exp(-far * far * 0.0062));
	}
	// Spores, in three depths, going up without hurry.
	for (int i = 0; i < 3; i++) {
		float size = 5.0 + 4.0 * float(i);
		vec2 s = p * size + vec2(from.x * 0.6 + sin(t * 0.2 + float(i)) * 0.7, -t * (0.35 - 0.07 * float(i)) + float(i) * 7.0);
		vec2 cell = floor(s);
		float own = hash(cell + float(i) * 31.0);
		vec2 at = s - cell - 0.5 - 0.3 * vec2(sin(t * 0.7 + own * 50.0), cos(t * 0.6 + own * 30.0));
		glow += jewel(own * 2.0) * step(0.80, own) * smoothstep(0.09, 0.0, length(at)) * 0.7;
	}
	return color + glow;
}

void fragment() {
	vec2 pixels = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 p = (SCREEN_UV - 0.5) * 2.0 * vec2(pixels.x / pixels.y, -1.0);
	vec3 dir = normalize(look * vec3(p * lens, -1.0));
	// The tear starts in the middle of the view and has frayed, petal-shaped edges.
	vec2 fold = slice(turn(TIME * 0.05) * p, 12.0);
	float frontier = length(p) * 0.52 + 0.20 * noise(p * 3.0 + TIME * 0.12) - fold.y * 0.35;
	float inside = cover * 2.0 - frontier;
	float shown = smoothstep(0.0, 0.32, inside);
	if (shown <= 0.0) {
		discard;
	}
	vec3 color = vec3(0.0);
	if (places[0] > 0.0) {
		color += places[0] * flower(p, TIME, petals);
	}
	if (places[1] > 0.0) {
		color += places[1] * passage(vec3(wander * 0.7, -travel), dir, TIME, FRAGCOORD.xy);
	}
	if (places[2] > 0.0) {
		color += places[2] * court(vec3(wander.x * 1.3, wander.y * 0.6, 0.0), dir, TIME);
	}
	if (places[3] > 0.0) {
		color += places[3] * warmth(dir, p, TIME);
	}
	if (places[4] > 0.0) {
		color += places[4] * net(vec3(wander.x * 0.5, 0.0, -travel * 0.62), dir, TIME, FRAGCOORD.xy);
	}
	if (places[5] > 0.0) {
		color += places[5] * deep_sea(vec3(wander.x * 1.2, 0.0, 0.0), dir, TIME);
	}
	if (places[6] > 0.0) {
		color += places[6] * procession(vec3(wander.x * 1.3, 0.0, 0.0), dir, TIME);
	}
	if (places[7] > 0.0) {
		color += places[7] * garden(vec3(wander.x * 0.6, 0.0, -travel * 0.45), dir, p, TIME);
	}
	// A calm place for the words: darker, and with less color.
	float calm = quiet * exp(-pow(length((p - vec2(0.0, -0.36)) * vec2(0.58, 1.95)), 3.0));
	color = mix(color, vec3(dot(color, vec3(0.3, 0.55, 0.15))), 0.4 * calm) * (1.0 - 0.74 * calm) * (1.0 - 0.22 * quiet);
	color = 1.0 - exp(-color * 1.35);
	color += jewel(frontier + TIME * 0.05) * smoothstep(0.30, 0.0, inside) * 0.6 * (1.0 - step(0.999, cover));
	COLOR = vec4(color, shown);
}
