// The sun and everything it sets alight, for climate/sky.gdshader: by day a glare, low over the land a globe of slow
// fire, seen through warm air; gold, coral and violet over the sky; rays that clouds and ridges cut.
// Needs climate/clouds.gdshaderinc.

/// Half the width of the sun, in radians.
const float SUN_SIZE = 0.038;
/// How much of the sky burns: 0 by day and by night, 1 at sunset. Set by room/room_environment.gd.
uniform float fire : hint_range(0.0, 1.0) = 0.0;
/// 0 while the sun stands over the land, 1 once it is well below.
uniform float afterglow : hint_range(0.0, 1.0) = 0.0;
/// From there on the night comes: 0 at first, 1 when only an ember is left on the horizon.
uniform float dusk : hint_range(0.0, 1.0) = 0.0;
/// How high the mountains stand, in radians, along the compass from -SKYLINE_HALF to SKYLINE_HALF (room/skyline.gd).
uniform sampler2D skyline : filter_linear, repeat_disable;
const float SKYLINE_HALF = 1.2;

/// Where the moon stands before it, in half widths of the sun (climate/sun.gd), and how total that is.
uniform vec3 sun_moon = vec3(99.0, 0.0, 0.0);
/// How much of it is hidden.
uniform float sun_hidden : hint_range(0.0, 1.0) = 0.0;
uniform float sun_green : hint_range(0.0, 1.0) = 0.0;
uniform float sun_dogs : hint_range(0.0, 1.0) = 0.0;
/// The dark glass of the telescope, and by how much everything is dimmed behind it.
uniform float dark_glass : hint_range(0.0, 1.0) = 0.0;
uniform float glass_dims = 1.0;
/// How far the sun has turned, in radians.
uniform float sun_turned = 0.0;
const float SUN_MOON_WIDE = 1.16;

// Darker and purer than they look: the tone curve of the game bleaches whatever is bright.
const vec3 SUN_GOLD = vec3(0.74, 0.195, 0.010);
const vec3 SUN_CORAL = vec3(0.66, 0.085, 0.022);
const vec3 SUN_ROSE = vec3(0.30, 0.040, 0.085);
const vec3 SUN_VIOLET = vec3(0.070, 0.032, 0.165);

/// Gold beside the sun, then coral, then rose, violet where the sky has its back to it.
vec3 fire_color(float reach) {
	vec3 color = mix(SUN_GOLD, SUN_CORAL, smoothstep(0.10, 0.52, reach));
	color = mix(color, SUN_ROSE, smoothstep(0.50, 1.05, reach));
	return mix(color, SUN_VIOLET, smoothstep(1.00, 1.75, reach));
}

/// How far a place in the sky is from the fire: the colors lie along the horizon, and draw together after sunset.
float fire_reach(vec3 dir, float sun_angle) {
	return sun_angle * 0.72 + max(dir.y, 0.0) * 0.95 + afterglow * 0.16 + dusk * 0.45;
}

vec3 fire_sky(vec3 dir, vec3 color, float sun_angle) {
	float reach = fire_reach(dir, sun_angle);
	float height = max(dir.y, 0.0);
	float much = mix(0.90, 0.45, smoothstep(0.15, 1.5, reach)) * smoothstep(1.05, 0.10, height);
	// On the far side the shadow of the earth stands under a band of rose.
	float away = smoothstep(1.5, 2.6, sun_angle);
	vec3 tone = mix(fire_color(reach), mix(vec3(0.075, 0.070, 0.19), vec3(0.34, 0.085, 0.13), smoothstep(0.03, 0.16, height) * smoothstep(0.50, 0.18, height)), away);
	return mix(color, tone * mix(1.0, 0.50, afterglow) * mix(1.0, 0.16, dusk), much * fire);
}

