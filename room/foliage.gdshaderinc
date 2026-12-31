// Trees and shrubs of the valley, standing there by the thousand. Included by materials/surface.gdshaderinc (FOLIAGE).
// Paint of the mesh (dev/props36/trees.py): red how light it is, green what it is (0 bark, .5 fruit, 1 leaf), blue
// how near the tip. What makes each one different (dev/props36/forest.py): x warm or cool, y how golden, z its own
// moment in the wind, w light or dark.
/// How far the wind has traveled (x, y), how strong it is, and how brightly its gusts show. Set by room/valley.gd.
global uniform vec4 land_wind;
/// How far the woods have turned, set by Climate.
global uniform float autumn;
/// Whether this kind loses its green, and for which two colors.
uniform float turns = 0.0;
uniform vec3 autumn_one : source_color = vec3(0.86, 0.50, 0.12);
uniform vec3 autumn_two : source_color = vec3(0.74, 0.24, 0.10);
uniform vec3 leaf_deep : source_color = vec3(0.10, 0.20, 0.14);
uniform vec3 leaf : source_color = vec3(0.22, 0.36, 0.17);
uniform vec3 leaf_light : source_color = vec3(0.50, 0.58, 0.24);
uniform vec3 leaf_gold : source_color = vec3(0.80, 0.56, 0.16);
uniform vec3 bark_color : source_color = vec3(0.34, 0.25, 0.19);
uniform vec3 bark_marks : source_color = vec3(0.17, 0.13, 0.11);
uniform vec3 fruit_color : source_color = vec3(0.72, 0.16, 0.10);
/// How far it gives way to the wind, 1 for a birch.
uniform float supple = 0.5;
/// How strongly short waves run through it, one after another, as they do in a field of wheat.
uniform float waves = 0.0;
/// How much of that one sees as light.
uniform float sheen = 0.07;
/// How much light comes through the leaves.
uniform float through = 0.35;

/// Paint is stored a little darker, so that it may be lighter than white.
const float FOLIAGE_PAINT = 1.2;

/// Gusts run over the woods in long uneven fronts, from 0 to 1.
float foliage_gust(vec2 place) {
	vec2 p = place - land_wind.xy;
	float front = sin(p.x * 0.052 + p.y * 0.017 + 1.7 * sin(p.y * 0.021)) * 0.5 + 0.5;
	float small = sin(p.x * 0.139 - p.y * 0.083 + 2.0 * sin(p.x * 0.031)) * 0.5 + 0.5;
	float gust = front * front * (0.65 + 0.35 * small);
	if (waves > 0.0) {
		float wave = sin(p.x * 0.62 + p.y * 0.21 + 1.5 * sin(p.y * 0.23) + 0.9 * sin(p.x * 0.11)) * 0.5 + 0.5;
		gust = mix(gust, wave * wave * (0.45 + 0.55 * front), waves);
	}
	return gust;
}

/// How far a point moves, in meters of the land. `high` is its height above the foot of the tree.
vec3 foliage_sway(float high, vec2 stands, float moment, float tip, float gust, float time) {
	float strength = land_wind.z * supple;
	float bend = high * high * 0.0028 * strength;
	float swing = gust * 0.85 + 0.22 * sin(time * (0.9 + 0.5 * moment) + moment * 40.0);
	float flutter = tip * 0.045 * strength * sin(time * (3.1 + 1.7 * moment) + high * 2.3 + moment * 60.0);
	return vec3(0.96, 0.0, -0.27) * bend * swing + vec3(flutter * 0.6, flutter, flutter * 0.5);
}

/// `paint` is that of the mesh, `lot` what makes this tree different, `pixel` how large a pixel is there.
vec3 foliage_color(vec3 p, vec3 paint, vec4 lot, float high, float gust, float pixel, out float is_leaf) {
	paint *= FOLIAGE_PAINT;
	is_leaf = smoothstep(0.7, 0.9, paint.g);
	float light = paint.r;
	// Dabs of the brush, as long as one could see them.
	float dabs = mix(0.5, trip_noise(p * vec3(2.6, 3.4, 2.6)), 1.0 - smoothstep(0.10, 0.34, pixel));
	float patches = trip_noise(p * 0.55 + lot.z * 20.0);
	float lit = light + (dabs - 0.5) * 0.34 + (patches - 0.5) * 0.24 + (lot.w - 0.5) * 0.16;
	vec3 color = mix(leaf_deep, leaf, smoothstep(0.12, 0.72, lit));
	color = mix(color, leaf_light, smoothstep(0.62, 1.12, lit + paint.b * 0.10 + gust * land_wind.z * sheen) * 0.72);
	// Some have begun to turn, from the outside in.
	float turned = smoothstep(0.25, 0.85, lot.y * 1.25 + (patches - 0.5) * 0.5 + paint.b * 0.12 - 0.10);
	color = mix(color, leaf_gold * (0.42 + 0.68 * light), turned * step(0.02, lot.y) * 0.85);
	color *= mix(vec3(0.90, 0.99, 1.08), vec3(1.12, 1.02, 0.82), lot.x);
	if (autumn * turns > 0.0) {
		// One tree after another, each from its tips inward.
		float mine = smoothstep(lot.z * 0.55, lot.z * 0.55 + 0.45, autumn + (patches - 0.5) * 0.25 * (1.0 - autumn) + paint.b * 0.10 * autumn);
		vec3 dress = mix(autumn_one, autumn_two, smoothstep(0.30, 0.70, fract(lot.z * 7.3 + lot.x * 3.1) * 0.8 + patches * 0.2));
		color = mix(color, dress * (0.34 + 0.86 * clamp(lit, 0.0, 1.2)), mine * turns * 0.94);
	}
	color *= 1.0 + gust * land_wind.w * 0.42;
	vec3 wood = mix(bark_color, bark_marks, smoothstep(0.52, 0.72, trip_noise(vec3(p.x * 2.0, high * 3.1, p.z * 2.0)))) * (0.45 + 0.75 * light);
	vec3 other = mix(wood, fruit_color * light * (1.02 + 0.36 * lot.w + gust * land_wind.z * (sheen - 0.07)), step(0.3, paint.g));
	return mix(other, color, is_leaf);
}
