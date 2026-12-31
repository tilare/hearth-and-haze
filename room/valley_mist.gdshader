shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Mist lying in the valley, in a few flat layers.

uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 color : source_color = vec3(0.8);
uniform float drift = 0.0;
global uniform sampler2D land_shadow : filter_linear, repeat_disable;
/// Half the width of the land the map covers, as in room/land.gdshaderinc.
const float LAND_HALF = 420.0;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at = place.xz * 0.0016 + place.y * 0.031;
	float a = texture(noise, at + vec2(drift, drift * 0.3)).r;
	float b = texture(noise, at * 2.3 - vec2(drift * 0.7, 0.0)).r;
	float shape = smoothstep(0.42, 0.78, a * 0.65 + b * 0.35);
	float far = length(place.xz);
	float rim = smoothstep(60.0, 130.0, far) * smoothstep(640.0, 380.0, far);
	// It lies in the hollows and thins out where hills rise through it.
	float ground = textureLod(land_shadow, place.xz / (2.0 * LAND_HALF) + 0.5, 0.0).g - 70.0;
	rim *= smoothstep(0.3, 7.0, place.y - ground);
	ALBEDO = color;
	ALPHA = shape * rim * amount * 0.6;
}
