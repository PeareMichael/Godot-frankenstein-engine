extends SceneTree
## Gen28 native navigation regression: map synchronisation, obstacle routing,
## physics-owned movement, and arrival without bypassing collision.

var _vertices := PackedVector3Array()
var _vertex_indices: Dictionary = {}
var _navigation_map_to_watch := RID()
var _navigation_map_changed := false

func _on_navigation_map_changed(changed_map: RID) -> void:
	if changed_map == _navigation_map_to_watch:
		_navigation_map_changed = true

func _initialize() -> void:
	_run.call_deferred()

func _vertex_index(point: Vector3) -> int:
	var key := Vector2i(roundi(point.x * 100.0), roundi(point.z * 100.0))
	if _vertex_indices.has(key):
		return int(_vertex_indices[key])
	var index := _vertices.size()
	_vertices.append(point)
	_vertex_indices[key] = index
	return index

func _run() -> void:
	var world := Node3D.new()
	world.name = "Gen28NativeNavigationTestWorld"
	root.add_child(world)

	var navigation_mesh := NavigationMesh.new()
	navigation_mesh.agent_radius = 0.12
	navigation_mesh.agent_height = 1.8
	navigation_mesh.cell_size = 0.2
	navigation_mesh.cell_height = 0.1
	# A chain of connected 2 m tiles routes around the missing centre tile.
	# Shared vertex indices create exact shared polygon edges.
	var cells: Array[Vector2i] = [
		Vector2i(-2, 0), Vector2i(-1, 0),
		Vector2i(-1, -1), Vector2i(-1, -2),
		Vector2i(0, -2), Vector2i(1, -2),
		Vector2i(1, -1), Vector2i(1, 0),
		Vector2i(2, 0)
	]
	var polygons: Array[PackedInt32Array] = []
	for cell in cells:
		var centre_x := float(cell.x) * 2.0
		var centre_z := float(cell.y) * 2.0
		# Match the clockwise XZ vertex order used by the Godot 4.8
		# NavigationMesh example so every adjacent tile shares a valid edge.
		var polygon := PackedInt32Array([
			_vertex_index(Vector3(centre_x - 1.0, 0.0, centre_z + 1.0)),
			_vertex_index(Vector3(centre_x + 1.0, 0.0, centre_z + 1.0)),
			_vertex_index(Vector3(centre_x + 1.0, 0.0, centre_z - 1.0)),
			_vertex_index(Vector3(centre_x - 1.0, 0.0, centre_z - 1.0))
		])
		polygons.append(polygon)
	navigation_mesh.vertices = _vertices
	for polygon in polygons:
		navigation_mesh.add_polygon(polygon)

	var region := NavigationRegion3D.new()
	region.name = "NavigationRegion"
	# Match the synthetic mesh voxel dimensions before registering its region.
	var navigation_map := world.get_world_3d().get_navigation_map()
	print("GEN28 NAVIGATION TEST: default_map_cell_size=%.3f cell_height=%.3f mesh_cell_size=%.3f mesh_cell_height=%.3f" % [NavigationServer3D.map_get_cell_size(navigation_map), NavigationServer3D.map_get_cell_height(navigation_map), navigation_mesh.cell_size, navigation_mesh.cell_height])
	NavigationServer3D.map_set_cell_size(navigation_map, navigation_mesh.cell_size)
	NavigationServer3D.map_set_cell_height(navigation_map, navigation_mesh.cell_height)
	# Keep this isolated topology test deterministic while the server merges its
	# manually-authored region; production map policy remains independently reviewed.
	NavigationServer3D.map_set_use_async_iterations(navigation_map, false)
	# Assign the complete mesh before scene-tree registration so the first
	# map iteration cannot describe an empty region.
	region.navigation_mesh = navigation_mesh
	var map_iteration_before_registration := NavigationServer3D.map_get_iteration_id(navigation_map)
	_navigation_map_to_watch = navigation_map
	_navigation_map_changed = false
	NavigationServer3D.map_changed.connect(_on_navigation_map_changed)
	world.add_child(region)

	var obstacle := StaticBody3D.new()
	obstacle.position = Vector3(0.0, 0.8, 0.0)
	obstacle.collision_layer = 1
	var obstacle_shape := CollisionShape3D.new()
	var obstacle_box := BoxShape3D.new()
	obstacle_box.size = Vector3(1.8, 1.6, 1.8)
	obstacle_shape.shape = obstacle_box
	obstacle.add_child(obstacle_shape)
	world.add_child(obstacle)

	var actor := CharacterBody3D.new()
	actor.position = Vector3(-4.0, 0.0, 0.0)
	actor.collision_layer = 1
	actor.collision_mask = 1
	var actor_shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.25
	capsule.height = 1.7
	actor_shape.shape = capsule
	actor.add_child(actor_shape)
	world.add_child(actor)

	var agent := NavigationAgent3D.new()
	agent.path_desired_distance = 0.25
	agent.target_desired_distance = 0.35
	agent.path_max_distance = 0.8
	agent.avoidance_enabled = false
	actor.add_child(agent)

	# The NavigationServer registers regions and agents through its command queue.
	# Wait for the actual region/map iteration rather than assuming two frames are enough.
	var map := region.get_navigation_map()
	for _frame in range(120):
		# Refresh the RID as the region is registered with its World3D.
		map = region.get_navigation_map()
		if map.is_valid() and _navigation_map_changed and NavigationServer3D.map_get_iteration_id(map) > map_iteration_before_registration and NavigationServer3D.region_get_iteration_id(region.get_rid()) > 0:
			break
		await physics_frame
	NavigationServer3D.map_changed.disconnect(_on_navigation_map_changed)
	map = region.get_navigation_map()
	assert(_navigation_map_changed, "NavigationServer must emit map_changed after the populated region is synchronised")
	print("GEN28 NAVIGATION TEST: map_iteration=%d baseline_iteration=%d region_iteration=%d map_active=%s async_iterations=%s map_regions=%s region_enabled=%s region_layers=%d region_bounds=%s region_closest=%s map_closest=%s map_owner=%s map_random=%s region_map=%s" % [NavigationServer3D.map_get_iteration_id(map), map_iteration_before_registration, NavigationServer3D.region_get_iteration_id(region.get_rid()), str(NavigationServer3D.map_is_active(map)), str(NavigationServer3D.map_get_use_async_iterations(map)), str(NavigationServer3D.map_get_regions(map)), str(NavigationServer3D.region_get_enabled(region.get_rid())), NavigationServer3D.region_get_navigation_layers(region.get_rid()), str(NavigationServer3D.region_get_bounds(region.get_rid())), str(NavigationServer3D.region_get_closest_point(region.get_rid(), actor.global_position)), str(NavigationServer3D.map_get_closest_point(map, actor.global_position)), str(NavigationServer3D.map_get_closest_point_owner(map, actor.global_position)), str(NavigationServer3D.map_get_random_point(map, 1, false)), str(NavigationServer3D.region_get_map(region.get_rid()))])
	assert(region.is_inside_tree() and region.enabled, "Navigation region must be active in the test world")
	assert(map.is_valid(), "Navigation region must be assigned to a valid world map")
	assert(NavigationServer3D.map_get_iteration_id(map) > map_iteration_before_registration, "Navigation map must complete a new sync after the populated region is registered")
	assert(NavigationServer3D.region_get_iteration_id(region.get_rid()) > 0, "Navigation region must synchronise before the first query")
	assert(agent.get_navigation_map() == map, "NavigationAgent3D and its region must share the same navigation map")

	var target := Vector3(4.0, 0.0, 0.0)
	# Keep the polygon-corridor waypoints visible in this topology assertion. The
	# agent movement check below independently exercises its normal optimised path.
	var path := NavigationServer3D.map_get_path(map, actor.global_position, target, false)
	print("GEN28 NAVIGATION TEST: polygon_count=%d path_size=%d path=%s" % [navigation_mesh.get_polygon_count(), path.size(), str(path)])
	assert(path.size() >= 3, "Native navigation must return a multi-waypoint path around the missing centre tile")
	assert(path[0].distance_to(actor.global_position) < 1.0, "Native route must begin at the actor's reachable start")
	assert(path[path.size() - 1].distance_to(target) < 1.0, "Native route must terminate near the reachable target")
	var routed_around_obstacle := false
	for point in path:
		if point.z < -1.0:
			routed_around_obstacle = true
		assert(Vector2(point.x, point.z).length() > 0.9, "Navigation waypoint must remain outside the blocked obstacle footprint")
	assert(routed_around_obstacle, "Native route must use the connected detour corridor")

	agent.target_position = target
	var reached := false
	for frame in range(900):
		await physics_frame
		if agent.is_navigation_finished():
			reached = agent.is_target_reached()
			break
		var next_position := agent.get_next_path_position()
		var direction := next_position - actor.global_position
		direction.y = 0.0
		actor.velocity = direction.normalized() * 2.0 if direction.length_squared() > 0.0025 else Vector3.ZERO
		actor.move_and_slide()
	assert(reached, "CharacterBody3D must follow the native path to the target")
	assert(actor.global_position.x > 3.4 and absf(actor.global_position.z) < 0.6, "Actor must arrive near the target without teleporting")

	print("PASS: Gen28 native NavigationAgent3D map sync, multi-waypoint obstacle detour, physics-owned movement and target arrival")
	quit()
