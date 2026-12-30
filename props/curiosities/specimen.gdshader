shader_type spatial;
render_mode cull_disabled;
// Soft things in jars, which have not been told that they are specimens. Whatever hangs low sways.

/// How lively it is, from 0 to 1.
instance uniform float lively = 0.0;

void vertex() {
	float low = smoothstep(0.068, 0.018, VERTEX.y);
	float around = atan(VERTEX.x, VERTEX.z);
	float beat = TIME * mix(0.9, 1.3, 0.5) ;
	vec2 away = vec2(sin(beat + around * 2.0 + VERTEX.y * 70.0), cos(beat * 0.83 + around * 3.0 + VERTEX.y * 60.0));
	VERTEX.xz += away * low * (0.0022 + 0.0030 * lively);
	VERTEX.xz *= 1.0 - low * lively * 0.45;
	// The head breathes.
	float head = smoothstep(0.075, 0.100, VERTEX.y) * step(length(VERTEX.xz), 0.04);
	VERTEX.xz *= 1.0 + head * 0.030 * sin(TIME * 1.5);
}

void fragment() {
	vec3 paint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) * 2.0 : vec3(1.0);
	paint = pow(paint, vec3(1.25)) * 0.66;
	ALBEDO = paint;
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	ROUGHNESS = 0.28;
	SPECULAR = 0.6;
	EMISSION = paint * (0.05 + 0.16 * edge);
}