/// The disc itself: x and y on its face, already bent by the air; alpha is how solid.
vec4 sun_face(vec3 dir, vec3 beside, vec3 over, vec3 to_sun, vec3 light, float now) {
	// Mornings keep more of the glare.
	float low = smoothstep(0.42, 0.20, to_sun.y) * min(fire * 1.5, 1.0);
	vec2 at = vec2(dot(dir, beside), dot(dir, over)) / SUN_SIZE;
	// Near the land the air presses it flat, from below most of all, and its rim shivers.
	float near_land = smoothstep(0.26, 0.02, to_sun.y);
	at.y *= 1.0 + near_land * (at.y < 0.0 ? 0.20 : 0.07);
	float shiver = noise(vec2(dir.y * 260.0, now * 0.55)) - 0.5 + 0.5 * (noise(vec2(dir.y * 620.0 + 9.0, now * 0.9)) - 0.5);
	at.x += shiver * 0.16 * near_land * smoothstep(0.75, -0.75, at.y) * sign(at.x) * smoothstep(0.1, 0.6, abs(at.x));
	float off = length(at);
	float soft = mix(0.30, 0.035, max(low, smoothstep(0.15, 0.6, sun_hidden)));
	float solid = smoothstep(1.0, 1.0 - soft, off);
	if (solid <= 0.0) {
		return vec4(0.0);
	}
	float front = sqrt(max(1.0 - off * off, 0.0));
	// Slow fire: grains that well up and sink, smaller toward the rim because it is a ball.
	vec2 ball = at * (1.0 + 0.55 * (1.0 - front));
	vec2 stir = vec2(noise(ball * 2.1 + now * 0.020), noise(ball * 2.1 + 17.0 - now * 0.017));
	float grain = fbm(ball * 4.2 + stir * 1.8 + now * 0.012);
	float fine = puffs(ball * 9.0 + stir * 1.4);
	float boil = (grain - 0.5) * 1.1 + (fine - 0.5) * 0.28;
	vec3 day = light * mix(3.0, 5.5, front);
	float red = smoothstep(0.24, 0.02, to_sun.y);
	vec3 heart = mix(vec3(5.2, 2.15, 0.16), vec3(3.9, 0.98, 0.030), red);
	vec3 rim = mix(vec3(1.9, 0.36, 0.010), vec3(1.0, 0.060, 0.004), red);
	vec3 ember = mix(rim, heart, clamp(pow(front, 0.95) + boil * mix(0.35, 0.95, front), 0.0, 1.1));
	return vec4(mix(day, ember, low), solid);
}

/// Glare around the disc: tight and white by day, wide and golden while it is low.
vec3 sun_glare(float sun_angle, float low, vec3 light) {
	float off = max(sun_angle - SUN_SIZE, 0.0);
	vec3 day = light * (exp(-off * 30.0) * 1.10 + exp(-sun_angle * 7.0) * 0.20);
	vec3 evening = vec3(1.0, 0.33, 0.03) * (exp(-off * 24.0) * 0.30 + exp(-sun_angle * 5.0) * 0.20);
	return mix(day, evening, low);
}

/// Rays from the sun outward. `turn` is the way around it. What stands between, cloud or ridge, puts them out.
float sun_rays(vec3 dir, vec3 to_sun, float sun_angle, vec2 around, float now, float drift, float edge) {
	float rays = noise(around * 4.2 + now * 0.013 + 20.0) * 0.6 + noise(around * 9.0 - now * 0.021 + 40.0) * 0.4;
	rays = smoothstep(0.34, 0.76, rays);
	float passed = 0.0;
	for (int i = 0; i < 4; i++) {
		vec3 on_way = normalize(mix(to_sun, dir, (float(i) + 0.4) * 0.22));
		on_way.y = max(on_way.y, 0.03);
		vec2 p = cloud_place(on_way, drift);
		float field = noise(p) * 0.52 + noise(p * 2.1 + 5.0 + noise(p * 0.7) * 1.5) * 0.28 + 0.10;
		passed += 1.0 - smoothstep(edge - 0.02, edge + 0.12, field);
	}
	rays *= 0.25 + 0.75 * passed * 0.25;
	// The later a ray comes free of the mountains, the less is left of it.
	float free = 0.0;
	float compass = atan(to_sun.x, -to_sun.z);
	float height = asin(clamp(to_sun.y, -1.0, 1.0));
	for (int i = 0; i < 5; i++) {
		vec2 at = vec2(compass, height) + around * (0.03 + 0.045 * float(i));
		float ridge = texture(skyline, vec2(at.x / (2.0 * SKYLINE_HALF) + 0.5, 0.5)).r;
		free += smoothstep(-0.012, 0.012, at.y - ridge);
	}
	rays *= 0.12 + 0.88 * free * 0.2;
	return rays * exp(-sun_angle * 2.3) * smoothstep(1.3, 0.8, sun_angle) * smoothstep(SUN_SIZE * 0.7, SUN_SIZE * 1.5, sun_angle);
}

