extends "shot57.gd"
# legs57.gd: how far the legs stick out of the robe in every gait, in cm, and how far the feet slide. bash dev/run.sh does it, headless too
const GAITS := {"walk": Vector3(0,0,-2.1), "run": Vector3(0,0,-3.5), "back": Vector3(0,0,1.6), "side": Vector3(1.8,0,0), "diagonal": Vector3(1.4,0,-1.4), "slow": Vector3(0,0,-.7), "sneak": Vector3(0,0,-1.1)}
func legs57(_a) -> void:
	await secs(.3); var f = walker("Panel", V(0,0,0), 0); await process_frame
	for g in GAITS:
		f.global_position = V(0,0,0); mo.fresh = true; mo.velocity = GAITS[g]; mo.crouch = float(g == "sneak"); var worst := -9.0; var sum := 0.0; var n := 0; var bad := 0; var slide := 0.0; var was := [null,null]; var wx := 0.0; var t := 0
		for k in 240:
			f.global_position += mo.velocity/60.0; mo.advance(1.0/60.0)
			if k < 60: continue
			for side in 2:
				var a: Vector3 = mo.bones.at[mo._legs[side][1]]; var b: Vector3 = mo.bones.at[mo._legs[side][2]]; var top: Vector3 = mo.bones.at[mo._legs[side][0]]
				for s in [.5,.75,1.0,1.25,1.5,1.75,2.0]:
					var o: float = mo.drape.outside(top.lerp(a,s) if s < 1.0 else a.lerp(b,s-1.0)); if o < -.5: continue
					o += .050; n += 1; if o > 0: bad += 1
					if o > worst: worst = o; wx = s; t = k
				if mo.feet[side].way < 0: if was[side] != null: slide = maxf(slide, was[side].distance_to(mo.feet[side].stands)); was[side] = mo.feet[side].stands
				else: was[side] = null
		print("LEGS %-9s worst %5.1f cm (at %.2f, frame %d), out %4.1f %% of the time, feet slide %.4f m" % [g, worst*100, wx, t, 100.0*bad/maxi(n,1), slide])
	var t0 := Time.get_ticks_usec(); for k in 300: mo.advance(1.0/60.0)
	print("COST %.2f ms a frame" % ((Time.get_ticks_usec()-t0)/300000.0)); quit()
