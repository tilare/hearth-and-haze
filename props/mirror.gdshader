shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;
// The glass of the mirror: the picture turned around, old silver, and what trips do to it.

uniform sampler2D picture : filter_linear, repeat_disable;
/// Cut into facets that each look somewhere else.
uniform float facets = 0.0;
/// Rings that run outward with the music.
uniform float rings = 0.0;
uniform float wobble = 0.0;
uniform vec3 silver : source_color = vec3(0.93, 0.95, 0.94);
#include "res://trips/reality.gdshaderinc"

const vec2 SIZE = vec2(0.80, 1.74);

/// Slanted triangles. Returns the middle of the one at p, and how far its nearest edge is.
vec3 facet(vec2 p, float cell) {
	p /= cell;
	vec2 slanted = vec2(p.x + p.y * 0.577, p.y * 1.155);
	vec2 whole = floor(slanted);
	vec2 part = slanted - whole;
	float upper = step(1.0, part.x + part.y);
	vec2 middle = whole + mix(vec2(0.333), vec2(0.667), upper);
	vec3 sides = mix(vec3(part, 1.0 - part.x - part.y), vec3(1.0 - part, part.x + part.y - 1.0), upper);
	vec2 back = vec2(middle.x - middle.y * 0.5, middle.y * 0.866);
	return vec3(back * cell, min(sides.x, min(sides.y, sides.z)));
}

void fragment() {
	vec2 place = (UV - 0.5) * SIZE;
	vec2 shift = vec2(0.0);
	vec3 tint = silver;
	vec3 light = vec3(0.0);
	shift += wobble * 0.010 * vec2(sin(UV.y * 9.0 + TIME * 0.9), cos(UV.x * 7.0 + TIME * 0.7));
	if (facets > 0.0) {
		vec3 cut = facet(place + 0.02 * vec2(sin(TIME * 0.11), cos(TIME * 0.13)), 0.36);
		float seed = trip_hash(vec3(floor(cut.xy * 40.0), 3.0));
		vec2 lean = vec2(cos(seed * TAU + TIME * 0.23), sin(seed * TAU + TIME * 0.19));
		shift += lean * facets * 0.11;
		// Every facet also magnifies a little.
		shift += (cut.xy - place) * facets * 0.35;
		tint *= mix(vec3(1.0), trip_palette(seed + TIME * 0.04) * 1.45, facets * 0.42);
		light += trip_palette(seed * 0.7 + TIME * 0.05) * smoothstep(0.022, 0.0, cut.z) * facets * 0.38;
	}
	if (rings > 0.0) {
		float far = length(place - vec2(0.0, 0.32));
		vec4 each = vec4(ripple_0.w, ripple_1.w, ripple_2.w, ripple_3.w);
		vec4 at = vec4(ripple_0.z, ripple_1.z, ripple_2.z, ripple_3.z) * 0.42;
		for (int i = 0; i < 4; i++) {
			float off = far - at[i];
			float band = smoothstep(0.075, 0.0, abs(off)) * each[i] * rings;
			shift += normalize(place - vec2(0.0, 0.3201)) * band * 0.022 * sign(off);
			light += trip_palette(at[i] + 0.2) * band * 0.16;
		}
	}
	vec2 uv = vec2(1.0 - UV.x, UV.y) + vec2(-shift.x, -shift.y) / SIZE;
	uv = 1.0 - abs(1.0 - abs(uv));
	vec3 seen = textureLod(picture, uv, 0.0).rgb * tint;
	// Old silver: darker toward the frame, with a few blind spots near the edge.
	vec2 rim = SIZE * 0.5 - abs(place);
	float edge = min(rim.x, rim.y);
	float spots = smoothstep(0.55, 0.75, trip_noise(vec3(place * 26.0, 2.0))) * smoothstep(0.10, 0.0, edge);
	float bevel = smoothstep(0.018, 0.014, edge);
	seen *= mix(0.62, 1.0, smoothstep(0.0, 0.085, edge)) * (1.0 - 0.55 * spots);
	seen = mix(seen, textureLod(picture, uv + vec2(0.02, -0.01), 0.0).rgb * 1.12 + 0.012, bevel);
	ALBEDO = vec3(0.0);
	EMISSION = seen + light;
	ROUGHNESS = 1.0;
}