/// Long thin banks of cloud low over the evening, x how solid and y how much of an edge.
vec2 evening_banks(vec3 dir, float drift) {
	float compass = atan(dir.x, -dir.z);
	float height = dir.y + 0.010 * sin(compass * 5.0 + 1.0) + 0.006 * sin(compass * 13.0);
	float shape = noise(vec2(compass * 3.1 + drift * 0.7, height * 42.0)) * 0.62
			+ noise(vec2(compass * 9.0 + drift * 1.1, height * 95.0 + 4.0)) * 0.28
			+ noise(vec2(compass * 31.0 + drift * 1.6, height * 210.0)) * 0.10;
	shape *= smoothstep(0.02, 0.07, dir.y) * smoothstep(0.42, 0.20, dir.y);
	float solid = smoothstep(0.55, 0.68, shape);
	return vec2(solid, solid * (1.0 - smoothstep(0.62, 0.76, shape)));
}

// ---- Special days, and the sun through dark glass

/// 1 where the moon is in front.
float sun_shadow(vec2 at) {
	return smoothstep(SUN_MOON_WIDE + 0.012, SUN_MOON_WIDE - 0.012, distance(at, sun_moon.xy));
}

/// The silver crown one only sees while all of the sun is hidden: long streamers, longest along its waist.
vec3 sun_corona(vec2 at, float now) {
	float off = length(at);
	vec2 way = at / max(off, 0.001);
	float streamers = noise(way * 3.1 + 11.0) * 0.55 + noise(way * 8.0 + 3.0 + now * 0.01) * 0.30 + noise(way * 21.0 + 9.0) * 0.15;
	float reach = mix(0.45, 1.9, smoothstep(0.30, 0.75, streamers)) * mix(0.75, 1.35, way.x * way.x);
	float out_there = max(off - 1.0, 0.0);
	float crown = exp(-out_there / reach * 1.9) * (0.35 + 0.65 * streamers) + exp(-out_there * 4.5) * 0.9;
	vec3 color = vec3(0.74, 0.82, 1.0) * crown * 0.95;
	// A hem of rose right at the edge.
	color *= 1.0 - sun_shadow(at);
	return color + (1.0 - sun_shadow(at)) * vec3(1.5, 0.22, 0.30) * exp(-out_there * 26.0) * (0.35 + 0.65 * noise(way * 9.0 + 30.0));
}

/// The last point of the sun beside the moon, and the first one after: one bright bead.
float sun_bead(vec2 at) {
	float apart = length(sun_moon.xy);
	float there = smoothstep(0.10, 0.17, apart) * smoothstep(0.42, 0.20, apart);
	return there * exp(-distance(at, -sun_moon.xy / max(apart, 0.001)) * 3.6);
}

/// Two bright false suns beside the real one, and the pale ring they stand on, drawn by crystals of ice.
vec3 sun_ice(vec3 dir, vec3 to_sun, float sun_angle) {
	const float RING = 0.384;
	float out_there = sun_angle - RING;
	float level = (dir.y - to_sun.y) / 0.040;
	float beside = exp(-level * level);
	// Red turns toward the sun, blue away from it, and a white tail follows.
	vec3 off = (vec3(out_there) - vec3(-0.012, 0.004, 0.021)) / 0.0145;
	vec3 colors = exp(-off * off) * vec3(1.15, 0.85, 0.95);
	vec3 dog = colors * 1.15 + vec3(0.75, 0.78, 0.85) * smoothstep(0.0, 0.03, out_there) * exp(-max(out_there, 0.0) * 13.0) * 0.38;
	vec3 ring = smoothstep(vec3(-0.020, -0.014, -0.008), vec3(0.006, 0.012, 0.018), vec3(out_there)) * exp(-max(out_there, 0.0) * 15.0);
	return dog * beside * 1.5 + ring * vec3(0.20, 0.19, 0.20);
}

