shader_type spatial;
// The little land and everybody in it, in the light of its own sun. The room's light only just
// reaches it. White paint takes the color of a coat.
#include "res://props/curiosities/little_light.gdshaderinc"
#include "res://trips/reality.gdshaderinc"

instance uniform vec3 coat : source_color = vec3(1.0);

varying vec3 local;
varying vec3 facing;

void vertex() {
	local = VERTEX;
	facing = NORMAL;
}

void fragment() {
	vec3 paint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) * 2.0 : vec3(1.0);
	float gray_paint = 1.0 - smoothstep(0.004, 0.03, max(max(abs(paint.r - paint.g), abs(paint.g - paint.b)), abs(paint.r - paint.b)));
	paint *= mix(vec3(1.0), coat, gray_paint);
	vec3 n = normalize(facing);
	paint *= 1.0 - 0.35 * wet * max(n.y, 0.0);
	float white = smoothstep(1.0 - snow * 0.75, 1.12 - snow * 0.62, n.y + 0.18 * (trip_noise(local * 260.0) - 0.5));
	paint = mix(paint, vec3(0.86, 0.90, 0.98), white * step(0.01, snow));
	ALBEDO = paint * 0.16;
	ROUGHNESS = 0.9;
	EMISSION = little_light(paint, n);
}
