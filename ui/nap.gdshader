shader_type canvas_item;
// Two eyelids, meeting a little below the middle.

uniform float closed : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float bow = pow(abs(UV.x - 0.5) * 2.0, 2.0) * 0.22 * (1.0 - closed);
	float upper = mix(-0.35, 0.57, closed) + bow;
	float lower = mix(1.35, 0.57, closed) - bow;
	float soft = mix(0.16, 0.01, closed);
	float lid = max(1.0 - smoothstep(upper - soft, upper + soft, UV.y), smoothstep(lower - soft, lower + soft, UV.y));
	COLOR = vec4(0.025, 0.012, 0.03, max(lid, smoothstep(0.93, 1.0, closed)));
}
