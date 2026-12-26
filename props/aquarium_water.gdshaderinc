// The surface of the aquarium's water. Included by the glass, which sees it through itself, and by the
// disc of water below the opening, where there is no glass: both draw the same thing, so no edge shows.
// Include trips/reality.gdshaderinc first. The middle of the globe is the origin.

uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D depths : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 water : source_color = vec3(0.16, 0.50, 0.52);
uniform float globe_radius = 0.5;
/// Height of the water above the middle.
uniform float level = 0.30;
/// How much the water is moving, after a bump or a splash.
uniform float slosh = 0.0;
uniform vec2 slosh_way = vec2(1.0, 0.0);

float leaning() {
	return slosh * sin(TIME * 7.0);
}

float surface_height(vec2 at) {
	return level + leaning() * dot(at, slosh_way);
}

/// How far along a line of sight the surface is. Negative: it never gets there.
float to_surface(vec3 from, vec3 into) {
	float falls = into.y - leaning() * dot(into.xz, slosh_way);
	return abs(falls) < 0.0001 ? -1.0 : (surface_height(from.xz) - from.y) / falls;
}

vec2 ripples(vec2 at) {
	vec3 p = vec3(at * 17.0, TIME * 0.45);
	float here = trip_noise(p) + 0.45 * trip_noise(p * 2.3 + 7.0);
	vec2 slope = vec2(trip_noise(p + vec3(0.15, 0.0, 0.0)) + 0.45 * trip_noise((p + vec3(0.15, 0.0, 0.0)) * 2.3 + 7.0),
			trip_noise(p + vec3(0.0, 0.15, 0.0)) + 0.45 * trip_noise((p + vec3(0.0, 0.15, 0.0)) * 2.3 + 7.0)) - here;
	return slope * (0.42 + slosh * 6.0);
}

/// What one sees of the water when looking down on it at `spot`. `eye` is the way from the eyes to there,
/// `scene` how far away the next solid thing is, `turn` leads from here to the view.
vec3 look_down(vec3 spot, vec3 into, float eye, vec2 uv, mat4 unproject, mat3 turn) {
	vec2 slope = ripples(spot.xz);
	vec3 up = normalize(vec3(-slope.x - leaning() * slosh_way.x, 1.0, -slope.y - leaning() * slosh_way.y));
	vec4 place = unproject * vec4(uv * 2.0 - 1.0, textureLod(depths, uv, 0.0).r, 1.0);
	float scene = length(place.xyz / place.w) - eye;
	vec3 plain = textureLod(screen, uv, 0.0).rgb;
	// Lily pads float on it.
	float below = smoothstep(-0.004, 0.012, scene);
	float along = dot(spot, into);
	float rest = max(-along + sqrt(max(along * along - dot(spot, spot) + globe_radius * globe_radius, 0.0)), 0.0);
	float through = min(rest, max(scene, 0.0));
	vec2 shift = (turn * up - turn * vec3(0.0, 1.0, 0.0)).xy * 0.055 * smoothstep(0.0, 0.25, through);
	vec3 color = mix(textureLod(screen, uv + shift, 0.0).rgb, water * 0.46, 1.0 - exp(-through * 2.3));
	// Light that gathers in the waves.
	vec3 p = vec3(spot.xz * 9.0, 0.0);
	float web = trip_noise(p + vec3(TIME * 0.22, 0.0, TIME * 0.16)) - trip_noise(p * 1.1 + vec3(0.0, TIME * 0.19, 5.0 - TIME * 0.13));
	color += water * pow(1.0 - min(abs(web) * 3.2, 1.0), 4.0) * 0.16;
	color = mix(color, water * 0.62, 0.10);
	// It mirrors the room, as far as one can tell from here: its light, but nothing in it.
	float mirrors = 0.06 + 0.94 * pow(1.0 - clamp(-dot(into, up), 0.0, 1.0), 3.0);
	vec3 room = textureLod(screen, clamp(uv + vec2(slope.x, -slope.y) * 0.4 + vec2(0.0, -0.22), 0.05, 0.95), 5.0).rgb;
	color = mix(color, room * 0.9 + vec3(0.03, 0.05, 0.05), clamp(mirrors * 0.8, 0.0, 0.75));
	float glint = pow(max(dot(reflect(into, up), normalize(vec3(0.35, 0.8, -0.3))), 0.0), 260.0);
	color += vec3(1.0, 0.95, 0.84) * glint * 0.35 * (0.2 + dot(room, vec3(0.5)));
	// It climbs up the glass a little.
	float brink = sqrt(globe_radius * globe_radius - level * level) - length(spot.xz);
	color += vec3(0.55, 0.85, 0.88) * smoothstep(0.014, 0.0, brink) * 0.16;
	return mix(plain, color, below);
}
