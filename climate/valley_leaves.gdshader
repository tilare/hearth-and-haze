shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled, depth_draw_never;
// Leaves torn off the woods by a gust, larger than life so that one sees them from the tower. They show only
// where a gust is passing (foliage_gust in room/foliage.gdshaderinc, with the same numbers).
global uniform vec4 land_wind;
uniform float light = 1.0;

varying flat vec3 lot;
varying float shown;

void vertex() {
	float id = float(INSTANCE_ID) + 1.0;
	lot = fract(sin(vec3(id * 12.9898, id * 78.233, id * 37.719)) * 43758.5453);
	vec3 middle = MODEL_MATRIX[3].xyz;
	vec2 p = middle.xz - land_wind.xy;
	float front = sin(p.x * 0.052 + p.y * 0.017 + 1.7 * sin(p.y * 0.021)) * 0.5 + 0.5;
	shown = smoothstep(0.25, 0.75, front) * COLOR.a;
	float time = TIME * (2.0 + 2.0 * lot.x) + lot.y * 40.0;
	vec3 toward = normalize(CAMERA_POSITION_WORLD - middle);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), toward));
	vec3 up = cross(toward, right);
	vec2 q = mat2(vec2(cos(time), sin(time)), vec2(-sin(time), cos(time))) * (VERTEX.xy * vec2(0.30 + 0.70 * abs(sin(time * 0.8)), 1.0));
	float size = (0.24 + 0.22 * lot.z) * smoothstep(0.0, 0.3, shown);
	VERTEX = middle + (right * q.x + up * q.y) * size + vec3(0.0, sin(time * 0.7), 0.0) * 0.4;
	NORMAL = vec3(0.0, 1.0, 0.0);
	MODELVIEW_MATRIX = VIEW_MATRIX;
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (abs(p.x) > 0.62 * (1.0 - p.y * p.y)) {
		discard;
	}
	ALBEDO = mix(mix(vec3(0.72, 0.36, 0.09), vec3(0.78, 0.55, 0.13), lot.x), vec3(0.55, 0.15, 0.08), step(0.72, lot.y));
	ROUGHNESS = 1.0;
}
