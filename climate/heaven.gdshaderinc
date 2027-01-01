// What water sees of sun and moon. The valley's river and lake get a path of glints, the hot tub a picture of the
// disc itself. All four are set by room/room_environment.gd. Needs trips/reality.gdshaderinc.

/// The way to the sun, and half its width in radians. Its light, black while clouds or ridges hide it.
global uniform vec4 sun_way;
global uniform vec4 sun_shine;
/// The same for the moon; alpha of its light is its age: 0 dark, 0.5 full, 1 dark again.
global uniform vec4 moon_way;
global uniform vec4 moon_shine;

/// How much of a light comes back from rough water. A ripple there has to lean just so to throw it to the eye: the
/// less it must lean, the more ripples do. That alone draws the path, long toward the light and narrow across.
/// `wide` is how steep ripples are, `pixel` how large a pixel is there, in meters.
float glitter_path(vec3 place, vec3 to_eye, vec3 to_light, float wide, float passed, float pixel) {
	vec3 between = normalize(to_eye + to_light);
	vec2 lean = between.xz / max(between.y, 0.05);
	vec2 ahead = normalize(to_light.xz);
	float along = dot(lean, ahead) / (wide * 1.35);
	float across = dot(lean, vec2(-ahead.y, ahead.x)) / wide;
	float share = exp(-0.5 * (along * along + across * across));
	if (share < 0.01) {
		return 0.0;
	}
	// Short strokes that lie across the line of sight, each awake for a moment.
	vec2 q = vec2(atan(place.x, -place.z) * 300.0, length(place.xz));
	float strokes = trip_noise(vec3(q * vec2(0.24, 0.21), passed * 0.55)) * 0.58
			+ trip_noise(vec3(q * vec2(0.62, 0.55) + 7.0, passed * 0.9)) * 0.42;
	float close = 1.0 - smoothstep(0.10, 0.45, pixel);
	strokes = mix(strokes, strokes * 0.62 + trip_noise(vec3(q * vec2(2.1, 2.9) + 3.0, passed * 1.3)) * 0.38, close);
	float least = mix(0.74, 0.34, share);
	return smoothstep(least, least + 0.11, strokes) * (0.25 + 0.75 * share) + share * share * 0.16;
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
