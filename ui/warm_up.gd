class_name WarmUp
extends CanvasLayer
## The very first thing the game shows. The graphics card needs a small program of its own (a pipeline) for
## every kind of surface, and building one takes long enough to be felt. All of them are built here,
## behind a calm picture, or the game would stand still later: at the title, while looking around for the
## first time, at the first trip. The first start on a computer takes long, every other one a moment,
## since the card's driver keeps what it has built until the game or the driver changes.
##
## First everything is loaded, then the engine builds what it can foresee, in the background. What
## it cannot foresee is only built once it is drawn, so at last a camera looks around the tower, unseen, with
## small copies before its eyes of everything that is not to be seen yet.

const MAIN: String = "res://main.tscn"
## Things that are made while the game runs, so the room does not have them yet.
const LATER: Array[String] = ["res://net/guest.tscn", "res://net/arrival.tscn", "res://net/embrace.tscn"]
const SMOKE_DIR: String = "res://smoke/shapes"
## Where the camera stands, and how many ways it looks from there.
const STANDS: Dictionary[Vector3, int] = {
	Vector3(0.0, 1.65, 0.4): 10, Vector3(-0.5, 2.15, -10.4): 3, Vector3(0.0, 1.65, -7.6): 6,
}
const LOOKS_DOWN: float = -0.12
const KINDS_AT_ONCE: int = 4
## Shares of the bar: loaded, built ahead, and built once it is in the tree.
const LOADED: float = 0.12
const BUILT: float = 0.70
const DRESSED: float = 0.78
## Milliseconds between two pictures while loading.
const PICTURE_EVERY: int = 30
const NOWHERE: Vector3 = Vector3(0.0, 50000.0, 0.0)
## Whoever waits this long is told why.
const EXPLAINS_AFTER: float = 12.0
## Size of a copy before the camera, in meters.
const COPY_SIZE: float = 0.05

var _share: float = 0.0
var _waited: float = 0.0
var _main: Node
## Everything loaded so far, or it would be let go of again.
var _held: Array[Resource] = []
var _drawn_at: int = 0
## Which kinds there is a copy of already.
var _kinds: Dictionary[String, bool] = {}

## Copies that are not in the tree yet.
var _waiting: Array[Node3D] = []
var _pictures: Array[ColorRect] = []

@onready var _bar: ProgressBar = %Bar
@onready var _why: Label = %Why
@onready var _under: Control = %Under
@onready var _camera: Camera3D = %Camera
@onready var _copies: Node3D = %Copies


func _ready() -> void:
	_why.modulate.a = 0.0
	_run()


## The game may be closed meanwhile.
func _exit_tree() -> void:
	for copy: Node in _waiting + _pictures:
		if not copy.is_inside_tree():
			copy.free()
	if is_instance_valid(_main) and not _main.is_inside_tree():
		_main.free()


func _process(delta: float) -> void:
	_waited += delta
	_bar.value = lerpf(_bar.value, _share, 1.0 - exp(-delta * 5.0))
	if _waited > EXPLAINS_AFTER:
		_why.modulate.a = minf(_why.modulate.a + delta, 1.0)


func _run() -> void:
	Graphics.apply_upscaler(get_viewport())
	# The engine only builds ahead while it draws a world, so it gets one with nothing in it.
	var seen: int = _camera.cull_mask
	_camera.cull_mask = 0
	_camera.environment = Environment.new()
	_camera.global_position = NOWHERE
	_camera.make_current()
	var room: PackedScene = await _load_room()
	_main = room.instantiate()
	# Asleep, but there: nobody walks, speaks or makes a sound yet.
	_main.process_mode = Node.PROCESS_MODE_DISABLED
	_find_all_in(_main)
	for scene: String in LATER + _smoke():
		var made: Node = (load(scene) as PackedScene).instantiate()
		_find_all_in(made)
		made.free()
	await _build(LOADED, BUILT)
	# Somebody followed an invitation meanwhile, so there is a room already.
	if get_tree().get_first_node_in_group(Player.GROUP):
		_main.free()
		_open()
		return
	get_tree().root.add_child(_main)
	# Some things only dress when they enter.
	_find_all_in(_main)
	await _build(BUILT, DRESSED)
	_camera.cull_mask = seen
	_camera.environment = null
	await _look_around()
	_share = 1.0
	_open()


