shader_type canvas_item;
// Turns a colored picture into a quick drawing: lines where something ends or changes, and
// strokes across whatever is dark. `drawn` goes from nothing to all of it, line by line.

uniform float drawn : hint_range(0.0, 1.0) = 1.0;
/// Whatever is not known is only an outline.
uniform bool known = true;
uniform vec4 ink : source_color = vec4(0.17, 0.10, 0.15, 1.0);
/// Width of a line, in pixels of the picture at its largest.
uniform float width = 2.2;
uniform float strokes = 11.0;

/// So that not every speck becomes a line.
const float BLUR = 1.6;

varying vec2 place;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

/// Lightness and cover.
vec2 seen(vec4 c) {
	return vec2(mix(1.0, dot(c.rgb, vec3(0.30, 0.59, 0.11)), c.a), c.a);
}

void vertex() {
	place = VERTEX;
}

void fragment() {
	// A hand is never quite steady.
	vec2 shaky = UV + (vec2(noise(place * 0.035), noise(place * 0.035 + 40.0)) - 0.5) * 0.012;
	vec2 reach = fwidth(UV) * width;
	vec2 left = seen(textureLod(TEXTURE, shaky - vec2(reach.x, 0.0), BLUR));
	vec2 right = seen(textureLod(TEXTURE, shaky + vec2(reach.x, 0.0), BLUR));
	vec2 up = seen(textureLod(TEXTURE, shaky - vec2(0.0, reach.y), BLUR));
	vec2 down = seen(textureLod(TEXTURE, shaky + vec2(0.0, reach.y), BLUR));
	vec2 here = seen(textureLod(TEXTURE, shaky, BLUR));
	float outline = smoothstep(0.25, 0.65, length(vec2(right.y - left.y, down.y - up.y)));
	float line = outline;
	if (known) {
		line = max(line, smoothstep(0.10, 0.26, length(vec2(right.x - left.x, down.x - up.x))) * 0.9);
		float bend = noise(place * 0.02) * 7.0;
		float one = abs(fract((place.x + place.y + bend) / strokes) - 0.5) * 2.0;
		float other = abs(fract((place.x - place.y * 0.8 + bend) / strokes) - 0.5) * 2.0;
		line = max(line, smoothstep(0.62, 0.85, one) * smoothstep(0.42, 0.26, here.x) * step(0.5, here.y) * 0.62);
		line = max(line, smoothstep(0.62, 0.85, other) * smoothstep(0.24, 0.12, here.x) * step(0.5, here.y) * 0.62);
	}
	float order = UV.y * 0.55 + noise(UV * 5.0) * 0.3 + noise(UV * 14.0) * 0.15;
	line *= smoothstep(order - 0.03, order + 0.03, drawn * 1.1 - 0.05);
	// The quill runs dry here and there.
	COLOR = vec4(ink.rgb, line * (0.78 + 0.22 * noise(place * 0.11)));
}
