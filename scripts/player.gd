extends CharacterBody3D
## World-up third-person controller with responsive movement and physical carrying.

@export var move_speed: float = 4.5
@export var jump_speed: float = 4.0
@export var look_sensitivity: float = 0.0025
@export var carry_distance: float = 2.4
@export var interaction_reach: float = 3.7
@export var throw_strength: float = 7.0
@export var ground_acceleration: float = 18.0
@export var ground_deceleration: float = 24.0
@export var air_acceleration: float = 8.0
@export var air_deceleration: float = 3.0
@export var carry_spring_strength: float = 28.0
@export var carry_damping: float = 8.0
@export var carry_max_acceleration: float = 55.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var interaction_ray: RayCast3D = $CameraPivot/InteractionRay

var held_body: RigidBody3D
var control_mode := "joystick"
var virtual_joystick_input := Vector2.ZERO
var movement_touch_id := -1
var look_touch_id := -1
var movement_origin := Vector2.ZERO
var swipe_move := Vector2.ZERO
var gravity_strength: float = ProjectSettings.get_setting("physics/3d/default_gravity")
const FALL_RECOVERY_HEIGHT := -1.5
var recovery_position := Vector3.ZERO
var recovery_rotation := Vector3.ZERO

func _ready() -> void:
	add_to_group("player")
	interaction_ray.add_exception(self)
	interaction_ray.target_position = Vector3(0.0, 0.0, -interaction_reach)
	up_direction = Vector3.UP
	floor_snap_length = 0.35
	floor_constant_speed = true
	if not DisplayServer.is_touchscreen_available():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
	var reticle := get_tree().get_first_node_in_group("interaction_reticle") as Label
	var status := get_tree().get_first_node_in_group("survival_status") as Label
	var action_button := get_tree().get_first_node_in_group("context_action_button") as Button
	var resources := get_node_or_null("ActorResources")
	if status != null and resources != null:
		status.text = "WOOD %d  FRUIT %d  FISH %d  COOKED %d  ROD %s" % [resources.call("get_count", "wood"), resources.call("get_count", "fruit"), resources.call("get_count", "raw_fish"), resources.call("get_count", "cooked_fish"), "YES" if resources.call("has_tool", "fishing_rod") else "NO"]
	if interaction_ray.is_colliding():
		var focused := interaction_ray.get_collider()
		if focused != null and focused.has_method("get_interaction_prompt"):
			var prompt: String = focused.call("get_interaction_prompt", self)
			if action_button != null:
				action_button.text = prompt
		elif action_button != null:
			action_button.text = "GRAB" if focused is RigidBody3D and focused.is_in_group("grabbable") else "INTERACT"
	elif action_button != null:
		action_button.text = "GRAB"
	if reticle == null:
		return
	if is_instance_valid(held_body):
		reticle.text = "+"
		reticle.add_theme_color_override("font_color", Color(1.0, 0.78, 0.28))
	elif interaction_ray.is_colliding():
		var target := interaction_ray.get_collider()
		if target is RigidBody3D and target.is_in_group("grabbable"):
			reticle.add_theme_color_override("font_color", Color(0.35, 1.0, 0.48))
		else:
			reticle.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	else:
		reticle.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))

func set_recovery_point(position: Vector3, facing: Vector3) -> void:
	recovery_position = position
	recovery_rotation = facing

func recover_from_fall() -> void:
	if is_instance_valid(held_body):
		_drop_held()
	global_position = recovery_position
	rotation = recovery_rotation
	velocity = Vector3.ZERO

func set_control_mode(mode: String) -> void:
	control_mode = mode if mode in ["joystick", "dpad", "swipe"] else "joystick"
	virtual_joystick_input = Vector2.ZERO
	_reset_touch_state()
	_release_movement_actions()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_reset_touch_state()
		_release_movement_actions()

func _reset_touch_state() -> void:
	swipe_move = Vector2.ZERO
	virtual_joystick_input = Vector2.ZERO
	movement_touch_id = -1
	look_touch_id = -1

func _release_movement_actions() -> void:
	Input.action_release("move_forward")
	Input.action_release("move_back")
	Input.action_release("move_left")
	Input.action_release("move_right")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative)
	elif event is InputEventScreenTouch:
		var width := get_viewport().get_visible_rect().size.x
		if event.pressed:
			if control_mode == "swipe" and event.position.x < width * 0.45 and movement_touch_id == -1:
				movement_touch_id = event.index
				movement_origin = event.position
				swipe_move = Vector2.ZERO
			elif event.position.x >= width * 0.45 and look_touch_id == -1:
				look_touch_id = event.index
		else:
			if event.index == movement_touch_id:
				movement_touch_id = -1
				swipe_move = Vector2.ZERO
			if event.index == look_touch_id:
				look_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == movement_touch_id and control_mode == "swipe":
			swipe_move = ((event.position - movement_origin) / 90.0).limit_length(1.0)
		elif event.index == look_touch_id:
			_apply_look(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _apply_look(relative: Vector2) -> void:
	rotate_y(-relative.x * look_sensitivity)
	camera_pivot.rotate_x(-relative.y * look_sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-45.0), deg_to_rad(35.0))

