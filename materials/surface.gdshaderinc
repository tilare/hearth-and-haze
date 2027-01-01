// What all solid things have in common: color, snow and rain outdoors, and what trips do.
// Included by tinted.gdshader (TINTED: one color per material, shaded by the paint of the mesh),
// and by smooth.gdshader (PAINTED: all color comes from the mesh).
uniform vec3 albedo : source_color = vec3(0.5);
uniform float roughness : hint_range(0.0, 1.0) = 0.9;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform vec3 emission : source_color = vec3(0.0);
uniform float emission_energy : hint_range(0.0, 16.0) = 0.0;
/// Set by Climate; only affects surfaces outside the tower.
global uniform float snow_cover;
global uniform float wetness;
global uniform float rain_now;
#include "res://climate/evening.gdshaderinc"
#include "res://climate/aurora.gdshaderinc"
#include "res://trips/reality.gdshaderinc"
#include "res://room/land.gdshaderinc"
#if !defined(MOUNTAIN) && !defined(FOLIAGE) && !defined(WINDOW)
#define PUDDLES
#include "res://climate/rain_rings.gdshaderinc"
#endif
#ifdef GROUND
#include "res://room/ground.gdshaderinc"
#endif
#ifdef MOUNTAIN
#include "res://room/mountain.gdshaderinc"
#endif
#ifdef FOLIAGE
#include "res://room/foliage.gdshaderinc"
/// What makes this tree different from the next, how high above its foot, and the gust it stands in.
varying flat vec4 tree_lot;
varying float tree_high;
varying float tree_gust;
#endif
/// Where it is on the whole land, and whether it is part of that at all.
varying vec3 land_place;
varying flat float on_land;
#ifdef ALIVE
#include "res://trips/living.gdshaderinc"
/// Where it is without the swelling, so that patterns and moss stay with it.
varying vec3 still_place;
varying float takes_part;
#endif

#ifdef WINDOW
/// How dark it has become outside, and how late in the night it is, both 0 to 1.
uniform float village_dusk : hint_range(0.0, 1.0) = 0.0;
uniform float village_late : hint_range(0.0, 1.0) = 0.0;
/// The fourth number of the paint tells windows apart: who sits behind it, 0 to 1 at this value.
const float WINDOWS = 0.85;
/// From here on somebody leaves the light on all night: lanterns, the bakery.
const float SLEEPLESS = 0.96;
const vec3 PANE = vec3(0.075, 0.095, 0.125);
#endif

/// Radius of the tower wall. Everything beyond it is outdoors.
const float TOWER_RADIUS = 5.75;
/// The roofed balcony: its middle, and where the shelter begins to give way and where it ends.
const vec2 BALCONY = vec2(0.0, -5.9);
const vec2 SHELTER = vec2(2.5, 3.45);
const float SHELTER_HEIGHT = 2.7;
/// The club of the mice, far below: how far it reaches, and its height.
const vec2 CLUB = vec2(2.5, -12.0);
/// How far the tower reaches with its balcony and terrace.
const float OPEN_RADIUS = 10.5;
/// How far roofs reach over the walls below them out in the valley, and a little more.
const float EAVES = 1.7;
const vec3 SNOW = vec3(0.80, 0.84, 0.94);
/// Puddles stand around the tower only, no further than this.
const float PUDDLE_RADIUS = 11.0;

#ifdef TINTED
/// What it is made of: 0 plain, 1 wood, 2 stone, 3 metal, 4 cloth, 5 soft things such as leaves,
/// fur and wax, 6 bark and rock, larger and rougher, 7 fur, 8 feathers, 9 damp hide, 10 bark from close by,
/// 11 hewn stone.
uniform int stuff = 0;
/// How strongly that shows.
uniform float marks : hint_range(0.0, 2.0) = 1.0;
/// Patterns finer than this many meters away would only flicker.
const float MARKS_END = 14.0;
/// Paint around this value leaves the color as it is.
const float MIDDLE = 0.5;
/// Below this scale a thing is a small copy of a large one (small house, club), and keeps its grain.
const float COPY = 0.2;
varying vec3 own_place;
varying vec3 grain;
varying flat float copied;

