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
	print("PASS: main scene, one player, camera, interaction ray, and eight grabbable props")
	quit()
