extends "shot80.gd"
# The candles of the club: on the tables and in the jar. SHOT=shot82 bash dev/snap.sh
func candles82(_a) -> void:
	await in74("night"); await skip74(4, 20); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); await secs(1)
	await c74(V(-1.18,.55,-.24), V(-1.265,.505,-.34), 40, "ca_cup"); await c74(V(-.42,.545,.90), V(-.34,.505,1.02), 42, "ca_bean"); await c74(V(-.33,.13,.90), V(-.40,.07,1.04), 45, "ca_sofa"); await c74(V(-.40,.17,.55), V(-.42,.06,1.12), 60, "ca_seats")
	pl.global_position = c.to_global(V(-1.9,.13,-.62)); await secs(1); await c74(V(-1.98,.195,-.58), V(-2.10,.155,-.62), 45, "ca_jar"); await c74(V(-1.78,.30,-.62), V(-2.3,.17,-.62), 80, "ca_jarin")
func floor82(_a) -> void:
	await in74("night"); await skip74(4, 20); var c = club79(); pl.global_position = c.to_global(V(-1.25,.004,.95)); await secs(1)
	await c74(V(-.55,.144,.50), V(-.30,.0,.25), 65, "fl_near"); await c74(V(-.35,.04,.42), V(-.22,.0,.25), 50, "fl_close")