/// Long lines along the grain, with a knot here and there.
float wood_marks(vec3 p, vec3 along) {
	float far = dot(p, along);
	vec3 across = p - along * far;
	float bend = trip_noise(vec3(across * 9.0 + along * far * 2.3));
	float lines = trip_noise(across * 95.0 + along * (far * 3.0 + bend * 2.5) + bend * 3.0);
	float bands = trip_noise(across * 24.0 + along * far * 1.1 + 7.0 + bend);
	return (lines - 0.5) * 0.42 + (bands - 0.5) * 0.46;
}

/// Fine strokes along the way the hair lies. The tangent of the mesh is that way. Mixed from three
/// fixed directions, because strokes that follow every bend would run into rings.
float hair(vec3 p, vec3 along, float fine) {
	vec3 share = along * along;
	share *= share;
	share /= share.x + share.y + share.z + 0.0001;
	vec3 q = p * fine + trip_noise(p * 45.0) * 2.0;
	float height = 0.0;
	if (share.x > 0.04) {
		height += share.x * trip_noise(q * vec3(0.10, 1.0, 1.0));
	}
	if (share.y > 0.04) {
		height += share.y * trip_noise(q * vec3(1.0, 0.10, 1.0) + 5.0);
	}
	if (share.z > 0.04) {
		height += share.z * trip_noise(q * vec3(1.0, 1.0, 0.10) + 9.0);
	}
	return height;
}

/// Plates of bark with furrows between them, 0 in the depth of a furrow.
float bark(vec3 p, vec3 along) {
	float far = dot(p, along);
	vec3 q = (p - along * far) * 58.0 + along * far * 10.0 + (trip_noise(p * 16.0) - 0.5) * 2.6;
	float plates = smoothstep(0.02, 0.42, abs(trip_noise(q) - 0.5) * 2.0);
	float cracks = smoothstep(0.0, 0.34, abs(trip_noise(q * vec3(2.7, 2.7, 2.7) + 7.0) - 0.5) * 2.0);
	return plates * 0.62 + cracks * 0.24 + trip_noise(p * 420.0) * 0.14;
}

float blotches(vec3 p, float size) {
	return (trip_noise(p * size) - 0.5) * 0.6 + (trip_noise(p * size * 3.7 + 5.0) - 0.5) * 0.4;
}
#endif

#ifdef WILTS
/// For leaves of the moody plant, which stand along +Y and bend out along +Z. How far it hangs,
/// from 0 to 1, how far it leans out when it does not, and how large it is.
instance uniform float wilt = 0.0;
instance uniform float tilt = 1.0;
instance uniform float reach = 1.0;
/// Leaves lie over each other rather than in each other.
instance uniform float over = 0.0;

/// Where a hanging leaf points at so many meters from its foot, counted from upright. It goes
/// out over the rim of the pot first, and only then down.
float hanging(float along) {
	float out_flat = mix(1.13 - over, 1.45, smoothstep(0.08, 0.25, along));
	return mix(out_flat, 2.95, smoothstep(0.27, 0.40, along));
}
#endif

#ifdef EYELID
/// How far the eye is open, and which side of it is the outer one, seen along +X.
instance uniform float open = 1.0;
instance uniform float outer = 1.0;
/// Half the width of the eye.
const float EYE = 0.0185;
#endif

#ifdef OPEN
#include "res://trips/islands.gdshaderinc"
/// Which island this is on (-1 for whatever never moves), and how far from the next one.
varying flat float isle_here;
varying float isle_near;
varying float isle_edge;
#endif

