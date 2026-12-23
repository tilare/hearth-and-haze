shader_type spatial;
render_mode unshaded, fog_disabled;
// A jar with a universe in it. The mesh is only the glass: every pixel looks through it.
// There are three sizes of things in there, one inside the other: a galaxy, one of its
// suns, and one of that sun's worlds. `depth` goes from the first to the last.

/// 0 the galaxy, 1 a sun with planets, 2 a small world.
uniform float depth : hint_range(0.0, 2.0) = 0.0;
/// How far everything has turned.
uniform float spun = 0.0;
uniform float brightness = 1.0;
/// Stars added by hand, and the age of the newest in seconds.
uniform int born : hint_range(0, 24) = 0;
uniform float newest = 100.0;
/// How brightly the small window shines, for whoever answers.
uniform float window_glow = 1.0;
/// The middle of what is inside, and how large it is.
uniform vec3 middle = vec3(0.0, 0.19, 0.0);
uniform float reach = 0.165;
#include "res://trips/reality.gdshaderinc"

varying vec3 local;
varying vec3 local_eye;

void vertex() {
	local = VERTEX;
	local_eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

vec3 about_y(vec3 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(c * p.x + s * p.z, p.y, c * p.z - s * p.x);
}

vec3 tilted(vec3 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(p.x, c * p.y - s * p.z, s * p.y + c * p.z);
}

/// Distance to a ball along the ray, or -1.
float ball(vec3 o, vec3 d, vec3 at, float r) {
	vec3 to = o - at;
	float b = dot(to, d);
	float h = b * b - dot(to, to) + r * r;
	return h < 0.0 ? -1.0 : -b - sqrt(h);
}

/// Light around a point, as seen along the ray.
float glow(vec3 o, vec3 d, vec3 at, float r) {
	vec3 to = at - o;
	float off = length(to - d * dot(to, d));
	return r * r / (off * off + r * r * 0.15);
}

vec3 galaxy(vec3 o, vec3 d, float dither) {
	o = about_y(tilted(o, 0.68), spun);
	d = about_y(tilted(d, 0.68), spun);
	float b = dot(o, d);
	float h = b * b - dot(o, o) + 1.0;
	if (h <= 0.0) {
		return vec3(0.0);
	}
	h = sqrt(h);
	float from = max(-b - h, 0.0);
	float step_size = (-b + h - from) / 22.0;
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 22; i++) {
		vec3 p = o + d * (from + step_size * (float(i) + dither));
		float r = length(p.xz);
		float arm = cos(2.0 * atan(p.z, p.x) + 5.2 * log(r + 0.06));
		float thick = mix(0.13, 0.035, smoothstep(0.0, 0.35, r));
		float layer = exp(-p.y * p.y / (thick * thick));
		float dust = trip_noise(p * 9.0) * 0.6 + trip_noise(p * 21.0) * 0.4;
		float amount = layer * smoothstep(1.0, 0.35, r) * mix(0.10, 1.0, smoothstep(-0.1, 1.0, arm)) * smoothstep(0.25, 0.75, dust) * 1.9;
		vec3 color = mix(vec3(0.85, 0.35, 0.75), vec3(0.22, 0.52, 1.0), smoothstep(0.18, 0.65, r + 0.25 * (dust - 0.5)));
		sum += color * amount * step_size * 2.6;
		sum += vec3(1.0, 0.72, 0.42) * exp(-dot(p, p) * 60.0) * step_size * 6.5;
	}
	// Grains of light in the plane of the disc.
	float away = -o.y / d.y;
	if (away > 0.0) {
		vec3 p = o + d * away;
		float r = length(p.xz);
		float grain = trip_stars(normalize(vec3(p.x, 0.6, p.z)), 60.0, 0.86, TIME);
		sum += vec3(0.9, 0.93, 1.0) * grain * smoothstep(1.0, 0.3, r) * 0.9;
	}
	for (int i = 0; i < born; i++) {
		float n = float(i);
		float r = 0.26 + 0.62 * fract(n * 0.618 + 0.31);
		float a = n * 2.4 + 0.7;
		vec3 at = vec3(cos(a) * r, 0.05 * sin(n * 5.1), sin(a) * r);
		float age = i == born - 1 ? newest : 100.0;
		float flare = 1.0 + 7.0 * exp(-age * 1.3);
		float twinkle = 0.85 + 0.15 * sin(TIME * 1.3 + n * 4.0);
		sum += trip_palette(n * 0.23 + 0.05) * min(glow(o, d, at, 0.0085 * sqrt(flare)), 6.0) * twinkle * smoothstep(0.0, 0.25, age);
	}
	return sum;
}

