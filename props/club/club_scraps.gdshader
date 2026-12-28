shader_type spatial;
render_mode cull_disabled, shadows_disabled, diffuse_lambert_wrap;
// Confetti out of the cannon: flies, tumbles, sails down and lies there.
#include "res://props/club/club_paper.gdshaderinc"
varying vec3 paint;

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 dir = thrown(id);
	float far = mix(0.18, 1.55, pow(luck(id, 3.0), 0.8));
	float sinks = mix(0.085, 0.17, luck(id, 4.0));
	float lands = landing(dir, far, sinks);
	float t = min(seconds, lands);
	float one = luck(id, 5.0);
	float two = luck(id, 6.0);
	vec3 place = flight(dir, far, sinks, t);
	// It sails from side to side, and still does a little as it touches down.
	float free = smoothstep(0.3, 1.6, t);
	place += vec3(sin(t * (1.6 + two) + one * 6.28), 0.0, cos(t * (1.4 + one) + two * 6.28)) * 0.030 * free;
	place.y = max(place.y, ground_at(place.xz)) + 0.0015 * two;
	float rests = smoothstep(lands - 0.25, lands, seconds);
	float a = t * (4.0 + 6.0 * one) + one * 6.28;
	float b = t * (2.0 + 4.0 * two) + two * 6.28;
	a = mix(a, floor(a / 3.14159) * 3.14159 + 0.12 * (one - 0.5), rests);
	mat3 turn = mat3(vec3(cos(b), 0.0, -sin(b)), vec3(0.0, 1.0, 0.0), vec3(sin(b), 0.0, cos(b))) * mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(a), sin(a)), vec3(0.0, -sin(a), cos(a)));
	float gone = smoothstep(lasts - 1.0 - 14.0 * luck(id, 7.0), lasts - 14.0 * luck(id, 7.0), seconds);
	VERTEX = place + turn * VERTEX * mix(0.8, 1.25, two) * (1.0 - gone);
	NORMAL = turn * NORMAL;
	paint = mix(vec3(1.0), hue(luck(id, 8.0)), 0.78);
}

void fragment() {
	ALBEDO = paint * 0.8;
	EMISSION = paint * 0.11;
	ROUGHNESS = 0.7;
}
