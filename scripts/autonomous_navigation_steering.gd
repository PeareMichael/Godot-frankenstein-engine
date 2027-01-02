extends RefCounted
## Lightweight, deterministic local steering for the existing CharacterBody3D.
## This is deliberately not a replacement navigation mesh or a claim of global pathfinding.
## It probes a short collision-safe corridor and selects a clear, progress-making detour.

const LOOKAHEAD_DISTANCE := 2.5
const PROBE_HEIGHT := 0.85
const ANGLE_CANDIDATES := [0.0, 0.78539816339, -0.78539816339, 1.0471975512, -1.0471975512, 1.57079632679, -1.57079632679]

static func direction_to(actor: CharacterBody3D, target: Node3D, stop_distance: float = 2.1) -> Vector3:
	if not is_instance_valid(actor) or not is_instance_valid(target):
		return Vector3.ZERO
	var offset := target.global_position - actor.global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance <= stop_distance + 0.05:
		return Vector3.ZERO
	var desired := offset / distance
	var travel_distance := minf(LOOKAHEAD_DISTANCE, distance - stop_distance)
	var origin := actor.global_position + Vector3.UP * PROBE_HEIGHT
	var exclusions: Array[RID] = [actor.get_rid()]
	if target is CollisionObject3D:
		exclusions.append((target as CollisionObject3D).get_rid())
	var space := actor.get_world_3d().direct_space_state

	# Prefer the direct corridor whenever it is clear.
	if _corridor_is_clear(space, origin, origin + desired * travel_distance, actor.collision_mask, exclusions):
		return desired

	# A blocked direct corridor triggers a bounded, deterministic local detour.
	# Candidates must make net progress toward the target; ties prefer the
	# smallest steering angle so repeated frames do not randomly alternate sides.
	var best_direction := Vector3.ZERO
	var best_score := INF
	for angle in ANGLE_CANDIDATES:
		if is_zero_approx(angle):
			continue
		var candidate := desired.rotated(Vector3.UP, angle).normalized()
		var endpoint := origin + candidate * travel_distance
		if not _corridor_is_clear(space, origin, endpoint, actor.collision_mask, exclusions):
			continue
		var remaining := Vector2(endpoint.x - target.global_position.x, endpoint.z - target.global_position.z).length()
		# A sideways ray can be collision-free while moving no closer to the
		# target. Reject it rather than allowing a lateral walk that the watchdog
		# later has to classify as stuck.
		if remaining >= distance - 0.1:
			continue
		var score := remaining + absf(angle) * 0.08
		if score < best_score:
			best_score = score
			best_direction = candidate
	return best_direction

static func _corridor_is_clear(space: PhysicsDirectSpaceState3D, origin: Vector3, endpoint: Vector3, collision_mask: int, exclusions: Array[RID]) -> bool:
	var query := PhysicsRayQueryParameters3D.create(origin, endpoint, collision_mask, exclusions)
	query.collide_with_areas = false
	return space.intersect_ray(query).is_empty()