vec3 planets(vec3 o, vec3 d) {
	o = about_y(tilted(o, 0.34), spun * 0.4);
	d = about_y(tilted(d, 0.34), spun * 0.4);
	vec3 color = vec3(1.0, 0.70, 0.34) * min(glow(o, d, vec3(0.0), 0.085), 3.0) * 0.55;
	float nearest = ball(o, d, vec3(0.0), 0.12);
	if (nearest > 0.0) {
		vec3 p = o + d * nearest;
		color = mix(vec3(1.0, 0.52, 0.16), vec3(1.0, 0.92, 0.62), trip_noise(p * 24.0 + TIME * 0.3)) * 1.15;
	} else {
		nearest = 100.0;
	}
	float flat_away = -o.y / d.y;
	vec2 on_plane = (o + d * flat_away).xz;
	for (int i = 0; i < 6; i++) {
		float n = float(i);
		float orbit = 0.24 + 0.135 * n;
		if (flat_away > 0.0 && flat_away < nearest) {
			color += vec3(0.35, 0.40, 0.75) * smoothstep(0.006, 0.0, abs(length(on_plane) - orbit)) * 0.22;
		}
		float a = n * 2.1 + TIME * 0.32 / (0.4 + n * 0.55);
		vec3 at = vec3(cos(a) * orbit, 0.0, sin(a) * orbit);
		float r = 0.030 + 0.030 * fract(n * 0.73 + 0.2);
		float hit = ball(o, d, at, r);
		if (hit > 0.0 && hit < nearest) {
			nearest = hit;
			vec3 p = o + d * hit;
			vec3 normal = (p - at) / r;
			vec3 paint = trip_palette(n * 0.29 + 0.12 + 0.10 * floor(normal.y * 3.0 + 0.4 * trip_noise(normal * 4.0)));
			color = paint * (0.07 + 1.1 * max(dot(normal, normalize(-at)), 0.0));
		}
	}
	return color;
}

/// The tower on the small world: distance and what it is made of.
vec2 tower(vec3 p) {
	p.y -= 0.50;
	float r = length(p.xz);
	float wall = max(r - 0.075 - 0.012 * smoothstep(0.1, -0.05, p.y), abs(p.y - 0.12) - 0.16);
	float roof = max(dot(vec2(r, p.y - 0.47), normalize(vec2(0.20, 0.115))), 0.27 - p.y);
	float balcony = max(length(p.xz - vec2(0.0, 0.09)) - 0.055, abs(p.y - 0.13) - 0.010);
	vec2 best = vec2(wall, 1.0);
	best = roof < best.x ? vec2(roof, 2.0) : best;
	return balcony < best.x ? vec2(balcony, 3.0) : best;
}

