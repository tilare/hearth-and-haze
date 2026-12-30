shader_type spatial;
// The same as smooth.gdshader, worn while Wisecaps last: see trips/living_room.gd.
render_mode cull_disabled;
// Smooth things with their colors painted on, as made by dev/props33/make.py. The fourth number
// of the paint says how much a place glows.
#define PAINTED
#define ALIVE
#include "res://materials/surface.gdshaderinc"