## One file after another with a picture between them. Loading on a thread took six times as long, since it
## waits for the next picture whenever it hands something to the graphics card.
func _load_room() -> PackedScene:
	var files: Array[String] = []
	_list(MAIN, files, {})
	for index: int in files.size():
		_held.append(load(files[index]))
		_share = LOADED * (index + 1) / files.size()
		if Time.get_ticks_msec() - _drawn_at > PICTURE_EVERY:
			await _picture()
	return load(MAIN) as PackedScene


## Everything `path` needs, whatever is needed first in front.
func _list(path: String, files: Array[String], seen: Dictionary[String, bool]) -> void:
	seen[path] = true
	for needs: String in ResourceLoader.get_dependencies(path):
		var file: String = needs.get_slice("::", 2) if needs.contains("::") else needs
		if file and not seen.has(file) and ResourceLoader.exists(file):
			_list(file, files, seen)
	files.append(path)


func _picture() -> void:
	await get_tree().process_frame
	_drawn_at = Time.get_ticks_msec()


## Lets the engine build a few kinds at a time. All at once, the next picture would wait behind hundreds.
func _build(from: float, to: float) -> void:
	for index: int in _waiting.size():
		_copies.add_child(_waiting[index])
		if index % KINDS_AT_ONCE == KINDS_AT_ONCE - 1:
			await _all_built()
			_share = lerpf(from, to, float(index + 1) / _waiting.size())
	_waiting.clear()
	for picture: ColorRect in _pictures:
		_under.add_child(picture)
		await _picture()
	_pictures.clear()
	await _all_built()
	_share = to


## The engine builds on the threads of the WorkerThreadPool and does not tell when it is through. They work in
## order, so an empty task of one's own that had its turn means that everything before it had, too.
func _all_built() -> void:
	# What was added is only looked at with the next picture.
	await _picture()
	await _picture()
	for urgent: bool in [true, false]:
		var task: int = WorkerThreadPool.add_task(func() -> void: pass, urgent)
		while not WorkerThreadPool.is_task_completed(task):
			await _picture()
		WorkerThreadPool.wait_for_task_completion(task)


func _look_around() -> void:
	_copies.show()
	var looks: int = 0
	for ways: int in STANDS.values():
		looks += ways
	var done: int = 0
	for place: Vector3 in STANDS:
		for way: int in STANDS[place]:
			_camera.global_transform = Transform3D(Basis.from_euler(Vector3(LOOKS_DOWN, TAU * way / STANDS[place], 0.0)), place)
			await _all_built()
			done += 1
			_share = lerpf(DRESSED, 1.0, float(done) / looks)


func _open() -> void:
	# An invitation may have changed the room meanwhile.
	if not is_instance_valid(_main) or not _main.is_inside_tree():
		var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
		_main = player.owner
		player.get_viewport_camera().make_current()
		get_tree().current_scene = _main
	else:
		_main.process_mode = Node.PROCESS_MODE_INHERIT
		get_tree().current_scene = _main
		(_main.get_node("Opening") as Opening).begin()
	queue_free()


func _smoke() -> Array[String]:
	var scenes: Array[String] = []
	for file: String in ResourceLoader.list_directory(SMOKE_DIR):
		var shape: SmokeShapeData = load(SMOKE_DIR.path_join(file)) as SmokeShapeData
		if shape and shape.scene and shape.scene.resource_path not in scenes:
			scenes.append(shape.scene.resource_path)
	return scenes


func _find_all_in(root: Node) -> void:
	for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
		if node is GPUParticles3D:
			_copy_particles(node as GPUParticles3D)
		else:
			_copy_thing(node as GeometryInstance3D)
	for node: Node in root.find_children("*", "FogVolume", true, false):
		_copy_fog(node as FogVolume)
	for node: Node in root.find_children("*", "CanvasItem", true, false):
		_copy_picture(node as CanvasItem)


func _is_new(kind: String) -> bool:
	if _kinds.has(kind):
		return false
	_kinds[kind] = true
	return true


## What decides about the pipeline: the shader, not the colors given to it.
static func _look_of(material: Material) -> String:
	var painted: ShaderMaterial = material as ShaderMaterial
	return str(painted.shader.get_rid().get_id()) if painted and painted.shader else str(material.get_instance_id())