/// A dark spot: how deep in its heart, and how much of the streaked hem around that.
vec2 sun_spot(vec2 off, float size, float lot) {
	float far = length(off) / size;
	float turn = atan(off.y, off.x);
	vec2 way = vec2(cos(turn), sin(turn));
	float ragged = (noise(way * 2.6 + lot * 17.0) - 0.5) * 0.40 + (noise(way * 7.0 + lot * 31.0) - 0.5) * 0.16;
	float streaks = noise(way * 15.0 + lot * 5.0);
	return vec2(smoothstep(0.52, 0.38, far + ragged * 0.6), smoothstep(1.10, 0.80, far + ragged + (streaks - 0.5) * 0.12) * (0.78 + 0.22 * streaks));
}

/// An arc with round ends, from the paws around to the back.
float sun_cat_tail(vec2 off) {
	const float MIDDLE = -1.15;
	const float HALF = 1.45;
	const float FAR = 0.80;
	vec2 at = vec2(-off.x * sin(MIDDLE) + off.y * cos(MIDDLE), off.x * cos(MIDDLE) + off.y * sin(MIDDLE));
	at.x = abs(at.x);
	vec2 tip = vec2(sin(HALF), cos(HALF));
	return (tip.y * at.x > tip.x * at.y ? distance(at, tip * FAR) : abs(length(at) - FAR)) - 0.095;
}

/// One spot has the shape of a cat, curled up asleep. All others turn with the sun; it has not moved.
float sun_cat(vec2 off) {
	off = mat2(vec2(0.98, 0.17), vec2(-0.17, 0.98)) * off;
	float body = length((off - vec2(0.08, -0.06)) * vec2(0.92, 1.06)) - 0.60;
	float head = length(off - vec2(-0.44, 0.20)) - 0.35;
	// Body and head run into each other like fur.
	float near = clamp(0.5 + 0.5 * (head - body) / 0.10, 0.0, 1.0);
	float cat = mix(head, body, near) - 0.10 * near * (1.0 - near);
	vec2 ear = off - vec2(-0.63, 0.47);
	float ears = max(abs(ear.x + ear.y * 0.20) * 1.25 + ear.y * 0.62 - 0.17, -ear.y - 0.12);
	ear = off - vec2(-0.27, 0.49);
	ears = min(ears, max(abs(ear.x - ear.y * 0.12) * 1.25 + ear.y * 0.62 - 0.17, -ear.y - 0.12));
	// The tail comes around in front, with a thin gap of light before it.
	return min(min(cat, ears), sun_cat_tail(off - vec2(0.06, -0.06)));
}

