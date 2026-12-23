extends "shot32.gd"
# mirair <time>: the picture with less and less in its air. mirsize: does the light jump when the picture changes size
func lum(i: Image) -> float:
	i.convert(Image.FORMAT_RGBAF); i.resize(24,48,Image.INTERPOLATE_BILINEAR); var s := 0.0
	for x in 24: for y in 48: s += i.get_pixel(x,y).get_luminance()
	return s/1152
func go33(t: String) -> void:
	main.get_node("Hud").hide(); var S = root.get_node("Settings"); S._loading = true; S.quality = 1; S._loading = false; S.quality_changed.emit(); await sky(t,"clear"); var m = M(); stand(V(.35,1.5,1.3), V(0,1.2,0)); await secs(2)
func mirair(a) -> void:
	await go33(str(a[0])); var m = M(); var e: Environment = m._air; var n := "ma_%s_" % a[0]
	await snap(n+"0"); e.ssr_enabled = false; e.ssil_enabled = false; e.volumetric_fog_enabled = false; await secs(1); await snap(n+"1"); print("LUM full-ish ", lum(m._view.get_texture().get_image()))
	e.sdfgi_cascades = 1; await secs(2); await snap(n+"2"); print("LUM casc1 ", lum(m._view.get_texture().get_image()))
	e.sdfgi_enabled = false; await secs(1); await snap(n+"3"); print("LUM no gi ", lum(m._view.get_texture().get_image()))
func mirsize(_a) -> void:
	await go33("day"); var m = M(); m.set_process(false); m.watched = true
	for s in [Vector2i(344,748), Vector2i(688,1497)]:
		m._view.size = s; var o := []
		for i in 40: await process_frame; await RenderingServer.frame_post_draw; o.append("%.3f" % lum(m._view.get_texture().get_image()))
		print("SIZE ", s, " ", " ".join(o))
func mircasc(a) -> void:
	await go33(str(a[0])); var e: Environment = M()._air; var n := "mc_%s_" % a[0]; e.ssr_enabled = false; e.ssil_enabled = false; e.volumetric_fog_enabled = false; var i := 0
	for q in [[4,.1],[2,.1],[1,.2],[1,.25]]:
		e.sdfgi_cascades = q[0]; e.sdfgi_min_cell_size = q[1]; await secs(3); var s := 0.0
		for k in 20: await process_frame; s += lum(M()._view.get_texture().get_image())/20
		print("LUM ", a[0], q, " %.4f" % s); await snap(n+str(i)); i += 1
func mirblock(_a) -> void:
	await secs(1); var g := M().get_node("%Glass"); var sp: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state; var who := {}; var full := {}; var n := 0
	for x in range(-10,11): for z in range(-10,11):
		var p := V(x*.5,1.6,z*.5)
		if Vector2(p.x,p.z).length() > 5 or g.to_local(p).z < .05: continue
		n += 1; var hits := []
		for i in 3: for j in 5:
			var q := PhysicsRayQueryParameters3D.create(p, g.to_global(V((i-1)*.37,(j-2)*.41,.02)), 1); q.exclude = [pl.get_rid()]; var r := sp.intersect_ray(q)
			if r and r.collider.get_parent() != M(): hits.append(r.collider.get_parent().name+"/"+r.collider.name)
		for h in hits: who[h] = who.get(h,0)+1
		if hits.size() == 15: full[str(p)] = hits[7]
	print("PLACES ", n, " ", who); print("FULL ", full)
