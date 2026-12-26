shader_type spatial;
// The skin of a fish. Its colors are painted into the mesh; COLOR.a says more: .5 is plain skin, less
// shines by itself, more is wet and glossy like an eye. Scales are drawn here, since they are too fine to model.
#include "res://fishing/fish.gdshaderinc"

uniform float roughness = 0.38;
/// Colors that appear when it is seen from the side.
uniform vec3 sheen : source_color = vec3(0.35, 0.55, 0.6);
uniform float sheen_strength = 0.5;
uniform float glow_energy = 0.0;
/// Size in meters, 0 for none. They begin behind the head and end at the tail.
uniform float scale_size = 0.0;
uniform float scale_depth = 0.5;
uniform vec2 scales_between = vec2(-0.05, 0.1);

varying vec3 rest;
varying vec3 rest_normal;
varying float spine;

void vertex() {
	rest = VERTEX;
	rest_normal = NORMAL;
	// The one that swells has spines in place of light.
	spine = swelling > 0.0 ? clamp((0.5 - COLOR.a) * 2.5, 0.0, 1.0) : 0.0;
	swim(VERTEX, NORMAL, spine);
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0)) * 2.0;
	float shines = swelling > 0.0 ? 0.0 : clamp((0.5 - COLOR.a) * 2.5, 0.0, 1.0);
	float wet = clamp((COLOR.a - 0.5) * 3.0, 0.0, 1.0);
	vec3 skin = albedo * paint;
	float rough = roughness;
	if (scale_size > 0.0) {
		// Rows of round scales, each lying over the next one toward the tail.
		vec2 at = vec2(rest.z, rest.y * 1.15) / scale_size;
		float where = smoothstep(scales_between.x, scales_between.x + 0.03, rest.z) * (1.0 - smoothstep(scales_between.y - 0.03, scales_between.y, rest.z));
		where *= smoothstep(0.25, 0.6, abs(rest_normal.x)) * (1.0 - wet) * (1.0 - smoothstep(0.35, 0.9, fwidth(at.x) + fwidth(at.y)));
		// Rows stand half a scale apart. The one furthest ahead lies on top; it is round toward the tail.
		vec2 off = vec2(0.0);
		for (int i = 0; i < 3; i++) {
			float row = floor(at.x * 2.0) - 2.0 + float(i);
			vec2 d = vec2(at.x - row * 0.5, fract(at.y + mod(row, 2.0) * 0.5) - 0.5);
			float r = length(vec2(d.x * 0.62, d.y));
			if (r < 0.62) {
				off = vec2(r, d.y);
				break;
			}
		}
		float edge = smoothstep(0.42, 0.61, off.x);
		skin *= 1.0 + where * scale_depth * (0.16 - edge * 0.55);
		rough = mix(rough, rough * 0.7, where * (1.0 - edge));
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, off.y * 0.55, (off.x - 0.3) * 0.5, 0.0)).xyz / length(MODEL_MATRIX[0].xyz) * where * scale_depth);
	}
	float edge_on = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = skin + sheen * edge_on * sheen_strength * (1.0 - wet);
	ROUGHNESS = mix(rough, 0.05, wet);
	SPECULAR = mix(0.5, 0.7, wet);
	// The water holds some light of its own, or whoever comes to the glass is a shadow.
	EMISSION = skin * 0.07 * (1.0 - wet) + skin * shines * glow * glow_energy;
}