/// Its face as the dark glass shows it. Reaches past the edge, where arcs of fire stand. `at` runs from -1 to 1.
vec4 sun_through_glass(vec2 at, float now) {
	float off = length(at);
	vec2 way = at / max(off, 0.001);
	float turn = atan(at.y, at.x);
	if (off > 1.0) {
		float out_there = off - 1.0;
		float hem = exp(-out_there * 42.0) * (0.35 + 0.65 * noise(vec2(turn * 46.0, out_there * 16.0 - now * 0.10)));
		float arcs = 0.0;
		for (int i = 0; i < 5; i++) {
			float lot = hash(vec2(float(i), 7.0));
			float beside = atan(sin(turn - lot * 1.1 - float(i) * 1.257), cos(turn - lot * 1.1 - float(i) * 1.257));
			// Each grows and sinks again, one after the other.
			float life = 0.5 + 0.5 * sin(now * 0.030 * (0.7 + lot) + float(i) * 2.1);
			float size = (0.10 + 0.12 * hash(vec2(float(i), 19.0))) * (0.40 + 0.60 * life);
			vec2 here = vec2(beside * (0.55 + 0.35 * lot) + out_there * (lot - 0.5) * 0.7, out_there * (1.0 + 0.5 * lot));
			float high = length(here) / size;
			float along = atan(here.y, here.x);
			// Threads of fire that follow the arch from one foot to the other.
			float threads = noise(vec2(high * 17.0 + lot * 40.0, along * 1.3 + now * 0.05)) * 0.6 + noise(vec2(high * 38.0 + lot * 70.0, along * 2.2 - now * 0.08)) * 0.4;
			float arch = smoothstep(1.06, 0.88, high + (threads - 0.5) * 0.16) * smoothstep(0.42, 0.72, high);
			arcs += arch * smoothstep(0.22, 0.70, threads) * (0.45 + 0.75 * life) + 0.10 * life * smoothstep(1.0, 0.3, high);
		}
		float solid = clamp(hem + arcs, 0.0, 1.0);
		return vec4(mix(vec3(0.75, 0.055, 0.010), vec3(0.90, 0.13, 0.010), solid), solid);
	}
	float front = sqrt(max(1.0 - off * off, 0.0));
	// Grains that well up between darker lanes, in three sizes.
	vec2 ball = at * (1.0 + 0.55 * (1.0 - front));
	vec2 stir = vec2(noise(ball * 5.0 + now * 0.030), noise(ball * 5.0 + 17.0 - now * 0.026)) - 0.5;
	float broad = fbm(ball * 6.0 + stir * 1.2 + now * 0.008) - 0.5;
	float grains = puffs(ball * 24.0 + stir * 2.6) * 0.62 + puffs(ball * 51.0 + stir * 4.0 + 7.0) * 0.38;
	float shine = pow(front, 0.55) * 0.86 + broad * 0.42 + (grains - 0.52) * 0.55;

	// Spots in two belts, carried around by its turning.
	vec3 ground = vec3(at, front);
	float dark = 0.0;
	float hem = 0.0;
	float bright = 0.0;
	for (int i = 0; i < 9; i++) {
		float lot = hash(vec2(float(i), 3.0));
		float second = hash(vec2(float(i), 11.0));
		float around = float(i) * 0.698 + lot * 0.5 + sun_turned;
		float up = (i % 2 == 0 ? 1.0 : -1.0) * mix(0.14, 0.46, second);
		vec3 middle = vec3(sin(around) * cos(up), sin(up), cos(around) * cos(up));
		if (middle.z < 0.02) {
			continue;
		}
		vec3 east = normalize(cross(vec3(0.0, 1.0, 0.0), middle));
		vec2 there = vec2(dot(ground, east), dot(ground, cross(middle, east)));
		if (dot(ground, middle) < 0.5) {
			continue;
		}
		// None comes too near to the one that has not moved.
		float size = mix(0.040, 0.105, lot * lot) * smoothstep(0.20, 0.32, distance(middle.xy, vec2(0.34, -0.36)));
		if (size < 0.004) {
			continue;
		}
		vec2 spot = max(sun_spot(there, size, lot), max(sun_spot(there - vec2(size * 1.7, size * 0.35), size * 0.46, second), sun_spot(there - vec2(size * 2.4, -size * 0.3), size * 0.26, lot + 0.4)));
		dark = max(dark, spot.x);
		hem = max(hem, spot.y);
		bright += exp(-dot(there, there) / (size * size * 7.0)) * 0.20;
	}
	vec2 by_cat = (at - vec2(0.34, -0.36)) / 0.10;
	if (dot(by_cat, by_cat) < 4.0) {
		float cat = sun_cat(by_cat);
		dark = max(dark, smoothstep(0.05, -0.05, cat));
		hem = max(hem, smoothstep(0.26, 0.05, cat + (noise(by_cat * 7.0) - 0.5) * 0.14) * 0.6);
	}
	// Bright veins around the spots show best toward the edge.
	shine += bright * (1.0 - front * 0.6) * (0.4 + 1.2 * noise(ball * 31.0 + stir * 3.0));
	vec3 color = mix(vec3(0.42, 0.045, 0.006), vec3(0.72, 0.135, 0.008), smoothstep(0.0, 0.55, shine));
	color = mix(color, vec3(1.25, 0.43, 0.035), smoothstep(0.45, 1.15, shine));
	color *= mix(1.0, 0.34, hem * (1.0 - dark));
	color = mix(color, vec3(0.055, 0.010, 0.004), dark * 0.96);
	return vec4(color, 1.0);
}
