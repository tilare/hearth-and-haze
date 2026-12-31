class_name FolkShade
extends MultiMeshInstance3D
## Shadows of everybody down in the valley, people and animals, as soft patches on the ground. Without them they
## would seem to float. One patch each: from the feet away from sun or moon.

## No shadow is longer than so many times whoever throws it.
const LONGEST: float = 3.2
## How far above the ground, in meters: cobbles stand up a little.
const ABOVE: float = 0.10

@export var villagers: Villagers
@export var animals: ValleyAnimals

var _land: LandShadow
var _count: int = 0


func _ready() -> void:
	var patches: MultiMesh = MultiMesh.new()
	patches.transform_format = MultiMesh.TRANSFORM_3D
	patches.use_custom_data = true
	var patch: PlaneMesh = PlaneMesh.new()
	patch.size = Vector2.ONE
	patches.mesh = patch
	patches.instance_count = villagers.people.size() + animals.beasts.size() + animals.dogs.size()
	multimesh = patches
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	custom_aabb = AABB(Vector3(-420.0, -5.0, -420.0), Vector3(840.0, 60.0, 840.0))


func _process(_delta: float) -> void:
	if not _land:
		_land = get_tree().get_first_node_in_group(LandShadow.GROUP) as LandShadow
		return
	visible = Trips.islands() <= 0.0
	if not visible:
		return
	_count = 0
	var flat: Vector2 = Vector2(_land.light_from.x, _land.light_from.z)
	var away: Vector3 = Vector3(-flat.x, 0.0, -flat.y).normalized() if flat.length() > 0.01 else Vector3.BACK
	var stretch: float = clampf(flat.length() / maxf(_land.light_from.y, 0.05), 0.25, LONGEST)
	for one: Villager in villagers.people:
		if one.visible and not one.is_asleep():
			_lay(one.position, away, 0.30 * one.data.size, one.data.size * stretch)
	for group: Array[ValleyAnimals.Beast] in [animals.beasts, animals.dogs]:
		for one: ValleyAnimals.Beast in group:
			if one.node.visible and one.kind != ValleyAnimals.DUCK:
				var box: Vector3 = one.node.mesh.get_aabb().size * one.size
				_lay(one.at, away, box.z * 0.42, box.y * stretch * 0.8)
	multimesh.visible_instance_count = _count


func _lay(feet: Vector3, away: Vector3, half: float, long: float) -> void:
	var from: Vector3 = feet - away * half
	var to: Vector3 = feet + away * maxf(long, half)
	to.y = _land.ground_at(to) + 70.0
	from.y = _land.ground_at(from) + 70.0
	# On the stairs or on the landing stage they stand above the ground.
	if feet.y - _land.ground_at(feet) - 70.0 > 0.25:
		from.y = feet.y
		to.y = feet.y
	var along: Vector3 = to - from
	var across: Vector3 = away.cross(Vector3.UP).normalized() * half * 2.0
	var place: Transform3D = Transform3D(across, Vector3.UP, along, (from + to) * 0.5 + Vector3.UP * ABOVE)
	multimesh.set_instance_transform(_count, place)
	multimesh.set_instance_custom_data(_count, Color(_land.strength, 0.0, 0.0))
	_count += 1
