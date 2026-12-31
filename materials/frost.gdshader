shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// Frost on the glass: ferns that grow in from the frame, and a thin white film that follows them.

uniform float frost : hint_range(0.0, 1.0) = 0.0;
/// The window goes along with its wall on Star Tincture.
global uniform float trip_cosmos;
uniform vec2 size = vec2(1.5, 1.7);
/// Drawn by dev/props36/tops.py. Red when a place freezes, green how thick the ice is there, blue when the film comes.
uniform sampler2D ferns : filter_linear_mipmap_anisotropic, repeat_disable;

void fragment() {
	vec3 map = texture(ferns, UV).rgb;
	vec2 pixel = 1.0 / vec2(textureSize(ferns, 0));
	float right = texture(ferns, UV + vec2(pixel.x, 0.0)).g;
	float below = texture(ferns, UV + vec2(0.0, pixel.y)).g;
	float start = map.r * 1.45;
	float grown = smoothstep(start, start + 0.07, frost) * step(map.r, 0.99);
	float ice = map.g * grown;
	float film = smoothstep(map.b * 0.95 + 0.04, map.b * 0.95 + 0.30, frost * 1.1);
	ALBEDO = mix(vec3(0.66, 0.77, 0.92), vec3(0.95, 0.98, 1.0), ice);
	ALPHA = clamp(film * 0.46 + ice * 0.72, 0.0, 0.96);
	ALPHA *= 1.0 - smoothstep(0.3, 0.6, trip_cosmos);
	ROUGHNESS = 0.35;
	NORMAL = normalize(NORMAL + vec3(map.g - right, below - map.g, 0.0) * 0.9 * grown);
	EMISSION = vec3(0.35, 0.45, 0.65) * 0.14 * max(ice, film * 0.4);
}
