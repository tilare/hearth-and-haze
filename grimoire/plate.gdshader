shader_type canvas_item;
// A picture in the Grimoire. What is not found is only its outline, in thin ink; while it is
// being written down, color spreads through it from below.

/// 0 is an outline, 1 the whole picture.
uniform float found : hint_range(0.0, 1.0) = 1.0;
uniform vec4 ink : source_color = vec4(0.35, 0.22, 0.36, 0.5);
uniform vec4 shade : source_color = vec4(0.29, 0.16, 0.1, 0.42);
/// Where its shadow falls, in parts of the picture.
uniform vec2 falls = vec2(0.006, 0.016);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
	vec4 picture = texture(TEXTURE, UV);
	float order = (1.0 - UV.y) * 0.65 + (noise(UV * 7.0) * 0.7 + noise(UV * 19.0) * 0.3) * 0.35;
	float here = smoothstep(order - 0.1, order + 0.02, found * 1.12 - 0.11);
	float shadow = textureLod(TEXTURE, UV - falls, 3.5).a * shade.a * found;
	vec4 outline = vec4(ink.rgb, ink.a * picture.a);
	// The picture lies over its shadow; both can be seen through.
	float cover = picture.a + shadow * (1.0 - picture.a);
	vec4 whole = vec4(mix(shade.rgb, picture.rgb, picture.a / max(cover, 0.001)), cover);
	COLOR = mix(outline, whole, here) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