void vertex() {
#ifdef FOLIAGE
	on_land = 1.0;
#else
	on_land = step(MODEL_MATRIX[3].y, LAND_BELOW);
#endif
	land_place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
#ifdef FOLIAGE
	tree_lot = INSTANCE_CUSTOM;
	tree_high = land_place.y - MODEL_MATRIX[3].y;
	tree_gust = foliage_gust(MODEL_MATRIX[3].xz);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * foliage_sway(max(tree_high, 0.0), MODEL_MATRIX[3].xz, tree_lot.z, COLOR.b, tree_gust, TIME);
#endif
#ifdef OPEN
	isle_here = -1.0;
	isle_near = -1.0;
	isle_edge = 9999.0;
	if (trip_islands > 0.0) {
		// Trees stand where they are, everything merged into one mesh carries its anchor along.
		vec3 stands = MODEL_MATRIX[3].xyz;
#ifdef FOLIAGE
		vec2 at = stands.xz;
#else
		vec2 at = length(stands.xz) > 30.0 && stands.y < -40.0 ? stands.xz : UV2;
#endif
		if (dot(at, at) > 0.0) {
			vec3 isle = isle_find(at);
			vec3 rest = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
			isle_here = isle.x;
			isle_near = isle.x;
			isle_edge = isle.z;
			VERTEX += inverse(mat3(MODEL_MATRIX)) * isle_shift(isle.x, rest.xz, TIME);
		}
	}
#endif
#ifdef WILTS
	{
		// Follows the middle of the leaf from the foot, turning a little at every step.
		vec2 at = vec2(0.0);
		float turn = 0.0;
		const int STEPS = 14;
		float part = VERTEX.y / float(STEPS);
		for (int i = 0; i < STEPS; i++) {
			turn = wilt * (hanging((float(i) + 0.5) * part * reach) - tilt);
			at += vec2(cos(turn), sin(turn)) * part;
		}
		// Without water it folds up and loses its own curve.
		float thick = VERTEX.z * (1.0 - 0.75 * wilt);
		VERTEX = vec3(VERTEX.x * (1.0 - 0.28 * wilt), at.x - sin(turn) * thick, at.y + cos(turn) * thick);
		NORMAL.yz = vec2(cos(turn) * NORMAL.y - sin(turn) * NORMAL.z, sin(turn) * NORMAL.y + cos(turn) * NORMAL.z);
	}
#endif
#ifdef TINTED
	vec3 sized = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	copied = sized.y < COPY ? sized.y : 1.0;
	own_place = VERTEX * sized / copied;
	// Painted meshes say which way their grain runs; bare ones have it along X.
	grain = COLOR.a < 0.9 ? TANGENT : vec3(1.0, 0.0, 0.0);
#endif
#ifdef ALIVE
	still_place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	takes_part = living_here(still_place, CAMERA_POSITION_WORLD);
	if (trip_alive * takes_part > 0.0) {
		VERTEX += (inverse(MODEL_MATRIX) * vec4(living_swell(still_place, TIME) * trip_alive * takes_part, 0.0)).xyz;
	}
#endif
	if (trip_breathing > 0.0) {
		vec3 shift = trip_breath((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, TIME);
		VERTEX += (inverse(MODEL_MATRIX) * vec4(shift, 0.0)).xyz;
	}
}

#ifdef TINTED
/// Tilts a normal by how a height changes on the screen, in meters for a height of 1.
vec3 roughened(vec3 normal, vec3 place, float height, float deep) {
	vec3 dx = dFdx(place);
	vec3 dy = dFdy(place);
	vec3 r1 = cross(dy, normal);
	vec3 r2 = cross(normal, dx);
	float det = dot(dx, r1);
	vec3 slope = (r1 * dFdx(height) + r2 * dFdy(height)) * sign(det) * deep;
	return normalize(max(abs(det), 1e-12) * normal - slope);
}
#endif

void fragment() {
#ifdef EYELID
	float along = own_place.x / EYE;
	float slant = 0.0022 * along * outer;
	float lower = -0.0112 + 0.0112 * along * along + slant;
	float upper = mix(lower, 0.0142 - 0.0142 * along * along + slant, open);
	float line = min(abs(own_place.y - lower), abs(own_place.y - upper));
	if (own_place.z < 0.0 || (own_place.y > lower && own_place.y < upper)) {
		discard;
	}
#endif
#if defined(TINTED)
	// Bare meshes are white and opaque; painted ones are half transparent, and gray leaves the color as it is.
	vec3 tint = COLOR.a < 0.9 ? max(COLOR.rgb, vec3(0.0)) / MIDDLE : vec3(1.0);
	float shine = 0.0;
	float near = 1.0 - smoothstep(MARKS_END * 0.5, MARKS_END, length(VERTEX) / copied);
#ifdef ALIVE
	vec3 flowing = living_drift(own_place, trip_alive * takes_part * (stuff == 7 || stuff == 8 ? 0.0 : 1.0), TIME);
#else
	vec3 flowing = own_place;
#endif
	if (stuff > 0 && (near > 0.0 || stuff == 6 || stuff == 8)) {
		float mark = 0.0;
		if (stuff == 1) {
			mark = wood_marks(flowing, normalize(grain)) * near;
			shine = -mark * 0.35;
		} else if (stuff == 2) {
			mark = blotches(flowing, 9.0) * 0.55 * near;
		} else if (stuff == 3) {
			mark = blotches(flowing, 26.0) * 0.40 * near;
			shine = mark * 0.45;
		} else if (stuff == 4) {
			mark = blotches(flowing, 34.0) * 0.28 * near;
		} else if (stuff == 5) {
			mark = blotches(flowing, 42.0) * 0.30 * near;
		} else if (stuff == 6) {
			mark = blotches(flowing, 0.06) * 0.40;
		} else if (stuff == 11) {
			// Soft unevenness, a fine grain, and here and there a few small pits.
			float soft = trip_noise(flowing * 9.0) - 0.5;
			float rough = trip_noise(flowing * 41.0 + 5.0) - 0.5;
			mark = (soft * 0.27 + rough * 0.18) * near;
			float close = 1.0 - smoothstep(2.5, 6.0, length(VERTEX) / copied);
			if (close > 0.0) {
				float pits = smoothstep(0.66, 0.80, trip_noise(flowing * 71.0 + 11.0)) * smoothstep(-0.05, 0.15, soft);
				float height = rough * 0.42 + trip_noise(flowing * 160.0) * 0.14 - pits * 0.30;
				mark += height * 0.42 * close;
				NORMAL = roughened(NORMAL, VERTEX, height, 0.0021 * marks * close * copied);
			}
		} else {
			vec3 lay = normalize(grain);
			float close = 1.0 - smoothstep(2.0, 6.0, length(VERTEX) / copied);
			float fine = stuff == 9 ? 210.0 : (stuff == 8 ? 420.0 : 300.0);
			float height = stuff == 10 ? bark(flowing, lay) : (stuff == 9 ? trip_noise(flowing * fine) : hair(flowing, lay, fine));
			mark = (height - 0.5) * (stuff == 10 ? 1.05 : (stuff == 7 ? 0.62 : (stuff == 8 ? 0.55 : 0.22))) * close;
			if (close > 0.0) {
				// The same strokes catch the light.
				float deep = (stuff == 10 ? 0.0035 : (stuff == 7 ? 0.0006 : (stuff == 8 ? 0.0006 : 0.0009))) * marks * close * copied;
				NORMAL = roughened(NORMAL, VERTEX, height, deep);
			}
			float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
			if (stuff == 7) {
				// Light gets caught in the tips of the hair.
				mark += edge * 0.7;
			} else if (stuff == 8) {
				// Black feathers are blue and violet seen from the side.
				vec3 glance = mix(vec3(0.10, 0.16, 0.42), vec3(0.24, 0.10, 0.40), trip_noise(flowing * 22.0));
				tint += glance * (0.12 + 0.9 * edge) * marks;
			}
			shine = stuff == 9 ? -mark * 0.8 : -mark * 0.3;
		}
		mark *= marks;
		// Light places turn a little warm, dark ones a little cool, as if mixed on a palette.
		tint *= 1.0 + mark * vec3(1.0, 0.94, 0.84);
	}
	ALBEDO = albedo * tint;
#ifdef MOUNTAIN
	float keeps_snow;
	vec3 hewn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	ALBEDO = albedo * mountain_color(land_place, hewn, COLOR, length(fwidth(land_place)), keeps_snow);
	NORMAL = normalize((VIEW_MATRIX * vec4(hewn, 0.0)).xyz);
#elif defined(FOLIAGE)
	// A leaf seen from behind is lit like the crown it belongs to.
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	float is_leaf;
	ALBEDO = albedo * foliage_color(land_place, COLOR.rgb, tree_lot, tree_high, tree_gust, length(fwidth(land_place)), is_leaf);
	BACKLIGHT = ALBEDO * through * is_leaf;
	SPECULAR = 0.12;
#elif defined(GROUND)
	ALBEDO *= ground_color(land_place, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, length(fwidth(land_place.xz)));
#endif
#ifdef EYELID
	ALBEDO = mix(vec3(0.025, 0.010, 0.006), ALBEDO, smoothstep(0.0009, 0.0021, line) * step(abs(along), 1.0) + step(1.0, abs(along)));
#endif
#ifdef WILTS
	ALBEDO = mix(ALBEDO, vec3(0.36, 0.25, 0.09) * tint, wilt * 0.55);
#endif
#else
	// At the edge of a shape the color may be guessed a little below zero.
	vec3 paint = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2));
	ALBEDO = albedo * paint;
