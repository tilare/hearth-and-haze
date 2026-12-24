shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
// The far side of the glass, where the sky of the little land is. The near side stays clear.
#include "res://props/curiosities/little_light.gdshaderinc"
#include "res://trips/reality.gdshaderinc"

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float up = clamp((local.y - 0.055) / 0.29, 0.0, 1.0);
	vec3 color = little_sky(up);
	vec3 dir = normalize(local - vec3(0.0, 0.05, 0.0));
	float stars = trip_stars(dir, 26.0, 0.90, TIME) * (1.0 - day) * (1.0 - gray) * smoothstep(0.05, 0.3, up);
	color += vec3(0.85, 0.90, 1.0) * stars * 0.9;
	// A glow around the sun.
	float near = max(dot(dir, normalize(sun)), 0.0);
	color += mix(vec3(0.22, 0.20, 0.12) * day, vec3(0.75, 0.30, 0.08), dusk) * pow(near, 7.0) * (1.0 - gray);
	ALBEDO = color;
	ALPHA = mix(0.90, 0.55, smoothstep(0.7, 1.0, up));
}
