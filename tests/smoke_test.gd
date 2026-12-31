# Gen 5 regression coverage: spawn grounding, default movement, responsive locomotion and dynamic object handling.
extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var export_config := ConfigFile.new()
	assert(export_config.load("res://export_presets.cfg") == OK, "Android export preset must load")
	assert(export_config.get_value("preset.0", "platform") == "Android", "First export preset must target Android")
	assert(export_config.get_value("preset.0.options", "package/unique_name") == "com.pearemichael.godotfrankensteinengine", "Android package ID must be stable")
	assert(export_config.get_value("preset.0.options", "gradle_build/min_sdk") == "", "Prebuilt APK export must use Godot default minimum SDK")
	assert(export_config.get_value("preset.0.options", "architectures/armeabi-v7a") == true, "32-bit ARM ABI must be enabled")
	assert(export_config.get_value("preset.0.options", "architectures/arm64-v8a") == true, "64-bit ARM ABI must be enabled")
	assert(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile") == "gl_compatibility", "Android must use the Compatibility renderer")
	assert(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc") == true, "Android texture import must include ETC2/ASTC formats")
	assert(ProjectSettings.get_setting("display/window/handheld/orientation") == 0, "Android build must use landscape orientation")
	assert(ProjectSettings.get_setting("application/run/max_fps") == 60, "Mobile prototype must cap frame rate at 60 FPS")

	print("CHECKPOINT: project and Android preset loaded")
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	assert(packed_scene != null, "Main scene must load")
	var main := packed_scene.instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame

	assert(get_nodes_in_group("planet").size() == 1, "One small spherical planet must be created")
	assert(get_nodes_in_group("grabbable").size() == 6, "The planet must contain six grabbable props")
	var planet: StaticBody3D = get_nodes_in_group("planet")[0] as StaticBody3D
	assert(planet.get_node_or_null("ProceduralTerrain") is MeshInstance3D, "Generated terrain mesh must exist")
	var terrain_collision := planet.get_node_or_null("TerrainCollision") as CollisionShape3D
	assert(terrain_collision != null and terrain_collision.shape is ConcavePolygonShape3D, "Terrain collision must use the generated triangle surface")
	assert(planet.get_node("ProceduralTerrain").mesh.get_surface_count() == 1, "Terrain must be a single lightweight mesh surface")
	assert(main.get_node_or_null("DecorativePond") is MeshInstance3D, "Decorative pond must exist")
	var players := get_nodes_in_group("player")
	assert(players.size() == 1, "Exactly one player must be created")
	var player := players[0] as CharacterBody3D
	assert(player.get_node_or_null("Head/Camera3D") is Camera3D, "Player camera must exist")
	assert(player.get_node_or_null("Head/Camera3D/InteractionRay") is RayCast3D, "Player interaction ray must exist")
	var camera := player.get_node("Head/Camera3D") as Camera3D
	assert(is_equal_approx(camera.fov, 70.0), "Gen 5 camera must use a measured natural perspective FOV")
	assert(is_equal_approx(camera.near, 0.08) and is_equal_approx(camera.far, 80.0), "Camera clipping range must be explicit and safe")
	var world_environment: WorldEnvironment = null
	for child in main.get_children():
		if child is WorldEnvironment:
			world_environment = child as WorldEnvironment
			break
	assert(world_environment != null, "World environment node must exist")
	assert(world_environment.environment.fog_enabled, "Lightweight atmospheric depth haze must be enabled")
	assert(world_environment.environment.fog_density > 0.0, "Atmospheric depth haze must use a non-zero distance fog density")
	assert(is_equal_approx(main.get("terrain_surface_radius"), 12.0), "Gen 5 must preserve the authoritative planet surface radius")
	assert(player.get("control_mode") == "dpad", "D-pad movement must be the default control mode")
	assert(player.up_direction.dot(player.global_position.normalized()) > 0.95, "Player up direction must align with the planet surface")
	var expected_spawn: Vector3 = main.call("_surface_point", Vector3.UP, 0.04)
	assert(player.global_position.distance_to(expected_spawn) < 0.01, "Player must spawn relative to the displaced terrain surface")
	var ray_origin := player.global_position + player.up_direction * 1.0
	var ray_target := player.global_position - player.up_direction * 1.0
	var ray_query := PhysicsRayQueryParameters3D.create(ray_origin, ray_target)
	var terrain_hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(ray_query)
	assert(not terrain_hit.is_empty(), "Terrain collision must be ray-queryable beneath the player spawn")
	var grounded := false
	for frame in range(90):
		await physics_frame
		if player.is_on_floor():
			grounded = true
			break
	if not grounded:
		print("GROUND DEBUG: position=%s velocity=%s radial=%s terrain_hit=%s" % [player.global_position, player.velocity, player.up_direction, terrain_hit])
	assert(grounded, "Player must settle onto the generated planet collision and report grounded")
	var movement_start := player.global_position
	Input.action_press("move_forward")
	for frame in range(18):
		await physics_frame
	Input.action_release("move_forward")
	assert(player.global_position.distance_to(movement_start) > 0.15, "Default D-pad input must produce actual player movement")
	print("CHECKPOINT: procedural planet, matching collision, terrain-relative spawn and grounded player passed")

	var accelerated: Vector3 = player.call("_calculate_tangent_velocity", Vector3.ZERO, Vector3.RIGHT, 0.1, true)
	assert(is_equal_approx(accelerated.x, 1.8), "Ground movement must accelerate progressively")
	var decelerated: Vector3 = player.call("_calculate_tangent_velocity", Vector3(4.0, 0.0, 0.0), Vector3.ZERO, 0.1, true)
	assert(is_equal_approx(decelerated.x, 1.6), "Ground movement must decelerate progressively")
	var air_control: Vector3 = player.call("_calculate_tangent_velocity", Vector3.ZERO, Vector3.RIGHT, 0.1, false)
	assert(is_equal_approx(air_control.x, 0.8), "Air control must remain responsive but lower than ground acceleration")
	player.set("movement_touch_id", 12)
	player.set("look_touch_id", 13)
	player.set("swipe_move", Vector2(0.8, 0.2))
	Input.action_press("move_forward")
	player.call("set_control_mode", "dpad")
	assert(player.get("movement_touch_id") == -1 and player.get("look_touch_id") == -1, "Control switching must clear both touch owners")
	assert(player.get("swipe_move") == Vector2.ZERO, "Control switching must clear swipe movement")
	assert(not Input.is_action_pressed("move_forward"), "Control switching must release held movement actions")
	player.call("set_control_mode", "swipe")
	var movement_down := InputEventScreenTouch.new()
	movement_down.index = 21
	movement_down.pressed = true
	movement_down.position = Vector2(100.0, 100.0)
	player.call("_unhandled_input", movement_down)
	var look_down := InputEventScreenTouch.new()
	look_down.index = 22
	look_down.pressed = true
	look_down.position = Vector2(700.0, 100.0)
	player.call("_unhandled_input", look_down)
	assert(player.get("movement_touch_id") == 21 and player.get("look_touch_id") == 22, "Movement and look must own separate simultaneous touches")
	var movement_drag := InputEventScreenDrag.new()
	movement_drag.index = 21
	movement_drag.position = Vector2(190.0, 100.0)
	player.call("_unhandled_input", movement_drag)
	var look_before := player.rotation.y
	var look_drag := InputEventScreenDrag.new()
	look_drag.index = 22
	look_drag.position = Vector2(712.0, 100.0)
	look_drag.relative = Vector2(12.0, 0.0)
	player.call("_unhandled_input", look_drag)
	assert(player.get("swipe_move").x > 0.9, "Movement touch must continue driving movement independently")
	assert(not is_equal_approx(player.rotation.y, look_before), "Look touch must rotate the camera independently")
	var movement_up := InputEventScreenTouch.new()
	movement_up.index = 21
	movement_up.pressed = false
	player.call("_unhandled_input", movement_up)
	assert(player.get("movement_touch_id") == -1 and player.get("look_touch_id") == 22, "Releasing movement must not release the look touch")
	var look_up := InputEventScreenTouch.new()
	look_up.index = 22
	look_up.pressed = false
	player.call("_unhandled_input", look_up)
	assert(player.get("look_touch_id") == -1, "Look touch must release independently")
	print("CHECKPOINT: acceleration, deceleration, air control, split-touch movement/look and touch-state reset passed")

	var touch_hud := CanvasLayer.new()
	touch_hud.set_script(load("res://scripts/touch_hud.gd"))
	root.add_child(touch_hud)
	touch_hud.call("setup", player)
	await process_frame
	var controls := touch_hud.get_child(0).get_children()
	print("CHECKPOINT: touch HUD created with %d controls" % controls.size())
	assert(controls.size() == 9, "Touch HUD must create movement, action, settings and menu controls")
	for i in range(4):
		assert((controls[i] as Button).visible, "All on-screen D-pad buttons must remain visible in swipe mode")
	var forward_button := controls[0] as Button
	forward_button.button_down.emit()
	assert(Input.is_action_pressed("move_forward"), "D-pad movement button must press its movement action")
	forward_button.button_up.emit()
	assert(not Input.is_action_pressed("move_forward"), "D-pad movement button must release its movement action")

	var mode_panel := controls[8] as PanelContainer
	var picker := mode_panel.get_child(0).get_child(1) as OptionButton
	picker.item_selected.emit(1)
	assert(player.get("control_mode") == "dpad", "Settings must switch to D-pad mode")
	for i in range(4):
		assert((controls[i] as Button).visible, "D-pad buttons must remain visible after switching modes")
	picker.item_selected.emit(0)
	assert(player.get("control_mode") == "swipe", "Settings must switch to swipe mode")
	for i in range(4):
		assert((controls[i] as Button).visible, "D-pad buttons must remain visible after returning to swipe mode")
	print("CHECKPOINT: settings mode switching passed")

	var reticles := get_nodes_in_group("interaction_reticle")
	assert(reticles.size() == 1, "A single interaction reticle must be registered")
	var test_body := RigidBody3D.new()
	test_body.add_to_group("grabbable")
	var test_shape := CollisionShape3D.new()
	var test_box := BoxShape3D.new()
	test_box.size = Vector3(0.5, 0.5, 0.5)
	test_shape.shape = test_box
	test_body.gravity_scale = 0.0
	test_body.add_child(test_shape)
	main.add_child(test_body)
	test_body.global_position = player.camera.global_position - player.camera.global_basis.z * 3.0
	await physics_frame
	player.call("_toggle_grab")
	assert(player.get("held_body") == test_body, "Player must grab a grabbable body in the interaction ray")
	assert(not test_body.freeze, "Grabbed body must remain dynamic while carried")
	player.call("_update_held_body")
	await physics_frame
	assert(test_body.linear_velocity.length() > 0.01, "Spring carrying must move the body toward the carry point")
	print("CHECKPOINT: dynamic spring carry passed")
	player.call("_drop_held")
	assert(player.get("held_body") == null, "Drop must clear the held-body reference")
	assert(not test_body.freeze, "Dropped body must remain in physics simulation")
	player.call("_toggle_grab")
	assert(player.get("held_body") == test_body, "Player must be able to grab a dropped body again")
	player.call("_throw_held")
	await physics_frame
	assert(player.get("held_body") == null, "Throw must clear the held-body reference")
	assert(not test_body.freeze, "Thrown body must return to physics simulation")
	assert(test_body.linear_velocity.length() > 0.1, "Throw must apply an impulse")

	print("PASS: Gen 5 terrain-relative spawn, grounded movement, default D-pad, touch controls, dynamic carry, drop/throw and reticle")
	quit()
