# Once only: turned the line into the valley into a line into the portal, in the rod's script and in the words.
import glob,os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
def rd(p): return open(p,encoding='utf8').read()
def wr(p,s): open(p,'w',encoding='utf8',newline='\n').write(s)
def ed(p,rs):
    s=rd(p)
    for a,b in rs: assert s.count(a)==1,(p,a[:70],s.count(a)); s=s.replace(a,b)
    wr(p,s)
DAY="clampf(Climate.look.daylight, 0.0, 1.0)"
ed('props/hot_tub.gd',[(DAY,"clampf((Climate.look.daylight - NIGHT) / (NOON - NIGHT), 0.0, 1.0)"),("Climate.look.daylight < 0.25","Climate.look.daylight < 0.5"),("const BUBBLES_DB","## What Climate calls daylight at night and by day.\nconst NIGHT: float = 0.3\nconst NOON: float = 2.0\nconst BUBBLES_DB")])
ed('fishing/portal.gd',[(DAY,"clampf((Climate.look.daylight - 0.3) / 1.7, 0.0, 1.0)")])
ed('props/fishing_spot.gd',[("## A holder on the railing for a rod with a very long line.","## A holder on the railing for a rod, and the hole in the air that its line goes into."),("\n\nfunc _process","\n\nfunc _ready() -> void:\n\t_rod.portal = %Portal\n\n\nfunc _process")])
p='items/fishing_rod.gd'
ed(p,[("## Hold to swing back, release to cast, wait, and hold to reel in. The line stays out","## Hold to swing back, release to cast, wait, and hold to reel in. The cast opens a portal to a\n## world of water, where everything is that ever fell into some. The line stays out"),
("## Where the line ends up: this far out, at this height.\nconst REACH: float = 24.0\nconst VALLEY_Y: float = -66.0\n",""),
("## The catch comes into view at this part of the line, and hangs this far below the tip.\nconst SURFACES_AT: float = 0.34","## This much of the line hangs between the rod and the portal, the rest is behind it. The catch\n## comes out here, and hangs this far below the tip.\nconst SURFACES_AT: float = 0.42"),
("const THROW_SECONDS: float = 2.6","const THROW_SECONDS: float = 1.0\n## How high the line flies in a cast.\nconst ARC: float = 1.2"),
("The valley is outside. It has been for some time.","There is no water in here. The kettle does not count."),
("Somebody down there has polished it.","Somebody in there has polished it."),
("This one gets the scenic way down.","This one gets to go home."),
("Left mouse to send it back down","Left mouse to send it back"),
("var stage: Stage = Stage.IDLE:","## Where the line goes. The holder on the railing brings it.\nvar portal: FishingPortal\nvar stage: Stage = Stage.IDLE:"),
("	stage = Stage.BITE\n	_bite_sound.play()","	stage = Stage.BITE\n	portal.bite = true\n	portal.touch(_spot, 1.0)\n	_bite_sound.play()"),
("			out = minf(out + delta / CAST_SECONDS, 1.0)\n			if out >= 1.0:","			var flying: bool = out < SURFACES_AT\n			out = minf(out + delta / CAST_SECONDS, 1.0)\n			if flying and out >= SURFACES_AT:\n				portal.touch(_spot, 1.2, true)\n			if out >= 1.0:"),
("	_spot = eyes.origin + ahead * REACH\n	_spot.y = VALLEY_Y\n","	portal.open(eyes.origin, ahead)\n	_spot = portal.global_position\n"),
("		_show_only_to_eyes(_model)\n","		_show_only_to_eyes(_model)\n		portal.bite = false\n		portal.touch(_spot, 1.6, true)\n"),
("	else:\n		stage = Stage.IDLE\n		Events.remarked.emit(EMPTY_LINE)","	else:\n		stage = Stage.IDLE\n		portal.close()\n		Events.remarked.emit(EMPTY_LINE)"),
("## Off the hook: to its place in the tower, or back over the railing.","## Off the hook: to its place in the tower, or back where it came from."),
("		model.queue_free()\n		Events.catch_landed.emit(data, from)","		model.queue_free()\n		portal.close()\n		Events.catch_landed.emit(data, from)"),
("var _time: float = 0.0\n","var _time: float = 0.0\nvar _slack: float = 0.0\nvar _ripple_in: float = 0.0\n")])
s=rd(p); i=s.index("func _throw("); j=s.index("## On the layer of the balcony roof")
s=s[:i]+'''func _throw(model: Node3D, from: Vector3) -> void:
	_throw_sound.play()
	var to: Vector3 = _spot
	var fall: Tween = model.create_tween()
	fall.tween_method(func(part: float) -> void:
		model.global_position = from.lerp(to, part) + Vector3.UP * sin(part * PI) * 0.8
		model.rotation.x = part * 5.0, 0.0, 1.0, THROW_SECONDS)
	fall.tween_callback(func() -> void:
		model.queue_free()
		# Somebody quick may have cast again by now.
		if stage == Stage.IDLE or stage == Stage.SWINGING:
			portal.touch(to, 1.6, true)
			portal.close())


'''+s[j:]
i=s.index("## Where the end of the line is with this much of it out."); j=s.index("func _eyes()")
s=s[:i]+'''## Where the end of the line is with this much of it out.
func _end_of(part: float) -> Vector3:
	if part >= SURFACES_AT:
		# It dances a little on the water before it goes under.
		return _spot + Vector3(0.0, 0.02 * sin(_time * 1.7), 0.0)
	var tip: Vector3 = _tip()
	var along: float = part / SURFACES_AT
	var arc: float = ARC if stage == Stage.CASTING else ARC * 0.35
	var end: Vector3 = tip.lerp(_spot, smoothstep(0.0, 1.0, along)) + Vector3.UP * sin(along * PI) * arc
	return end + Vector3.DOWN * HANG * (1.0 - smoothstep(0.0, 0.25, along))


func _place_line(delta: float) -> void:
	var tip: Vector3 = _tip()
	var end: Vector3 = _end_of(out)
	# What hangs on the line swings after it.
	var step: float = minf(delta, 0.03)
	var pulled: Vector3 = (end - _hook) * 30.0 - _hook_speed * 2.6
	_hook_speed += pulled * step
	_hook += _hook_speed * step
	_hook.y = end.y
	if out > 0.12 or _hook.distance_to(end) > 0.6:
		_hook = end
		_hook_speed = Vector3.ZERO
	var free: float = smoothstep(0.02, 0.3, out)
	# Loose while it waits, straight while something pulls.
	var tight: bool = stage == Stage.BITE or stage == Stage.REELING
	_slack = move_toward(_slack, 0.05 if tight else 0.75, delta * 1.6)
	var middle: Vector3 = tip.lerp(_hook, 0.5) + Vector3.DOWN * _slack * free
	_line_material.set_shader_parameter("from", tip)
	_line_material.set_shader_parameter("middle", middle)
	_line_material.set_shader_parameter("to", _hook)
	_line_material.set_shader_parameter("sway", Wind.at(tip) * free * 0.35 * _slack)
	_line_material.set_shader_parameter("tremble", 1.0 if stage == Stage.BITE or (stage == Stage.REELING and caught) else 0.0)
	_lure.global_position = _hook
	# It floats on the water in the portal until something takes it.
	_lure.visible = not _model and not (caught and out > SURFACES_AT)
	_lure.scale = Vector3.ONE * lerpf(1.0, 1.8, free)
	_ripple_in -= delta
	if out >= SURFACES_AT and _ripple_in <= 0.0:
		_ripple_in = randf_range(0.5, 0.8) if tight else randf_range(1.2, 2.4)
		portal.touch(_spot, 0.7 if tight else 0.3)
	if _model:
		_model.global_position = _hook
		_model.global_rotation = Vector3(_hook_speed.z * 0.12, _time * 0.7, -_hook_speed.x * 0.12)


'''+s[j:]; wr(p,s)
W=[("Set for six in the morning. The river has the right idea.","Set for six in the morning. It fell into the water at one minute past."),
('It says: "Please stop dropping boots on us." It is signed by the entire village.','It says: "Please send no more boots." It is signed by an entire ocean.'),
("Full of river. You were so close to an aquarium.","Full of water, from a place that is nothing else. It hardly noticed."),
("It is not from the river. It is not, strictly speaking, from around here.","Not a water plant. It has adapted, and it would like you to know that it was not easy."),
("Still lit. Seventy meters up, through the river, on a hook. You respect it.","Still lit. Out of one world, through all that water, on a hook. You respect it."),
("Down in the valley, a cart is going around in circles.","Somewhere on the bottom of something, a cart is going around in circles."),
("Somewhere below, a family is having an evening in.","On the other side, a family is having an evening in."),
("Somebody down there is staring at the ceiling.","Somebody in there is staring at the ceiling."),
("It was not in the river. It was above it, minding its own weather.","It does not live in the water. It was passing the hole, minding its own weather."),
("The Drowned Duck. They will want it back. They will have to climb.","The Drowned Duck. So that is where it went. They will want it back."),
("You look down at the valley, and the valley does not look up.","You look into the portal, and the portal does not look back."),
("Standing upright, and full of river. You pour the river back and keep the rest.","Standing upright, and full of water. You pour the water back and keep the rest."),
("It was already on the way up. You merely helped.","It was already on the way out. You merely helped."),
("Still warm. Somebody down there is getting a sunburn.","Still warm, which raises questions about the sun in there."),
("The valley sends up its laundry first. Be patient. Something down there has fins.","The water gives back everybody's laundry first. Be patient. Something in there has fins."),
("Not everything goes back over the railing.","Not everything goes back through the hole."),
("Something from the valley has moved in","Something from the water has moved in"),
("Put a tab on your tongue and a hook in the valley.","Put a tab on your tongue and a hook in the water."),
("The Valley Would Like a Word","The Water Would Like a Word"),
("Eight things came up and never went home. When they are all here, the village will notice.","Eight things came out and never went home. When they are all here, somebody will write."),
("The Wizard now owns most of a small village.","The Wizard now owns a small part of another world."),
("The string in the valley. Yours? Things are lining up.","The hole in the sky with the string in it. Yours? Things are lining up."),
("That is all of them. The valley must be very quiet now.","That is all of them. It must be very quiet in there now."),
("There is a line hanging out of the tower. I only mention it.","There is a line going out of the tower and into nothing. I only mention it."),
("Whatever is down there has had time to think.","Whatever is in there has had time to think."),
("The river gives back everything except the time.","The water gives back everything except the time.")]
hit=set()
for f in glob.glob('fishing/catches/*.tres')+glob.glob('codex/entries/*.tres')+glob.glob('characters/data/*.tres')+['dev/build27_catches.gd','dev/build27_words.gd']:
    s=o=rd(f)
    for a,b in W:
        for x,y in((a,b),(a.replace('"','\\"'),b.replace('"','\\"'))):
            if x in s: s=s.replace(x,y); hit.add(a)
    if s!=o: wr(f,s)
print('not found:',[a for a,_ in W if a not in hit])
