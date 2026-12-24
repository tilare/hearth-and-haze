shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// An old bedsheet that unrolls, stirs in the draft, and carries the lantern's picture.
// UV runs from 0 to 1 across and down the whole cloth.

uniform sampler2D picture : source_color, filter_linear, repeat_disable;
uniform vec3 cloth : source_color = vec3(0.80, 0.74, 0.66);
/// Size of the cloth and of the picture on it, and where the picture starts, in meters.
uniform vec2 cloth_size = vec2(2.6, 2.2);
uniform vec2 picture_size = vec2(2.4, 1.35);
uniform float picture_top = 0.7;
uniform float drop : hint_range(0.0, 1.0) = 0.0;
uniform float lamp : hint_range(0.0, 1.0) = 0.0;
/// How much of the page there is instead of blank light.
uniform float page : hint_range(0.0, 1.0) = 0.0;
uniform float brightness = 1.7;
uniform float wind : hint_range(0.0, 1.0) = 0.1;
/// Where the pointer is on the picture. Negative for none.
uniform vec2 cursor = vec2(-1.0);
/// The heads of whoever stands in the beam: place on the picture and radius, in meters. No radius, no head.
uniform vec3 heads[4];
#include "res://trips/reality.gdshaderinc"

varying vec2 place;

void vertex() {
	place = vec2(UV.x, UV.y) * cloth_size;
	VERTEX.y = -UV.y * cloth_size.y * drop;
	float loose = UV.y * (1.0 - UV.y * 0.55) * drop;
	VERTEX.z += loose * (0.006 + 0.05 * wind) * (sin(UV.x * 5.0 + TIME * 1.3) + 0.6 * sin(UV.x * 9.0 - TIME * 1.9 + UV.y * 4.0));
	if (trip_breathing > 0.0) {
		vec3 shift = trip_breath((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, TIME);
		VERTEX += (inverse(MODEL_MATRIX) * vec4(shift, 0.0)).xyz;
	}
}

float box(vec2 p, vec2 middle, vec2 half_size, float turn) {
	p -= middle;
	p = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * p;
	vec2 d = abs(p) - half_size;
	return max(d.x, d.y);
}

/// Four samples, so small letters do not shimmer from across the room.
vec3 look_up(vec2 uv) {
	vec2 a = dFdx(uv) * 0.25;
	vec2 b = dFdy(uv) * 0.25;
	return (texture(picture, uv + a + b).rgb + texture(picture, uv + a - b).rgb
			+ texture(picture, uv - a + b).rgb + texture(picture, uv - a - b).rgb) * 0.25;
}

/// 1 inside the shadow of a head with a pointed hat on, and the shoulders below it.
float wizard(vec2 p, vec3 head) {
	p = (p - head.xy) / head.z;
	float shape = length(p * vec2(1.0, 0.85)) - 1.0;
	float brim = box(p, vec2(0.0, -0.62), vec2(2.1, 0.13), 0.05);
	float up = -p.y - 0.62;
	float bend = 0.35 * smoothstep(1.2, 3.2, up);
	float hat = max(abs(p.x - bend * 1.4) - 1.15 * (1.0 - up / 3.3), max(-up, up - 3.3));
	float body = max(abs(p.x) - 1.1 - smoothstep(0.9, 2.2, p.y) * 1.2, 0.9 - p.y);
	return smoothstep(0.12, -0.12, min(min(shape, brim), min(hat, body)));
}

void fragment() {
	vec3 normal = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = dot(normal, VERTEX) > 0.0 ? -normal : normal;
	ROUGHNESS = 1.0;
	vec3 base = cloth;
	// Two patches and a hem.
	float stitch = 0.0;
	vec4 patches[2] = {vec4(0.42, 0.34, 0.13, 0.10), vec4(2.12, 0.42, 0.10, 0.12)};
	vec3 colors[2] = {vec3(0.42, 0.28, 0.42), vec3(0.62, 0.45, 0.24)};
	for (int i = 0; i < 2; i++) {
		float edge = box(place, patches[i].xy, patches[i].zw, 0.12 - 0.3 * float(i));
		base = mix(base, colors[i], smoothstep(0.003, -0.003, edge) * 0.8);
		stitch += smoothstep(0.006, 0.002, abs(edge + 0.014)) * step(0.0, sin((place.x + place.y) * 160.0));
	}
	stitch += smoothstep(0.006, 0.002, abs(place.x - 0.04)) + smoothstep(0.006, 0.002, abs(cloth_size.x - place.x - 0.04));
	base = mix(base, vec3(0.30, 0.22, 0.24), min(stitch, 1.0) * 0.5);

	vec2 at = vec2(place.x - (cloth_size.x - picture_size.x) * 0.5, place.y - picture_top);
	vec2 uv = at / picture_size;
	vec2 inside = smoothstep(vec2(0.0), vec2(0.006), uv) * smoothstep(vec2(1.0), vec2(0.994), uv);
	float frame = inside.x * inside.y * lamp;
	float middle = 1.0 - 0.35 * dot(uv - 0.5, uv - 0.5);
	vec3 blank = vec3(1.0, 0.82, 0.55) * 0.42 * middle * (0.94 + 0.06 * sin(uv.x * 7.0 + TIME) * sin(uv.y * 5.0 - TIME * 0.7));
	vec3 light = mix(blank, look_up(clamp(uv, 0.0, 1.0)), page);
	for (int i = 0; i < 4; i++) {
		if (heads[i].z > 0.0) {
			light *= 1.0 - 0.93 * wizard(at, heads[i]);
		}
	}
	if (cursor.x >= 0.0) {
		// The pointer is a small star, as in the sky.
		vec2 off = (uv - cursor) * picture_size;
		float star = exp(-dot(off, off) * 9000.0) * 1.6 + exp(-abs(off.x * off.y) * 160000.0 - length(off) * 75.0);
		float dark = smoothstep(0.030, 0.0, length(off)) * 0.45;
		light = light * (1.0 - dark) + vec3(1.0, 0.86, 0.5) * star;
	}
	// The dark parts of a picture should be darker than the sheet.
	ALBEDO = base * mix(1.0, 0.05, frame);
	EMISSION = light * frame * brightness;
}
