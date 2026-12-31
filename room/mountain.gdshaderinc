// The painted mountains around the valley: rock, scree, snow, high meadows and woods. Included by
// materials/surface.gdshaderinc (MOUNTAIN), after room/ground.gdshaderinc, whose meadows go on at their feet.
// Paint of the mesh (dev/props36/range.py): red crests and hollows, green gullies, blue the bare cliff of the falls.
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

/// `paint` is that of the mesh, `pixel` how large a pixel is there, `keeps_snow` how much of fresh snow stays:
/// between firs it is dark even then.
vec3 mountain_color(vec3 p, vec3 normal, vec3 paint, float pixel, out float keeps_snow) {
	keeps_snow = 1.0;
	float high = p.y + 70.0;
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
	color = mix(color, rock_light, smoothstep(0.08, 0.42, crest + (small - 0.5) * 0.12) * 0.62);
	color *= 1.0 + (strokes - 0.5) * 0.34 + (beds - 0.5) * 0.22 + (fine - 0.5) * 0.16;

	// Loose stones gather below the walls and fan out.
	float fans = smoothstep(0.60, 0.74, up + (small - 0.5) * 0.08) * smoothstep(0.42, 0.68, gully + (mid - 0.5) * 0.3) * smoothstep(210.0, 120.0, high);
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
	float lies = (high - snowline) * 0.020 + (up - 0.62) * 1.9 + (gully - 0.5) * 1.15 - crest * 0.55;
	lies += (mid - 0.5) * 0.75 + (small - 0.5) * 0.40 + (fine - 0.5) * 0.14;
	lies = min(lies, (high - snowline + 62.0) * 0.035);
	float soft = 0.05 + 0.05 * smoothstep(0.5, 2.0, pixel);
	float snow = smoothstep(-soft, soft, lies);
	vec3 white = old_snow * (0.90 + 0.10 * smoothstep(-0.2, 0.3, crest) + (strokes - 0.5) * 0.07);
	white = mix(white * vec3(0.80, 0.86, 1.0), white, smoothstep(0.0, 0.35, lies));
	color = mix(color, white, snow);

	// The step the river falls over is wet and mossy.
	vec3 wet = mix(rock_deep * 0.95, vec3(0.16, 0.22, 0.15), smoothstep(0.45, 0.75, small * 0.5 + mid * 0.5 + (up - 0.35) * 0.45)) * (0.55 + 0.5 * strokes + 0.7 * beds);
	return mix(color, wet, smoothstep(0.35, 0.75, paint.b) * smoothstep(100.0, 80.0, high) * 0.9);
}
