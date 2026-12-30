shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// What is in the jar besides the galaxy: a sun with its planets, and one small world. All of it is
// painted, and lit by a sun of its own. Alpha of the paint below one half glows by itself.
#include "res://trips/reality.gdshaderinc"

/// How much of it is there, while one level gives way to the next.
instance uniform float share = 1.0;
/// Where its light comes from, in the world.
instance uniform vec3 lamp = vec3(0.0);
/// Air around it, seen at the edge.
instance uniform vec3 air = vec3(0.0);
instance uniform float glow = 1.0;
/// The jar it is in: the middle, in the world, and how large the jar is.
uniform vec3 jar = vec3(0.0);
uniform float jar_size = 1.0;
uniform float brightness = 1.0;

varying vec3 place;
varying vec3 facing;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	// Nothing reaches through the glass while it grows.
	vec3 from = (place - jar) / jar_size;
	float dither = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (length(from.xz) > 0.158 || from.y > 0.19 || from.y < -0.17 || share <= dither) {
		discard;
	}
	vec3 paint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) * 2.0 : vec3(1.0);
	vec3 n = normalize(facing);
	float day = smoothstep(-0.12, 0.95, dot(n, normalize(lamp - place)));
	vec3 view = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float edge = pow(1.0 - clamp(dot(n, view), 0.0, 1.0), 2.6);
	vec3 color = paint * (mix(vec3(0.20, 0.18, 0.34), vec3(1.10, 1.02, 0.88), day));
	color += air * edge * (0.12 + 0.88 * day);
	float own = clamp(1.0 - COLOR.a * 2.0, 0.0, 1.0);
	color = mix(color, paint * 1.5 * glow, own);
	ALBEDO = color * brightness;
}
