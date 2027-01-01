shader_type spatial;
render_mode cull_disabled;
// The wizard and everything worn, in one go: COLOR.a says which color of the outfit a place has, COLOR.rgb how
// light it is there (.5 leaves the color as it is). UV and UV2.x are the place at rest, in meters, so the grain
// stays on the cloth when it moves. Made by dev/wizard56/make.py, where IDS names the colors.

const int COLORS = 29;
uniform vec3 colors[COLORS] : source_color;
/// Roughness, metal, sheen of cloth, light of its own (below 0: this color is left out, as if nobody were there).
uniform vec4 nature[COLORS];
/// How strongly the grain shows.
uniform float marks : hint_range(0.0, 2.0) = 1.0;
/// The hat's lining reaches down onto the head. With nobody below it, that part is tucked up into the hat.
uniform bool tucked = false;
/// How much of each color turns to toad and to night, and how far the toad has come through.
uniform vec2 shares[COLORS];
uniform float toad = 0.0;
/// The arms before the player's eyes glow less than somebody in a dark mirror.
instance uniform float night_light = 1.0;
/// Breath on a trip: the outside swells by this much.
instance uniform float swell = 0.0;
/// What is sat on: its height, from where to where along Z, and how much of the sitting is done. Cloth lies flat on it.
instance uniform vec4 rests = vec4(0.0);
/// Folded legs: hip, knee, ankle and three places of the boot of each side, with how thick they are there.
/// The robe is laid over them, `lap` says how far.
uniform vec4 folded[12];
uniform float lap = 0.0;
/// Sitting with folded legs, the robe doubles back below itself behind the knees. How far that part is let into the floor.
uniform float tucks = 0.0;
/// The skin of the hands before the player's eyes, made by dev/hands/skin.py: slope (red, green) and roughness, and
/// what the color is multiplied by, 1 at .5. Only for what says with UV2.y that it has one.
uniform sampler2D skin : hint_default_black, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D skin_tint : hint_default_black, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float skin_depth : hint_range(0.0, 2.0) = 1.0;
#include "res://trips/reality.gdshaderinc"
#include "res://player/wizard/wizard_arriving.gdshaderinc"

const float MARKS_END = 5.0;
const float BRIM = 1.74;
const float HEAD = 0.16;
const vec3 TOAD = vec3(0.16, 0.22, 0.07);
const vec3 WART = vec3(0.28, 0.29, 0.10);
/// Cloth from the back of the robe that is less high above a seat than this settles on it.
const vec2 SETTLES = vec2(0.09, 0.20);
/// How far cloth and legs may be pressed into a seat, and half the width of one.
const float PRESSED = 0.13;
const float SEAT_WIDTH = 0.30;

/// What is doubled back lies this low, begins this far behind the middle at rest, and is no higher than this then.
const float TUCKED = -0.10;
const vec2 TUCKED_BEHIND = vec2(-0.035, 0.01);
const vec2 TUCKED_BELOW = vec2(0.45, 0.62);
/// How far above the legs the robe lies.
const float ABOVE_LEGS = 0.018;
/// Layer over layer: the lining and what is worn below it (their numbers among the colors), the robe, what lies on it.
const int LINING = 2;
const int DEEP = 3;
const int CREAM = 5;
const int AMBER = 6;
const int LEATHER = 13;
const int GOLD = 14;
/// About how thick a cord is.
const float CORD = 0.0055;

varying flat vec3 dye;
varying flat vec4 made_of;
varying flat vec2 share;
/// At rest: to his left, ahead plus 1, height (Blender turned them around).
varying vec3 own_place;
varying flat float has_skin;
varying vec2 skin_place;

/// Height of the folded legs at a place seen from above, falling off softly beside them.
float legs_below(vec2 place) {
	float highest = -9.0;
	for (int i = 0; i < 11; i++) {
		if (i == 5) {
			continue;
		}
		vec4 a = folded[i];
		vec4 b = folded[i + 1];
		vec2 way = b.xz - a.xz;
		float t = clamp(dot(place - a.xz, way) / max(dot(way, way), 0.0001), 0.0, 1.0);
		vec2 off = place - a.xz - way * t;
		float thick = mix(a.w, b.w, t);
		float here = mix(a.y, b.y, t) + thick - 0.36 * dot(off, off) / thick;
		// No creases where one leg lies on the other.
		float both = max(0.05 - abs(highest - here), 0.0) / 0.05;
		highest = max(highest, here) + both * both * 0.0125;
	}
	return highest;
}

