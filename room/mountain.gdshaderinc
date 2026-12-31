// The painted mountains around the valley: rock, scree, snow, high meadows and woods. Included by
// materials/surface.gdshaderinc (MOUNTAIN), after room/ground.gdshaderinc, whose meadows go on at their feet.
// Paint of the mesh (dev/props36/range.py): red crests and hollows, green where water runs, blue the bare cliff of the falls,
// alpha ice.
uniform vec3 rock : source_color = vec3(0.37, 0.37, 0.47);
uniform vec3 rock_deep : source_color = vec3(0.20, 0.21, 0.33);
uniform vec3 rock_warm : source_color = vec3(0.54, 0.46, 0.43);
uniform vec3 rock_light : source_color = vec3(0.60, 0.57, 0.62);
uniform vec3 scree : source_color = vec3(0.50, 0.46, 0.46);
uniform vec3 firs : source_color = vec3(0.13, 0.25, 0.20);
uniform vec3 firs_light : source_color = vec3(0.25, 0.37, 0.23);
uniform vec3 old_snow : source_color = vec3(0.90, 0.92, 0.97);
/// Meters above the valley where the woods end, where the meadows do, and where snow stays all summer.
uniform float treeline = 66.0;
uniform float meadowline = 98.0;
uniform float snowline = 176.0;
/// Light on the summits at dawn and at sunset, and the compass angle it comes from. Set by room/room_environment.gd.
global uniform vec4 peak_glow;

/// How much of that a place gets: the higher and the more it faces the sun.
vec3 mountain_glow(vec3 p, vec3 normal) {
	float faces = dot(normal, normalize(vec3(sin(peak_glow.a), 0.25, -cos(peak_glow.a))));
	return peak_glow.rgb * smoothstep(105.0, 250.0, p.y + 70.0) * (0.45 + 0.75 * smoothstep(-0.5, 0.7, faces));
}

/// Firs painted one behind the other, as they look from the tower: x is the light on them, y how dark it is between.
vec2 mountain_firs(vec3 p, float pixel) {
	vec2 q = vec2(atan(p.x, -p.z) * 640.0, p.y + 70.0) / vec2(4.4, 4.0);
	vec2 best = vec2(0.30, 0.65);
	float nearest = 99.0;
	vec2 cell = floor(q);
	for (int i = 0; i < 12; i++) {
		vec2 at = cell + vec2(float(i % 3) - 1.0, float(i / 3) - 2.0);
		vec3 lot = vec3(trip_hash(vec3(at, 1.0)), trip_hash(vec3(at, 2.0)), trip_hash(vec3(at, 3.0)));
		vec2 off = q - at - lot.xy;
		float size = 1.1 + 1.3 * lot.z;
		// The lowest of them stands in front.
		float inside = step(0.0, off.y) * step(abs(off.x), (size - off.y) * 0.36 + 0.05 * sin(off.y * 9.0));
		if (inside > 0.5 && at.y + lot.y < nearest) {
			nearest = at.y + lot.y;
			best = vec2(0.20 + 0.40 * off.y / size - 0.7 * off.x / size + 0.35 * lot.x, 0.55 * smoothstep(0.7, 0.0, off.y));
		}
	}
	return mix(best, vec2(0.45, 0.3), smoothstep(0.8, 2.4, pixel));
}

vec3 mountain_lot(vec3 cell) {
	cell = fract(cell * vec3(0.1031, 0.1030, 0.0973));
	cell += dot(cell, cell.yxz + 33.33);
	return fract((cell.xxy + cell.yxx) * cell.zyx);
}

/// Rock as if hewn: broad planes, each leaning its own way, with edges that are a little worn. xyz is how a
/// plane leans, w its own shade. `p` is measured in planes.
/// `edge` is how sharp the edges between the planes are.
vec4 mountain_planes(vec3 p, float edge) {
	vec3 cell = floor(p - 0.5);
	vec4 sum = vec4(0.0);
	float all = 0.0001;
	for (int i = 0; i < 8; i++) {
		vec3 at = cell + vec3(float(i & 1), float((i >> 1) & 1), float(i >> 2));
		vec3 lot = mountain_lot(at);
		vec3 off = p - at - 0.5 - (lot - 0.5) * 0.75;
		float near = exp(-edge * dot(off, off));
		sum += near * vec4(lot.yzx - 0.5, lot.z);
		all += near;
	}
	return sum / all;
}

