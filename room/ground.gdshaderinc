// The painted ground of the valley: meadows, woods, roads, banks. Included by materials/surface.gdshaderinc (GROUND).
/// Red: meters from the edge of whatever is trodden, green: from the water's edge, blue: woods, alpha: bare earth.
/// Written by dev/props36/ground.py.
global uniform sampler2D land_paint : filter_linear, repeat_disable;
/// How far the woods have turned, set by Climate.
global uniform float autumn;
uniform vec3 grass : source_color = vec3(0.25, 0.38, 0.17);
uniform vec3 grass_light : source_color = vec3(0.41, 0.50, 0.20);
uniform vec3 grass_dry : source_color = vec3(0.60, 0.52, 0.25);
uniform vec3 moss : source_color = vec3(0.19, 0.27, 0.16);
uniform vec3 needles : source_color = vec3(0.27, 0.24, 0.16);
uniform vec3 dust : source_color = vec3(0.72, 0.60, 0.42);
uniform vec3 earth : source_color = vec3(0.45, 0.34, 0.24);
uniform vec3 sand : source_color = vec3(0.74, 0.67, 0.50);
uniform vec3 mud : source_color = vec3(0.33, 0.30, 0.24);

/// Round heads of flowers, each a little beside the middle of its cell, and none in some.
float ground_dots(vec2 p) {
	vec2 at = floor(p);
	vec3 lot = vec3(trip_hash(vec3(at, 1.0)), trip_hash(vec3(at, 2.0)), trip_hash(vec3(at, 3.0)));
	float size = 0.13 + 0.14 * lot.z;
	return smoothstep(size, size * 0.6, distance(fract(p), 0.3 + 0.4 * lot.xy)) * step(0.35, lot.z);
}

/// Where water stands in the ruts of the roads.
float ground_puddles(vec3 p) {
	float edge = texture(land_paint, land_uv(p)).r * 10.0 - 2.0 + (trip_noise(vec3(p.xz * 0.33, 3.0)) - 0.5) * 1.1;
	return smoothstep(0.75, 0.25, abs(edge + 0.85)) * smoothstep(0.46, 0.60, trip_noise(vec3(p.xz * 0.27, 21.0)));
}

/// How much of the snow stays lying: less where people walk.
float ground_snow(vec3 p) {
	float edge = texture(land_paint, land_uv(p)).r * 10.0 - 2.0 + (trip_noise(vec3(p.xz * 0.33, 3.0)) - 0.5) * 1.1;
	return mix(0.45, 1.0, smoothstep(-0.6, 0.6, edge));
}

