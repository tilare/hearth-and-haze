shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
// Flaps a feathered bird: the further out along X, the higher the wing goes, and its tip comes last.
// The colors are painted into the mesh (dev/props36/make_valley.py), where .5 leaves the tint as it is.

uniform vec3 tint : source_color = vec3(0.30, 0.28, 0.36);

void vertex() {
	float phase = MODEL_MATRIX[3].y * 5.0;
	float flapping = smoothstep(-0.2, 0.5, sin(TIME * 0.7 + phase));
	float out_there = abs(VERTEX.x);
	float beat = sin(TIME * 8.0 + phase - out_there * 1.1);
	float slope = 0.22 + 0.72 * beat * flapping;
	// A raised wing reaches less far to the side.
	VERTEX.x /= sqrt(1.0 + 0.8 * slope * slope);
	VERTEX.y += out_there * slope / sqrt(1.0 + 0.5 * slope * slope) - 0.18 * out_there * out_there;
	VERTEX.y -= 0.035 * beat * flapping;
	NORMAL = normalize(NORMAL + vec3(-sign(VERTEX.x) * slope * NORMAL.y, 0.0, 0.0));
}

void fragment() {
	ALBEDO = tint * max(COLOR.rgb, vec3(0.0)) * 2.0;
	ROUGHNESS = 0.8;
}
