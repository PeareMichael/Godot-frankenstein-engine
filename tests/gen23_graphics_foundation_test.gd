extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var graphics_script = load("res://scripts/gen23_graphics_foundation.gd")
	assert(graphics_script != null, "Gen23 graphics foundation must load")
	var graphics: Node3D = graphics_script.new()
	var terrain_height := func(_point: Vector2) -> float:
		return 1.0
	var coast_radius := func(_angle: float) -> float:
		return 39.0
	graphics.configure(terrain_height, coast_radius, 39.0, 2323)
	root.add_child(graphics)
	var placed: int = graphics.build_ground_cover(96)
	assert(placed == 96, "A valid flat test island should accept the full deterministic instance set")
	var cover := graphics.get_node_or_null("Gen23BatchedGroundCover") as MultiMeshInstance3D
	assert(cover != null, "Ground cover must be represented by one batched MultiMeshInstance3D")
	assert(cover.multimesh != null, "Ground cover MultiMesh must exist")
	assert(cover.multimesh.instance_count == 96, "Allocated instance count must match the accepted population")
	assert(cover.multimesh.visible_instance_count == 96, "Visible instance count must match the accepted population")
	assert(cover.is_in_group("gen23_decorative_ground_cover"), "Ground cover must be discoverable as presentation-only decoration")
	assert(cover.get_child_count() == 0, "Decorative ground cover must not add per-instance physics or interaction nodes")
	graphics.queue_free()
	await process_frame
	print("PASS: Gen23 deterministic ground-cover placement, MultiMesh batching and presentation-only isolation")
	quit()