void vertex() {
	int id = clamp(int(round(COLOR.a * 255.0 / 8.0)), 0, COLORS - 1);
	dye = colors[id];
	made_of = nature[id];
	share = shares[id];
	own_place = vec3(UV, UV2.x);
	has_skin = step(1.5, UV2.y);
	skin_place = CUSTOM0.xy;
	if (made_of.w < 0.0) {
		// All of it in one point below the robe, so nothing is drawn.
		VERTEX = vec3(0.0, 0.8, 0.0);
	}
	if (tucked && VERTEX.y > 1.5 && VERTEX.y < BRIM && length(VERTEX.xz) < HEAD) {
		VERTEX.y = 2.0 * BRIM - VERTEX.y;
	}
	float deep = rests.x - VERTEX.y;
	if (rests.w > 0.0 && deep > -SETTLES.y && deep < PRESSED && abs(VERTEX.x) < SEAT_WIDTH) {
		float over = smoothstep(rests.y - 0.04, rests.y, VERTEX.z) * (1.0 - smoothstep(rests.z, rests.z + 0.04, VERTEX.z)) * rests.w;
		over *= 1.0 - smoothstep(SEAT_WIDTH - 0.08, SEAT_WIDTH, abs(VERTEX.x));
		if (deep > 0.0) {
			// Layers keep their order.
			VERTEX.y += deep * 0.96 * over;
		} else {
			// The back of the skirt would hang straight from hip to knee. It settles on the seat instead, but
			// not on the floor, where folded legs hold it.
			float skirt = (1.0 - UV2.y) * (1.0 - smoothstep(0.02, 0.10, own_place.y - 1.0));
			over *= 1.0 - smoothstep(rests.z - 0.14, rests.z + 0.04, VERTEX.z);
			VERTEX.y += deep * 0.96 * (1.0 - smoothstep(SETTLES.x, SETTLES.y, -deep)) * over * skirt * smoothstep(0.2, 0.3, rests.x);
		}
	}
	if (lap > 0.0 && UV2.y < 0.95) {
		// Not what one sits on.
		float over = lap * (1.0 - smoothstep(0.6, 0.95, UV2.y)) * smoothstep(-0.12, -0.02, own_place.y - 1.0);
		// A cord is lifted by its middle and stays round. Point by point it became an upright ribbon with dark sides.
		bool is_cord = id == GOLD;
		vec3 middle = is_cord ? VERTEX - NORMAL * CORD : VERTEX;
		float under = legs_below(middle.xz);
		float layer = NORMAL.y > 0.0 && !is_cord ? 0.009 : 0.0;
		layer += id == LINING || id == AMBER ? -0.040 : id == CREAM ? -0.010 : id == LEATHER ? 0.022 : (is_cord ? 0.034 : id > AMBER ? 0.030 : (id == DEEP ? 0.0 : 0.016));
		if (id == LINING || id == AMBER) {
			// Well above any hem nobody sees the gap, so there the lining sinks away from the cloth, also where nothing lifts it.
			VERTEX.y -= 0.020 * smoothstep(0.60, 0.63, own_place.z) * over;
		}
		float lift = under + ABOVE_LEGS + layer - middle.y;
		if (lift > 0.0 && over > 0.0) {
			if (!is_cord) {
				vec3 up = normalize(vec3(under - legs_below(VERTEX.xz + vec2(0.01, 0.0)), 0.01, under - legs_below(VERTEX.xz + vec2(0.0, 0.01))));
				NORMAL = normalize(mix(NORMAL, NORMAL.y < 0.0 ? -up : up, 0.8 * over * smoothstep(0.0, 0.05, lift)));
			}
			// Layers keep their order here too.
			VERTEX.y += lift * 0.90 * over;
		}
	}
	if (tucks > 0.0 && UV2.y < 0.95) {
		// Both sheets would lie on the floor at one height, and their folds come through each other.
		// The lining goes down a little ahead of the cloth, so it stays inside the fold.
		float behind = own_place.y - 1.0 - (id == LINING || id == AMBER ? 0.025 : 0.0);
		float under = 1.0 - smoothstep(TUCKED_BEHIND.x, TUCKED_BEHIND.y, behind);
		under *= (1.0 - smoothstep(TUCKED_BELOW.x, TUCKED_BELOW.y, own_place.z)) * (1.0 - smoothstep(0.6, 0.95, UV2.y));
		VERTEX.y = min(VERTEX.y, mix(VERTEX.y, TUCKED, under * tucks));
	}
	VERTEX += NORMAL * swell * trip_breathing * 0.012 * sin(TIME * 0.9 + own_place.y * 3.0);
	arriving = 0.0;
	if (arrived < 1.0) {
		arriving = arriving_glow(VERTEX.y);
		VERTEX = arrive_at(VERTEX, TIME);
	}
}