func _copy_thing(thing: GeometryInstance3D) -> void:
	var many: MultiMeshInstance3D = thing as MultiMeshInstance3D
	var single: MeshInstance3D = thing as MeshInstance3D
	var mesh: Mesh = null
	if many and many.multimesh:
		mesh = many.multimesh.mesh
	elif single:
		mesh = single.mesh
	if not mesh:
		return
	for surface: int in mesh.get_surface_count():
		var worn: Material = thing.material_override
		if not worn:
			worn = single.get_active_material(surface) if single else mesh.surface_get_material(surface)
		if not worn:
			continue
		_copy_surface(thing, mesh, surface, worn)
		# What trips give it to wear.
		var painted: ShaderMaterial = worn as ShaderMaterial
		if painted:
			for clothes: Dictionary[Shader, Shader] in [OpenSky.OPENING, OpenSky.CUTTING, LivingRoom.ALIVE]:
				if clothes.has(painted.shader):
					var other: ShaderMaterial = ShaderMaterial.new()
					other.shader = clothes[painted.shader]
					_copy_surface(thing, mesh, surface, other)


func _copy_surface(thing: GeometryInstance3D, mesh: Mesh, surface: int, worn: Material) -> void:
	var many: MultiMeshInstance3D = thing as MultiMeshInstance3D
	var solid: ArrayMesh = mesh as ArrayMesh
	var form: String = "%d %d" % [solid.surface_get_format(surface), solid.surface_get_primitive_type(surface)] if solid else mesh.get_class()
	if not _is_new("%s %s %d %s" % [_look_of(worn), form, thing.cast_shadow, many != null]):
		return
	var copy: GeometryInstance3D
	if many:
		var crowd: MultiMesh = MultiMesh.new()
		crowd.transform_format = many.multimesh.transform_format
		crowd.use_colors = many.multimesh.use_colors
		crowd.use_custom_data = many.multimesh.use_custom_data
		crowd.mesh = mesh
		crowd.instance_count = 1
		crowd.set_instance_transform(0, Transform3D.IDENTITY)
		copy = MultiMeshInstance3D.new()
		(copy as MultiMeshInstance3D).multimesh = crowd
	else:
		copy = MeshInstance3D.new()
		(copy as MeshInstance3D).mesh = mesh
	copy.material_override = worn
	copy.cast_shadow = thing.cast_shadow
	_place(copy, mesh.get_aabb())


func _copy_particles(cloud: GPUParticles3D) -> void:
	var kind: String = "cloud %d" % (cloud.process_material.get_instance_id() if cloud.process_material else 0)
	for index: int in cloud.draw_passes:
		var mesh: Mesh = cloud.get_draw_pass_mesh(index)
		kind += " %d" % (mesh.get_instance_id() if mesh else 0)
	if not _is_new(kind):
		return
	var copy: GPUParticles3D = GPUParticles3D.new()
	copy.amount = 1
	copy.explosiveness = 1.0
	copy.process_material = cloud.process_material
	copy.material_override = cloud.material_override
	copy.trail_enabled = cloud.trail_enabled
	copy.draw_passes = cloud.draw_passes
	copy.transform_align = cloud.transform_align
	for index: int in cloud.draw_passes:
		copy.set_draw_pass_mesh(index, cloud.get_draw_pass_mesh(index))
	_place(copy, AABB(Vector3.ONE * -0.5, Vector3.ONE))


func _copy_fog(fog: FogVolume) -> void:
	if not fog.material or not _is_new("fog " + _look_of(fog.material)):
		return
	var copy: FogVolume = FogVolume.new()
	copy.material = fog.material
	copy.shape = fog.shape
	copy.size = Vector3.ONE * COPY_SIZE
	_waiting.append(copy)


func _copy_picture(picture: CanvasItem) -> void:
	var worn: ShaderMaterial = picture.material as ShaderMaterial
	if not worn or not worn.shader or not _is_new("picture " + _look_of(worn)):
		return
	var copy: ColorRect = ColorRect.new()
	copy.material = worn
	copy.size = Vector2(2.0, 2.0)
	_pictures.append(copy)


## Small, before the eyes, whatever its own size.
func _place(copy: GeometryInstance3D, box: AABB) -> void:
	var size: float = COPY_SIZE / maxf(box.get_longest_axis_size(), 0.001)
	copy.scale = Vector3.ONE * size
	copy.position = -box.get_center() * size
	copy.ignore_occlusion_culling = true
	_waiting.append(copy)
