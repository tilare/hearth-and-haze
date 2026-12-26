shader_type spatial;
render_mode unshaded, shadows_disabled;
// The lines between star sprats, thinned out like the fins, so that the glass shows them.

uniform vec3 color : source_color = vec3(0.78, 0.80, 1.0);
instance uniform float shown = 0.0;

varying float along;

void vertex() {
	along = VERTEX.y + 0.5;
}

float pattern(vec2 at) {
	vec2 p = mod(floor(at), 2.0);
	return (abs(p.x - p.y) * 2.0 + p.y + 0.5) / 4.0;
}

void fragment() {
	float ends = smoothstep(0.12, 0.3, along) * (1.0 - smoothstep(0.7, 0.88, along));
	if (shown * ends * 0.75 <= pattern(FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = color * 0.9;
}