/// A slope from a picture, turned onto a surface without tangents: they follow from how place and picture change over the screen.
vec3 on_surface(vec3 normal, vec3 place, vec2 uv, vec2 slope) {
	vec3 a = dFdx(place);
	vec3 b = dFdy(place);
	vec2 ua = dFdx(uv);
	vec2 ub = dFdy(uv);
	vec3 across = cross(b, normal);
	vec3 along = cross(normal, a);
	float side = sign(dot(a, across));
	vec3 t = (across * ua.x + along * ub.x) * side;
	vec3 u = (across * ua.y + along * ub.y) * side;
	float size = inversesqrt(max(max(dot(t, t), dot(u, u)), 1e-20));
	return normalize(normal * sqrt(max(1.0 - dot(slope, slope), 0.05)) + (t * slope.x + u * slope.y) * size);
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0)) * 2.0;
	float near = 1.0 - smoothstep(MARKS_END * 0.4, MARKS_END, length(VERTEX));
	float mark = 0.0;
	if (near > 0.0) {
		mark = (trip_noise(own_place * 11.0) - 0.5) * 0.24 + (trip_noise(own_place * 42.0 + 5.0) - 0.5) * 0.12;
		mark += (trip_noise(own_place * 240.0) - 0.5) * 0.10 * made_of.z;
		mark *= near * marks;
	}
	ALBEDO = dye * paint * (1.0 + mark * vec3(1.0, 0.94, 0.84));
	ROUGHNESS = clamp(made_of.x - mark * 0.4, 0.05, 1.0);
	if (has_skin > 0.5) {
		vec3 fine = texture(skin, skin_place).rgb;
		ALBEDO *= texture(skin_tint, skin_place).rgb * 2.0;
		ROUGHNESS = clamp(made_of.x + (fine.b - 0.6) * 1.4, 0.05, 1.0);
		NORMAL = on_surface(NORMAL, VERTEX, skin_place, (fine.rg * 2.0 - 1.0) * skin_depth);
	}
	METALLIC = made_of.y;
	SPECULAR = 0.35;
	// Light gets caught in the nap of cloth seen from the side.
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO += dye * edge * made_of.z * 0.55;
	EMISSION = dye * made_of.w;
	float toads = toad * share.x;
	if (toads > 0.0) {
		float wart = smoothstep(0.62, 0.72, trip_noise(own_place * 34.0));
		ALBEDO = mix(ALBEDO, mix(TOAD, WART, wart) * paint, toads);
		ROUGHNESS = mix(ROUGHNESS, 0.55, toads);
	}
	float night = trip_cosmos * share.y;
	if (night > 0.0) {
		// The night has an edge that creeps up the robe. Stars by direction of sight, or the cloth would
		// stretch them.
		float up = smoothstep(0.0, 0.25, night * 1.35 - 0.1 - 0.35 * trip_noise(own_place * 6.0));
		vec3 dir = normalize(vec3(own_place.x * 1.7, 0.75 + own_place.y * 0.9, own_place.z * 1.7 + 0.35));
		// Up close the clouds have to be smaller, or a sleeve is all one color.
		vec3 drift = (dir + own_place * 5.0 * (1.0 - night_light)) * 2.3 + vec3(0.0, TIME * 0.02, 0.0);
		float cloud = trip_noise(drift + trip_noise(drift * 1.7 + 4.0) * 1.3) * 0.65 + trip_noise(drift * 4.0 + 9.0) * 0.35;
		vec3 gas = mix(vec3(0.5, 0.12, 0.45), vec3(0.06, 0.38, 0.55), smoothstep(0.3, 0.7, trip_noise(dir * 1.9 + 20.0)));
		vec3 light = vec3(0.015, 0.012, 0.06) + gas * pow(max(smoothstep(0.3, 0.95, cloud), 0.0001), 1.3);
		vec3 sight = normalize(mat3(INV_VIEW_MATRIX) * -VIEW);
		light += vec3(0.9, 0.93, 1.0) * trip_stars(sight, 95.0, 0.965, TIME) * 2.6;
		// Folds stay visible in it.
		light = light * clamp(paint, 0.35, 1.3) + vec3(0.35, 0.28, 0.85) * edge * 0.22;
		ALBEDO *= 1.0 - up;
		SPECULAR *= 1.0 - up;
		EMISSION = mix(EMISSION, light * night_light, up);
	}
	if (arriving > 0.0) {
		EMISSION += ARRIVING_LIGHT * arriving * arriving * 1.6;
	}
}
