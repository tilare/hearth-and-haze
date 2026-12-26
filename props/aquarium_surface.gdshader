shader_type spatial;
render_mode cull_back, depth_draw_never;
// The water of the aquarium as seen through the opening at the top, where no glass is in front of it.
#include "res://trips/reality.gdshaderinc"
#include "res://props/aquarium_water.gdshaderinc"

varying vec3 local;
varying vec3 local_eye;

void vertex() {
	VERTEX.y = surface_height(VERTEX.xz);
	local = VERTEX;
	local_eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	vec3 way = local - local_eye;
	ALBEDO = vec3(0.0);
	EMISSION = look_down(local, normalize(way), length(way), SCREEN_UV, INV_PROJECTION_MATRIX, mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX));
	ROUGHNESS = 0.06;
	SPECULAR = 0.4;
}