vec3 world(vec3 o, vec3 d) {
	// It stays upright, so that the tower does.
	o = about_y(tilted(o - vec3(0.0, -0.20, 0.0), 0.12), spun * 0.5);
	d = about_y(tilted(d, 0.12), spun * 0.5);
	vec3 sun = normalize(vec3(0.75, 0.55, 0.45));
	float near = ball(o, d, vec3(0.0), 0.52);
	vec3 to = -o;
	float off = length(to - d * dot(to, d));
	vec3 color = vec3(0.25, 0.55, 1.0) * smoothstep(0.66, 0.52, off) * 0.35;
	if (near > 0.0) {
		vec3 n = (o + d * near) / 0.52;
		float land = trip_noise(n * 2.6 + 3.0) * 0.65 + trip_noise(n * 6.5) * 0.35 + 0.30 * smoothstep(0.75, 1.0, n.y);
		vec3 ground = mix(vec3(0.16, 0.36, 0.20), vec3(0.42, 0.44, 0.22), smoothstep(0.55, 0.75, land));
		ground = mix(vec3(0.05, 0.17, 0.42), ground, smoothstep(0.48, 0.50, land));
		float cloud = smoothstep(0.58, 0.72, trip_noise(n * vec3(3.0, 6.0, 3.0) + vec3(TIME * 0.05, 0.0, 0.0)));
		float day = max(dot(n, sun), 0.0);
		color = mix(ground, vec3(0.9, 0.93, 1.0), cloud * 0.75) * (0.10 + 1.05 * day);
		color += vec3(0.25, 0.55, 1.0) * pow(1.0 - max(-dot(n, d), 0.0), 3.0) * 0.5;
	}
	// Only rays that come close to the tower look for it.
	vec3 there = vec3(0.0, 0.68, 0.0) - o;
	if (length(there - d * dot(there, d)) < 0.34) {
		float away = max(dot(there, d) - 0.4, 0.0);
		for (int i = 0; i < 44; i++) {
			vec3 p = o + d * away;
			vec2 found = tower(p);
			if (found.x < 0.0015) {
				if (near < 0.0 || away < near) {
					vec2 e = vec2(0.002, 0.0);
					vec3 n = normalize(vec3(tower(p + e.xyy).x, tower(p + e.yxy).x, tower(p + e.yyx).x) - found.x);
					vec3 paint = found.y < 1.5 ? vec3(0.50, 0.46, 0.52) : found.y < 2.5 ? vec3(0.36, 0.16, 0.44) : vec3(0.40, 0.25, 0.16);
					color = paint * (0.16 + 1.0 * max(dot(n, sun), 0.0));
					// A door to the balcony with a light behind it.
					vec2 door = vec2(p.x, p.y - 0.675);
					if (p.z > 0.0 && found.y < 1.5 && abs(door.x) < 0.026 && abs(door.y) < 0.034) {
						color = vec3(1.0, 0.72, 0.32) * 1.25 * window_glow;
					}
				}
				break;
			}
			away += found.x * 0.8;
			if (away > 5.0) {
				break;
			}
		}
	}
	color += vec3(1.0, 0.65, 0.3) * min(glow(o, d, vec3(0.0, 0.675, 0.10), 0.010), 1.0) * 0.5 * window_glow;
	return color;
}

/// How large a level is drawn, and how much of it there is, while `depth` passes it.
float zoom(float level) {
	return exp2((depth - level) * 2.4);
}

float share(float level) {
	return smoothstep(0.0, 1.0, 1.0 - abs(depth - level));
}

void fragment() {
	vec3 into = normalize(local - local_eye);
	vec3 normal = normalize((inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float facing = clamp(-dot(into, normal), 0.0, 1.0);
	vec3 d = normalize(refract(into, normal, 0.985));
	vec3 o = (local - middle) / reach;
	vec3 night = mix(vec3(0.012, 0.010, 0.035), vec3(0.045, 0.020, 0.085), trip_noise(d * 2.0 + spun * 0.1));
	vec3 color = night;
	vec3 behind = about_y(d, spun * 0.15);
	color += vec3(0.85, 0.90, 1.0) * trip_stars(behind, 40.0, 0.975, TIME) * 0.9;
	float dither = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (share(0.0) > 0.0) {
		color += galaxy(o / zoom(0.0), d, dither) * share(0.0);
	}
	if (share(1.0) > 0.0) {
		color += planets(o / zoom(1.0), d) * share(1.0);
	}
	if (share(2.0) > 0.0) {
		color = mix(color, color * 0.2, share(2.0) * 0.5) + world(o / zoom(2.0), d) * share(2.0);
	}
	color *= brightness;
	// The glass: a pale edge, and a window reflected in it.
	color += vec3(0.55, 0.62, 0.95) * pow(1.0 - facing, 2.6) * 0.42;
	vec3 seen = normalize(NORMAL);
	vec2 pane = vec2(seen.x + 0.46, seen.y - 0.38);
	color += vec3(1.0, 0.96, 0.9) * 0.20 * smoothstep(0.085, 0.075, abs(pane.x)) * smoothstep(0.16, 0.14, abs(pane.y)) * step(0.012, abs(pane.x)) * step(0.012, abs(pane.y));
	ALBEDO = color;
}
