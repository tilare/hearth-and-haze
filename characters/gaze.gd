class_name Gaze
## Turns heads and eyes.

const SPEED_KEY: StringName = &"gaze_speed"
## Makes up for the slower start.
const QUICKNESS: float = 1.8


## Turns a node whose front is +Z toward a point, within limits (yaw, pitch) in radians.
## `rate` is how quickly it follows.
static func follow(node: Node3D, point: Vector3, limits: Vector2, rate: float, delta: float) -> void:
	var local: Vector3 = (node.get_parent() as Node3D).to_local(point) - node.position
	var yaw: float = clampf(atan2(local.x, local.z), -limits.x, limits.x)
	var pitch: float = clampf(-atan2(local.y, Vector2(local.x, local.z).length()), -limits.y, limits.y)
	turn(node, yaw, pitch, rate, delta)


static func turn(node: Node3D, yaw: float, pitch: float, rate: float, delta: float) -> void:
	# A spring that never overshoots: necks start and stop gently.
	var pull: float = rate * QUICKNESS
	var fade: float = exp(-pull * delta)
	var speed: Vector2 = node.get_meta(SPEED_KEY, Vector2.ZERO)
	var goal: Vector2 = Vector2(pitch, yaw)
	var off: Vector2 = Vector2(node.rotation.x, node.rotation.y) - goal
	var change: Vector2 = (speed + off * pull) * delta
	node.set_meta(SPEED_KEY, (speed - change * pull) * fade)
	var now: Vector2 = goal + (off + change) * fade
	node.rotation.x = now.x
	node.rotation.y = now.y


## The drifting smoke shape nearest to a point, or null. Plain puffs are beneath notice.
static func nearest_smoke(tree: SceneTree, point: Vector3, sight: float) -> SmokeShape:
	var best: SmokeShape = null
	var best_distance: float = sight
	for node: Node in tree.get_nodes_in_group(SmokeShape.SMOKE_GROUP):
		var shape: SmokeShape = node as SmokeShape
		var distance: float = shape.global_position.distance_to(point)
		if shape.kind != SmokeShape.Kind.PUFF and not shape.is_fading() and distance < best_distance:
			best = shape
			best_distance = distance
	return best
