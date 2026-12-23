shader_type canvas_item;
// Letters that gather out of smoke, and go back to it.

uniform float shown : hint_range(0.0, 1.0) = 1.0;
/// How far the letters have drifted off.
uniform float gone : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	float loose = gone * gone;
	VERTEX.y -= loose * (70.0 + 45.0 * sin(VERTEX.x * 0.013 + 1.0));
	VERTEX.x += loose * 30.0 * sin(VERTEX.x * 0.021);
}

void fragment() {
	vec2 p = SCREEN_UV / SCREEN_PIXEL_SIZE / 1080.0 * vec2(1.0, 1.0);
	p.y += TIME * 0.02 + gone * 0.2;
	float cloud = noise(p * 26.0) * 0.55 + noise(p * 61.0) * 0.3 + noise(p * 140.0) * 0.15;
	float there = shown * (1.0 - gone);
	COLOR.a *= smoothstep(1.0 - there * 1.25, 1.25 - there * 1.25, cloud);
}
