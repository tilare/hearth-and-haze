shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Animals of the valley, seen from far above: sheep, cows, hens, ducks, dogs, deer. As with the villagers, the fourth
// number of the paint tells which part a point belongs to. Every kind has a material of its own that says where
// its joints are, written by dev/props36/make_beasts.py. They are life size and look along +Z.
#include "res://village/folk_ways.gdshaderinc"

/// Where the head turns, and how far down it goes to graze or peck, in radians.
uniform vec3 neck = vec3(0.0, 0.8, 0.4);
uniform float reach_down = 1.0;
/// A neck gets this much longer to reach the grass.
uniform float stretch = 1.0;
/// Where the legs begin, and how far forward and back they stand.
uniform float hip = 0.5;
uniform vec2 legs = vec2(0.35, -0.35);
uniform float swing = 0.5;
/// Hens peck fast and look up in between; sheep chew.
uniform float pecks = 0.0;
/// Ducks have no ground under them.
uniform float floats = 0.0;

instance uniform float grazing = 0.0;
instance uniform float lying = 0.0;
instance uniform float walked = 0.0;
instance uniform float stride = 0.0;
instance uniform float late = 0.0;
instance uniform float look = 0.0;

varying vec3 own_place;
varying float shine;
varying vec3 stands;

void vertex() {
	own_place = VERTEX;
	int code = int(COLOR.a / 0.88 * 24.0);
	int part = code / 3;
	shine = float(code - part * 3);
	float t = TIME + late * 31.0;
	vec3 v = VERTEX;
	mat3 all = mat3(1.0);
	float s = sin(walked);
	if (part >= 2 && part <= 5) {
		// One foreleg goes with the hind leg across from it.
		float way = part == 2 || part == 5 ? 1.0 : -1.0;
		vec3 joint = vec3(v.x, hip, part < 4 ? legs.x : legs.y);
		all = turn_x(-swing * s * way * stride);
		v = joint + all * (v - joint);
		v.y += max(cos(walked) * way, 0.0) * stride * hip * 0.14 * (1.0 - clamp(own_place.y / hip, 0.0, 1.0));
		v.y *= 1.0 - 0.72 * lying;
	} else {
		if (part == 1) {
			float bite = pecks > 0.0 ? smoothstep(0.0, 0.5, sin(t * 0.9)) * (0.75 + 0.25 * sin(t * pecks)) : 0.94 + 0.06 * sin(t * 2.3);
			float down = reach_down * grazing * bite * (1.0 - lying) + 0.05 * sin(t * 0.8) + 0.10 * s * stride * pecks * 0.1;
			all = turn_y((look + 0.25 * sin(t * 0.37) + 0.12 * sin(t * 1.1)) * (1.0 - grazing * bite)) * turn_x(down);
			float share = smoothstep(-0.02, 0.10, length(own_place - neck) - 0.02);
			v = mix(v, neck + all * (v - neck) * mix(1.0, stretch, grazing * bite), share);
		} else if (part == 6) {
			float along = clamp((neck.y - v.y) * 1.2 + 0.3, 0.0, 1.0);
			v.x += sin(t * 2.4) * smoothstep(0.1, 0.8, sin(t * 0.5)) * 0.10 * along * neck.y;
		} else if (part == 7) {
			float flap = smoothstep(0.985, 0.995, sin(t * 0.21)) * (0.5 + 0.5 * sin(t * 26.0));
			v.x += sign(v.x) * flap * 0.10;
			v.y += flap * 0.06;
		}
		v.y += 0.010 * hip * sin(t * 1.4) * step(0.3, own_place.y / hip) + abs(cos(walked)) * stride * hip * 0.04;
		v.y -= hip * 0.70 * lying;
	}
	if (floats > 0.0) {
		v = turn_x(0.035 * sin(t * 1.7)) * turn_z(0.03 * sin(t * 1.3)) * v;
		v.y += 0.012 * sin(t * 1.9);
	}
	NORMAL = normalize(all * NORMAL);
	VERTEX = with_the_land(v, MODEL_MATRIX);
	stands = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0));
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	paint *= 0.86 + 0.28 * trip_noise(own_place * 19.0);
	ROUGHNESS = shine > 0.5 ? 0.25 : 0.95;
	SPECULAR = 0.2;
	float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	paint = mix(paint, vec3(0.80, 0.84, 0.94), 0.5 * snow_cover * smoothstep(0.65, 0.95, up) * (1.0 - floats));
	ALBEDO = paint * land_light(stands + vec3(0.0, 0.4, 0.0));
}
