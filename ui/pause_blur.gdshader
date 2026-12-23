shader_type canvas_item;
// The room behind the menu, out of focus and a little darker toward the edges.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur : hint_range(0.0, 5.0) = 2.6;
uniform vec3 tint : source_color = vec3(0.10, 0.05, 0.14);

void fragment() {
	vec3 room = vec3(0.0);
	vec2 step_size = SCREEN_PIXEL_SIZE * exp2(blur) * 0.7;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			room += textureLod(screen, SCREEN_UV + vec2(float(x), float(y)) * step_size, blur).rgb;
		}
	}
	float edge = length(UV - 0.5);
	COLOR = vec4(mix(room / 9.0, tint, 0.42 + edge * 0.45), 1.0);
}
