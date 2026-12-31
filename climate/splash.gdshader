shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Where a drop bursts: a ring that runs out over the stone, and a few beads that jump up from it.
// One particle is both: the first half of the mesh lies flat, the second faces the eyes.

global uniform vec4 tub_dome;
uniform vec4 tint : source_color = vec4(1.0);

varying flat vec3 lot;
varying float age;
varying flat float is_bead;
varying vec3 place;

void vertex() {
	float id = float(INSTANCE_ID) + 1.0;
	lot = fract(sin(vec3(id * 12.9898, id * 78.233, id * 37.719)) * 43758.5453);
	age = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
	vec3 middle = MODEL_MATRIX[3].xyz;
	is_bead = step(0.5, UV2.x);
	vec3 p;
	if (is_bead < 0.5) {
		p = middle + vec3(VERTEX.x, 0.0, VERTEX.y) * mix(0.005, 0.022 + 0.024 * lot.x, sqrt(age));
	} else {
		// Four of them, thrown out around the drop.
		float turn = UV2.y * TAU + lot.y * TAU;
		float high = (0.035 + 0.05 * fract(lot.z + UV2.y * 3.7)) * 4.0 * age * (1.0 - age);
		vec3 center = middle + vec3(cos(turn), 0.0, sin(turn)) * 0.034 * age + vec3(0.0, high, 0.0);
		vec3 toward = normalize(CAMERA_POSITION_WORLD - center);
		vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), toward));
		p = center + (right * VERTEX.x + cross(toward, right) * VERTEX.y) * 0.0030;
	}
	place = p;
	VERTEX = p;
	MODELVIEW_MATRIX = VIEW_MATRIX;
}

void fragment() {
	if (distance(place, tub_dome.xyz) < tub_dome.w) {
		discard;
	}
	float r = length(UV * 2.0 - 1.0);
	float ring = smoothstep(0.55, 0.82, r) * smoothstep(1.0, 0.86, r) * (1.0 - age);
	float bead = smoothstep(1.0, 0.6, r) * (1.0 - age * age);
	ALBEDO = tint.rgb;
	ALPHA = tint.a * mix(ring * 0.40, bead * 0.8, is_bead);
}