#endif
#ifdef TINTED
	ROUGHNESS = clamp(roughness + shine * marks, 0.05, 1.0);
#else
	ROUGHNESS = roughness;
#endif
	METALLIC = metallic;
	EMISSION = emission * emission_energy;
#if !defined(MOUNTAIN) && !defined(FOLIAGE) && !defined(GROUND)
	if (metallic > 0.2 && evening_light.r > 0.001) {
		vec3 spot = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		EMISSION += evening_gleam(spot, (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz) * mix(ALBEDO, vec3(0.8), 0.30) * metallic * 7.0;
	}
#endif
#ifdef MOUNTAIN
	EMISSION += ALBEDO * mountain_glow(land_place, hewn);
#endif
#ifdef WINDOW
	// One after another they light their lamps, and one after another go to bed.
	float who = clamp(COLOR.a / WINDOWS, 0.0, 1.0);
	float first = 0.10 + 0.45 * fract(who * 7.3);
	float lit = smoothstep(first, first + 0.14, village_dusk);
	lit *= who > SLEEPLESS ? 1.0 : 1.0 - smoothstep(0.06 + who * 0.9, 0.08 + who * 0.9, village_late);
	ALBEDO = mix(PANE * tint, ALBEDO, lit);
	ROUGHNESS = mix(0.28, 0.9, lit);
	EMISSION *= lit * tint;
#endif
#ifdef PAINTED
	EMISSION *= paint * max(COLOR.a, 0.0);
#endif
#ifdef ALIVE
	if (takes_part > 0.0) {
		float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
		float much = takes_part;
		float mossy = living_moss(still_place, up) * takes_part;
#ifdef TINTED
		// Fur, feathers and skin only shimmer, and nothing grows on whoever is alive.
		bool living = stuff == 7 || stuff == 8 || stuff == 9;
		much *= living ? 0.3 : 1.0;
		mossy *= living ? 0.0 : (stuff == 3 ? 0.55 : 1.0);
#endif
		if (mossy > 0.0) {
			float height = 0.0;
			vec3 moss = living_moss_color(still_place, height);
			ALBEDO = mix(ALBEDO, moss, mossy);
			ROUGHNESS = mix(ROUGHNESS, 1.0, mossy);
			METALLIC *= 1.0 - mossy;
			EMISSION *= 1.0 - mossy * 0.8;
#ifdef TINTED
			NORMAL = roughened(NORMAL, VERTEX, height * mossy, 0.0065 * (1.0 - smoothstep(3.0, 7.0, length(VERTEX))));
#endif
		}
		living_paint(still_place, CAMERA_POSITION_WORLD, much, TIME, ALBEDO, EMISSION);
	}
#endif
	if (snow_cover + wetness > 0.0) {
		vec3 place = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float facing_up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
		// Held items stay clean and dry.
		float outside = step(TOWER_RADIUS, max(length(place.xz), -place.y * 2.0)) * (1.0 - step(length(place.xz), CLUB.x) * step(abs(place.y - CLUB.y), CLUB.x)) * step(0.8, length(VERTEX));
		outside *= 1.0 - step(-0.5, place.y) * step(place.y, SHELTER_HEIGHT) * (1.0 - smoothstep(SHELTER.x, SHELTER.y, length(place.xz - BALCONY)));
		float wet = wetness * outside * (1.0 - snow_cover);
		ALBEDO *= 1.0 - 0.35 * wet;
		ROUGHNESS = mix(ROUGHNESS, 0.5, wet * step(0.3, facing_up));
#ifdef GROUND
		// The ruts of the roads fill up.
		float rut = wet * ground_puddles(land_place) * smoothstep(0.90, 0.97, facing_up);
		ALBEDO *= 1.0 - 0.45 * rut;
		ROUGHNESS = mix(ROUGHNESS, 0.10, rut);
#elif defined(PUDDLES)
		if (wet > 0.01 && on_land < 0.5 && facing_up > 0.4 && length(place.xz) < PUDDLE_RADIUS) {
			// On the floor they lie flat over joints and all, on a railing only where it is level.
			float level = place.y < 0.05 ? 1.0 : smoothstep(0.975, 0.995, facing_up) * 0.7;
			float pool = wet * level * smoothstep(0.62 - 0.18 * wet, 0.66 - 0.16 * wet, trip_noise(vec3(place.xz * 1.9, 2.0)) * 0.75 + trip_noise(vec3(place.xz * 6.5, 8.0)) * 0.25);
			if (pool > 0.0) {
				vec3 rings = rain_rings(place.xz * 7.0, TIME, rain_now) * (1.0 - smoothstep(4.0, 9.0, length(VERTEX)));
				vec3 flat_up = (VIEW_MATRIX * vec4(normalize(vec3(-rings.x * 0.30, 1.0, -rings.y * 0.30)), 0.0)).xyz;
				NORMAL = normalize(mix(NORMAL, flat_up, pool));
				ALBEDO *= 1.0 - 0.62 * pool;
				ROUGHNESS = mix(ROUGHNESS, 0.04, pool);
				// Painted a little more like a mirror than water is.
				ALBEDO = mix(ALBEDO, vec3(0.50, 0.55, 0.62), pool * 0.6);
				METALLIC = mix(METALLIC, 0.62, pool);
			}
		}
#endif
		// Flat tops turn white first, then gentler slopes.
		float snow = outside * smoothstep(1.0 - snow_cover * 0.6, 1.05 - snow_cover * 0.55, facing_up);
#ifdef MOUNTAIN
		snow *= keeps_snow;
#elif defined(FOLIAGE)
		// It lies on the tips; the hollows between boughs stay dark.
		snow *= 0.92 * smoothstep(0.42, 0.80, COLOR.r * FOLIAGE_PAINT + (trip_noise(land_place * 0.9) - 0.5) * 0.5);
#elif defined(GROUND)
		snow *= ground_snow(land_place);
#endif
		ALBEDO = mix(ALBEDO, SNOW, snow);
		ROUGHNESS = mix(ROUGHNESS, 0.95, snow);
		METALLIC *= 1.0 - snow;
	}
	if (aurora_glow.g > 0.001) {
		// The northern lights fall on everything outdoors, most of all on snow.
		vec3 open_place = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float roofless = step(TOWER_RADIUS, length(open_place.xz)) * step(0.8, length(VERTEX)) * (1.0 - step(length(open_place.xz), CLUB.x) * step(abs(open_place.y - CLUB.y), CLUB.x));
		EMISSION += ALBEDO * aurora_on(open_place, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y) * roofless * (1.0 - METALLIC);
	}
	if (on_land > 0.5) {
#ifdef MOUNTAIN
		ALBEDO *= range_light(land_place);
#elif defined(FOLIAGE)
		// Those at the foot of the mountains stand in the shade of these.
		ALBEDO *= mix(land_light(land_place), range_light(land_place), smoothstep(395.0, 430.0, length(land_place.xz)));
#elif defined(GROUND)
		ALBEDO *= land_light(land_place);
#else
		// A wall asks a step in front of itself, or it would lie in the shade of its own eaves.
		vec3 faces = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
		ALBEDO *= land_light(land_place + faces * vec3(EAVES, 0.0, EAVES));
#endif
	}
	if (trip_cosmos + trip_geometry + trip_ripples > 0.0) {
		vec3 place = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float radius = length(place.xz);
		// Held items stay as they are, so there is something to hold on to.
		float indoors = step(radius, ROOM_RADIUS) * step(0.8, length(VERTEX));
		if (trip_geometry > 0.0) {
			float upright = 1.0 - smoothstep(0.5, 0.9, abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y));
			float wall = max(smoothstep(4.8, 5.05, radius), smoothstep(4.3, 5.0, place.y));
			float shown = indoors * upright * wall * trip_geometry;
			if (shown > 0.0) {
				EMISSION += trip_lattice(place, TIME) * shown * 0.34;
			}
		}
		if (trip_ripples > 0.0) {
			EMISSION += trip_rings(place) * trip_ripples * indoors * 0.42;
		}
#ifdef OPEN
		if (trip_islands > 0.0 && isle_here >= 0.0) {
			// Cracks open, and what reached over them is gone.
			float lost = 2.0 * ISLE_MARGIN * isle_amount(max(isle_here, 1.0));
			if (isle_edge < lost || abs(isle_near - isle_here) > 0.001) {
				discard;
			}
			// Only the ground glows there, not what stands on it (which is all at one distance).
			float brink = (1.0 - smoothstep(0.0, 9.0, isle_edge - lost)) * step(0.0001, fwidth(isle_edge));
			EMISSION += vec3(0.42, 0.26, 1.0) * brink * brink * 0.9 * trip_islands;
		}
#endif
		if (trip_cosmos > 0.0) {
#ifdef OVERHEAD
			// Goes away instead, a little ahead of the ceiling behind it: see trips/open_sky.gd.
			float cut = mix(11.6, 0.9, TRIP_OPENED) + (trip_noise(vec3(place.x, TIME * 0.04, place.z) * 1.6) - 0.5) * 1.5;
			if (place.y > cut) {
				discard;
			}
			float seam = smoothstep(cut - 0.22, cut, place.y);
			EMISSION += vec3(0.45, 0.35, 1.0) * seam * seam * 0.5;
#elif defined(OPEN)
			// Everything of the tower and its balcony goes away, seen from inside and outside. What
			// lives there stays, and whatever is before one's nose.
			float cut = mix(11.6, 2.25, TRIP_OPENED) + (trip_noise(vec3(place.x, TIME * 0.04, place.z) * 1.6) - 0.5) * 1.5;
			// Outside it stays below the eaves, or scraps of them would hang in the air.
			cut = mix(cut, min(cut, mix(11.6, 2.3, TRIP_OPENED)), smoothstep(6.0, 6.3, radius));
			// In the hand is whatever is close and not up there, unless the eyes are up there too.
			float held = step(length(VERTEX), 0.8) * max(step(place.y, 2.1), step(1.95, CAMERA_POSITION_WORLD.y));
			float there = step(radius, OPEN_RADIUS) * (1.0 - held);
#ifdef TINTED
			// The cat may lie on the wardrobe; the mice on the high shelf go with it.
			there *= stuff == 8 || (stuff == 7 && place.y < 2.85) ? 0.0 : 1.0;
#endif
			if (place.y > cut && there > 0.0) {
				discard;
			}
			float seam = smoothstep(cut - 0.22, cut, place.y) * there;
			EMISSION += vec3(0.45, 0.35, 1.0) * seam * seam * 0.5;
#else
			// The edge of the night comes down from the tip of the roof.
			float edge = mix(11.6, 2.25, TRIP_OPENED) + (trip_noise(vec3(place.x, TIME * 0.04, place.z) * 1.6) - 0.5) * 1.5;
			float gone = smoothstep(edge, edge + 0.12, place.y) * indoors;
			float rim = smoothstep(edge - 0.22, edge, place.y) * (1.0 - gone) * indoors;
			if (gone > 0.0) {
				vec3 dir = normalize((INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);
				ALBEDO *= 1.0 - gone;
				METALLIC *= 1.0 - gone;
				SPECULAR = 0.5 * (1.0 - gone);
				ROUGHNESS = mix(ROUGHNESS, 1.0, gone);
				EMISSION = mix(EMISSION, trip_cosmos_light(dir, TIME), gone);
			}
			EMISSION += vec3(0.45, 0.35, 1.0) * rim * rim * 0.5;
#endif
		}
	}
}
