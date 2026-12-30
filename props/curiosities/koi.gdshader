shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
// A koi of ink: brush strokes that swim. It bends along its way, and can fall to ink and paint itself again.

/// How far around the jar it is, as an angle.
instance uniform float swum = 0.0;
/// 1 a fish, 0 only ink.
instance uniform float intact = 1.0;
/// Every painting has patches of its own.
instance uniform float painting = 0.0;
const float AROUND = 0.029;
const vec3 PAPER = vec3(0.93, 0.87, 0.74);
const vec3 INK = vec3(0.012, 0.011, 0.018);
const vec3 RED = vec3(0.72, 0.085, 0.030);
#include "res://trips/reality.gdshaderinc"
#include "res://props/curiosities/koi_path.gdshaderinc"

varying vec3 here;

vec3 placed(vec3 p) {
	float angle = swum + p.z / AROUND;
	vec3 at = koi_path(angle);
	vec3 ahead = normalize(koi_path(angle + 0.05) - koi_path(angle - 0.05));
	// Its back leans toward whoever stands before the shelf.
	vec3 side = normalize(cross(normalize(vec3(0.0, 1.0, 0.45)), ahead));
	vec3 up = cross(ahead, side);
	float behind = smoothstep(0.012, -0.060, p.z);
	float wave = 0.0065 * behind * sin(p.z * 95.0 + TIME * 3.4);
	return at + side * (p.x + wave) + up * p.y;
}

void vertex() {
	here = VERTEX;
	vec3 p = VERTEX;
	// Fins paddle, and veils follow the water.
	float fin = 1.0 - smoothstep(0.02, 0.46, COLOR.a);
	p.y += fin * 0.0022 * sin(TIME * 2.3 + p.z * 130.0 + sign(p.x) * 0.6);
	p.x += fin * 0.0018 * sin(TIME * 1.9 + p.z * 90.0 + p.y * 160.0);
	vec3 turned = placed(p + NORMAL * 0.001) - placed(p);
	vec3 loose = vec3(trip_noise(p * 160.0 + 3.0), trip_noise(p * 160.0 + 17.0), trip_noise(p * 160.0 + 31.0)) - 0.5;
	VERTEX = placed(p) + loose * 0.030 * (1.0 - intact) * (1.0 - intact);
	NORMAL = normalize(turned);
}

void fragment() {
	vec3 tint = max(COLOR.rgb, vec3(0.0)) * 2.0;
	float body = smoothstep(0.465, 0.49, COLOR.a);
	vec3 seed = vec3(painting * 7.31, painting * 3.17, 0.0);
	// Hairs of the brush, along the fish.
	float hairs = trip_noise(vec3(here.x * 1500.0, here.y * 1500.0, here.z * 90.0) + seed);
	float spots = trip_noise(vec3(here.x * 60.0, here.y * 70.0, here.z * 85.0) + seed) + 0.16 * (hairs - 0.5) + here.y * 9.0;
	float red = smoothstep(0.53, 0.57, spots);
	float black_at = trip_noise(vec3(here.x * 90.0, here.y * 80.0, here.z * 120.0) - seed + 40.0) + 0.22 * (hairs - 0.5) + here.y * 7.0;
	float black = smoothstep(0.66, 0.70, black_at);
	// Scales, only hinted at.
	vec2 net = vec2(here.z * 620.0, atan(here.x, here.y) * 5.0);
	float scale = smoothstep(0.55, 0.95, abs(sin(net.x + net.y)) * abs(sin(net.x - net.y)));
	vec3 paint = mix(PAPER * (0.86 + 0.18 * hairs), RED * (0.75 + 0.6 * hairs), red);
	paint = mix(paint, INK, black * (0.80 + 0.2 * hairs));
	paint *= mix(1.0, 0.80 + 0.20 * scale, body);
	// Fins are thin washes with darker rays, which end in single hairs.
	float out_ = 1.0 - clamp(COLOR.a / 0.46, 0.0, 1.0);
	vec3 wash = mix(mix(PAPER, INK, 0.30 + 0.55 * out_), RED, 0.45 * smoothstep(0.45, 0.6, trip_noise(here * 70.0 + seed)));
	paint = mix(wash * (0.6 + 0.7 * hairs), paint, body) * tint;
	float cover = mix(smoothstep(1.02, 0.35, out_ + 0.75 * (hairs - 0.35) * out_) * 0.86, 1.0, body);
	// An outline as if drawn, where the body turns away.
	float edge = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.5);
	paint = mix(paint, INK, edge * 0.75 * body);
	float fall = trip_noise(here * 230.0 + seed) * 0.7 + smoothstep(-0.06, 0.02, here.z) * 0.3;
	float left = smoothstep(fall - 0.10, fall + 0.02, intact * 1.25 - 0.12);
	paint = mix(INK, paint, smoothstep(0.55, 1.0, left));
	ALBEDO = paint;
	EMISSION = paint * 0.10;
	ROUGHNESS = 0.55;
	SPECULAR = 0.25;
	ALPHA = cover * left;
}
