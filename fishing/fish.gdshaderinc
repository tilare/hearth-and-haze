// How fish move, for their skin and their fins alike, so that both stay together. The nose points along -Z,
// everything is in meters on the hook. Made for the models of dev/props36/make_fish.py.

uniform vec3 albedo : source_color = vec3(0.8);
/// How far the tail swings, compared to how far back it is, and from where on the body gives.
uniform float wave = 0.22;
uniform float waves_per_meter = 13.0;
uniform float still = -0.06;
/// Fins at the sides: how far out they begin, and how much they fan.
uniform float side_fins = 0.05;
uniform float fanning = 0.25;
/// Wings, as of a ray.
uniform float flapping = 0.0;
/// Around where it swells when frightened, and by how much. 0: it does not.
uniform vec3 middle = vec3(0.0);
uniform float swelling = 0.0;

/// Set by whoever moves the fish. On the hook it stays 0, and the fish wriggles by itself.
instance uniform float beat = 0.0;
/// Curves the whole body, in a turn.
instance uniform float bend = 0.0;
/// How strongly it shines, for those that do.
instance uniform float glow = 0.6;
instance uniform float puffed = 0.0;

void swim(inout vec3 place, inout vec3 normal, float spine) {
	if (swelling > 0.0) {
		vec3 out_from = place - middle;
		// Less around the eyes, which keep their size.
		float near = out_from.z < 0.0 ? 1.0 - smoothstep(0.014, 0.080, -out_from.z) : 1.0 - smoothstep(0.045, 0.085, out_from.z);
		vec3 way = normalize(out_from + vec3(0.0001));
		// Spines lie flat as long as nobody taps the glass.
		place += way * (puffed * swelling * near - (1.0 - puffed) * spine * 0.011);
	}
	float swing = beat > 0.0 ? beat : TIME * 9.0;
	float back = max(place.z - still, 0.0);
	float phase = swing - place.z * waves_per_meter;
	float slope = (sin(phase) - cos(phase) * waves_per_meter * back) * wave + 2.0 * bend * back;
	place.x += sin(phase) * back * wave + bend * back * back;
	normal.z -= slope * normal.x;
	float beyond = max(abs(place.x) - side_fins, 0.0);
	place.y += sin(swing * 0.55 + place.z * 18.0) * beyond * fanning;
	if (flapping > 0.0) {
		float lift = sin(swing * 0.5 - abs(place.x) * 7.0 - place.z * 5.0);
		place.y += lift * place.x * place.x * flapping;
		normal.x -= 2.0 * lift * place.x * flapping * normal.y;
	}
	normal = normalize(normal);
}
