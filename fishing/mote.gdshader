shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Sparks, crystals and wisps in the water: small squares that always face the eyes, thinned out
// pixel by pixel instead of being blended, like the fins (fishing/fin.gdshader).

uniform vec4 color : source_color = vec4(1.0);
uniform float energy = 1.0;
/// 0 a soft round spot, 1 a star with six arms.
uniform float crystal = 0.0;

varying float strength;

void vertex() {
	mat4 facing = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	float turn = INSTANCE_CUSTOM.x + TIME * 0.3 * crystal;
	facing *= mat4(vec4(cos(turn), -sin(turn), 0.0, 0.0), vec4(sin(turn), cos(turn), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	facing *= mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * facing;
	strength = COLOR.a;
}

float pattern(vec2 at) {
	vec2 p = mod(floor(at), 2.0);
	vec2 q = mod(floor(at * 0.5), 2.0);
	return (abs(p.x - p.y) * 8.0 + p.y * 4.0 + abs(q.x - q.y) * 2.0 + q.y + 0.5) / 16.0;
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float far = length(at);
	float spot = 1.0 - smoothstep(0.0, 1.0, far);
	float arm = abs(sin(atan(at.y, at.x) * 3.0)) * far;
	float star = (1.0 - smoothstep(0.05, 0.16, arm)) * (1.0 - smoothstep(0.7, 1.0, far));
	if (mix(spot * spot * 1.2, star, crystal) * strength <= pattern(FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = color.rgb * energy;
}
