// What water sees of sun and moon. The valley's river and lake get a path of glints, the hot tub a picture of the
// disc itself. All four are set by room/room_environment.gd. Needs trips/reality.gdshaderinc.

/// The way to the sun, and half its width in radians. Its light, black while clouds or ridges hide it.
global uniform vec4 sun_way;
global uniform vec4 sun_shine;
/// The same for the moon; alpha of its light is its age: 0 dark, 0.5 full, 1 dark again.
global uniform vec4 moon_way;
global uniform vec4 moon_shine;

/// How much of a light comes back from water with waves on it. To throw the light to the eye, a place has to lean just
/// so (`need`). Real waves say how it does lean; those too fine for a pixel only make it rougher, so the path is a soft
/// sheen from afar and breaks into curved glints up close, without an edge or a flicker anywhere in between.
/// `wide` is how steep the waves are. The path gets its shape from that alone.
float glitter_path(vec3 place, vec3 to_eye, vec3 to_light, float wide, float passed) {
	vec3 between = normalize(to_eye + to_light);
	vec2 need = between.xz / max(between.y, 0.05);
	// Taken here, where all of the water passes, or the edge of the path would show.
	vec2 along_x = dFdx(place.xz);
	vec2 along_y = dFdy(place.xz);
	if (dot(need, need) > wide * wide * 14.0) {
		return 0.0;
	}
	const int WAVES = 13;
	// Calm and ruffled places, and crests that bend, or the waves would march in rows.
	float gusts = 0.65 + 0.70 * trip_noise(vec3(place.xz * 0.045, passed * 0.05));
	vec2 bend = vec2(trip_noise(vec3(place.xz * 0.11, passed * 0.06)), trip_noise(vec3(place.zx * 0.11 + 31.0, passed * 0.06))) * 5.0
			+ vec2(trip_noise(vec3(place.xz * 0.42 + 5.0, passed * 0.11)), trip_noise(vec3(place.zx * 0.42 + 47.0, passed * 0.11))) * 0.9;
	vec2 at = place.xz + bend;
	float steep = wide * gusts * sqrt(2.0 / float(WAVES));
	vec2 leans = vec2(0.0);
	float lost = 0.0;
	float size = 12.0;
	for (int i = 0; i < WAVES; i++) {
		float turn = float(i) * 2.3999 + 0.4;
		float k = TAU / size;
		vec2 way = vec2(cos(turn), sin(turn)) * k;
		float shown = smoothstep(2.4, 0.7, abs(dot(way, along_x)) + abs(dot(way, along_y)));
		leans += way / k * cos(dot(at, way) + passed * sqrt(k) * 1.25 + float(i) * 1.7) * shown;
		lost += 1.0 - shown * shown;
		size *= 0.745;
	}
	lost /= float(WAVES);
	float rough = wide * sqrt(0.030 + 0.60 * lost);
	vec2 off = (need - leans * steep) / rough;
	float share = exp(-0.5 * dot(need, need) / (wide * wide * 1.9));
	return exp(-0.5 * dot(off, off)) * mix(1.25, 0.75, lost) * smoothstep(0.02, 0.35, share);
}

/// Sun and moon as a mirror shows them in this direction: their discs and a little of the glow around them.
vec3 mirrored_lights(vec3 way) {
	vec3 sum = vec3(0.0);
	if (moon_shine.r > 0.001) {
		float off = acos(clamp(dot(way, moon_way.xyz), -1.0, 1.0));
		vec3 side = normalize(cross(moon_way.xyz, vec3(0.0, 1.0, 0.0)));
		vec2 face = vec2(dot(way, side), dot(way, cross(side, moon_way.xyz))) / moon_way.w;
		float turned = moon_shine.a * TAU;
		float lit = smoothstep(-0.06, 0.12, dot(vec3(face, sqrt(max(1.0 - dot(face, face), 0.0))), vec3(sin(turned), 0.0, -cos(turned))));
		float seas = smoothstep(0.42, 0.66, trip_noise(vec3(face * 1.7 + 4.0, 2.0)));
		float full = 1.0 - abs(moon_shine.a - 0.5) * 2.0;
		sum += moon_shine.rgb * (smoothstep(1.0, 0.90, off / moon_way.w) * lit * (0.72 - 0.30 * seas) + full * 0.07 * exp(-max(off - moon_way.w, 0.0) * 11.0));
	}
	if (sun_shine.r > 0.001) {
		float off = acos(clamp(dot(way, sun_way.xyz), -1.0, 1.0));
		sum += sun_shine.rgb * (smoothstep(1.0, 0.85, off / sun_way.w) * 2.2 + 0.22 * exp(-max(off - sun_way.w, 0.0) * 8.0));
	}
	return sum;
}
