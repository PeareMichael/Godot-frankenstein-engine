extends SceneTree
## Gen28 local steering and bounded recovery regression.

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var steering_script = load("res://scripts/autonomous_navigation_steering.gd")
	assert(steering_script != null, "Gen28 navigation steering helper must load")
	var world := Node3D.new()
	world.name = "NavigationTestWorld"
	root.add_child(world)
	var actor := CharacterBody3D.new()
	actor.collision_layer = 1
	actor.collision_mask = 1
	world.add_child(actor)
	var target := Node3D.new()
	target.position = Vector3(0.0, 0.0, -8.0)
	world.add_child(target)

	var obstacle := StaticBody3D.new()
	obstacle.position = Vector3(0.0, 1.0, -1.25)
	obstacle.collision_layer = 1
	var obstacle_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.0, 2.0, 1.0)
	obstacle_shape.shape = box
	obstacle.add_child(obstacle_shape)
	world.add_child(obstacle)
	await physics_frame
	await physics_frame

	var detour: Vector3 = steering_script.direction_to(actor, target, 2.1)
	assert(detour.length() > 0.99 and detour.length() < 1.01, "Blocked direct travel should produce a normalised detour")
	assert(detour.z < -0.1 and absf(detour.x) > 0.1, "Detour must make forward progress while steering around the obstacle")

	obstacle.position = Vector3(20.0, 1.0, -1.25)
	await physics_frame
	var direct: Vector3 = steering_script.direction_to(actor, target, 2.1)
	assert(direct.is_equal_approx(Vector3(0.0, 0.0, -1.0)), "Clear travel corridor should preserve direct movement")

	obstacle.position = Vector3(0.0, 1.0, -1.25)
	box.size = Vector3(12.0, 2.0, 1.0)
	await physics_frame
	var blocked: Vector3 = steering_script.direction_to(actor, target, 2.1)
	assert(blocked.is_zero_approx(), "Fully blocked local corridors must stop rather than steer through collision geometry")

	var invalid: Vector3 = steering_script.direction_to(actor, null, 2.1)
	assert(invalid.is_zero_approx(), "Invalid target must produce no movement direction")

	print("PASS: Gen28 collision-aware direct steering, deterministic obstacle detour, blocked-corridor stop and invalid-target safety")
	quit()