func touch_jump() -> void:
	if is_on_floor():
		velocity.y = jump_speed

func touch_interact() -> void:
	_toggle_grab()

func give_item_to_frank(item_id: String, amount: int = 1) -> String:
	var frank := get_tree().get_first_node_in_group("frankenstein_resident")
	var resources := get_node_or_null("ActorResources")
	if frank == null or resources == null:
		return "I can't find Frank or my inventory."
	if global_position.distance_to(frank.global_position) > 3.5:
		return "I need to move closer to Frank before giving him something."
	if amount < 1 or amount > 99 or not resources.call("has", item_id, amount):
		return "I don't have that many of this item."
	if not frank.has_method("receive_item_from_player") or not bool(frank.call("receive_item_from_player", item_id, amount)):
		return "Frank couldn't carry that item."
	resources.call("remove", item_id, amount)
	_save_world_snapshot()
	return "I gave Frank %d %s." % [amount, item_id.replace("_", " ")]

func touch_throw() -> void:
	if is_instance_valid(held_body):
		_throw_held()

func set_virtual_joystick_input(value: Vector2) -> void:
	virtual_joystick_input = value.limit_length(1.0)

func _movement_input() -> Vector2:
	if control_mode == "joystick":
		return virtual_joystick_input
	if control_mode == "swipe":
		return swipe_move
	return Input.get_vector("move_left", "move_right", "move_forward", "move_back")

func _movement_direction(input_vector: Vector2) -> Vector3:
	var forward := -global_basis.z
	var right := global_basis.x
	return (right * input_vector.x + forward * -input_vector.y).normalized()

func _physics_process(delta: float) -> void:
	up_direction = Vector3.UP
	var input_vector := _movement_input()
	var direction := _movement_direction(input_vector)
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)
	var grounded := is_on_floor()
	var target := direction * move_speed
	var rate := ground_acceleration if grounded else air_acceleration
	if direction.length_squared() < 0.001:
		rate = ground_deceleration if grounded else air_deceleration
	horizontal_velocity = horizontal_velocity.move_toward(target, rate * delta)
	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z
	if grounded and velocity.y < 0.0:
		velocity.y = -0.1
	else:
		velocity.y -= gravity_strength * delta
	if (Input.is_action_just_pressed("jump") or _consume_touch_jump()) and grounded:
		velocity.y = jump_speed
	move_and_slide()
	if global_position.y < FALL_RECOVERY_HEIGHT:
		recover_from_fall()
		return

	if Input.is_action_just_pressed("interact"):
		_toggle_grab()
	if Input.is_action_just_pressed("throw_object") and is_instance_valid(held_body):
		_throw_held()
	if is_instance_valid(held_body):
		_update_held_body()

var _touch_jump_requested := false

func _consume_touch_jump() -> bool:
	var requested := _touch_jump_requested
	_touch_jump_requested = false
	return requested

func _update_held_body() -> void:
	if not is_instance_valid(held_body):
		held_body = null
		return
	var target_position := global_position + Vector3.UP * 1.15 + (-global_basis.z * carry_distance)
	var position_error := target_position - held_body.global_position
	var desired_acceleration := position_error * carry_spring_strength - held_body.linear_velocity * carry_damping
	desired_acceleration = desired_acceleration.limit_length(carry_max_acceleration)
	held_body.apply_central_force(desired_acceleration * held_body.mass)

func _toggle_grab() -> void:
	if is_instance_valid(held_body):
		_drop_held()
		return
	interaction_ray.force_raycast_update()
	if not interaction_ray.is_colliding():
		return
	var candidate := interaction_ray.get_collider()
	if candidate is RigidBody3D and candidate.is_in_group("grabbable") and not candidate.freeze:
		held_body = candidate
		held_body.add_collision_exception_with(self)
	elif candidate != null and candidate.has_method("interact"):
		# Player input delegates to the same world-object method exposed to future AI.
		candidate.call("interact", self)

func _release_held_body() -> RigidBody3D:
	var body := held_body
	held_body = null
	if is_instance_valid(body):
		body.remove_collision_exception_with(self)
	return body

func _drop_held() -> void:
	var body := _release_held_body()
	if is_instance_valid(body):
		body.sleeping = false
		_save_world_snapshot(body)

func _throw_held() -> void:
	var body := _release_held_body()
	if is_instance_valid(body):
		body.sleeping = false
		body.apply_central_impulse(-camera.global_basis.z * throw_strength)
		_save_world_snapshot(body)

func _save_world_snapshot(world_object: Node3D = null) -> void:
	# Persist the released object's authoritative transform before the shared
	# snapshot captures the world registry and both actor inventories.
	if is_instance_valid(world_object):
		var world_manager := get_tree().get_first_node_in_group("world_state_manager")
		if world_manager != null and world_manager.has_method("save_object"):
			world_manager.call("save_object", world_object)
	var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
	if persistence != null and persistence.has_method("save_snapshot"):
		persistence.call("save_snapshot")