/// Rock broken into chunky blocks: pillars that lean, each split into ledges at heights of its own, so that no line
/// runs across the mountain. First how a block leans, then: its own shade, cracks, the lit top of a ledge.
mat3 mountain_blocks(vec3 p) {
	vec2 q = p.xz + vec2(trip_noise(p * 0.45), trip_noise(p * 0.45 + 9.0)) * 1.8;
	vec2 cell = floor(q);
	float first = 9.0;
	float second = 9.0;
	vec3 pillar = vec3(0.0);
	for (int i = 0; i < 9; i++) {
		vec2 at = cell + vec2(float(i % 3) - 1.0, float(i / 3) - 1.0);
		vec3 lot = mountain_lot(vec3(at, 4.0));
		float far = length(q - at - 0.15 - 0.7 * lot.xy);
		if (far < first) {
			second = first;
			first = far;
			pillar = lot;
		} else if (far < second) {
			second = far;
		}
	}
	float y = p.y * mix(0.7, 1.25, pillar.z) + pillar.x * 17.0;
	float along = fract(y);
	vec3 lot = mountain_lot(vec3(floor(y), pillar.xy * 91.0));
	// Some stand wide open, others have grown together.
	float open = 0.35 + 0.65 * smoothstep(0.35, 0.65, trip_noise(p * 0.33 + 5.0));
	float gap = 1.0 - smoothstep(0.02, 0.16, second - first);
	float under = 1.0 - smoothstep(0.0, 0.20, along);
	vec3 looks = vec3(lot.y * 0.6 + pillar.y * 0.4 - 0.5, max(gap, under * 0.8) * open, smoothstep(0.66, 0.92, along) * (1.0 - gap) * open);
	return mat3((lot - 0.5) * vec3(1.0, 0.7, 1.0), looks, vec3(0.0));
}

