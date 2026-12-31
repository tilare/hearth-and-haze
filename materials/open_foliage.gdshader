shader_type spatial;
// foliage.gdshader while Star Tincture has the roof open, and the land may break: see trips/open_sky.gd.
render_mode cull_disabled;
#define TINTED
#define FOLIAGE
#define OPEN
#include "res://materials/surface.gdshaderinc"