/// `up` is how level the ground is there, `far` how far away the eyes are, `pixel` how large a pixel is on it.
vec3 ground_color(vec3 p, float up, float pixel) {
	vec2 uv = land_uv(p);
	vec2 off = abs(uv - 0.5) * 2.0;
	float inside = 1.0 - smoothstep(0.96, 1.0, max(off.x, off.y));
	vec4 map = mix(vec4(1.0, 1.0, 0.75, 0.0), texture(land_paint, uv), inside);
	float wide = trip_noise(vec3(p.xz * 0.013, 1.0));
	float patches = trip_noise(vec3(p.xz * 0.047 + wide * 1.5, 2.0));
	float tufts = trip_noise(vec3(p.xz * 0.33, 3.0));
	// Finer than a pixel it would only flicker.
	float fine = mix(0.5, trip_noise(vec3(p.xz * 1.9, 4.0)), 1.0 - smoothstep(0.12, 0.42, pixel));
	float blades = mix(0.5, trip_noise(vec3(p.x * 5.0, p.y * 2.0, p.z * 5.0)), 1.0 - smoothstep(0.04, 0.16, pixel));

	// Meadows: large soft fields of color, drier on the heights, with brushstrokes along the slope.
	vec3 color = mix(grass, grass_light, smoothstep(0.34, 0.70, patches * 0.65 + wide * 0.35));
	float dry = smoothstep(0.52, 0.80, wide * 0.55 + trip_noise(vec3(p.xz * 0.029, 7.0)) * 0.45 + clamp(p.y + 62.0, 0.0, 22.0) * 0.007);
	color = mix(color, grass_dry, dry * 0.62);
	float strokes = trip_noise(vec3(p.x * 0.10, p.y * 1.5, p.z * 0.10) + patches * 2.0);
	color *= 1.0 + (strokes - 0.5) * 0.30 * smoothstep(0.995, 0.93, up);
	color *= 1.0 + (tufts - 0.5) * 0.30 + (fine - 0.5) * 0.26 + (blades - 0.5) * 0.22;
	// Flowers stand together, white, yellow and violet.
	float bloom = smoothstep(0.56, 0.80, trip_noise(vec3(p.xz * 0.06, 12.0))) * (1.0 - map.b) * mix(ground_dots(p.xz * 1.5), 0.10 * smoothstep(0.35, 0.65, tufts), smoothstep(0.10, 0.32, pixel));
	float kind = trip_noise(vec3(p.xz * 0.021, 18.0));
	vec3 petals = kind < 0.42 ? vec3(0.78, 0.74, 0.62) : (kind < 0.58 ? vec3(0.80, 0.55, 0.10) : vec3(0.42, 0.25, 0.55));
	color = mix(color, petals, bloom * 0.80);

	// Under the trees it is dark, with needles.
	float wood = smoothstep(0.18, 0.85, map.b + (tufts - 0.5) * 0.35);
	color = mix(color, mix(moss, needles, smoothstep(0.35, 0.65, patches * 0.6 + tufts * 0.4)) * (0.80 + 0.40 * fine), wood * 0.85);
	if (autumn > 0.0) {
		// Fallen leaves, most of them under the trees.
		float fallen = smoothstep(0.42, 0.66, fine * 0.5 + tufts * 0.5) * (wood * 0.75 + 0.16 * smoothstep(0.5, 0.75, patches));
		color = mix(color, mix(vec3(0.52, 0.20, 0.06), vec3(0.62, 0.38, 0.09), blades), fallen * autumn * 0.80);
	}
	// Steep banks show the earth.
	color = mix(color, earth * (0.75 + 0.5 * strokes), smoothstep(0.80, 0.66, up + (tufts - 0.5) * 0.10));

	// Trodden and tilled earth.
	float bare = smoothstep(0.30, 0.62, map.a + (tufts - 0.5) * 0.30 + (fine - 0.5) * 0.15);
	color = mix(color, mix(earth, dust, 0.55 + 0.3 * patches) * (0.82 + 0.36 * fine), bare * 0.85);
	float edge = map.r * 10.0 - 2.0 + (tufts - 0.5) * 1.1 + (fine - 0.5) * 0.5;
	vec3 way = dust * (0.80 + 0.25 * tufts + 0.20 * fine);
	// Two ruts, and grass between them where it is wide enough.
	way = mix(way, color * 0.9 + dust * 0.12, smoothstep(-1.15, -1.55, edge) * 0.55);
	way = mix(way, earth * 1.05, smoothstep(0.35, 0.0, abs(edge + 0.75)) * 0.35);
	color = mix(color, color * 0.80, smoothstep(1.3, 0.2, edge));
	color = mix(way, color, smoothstep(-0.25, 0.35, edge));

	// The bank: grass, sand with pebbles, wet mud, and the bed below the water.
	float dry_land = map.g * 32.0 - 8.0 + (tufts - 0.5) * 1.8 + (wide - 0.5) * 3.0;
	float pebbles = smoothstep(0.58, 0.72, fine * 0.7 + blades * 0.3);
	vec3 beach = mix(sand * (0.82 + 0.3 * tufts), vec3(0.50, 0.49, 0.47) * (0.7 + 0.6 * blades), pebbles * 0.6);
	beach = mix(mud, beach, smoothstep(-0.3, 1.1, dry_land));
	color = mix(color, color * 0.86 + vec3(0.0, 0.012, 0.0), smoothstep(9.0, 3.0, dry_land));
	color = mix(beach, color, smoothstep(1.6, 3.4, dry_land));
	return color;
}
