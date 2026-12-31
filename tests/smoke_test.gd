extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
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

	print("PASS: scene, player, camera, interaction ray, eight props, and touch movement controls")
	quit()