/// `paint` is that of the mesh, `pixel` how large a pixel is there, `keeps_snow` how much of fresh snow stays:
/// between firs it is dark even then.
/// `normal` comes back with the planes of the rock in it.
vec3 mountain_color(vec3 p, inout vec3 normal, vec4 paint, float pixel, out float keeps_snow) {
	keeps_snow = 1.0;
	float high = p.y + 70.0;
	float lie = normal.y;
	float ice = smoothstep(0.30, 0.55, paint.a);
	// The steeper, the more it is bare rock, broken along its beds.
	float bare = smoothstep(0.93, 0.74, lie) * (1.0 - ice);
	vec3 bent = p + (vec3(trip_noise(p * 0.05), trip_noise(p * 0.05 + 7.0), trip_noise(p * 0.05 + 13.0)) - 0.5) * 9.0;
	bent.y += bent.x * 0.10 - bent.z * 0.06;
	vec4 broad = mountain_planes(bent * vec3(0.040, 0.036, 0.040), 11.0);
	vec4 less = mix(vec4(0.0, 0.0, 0.0, 0.5), mountain_planes(bent * vec3(0.13, 0.095, 0.13) + 5.0, 14.0), 1.0 - smoothstep(1.6, 3.6, pixel));
	vec4 least = mix(vec4(0.0, 0.0, 0.0, 0.5), mountain_planes(bent * vec3(0.46, 0.36, 0.46) + 11.0, 22.0), 1.0 - smoothstep(0.5, 1.1, pixel));
	normal = normalize(normal + (broad.xyz * 0.95 + less.xyz * 0.48 + least.xyz * 0.34) * vec3(1.0, 0.8, 1.0) * bare);
	float hewn = ((broad.w - 0.5) * 0.9 + (less.w - 0.5) * 0.55 + (least.w - 0.5) * 0.25) * bare;
	// Blocks of three sizes: the largest for the eye, the others for the telescope. Each is there once a pixel is
	// small enough to show it.
	vec2 cut = vec2(0.0);
	vec4 block = vec4(0.0);
	float size = 0.21;
	for (int i = 0; i < 3; i++) {
		float there = 1.0 - smoothstep(0.20, 0.46, pixel * size);
		if (there <= 0.0) {
			break;
		}
		vec3 at = bent * size + vec3(37.0 * float(i));
		mat3 one = mountain_blocks(at);
		float share = there * (0.85 - 0.22 * float(i));
		block += vec4(one[0], one[1].x) * share;
		cut += one[1].yz * share;
		size *= 3.3;
	}
	cut = min(cut, vec2(1.0));
	normal = normalize(normal + (block.xyz * 0.62 + vec3(0.0, cut.y * 0.30 - cut.x * 0.15, 0.0)) * bare);
	hewn += block.w * 0.75 * bare;
	float close = 1.0 - smoothstep(0.14, 0.32, pixel);
	float up = normal.y;
	float wide = trip_noise(p * 0.011 + 3.0);
	float mid = trip_noise(p * 0.043 + 9.0);
	float small = trip_noise(p * 0.15);
	float fine = mix(0.5, trip_noise(p * 0.55), 1.0 - smoothstep(0.5, 1.6, pixel));
	float crest = paint.r - 0.5;
	float gully = paint.g;

	// Rock: broad planes, laid on in strokes, warm where it is worn, cool and deep in the folds.
	float beds = trip_noise(vec3(p.x * 0.012, p.y * 0.115 + p.x * 0.022 + mid * 1.4, p.z * 0.012));
	float strokes = trip_noise(vec3(p.x * 0.16, p.y * 0.035, p.z * 0.16) + mid * 1.2);
	vec3 color = mix(rock, rock_warm, smoothstep(0.48, 0.80, wide * 0.55 + beds * 0.45) * 0.75);
	color = mix(color, rock_deep, clamp(smoothstep(0.05, -0.32, crest) * 0.75 + smoothstep(0.55, 0.30, beds) * 0.22, 0.0, 1.0));
	color = mix(color, rock_light, smoothstep(0.08, 0.42, crest + (small - 0.5) * 0.12) * 0.42);
	color *= 1.0 + (strokes - 0.5) * 0.22 + (beds - 0.5) * 0.22 + (fine - 0.5) * 0.16 + hewn * 0.34;
	// What faces the sky is lighter, what hangs over is deep: the form shows even without sun.
	color *= mix(1.0, 0.70 + 0.52 * smoothstep(-0.15, 0.95, up), bare);
	color *= 1.0 + (0.12 * cut.y - 0.42 * cut.x) * bare;
	float level = up;
	up = mix(lie, up, 0.35);

	// Loose stones gather below the walls and fan out.
	float fans = smoothstep(0.60, 0.74, up + (small - 0.5) * 0.08) * smoothstep(0.30, 0.60, gully + (mid - 0.5) * 0.3) * smoothstep(210.0, 120.0, high);
	color = mix(color, scree * (0.82 + 0.36 * fine), fans * 0.8);

	// High meadows climb the gentler backs, woods the lower slopes with a ragged edge.
	float ragged = (mid - 0.5) * 46.0 + (wide - 0.5) * 34.0 + (small - 0.5) * 12.0 - crest * 26.0;
	float green = smoothstep(meadowline + 9.0, meadowline - 9.0, high + ragged) * smoothstep(0.55, 0.70, up + (small - 0.5) * 0.10);
	if (green > 0.0) {
		vec3 meadow = ground_color(p, max(up, 0.90), pixel);
		meadow = mix(meadow, grass_dry * 0.85, 0.35 * smoothstep(30.0, 90.0, high));
		color = mix(color, meadow, green);
	}
	float woods = smoothstep(treeline + 5.0, treeline - 5.0, high + ragged * 0.8 + (fine - 0.5) * 8.0) * smoothstep(0.50, 0.60, up + (small - 0.5) * 0.10);
	woods *= smoothstep(0.30, 0.42, wide * 0.45 + mid * 0.55 + smoothstep(16.0, 34.0, high) * 0.10);
	if (woods > 0.0) {
		vec2 tips = mountain_firs(p, pixel);
		vec3 wood = mix(firs, firs_light, tips.x * 0.75) * (0.86 + 0.30 * mid);
		color = mix(color, wood * (1.0 - 0.45 * tips.y), woods);
		keeps_snow = mix(1.0, clamp(0.30 + 1.0 * tips.x - 0.6 * tips.y, 0.0, 0.92), woods);
	}

	// Snow lies on whatever is level enough up there and fills the gullies further down. Its edge is a
	// brushstroke, blue where it is thin.
	float lies = (high - snowline) * 0.021 + (mix(lie, level, 0.40) - 0.62) * 2.3 + (gully - 0.35) * 0.80 - crest * 0.25;
	lies += (mid - 0.5) * 0.50 + (small - 0.5) * 0.25 + (fine - 0.5) * 0.14;
	lies += (cut.y * 0.20 - cut.x * 0.16 + block.w * 0.22) * bare;
	lies = min(lies, (high - snowline + 62.0) * 0.035);
	float soft = mix(0.05, 0.018, close) + 0.05 * smoothstep(0.5, 2.0, pixel);
	float snow = smoothstep(-soft, soft, lies);
	vec3 white = old_snow * (0.90 + 0.10 * smoothstep(-0.2, 0.3, crest) + (strokes - 0.5) * 0.07);
	white = mix(white * vec3(0.80, 0.86, 1.0), white, smoothstep(0.0, 0.35, lies));
	color = mix(color, white, snow);
	normal = normalize(mix(normal, vec3(normal.x, max(normal.y, lie), normal.z), snow * 0.5));
	if (close > 0.0) {
		// Wind has combed the snow.
		float combed = trip_noise(vec3(p.x * 0.5 + p.y * 0.4, p.y * 2.4, p.z * 0.5) + small * 2.0) - 0.5;
		float grain = trip_noise(p * vec3(2.2, 5.0, 2.2)) - 0.5;
		normal = normalize(normal + vec3(combed * 0.5, grain * 0.4, combed * 0.3) * snow * close);
		color *= 1.0 + (combed * 0.10 + grain * 0.06) * snow * close;
	}

	// Glaciers: old blue ice, white where snow stays on it, torn across the way it flows, with stones along its edge.
	if (paint.a > 0.02) {
		float bow = high + (mid - 0.5) * 16.0 + (small - 0.5) * 5.0;
		float torn = max(0.5 + 0.5 * sin(bow * 1.05), 0.5 + 0.5 * sin(bow * 0.47 + small * 5.0));
		float gape = smoothstep(0.80, 0.97, torn) * smoothstep(0.36, 0.56, small * 0.6 + mid * 0.5) * (1.0 - smoothstep(0.9, 2.4, pixel) * 0.6);
		vec3 blue = mix(vec3(0.60, 0.76, 0.88), vec3(0.86, 0.92, 0.97), smoothstep(0.30, 0.66, mid * 0.6 + small * 0.4 + (high - 175.0) * 0.004));
		blue = mix(blue, vec3(0.20, 0.42, 0.60), gape * 0.85);
		blue = mix(blue, vec3(0.34, 0.60, 0.76), smoothstep(0.80, 0.55, lie) * 0.65);
		if (close > 0.0) {
			float split = abs(trip_noise(vec3(p.x * 0.35, bow * 1.1, p.z * 0.35) + 3.0) - 0.5);
			blue *= 1.0 - 0.42 * (1.0 - smoothstep(0.0, 0.07, split)) * close;
			blue *= 1.0 + (trip_noise(p * vec3(1.6, 3.2, 1.6)) - 0.5) * 0.28 * close;
		}
		float rubble = smoothstep(0.62, 0.36, paint.a) * smoothstep(0.02, 0.30, paint.a);
		blue = mix(blue, scree * (0.62 + 0.5 * small), rubble * 0.9);
		blue *= 0.90 + 0.20 * fine;
		color = mix(color, blue, max(ice, rubble * 0.85));
		// Swollen between its cracks.
		normal = normalize(normal + vec3(small - 0.5, cos(bow * 1.05) * 0.28, fine - 0.5) * ice * 0.8);
	}

	// The step the river falls over is wet and mossy.
	vec3 wet = mix(mix(rock_deep, rock, 0.45) * (0.75 + 0.9 * hewn + 0.5 * max(level, 0.0)), vec3(0.16, 0.22, 0.15), smoothstep(0.45, 0.75, small * 0.5 + mid * 0.5 + (up - 0.35) * 0.45)) * (0.55 + 0.5 * strokes + 0.7 * beds);
	return mix(color, wet, smoothstep(0.35, 0.75, paint.b) * smoothstep(100.0, 80.0, high) * 0.9);
}
