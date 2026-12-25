shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
// For the sides of the holes that the train goes through: the tunnels behind them are drawn instead.

void vertex() {
	POSITION = vec4(2.0, 2.0, 2.0, 1.0);
}
