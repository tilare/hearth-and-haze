shader_type spatial;
render_mode unshaded, fog_disabled, cull_front;
// A jar with a universe in it. This is drawn on the far side of the glass, behind the models of sun, planets
// and world (jar_things.gdshader); what shines on the near side is props/curiosities/jar_glass.gdshader.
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

/// How far the galaxy reaches toward the glass.
const float GALAXY = 1.3;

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
	float step_size = (-b + h - from) / 32.0;
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 32; i++) {
		vec3 p = o + d * (from + step_size * (float(i) + dither));
		float r = length(p.xz);
		float arm = cos(2.0 * atan(p.z, p.x) + 5.2 * log(r + 0.06));
		float thick = mix(0.13, 0.035, smoothstep(0.0, 0.35, r));
		float layer = exp(-p.y * p.y / (thick * thick));
		float dust = trip_noise(p * 9.0) * 0.6 + trip_noise(p * 21.0) * 0.4;
		float amount = layer * smoothstep(1.0, 0.35, r) * mix(0.10, 1.0, smoothstep(-0.1, 1.0, arm)) * smoothstep(0.25, 0.75, dust) * 1.9;
		vec3 color = mix(vec3(0.85, 0.35, 0.75), vec3(0.22, 0.52, 1.0), smoothstep(0.18, 0.65, r + 0.25 * (dust - 0.5)));
		// Dust lies along the inner edge of the arms, and stars are born just behind it.
		float lane = smoothstep(0.35, 0.95, cos(2.0 * atan(p.z, p.x) + 5.2 * log(r + 0.06) + 0.95)) * smoothstep(0.35, 0.6, dust) * smoothstep(0.10, 0.25, r);
		amount *= 1.0 - 0.85 * lane;
		float born_here = smoothstep(0.62, 0.80, trip_noise(p * 13.0 + 4.0)) * smoothstep(0.3, 1.0, arm) * smoothstep(0.15, 0.3, r);
		color = mix(color, vec3(1.0, 0.24, 0.42), born_here * 0.85);
		amount *= 1.0 + 1.3 * born_here;
		sum += color * amount * step_size * 2.9;
		sum += vec3(1.0, 0.72, 0.42) * exp(-dot(p, p) * 60.0) * step_size * 6.5;
	}
	// Grains of light in the plane of the disc.
	float away = -o.y / d.y;
	if (away > 0.0) {
		vec3 p = o + d * away;
		float r = length(p.xz);
		float grain = trip_stars(normalize(vec3(p.x, 0.6, p.z)), 60.0, 0.86, TIME);
		sum += vec3(0.9, 0.93, 1.0) * grain * smoothstep(1.0, 0.3, r) * 0.9;
		float along = smoothstep(-0.3, 0.9, cos(2.0 * atan(p.z, p.x) + 5.2 * log(r + 0.06)));
		sum += mix(vec3(0.6, 0.78, 1.0), vec3(1.0, 0.8, 0.6), smoothstep(0.5, 0.1, r)) * trip_stars(normalize(vec3(p.x, 0.35, p.z) + 0.01), 105.0, 0.72, TIME) * smoothstep(1.0, 0.4, r) * along * 0.8;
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

/// What shines around the sun one level further in. The sun itself is a model.
vec3 sunlight(vec3 o, vec3 d) {
	vec3 to = -o;
	float off = length(to - d * dot(to, d));
	float around = atan(to.x - d.x * dot(to, d), to.y - d.y * dot(to, d));
	float rays = 0.72 + 0.28 * trip_noise(vec3(around * 3.0, TIME * 0.12, 2.0));
	vec3 color = vec3(1.0, 0.62, 0.26) * exp(-max(off - 0.11, 0.0) * 9.0) * 0.55 * rays;
	return color + vec3(0.62, 0.28, 0.42) * exp(-off * 2.6) * 0.16;
}

/// Air around the small world, which is a model, too.
vec3 airlight(vec3 o, vec3 d) {
	vec3 to = vec3(0.0, -0.273, 0.0) - o;
	float off = length(to - d * dot(to, d));
	return vec3(0.22, 0.48, 1.0) * smoothstep(0.82, 0.53, off) * smoothstep(0.34, 0.54, off) * 0.45;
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
	vec3 d = into;
	vec3 o = (local_eye - middle) / reach;
	vec3 night = mix(vec3(0.012, 0.010, 0.035), vec3(0.045, 0.020, 0.085), trip_noise(d * 2.0 + spun * 0.1));
	vec3 color = night;
	vec3 behind = about_y(d, spun * 0.15);
	color += vec3(0.85, 0.90, 1.0) * trip_stars(behind, 40.0, 0.975, TIME) * 0.9;
	float dither = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (share(0.0) > 0.0) {
		color += galaxy(o / (zoom(0.0) * GALAXY), d, dither) * share(0.0);
	}
	if (share(1.0) > 0.0) {
		color += sunlight(o / zoom(1.0), d) * share(1.0);
	}
	if (share(2.0) > 0.0) {
		color = mix(color, color * 0.35, share(2.0) * 0.5) + airlight(o / zoom(2.0), d) * share(2.0);
	}
	color *= brightness;
	ALBEDO = color;
}
