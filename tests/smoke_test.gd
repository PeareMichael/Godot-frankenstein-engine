extends SceneTree
## Gen 6 deterministic structural and runtime regression tests.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	assert(main_scene != null, "Main scene must load")
	var world := main_scene.instantiate()
	root.add_child(world)
	await process_frame
	for _frame in range(6):
		await physics_frame
	var island := world.get_node_or_null("IslandTerrain") as StaticBody3D
	assert(island != null and island.is_in_group("island"), "Island terrain must exist")
	assert(island.get_node_or_null("IslandCollision") != null, "Island collision must exist")
	assert(world.get_node_or_null("SurroundingOcean") != null, "Surrounding ocean must exist")
	assert(world.get_node_or_null("SmallPlanet") == null, "Spherical planet must be removed")
	var player := world.get_node("Player") as CharacterBody3D
	assert(player != null and player.is_in_group("player"), "Player must exist")
	assert(player.up_direction.is_equal_approx(Vector3.UP), "Player must use world-up gravity")
	assert(player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") != null, "Third-person camera must exist")
	assert(player.camera.fov >= 60.0 and player.camera.fov <= 80.0, "Perspective FOV must remain natural")
	assert(player.camera.near <= 0.1 and player.camera.far >= 70.0, "Camera clipping range must be retained")
	var skeleton := player.get_node("CharacterVisual/HumanoidSkeleton") as Skeleton3D
	assert(skeleton != null and skeleton.get_bone_count() >= 18, "Reusable humanoid skeleton must exist")
	assert(skeleton.find_bone("head") >= 0 and skeleton.find_bone("upper_leg.L") >= 0 and skeleton.find_bone("hand.R") >= 0, "Humanoid bone names must be stable")
	assert(get_nodes_in_group("grabbable").size() == 6, "All six grabbable props must remain")
	assert(get_nodes_in_group("interaction_reticle").size() == 1, "Interaction reticle must remain")
	assert(player.control_mode == "dpad", "D-pad must be the first-run default")
	player.set_control_mode("swipe")
	assert(player.control_mode == "swipe", "Swipe movement mode must remain selectable")
	player.set_control_mode("dpad")
	var hud := CanvasLayer.new()
	hud.set_script(load("res://scripts/touch_hud.gd"))
	root.add_child(hud)
	hud.call("setup", player)
	assert(hud.get_child_count() > 0, "Touch HUD must construct")
	var terrain_height: float = world.call("_terrain_height", Vector2.ZERO)
	assert(player.global_position.y >= terrain_height - 0.1 and player.global_position.y < terrain_height + 0.5, "Player must spawn at island ground level")
	assert(player.is_on_floor(), "Player must establish physical ground contact after spawn")
	var start_position := player.global_position
	Input.action_press("move_forward")
	for _frame in range(30):
		await physics_frame
	Input.action_release("move_forward")
	assert(player.global_position.distance_to(start_position) > 0.35, "Default D-pad movement input must move the grounded player")
	print("PASS: Gen 6 island/ocean, world-up grounding, third-person camera, humanoid rig, perspective, touch HUD, D-pad/swipe settings, six grabbable props and reticle")
	quit(0)
