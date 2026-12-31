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

	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	assert(packed_scene != null, "Main scene must load")
	var main := packed_scene.instantiate()
	root.add_child(main)
	await process_frame

	var players := get_nodes_in_group("player")
	assert(players.size() == 1, "Exactly one player must be created")
	var props := get_nodes_in_group("grabbable")
	assert(props.size() == 8, "The sandbox must create eight grabbable physics props")

	var player := players[0] as CharacterBody3D
	assert(player.get_node_or_null("Head/Camera3D") is Camera3D, "Player camera must exist")
	assert(player.get_node_or_null("Head/Camera3D/InteractionRay") is RayCast3D, "Interaction ray must exist")

	var touch_hud := CanvasLayer.new()
	touch_hud.set_script(load("res://scripts/touch_hud.gd"))
	root.add_child(touch_hud)
	touch_hud.call("setup", player)
	await process_frame
	var controls := touch_hud.get_child(0).get_children()
	assert(controls.size() == 7, "Touch HUD must create four movement and three action buttons")
	var forward_button := controls[0] as Button
	forward_button.button_down.emit()
	assert(Input.is_action_pressed("move_forward"), "Touch movement button must press the movement action")
	forward_button.button_up.emit()
	assert(not Input.is_action_pressed("move_forward"), "Touch movement button must release the movement action")

	var test_body := RigidBody3D.new()
	test_body.position = Vector3(0, 1.65, 3.5)
	test_body.add_to_group("grabbable")
	var test_shape := CollisionShape3D.new()
	var test_box := BoxShape3D.new()
	test_box.size = Vector3(0.5, 0.5, 0.5)
	test_shape.shape = test_box
	test_body.add_child(test_shape)
	main.add_child(test_body)
	await physics_frame

	player.call("_toggle_grab")
	assert(player.get("held_body") == test_body, "Player must grab a grabbable body in the interaction ray")
	assert(test_body.freeze, "Grabbed body must be frozen while carried")
	player.call("_drop_held")
	assert(not test_body.freeze, "Dropped body must return to physics simulation")
	player.call("_toggle_grab")
	assert(test_body.freeze, "Player must be able to grab the dropped body again")
	player.call("_throw_held")
	await physics_frame
	assert(not test_body.freeze, "Thrown body must return to physics simulation")
	assert(test_body.linear_velocity.length() > 0.1, "Throw must apply an impulse")

	print("PASS: scene, movement controls, grab, carry, drop, throw, camera, and physics props")
	quit()
