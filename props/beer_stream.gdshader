shader_type spatial;
render_mode depth_draw_opaque;
// Falling beer: a thin wobbling column with lighter glints running down it.

uniform vec3 beer : source_color = vec3(0.90, 0.56, 0.12);
uniform vec3 glint : source_color = vec3(1.0, 0.86, 0.52);

varying float height;

void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	float below = 0.5 - VERTEX.y;
	VERTEX.x += sin(height * 55.0 + TIME * 26.0) * 0.0016 * below;
	VERTEX.z += cos(height * 47.0 + TIME * 31.0) * 0.0014 * below;
	VERTEX.xz *= 1.0 + 0.22 * sin(height * 90.0 + TIME * 38.0) * below;
}

void fragment() {
	float band = step(0.55, sin(height * 120.0 + TIME * 44.0 + UV.x * 9.0));
	ALBEDO = mix(beer, glint, band * 0.7);
	EMISSION = ALBEDO * 0.18;
	ROUGHNESS = 0.2;
}
