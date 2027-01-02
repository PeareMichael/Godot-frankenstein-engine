extends SceneTree
## Production-world validation that baked paths respect real interactable colliders.

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var world := Node3D.new()
	world.name = "Gen28ProductionNavigationWorld"
	world.add_to_group("gen28_production_navigation_test")
	world.set_script(load("res://scripts/main.gd"))
	root.add_child(world)
	var region: NavigationRegion3D
	for _frame in range(240):
		await physics_frame
		region = get_first_node_in_group("gen28_navigation_region") as NavigationRegion3D
		if region != null and NavigationServer3D.map_get_iteration_id(region.get_navigation_map()) > 0:
			break
	assert(region != null, "Production world must publish its native navigation region")
	# A positive map iteration can precede publication of the populated region.
	# Match the production startup gate: wait for region iteration and ownership
	# of a known walkable point before issuing any obstacle-path queries.
	var map := region.get_navigation_map()
	var map_ready := false
	for _frame in range(120):
		await physics_frame
		if NavigationServer3D.region_get_iteration_id(region.get_rid()) <= 0:
			continue
		var centre := Vector3.ZERO
		centre.y = float(world.call("_terrain_height", Vector2.ZERO)) + 0.1
		var centre_owner := NavigationServer3D.map_get_closest_point_owner(map, centre)
		if centre_owner == region.get_rid():
			map_ready = true
			break
	assert(map_ready, "Production navigation region must be synchronised and own the walkable test point before path queries")
	var obstacles := get_nodes_in_group("gen28_navigation_obstacle_group")
	assert(not obstacles.is_empty(), "Production scene must register real collision geometry as navigation obstacles")
	var validated := false
	for obstacle in obstacles:
		if not obstacle is Node3D:
			continue
		var collision_nodes := obstacle.find_children("*", "CollisionShape3D", true, false)
		for collision_node in collision_nodes:
			var collision := collision_node as CollisionShape3D
			if collision == null or collision.shape == null:
				continue
			var radius := 0.0
			if collision.shape is SphereShape3D:
				radius = (collision.shape as SphereShape3D).radius
			elif collision.shape is CapsuleShape3D:
				radius = (collision.shape as CapsuleShape3D).radius
			elif collision.shape is CylinderShape3D:
				radius = (collision.shape as CylinderShape3D).radius
			elif collision.shape is BoxShape3D:
				var box_size: Vector3 = (collision.shape as BoxShape3D).size
				radius = maxf(box_size.x, box_size.z) * 0.5
			if radius <= 0.2:
				continue
			var directions: Array[Vector3] = [Vector3.RIGHT, Vector3.FORWARD]
			for direction in directions:
				var start: Vector3 = collision.global_position - direction * 4.0
				var finish: Vector3 = collision.global_position + direction * 4.0
				# Interactable collision centres can be well above the walkable surface.
				# Query the native navmesh at the actual terrain elevation instead of
				# asking it to project from the object's elevated centre.
				start.y = float(world.call("_terrain_height", Vector2(start.x, start.z))) + 0.1
				finish.y = float(world.call("_terrain_height", Vector2(finish.x, finish.z))) + 0.1
				var snapped_start: Vector3 = NavigationServer3D.map_get_closest_point(map, start)
				var snapped_finish: Vector3 = NavigationServer3D.map_get_closest_point(map, finish)
				var start_snap_distance := snapped_start.distance_to(start)
				var finish_snap_distance := snapped_finish.distance_to(finish)
				var start_owner := NavigationServer3D.map_get_closest_point_owner(map, snapped_start)
				var finish_owner := NavigationServer3D.map_get_closest_point_owner(map, snapped_finish)
				if start_snap_distance > 1.25 or finish_snap_distance > 1.25 or start_owner != region.get_rid() or finish_owner != region.get_rid():
					print("GEN28 PRODUCTION NAV REJECT: body=%s direction=%s start=%s finish=%s snapped_start=%s snapped_finish=%s snap_distances=(%.2f,%.2f) owners_match=(%s,%s)" % [obstacle.name, str(direction), str(start), str(finish), str(snapped_start), str(snapped_finish), start_snap_distance, finish_snap_distance, str(start_owner == region.get_rid()), str(finish_owner == region.get_rid())])
					continue
				var path: PackedVector3Array = NavigationServer3D.map_get_path(map, snapped_start, snapped_finish, false)
				print("GEN28 PRODUCTION NAV CANDIDATE: body=%s radius=%.2f start_distance=%.2f finish_distance=%.2f path_size=%d path=%s" % [obstacle.name, radius, snapped_start.distance_to(start), snapped_finish.distance_to(finish), path.size(), str(path)])
				if path.size() < 2:
					continue
				var clears_collision := true
				for point in path:
					var horizontal := Vector2(point.x - collision.global_position.x, point.z - collision.global_position.z).length()
					if horizontal < radius + 0.25:
						clears_collision = false
						break
				if clears_collision:
					validated = true
					print("GEN28 PRODUCTION NAV: obstacle=", obstacle.name, " radius=", radius, " path_points=", path.size())
					break
			if validated:
				break
		if validated:
			break
	assert(validated, "Production navmesh must route a representative path around a real collision-backed interactable")
	print("PASS: Gen28 production-world navigation carving routes around real interactable collision geometry")
	quit()
