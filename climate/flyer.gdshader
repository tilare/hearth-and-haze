shader_type spatial;
render_mode cull_disabled;
// Something large in the distance. It flies along -Z. Wings are whatever reaches out
// along X, a tail or cloth whatever trails along +Z.

uniform vec3 tint : source_color = vec3(0.3);
uniform vec3 emission : source_color = vec3(0.0);
/// A little light of its own, or it would vanish against the night.
uniform float own_light = 0.05;
/// How far the wings go up and down, and where they are in it.
uniform float flap = 0.0;
uniform float beat = 0.0;
uniform float shoulder = 0.8;
/// How much the tail swings, or the cloth flutters.
uniform float trail = 0.0;
uniform float trail_from = 0.0;
uniform float trail_length = 4.0;
/// How much sunlight comes through thin skin or cloth.
uniform float see_through = 0.0;

void vertex() {
	float out_there = max(abs(VERTEX.x) - shoulder, 0.0);
	float side = sign(VERTEX.x);
	// The tips follow a little later than the shoulders.
	float angle = flap * sin(beat - out_there * 0.11) - flap * 0.10;
	float tip = max(out_there - 5.0, 0.0);
	VERTEX.y += out_there * sin(angle) + tip * flap * 0.35 * sin(beat - 1.3);
	VERTEX.x = side * (min(abs(VERTEX.x), shoulder) + out_there * cos(angle));
	VERTEX.y -= flap * 0.35 * sin(beat) * step(0.001, flap);
	// The light has to turn with the wings.
	float turned = side * angle * smoothstep(0.0, 0.6, out_there);
	NORMAL.xy = mat2(vec2(cos(turned), sin(turned)), vec2(-sin(turned), cos(turned))) * NORMAL.xy;
	float behind = max(VERTEX.z - trail_from, 0.0) / trail_length;
	VERTEX.x += trail * behind * behind * sin(TIME * 2.1 - behind * 3.0);
	VERTEX.y += trail * behind * 0.6 * sin(TIME * 2.9 - behind * 4.0);
}

void fragment() {
	// Painted shadows and spots, as on everything else: gray leaves the color as it is.
	vec3 paint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) * 2.0 : vec3(1.0);
	ALBEDO = tint * paint;
	ROUGHNESS = 0.8;
	EMISSION = emission + tint * paint * own_light;
	BACKLIGHT = tint * paint * see_through;
}
